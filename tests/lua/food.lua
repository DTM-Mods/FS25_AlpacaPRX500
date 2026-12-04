-- scripts/PRXAlpacaFood.lua and scripts/PRXHayBonus.lua (docs/specs/food.md)
local F = FillType
local HAYSPEC = "spec_FS25_AlpacaPRX500.prxHayBonus"

local function setup(alpacaGroups, sheepGroups)
    newGame()
    PRXAlpacaFood.done = false
    PRXAlpacaFood.hayGroup = nil
    local alpaca = {groups = alpacaGroups}
    local sheep = {groups = sheepGroups}
    g_currentMission.animalSystem = newAnimalSystem({ALPACA = {typeIndex = 7}, SHEEP = {typeIndex = 3}})
    g_currentMission.animalFoodSystem = newFoodSystem({[7] = alpaca, [3] = sheep})
    return alpaca, sheep
end

-- FOOD-001 runs when the map has loaded, through a mod event listener
do
    check(#MOD_EVENT_LISTENERS == 1 and type(MOD_EVENT_LISTENERS[1].loadMap) == "function",
        "FOOD-001 the script registers one mod event listener with loadMap")
    local grass, hay = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 1.0, {F.DRYGRASS_WINDROW})
    setup({grass, hay}, {group("Sheep", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW, F.ALFALFA_WINDROW})})
    MOD_EVENT_LISTENERS[1]:loadMap()
    check(PRXAlpacaFood.done == true and has(grass.fillTypes, F.ALFALFA_WINDROW),
        "FOOD-001 loadMap applies the food rules")
    -- after one complete run, further calls change nothing
    local sheep = g_currentMission.animalFoodSystem.foods[3]
    table.insert(sheep.groups[1].fillTypes, F.CLOVER_WINDROW)
    sheep.groups[1].productionWeight = 0.5
    local logs = #LOG
    PRXAlpacaFood.apply()
    MOD_EVENT_LISTENERS[1]:loadMap()
    check(not has(grass.fillTypes, F.CLOVER_WINDROW) and grass.productionWeight == 1.0 and #LOG == logs,
        "FOOD-001 after one complete run, further calls change nothing")
end

-- FOOD-002 nothing changes without the systems, types or food lists, and a later call tries again
do
    local function fresh()
        return group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 0.8, {F.DRYGRASS_WINDROW}),
            group("Sheep", 1.0, {F.GRASS_WINDROW, F.ALFALFA_WINDROW})
    end
    local cases = {
        {"no mission", function() g_currentMission = nil end},
        {"no animal food system", function() g_currentMission.animalFoodSystem = nil end},
        {"no animal system", function() g_currentMission.animalSystem = nil end},
        {"no ALPACA type", function() g_currentMission.animalSystem.types.ALPACA = nil end},
        {"no SHEEP type", function() g_currentMission.animalSystem.types.SHEEP = nil end},
        {"no alpaca food", function() g_currentMission.animalFoodSystem.foods[7] = nil end},
        {"no sheep food", function() g_currentMission.animalFoodSystem.foods[3] = nil end},
        {"no alpaca groups", function() g_currentMission.animalFoodSystem.foods[7].groups = nil end},
        {"no sheep groups", function() g_currentMission.animalFoodSystem.foods[3].groups = nil end},
    }
    for _, case in ipairs(cases) do
        local grass, hay, sheepGroup = fresh()
        setup({grass, hay}, {sheepGroup})
        local mission = g_currentMission
        local foods = {[7] = mission.animalFoodSystem.foods[7], [3] = mission.animalFoodSystem.foods[3]}
        local types = {ALPACA = mission.animalSystem.types.ALPACA, SHEEP = mission.animalSystem.types.SHEEP}
        local foodSystem, animalSystem = mission.animalFoodSystem, mission.animalSystem
        local groups7, groups3 = foods[7].groups, foods[3].groups
        case[2]()
        PRXAlpacaFood.apply()
        check(PRXAlpacaFood.done == false and #grass.fillTypes == 1 and grass.productionWeight == 0.6,
            "FOOD-002 " .. case[1] .. ": nothing changes")
        -- put it back: a later call does the job
        g_currentMission = mission
        mission.animalFoodSystem, mission.animalSystem = foodSystem, animalSystem
        animalSystem.types.ALPACA, animalSystem.types.SHEEP = types.ALPACA, types.SHEEP
        foodSystem.foods[7], foodSystem.foods[3] = foods[7], foods[3]
        foods[7].groups, foods[3].groups = groups7, groups3
        PRXAlpacaFood.apply()
        check(PRXAlpacaFood.done == true and has(grass.fillTypes, F.ALFALFA_WINDROW) and grass.productionWeight == 1.0,
            "FOOD-002 " .. case[1] .. ": a later call tries again")
    end
end

-- FOOD-010 which alpaca groups are Grass and Hay
do
    local other = group("Silage", 0.9, {F.SILAGE})
    local grass1, grass2 = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Grass2", 0.5, {F.GRASS_WINDROW})
    local hay = group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({other, grass1, hay, grass2}, {group("SheepHay", 1.0, {F.DRYGRASS_WINDROW, F.DRYCLOVER_WINDROW}),
        group("SheepGrass", 0.7, {F.GRASS_WINDROW, F.CLOVER_WINDROW})})
    PRXAlpacaFood.apply()
    check(PRXAlpacaFood.hayGroup == hay, "FOOD-010 the Hay group is the alpaca group holding DRYGRASS_WINDROW")
    check(has(grass1.fillTypes, F.CLOVER_WINDROW) and not has(grass2.fillTypes, F.CLOVER_WINDROW)
        and grass1.productionWeight == 0.7 and grass2.productionWeight == 0.5,
        "FOOD-010 the Grass group is the first alpaca group holding GRASS_WINDROW")
    check(has(hay.fillTypes, F.DRYCLOVER_WINDROW) and hay.productionWeight == 1.0, "FOOD-010 hay goes to the Hay group")

    -- only a hay group: it serves as both
    local only = group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({only}, {group("SheepGrass", 0.7, {F.GRASS_WINDROW, F.CLOVER_WINDROW})})
    PRXAlpacaFood.apply()
    check(PRXAlpacaFood.hayGroup == only and has(only.fillTypes, F.CLOVER_WINDROW) and has(only.fillTypes, F.GRASS_WINDROW),
        "FOOD-010 when only a Hay group exists it also serves as the Grass group")
    -- only a grass group: it serves as both
    local onlyGrass = group("Grass", 0.6, {F.GRASS_WINDROW})
    setup({onlyGrass}, {group("SheepHay", 0.9, {F.DRYGRASS_WINDROW, F.DRYCLOVER_WINDROW})})
    PRXAlpacaFood.apply()
    check(PRXAlpacaFood.hayGroup == onlyGrass and has(onlyGrass.fillTypes, F.DRYCLOVER_WINDROW),
        "FOOD-010 when only a Grass group exists it also serves as the Hay group")
end

-- FOOD-011 no alpaca grass or hay group: a warning, nothing changes, no retry
do
    local silage = group("Silage", 0.9, {F.SILAGE})
    setup({silage}, {group("Sheep", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(logged("warning", "[Alpaca PRX500] Alpaca food list has no grass or hay group; food not changed") == 1,
        "FOOD-011 the log warns that the alpaca food list has no grass or hay group")
    check(#silage.fillTypes == 1 and silage.productionWeight == 0.9 and logged("info") == 0,
        "FOOD-011 the food stays as it is")
    table.insert(silage.fillTypes, F.GRASS_WINDROW)
    PRXAlpacaFood.apply()
    check(#silage.fillTypes == 2 and logged("warning") == 1 and PRXAlpacaFood.done == true,
        "FOOD-011 later calls don't try again")
end

-- FOOD-020 sorting, one fill type at a time
do
    local grass, hay = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({grass, hay}, {
        group("Combined", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW, F.ALFALFA_WINDROW, F.DRYALFALFA_WINDROW}),
        group("HayOnly", 0.9, {F.DRYGRASS_WINDROW, F.MAPCROP}),
        group("GrassOnly", 0.7, {F.GRASS_WINDROW, F.CLOVER_WINDROW}),
        group("Neither", 0.5, {F.SILAGE, F.DRYCLOVER_WINDROW}),
    })
    PRXAlpacaFood.apply()
    check(has(hay.fillTypes, F.DRYALFALFA_WINDROW) and not has(grass.fillTypes, F.DRYALFALFA_WINDROW),
        "FOOD-020 in a combined group a DRY name goes to Hay")
    check(has(grass.fillTypes, F.ALFALFA_WINDROW) and not has(hay.fillTypes, F.ALFALFA_WINDROW),
        "FOOD-020 in a combined group any other name goes to Grass")
    check(has(hay.fillTypes, F.MAPCROP) and not has(grass.fillTypes, F.MAPCROP),
        "FOOD-020 from a sheep group with hay but no grass a fill type goes to Hay (even without DRY)")
    check(has(grass.fillTypes, F.CLOVER_WINDROW) and not has(hay.fillTypes, F.CLOVER_WINDROW),
        "FOOD-020 from a sheep group with grass but no hay a fill type goes to Grass")
    check(not has(grass.fillTypes, F.SILAGE) and not has(hay.fillTypes, F.SILAGE)
        and not has(hay.fillTypes, F.DRYCLOVER_WINDROW) and not has(grass.fillTypes, F.DRYCLOVER_WINDROW),
        "FOOD-020 sheep groups with neither grass nor hay are skipped")
    -- the bug of 1.11.1: fresh grass never lands in the alpaca Hay group
    check(not has(hay.fillTypes, F.GRASS_WINDROW) and not has(grass.fillTypes, F.DRYGRASS_WINDROW),
        "FOOD-020 fresh grass stays out of Hay and hay out of Grass")
end

-- FOOD-021 no fill type in two alpaca groups or twice in one
do
    local grass = group("Grass", 0.6, {F.GRASS_WINDROW})
    local hay = group("Hay", 0.8, {F.DRYGRASS_WINDROW, F.ALFALFA_WINDROW})
    setup({grass, hay}, {
        group("SheepGrass", 0.7, {F.GRASS_WINDROW, F.ALFALFA_WINDROW, F.CLOVER_WINDROW}),
        group("SheepGrass2", 0.7, {F.GRASS_WINDROW, F.CLOVER_WINDROW}),
    })
    PRXAlpacaFood.apply()
    check(not has(grass.fillTypes, F.ALFALFA_WINDROW) and count(hay.fillTypes, F.ALFALFA_WINDROW) == 1,
        "FOOD-021 a fill type another alpaca group already has is not added")
    check(count(grass.fillTypes, F.CLOVER_WINDROW) == 1 and count(grass.fillTypes, F.GRASS_WINDROW) == 1,
        "FOOD-021 a fill type is never added twice to one group")
end

-- FOOD-022 the log line
do
    local grass, hay = group("Grass", 1.0, {F.GRASS_WINDROW}), group("Hay", 1.0, {F.DRYGRASS_WINDROW})
    setup({grass, hay}, {group("Sheep", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW, F.ALFALFA_WINDROW,
        F.DRYALFALFA_WINDROW})})
    PRXAlpacaFood.apply()
    check(logged("info", "[Alpaca PRX500] Alpacas now also eat (same as sheep): ALFALFA_WINDROW -> Grass, "
        .. "DRYALFALFA_WINDROW -> Hay") == 1, "FOOD-022 the log lists what was added as '<fill type> -> <group>'")
    check(logged("info") == 1, "FOOD-022 one info line when the weights already match")

    local g2, h2 = group("Grass", 1.0, {F.GRASS_WINDROW}), group("Hay", 1.0, {F.DRYGRASS_WINDROW})
    setup({g2, h2}, {group("Sheep", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(logged("info", "[Alpaca PRX500] Alpaca grass/hay already matches sheep; nothing added") == 1,
        "FOOD-022 nothing added: the log says the food already matches")
end

-- FOOD-030 effectiveness like the sheep
do
    local grass, hay = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({grass, hay}, {group("SheepNoWeight", nil, {F.GRASS_WINDROW}), group("SheepGrass", 0.9, {F.GRASS_WINDROW}),
        group("SheepGrassB", 0.3, {F.GRASS_WINDROW}), group("SheepHay", 0.75, {F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(grass.productionWeight == 0.9, "FOOD-030 Grass gets the weight of the first sheep group holding grass")
    check(hay.productionWeight == 0.75, "FOOD-030 Hay gets the weight of the first sheep group holding hay")
    check(logged("info", "[Alpaca PRX500] Alpaca 'Grass' effectiveness 60% -> 90% (same as sheep)") == 1
        and logged("info", "[Alpaca PRX500] Alpaca 'Hay' effectiveness 80% -> 75% (same as sheep)") == 1,
        "FOOD-030 each change is logged with the old and the new %")

    local g2, h2 = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({g2, h2}, {group("SheepGrass", 0.6, {F.GRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(g2.productionWeight == 0.6 and h2.productionWeight == 0.8,
        "FOOD-030 a group keeps its value when the sheep have no such group")
    check(logged("info", "[Alpaca PRX500] Alpaca 'Grass' effectiveness 60% -> 60% (same as sheep)") == 0
        and logged("info", "[Alpaca PRX500] Alpaca 'Hay' effectiveness 80% -> 80% (same as sheep)") == 0,
        "FOOD-030 an unchanged weight is not logged")
end

-- FOOD-033 one alpaca group for both: set once, from what it holds itself
do
    -- a group holding only hay gets the sheep's hay value, and only one change is logged
    local only = group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({only}, {group("SheepGrass", 0.6, {F.GRASS_WINDROW}), group("SheepHay", 0.9, {F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(only.productionWeight == 0.9, "FOOD-033 a group holding only hay gets the sheep's hay value")
    check(logged("info", "[Alpaca PRX500] Alpaca 'Hay' effectiveness 80% -> 90% (same as sheep)") == 1
        and logged("info", "[Alpaca PRX500] Alpaca 'Hay' effectiveness 80% -> 60% (same as sheep)") == 0
        and logged("info", "[Alpaca PRX500] Alpaca 'Hay' effectiveness 60% -> 90% (same as sheep)") == 0,
        "FOOD-033 it is set once, straight to its value, and one change is logged")

    -- a group holding grass keeps the sheep's grass value (it used to end with the hay value)
    local grassOnly = group("Grass", 0.8, {F.GRASS_WINDROW})
    setup({grassOnly}, {group("SheepGrass", 0.6, {F.GRASS_WINDROW}), group("SheepHay", 0.9, {F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(grassOnly.productionWeight == 0.6, "FOOD-033 a group holding grass gets the sheep's grass value, not the hay value")
    check(logged("info", "[Alpaca PRX500] Alpaca 'Grass' effectiveness 80% -> 60% (same as sheep)") == 1
        and logged("info", "[Alpaca PRX500] Alpaca 'Grass' effectiveness 60% -> 90% (same as sheep)") == 0,
        "FOOD-033 the grass value is not overwritten by the hay value")

    -- a group holding both counts as grass
    local both = group("Forage", 0.8, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW})
    setup({both}, {group("SheepHay", 0.9, {F.DRYGRASS_WINDROW}), group("SheepGrass", 0.7, {F.GRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(both.productionWeight == 0.7, "FOOD-033 a group holding grass and hay gets the sheep's grass value")

    -- the sheep have no group for what it holds: the other value
    local hayNoSheepHay = group("Hay", 0.8, {F.DRYGRASS_WINDROW})
    setup({hayNoSheepHay}, {group("SheepGrass", 0.6, {F.GRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(hayNoSheepHay.productionWeight == 0.6, "FOOD-033 without a sheep hay group a hay-only group takes the grass value")
    local grassNoSheepGrass = group("Grass", 0.8, {F.GRASS_WINDROW})
    setup({grassNoSheepGrass}, {group("SheepHay", 0.9, {F.DRYGRASS_WINDROW})})
    PRXAlpacaFood.apply()
    check(grassNoSheepGrass.productionWeight == 0.9, "FOOD-033 without a sheep grass group a grass group takes the hay value")

    -- neither: it keeps its own
    local keep = group("Grass", 0.8, {F.GRASS_WINDROW})
    setup({keep}, {group("SheepSilage", 0.5, {F.SILAGE})})
    PRXAlpacaFood.apply()
    check(keep.productionWeight == 0.8 and logged("info", "[Alpaca PRX500] Alpaca 'Grass' effectiveness 80% -> 50% (same as sheep)") == 0,
        "FOOD-033 with neither sheep group it keeps its own value")
end

-- the hay bonus --------------------------------------------------------------------------------------------------
local B = PRXHayBonus

-- FOOD-040 the specialization
do
    check(B.prerequisitesPresent({PlaceableHusbandryFood}) == true
        and B.prerequisitesPresent({PlaceableHusbandryAnimals}) == false,
        "FOOD-040 prxHayBonus needs PlaceableHusbandryFood")
    local pt = buildPlaceableType()
    check(overwrittenOf(pt, B) == "getFoodInfos,removeFood,updateOutput",
        "FOOD-040 overwrites removeFood, updateOutput and getFoodInfos")
    check(listenersOf(pt, B) == "onLoad", "FOOD-040 listens to onLoad")
    newGame()
    local barn = newBarn()
    raise(barn, "onLoad", nil)
    check(barn[HAYSPEC].eatenHay == 0 and barn[HAYSPEC].eatenTotal == 0, "FOOD-040 a barn starts with nothing eaten")
end

local function hayBarn(isServer)
    local grass, hay = group("Grass", 0.6, {F.GRASS_WINDROW}), group("Hay", 1.0, {F.DRYGRASS_WINDROW})
    setup({grass, hay}, {group("Sheep", 1.0, {F.GRASS_WINDROW, F.DRYGRASS_WINDROW, F.DRYALFALFA_WINDROW})})
    PRXAlpacaFood.apply()
    local barn = newBarn({isServer = isServer})
    raise(barn, "onLoad", nil)
    barn.strawCapacity = nil   -- no straw bedding effect in these checks (factor 0.85 is divided out below)
    barn.storage = nil
    barn.spec_husbandry = nil
    return barn, hay
end

-- FOOD-041 counting what is eaten
do
    local barn = hayBarn(true)
    local spec = barn[HAYSPEC]
    check(barn:removeFood(30, F.DRYGRASS_WINDROW) == 30, "FOOD-041 the eaten amount is passed on unchanged")
    barn:removeFood(20, F.GRASS_WINDROW)
    barn:removeFood(10, F.DRYALFALFA_WINDROW)
    check(spec.eatenTotal == 60 and spec.eatenHay == 40,
        "FOOD-041 the server adds food to the hour's total, and hay-group fill types to the hour's hay")
    barn.removeFoodResult = 0
    barn:removeFood(50, F.DRYGRASS_WINDROW)
    check(spec.eatenTotal == 60 and spec.eatenHay == 40, "FOOD-041 nothing eaten (0 l) counts nothing")

    local client = hayBarn(false)
    client:removeFood(30, F.DRYGRASS_WINDROW)
    check(client[HAYSPEC].eatenTotal == 0 and client[HAYSPEC].eatenHay == 0, "FOOD-041 clients count nothing")
end

-- FOOD-042 the hourly bonus
do
    local function factorFor(hayLiters, grassLiters)
        local barn = hayBarn(true)
        if hayLiters > 0 then barn:removeFood(hayLiters, F.DRYGRASS_WINDROW) end
        if grassLiters > 0 then barn:removeFood(grassLiters, F.GRASS_WINDROW) end
        barn:updateOutput(1, 1, 1)
        return barn.lastOutput.productionFactor / 0.85, barn
    end
    check(near(factorFor(100, 0), 1.05), "FOOD-042 all hay = +5%")
    check(near(factorFor(50, 50), 1.025), "FOOD-042 half hay = +2.5%")
    check(near(factorFor(0, 80), 1.0), "FOOD-042 no hay = no bonus")
    local f, barn = factorFor(0, 0)
    check(near(f, 1.0) and barn[HAYSPEC].lastBonus == 1, "FOOD-042 no food eaten = no bonus")
    local _, b2 = factorFor(30, 10)
    check(near(b2[HAYSPEC].lastBonus, 1.0375) and b2[HAYSPEC].eatenHay == 0 and b2[HAYSPEC].eatenTotal == 0,
        "FOOD-042 after the step the hour's amounts start again from 0 and the bonus is kept")
    -- the share is held to 0..1
    local b3 = hayBarn(true)
    b3[HAYSPEC].eatenHay, b3[HAYSPEC].eatenTotal = 90, 30
    b3:updateOutput(1, 1, 1)
    check(near(b3[HAYSPEC].lastBonus, 1.05), "FOOD-042 the hay share is held to at most 1")
    -- the other factors pass through
    local b4 = hayBarn(true)
    b4:removeFood(10, F.DRYGRASS_WINDROW)
    b4:updateOutput(0.7, 0.5, 0.9)
    check(b4.lastOutput.foodFactor == 0.7 and b4.lastOutput.globalProductionFactor == 0.9
        and near(b4.lastOutput.productionFactor, 0.5 * 1.05 * 0.85),
        "FOOD-042 the bonus multiplies only the production factor")
end

-- FOOD-043 the Hay row on the info screen
do
    local barn, hay = hayBarn(true)
    hay.productionWeight = 1.0
    barn.foodInfos = {{title = "Grass (60%)"}, {title = "Hay (100%)"}, {title = "Hayloft (50%)"}, {title = nil}}
    local infos = barn:getFoodInfos()
    check(infos[2].title == "Hay (105%)", "FOOD-043 the Hay row shows the Hay effectiveness + 5: Hay (105%)")
    check(infos[1].title == "Grass (60%)" and infos[3].title == "Hayloft (50%)" and infos[4].title == nil,
        "FOOD-043 the other rows stay as the game made them")
    hay.productionWeight = 0.8
    barn.foodInfos = {{title = "Hay (80%)"}}
    check(barn:getFoodInfos()[1].title == "Hay (85%)", "FOOD-043 Hay at 80% shows 85%")
    PRXAlpacaFood.hayGroup = nil
    barn.foodInfos = {{title = "Hay (80%)"}}
    check(barn:getFoodInfos()[1].title == "Hay (80%)", "FOOD-043 an unknown Hay group leaves the rows as they are")
end

-- FOOD-044 before the food rules have run, nothing counts as hay
do
    newGame()
    PRXAlpacaFood.done = false
    PRXAlpacaFood.hayGroup = nil
    local barn = newBarn()
    raise(barn, "onLoad", nil)   -- no animal systems: the food rules can't run
    barn:removeFood(40, F.DRYGRASS_WINDROW)
    check(barn[HAYSPEC].eatenTotal == 40 and barn[HAYSPEC].eatenHay == 0,
        "FOOD-044 with no Hay group known, eaten hay doesn't count as hay")
end

-- scripts/PRXStrawBedding.lua (docs/specs/straw.md)
local S = PRXStrawBedding
local SPEC = "spec_FS25_AlpacaPRX500.prxStrawBedding"

local function pigSystem(curves)
    -- curves: list of subtype straw curves (nil = a subtype without straw)
    local subTypes, indexes = {}, {}
    for i = 1, #curves do
        local c = curves[i]
        subTypes[10 + i] = {input = {straw = c ~= false and c or nil}}
        table.insert(indexes, 10 + i)
    end
    return newAnimalSystem({PIG = {typeIndex = 5, subTypes = indexes}}, subTypes)
end

local function strawBarn(opts)
    newGame()
    S.pigStrawCurve = nil
    S.warnedNoPig = nil
    g_currentMission.animalSystem = (opts and opts.animalSystem)
        or pigSystem({newCurve(function(age) return 10 + age end)})
    local barn = newBarn(opts)
    raise(barn, "onLoad", nil)
    return barn, barn[SPEC]
end

-- STRAW-001 the specialization
do
    check(S.prerequisitesPresent({PlaceableHusbandry}) == true and S.prerequisitesPresent({PlaceableHusbandryFood}) == false,
        "STRAW-001 prxStrawBedding needs PlaceableHusbandry")
    local pt = buildPlaceableType()
    check(overwrittenOf(pt, S) == "getConditionInfos,updateOutput", "STRAW-001 overwrites updateOutput and getConditionInfos")
    check(listenersOf(pt, S) == "onLoad,onFinalizePlacement,onDelete,onHusbandryAnimalsUpdate",
        "STRAW-001 listens to onLoad, onFinalizePlacement, onDelete and onHusbandryAnimalsUpdate")
    FillPlane.registeredPaths = {}
    S.registerXMLPaths(newSchema(), "placeable")
    check(#FillPlane.registeredPaths == 1 and FillPlane.registeredPaths[1] == "placeable.prxStrawBedding.strawPlane",
        "STRAW-001 registers the fill plane paths under placeable.prxStrawBedding.strawPlane")
end

-- STRAW-010 the straw use per day follows the herd
do
    local barn, spec = strawBarn()
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(4, 10), newCluster(20, 3)})
    check(spec.litersPerDay == (10 + 4) * 10 + (10 + 20) * 3,
        "STRAW-010 liters per day = sum of pig straw at the group's age x the group's animals")
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(1, 2)})
    check(spec.litersPerDay == 22, "STRAW-010 a herd change recomputes the use from 0")
    raise(barn, "onHusbandryAnimalsUpdate", {})
    check(spec.litersPerDay == 0, "STRAW-010 no animals, no straw use")
end

-- STRAW-011 the first PIG subtype with a straw curve, looked up once
do
    local first, second = newCurve(function() return 5 end), newCurve(function() return 7 end)
    local system = pigSystem({false, first, second})
    local barn, spec = strawBarn({animalSystem = system})
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(3, 2)})
    check(spec.litersPerDay == 10 and #first.asked == 1 and #second.asked == 0,
        "STRAW-011 the curve is the first PIG subtype that has one")
    local lookups = system.subTypeLookups
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(3, 2)})
    check(system.subTypeLookups == lookups and S.pigStrawCurve == first, "STRAW-011 the curve is looked up once and kept")
end

-- STRAW-012 no pig straw curve: no use, one warning
do
    local barn, spec = strawBarn({animalSystem = pigSystem({false})})
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(3, 2)})
    raise(barn, "onHusbandryAnimalsUpdate", {newCluster(3, 2)})
    check(spec.litersPerDay == 0, "STRAW-012 without a PIG straw curve the barn uses no straw")
    check(logged("warning", "[Alpaca PRX500] No pig straw usage found; straw bedding will not go down") == 1
        and logged("warning") == 1, "STRAW-012 the log warns once")
    local noPig = newAnimalSystem({}, {})
    local b2, s2 = strawBarn({animalSystem = noPig})
    raise(b2, "onHusbandryAnimalsUpdate", {newCluster(3, 2)})
    check(s2.litersPerDay == 0 and logged("warning") == 1, "STRAW-012 no PIG type at all: no use, one warning")
end

-- STRAW-013 the hourly use comes straight out of the storage, on the server
do
    local barn, spec = strawBarn()
    spec.litersPerDay = 2400
    g_currentMission.environment.timeAdjustment = 3
    barn.storage.levels[FillType.STRAW] = 60000
    barn:updateOutput(1, 1, 1)
    check(barn.storage.levels[FillType.STRAW] == 60000 - 2400 / 24 * 3,
        "STRAW-013 the server takes liters per day / 24 x time adjustment from the storage")
    check(#barn.storage.sets == 1 and barn.storage.sets[1].fillType == FillType.STRAW,
        "STRAW-013 the straw is set on the barn's storage directly")
    barn.storage.levels[FillType.STRAW] = 50
    barn:updateOutput(1, 1, 1)
    check(barn.storage.levels[FillType.STRAW] == 0, "STRAW-013 never more than is there")
    local sets = #barn.storage.sets
    barn:updateOutput(1, 1, 1)
    check(#barn.storage.sets == sets, "STRAW-013 with no straw it takes nothing")
    barn.storage.levels[FillType.STRAW] = 1000
    spec.litersPerDay = 0
    barn:updateOutput(1, 1, 1)
    check(#barn.storage.sets == sets and barn.storage.levels[FillType.STRAW] == 1000, "STRAW-013 with no use it takes nothing")

    local client, cspec = strawBarn({isServer = false})
    cspec.litersPerDay = 2400
    client.storage.levels[FillType.STRAW] = 60000
    client:updateOutput(1, 1, 1)
    check(#client.storage.sets == 0 and client.storage.levels[FillType.STRAW] == 60000, "STRAW-013 clients take nothing")
end

-- STRAW-020 / STRAW-022 the production factor
do
    check(near(S.getFactor(0), 0.85) and near(S.getFactor(0.5), 0.975) and near(S.getFactor(1), 1.10),
        "STRAW-020 getFactor: empty 85%, half 97.5%, full 110%")
    local function factorAt(level, capacity)
        local barn, spec = strawBarn()
        PRXAlpacaFood.hayGroup = nil
        barn.strawCapacity = capacity
        barn.storage.levels[FillType.STRAW] = level
        spec.litersPerDay = 24000   -- 1,000 l an hour: the factor must use the level before that is taken
        barn:updateOutput(1, 0.8, 1)
        return barn.lastOutput.productionFactor / 0.8
    end
    check(near(factorAt(120000, 120000), 1.10), "STRAW-020 full bedding: production x 1.10")
    check(near(factorAt(60000, 120000), 0.975), "STRAW-020 half full: production x 0.975")
    check(near(factorAt(0, 120000), 0.85), "STRAW-020 empty: production x 0.85")
    check(near(factorAt(1000, 120000), 0.85 + 0.25 * 1000 / 120000),
        "STRAW-020 the level is the one before this hour's straw is taken")
    check(near(factorAt(200000, 120000), 1.10), "STRAW-020 the level is held to at most 1")
    check(near(factorAt(5000, 0), 0.85) and near(factorAt(5000, nil), 0.85),
        "STRAW-022 a barn without straw capacity counts as empty (85%)")
    -- STRAW-022 a barn without straw capacity still uses up the straw in its storage
    for _, cap in ipairs({0, false}) do
        local noCap, ncspec = strawBarn()
        noCap.strawCapacity = cap or nil
        noCap.storage.levels[FillType.STRAW] = 5000
        ncspec.litersPerDay = 2400
        noCap:updateOutput(1, 1, 1)
        check(#noCap.storage.sets == 1 and noCap.storage.levels[FillType.STRAW] == 5000 - 100,
            "STRAW-022 straw is taken from a barn without straw capacity (" .. tostring(cap or "nil") .. ") too")
        check(near(noCap.lastOutput.productionFactor, 0.85), "STRAW-022 and it still counts as empty (85%)")
    end
    -- clients multiply the same way
    local client = strawBarn({isServer = false})
    client.storage.levels[FillType.STRAW] = 120000
    client:updateOutput(1, 1, 1)
    check(near(client.lastOutput.productionFactor, 1.10), "STRAW-020 the factor does not depend on server or client")
end

-- STRAW-032 the condition info row, from the l10n text prx_strawBeddingRow
do
    local barn, spec = strawBarn()
    spec.litersPerDay = 2180.4
    barn.storage.levels[FillType.STRAW] = 60000
    local infos = barn:getConditionInfos()
    local row = infos[#infos]
    check(spec.title == "Straw Bedding", "STRAW-032 the row's title comes from the l10n text prx_strawBedding")
    check(row.title == "Straw Bedding (97.5% production, 2,180 l/day)",
        "STRAW-032 the row reads 'Straw Bedding (97.5% production, 2,180 l/day)' (got " .. tostring(row.title) .. ")")
    check(row.value == 60000 and near(row.ratio, 0.5) and row.invertedBar == false,
        "STRAW-032 the value is the straw level and the bar the bedding level, not inverted")
    barn.storage.levels[FillType.STRAW] = 120000
    spec.litersPerDay = 0
    infos = barn:getConditionInfos()
    check(infos[#infos].title == "Straw Bedding (110.0% production, 0 l/day)", "STRAW-032 full bedding: 110.0%, 0 l/day")
    -- another language: the whole row is translated
    local savedTitle, savedRow = TEXTS.prx_strawBedding, TEXTS.prx_strawBeddingRow
    TEXTS.prx_strawBedding = "Stroh-Einstreu"
    TEXTS.prx_strawBeddingRow = "%s (%s%% Produktion, %s l/Tag)"
    local de, dspec = strawBarn()
    TEXTS.prx_strawBedding = savedTitle
    dspec.litersPerDay = 100
    de.storage.levels[FillType.STRAW] = 0
    infos = de:getConditionInfos()
    TEXTS.prx_strawBeddingRow = savedRow
    check(infos[#infos].title == "Stroh-Einstreu (85.0% Produktion, 100 l/Tag)",
        "STRAW-032 in German the row reads 'Stroh-Einstreu (85.0% Produktion, 100 l/Tag)' (got "
        .. tostring(infos[#infos].title) .. ")")
    -- without the row text it falls back to the English
    TEXTS.prx_strawBeddingRow = nil
    infos = de:getConditionInfos()
    TEXTS.prx_strawBeddingRow = savedRow
    check(infos[#infos].title == "Stroh-Einstreu (85.0% production, 100 l/day)",
        "STRAW-032 without the row text it falls back to the English (got " .. tostring(infos[#infos].title) .. ")")
end

-- STRAW-031 the Productivity row shows the real total
do
    local barn, spec = strawBarn()
    local productivity = {title = "Productivity", value = 1.0, valueText = "100 %"}
    local other = {title = "Water", value = 1.0, valueText = "full"}
    barn.spec_husbandryAnimals = {info = productivity}
    barn.conditionInfos = {productivity, other}
    barn.storage.levels[FillType.STRAW] = 120000
    barn["spec_FS25_AlpacaPRX500.prxHayBonus"].lastBonus = 1.05
    barn:getConditionInfos()
    check(productivity.valueText == "116 %", "STRAW-031 productivity x straw factor x hay bonus: 100% x 1.10 x 1.05 = 116 %")
    check(other.valueText == "full", "STRAW-031 only the Productivity row changes")
    barn["spec_FS25_AlpacaPRX500.prxHayBonus"].lastBonus = nil
    productivity.value = 0.6
    barn.storage.levels[FillType.STRAW] = 0
    barn.conditionInfos = {productivity}
    barn:getConditionInfos()
    check(productivity.valueText == "51 %", "STRAW-031 without a hay bonus yet: 60% x 0.85 = 51 %")
end

-- STRAW-040 / STRAW-041 the straw plane
do
    FILL_PLANES = {}
    local barn, spec = strawBarn()
    local plane = spec.strawPlane
    check(plane ~= nil and plane.key == "placeable.prxStrawBedding.strawPlane" and plane.states[1] == 0,
        "STRAW-040 the straw plane loads from placeable.prxStrawBedding.strawPlane and starts at 0")
    barn.storage.levels[FillType.STRAW] = 30000
    raise(barn, "onFinalizePlacement")
    check(near(plane.state, 0.25), "STRAW-040 placing the barn sets the plane to the bedding level")
    check(spec.updateable == nil, "STRAW-040 the server adds no straw plane updater (it sets the plane in the hourly step)")
    barn.storage.levels[FillType.STRAW] = 90000
    spec.litersPerDay = 0
    barn:updateOutput(1, 1, 1)
    check(near(plane.state, 0.75), "STRAW-040 the server sets the plane after each hourly step")

    -- a client: every 2,000 ms
    local client, cspec = strawBarn({isServer = false})
    local cplane = cspec.strawPlane
    raise(client, "onFinalizePlacement")
    check(cspec.updateable ~= nil and has(g_currentMission.updateables, cspec.updateable),
        "STRAW-040 a client adds an updater for the straw plane")
    client.storage.levels[FillType.STRAW] = 60000
    local n = #cplane.states
    cspec.updateable:update(1999)
    check(#cplane.states == n, "STRAW-040 a client does not refresh before 2,000 ms")
    cspec.updateable:update(1)
    check(#cplane.states == n + 1 and near(cplane.state, 0.5), "STRAW-040 a client refreshes the plane every 2,000 ms")
    cspec.updateable:update(1500)
    check(#cplane.states == n + 1, "STRAW-040 the client timer starts again after a refresh")

    -- STRAW-041 removing the barn
    local updater = cspec.updateable
    raise(client, "onDelete")
    check(cspec.updateable == nil and not has(g_currentMission.updateables, updater)
        and has(g_currentMission.removedUpdateables, updater),
        "STRAW-041 removing the barn stops the client's straw plane updates")
    check(cplane.deleted and cspec.strawPlane == nil, "STRAW-041 removing the barn deletes the straw plane")
    raise(barn, "onDelete")
    check(plane.deleted and spec.strawPlane == nil, "STRAW-041 the server's straw plane is deleted too")

    -- no straw plane in the XML
    FillPlane.loadResult = false
    local none, nspec = strawBarn({isServer = false})
    FillPlane.loadResult = true
    check(nspec.strawPlane == nil and FILL_PLANES[#FILL_PLANES].deleted, "STRAW-040 a barn without a straw plane gets none")
    raise(none, "onFinalizePlacement")
    check(nspec.updateable == nil, "STRAW-040 without a straw plane a client adds no updater")
    raise(none, "onDelete")
    check(nspec.strawPlane == nil, "STRAW-041 removing a barn without a straw plane is fine")
end

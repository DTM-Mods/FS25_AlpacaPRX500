-- The placeable type alpacaPRX500 (docs/specs/mod.md MOD-008): the five specializations in the modDesc order, and
-- what that order means for the overwritten hourly output step.

check(#SPEC_ORDER == 5 and SPEC_CLASSES.prxRandomCapacity == PRXRandomCapacity
    and SPEC_CLASSES.prxStrawBedding == PRXStrawBedding and SPEC_CLASSES.prxPalletStack == PRXPalletStack
    and SPEC_CLASSES.prxHayBonus == PRXHayBonus and SPEC_CLASSES.prxPalletSize == PRXPalletSize,
    "MOD-008 the runner built the type from the modDesc's five specializations")

-- every prerequisite is met by the DLC's alpaca husbandry (it has all four husbandry specializations)
do
    local ok = true
    for _, name in ipairs(SPEC_ORDER) do
        if not SPEC_CLASSES[name].prerequisitesPresent(PARENT_SPECS) then ok = false end
    end
    check(ok, "MOD-008 the alpaca husbandry meets every specialization's prerequisites")
end

-- the order of the hourly step: hay bonus around the pallet retry around the straw bedding around the game
do
    newGame()
    g_currentMission.animalSystem = newAnimalSystem({}, {})
    local barn = newBarn()
    raise(barn, "onLoad", nil)
    local order = {}
    barn.updatePallets = function(self) table.insert(order, "palletRetry") end
    local storage = barn.storage
    local realSet = storage.setFillLevel
    storage.setFillLevel = function(self, level, ft)
        table.insert(order, "straw")
        realSet(self, level, ft)
    end
    barn["spec_FS25_AlpacaPRX500.prxStrawBedding"].litersPerDay = 240
    barn.spec_husbandryPallets.pendingLiters = {[FillType.ALPACAFLEECE] = 100}
    local hay = barn["spec_FS25_AlpacaPRX500.prxHayBonus"]
    hay.eatenHay, hay.eatenTotal = 10, 10
    CALLS = {}
    local gameIndex
    barn.updateOutput(barn, 1, 1, 1)
    -- straw is taken (straw bedding), then the game's step runs, then the pallet retry; the hay bonus wraps all
    for i, c in ipairs(CALLS) do if c == "game" then gameIndex = i end end
    check(table.concat(order, ",") == "straw,palletRetry", "MOD-008 the straw bedding runs before the pallet retry")
    check(gameIndex == 1 and hay.eatenTotal == 0, "MOD-008 the game's step runs once and the hay bonus wraps it")
    check(near(barn.lastOutput.productionFactor, 1.05 * 1.10),
        "MOD-008 the game's step gets the production factor x hay bonus x straw factor")
end

-- the specializations really are chained in the modDesc order: each later overwrite gets the earlier one as superFunc
do
    local pt = buildPlaceableType()
    local names = {}
    for _, o in ipairs(pt.overwritten) do
        if o.name == "updateOutput" then
            for _, name in ipairs(SPEC_ORDER) do
                if SPEC_CLASSES[name].updateOutput == o.fn then table.insert(names, name) end
            end
        end
    end
    check(table.concat(names, ",") == "prxStrawBedding,prxPalletStack,prxHayBonus",
        "MOD-008 updateOutput is overwritten by the straw bedding, then the pallet retry, then the hay bonus")
end

-- scripts/PRXPalletStack.lua (docs/specs/pallet.md)
local P = PRXPalletStack

check(P.prerequisitesPresent({PlaceableHusbandryPallets}) == true and P.prerequisitesPresent({PlaceableHusbandry}) == false,
    "PALLET-010 prxPalletStack needs PlaceableHusbandryPallets")
do
    local pt = buildPlaceableType()
    check(listenersOf(pt, P) == "onPostLoad,onFinalizePlacement,onDelete" and overwrittenOf(pt, P) == "updateOutput",
        "PALLET-020 listens to onPostLoad, onFinalizePlacement, onDelete and overwrites updateOutput")
end

-- PALLET-010 every spawn place may build up to 4.0 m, each spawner once
do
    newGame()
    local barn = newBarn()
    local shared = newSpawner(6)
    local other = newSpawner(2)
    barn.spec_husbandryPallets.fillTypeIndexToPalletSpawner = {[FillType.ALPACAFLEECE] = shared, [FillType.WOOL] = shared,
        [FillType.MAPCROP] = other}
    -- each spawn place is an empty proxy, so every assignment (not only the first) goes through __newindex
    local seen, stored = {}, {}
    for _, spawner in ipairs({shared, other}) do
        for i in ipairs(spawner.spawnPlaces) do
            spawner.spawnPlaces[i] = setmetatable({}, {
                __index = function(t, k) return stored[t] ~= nil and stored[t][k] or nil end,
                __newindex = function(t, k, v)
                    if k == "maxHeight" then seen[t] = (seen[t] or 0) + 1 end
                    stored[t] = stored[t] or {}
                    stored[t][k] = v
                end})
        end
    end
    raise(barn, "onPostLoad", nil)
    local all, once = true, true
    for _, spawner in ipairs({shared, other}) do
        for _, place in ipairs(spawner.spawnPlaces) do
            if place.maxHeight ~= 4.0 then all = false end
            if seen[place] ~= 1 then once = false end
        end
    end
    check(all, "PALLET-010 every spawn place of every spawner gets maxHeight 4.0")
    check(once, "PALLET-010 a spawner used by two fill types is set once")
    check(P.MAX_HEIGHT >= 2 * 1.8 and P.MAX_HEIGHT < 3 * 1.8, "PALLET-010 4.0 m: room for two 1.8 m pallets, not three")

    local bare = newBarn()
    bare.spec_husbandryPallets = nil
    P.onPostLoad(bare, nil)
    local noMap = newBarn()
    noMap.spec_husbandryPallets.fillTypeIndexToPalletSpawner = nil
    P.onPostLoad(noMap, nil)
    check(bare.spec_husbandryPallets == nil and noMap.spec_husbandryPallets.fillTypeIndexToPalletSpawner == nil,
        "PALLET-010 a barn without pallet spawners is left alone")
end

-- PALLET-020 the server's 5-second check for waiting fleece
do
    newGame()
    local barn = newBarn({isClient = false})
    raise(barn, "onFinalizePlacement")
    local retry = barn.prxPalletRetry
    check(retry ~= nil and has(g_currentMission.updateables, retry), "PALLET-020 placing the barn on the server adds the check")
    local pallets = barn.spec_husbandryPallets
    pallets.pendingLiters = {[FillType.ALPACAFLEECE] = 300}
    retry:update(4999)
    check((barn.updatePalletsCalls or 0) == 0, "PALLET-020 nothing before 5,000 ms")
    retry:update(1)
    check(barn.updatePalletsCalls == 1, "PALLET-020 after 5,000 ms waiting fleece spawns pallets")
    retry:update(4999)
    check(barn.updatePalletsCalls == 1, "PALLET-020 the timer starts again after each check")
    retry:update(1)
    check(barn.updatePalletsCalls == 2, "PALLET-020 it checks again every 5,000 ms")
    pallets.numSpawnsPending = 1
    retry:update(5000)
    check(barn.updatePalletsCalls == 2, "PALLET-020 no spawn while a pallet spawn is pending")
    pallets.numSpawnsPending = 0
    pallets.pendingLiters = {[FillType.ALPACAFLEECE] = 5}
    retry:update(5000)
    check(barn.updatePalletsCalls == 2, "PALLET-020 5 l or less waiting doesn't count")
    pallets.pendingLiters = {[FillType.WOOL] = 0, [FillType.ALPACAFLEECE] = 5.5}
    retry:update(5000)
    check(barn.updatePalletsCalls == 3, "PALLET-020 more than 5 l of some fill type counts")
    pallets.pendingLiters = nil
    retry:update(5000)
    check(barn.updatePalletsCalls == 3, "PALLET-020 nothing waiting, nothing spawned")

    local client = newBarn({isServer = false})
    local before = #g_currentMission.updateables
    raise(client, "onFinalizePlacement")
    check(client.prxPalletRetry == nil, "PALLET-020 clients don't check")

    -- PALLET-022 removing the barn stops the check
    raise(barn, "onDelete")
    check(barn.prxPalletRetry == nil and not has(g_currentMission.updateables, retry)
        and has(g_currentMission.removedUpdateables, retry), "PALLET-022 removing the barn stops the 5-second check")
    raise(client, "onDelete")
    check(client.prxPalletRetry == nil, "PALLET-022 removing a client's barn is fine")
end

-- PALLET-021 the hourly step spawns waiting fleece after the game's step
do
    newGame()
    local barn = newBarn()
    local order = {}
    barn.updatePallets = function(self)
        table.insert(order, "spawn")
        self.updatePalletsCalls = (self.updatePalletsCalls or 0) + 1
    end
    barn.spec_husbandryPallets.pendingLiters = {[FillType.ALPACAFLEECE] = 800, [FillType.WOOL] = 600}
    P.updateOutput(barn, function(self) table.insert(order, "game") end, 1, 1, 1)
    check(table.concat(order, ",") == "game,spawn", "PALLET-021 the server spawns pallets once, after the game's step")
    barn.spec_husbandryPallets.pendingLiters = {[FillType.ALPACAFLEECE] = 5}
    order = {}
    P.updateOutput(barn, function(self) table.insert(order, "game") end, 1, 1, 1)
    check(table.concat(order, ",") == "game", "PALLET-021 5 l or less waiting: no spawn")
    barn.spec_husbandryPallets.pendingLiters = {[FillType.WOOL] = 2, [FillType.ALPACAFLEECE] = 6}
    order = {}
    P.updateOutput(barn, function(self) table.insert(order, "game") end, 1, 1, 1)
    check(table.concat(order, ",") == "game,spawn", "PALLET-021 more than 5 l waiting (6 l): pallets spawn")
    barn.spec_husbandryPallets.pendingLiters = nil
    order = {}
    P.updateOutput(barn, function(self) table.insert(order, "game") end, 1, 1, 1)
    check(table.concat(order, ",") == "game", "PALLET-021 nothing waiting: no spawn")
    local client = newBarn({isServer = false})
    client.spec_husbandryPallets.pendingLiters = {[FillType.ALPACAFLEECE] = 800}
    P.updateOutput(client, function() end, 1, 1, 1)
    check((client.updatePalletsCalls or 0) == 0, "PALLET-021 clients don't spawn")
    local passed
    P.updateOutput(barn, function(self, a, b, c) passed = {a, b, c} end, 0.3, 0.6, 0.9)
    check(passed[1] == 0.3 and passed[2] == 0.6 and passed[3] == 0.9, "PALLET-021 the factors pass to the game unchanged")
end

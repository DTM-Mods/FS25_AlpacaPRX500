-- scripts/PRXRandomCapacity.lua (docs/specs/herd.md)
local SPEC = "spec_FS25_AlpacaPRX500.prxRandomCapacity"
local R = PRXRandomCapacity

-- HERD-001 the prerequisites: the game's husbandry animals specialization
check(R.prerequisitesPresent({PlaceableHusbandry, PlaceableHusbandryAnimals}) == true,
    "HERD-001 prerequisites met with PlaceableHusbandryAnimals")
check(R.prerequisitesPresent({PlaceableHusbandry, PlaceableHusbandryFood}) == false,
    "HERD-001 prerequisites not met without PlaceableHusbandryAnimals")

-- HERD-002 what the specialization registers
do
    local pt = buildPlaceableType()
    check(overwrittenOf(pt, R) == "getMaxNumOfAnimals", "HERD-002 overwrites getMaxNumOfAnimals only")
    check(listenersOf(pt, R) == "onLoad,onReadStream,onWriteStream", "HERD-002 listens to onLoad, onReadStream, onWriteStream")
    local schema = newSchema()
    R.registerSavegameXMLPaths(schema, "placeable.x")
    check(schema.paths["placeable.x#maxNumAnimals"] == XMLValueType.INT, "HERD-002 registers the savegame integer #maxNumAnimals")
end

-- HERD-010 a new barn picks a whole number from 100 to 125
do
    local realRandom = math.random
    local asked
    math.random = function(a, b) asked = {a, b} return realRandom(a, b) end
    newGame()
    local barn = newBarn()
    raise(barn, "onLoad", nil)
    math.random = realRandom
    check(asked ~= nil and asked[1] == 100 and asked[2] == 125, "HERD-010 the pick is math.random(100, 125)")
    local seen, lo, hi = {}, 1000, 0
    for i = 1, 3000 do
        local b = newBarn()
        raise(b, "onLoad", nil)
        local v = b[SPEC].maxNumAnimals
        seen[v] = true
        lo, hi = math.min(lo, v), math.max(hi, v)
        if v ~= math.floor(v) then lo = -1 end
    end
    check(lo == 100 and hi == 125, "HERD-010 picks range from 100 to 125, both included (got " .. lo .. ".." .. hi .. ")")
    local n = 0
    for _ in pairs(seen) do n = n + 1 end
    check(n == 26, "HERD-010 every whole number from 100 to 125 can be picked")
end

-- HERD-011 the maximum number of animals is the pick; without one, the game's value
do
    newGame()
    local barn = newBarn()
    raise(barn, "onLoad", nil)
    barn[SPEC].maxNumAnimals = 117
    check(barn:getMaxNumOfAnimals() == 117, "HERD-011 getMaxNumOfAnimals returns the picked capacity")
    barn[SPEC].maxNumAnimals = nil
    barn.gameMaxNumAnimals = 100
    check(barn:getMaxNumOfAnimals() == 100, "HERD-011 without a pick the game's own value counts")
    barn[SPEC] = nil
    check(barn:getMaxNumOfAnimals() == 100, "HERD-011 without the specialization table the game's own value counts")
end

-- HERD-012 loading the barn applies the alpaca food rules before picking
do
    newGame()
    local applied = 0
    local realApply = PRXAlpacaFood.apply
    local pickedBefore
    PRXAlpacaFood.apply = function() applied = applied + 1 end
    local realRandom = math.random
    math.random = function(a, b) pickedBefore = applied return 110 end
    local barn = newBarn()
    R.onLoad(barn, nil)
    math.random = realRandom
    PRXAlpacaFood.apply = realApply
    check(applied == 1 and pickedBefore == 1, "HERD-012 onLoad applies the food rules once, before the pick")
end

-- HERD-020 savegame
do
    newGame()
    local barn = newBarn()
    raise(barn, "onLoad", nil)
    barn[SPEC].maxNumAnimals = 112
    local xml = newXML()
    R.saveToXMLFile(barn, xml, "key", {})
    check(xml.written["key#maxNumAnimals"] == 112, "HERD-020 the capacity is saved as key#maxNumAnimals")

    local loaded = newBarn()
    raise(loaded, "onLoad", nil)
    R.loadFromXMLFile(loaded, newXML({["key#maxNumAnimals"] = 121}), "key")
    check(loaded[SPEC].maxNumAnimals == 121, "HERD-020 a loaded value replaces the random pick")
    R.loadFromXMLFile(loaded, newXML({["key#maxNumAnimals"] = 0}), "key")
    check(loaded[SPEC].maxNumAnimals == 1, "HERD-020 a value below 1 loads as 1")
    R.loadFromXMLFile(loaded, newXML({["key#maxNumAnimals"] = -5}), "key")
    check(loaded[SPEC].maxNumAnimals == 1, "HERD-020 a negative value loads as 1")
    loaded[SPEC].maxNumAnimals = 108
    R.loadFromXMLFile(loaded, newXML({}), "key")
    check(loaded[SPEC].maxNumAnimals == 108, "HERD-020 a savegame without the value keeps the pick")
end

-- HERD-021 multiplayer stream
do
    newGame()
    local server = newBarn()
    raise(server, "onLoad", nil)
    server[SPEC].maxNumAnimals = 119
    local stream = newStream()
    raise(server, "onWriteStream", stream, newConnection(false))
    check(stream.items[1].kind == "uint16" and stream.items[1].value == 119,
        "HERD-021 the barn's stream starts with the capacity as one UInt16")
    local own = newStream()
    R.onWriteStream(server, own, newConnection(false))
    check(#own.items == 1 and own.items[1].kind == "uint16", "HERD-021 the capacity is the only value HERD writes")
    local client = newBarn({isServer = false})
    raise(client, "onLoad", nil)
    client[SPEC].maxNumAnimals = 101
    raise(client, "onReadStream", stream, newConnection(true))
    check(client[SPEC].maxNumAnimals == 119 and client:getMaxNumOfAnimals() == 119,
        "HERD-021 a joining player uses the server's capacity instead of its own pick")
end

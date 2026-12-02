-- A small stand-in for the FS25 engine, enough to load the mod's real scripts offline (tests/test_scripts.py).
-- Every scenario file gets a fresh Lua state: these stubs, then the shipped scripts in the modDesc order, then the
-- scenario. The stubs record what the scripts log, draw, send and register, so the scenarios can check it.

g_currentModName = "FS25_AlpacaPRX500"
MOD_DIR = "C:/mods/FS25_AlpacaPRX500/"

FAILED = {}
CHECKS = 0
function check(ok, msg)
    CHECKS = CHECKS + 1
    if not ok then
        table.insert(FAILED, msg)
    end
end
function near(a, b, tol)
    return type(a) == "number" and type(b) == "number" and math.abs(a - b) <= (tol or 1e-9)
end

-- GIANTS' additions to the standard library
function math.clamp(v, lo, hi)
    if v < lo then return lo end
    if v > hi then return hi end
    return v
end
MathUtil = {
    round = function(v, decimals)
        local m = 10 ^ (decimals or 0)
        return math.floor(v * m + 0.5) / m
    end,
    vector2Length = function(x, z) return math.sqrt(x * x + z * z) end,
    vector3Length = function(x, y, z) return math.sqrt(x * x + y * y + z * z) end,
}

-- logging -------------------------------------------------------------------------------------------------------
LOG = {}
local function log(kind, fmt, ...)
    table.insert(LOG, {kind = kind, text = string.format(fmt, ...)})
end
Logging = {
    info = function(fmt, ...) log("info", fmt, ...) end,
    warning = function(fmt, ...) log("warning", fmt, ...) end,
    xmlError = function(xmlFile, fmt, ...) log("xmlError", fmt, ...) end,
}
function logged(kind, text)
    local n = 0
    for _, e in ipairs(LOG) do
        if e.kind == kind and (text == nil or e.text == text) then
            n = n + 1
        end
    end
    return n
end

-- classes and events --------------------------------------------------------------------------------------------
function Class(members, baseClass)
    local mt = {__index = members}
    if baseClass ~= nil then
        setmetatable(members, {__index = baseClass})
    end
    return mt
end
EVENT_CLASSES = {}
function InitEventClass(cls, name)
    EVENT_CLASSES[name] = cls
end
Event = {}
function Event.new(mt)
    return setmetatable({}, mt)
end

MOD_EVENT_LISTENERS = {}
function addModEventListener(listener)
    table.insert(MOD_EVENT_LISTENERS, listener)
end

Utils = {
    getFilename = function(name, baseDir)
        return (baseDir or "") .. name
    end,
    overwrittenFunction = function(oldFunc, newFunc)
        return function(self, ...)
            return newFunc(self, oldFunc, ...)
        end
    end,
}

-- the game's husbandry fence loading, wrapped by PRXAlpacaFence.lua
FENCE_LOADS = {}
PlaceableHusbandryFence = {}
function PlaceableHusbandryFence.onLoad(self, savegame)
    table.insert(FENCE_LOADS, {baseDirectory = self.baseDirectory, savegame = savegame})
    return "fence loaded"
end

-- specializations -----------------------------------------------------------------------------------------------
PlaceableHusbandry = {name = "PlaceableHusbandry"}
PlaceableHusbandryAnimals = {name = "PlaceableHusbandryAnimals"}
PlaceableHusbandryFood = {name = "PlaceableHusbandryFood"}
PlaceableHusbandryPallets = {name = "PlaceableHusbandryPallets"}

SpecializationUtil = {
    hasSpecialization = function(spec, list)
        for _, s in ipairs(list) do
            if s == spec then return true end
        end
        return false
    end,
    registerEventListener = function(pt, name, spec)
        table.insert(pt.listeners, {name = name, spec = spec})
    end,
    registerFunction = function(pt, name, fn)
        pt.functions[name] = fn
        pt.registered[name] = fn
    end,
    -- like the game: a later registration wraps the earlier function (Utils.overwrittenFunction)
    registerOverwrittenFunction = function(pt, name, fn)
        table.insert(pt.overwritten, {name = name, fn = fn})
        pt.functions[name] = Utils.overwrittenFunction(pt.functions[name], fn)
    end,
}

XMLValueType = {INT = "INT", BOOL = "BOOL", NODE_INDEX = "NODE_INDEX"}
function newSchema()
    local schema = {paths = {}, types = {}}
    function schema:setXMLSpecializationType(name)
        table.insert(self.types, name or "")
    end
    function schema:register(valueType, path, description)
        self.paths[path] = valueType
    end
    return schema
end

-- the straw plane
FILL_PLANES = {}
FillPlane = {
    registeredPaths = {},
    loadResult = true,
}
function FillPlane.registerXMLPaths(schema, basePath)
    table.insert(FillPlane.registeredPaths, basePath)
end
function FillPlane.new()
    local plane = {states = {}, deleted = false}
    function plane:load(components, xmlFile, key, i3dMappings)
        self.key = key
        return FillPlane.loadResult
    end
    function plane:setState(state)
        table.insert(self.states, state)
        self.state = state
    end
    function plane:delete()
        self.deleted = true
    end
    table.insert(FILL_PLANES, plane)
    return plane
end

-- fill types ----------------------------------------------------------------------------------------------------
FillType = {GRASS_WINDROW = 1, DRYGRASS_WINDROW = 2, STRAW = 3, ALPACAFLEECE = 4, ALFALFA_WINDROW = 5,
    DRYALFALFA_WINDROW = 6, CLOVER_WINDROW = 7, DRYCLOVER_WINDROW = 8, SILAGE = 9, WOOL = 10, MAPCROP = 11}
FILLTYPE_NAMES = {}
for name, index in pairs(FillType) do
    FILLTYPE_NAMES[index] = name
end
PALLET_FILENAMES = {[FillType.ALPACAFLEECE] = "$pdlcdir$beansAndAlpacasPack/objects/pallets/alpacaFleecePallet.xml"}
g_fillTypeManager = {
    getFillTypeNameByIndex = function(self, index) return FILLTYPE_NAMES[index] end,
    getFillTypeByIndex = function(self, index)
        if FILLTYPE_NAMES[index] == nil then
            return nil
        end
        return {index = index, name = FILLTYPE_NAMES[index], palletFilename = PALLET_FILENAMES[index]}
    end,
}

-- texts ---------------------------------------------------------------------------------------------------------
TEXTS = {}    -- key -> text; filled from the mod's English l10n file by the runner
TEXT_ENV = {}
g_i18n = {
    hasText = function(self, key, env)
        table.insert(TEXT_ENV, env)
        return TEXTS[key] ~= nil
    end,
    getText = function(self, key, env)
        table.insert(TEXT_ENV, env)
        return TEXTS[key] or ("Missing '" .. key .. "'")
    end,
    -- English number format: 1,234.5
    formatNumber = function(self, number, precision)
        local s = string.format("%." .. (precision or 0) .. "f", number)
        local int, frac = s:match("^(-?%d+)(.*)$")
        int = int:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^(-?),", "%1")
        return int .. frac
    end,
}

-- network -------------------------------------------------------------------------------------------------------
function newStream()
    return {items = {}, pos = 0}
end
local function put(stream, kind, value)
    table.insert(stream.items, {kind = kind, value = value})
end
local function take(stream, kind)
    stream.pos = stream.pos + 1
    local item = stream.items[stream.pos]
    if item == nil or item.kind ~= kind then
        error("stream read " .. kind .. " but found " .. tostring(item and item.kind))
    end
    return item.value
end
function streamWriteUInt16(s, v) put(s, "uint16", v) end
function streamReadUInt16(s) return take(s, "uint16") end
function streamWriteBool(s, v) put(s, "bool", v) end
function streamReadBool(s) return take(s, "bool") end
NODE_OBJECTS = {}
NetworkUtil = {
    writeNodeObject = function(s, object) put(s, "nodeObject", object) end,
    readNodeObject = function(s) return take(s, "nodeObject") end,
}

-- input, dialogs, player ----------------------------------------------------------------------------------------
InputAction = {ACTIVATE_OBJECT = "ACTIVATE_OBJECT", ACTIVATE_HANDTOOL = "ACTIVATE_HANDTOOL"}
GS_PRIO_VERY_HIGH = 4
ACTION_EVENTS = {}
g_inputBinding = {
    registerActionEvent = function(self, action, target, callback, up, down, always, start)
        local id = "event" .. (#ACTION_EVENTS + 1)
        table.insert(ACTION_EVENTS, {id = id, action = action, target = target, callback = callback, up = up,
            down = down, always = always, start = start, removed = false})
        return true, id
    end,
    setActionEventTextPriority = function(self, id, prio) ACTION_EVENTS[#ACTION_EVENTS].prio = prio end,
    setActionEventTextVisibility = function(self, id, visible) ACTION_EVENTS[#ACTION_EVENTS].visible = visible end,
    setActionEventText = function(self, id, text)
        for _, e in ipairs(ACTION_EVENTS) do
            if e.id == id then e.text = text end
        end
    end,
    removeActionEventsByTarget = function(self, target)
        for _, e in ipairs(ACTION_EVENTS) do
            if e.target == target then e.removed = true end
        end
    end,
}
DIALOGS = {}
OptionDialog = {
    show = function(callback, title, text, options)
        table.insert(DIALOGS, {callback = callback, title = title, text = text, options = options})
    end,
}

function newPlayer(x, y, z)
    local player = {x = x, y = y, z = z, inVehicle = false}
    function player:getPosition() return self.x, self.y, self.z end
    function player:getIsInVehicle() return self.inVehicle end
    return player
end

NODE_POSITIONS = {}
function getWorldTranslation(node)
    local p = NODE_POSITIONS[node]
    return p[1], p[2], p[3]
end

FILES = {}
function fileExists(path)
    return FILES[path] == true
end

-- the mission ---------------------------------------------------------------------------------------------------
function newMission()
    local mission = {updateables = {}, removedUpdateables = {}, environment = {timeAdjustment = 1}}
    function mission:addUpdateable(u) table.insert(self.updateables, u) end
    function mission:removeUpdateable(u)
        table.insert(self.removedUpdateables, u)
        for i, v in ipairs(self.updateables) do
            if v == u then table.remove(self.updateables, i) return end
        end
    end
    mission.activatableObjectsSystem = {list = {}, added = 0, removed = 0}
    function mission.activatableObjectsSystem:addActivatable(a)
        self.added = self.added + 1
        self.list[a] = true
    end
    function mission.activatableObjectsSystem:removeActivatable(a)
        self.removed = self.removed + 1
        self.list[a] = nil
    end
    return mission
end
function tick(mission, dt)
    local list = {}
    for _, u in ipairs(mission.updateables) do table.insert(list, u) end
    for _, u in ipairs(list) do u:update(dt) end
end

-- the server and client connections
SENT = {}
function newServer()
    local server = {}
    function server:broadcastEvent(event, sendLocal, ignoreConnection, object)
        table.insert(SENT, {how = "broadcast", event = event, sendLocal = sendLocal, ignore = ignoreConnection,
            object = object})
    end
    return server
end
function newClient()
    local connection = {}
    function connection:sendEvent(event) table.insert(SENT, {how = "toServer", event = event}) end
    return {getServerConnection = function(self) return connection end}
end
function newConnection(isServer)
    return {getIsServer = function(self) return isServer end}
end

-- the XML file of a placeable or a savegame ---------------------------------------------------------------------
function newXML(values)
    local xml = {values = values or {}, written = {}, asked = {}}
    function xml:getValue(path, default, components, i3dMappings)
        table.insert(self.asked, {path = path, components = components, i3dMappings = i3dMappings})
        local v = self.values[path]
        if v == nil then return default end
        return v
    end
    function xml:setValue(path, value)
        self.written[path] = value
        self.values[path] = value
    end
    return xml
end

-- the alpaca barn: a placeable built from the mod's placeable type ----------------------------------------------
-- The specialization tables in the modDesc order (set by the runner after loading the scripts).
SPEC_ORDER = {"prxRandomCapacity", "prxStrawBedding", "prxPalletStack", "prxHayBonus", "prxPalletSize"}
SPEC_CLASSES = {}
PARENT_SPECS = {PlaceableHusbandry, PlaceableHusbandryAnimals, PlaceableHusbandryFood, PlaceableHusbandryPallets}

-- the game's own functions the mod overwrites (the bottom of each chain); they record that they ran
CALLS = {}
function baseFunctions()
    return {
        getMaxNumOfAnimals = function(self) return self.gameMaxNumAnimals end,
        updateOutput = function(self, foodFactor, productionFactor, globalProductionFactor)
            table.insert(CALLS, "game")
            self.lastOutput = {foodFactor = foodFactor, productionFactor = productionFactor,
                globalProductionFactor = globalProductionFactor}
        end,
        removeFood = function(self, amount, fillTypeIndex)
            return self.removeFoodResult or amount
        end,
        getFoodInfos = function(self) return self.foodInfos or {} end,
        getConditionInfos = function(self) return self.conditionInfos or {} end,
        getHusbandryCapacity = function(self, fillTypeIndex) return self.strawCapacity end,
        getHusbandryFillLevel = function(self, fillTypeIndex)
            if self.storage ~= nil then return self.storage:getFillLevel(fillTypeIndex) end
            return self.strawLevel
        end,
        updatePallets = function(self) self.updatePalletsCalls = (self.updatePalletsCalls or 0) + 1 end,
        getIsSynchronized = function(self) return self.synchronized ~= false end,
    }
end

function buildPlaceableType()
    local pt = {functions = baseFunctions(), listeners = {}, overwritten = {}, registered = {}}
    local all = {}
    for _, s in ipairs(PARENT_SPECS) do table.insert(all, s) end
    for _, name in ipairs(SPEC_ORDER) do table.insert(all, SPEC_CLASSES[name]) end
    for _, name in ipairs(SPEC_ORDER) do
        local cls = SPEC_CLASSES[name]
        if cls.registerFunctions ~= nil then cls.registerFunctions(pt) end
    end
    for _, name in ipairs(SPEC_ORDER) do
        local cls = SPEC_CLASSES[name]
        if cls.registerOverwrittenFunctions ~= nil then cls.registerOverwrittenFunctions(pt) end
    end
    for _, name in ipairs(SPEC_ORDER) do
        local cls = SPEC_CLASSES[name]
        if cls.registerEventListeners ~= nil then cls.registerEventListeners(pt) end
    end
    return pt
end

-- the barn's storage (straw)
function newStorage(level)
    local storage = {levels = {[FillType.STRAW] = level}, sets = {}}
    function storage:getFillLevel(fillTypeIndex) return self.levels[fillTypeIndex] end
    function storage:setFillLevel(level, fillTypeIndex)
        table.insert(self.sets, {level = level, fillType = fillTypeIndex})
        self.levels[fillTypeIndex] = level
    end
    return storage
end

-- a pallet spawner that records which pallet it was pointed at
function newSpawner(places)
    local spawner = {spawnPlaces = {}, loaded = {}}
    for i = 1, (places or 6) do
        table.insert(spawner.spawnPlaces, {index = i})
    end
    function spawner:loadPalletFromFilename(filename, fillTypeIndex)
        table.insert(self.loaded, {filename = filename, fillType = fillTypeIndex})
    end
    return spawner
end

-- opts: isServer, isClient, xmlValues, customEnvironment
function newBarn(opts)
    opts = opts or {}
    local pt = buildPlaceableType()
    local barn = {
        customEnvironment = opts.customEnvironment or g_currentModName,
        baseDirectory = MOD_DIR,
        isServer = opts.isServer ~= false,
        isClient = opts.isClient ~= false,
        components = {"component1"},
        i3dMappings = {controlBox = "controlBoxNode"},
        xmlFile = newXML(opts.xmlValues or {["placeable.prxPalletSize#cabinetNode"] = "cabinet"}),
        gameMaxNumAnimals = 100,
        strawCapacity = 120000,
        strawLevel = 120000,
        placeableType = pt,
    }
    for name, fn in pairs(pt.functions) do
        barn[name] = fn
    end
    for _, name in ipairs(SPEC_ORDER) do
        barn["spec_" .. g_currentModName .. "." .. name] = {}
    end
    local spawner = newSpawner(6)
    barn.spec_husbandryPallets = {
        fillTypeIndexToPalletSpawner = {[FillType.ALPACAFLEECE] = spawner},
        pendingLiters = {},
        numSpawnsPending = 0,
    }
    barn.spawner = spawner
    barn.storage = newStorage(barn.strawLevel)
    barn.spec_husbandry = {storage = barn.storage}
    return barn
end

function raise(barn, eventName, ...)
    for _, l in ipairs(barn.placeableType.listeners) do
        if l.name == eventName then
            l.spec[eventName](barn, ...)
        end
    end
end

function listenersOf(pt, cls)
    local names = {}
    for _, l in ipairs(pt.listeners) do
        if l.spec == cls then table.insert(names, l.name) end
    end
    return table.concat(names, ",")
end
function overwrittenOf(pt, cls)
    local names = {}
    for _, o in ipairs(pt.overwritten) do
        for k, v in pairs(cls) do
            if v == o.fn then table.insert(names, o.name) end
        end
    end
    table.sort(names)
    return table.concat(names, ",")
end

-- the animal and food systems -----------------------------------------------------------------------------------
function newCurve(perAge)
    local curve = {asked = {}}
    function curve:get(age)
        table.insert(self.asked, age)
        return perAge(age)
    end
    return curve
end

-- types: name -> {typeIndex, subTypes = {indexes}}; subTypes: index -> subType
function newAnimalSystem(types, subTypes)
    local system = {types = types or {}, subTypes = subTypes or {}, subTypeLookups = 0}
    function system:getTypeByName(name) return self.types[name] end
    function system:getSubTypeByIndex(index)
        self.subTypeLookups = self.subTypeLookups + 1
        return self.subTypes[index]
    end
    return system
end
function newFoodSystem(foods)
    local system = {foods = foods}
    function system:getAnimalFood(typeIndex) return self.foods[typeIndex] end
    return system
end
function group(title, weight, fillTypes)
    return {title = title, productionWeight = weight, fillTypes = fillTypes}
end
function has(list, value)
    for _, v in pairs(list) do
        if v == value then return true end
    end
    return false
end
function count(list, value)
    local n = 0
    for _, v in pairs(list) do
        if v == value then n = n + 1 end
    end
    return n
end

function newCluster(age, numAnimals)
    return {getAge = function(self) return age end, getNumAnimals = function(self) return numAnimals end}
end

-- a fresh game: mission, server or client, no player
function newGame(opts)
    opts = opts or {}
    g_currentMission = newMission()
    g_server = newServer()
    if opts.client then
        g_server = nil
    end
    g_client = newClient()
    g_localPlayer = nil
    g_time = 100000
    LOG, SENT, DIALOGS, ACTION_EVENTS, CALLS = {}, {}, {}, {}, {}
    NODE_POSITIONS = {cabinet = {10, 0, 20}}
    return g_currentMission
end
newGame()

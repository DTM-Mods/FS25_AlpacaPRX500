-- scripts/PRXPalletSize.lua (docs/specs/switch.md)
local P = PRXPalletSize
local SPEC = "spec_FS25_AlpacaPRX500.prxPalletSize"
local OWN = MOD_DIR .. "placeables/alpacaPRX500/fleecePallet5000.xml"
local DLC = PALLET_FILENAMES[FillType.ALPACAFLEECE]

local function switchBarn(opts)
    newGame(opts)
    local barn = newBarn(opts)
    raise(barn, "onLoad", nil)
    return barn, barn[SPEC]
end
local function lastLoaded(barn)
    local l = barn.spawner.loaded
    return l[#l] and l[#l].filename
end

-- SWITCH-001 the specialization
do
    check(P.prerequisitesPresent({PlaceableHusbandryPallets}) == true and P.prerequisitesPresent({PlaceableHusbandry}) == false,
        "SWITCH-001 prxPalletSize needs PlaceableHusbandryPallets")
    local pt = buildPlaceableType()
    check(pt.registered.prxSetPalletSize == P.setPalletSize, "SWITCH-001 adds the barn function prxSetPalletSize")
    check(listenersOf(pt, P) == "onLoad,onPostLoad,onDelete,onReadStream,onWriteStream",
        "SWITCH-001 listens to onLoad, onPostLoad, onDelete, onReadStream and onWriteStream")
    local schema = newSchema()
    P.registerXMLPaths(schema, "placeable")
    check(schema.paths["placeable.prxPalletSize#cabinetNode"] == XMLValueType.NODE_INDEX,
        "SWITCH-001 registers placeable.prxPalletSize#cabinetNode (a node)")
    local save = newSchema()
    P.registerSavegameXMLPaths(save, "key")
    check(save.paths["key#big"] == XMLValueType.BOOL, "SWITCH-001 registers the savegame value #big (a bool)")
end

-- SWITCH-003 a new barn makes 5,000 l pallets
do
    local barn, spec = switchBarn()
    check(spec.big == true, "SWITCH-003 a new barn is set to 5,000 l")
    raise(barn, "onPostLoad", nil)
    check(lastLoaded(barn) == OWN, "SWITCH-003 a new barn's spawner gets the 5,000 l pallet")
    local asked = barn.xmlFile.asked[#barn.xmlFile.asked]
    check(asked.path == "placeable.prxPalletSize#cabinetNode" and asked.components == barn.components
        and asked.i3dMappings == barn.i3dMappings, "SWITCH-002 the cabinet node is read from placeable.prxPalletSize#cabinetNode")
end

-- SWITCH-010 / SWITCH-011 which pallet the spawners load
do
    local barn, spec = switchBarn()
    local wool = newSpawner(1)
    local unknown = newSpawner(1)
    barn.spec_husbandryPallets.fillTypeIndexToPalletSpawner[FillType.WOOL] = wool
    barn.spec_husbandryPallets.fillTypeIndexToPalletSpawner[99] = unknown
    raise(barn, "onPostLoad", nil)
    check(lastLoaded(barn) == OWN and barn.spawner.loaded[1].fillType == FillType.ALPACAFLEECE,
        "SWITCH-010 with 5,000 l the spawner loads fleecePallet5000.xml from the mod's folder for its fill type")
    check(#wool.loaded == 1 and wool.loaded[1].filename == OWN and #unknown.loaded == 1,
        "SWITCH-010 with 5,000 l every pallet spawner of the barn loads the mod's pallet")
    local n = #barn.spawner.loaded
    barn:prxSetPalletSize(false)
    check(#barn.spawner.loaded == n + 1 and lastLoaded(barn) == DLC,
        "SWITCH-010 with 2,000 l the spawner loads its fill type's own pallet (the DLC's)")
    check(#wool.loaded == 1 and #unknown.loaded == 1,
        "SWITCH-010 a fill type without its own pallet keeps the pallet it has")
    check(#barn.spawner.loaded == n + 1, "SWITCH-011 a change applies the choice")

    -- a savegame value is applied when read
    local loaded = switchBarn()
    raise(loaded, "onPostLoad", nil)
    local before = #loaded.spawner.loaded
    P.loadFromXMLFile(loaded, newXML({["key#big"] = false}), "key")
    check(#loaded.spawner.loaded == before + 1 and lastLoaded(loaded) == DLC, "SWITCH-011 a savegame value is applied when read")
    P.loadFromXMLFile(loaded, newXML({}), "key")
    check(#loaded.spawner.loaded == before + 1, "SWITCH-011 no savegame value: nothing applied again")
    -- no spawners
    local bare = switchBarn()
    bare.spec_husbandryPallets = nil
    raise(bare, "onPostLoad", nil)
    bare:prxSetPalletSize(false)
    local noMap = switchBarn()
    noMap.spec_husbandryPallets.fillTypeIndexToPalletSpawner = nil
    raise(noMap, "onPostLoad", nil)
    check(bare[SPEC].big == false and #noMap.spawner.loaded == 0, "SWITCH-011 a barn without pallet spawners is left alone")
end

-- SWITCH-020 the range check on a player's game
do
    local barn, spec = switchBarn()
    local system = g_currentMission.activatableObjectsSystem
    check(spec.updateable ~= nil and has(g_currentMission.updateables, spec.updateable) and spec.activatable ~= nil,
        "SWITCH-020 a player's game adds the range check and the prompt")
    g_localPlayer = newPlayer(11.9, 50, 20)   -- 1.9 m away flat, far below: height doesn't count
    spec.updateable:update(249)
    check(system.added == 0, "SWITCH-020 the range is checked every 250 ms, not before")
    spec.updateable:update(1)
    check(system.added == 1 and system.list[spec.activatable], "SWITCH-020 within 2.0 m (flat) shows the prompt")
    spec.updateable:update(250)
    check(system.added == 1, "SWITCH-020 staying in range adds the prompt only once")
    g_localPlayer.x = 12.0   -- exactly 2.0 m: out
    spec.updateable:update(250)
    check(system.removed == 1 and not system.list[spec.activatable], "SWITCH-020 at 2.0 m or more the prompt goes away")
    g_localPlayer.x, g_localPlayer.z = 10, 21.5
    spec.updateable:update(250)
    check(system.added == 2, "SWITCH-020 walking back into range shows it again")
    g_localPlayer.inVehicle = true
    spec.updateable:update(250)
    check(system.removed == 2, "SWITCH-020 getting into a vehicle removes the prompt")
    g_localPlayer.inVehicle = false
    spec.updateable:update(250)
    g_localPlayer = nil
    spec.updateable:update(250)
    check(system.removed == 3, "SWITCH-020 no local player: no prompt")

    -- a dedicated server has no prompt
    local server, sspec = switchBarn({isClient = false})
    check(sspec.updateable == nil and sspec.activatable == nil and #g_currentMission.updateables == 0,
        "SWITCH-020 a dedicated server adds no range check")
    -- no cabinet node
    local none, nspec = switchBarn({xmlValues = {}})
    check(nspec.cabinetNode == nil and nspec.activatable == nil and nspec.updateable == nil,
        "SWITCH-020 a barn without the cabinet node shows no prompt")
end

-- SWITCH-021 the prompt text
do
    local barn, spec = switchBarn()
    g_localPlayer = newPlayer(10, 0, 20)
    spec.updateable:update(250)
    check(spec.activatable.activateText == "Fleece pallet size (now 5,000 l)", "SWITCH-021 the prompt reads 'Fleece pallet size (now 5,000 l)'")
    barn:prxSetPalletSize(false)
    check(spec.activatable.activateText == "Fleece pallet size (now 2,000 l)", "SWITCH-021 after a change it reads '(now 2,000 l)'")
    check(has(TEXT_ENV, "FS25_AlpacaPRX500"), "SWITCH-021 the texts are the mod's own (its environment)")
    local saved = TEXTS
    TEXTS = {prx_palletSizePrompt = "Taille (%s)", prx_pallet5000 = "5 000 l", prx_pallet2000 = "2 000 l"}
    barn:prxSetPalletSize(true)
    check(spec.activatable.activateText == "Taille (5 000 l)", "SWITCH-021 the prompt is in the player's language")
    TEXTS = {}
    barn:prxSetPalletSize(false)
    check(spec.activatable.activateText == "Fleece pallet size (now 2,000 l)", "SWITCH-021 without the mod's texts it falls back to English")
    TEXTS = saved
end

-- SWITCH-022 the key
do
    local barn, spec = switchBarn()
    local a = spec.activatable
    a:registerCustomInput("PLAYER")
    local e = ACTION_EVENTS[1]
    check(#ACTION_EVENTS == 1 and e.action == "ACTIVATE_OBJECT" and e.target == a and e.callback == a.onInputToggle,
        "SWITCH-022 the prompt registers the game's ACTIVATE_OBJECT action")
    check(e.up == false and e.down == true and e.always == false and e.start == true,
        "SWITCH-022 on key press, once (not on release, not while held)")
    check(e.prio == GS_PRIO_VERY_HIGH and e.visible == true and e.text == "Fleece pallet size (now 5,000 l)",
        "SWITCH-022 shown with very high priority and the prompt text")
    a:removeCustomInput("PLAYER")
    check(e.removed and a.actionEventId == nil, "SWITCH-022 leaving the prompt removes the key")
end

-- SWITCH-023 active on foot, distance to 1 m above the cabinet
do
    local barn, spec = switchBarn()
    local a = spec.activatable
    g_localPlayer = newPlayer(0, 0, 0)
    check(a:getIsActivatable() == true, "SWITCH-023 active while the player is on foot")
    g_localPlayer.inVehicle = true
    check(a:getIsActivatable() == false, "SWITCH-023 not active in a vehicle")
    g_localPlayer = nil
    check(a:getIsActivatable() == false, "SWITCH-023 not active without a player")
    check(near(a:getDistance(10, 1, 20), 0) and near(a:getDistance(13, 5, 20), 5),
        "SWITCH-023 the distance is measured to a point 1 m above the cabinet")
    spec.cabinetNode = nil
    check(a:getDistance(10, 1, 20) == math.huge, "SWITCH-023 without the cabinet the distance is infinite")
end

-- SWITCH-024 the dialog
do
    local barn, spec = switchBarn()
    local a = spec.activatable
    a:registerCustomInput("PLAYER")
    a:onInputToggle()
    local d = DIALOGS[1]
    check(#DIALOGS == 1 and d.title == "Fleece pallet size", "SWITCH-024 the key opens the option dialog 'Fleece pallet size'")
    check(d.text == "Now: 5,000 l. New fleece pallets spawn at the size you choose.", "SWITCH-024 the dialog text names the current size")
    check(#d.options == 2 and d.options[1] == "2,000 l" and d.options[2] == "5,000 l", "SWITCH-024 the options are 2,000 l, then 5,000 l")
    d.callback(1)
    check(spec.big == false and a.activateText == "Fleece pallet size (now 2,000 l)"
        and ACTION_EVENTS[1].text == "Fleece pallet size (now 2,000 l)", "SWITCH-024 choosing 2,000 l sets it and updates the prompt")
    d.callback(2)
    check(spec.big == true and ACTION_EVENTS[1].text == "Fleece pallet size (now 5,000 l)", "SWITCH-024 choosing 5,000 l sets it")
    local sent = #SENT
    d.callback(nil)
    d.callback(0)
    d.callback(3)
    check(spec.big == true and #SENT == sent, "SWITCH-024 closing the dialog changes nothing")
end

-- SWITCH-025 one press, one dialog
do
    local barn, spec = switchBarn()
    local a = spec.activatable
    g_time = 5000
    a:run()
    g_time = 5599
    a:run()
    check(#DIALOGS == 1, "SWITCH-025 a second press within 600 ms is ignored")
    g_time = 5600
    a:run()
    check(#DIALOGS == 2, "SWITCH-025 a press 600 ms later opens the dialog again")
end

-- SWITCH-026 choosing the current size
do
    local barn, spec = switchBarn()
    raise(barn, "onPostLoad", nil)
    local n = #barn.spawner.loaded
    barn:prxSetPalletSize(true)
    check(#barn.spawner.loaded == n and #SENT == 0, "SWITCH-026 choosing the size the barn already has changes and sends nothing")
end

-- SWITCH-027 removing the barn
do
    local barn, spec = switchBarn()
    local u, a = spec.updateable, spec.activatable
    g_localPlayer = newPlayer(10, 0, 20)
    u:update(250)
    raise(barn, "onDelete")
    check(spec.updateable == nil and not has(g_currentMission.updateables, u) and has(g_currentMission.removedUpdateables, u),
        "SWITCH-027 removing the barn stops the range check")
    check(not g_currentMission.activatableObjectsSystem.list[a], "SWITCH-027 removing the barn removes the prompt")
    local server = switchBarn({isClient = false})
    raise(server, "onDelete")
    check(server[SPEC].updateable == nil and server[SPEC].activatable == nil, "SWITCH-027 removing a server's barn is fine")
end

-- SWITCH-030 savegame
do
    local barn, spec = switchBarn()
    local xml = newXML()
    P.saveToXMLFile(barn, xml, "key", {})
    check(xml.written["key#big"] == true, "SWITCH-030 the size is saved as key#big (true = 5,000 l)")
    spec.big = false
    P.saveToXMLFile(barn, xml, "key", {})
    check(xml.written["key#big"] == false, "SWITCH-030 2,000 l is saved as false")
    local loaded, lspec = switchBarn()
    P.loadFromXMLFile(loaded, newXML({["key#big"] = false}), "key")
    check(lspec.big == false, "SWITCH-030 a loaded value replaces the default")
    local old, ospec = switchBarn()
    P.loadFromXMLFile(old, newXML({}), "key")
    check(ospec.big == true, "SWITCH-030 a savegame without the value keeps 5,000 l")
end

-- SWITCH-031 the barn's stream
do
    local barn, spec = switchBarn()
    spec.big = false
    local stream = newStream()
    P.onWriteStream(barn, stream, newConnection(false))
    check(#stream.items == 1 and stream.items[1].kind == "bool" and stream.items[1].value == false,
        "SWITCH-031 the size is written to the barn's stream as one bool")
    local client, cspec = switchBarn({isServer = false})
    P.onReadStream(client, stream, newConnection(true))
    check(cspec.big == false, "SWITCH-031 a joining player reads the size from the stream")
end

-- SWITCH-032 who sends what
do
    local barn = switchBarn()
    barn:prxSetPalletSize(false)
    local s = SENT[1]
    check(#SENT == 1 and s.how == "broadcast" and getmetatable(s.event).__index == PRXPalletSizeEvent
        and s.event.placeable == barn and s.event.big == false and s.object == barn and s.ignore == nil,
        "SWITCH-032 a change on the server is broadcast to every client")
    local client = switchBarn({client = true, isServer = false})
    client:prxSetPalletSize(false)
    check(#SENT == 1 and SENT[1].how == "toServer" and SENT[1].event.big == false and SENT[1].event.placeable == client,
        "SWITCH-032 a change on a client is sent to the server")
    local quiet = switchBarn()
    quiet:prxSetPalletSize(false, true)
    check(#SENT == 0 and quiet[SPEC].big == false, "SWITCH-032 with noEventSend the change is applied without sending")

    -- the server receives a client's change: apply it and pass it on to the others, not back to the sender
    local onServer = switchBarn()
    local fromClient = newConnection(false)
    local ev = PRXPalletSizeEvent.new(onServer, false)
    ev:run(fromClient)
    check(onServer[SPEC].big == false, "SWITCH-032 the server applies a client's change")
    check(#SENT == 1 and SENT[1].how == "broadcast" and SENT[1].event == ev and SENT[1].sendLocal == false
        and SENT[1].ignore == fromClient and SENT[1].object == onServer,
        "SWITCH-032 the server passes it on to every other client, not back to the sender, and sends nothing else")

    -- a client receives the server's change: applied, not sent again
    local onClient = switchBarn({client = true, isServer = false})
    PRXPalletSizeEvent.new(onClient, false):run(newConnection(true))
    check(onClient[SPEC].big == false and #SENT == 0, "SWITCH-032 a received change is applied without being sent again")
end

-- SWITCH-035 the event's stream and unknown barns
do
    check(EVENT_CLASSES.PRXPalletSizeEvent == PRXPalletSizeEvent, "SWITCH-035 the event class PRXPalletSizeEvent is registered")
    local barn = switchBarn()
    local stream = newStream()
    PRXPalletSizeEvent.new(barn, false):writeStream(stream, newConnection(false))
    check(#stream.items == 2 and stream.items[1].kind == "nodeObject" and stream.items[1].value == barn
        and stream.items[2].kind == "bool" and stream.items[2].value == false,
        "SWITCH-035 the event is written as the barn (node object), then the size (bool)")
    local ev = PRXPalletSizeEvent.emptyNew()
    ev:readStream(stream, newConnection(true))
    check(ev.placeable == barn and ev.big == false and barn[SPEC].big == false,
        "SWITCH-035 reading the event reads the barn, then the size, and applies it")

    local notReady = switchBarn({client = true, isServer = false})
    notReady.synchronized = false
    PRXPalletSizeEvent.new(notReady, false):run(newConnection(true))
    check(notReady[SPEC].big == true, "SWITCH-035 an event for a barn not yet synchronized changes nothing")
    PRXPalletSizeEvent.new(nil, false):run(newConnection(true))
    check(notReady[SPEC].big == true and #SENT == 0, "SWITCH-035 an event for an unknown barn changes and sends nothing")

    -- an object without the pallet size switch: nothing happens (no error)
    local plain = {getIsSynchronized = function() return true end}
    PRXPalletSizeEvent.new(plain, false):run(newConnection(true))
    check(plain.big == nil and #SENT == 0, "SWITCH-035 an event for an object without the switch changes nothing")

    -- on a server: an event for an unknown barn, a barn not yet synchronized or an object without the switch
    -- changes nothing and is not passed on to the other clients
    local onServer = switchBarn()
    local from = newConnection(false)
    PRXPalletSizeEvent.new(nil, false):run(from)
    check(onServer[SPEC].big == true and #SENT == 0,
        "SWITCH-035 a server doesn't pass an event for an unknown barn on to the other clients")
    local loading = switchBarn()
    loading.synchronized = false
    PRXPalletSizeEvent.new(loading, false):run(from)
    check(loading[SPEC].big == true and #SENT == 0,
        "SWITCH-035 a server doesn't pass an event for a barn not yet synchronized on")
    PRXPalletSizeEvent.new(plain, false):run(from)
    check(plain.big == nil and #SENT == 0, "SWITCH-035 a server doesn't pass an event for an object without the switch on")
    -- a known barn still goes out (SWITCH-032), so the checks above can tell the difference
    PRXPalletSizeEvent.new(onServer, false):run(from)
    check(onServer[SPEC].big == false and #SENT == 1 and SENT[1].ignore == from,
        "SWITCH-035 a server still passes on an event for a known, synchronized barn")
end

-- SWITCH-034 no farm or admin check
do
    local barn = switchBarn()
    barn.ownerFarmId = 1
    local stranger = newConnection(false)
    stranger.farmId = 7
    stranger.isMasterUser = false
    PRXPalletSizeEvent.new(barn, false):run(stranger)
    check(barn[SPEC].big == false, "SWITCH-034 a change from any player's connection is applied (no farm or admin check)")
    g_localPlayer = newPlayer(10, 0, 20)
    g_localPlayer.farmId = 9
    check(barn[SPEC].activatable:getIsActivatable() == true, "SWITCH-034 any player on foot can use the prompt")
end

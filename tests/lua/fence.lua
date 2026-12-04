-- scripts/PRXAlpacaFence.lua (docs/specs/fence.md)
local A = PRXAlpacaFence
local FENCE = "placeables/fences/alpacaFence/alpacaFence.xml"
local DLC_DIR = "C:/games/pdlc/beansAndAlpacasPack/"

local function reset(modDir)
    newGame()
    FENCE_LOADS = {}
    A.dlcDirectory = nil
    FILES = {}
    local lookups = {n = 0}
    g_modManager = {getModByName = function(self, name)
        lookups.n = lookups.n + 1
        lookups.name = name
        if modDir == nil then return nil end
        return {modDir = modDir}
    end}
    g_storeManager = {items = {}, getItems = function(self) return self.items end}
    return lookups
end
local function barn(fenceXml, env)
    return {customEnvironment = env or "FS25_AlpacaPRX500", baseDirectory = MOD_DIR,
        xmlFile = newXML({["placeable.husbandry.fence#xmlFilename"] = fenceXml})}
end

-- FENCE-001 only this mod's placeable with the DLC's alpaca fence is changed
do
    check(A.MOD_NAME == "FS25_AlpacaPRX500" and A.DLC_NAME == "pdlc_beansAndAlpacasPack" and A.FENCE_XML == FENCE,
        "FENCE-001 the mod, the DLC and the fence it looks for")
    reset(DLC_DIR)
    FILES[DLC_DIR .. FENCE] = true
    local ours = barn(FENCE)
    PlaceableHusbandryFence.onLoad(ours, "save")
    check(#FENCE_LOADS == 1 and FENCE_LOADS[1].baseDirectory == DLC_DIR and FENCE_LOADS[1].savegame == "save",
        "FENCE-001 the game's fence loading is wrapped: our barn's fence loads from the DLC")

    local other = barn(FENCE, "FS25_SomeOtherMod")
    local r = PlaceableHusbandryFence.onLoad(other, "s2")
    check(#FENCE_LOADS == 2 and FENCE_LOADS[2].baseDirectory == MOD_DIR and r == "fence loaded",
        "FENCE-001 another mod's placeable loads its fence exactly as the game does")
    local otherFence = barn("placeables/fences/sheepFence/sheepFence.xml")
    PlaceableHusbandryFence.onLoad(otherFence, nil)
    check(FENCE_LOADS[3].baseDirectory == MOD_DIR, "FENCE-001 a different fence loads exactly as the game does")
    local noXml = barn(FENCE)
    noXml.xmlFile = nil
    PlaceableHusbandryFence.onLoad(noXml, nil)
    check(FENCE_LOADS[4].baseDirectory == MOD_DIR, "FENCE-001 a placeable without an XML file loads as the game does")
    check(logged("xmlError") == 0, "FENCE-001 no errors for the placeables it leaves alone")
end

-- FENCE-010 the DLC folder from the mod manager
do
    local lookups = reset("C:\\games\\pdlc\\beansAndAlpacasPack")
    check(A.getDlcDirectory() == DLC_DIR and lookups.name == "pdlc_beansAndAlpacasPack",
        "FENCE-010 the DLC folder is the mod manager's pdlc_beansAndAlpacasPack, with slashes and a slash at the end")
    reset(DLC_DIR)
    check(A.getDlcDirectory() == DLC_DIR, "FENCE-010 a folder that ends with a slash gets no second one")
end

-- FENCE-011 the fallback: the first DLC shop item's folder
do
    reset(nil)
    g_storeManager.items = {
        {xmlFilename = "data/placeables/cowBarn.xml", baseDir = "C:/data/"},
        {xmlFilename = "C:\\pdlc\\beansAndAlpacasPack\\placeables\\shed.xml", baseDir = nil},
        {xmlFilename = "C:\\pdlc\\beansAndAlpacasPack\\placeables\\barn.xml", baseDir = "C:\\pdlc\\beansAndAlpacasPack"},
        {xmlFilename = "D:/beansAndAlpacasPack/x.xml", baseDir = "D:/second/"},
    }
    check(A.getDlcDirectory() == "C:/pdlc/beansAndAlpacasPack/",
        "FENCE-011 without the mod manager's entry, the first shop item from /beansAndAlpacasPack/ with a folder gives it")
    reset("")
    g_storeManager.items = {{xmlFilename = "x/beansAndAlpacasPack/y.xml", baseDir = "E:/dlc"}}
    check(A.getDlcDirectory() == "E:/dlc/", "FENCE-011 an empty mod folder also falls back to the shop items")
    reset(nil)
    g_modManager = nil
    g_storeManager.items = {{xmlFilename = "x/beansAndAlpacasPack/y.xml", baseDir = "F:/dlc/"}}
    check(A.getDlcDirectory() == "F:/dlc/", "FENCE-011 without a mod manager the shop items are used")
    reset(nil)
    g_storeManager.items = {{xmlFilename = "x/beansAndAlpacasPackExtra.xml", baseDir = "G:/"}}
    check(A.getDlcDirectory() == nil, "FENCE-011 no DLC shop item: no folder")
end

-- FENCE-012 kept once found
do
    local lookups = reset(DLC_DIR)
    A.getDlcDirectory()
    A.getDlcDirectory()
    check(lookups.n == 1 and A.dlcDirectory == DLC_DIR, "FENCE-012 once found, the folder is kept and not looked up again")
    local none = reset(nil)
    A.getDlcDirectory()
    A.getDlcDirectory()
    check(none.n == 2, "FENCE-012 a folder not found is looked up again next time")
end

-- FENCE-020 the barn's folder is switched only while the fence loads
do
    reset(DLC_DIR)
    FILES[DLC_DIR .. FENCE] = true
    local ours = barn(FENCE)
    PlaceableHusbandryFence.onLoad(ours, nil)
    check(FENCE_LOADS[1].baseDirectory == DLC_DIR, "FENCE-020 while the game loads the fence, the base folder is the DLC's")
    check(ours.baseDirectory == MOD_DIR, "FENCE-020 right afterwards it is the barn's own folder again")
end

-- FENCE-024 every path returns what the game's fence loading returns
do
    reset(DLC_DIR)
    FILES[DLC_DIR .. FENCE] = true
    check(PlaceableHusbandryFence.onLoad(barn(FENCE), nil) == "fence loaded",
        "FENCE-024 the DLC path returns what the game's fence loading returns")
    check(PlaceableHusbandryFence.onLoad(barn(FENCE, "FS25_SomeOtherMod"), nil) == "fence loaded",
        "FENCE-024 another placeable gets what the game's fence loading returns")
    reset(DLC_DIR)
    check(PlaceableHusbandryFence.onLoad(barn(FENCE), nil) == "fence loaded",
        "FENCE-024 the fallback without the DLC's fence file returns what the game's fence loading returns")
    reset(nil)
    check(PlaceableHusbandryFence.onLoad(barn(FENCE), nil) == "fence loaded",
        "FENCE-024 the fallback without the DLC folder returns what the game's fence loading returns")
end

-- FENCE-021 DLC folder not found
do
    reset(nil)
    local ours = barn(FENCE)
    PlaceableHusbandryFence.onLoad(ours, nil)
    check(logged("xmlError", "[Alpaca PRX500] Beans & Alpacas DLC folder not found; the alpaca fence can't load") == 1,
        "FENCE-021 the log shows the XML error that the DLC folder was not found")
    check(#FENCE_LOADS == 1 and FENCE_LOADS[1].baseDirectory == MOD_DIR and ours.baseDirectory == MOD_DIR,
        "FENCE-021 the game then loads the fence from the barn's own folder")
end

-- FENCE-022 no alpaca fence in the DLC folder
do
    reset(DLC_DIR)
    local ours = barn(FENCE)
    PlaceableHusbandryFence.onLoad(ours, nil)
    check(logged("xmlError", "[Alpaca PRX500] alpaca fence 'placeables/fences/alpacaFence/alpacaFence.xml' not found "
        .. "in the Beans & Alpacas DLC") == 1, "FENCE-022 the log shows the XML error that the fence file is missing")
    check(#FENCE_LOADS == 1 and FENCE_LOADS[1].baseDirectory == MOD_DIR and ours.baseDirectory == MOD_DIR,
        "FENCE-022 the game then loads the fence from the barn's own folder")
end

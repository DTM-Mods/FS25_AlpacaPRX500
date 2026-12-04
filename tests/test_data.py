"""Offline checks of the mod's data: modDesc.xml, the l10n files, alpacaPRX500.xml, fleecePallet5000.xml, the i3d,
the images, README.md, PATCH_NOTES.md and build.yml, against docs/specs (MOD, STORE, BARN, PALLET, SWITCH).
Standard library only. Usage: python tests/test_data.py        exit code 0 = all passed"""
import glob
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.dont_write_bytecode = True
PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FAILS = []
COUNT = [0]


def check(ok, msg):
    COUNT[0] += 1
    if not ok:
        FAILS.append(msg)
        print("FAIL " + msg.encode("ascii", "replace").decode("ascii"))


def path(*p):
    return os.path.join(PROJ, *p)


def read(name):
    with open(path(name), encoding="utf-8") as fh:
        return fh.read()


def lua_value(script, name):
    """A number constant of a shipped script, e.g. lua_value("PRXRandomCapacity", "MIN")."""
    m = re.search(r"^%s\.%s\s*=\s*([-\d.]+)" % (script, name), read("scripts/%s.lua" % script), re.M)
    return float(m.group(1)) if m else None


MD = ET.parse(path("modDesc.xml")).getroot()
BARN_XML = "placeables/alpacaPRX500/alpacaPRX500.xml"
PALLET_XML = "placeables/alpacaPRX500/fleecePallet5000.xml"
BARN = ET.parse(path(BARN_XML)).getroot()
PAL = ET.parse(path(PALLET_XML)).getroot()
I3D = ET.parse(path("placeables/alpacaPRX500/alpacaPRX500.i3d")).getroot()
SCENE = I3D.find("Scene")
STORE = BARN.find("storeData")
HUS = BARN.find("husbandry")
MAPPINGS = {m.get("id"): m.get("node") for m in BARN.iter("i3dMapping")}
LANGS = ["br", "cs", "ct", "cz", "da", "de", "ea", "en", "es", "fc", "fi", "fr", "hu", "id", "it", "jp", "kr", "nl",
         "no", "pl", "pt", "ro", "ru", "sv", "tr", "uk", "vi"]
KEYS = ["prx_alpacaPRX500", "prx_palletSizePrompt", "prx_palletSizeTitle", "prx_palletSizeNow", "prx_pallet2000",
        "prx_pallet5000", "prx_fleecePallet", "prx_strawBedding", "prx_strawBeddingRow",
        "prx_function_alpacaPen"]
SCRIPTS = ["PRXAlpacaFood", "PRXAlpacaFence", "PRXRandomCapacity", "PRXStrawBedding", "PRXPalletStack",
           "PRXHayBonus", "PRXPalletSize"]


def l10n(lang):
    root = ET.parse(path("l10n", "l10n_%s.xml" % lang)).getroot()
    return {e.get("k"): e.get("v") for e in root.iter("e")}


def desc(lang):
    el = MD.find("description/" + lang)
    return el.text if el is not None and el.text else ""


def dds(rel):
    """(width, height, mipmaps, fourcc) of a .dds."""
    with open(path(rel), "rb") as fh:
        head = fh.read(128)
    if head[:4] != b"DDS ":
        return None
    h = int.from_bytes(head[12:16], "little")
    w = int.from_bytes(head[16:20], "little")
    mips = int.from_bytes(head[28:32], "little")
    fourcc = head[84:88] if int.from_bytes(head[80:84], "little") & 0x4 else b""
    return w, h, mips, fourcc


# ------------------------------------------------------------------------------------------------------ MOD
def test_moddesc():
    title = MD.find("title")
    check([c.tag for c in title] == ["en"] and title.findtext("en") == "Alpaca PRX500",
          "MOD-001 the title is 'Alpaca PRX500', English only")
    check(MD.findtext("author") == "DTM Mods, PropaineX", "MOD-001 the author is 'DTM Mods, PropaineX'")
    check(MD.get("descVersion") == "116", "MOD-002 descVersion is 116")
    mp = MD.find("multiplayer")
    check(mp is not None and mp.get("supported") == "true", "MOD-003 multiplayer supported")
    deps = [d.text for d in MD.iter("dependency")]
    check(deps == ["pdlc_beansAndAlpacasPack"], "MOD-004 the one dependency is pdlc_beansAndAlpacasPack")
    icon = MD.findtext("iconFilename")
    check(icon == "icon_AlpacaPRX500.dds", "MOD-005 the mod icon is icon_AlpacaPRX500.dds")
    check(os.path.isfile(path(icon)) and dds(icon) == (512, 512, 0, b"DXT1"),
          "MOD-005 the icon is 512x512 DXT1 without mipmaps")
    extra = [s.get("filename") for s in MD.findall("extraSourceFiles/sourceFile")]
    check(extra == ["scripts/PRXAlpacaFood.lua", "scripts/PRXAlpacaFence.lua"],
          "MOD-006 the extra source files are PRXAlpacaFood.lua, then PRXAlpacaFence.lua")
    specs = [(s.get("name"), s.get("className"), s.get("filename"))
             for s in MD.findall("placeableSpecializations/specialization")]
    order = ["PRXRandomCapacity", "PRXStrawBedding", "PRXPalletStack", "PRXHayBonus", "PRXPalletSize"]
    check(specs == [("prx" + c[3:], c, "scripts/%s.lua" % c) for c in order],
          "MOD-007 five placeable specializations in order, each from scripts/<class>.lua")
    types = MD.findall("placeableTypes/type")
    t = types[0] if len(types) == 1 else None
    check(t is not None and t.get("name") == "alpacaPRX500"
          and t.get("parent") == "pdlc_beansAndAlpacasPack.alpacaHusbandry" and t.get("className") == "Placeable"
          and t.get("filename") == "$dataS/scripts/placeables/Placeable.lua",
          "MOD-008 the placeable type alpacaPRX500 is the DLC's alpacaHusbandry, class Placeable")
    check(t is not None and [s.get("name") for s in t.findall("specialization")] == ["prx" + c[3:] for c in order],
          "MOD-008 the type adds the five specializations in the modDesc order")
    check(BARN.get("type") == "alpacaPRX500", "MOD-008 the barn's XML uses the type alpacaPRX500")
    items = [e.get("xmlFilename") for e in MD.iter("storeItem")]
    check(items == [BARN_XML, PALLET_XML], "MOD-009 two store items: the barn, then the 5,000 l pallet")


def test_l10n():
    check(MD.find("l10n") is not None and MD.find("l10n").get("filenamePrefix") == "l10n/l10n",
          "MOD-010 the l10n prefix is l10n/l10n")
    files = sorted(os.path.basename(f) for f in glob.glob(path("l10n", "*.xml")))
    check(files == ["l10n_%s.xml" % l for l in LANGS], "MOD-010 27 l10n files, one per game language")
    texts = {}
    for lang in LANGS:
        texts[lang] = l10n(lang)
        check(sorted(texts[lang]) == sorted(KEYS), "MOD-010 l10n_%s has the ten keys" % lang)
    en = texts["en"]
    check(en == {"prx_alpacaPRX500": "Alpaca PRX500",
                 "prx_function_alpacaPen": "Animal pen for alpacas (holds at least 100)",
                 "prx_fleecePallet": "Alpaca Fleece", "prx_strawBedding": "Straw Bedding",
                 "prx_strawBeddingRow": "%s (%s%% production, %s l/day)",
                 "prx_palletSizePrompt": "Fleece pallet size (now %s)", "prx_palletSizeTitle": "Fleece pallet size",
                 "prx_palletSizeNow": "Now: %s. New fleece pallets spawn at the size you choose.",
                 "prx_pallet2000": "2,000 l", "prx_pallet5000": "5,000 l"}, "MOD-011 the English texts")
    check(texts["de"]["prx_pallet5000"] == "5.000 l" and texts["de"]["prx_pallet2000"] == "2.000 l",
          "MOD-012 German sizes 5.000 l / 2.000 l")
    check(texts["fr"]["prx_pallet5000"] == "5 000 l" or texts["fr"]["prx_pallet5000"] == "5 000 l",
          "MOD-012 French size 5 000 l")
    check(texts["ru"]["prx_pallet5000"].replace(" ", " ") == "5 000 л", "MOD-012 Russian size 5 000 l (cyrillic)")
    for lang in LANGS:
        t = texts[lang]
        digits5 = re.sub(r"\D", "", t["prx_pallet5000"])
        digits2 = re.sub(r"\D", "", t["prx_pallet2000"])
        check(digits5 == "5000" and digits2 == "2000", "MOD-012 %s sizes are 5000 and 2000" % lang)
        check(t["prx_palletSizePrompt"].count("%s") == 1 and t["prx_palletSizeNow"].count("%s") == 1
              and t["prx_palletSizePrompt"].count("%") == 1 and t["prx_palletSizeNow"].count("%") == 1,
              "MOD-012 %s prompt and dialog text have exactly one %%s" % lang)
        row = t["prx_strawBeddingRow"]
        check(row.replace("%%", "").count("%s") == 3 and row.replace("%%", "").count("%") == 3
              and row.count("%%") == 1 and "" in (row % ("", "2", "3")),
              "MOD-012 %s straw bedding row has exactly three %%s and one %%%%" % lang)
    check(texts["de"]["prx_strawBeddingRow"] == "%s (%s%% Produktion, %s l/Tag)",
          "STRAW-032 the German straw bedding row reads '<title> (<factor>% Produktion, <liters> l/Tag)'")
    check(texts["fc"] != texts["fr"] and texts["fc"]["prx_pallet5000"].endswith("L"),
          "MOD-013 Canadian French differs from French (liter symbol L)")
    seen = {}
    for lang in LANGS:
        key = tuple(sorted(texts[lang].items()))
        check(key not in seen, "MOD-013 l10n_%s is not a copy of l10n_%s" % (lang, seen.get(key)))
        seen[key] = lang


def test_no_input():
    check(MD.find("inputBinding") is None and MD.find("actions") is None,
          "MOD-014 no input bindings and no actions in modDesc")
    code = "".join(read("scripts/%s.lua" % s) for s in SCRIPTS)
    check("addConsoleCommand" not in code, "MOD-014 no console commands")
    actions = set(re.findall(r"InputAction\.(\w+)", code))
    check(actions == {"ACTIVATE_OBJECT"}, "MOD-014 the only action used is the game's ACTIVATE_OBJECT")


def money(n, sep):
    return "{:,}".format(n).replace(",", sep)


def test_description():
    langs = [c.tag for c in MD.find("description")]
    check(sorted(langs) == sorted(LANGS), "MOD-020 a description in each of the 27 languages")
    d_en, d_de = desc("en"), desc("de")
    head_en = d_en.strip().splitlines()[:5]
    head_de = d_de.strip().splitlines()[:5]
    check([l.split(":")[0] for l in head_en] == ["Category", "Price", "Monthly upkeep", "Production recipe",
                                                 "Configurations"],
          "MOD-021 the English description starts with the placeable template in order")
    check([l.split(":")[0] for l in head_de] == ["Kategorie", "Preis", "Monatliche Unterhaltskosten",
                                                 "Produktionsrezepte", "Konfigurationen"],
          "MOD-021 the German description starts with the placeable template in order")
    price = int(STORE.findtext("price"))
    upkeep = int(STORE.findtext("dailyUpkeep"))
    colors = len(BARN.findall("colorConfigurations/colorConfiguration"))
    solar = int([c for c in BARN.iter("solarPanelsConfiguration") if c.get("price")][0].get("price"))
    cap = int(PAL.find(".//fillUnits/fillUnit").get("capacity"))
    check(head_en[1] == "Price: $" + money(price, ",") and head_en[2] == "Monthly upkeep: $%d" % upkeep,
          "MOD-022 English price and upkeep match the store data")
    check(("2,000 l or %s l" % money(cap, ",")) in head_en[3], "MOD-022 English pallets 2,000 l or 5,000 l")
    check(head_en[4] == "Configurations: color (%d colors), solar panels (+$%s)" % (colors, money(solar, ",")),
          "MOD-022 English configurations: 13 colors, solar +$82,500")
    check(head_de[1] == "Preis: %s €" % money(price, ".") and head_de[2] == "Monatliche Unterhaltskosten: %d €"
          % upkeep, "MOD-022 German price and upkeep match the store data")
    check(("2.000 l oder %s l" % money(cap, ".")) in head_de[3], "MOD-022 German pallets 2.000 l oder 5.000 l")
    check(head_de[4] == "Konfigurationen: Farbe (%d Farben), Solaranlage (+%s €)" % (colors, money(solar, ".")),
          "MOD-022 German configurations: 13 Farben, Solaranlage +82.500")
    check(price == 268200 and upkeep == 268 and colors == 13 and solar == 82500 and cap == 5000,
          "MOD-022 the data behind the template: 268200, 268, 13 colors, 82500, 5000")
    body = d_en.split("Changelog")[0]
    lo = int(lua_value("PRXRandomCapacity", "MIN"))
    rows = len(HUS.findall("pallets/palletSpawner/spawnPlaces/spawnPlace"))
    food = int(HUS.find("food").get("capacity"))
    straw = int(HUS.find("storage/capacity").get("capacity"))
    bonus = lua_value("PRXHayBonus", "BONUS")
    full, empty = lua_value("PRXStrawBedding", "FULL_FACTOR"), lua_value("PRXStrawBedding", "EMPTY_FACTOR")
    height = lua_value("PRXPalletStack", "MAX_HEIGHT")
    check("at least %d alpacas" % lo in body, "MOD-023 'at least 100 alpacas' is the lowest herd size")
    check("on %d rows, stacking 2 high" % rows in body and 2 * 1.8 <= height < 3 * 1.8,
          "MOD-023 '6 rows, stacking 2 high' matches the spawn places and the stack height")
    check("%s l;" % money(food, ",") in body, "MOD-023 '360,000 l' of food is the food capacity")
    check("hay adds up to +%d%%" % round(bonus * 100) in body, "MOD-023 '+5%' is the hay bonus")
    check("Straw bedding: %s l" % money(straw, ",") in body, "MOD-023 '120,000 l' of straw is the straw capacity")
    check("production %d%% when full, falling to %d%% when empty" % (round(full * 100), round(empty * 100)) in body,
          "MOD-023 '110% when full, 85% when empty' are the straw factors")
    check("Press R at the cabinet" in body, "MOD-023 the description names R at the cabinet")
    version = MD.findtext("version")
    for lang, text in (("en", d_en), ("de", d_de)):
        versions = re.findall(r"^Changelog ([\d.]+):", text, re.M)
        check(len(versions) >= 1 and versions[0] == version,
              "MOD-024 the %s description ends with the changelog of the current version" % lang)
        check(text.rstrip().rfind("Changelog") > text.rstrip().rfind("\n\n"),
              "MOD-024 the %s changelog is the last block" % lang)


def test_no_modder_names():
    texts = [desc(l) for l in LANGS] + [v for l in LANGS for v in l10n(l).values()]
    for root in (BARN, PAL):
        for el in root.iter():
            texts += [el.text or ""] + list(el.attrib.values())
    bad = [t[:40] for t in texts if re.search(r"\bDTM\b|PropaineX|Fennell", t, re.I)]
    check(not bad, "MOD-025 no modder name in the descriptions, l10n texts or the XML (found: %s)" % bad)


def test_readme_and_notes():
    readme = read("README.md")
    lo = int(lua_value("PRXRandomCapacity", "MIN"))
    rows = len(HUS.findall("pallets/palletSpawner/spawnPlaces/spawnPlace"))
    food = int(HUS.find("food").get("capacity"))
    straw = int(HUS.find("storage/capacity").get("capacity"))
    full, empty = lua_value("PRXStrawBedding", "FULL_FACTOR"), lua_value("PRXStrawBedding", "EMPTY_FACTOR")
    check("Holds at least %d alpacas." % lo in readme, "MOD-032 README 'at least 100 alpacas'")
    check("on %d rows" % rows in readme, "MOD-032 README '6 rows'")
    check("%s l." % money(food, ",") in readme, "MOD-032 README food 360,000 l")
    check("Straw bedding: %s l." % money(straw, ",") in readme, "MOD-032 README straw 120,000 l")
    check("Production %d%% when full, falling in a straight line to %d%% when empty" % (round(full * 100),
                                                                                       round(empty * 100)) in readme,
          "MOD-032 README 110% full / 85% empty")
    check("Price $%s, upkeep $%d a month." % (money(int(STORE.findtext("price")), ","), int(STORE.findtext("dailyUpkeep")))
          in readme, "MOD-032 README price $268,200 and upkeep $268 a month")
    check(re.search(r"upkeep[^.\n]*(/ ?day|per day|a day|daily)", readme, re.I) is None,
          "MOD-032 the README never calls the upkeep per day")
    version = MD.findtext("version")
    sheet = read(os.path.join("modhub", "README.md"))
    shown = re.search(r"^\| Version \| (.*) \|$", sheet, re.M)
    check(shown is not None and re.sub(r"[` ]+", ".", shown.group(1)).strip(".") == version,
          "MOD-033 the ModHub upload sheet shows the current version %s (found: %s)"
          % (version, shown and shown.group(1)))
    for lang, name in (("en", "English"), ("de", "German"), ("fr", "French")):
        block = re.search(r"^## Description %s\n```text\n(.*?)\n```" % name, sheet, re.M | re.S)
        text = re.split(r"\n\s*\nChangelog [0-9.]+:", desc(lang).strip())[0]
        check(block is not None and block.group(1).strip() == text.strip(),
              "MOD-033 the ModHub sheet's %s text is modDesc's description without the changelog" % name)
    notes = read("PATCH_NOTES.md")
    check(re.search(r"^## %s\b" % re.escape(version), notes, re.M) is not None,
          "MOD-031 PATCH_NOTES.md has a section for the current version")


def test_zip():
    build = read(".github/workflows/build.yml")
    active = [l for l in build.splitlines() if not l.strip().startswith("#")]
    check(not any("zip-name:" in l for l in active), "MOD-040 build.yml sets no zip-name")
    check(os.path.basename(PROJ) == "FS25_AlpacaPRX500" or os.environ.get("GITHUB_REPOSITORY", "").endswith(
        "/FS25_AlpacaPRX500"),
          "MOD-040 the repository (and so the zip) is FS25_AlpacaPRX500")
    named = [s.get("filename") for s in MD.iter("sourceFile")] + [s.get("filename") for s in MD.iter("specialization")
                                                                 if s.get("filename") and "$" not in s.get("filename")]
    named += [e.get("xmlFilename") for e in MD.iter("storeItem")] + [MD.findtext("iconFilename")]
    named += [BARN.findtext("base/filename"), BARN.find("husbandry/pallets/palletSpawner/pallets/pallet").get("filename")]
    for rel in named:
        check(os.path.isfile(path(rel)), "MOD-041 %s exists" % rel)
    img = STORE.findtext("image")
    check(img.endswith(".png") and os.path.isfile(path(img[:-4] + ".dds")) and not os.path.isfile(path(img)),
          "MOD-041 the shop image ships as .dds in place of the named .png")
    i3d_files = [f.get("filename") for f in I3D.iter("File")]
    check(len(i3d_files) > 50 and all(f.startswith("$data/") for f in i3d_files),
          "MOD-041 every file the barn's i3d names is a game file ($data)")
    shapes = I3D.find("Shapes").get("externalShapesFile")
    check(os.path.isfile(path("placeables/alpacaPRX500", shapes)), "MOD-041 the i3d's .shapes file exists")
    for s in SCRIPTS:
        src = read("scripts/%s.lua" % s)
        check("pcall" not in src, "MOD-042 %s.lua uses no pcall/xpcall" % s)
        check(max(len(l) for l in src.splitlines()) <= 200, "MOD-042 %s.lua has no line over 200 characters" % s)


# ------------------------------------------------------------------------------------------------------ STORE
def test_store():
    check(STORE.findtext("name") == "$l10n_prx_alpacaPRX500" and l10n("en")["prx_alpacaPRX500"] == "Alpaca PRX500",
          "STORE-001 the shop name is $l10n_prx_alpacaPRX500 = Alpaca PRX500")
    check(STORE.findtext("brand") == "RUDOLFHOERMANN" and STORE.findtext("category") == "animalpens"
          and STORE.findtext("species") == "PLACEABLE", "STORE-001 brand RUDOLFHOERMANN, category animalpens")
    brush = STORE.find("brush")
    check(brush is not None and brush.findtext("type") == "husbandry" and brush.findtext("category") == "animals"
          and brush.findtext("tab") == "alpacas", "STORE-001 brush husbandry / animals / alpacas")
    check(STORE.findtext("price") == "268200" and STORE.findtext("dailyUpkeep") == "268"
          and STORE.findtext("lifetime") == "1000", "STORE-002 price 268200, daily upkeep 268, lifetime 1000")
    check([f.text for f in STORE.findall("functions/function")] == ["$l10n_prx_function_alpacaPen",
                                                                     "$l10n_function_adjustableMeadow"],
          "STORE-003 the function lines: the alpaca pen text, then the game's adjustable meadow")
    check(l10n("en")["prx_function_alpacaPen"] == "Animal pen for alpacas (holds at least 100)",
          "STORE-003 the alpaca pen text")
    img = STORE.findtext("image")
    check(img == "placeables/alpacaPRX500/store_alpacaPRX500.png", "STORE-004 the XML names store_alpacaPRX500.png")
    check(dds("placeables/alpacaPRX500/store_alpacaPRX500.dds") == (512, 512, 0, b"DXT5"),
          "STORE-004 the shop image .dds is 512x512 DXT5 without mipmaps")
    check(BARN.findtext("base/canBeRenamed") == "true", "STORE-005 the barn can be renamed")


def test_configs():
    cc = BARN.find("colorConfigurations")
    check(cc.find("material").get("slotName") == "mainColor_mat", "STORE-010 colors on the slot mainColor_mat")
    colors = [c.get("color") for c in cc.findall("colorConfiguration")]
    check(colors == ["RUDOLFHOERMANN_" + c for c in ("GREEN", "BEIGE", "RED", "BLUE", "DARKGREY", "LIGHTGREY",
                                                     "WHITEALU", "GREYALU", "OXIDRED", "WOODDARK", "WOODBRIGHT",
                                                     "LIGHTGREEN", "DARKBEIGE")],
          "STORE-010 the 13 colors in order")
    solar = BARN.findall("solarPanels/solarPanelsConfigurations/solarPanelsConfiguration")
    check(len(solar) == 2, "STORE-011 two solar panel configurations")
    no, yes = solar[0], solar[1]
    check(no.get("name") == "$l10n_ui_no" and no.get("isActive") == "false" and no.get("price") is None
          and sorted((o.get("node"), o.get("visibilityActive")) for o in no.findall("objectChange"))
          == [("garageSolarLink", "false"), ("solarPanels", "false")],
          "STORE-011 'No' is inactive and hides solarPanels and garageSolarLink")
    check(yes.get("name") == "$l10n_ui_yes" and yes.get("isActive") == "true" and yes.get("price") == "82500"
          and yes.get("incomePerHour") == "287" and not yes.findall("objectChange"),
          "STORE-011 'Yes' is active, +82,500, 287 per hour")
    configs = [el.tag for el in BARN.iter() if el.tag.endswith("Configurations")]
    check(configs == ["colorConfigurations", "solarPanelsConfigurations"],
          "STORE-012 no configurations besides color and solar panels")


# ------------------------------------------------------------------------------------------------------ BARN
def test_placement():
    pl = BARN.find("placement")
    check(pl.get("useRandomYRotation") == "false" and pl.get("useManualYRotation") == "true",
          "BARN-001 manual rotation only")
    check([(t.get("startNode"), t.get("endNode")) for t in pl.findall("testAreas/testArea")]
          == [("testAreaStart01", "testAreaEnd01")], "BARN-001 one test area")
    check(len(BARN.findall("clearAreas/clearArea")) == 1, "BARN-002 one clear area")
    lev = BARN.find("leveling")
    check(lev.get("requireLeveling") == "true" and lev.get("maxSmoothDistance") == "10" and lev.get("maxSlope") == "75"
          and lev.get("maxEdgeAngle") == "30", "BARN-002 leveling required, 10 / 75 / 30")
    check([a.get("groundType") for a in lev.findall("levelAreas/levelArea")] == ["dirt"], "BARN-002 one level area, dirt")
    check([a.get("groundType") for a in lev.findall("paintAreas/paintArea")] == ["concrete"],
          "BARN-002 one paint area, concrete")
    check(len(BARN.findall("indoorAreas/indoorArea")) == 2, "BARN-003 two indoor areas")
    tip = [(a.get("startNode"), a.get("endNode")) for a in BARN.findall("tipOcclusionUpdateAreas/tipOcclusionUpdateArea")]
    ai = [(a.get("startNode"), a.get("endNode")) for a in BARN.findall("ai/updateAreas/updateArea")]
    check(len(tip) == 1 and tip == ai, "BARN-003 one tip occlusion area, the same as the AI update area")
    hs = BARN.findall("hotspots/hotspot")
    check(len(hs) == 1 and hs[0].get("type") == "ALPACA" and hs[0].get("teleportNode") == "teleportNode",
          "BARN-004 the ALPACA hotspot with a teleport point")
    check(BARN.find("infoTrigger").get("triggerNode") == "infoTrigger", "BARN-004 the info trigger")


def test_animals():
    check(HUS.get("saveId") == "Animals_ALPACA" and HUS.get("hasStatistics") == "false",
          "BARN-010 husbandry saveId Animals_ALPACA without statistics")
    an = HUS.find("animals")
    check(an.get("type") == "ALPACA" and an.get("baseMaxNumAnimals") == "100" and an.get("maxNumAnimals") == "100"
          and an.get("maxNumVisualAnimals") == "20", "BARN-010 ALPACA, capacity 100, 20 shown")
    check(an.find("navigation").get("shape") == "navMeshShape" and an.find("loadingTrigger").get("node")
          == "loadingTrigger", "BARN-011 navigation mesh and loading trigger")
    check(HUS.find("shearing").get("triggerNode") == "shearingTrigger" and HUS.find("wildlifeDeterrent") is not None,
          "BARN-012 shearing spot and wildlife deterrent")
    markers = {m.get("node"): m.get("filename") for m in BARN.findall("triggerMarkers/triggerMarker")}
    base = "$data/shared/assets/marker/markerIcon%s.i3d"
    check(markers == {"markerFood": base % "Food", "markerPalletSwitch": base % "ExclamationMark",
                      "markerPallets": base % "Pallet", "markerAnimals": base % "Animals"},
          "BARN-013 four markers: food, exclamation mark at the switch, pallets, animals")


def test_food_water():
    food = HUS.find("food")
    check(food.get("capacity") == "360000", "BARN-020 the trough holds 360,000 l")
    check([p.get("node") for p in food.findall("foodPlaces/foodPlace")] == ["foodPlace%d" % i for i in range(1, 10)],
          "BARN-020 nine food places")
    plane = food.find("dynamicFoodPlane")
    check(plane.get("defaultFillType") == "DRYGRASS_WINDROW" and plane.get("capacity") == "10000",
          "BARN-020 the food heap: DRYGRASS_WINDROW, 10,000")
    check(food.find("unloadTrigger") is not None and food.find("baleTrigger") is not None,
          "BARN-020 unload trigger and bale trigger")
    water = HUS.find("water")
    check(water.get("automaticWaterSupply") == "true" and len(water.findall("waterPlaces/waterPlace")) == 1,
          "BARN-021 automatic water at one water place")
    check(HUS.find("milk").get("hasMilkProduction") == "false", "BARN-022 no milk")
    check(all(HUS.find(t) is None for t in ("liquidManure", "manure", "straw")),
          "BARN-022 no liquid manure, manure or straw block")


def test_straw_storage():
    st = HUS.findall("storage")
    check(len(st) == 1 and st[0].get("fillTypes") == "STRAW" and st[0].get("isExtension") == "false"
          and [(c.get("fillType"), c.get("capacity")) for c in st[0].findall("capacity")] == [("STRAW", "120000")],
          "BARN-030 the storage holds only straw, 120,000 l, not an extension")
    us = HUS.find("unloadingStation")
    ut = us.findall("unloadTrigger")
    check(us.get("supportsExtension") == "true" and us.get("storageRadius") == "50"
          and us.get("hideFromPricesMenu") == "true" and len(ut) == 1 and ut[0].get("fillTypes") == "STRAW"
          and ut[0].get("exactFillRootNode") == "exactFillRootNodeStraw",
          "BARN-031 a straw-only unloading station, extensions, 50 m, hidden from prices")
    sp = BARN.find("prxStrawBedding/strawPlane")
    check(sp is not None and sp.get("node") == "strawPlane" and sp.get("minY") == "-0.185" and sp.get("maxY") == "0.0"
          and sp.get("colorChange") == "false", "BARN-032 the straw plane from -0.185 to 0, no color change")


def test_pallets():
    sp = HUS.findall("pallets/palletSpawner")
    check(len(sp) == 1 and sp[0].get("fillTypes") == "ALPACAFLEECE" and sp[0].get("maxNumPallets") == "8",
          "BARN-040 one ALPACAFLEECE pallet spawner, at most 8 pallets")
    places = [(p.get("startNode"), p.get("endNode")) for p in sp[0].findall("spawnPlaces/spawnPlace")]
    check(places == [("palletArea%dStart" % i, "palletArea%dEnd" % i) for i in range(1, 7)],
          "BARN-040 six spawn places palletArea1..6")
    check([p.get("filename") for p in sp[0].findall("pallets/pallet")] == [PALLET_XML],
          "BARN-040 the default pallet is fleecePallet5000.xml")


def test_fence_meadow():
    fence = HUS.find("fence")
    check(fence.get("xmlFilename") == "placeables/fences/alpacaFence/alpacaFence.xml",
          "BARN-050 the DLC's alpaca fence")
    secs = fence.findall("sections/section")
    check(len(secs) == 1 and secs[0].get("segmentId") == "SEGMENT" and secs[0].get("customizable") == "true"
          and [n.get("node") for n in secs[0].findall("node")] == ["fence1Node%d" % i for i in range(1, 5)],
          "BARN-050 one customizable section SEGMENT through four nodes")
    meadow = HUS.find("meadow")
    fts = [(f.get("name"), f.get("eatableStartGrowthState"), f.get("eatableEndGrowthState"), f.get("eatenGrowthState"))
           for f in meadow.findall("fruitType")]
    check(fts == [(n, "greenMiddle", "harvestReady", "greenSmall") for n in ("GRASS", "MEADOW")],
          "BARN-051 GRASS and MEADOW eatable greenMiddle..harvestReady, eaten to greenSmall")
    task = meadow.find("createTask")
    check(task.get("weedState") == "0" and task.find("fruit").get("type") == "MEADOW"
          and task.find("fruit").get("growthState") == "greenSmall"
          and task.find("terrainGroundType").get("name") == "grass",
          "BARN-051 a new pasture is MEADOW greenSmall on grass, no weeds")


def test_doors_lights():
    objs = BARN.findall("animatedObjects/animatedObject")
    ids = [o.get("saveId") for o in objs]
    check(ids == ["milk", "rollingDoor1", "rollingDoor2", "door1", "door2", "door3", "door4", "slideDoor"],
          "BARN-060 eight doors in order")
    triggers = {"milk": "doorMilkTrigger", "rollingDoor1": "rollingDoor1Trigger", "rollingDoor2": "rollingDoor2Trigger",
                "door1": "door1Trigger", "door2": "door2Trigger", "door3": "door3Trigger", "door4": "door4Trigger",
                "slideDoor": "slideDoorTrigger"}
    for o in objs:
        c = o.find("controls")
        gate = o.get("saveId") in ("rollingDoor1", "rollingDoor2", "slideDoor")
        texts = ("action_openGate", "action_closeGate") if gate else ("action_openDoor", "action_closeDoor")
        check(c.get("posAction") == "ACTIVATE_HANDTOOL" and (c.get("posText"), c.get("negText")) == texts
              and c.get("triggerNode") == triggers.get(o.get("saveId")),
              "BARN-061 %s opens at its trigger with ACTIVATE_HANDTOOL and the %s texts"
              % (o.get("saveId"), "gate" if gate else "door"))
        dur = o.find("animation").get("duration")
        check(dur == ("5" if o.get("saveId").startswith("rolling") else "1.5"),
              "BARN-061 %s takes %s s" % (o.get("saveId"), dur))
    deps = {o.get("saveId"): [(d.get("animatedObjectIndex"), d.get("minTime"), d.get("maxTime"))
                              for d in o.findall("dependency")] for o in objs}
    check(deps["door3"] == [(str(ids.index("slideDoor") + 1), "0", "0")]
          and deps["slideDoor"] == [(str(ids.index("door3") + 1), "0", "0")]
          and all(not v for k, v in deps.items() if k not in ("door3", "slideDoor")),
          "BARN-064 door3 and the sliding door each move only while the other is closed")
    lights = BARN.find("lights")
    groups = lights.findall("group")
    check(len(groups) == 2 and groups[0].get("weatherRequiredFlags") == "NIGHT" and not groups[1].attrib,
          "BARN-062 group 1 at night only, group 2 always on")
    shared = [(s.get("linkNode"), s.get("groupIndex"), s.get("color"), os.path.basename(s.get("filename")))
              for s in lights.findall("sharedLight")]
    red = [s for s in shared if s[3] == "light150W.xml"]
    check(len(red) == 8 and all(s[1] == "1" and s[2] == "1 0 0" for s in red), "BARN-062 eight red 150 W lights in group 1")
    tubes = {s[0]: s[1] for s in shared if s[3] == "fluorescentTube50W.xml"}
    check(tubes == {"tubeLight01": "2", "tubeLight02": "1"}, "BARN-062 tubeLight01 always on, tubeLight02 in group 1")
    real = {q.tag: [(l.get("node"), l.get("groupIndex")) for l in q.findall("light")]
            for q in lights.findall("realLights/*")}
    check(real == {"low": [("realLightsLow", "1"), ("stallLampLight", "2")],
                   "high": [("realLightsHigh", "1"), ("stallLampLightHigh", "2")]},
          "BARN-062 real lights low and high: realLights in group 1, the stall lamp in group 2")


def test_parts():
    parts = BARN.findall("dynamicallyLoadedParts/dynamicallyLoadedPart")
    garage = [p for p in parts if p.get("filename") == "$data/placeables/rudolfHormann/garageWoodRoof/garageWoodRoof.i3d"]
    check(len(garage) == 4 and sorted(p.get("linkNode") for p in garage) == ["garageBody"] * 3 + ["garageSolarLink"],
          "BARN-070 four garage parts, one on garageSolarLink")
    links = [p.get("linkNode") for p in parts]
    check(all(p.get("filename").startswith("$data/") for p in parts), "BARN-071 every loaded part is a game model")
    check("lightSwitch" in links and "controlBox" in links and ["palletLine%d" % i for i in range(1, 7)]
          == [l for l in links if l.startswith("palletLine")]
          and "fleecePallet1" in links and "fleecePallet2" in links and "dressWorkbench" in links,
          "BARN-071 light switch, control cabinet, props, two fleece pallets and six pallet lines")
    cab = [p for p in parts if p.get("linkNode") == "controlBox"]
    check(len(cab) == 1 and cab[0].get("filename") == "$data/placeables/rudolfHormann/controlPanel/controlPanel.i3d",
          "SWITCH-002 the game's control panel is loaded at controlBox")
    doors = [(o.get("node"), o.get("rotationActive")) for o in cab[0].findall("objectChange")] if cab else []
    check(doors == [("0|0", "0 -120 0"), ("0|1", "0 120 0")],
          "BARN-073 the control cabinet's two doors are open, turned -120 and 120 degrees")


NODE_ATTRS = {"node", "startNode", "endNode", "widthNode", "heightNode", "linkNode", "triggerNode", "teleportNode",
              "exactFillRootNode", "shape", "cabinetNode"}


def test_integrity():
    missing, used = [], 0
    for el in BARN.iter():
        if el.tag in ("i3dMapping", "objectChange") or el.tag == "dynamicallyLoadedPart":
            # objectChange inside a dynamic part and the part's own node are paths in the loaded game i3d
            if el.tag == "dynamicallyLoadedPart":
                used += 1
                if el.get("linkNode") not in MAPPINGS:
                    missing.append("linkNode=" + el.get("linkNode"))
                continue
            if el.tag == "objectChange" and el.get("node") is not None and "|" in el.get("node"):
                continue
            if el.tag == "i3dMapping":
                continue
        if el.tag == "storage" and el.get("node") is None:
            continue
        for k, v in el.attrib.items():
            if k in NODE_ATTRS and el.tag not in ("navigation",) or (el.tag == "navigation" and k == "shape"):
                used += 1
                if v not in MAPPINGS:
                    missing.append("%s=%s" % (k, v))
    check(used > 100 and not missing, "BARN-080 every node name has an i3d mapping (missing: %s)" % missing)
    top = list(SCENE)
    wrong = []
    for name, p in MAPPINGS.items():
        comp, rest = p.split(">")
        node = top[int(comp)] if int(comp) < len(top) else None
        for i in (rest.split("|") if rest else []):
            kids = list(node) if node is not None else []
            node = kids[int(i)] if int(i) < len(kids) else None
        if node is None or node.get("name") != name:
            wrong.append(name)
    check(len(MAPPINGS) == 152 and not wrong, "BARN-081 every i3d mapping points to its node (wrong: %s)" % wrong)
    check(BARN.findtext("base/filename") == "placeables/alpacaPRX500/alpacaPRX500.i3d"
          and I3D.find("Shapes").get("externalShapesFile") == "alpacaPRX500.i3d.shapes",
          "BARN-082 the barn loads alpacaPRX500.i3d with alpacaPRX500.i3d.shapes")
    check(BARN.find("prxPalletSize").get("cabinetNode") == "controlBox" and "controlBox" in MAPPINGS,
          "SWITCH-002 the cabinet node is controlBox, which has an i3d mapping")


# ------------------------------------------------------------------------------------------------------ PALLET
def test_fleece_pallet():
    sd = PAL.find("storeData")
    check(PAL.tag == "vehicle" and PAL.get("type") == "pallet", "PALLET-001 a vehicle of the type pallet")
    check(sd.findtext("name") == "$l10n_prx_fleecePallet" and l10n("en")["prx_fleecePallet"] == "Alpaca Fleece",
          "PALLET-001 named Alpaca Fleece")
    check(sd.findtext("category") == "pallets" and sd.findtext("brand") == "NONE"
          and sd.findtext("financeCategory") == "OTHER"
          and sd.findtext("image") == "$data/objects/pallets/woolPallet/store_woolPallet.png",
          "PALLET-001 pallets, brand NONE, finance OTHER, the game's wool pallet image")
    check(sd.findtext("showInStore") == "false" and sd.findtext("canBeSold") == "false" and sd.findtext("price") == "940",
          "PALLET-001 not in the shop, can't be sold, price 940")
    fus = PAL.findall("fillUnit/fillUnitConfigurations/fillUnitConfiguration/fillUnits")
    fu = fus[0].findall("fillUnit") if len(fus) == 1 else []
    check(len(fu) == 1 and fu[0].get("fillTypes") == "ALPACAFLEECE" and fu[0].get("capacity") == "5000"
          and fu[0].get("unitTextOverride") == "$l10n_unit_literShort" and fu[0].get("ignoreFillLimit") == "true",
          "PALLET-002 one fill unit: 5,000 l ALPACAFLEECE, liters, fill limit ignored")
    check(fus[0].get("removeVehicleIfEmpty") == "true" and fus[0].get("removeVehicleDelay") == "0.35",
          "PALLET-002 an empty pallet disappears after 0.35 s")
    base = PAL.find("base")
    size = base.find("size")
    check(base.findtext("typeDesc") == "$l10n_typeDesc_pallet", "PALLET-007 the type description is the game's pallet text")
    check(base.findtext("filename") == "$data/objects/pallets/woolPallet/woolPallet.i3d",
          "PALLET-003 the game's wool pallet model")
    check((size.get("width"), size.get("length"), size.get("height")) == ("1.3", "0.9", "1.3"),
          "PALLET-003 1.3 x 0.9 x 1.3 m")
    comps = base.find("components")
    check(comps.get("maxMass") == "400" and [c.get("mass") for c in comps.findall("component")] == ["60"],
          "PALLET-003 60 kg empty, at most 400 kg")
    check(base.findtext("canBeReset") == "false" and base.findtext("showInVehicleMenu") == "false"
          and base.find("mapHotspot").get("available") == "false" and base.find("input").get("allowed") == "false",
          "PALLET-004 no reset, no vehicle menu, no hotspot, no input")
    pal = PAL.find("pallet")
    objs = [(o.get("node"), o.get("tensionBeltNode")) for o in pal.findall("content/object")]
    check(objs == [("woolBag0%d" % i, "woolBag_Tension0%d" % i) for i in range(1, 5)],
          "PALLET-004 four wool bags with tension belt nodes")
    check(len(pal.findall("texture")) == 3 and pal.find("sounds/unload").get("template") == "palletsFillBag"
          and PAL.find("dynamicMount") is not None, "PALLET-004 three textures, the bag sound, dynamic mount")


def test_pallet_nodes():
    mappings = {m.get("id") for m in PAL.iter("i3dMapping")}
    pal = PAL.find("pallet")
    used = [pal.get("linkNode"), PAL.find("dynamicMount").get("triggerNode")]
    for o in pal.findall("content/object"):
        used += [o.get("node"), o.get("tensionBeltNode")]
    missing = [n for n in used if n not in mappings]
    check(len(used) == 10 and not missing, "PALLET-006 every node name the pallet uses has an i3d mapping (missing: %s)"
          % missing)


def main():
    tests = [v for k, v in sorted(globals().items()) if k.startswith("test_") and callable(v)]
    for t in tests:
        try:
            t()
        except Exception as e:  # a crash in one test is a failure, the others still run
            FAILS.append("%s crashed: %r" % (t.__name__, e))
            print("FAIL %s crashed: %r" % (t.__name__, e))
    print("test_data: %d checks, %d failed" % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())

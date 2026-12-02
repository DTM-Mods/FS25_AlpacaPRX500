"""Offline tests of the mod's Lua scripts (docs/specs: HERD, FOOD, STRAW, PALLET, SWITCH, FENCE, MOD-008).

Each scenario file in tests/lua/ (except stubs.lua) runs in a fresh Lua 5.1 state (lupa): tests/lua/stubs.lua (a
small stand-in for the engine), then the mod's real scripts unchanged, in the modDesc order (extra source files,
then the placeable specializations), then the scenario. The English texts come from the mod's l10n_en.xml.
Usage: python tests/test_scripts.py        (needs: pip install lupa)   exit code 0 = all passed"""
import glob
import os
import re
import sys
import xml.etree.ElementTree as ET

sys.dont_write_bytecode = True
try:
    import lupa.lua51 as lupa_rt  # lupa 2.x ships several Lua versions; the game runs 5.1
except ImportError:  # lupa built without Lua 5.1: the default runtime (5.4/5.5, stricter)
    import lupa as lupa_rt

PROJ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LUA_DIR = os.path.join(PROJ, "tests", "lua")
# GIANTS Lua knows `continue`; same transformation as .github/ci/fs25_mod.py (line numbers stay)
CONTINUE_RE = re.compile(r"(?<![\w.:'\"])continue(?![\w])")

FAILS = []
COUNT = [0]


def check(ok, msg):
    COUNT[0] += 1
    if not ok:
        FAILS.append(msg)
        print("FAIL " + msg)


def read(fn):
    with open(fn, encoding="utf-8") as fh:
        return fh.read()


def mod_scripts():
    """The scripts in the modDesc order, and the specialization name -> class name pairs."""
    md = ET.parse(os.path.join(PROJ, "modDesc.xml")).getroot()
    files = [s.get("filename") for s in md.findall("extraSourceFiles/sourceFile")]
    specs = []
    for s in md.findall("placeableSpecializations/specialization"):
        files.append(s.get("filename"))
        specs.append((s.get("name"), s.get("className")))
    return files, specs


def english_texts():
    root = ET.parse(os.path.join(PROJ, "l10n", "l10n_en.xml")).getroot()
    return {e.get("k"): e.get("v") for e in root.iter("e")}


LOADER = '''
return function(source, name)
    local chunk, err = loadstring(source, name)
    if chunk == nil then error(err) end
    chunk()
end
'''


def run_scenario(fn):
    lua = lupa_rt.LuaRuntime(unpack_returned_tuples=True)
    load = lua.execute(LOADER)
    load(read(os.path.join(LUA_DIR, "stubs.lua")), "@tests/lua/stubs.lua")
    g = lua.globals()
    for k, v in english_texts().items():
        g.TEXTS[k] = v
    files, specs = mod_scripts()
    for rel in files:
        load(CONTINUE_RE.sub("do end", read(os.path.join(PROJ, rel))), "@" + rel)
    for name, cls in specs:
        g.SPEC_CLASSES[name] = g[cls]
    load(read(fn), "@tests/lua/" + os.path.basename(fn))
    failed = list(g.FAILED.values())
    for msg in failed:
        FAILS.append(msg)
        print("FAIL " + msg)
    checks = int(g.CHECKS)
    COUNT[0] += checks
    check(checks >= 5, "%s ran (%d checks)" % (os.path.basename(fn), checks))


def main():
    scenarios = sorted(f for f in glob.glob(os.path.join(LUA_DIR, "*.lua")) if not f.endswith("stubs.lua"))
    check(len(scenarios) >= 6, "the Lua scenario files are there (%d)" % len(scenarios))
    for fn in scenarios:
        try:
            run_scenario(fn)
        except Exception as e:  # a Lua error is a failure, the other scenario files still run
            FAILS.append("%s crashed: %s" % (os.path.basename(fn), e))
            print("FAIL %s crashed: %s" % (os.path.basename(fn), e))
    print("test_scripts: %d checks, %d failed" % (COUNT[0], len(FAILS)))
    return 1 if FAILS else 0


if __name__ == "__main__":
    sys.exit(main())

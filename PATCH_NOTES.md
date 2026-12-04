<p align="center">
  <img src="https://raw.githubusercontent.com/DTM-Mods/.github/main/assets/patch-notes.jpg" alt="Patch notes" width="100%">
</p>

# Alpaca PRX500 – Patch notes

## 1.17.2.7

- Fixed: in multiplayer, the server passed a pallet size change for a barn it doesn't know (or that hasn't finished loading) on to every other player. It now drops it, like the players' games already did.
- The README calls the upkeep $268 a month, the same as the description (GIANTS' "Monthly upkeep"); it said $268/day.
- Code cleanups without any change in the game: the alpaca fence loading passes on the game's return value, an unused counter removed.

## 1.17.2.6

- Fixed: the straw bedding row in the barn's info screen ("Straw Bedding (97.5% production, 2,180 l/day)") was partly English in every language; the whole row is now translated (all 27 languages).
- Fixed: on a map where the alpacas' grass and hay share one food group, that group ended with the sheep's hay effectiveness even when it holds grass. It now takes the value of what it holds (grass first), set once.
- Fixed: a barn that reports no straw capacity now still uses up the straw in its storage.

## 1.17.2.5

- Description in GIANTS' ModHub layout (category, price, upkeep or hotkeys at the top).

## 1.17.2.4

- Updated for the current game version: modDesc descVersion 116 (the game build of 2026-10-27; GIANTS TestRunner 0.9.24 accepts only 116).

## 1.17.2.3
- Meets the GIANTS ModHub checks (TestRunner): textures, icon and modDesc brought up to date.
- Errors are no longer hidden: they show in the log.

## 1.17.2.2 – 2026-11-13 – All 27 game languages

Untested in game.

- The mod description is now in **all 27 languages of the game** (before: English only; the ModHub upload form fills its English, German and French boxes from it, so German and French showed the English text). The English one is the cleaner ModHub text.
- The in-game texts are translated into all 27 languages too: the shop line, "Alpaca Fleece", "Straw Bedding" and the pallet size menu. They live in `l10n/l10n_XX.xml` (the GIANTS layout) instead of modDesc.xml. The pallet size shows in the local number format (5,000 l / 5.000 l / 5 000 l / 5 000 л).
- German and French were written with care; the other languages are machine-quality and welcome a native speaker's check.

## 1.17.2.1 – 2026-11-13 – Author name

- The author now shows as **DTM Mods, PropaineX** in the mod list.

## 1.17.2.0 – 2026-11-08 – Release build

Tested in game (single player).

- Test log lines removed (hourly straw line, pallet switch lines, pallet spawn line). The log only gets the one-line food summary at map load and real warnings.

## 1.17.1.0 – 2026-11-08 – Pallet menu on R

- The pallet size menu at the cabinet opens with **R** (the game's "activate object" key) instead of left click.

## 1.17.0.0 – 2026-11-08 – Pallet size menu

Untested in game.

- The cabinet prompt now shows the current setting: **"Fleece pallet size (now 5,000 l)"**.
- Pressing the key opens a **small menu** (the game's own choice window) where you pick **2,000 l or 5,000 l**.

## 1.16.7.0 – 2026-11-08 – One press, one flip

- **Pallet size switch works in game** (prompt shows at the cabinet, key flips it).
- Fixed: one key press could flip it twice (back to where it started). Now one press = one flip.

## 1.16.6.0 – 2026-11-08 – Marker at the pallet switch

Untested in game.

- A floating **exclamation-mark circle** now marks the spot in front of the pallet size cabinet (the game's own marker, like the paw print for animals).

## 1.16.5.0 – 2026-11-08 – Pallet switch prompt, fourth fix

Untested in game.

- The cabinet prompt now registers its key the same way the barn's doors do (same key as "Open door"), so it shows on screen.

## 1.16.4.0 – 2026-11-08 – Pallet switch prompt, third fix

Untested in game.

- The cabinet prompt now tells the game it can be used (the game's own prompts do the same), so it should appear and respond to the activate key.

## 1.16.3.0 – 2026-11-08 – Pallet switch prompt, second fix

Untested in game.

- The switch now uses the game's own player position and shows the prompt within 2 m of the cabinet (any side).
- Temporary log lines show the distance to the cabinet, to confirm it in game.

## 1.16.2.0 – 2026-11-08 – Pallet switch prompt fixed

Untested in game.

- **Fixed: no prompt at the cabinet.** The switch no longer uses an invisible trigger box; the prompt now shows whenever you stand within about 1.5 m of the front of the cabinet.

## 1.16.0.0 – 2026-11-08 – Pallet size switch at the cabinet

Untested in game.

- **Fleece pallet size is now switched at the control cabinet** in the old milk-cooler room: stand in front of it and press the activate key to flip between **5,000 l and 2,000 l**. New pallets spawn at the chosen size.
- Works on barns already placed; the setting is saved with the barn and shared in multiplayer. Default 5,000 l.
- The shop option from 1.15.0.0 is removed (replaced by the switch).

## 1.15.1.0 – 2026-11-08 – 5,000 l pallet weight

Untested in game.

- **5,000 l fleece pallets weigh at most 400 kg** when full (was 1,500 kg), the same as the DLC's 2,000 l pallet.

## 1.15.0.0 – 2026-11-08 – Pallet area forward, pallet size option

Untested in game.

- **Pallet area slid forward 0.8 m** toward the posts on the open side (same size, still 2 rows), so the back row is easier to reach. The white lines, spawn rows and pallet icon all moved.
- **New shop option "Fleece pallet size": 2,000 l or 5,000 l** (default 5,000 l). 2,000 l uses the DLC's own fleece pallet.
- Barns already placed keep 5,000 l (the default).

## 1.14.4.0 – 2026-11-08 – Smaller footprint behind the garage

Untested in game.

- **Footprint cut back** behind the garage: the ground cleared, leveled and checked for room now ends about 1.5 m past the garage roof instead of about 9 m. More of that land stays as field or grass.

## 1.14.3.0 – 2026-11-08 – Waiting fleece comes out

Untested in game.

- **Fixed: fleece that didn't fit at shearing never came out.** It waits in the barn ("not enough room" warning), but the game only retried the spawn when the animals make fleece every hour, which alpacas don't. While fleece is waiting, the barn now checks for room **every 5 seconds** and spawns it as soon as a pallet fits.
- Nothing was lost: fleece already waiting (e.g. 10,335 l in the test save) comes out after the update.

## 1.14.2.0 – 2026-11-08 – Straw bedding goes down

Untested in game.

- **Fixed: straw bedding never went down.** The straw was taken through the barn's loading point, which was removed together with milk and slurry, so nothing was ever taken. It's now taken straight from the barn's storage: about 91 l per in-game hour for 113 alpacas (2,180 l a day).
- The hourly straw line stays in the log for now, to confirm it in game.

## 1.14.1.0 – 2026-11-08 – Productivity shows bonuses; straw check

Untested in game.

- **Productivity row** on the barn's info screen now shows the real total with the straw bedding and hay bonuses (e.g. **110%** with full bedding), instead of stopping at 100%.
- **Straw not going down (being investigated):** the log now gets one line per in-game hour with the straw level before and after, to find out why it stays full.

## 1.14.0.0 – 2026-11-08 – Hay 105%

Untested in game.

- **Hay is worth 5% more** than the sheep's hay value: shown as **Hay (105%)** on the barn's info screen.
- How it works: the part of each hour's food that was hay adds up to **+5% fleece output** (all hay = +5%, half hay = +2.5%).
- Done as an output bonus (like the straw bedding) so the barn stays safe in multiplayer.

## 1.13.0.0 – 2026-11-08 – 5,000 l fleece pallets

Untested in game.

- **Fleece pallets from this barn hold 5,000 l** (the DLC's own fleece pallet holds 2,000 l).
- They use the game's wool-bag pallet look, filled with alpaca fleece; not sold in the shop.
- Fleece pallets already made before this version stay at 2,000 l.

## 1.12.0.0 – 2026-11-08 – Food at sheep %, pallets stack 2 high

Untested in game.

- **Food effectiveness matches the sheep on the map.** Alpaca grass gets the sheep's grass %, alpaca hay gets the sheep's hay %. On maps where sheep get 100% for both, **Grass and Meadow (pasture) are 100%** for alpacas too.
- **Fleece pallets can stack 2 high** on the 6 spawn rows in the garage (each spawn spot allows up to 4 m; a fleece pallet is about 1.8 m).

## 1.11.2.0 – 2026-11-08 – Food fix

Untested in game.

- **Trough food now gets eaten.** On maps where sheep keep grass and hay in one food group, fresh grass was counted as alpaca *hay* (100%). The pasture supplies fresh grass, so the alpacas grazed it as top food and never touched the trough.
- Food types are now sorted one by one: dry grass, dry alfalfa and dry clover are **Hay**; fresh grass, alfalfa and clover are **Grass**.
- As a result **Meadow** (pasture) counts as Grass at **60%**.
- Like before, this applies to every alpaca barn while this mod is loaded.

## 1.11.1.0 – 2026-11-08 – Round lamp removed

Untested in game.

- **Round ceiling lamp removed** from the shearing room.
- The room's existing **tube light** is now the one that's **always on** (day and night); before, it only came on at night.

## 1.11.0.0 – 2026-11-08 – Shelf, flowers and ceiling light

Untested in game.

- **Wall shelf** on the back wall of the shearing room, left of the wagon wheel.
- **Box of red geraniums** on the shelf.
- **Small ceiling lamp** in the shearing room, **always on** (day and night).

## 1.10.4.0 – 2026-11-08 – Fleece pallet moved

Untested in game.

- **Fleece pallet** in the shearing room moved to the front of the rope pile, at the edge of the stall.

## 1.10.3.0 – 2026-11-08 – Wagon wheel, fleece pallet by the ropes

Untested in game.

- **Old wagon wheel** hangs flat on the back wall of the shearing room.
- **One fleece pallet** moved into the shearing room, right up against the rope pile. The other stays in the corridor.

## 1.10.2.0 – 2026-11-08 – Ropes on the floor, fleece pallets

Untested in game.

- **Halter ropes** taken off the wall (they showed through to the other side); now a pile on the floor of the shearing room.
- **Two fleece pallets** stand on the floor in the corridor by the shearing room, for looks only.

## 1.10.1.0 – 2026-11-08 – Shearing room fixes

Untested in game.

- **Halter ropes** no longer go through the back wall; moved out to hang in front of it.
- **Broom** taken off the workbench; it now stands on the floor in the corner by the window, leaning against the wall.

## 1.10.0.0 – 2026-11-08 – Shearing room and pallet bays

Untested in game.

- **Shearing room** (the old milking stall) is furnished:
  - a workbench with tools and a blade
  - a wooden table with tools, and a stool
  - halter ropes hanging on the back wall
  - The middle stays clear for shearing.
- **Pallet area** in the garage:
  - White painted lines frame it, in 3 bays.
  - The game's floating pallet icon hangs over it.
- **Pallet spawn height** lowered to just above the garage floor (they were set 0.3 m up).
- All new items are base-game models: no extra download size, and they work on every map.

## 1.9.3.0 – 2026-11-08 – Meadow same as grass

Untested in game.

- **Meadow** (pasture grazing) now counts the same as grass: 60% instead of 100%, matching whatever grass is on the map.
- Like the grass/hay food change, this applies to every alpaca barn while this mod is loaded, because the food list belongs to the animal.

## 1.9.2.0 – 2026-11-08 – Pasture fix and shop picture

Untested in game.

- **Pasture can be customized again.** The alpaca fence from the Beans & Alpacas DLC didn't load, so there was no pasture to set when placing the barn. This also caused the "Navigation mesh node not defined" error, because the alpacas' walking area is built from the fence outline.
- **Shop picture:** transparent background, like the other buildings in the list (the green is gone).
- **Unchanged:** the mod icon in the mod list.

## 1.9.1.0 – 2026-11-08 – First build

Untested in game.

- New placeable: **Alpaca PRX500**, a large alpaca barn built on the Hörmann barn, with its own covered fleece pallet shed.
- **Needs the Beans & Alpacas DLC.**
- **Alpacas:** holds at least 100.
- **Shearing:** spot in the old milking stall.
- **Fleece:** comes out as pallets (up to 8) on 6 rows inside an Open Wooden Garage next to the barn, open side facing the barn, on a 7 × 16 m concrete pad.
- **Food:** grass and hay, the same as sheep on any map (including alfalfa, clover and map crops). Holds 360,000 l.
- **Straw bedding:**
  - Holds 120,000 l.
  - Used up every day at the same rate pigs use straw.
  - Production follows the bedding level in a straight line: 110% when full, 85% when empty (half full = 97.5%).
  - No manure.
- **Water:** automatic; you pay for the water used.
- **Not in this barn:** no milk, no slurry, no manure.
- **Solar panels:** one shop option for the barn and the garage together: +$82,500, up to $287 an hour in full sun (less in winter, rain and at night).
- **Price:** $268,200. **Upkeep:** $268 a day.
- **Footprint:** 65 × 28.5 m, the same as the Fed goat barns. The placement check covers the whole building, garage included.

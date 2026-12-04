# Mod package (MOD)
What modDesc.xml tells the game, the texts the mod brings in 27 languages, the description and README figures, and
what the built zip contains. The mod adds one placeable, the Alpaca PRX500 barn, built on the Beans & Alpacas DLC's
alpaca husbandry, plus its own 5,000 l fleece pallet.

## modDesc
- **MOD-001** The mod list shows the title "Alpaca PRX500" (English only, so every language shows the same title)
  and the author "DTM Mods, PropaineX".
- **MOD-002** modDesc.xml has descVersion 116 (the current game version; GIANTS TestRunner 0.9.24 accepts only 116).
- **MOD-003** The mod declares multiplayer support (`<multiplayer supported="true">`), so it runs on a dedicated
  server.
- **MOD-004** The mod has exactly one dependency, the Beans & Alpacas DLC (`pdlc_beansAndAlpacasPack`).
- **MOD-005** The mod icon is `icon_AlpacaPRX500.dds`: 512x512, DXT1, without mipmaps.
- **MOD-006** The extra source files are `scripts/PRXAlpacaFood.lua`, then `scripts/PRXAlpacaFence.lua`.
- **MOD-007** The mod registers five placeable specializations, in this order: `prxRandomCapacity`
  (`PRXRandomCapacity`), `prxStrawBedding` (`PRXStrawBedding`), `prxPalletStack` (`PRXPalletStack`), `prxHayBonus`
  (`PRXHayBonus`) and `prxPalletSize` (`PRXPalletSize`), each from `scripts/<class name>.lua`.
- **MOD-008** The placeable type `alpacaPRX500` is the DLC's `pdlc_beansAndAlpacasPack.alpacaHusbandry` (class
  `Placeable` from `$dataS/scripts/placeables/Placeable.lua`) plus those five specializations in the same order, so
  the overwritten hourly output step runs the hay bonus around the pallet retry around the straw bedding around the
  game's step. The barn's XML uses that type.
- **MOD-009** The mod has two store items: `placeables/alpacaPRX500/alpacaPRX500.xml` (the barn) and
  `placeables/alpacaPRX500/fleecePallet5000.xml` (the pallet).

## Texts
- **MOD-010** The texts live in `l10n/l10n_<language>.xml` (`<l10n filenamePrefix="l10n/l10n">`): 27 files, one per
  game language (br cs ct cz da de ea en es fc fi fr hu id it jp kr nl no pl pt ro ru sv tr uk vi), each with the
  same ten keys.
- **MOD-011** The English texts are: shop name "Alpaca PRX500", shop function "Animal pen for alpacas (holds at
  least 100)", pallet name "Alpaca Fleece", condition row "Straw Bedding" and its line
  "%s (%s%% production, %s l/day)" (STRAW-032), prompt "Fleece pallet size (now %s)",
  dialog title "Fleece pallet size", dialog text "Now: %s. New fleece pallets spawn at the size you choose." and the
  sizes "2,000 l" and "5,000 l".
- **MOD-012** Every language writes the two sizes in its own number format (German "5.000 l", French "5 000 l",
  Russian "5 000 л") and keeps exactly one `%s` in the prompt and in the dialog text, and exactly three `%s` and
  one `%%` in the straw bedding row.
- **MOD-013** The Canadian French texts differ from the French ones (the liter symbol "L"), so no language file
  copies another.
- **MOD-014** The mod adds no input bindings, actions or console commands: the pallet size switch uses the game's
  own "activate object" action (SWITCH-022).

## Description
- **MOD-020** modDesc has a description in each of the 27 languages of the l10n files.
- **MOD-021** The English and the German description start with GIANTS' placeable template, in this order:
  "Category", "Price", "Monthly upkeep", "Production recipe", "Configurations" (German "Kategorie", "Preis",
  "Monatliche Unterhaltskosten", "Produktionsrezepte", "Konfigurationen").
- **MOD-022** The template's figures match the data: price "$268,200" / "268.200 €" (store price), upkeep "$268" /
  "268 €" (the store's daily upkeep), pallets "2,000 l or 5,000 l" / "2.000 l oder 5.000 l" (the 5,000 l pallet's
  capacity), "13 colors" / "13 Farben" (the color configurations) and solar panels "+$82,500" / "+82.500 €" (the
  solar configuration's price).
- **MOD-023** The English description's other figures match the data and the scripts: at least 100 alpacas (the
  lowest random herd size), 6 rows (the spawn places), stacking 2 high, 360,000 l of food (the food capacity), hay up
  to +5% (the hay bonus), 120,000 l of straw (the straw capacity), 110% when full and 85% when empty (the straw
  factors), and R at the cabinet.
- **MOD-024** The English and the German description end with a changelog whose first entry is the current version
  in modDesc.xml.
- **MOD-025** No modder name (DTM, PropaineX, Fennell) appears in the descriptions, the l10n texts or the texts of
  the barn's and the pallet's XML; the author field is the only place.

## README and patch notes
- ~~**MOD-030**~~ Retired in 1.17.2.7, replaced by MOD-032 (the README called the upkeep "$268/day" while the
  description, following GIANTS' template, calls the same value "Monthly upkeep").
- **MOD-031** PATCH_NOTES.md has a section for the current version in modDesc.xml (the release notes come from it).
- **MOD-032** The README's figures match the data and the scripts: at least 100 alpacas, 6 rows, 360,000 l of
  food, 120,000 l of straw, 110% when full and 85% when empty, price $268,200 and upkeep $268 a month (the store's
  `dailyUpkeep`, named per month like the description's "Monthly upkeep", MOD-021/022); the README never calls it
  per day.
- **MOD-033** The ModHub upload sheet (`modhub/README.md`) shows the current version in modDesc.xml, and its English,
  German and French texts are modDesc's descriptions of those languages without the changelog.

## The zip
- **MOD-040** The build's zip is named `FS25_AlpacaPRX500.zip`: build.yml sets no `zip-name`, so it is the
  repository's name.
- **MOD-041** Every file the mod names without `$data` exists in the repository: the scripts and store items in
  modDesc, the icon, the barn's i3d and its `.shapes`, and the shop image (the XML names the `.png`; the mod ships
  the `.dds` the game loads in its place). Every file the barn's i3d names is a game file (`$data`).
- **MOD-042** The shipped scripts use no `pcall` or `xpcall` (GIANTS ModHub) and have no line over 200 characters.

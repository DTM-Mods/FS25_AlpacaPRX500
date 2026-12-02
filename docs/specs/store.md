# Shop entry (STORE)
How the barn appears in the shop and which configurations it offers. The values live in the `<storeData>`,
`<colorConfigurations>` and `<solarPanels>` of `placeables/alpacaPRX500/alpacaPRX500.xml`.

## Shop entry
- **STORE-001** The shop lists the barn as "Alpaca PRX500" (`$l10n_prx_alpacaPRX500`), brand Rudolf Hörmann
  (`RUDOLFHOERMANN`), in the category Animal Pens (`animalpens`); the construction brush puts it under husbandry,
  animals, tab Alpacas.
- **STORE-002** The price is 268,200, the daily upkeep 268 and the lifetime 1,000.
- **STORE-003** The shop's function lines are "Animal pen for alpacas (holds at least 100)"
  (`$l10n_prx_function_alpacaPen`), then the game's adjustable meadow text (`$l10n_function_adjustableMeadow`).
- **STORE-004** The shop image is `store_alpacaPRX500`: the XML names the `.png`, the mod ships the `.dds` the game
  loads in its place, 512x512, DXT5, without mipmaps.
- **STORE-005** The barn can be renamed (`canBeRenamed`).
- **STORE-006** The shop image shows the barn and the garage on a transparent background. [manual]

## Configurations
- **STORE-010** The barn has 13 color configurations on the material slot `mainColor_mat`, in this order: Rudolf
  Hörmann green, beige, red, blue, dark gray, light gray, white aluminum, gray aluminum, oxide red, dark wood, bright
  wood, light green and dark beige (the game's `RUDOLFHOERMANN_*` colors).
- **STORE-011** The solar panels have two configurations: "No" (`$l10n_ui_no`, inactive, hides the barn's
  `solarPanels` and the garage's `garageSolarLink`) and "Yes" (`$l10n_ui_yes`, active, +82,500, income up to 287
  per hour).
- **STORE-012** The barn has no other configurations: the pallet size is chosen at the cabinet (SWITCH-024), not in
  the shop.

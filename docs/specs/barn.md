# Barn data (BARN)
The barn itself, as `placeables/alpacaPRX500/alpacaPRX500.xml` and `alpacaPRX500.i3d` define it: the base-game
Rudolf Hörmann barn turned into an alpaca husbandry, with a straw store, a fleece pallet area in an open wooden
garage beside it, and a shearing room in the old milking stall. The game's and the DLC's husbandry code runs it; the
mod's scripts change only what the other areas say.

## Placement
- **BARN-001** Placing the barn uses manual rotation only (no random rotation) and one test area that must be free.
- **BARN-002** Placing it clears one area, levels one area to dirt and paints one area as concrete; leveling is
  required, with a smoothing distance of 10, a slope of at most 75 and an edge angle of at most 30.
- **BARN-003** The barn has two indoor areas, and one area (the same nodes) where tipping occlusion and the AI
  update when it is placed.
- **BARN-004** The map shows the barn with the game's ALPACA hotspot, with a teleport point, and the barn has an info
  trigger.

## Animals
- **BARN-010** The husbandry saves under the id `Animals_ALPACA` without statistics; it keeps alpacas (type
  `ALPACA`), its own capacity is 100 (base and maximum; the script picks the real one, HERD-010), and at most 20
  alpacas are shown.
- **BARN-011** The alpacas walk on the navigation mesh `navMeshShape` and are bought and sold at the loading
  trigger.
- **BARN-012** The barn has a shearing spot (`shearingTrigger`, in the old milking stall) and a wildlife deterrent.
- **BARN-013** Four floating marker icons show the food, the animals, the pallets and the pallet size switch (the
  game's exclamation mark marker, on `markerPalletSwitch`).

## Food and water
- **BARN-020** The trough holds 360,000 l of food at nine food places, shown by a food heap (default fill type
  `DRYGRASS_WINDROW`, capacity 10,000); it is filled through an unload trigger and a bale trigger.
- **BARN-021** Water is automatic (the game charges for the water used), at one water place.
- **BARN-022** The barn makes no milk (`hasMilkProduction="false"`) and has no liquid manure, manure or straw block
  of the game's husbandry: no slurry, no manure, and the game itself uses no straw.

## Straw storage
- **BARN-030** The barn's storage holds only straw, 120,000 l, and is not an extension.
- **BARN-031** Straw is delivered at an unloading station that takes only straw (exact fill root
  `exactFillRootNodeStraw`), supports extensions, reaches storages within 50 m and is hidden from the prices menu.
- **BARN-032** The straw plane (`strawPlane`) moves from -0.185 (empty) to 0 (full) without a color change
  (`<prxStrawBedding>`, STRAW-040).

## Pallets
- **BARN-040** One pallet spawner makes alpaca fleece (`ALPACAFLEECE`) pallets, at most 8, on six spawn places
  (`palletArea1` to `palletArea6`, each from its start to its end node); its default pallet is the mod's
  `placeables/alpacaPRX500/fleecePallet5000.xml`.

## Fence and pasture
- **BARN-050** The fence is the DLC's alpaca fence (`placeables/fences/alpacaFence/alpacaFence.xml`, loaded by
  FENCE-001), with one customizable section `SEGMENT` through four nodes.
- **BARN-051** The meadow's GRASS and MEADOW can be eaten from `greenMiddle` to `harvestReady` and are eaten down to
  `greenSmall`; a new pasture is created as MEADOW at `greenSmall` on grass ground, without weeds.

## Doors and lights
- **BARN-060** The barn has eight doors, saved by these ids in this order: `milk`, `rollingDoor1`, `rollingDoor2`,
  `door1`, `door2`, `door3`, `door4`, `slideDoor`.
- **BARN-061** Each door opens and closes at its trigger with the game's "use hand tool" action
  (`ACTIVATE_HANDTOOL`) and the game's open/close door texts (gate texts for the two rolling doors and the sliding
  door); the rolling doors take 5 seconds, the others 1.5.
- **BARN-062** The lights have two groups: group 1 is on at night only, group 2 (the shearing room's tube light
  `tubeLight01`) is always on. Group 1 has eight red 150 W lights and the other tube light. The real lights follow
  the same groups at low and high light quality: `realLightsLow` and `realLightsHigh` in group 1, the shearing room's
  stall lamp (`stallLampLight`, `stallLampLightHigh`) in group 2.
- **BARN-063** The doors move, sound and light the barn the way the base-game barn does. [manual]
- **BARN-064** `door3` and the sliding door block each other: each one moves only while the other is closed.

## Garage and props
- **BARN-070** The pallet area is covered by the game's Open Wooden Garage (`garageWoodRoof.i3d`, four parts), one
  part of which carries the garage's solar panels (`garageSolarLink`, STORE-011).
- **BARN-071** The light switch, the control cabinet (the game's control panel), the shearing room props, the two
  decorative fleece pallets and the six white pallet lines are game models loaded at run time (all `$data`), so the
  mod ships none of them.
- **BARN-072** The shearing room, the garage and the pallet bays look right and nothing floats or clips. [manual]
- **BARN-073** The control cabinet (the game's control panel at `controlBox`) is loaded with its two doors open,
  turned -120 and 120 degrees.

## Data integrity
- **BARN-080** Every node name the barn's XML uses (node, startNode, endNode, linkNode, triggerNode and the other
  node attributes) has an i3d mapping.
- **BARN-081** Every i3d mapping points to the node of the same name in `alpacaPRX500.i3d`.
- **BARN-082** The barn loads `placeables/alpacaPRX500/alpacaPRX500.i3d`, whose shapes are in
  `alpacaPRX500.i3d.shapes`.

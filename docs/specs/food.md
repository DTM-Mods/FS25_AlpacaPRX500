# Alpaca food (FOOD)
`scripts/PRXAlpacaFood.lua` gives alpacas the grass and hay that sheep eat on the map, at the sheep's effectiveness;
`scripts/PRXHayBonus.lua` (the specialization `prxHayBonus`) makes hay worth 5% more as a fleece bonus. The food
list belongs to the animal type, so while the mod is loaded its rules apply to every alpaca barn on the map, the
DLC's own included.

## When it runs
- **FOOD-001** The food rules are applied when the map has loaded (a mod event listener's `loadMap`, on the server
  and on every client) and again when an Alpaca PRX500 loads (HERD-012); after one complete run, further calls
  change nothing.
- **FOOD-002** Without a mission, an animal food system or an animal system, without the ALPACA or SHEEP animal
  type, or without their food lists or groups, nothing changes and a later call tries again.

## The alpaca groups
- **FOOD-010** The alpaca Grass group is the first alpaca food group holding grass (`GRASS_WINDROW`), the Hay group
  the first holding hay (`DRYGRASS_WINDROW`); when only one of them exists, it serves as both.
- **FOOD-011** When no alpaca group holds grass or hay, the log warns "[Alpaca PRX500] Alpaca food list has no grass
  or hay group; food not changed", the food stays as it is and later calls don't try again.

## Sorting the sheep's food
- **FOOD-020** Every fill type in every sheep food group is sorted on its own: from a sheep group with hay but no
  grass it goes to the alpaca Hay group, from one with grass but no hay to the Grass group, and from a group with
  both, names starting with `DRY` go to Hay and all others to Grass. Sheep groups with neither grass nor hay are
  skipped.
- **FOOD-021** A fill type is added only when no other alpaca group already has it and its target group doesn't
  have it yet, so no fill type is in two alpaca groups or twice in one.
- **FOOD-022** The log lists what was added as "[Alpaca PRX500] Alpacas now also eat (same as sheep): " followed by
  "<fill type> -> <group title>" entries, or says "[Alpaca PRX500] Alpaca grass/hay already matches sheep; nothing
  added".

## Effectiveness
- **FOOD-030** The alpaca Grass group gets the effectiveness of the first sheep group holding grass that has one,
  and the Hay group that of the first such sheep group holding hay; each change is logged as "[Alpaca PRX500] Alpaca '<group>'
  effectiveness <old>% -> <new>% (same as sheep)". A group keeps its value when the sheep have no such group, and an
  unchanged value is not logged.
- **FOOD-031** The meadow (pasture) row follows the Grass group's effectiveness, so the pasture counts as grass, not
  as hay, and the alpacas still eat from the trough. [manual]
- ~~**FOOD-032**~~ Retired in 1.17.2.6, replaced by FOOD-033 (a group serving as both ended with the sheep's hay
  value, and the grass value was lost).
- **FOOD-033** When one alpaca group serves as both Grass and Hay (FOOD-010), it is set once: to the sheep's grass
  value when it holds grass itself, to the sheep's hay value when it holds only hay. When the sheep have no group for
  that one, it takes the other value; with neither it keeps its own. At most one change is logged.

## Hay bonus
- **FOOD-040** The specialization `prxHayBonus` needs the game's husbandry food specialization
  (`PlaceableHusbandryFood`); it overwrites `removeFood`, `updateOutput` and `getFoodInfos` and starts each barn with
  nothing eaten (`onLoad`).
- **FOOD-041** On the server, food the alpacas eat (more than 0 l) adds to the hour's total, and also to the hour's
  hay when its fill type is in the alpaca Hay group; clients count nothing. The eaten amount is passed on unchanged.
- **FOOD-042** The hourly output step multiplies the production factor by 1 + 0.05 x the hay share of the hour's
  food (share held to 0..1): all hay = +5%, half hay = +2.5%, no food eaten = no bonus. After each step the hour's
  amounts start again from 0 and the bonus is kept for the info screen (STRAW-031).
- **FOOD-043** The barn's food info shows the Hay row as "<Hay title> (<Hay effectiveness + 5>%)", e.g. "Hay (105%)";
  the other rows and an unknown Hay group leave the game's rows as they are.
- **FOOD-044** Before the food rules have run (no Hay group known), no eaten food counts as hay.

# Straw bedding (STRAW)
The specialization `prxStrawBedding` (`scripts/PRXStrawBedding.lua`). Straw goes into the barn's storage
(BARN-030) and is used up every day at the rate pigs of the same age use straw, without making manure. The bedding
level sets the fleece production in a straight line from 85% (empty) to 110% (full).

## Specialization
- **STRAW-001** The specialization needs the game's husbandry specialization (`PlaceableHusbandry`); it overwrites
  `updateOutput` and `getConditionInfos`, listens to `onLoad`, `onFinalizePlacement`, `onDelete` and
  `onHusbandryAnimalsUpdate`, and registers the fill plane paths under `placeable.prxStrawBedding.strawPlane`.

## Daily use
- **STRAW-010** Whenever the herd changes, the barn's straw use per day is the sum over its animal groups of the pig
  straw use per day at the group's age times the group's number of animals.
- **STRAW-011** The pig straw use is the straw curve of the first PIG subtype that has one; it is looked up once and
  kept.
- **STRAW-012** Without a PIG straw curve the barn uses no straw, and the log warns once "[Alpaca PRX500] No pig
  straw usage found; straw bedding will not go down".
- **STRAW-013** In each hourly output step the server takes the day's use / 24 x the game's time adjustment straight
  from the barn's storage (the barn has no loading station), never more than is there; with no straw or no use it
  takes nothing. Clients take nothing.

## Production
- **STRAW-020** The hourly production factor is multiplied by 0.85 + 0.25 x the bedding level (fill level /
  capacity, held to 0..1): empty = 85%, half full = 97.5%, full = 110%. The level is the one before this hour's straw
  is taken.
- ~~**STRAW-021**~~ Retired in 1.17.2.6, replaced by STRAW-022 (a barn without straw capacity took no straw).
- **STRAW-022** A barn without straw capacity (none or 0 l) counts as empty (85%), but straw in its storage is still
  used up as in STRAW-013.

## Info screen
- ~~**STRAW-030**~~ Retired in 1.17.2.6, replaced by STRAW-032 (the words "production" and "l/day" were English in
  every language).
- **STRAW-032** The barn's condition info gets a row whose title is the l10n text `prx_strawBeddingRow` filled with
  the "Straw Bedding" title, the factor in % (1 decimal) and the liters per day (0 decimals), in English "<Straw
  Bedding> (<factor>% production, <liters> l/day)", in German "<Stroh-Einstreu> (<factor>% Produktion, <liters>
  l/Tag)"; without that text it falls back to the English. The row's value is the straw level and its bar is the
  bedding level (not inverted).
- **STRAW-031** The game's Productivity row shows the real total, the game's productivity x the straw factor x the
  last hay bonus (FOOD-042), as "<percent, 0 decimals> %", instead of stopping at 100%.

## Straw plane
- **STRAW-040** The straw plane follows the bedding level: it starts at 0 when the barn loads, is set when the barn
  is placed, after each hourly step on the server, and every 2,000 ms on a client (clients don't run the hourly
  step). A barn without a straw plane in its XML gets none.
- **STRAW-041** Removing the barn stops the client's straw plane updates and deletes the straw plane.
- **STRAW-042** The straw in the pens rises and falls with the bedding level. [manual]

# Herd size (HERD)
The specialization `prxRandomCapacity` (`scripts/PRXRandomCapacity.lua`). The server picks how many alpacas the barn
holds when it is first built; the number is saved with the savegame and sent to every player, so it never changes
afterwards.

## Specialization
- **HERD-001** The specialization needs the game's husbandry animals specialization
  (`PlaceableHusbandryAnimals`): its prerequisites are met only when that is there.
- **HERD-002** It overwrites `getMaxNumOfAnimals`, listens to `onLoad`, `onReadStream` and `onWriteStream`, and
  registers the savegame value `#maxNumAnimals` (an integer).

## Capacity
- **HERD-010** A new barn picks its capacity at random, a whole number from 100 to 125 (both included).
- **HERD-011** The barn's maximum number of animals is the picked capacity; without one, the game's own value
  counts.
- **HERD-012** Before picking, loading the barn applies the alpaca food rules (FOOD-001), so the barn builds its food
  list with the sheep's grass and hay.

## Savegame and multiplayer
- **HERD-020** The capacity is saved with the barn as `maxNumAnimals`; a loaded value replaces the random pick, a
  value below 1 loads as 1, and a savegame without the value keeps the pick.
- **HERD-021** A joining player receives the capacity in the barn's stream (16-bit unsigned integer) and uses it
  instead of the number it picked itself.

# Fleece pallets (PALLET)
The mod's own 5,000 l fleece pallet (`placeables/alpacaPRX500/fleecePallet5000.xml`, the game's wool pallet holding
more) and the specialization `prxPalletStack` (`scripts/PRXPalletStack.lua`): pallets stack two high on the spawn
places, and fleece that found no room at shearing comes out as soon as a pallet fits.

## The 5,000 l pallet
- **PALLET-001** The pallet is a vehicle of the type `pallet` named "Alpaca Fleece" (`$l10n_prx_fleecePallet`),
  category pallets, brand none, finance category other, with the game's wool pallet shop image; it is not in the
  shop and can't be sold as a vehicle (price 940).
- **PALLET-002** It has one fill unit of 5,000 l of alpaca fleece (`ALPACAFLEECE`, shown in liters, the fill limit
  ignored); an empty pallet disappears after 0.35 seconds.
- **PALLET-003** It uses the game's wool pallet model (`$data/objects/pallets/woolPallet/woolPallet.i3d`), 1.3 m
  wide, 0.9 m long and 1.3 m high; it weighs 60 kg empty and at most 400 kg full (the same as the DLC's 2,000 l
  pallet).
- **PALLET-004** It can't be reset, isn't in the vehicle menu, has no map hotspot and takes no input; it shows four
  wool bags with tension belt nodes, three wear textures, the game's bag unload sound, and can be mounted
  dynamically.
- **PALLET-005** Every i3d mapping of the pallet resolves to its node in the game's `woolPallet.i3d`, which is not
  in the mod. [manual]
- **PALLET-006** Every node name the pallet's XML uses (the pallet's link node, the wool bags and their tension belt
  nodes, the dynamic mount trigger) has an i3d mapping.
- **PALLET-007** The pallet's type description is the game's pallet text (`$l10n_typeDesc_pallet`).

## Stacking
- **PALLET-010** After the barn loads, every spawn place of every pallet spawner (each spawner once) may build up to
  4.0 m: room for two fleece pallets (about 1.8 m each) but not three. A barn without pallet spawners is left alone.
- **PALLET-011** Fleece pallets stack two high on the six rows in the garage. [manual]

## Waiting fleece
- **PALLET-020** After the barn is placed, the server checks every 5,000 ms of real time: when no pallet spawn is
  pending and more than 5 l of some fill type is waiting, it spawns pallets (`updatePallets`). Clients don't check.
- **PALLET-021** In each hourly output step, after the game's own step, the server spawns pallets once when more than
  5 l of some fill type is waiting (the game itself only does that for animals that make fleece every hour).
- **PALLET-022** Removing the barn stops the 5-second check.

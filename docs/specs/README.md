# Specs

What this mod must do, as numbered requirements. The offline tests in `tests/` name the IDs they check;
`spec_coverage.py` lists the requirements no test covers (DTM-Mods/.github, `ci/README.md`, section "Specs").
Run everything with `python tests/run_all.py` from the mod's root.

New work starts here: change the spec first, then the code and the tests. A requirement that is dropped is
struck through and stays (`~~**SWITCH-012**~~ Retired in 1.18.0.0, replaced by SWITCH-031.`); its number is never
used again.

| File | Area | IDs |
|------|------|-----|
| [mod.md](mod.md) | The mod package: modDesc.xml, the l10n texts, the description, the README and what the zip ships | `MOD-` |
| [store.md](store.md) | The barn's shop entry and its configurations (color, solar panels) | `STORE-` |
| [barn.md](barn.md) | The barn's data in `alpacaPRX500.xml` and `alpacaPRX500.i3d`: placement, animals, food, water, straw storage, pallets, fence, meadow, doors, lights, props | `BARN-` |
| [herd.md](herd.md) | `scripts/PRXRandomCapacity.lua`: the herd size | `HERD-` |
| [food.md](food.md) | `scripts/PRXAlpacaFood.lua` and `scripts/PRXHayBonus.lua`: alpacas eat what sheep eat, and hay gives up to +5% | `FOOD-` |
| [straw.md](straw.md) | `scripts/PRXStrawBedding.lua`: straw bedding, its daily use and its production effect | `STRAW-` |
| [pallet.md](pallet.md) | The 5,000 l fleece pallet (`fleecePallet5000.xml`) and `scripts/PRXPalletStack.lua`: stacking and waiting fleece | `PALLET-` |
| [switch.md](switch.md) | `scripts/PRXPalletSize.lua`: the pallet size switch at the control cabinet, savegame and multiplayer | `SWITCH-` |
| [fence.md](fence.md) | `scripts/PRXAlpacaFence.lua`: the Beans & Alpacas DLC's alpaca fence for the pasture | `FENCE-` |

Tags at the end of a requirement: `[manual]` only checkable in the game (no test needed), `[todo]` planned, not built.

Written in American English, like everything the player reads (color, center, plow; cover crop, not `catch crop`):
the spec check reports British spellings and terms.

# Pallet size switch (SWITCH)
The specialization `prxPalletSize` (`scripts/PRXPalletSize.lua`): the control cabinet in the old milk-cooler room
switches the fleece pallets between the mod's 5,000 l pallet and the DLC's 2,000 l one. The choice is saved with the
barn and the same for every player.

## Specialization
- **SWITCH-001** The specialization needs the game's husbandry pallets specialization (`PlaceableHusbandryPallets`);
  it adds the barn function `prxSetPalletSize`, listens to `onLoad`, `onPostLoad`, `onDelete`, `onReadStream` and
  `onWriteStream`, and registers the XML path `placeable.prxPalletSize#cabinetNode` and the savegame value `#big`
  (true = 5,000 l).
- **SWITCH-002** The barn's XML names the cabinet `controlBox` (`<prxPalletSize cabinetNode="controlBox">`), where
  the game's control panel is loaded (BARN-071).
- **SWITCH-003** A new barn, and a barn saved before the switch existed, makes 5,000 l pallets.

## Pallet choice
- **SWITCH-010** With 5,000 l every pallet spawner of the barn loads `placeables/alpacaPRX500/fleecePallet5000.xml`
  from the mod's folder; with 2,000 l it loads its fill type's own pallet (for fleece, the DLC's 2,000 l pallet). A
  fill type without its own pallet keeps the pallet it has.
- **SWITCH-011** The choice is applied after the barn loads (`onPostLoad`), after a savegame value is read and after
  every change. A barn without pallet spawners is left alone.

## The prompt
- **SWITCH-020** On a player's game (not on a dedicated server), every 250 ms the barn checks whether the local
  player is on foot less than 2.0 m (measured flat, ignoring height) from the cabinet; walking into that range shows the
  prompt, walking out of it, or getting into a vehicle, removes it. A barn without the cabinet node shows no prompt.
- **SWITCH-021** The prompt reads "Fleece pallet size (now 5,000 l)" or "(now 2,000 l)", in the player's language
  (MOD-011); without the mod's texts it falls back to that English.
- **SWITCH-022** The prompt's key is the game's "activate object" action (`ACTIVATE_OBJECT`, R by default), shown
  with very high priority and the prompt's text; it acts when the key goes down (not on release, not while held), and
  its key binding is removed again when the prompt goes away.
- **SWITCH-023** The prompt is active only while the player is on foot; its distance is measured to a point 1 m above
  the cabinet.
- **SWITCH-024** Pressing the key opens the game's option dialog titled "Fleece pallet size", with the text "Now:
  <current size>. New fleece pallets spawn at the size you choose." and the options "2,000 l" and "5,000 l" in that
  order. Choosing one sets that size and updates the prompt; closing the dialog changes nothing.
- **SWITCH-025** One key press opens one dialog: a second press within 600 ms is ignored (the game can deliver the
  same press twice).
- **SWITCH-026** Choosing the size the barn already has changes nothing and sends nothing.
- **SWITCH-027** Removing the barn stops the range check and removes the prompt.
- **SWITCH-028** The exclamation mark marker in front of the cabinet shows where to stand. [manual]

## Savegame and multiplayer
- **SWITCH-030** The size is saved with the barn as `big` (true = 5,000 l); a loaded value replaces the default, and
  a savegame without it keeps 5,000 l.
- **SWITCH-031** A joining player receives the size in the barn's stream (one bool).
- **SWITCH-032** A change made on the server is sent to every client; a change made on a client is sent to the
  server, which applies it and passes it on to every other client (not back to the sender). A received change is
  applied without being sent again.
- ~~**SWITCH-033**~~ Retired in 1.17.2.7, replaced by SWITCH-035 (a server passed an event for an unknown barn on
  to the other clients).
- **SWITCH-034** Any player at the cabinet can change the size: there is no farm or admin check.
- **SWITCH-035** The event `PRXPalletSizeEvent` is written as the barn (node object), then the size (bool); an event
  for a barn that isn't known, isn't synchronized yet or has no pallet size switch changes nothing, and a server
  doesn't pass it on to the other clients either.

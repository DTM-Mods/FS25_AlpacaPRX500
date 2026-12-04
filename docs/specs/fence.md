# Alpaca fence (FENCE)
`scripts/PRXAlpacaFence.lua` lets the barn use the Beans & Alpacas DLC's own alpaca fence for its pasture. The game
resolves the fence's XML, and the i3d inside it, against the placeable's own folder and doesn't understand
`$pdlcdir$`, so for this barn only, while the fence loads, the barn's folder points at the DLC's folder.

## Which fences
- **FENCE-001** The game's fence loading (`PlaceableHusbandryFence.onLoad`) is wrapped; only a placeable of this mod
  whose fence is the DLC's alpaca fence (`placeables/fences/alpacaFence/alpacaFence.xml`) is changed. Every other
  placeable, and one without an XML file, loads its fence exactly as the game does.

## The DLC folder
- **FENCE-010** The DLC folder is the folder of the mod `pdlc_beansAndAlpacasPack` in the mod manager, with
  backslashes turned into slashes and a slash at the end.
- **FENCE-011** When the mod manager doesn't know the DLC, the folder is the base folder of the first shop item whose
  XML path contains `/beansAndAlpacasPack/`.
- **FENCE-012** Once found, the folder is kept and not looked up again.

## Loading
- **FENCE-020** While the game loads the fence, the barn's base folder is the DLC folder; right afterwards it is the
  barn's own folder again.
- **FENCE-021** When the DLC folder can't be found, the log shows the XML error "[Alpaca PRX500] Beans & Alpacas DLC
  folder not found; the alpaca fence can't load" and the game loads the fence from the barn's own folder.
- **FENCE-022** When the DLC folder has no alpaca fence file, the log shows the XML error "[Alpaca PRX500] alpaca
  fence 'placeables/fences/alpacaFence/alpacaFence.xml' not found in the Beans & Alpacas DLC" and the game loads the
  fence from the barn's own folder.
- **FENCE-023** When placing the barn the pasture fence can be customized, and the alpacas walk on the pasture
  (the navigation mesh builds from the fence). [manual]
- **FENCE-024** On every path (this barn's fence from the DLC folder, a fallback to the barn's own folder, another
  placeable) the wrapper returns what the game's fence loading returns.

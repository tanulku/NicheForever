# Niche Forever

The small-utilities bundle for **WoW Forever** (`Interface: 16001`). Niche Forever packages five compact, toggleable quality-of-life helpers from Arsenal Forever into a single lightweight standalone addon with its own settings and zero event overhead for disabled features.

## Included Features

1. **Fast Loot** *(off by default)* — Takes everything from a corpse the moment it opens without waiting for the loot window. Hold **Shift** (your auto-loot key) to show the loot window instead.
2. **Item Lock** *(on by default)* — **Alt+Right-click** any bag item to lock it with a padlock overlay. Locked items cannot be sold to vendors or destroyed; anything sold anyway is bought back immediately. Locks are saved per character and cover every copy of the item. Includes an **Unlock all** button with a live count.
3. **Mount Trinket Swap** *(on by default)* — Drag trinkets into the upper and lower swap slots to equip them automatically when mounting and restore your previous trinkets when dismounting or targeting an enemy. Blocked swaps (combat, casting, looting) retry automatically as soon as the action finishes.
4. **Vendor Restock** *(off by default)* — Opens a confirmation popup at vendors showing item names, quantities, line prices, and total cost before purchasing. Detects specialty bags (Reagent Bags, Quivers, Ammo Pouches, and profession bags), selects the best usable Arrows or Bullets sold by the vendor without downgrading better ammo you carry, and routes purchases into matching specialty bags. Hold **Shift** when opening a vendor to skip.
5. **Night Watchman's Torch Helper** *(off by default)* — Included as part of this bundle: surfaces a compact, Shift+draggable relight button (with an optional keybind or `/click NicheForeverTorchBtn`) out of combat whenever the Night Watchman's Torch is in your bags and goes out, with an optional night & indoors filter (`20:00–06:00` server time or caves/crypts).

## Usage

- **`/niche`** (or **`/nicheforever`**) — Toggle the settings window.
- **Minimap button** — Left-click to open settings, drag to move. Can be hidden from the top-right header checkbox in `/niche`.
- **AddOn Compartment** — Also accessible from the minimap AddOn Compartment menu.
- **Options → AddOns → Niche Forever** — Includes a quick button to open settings.

## Zero-CPU Design & Saved Settings

- Every feature has its own on/off switch and unregisters its game events when disabled (0% CPU).
- Uses its own isolated SavedVariables (`NicheForeverDB` and `NicheForeverCharDB`) so settings never collide with Arsenal Forever or other standalones.

## Running Alongside Arsenal Forever

If **Arsenal Forever** is also enabled, Niche Forever automatically prints a one-time login reminder and pauses all five modules (Fast Loot, Item Lock, Mount Trinket Swap, Vendor Restock, and Night Watchman's Torch Helper) to prevent duplicate behavior or conflicts. If **Spot Forever** is enabled without Arsenal Forever, Spot Forever automatically pauses its **Mount Trinket Swap** while Niche Forever handles it. You can safely disable standalone Niche Forever when using Arsenal Forever.

## Forever Family

- **Arsenal Forever** — All-in-one flagship containing every tool in the family.
- **Range Forever** — Live target distance counter, cast bar, and 10-slot ready icon.
- **Last Hit Forever** — Killing Blow Alert and Low-Health Execute Marker.
- **Nemesis Forever** — World-PvP rival ledger, proximity alerts, and nameplate markers.
- **Spot Forever** — Floating world crystal for herbs, ore, chests, and quest objects, tracking switcher, mount trinket swap, World/Cave/Dungeon maps, and Gathering Nodes.
- **Maps Forever** — Standalone World, Cave & Dungeon maps and Gathering Nodes (with optional **Maps Forever Pack** for 9 custom dungeons).
- **Aggro Forever** — Out-of-combat hostile NPC aggro proximity warning.
- **Niche Forever** — This small-utilities bundle.

## License

MIT License — see [LICENSE](LICENSE).

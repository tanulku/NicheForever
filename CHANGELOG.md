# Changelog

## [1.0.0] - 2026-12-24

Initial standalone release of **Niche Forever** — the small-utilities bundle for WoW Forever (`Interface: 16001`).

### Added
- **Fast Loot** (`Loot.lua`) — instant corpse looting with Shift override; off by default with 0% CPU when disabled.
- **Item Lock** (`ItemLock.lua`) — Alt+Right-click padlock protection against selling and destroying, automatic buyback, per-character persistence, and Unlock all count; isolated button keys (`nicheForeverLock` / `nicheForeverHooked`) for conflict-free coexistence.
- **Mount Trinket Swap** (`MountSwap.lua`) — automatic upper/lower mount trinket swapping on mount, dismount, and hostile target, with deferred retries after combat, casting, or looting.
- **Vendor Restock** (`Restock.lua`) — vendor confirmation popup (`NicheForeverRestockPopup`), specialty-bag detection, best usable ammo auto-selection without downgrading, and Shift-to-skip.
- **Night Watchman's Torch Helper** (`Torch.lua`) — combat-safe Shift+draggable relight prompt (`NicheForeverTorchBtn`), optional keybind, night/indoors filter, Preview/Reset controls, and zero-event idle lifecycle.
- Standalone settings window (`/niche`, `/nicheforever`), minimap button with header toggle, AddOn Compartment entry, and Blizzard AddOns panel integration.
- Independent SavedVariables (`NicheForeverDB`, `NicheForeverCharDB`) and automatic Arsenal Forever coexistence pause with a one-time login reminder.
- Finalized Niche Forever branding icons (`Media/icon.tga`, `Media/minimap.tga`).

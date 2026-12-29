# Changelog

## [1.0.4] - 2026-12-29

### Fixed
- **Item Lock, Mount Swap & Torch (`ItemLock.lua`, `MountSwap.lua`, `Torch.lua`):** Fixed forward-local `pending` reading `_G.pending` in `ItemLock.lua` so bag-button update coalescing engages (and removed dead `NumSlots`); added `issecret` guards to `MountSwap.lua` `HostileTarget()`; and tracked `attrsDirty` + `bindingsDirty` when `BAG_UPDATE_DELAYED` fires in combat so `Torch.lua` flushes secure attributes and bindings on `PLAYER_REGEN_ENABLED`.

### Optimized & Tooling
- **Vendor Restock (`Restock.lua`):** Consolidated bag classification into `ClassifyBag()` and removed duplicate specialty-bag helpers.
- Added `.luacheckrc`, `.github/workflows/ci.yml`, and updated `.pkgmeta` ignores.

## [1.0.3] - 2026-12-29

### Optimized
- **Torch Helper (`Torch.lua`):** Coalesced `UNIT_AURA` `Sync()` calls behind a `0.1 s` pending flag and added a `notTorchID` negative cache so non-torch item links are only scanned once per session.
- **Item Lock (`ItemLock.lua`):** Added a `1.0 s` minimum cooldown on forced `EnumerateFrames()` scans and fast-returned in `OnItemButtonUpdate` when already marked and a refresh is pending.
- **Vendor Restock (`Restock.lua`):** Added a module-level cache for completed `R.ItemMeta` entries, merged `StatusText()` specialty-bag checks into a single pass, reused `bagState` in `MoveAmmoToSpecialtyBag`, and tracked `emptyCheckedThisVisit` (reset on `BAG_UPDATE_DELAYED`/merchant-count changes) to stop redundant empty-plan rescans.

## [1.0.2] - 2026-12-29

### Changed & Cleaned Up
- **Mount Swap & Restock (`MountSwap.lua`, `Restock.lua`):** Extracted shared wait/retry helpers and short-circuited idle `BAG_UPDATE_DELAYED` in `MountSwap`; removed `pcall` closure in `IsCraftingReagent`, added per-pass `maxStackCache` in `SnapshotBags`, and included paused status in `StatusText()`.
- **Cleanup & Docs (`Core.lua`, `Torch.lua`, `README.md`):** Removed unused `DEFAULTS.scale` and `restockAmmoTarget`, fixed stale `Torch.lua` comments, documented **Spot Forever** coexistence and updated the Forever Family list in `README.md`, and upgraded CI to `actions/checkout@v5`.

## [1.0.1] - 2026-12-29

### Fixed & Optimized
- **Item Lock (`ItemLock.lua`):** Eliminated the closed-bag frame-enumeration scan storm and added `IsForbidden` guards, weak-key tables, and secret-value checks.
- **Torch Helper (`Torch.lua`, `Options.lua`):** Switched to a lazy state driver and bag slot cache, and detached `OnKeyDown`/`OnMouseWheel` on the keybind button at idle so keystrokes are never swallowed outside active capture.
- **Fast Loot & Vendor Restock (`Loot.lua`, `Restock.lua`):** Added `Loot` event debounce and guarded `CreateColor` calls.
- **Settings & Minimap (`Options.lua`, `Minimap.lua`, `Core.lua`):** Moved settings window from `DIALOG` to `MEDIUM` strata, removed whole-page `0.65` dimming when paused under **Arsenal Forever** (gold paused header notice retained), removed duplicate login frame, enabled `TRILINEAR` icon filtering, and added `DragOnUpdate`/`OnHide` minimap cleanup.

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

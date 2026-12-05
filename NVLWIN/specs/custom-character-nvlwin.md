# Feature Specification: Custom Character & 2-Tier Click-Player Inspector (`NVL-Win.lua`)

- **Status**: Implemented (Pending Live Client Verification on Updated Workspace File)
- **Target File**: `NVL-Win.lua` (`NVL.lua` preserved as reference)
- **Related ADR**: `docs/adr/0001-nvlwin-architecture.md`

## 1. Objective
Port the complete Custom Character engine (Sub-section 5.3 + 5.4) and 2-Tier Click-Player Preview UI (`NVL_CatalogPlayerMenuPanel` + `NVL_ViewOutfitPanel`) from `NVL.lua` into `NVL-Win.lua`'s Memory UI (`Players` → `Self` → `Card_CustomCharacter_Horizontal`), preserving 100% of `NVL-Win.lua`'s layout and `NVL.lua`'s avatar/animation/inspector logic.

## 2. Constraints & Safety
- **Zero FPS Impact**: No synchronous `readfile`/`writefile`/`GetObjects` inside `RenderStepped`, `Heartbeat`, or `Stepped` (`cached_get_obj` caches loaded assets).
- **UI & Branding**: Keep Memory / Neverlose branding (`#ba91fc`, Crown logo), and enforce Panel Isolation (`Active = true` + coordinate bounds in `InputBegan`, no modal backdrop, no global mouse sink).
- **Character / Animation Safety**:
  - Preserve `RightGrip` and equipped `Tool` instances during rig/limb swaps.
  - Preserve `WrapTarget` / `WrapLayer` 1:1 scale and run `recalculate_and_fix_hipheight` (preferring left leg to avoid Korblox skew).
  - Sync `Enable Animation` with `start_action_locomotion` / `stop_action_locomotion` and restore `Animate` CoreScript when disabled.

## 3. Implemented Components in `NVL-Win.lua`
- **Core Morph & Rig Engine**: `cached_get_obj`, `is_r6_character`, `R15_PACKAGE_TO_R6_CHARMESH`, `snapshot_default_avatar`, `restore_default_avatar`, `align_joints`, `apply_v2uni_korblox`, `revert_v2uni_korblox`, `weld_accessory_to_char`, `apply_custom_character`, `do_korblox`.
- **Locomotion Engine**: `start_action_locomotion`, `stop_action_locomotion` wired to `Enable Animation` toggle (`flags["enable_animation"]`, `flags["custom_char_enable_animation"]`).
- **2-Tier Click-Player Preview UI**: `NVL_CatalogPlayerMenuPanel` (Panel 1 Profile Menu) + `NVL_ViewOutfitPanel` (Panel 2 View Outfit with 3D Viewport & Hover Try-On), wired to `OpenPlayerInspector` and `Click player to inspect outfit` (`flags["target_inspector_click_enabled"]`).
- **Wardrobe 547-Item Catalog & Limb Adapters**: `default_wardrobe_catalog`, `apply_wardrobe_limb`, `restore_wardrobe_limb`, `SyncWardrobeItems`, `ClearWardrobeEquipped`.
- **Respawn Persistence**: `lp.CharacterAdded` auto-reapply for `flags["custom_character"]`, `BodySystemState.AutoReapply`, `flags["misc_korblox"]`, and `WardrobeState.Enabled`.

## 4. Verification Status
- [x] Fix missing `end)()` closure for the 2-Tier Inspector IIFE at `NVL-Win.lua` (`NVL_CatalogPlayerMenuPanel` / `NVL_ViewOutfitPanel`).
- [ ] Execute updated `NVL-Win.lua` in Potassium Executor (`readfile("NVL-Win.lua")` on PID `16576` currently points to Potassium's own workspace copy, not `NVLWIN/NVL-Win.lua`).
- [ ] Verify in-game: toggle Custom Character, switch Model types, toggle Enable Animation, click player to open 2-Tier Inspector.

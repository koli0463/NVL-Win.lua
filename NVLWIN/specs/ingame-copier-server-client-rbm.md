# Feature Specification: Ingame Copier Server/Client Architecture, Default `None` Preset & Tall UGC `.rbm` Fidelity

- **Status**: Implemented
- **Target File(s)**: `NVL-Win.lua` (syncing to `C:\Users\zzzee\AppData\Local\Potassium\workspace\NVL-Win.lua`; `NVL.lua` untouched)
- **Related ADR**: `docs/adr/0001-nvlwin-architecture.md`

---

## 1. Objective & Root-Cause Diagnosis (Verified via Potassium MCP on PID `19756`)

### Verified Root Causes of the Black/Blocky `.rbm` Bug
1. **Wrong `Server` Definition (`NVL-Win.lua` L11401, L11701–11724)**:
   - `Server` mode previously called `Players:GetHumanoidDescriptionFromUserIdAsync(p.UserId)`, which fetches the player's **Roblox.com web account profile** (`barbie.rbm` = `425 bytes`, `assets: []`, `shirt: 855760101`, `height: 0.9`) instead of the tall UGC anime outfit actually worn **in the game server** (`hum:GetAppliedDescription()`).
   - Furthermore, the `Server` save branch (`L11701–11724`) omitted `Torso`, `LeftArm`, `RightArm`, `LeftLeg`, `RightLeg` and forced every accessory type to `"Hat"`.
2. **Missing `"None"` Default in `Ingame Copier -> Presets` (`L8740–8770`, `L11453–11465`)**:
   - `ScanRbmFolder` only added `"None"` when the folder was completely empty, forcing `Presets` to select an existing `.rbm` file instead of `"None"`.
3. **Raw `Handle.MeshId` Pollution & Missing Layered Shoe Enums (`L6966–6984`, `L7236–7254`, `L7586–7651`)**:
   - Live MCP inspection on PID `19756` (`PlaceId = 115910853212591`) showed `hum:GetAppliedDescription()` has 10 valid Catalog Asset IDs including `Enum.AccessoryType.LeftShoe` (`128247567505124`) and `Enum.AccessoryType.RightShoe` (`135284479886757`), which were missing from `ENUM_TO_RBM_NAME` and `accTypeMap` (falling back to `"Hat"`).
   - Meanwhile, `extract_character_outfit` scraped `Handle.MeshId` (`114812988617376`, etc.) from server accessories without `AssetId` attributes, injecting 10 invalid raw mesh IDs into `.rbm`.
4. **Tall UGC Bundles (`BodyTypeScale = 1`), Dynamic Heads & Body Scales Lost on `.rbm` Wear (`L5667`, `L6009`, `L6131`)**:
   - Live MCP test proved `GetObjects(120580847138334)` (`R15ArtistIntent`) yields unscaled limb sizes (`LeftUpperLeg.Y = 1.70`, `UpperTorso.Y = 2.21`) and `GetObjects(128592112275906)` (Dynamic Head) yields a `SpecialMesh` instead of a `MeshPart`, whereas `Players:CreateHumanoidModelFromDescription(hd, Enum.HumanoidRigType.R15)` produces the **exact** 1:1 live server geometry (`UpperTorso.Y = 2.9023`, `LeftUpperLeg.Y = 2.5677`, Dynamic Head `MeshPart` `133734295147872` with `WrapTarget = true`, and `HipHeight = 5.3699`).
   - Also, `rbm_desc_cache[clean_name]` (`L7063`) cached old `.rbm` descriptions even after overwriting the same filename.

---

## 2. Constraints & Safety
- **Zero FPS Impact**: All `.rbm` extraction, `CreateHumanoidModelFromDescription`, and JSON I/O run strictly event-driven (on `Wear` / `Save` / `Preset` selection / `CharacterAdded`), never inside `RenderStepped`/`Heartbeat`/`Stepped`.
- **Character / Rig Safety**: Preserve `HumanoidRootPart`, `RightGrip`, and any equipped `Tool` instances during rig/mesh synchronization; destroy temporary `CreateHumanoidModelFromDescription` rig immediately after copying meshes/attachments/WrapTargets.
- **UI & Branding**: Keep Memory UI layout and Lavender `#ba91fc` styling intact; keep `Skin Source: [Client] [Server]` always accessible in `Ingame Copier`.

---

## 3. Design & Implementation Plan

1. **Always Prepend & Default `"None"` in `Ingame Copier -> Presets`**:
   - Add `prependNone` parameter to `ScanRbmFolder(subFolders, includeCloud, prependNone)` so `Ingame Copier` always has `"None"` at index 1 and `Default = "None"` (`CustomCharState.CopierSavedPreset = "None"`).
   - Clear `rbm_desc_cache[fn]` whenever any `.rbm` file is saved or deleted.
2. **Redesign `Server` vs `Client` Skin Source in `Ingame Copier`**:
   - Keep `Skin Source: [Client] [Server]` visible at all times inside `SubCopier` (defaulting to `"Server"` so copying/saving any server outfit works out-of-the-box).
   - **`Server` Mode**:
     - Reads the target player's **in-server character outfit** (`hum:GetAppliedDescription()` + server `BodyColors`/clothing), never calling `GetHumanoidDescriptionFromUserIdAsync` for in-server players.
     - For `LocalPlayer` (`"You"`), maintains `_local_server_snapshot_desc` (cloned from `hum:GetAppliedDescription()` whenever `Character` spawns / server updates `HumanoidDescription` while NVL-Win client morphing is not mid-apply), so even after applying client mods (`Wardrobe` / `Body Scales`), `Server` still captures/restores the true server-worn outfit.
   - **`Client` Mode**:
     - Builds a **merged Client `HumanoidDescription` & `.rbm` payload** (`BuildMergedClientOutfit(targetPlr)`):
       - Base: `active_custom_desc:Clone()` (if `Custom Character` is active on `You`) or `extract_character_outfit(char, plr)` (clean server description).
       - Applies NVL-Win **`Body Scales & Material Options`**: multiplies/applies `BodySystemState.Scales` (`Height`, `Width`, `Depth`, `Head`) while preserving `BodyTypeScale` & `ProportionScale`; applies custom `BodySystemState.SkinColor`, `BodySystemState.Korblox` (`RightLeg = 139607718`), and `BodySystemState.Headless` (`Head = 134082579`).
       - Merges NVL-Win **`Wardrobe & Accessory adder`**: injects all active `Wardrobe` accessories (with verified Catalog Asset IDs from `WardrobeSaved.selected` / `NVL_Wardrobe_ID`), layered clothing, classic `Shirt`/`Pants`/`T-Shirt`, `Face`, `Head`, and limb packages (`Torso`, `Arms`, `Legs`) into `desc` and `rbmPayload.avatarData.assets`.
   - Unified `.rbm` serializer (`SerializeDescToRbmPayload(desc, userId, name)`): outputs full `scales`, `bodyColor3s`, and `assets` (including all 6 body parts `Head`/`Torso`/`LeftArm`/`RightArm`/`LeftLeg`/`RightLeg`, clothing, `LeftShoeAccessory`/`RightShoeAccessory` + `Order`/`Puffiness`/`IsLayered`, and animations) for **both** `Server` and `Client` saves.
3. **Upgrade `extract_character_outfit`, `build_description_from_rbm_data` & `apply_custom_character` for Tall UGC Skins**:
   - Add `LeftShoe` / `RightShoe` (`LeftShoeAccessory`, `RightShoeAccessory`) to `ENUM_TO_SHORT_TAG`, `ENUM_TO_RBM_NAME`, `RBM_NAME_TO_SHORT_TAG`, and `accTypeMap`.
   - In `extract_character_outfit`, only append `targetChar` `Accessory` children that carry explicit `AssetId` / `NVL_Wardrobe_ID` attributes (or when `desc:GetAccessories(true)` returned 0 items), preventing raw `Handle.MeshId` pollution.
   - In `apply_custom_character` (R15 path when `optional_source_char == nil`), use `Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)` to transfer exact scaled `MeshPart`s (including Dynamic `Head` + `WrapTarget` + `FaceControls` + all 14 limbs), `OriginalSize`, `RigAttachment`s, clothing, accessories, scale `NumberValue`s, and `HipHeight` (lifting `HumanoidRootPart` cleanly so tall legs never clip underground), with safe `:Destroy()` cleanup of the temporary model and fallback to `cached_get_obj`.

---

## 4. Verification Plan (TDD / Potassium MCP + Visual Verification)
- [ ] Sync `NVL-Win.lua` to `C:\Users\zzzee\AppData\Local\Potassium\workspace\NVL-Win.lua` and execute on PID `19756` via Potassium MCP (`read_console` = `true nil`).
- [ ] Automated MCP Falsification Test on PID `19756`:
  1. Verify `Ingame Copier -> Presets` defaults to `"None"`.
  2. Save current tall anime server skin via `Server` mode → inspect generated `.rbm` JSON (verify `Torso`, `LeftLeg`, `RightLeg`, `Head`, `LeftShoeAccessory`, `RightShoeAccessory`, `BodyTypeScale = 1` are all present and zero raw `MeshId` duplicates exist).
  3. Toggle `Body Scales` + `Wardrobe` items → save via `Client` mode → inspect generated `.rbm` JSON (verify custom scales + Wardrobe asset IDs are merged).
  4. Wear the saved `.rbm` and verify live `UpperTorso.Size`, `LeftUpperLeg.Size`, `Head.MeshId`, `HipHeight`, and `RightGrip` safety.
- [ ] Capture screenshot via `screen-capture-mcp` (`take_screenshot`) to visually confirm the worn `.rbm` character renders the tall anime skin properly (not a black blocky dummy), then clean up temporary verification files.

# Feature Specification: UI Logo Upgrade, Spinbot Keybind Removal, Self Effects & Single-Tab World Visuals

- **Status**: Implemented
- **Target File(s)**: `NVL-Win.lua`, `lib.lua`, `memory_assets.lua` (syncing updated logo asset to `uisimbl/assets/sidebar_crown_logo.png`; `NVL.lua` remains strictly read-only reference)
- **Related ADR**: `docs/adr/0001-nvlwin-architecture.md`

---

## 1. Objective & Scope

Upgrade four purely UI / client-side cosmetic areas of `NVL-Win.lua` and `lib.lua`:

1. **Remove Spinbot Keybind (`NVL-Win.lua` L12150–12160)**:
   - Remove `Keybind = Enum.KeyCode.V`, `HasSettings = true`, `Mode = "Toggle"`, and `ShowInBinds = true` from `CardSpinbot`'s `"Enable Spinbot"` toggle to eliminate accidental key triggers and the `V` key collision with `CardEmote` (L3292).
2. **Enlarge & Upgrade Window Crown Logo (`lib.lua` L2295–2361, `memory_assets.lua` L78–83)**:
   - Replace the pixelated `39×25 px` `sidebar_crown_logo.png` with an AI-redrawn, ultra-crisp, alpha-transparent glowing Lavender Purple (`#BA91FC`) filigree crown PNG (`192×128 px` embedded in `memory_assets.lua` + force-refresh if an older small file exists on disk).
   - Enlarge `CrownLogo` inside `BrandHeader` in `lib.lua` from `28×24` → `42×34` (with `BrandHeader` height `72px` and `TitleLabel`/`SubtitleLabel` shifted right cleanly from `X = 52` → `X = 66` so there is zero text overlap or clipping).
3. **Add & Improve Self Effects (`PlayersTab -> SubTab "Self" -> CardSelfEffects`, `NVL-Win.lua` L1820–1829, L2306–2535, L2809–2884)**:
   - Keep `CardSelfEffects` (top-left) and `CardEmote` (top-right) visually height-balanced via an internal `ScrollingFrame` on `CardSelfEffects` matching `CardEmote`'s `236px` height lock (`L3268`), guaranteeing zero overlap with `Card_CustomCharacter_Horizontal` below.
   - Upgrade existing effects and add new client-side local character cosmetics:
     - **Character Trail (Improved)**: Add `Trail Lifetime` slider, `Trail Width` slider, `Trail Rainbow` toggle, and `Trail Style` (`Torso Ribbon`, `Dual Hands`, `Feet Spark`).
     - **Footstep Rings (Improved)**: Add `Ring Size` slider, `Ring Rainbow` toggle, and smooth expanding neon pulse rings with clean `Tween.Completed` cleanup (zero leaked parts).
     - **Self Aura (Improved)**: Expand presets (`Nebula Swirl`, `Sakura Orbit`, `Frost Crystal`, `Void Lightning`, `Golden Ember` in addition to existing 7 presets) + `Self Aura Rate` slider + `Self Aura Rainbow` toggle.
     - **Self Glow Highlight (New)**: Client-side `Highlight` on local character (`SelfHighlight`, `FillColor`, `OutlineColor`, `FillTransparency`, `Pulse/Rainbow`).
     - **Self PointLight / Under-Glow (New)**: Soft client-side `PointLight` on `HumanoidRootPart` (`SelfLight`, `Color`, `Brightness`, `Range`).
     - **Jump / Land Shockwave Burst (New)**: Expanding ring + subtle sparkle burst on `Humanoid.StateChanged` (`Jumping` / `Landed`) — purely event-driven, zero per-frame polling.
     - **Self Material Overlay (New)**: Cosmetic client-side material swap (`ForceField`, `Neon`, `Glass`, `Ice`, `SmoothPlastic`) with full original-material snapshot/restore while strictly skipping `Tool` descendants and preserving `RightGrip`.
4. **Expand & Consolidate World Tab into 1 Single Tab Window (`WorldTab`, `NVL-Win.lua` L186–190, L12238–12410)**:
   - Convert `WorldTab` from 2 sub-tabs (`SubTabs = { "Ambience", "Effects" }`) to **1 unified tab window** (`SubTabs = {}` so `lib.lua` hides redundant sub-tab pills and renders all World cards directly in one scrollable 2-column canvas).
   - Port & improve the full client-side visual environment suite (referencing `NVL.lua` Section 4):
     - **Left Column**:
       1. `Lighting & Time`: `Custom Time`, `Time of Day`, `Custom Ambient` + Color, `Outdoor Ambient` + Color, `Brightness` toggle + slider, `Exposure` toggle + slider, `Shadow Softness`, `Global Shadows`, `Fullbright (Nightvision)`.
       2. `Atmosphere & Fog`: `Atmosphere Modulation` + Color, `Atmosphere Preset` (8 curated presets + Custom), `Density`, `Glare`, `Haze`, `Atmosphere Decay` + Color, `Remove World Fog`, `Custom Fog` + Color, `Fog Start`, `Fog End`.
       3. `Post-Processing & Shaders`: `Color Correction` + Tint + 7 Presets, `Saturation`, `Contrast`, `Bloom` + `Intensity`/`Size`/`Threshold`, `Sun Rays` + `Intensity`/`Spread`, `Depth Blur` + `Size`.
     - **Right Column**:
       4. `Skybox & Space`: `Skybox Changer`, 10 verified presets from `NVL.lua` + `Custom`, `Star Density`, `Sun & Moon Visible`, custom 6-face asset ID inputs (`Bk/Dn/Ft/Lf/Rt/Up`).
       5. `Dynamic Weather System`: `Weather Simulation`, 8 presets (`Rain Storm`, `Winter Snow`, `Sakura Petals`, `Hell Embers`, `Cosmic Stardust`, `Acid Rain`, `Blood Rain`, `Night Fireflies`), `Emission Rate`, `Falling Speed`, `Custom Particle Color`, `Thunder & Lightning` visual flash, `Ambient Weather Audio` + `Volume`.
       6. `World Clouds & Utility`: `Custom Clouds` (`Cover`, `Density`, `Color` on `Workspace.Terrain.Clouds`), `Clean World (FPS Boost)` client-side shadow/particle trim, and `Reset All World Visuals` button (restores backed-up `origLighting` & destroys created `NVL_*` Lighting/Weather instances).

### Explicitly Out of Scope (Not Supported)
- Anti-cheat evasion / detection bypass targeting live Roblox Place IDs.
- Decompiling or probing live game scripts/offsets via Potassium executor to update or harden live-game **Desync** or **Aiming** combat cheats.

---

## 2. Constraints & Safety

- **Zero FPS Impact**:
  - Zero disk I/O (`readfile`/`writefile`), zero `GetObjects`, and zero `GetDescendants()` sweeps inside `RenderStepped`/`Heartbeat`/`Stepped`.
  - Weather emitter positioning updates only when `WorldState.WeatherEnabled` is active (lightweight `CFrame` move on 1 cached anchored `Part`).
  - Rainbow color cycling runs in a single consolidated, throttled `Heartbeat` guard that exits immediately when no rainbow toggle is active.
- **UI & Branding**:
  - Preserve **Memory / Neverlose** branding (`#BA91FC`, Crown Logo, `NVL-Win.lua` dynamic Place subtitle, Panel Isolation).
  - Keep `CardSelfEffects` height-locked (`236px` with internal `ScrollingFrame`) to match `CardEmote` and prevent any overlap with `Card_CustomCharacter_Horizontal`.
  - Ensure `WorldTab` uses `SubTabs = {}` cleanly without breaking search filtering or tab switching (`Zero Tab Overlap`).
- **Character / Rig Safety**:
  - Never modify or delete `RightGrip`, `WrapTarget`, `WrapLayer`, or any instance inside an equipped `Tool`.
  - Re-apply active Self Effects cleanly on `lp.CharacterAdded` and restore original properties when toggled off.
- **Backup Protection**:
  - Never modify `NVL.lua`.

---

## 3. Design & Implementation Plan

- **Asset Pipeline**:
  - Generate crisp Crown Logo image via `image-generator`.
  - Post-process background to clean alpha transparency, resize to `192×128 px` PNG, save to `uisimbl/assets/sidebar_crown_logo.png`, and update base64 + size-check refresh in `memory_assets.lua` (`if not isfile(p) or #readfile(p) < 3000`).
- **UI Library (`lib.lua`)**:
  - Update `BrandHeader` (`Height = 72`), `CrownLogo` (`Size = UDim2.new(0, 42, 0, 34)`, `Position = UDim2.new(0, 14, 0.5, -17)`), `TitleLabel` & `SubtitleLabel` (`Position.X = 66`, `Size = UDim2.new(1, -74, ...)`), and `NavHolder` (`Position.Y = 78`, `Size = UDim2.new(1, 0, 1, -128)`).
- **Main Script (`NVL-Win.lua`)**:
  - Remove Spinbot keybind properties in `CardSpinbot:CreateToggle`.
  - Extend `VisualsState` with new Self Effects fields, add cleanup/restore helpers (`UpdateSelfHighlight`, `UpdateSelfLight`, `UpdateSelfMaterial`, `OnSelfJumpLand`, enhanced `UpdateSelfTrail` & `UpdateSelfAura`), and wrap `CardSelfEffects` in an internal `SelfEffectsScroll` (`236px`).
  - Change `WorldTab` to `SubTabs = {}`, expand `WorldState` + `origLighting` snapshot, build modular `RefreshWorldLighting`, `RefreshWorldAtmosphere`, `RefreshWorldPostFX`, `RefreshWorldSkybox`, `RefreshWorldWeather`, `RefreshWorldClouds`, and `ResetAllWorldVisuals`, and populate the 6 cards across `left` and `right` columns of `WorldTab`.

---

## 4. Verification Plan

- [ ] Static check & diff review against `.agents/skills/lua-code-review/SKILL.md` (zero accidental globals, zero hot-loop I/O, complete `RBXScriptConnection` & instance cleanup, `RightGrip` preserved).
- [ ] Logo PNG inspection (dimensions, alpha transparency, visual crispness on dark `#09090A` background).
- [ ] Runtime & Visual Verification (`visual-verification` 4-criteria check): User verifies updated UI in local test environment / provides screenshot for 4-criteria Visual CoT pass (note: live competitive game executor probing/testing is out of scope).

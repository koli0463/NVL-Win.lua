---
name: luau-runtime-api
description: Guidelines and best practices for working with Roblox Luau and Potassium Executor runtime APIs. Use when writing, debugging, or verifying executor scripts, hooking functions, using UNC/OTH/Drawing APIs, handling character/tool lifecycles, or preventing performance regressions.
---

# Luau & Potassium Runtime API Reliability Guide

Guidelines for safe, reliable Luau engineering in hybrid Roblox and Potassium Executor environments.

---

## 1. Distinguish Roblox Luau vs Executor APIs

| Domain | Examples | Verification Requirement |
| :--- | :--- | :--- |
| **Roblox Native** | `Players`, `RunService`, `TweenService`, `Instance.new` | Check official Roblox API dump. |
| **UNC Standard** | `getgenv`, `gethui`, `hookfunction`, `firesignal`, `Drawing.new` | Check `typeof(...) == "function"`. |
| **Potassium Specific** | `oth.hook`, `raknet.add_send_hook`, `DrawingImmediate` | Reference [POTASSIUM_API_AND_MCP_GUIDE.md](file:///c:/Users/zzzee/Downloads/PSM/Project-vibecod/POTASSIUM_API_AND_MCP_GUIDE.md). |

- **Never Assume or Invent APIs**: Do not infer unverified capabilities from names (e.g. do not assume `oth.unhook` exists without verifying in documentation or runtime).
- **Environment Checks**: Always wrap unverified or version-dependent executor APIs in guards:
  ```luau
  local gethui = gethui or function() return game:GetService("CoreGui") end
  ```

---

## 2. Potassium Reference Usage
- Treat [POTASSIUM_API_AND_MCP_GUIDE.md](file:///c:/Users/zzzee/Downloads/PSM/Project-vibecod/POTASSIUM_API_AND_MCP_GUIDE.md) as a structural reference, not unquestionable proof.
- When an API behavior or signature is ambiguous, run a 1-line check in Potassium MCP before building architecture around it:
  ```luau
  print("API status:", typeof(raknet), typeof(oth))
  ```
- If the runtime or documentation cannot confirm an API, state that limitation clearly.

---

## 3. Character, Tool & Animation Lifecycles

### Character & Joint Architecture
- **R15 vs R6 Limb Names**:
  - R15: `RightHand`, `RightLowerArm`, `RightUpperArm`, `UpperTorso`, `LowerTorso`.
  - R6: `Right Arm`, `Left Arm`, `Torso`.
- **Tool Grip Welds**:
  - Tools attach to `RightHand` (R15) or `Right Arm` (R6) via a `Weld` named `RightGrip`.
  - `RightGrip.Part0` = Hand, `RightGrip.Part1` = `Tool.Handle`.
  - When swapping rigs or clearing accessories, **never** destroy `RightGrip` or instances inside equipped `Tool`.

### Animation Track Priority Blending
Roblox Animation Tracks blend according to priority hierarchy:
1. `Enum.AnimationPriority.Core` (Lowest)
2. `Enum.AnimationPriority.Idle` (Custom idle poses)
3. `Enum.AnimationPriority.Movement` (Walking, running, swimming)
4. `Enum.AnimationPriority.Action` (Combat, gun holding, punches)
5. `Enum.AnimationPriority.Action4` (Highest)

- **Rule**: Never run locomotion/idle loops at `Action` priority, as doing so completely overrides weapon holding animations (`ToolNoneAnim`) and causes guns to point downwards.

---

## 4. Performance & Frame Budget (Zero FPS Impact)
- **Render Loops**: Inside `RenderStepped`, `Heartbeat`, `Stepped`, and frame animation callbacks:
  - ❌ **Forbidden**: `readfile()`, `writefile()`, `getasset()`, deep table cloning, nested `GetDescendants()` scans.
  - ✅ **Allowed**: Local math calculations, CFrame updates, lerping, checking pre-cached tables.
- **File I/O**: Confined exclusively to user events (e.g. clicking "Save Config" or one-time initialization).
- **Memory Cleanup**: Explicitly `:Disconnect()` connections and clear caches upon disable.

---

## 5. Pragmatic Engineering vs Dogmatic Rules
- **No Blanket `--!strict` on Monolithic Scripts**:
  - Do not force `--!strict` onto 30,000-line legacy files like `neverlosedahood-original.lua` or `NVL.lua`. It causes false positive linter noise and slows development.
  - Use typed annotations for new helper modules and critical functions.
- **Immutability vs In-Place Updates**:
  - While immutability is great for state stores, drawing proxies and frame loops require controlled in-place updates for performance. Do not apply immutability dogmatically where it causes memory allocation spikes.

---

## 6. Client vs Server Authoritative Reality
- Executor scripts run entirely on the Roblox Client.
- Modifications to client physics, positions, or instances do not guarantee server replication unless passed through valid replicated channels or network packet hooks (`raknet`).
- Distinguish visual client effects (ESP, FOV, animations) from replicated actions (gun damage, player purchases).

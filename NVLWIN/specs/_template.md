# Feature Specification: <Feature Name>

- **Status**: Draft | Approved | Implemented
- **Target File(s)**: `NVL-Win.lua` (do not modify `NVL.lua` unless explicitly requested)
- **Related ADR**: `docs/adr/0001-nvlwin-architecture.md`

## 1. Objective
Describe the problem to solve and the expected outcome.

## 2. Constraints & Safety
- **Zero FPS Impact**: No sync file/network I/O in `RenderStepped`/`Heartbeat`/`Stepped`.
- **UI & Branding**: Preserve Memory / Neverlose branding, `#ba91fc`, Panel Isolation (no modal backdrop, no global mouse sink).
- **Character / Animation Safety**: Preserve `RightGrip` and `AnimationPriority` hierarchy.

## 3. Design & Implementation Plan
- Data structures / state flags:
- UI components / callbacks:
- Functions & lifecycle cleanup (`RBXScriptConnection`, `:Destroy()`):

## 4. Verification Plan (TDD / MCP)
- [ ] Static syntax/lint check (`selene` / `luacheck` if available)
- [ ] Potassium MCP full execution (`list_clients` → `execute_script` → `read_console`)
- [ ] Neighboring feature regression check

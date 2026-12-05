# ADR-0001: NVLWIN Roblox Luau + Potassium Executor Architecture

- **Date**: 2026-12-05
- **Status**: Accepted

## Context
`NVLWIN` hosts `NVL-Win.lua` (Memory UI) alongside `NVL.lua` (Neverlose UI reference) and `lib.lua` (UI library). Local Lua CLI linters (`luacheck`, `stylua`, `selene`, `busted`) are not installed on the host machine; runtime execution targets Roblox Luau via Potassium Executor.

## Decision
1. Adopt **Spec-Driven Development** (`specs/`) and **Architecture Decision Records** (`docs/adr/`) for all major changes.
2. Keep `NVL-Win.lua` as the active target for Memory UI work while preserving `NVL.lua` as the reference/backup source unless explicitly asked to edit it.
3. Enforce Zero FPS Impact, local-first scoping, `pcall`-guarded I/O, and Potassium MCP verification (`list_clients` → `execute_script` → `read_console`).

## Consequences
- Every major feature starts with a spec in `specs/`.
- Verification relies on Potassium MCP when a Roblox client is attached, and static inspection + recommended local linter (`selene` / `stylua`) when offline.

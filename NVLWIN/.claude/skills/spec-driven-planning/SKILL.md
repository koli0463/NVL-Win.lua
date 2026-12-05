---
name: spec-driven-planning
description: Spec-driven planning workflow before implementing major Lua/Luau features or refactors. Always author a specification in specs/ and obtain user approval before editing code.
---

# Spec-Driven Planning Skill

## When to Use
- Before adding a new major feature, UI panel, hook, or cross-module integration.
- Before refactoring core subsystems (`apply_custom_character`, locomotion, ESP, aimbot, config).

## Workflow
1. **Context Check**: Read target files (`NVL-Win.lua`, `NVL.lua`, `lib.lua`) and `NVLWIN_RULES_AND_ARCHITECTURE.md`.
2. **Author Spec**: Create `specs/<feature-slug>.md` using `specs/_template.md`.
3. **Define Boundaries**:
   - Exact files to modify (never touch backup/reference files unless explicitly requested).
   - Client vs Server authority & Zero FPS Impact constraints.
   - Rollback plan & Verification criteria (Potassium MCP or local Lua/Selene checks).
4. **Wait for Approval**: Present the spec summary to the user and wait for approval before writing production code.

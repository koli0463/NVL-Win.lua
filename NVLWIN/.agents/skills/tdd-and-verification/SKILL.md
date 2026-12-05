---
name: tdd-and-verification
description: Verification Loop and Test-Driven Development workflow for Lua and Roblox Luau + Potassium Executor scripts.
---

# TDD & Verification Loop Skill

## Workflow
1. **Define Expected Behavior**: State concrete assertions (no syntax errors, no `nil` global leaks, expected runtime state, zero console tracebacks).
2. **Local Static Check (if installed)**:
   - `selene .` / `luacheck .` / `stylua --check .`
3. **Runtime Verification (Potassium MCP)**:
   - Call `list_clients` to verify active Roblox PID.
   - Run full script via `execute_script`:
     ```luau
     local ok, err = pcall(function()
         loadstring(readfile("NVL-Win.lua"))()
     end)
     print("VERIFY_RESULT:", ok, err)
     ```
   - Call `read_console` with `after_cursor` to confirm `true nil` and zero runtime errors.
4. **Fix-Until-Pass**: If any lint/syntax/runtime error occurs, fix it and re-run the verification loop before reporting completion.
5. **Honest Reporting**: If no client or local linter is available, explicitly report status as `Not Tested` and state what was verified statically.

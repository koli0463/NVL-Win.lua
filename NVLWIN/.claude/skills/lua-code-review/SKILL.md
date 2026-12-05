---
name: lua-code-review
description: Strict Lua & Roblox Luau code review checklist covering scoping, GC pressure, error handling, memory leaks, and Zero FPS Impact.
---

# Lua & Luau Code Review Checklist

1. **No Accidental Globals**: Every variable/function must be `local` (except intentional module table exports). Reject `_G` and `shared`.
2. **Loop & GC Efficiency**:
   - Cache hot stdlib/math functions (`local floor = math.floor`, `local insert = table.insert`) outside tight loops.
   - Reuse tables (`table.clear`) instead of allocating new tables every frame.
3. **Zero FPS Impact**:
   - No `readfile`, `writefile`, `getasset`, or uncached `GetObjects` inside `RenderStepped`, `Heartbeat`, `Stepped`, or animation loops.
4. **Safe Error Handling**:
   - Wrap I/O, HTTP, `GetProductInfo`, `GetUserIdFromNameAsync`, `GetHumanoidDescriptionFromUserIdAsync`, and `GetObjects` in `pcall` / `xpcall`.
   - Use idiomatic `return nil, err_msg` for helper functions that can fail.
5. **Memory & Connection Cleanup**:
   - Track every `RBXScriptConnection` and `:Disconnect()` on disable/destroy.
   - Preserve `RightGrip` and equipped `Tool` instances during character/rig swaps.

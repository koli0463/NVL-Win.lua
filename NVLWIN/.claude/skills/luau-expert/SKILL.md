---
name: luau-expert
description: Luau & Roblox clean code guidelines, strict typing, memory leak prevention, server-client architecture, and Roblox style guide. Use when writing, reviewing, or refactoring Luau/Roblox scripts.
---

# Luau Architecture & Clean Code Skill

## Core Principles

1. **Strict Type Checking (Pragmatic Application)**:
   - Apply `--!strict` and custom explicit types (`export type`) to newly created modular components and utility libraries.
   - Do NOT dogmatically force `--!strict` onto large legacy monolithic scripts (e.g. `NVL.lua`, `neverlosedahood-original.lua`) where it introduces false-positive linter errors and impedes surgical fixes.

2. **Controlled State & Immutability**:
   - Functions should be predictable and deterministic where possible.
   - Avoid mutating shared state across unmanaged external listeners.
   - For UI drawing proxies, animations, and render loops: favor controlled in-place mutations over excessive table allocations to prevent garbage collection frame drops.

3. **Memory Leak Prevention (CRITICAL)**:
   - **Connections**: Every `RBXScriptConnection` created MUST be stored (in a table, Maid, Janitor, or Trove) and explicitly `:Disconnect()`-ed on cleanup or destroy.
   - **Instances**: Call `:Destroy()` on instances when no longer needed and assign references to `nil`.
   - **Tables**: Use `table.clear(self._connections)` after disconnecting to free up memory.
   - **Loops/Events**: Never leave hanging `RenderStepped`, `Heartbeat`, `Stepped`, or `task.spawn` loops without exit conditions or cancellation tokens.

4. **Zero FPS Impact & Performance Rules**:
   - Never perform synchronous disk I/O (`readfile`, `writefile`, `getasset`), long computations, or heavy table allocations inside `RenderStepped`, `Heartbeat`, or animation loops.
   - Keep file access and network requests event-driven (e.g. user action, button click, one-time init).

5. **Server Authoritative & Security**:
   - Never trust client data passed to `RemoteEvent` or `RemoteFunction`.
   - Always validate data types, bounds, rates/cooldowns, and user permissions on the Server.

---

## Anti-Patterns to REJECT

- ❌ Using `_G` or `shared` (Use dedicated ModuleScripts or shared singletons).
- ❌ Calling deprecated globals: `wait()` -> use `task.wait()`, `spawn()` -> use `task.spawn()`, `delay()` -> use `task.delay()`.
- ❌ Unconnected `Instance.Touched` or events without a disconnect/cleanup strategy.
- ❌ Deep nested callbacks (Flatten logic using early returns / guard clauses).
- ❌ Duplicate logic across files (Prefer config flags / modular utilities).

---

## Standard ModuleScript Architecture Template

```luau
--!strict

local MyModule = {}
MyModule.__index = MyModule

export type Self = {
	_connections: { [string]: RBXScriptConnection },
	IsActive: boolean,
}

export type MyModule = typeof(setmetatable({} :: Self, MyModule))

function MyModule.new(): MyModule
	local self = setmetatable({} :: Self, MyModule)
	self._connections = {}
	self.IsActive = true
	return self
end

function MyModule.Destroy(self: MyModule)
	if not self.IsActive then
		return
	end
	
	for name, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	
	self.IsActive = false
end

return MyModule
```

---

## Roblox Style Guide & Conventions

- **PascalCase**: Services (`Players`, `RunService`), Instances (`Workspace`, `Part`), Classes/Components, Public Methods/Properties (`MyModule.new()`, `self.IsActive`).
- **camelCase**: Local variables (`local playerGui`), function arguments (`function doAction(targetPlayer)`), private methods/fields (`self._connections`).
- **SCREAMING_SNAKE_CASE**: Constants (`local MAX_RETRY_COUNT = 3`).
- **Guard Clauses**: Use early exit pattern:
  ```luau
  local function processPlayer(player: Player?)
      if not player then
          return
      end
      if not player.Character then
          return
      end
      -- Process
  end
  ```

---

## Type Definitions & External API Reference

- Roblox Types context: [roblox-ts/roblox-types](https://github.com/roblox-ts/roblox-types)
- Official API Dump Tracker: [MaximumADHD/Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker) (API-Dump.json)
- Style Guide: [steve-ly/roblox-lua-style-guide](https://github.com/steve-ly/roblox-lua-style-guide)

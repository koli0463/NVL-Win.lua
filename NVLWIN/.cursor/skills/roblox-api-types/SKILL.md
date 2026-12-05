---
name: roblox-api-types
description: Roblox Luau DataModel, Instances, and API dump reference guidelines. Use when checking Roblox API methods, properties, events, and verifying method signatures.
---

# Roblox API & Type Definitions Guide

## References & Sources
- **Roblox Type Definitions**: [roblox-ts/roblox-types](https://github.com/roblox-ts/roblox-types)
- **Roblox API Dump Tracker**: [MaximumADHD/Roblox-Client-Tracker](https://github.com/MaximumADHD/Roblox-Client-Tracker) (`API-Dump.json`)
- **Luau Style Guide**: [steve-ly/roblox-lua-style-guide](https://github.com/steve-ly/roblox-lua-style-guide)

## Guidelines for API Verification
1. **Never Assume Deprecated or Non-Existent APIs**:
   - Verify Roblox instance methods exist before calling them (e.g. `task.wait` vs `wait`, `UserInputService:GetMouseLocation()` vs deprecated mouse methods).
2. **Type Annotations for Roblox DataModels**:
   - Annotate service references explicitly:
     ```luau
     local Players: Players = game:GetService("Players")
     local RunService: RunService = game:GetService("RunService")
     local UserInputService: UserInputService = game:GetService("UserInputService")
     local TweenService: TweenService = game:GetService("TweenService")
     ```
   - Annotate player components:
     ```luau
     local localPlayer: Player = Players.LocalPlayer
     local character: Model? = localPlayer.Character
     local humanoid: Humanoid? = if character then (character:FindFirstChildOfClass("Humanoid") :: Humanoid?) else nil
     ```
3. **Signal Connections Typing**:
   - Explicitly type event connections to enable safe cleanup:
     ```luau
     local connection: RBXScriptConnection = RunService.RenderStepped:Connect(function(deltaTime: number)
         -- Render loop logic
     end)
     ```

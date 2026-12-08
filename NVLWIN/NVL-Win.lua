--[[
    ========================================================================
    NVL-Win.lua - Main Execution Script for Neverlose / Memory UI
    Pixel-Perfect Luau Interface matching NVL_PRIVATE with Crown Logo,
    Dynamic Place/Game SubTitle, Live NEVERLOSE Watermark, Discord Sync,
    Spectators Window with Real-time Player Tracking, Harion Secure Protection,
    and Complete Tabs + TopBar Sub-Tabs (Thread, Enemy, Other, Team).
    ========================================================================
]]

-- ========================================================================
-- Environment Protection & Anti-Detection Layer (Extracted from Harion)
-- ========================================================================
do
	local cloneref = cloneref or function(o) return o end
	local safeNewcclosure = newcclosure or function(fn) return fn end

	if not getgenv().__NVL_Protected then
		getgenv().__NVL_Protected = true

		if setthreadidentity then
			pcall(setthreadidentity, 8)
		end

		-- Hook LocalPlayer.Kick to prevent game scripts from client-kicking when UI is injected
		pcall(function()
			local Players = cloneref(game:GetService("Players"))
			local lp = Players.LocalPlayer
			if lp and hookfunction then
				local oldKick
				oldKick = hookfunction(lp.Kick, safeNewcclosure(function(self, ...)
					if self == lp then
						warn("[NVL-Win] Security Guard: Game client-kick attempt blocked.")
						return nil
					end
					return oldKick(self, ...)
				end))
			end
		end)

		-- CameraSecurity & Analytics metatable tamper bypass (from Harion.txt)
		pcall(function()
			local okEnv, renv = pcall(getrenv)
			local setmt = okEnv and renv and renv.setmetatable
			if hookfunction and setmt then
				local oldSetmt = setmt
				hookfunction(setmt, safeNewcclosure(function(t, mt)
					if mt and type(mt) == "table" and rawget(mt, "__mode") then
						local mode = rawget(mt, "__mode")
						if mode == "kv" or mode == "v" or mode == "k" then
							local okTrace, trace = pcall(debug.traceback)
							if okTrace and type(trace) == "string" then
								if trace:find("MiscellaneousController", 1, true)
									or trace:find("CameraSecurity", 1, true)
									or trace:find("AnalyticsPipelineController", 1, true) then
									return oldSetmt({ 1, 2, 3 }, {})
								end
							end
						end
					end
					return oldSetmt(t, mt)
				end))
			end
		end)
	end
end

-- Load Asset Bundle
local MemoryAssets = nil
pcall(function()
	if isfile and isfile("uisimbl/memory_assets.lua") then
		MemoryAssets = loadstring(readfile("uisimbl/memory_assets.lua"))()
	elseif isfile and isfile("NVLWIN/memory_assets.lua") then
		MemoryAssets = loadstring(readfile("NVLWIN/memory_assets.lua"))()
	elseif isfile and isfile("memory_assets.lua") then
		MemoryAssets = loadstring(readfile("memory_assets.lua"))()
	else
		local okHttp, rawAssets = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/koli0463/NVL-Win.lua/main/NVLWIN/memory_assets.lua")
		end)
		if okHttp and rawAssets and #rawAssets > 0 then
			MemoryAssets = loadstring(rawAssets)()
		end
	end
end)
MemoryAssets = MemoryAssets or { Icons = {} }

-- Load Library (Local updated lib.lua first, GitHub fallback)
local MemoryUI = nil
pcall(function()
	if isfile and isfile("NVLWIN/lib.lua") then
		MemoryUI = loadstring(readfile("NVLWIN/lib.lua"))()
	elseif isfile and isfile("lib.lua") then
		MemoryUI = loadstring(readfile("lib.lua"))()
	elseif isfile and isfile("uisimbl/lib.lua") then
		MemoryUI = loadstring(readfile("uisimbl/lib.lua"))()
	elseif isfile and isfile("uisimbl/memory_library.lua") then
		MemoryUI = loadstring(readfile("uisimbl/memory_library.lua"))()
	else
		local okHttp, rawLib = pcall(function()
			return game:HttpGet("https://raw.githubusercontent.com/koli0463/NVL-Win.lua/main/NVLWIN/lib.lua")
		end)
		if okHttp and rawLib and #rawLib > 0 then
			MemoryUI = loadstring(rawLib)()
		end
	end
end)

if not MemoryUI then
	error("[NVL-Win] Could not load lib.lua!")
end
getgenv().MemoryUI = MemoryUI

-- ========================================================================
-- Initialize Main Window (Neverlose / Memory UI)
-- ========================================================================
local Window = MemoryUI:CreateWindow({
	Title = "NVL-Win.lua",
	-- SubTitle automatically resolves to the real Game/Place Name!
	SubTitle = "",
	Size = UDim2.new(0, 868, 0, 681),
	ToggleKey = Enum.KeyCode.RightShift,
	LoginRequired = false,
})

getgenv().NVL_MemoryUI = MemoryUI
getgenv().NVL_Window = Window

-- Initialize Live Watermark (NEVERLOSE) & Dynamic Spectators List
local Watermark = Window:CreateWatermark({
	Title = "NEVERLOSE",
	Server = "LOBBY",
	Visible = true,
})

local Spectators = Window:CreateSpectators({
	Title = "Spectators",
	Visible = true,
	AutoTrack = true,
})

local Keybinds = Window:CreateKeybinds({
	Title = "Keybinds",
	Visible = true,
})

-- ========================================================================
-- Sidebar Navigation Setup (Matching 1:1 Reference Hierarchy)
-- ========================================================================

-- CATEGORY 1: AIMBOT
Window:CreateCategory("AIMBOT")

-- 1.1 General Tab (Active tab with SubTabs: Thread, Enemy, Other, Team)
local GeneralTab = Window:CreateTab({
	Name = "General",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTabs = { "Thread", "Enemy", "Other", "Team" },
})

-- 1.2 Aimbot Tab
local AimbotTab = Window:CreateTab({
	Name = "Aimbot",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTabs = { "Main", "Target", "Accuracy" },
})

-- 1.3 Others Tab
local OthersTab = Window:CreateTab({
	Name = "Others",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTabs = { "Triggerbot", "Overrides" },
})

-- CATEGORY 2: VISUALS
Window:CreateCategory("VISUALS")

-- 2.1 Players Tab
local PlayersTab = Window:CreateTab({
	Name = "Players",
	Icon = MemoryAssets.Icons.users or "",
	SubTabs = { "Enemies", "Teammates", "Self" },
})

-- 2.2 World Tab (Single Unified Tab Window)
local WorldTab = Window:CreateTab({
	Name = "World",
	Icon = MemoryAssets.Icons.world_2_fill or "",
	SubTabs = {},
})

-- 2.3 View Tab
local ViewTab = Window:CreateTab({
	Name = "View",
	Icon = MemoryAssets.Icons.eye or "",
	SubTabs = { "Camera", "FOV" },
})

-- CATEGORY 3: MISCELLANEOUS
Window:CreateCategory("MISCELLANEOUS")

-- 3.1 Movement Tab
local MovementTab = Window:CreateTab({
	Name = "Movement",
	Icon = MemoryAssets.Icons.gamepad_bold or "",
	SubTabs = { "Speed", "Bhop", "Flight" },
})

-- 3.2 Exploits Tab
local ExploitsTab = Window:CreateTab({
	Name = "Exploits",
	Icon = MemoryAssets.Icons.pencil or "",
	SubTabs = { "Desync", "Fake Lag", "Server" },
})

-- 3.3 Config Tab
local ConfigTab = Window:CreateTab({
	Name = "Config",
	Icon = MemoryAssets.Icons.settings_bold or "",
	SubTabs = { "Presets", "HUD", "Binds" },
})

-- ========================================================================
-- Combat & Silent Aim Engine (New Method - Universal Hook & FOV)
-- ========================================================================
local CombatState = {
	Enabled = true,
	SilentAim = false,
	AutoFire = false,
	AutoRevolver = false,
	AntiStep = true,
	Backtracking = 100,
	DrawFOV = true,
	VisibleFOV = true,
	FOVRadius = 150,
	FOVColor = Color3.fromRGB(186, 145, 252),
	FOVTargetColor = Color3.fromRGB(255, 80, 100),
	Hitchance = 100,
	VisibleCheck = true,
	Autowall = false,
	PrioritizeLowHealth = true,
	IgnoreFriends = true,
	MaxDistance = 500,
	TargetPart = "HumanoidRootPart",
	BodyAimbotMode = "Head, Body, Chest, Neck",
	Prediction = 0.135,
	FirstBulletDelay = 0,
	AfterKillDelay = 500,
	TeleportBoost = false,

	-- New Combat Methods
	TargetPlayers = true,
	TargetNPCs = false,
	Triggerbot = false,
	TriggerbotDelay = 35,
	TriggerbotHeadOnly = false,
	TriggerbotRange = 350,
	TargetLock = false,
	TargetLockSmoothness = 0.25,
	TargetPriority = "Target",
	NoSpread = false,
	NoRecoil = false,
	FastCooldown = false,
	AutoReload = false,
	LockedPlayer = nil,
	LockedTargetPart = nil,

	-- Anti-Desync Spatial Density Clustering Resolver (New UE Density Method)
	Resolver = true,
	ResolverMethod = "Spatial Density Cluster (UE)",
	ResolverForgiveness = 14.4,
	ResolverRefresh = 3.0,
	ResolverVoidBonus = 5.0,
	ResolverDistPenalty = 2.0,

	-- Backtrack Target Visual Ghost (Resolver & Prediction based)
	BacktrackEnabled = false,
	BacktrackMode = "Resolver Ghost",
	BacktrackColor = Color3.fromRGB(186, 145, 252),
	BacktrackTransparency = 0.55,
}
getgenv().CombatState = CombatState
local NVL_ResolverToggles = {}
local _syncingResolver = false
local function SetResolverSynced(val)
	if _syncingResolver then return end
	_syncingResolver = true
	CombatState.Resolver = val
	for _, tog in ipairs(NVL_ResolverToggles) do
		if tog and tog.Set and tog.Get and tog.Get() ~= val then
			pcall(tog.Set, val)
		end
	end
	_syncingResolver = false
end

local CurrentTarget = nil
local CurrentTargetPart = nil

local CoreGui = (gethui and gethui()) or (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
local UserInputService = cloneref and cloneref(game:GetService("UserInputService")) or game:GetService("UserInputService")
local RunService = cloneref and cloneref(game:GetService("RunService")) or game:GetService("RunService")
local Players = cloneref and cloneref(game:GetService("Players")) or game:GetService("Players")
local TweenService = cloneref and cloneref(game:GetService("TweenService")) or game:GetService("TweenService")
local Workspace = cloneref and cloneref(game:GetService("Workspace")) or game:GetService("Workspace")
local Camera = Workspace.CurrentCamera
local lp = Players.LocalPlayer

-- Clean previous script connections to prevent accumulating background tasks
if getgenv().__NVL_Connections then
	for _, conn in ipairs(getgenv().__NVL_Connections) do
		pcall(function() conn:Disconnect() end)
	end
end
getgenv().__NVL_Connections = {}

local function NVL_Connect(signal, callback)
	local conn = signal:Connect(callback)
	table.insert(getgenv().__NVL_Connections, conn)
	return conn
end

local oldFovGui = CoreGui:FindFirstChild("NVL_FOV_Container")
if oldFovGui then oldFovGui:Destroy() end

local FOVGui = Instance.new("ScreenGui")
FOVGui.Name = "NVL_FOV_Container"
FOVGui.ResetOnSpawn = false
FOVGui.Parent = CoreGui

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "FOVCircle"
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Size = UDim2.new(0, CombatState.FOVRadius * 2, 0, CombatState.FOVRadius * 2)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Visible = CombatState.Enabled and CombatState.DrawFOV
FOVCircle.Parent = FOVGui

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Thickness = 1.5
FOVStroke.Color = CombatState.FOVColor
FOVStroke.Transparency = 0.2
FOVStroke.Parent = FOVCircle

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

local function UpdateFOVCircle()
	if FOVCircle and FOVCircle.Parent then
		local mousePos = UserInputService:GetMouseLocation()
		FOVCircle.Position = UDim2.new(0, mousePos.X, 0, mousePos.Y)
		FOVCircle.Size = UDim2.new(0, CombatState.FOVRadius * 2, 0, CombatState.FOVRadius * 2)
		FOVCircle.Visible = CombatState.Enabled and CombatState.DrawFOV and CombatState.VisibleFOV
		if FOVStroke then
			if CurrentTarget and CurrentTargetPart then
				FOVStroke.Color = CombatState.FOVTargetColor
			else
				FOVStroke.Color = CombatState.FOVColor
			end
		end
	end
end

-- ========================================================================
-- Anti-Desync Spatial Density Clustering Resolver (New Method: UE Density Centroid)
-- ========================================================================
local ResolverHistory = {}

local function ResolveTargetPosition(targetInstance, rawPos)
	if not CombatState.Resolver or not targetInstance or not rawPos then
		return rawPos
	end

	local now = tick()
	local hist = ResolverHistory[targetInstance]
	if not hist or (now - hist.lastRefresh >= CombatState.ResolverRefresh) then
		hist = {
			samples = {},
			lastRefresh = now,
			resolvedPos = rawPos,
		}
		ResolverHistory[targetInstance] = hist
	end

	-- Dynamic forgiveness calculation (from ueresolver.txt)
	local forgiveness = CombatState.ResolverForgiveness
	local distFromOrigin = math.abs(rawPos.X) + math.abs(rawPos.Z)
	if distFromOrigin < 8955 then
		forgiveness = forgiveness + CombatState.ResolverVoidBonus
	end

	local localChar = lp.Character
	local localHrp = localChar and localChar:FindFirstChild("HumanoidRootPart")
	if localHrp then
		local dist = (rawPos - localHrp.Position).Magnitude
		local penalty = (dist / 100) * CombatState.ResolverDistPenalty
		forgiveness = math.clamp(forgiveness - penalty, 1, 100)
	end

	-- Buffer samples (up to 50 samples for 0-latency density clustering)
	table.insert(hist.samples, { pos = rawPos, time = now })
	if #hist.samples > 50 then
		table.remove(hist.samples, 1)
	end

	local samples = hist.samples
	if #samples < 3 then
		return rawPos
	end

	local method = CombatState.ResolverMethod or "Spatial Density Cluster (UE)"

	if method == "Centroid Density" then
		local sum = Vector3.zero
		for i = 1, #samples do sum = sum + samples[i].pos end
		local centroid = sum / #samples
		hist.resolvedPos = centroid
		return centroid
	elseif method == "Kalman Prediction" then
		if not hist.kalmanPos then
			hist.kalmanPos = rawPos
			hist.kalmanP = 1.0
		end
		local p_pred = hist.kalmanP + 0.05
		local gain = p_pred / (p_pred + 0.5)
		hist.kalmanPos = hist.kalmanPos + (rawPos - hist.kalmanPos) * gain
		hist.kalmanP = (1 - gain) * p_pred
		hist.resolvedPos = hist.kalmanPos
		return hist.kalmanPos
	elseif method == "Velocity Extrapolation" then
		local char = (targetInstance:IsA("Player") and targetInstance.Character) or targetInstance
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local vel = hrp and hrp.AssemblyLinearVelocity or Vector3.zero
		local pingSec = 0.06
		local resolved = rawPos + (vel * pingSec)
		hist.resolvedPos = resolved
		return resolved
	elseif method == "Inverse Acceleration" then
		local pPrev = samples[#samples - 1] and samples[#samples - 1].pos or rawPos
		local pPrev2 = samples[#samples - 2] and samples[#samples - 2].pos or pPrev
		local vel1 = pPrev - pPrev2
		local vel2 = rawPos - pPrev
		local accel = vel2 - vel1
		if accel.Magnitude > 12 then
			local smoothed = pPrev + (vel1 * 0.8)
			hist.resolvedPos = smoothed
			return smoothed
		end
		return rawPos
	elseif method == "Delta Angle Centroid" then
		local char = (targetInstance:IsA("Player") and targetInstance.Character) or targetInstance
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local torso = char and (char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso"))
		if hrp and torso then
			local delta = hrp.CFrame.LookVector:Cross(torso.CFrame.LookVector)
			local angleOffset = delta * (forgiveness * 0.2)
			local resolved = rawPos - angleOffset
			hist.resolvedPos = resolved
			return resolved
		end
		return rawPos
	elseif method == "History Rewind Tick" then
		local bestSample = samples[1].pos
		local minDelta = math.huge
		for i = 2, #samples do
			local d = (samples[i].pos - samples[i-1].pos).Magnitude
			if d < minDelta then
				minDelta = d
				bestSample = samples[i].pos
			end
		end
		hist.resolvedPos = bestSample
		return bestSample
	else
		-- "Spatial Density Cluster (UE)"
		local bestCount = 0
		local bestCentroid = rawPos
		local minCluster = 3

		for i = 1, #samples do
			local p1 = samples[i].pos
			local clusterCount = 0
			local clusterSum = Vector3.zero

			for j = 1, #samples do
				local p2 = samples[j].pos
				if (p1 - p2).Magnitude <= forgiveness then
					clusterCount = clusterCount + 1
					clusterSum = clusterSum + p2
				end
			end

			if clusterCount >= minCluster and clusterCount > bestCount then
				bestCount = clusterCount
				bestCentroid = clusterSum / clusterCount
			end
		end

		if bestCount >= minCluster then
			hist.resolvedPos = bestCentroid
			return bestCentroid
		end

		return rawPos
	end
end
getgenv().ResolveTargetPosition = ResolveTargetPosition

-- Helper: Resolve Preferred Hitbox part (7 modes)
local function GetTargetHitboxPart(char)
	if not char then return nil end
	local head = char:FindFirstChild("Head")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local upperTorso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	local lowerTorso = char:FindFirstChild("LowerTorso") or upperTorso or hrp

	local pref = CombatState.TargetPart or "Head"
	if CombatState.BodyAimbotMode == "Head Only" then
		return head or hrp
	elseif CombatState.BodyAimbotMode == "Chest Only" then
		return upperTorso or hrp
	elseif CombatState.BodyAimbotMode == "Pelvis Only" then
		return lowerTorso or hrp
	end

	if pref == "Head" then
		return head or hrp
	elseif pref == "HumanoidRootPart" then
		return hrp or upperTorso or head
	elseif pref == "UpperTorso" then
		return upperTorso or hrp or head
	elseif pref == "LowerTorso" then
		return lowerTorso or hrp or head
	elseif pref == "Random" then
		local pool = {}
		if head then table.insert(pool, head) end
		if upperTorso then table.insert(pool, upperTorso) end
		if lowerTorso then table.insert(pool, lowerTorso) end
		if hrp then table.insert(pool, hrp) end
		return #pool > 0 and pool[math.random(1, #pool)] or (head or hrp)
	elseif pref == "Nearest Bone" then
		local mPos = UserInputService:GetMouseLocation()
		local bestBone = head or hrp
		local minD = math.huge
		for _, part in ipairs({ head, upperTorso, lowerTorso, hrp }) do
			if part then
				local sp, onS = Camera:WorldToViewportPoint(part.Position)
				if onS then
					local d = (Vector2.new(sp.X, sp.Y) - mPos).Magnitude
					if d < minD then minD = d bestBone = part end
				end
			end
		end
		return bestBone
	elseif pref == "Smart Multi-Point" then
		if CombatState.VisibleCheck and Camera then
			local cp = Camera.CFrame.Position
			for _, part in ipairs({ head, upperTorso, lowerTorso, hrp }) do
				if part then
					local rp = RaycastParams.new()
					rp.FilterType = Enum.RaycastFilterType.Exclude
					rp.FilterDescendantsInstances = { lp.Character, char }
					if not Workspace:Raycast(cp, part.Position - cp, rp) then
						return part
					end
				end
			end
		end
		return head or hrp
	end
	return head or hrp
end

-- Target Selection (New Method: Priority scoring + wall check)
local function GetClosestTarget()
	if not CombatState.Enabled then return nil, nil end

	-- If Target priority is active and we have a valid locked player, stick with them
	if CombatState.TargetPriority == "Target" and CombatState.LockedPlayer then
		local p = CombatState.LockedPlayer
		local isPlayer = p and typeof(p) == "Instance" and p:IsA("Player")
		if isPlayer and CombatState.TargetPlayers == false then
			CombatState.LockedPlayer = nil
			CombatState.LockedTargetPart = nil
		else
			local char = isPlayer and p.Character or p
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local head = char and char:FindFirstChild("Head")
			if char and char.Parent and hum and hum.Health > 0 and (hrp or head) then
				local targetPart = GetTargetHitboxPart(char)
				return p, targetPart
			else
				CombatState.LockedPlayer = nil
				CombatState.LockedTargetPart = nil
			end
		end
	end

	local mousePos = UserInputService:GetMouseLocation()
	local bestTarget = nil
	local bestPart = nil
	local bestScore = math.huge
	local camPos = Camera and Camera.CFrame.Position or Vector3.zero

	-- 1. Scan Players (Only when TargetPlayers is enabled)
	if CombatState.TargetPlayers ~= false then
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= lp and player.Character then
				local char = player.Character
				local hum = char:FindFirstChildOfClass("Humanoid")
				local hrp = char:FindFirstChild("HumanoidRootPart")
				local head = char:FindFirstChild("Head")

				if hum and hum.Health > 0 and (hrp or head) then
					if CombatState.IgnoreFriends and Spectators and Spectators.GetRelation then
						local rel = Spectators.GetRelation(player.Name)
						if rel == "Friendly" then
							continue
						end
					end

					local targetPart = GetTargetHitboxPart(char)
					if not targetPart then continue end
					local partPos = targetPart.Position
					local distToPlayer = (camPos - partPos).Magnitude

					if distToPlayer <= CombatState.MaxDistance then
						local screenPos, onScreen = Camera:WorldToViewportPoint(partPos)
						if onScreen then
							local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
							if screenDist <= CombatState.FOVRadius then
								local isVisible = true
								if CombatState.VisibleCheck and not CombatState.Autowall then
									local rayParams = RaycastParams.new()
									rayParams.FilterType = Enum.RaycastFilterType.Exclude
									rayParams.FilterDescendantsInstances = { lp.Character, char }
									local rayResult = Workspace:Raycast(camPos, partPos - camPos, rayParams)
									if rayResult then
										isVisible = false
									end
								end

								if isVisible then
									local priority = CombatState.TargetPriority or "Target"
									local score = screenDist
									if priority == "Lowest Distance" then
										score = distToPlayer
									elseif priority == "Lowest Health" then
										score = hum.Health
									elseif priority == "Closest to Crosshair" then
										score = screenDist
									elseif priority == "Highest Threat" then
										local tool = char:FindFirstChildOfClass("Tool")
										local threatMult = tool and 0.4 or 1.0
										score = screenDist * threatMult
									elseif priority == "Velocity Vector" then
										local spd = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
										score = 1000 / math.max(spd, 1)
									elseif priority == "Unshielded First" then
										local hasFF = char:FindFirstChildOfClass("ForceField") ~= nil
										score = screenDist * (hasFF and 5.0 or 1.0)
									else
										score = screenDist
										if CombatState.PrioritizeLowHealth then
											score = score * (hum.Health / math.max(hum.MaxHealth, 1))
										end
									end

									if score < bestScore then
										bestScore = score
										bestTarget = player
										bestPart = targetPart
									end
								end
							end
						end
					end
				end
			end
		end
	end

	-- 2. Scan NPCs / Bots (When TargetNPCs is enabled)
	if CombatState.TargetNPCs then
		for _, model in ipairs(Workspace:GetChildren()) do
			if model:IsA("Model") and model ~= lp.Character and not Players:GetPlayerFromCharacter(model) then
				local hum = model:FindFirstChildOfClass("Humanoid")
				local hrp = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Torso") or model:FindFirstChild("Head")
				local head = model:FindFirstChild("Head")
				if hum and hum.Health > 0 and hrp then
					local targetPart = GetTargetHitboxPart(model)
					if not targetPart then continue end
					local partPos = targetPart.Position
					local distToNpc = (camPos - partPos).Magnitude

					if distToNpc <= CombatState.MaxDistance then
						local screenPos, onScreen = Camera:WorldToViewportPoint(partPos)
						if onScreen then
							local screenDist = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
							if screenDist <= CombatState.FOVRadius then
								local isVisible = true
								if CombatState.VisibleCheck and not CombatState.Autowall then
									local rayParams = RaycastParams.new()
									rayParams.FilterType = Enum.RaycastFilterType.Exclude
									rayParams.FilterDescendantsInstances = { lp.Character, model }
									local rayResult = Workspace:Raycast(camPos, partPos - camPos, rayParams)
									if rayResult then
										isVisible = false
									end
								end

								if isVisible then
									local priority = CombatState.TargetPriority or "Target"
									local score = screenDist
									if priority == "Lowest Distance" then
										score = distToNpc
									elseif priority == "Lowest Health" then
										score = hum.Health
									elseif priority == "Closest to Crosshair" then
										score = screenDist
									elseif priority == "Velocity Vector" then
										local spd = hrp and hrp.AssemblyLinearVelocity.Magnitude or 0
										score = 1000 / math.max(spd, 1)
									end

									if score < bestScore then
										bestScore = score
										bestTarget = model
										bestPart = targetPart
									end
								end
							end
						end
					end
				end
			end
		end
	end

	return bestTarget, bestPart
end
getgenv().GetClosestTarget = GetClosestTarget

-- Triggerbot Engine (New Method - Raycast Target Interception)
local lastTriggerShot = 0
local function ProcessTriggerbot()
	if not CombatState.Triggerbot then return end
	local now = tick()
	if (now - lastTriggerShot) < (CombatState.TriggerbotDelay / 1000) then return end

	local mousePos = UserInputService:GetMouseLocation()
	local ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)
	local rayParams = RaycastParams.new()
	rayParams.FilterType = Enum.RaycastFilterType.Exclude
	rayParams.FilterDescendantsInstances = { lp.Character }

	local res = Workspace:Raycast(ray.Origin, ray.Direction * CombatState.TriggerbotRange, rayParams)
	if res and res.Instance then
		local hitChar = res.Instance:FindFirstAncestorOfClass("Model")
		local hitPlayer = hitChar and Players:GetPlayerFromCharacter(hitChar)
		if hitPlayer and hitPlayer ~= lp then
			local hum = hitChar:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				if CombatState.TriggerbotHeadOnly and res.Instance.Name ~= "Head" then
					return
				end
				if CombatState.IgnoreFriends and Spectators and Spectators.GetRelation then
					if Spectators.GetRelation(hitPlayer.Name) == "Friendly" then return end
				end
				lastTriggerShot = now
				local tool = lp.Character and lp.Character:FindFirstChildOfClass("Tool")
				if tool then
					tool:Activate()
				elseif mouse1click then
					mouse1click()
				end
			end
		end
	end
end

-- Fast Tool Cooldown & Weapon Handling Engine
local lastReloadAttempt = 0
local function ProcessWeaponHandling()
	local char = lp.Character
	if not char then return end
	local tool = char:FindFirstChildOfClass("Tool")
	if not tool then return end

	-- Fast Tool Cooldown (bypass tool debounce, reset Tool.Enabled)
	if CombatState.FastCooldown then
		if not tool.Enabled then
			tool.Enabled = true
		end
		for _, name in ipairs({ "Cooldown", "cooldown", "Debounce", "debounce", "Delay", "delay", "FireRate", "firerate" }) do
			local val = tool:FindFirstChild(name)
			if val and val:IsA("NumberValue") and val.Value > 0.05 then
				val.Value = 0.01
			end
			local attr = tool:GetAttribute(name)
			if type(attr) == "number" and attr > 0.05 then
				tool:SetAttribute(name, 0.01)
			end
		end
	end

	-- Auto Reload (detect empty clip / zero ammo and press R or fire reload remote)
	if CombatState.AutoReload then
		local now = tick()
		if now - lastReloadAttempt > 1.0 then
			local needsReload = false
			for _, name in ipairs({ "Ammo", "ammo", "Clip", "clip", "CurrentAmmo", "Bullets", "Mag" }) do
				local val = tool:FindFirstChild(name)
				if val and (val:IsA("IntValue") or val:IsA("NumberValue")) and val.Value <= 0 then
					needsReload = true
					break
				end
				local attr = tool:GetAttribute(name)
				if type(attr) == "number" and attr <= 0 then
					needsReload = true
					break
				end
			end

			if needsReload then
				lastReloadAttempt = now
				local reloadRemote = tool:FindFirstChild("Reload") or tool:FindFirstChild("ReloadEvent")
				if reloadRemote and reloadRemote:IsA("RemoteEvent") then
					pcall(function() reloadRemote:FireServer() end)
				elseif keypress and keyrelease then
					keypress(0x52) -- KeyCode R
					task.delay(0.05, function() keyrelease(0x52) end)
				end
			end
		end
	end
end

-- Update Loop for Combat (RenderStepped)
NVL_Connect(RunService.RenderStepped, function(dt)
	UpdateFOVCircle()

	-- If Target Lock is active and we have a LockedPlayer, persistently track them
	if CombatState.TargetLock and CombatState.LockedPlayer then
		local p = CombatState.LockedPlayer
		local char = p and p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local head = char and char:FindFirstChild("Head")
		if p and p.Parent and char and hum and hum.Health > 0 and (hrp or head) then
			local targetPart = (CombatState.BodyAimbotMode == "Head Only" and head) or (head or hrp)
			CurrentTarget = p
			CurrentTargetPart = targetPart
		else
			CombatState.LockedPlayer = nil
			CombatState.LockedTargetPart = nil
			CurrentTarget, CurrentTargetPart = GetClosestTarget()
		end
	else
		CurrentTarget, CurrentTargetPart = GetClosestTarget()
	end

	-- Auto Fire
	if CombatState.Enabled and CombatState.AutoFire and CurrentTarget and CurrentTargetPart then
		local char = lp.Character
		local tool = char and char:FindFirstChildOfClass("Tool")
		if tool then
			tool:Activate()
		end
	end

	-- Sticky Aim / Target Lock (Smooth Camera Tracking with Anti-Desync Resolver)
	if CombatState.Enabled and CombatState.TargetLock and CurrentTargetPart and Camera then
		local curCF = Camera.CFrame
		local rawAimPos = CurrentTargetPart.Position
		local resolvedPos = ResolveTargetPosition(CurrentTarget, rawAimPos)
		local aimPos = resolvedPos
		if CombatState.Prediction and CombatState.Prediction > 0 and CurrentTargetPart.AssemblyLinearVelocity then
			aimPos = aimPos + (CurrentTargetPart.AssemblyLinearVelocity * CombatState.Prediction)
		end
		local targetCF = CFrame.new(curCF.Position, aimPos)
		Camera.CFrame = curCF:Lerp(targetCF, math.clamp(CombatState.TargetLockSmoothness, 0.05, 1))
	end

	-- Triggerbot & Weapon Handling
	ProcessTriggerbot()
	ProcessWeaponHandling()
end)

-- Silent Aim Hooking (New Method: namecall interception with Anti-Desync Resolver)
pcall(function()
	if hookmetamethod then
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
			local method = getnamecallmethod()
			local args = { ... }

			if not checkcaller() and CombatState.Enabled and CombatState.SilentAim and CurrentTarget and CurrentTargetPart then
				if math.random(1, 100) <= CombatState.Hitchance then
					local rawAimPos = CurrentTargetPart.Position
					local resolvedPos = ResolveTargetPosition(CurrentTarget, rawAimPos)
					local predPos = resolvedPos + (CurrentTargetPart.Velocity * CombatState.Prediction)

					if method == "FireServer" and tostring(self) == "MainEvent" and args[1] == "UpdateMousePos" then
						args[2] = predPos
						return oldNamecall(self, unpack(args))
					end

					if method == "FireServer" and (string.find(tostring(self):lower(), "shoot") or string.find(tostring(self):lower(), "fire") or string.find(tostring(self):lower(), "hit") or string.find(tostring(self):lower(), "bullet")) then
						for i, v in ipairs(args) do
							if typeof(v) == "Vector3" then
								args[i] = predPos
								break
							end
						end
						return oldNamecall(self, unpack(args))
					end
				end
			end

			return oldNamecall(self, ...)
		end)
	end
end)

-- ========================================================================
-- Populate General Tab (Exact Replica of Reference Mockup)
-- ========================================================================

-- LEFT COLUMN CARDS:

-- Card 1: General
local CardGeneral = GeneralTab:CreateCard({
	Title = "General",
	Side = "left",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Thread",
})

CardGeneral:CreateToggle({
	Name = "Enable",
	Default = true,
	HasSettings = true,
	Keybind = Enum.KeyCode.F,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		CombatState.Enabled = v
		UpdateFOVCircle()
	end,
})

CardGeneral:CreateToggle({
	Name = "Auto Fire",
	Default = true,
	HasSettings = true,
	Keybind = Enum.KeyCode.E,
	Mode = "Hold",
	ShowInBinds = true,
	Callback = function(v)
		CombatState.AutoFire = v
	end,
})

CardGeneral:CreateToggle({
	Name = "Silent Aim",
	Default = false,
	Callback = function(v)
		CombatState.SilentAim = v
	end,
})

CardGeneral:CreateToggle({
	Name = "Auto Revolver",
	Default = false,
	Callback = function(v)
		CombatState.AutoRevolver = v
	end,
})

table.insert(NVL_ResolverToggles, CardGeneral:CreateToggle({
	Name = "Auto Resolver",
	Default = true,
	Callback = function(v)
		SetResolverSynced(v)
	end,
}))

CardGeneral:CreateToggle({
	Name = "Anti Step",
	Default = true,
	Callback = function(v)
		CombatState.AntiStep = v
	end,
})

CardGeneral:CreateSlider({
	Name = "Backtracking",
	Min = 0,
	Max = 200,
	Default = 100,
	Decimals = 2,
	Callback = function(v)
		CombatState.Backtracking = v
	end,
})

CardGeneral:CreateToggle({
	Name = "Draw FOV",
	Default = true,
	HasSettings = true,
	ColorBadge = true,
	ColorValue = CombatState.FOVColor,
	Callback = function(v)
		CombatState.DrawFOV = v
		UpdateFOVCircle()
	end,
	ColorCallback = function(c)
		CombatState.FOVColor = c
		UpdateFOVCircle()
	end,
})

-- Card 2: Accuracy
local CardAccuracy = GeneralTab:CreateCard({
	Title = "Accuracy",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Thread",
})

CardAccuracy:CreateDropdown({
	Name = "Visible",
	Options = { "Selection", "Raycast", "Hitbox Scan", "Multi-Point Trace", "Penetration Scan", "Angle Cone", "Strict Occlusion" },
	Default = "Selection",
	Callback = function(opt)
		CombatState.VisibleMode = opt
		CombatState.VisibleCheck = (opt ~= "Selection")
	end,
})

CardAccuracy:CreateDropdown({
	Name = "Force Conditions",
	Options = { "Type", "Health", "Distance", "Movement", "Airborne Only", "Lethal Threshold", "Enemy Reloading" },
	Default = "Type",
	Callback = function(opt)
		CombatState.ForceCondition = opt
	end,
})

CardAccuracy:CreateToggle({
	Name = "Head Safety If Lethal",
	Default = true,
	HasSettings = true,
	Callback = function(v)
		CombatState.HeadSafetyLethal = v
	end,
})

CardAccuracy:CreateDropdown({
	Name = "Body Aimbot",
	Options = { "Head, Body, Chest, Neck", "Head Only", "Chest Only", "Pelvis Only", "Upper & Lower Torso", "Smart Lethal Priority", "Limbs Adaptive" },
	Default = "Head, Body, Chest, Neck",
	Callback = function(opt)
		CombatState.BodyAimbotMode = opt
	end,
})

CardAccuracy:CreateSlider({
	Name = "Max Misses",
	Min = 0,
	Max = 100,
	Default = 100,
	Decimals = 0,
	Callback = function(v)
		print("[NVL-Win] Max Misses:", v)
	end,
})

-- Card 3: Misc
local CardMisc = GeneralTab:CreateCard({
	Title = "Misc",
	Side = "left",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Thread",
})

CardMisc:CreateToggle({
	Name = "Visible FOV",
	Default = true,
	Callback = function(v)
		CombatState.VisibleFOV = v
		UpdateFOVCircle()
	end,
})

-- RIGHT COLUMN CARDS:

-- Card 4: Exploits
local CardExploits = GeneralTab:CreateCard({
	Title = "Exploits",
	Side = "right",
	Icon = MemoryAssets.Icons.sharp_edit or "",
	SubTab = "Thread",
})

CardExploits:CreateSlider({
	Name = "Hitchance",
	Min = 0,
	Max = 100,
	Default = 100,
	Decimals = 0,
	Suffix = "%",
	Callback = function(v)
		CombatState.Hitchance = v
	end,
})

CardExploits:CreateToggle({
	Name = "Hide Shots",
	Default = false,
	Callback = function(v)
		print("[NVL-Win] Hide Shots:", v)
	end,
})

CardExploits:CreateToggle({
	Name = "Double Tap",
	Default = false,
	Callback = function(v)
		print("[NVL-Win] Double Tap:", v)
	end,
})

CardExploits:CreateToggle({
	Name = "Mode",
	Default = true,
	HasSettings = true,
	Callback = function(v)
		print("[NVL-Win] Exploit Mode:", v)
	end,
})

CardExploits:CreateToggle({
	Name = "Teleport Boost",
	Default = true,
	Callback = function(v)
		CombatState.TeleportBoost = v
	end,
})

-- Card 5: Settings
local CardSettings = GeneralTab:CreateCard({
	Title = "Settings",
	Side = "right",
	Icon = MemoryAssets.Icons.gear or "",
	SubTab = "Thread",
})

CardSettings:CreateSlider({
	Name = "First Bullet Delay",
	Min = 0,
	Max = 1000,
	Default = 0,
	Decimals = 0,
	Callback = function(v)
		CombatState.FirstBulletDelay = v
	end,
})

CardSettings:CreateSlider({
	Name = "After Kill",
	Min = 0,
	Max = 1000,
	Default = 500,
	Decimals = 0,
	Callback = function(v)
		CombatState.AfterKillDelay = v
	end,
})

CardSettings:CreateSlider({
	Name = "Visible",
	Min = 0,
	Max = 100,
	Default = 50.0,
	Decimals = 1,
	Callback = function(v)
		print("[NVL-Win] Visible Speed:", v)
	end,
})

CardSettings:CreateSlider({
	Name = "Autowall",
	Min = 0,
	Max = 100,
	Default = 50.0,
	Decimals = 1,
	Callback = function(v)
		CombatState.Autowall = (v > 0)
	end,
})

-- Card 6: Others
local CardOthers = GeneralTab:CreateCard({
	Title = "Others",
	Side = "right",
	Icon = MemoryAssets.Icons.dots_2 or "",
	SubTab = "Thread",
})

CardOthers:CreateToggle({
	Name = "Auto Step",
	Default = true,
	HasSettings = true,
	Callback = function(v)
		print("[NVL-Win] Auto Step:", v)
	end,
})

CardOthers:CreateDropdown({
	Name = "Conditions",
	Options = { "Select", "Airborne", "Ducking", "Moving", "Target In View", "Low Health (<30%)", "Weapon Equipped" },
	Default = "Select",
	Callback = function(opt)
		CombatState.TriggerConditions = opt
	end,
})

CardOthers:CreateToggle({
	Name = "Auto Scope",
	Default = true,
	Callback = function(v)
		print("[NVL-Win] Auto Scope:", v)
	end,
})

-- Cards for Enemy subtab
local CardEnemyTarget = GeneralTab:CreateCard({
	Title = "Enemy Target",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Enemy",
})
CardEnemyTarget:CreateToggle({
	Name = "Prioritize Low Health",
	Default = true,
	Callback = function(v)
		CombatState.PrioritizeLowHealth = v
	end,
})
CardEnemyTarget:CreateToggle({
	Name = "Ignore Friends",
	Default = true,
	Callback = function(v)
		CombatState.IgnoreFriends = v
	end,
})
CardEnemyTarget:CreateSlider({
	Name = "Target Distance Max",
	Min = 50,
	Max = 1000,
	Default = 500,
	Callback = function(v)
		CombatState.MaxDistance = v
	end,
})

local CardEnemyHitscan = GeneralTab:CreateCard({
	Title = "Enemy Hitscan",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Enemy",
})
CardEnemyHitscan:CreateToggle({ Name = "Multipoint", Default = true, HasSettings = true })
CardEnemyHitscan:CreateSlider({ Name = "Head Point Scale", Min = 0, Max = 100, Default = 75, Suffix = "%" })

-- Cards for Team subtab
local CardTeamSettings = GeneralTab:CreateCard({
	Title = "Team Coordination",
	Side = "left",
	Icon = MemoryAssets.Icons.users or "",
	SubTab = "Team",
})
CardTeamSettings:CreateToggle({ Name = "Share Target Over Network", Default = false })
CardTeamSettings:CreateToggle({ Name = "Draw Teammate Tracers", Default = true })

-- ========================================================================
-- Populate Aimbot Tab (SubTabs: Main, Target, Accuracy)
-- ========================================================================
local CardAimbotMainLeft = AimbotTab:CreateCard({
	Title = "Sticky Aim & Lock",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Main",
})
CardAimbotMainLeft:CreateToggle({
	Name = "Target Lock",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.T,
	Mode = "Hold",
	ShowInBinds = true,
	Callback = function(v)
		CombatState.TargetLock = v
		if v then
			local target, part = GetClosestTarget()
			if target then
				CombatState.LockedPlayer = target
				CombatState.LockedTargetPart = part
			end
		else
			CombatState.LockedPlayer = nil
			CombatState.LockedTargetPart = nil
		end
	end,
})
CardAimbotMainLeft:CreateSlider({
	Name = "Lock Smoothness",
	Min = 5,
	Max = 100,
	Default = 25,
	Suffix = "%",
	Callback = function(v)
		CombatState.TargetLockSmoothness = v / 100
	end,
})
CardAimbotMainLeft:CreateToggle({
	Name = "Dynamic Prediction",
	Default = true,
	Callback = function(v)
		CombatState.Prediction = v and 0.135 or 0
	end,
})

local CardAimbotMainRight = AimbotTab:CreateCard({
	Title = "Camera & Targeting",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Main",
})
CardAimbotMainRight:CreateDropdown({
	Name = "Target Priority",
	Options = { "Target", "Closest to Crosshair", "Lowest Health", "Lowest Distance", "Highest Threat", "Velocity Vector", "Unshielded First" },
	Default = "Target",
	Callback = function(opt)
		CombatState.TargetPriority = opt
	end,
})
CardAimbotMainRight:CreateSlider({
	Name = "FOV Radius",
	Min = 30,
	Max = 500,
	Default = 150,
	Decimals = 0,
	Callback = function(v)
		CombatState.FOVRadius = v
		UpdateFOVCircle()
	end,
})

-- SubTab: Target
local CardAimbotTargetLeft = AimbotTab:CreateCard({
	Title = "Target Filters",
	Side = "left",
	Icon = MemoryAssets.Icons.users or "",
	SubTab = "Target",
})
CardAimbotTargetLeft:CreateToggle({
	Name = "Target Players",
	Default = true,
	Callback = function(v)
		CombatState.TargetPlayers = v
		if not v and CombatState.LockedPlayer then
			CombatState.LockedPlayer = nil
			CombatState.LockedTargetPart = nil
		end
	end,
})
CardAimbotTargetLeft:CreateToggle({
	Name = "Target NPCs / Bots",
	Default = false,
	Callback = function(v)
		CombatState.TargetNPCs = v
		if not v and CombatState.LockedPlayer and not Players:GetPlayerFromCharacter(CombatState.LockedPlayer) then
			CombatState.LockedPlayer = nil
			CombatState.LockedTargetPart = nil
		end
	end,
})
CardAimbotTargetLeft:CreateToggle({
	Name = "Visible Raycast Check",
	Default = true,
	Callback = function(v)
		CombatState.VisibleCheck = v
	end,
})

local CardAimbotTargetRight = AimbotTab:CreateCard({
	Title = "Hitboxes & Aim Points",
	Side = "right",
	Icon = MemoryAssets.Icons.dots_2 or "",
	SubTab = "Target",
})
CardAimbotTargetRight:CreateDropdown({
	Name = "Preferred Hitbox",
	Options = { "Head", "HumanoidRootPart", "UpperTorso", "LowerTorso", "Random", "Nearest Bone", "Smart Multi-Point" },
	Default = "Head",
	Callback = function(opt)
		CombatState.TargetPart = opt
	end,
})
CardAimbotTargetRight:CreateSlider({
	Name = "Max Target Distance",
	Min = 50,
	Max = 1500,
	Default = 500,
	Decimals = 0,
	Callback = function(v)
		CombatState.MaxDistance = v
	end,
})

-- SubTab: Accuracy
local CardAimbotAccLeft = AimbotTab:CreateCard({
	Title = "Recoil & Spread Control",
	Side = "left",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Accuracy",
})
CardAimbotAccLeft:CreateToggle({
	Name = "No Spread Reducer",
	Default = false,
	Callback = function(v)
		CombatState.NoSpread = v
	end,
})
CardAimbotAccLeft:CreateToggle({
	Name = "No Recoil Reducer",
	Default = false,
	Callback = function(v)
		CombatState.NoRecoil = v
	end,
})

local CardAimbotAccRight = AimbotTab:CreateCard({
	Title = "Anti-Desync Resolver & Prediction",
	Side = "right",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Accuracy",
})
CardAimbotAccRight:CreateSlider({
	Name = "Hit Probability",
	Min = 10,
	Max = 100,
	Default = 100,
	Suffix = "%",
	Callback = function(v)
		CombatState.Hitchance = v
	end,
})
table.insert(NVL_ResolverToggles, CardAimbotAccRight:CreateToggle({
	Name = "Anti-Desync Resolver",
	Default = true,
	Callback = function(v)
		SetResolverSynced(v)
	end,
}))
CardAimbotAccRight:CreateToggle({
	Name = "Backtrack Target",
	Default = false,
	ColorBadge = true,
	ColorValue = CombatState.BacktrackColor,
	Callback = function(v)
		CombatState.BacktrackEnabled = v
	end,
	ColorCallback = function(c)
		CombatState.BacktrackColor = c
	end,
})
CardAimbotAccRight:CreateDropdown({
	Name = "Backtrack Mode",
	Options = { "Resolver Ghost", "Prediction Ghost", "History Trail", "Wireframe Box", "Centroid Cluster", "Velocity Vector", "Hybrid Dual" },
	Default = "Resolver Ghost",
	Callback = function(opt)
		CombatState.BacktrackMode = opt
	end,
})
CardAimbotAccRight:CreateSlider({
	Name = "Backtrack Transparency",
	Min = 0,
	Max = 0.95,
	Default = 0.55,
	Decimals = 2,
	Callback = function(v)
		CombatState.BacktrackTransparency = v
	end,
})

-- ========================================================================
-- Backtrack Target Visual Ghost Engine (7 Modes, 0 Collision, 0 FPS Impact)
-- ========================================================================
do
	local btFolder = CoreGui:FindFirstChild("NVL_Backtrack_Folder")
	if btFolder then btFolder:Destroy() end
	btFolder = Instance.new("Folder")
	btFolder.Name = "NVL_Backtrack_Folder"
	btFolder.Parent = CoreGui

	local btParts = {}
	local btDualPart = nil
	local btWireBox = nil
	local btTrailParts = {}
	local btVectorPart = nil

	local function MakeGhostBox(name, size)
		local p = Instance.new("Part")
		p.Name = name
		p.Size = size or Vector3.new(2.2, 5.2, 1.4)
		p.Anchored = true
		p.CanCollide = false
		p.CanTouch = false
		p.CanQuery = false
		p.CastShadow = false
		p.Material = Enum.Material.Neon
		p.Color = CombatState.BacktrackColor
		p.Transparency = 1
		p.Parent = btFolder
		local hl = Instance.new("Highlight", p)
		hl.FillColor = CombatState.BacktrackColor
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.5
		hl.OutlineTransparency = 0.2
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		return p
	end

	local function HideAllBacktrack()
		for _, p in pairs(btParts) do p.Transparency = 1; local h = p:FindFirstChildOfClass("Highlight"); if h then h.Enabled = false end end
		if btDualPart then btDualPart.Transparency = 1; local h = btDualPart:FindFirstChildOfClass("Highlight"); if h then h.Enabled = false end end
		if btWireBox then btWireBox.Visible = false end
		if btVectorPart then btVectorPart.Transparency = 1 end
		for _, tp in ipairs(btTrailParts) do tp.Transparency = 1; local h = tp:FindFirstChildOfClass("Highlight"); if h then h.Enabled = false end end
	end

	NVL_Connect(RunService.RenderStepped, function()
		if not CombatState.BacktrackEnabled then
			HideAllBacktrack()
			return
		end

		local tgt = CombatState.LockedPlayer or CurrentTarget
		if not tgt then
			HideAllBacktrack()
			return
		end

		local isPlr = typeof(tgt) == "Instance" and tgt:IsA("Player")
		local char = isPlr and tgt.Character or tgt
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not char or not hum or hum.Health <= 0 or not hrp then
			HideAllBacktrack()
			return
		end

		local rawPos = hrp.Position
		local resolvedPos = ResolveTargetPosition(tgt, rawPos)
		local vel = hrp.AssemblyLinearVelocity or Vector3.zero
		local predOffset = (CombatState.Prediction and CombatState.Prediction > 0) and (vel * CombatState.Prediction) or Vector3.zero
		local predictedPos = resolvedPos + predOffset

		local mode = CombatState.BacktrackMode or "Resolver Ghost"
		local col = CombatState.BacktrackColor
		local trans = CombatState.BacktrackTransparency or 0.55

		if not btParts.main then btParts.main = MakeGhostBox("BT_Main", Vector3.new(2.2, 5.2, 1.4)) end
		local mainBox = btParts.main
		local mainHL = mainBox:FindFirstChildOfClass("Highlight")

		HideAllBacktrack()

		local rot = hrp.CFrame - hrp.CFrame.Position

		if mode == "Wireframe Box" then
			mainBox.CFrame = CFrame.new(resolvedPos) * rot
			mainBox.Transparency = 1
			if not btWireBox then
				btWireBox = Instance.new("SelectionBox", btFolder)
				btWireBox.LineThickness = 0.04
			end
			btWireBox.Adornee = mainBox
			btWireBox.Color3 = col
			btWireBox.Visible = true
		elseif mode == "History Trail" then
			local hist = ResolverHistory[tgt]
			local samples = hist and hist.samples
			if samples and #samples >= 2 then
				local step = math.max(1, math.floor(#samples / 5))
				local idx = 0
				for i = #samples, 1, -step do
					idx = idx + 1
					if idx > 5 then break end
					if not btTrailParts[idx] then btTrailParts[idx] = MakeGhostBox("BT_Trail_" .. idx, Vector3.new(2.0, 5.0, 1.2)) end
					local tp = btTrailParts[idx]
					tp.CFrame = CFrame.new(samples[i].pos) * rot
					tp.Color = col
					tp.Transparency = math.clamp(trans + (idx * 0.08), 0.1, 0.92)
					local thl = tp:FindFirstChildOfClass("Highlight")
					if thl then thl.Enabled = true; thl.FillColor = col; thl.FillTransparency = tp.Transparency end
				end
			end
		elseif mode == "Velocity Vector" then
			mainBox.CFrame = CFrame.new(resolvedPos) * rot
			mainBox.Color = col; mainBox.Transparency = trans
			if mainHL then mainHL.Enabled = true; mainHL.FillColor = col; mainHL.FillTransparency = trans end
			if vel.Magnitude > 1 then
				if not btVectorPart then
					btVectorPart = Instance.new("Part", btFolder)
					btVectorPart.Name = "BT_Vector"
					btVectorPart.Anchored = true; btVectorPart.CanCollide = false; btVectorPart.CanTouch = false; btVectorPart.CanQuery = false
					btVectorPart.Material = Enum.Material.Neon
				end
				local len = math.clamp(vel.Magnitude * (CombatState.Prediction > 0 and CombatState.Prediction or 0.15), 1, 20)
				btVectorPart.Size = Vector3.new(0.25, 0.25, len)
				btVectorPart.CFrame = CFrame.new(resolvedPos, resolvedPos + vel.Unit) * CFrame.new(0, 0, -len / 2)
				btVectorPart.Color = col
				btVectorPart.Transparency = 0.15
			end
		elseif mode == "Hybrid Dual" then
			mainBox.CFrame = CFrame.new(resolvedPos) * rot
			mainBox.Color = col; mainBox.Transparency = trans
			if mainHL then mainHL.Enabled = true; mainHL.FillColor = col; mainHL.FillTransparency = trans end
			if not btDualPart then btDualPart = MakeGhostBox("BT_Dual", Vector3.new(2.2, 5.2, 1.4)) end
			btDualPart.CFrame = CFrame.new(predictedPos) * rot
			btDualPart.Color = Color3.fromRGB(115, 235, 130)
			btDualPart.Transparency = trans
			local dhl = btDualPart:FindFirstChildOfClass("Highlight")
			if dhl then dhl.Enabled = true; dhl.FillColor = Color3.fromRGB(115, 235, 130); dhl.FillTransparency = trans end
		else
			-- "Resolver Ghost", "Prediction Ghost", "Centroid Cluster"
			local targetPos = (mode == "Prediction Ghost") and predictedPos or resolvedPos
			mainBox.CFrame = CFrame.new(targetPos) * rot
			mainBox.Color = col
			mainBox.Transparency = trans
			if mainHL then mainHL.Enabled = true; mainHL.FillColor = col; mainHL.FillTransparency = trans end
		end
	end)
end
CardAimbotAccRight:CreateDropdown({
	Name = "Resolver Algorithm",
	Options = { "Spatial Density Cluster (UE)", "Centroid Density", "Kalman Prediction", "Velocity Extrapolation", "Inverse Acceleration", "Delta Angle Centroid", "History Rewind Tick" },
	Default = "Spatial Density Cluster (UE)",
	Callback = function(opt)
		CombatState.ResolverMethod = opt
	end,
})
CardAimbotAccRight:CreateSlider({
	Name = "Resolver Forgiveness",
	Min = 1,
	Max = 30,
	Default = 14.4,
	Decimals = 1,
	Suffix = " studs",
	Callback = function(v)
		CombatState.ResolverForgiveness = v
	end,
})
CardAimbotAccRight:CreateSlider({
	Name = "Resolver Refresh Period",
	Min = 1,
	Max = 10,
	Default = 3,
	Decimals = 1,
	Suffix = "s",
	Callback = function(v)
		CombatState.ResolverRefresh = v
	end,
})
CardAimbotAccRight:CreateSlider({
	Name = "Out of Void Bonus",
	Min = 0,
	Max = 12,
	Default = 5,
	Decimals = 0,
	Callback = function(v)
		CombatState.ResolverVoidBonus = v
	end,
})
CardAimbotAccRight:CreateSlider({
	Name = "Distance Penalty",
	Min = 0,
	Max = 5,
	Default = 2,
	Decimals = 1,
	Suffix = "x",
	Callback = function(v)
		CombatState.ResolverDistPenalty = v
	end,
})

-- ========================================================================
-- Populate Others Tab (SubTabs: Triggerbot, Overrides)
-- ========================================================================
local CardTrigMain = OthersTab:CreateCard({
	Title = "Triggerbot Core",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Triggerbot",
})
CardTrigMain:CreateToggle({
	Name = "Enable Triggerbot",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.G,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		CombatState.Triggerbot = v
	end,
})
CardTrigMain:CreateSlider({
	Name = "Reaction Delay",
	Min = 0,
	Max = 200,
	Default = 35,
	Suffix = "ms",
	Callback = function(v)
		CombatState.TriggerbotDelay = v
	end,
})
CardTrigMain:CreateToggle({
	Name = "Headshot Only",
	Default = false,
	Callback = function(v)
		CombatState.TriggerbotHeadOnly = v
	end,
})

local CardTrigFilters = OthersTab:CreateCard({
	Title = "Triggerbot Conditions",
	Side = "right",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Triggerbot",
})
CardTrigFilters:CreateToggle({
	Name = "Ignore Teammates",
	Default = true,
	Callback = function(v)
		CombatState.IgnoreFriends = v
	end,
})
CardTrigFilters:CreateSlider({
	Name = "Max Trigger Range",
	Min = 20,
	Max = 1000,
	Default = 350,
	Suffix = " studs",
	Callback = function(v)
		CombatState.TriggerbotRange = v
	end,
})

-- SubTab: Overrides
local CardOverrides = OthersTab:CreateCard({
	Title = "Weapon Handling",
	Side = "left",
	Icon = MemoryAssets.Icons.sharp_edit or "",
	SubTab = "Overrides",
})
CardOverrides:CreateToggle({
	Name = "Fast Tool Cooldown",
	Default = false,
	Callback = function(v)
		CombatState.FastCooldown = v
	end,
})
CardOverrides:CreateToggle({
	Name = "Auto Reload",
	Default = false,
	Callback = function(v)
		CombatState.AutoReload = v
	end,
})

-- ========================================================================
-- Populate Players Tab (Visuals & ESP)
-- ========================================================================

-- Visuals & ESP Engine (Pure GPU Native Instances - 0 FPS Impact)
local VisualsState = {
	Enabled = true,
	-- Boxes
	Boxes = true,
	BoxColor = Color3.fromRGB(186, 145, 252),
	FilledBox = false,
	FilledBoxColor = Color3.fromRGB(186, 145, 252),
	FilledBoxTransparency = 0.85,
	BoxOutline = true,
	CornerBox = false,

	-- Player Info
	NameTags = true,
	NameColor = Color3.fromRGB(240, 240, 245),
	HealthBar = true,
	HealthText = true,
	ArmorBar = false,
	Distance = true,
	EquippedWeapon = false,

	-- Indicators
	OffScreenArrows = false,
	Tracers = false,
	TracersColor = Color3.fromRGB(186, 145, 252),
	Skeleton = false,
	SkeletonColor = Color3.fromRGB(220, 220, 230),

	-- Self Effects
	SelfTrail = false,
	SelfTrailColor = Color3.fromRGB(186, 145, 252),
	SelfTrailLifetime = 0.55,
	SelfTrailWidth = 2.4,
	SelfTrailStyle = "Torso Ribbon",
	SelfTrailRainbow = false,
	SelfStepRings = false,
	SelfStepColor = Color3.fromRGB(186, 145, 252),
	SelfStepSize = 4.2,
	SelfStepRainbow = false,
	SelfAura = false,
	SelfAuraEffect = "None",
	SelfAuraColor = Color3.fromRGB(186, 145, 252),
	SelfAuraSize = 3,
	SelfAuraRate = 35,
	SelfAuraRainbow = false,
	SelfHighlight = false,
	SelfHighlightFillColor = Color3.fromRGB(186, 145, 252),
	SelfHighlightOutlineColor = Color3.fromRGB(255, 255, 255),
	SelfHighlightTransparency = 0.55,
	SelfHighlightPulse = false,
	SelfLight = false,
	SelfLightColor = Color3.fromRGB(186, 145, 252),
	SelfLightBrightness = 2,
	SelfLightRange = 14,
	SelfJumpBurst = false,
	SelfJumpBurstColor = Color3.fromRGB(186, 145, 252),
	SelfMaterialEnabled = false,
	SelfMaterialType = "ForceField",

	-- Chams & Highlights
	Chams = true,
	ChamsColor = Color3.fromRGB(186, 145, 252),
	ChamsOutline = true,
	ChamsOutlineColor = Color3.fromRGB(255, 255, 255),
	ThroughWalls = true,
	RainbowMode = false,

	-- Visual Settings
	RenderDistance = 1500,
	FontSize = 11,
	AccentColor = Color3.fromRGB(186, 145, 252),
}

local CoreGui = (gethui and gethui()) or (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
local Players = cloneref and cloneref(game:GetService("Players")) or game:GetService("Players")
local lp = Players.LocalPlayer

-- Clean previous container if re-executed
local oldVisualsContainer = CoreGui:FindFirstChild("NVL_Visuals_Container")
if oldVisualsContainer then
	oldVisualsContainer:Destroy()
end
local oldLinesGui = CoreGui:FindFirstChild("NVL_ESP_Lines")
if oldLinesGui then
	oldLinesGui:Destroy()
end

local VisualsFolder = Instance.new("Folder")
VisualsFolder.Name = "NVL_Visuals_Container"
VisualsFolder.Parent = CoreGui

local LinesGui = Instance.new("ScreenGui")
LinesGui.Name = "NVL_ESP_Lines"
LinesGui.ResetOnSpawn = false
LinesGui.IgnoreGuiInset = true
LinesGui.DisplayOrder = 10
LinesGui.Parent = CoreGui

local function GetHealthColor(pct)
	if pct > 0.5 then
		return Color3.fromRGB(255, 200, 50):Lerp(Color3.fromRGB(60, 255, 120), (pct - 0.5) * 2)
	else
		return Color3.fromRGB(255, 65, 65):Lerp(Color3.fromRGB(255, 200, 50), pct * 2)
	end
end

local function GetPlayerRelationColor(player, defaultColor)
	if Spectators and Spectators.GetRelation then
		local rel = Spectators.GetRelation(player.Name)
		if rel == "Enemy" then
			return Color3.fromRGB(255, 75, 75)
		elseif rel == "Friendly" then
			return Color3.fromRGB(80, 240, 120)
		end
	end
	return defaultColor
end

local PlayerESPCache = {}

-- Clean previous Drawing ESP objects if re-executed
if getgenv().__NVL_DrawingCleanup then
	pcall(getgenv().__NVL_DrawingCleanup)
end

local function NewDraw(drawType, props)
	local d = Drawing.new(drawType)
	if props then
		for k, v in pairs(props) do
			d[k] = v
		end
	end
	return d
end

local function HideDrawingSet(d)
	if not d then return end
	d.BoxOutline.Visible = false
	d.Box.Visible = false
	d.FilledBox.Visible = false
	for _, c in pairs(d.Corners) do c.Visible = false end
	d.HpBg.Visible = false
	d.HpFill.Visible = false
	d.HpText.Visible = false
	d.NameText.Visible = false
	d.DistText.Visible = false
	d.WeaponText.Visible = false
	d.Tracer.Visible = false
	d.Arrow.Visible = false
	for _, b in ipairs(d.Bones) do b.Visible = false end
end

local function CleanupPlayerESP(player)
	local cache = PlayerESPCache[player]
	if cache then
		if cache.Connections then
			for _, conn in ipairs(cache.Connections) do
				pcall(function() conn:Disconnect() end)
			end
		end
		if cache.Highlight and cache.Highlight.Parent then
			cache.Highlight:Destroy()
		end
		if cache.Drawings then
			local d = cache.Drawings
			pcall(function() d.BoxOutline:Remove() end)
			pcall(function() d.Box:Remove() end)
			pcall(function() d.FilledBox:Remove() end)
			for _, c in pairs(d.Corners) do pcall(function() c:Remove() end) end
			pcall(function() d.HpBg:Remove() end)
			pcall(function() d.HpFill:Remove() end)
			pcall(function() d.HpText:Remove() end)
			pcall(function() d.NameText:Remove() end)
			pcall(function() d.DistText:Remove() end)
			pcall(function() d.WeaponText:Remove() end)
			pcall(function() d.Tracer:Remove() end)
			pcall(function() d.Arrow:Remove() end)
			for _, b in ipairs(d.Bones) do pcall(function() b:Remove() end) end
		end
		PlayerESPCache[player] = nil
	end
end

getgenv().__NVL_DrawingCleanup = function()
	for p in pairs(PlayerESPCache) do
		CleanupPlayerESP(p)
	end
end

local function CreateOrUpdatePlayerESP(player)
	if player == lp then return end
	local char = player.Character
	if not char then return end

	local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	local existing = PlayerESPCache[player]
	if existing and existing.Character == char and existing.Drawings then
		return
	end

	CleanupPlayerESP(player)

	local chamsFill = GetPlayerRelationColor(player, VisualsState.ChamsColor)
	local hl = Instance.new("Highlight")
	hl.Name = player.Name .. "_HL"
	hl.Adornee = char
	hl.FillColor = chamsFill
	hl.FillTransparency = 0.5
	hl.OutlineColor = VisualsState.ChamsOutlineColor
	hl.OutlineTransparency = VisualsState.ChamsOutline and 0 or 1
	hl.DepthMode = VisualsState.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
	hl.Enabled = VisualsState.Enabled and VisualsState.Chams and (hum.Health > 0)
	hl.Parent = VisualsFolder

	local drawings = {
		FilledBox = NewDraw("Square", { Filled = true, Thickness = 1, Visible = false, ZIndex = 1 }),
		BoxOutline = NewDraw("Square", { Filled = false, Thickness = 3, Color = Color3.fromRGB(0, 0, 0), Visible = false, ZIndex = 2 }),
		Box = NewDraw("Square", { Filled = false, Thickness = 1.5, Visible = false, ZIndex = 3 }),
		Corners = {
			TL_H = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			TL_V = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			TR_H = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			TR_V = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			BL_H = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			BL_V = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			BR_H = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
			BR_V = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 4 }),
		},
		HpBg = NewDraw("Square", { Filled = true, Color = Color3.fromRGB(12, 12, 16), Visible = false, ZIndex = 4 }),
		HpFill = NewDraw("Square", { Filled = true, Visible = false, ZIndex = 5 }),
		HpText = NewDraw("Text", { Size = 12, Center = false, Outline = true, Color = Color3.fromRGB(255, 255, 255), Visible = false, ZIndex = 6 }),
		NameText = NewDraw("Text", { Size = 13, Center = true, Outline = true, Text = player.DisplayName, Visible = false, ZIndex = 6 }),
		DistText = NewDraw("Text", { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(190, 195, 210), Visible = false, ZIndex = 6 }),
		WeaponText = NewDraw("Text", { Size = 12, Center = true, Outline = true, Color = Color3.fromRGB(220, 220, 235), Visible = false, ZIndex = 6 }),
		Tracer = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 3 }),
		Arrow = NewDraw("Triangle", { Filled = true, Visible = false, ZIndex = 7 }),
		Bones = {},
	}
	for i = 1, 14 do
		drawings.Bones[i] = NewDraw("Line", { Thickness = 1.5, Visible = false, ZIndex = 3 })
	end

	local connections = {}
	table.insert(connections, hum.Died:Connect(function()
		hl.Enabled = false
		HideDrawingSet(drawings)
	end))

	PlayerESPCache[player] = {
		Player = player,
		Character = char,
		Hrp = hrp,
		Hum = hum,
		Highlight = hl,
		Drawings = drawings,
		Connections = connections,
	}
end

local function SetupPlayer(player)
	if player == lp then return end
	player.CharacterAdded:Connect(function()
		task.delay(0.2, function()
			if player.Parent then CreateOrUpdatePlayerESP(player) end
		end)
	end)
	player.CharacterRemoving:Connect(function()
		CleanupPlayerESP(player)
	end)
	if player.Character then
		CreateOrUpdatePlayerESP(player)
	end
end

local function RefreshAllESP()
	for player, data in pairs(PlayerESPCache) do
		if data and data.Highlight and data.Highlight.Parent then
			local hum = data.Hum
			local isAlive = hum and hum.Health > 0
			data.Highlight.Enabled = VisualsState.Enabled and VisualsState.Chams and isAlive
			data.Highlight.FillColor = GetPlayerRelationColor(player, VisualsState.ChamsColor)
			data.Highlight.OutlineColor = VisualsState.ChamsOutlineColor
			data.Highlight.OutlineTransparency = VisualsState.ChamsOutline and 0 or 1
			data.Highlight.DepthMode = VisualsState.ThroughWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		end
	end
end

for _, p in ipairs(Players:GetPlayers()) do
	SetupPlayer(p)
end
NVL_Connect(Players.PlayerAdded, SetupPlayer)
NVL_Connect(Players.PlayerRemoving, CleanupPlayerESP)

if Spectators and Spectators.SetOnRelationChanged then
	Spectators.SetOnRelationChanged(function()
		RefreshAllESP()
	end)
end

-- ========================================================================
-- Drawing API RenderStepped ESP Loop (Razor-Sharp at Any Distance, 0 Blur)
-- ========================================================================
NVL_Connect(RunService.RenderStepped, function()
	if not VisualsState.Enabled then
		for _, data in pairs(PlayerESPCache) do
			if data.Drawings then HideDrawingSet(data.Drawings) end
		end
		return
	end

	local vpSize = Camera.ViewportSize
	local screenCenter = Vector2.new(vpSize.X / 2, vpSize.Y / 2)
	local screenBottom = Vector2.new(vpSize.X / 2, vpSize.Y)
	local camPos = Camera.CFrame.Position
	local rainbowColor = VisualsState.RainbowMode and Color3.fromHSV((tick() * 0.25) % 1, 0.85, 1) or nil

	for player, data in pairs(PlayerESPCache) do
		local d = data.Drawings
		local char = data.Character
		local hrp = data.Hrp
		local hum = data.Hum

		if not d or not char or not char.Parent or not hrp or not hrp.Parent or not hum or hum.Health <= 0 then
			if d then HideDrawingSet(d) end
			continue
		end

		local dist = (camPos - hrp.Position).Magnitude
		if dist > VisualsState.RenderDistance then
			HideDrawingSet(d)
			continue
		end

		local boxCol = rainbowColor or GetPlayerRelationColor(player, VisualsState.BoxColor)
		local nameCol = rainbowColor or GetPlayerRelationColor(player, VisualsState.NameColor)
		if rainbowColor and data.Highlight then
			data.Highlight.FillColor = rainbowColor
		end

		local head = char:FindFirstChild("Head")
		local topWorld = (head and head.Position or hrp.Position) + Vector3.new(0, 1.0, 0)
		local botWorld = hrp.Position - Vector3.new(0, 3.0, 0)

		local top2D = Camera:WorldToViewportPoint(topWorld)
		local bot2D = Camera:WorldToViewportPoint(botWorld)
		local hrp2D, hrpOn = Camera:WorldToViewportPoint(hrp.Position)

		if hrpOn and top2D.Z > 0 and bot2D.Z > 0 then
			d.Arrow.Visible = false

			local boxH = math.max(math.floor(math.abs(bot2D.Y - top2D.Y)), 12)
			local boxW = math.max(math.floor(boxH * 0.58), 8)
			local boxX = math.floor(hrp2D.X - boxW / 2)
			local boxY = math.floor(top2D.Y)

			-- Box / CornerBox / FilledBox
			local showBox = VisualsState.Boxes
			local useCorner = VisualsState.CornerBox
			d.Box.Visible = showBox and not useCorner
			d.BoxOutline.Visible = showBox and VisualsState.BoxOutline and not useCorner
			d.FilledBox.Visible = showBox and VisualsState.FilledBox

			if d.Box.Visible then
				d.Box.Position = Vector2.new(boxX, boxY)
				d.Box.Size = Vector2.new(boxW, boxH)
				d.Box.Color = boxCol
			end
			if d.BoxOutline.Visible then
				d.BoxOutline.Position = Vector2.new(boxX, boxY)
				d.BoxOutline.Size = Vector2.new(boxW, boxH)
			end
			if d.FilledBox.Visible then
				d.FilledBox.Position = Vector2.new(boxX, boxY)
				d.FilledBox.Size = Vector2.new(boxW, boxH)
				d.FilledBox.Color = VisualsState.FilledBoxColor
				d.FilledBox.Transparency = 1 - (VisualsState.FilledBoxTransparency or 0.85)
			end

			if showBox and useCorner then
				local cLen = math.max(math.floor(math.min(boxW, boxH) * 0.25), 4)
				local c = d.Corners
				for _, line in pairs(c) do line.Color = boxCol; line.Visible = true end
				c.TL_H.From = Vector2.new(boxX, boxY); c.TL_H.To = Vector2.new(boxX + cLen, boxY)
				c.TL_V.From = Vector2.new(boxX, boxY); c.TL_V.To = Vector2.new(boxX, boxY + cLen)
				c.TR_H.From = Vector2.new(boxX + boxW - cLen, boxY); c.TR_H.To = Vector2.new(boxX + boxW, boxY)
				c.TR_V.From = Vector2.new(boxX + boxW, boxY); c.TR_V.To = Vector2.new(boxX + boxW, boxY + cLen)
				c.BL_H.From = Vector2.new(boxX, boxY + boxH); c.BL_H.To = Vector2.new(boxX + cLen, boxY + boxH)
				c.BL_V.From = Vector2.new(boxX, boxY + boxH - cLen); c.BL_V.To = Vector2.new(boxX, boxY + boxH)
				c.BR_H.From = Vector2.new(boxX + boxW - cLen, boxY + boxH); c.BR_H.To = Vector2.new(boxX + boxW, boxY + boxH)
				c.BR_V.From = Vector2.new(boxX + boxW, boxY + boxH - cLen); c.BR_V.To = Vector2.new(boxX + boxW, boxY + boxH)
			else
				for _, line in pairs(d.Corners) do line.Visible = false end
			end

			-- Health Bar & Health Text (Never blurs or disappears)
			local curHp = math.max(hum.Health, 0)
			local maxHp = math.max(hum.MaxHealth, 1)
			local pct = math.clamp(curHp / maxHp, 0, 1)

			if VisualsState.HealthBar then
				local barW = 3
				local barX = boxX - 6
				local fillH = math.max(math.floor(boxH * pct), 1)
				d.HpBg.Visible = true
				d.HpBg.Position = Vector2.new(barX - 1, boxY - 1)
				d.HpBg.Size = Vector2.new(barW + 2, boxH + 2)

				d.HpFill.Visible = true
				d.HpFill.Position = Vector2.new(barX, boxY + (boxH - fillH))
				d.HpFill.Size = Vector2.new(barW, fillH)
				d.HpFill.Color = GetHealthColor(pct)
			else
				d.HpBg.Visible = false
				d.HpFill.Visible = false
			end

			if VisualsState.HealthText then
				d.HpText.Visible = true
				d.HpText.Text = tostring(math.floor(curHp))
				d.HpText.Position = Vector2.new(boxX - 28, boxY + math.floor(boxH * (1 - pct)) - 6)
			else
				d.HpText.Visible = false
			end

			-- Name Tag
			if VisualsState.NameTags then
				d.NameText.Visible = true
				d.NameText.Text = player.DisplayName
				d.NameText.Size = math.max(VisualsState.FontSize or 13, 12)
				d.NameText.Color = nameCol
				d.NameText.Position = Vector2.new(boxX + boxW / 2, boxY - 16)
			else
				d.NameText.Visible = false
			end

			-- Distance
			local nextY = boxY + boxH + 3
			if VisualsState.Distance then
				d.DistText.Visible = true
				d.DistText.Text = string.format("[%dm]", math.floor(dist))
				d.DistText.Position = Vector2.new(boxX + boxW / 2, nextY)
				nextY = nextY + 13
			else
				d.DistText.Visible = false
			end

			-- Weapon
			if VisualsState.EquippedWeapon then
				local tool = char:FindFirstChildOfClass("Tool")
				if tool then
					d.WeaponText.Visible = true
					d.WeaponText.Text = "[" .. tool.Name .. "]"
					d.WeaponText.Position = Vector2.new(boxX + boxW / 2, nextY)
				else
					d.WeaponText.Visible = false
				end
			else
				d.WeaponText.Visible = false
			end

			-- Tracers
			if VisualsState.Tracers then
				d.Tracer.Visible = true
				d.Tracer.From = screenBottom
				d.Tracer.To = Vector2.new(hrp2D.X, hrp2D.Y)
				d.Tracer.Color = rainbowColor or GetPlayerRelationColor(player, VisualsState.TracersColor)
			else
				d.Tracer.Visible = false
			end
		else
			-- Off-screen
			d.Box.Visible = false; d.BoxOutline.Visible = false; d.FilledBox.Visible = false
			for _, c in pairs(d.Corners) do c.Visible = false end
			d.HpBg.Visible = false; d.HpFill.Visible = false; d.HpText.Visible = false
			d.NameText.Visible = false; d.DistText.Visible = false; d.WeaponText.Visible = false
			d.Tracer.Visible = false

			if VisualsState.OffScreenArrows then
				local relPos = Camera.CFrame:PointToObjectSpace(hrp.Position)
				local angle = math.atan2(relPos.Y, relPos.X)
				local dir = Vector2.new(math.cos(angle), -math.sin(angle)).Unit
				local radius = math.min(vpSize.X, vpSize.Y) * 0.42
				local tip = screenCenter + dir * radius
				local perp = Vector2.new(-dir.Y, dir.X)
				d.Arrow.Visible = true
				d.Arrow.Color = boxCol
				d.Arrow.PointA = tip
				d.Arrow.PointB = tip - dir * 14 + perp * 7
				d.Arrow.PointC = tip - dir * 14 - perp * 7
			else
				d.Arrow.Visible = false
			end
		end

		-- Skeleton ESP
		if VisualsState.Skeleton then
			local bIdx = 1
			local skelCol = rainbowColor or VisualsState.SkeletonColor
			local function DrawBone(pName1, pName2)
				local p1 = char:FindFirstChild(pName1)
				local p2 = char:FindFirstChild(pName2)
				if p1 and p2 and d.Bones[bIdx] then
					local s1, on1 = Camera:WorldToViewportPoint(p1.Position)
					local s2, on2 = Camera:WorldToViewportPoint(p2.Position)
					if on1 and on2 and s1.Z > 0 and s2.Z > 0 then
						d.Bones[bIdx].From = Vector2.new(s1.X, s1.Y)
						d.Bones[bIdx].To = Vector2.new(s2.X, s2.Y)
						d.Bones[bIdx].Color = skelCol
						d.Bones[bIdx].Visible = true
						bIdx = bIdx + 1
					end
				end
			end
			if char:FindFirstChild("UpperTorso") then
				DrawBone("Head", "UpperTorso"); DrawBone("UpperTorso", "LowerTorso")
				DrawBone("UpperTorso", "LeftUpperArm"); DrawBone("LeftUpperArm", "LeftLowerArm"); DrawBone("LeftLowerArm", "LeftHand")
				DrawBone("UpperTorso", "RightUpperArm"); DrawBone("RightUpperArm", "RightLowerArm"); DrawBone("RightLowerArm", "RightHand")
				DrawBone("LowerTorso", "LeftUpperLeg"); DrawBone("LeftUpperLeg", "LeftLowerLeg"); DrawBone("LeftLowerLeg", "LeftFoot")
				DrawBone("LowerTorso", "RightUpperLeg"); DrawBone("RightUpperLeg", "RightLowerLeg"); DrawBone("RightLowerLeg", "RightFoot")
			elseif char:FindFirstChild("Torso") then
				DrawBone("Head", "Torso"); DrawBone("Torso", "Left Arm"); DrawBone("Torso", "Right Arm")
				DrawBone("Torso", "Left Leg"); DrawBone("Torso", "Right Leg")
			end
			for i = bIdx, #d.Bones do d.Bones[i].Visible = false end
		else
			for _, b in ipairs(d.Bones) do b.Visible = false end
		end
	end
end)

-- ========================================================================
-- Self Effects Engine (Local Player Trails, Aura, Highlight, Light, Material & Bursts)
-- ========================================================================
local ActiveSelfTrails = {}
local ActiveSelfAttachments = {}
local function ClearSelfTrails()
	for _, tr in ipairs(ActiveSelfTrails) do
		pcall(function() tr:Destroy() end)
	end
	table.clear(ActiveSelfTrails)
	for _, att in ipairs(ActiveSelfAttachments) do
		pcall(function() att:Destroy() end)
	end
	table.clear(ActiveSelfAttachments)
end

local function CreateTrailOnPart(part, offsetA, offsetB, lifetime, color)
	if not part then return end
	local att0 = Instance.new("Attachment")
	att0.Name = "NVL_TrailAtt0"
	att0.Position = offsetA
	att0.Parent = part
	local att1 = Instance.new("Attachment")
	att1.Name = "NVL_TrailAtt1"
	att1.Position = offsetB
	att1.Parent = part
	table.insert(ActiveSelfAttachments, att0)
	table.insert(ActiveSelfAttachments, att1)

	local trail = Instance.new("Trail")
	trail.Name = "NVL_SelfTrail"
	trail.Attachment0 = att0
	trail.Attachment1 = att1
	trail.Lifetime = lifetime
	trail.MinLength = 0.08
	trail.FaceCamera = true
	trail.LightEmission = 0.75
	trail.Color = ColorSequence.new(color)
	trail.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(1, 1),
	})
	trail.Parent = part
	table.insert(ActiveSelfTrails, trail)
end

local function UpdateSelfTrail()
	ClearSelfTrails()
	if not VisualsState.SelfTrail then return end
	local char = lp.Character
	if not char then return end

	local lifetime = math.clamp(VisualsState.SelfTrailLifetime or 0.55, 0.15, 2.5)
	local halfW = math.clamp((VisualsState.SelfTrailWidth or 2.4) * 0.5, 0.2, 3.0)
	local style = VisualsState.SelfTrailStyle or "Torso Ribbon"
	local col = VisualsState.SelfTrailColor

	if style == "Dual Hands" then
		local rHand = char:FindFirstChild("RightHand") or char:FindFirstChild("Right Arm")
		local lHand = char:FindFirstChild("LeftHand") or char:FindFirstChild("Left Arm")
		CreateTrailOnPart(rHand, Vector3.new(0, halfW * 0.35, 0), Vector3.new(0, -halfW * 0.35, 0), lifetime, col)
		CreateTrailOnPart(lHand, Vector3.new(0, halfW * 0.35, 0), Vector3.new(0, -halfW * 0.35, 0), lifetime, col)
	elseif style == "Feet Spark" then
		local rFoot = char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Leg")
		local lFoot = char:FindFirstChild("LeftFoot") or char:FindFirstChild("Left Leg")
		CreateTrailOnPart(rFoot, Vector3.new(0, 0.18, 0), Vector3.new(0, -0.18, 0), lifetime, col)
		CreateTrailOnPart(lFoot, Vector3.new(0, 0.18, 0), Vector3.new(0, -0.18, 0), lifetime, col)
	else
		local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso")
		CreateTrailOnPart(hrp, Vector3.new(0, halfW, 0), Vector3.new(0, -halfW, 0), lifetime, col)
	end
end

-- ========================================================================
-- Self Aura Engine (Client-Side Particle Aura for Local Character)
-- ========================================================================
local SelfAuraAttachment = nil
local SelfAuraEmitter = nil

local function RemoveSelfAura()
	if SelfAuraEmitter and SelfAuraEmitter.Parent then
		pcall(function() SelfAuraEmitter:Destroy() end)
	end
	SelfAuraEmitter = nil

	if SelfAuraAttachment and SelfAuraAttachment.Parent then
		pcall(function() SelfAuraAttachment:Destroy() end)
	end
	SelfAuraAttachment = nil

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp then
		local stray = hrp:FindFirstChild("NVL_SelfAuraAttachment")
		while stray do
			stray:Destroy()
			stray = hrp:FindFirstChild("NVL_SelfAuraAttachment")
		end
	end
end

local function UpdateSelfAura()
	if not VisualsState.SelfAura or VisualsState.SelfAuraEffect == "None" then
		RemoveSelfAura()
		return
	end

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local att = hrp:FindFirstChild("NVL_SelfAuraAttachment")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "NVL_SelfAuraAttachment"
		att.Position = Vector3.new(0, -0.5, 0)
		att.Parent = hrp
	end
	SelfAuraAttachment = att

	local emitter = att:FindFirstChild("SelfAuraEmitter")
	if not emitter then
		emitter = Instance.new("ParticleEmitter")
		emitter.Name = "SelfAuraEmitter"
		emitter.Parent = att
	end
	SelfAuraEmitter = emitter

	local szMul = math.clamp(VisualsState.SelfAuraSize / 3, 0.4, 3)
	local auraCol = VisualsState.SelfAuraColor
	local effect = VisualsState.SelfAuraEffect

	if effect == "Electric Sparks" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 35
		emitter.Lifetime = NumberRange.new(0.3, 0.7)
		emitter.Speed = NumberRange.new(4, 8)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Cosmic Stardust" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 0.9
		emitter.LightInfluence = 0
		emitter.Rate = 25
		emitter.Lifetime = NumberRange.new(1.0, 1.8)
		emitter.Speed = NumberRange.new(0.5, 2.5)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.5 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Dark Flame" then
		emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
		emitter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, auraCol), ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 30))})
		emitter.LightEmission = 0.7
		emitter.LightInfluence = 0
		emitter.Rate = 40
		emitter.Lifetime = NumberRange.new(0.5, 1.0)
		emitter.Speed = NumberRange.new(2, 5)
		emitter.SpreadAngle = Vector2.new(45, 45)
		emitter.Acceleration = Vector3.new(0, 6, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6 * szMul), NumberSequenceKeypoint.new(1, 1.8 * szMul)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Cyber Matrix" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 45
		emitter.Lifetime = NumberRange.new(0.4, 0.9)
		emitter.Speed = NumberRange.new(5, 10)
		emitter.SpreadAngle = Vector2.new(90, 90)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Angelic Halo" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 20
		emitter.Lifetime = NumberRange.new(0.8, 1.4)
		emitter.Speed = NumberRange.new(0.2, 0.8)
		emitter.SpreadAngle = Vector2.new(20, 20)
		emitter.Acceleration = Vector3.new(0, 3, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2 * szMul), NumberSequenceKeypoint.new(0.5, 0.8 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Pulsing Ring" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 18
		emitter.Lifetime = NumberRange.new(0.6, 1.2)
		emitter.Speed = NumberRange.new(3, 7)
		emitter.SpreadAngle = Vector2.new(180, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3 * szMul), NumberSequenceKeypoint.new(1, 2.0 * szMul)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Vortex Singularity" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 50
		emitter.Lifetime = NumberRange.new(0.4, 0.8)
		emitter.Speed = NumberRange.new(-5, -2)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2 * szMul), NumberSequenceKeypoint.new(1, 0.1)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.8)})
	elseif effect == "Nebula Swirl" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, auraCol), ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 70, 220))})
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 35
		emitter.Lifetime = NumberRange.new(0.9, 1.5)
		emitter.Speed = NumberRange.new(1.5, 4)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Acceleration = Vector3.new(0, 1.5, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15 * szMul), NumberSequenceKeypoint.new(0.5, 0.75 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Sakura Orbit" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(Color3.fromRGB(255, 175, 205))
		emitter.LightEmission = 0.65
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 28
		emitter.Lifetime = NumberRange.new(1.2, 2.0)
		emitter.Speed = NumberRange.new(1, 3)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Acceleration = Vector3.new(1.5, -2, 1.5)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35 * szMul), NumberSequenceKeypoint.new(1, 0.1)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Frost Crystal" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(Color3.fromRGB(165, 235, 255))
		emitter.LightEmission = 0.9
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 32
		emitter.Lifetime = NumberRange.new(0.6, 1.2)
		emitter.Speed = NumberRange.new(2, 5)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Acceleration = Vector3.new(0, -3, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Void Lightning" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(190, 120, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(40, 15, 80))})
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 55
		emitter.Lifetime = NumberRange.new(0.2, 0.5)
		emitter.Speed = NumberRange.new(6, 12)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	elseif effect == "Golden Ember" then
		emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
		emitter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 210, 90)), ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 100, 20))})
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = VisualsState.SelfAuraRate or 35
		emitter.Lifetime = NumberRange.new(0.7, 1.3)
		emitter.Speed = NumberRange.new(1.5, 4)
		emitter.SpreadAngle = Vector2.new(60, 60)
		emitter.Acceleration = Vector3.new(0, 4, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.15), NumberSequenceKeypoint.new(1, 1)})
	else
		emitter.Rate = VisualsState.SelfAuraRate or emitter.Rate
	end
end

-- Self Glow Highlight
local ActiveSelfHighlight = nil
local function UpdateSelfHighlight()
	if ActiveSelfHighlight and ActiveSelfHighlight.Parent then
		pcall(function() ActiveSelfHighlight:Destroy() end)
	end
	ActiveSelfHighlight = nil

	local char = lp.Character
	if not VisualsState.SelfHighlight or not char then return end

	local hl = char:FindFirstChild("NVL_SelfHighlight") or Instance.new("Highlight")
	hl.Name = "NVL_SelfHighlight"
	hl.Adornee = char
	hl.FillColor = VisualsState.SelfHighlightFillColor
	hl.OutlineColor = VisualsState.SelfHighlightOutlineColor
	hl.FillTransparency = math.clamp(VisualsState.SelfHighlightTransparency or 0.55, 0, 1)
	hl.OutlineTransparency = 0.1
	hl.DepthMode = Enum.HighlightDepthMode.Occluded
	hl.Parent = char
	ActiveSelfHighlight = hl
end

-- Self PointLight Under-Glow
local ActiveSelfLight = nil
local function UpdateSelfLight()
	if ActiveSelfLight and ActiveSelfLight.Parent then
		pcall(function() ActiveSelfLight:Destroy() end)
	end
	ActiveSelfLight = nil

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not VisualsState.SelfLight or not hrp then return end

	local pl = hrp:FindFirstChild("NVL_SelfLight") or Instance.new("PointLight")
	pl.Name = "NVL_SelfLight"
	pl.Color = VisualsState.SelfLightColor
	pl.Brightness = math.clamp(VisualsState.SelfLightBrightness or 2, 0.2, 8)
	pl.Range = math.clamp(VisualsState.SelfLightRange or 14, 4, 40)
	pl.Shadows = false
	pl.Parent = hrp
	ActiveSelfLight = pl
end

-- Self Material Overlay (Strictly preserves Tool & RightGrip)
local SavedSelfMaterials = {}
local function RestoreSelfMaterials()
	for part, origMat in pairs(SavedSelfMaterials) do
		if part and part.Parent then
			pcall(function() part.Material = origMat end)
		end
	end
	table.clear(SavedSelfMaterials)
end

local function UpdateSelfMaterial()
	local char = lp.Character
	if not VisualsState.SelfMaterialEnabled or not char then
		RestoreSelfMaterials()
		return
	end
	local matEnum = Enum.Material[VisualsState.SelfMaterialType or "ForceField"] or Enum.Material.ForceField
	for _, desc in ipairs(char:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "HumanoidRootPart" and not desc:FindFirstAncestorOfClass("Tool") then
			if SavedSelfMaterials[desc] == nil then
				SavedSelfMaterials[desc] = desc.Material
			end
			pcall(function() desc.Material = matEnum end)
		end
	end
end

-- Jump / Land Shockwave Burst (Event-Driven)
local SelfBurstConn = nil
local function SpawnShockwaveRing(pos, color, maxScale)
	task.spawn(function()
		local ring = Instance.new("Part")
		ring.Name = "NVL_ShockwaveRing"
		ring.Shape = Enum.PartType.Cylinder
		ring.Size = Vector3.new(0.05, 1.2, 1.2)
		ring.CFrame = CFrame.new(pos) * CFrame.Angles(0, 0, math.rad(90))
		ring.Material = Enum.Material.Neon
		ring.Color = color
		ring.Transparency = 0.15
		ring.CanCollide = false
		ring.Anchored = true
		ring.CastShadow = false
		ring.Parent = Workspace

		local tw = TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = Vector3.new(0.05, maxScale, maxScale),
			Transparency = 1,
		})
		tw:Play()
		tw.Completed:Connect(function()
			ring:Destroy()
		end)
	end)
end

local function BindSelfJumpBurst(char)
	if SelfBurstConn then
		pcall(function() SelfBurstConn:Disconnect() end)
		SelfBurstConn = nil
	end
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end

	SelfBurstConn = hum.StateChanged:Connect(function(_, newState)
		if not VisualsState.SelfJumpBurst then return end
		if newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Landed then
			SpawnShockwaveRing(hrp.Position - Vector3.new(0, 2.7, 0), VisualsState.SelfJumpBurstColor, 6.5)
		end
	end)
end
if lp.Character then BindSelfJumpBurst(lp.Character) end

lp.CharacterAdded:Connect(function(newChar)
	table.clear(SavedSelfMaterials)
	task.delay(0.35, function()
		if VisualsState.SelfTrail then UpdateSelfTrail() end
		if VisualsState.SelfAura then UpdateSelfAura() end
		if VisualsState.SelfHighlight then UpdateSelfHighlight() end
		if VisualsState.SelfLight then UpdateSelfLight() end
		if VisualsState.SelfMaterialEnabled then UpdateSelfMaterial() end
		BindSelfJumpBurst(newChar)
	end)
end)

-- Consolidated Throttled Rainbow Updater for Self Effects (Zero FPS Impact)
local lastSelfRainbowTick = 0
NVL_Connect(RunService.Heartbeat, function()
	if not (VisualsState.SelfTrailRainbow or VisualsState.SelfStepRainbow or VisualsState.SelfAuraRainbow or VisualsState.SelfHighlightPulse) then
		return
	end
	local now = tick()
	if now - lastSelfRainbowTick < 0.05 then return end
	lastSelfRainbowTick = now

	local hue = (now * 0.35) % 1
	local col = Color3.fromHSV(hue, 0.78, 1)

	if VisualsState.SelfTrailRainbow and VisualsState.SelfTrail then
		VisualsState.SelfTrailColor = col
		local seq = ColorSequence.new(col)
		for _, tr in ipairs(ActiveSelfTrails) do
			if tr and tr.Parent then tr.Color = seq end
		end
	end
	if VisualsState.SelfStepRainbow and VisualsState.SelfStepRings then
		VisualsState.SelfStepColor = col
	end
	if VisualsState.SelfAuraRainbow and VisualsState.SelfAura and SelfAuraEmitter and SelfAuraEmitter.Parent then
		VisualsState.SelfAuraColor = col
		SelfAuraEmitter.Color = ColorSequence.new(col)
	end
	if VisualsState.SelfHighlightPulse and VisualsState.SelfHighlight and ActiveSelfHighlight and ActiveSelfHighlight.Parent then
		ActiveSelfHighlight.FillColor = col
	end
end)

local lastStepPulse = 0
NVL_Connect(RunService.Heartbeat, function()
	if not VisualsState.SelfStepRings then return end
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp or hum.Health <= 0 then return end

	if hum.MoveDirection.Magnitude > 0.1 and hum.FloorMaterial ~= Enum.Material.Air then
		local now = tick()
		if now - lastStepPulse >= 0.18 then
			lastStepPulse = now
			task.spawn(function()
				local ring = Instance.new("Part")
				ring.Shape = Enum.PartType.Cylinder
				ring.Size = Vector3.new(0.04, 1, 1)
				ring.CFrame = CFrame.new(hrp.Position - Vector3.new(0, 2.7, 0)) * CFrame.Angles(0, 0, math.rad(90))
				ring.Material = Enum.Material.Neon
				ring.Color = VisualsState.SelfStepColor
				ring.Transparency = 0.2
				ring.CanCollide = false
				ring.Anchored = true
				ring.CastShadow = false
				ring.Parent = Workspace

				local ringSize = math.clamp(VisualsState.SelfStepSize or 4.2, 1.5, 10)
				local tw = TweenService:Create(ring, TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = Vector3.new(0.04, ringSize, ringSize),
					Transparency = 1,
				})
				tw:Play()
				tw.Completed:Connect(function()
					ring:Destroy()
				end)
			end)
		end
	end
end)

-- Left Column: Card 1 - ESP Main
local VisualsMainCard = PlayersTab:CreateCard({
	Title = "ESP Main",
	Side = "left",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Enemies",
})
VisualsMainCard:CreateToggle({
	Name = "Boxes",
	Default = true,
	ColorBadge = true,
	ColorValue = VisualsState.BoxColor,
	Callback = function(v)
		VisualsState.Boxes = v
		RefreshAllESP()
	end,
	ColorCallback = function(c)
		VisualsState.BoxColor = c
		RefreshAllESP()
	end,
})
VisualsMainCard:CreateToggle({
	Name = "Filled Box",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.FilledBoxColor,
	Callback = function(v)
		VisualsState.FilledBox = v
		RefreshAllESP()
	end,
	ColorCallback = function(c)
		VisualsState.FilledBoxColor = c
		RefreshAllESP()
	end,
})
VisualsMainCard:CreateToggle({
	Name = "Box Outline",
	Default = true,
	Callback = function(v)
		VisualsState.BoxOutline = v
		RefreshAllESP()
	end,
})
VisualsMainCard:CreateToggle({
	Name = "Corner Box",
	Default = false,
	Callback = function(v)
		VisualsState.CornerBox = v
		RefreshAllESP()
	end,
})

-- Left Column: Card 2 - Player Info
local PlayerInfoCard = PlayersTab:CreateCard({
	Title = "Player Info",
	Side = "left",
	Icon = MemoryAssets.Icons.user_filled or "",
	SubTab = "Enemies",
})
PlayerInfoCard:CreateToggle({
	Name = "Name Tags",
	Default = true,
	ColorBadge = true,
	ColorValue = VisualsState.NameColor,
	Callback = function(v)
		VisualsState.NameTags = v
		RefreshAllESP()
	end,
	ColorCallback = function(c)
		VisualsState.NameColor = c
		RefreshAllESP()
	end,
})
PlayerInfoCard:CreateToggle({
	Name = "Health Bar",
	Default = true,
	Callback = function(v)
		VisualsState.HealthBar = v
		RefreshAllESP()
	end,
})
PlayerInfoCard:CreateToggle({
	Name = "Health Text",
	Default = true,
	Callback = function(v)
		VisualsState.HealthText = v
		RefreshAllESP()
	end,
})
PlayerInfoCard:CreateToggle({
	Name = "Armor Bar",
	Default = false,
	Callback = function(v)
		VisualsState.ArmorBar = v
		RefreshAllESP()
	end,
})
PlayerInfoCard:CreateToggle({
	Name = "Distance",
	Default = true,
	Callback = function(v)
		VisualsState.Distance = v
		RefreshAllESP()
	end,
})
PlayerInfoCard:CreateToggle({
	Name = "Equipped Weapon",
	Default = false,
	Callback = function(v)
		VisualsState.EquippedWeapon = v
		RefreshAllESP()
	end,
})

-- Left Column: Card 3 - Indicators & Skeleton
local IndicatorsCard = PlayersTab:CreateCard({
	Title = "Indicators",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
	SubTab = "Enemies",
})
IndicatorsCard:CreateToggle({
	Name = "Off-Screen Arrows",
	Default = false,
	ColorBadge = true,
	ColorValue = Color3.fromRGB(255, 120, 120),
	Callback = function(v) print("[NVL-Win] Off-Screen Arrows:", v) end,
})
IndicatorsCard:CreateToggle({
	Name = "Tracers",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.TracersColor,
	Callback = function(v)
		VisualsState.Tracers = v
	end,
	ColorCallback = function(c)
		VisualsState.TracersColor = c
	end,
})
IndicatorsCard:CreateToggle({
	Name = "Skeleton",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SkeletonColor,
	Callback = function(v)
		VisualsState.Skeleton = v
	end,
	ColorCallback = function(c)
		VisualsState.SkeletonColor = c
	end,
})

-- Right Column: Card 1 - Chams & Highlights
local VisualsChamsCard = PlayersTab:CreateCard({
	Title = "Chams & Highlights",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Enemies",
})
VisualsChamsCard:CreateToggle({
	Name = "Highlight Chams",
	Default = true,
	ColorBadge = true,
	ColorValue = VisualsState.ChamsColor,
	Callback = function(v)
		VisualsState.Chams = v
		RefreshAllESP()
	end,
	ColorCallback = function(c)
		VisualsState.ChamsColor = c
		RefreshAllESP()
	end,
})
VisualsChamsCard:CreateToggle({
	Name = "Chams Outline",
	Default = true,
	ColorBadge = true,
	ColorValue = VisualsState.ChamsOutlineColor,
	Callback = function(v)
		VisualsState.ChamsOutline = v
		RefreshAllESP()
	end,
	ColorCallback = function(c)
		VisualsState.ChamsOutlineColor = c
		RefreshAllESP()
	end,
})
VisualsChamsCard:CreateToggle({
	Name = "Through Walls",
	Default = true,
	Callback = function(v)
		VisualsState.ThroughWalls = v
		RefreshAllESP()
	end,
})
VisualsChamsCard:CreateToggle({
	Name = "Rainbow Mode",
	Default = false,
	Callback = function(v)
		VisualsState.RainbowMode = v
		RefreshAllESP()
	end,
})

-- Right Column: Card 2 - Visual Effects
local VisualsEffectsCard = PlayersTab:CreateCard({
	Title = "Visual Effects",
	Side = "right",
	Icon = MemoryAssets.Icons.dots_2 or "",
	SubTab = "Enemies",
})
VisualsEffectsCard:CreateToggle({
	Name = "Hit FX",
	Default = true,
	ColorBadge = true,
	ColorValue = Color3.fromRGB(255, 80, 80),
	Callback = function(v) print("[NVL-Win] Hit FX:", v) end,
})
VisualsEffectsCard:CreateToggle({
	Name = "Bullet Tracers",
	Default = false,
	ColorBadge = true,
	ColorValue = Color3.fromRGB(140, 180, 255),
	Callback = function(v) print("[NVL-Win] Bullet Tracers:", v) end,
})
VisualsEffectsCard:CreateToggle({
	Name = "Damage Numbers",
	Default = true,
	Callback = function(v) print("[NVL-Win] Damage Numbers:", v) end,
})

-- Right Column: Card 3 - Visual Settings
local VisualsSettingsCard = PlayersTab:CreateCard({
	Title = "Visual Settings",
	Side = "right",
	Icon = MemoryAssets.Icons.settings_bold or "",
	SubTab = "Enemies",
})
VisualsSettingsCard:CreateSlider({
	Name = "Render Distance",
	Min = 100,
	Max = 3000,
	Default = 1500,
	Decimals = 0,
	Callback = function(v)
		VisualsState.RenderDistance = v
		RefreshAllESP()
	end,
})
VisualsSettingsCard:CreateSlider({
	Name = "ESP Font Size",
	Min = 8,
	Max = 16,
	Default = 11,
	Decimals = 0,
	Callback = function(v)
		VisualsState.FontSize = v
		RefreshAllESP()
	end,
})
VisualsSettingsCard:CreateColorPicker({
	Name = "Accent Color",
	Default = Color3.fromRGB(186, 145, 252),
	Callback = function(c)
		VisualsState.AccentColor = c
	end,
})

-- ========================================================================
-- SubTab: Self Cards (Self Effects & Mod Skin)
-- ========================================================================
local CardSelfEffects = PlayersTab:CreateCard({
	Title = "Self Effects",
	Side = "left",
	Icon = MemoryAssets.Icons.dots_2 or "",
	SubTab = "Self",
})

-- Lock CardSelfEffects height to 236px with internal ScrollingFrame (matches CardEmote, zero overlap)
local selfEffectsItemsFrame = CardSelfEffects.Instance:FindFirstChild("Items")
if selfEffectsItemsFrame then
	CardSelfEffects.Instance.AutomaticSize = Enum.AutomaticSize.None
	CardSelfEffects.Instance.ClipsDescendants = true
	CardSelfEffects.Instance.Size = UDim2.new(1, 0, 0, 236)

	local selfScroll = Instance.new("ScrollingFrame")
	selfScroll.Name = "SelfEffectsScroll"
	selfScroll.Parent = CardSelfEffects.Instance
	selfScroll.Position = UDim2.new(0, 0, 0, 35)
	selfScroll.Size = UDim2.new(1, 0, 1, -37)
	selfScroll.BackgroundTransparency = 1
	selfScroll.BorderSizePixel = 0
	selfScroll.ScrollBarThickness = 2
	selfScroll.ScrollBarImageColor3 = Color3.fromRGB(186, 145, 252)
	selfScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	selfScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	selfScroll.ZIndex = 3

	selfEffectsItemsFrame.Position = UDim2.new(0, 0, 0, 0)
	selfEffectsItemsFrame.Size = UDim2.new(1, -4, 0, 0)
	selfEffectsItemsFrame.Parent = selfScroll
end

CardSelfEffects:CreateToggle({
	Name = "Character Trail",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfTrailColor,
	Callback = function(v)
		VisualsState.SelfTrail = v
		UpdateSelfTrail()
	end,
	ColorCallback = function(c)
		VisualsState.SelfTrailColor = c
		UpdateSelfTrail()
	end,
})
CardSelfEffects:CreateDropdown({
	Name = "Trail Style",
	Options = { "Torso Ribbon", "Dual Hands", "Feet Spark" },
	Default = VisualsState.SelfTrailStyle or "Torso Ribbon",
	Callback = function(opt)
		VisualsState.SelfTrailStyle = opt
		UpdateSelfTrail()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Trail Lifetime",
	Min = 0.2,
	Max = 2.0,
	Default = 0.55,
	Decimals = 2,
	Callback = function(v)
		VisualsState.SelfTrailLifetime = v
		UpdateSelfTrail()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Trail Width",
	Min = 0.4,
	Max = 5.0,
	Default = 2.4,
	Decimals = 1,
	Callback = function(v)
		VisualsState.SelfTrailWidth = v
		UpdateSelfTrail()
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Trail Rainbow",
	Default = false,
	Callback = function(v)
		VisualsState.SelfTrailRainbow = v
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Footstep Rings",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfStepColor,
	Callback = function(v)
		VisualsState.SelfStepRings = v
	end,
	ColorCallback = function(c)
		VisualsState.SelfStepColor = c
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Footstep Ring Size",
	Min = 2.0,
	Max = 9.0,
	Default = 4.2,
	Decimals = 1,
	Callback = function(v)
		VisualsState.SelfStepSize = v
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Footstep Rainbow",
	Default = false,
	Callback = function(v)
		VisualsState.SelfStepRainbow = v
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Jump / Land Burst",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfJumpBurstColor,
	Callback = function(v)
		VisualsState.SelfJumpBurst = v
	end,
	ColorCallback = function(c)
		VisualsState.SelfJumpBurstColor = c
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Self Aura",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfAuraColor,
	Callback = function(v)
		VisualsState.SelfAura = v
		UpdateSelfAura()
	end,
	ColorCallback = function(c)
		VisualsState.SelfAuraColor = c
		UpdateSelfAura()
	end,
})
CardSelfEffects:CreateDropdown({
	Name = "Self Aura Effect",
	Options = {
		"None",
		"Electric Sparks",
		"Cosmic Stardust",
		"Dark Flame",
		"Cyber Matrix",
		"Angelic Halo",
		"Pulsing Ring",
		"Vortex Singularity",
		"Nebula Swirl",
		"Sakura Orbit",
		"Frost Crystal",
		"Void Lightning",
		"Golden Ember",
	},
	Default = VisualsState.SelfAuraEffect or "Electric Sparks",
	Callback = function(opt)
		VisualsState.SelfAuraEffect = opt
		UpdateSelfAura()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Self Aura Size",
	Min = 1,
	Max = 10,
	Default = VisualsState.SelfAuraSize or 3,
	Step = 0.5,
	ResetValue = 3,
	Callback = function(v)
		VisualsState.SelfAuraSize = v
		UpdateSelfAura()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Self Aura Rate",
	Min = 10,
	Max = 120,
	Default = 35,
	Decimals = 0,
	Callback = function(v)
		VisualsState.SelfAuraRate = v
		UpdateSelfAura()
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Self Aura Rainbow",
	Default = false,
	Callback = function(v)
		VisualsState.SelfAuraRainbow = v
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Self Glow Highlight",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfHighlightFillColor,
	Callback = function(v)
		VisualsState.SelfHighlight = v
		UpdateSelfHighlight()
	end,
	ColorCallback = function(c)
		VisualsState.SelfHighlightFillColor = c
		UpdateSelfHighlight()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Highlight Transparency",
	Min = 0,
	Max = 0.95,
	Default = 0.55,
	Decimals = 2,
	Callback = function(v)
		VisualsState.SelfHighlightTransparency = v
		UpdateSelfHighlight()
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Highlight Rainbow",
	Default = false,
	Callback = function(v)
		VisualsState.SelfHighlightPulse = v
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Self Under-Glow Light",
	Default = false,
	ColorBadge = true,
	ColorValue = VisualsState.SelfLightColor,
	Callback = function(v)
		VisualsState.SelfLight = v
		UpdateSelfLight()
	end,
	ColorCallback = function(c)
		VisualsState.SelfLightColor = c
		UpdateSelfLight()
	end,
})
CardSelfEffects:CreateSlider({
	Name = "Under-Glow Range",
	Min = 4,
	Max = 36,
	Default = 14,
	Decimals = 0,
	Callback = function(v)
		VisualsState.SelfLightRange = v
		UpdateSelfLight()
	end,
})
CardSelfEffects:CreateToggle({
	Name = "Self Material Overlay",
	Default = false,
	Callback = function(v)
		VisualsState.SelfMaterialEnabled = v
		UpdateSelfMaterial()
	end,
})
CardSelfEffects:CreateDropdown({
	Name = "Self Material Type",
	Options = { "ForceField", "Neon", "Glass", "Ice", "SmoothPlastic" },
	Default = "ForceField",
	Callback = function(opt)
		VisualsState.SelfMaterialType = opt
		if VisualsState.SelfMaterialEnabled then
			UpdateSelfMaterial()
		end
	end,
})

-- ========================================================================
-- Players -> Self:
--   1. Top-Right (RightCol): Emote Presets Card (Height-locked to Self Effects — ZERO overlap!)
--   2. Bottom Full-Width Horizontal Zone (Right below Self Aura Size):
--      Complete Standalone Custom Character + Ingame Copier + 3D Inspector + 547-Item Wardrobe
-- ========================================================================
;(function()
	local MarketplaceService = (cloneref and cloneref(game:GetService("MarketplaceService"))) or game:GetService("MarketplaceService")
	local InsertService = (cloneref and cloneref(game:GetService("InsertService"))) or game:GetService("InsertService")
	local HttpService = (cloneref and cloneref(game:GetService("HttpService"))) or game:GetService("HttpService")
	local TweenService = (cloneref and cloneref(game:GetService("TweenService"))) or game:GetService("TweenService")
	local CoreGuiTarget = (gethui and gethui()) or (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")

	if getgenv().__NVL_Win_CustomCharGui then
		pcall(function() getgenv().__NVL_Win_CustomCharGui:Destroy() end)
		getgenv().__NVL_Win_CustomCharGui = nil
	end
	local OverlayGui = Instance.new("ScreenGui")
	OverlayGui.Name = "NVL_Win_CustomCharOverlays"
	OverlayGui.ResetOnSpawn = false
	OverlayGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	OverlayGui.DisplayOrder = 999
	OverlayGui.Parent = CoreGuiTarget
	getgenv().__NVL_Win_CustomCharGui = OverlayGui

	local function NVL_Tween(inst, duration, props, style, dir)
		if not inst or not inst.Parent then return end
		local tw = TweenService:Create(
			inst,
			TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out),
			props
		)
		tw:Play()
		return tw
	end

	local function NVL_AttachBtnAnim(btn, stroke, defaultBg, hoverBg, defaultStroke, hoverStroke, clickBg)
		if not btn then return end
		btn.MouseEnter:Connect(function()
			NVL_Tween(btn, 0.15, { BackgroundColor3 = hoverBg })
			if stroke and hoverStroke then NVL_Tween(stroke, 0.15, { Color = hoverStroke }) end
		end)
		btn.MouseLeave:Connect(function()
			NVL_Tween(btn, 0.15, { BackgroundColor3 = defaultBg })
			if stroke and defaultStroke then NVL_Tween(stroke, 0.15, { Color = defaultStroke }) end
		end)
		btn.MouseButton1Click:Connect(function()
			if clickBg then
				NVL_Tween(btn, 0.08, { BackgroundColor3 = clickBg })
				task.delay(0.1, function()
					if btn and btn.Parent then
						NVL_Tween(btn, 0.18, { BackgroundColor3 = hoverBg })
					end
				end)
			end
		end)
	end

	local function NVL_AnimatePopupOpen(frame, targetSize)
		if not frame then return end
		frame.Visible = true
		local startSize = UDim2.new(targetSize.X.Scale, math.floor(targetSize.X.Offset * 0.94), targetSize.Y.Scale, math.floor(targetSize.Y.Offset * 0.94))
		frame.Size = startSize
		NVL_Tween(frame, 0.22, { Size = targetSize }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	local function NVL_AnimateSubCardShow(frame, show)
		if not frame then return end
		if show then
			frame.Visible = true
			local items = frame:FindFirstChild("Items")
			if items then
				local pad = items:FindFirstChildOfClass("UIPadding")
				if pad then
					pad.PaddingTop = UDim.new(0, 10)
					NVL_Tween(pad, 0.24, { PaddingTop = UDim.new(0, 4) })
				end
			end
			local st = frame:FindFirstChildOfClass("UIStroke")
			if st then
				st.Color = Color3.fromRGB(59, 51, 76)
				NVL_Tween(st, 0.45, { Color = Color3.fromRGB(22, 22, 25) })
			end
		else
			frame.Visible = false
		end
	end

	local BASE_DIR = "uisimbl"
	local function EnsureFolders()
		if not (isfolder and makefolder) then return end
		for _, sub in ipairs({
			BASE_DIR,
			BASE_DIR .. "/Character",
			BASE_DIR .. "/FilePlusPlus",
			BASE_DIR .. "/IngameCopier",
			BASE_DIR .. "/IDPlusPlus",
		}) do
			if not isfolder(sub) then pcall(makefolder, sub) end
		end
	end
	EnsureFolders()

	local function SafeReadJSON(paths, fallback)
		if not (isfile and readfile) then return fallback end
		for _, p in ipairs(paths) do
			if isfile(p) then
				local ok, raw = pcall(readfile, p)
				if ok and raw and raw ~= "" then
					local okDec, dec = pcall(function() return HttpService:JSONDecode(raw) end)
					if okDec and type(dec) == "table" then return dec end
				end
			end
		end
		return fallback
	end

	local function SafeWriteJSON(path, tbl)
		if not writefile then return end
		EnsureFolders()
		local okEnc, raw = pcall(function() return HttpService:JSONEncode(tbl) end)
		if okEnc and raw then pcall(writefile, path, raw) end
	end

	-- Shared Favourites & Notes Registry
	local FAV_FILE = BASE_DIR .. "/nvl_favourites.json"
	local NOTES_FILE = BASE_DIR .. "/nvl_char_notes.json"
	local FavSet = SafeReadJSON({ FAV_FILE, "NVL_Private/nvl_favourites.json", "NVL_Private/favourites.json" }, {})
	local CharNotes = SafeReadJSON({ NOTES_FILE, "NVL_Private/custom_char_notes.json" }, {})

	local function StripStar(s)
		return tostring(s or ""):gsub("^[%s*⭐★]+", ""):match("^%s*(.-)%s*$")
	end

	local function FormatWithFav(s)
		local clean = StripStar(s)
		local idPart = clean:match("^(%d+)")
		if FavSet[clean] or (idPart and FavSet[idPart]) then
			return "⭐ " .. clean
		end
		return clean
	end

	local function OrganizeFavList(list)
		local favs, norms = {}, {}
		for _, item in ipairs(list) do
			local formatted = FormatWithFav(item)
			if formatted:find("⭐") then
				table.insert(favs, formatted)
			else
				table.insert(norms, formatted)
			end
		end
		local out = {}
		for _, v in ipairs(favs) do table.insert(out, v) end
		for _, v in ipairs(norms) do table.insert(out, v) end
		return out
	end

	-- ====================================================================
	-- PART 1: EMOTE PRESETS ENGINE & CARD (TOP-RIGHT, HEIGHT-LOCKED!)
	-- ====================================================================
	local PopularEmotes = {
		["Beat Da Koto Nai"] = "rbxassetid://122639636262924",
		["Chinese Dance: Da Koto Nai"] = "rbxassetid://131564504226925",
		["Mega Poop Aura"] = "rbxassetid://120062749676884",
		["Hype Dance"] = "rbxassetid://81108310619663",
		["Hype Dance 2"] = "rbxassetid://100241629262397",
		["Illusionary Daytime"] = "rbxassetid://108423029518590",
		["Brazilian Dance Viral Trend"] = "rbxassetid://138980897636026",
		["Jamal's Passinho"] = "rbxassetid://135877894695218",
		["TYLA - CHANEL"] = "rbxassetid://119696276842469",
		["OG Tylil Dance"] = "rbxassetid://130884257276358",
		["Bye Bye Jawline Mog"] = "rbxassetid://101417495109275",
		["NSYNC - Bye Bye Bye"] = "rbxassetid://112539507729065",
		["Griddy Meme Dance"] = "rbxassetid://114931199677542",
		["Sturdy Meme Dance"] = "rbxassetid://78110949113284",
		["Caramelldansen Dance"] = "rbxassetid://131412443156874",
		["Toothless Meme Dance"] = "rbxassetid://71355156510509",
		["Hatsune Miku Popipo"] = "rbxassetid://96838064213668",
		["New Jeans - Hype Boy"] = "rbxassetid://108649417466825",
		["Shikanoko Nokonoko Meme"] = "rbxassetid://114211239095414",
		["Headless Aura Emote"] = "rbxassetid://129642587443672",
		["Flying Floating Aura"] = "rbxassetid://91757204092310",
		["Kawaii Bouncy Anime Girl"] = "rbxassetid://77949063578180",
	}
	local BuiltinEmoteNames = {
		"Griddy Meme Dance",
		"Beat Da Koto Nai",
		"Chinese Dance: Da Koto Nai",
		"Mega Poop Aura",
		"Hype Dance",
		"Hype Dance 2",
		"Illusionary Daytime",
		"Brazilian Dance Viral Trend",
		"Jamal's Passinho",
		"TYLA - CHANEL",
		"OG Tylil Dance",
		"Bye Bye Jawline Mog",
		"NSYNC - Bye Bye Bye",
		"Sturdy Meme Dance",
		"Caramelldansen Dance",
		"Toothless Meme Dance",
		"Hatsune Miku Popipo",
		"New Jeans - Hype Boy",
		"Shikanoko Nokonoko Meme",
		"Headless Aura Emote",
		"Flying Floating Aura",
		"Kawaii Bouncy Anime Girl",
	}
	local BuiltinEmoteSet = {}
	for _, n in ipairs(BuiltinEmoteNames) do BuiltinEmoteSet[n] = true end

	local CustomEmotesDict = SafeReadJSON({
		BASE_DIR .. "/neverlose_custom_emotes.json",
		"NVL_Private/neverlose_custom_emotes.json",
		"neverlose_custom_emotes.json",
	}, {})
	local EmoteNamesList = {}
	for _, n in ipairs(BuiltinEmoteNames) do table.insert(EmoteNamesList, n) end
	for cName, cId in pairs(CustomEmotesDict) do
		if type(cName) == "string" and type(cId) == "string" and cName ~= "" and cId ~= "" then
			PopularEmotes[cName] = cId
			if not table.find(EmoteNamesList, cName) then
				table.insert(EmoteNamesList, cName)
			end
		end
	end

	local function ResolveRbxAnimationId(catalogId)
		local idStr = tostring(catalogId or ""):match("%d+")
		if not idStr then return "" end
		local objs = NVL_CachedGetObj(idStr)
		if objs then
			local function findAnim(inst, depth)
				if depth > 8 then return nil end
				if inst:IsA("Animation") and inst.AnimationId ~= "" then return inst.AnimationId end
				if inst:IsA("KeyframeSequence") then return "rbxassetid://" .. idStr end
				for _, ch in ipairs(inst:GetChildren()) do
					local r = findAnim(ch, depth + 1)
					if r then return r end
				end
				return nil
			end
			for _, o in ipairs(objs) do
				local res = findAnim(o, 0)
				if res then return res end
			end
		end
		return "rbxassetid://" .. idStr
	end

	local EmoteState = {
		Enabled = false,
		Selected = "Griddy Meme Dance",
		CurrentAnimId = PopularEmotes["Griddy Meme Dance"],
		CustomNameInput = "",
		CatalogIdInput = "120062749676884",
		LastResolvedId = "rbxassetid://15609995579",
		SpeedPct = 100,
		LagPct = 0,
		UnlockPacks = false,
	}

	local ActiveEmoteTracks = {}
	local CurrentEmoteAnimInst = nil
	local function StopEmoteAnimation()
		for _, tr in ipairs(ActiveEmoteTracks) do
			pcall(function() tr:Stop(0.1) end)
		end
		table.clear(ActiveEmoteTracks)
		if CurrentEmoteAnimInst then
			pcall(function() CurrentEmoteAnimInst:Destroy() end)
			CurrentEmoteAnimInst = nil
		end
	end

	local function PlayEmoteAnimation(animId)
		StopEmoteAnimation()
		if not animId or animId == "" then return end
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local animator = hum:FindFirstChildOfClass("Animator") or hum
		pcall(function()
			CurrentEmoteAnimInst = Instance.new("Animation")
			CurrentEmoteAnimInst.AnimationId = animId
			local trk = animator:LoadAnimation(CurrentEmoteAnimInst)
			trk.Priority = Enum.AnimationPriority.Action4
			trk.Looped = true
			trk:AdjustSpeed((EmoteState.SpeedPct or 100) / 100)
			table.insert(ActiveEmoteTracks, trk)
			trk:Play(0.1)
		end)
	end

	-- Animation Speed & Animation Lag Loop (Event-gated, 0 FPS overhead when idle)
	local AnimLagMap = {}
	local AnimLastUpdate = 0
	local AnimLastFreezeTick = 0
	local AnimLastFreeze = 0
	local AnimFrozen = false

	NVL_Connect(RunService.Heartbeat, function()
		local spd = (EmoteState.SpeedPct or 100) / 100
		local lag = EmoteState.LagPct or 0
		if spd == 1 and lag <= 0 then return end
		local now = os.clock()
		if now - AnimLastUpdate < 0.025 then return end
		AnimLastUpdate = now

		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not hum then return end
		local tracks = hum:GetPlayingAnimationTracks()

		if lag > 0 then
			local lagAmt = lag / 150
			if now - AnimLastFreezeTick > lagAmt then
				AnimLastFreezeTick = now
				task.defer(function() AnimLastFreeze = os.clock() end)
				AnimFrozen = false
			else
				AnimFrozen = true
			end
			for i = 1, #tracks do
				local t = tracks[i]
				pcall(function()
					if not AnimFrozen then
						AnimLagMap[t] = t.TimePosition + (now - AnimLastFreeze) * spd
					else
						t.TimePosition = AnimLagMap[t] or 0
					end
				end)
			end
		end

		for i = 1, #tracks do
			local t = tracks[i]
			pcall(function()
				if t.Speed ~= spd then t:AdjustSpeed(spd) end
			end)
		end
	end)

	local function TryUnlockAnimPacks()
		pcall(function()
			local pgui = lp:FindFirstChild("PlayerGui")
			local mg = pgui and pgui:FindFirstChild("MainScreenGui")
			if mg then
				local p1 = mg:FindFirstChild("AnimationPack")
				local p2 = mg:FindFirstChild("AnimationPlusPack")
				if p1 then p1.Visible = true end
				if p2 then p2.Visible = true end
			end
		end)
	end

	NVL_Connect(lp.CharacterAdded, function(newChar)
		newChar:WaitForChild("Humanoid", 10)
		task.wait(0.65)
		if EmoteState.Enabled and EmoteState.CurrentAnimId then
			PlayEmoteAnimation(EmoteState.CurrentAnimId)
		end
		if EmoteState.UnlockPacks then
			TryUnlockAnimPacks()
		end
	end)

	-- Build CardEmote at Top-Right (exact old spot of Custom Character, strictly bounded to Self Effects height!)
	local CardEmote = PlayersTab:CreateCard({
		Title = "Emote",
		Side = "right",
		Icon = MemoryAssets.Icons.users or "",
		SubTab = "Self",
	})

	-- Wrap CardEmote's Items inside an internal ScrollingFrame so CardEmote NEVER pierces the Horizontal Custom Character zone!
	local emoteItemsFrame = CardEmote.Instance:FindFirstChild("Items")
	if emoteItemsFrame then
		CardEmote.Instance.AutomaticSize = Enum.AutomaticSize.None
		CardEmote.Instance.ClipsDescendants = true
		CardEmote.Instance.Size = UDim2.new(1, 0, 0, 236)

		local emoteScroll = Instance.new("ScrollingFrame")
		emoteScroll.Name = "EmoteScroll"
		emoteScroll.Parent = CardEmote.Instance
		emoteScroll.Position = UDim2.new(0, 0, 0, 35)
		emoteScroll.Size = UDim2.new(1, 0, 1, -37)
		emoteScroll.BackgroundTransparency = 1
		emoteScroll.BorderSizePixel = 0
		emoteScroll.ScrollBarThickness = 2
		emoteScroll.ScrollBarImageColor3 = Color3.fromRGB(186, 145, 252)
		emoteScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		emoteScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		emoteScroll.ZIndex = 3

		emoteItemsFrame.Position = UDim2.new(0, 0, 0, 0)
		emoteItemsFrame.Size = UDim2.new(1, -4, 0, 0)
		emoteItemsFrame.Parent = emoteScroll
	end

	CardEmote:CreateToggle({
		Name = "Emote",
		Default = false,
		HasSettings = true,
		Keybind = Enum.KeyCode.V,
		Mode = "Toggle",
		ShowInBinds = true,
		Callback = function(v)
			EmoteState.Enabled = v
			if v then
				PlayEmoteAnimation(EmoteState.CurrentAnimId)
			else
				StopEmoteAnimation()
			end
		end,
	})

	local EmotePresetDD = CardEmote:CreateDropdown({
		Name = "Emote Presets",
		Options = OrganizeFavList(EmoteNamesList),
		Default = FormatWithFav("Griddy Meme Dance"),
		Callback = function(opt)
			local clean = StripStar(opt)
			EmoteState.Selected = clean
			local anim = PopularEmotes[clean] or PopularEmotes[opt]
			if anim then
				EmoteState.CurrentAnimId = anim
				if EmoteState.Enabled then
					PlayEmoteAnimation(anim)
				end
			end
		end,
	})

	CardEmote:CreateInput({
		Placeholder = "Custom Emote Name (e.g. My Dance)",
		Callback = function(txt)
			EmoteState.CustomNameInput = txt
		end,
	})

	CardEmote:CreateInput({
		Placeholder = "120062749676884",
		Callback = function(txt)
			if txt and txt ~= "" then
				EmoteState.CatalogIdInput = txt
			end
		end,
	})

	local ResolvedIdDisplayBtn = nil

	CardEmote:CreateButton({
		Name = "Add Animation To Dropdown",
		Callback = function()
			local idNum = tostring(EmoteState.CatalogIdInput or "120062749676884"):match("%d+")
			if not idNum then
				MemoryUI:Notify({ Title = "Emote", Content = "Please enter a valid Animation / Catalog ID!", Duration = 2.5 })
				return
			end
			local eName = tostring(EmoteState.CustomNameInput or ""):match("^%s*(.-)%s*$")
			if not eName or eName == "" then
				local okInfo, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(idNum)) end)
				eName = (okInfo and info and info.Name and info.Name ~= "" and info.Name) or ("Emote " .. idNum)
			end
			local resolved = ResolveRbxAnimationId(idNum)
			PopularEmotes[eName] = resolved
			CustomEmotesDict[eName] = resolved
			if not table.find(EmoteNamesList, eName) then
				table.insert(EmoteNamesList, eName)
			end
			SafeWriteJSON(BASE_DIR .. "/neverlose_custom_emotes.json", CustomEmotesDict)
			local org = OrganizeFavList(EmoteNamesList)
			EmotePresetDD.SetOptions(org)
			EmotePresetDD.Set(FormatWithFav(eName))
			EmoteState.CurrentAnimId = resolved
			EmoteState.LastResolvedId = resolved
			if ResolvedIdDisplayBtn and ResolvedIdDisplayBtn.SetText then
				ResolvedIdDisplayBtn.SetText(resolved)
			end
			if EmoteState.Enabled then PlayEmoteAnimation(resolved) end
			MemoryUI:Notify({ Title = "Emote", Content = "Added & saved emote: " .. eName, Duration = 2.5 })
		end,
	})

	CardEmote:CreateButton({
		Name = "Delete Custom Emote",
		Callback = function()
			local clean = StripStar(EmoteState.Selected)
			if BuiltinEmoteSet[clean] or not CustomEmotesDict[clean] then
				MemoryUI:Notify({ Title = "Emote", Content = "Built-in emotes cannot be deleted!", Duration = 2.5 })
				return
			end
			CustomEmotesDict[clean] = nil
			PopularEmotes[clean] = nil
			local idx = table.find(EmoteNamesList, clean)
			if idx then table.remove(EmoteNamesList, idx) end
			SafeWriteJSON(BASE_DIR .. "/neverlose_custom_emotes.json", CustomEmotesDict)
			local org = OrganizeFavList(EmoteNamesList)
			EmotePresetDD.SetOptions(org)
			if org[1] then EmotePresetDD.Set(org[1]) end
			MemoryUI:Notify({ Title = "Emote", Content = "Deleted custom emote: " .. clean, Duration = 2.5 })
		end,
	})

	CardEmote:CreateButton({
		Name = "Get & Copy RbxAssetId",
		Callback = function()
			local idNum = tostring(EmoteState.CatalogIdInput or "120062749676884"):match("%d+")
			if not idNum then
				MemoryUI:Notify({ Title = "Emote", Content = "Please enter a valid ID first!", Duration = 2.5 })
				return
			end
			local resolved = ResolveRbxAnimationId(idNum)
			EmoteState.LastResolvedId = resolved
			EmoteState.CurrentAnimId = resolved
			if ResolvedIdDisplayBtn and ResolvedIdDisplayBtn.SetText then
				ResolvedIdDisplayBtn.SetText(resolved)
			end
			if setclipboard then pcall(setclipboard, resolved) end
			if EmoteState.Enabled then PlayEmoteAnimation(resolved) end
			MemoryUI:Notify({ Title = "Emote", Content = "Copied: " .. resolved, Duration = 2.5 })
		end,
	})

	ResolvedIdDisplayBtn = CardEmote:CreateButton({
		Name = EmoteState.LastResolvedId,
		Callback = function()
			if setclipboard then pcall(setclipboard, EmoteState.LastResolvedId) end
			MemoryUI:Notify({ Title = "Emote", Content = "Copied: " .. EmoteState.LastResolvedId, Duration = 2 })
		end,
	})

	CardEmote:CreateSlider({
		Name = "Animation speed",
		Min = 0,
		Max = 1000,
		Default = 100,
		Step = 5,
		ResetValue = 100,
		Callback = function(v)
			EmoteState.SpeedPct = v
			local char = lp.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				for _, t in ipairs(hum:GetPlayingAnimationTracks()) do
					pcall(function() t:AdjustSpeed(v / 100) end)
				end
			end
		end,
	})

	CardEmote:CreateSlider({
		Name = "Animation lag",
		Min = 0,
		Max = 250,
		Default = 0,
		Step = 5,
		ResetValue = 0,
		Callback = function(v)
			EmoteState.LagPct = v
		end,
	})

	CardEmote:CreateToggle({
		Name = "Unlock Animation Packs",
		Default = false,
		Callback = function(v)
			EmoteState.UnlockPacks = v
			if v then
				TryUnlockAnimPacks()
				MemoryUI:Notify({ Title = "Emote", Content = "Animation Packs unlocked!", Duration = 2.5 })
			end
		end,
	})



	-- ====================================================================
	-- PART 2: IMPORTED CUSTOM CHARACTER ENGINE FROM NVL.LUA (SUB-SECTION 5.3 + 5.4)
	-- ====================================================================
	local LocalPlayer = lp
	local GuiService = (cloneref and cloneref(game:GetService("GuiService"))) or game:GetService("GuiService")
	local flags = {
		custom_character = false,
		custom_char_model_type = "None",
		misc_korblox = false,
		enable_animation = true,
		custom_char_enable_animation = true,
		misc_emote = false,
		target_inspector_click_enabled = false,
	}
	local library = {
		directory = BASE_DIR,
		gui = OverlayGui,
		font = Font.fromEnum(Enum.Font.GothamMedium),
		notification = function(_, cfg)
			if cfg and cfg.text then
				MemoryUI:Notify({ Title = "Custom Character", Content = cfg.text, Duration = cfg.time or 2.5 })
			end
		end,
		create = function(_, className, props)
			local inst = Instance.new(className)
			if type(props) == "table" then
				local parent = props.Parent
				for k, v in pairs(props) do
					if k ~= "Parent" then
						pcall(function() inst[k] = v end)
					end
				end
				if parent then
					pcall(function() inst.Parent = parent end)
				end
			end
			return inst
		end,
	}
	local _nvl_conns = {}
	local _NVL_DescCache = {}
	local _NVL_CC_Bridge = {}
	local OriginalAvatarState = nil
	local BodySystemState = {
		AutoReapply = false,
		LastUserQuery = nil,
		LastDescription = nil,
		EnableAnimation = true,
		BodyPreset = "Default",
		Material = "SmoothPlastic",
		SkinColor = nil,
		Headless = false,
		Korblox = false,
	}
	local active_custom_desc = nil
	local apply_custom_character = nil
	local do_korblox = nil
	local apply_token = 0
	local desc_cache = {}
	local pre_korblox_leg_state = nil
	local hidden_right_foot_accs = {}
	local active_action_tracks = {}
	local current_track_instance = nil
	local stop_action_locomotion = nil
	local start_action_locomotion = nil
	local weld_accessory_to_char = nil
	local sync_all_toggles = nil
	local set_custom_character_state = nil
	local IngameCopierCtx = {}
	getgenv().IngameCopierCtx = IngameCopierCtx
	getgenv().NVL_IngameCopierCtx = IngameCopierCtx

	local function copy_to_clipboard(str)
		if setclipboard and str then pcall(setclipboard, tostring(str)) end
	end

	local function GetServerPlayerNames()
		local names = { "You" }
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= lp then table.insert(names, p.Name) end
		end
		return names
	end
	local get_obj = getobjects or (game and function(url) return game:GetObjects(url) end)
	local asset_cache = {}
	local cached_get_obj
	local default_avatar_state
	local snapshot_default_avatar
	local align_joints
	local setRigAttachment
	local apply_v2uni_korblox
	local revert_v2uni_korblox
	cached_get_obj = function(assetId)
		if not assetId or assetId == 0 then return nil end
		local key = tostring(assetId)
		if asset_cache[key] then
			local cloned = {}
			for _, item in ipairs(asset_cache[key]) do
				table.insert(cloned, item:Clone())
			end
			return cloned
		end
		local ok, res = pcall(function() return get_obj("rbxassetid://" .. key) end)
		if ok and res and #res > 0 then
			local proto = {}
			for _, item in ipairs(res) do
				table.insert(proto, item:Clone())
			end
			asset_cache[key] = proto
			return res
		end
		return nil
	end

	local function safe_destroy_item(item)
		if not item then return end
		pcall(function()
			item.Parent = nil
			item:Destroy()
		end)
	end

	-- Helper: Detect R6 vs R15 Rig reliably
	local function is_r6_character(char)
		if not char then return false end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and hum.RigType == Enum.HumanoidRigType.R6 then
			return true
		end
		return (char:FindFirstChild("Torso") ~= nil and char:FindFirstChild("UpperTorso") == nil)
	end

	-- R15 Package ID -> R6 CharacterMesh Fallback Lookup Table (Official Roblox Asset MeshIds)
	local R15_PACKAGE_TO_R6_CHARMESH = {
		-- Woman / Doll Torso & Limbs
		[82987757]        = { BodyPart = Enum.BodyPart.Torso,    MeshId = 48112070 },
		[115745153758680] = { BodyPart = Enum.BodyPart.Torso,    MeshId = 48112070 },
		[7430071038]      = { BodyPart = Enum.BodyPart.Torso,    MeshId = 48112070 },
		[86499716]        = { BodyPart = Enum.BodyPart.LeftArm,  MeshId = 83001137 },
		[86499698]        = { BodyPart = Enum.BodyPart.RightArm, MeshId = 83001181 },
		[86499708]        = { BodyPart = Enum.BodyPart.LeftLeg,  MeshId = 81628361 },
		[86499753]        = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 81628308 },
		-- Roblox Girl Torso & Limbs
		[48474356]        = { BodyPart = Enum.BodyPart.Torso,    MeshId = 48474356 },
		-- Roblox Boy Torso & Limbs
		[48081115]        = { BodyPart = Enum.BodyPart.Torso,    MeshId = 48081115 },
		-- Man Torso & Limbs
		[86500008]        = { BodyPart = Enum.BodyPart.Torso,    MeshId = 86500008 },
		[86500054]        = { BodyPart = Enum.BodyPart.LeftArm,  MeshId = 86500054 },
		[86500036]        = { BodyPart = Enum.BodyPart.RightArm, MeshId = 86500036 },
		[86500064]        = { BodyPart = Enum.BodyPart.LeftLeg,  MeshId = 86500064 },
		[86500078]        = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 86500078 },
		-- Korblox Deathspeaker Right Leg
		[139607718]       = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 101851696, OverlayTextureId = 902843398 },
		[139607671]       = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 101851696, OverlayTextureId = 902843398 },
		[9598310133]      = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 101851696, OverlayTextureId = 902843398 },
		[101851696]       = { BodyPart = Enum.BodyPart.RightLeg, MeshId = 101851696, OverlayTextureId = 902843398 },
	}

	local LIMB_KEY_TO_R6_BODYPART = {
		Torso    = Enum.BodyPart.Torso,
		LeftArm  = Enum.BodyPart.LeftArm,
		RightArm = Enum.BodyPart.RightArm,
		LeftLeg  = Enum.BodyPart.LeftLeg,
		RightLeg = Enum.BodyPart.RightLeg,
	}

	-- Helper: Extract ONLY R15ArtistIntent MeshParts from a loaded Limb Package Container
	-- Prevents R15Fixed from overwriting R15ArtistIntent and causing segmented/detached arms!
	local function extract_r15_package_parts(container)
		local parts = {}
		if not container then return parts end
		if container:IsA("MeshPart") then
			table.insert(parts, container)
			return parts
		end
		local artistFolder = container:FindFirstChild("R15ArtistIntent", true) or container:FindFirstChild("R15", true)
		if artistFolder then
			for _, ch in ipairs(artistFolder:GetChildren()) do
				if ch:IsA("MeshPart") then
					table.insert(parts, ch)
				end
			end
			if #parts > 0 then return parts end
		end
		local fixedFolder = container:FindFirstChild("R15Fixed", true)
		if fixedFolder then
			for _, ch in ipairs(fixedFolder:GetChildren()) do
				if ch:IsA("MeshPart") then
					table.insert(parts, ch)
				end
			end
			if #parts > 0 then return parts end
		end
		local seenNames = {}
		for _, ch in ipairs(container:GetDescendants()) do
			if ch:IsA("MeshPart") and not seenNames[ch.Name] then
				seenNames[ch.Name] = true
				table.insert(parts, ch)
			end
		end
		return parts
	end

	-- Helper: Extract R6 CharacterMesh from a loaded Limb Package Container (or fallback table)
	local function apply_r6_package_charmesh(char, limbKey, assetId)
		if not char or not assetId or assetId <= 0 then return end
		local targetBodyPart = LIMB_KEY_TO_R6_BODYPART[limbKey]
		if not targetBodyPart then return end

		-- Remove existing CharacterMesh for this BodyPart
		for _, ch in ipairs(char:GetChildren()) do
			if ch:IsA("CharacterMesh") and ch.BodyPart == targetBodyPart then
				safe_destroy_item(ch)
			end
		end

		-- 1. Check fast lookup table first (0ms)
		local mapped = R15_PACKAGE_TO_R6_CHARMESH[assetId]
		if mapped and mapped.MeshId then
			local cm = Instance.new("CharacterMesh")
			cm.Name = (mapped.MeshId == 101851696 and "KorbloxCharacterMesh") or ("NVL_CharMesh_" .. limbKey)
			cm.BodyPart = targetBodyPart
			cm.MeshId = mapped.MeshId
			if mapped.BaseTextureId then cm.BaseTextureId = mapped.BaseTextureId end
			if mapped.OverlayTextureId then cm.OverlayTextureId = mapped.OverlayTextureId end
			cm.Parent = char
			return
		end

		-- 2. Inspect loaded package for R6 folder / CharacterMesh
		task.spawn(function()
			local res = cached_get_obj(assetId)
			if not char or not char.Parent or not res or #res == 0 then return end
			local container = res[1]
			local foundCm = nil
			if container:IsA("CharacterMesh") then
				foundCm = container
			else
				local r6Folder = container:FindFirstChild("R6", true)
				if r6Folder then
					foundCm = r6Folder:FindFirstChildOfClass("CharacterMesh")
				end
				if not foundCm then
					foundCm = container:FindFirstChildWhichIsA("CharacterMesh", true)
				end
			end
			if foundCm and foundCm:IsA("CharacterMesh") then
				local clonedCm = foundCm:Clone()
				clonedCm.Name = "NVL_CharMesh_" .. limbKey
				clonedCm.BodyPart = targetBodyPart
				clonedCm.Parent = char
			end
		end)
	end

	-- Client-side Full Avatar Restoration Engine (Supports both R15 and R6 100%)
	local restore_default_avatar = function(char)
		local c = char or (LocalPlayer and LocalPlayer.Character)
		if not c then return end
		local humanoid = c:FindFirstChildOfClass("Humanoid")
		local head = c:FindFirstChild("Head")
		if not humanoid then return end

		-- 1. Stop any custom locomotion & restore default Animate script tracks
		if stop_action_locomotion then
			stop_action_locomotion(c)
		end
		local animate = c:FindFirstChild("Animate")
		if animate then
			animate.Disabled = false
		end

		-- 2. Remove all custom Accessories, Shirts, Pants, ShirtGraphics, CharacterMeshes, and Wardrobe/Custom instances
		pcall(function() humanoid:RemoveAccessories() end)
		for _, item in ipairs(c:GetChildren()) do
			if item:IsA("Accessory") or item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("CharacterMesh")
				or item.Name:find("^NVL_") or item:GetAttribute("NVL_Wardrobe")
			then
				safe_destroy_item(item)
			end
		end

		-- [FIX]: CHỈ xóa SurfaceAppearance thừa trên các chi, TUYỆT ĐỐI GIỮ LẠI WrapTarget!
		for _, limb in ipairs(c:GetChildren()) do
			if limb:IsA("BasePart") and limb.Name ~= "Head" then
				for _, ch in ipairs(limb:GetChildren()) do
					if ch:IsA("SurfaceAppearance") then
						safe_destroy_item(ch)
					end
				end
			end
		end

		hidden_right_foot_accs = {}
		pre_korblox_leg_state = nil

		-- 3. Restore from captured default_avatar_state (Client-Safe for both R15 & R6)
		if default_avatar_state and default_avatar_state.captured then
			-- 3a. Restore Scales
			if default_avatar_state.scales then
				for sName, sVal in pairs(default_avatar_state.scales) do
					local sv = humanoid:FindFirstChild(sName)
					if sv and sv:IsA("NumberValue") then
						sv.Value = sVal
					end
				end
			end

			-- 3b. Restore BodyColors & BasePart Colors
			if default_avatar_state.body_colors then
				local bc = c:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", c)
				for prop, col in pairs(default_avatar_state.body_colors) do
					pcall(function() bc[prop] = col end)
				end
				local partColorMap = {
					Head = bc.HeadColor3,
					UpperTorso = bc.TorsoColor3, LowerTorso = bc.TorsoColor3, Torso = bc.TorsoColor3,
					LeftUpperArm = bc.LeftArmColor3, LeftLowerArm = bc.LeftArmColor3, LeftHand = bc.LeftArmColor3, ["Left Arm"] = bc.LeftArmColor3,
					RightUpperArm = bc.RightArmColor3, RightLowerArm = bc.RightArmColor3, RightHand = bc.RightArmColor3, ["Right Arm"] = bc.RightArmColor3,
					LeftUpperLeg = bc.LeftLegColor3, LeftLowerLeg = bc.LeftLegColor3, LeftFoot = bc.LeftLegColor3, ["Left Leg"] = bc.LeftLegColor3,
					RightUpperLeg = bc.RightLegColor3, RightLowerLeg = bc.RightLegColor3, RightFoot = bc.RightLegColor3, ["Right Leg"] = bc.RightLegColor3,
				}
				for pName, col3 in pairs(partColorMap) do
					local bp = c:FindFirstChild(pName)
					if bp and bp:IsA("BasePart") and col3 then
						pcall(function() bp.Color = col3 end)
					end
				end
			end

			-- 3c. Restore Classic Clothing (Shirt, Pants, ShirtGraphic)
			if default_avatar_state.shirt_template then
				local s = Instance.new("Shirt")
				s.Name = "Shirt"
				s.ShirtTemplate = default_avatar_state.shirt_template
				s.Parent = c
			end
			if default_avatar_state.pants_template then
				local p = Instance.new("Pants")
				p.Name = "Pants"
				p.PantsTemplate = default_avatar_state.pants_template
				p.Parent = c
			end
			if default_avatar_state.tshirt_graphic then
				local tg = Instance.new("ShirtGraphic")
				tg.Name = "Shirt Graphic"
				tg.Graphic = default_avatar_state.tshirt_graphic
				tg.Parent = c
			end

			-- 3d. Restore Head & Face Decal (R15 MeshPart or R6 SpecialMesh)
			if head then
				head.Transparency = default_avatar_state.head_transparency or 0
				if default_avatar_state.head_size then
					head.Size = default_avatar_state.head_size
				end
				if default_avatar_state.head_orig_size then
					local origH = head:FindFirstChild("OriginalSize")
					if origH and origH:IsA("Vector3Value") then
						origH.Value = default_avatar_state.head_orig_size
					end
				end
				if default_avatar_state.head_attachments then
					for attName, cf in pairs(default_avatar_state.head_attachments) do
						local origP = default_avatar_state.head_attachment_origins and default_avatar_state.head_attachment_origins[attName]
						setRigAttachment(head, attName, cf, origP or cf.Position)
					end
				end
				if head:IsA("MeshPart") then
					if default_avatar_state.head_mesh_part_clone then
						pcall(function()
							head:ApplyMesh(default_avatar_state.head_mesh_part_clone)
						end)
					end
					if default_avatar_state.head_mesh_id and default_avatar_state.head_mesh_id ~= "" then
						head.MeshId = default_avatar_state.head_mesh_id
					end
					head.TextureID = default_avatar_state.head_texture_id or ""
				else
					local sm = head:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", head)
					sm.MeshType = default_avatar_state.head_mesh_type or Enum.MeshType.Head
					sm.MeshId = default_avatar_state.head_mesh_id or ""
					sm.TextureId = default_avatar_state.head_texture_id or ""
					if default_avatar_state.head_mesh_scale then
						sm.Scale = default_avatar_state.head_mesh_scale
					end
				end

				-- Dọn các instance của custom outfit cũ trên Head
				for _, ch in ipairs(head:GetChildren()) do
					if ch:IsA("Decal") or ch:IsA("Texture") or ch:IsA("SurfaceAppearance") or ch:IsA("FaceControls") or ch:IsA("WrapTarget") then
						safe_destroy_item(ch)
					end
				end

				-- Khôi phục lại SurfaceAppearance, FaceControls, WrapTarget gốc của Head
				if default_avatar_state.head_extra_instances then
					for _, savedExtra in ipairs(default_avatar_state.head_extra_instances) do
						pcall(function()
							savedExtra:Clone().Parent = head
						end)
					end
				end

				-- Khôi phục lại Face Decal gốc (nếu có)
				if default_avatar_state.has_face_decal then
					local faceTex = default_avatar_state.face_texture
					if faceTex and faceTex ~= "" then
						local f = Instance.new("Decal")
						f.Name = default_avatar_state.face_name or "face"
						f.Texture = faceTex
						f.Transparency = (default_avatar_state.face_transparency ~= nil and default_avatar_state.face_transparency < 1 and default_avatar_state.face_transparency) or 0
						f.Color3 = default_avatar_state.face_color3 or Color3.new(1, 1, 1)
						f.Parent = head
					end
				end
			end

			-- 3e. Restore R15 Limbs & R6 Limbs / CharacterMeshes (KÈM THEO WRAPTARGET GỐC)
			if default_avatar_state.limbs then
				for partName, defLimb in pairs(default_avatar_state.limbs) do
					local charPart = c:FindFirstChild(partName)
					if charPart and defLimb then
						if charPart:IsA("MeshPart") then
							if defLimb.meshClone then
								pcall(function() charPart:ApplyMesh(defLimb.meshClone) end)
							end
							charPart.MeshId = defLimb.meshId or ""
							charPart.TextureID = defLimb.textureId or ""
						end
						if defLimb.size then
							charPart.Size = defLimb.size
						end
						if defLimb.origSize then
							local orig = charPart:FindFirstChild("OriginalSize")
							if orig and orig:IsA("Vector3Value") then
								orig.Value = defLimb.origSize
							end
						end
						-- [FIX QUAN TRỌNG]: Khôi phục lại đúng WrapTarget gốc của từng bộ phận cơ thể
						if defLimb.wrapTargetClone then
							pcall(function()
								local oldWt = charPart:FindFirstChildOfClass("WrapTarget")
								if oldWt then safe_destroy_item(oldWt) end
								defLimb.wrapTargetClone:Clone().Parent = charPart
							end)
						end
						if defLimb.attachments then
							for attName, cf in pairs(defLimb.attachments) do
								local origP = defLimb.attachmentOrigins and defLimb.attachmentOrigins[attName]
								setRigAttachment(charPart, attName, cf, origP or cf.Position)
							end
						end
						charPart.Transparency = defLimb.transparency or 0
					end
				end
			end

			if default_avatar_state.r6_character_meshes then
				for _, savedCm in ipairs(default_avatar_state.r6_character_meshes) do
					pcall(function()
						savedCm:Clone().Parent = c
					end)
				end
			end

			-- 3f. Restore Original Cloned Accessories
			if default_avatar_state.accessories then
				for _, savedAcc in ipairs(default_avatar_state.accessories) do
					pcall(function()
						local clonedAcc = savedAcc:Clone()
						if clonedAcc and weld_accessory_to_char then
							weld_accessory_to_char(clonedAcc, c, head, nil, nil)
						elseif clonedAcc then
							clonedAcc.Parent = c
						end
					end)
				end
			end

			-- 3g. Restore exact original Motor6D C0 & C1
			if default_avatar_state.motors then
				for _, m in ipairs(c:GetDescendants()) do
					if m:IsA("Motor6D") and m.Parent then
						local savedM = default_avatar_state.motors[m.Parent.Name .. "." .. m.Name]
						if savedM then
							m.C0 = savedM.C0
							m.C1 = savedM.C1
						end
					end
				end
			end
		else
			local ok, orig = pcall(function()
				return game.Players:GetHumanoidDescriptionFromUserId(LocalPlayer.UserId)
			end)
			if ok and orig then
				pcall(function() humanoid:ApplyDescription(orig) end)
			end
		end

		-- 4. Restore HipHeight + Restart Default Idle Animation
		if default_avatar_state and default_avatar_state.hip_height then
			humanoid.HipHeight = default_avatar_state.hip_height
		end
		humanoid:ChangeState(Enum.HumanoidStateType.Landed)

		local animateScript = char:FindFirstChild("Animate")
		if animateScript then
			animateScript.Disabled = false
		end
	end

	default_avatar_state = {
		captured = false,
		char_ref = nil,
		is_r6 = false,
		head_is_meshpart = true,
		head_mesh_id = "rbxasset://avatar/heads/head.mesh",
		head_texture_id = "",
		head_mesh_type = nil,
		head_mesh_part_clone = nil,
		head_transparency = 0,
		head_size = nil,
		head_orig_size = nil,
		head_mesh_scale = nil,
		head_attachments = nil,
		head_attachment_origins = nil,
		head_extra_instances = nil,
		has_face_decal = true,
		face_name = "face",
		face_texture = "rbxasset://textures/face.png",
		face_transparency = 0,
		face_color3 = Color3.new(1, 1, 1),
		hip_height = nil,
		scales = nil,
		body_colors = nil,
		shirt_template = nil,
		pants_template = nil,
		tshirt_graphic = nil,
		accessories = nil,
		limbs = nil,
		r6_character_meshes = nil,
		motors = nil,
		animations = {
			idle = {
				{ name = "Animation1", id = "http://www.roblox.com/asset/?id=507766388" },
				{ name = "Animation2", id = "http://www.roblox.com/asset/?id=507766666" }
			},
			walk = {
				{ name = "WalkAnim", id = "http://www.roblox.com/asset/?id=913402848" }
			},
			run = {
				{ name = "RunAnim", id = "http://www.roblox.com/asset/?id=913376220" }
			},
			jump = {
				{ name = "JumpAnim", id = "http://www.roblox.com/asset/?id=507765000" }
			},
			fall = {
				{ name = "FallAnim", id = "http://www.roblox.com/asset/?id=507767968" }
			},
			climb = {
				{ name = "ClimbAnim", id = "http://www.roblox.com/asset/?id=507765644" }
			},
			swim = {
				{ name = "Swim", id = "http://www.roblox.com/asset/?id=913384386" }
			},
		}
	}

	snapshot_default_avatar = function(char)
		if not char then return end
		if default_avatar_state.captured and default_avatar_state.char_ref == char then
			return
		end

		default_avatar_state.is_r6 = is_r6_character(char)

		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then
			default_avatar_state.hip_height = humanoid.HipHeight
			default_avatar_state.scales = {}
			local scaleNames = {
				"BodyHeightScale", "BodyWidthScale", "BodyDepthScale",
				"HeadScale", "BodyTypeScale", "BodyProportionScale"
			}
			for _, sName in ipairs(scaleNames) do
				local sv = humanoid:FindFirstChild(sName)
				if sv and sv:IsA("NumberValue") then
					default_avatar_state.scales[sName] = sv.Value
				end
			end
		end

		-- 1. Snapshot BodyColors
		local bc = char:FindFirstChildOfClass("BodyColors")
		if bc then
			default_avatar_state.body_colors = {
				HeadColor3 = bc.HeadColor3,
				TorsoColor3 = bc.TorsoColor3,
				LeftArmColor3 = bc.LeftArmColor3,
				RightArmColor3 = bc.RightArmColor3,
				LeftLegColor3 = bc.LeftLegColor3,
				RightLegColor3 = bc.RightLegColor3,
			}
		end

		-- 2. Snapshot Clothing
		local shirt = char:FindFirstChildOfClass("Shirt")
		default_avatar_state.shirt_template = (shirt and shirt.ShirtTemplate ~= "" and shirt.ShirtTemplate) or nil

		local pants = char:FindFirstChildOfClass("Pants")
		default_avatar_state.pants_template = (pants and pants.PantsTemplate ~= "" and pants.PantsTemplate) or nil

		local tshirt = char:FindFirstChildOfClass("ShirtGraphic")
		default_avatar_state.tshirt_graphic = (tshirt and tshirt.Graphic ~= "" and tshirt.Graphic) or nil

		-- 3. Snapshot Original Accessories & R6 CharacterMeshes
		if default_avatar_state.accessories then
			for _, oldAcc in ipairs(default_avatar_state.accessories) do
				safe_destroy_item(oldAcc)
			end
		end
		default_avatar_state.accessories = {}

		if default_avatar_state.r6_character_meshes then
			for _, oldCm in ipairs(default_avatar_state.r6_character_meshes) do
				safe_destroy_item(oldCm)
			end
		end
		default_avatar_state.r6_character_meshes = {}

		for _, item in ipairs(char:GetChildren()) do
			if item:IsA("Accessory") then
				pcall(function()
					item.Archivable = true
					local clonedAcc = item:Clone()
					if clonedAcc then
						table.insert(default_avatar_state.accessories, clonedAcc)
					end
				end)
			elseif item:IsA("CharacterMesh") then
				pcall(function()
					item.Archivable = true
					local clonedCm = item:Clone()
					if clonedCm then
						table.insert(default_avatar_state.r6_character_meshes, clonedCm)
					end
				end)
			end
		end

		-- 4. Snapshot Head & Face Decal (Supports both R15 MeshPart and R6 Part+SpecialMesh)
		local head = char:FindFirstChild("Head")
		if head then
			default_avatar_state.head_transparency = head.Transparency
			default_avatar_state.head_size = head.Size
			local origH = head:FindFirstChild("OriginalSize")
			default_avatar_state.head_orig_size = (origH and origH:IsA("Vector3Value") and origH.Value) or head.Size

			local hAtts = {}
			local hAttOrigins = {}
			for _, a in ipairs(head:GetChildren()) do
				if a:IsA("Attachment") then
					hAtts[a.Name] = a.CFrame
					local op = a:FindFirstChild("OriginalPosition")
					hAttOrigins[a.Name] = (op and op:IsA("Vector3Value") and op.Value) or a.CFrame.Position
				end
			end
			default_avatar_state.head_attachments = hAtts
			default_avatar_state.head_attachment_origins = hAttOrigins

			-- Lưu bản sao của FaceControls, SurfaceAppearance, WrapTarget trên Head (KHÔNG XÓA CHÚNG!)
			if default_avatar_state.head_extra_instances then
				for _, oldInst in ipairs(default_avatar_state.head_extra_instances) do
					safe_destroy_item(oldInst)
				end
			end
			default_avatar_state.head_extra_instances = {}
			for _, ch in ipairs(head:GetChildren()) do
				if ch:IsA("FaceControls") or ch:IsA("SurfaceAppearance") or ch:IsA("WrapTarget") then
					pcall(function()
						ch.Archivable = true
						local clonedExtra = ch:Clone()
						if clonedExtra then
							table.insert(default_avatar_state.head_extra_instances, clonedExtra)
						end
					end)
				end
			end

			if head:IsA("MeshPart") then
				default_avatar_state.head_is_meshpart = true
				default_avatar_state.head_mesh_id = head.MeshId
				default_avatar_state.head_texture_id = head.TextureID
				pcall(function()
					if default_avatar_state.head_mesh_part_clone then
						safe_destroy_item(default_avatar_state.head_mesh_part_clone)
					end
					head.Archivable = true
					local cl = head:Clone()
					if cl then
						default_avatar_state.head_mesh_part_clone = cl
					end
				end)
			else
				default_avatar_state.head_is_meshpart = false
				local sm = head:FindFirstChildOfClass("SpecialMesh")
				if sm then
					default_avatar_state.head_mesh_type = sm.MeshType
					default_avatar_state.head_mesh_id = sm.MeshId
					default_avatar_state.head_texture_id = sm.TextureId
					default_avatar_state.head_mesh_scale = sm.Scale
				end
			end

			local f = head:FindFirstChild("face") or head:FindFirstChild("Face") or head:FindFirstChildOfClass("Decal")
			if f and f:IsA("Decal") and f.Texture ~= "" then
				default_avatar_state.has_face_decal = true
				default_avatar_state.face_name = f.Name
				default_avatar_state.face_texture = f.Texture
				default_avatar_state.face_transparency = f.Transparency
				default_avatar_state.face_color3 = f.Color3
			else
				default_avatar_state.has_face_decal = false
				default_avatar_state.face_texture = nil
			end
		end

		-- 5. Snapshot All Limbs (14 R15 MeshParts AND 5 R6 BaseParts + Lưu trữ WrapTarget)
		local limbNames = {
			"UpperTorso", "LowerTorso", "LeftUpperArm", "LeftLowerArm", "LeftHand",
			"RightUpperArm", "RightLowerArm", "RightHand",
			"LeftUpperLeg", "LeftLowerLeg", "LeftFoot",
			"RightUpperLeg", "RightLowerLeg", "RightFoot",
			"Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg"
		}
		if default_avatar_state.limbs then
			for _, oldLimb in pairs(default_avatar_state.limbs) do
				if oldLimb and oldLimb.meshClone then
					safe_destroy_item(oldLimb.meshClone)
				end
				if oldLimb and oldLimb.wrapTargetClone then
					safe_destroy_item(oldLimb.wrapTargetClone)
				end
			end
		end
		default_avatar_state.limbs = {}
		for _, name in ipairs(limbNames) do
			local p = char:FindFirstChild(name)
			if p and p:IsA("BasePart") then
				local atts = {}
				local attOrigins = {}
				for _, a in ipairs(p:GetChildren()) do
					if a:IsA("Attachment") then
						atts[a.Name] = a.CFrame
						local op = a:FindFirstChild("OriginalPosition")
						attOrigins[a.Name] = (op and op:IsA("Vector3Value") and op.Value) or a.CFrame.Position
					end
				end
				local origS = p:FindFirstChild("OriginalSize")
				local meshClone = nil
				local wrapTargetClone = nil
				if p:IsA("MeshPart") then
					pcall(function()
						p.Archivable = true
						meshClone = p:Clone()
					end)
					local wt = p:FindFirstChildOfClass("WrapTarget")
					if wt then
						pcall(function()
							wt.Archivable = true
							wrapTargetClone = wt:Clone()
						end)
					end
				end
				default_avatar_state.limbs[name] = {
					meshId = p:IsA("MeshPart") and p.MeshId or "",
					textureId = p:IsA("MeshPart") and p.TextureID or "",
					meshClone = meshClone,
					wrapTargetClone = wrapTargetClone, -- [FIX]: Lưu bản sao WrapTarget gốc
					size = p.Size,
					origSize = (origS and origS:IsA("Vector3Value") and origS.Value) or p.Size,
					transparency = p.Transparency,
					attachments = atts,
					attachmentOrigins = attOrigins,
				}
			end
		end

		-- 6. Snapshot All Motor6D C0 & C1 (Both R15 and R6)
		default_avatar_state.motors = {}
		for _, m in ipairs(char:GetDescendants()) do
			if m:IsA("Motor6D") and m.Parent then
				default_avatar_state.motors[m.Parent.Name .. "." .. m.Name] = {
					C0 = m.C0,
					C1 = m.C1,
					Part0 = m.Part0,
					Part1 = m.Part1,
				}
			end
		end

		-- 7. Snapshot Default Animations
		local animate = char:FindFirstChild("Animate")
		if animate then
			for slotName, _ in pairs(default_avatar_state.animations) do
				local slot = animate:FindFirstChild(slotName)
				if slot then
					local list = {}
					for _, a in ipairs(slot:GetChildren()) do
						if a:IsA("Animation") and a.AnimationId ~= "" then
							table.insert(list, { name = a.Name, id = a.AnimationId })
						end
					end
					if #list > 0 then
						default_avatar_state.animations[slotName] = list
					end
				end
			end
		end

		default_avatar_state.char_ref = char
		default_avatar_state.captured = true
	end

	-- [FIX MẤT FACE KHI EXECUTE]: Chỉ gọi snapshot_default_avatar để lưu trạng thái, TUYỆT ĐỐI KHÔNG XÓA INSTANCE TRÊN HEAD!
	if LocalPlayer and LocalPlayer.Character then
		pcall(function()
			snapshot_default_avatar(LocalPlayer.Character)
		end)
	end

	setRigAttachment = function(part, attName, cf, origPosVec)
		if not part or not attName or not cf then return end
		local a = part:FindFirstChild(attName)
		if not a then
			a = Instance.new("Attachment")
			a.Name = attName
			a.Parent = part
		end
		a.CFrame = cf
		local op = a:FindFirstChild("OriginalPosition")
		if not op then
			op = Instance.new("Vector3Value")
			op.Name = "OriginalPosition"
			op.Parent = a
		end
		op.Value = origPosVec or cf.Position
	end

	-- Complete R15 Motor6D -> RigAttachment Mapping Table
	local MOTOR_TO_RIG_ATTACHMENT = {
		Root          = "RootRigAttachment",
		Waist         = "WaistRigAttachment",
		Neck          = "NeckRigAttachment",
		LeftShoulder  = "LeftShoulderRigAttachment",
		LeftElbow     = "LeftElbowRigAttachment",
		LeftWrist     = "LeftWristRigAttachment",
		RightShoulder = "RightShoulderRigAttachment",
		RightElbow    = "RightElbowRigAttachment",
		RightWrist    = "RightWristRigAttachment",
		LeftHip       = "LeftHipRigAttachment",
		LeftKnee      = "LeftKneeRigAttachment",
		LeftAnkle     = "LeftAnkleRigAttachment",
		RightHip      = "RightHipRigAttachment",
		RightKnee     = "RightKneeRigAttachment",
		RightAnkle    = "RightAnkleRigAttachment",
	}

	-- Seamless Joint Alignment Engine (Eliminates segmented/detached arms & hip/leg gaps on R15 and R6)
	align_joints = function(character, source_char)
		if not character then return end

		-- R6 Rig Handling: Preserve standard R6 Motor6Ds (scaled by BodySystemState.Scales if active) or copy from R6 source_char
		if is_r6_character(character) then
			local srcIsR6 = source_char and is_r6_character(source_char)
			local sc = BodySystemState and BodySystemState.Scales
			local hS = (sc and tonumber(sc.Height)) or 1
			local wS = (sc and tonumber(sc.Width)) or 1
			local dS = (sc and tonumber(sc.Depth)) or 1
			local hdS = (sc and tonumber(sc.Head)) or 1
			for _, motor in ipairs(character:GetDescendants()) do
				if motor:IsA("Motor6D") and motor.Parent then
					if srcIsR6 then
						local srcParent = source_char:FindFirstChild(motor.Parent.Name)
						local srcMotor = srcParent and srcParent:FindFirstChild(motor.Name)
						if srcMotor and srcMotor:IsA("Motor6D") then
							motor.C0 = srcMotor.C0
							motor.C1 = srcMotor.C1
						end
					elseif default_avatar_state.motors then
						local savedM = default_avatar_state.motors[motor.Parent.Name .. "." .. motor.Name]
						if savedM then
							local p0 = savedM.C0.Position
							local p1 = savedM.C1.Position
							local s0x, s0y, s0z = wS, hS, dS
							if motor.Part0 and motor.Part0.Name == "Head" then s0x, s0y, s0z = hdS, hdS, hdS end
							local s1x, s1y, s1z = wS, hS, dS
							if motor.Part1 and motor.Part1.Name == "Head" then s1x, s1y, s1z = hdS, hdS, hdS end
							motor.C0 = (savedM.C0 - p0) + Vector3.new(p0.X * s0x, p0.Y * s0y, p0.Z * s0z)
							motor.C1 = (savedM.C1 - p1) + Vector3.new(p1.X * s1x, p1.Y * s1y, p1.Z * s1z)
						end
					end
				end
			end
			return
		end

		-- R15 Rig Handling
		local srcIsR15 = source_char and not is_r6_character(source_char)
		local sc = BodySystemState and BodySystemState.Scales
		local hasCustomScale = sc and (
			math.abs((tonumber(sc.Height) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Width) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Depth) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Head) or 1) - 1) > 0.001
		)
		local isCustomActive = (flags and flags["custom_character"] and active_custom_desc ~= nil) or srcIsR15 or hasCustomScale

		if not isCustomActive then
			if default_avatar_state and default_avatar_state.motors then
				for _, motor in ipairs(character:GetDescendants()) do
					if motor:IsA("Motor6D") and motor.Parent then
						local savedM = default_avatar_state.motors[motor.Parent.Name .. "." .. motor.Name]
						if savedM then
							motor.C0 = savedM.C0
							motor.C1 = savedM.C1
						end
					end
				end
			end
			return
		end

		for _, motor in ipairs(character:GetDescendants()) do
			if motor:IsA("Motor6D") and motor.Part0 and motor.Part1 then
				local attName = MOTOR_TO_RIG_ATTACHMENT[motor.Name] or (motor.Name .. "RigAttachment")
				local att0 = motor.Part0:FindFirstChild(attName)
				local att1 = motor.Part1:FindFirstChild(attName)

				-- 1. If copying directly from an R15 character in Workspace, copy exact Motor6D C0 & C1
				local srcMotor = nil
				if srcIsR15 and motor.Parent then
					local srcParentPart = source_char:FindFirstChild(motor.Parent.Name)
					if srcParentPart then
						srcMotor = srcParentPart:FindFirstChild(motor.Name)
					end
				end

				if srcMotor and srcMotor:IsA("Motor6D") then
					motor.C0 = srcMotor.C0
					motor.C1 = srcMotor.C1
					if att0 then setRigAttachment(motor.Part0, attName, srcMotor.C0, srcMotor.C0.Position) end
					if att1 then setRigAttachment(motor.Part1, attName, srcMotor.C1, srcMotor.C1.Position) end
				elseif att0 and att1 then
					motor.C0 = att0.CFrame
					motor.C1 = att1.CFrame
				elseif default_avatar_state.motors and motor.Parent and default_avatar_state.motors[motor.Parent.Name .. "." .. motor.Name] then
					local savedM = default_avatar_state.motors[motor.Parent.Name .. "." .. motor.Name]
					motor.C0 = savedM.C0
					motor.C1 = savedM.C1
				else
					-- Standard R15 joint fallback to prevent limb detachment on custom mod packages
					local p0Size = motor.Part0.Size
					local p1Size = motor.Part1.Size
					if motor.Name:find("Shoulder") then
						local sign = motor.Name:find("Left") and -1 or 1
						motor.C0 = CFrame.new(sign * (p0Size.X * 0.5), p0Size.Y * 0.25, 0)
						motor.C1 = CFrame.new(0, p1Size.Y * 0.5, 0)
					elseif motor.Name:find("Elbow") or motor.Name:find("Wrist") then
						motor.C0 = CFrame.new(0, -p0Size.Y * 0.5, 0)
						motor.C1 = CFrame.new(0, p1Size.Y * 0.5, 0)
					elseif motor.Name:find("Hip") then
						local sign = motor.Name:find("Left") and -1 or 1
						motor.C0 = CFrame.new(sign * (p0Size.X * 0.25), -p0Size.Y * 0.5, 0)
						motor.C1 = CFrame.new(0, p1Size.Y * 0.5, 0)
					elseif motor.Name:find("Knee") or motor.Name:find("Ankle") then
						motor.C0 = CFrame.new(0, -p0Size.Y * 0.5, 0)
						motor.C1 = CFrame.new(0, p1Size.Y * 0.5, 0)
					elseif motor.Name == "Neck" then
						motor.C0 = CFrame.new(0, p0Size.Y * 0.5, 0)
						motor.C1 = CFrame.new(0, -p1Size.Y * 0.5, 0)
					elseif motor.Name == "Waist" then
						motor.C0 = CFrame.new(0, p0Size.Y * 0.5, 0)
						motor.C1 = CFrame.new(0, -p1Size.Y * 0.5, 0)
					end
				end
			end
		end
	end

	apply_v2uni_korblox = function(target_char)
		local c = target_char or (LocalPlayer and LocalPlayer.Character)
		if not c then return end
		local right_upper_leg = c:FindFirstChild("RightUpperLeg")
		local right_lower_leg = c:FindFirstChild("RightLowerLeg")
		local right_foot = c:FindFirstChild("RightFoot")
		local left_upper_leg = c:FindFirstChild("LeftUpperLeg")
		local left_lower_leg = c:FindFirstChild("LeftLowerLeg")
		local left_foot = c:FindFirstChild("LeftFoot")

		if not right_upper_leg or not right_lower_leg or not right_foot then
			local r6_rl = c:FindFirstChild("Right Leg")
			if r6_rl then
				for _, ch in ipairs(c:GetChildren()) do
					if ch:IsA("CharacterMesh") and ch.BodyPart == Enum.BodyPart.RightLeg and ch.Name ~= "KorbloxCharacterMesh" then
						safe_destroy_item(ch)
					end
				end
				local cm = c:FindFirstChild("KorbloxCharacterMesh") or Instance.new("CharacterMesh")
				cm.Name = "KorbloxCharacterMesh"
				cm.BodyPart = Enum.BodyPart.RightLeg
				cm.MeshId = 101851696
				cm.OverlayTextureId = 902843398
				cm.Parent = c
			end
			return
		end

		-- Snapshot pre-Korblox right leg state if not already captured
		if not pre_korblox_leg_state then
			local function snap_leg(part)
				local atts = {}
				for _, a in ipairs(part:GetChildren()) do
					if a:IsA("Attachment") then atts[a.Name] = a.CFrame end
				end
				local origS = part:FindFirstChild("OriginalSize")
				return {
					meshId = part.MeshId,
					textureId = part.TextureID,
					size = part.Size,
					origSize = (origS and origS:IsA("Vector3Value") and origS.Value) or part.Size,
					transparency = part.Transparency,
					attachments = atts,
				}
			end
			pre_korblox_leg_state = {
				RightUpperLeg = snap_leg(right_upper_leg),
				RightLowerLeg = snap_leg(right_lower_leg),
				RightFoot = snap_leg(right_foot),
			}
		end

		right_upper_leg.TextureID = "rbxassetid://902843398"
		right_upper_leg.MeshId = "rbxassetid://9598310133"
		right_upper_leg.Transparency = 0
		right_upper_leg.CanCollide = false

		right_lower_leg.MeshId = "rbxassetid://9598310138"
		right_lower_leg.TextureID = "rbxassetid://902843398"
		right_lower_leg.Transparency = 1
		right_lower_leg.CanCollide = false

		right_foot.MeshId = "rbxassetid://9598310128"
		right_foot.TextureID = "rbxassetid://902843398"
		right_foot.Transparency = 1
		right_foot.CanCollide = false

		local base_rul_x, base_rul_y, base_rul_z = 0.314232, 0.862200, 0.390550
		local base_rll_x, base_rll_y, base_rll_z = 0.350067, 0.596516, 0.299322
		local base_rf_x,  base_rf_y,  base_rf_z  = 0.263557, 0.263558, 0.263558

		local total_left_leg_h = 2.716
		if left_upper_leg and left_lower_leg and left_foot then
			total_left_leg_h = left_upper_leg.Size.Y + left_lower_leg.Size.Y + left_foot.Size.Y
		elseif left_upper_leg then
			total_left_leg_h = left_upper_leg.Size.Y * 2.2
		end

		local scaleFactor = math.clamp(total_left_leg_h / 2.716, 0.78, 0.96)

		right_upper_leg.Size = Vector3.new(base_rul_x * scaleFactor, base_rul_y * scaleFactor, base_rul_z * scaleFactor)
		right_lower_leg.Size = Vector3.new(base_rll_x * scaleFactor, base_rll_y * scaleFactor, base_rll_z * scaleFactor)
		right_foot.Size = Vector3.new(base_rf_x * scaleFactor, base_rf_y * scaleFactor, base_rf_z * scaleFactor)

		local origRul = right_upper_leg:FindFirstChild("OriginalSize")
		if origRul and origRul:IsA("Vector3Value") then origRul.Value = right_upper_leg.Size end
		local origRll = right_lower_leg:FindFirstChild("OriginalSize")
		if origRll and origRll:IsA("Vector3Value") then origRll.Value = right_lower_leg.Size end
		local origRf = right_foot:FindFirstChild("OriginalSize")
		if origRf and origRf:IsA("Vector3Value") then origRf.Value = right_foot.Size end

		setRigAttachment(right_upper_leg, "RightHipRigAttachment", CFrame.new(0.018765986 * scaleFactor, 0.241751954 * scaleFactor, 0.0299788769 * scaleFactor))
		setRigAttachment(right_upper_leg, "RightKneeRigAttachment", CFrame.new(0.116765976 * scaleFactor, -0.703246176 * scaleFactor, -0.107915573 * scaleFactor))

		setRigAttachment(right_lower_leg, "RightKneeRigAttachment", CFrame.new(0.0102564692 * scaleFactor, 0.264691859 * scaleFactor, -0.0670935661 * scaleFactor))
		setRigAttachment(right_lower_leg, "RightAnkleRigAttachment", CFrame.new(0.0102564692 * scaleFactor, -0.66163975 * scaleFactor, 0.059778627 * scaleFactor))

		setRigAttachment(right_foot, "RightAnkleRigAttachment", CFrame.new(5.96046448e-08 * scaleFactor, 0, -1.92848966e-05 * scaleFactor))
		setRigAttachment(right_foot, "RightFootAttachment", CFrame.new(5.96046448e-08 * scaleFactor, -0.251945049 * scaleFactor, -0.000109526329 * scaleFactor))

		local rightLegMotors = { "RightHip", "RightKnee", "RightAnkle" }
		for _, mName in ipairs(rightLegMotors) do
			for _, m in ipairs(c:GetDescendants()) do
				if m:IsA("Motor6D") and m.Name == mName and m.Part0 and m.Part1 then
					local attName = MOTOR_TO_RIG_ATTACHMENT[m.Name] or (m.Name .. "RigAttachment")
					local a0 = m.Part0:FindFirstChild(attName)
					local a1 = m.Part1:FindFirstChild(attName)
					if a0 and a1 then
						m.C0 = a0.CFrame
						m.C1 = a1.CFrame
					end
				end
			end
		end

		for _, acc in ipairs(c:GetChildren()) do
			if acc:IsA("Accessory") then
				local handle = acc:FindFirstChild("Handle")
				if handle then
					local att = handle:FindFirstChild("RightFootAttachment") or handle:FindFirstChild("RightAnkleRigAttachment")
					if att then
						hidden_right_foot_accs[handle] = handle.Transparency
						handle.Transparency = 1
						for _, ch in ipairs(handle:GetDescendants()) do
							if ch:IsA("BasePart") or ch:IsA("Decal") then
								hidden_right_foot_accs[ch] = ch.Transparency
								ch.Transparency = 1
							end
						end
					end
				end
			end
		end

		local hum = c:FindFirstChildOfClass("Humanoid")
		local hrp_obj = c:FindFirstChild("HumanoidRootPart")
		local lFoot_obj = c:FindFirstChild("LeftFoot")
		if hum and hrp_obj and lFoot_obj then
			local hrpBottomY = hrp_obj.Position.Y - (hrp_obj.Size.Y * 0.5)
			local footBottomY = lFoot_obj.Position.Y - (lFoot_obj.Size.Y * 0.5)
			local calcHip = hrpBottomY - footBottomY
			if calcHip >= 1.5 and calcHip <= 2.4 then
				hum.HipHeight = calcHip
			end
			hum:ChangeState(Enum.HumanoidStateType.Landed)
		end
	end

	revert_v2uni_korblox = function(target_char)
		local c = target_char or (LocalPlayer and LocalPlayer.Character)
		if not c then return end
		local cm = c:FindFirstChild("KorbloxCharacterMesh")
		if not pre_korblox_leg_state and not cm and not (flags and flags["misc_korblox"]) then
			return
		end
		if cm then safe_destroy_item(cm) end

		local legParts = { "RightUpperLeg", "RightLowerLeg", "RightFoot" }
		for _, partName in ipairs(legParts) do
			local charPart = c:FindFirstChild(partName)
			local savedLimb = (pre_korblox_leg_state and pre_korblox_leg_state[partName])
				or (default_avatar_state and default_avatar_state.limbs and default_avatar_state.limbs[partName])
			if charPart and charPart:IsA("MeshPart") and savedLimb then
				if savedLimb.meshClone then
					pcall(function() charPart:ApplyMesh(savedLimb.meshClone) end)
				end
				charPart.MeshId = savedLimb.meshId or ""
				charPart.TextureID = savedLimb.textureId or ""
				if savedLimb.size then
					charPart.Size = savedLimb.size
				end
				if savedLimb.origSize then
					local orig = charPart:FindFirstChild("OriginalSize")
					if orig and orig:IsA("Vector3Value") then
						orig.Value = savedLimb.origSize
					end
				end
				if savedLimb.attachments then
					for attName, cf in pairs(savedLimb.attachments) do
						local origP = (savedLimb.attachmentOrigins and savedLimb.attachmentOrigins[attName]) or cf.Position
						setRigAttachment(charPart, attName, cf, origP)
					end
				end
				charPart.Transparency = savedLimb.transparency or 0
			end
		end
		pre_korblox_leg_state = nil

		for inst, oldTrans in pairs(hidden_right_foot_accs) do
			if inst and inst.Parent then
				pcall(function() inst.Transparency = (oldTrans ~= 1 and oldTrans) or 0 end)
			end
		end
		hidden_right_foot_accs = {}

		local rightLegMotors = { "RightHip", "RightKnee", "RightAnkle" }
		for _, mName in ipairs(rightLegMotors) do
			for _, m in ipairs(c:GetDescendants()) do
				if m:IsA("Motor6D") and m.Name == mName and m.Part0 and m.Part1 then
					if default_avatar_state and default_avatar_state.motors and m.Parent then
						local savedM = default_avatar_state.motors[m.Parent.Name .. "." .. m.Name]
						if savedM then
							m.C0 = savedM.C0
							m.C1 = savedM.C1
						end
					else
						local attName = MOTOR_TO_RIG_ATTACHMENT[m.Name] or (m.Name .. "RigAttachment")
						local a0 = m.Part0:FindFirstChild(attName)
						local a1 = m.Part1:FindFirstChild(attName)
						if a0 and a1 then
							m.C0 = a0.CFrame
							m.C1 = a1.CFrame
						end
					end
				end
			end
		end
	end

	active_action_tracks = {}
	do
	-- [1] BANG ANH XA TUONG THICH R6 <-> R15 & DEFAULT PART (DUNG CHO AVATAR COPIER & WELDING)
	local R15_TO_R6_PART_MAP = {
		["UpperTorso"] = "Torso",
		["LowerTorso"] = "Torso",
		["LeftUpperArm"] = "Left Arm",
		["LeftLowerArm"] = "Left Arm",
		["LeftHand"] = "Left Arm",
		["RightUpperArm"] = "Right Arm",
		["RightLowerArm"] = "Right Arm",
		["RightHand"] = "Right Arm",
		["LeftUpperLeg"] = "Left Leg",
		["LeftLowerLeg"] = "Left Leg",
		["LeftFoot"] = "Left Leg",
		["RightUpperLeg"] = "Right Leg",
		["RightLowerLeg"] = "Right Leg",
		["RightFoot"] = "Right Leg",
	}

	local R6_TO_R15_PART_MAP = {
		["Torso"] = "UpperTorso",
		["Left Arm"] = "LeftUpperArm",
		["Right Arm"] = "RightUpperArm",
		["Left Leg"] = "LeftUpperLeg",
		["Right Leg"] = "RightUpperLeg",
	}

	-- R15 Attachment Name -> R6 Part & CFrame Offset Table (When R6 character lacks R15-only attachments)
	local ATTACHMENT_TO_R6_FALLBACK = {
		HatAttachment            = { part = "Head",      cf = CFrame.new(0, 0.6, 0) },
		HairAttachment           = { part = "Head",      cf = CFrame.new(0, 0.6, 0) },
		FaceFrontAttachment      = { part = "Head",      cf = CFrame.new(0, 0, -0.6) },
		FaceCenterAttachment     = { part = "Head",      cf = CFrame.new(0, 0, 0) },
		NeckAttachment           = { part = "Torso",     cf = CFrame.new(0, 1, 0) },
		BodyFrontAttachment      = { part = "Torso",     cf = CFrame.new(0, 0, -0.5) },
		BodyBackAttachment       = { part = "Torso",     cf = CFrame.new(0, 0, 0.5) },
		LeftCollarAttachment     = { part = "Torso",     cf = CFrame.new(-1, 1, 0) },
		RightCollarAttachment    = { part = "Torso",     cf = CFrame.new(1, 1, 0) },
		WaistFrontAttachment     = { part = "Torso",     cf = CFrame.new(0, -1, -0.5) },
		WaistBackAttachment      = { part = "Torso",     cf = CFrame.new(0, -1, 0.5) },
		WaistCenterAttachment    = { part = "Torso",     cf = CFrame.new(0, -1, 0) },
		LeftShoulderAttachment   = { part = "Left Arm",  cf = CFrame.new(0, 1, 0) },
		LeftGripAttachment       = { part = "Left Arm",  cf = CFrame.new(0, -1, 0) },
		RightShoulderAttachment  = { part = "Right Arm", cf = CFrame.new(0, 1, 0) },
		RightGripAttachment      = { part = "Right Arm", cf = CFrame.new(0, -1, 0) },
		LeftFootAttachment       = { part = "Left Leg",  cf = CFrame.new(0, -1, 0) },
		RightFootAttachment      = { part = "Right Leg", cf = CFrame.new(0, -1, 0) },
	}

	-- Standard R6 Modern Attachments Layout (Exact CFrame offsets matching Roblox C++ Engine & Catalog)
	local R6_MODERN_ATTACHMENTS = {
		["Torso"] = {
			NeckAttachment        = CFrame.new(0, 1, 0),
			BodyFrontAttachment   = CFrame.new(0, 0, -0.5),
			BodyBackAttachment    = CFrame.new(0, 0, 0.5),
			LeftCollarAttachment  = CFrame.new(-1, 1, 0),
			RightCollarAttachment = CFrame.new(1, 1, 0),
			WaistFrontAttachment  = CFrame.new(0, -1, -0.5),
			WaistCenterAttachment = CFrame.new(0, -1, 0),
			WaistBackAttachment   = CFrame.new(0, -1, 0.5),
		},
		["Left Arm"] = {
			LeftShoulderAttachment = CFrame.new(0, 1, 0),
			LeftGripAttachment     = CFrame.new(0, -1, 0),
		},
		["Right Arm"] = {
			RightShoulderAttachment = CFrame.new(0, 1, 0),
			RightGripAttachment    = CFrame.new(0, -1, 0),
		},
		["Left Leg"] = {
			LeftFootAttachment = CFrame.new(0, -1, 0),
		},
		["Right Leg"] = {
			RightFootAttachment = CFrame.new(0, -1, 0),
		},
		["Head"] = {
			HairAttachment       = CFrame.new(0, 0.6, 0),
			HatAttachment        = CFrame.new(0, 0.6, 0),
			FaceFrontAttachment  = CFrame.new(0, 0, -0.6),
			FaceCenterAttachment = CFrame.new(0, 0, 0),
		},
		["HumanoidRootPart"] = {
			RootAttachment = CFrame.new(0, 0, 0),
		},
	}

	local function ensure_r6_modern_attachments(char)
		if not char then return end
		for partName, attList in pairs(R6_MODERN_ATTACHMENTS) do
			local part = char:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				for attName, cf in pairs(attList) do
					local existingAtt = part:FindFirstChild(attName)
					if not existingAtt then
						setRigAttachment(part, attName, cf, cf.Position)
					end
				end
			end
		end
	end

	local ACCESSORY_TYPE_DEFAULT_PART = {
		[Enum.AccessoryType.Hat] = "Head",
		[Enum.AccessoryType.Hair] = "Head",
		[Enum.AccessoryType.Face] = "Head",
		[Enum.AccessoryType.Eyebrow] = "Head",
		[Enum.AccessoryType.Eyelash] = "Head",
		[Enum.AccessoryType.Neck] = "Head",
		[Enum.AccessoryType.Shoulder] = "UpperTorso",
		[Enum.AccessoryType.Front] = "UpperTorso",
		[Enum.AccessoryType.Back] = "UpperTorso",
		[Enum.AccessoryType.Waist] = "LowerTorso",
	}

	local function resolve_target_limb(char, sourcePartName)
		if not char or not sourcePartName then return nil end
		local direct = char:FindFirstChild(sourcePartName)
		if direct and direct:IsA("BasePart") then return direct end

		local r6Name = R15_TO_R6_PART_MAP[sourcePartName]
		if r6Name then
			local p = char:FindFirstChild(r6Name)
			if p and p:IsA("BasePart") then return p end
		end

		local r15Name = R6_TO_R15_PART_MAP[sourcePartName]
		if r15Name then
			local p = char:FindFirstChild(r15Name)
			if p and p:IsA("BasePart") then return p end
		end

		return char:FindFirstChild("Head")
	end

	-- =========================================================================
	-- [2] ZERO-FPS-IMPACT LOCOMOTION ENGINE (SUPPORTS BOTH R15 & R6, NO HEARTBEAT)
	-- =========================================================================
	local active_action_loco_conn = nil
	active_action_tracks = {}
	local active_anim_instances = {}

	stop_action_locomotion = function(target_char)
		if active_action_loco_conn then
			pcall(function() active_action_loco_conn:Disconnect() end)
			active_action_loco_conn = nil
		end
		for _, t in pairs(active_action_tracks) do
			pcall(function() t:Stop(0.15) end)
		end
		active_action_tracks = {}
		for _, animInst in ipairs(active_anim_instances) do
			safe_destroy_item(animInst)
		end
		active_anim_instances = {}

		local char = target_char or (LocalPlayer and LocalPlayer.Character)
		if char then
			local animate = char:FindFirstChild("Animate")
			if animate then
				animate.Disabled = false
				if default_avatar_state and default_avatar_state.captured and default_avatar_state.animations then
					for slotName, animList in pairs(default_avatar_state.animations) do
						local slot = animate:FindFirstChild(slotName)
						if slot and type(animList) == "table" then
							for _, savedAnim in ipairs(animList) do
								local animObj = slot:FindFirstChild(savedAnim.name) or slot:FindFirstChildOfClass("Animation")
								if animObj and animObj:IsA("Animation") and savedAnim.id then
									animObj.AnimationId = savedAnim.id
								end
							end
						end
					end
				end
			end
		end
	end
	getgenv()._NVL_StopLocomotion = stop_action_locomotion

	start_action_locomotion = function(character, customAnimIds, sourceIsR6)
		if flags["enable_animation"] == false or flags["custom_char_enable_animation"] == false then
			stop_action_locomotion(character)
			if character and character.Parent then
				local anim = character:FindFirstChild("Animate")
				if anim then anim.Disabled = false end
			end
			return
		end
		stop_action_locomotion(character)
		if not character or not character.Parent then return end
		local hum = character:FindFirstChildOfClass("Humanoid")
		local hrp = character:FindFirstChild("HumanoidRootPart")
		local animator = hum and hum:FindFirstChildOfClass("Animator")
		if not hum or not hrp or not animator then return end

		local charIsR6 = is_r6_character(character)
		local ids = customAnimIds or {}

		local runId, walkId, idleId, jumpId, fallId
		if charIsR6 then
			-- R6 uses 6-joint animations; only apply customAnimIds if they came from an R6 source
			if sourceIsR6 then
				runId  = ids.run  or "http://www.roblox.com/asset/?id=180426354"
				walkId = ids.walk or runId
				idleId = ids.idle or "http://www.roblox.com/asset/?id=180435571"
				jumpId = ids.jump or "http://www.roblox.com/asset/?id=125750702"
				fallId = ids.fall or "http://www.roblox.com/asset/?id=180436148"
			else
				runId  = "http://www.roblox.com/asset/?id=180426354"
				walkId = "http://www.roblox.com/asset/?id=180426354"
				idleId = "http://www.roblox.com/asset/?id=180435571"
				jumpId = "http://www.roblox.com/asset/?id=125750702"
				fallId = "http://www.roblox.com/asset/?id=180436148"
			end
		else
			-- R15 animations
			if sourceIsR6 then
				runId  = "http://www.roblox.com/asset/?id=10921240218"
				walkId = "http://www.roblox.com/asset/?id=10921240218"
				idleId = "http://www.roblox.com/asset/?id=10921230744"
				jumpId = "http://www.roblox.com/asset/?id=10921242013"
				fallId = "http://www.roblox.com/asset/?id=10921241244"
			else
				runId  = ids.run  or "http://www.roblox.com/asset/?id=10921240218"
				walkId = ids.walk or runId
				idleId = ids.idle or "http://www.roblox.com/asset/?id=10921230744"
				jumpId = ids.jump or "http://www.roblox.com/asset/?id=10921242013"
				fallId = ids.fall or "http://www.roblox.com/asset/?id=10921241244"
			end
		end

		hum.AutoRotate = true

		-- Disable default CoreScript Animate to eliminate packet flood & Walk/Run desync (From NVLbackup.lua)
		local animateScript = character:FindFirstChild("Animate")
		if animateScript then
			animateScript.Disabled = true
		end

		for _, t in ipairs(animator:GetPlayingAnimationTracks()) do
			if not (flags["misc_emote"] and current_track_instance and t == current_track_instance) then
				pcall(function() t:Stop(0.15) end)
			end
		end

		local function loadTrack(id, pri)
			local a = Instance.new("Animation")
			a.AnimationId = id
			table.insert(active_anim_instances, a)
			local trk = animator:LoadAnimation(a)
			trk.Priority = pri or Enum.AnimationPriority.Action
			return trk
		end

		active_action_tracks = {
			idle = loadTrack(idleId, Enum.AnimationPriority.Action),
			run = loadTrack(runId, Enum.AnimationPriority.Action),
			jump = loadTrack(jumpId, Enum.AnimationPriority.Action2),
			fall = loadTrack(fallId, Enum.AnimationPriority.Action),
		}

		active_action_tracks.idle.Looped = true
		active_action_tracks.run.Looped = true
		active_action_tracks.fall.Looped = true

		local currentState = "none"
		local function setState(newState)
			if currentState == newState then return end
			currentState = newState
			local trks = active_action_tracks
			if not trks or not trks.run then return end
			if newState == "idle" then
				trks.run:Stop(0.15)
				trks.jump:Stop(0.1)
				trks.fall:Stop(0.15)
				if not (flags["misc_emote"] and current_track_instance and current_track_instance.IsPlaying) then
					trks.idle:Play(0.15)
				else
					trks.idle:Stop(0.05)
				end
			elseif newState == "run" then
				trks.idle:Stop(0.15)
				trks.jump:Stop(0.1)
				trks.fall:Stop(0.15)
				trks.run:Play(0.15)
			elseif newState == "jump" then
				trks.idle:Stop(0.1)
				trks.run:Stop(0.1)
				trks.fall:Stop(0.1)
				trks.jump:Play(0.05)
			elseif newState == "fall" then
				trks.idle:Stop(0.15)
				trks.run:Stop(0.15)
				trks.jump:Stop(0.1)
				trks.fall:Play(0.15)
			end
		end

		if not (flags["misc_emote"] and current_track_instance and current_track_instance.IsPlaying) then
			setState("idle")
		end

		active_action_loco_conn = RunService.Heartbeat:Connect(function()
			if not character or not character.Parent or not hum or hum.Health <= 0 or not hrp or not hrp.Parent then
				stop_action_locomotion()
				return
			end

			local floor = hum.FloorMaterial
			local isGrounded = (floor ~= Enum.Material.Air)
			local moveDirMag = hum.MoveDirection.Magnitude
			local velMag = hrp.AssemblyLinearVelocity.Magnitude

			if not isGrounded then
				local vy = hrp.AssemblyLinearVelocity.Y
				if vy > 2 then
					setState("jump")
				elseif vy < -2 then
					setState("fall")
				end
			else
				if moveDirMag > 0.05 or (velMag > 2 and moveDirMag > 0.01) then
					setState("run")
					local targetSpeed = math.clamp(hum.WalkSpeed / 16, 0.5, 3.0)
					if active_action_tracks and active_action_tracks.run and math.abs(active_action_tracks.run.Speed - targetSpeed) > 0.01 then
						active_action_tracks.run:AdjustSpeed(targetSpeed)
					end
				else
					setState("idle")
				end

				-- If emote is active, continuously suppress idleTrack from causing bone oscillation
				if flags["misc_emote"] and current_track_instance and current_track_instance.IsPlaying then
					if active_action_tracks and active_action_tracks.idle and active_action_tracks.idle.IsPlaying then
						active_action_tracks.idle:Stop(0.05)
					end
				end
			end
		end)
	end

	-- =========================================================================
	-- [3] UPGRADED WELD_ACCESSORY_TO_CHAR (ISOLATED FROM TARGET, R6 & R15 READY)
	-- =========================================================================
	weld_accessory_to_char = function(accInst, char, head, accSpec, _unusedSourceChar)
		if not accInst or not accInst:IsA("Accessory") or not char then return end
		local handle = accInst:FindFirstChild("Handle")
		if not handle or not handle:IsA("BasePart") then return end

		-- 1. Purge ALL old Joints/Welds/Constraints/TouchTransmitters across the ENTIRE Accessory tree
		-- Prevents cross-character physics tethering / teleporting to the inspected player!
		for _, desc in ipairs(accInst:GetDescendants()) do
			if desc:IsA("JointInstance")
				or desc:IsA("WeldConstraint")
				or desc:IsA("Constraint")
				or desc:IsA("BodyMover")
				or desc:IsA("TouchTransmitter")
				or desc:IsA("Script")
				or desc:IsA("LocalScript")
			then
				safe_destroy_item(desc)
			end
		end

		for _, partDesc in ipairs(accInst:GetDescendants()) do
			if partDesc:IsA("BasePart") then
				partDesc.Anchored = false
				partDesc.CanCollide = false
				partDesc.CanTouch = false
				partDesc.CanQuery = false
				partDesc.Massless = true
			end
		end

		-- 2. Apply Accessory Scale if specified in HumanoidDescription (Accessory Adjustment)
		if accSpec and typeof(accSpec.Scale) == "Vector3" and accSpec.Scale ~= Vector3.one then
			local sm = handle:FindFirstChildOfClass("SpecialMesh")
			if sm then
				sm.Scale = sm.Scale * accSpec.Scale
			elseif handle:IsA("MeshPart") then
				handle.Size = handle.Size * accSpec.Scale
			end
		end

		-- 3. Find matching Attachment on character (supports both R15 and R6 with R6 fallback offsets)
		local att = handle:FindFirstChildOfClass("Attachment")
		local targetAtt = nil
		local targetLimb = nil
		local r6FallbackCF = nil

		if att then
			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") then
					local found = part:FindFirstChild(att.Name)
					if found and found:IsA("Attachment") then
						targetAtt = found
						targetLimb = part
						break
					end
				end
			end
			-- If character is R6 and missing a specific R15 attachment, resolve via ATTACHMENT_TO_R6_FALLBACK
			if not targetAtt and ATTACHMENT_TO_R6_FALLBACK[att.Name] then
				local fb = ATTACHMENT_TO_R6_FALLBACK[att.Name]
				local fbLimb = resolve_target_limb(char, fb.part)
				if fbLimb then
					targetLimb = fbLimb
					r6FallbackCF = fb.cf
				end
			end
		end

		local adjustmentCFrame = CFrame.identity
		if accSpec then
			local posOffset = (typeof(accSpec.Position) == "Vector3" and accSpec.Position) or Vector3.zero
			local rotOffset = (typeof(accSpec.Rotation) == "Vector3" and accSpec.Rotation) or Vector3.zero
			if posOffset ~= Vector3.zero or rotOffset ~= Vector3.zero then
				adjustmentCFrame = CFrame.new(posOffset) * CFrame.Angles(
					math.rad(rotOffset.X),
					math.rad(rotOffset.Y),
					math.rad(rotOffset.Z)
				)
			end
		end

		local weld = Instance.new("Weld")
		weld.Name = "AccessoryWeld"
		weld.Part0 = handle

		if att and targetAtt and targetLimb then
			local c0 = att.CFrame * adjustmentCFrame:Inverse()
			local c1 = targetAtt.CFrame
			handle.CFrame = targetLimb.CFrame * c1 * c0:Inverse()
			weld.Part1 = targetLimb
			weld.C0 = c0
			weld.C1 = c1
			weld.Parent = handle
		elseif att and r6FallbackCF and targetLimb then
			local c0 = att.CFrame * adjustmentCFrame:Inverse()
			local c1 = r6FallbackCF
			handle.CFrame = targetLimb.CFrame * c1 * c0:Inverse()
			weld.Part1 = targetLimb
			weld.C0 = c0
			weld.C1 = c1
			weld.Parent = handle
		else
			local defaultPartName = ACCESSORY_TYPE_DEFAULT_PART[accInst.AccessoryType] or "Head"
			local dstLimb = resolve_target_limb(char, defaultPartName) or head
			if dstLimb and dstLimb:IsA("BasePart") then
				local c0 = (att and (att.CFrame * adjustmentCFrame:Inverse())) or CFrame.new(0, -0.5, 0)
				handle.CFrame = dstLimb.CFrame * c0:Inverse()
				weld.Part1 = dstLimb
				weld.C0 = c0
				weld.C1 = CFrame.identity
				weld.Parent = handle
			end
		end

		accInst.Parent = char

		-- 4. Handle 3D Layered Clothing (WrapLayer) safely on both R15 and R6
		local wrapLayer = handle:FindFirstChildOfClass("WrapLayer")
		if wrapLayer then
			if is_r6_character(char) then
				wrapLayer.Enabled = false
			else
				if accSpec and tonumber(accSpec.Order) then
					pcall(function() wrapLayer.Order = tonumber(accSpec.Order) end)
				end
				if accSpec and tonumber(accSpec.Puffiness) then
					pcall(function() wrapLayer.Puffiness = tonumber(accSpec.Puffiness) end)
				end
				wrapLayer.Enabled = true
				task.defer(function()
					if wrapLayer and wrapLayer.Parent and not is_r6_character(char) then
						wrapLayer.Enabled = true
					end
				end)
			end
		end
	end

	-- =========================================================================
	-- [4] UPGRADED APPLY_CUSTOM_CHARACTER (SEAMLESS R15 ARMS + FULL R6 + 0MS COPY)
	-- =========================================================================
	apply_custom_character = function(description, optional_source_char)
		getgenv().apply_custom_character = apply_custom_character
		if not description then return end
		local char = LocalPlayer.Character
		if not char or not char.Parent then return end

		local humanoid = char:FindFirstChildOfClass("Humanoid")
		local head = char:FindFirstChild("Head")
		if not humanoid then return end

		if not default_avatar_state.captured or default_avatar_state.char_ref ~= char then
			snapshot_default_avatar(char)
		end

		apply_token = apply_token + 1
		local current_token = apply_token
		active_custom_desc = description

		local charIsR6 = is_r6_character(char)
		local srcIsR6 = optional_source_char and is_r6_character(optional_source_char)

		-- 1. Remove old Accessories, Classic Clothing, CharacterMeshes, and Torso Decals
		pcall(function() humanoid:RemoveAccessories() end)

		for _, item in ipairs(char:GetDescendants()) do
			if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") or item:IsA("Accessory") or item:IsA("CharacterMesh") then
				safe_destroy_item(item)
			elseif (item:IsA("Decal") or item:IsA("Texture")) and item.Parent ~= head then
				safe_destroy_item(item)
			end
		end

		-- Yield 1 frame so C++ Humanoid/WrapLayer finishes processing removals before applying new skin
		RunService.Heartbeat:Wait()
		if current_token ~= apply_token or not char or not char.Parent then return end

		-- 2. Apply Body Colors (Sync both BodyColors instance AND individual BasePart.Color)
		local bc = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", char)
		if description.HeadColor then bc.HeadColor3 = description.HeadColor end
		if description.TorsoColor then bc.TorsoColor3 = description.TorsoColor end
		if description.LeftArmColor then bc.LeftArmColor3 = description.LeftArmColor end
		if description.RightArmColor then bc.RightArmColor3 = description.RightArmColor end
		if description.LeftLegColor then bc.LeftLegColor3 = description.LeftLegColor end
		if description.RightLegColor then bc.RightLegColor3 = description.RightLegColor end

		local partColorMap = {
			Head = bc.HeadColor3,
			UpperTorso = bc.TorsoColor3, LowerTorso = bc.TorsoColor3, Torso = bc.TorsoColor3,
			LeftUpperArm = bc.LeftArmColor3, LeftLowerArm = bc.LeftArmColor3, LeftHand = bc.LeftArmColor3, ["Left Arm"] = bc.LeftArmColor3,
			RightUpperArm = bc.RightArmColor3, RightLowerArm = bc.RightArmColor3, RightHand = bc.RightArmColor3, ["Right Arm"] = bc.RightArmColor3,
			LeftUpperLeg = bc.LeftLegColor3, LeftLowerLeg = bc.LeftLegColor3, LeftFoot = bc.LeftLegColor3, ["Left Leg"] = bc.LeftLegColor3,
			RightUpperLeg = bc.RightLegColor3, RightLowerLeg = bc.RightLegColor3, RightFoot = bc.RightLegColor3, ["Right Leg"] = bc.RightLegColor3,
		}
		for pName, col3 in pairs(partColorMap) do
			local bp = char:FindFirstChild(pName)
			if bp and bp:IsA("BasePart") and col3 then
				pcall(function() bp.Color = col3 end)
			end
		end

		-- 3. [FIX TRIỆT ĐỂ LỖI LỆCH SCALE GIỮA ARMS VÀ WRAPTARGET]:
		-- Giữ nguyên tỷ lệ 1:1 với baseSize của MeshPart gốc để lưới thịt cánh tay (MeshPart) 
		-- và lồng bọc 3D (WrapTarget Cage) luôn khớp tuyệt đối 100%, không bao giờ bị phình tay ra ngoài ống tay áo!
		local wScale = 1
		local hScale = 1
		local dScale = 1

		-- =========================================================================
		-- [METHOD MỚI]: DYNAMIC HIPHEIGHT & GROUND CLEARANCE SOLVER (CHỐNG LÚN CHÂN 100%)
		-- Tính toán chính xác HipHeight từ chuỗi khớp xương (Rig Attachments) của bộ chân mới
		-- và tự động nâng HumanoidRootPart lên nếu bộ chân mới dài hơn nhân vật gốc!
		-- =========================================================================
		local function recalculate_and_fix_hipheight(targetChar)
			if not targetChar or not targetChar.Parent then return end
			local hum = targetChar:FindFirstChildOfClass("Humanoid")
			local hrp = targetChar:FindFirstChild("HumanoidRootPart")
			if not hum or not hrp then return end

			if is_r6_character(targetChar) then
				hum.HipHeight = 0
				return
			end

			-- Ưu tiên đo chân Trái (LeftLeg) vì chân Phải có thể đang gắn Korblox (nhỏ hơn chân thường)
			local lt = targetChar:FindFirstChild("LowerTorso")
			local uLeg = targetChar:FindFirstChild("LeftUpperLeg")
			local lLeg = targetChar:FindFirstChild("LeftLowerLeg")
			local foot = targetChar:FindFirstChild("LeftFoot")

			-- Nếu không tìm thấy chân trái thì fallback sang chân phải
			local sidePrefix = "Left"
			if not (uLeg and lLeg and foot) then
				uLeg = targetChar:FindFirstChild("RightUpperLeg")
				lLeg = targetChar:FindFirstChild("RightLowerLeg")
				foot = targetChar:FindFirstChild("RightFoot")
				sidePrefix = "Right"
			end

			if not (lt and uLeg and lLeg and foot) then return end

			local rootRigAtt_HRP = hrp:FindFirstChild("RootRigAttachment")
			local rootRigAtt_LT  = lt:FindFirstChild("RootRigAttachment")
			local hipAtt_LT      = lt:FindFirstChild(sidePrefix .. "HipRigAttachment")
			local hipAtt_UL      = uLeg:FindFirstChild(sidePrefix .. "HipRigAttachment")
			local kneeAtt_UL     = uLeg:FindFirstChild(sidePrefix .. "KneeRigAttachment")
			local kneeAtt_LL     = lLeg:FindFirstChild(sidePrefix .. "KneeRigAttachment")
			local ankleAtt_LL    = lLeg:FindFirstChild(sidePrefix .. "AnkleRigAttachment")
			local ankleAtt_F     = foot:FindFirstChild(sidePrefix .. "AnkleRigAttachment")

			local calculatedHipHeight = nil

			if hipAtt_LT and hipAtt_UL and kneeAtt_UL and kneeAtt_LL and ankleAtt_LL and ankleAtt_F then
				-- Tính tọa độ Y tương đối từ tâm HumanoidRootPart xuống đến đáy bàn chân thông qua chuỗi RigAttachment
				local hrpToLtY = ((rootRigAtt_HRP and rootRigAtt_HRP.CFrame.Position.Y) or 0) - ((rootRigAtt_LT and rootRigAtt_LT.CFrame.Position.Y) or 0)
				local hipY     = hrpToLtY + hipAtt_LT.CFrame.Position.Y
				local kneeY    = hipY - hipAtt_UL.CFrame.Position.Y + kneeAtt_UL.CFrame.Position.Y
				local ankleY   = kneeY - kneeAtt_LL.CFrame.Position.Y + ankleAtt_LL.CFrame.Position.Y
				local footCenterY = ankleY - ankleAtt_F.CFrame.Position.Y

				-- Đáy bàn chân (so với tâm HRP):
				local footBottomFromHrpCenter = footCenterY - (foot.Size.Y * 0.5)
				-- Đáy của HumanoidRootPart (so với tâm HRP) là -(hrp.Size.Y * 0.5)
				-- Trong Roblox R15, HipHeight là khoảng cách từ ĐÁY của HumanoidRootPart xuống ĐÁY bàn chân:
				local distFromHrpBottomToFootBottom = (-hrp.Size.Y * 0.5) - footBottomFromHrpCenter

				-- Cộng thêm 0.05 studs đệm chống chìm đế giày (Shoe / Platform Sole Clearance)
				if distFromHrpBottomToFootBottom > 0.5 and distFromHrpBottomToFootBottom < 8.0 then
					calculatedHipHeight = distFromHrpBottomToFootBottom + 0.05
				end
			end

			-- Fallback nếu thiếu Attachment: Tính theo tổng chiều cao hình học của 3 khúc chân
			if not calculatedHipHeight then
				local totalLegLength = uLeg.Size.Y + lLeg.Size.Y + (foot.Size.Y * 0.5)
				calculatedHipHeight = math.clamp(totalLegLength * 0.92, 1.2, 6.0)
			end

			local oldHipHeight = hum.HipHeight
			if math.abs(calculatedHipHeight - oldHipHeight) > 0.02 then
				local deltaLift = calculatedHipHeight - oldHipHeight
				hum.HipHeight = calculatedHipHeight

				-- Nếu nhân vật mới CAO HƠN nhân vật cũ (deltaLift > 0) và đang đứng trên mặt đất,
				-- lập tức nâng nhẹ HumanoidRootPart lên theo deltaLift để chân không bị kẹt dưới mặt đất!
				if deltaLift > 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
					pcall(function()
						hrp.CFrame = hrp.CFrame + Vector3.new(0, deltaLift + 0.05, 0)
					end)
				end
			end
		end

		-- Helper: Căn chỉnh lại toàn bộ Weld của phụ kiện VÀ làm mới (Rebuild) WrapLayer của áo 3D
		-- để Roblox Engine tính toán lại HSR (Hidden Surface Removal), ôm sát cánh tay mới!
		local function realign_and_rebuild_layered_clothing(targetChar)
			if not targetChar then return end
			local isR6 = is_r6_character(targetChar)
			for _, acc in ipairs(targetChar:GetChildren()) do
				if acc:IsA("Accessory") then
					local handle = acc:FindFirstChild("Handle")
					if handle and handle:IsA("BasePart") then
						local att = handle:FindFirstChildOfClass("Attachment")
						local weld = handle:FindFirstChild("AccessoryWeld") or handle:FindFirstChildOfClass("Weld")
						if att and weld and weld.Part1 then
							local targetAtt = weld.Part1:FindFirstChild(att.Name)
							if targetAtt and targetAtt:IsA("Attachment") then
								weld.C1 = targetAtt.CFrame
								handle.CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse()
							end
						end
						-- [FIX HSR & WRAPLAYER]: Toggle WrapLayer để C++ Engine cập nhật lại Cage của Arms mới
						if not isR6 then
							local wl = handle:FindFirstChildOfClass("WrapLayer")
							if wl then
								wl.Enabled = false
								task.defer(function()
									if wl and wl.Parent then
										wl.Enabled = true
									end
								end)
							end
						end
					end
				end
			end
		end

		-- Helper: Đồng bộ MeshPart của bộ phận cơ thể (Bao gồm ApplyMesh, OriginalSize, Attachments và WrapTarget)
		local function sync_package_limb_meshpart(charPart, srcPart, is_korblox_part, is_headless_part)
			if not charPart or not srcPart or not charPart:IsA("MeshPart") or not srcPart:IsA("MeshPart") then return end

			-- 1. Dùng MeshPart:ApplyMesh(srcPart) chuẩn của Roblox để copy toàn bộ Mesh, Bones/Skinning và Cage
			local ok_apply = pcall(function()
				charPart:ApplyMesh(srcPart)
			end)
			if not ok_apply or charPart.MeshId ~= srcPart.MeshId then
				pcall(function() charPart.MeshId = srcPart.MeshId end)
			end
			pcall(function()
				charPart.TextureID = srcPart.TextureID or ""
			end)

			-- [FIX]: Đặt kích thước chuẩn theo đúng baseSize của package để khớp 100% với WrapTarget CageMesh
			local srcOrig = srcPart:FindFirstChild("OriginalSize")
			local baseSize = (srcOrig and srcOrig:IsA("Vector3Value") and srcOrig.Value) or srcPart.Size
			local dstOrig = charPart:FindFirstChild("OriginalSize")
			if not dstOrig then
				dstOrig = Instance.new("Vector3Value")
				dstOrig.Name = "OriginalSize"
				dstOrig.Parent = charPart
			end

			if optional_source_char and srcPart.Parent == optional_source_char then
				charPart.Size = srcPart.Size
				dstOrig.Value = srcPart.Size
			else
				local scaledSize = Vector3.new(baseSize.X * wScale, baseSize.Y * hScale, baseSize.Z * dScale)
				charPart.Size = scaledSize
				dstOrig.Value = scaledSize
			end

			-- 2. Đồng bộ toàn bộ Attachments, OriginalPosition, và đặc biệt là WrapTarget
			local hasNewWrapTarget = false
			for _, child in ipairs(srcPart:GetChildren()) do
				if child:IsA("Attachment") then
					local cf = child.CFrame
					local origAttPos = child.FindFirstChild and child:FindFirstChild("OriginalPosition")
					local basePos = (origAttPos and origAttPos:IsA("Vector3Value") and origAttPos.Value) or cf.Position

					if optional_source_char and srcPart.Parent == optional_source_char then
						setRigAttachment(charPart, child.Name, cf, cf.Position)
					else
						local scaledPos = Vector3.new(basePos.X * wScale, basePos.Y * hScale, basePos.Z * dScale)
						cf = (cf - cf.Position) + scaledPos
						setRigAttachment(charPart, child.Name, cf, scaledPos)
					end
				elseif child:IsA("WrapTarget") then
					hasNewWrapTarget = true
					pcall(function()
						local oldWt = charPart:FindFirstChildOfClass("WrapTarget")
						if oldWt then safe_destroy_item(oldWt) end
						local newWt = child:Clone()
						newWt.Parent = charPart
					end)
				elseif child:IsA("Decal") or child:IsA("Texture") or child:IsA("SurfaceAppearance") then
					pcall(function()
						child:Clone().Parent = charPart
					end)
				end
			end

			-- Nếu srcPart không đính kèm WrapTarget con nhưng bản gốc có WrapTarget, đảm bảo không bị mất WrapTarget
			if not hasNewWrapTarget and not charPart:FindFirstChildOfClass("WrapTarget") then
				local defLimb = default_avatar_state.limbs and default_avatar_state.limbs[charPart.Name]
				if defLimb and defLimb.wrapTargetClone then
					pcall(function()
						defLimb.wrapTargetClone:Clone().Parent = charPart
					end)
				end
			end

			-- 3. Đồng bộ màu da & độ trong suốt (TUYỆT ĐỐI KHÔNG ẨN ARMS!)
			if partColorMap[charPart.Name] then
				pcall(function() charPart.Color = partColorMap[charPart.Name] end)
			end
			if is_korblox_part and (charPart.Name == "RightLowerLeg" or charPart.Name == "RightFoot") then
				charPart.Transparency = 1
			elseif charPart.Name == "Head" and is_headless_part then
				charPart.Transparency = 1
			else
				charPart.Transparency = (optional_source_char and srcPart.Parent == optional_source_char and srcPart.Transparency) or 0
			end
		end

		-- 4. Apply Limbs (Hỗ trợ đầy đủ R15 và R6, tải đồng bộ tuần tự trước khi gắn Accessories!)
		local limbAssetIds = {
			Torso = description.Torso,
			LeftArm = description.LeftArm,
			RightArm = description.RightArm,
			LeftLeg = description.LeftLeg,
			RightLeg = description.RightLeg,
		}

		local limbPartMapping = {
			Torso = { "UpperTorso", "LowerTorso" },
			LeftArm = { "LeftUpperArm", "LeftLowerArm", "LeftHand" },
			RightArm = { "RightUpperArm", "RightLowerArm", "RightHand" },
			LeftLeg = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot" },
			RightLeg = { "RightUpperLeg", "RightLowerLeg", "RightFoot" },
		}

		local outfit_has_korblox = (
			description.RightLeg == 139607718
			or description.RightLeg == 139607671
			or description.RightLeg == 9598310133
			or description.RightLeg == 101851696
			or (optional_source_char and optional_source_char:FindFirstChild("RightUpperLeg") and optional_source_char.RightUpperLeg:IsA("MeshPart") and optional_source_char.RightUpperLeg.MeshId:find("9598310133"))
			or (optional_source_char and optional_source_char:FindFirstChild("KorbloxCharacterMesh") ~= nil)
		) and true or false

		if sync_all_toggles then
			sync_all_toggles({ korblox = outfit_has_korblox, suppress_apply = true })
		elseif korblox_toggle and korblox_toggle.set then
			korblox_toggle.set(outfit_has_korblox)
		else
			flags["misc_korblox"] = outfit_has_korblox
		end

		local is_korblox_skin = (outfit_has_korblox or flags["misc_korblox"] == true)

		local srcHeadPart = optional_source_char and optional_source_char:FindFirstChild("Head")
		local is_headless = (
			description.Head == 134082579
			or description.Head == 134082578
			or description.Head == 249965654
			or description.Head == 15093053680
			or (srcHeadPart and srcHeadPart:IsA("MeshPart") and srcHeadPart.MeshId:find("134079402"))
			or (optional_source_char and optional_source_char ~= LocalPlayer.Character and srcHeadPart and srcHeadPart.Transparency > 0.9)
		) and true or false

		if charIsR6 then
			ensure_r6_modern_attachments(char)
			for _, ch in ipairs(char:GetChildren()) do
				if ch:IsA("CharacterMesh") then
					if not (is_korblox_skin and ch.BodyPart == Enum.BodyPart.RightLeg) then
						safe_destroy_item(ch)
					end
				end
			end

			local r6_converted = false
			if optional_source_char and srcIsR6 then
				for _, item in ipairs(optional_source_char:GetChildren()) do
					if item:IsA("CharacterMesh") then
						if not (is_korblox_skin and item.BodyPart == Enum.BodyPart.RightLeg) then
							pcall(function() item:Clone().Parent = char end)
						end
					end
				end
				r6_converted = true
			elseif description then
				local ok_r6, tempR6 = pcall(function()
					return game.Players:CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R6, Enum.AssetTypeVerification.Always)
				end)
				if ok_r6 and tempR6 then
					for _, item in ipairs(tempR6:GetChildren()) do
						if item:IsA("CharacterMesh") then
							if not (is_korblox_skin and item.BodyPart == Enum.BodyPart.RightLeg) then
								pcall(function()
									local cmClone = item:Clone()
									cmClone.Name = "NVL_CharMesh_" .. item.BodyPart.Name
									cmClone.Parent = char
								end)
							end
						end
					end
					for _, tempPart in ipairs(tempR6:GetChildren()) do
						if tempPart:IsA("BasePart") then
							local charPart = char:FindFirstChild(tempPart.Name)
							if charPart and charPart:IsA("BasePart") then
								for _, att in ipairs(tempPart:GetChildren()) do
									if att:IsA("Attachment") then
										setRigAttachment(charPart, att.Name, att.CFrame, att.CFrame.Position)
									end
								end
							end
						end
					end
					safe_destroy_item(tempR6)
					r6_converted = true
				end
			end

			if not r6_converted then
				for lKey, pId in pairs(limbAssetIds) do
					if pId and pId > 0 then
						if not (is_korblox_skin and lKey == "RightLeg") then
							apply_r6_package_charmesh(char, lKey, pId)
						end
					end
				end
			end

			if is_korblox_skin then
				apply_v2uni_korblox(char)
			end
			align_joints(char, optional_source_char)
		elseif optional_source_char and not srcIsR6 then
			for _, srcPart in ipairs(optional_source_char:GetChildren()) do
				if srcPart:IsA("MeshPart") and srcPart.Name ~= "Head" then
					local dstPart = char:FindFirstChild(srcPart.Name)
					if dstPart and dstPart:IsA("MeshPart") then
						sync_package_limb_meshpart(dstPart, srcPart, is_korblox_skin, is_headless)
					end
				end
			end
			align_joints(char, optional_source_char)
			if is_korblox_skin then
				apply_v2uni_korblox(char)
			end
			recalculate_and_fix_hipheight(char)
			realign_and_rebuild_layered_clothing(char)
		else
			-- [HIGH-FIDELITY R15 ENGINE]: Use CreateHumanoidModelFromDescription first so tall UGC bundles
			-- (BodyTypeScale=1 / ProportionScale / custom BodyScales), Dynamic Heads (MeshPart + WrapTarget),
			-- and Layered Shoes/Clothing cages match Roblox's C++ Humanoid pipeline 1:1!
			local r15_generated_model = nil
			local ok_gen, genModel = pcall(function()
				return game:GetService("Players"):CreateHumanoidModelFromDescription(description, Enum.HumanoidRigType.R15)
			end)
			if ok_gen and genModel and current_token == apply_token and char and char.Parent then
				r15_generated_model = genModel
				for _, srcPart in ipairs(genModel:GetChildren()) do
					if srcPart:IsA("MeshPart") and srcPart.Name ~= "HumanoidRootPart" then
						local dstPart = char:FindFirstChild(srcPart.Name)
						if dstPart and dstPart:IsA("MeshPart") then
							pcall(function() dstPart:ApplyMesh(srcPart) end)
							if dstPart.MeshId ~= srcPart.MeshId then
								pcall(function() dstPart.MeshId = srcPart.MeshId end)
							end
							pcall(function() dstPart.TextureID = srcPart.TextureID or "" end)
							dstPart.Size = srcPart.Size
							local dstOrig = dstPart:FindFirstChild("OriginalSize") or Instance.new("Vector3Value", dstPart)
							dstOrig.Name = "OriginalSize"
							local srcOrig = srcPart:FindFirstChild("OriginalSize")
							dstOrig.Value = (srcOrig and srcOrig:IsA("Vector3Value") and srcOrig.Value) or srcPart.Size

							for _, oldCh in ipairs(dstPart:GetChildren()) do
								if oldCh:IsA("FaceControls") or oldCh:IsA("SurfaceAppearance") then
									safe_destroy_item(oldCh)
								end
							end
							local hasWt = false
							for _, child in ipairs(srcPart:GetChildren()) do
								if child:IsA("Attachment") then
									local origAtt = child:FindFirstChild("OriginalPosition")
									local origPos = (origAtt and origAtt:IsA("Vector3Value") and origAtt.Value) or child.CFrame.Position
									setRigAttachment(dstPart, child.Name, child.CFrame, origPos)
								elseif child:IsA("WrapTarget") then
									hasWt = true
									pcall(function()
										local oldWt = dstPart:FindFirstChildOfClass("WrapTarget")
										if oldWt then safe_destroy_item(oldWt) end
										child:Clone().Parent = dstPart
									end)
								elseif child:IsA("FaceControls") or child:IsA("SurfaceAppearance") then
									pcall(function() child:Clone().Parent = dstPart end)
								end
							end
							if not hasWt and not dstPart:FindFirstChildOfClass("WrapTarget") then
								local defLimb = default_avatar_state.limbs and default_avatar_state.limbs[dstPart.Name]
								if defLimb and defLimb.wrapTargetClone then
									pcall(function() defLimb.wrapTargetClone:Clone().Parent = dstPart end)
								end
							end
							if partColorMap[dstPart.Name] then
								pcall(function() dstPart.Color = partColorMap[dstPart.Name] end)
							end
							if is_korblox_skin and (dstPart.Name == "RightLowerLeg" or dstPart.Name == "RightFoot") then
								dstPart.Transparency = 1
							elseif dstPart.Name == "Head" and is_headless then
								dstPart.Transparency = 1
							else
								dstPart.Transparency = 0
							end
						end
					end
				end

				-- Sync Humanoid scale NumberValues & exact C++ HipHeight from generated model
				local genHum = genModel:FindFirstChildOfClass("Humanoid")
				if genHum then
					for _, nvName in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale", "BodyProportionScale", "BodyTypeScale" }) do
						local srcNv = genHum:FindFirstChild(nvName)
						if srcNv and srcNv:IsA("NumberValue") then
							local dstNv = humanoid:FindFirstChild(nvName) or Instance.new("NumberValue", humanoid)
							dstNv.Name = nvName
							dstNv.Value = srcNv.Value
						end
					end
				end

				align_joints(char, genModel)
				if is_korblox_skin then
					apply_v2uni_korblox(char)
				end

				if genHum and genHum.HipHeight and genHum.HipHeight > 0.3 then
					local hrp = char:FindFirstChild("HumanoidRootPart")
					local deltaLift = genHum.HipHeight - humanoid.HipHeight
					humanoid.HipHeight = genHum.HipHeight
					if hrp and deltaLift > 0.05 and humanoid.FloorMaterial ~= Enum.Material.Air then
						pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, deltaLift + 0.05, 0) end)
					end
				else
					recalculate_and_fix_hipheight(char)
				end
			else
				-- Fallback: Tải và áp dụng các gói Limbs qua cached_get_obj
				for lKey, pId in pairs(limbAssetIds) do
					if pId and pId > 0 then
						if lKey == "RightLeg" and (is_korblox_skin or pId == 139607718 or pId == 139607671) then
							apply_v2uni_korblox(char)
						else
							task.spawn(function()
								local res = cached_get_obj(pId)
								if current_token ~= apply_token or not char or not char.Parent then return end
								if res and #res > 0 then
									local pkgParts = extract_r15_package_parts(res[1])
									for _, child in ipairs(pkgParts) do
										local charPart = char:FindFirstChild(child.Name)
										if charPart and charPart:IsA("MeshPart") then
											sync_package_limb_meshpart(charPart, child, is_korblox_skin, is_headless)
										end
									end
									align_joints(char, nil)
									if is_korblox_skin then
										apply_v2uni_korblox(char)
									end
									recalculate_and_fix_hipheight(char)
									realign_and_rebuild_layered_clothing(char)
								end
							end)
						end
					elseif default_avatar_state.limbs and limbPartMapping[lKey] then
						for _, partName in ipairs(limbPartMapping[lKey]) do
							local defLimb = default_avatar_state.limbs[partName]
							local charPart = char:FindFirstChild(partName)
							if defLimb and charPart and charPart:IsA("MeshPart") then
								if defLimb.meshClone then
									pcall(function() charPart:ApplyMesh(defLimb.meshClone) end)
								end
								charPart.MeshId = defLimb.meshId
								charPart.TextureID = defLimb.textureId
								local baseS = defLimb.origSize or defLimb.size or charPart.Size
								local scaledS = Vector3.new(baseS.X * wScale, baseS.Y * hScale, baseS.Z * dScale)
								charPart.Size = scaledS
								local orig = charPart:FindFirstChild("OriginalSize")
								if orig and orig:IsA("Vector3Value") then orig.Value = scaledS end

								if defLimb.wrapTargetClone then
									pcall(function()
										local oldWt = charPart:FindFirstChildOfClass("WrapTarget")
										if oldWt then safe_destroy_item(oldWt) end
										defLimb.wrapTargetClone:Clone().Parent = charPart
									end)
								end

								if defLimb.attachments then
									for attName, cf in pairs(defLimb.attachments) do
										local origP = (defLimb.attachmentOrigins and defLimb.attachmentOrigins[attName]) or cf.Position
										local scaledPos = Vector3.new(origP.X * wScale, origP.Y * hScale, origP.Z * dScale)
										local scaledCf = (cf - cf.Position) + scaledPos
										setRigAttachment(charPart, attName, scaledCf, scaledPos)
									end
								end
								if partColorMap[partName] then
									pcall(function() charPart.Color = partColorMap[partName] end)
								end
								charPart.Transparency = 0
							end
						end
						align_joints(char, nil)
						recalculate_and_fix_hipheight(char)
						realign_and_rebuild_layered_clothing(char)
					end
				end
			end

			-- If r15_generated_model succeeded, also clone its Clothing, Face & Accessories immediately (0 extra GetObjects calls!)
			if r15_generated_model then
				for _, item in ipairs(r15_generated_model:GetChildren()) do
					if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
						pcall(function() item:Clone().Parent = char end)
					elseif item:IsA("Accessory") then
						pcall(function()
							item.Archivable = true
							local clonedAcc = item:Clone()
							if clonedAcc then
								local h = clonedAcc:FindFirstChild("Handle")
								local wl = h and h:FindFirstChildOfClass("WrapLayer")
								local accSpec = wl and {
									Order = wl.Order,
									Puffiness = wl.Puffiness,
									IsLayered = true,
									AccessoryType = clonedAcc.AccessoryType,
								} or nil
								weld_accessory_to_char(clonedAcc, char, head, accSpec, nil)
							end
						end)
					end
				end
				if head and not is_headless then
					local genHead = r15_generated_model:FindFirstChild("Head")
					local genFace = genHead and (genHead:FindFirstChild("face") or genHead:FindFirstChild("Face") or genHead:FindFirstChildOfClass("Decal"))
					local dstFace = head:FindFirstChild("face") or head:FindFirstChild("Face")
					if genFace and genFace:IsA("Decal") and genFace.Texture ~= "" then
						dstFace = dstFace or Instance.new("Decal", head)
						dstFace.Name = "face"
						dstFace.Texture = genFace.Texture
						dstFace.Transparency = genFace.Transparency
					elseif dstFace and description.Head and description.Head > 0 and (not description.Face or description.Face == 0) then
						safe_destroy_item(dstFace)
					end
				elseif head and is_headless then
					local dstFace = head:FindFirstChild("face") or head:FindFirstChild("Face")
					if dstFace then dstFace.Transparency = 1 end
				end
				realign_and_rebuild_layered_clothing(char)
				safe_destroy_item(r15_generated_model)
				r15_generated_model = true -- marker that Head, Clothing, Face & Accessories were already applied from genModel
			end
			char:SetAttribute("NVL_R15GenApplied", r15_generated_model == true)
		end

		-- 5. Apply Head, Dynamic Face & Headless (KHÔNG xóa WrapTarget trên Head! Skip if already applied via R15 generated model)
		local skipGenSteps = (not charIsR6) and (optional_source_char == nil) and (char:GetAttribute("NVL_R15GenApplied") == true)
		if head and not skipGenSteps then
			for _, ch in ipairs(head:GetChildren()) do
				if ch:IsA("FaceControls") or ch:IsA("SurfaceAppearance") then
					safe_destroy_item(ch)
				end
			end

			if is_headless then
				head.Transparency = 1
				local face = head:FindFirstChild("face") or head:FindFirstChild("Face")
				if face then face.Transparency = 1 end
			elseif optional_source_char and optional_source_char:FindFirstChild("Head") then
				local srcHead = optional_source_char.Head
				head.Transparency = srcHead.Transparency
				if head:IsA("MeshPart") and srcHead:IsA("MeshPart") then
					local sMId = srcHead.MeshId
					if not sMId or sMId == "" or sMId:find("123480233606534") or sMId:find(".mesh$") then
						head.MeshId = "https://assetdelivery.roblox.com/v1/asset/?id=14478743918"
						head.TextureID = ""
					else
						sync_package_limb_meshpart(head, srcHead, false, false)
						head.TextureID = ""
					end
				elseif not head:IsA("MeshPart") then
					local srcSm = srcHead:FindFirstChildOfClass("SpecialMesh")
					local dstSm = head:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", head)
					if srcSm then
						dstSm.MeshType = srcSm.MeshType
						dstSm.MeshId = srcSm.MeshId
						dstSm.TextureId = srcSm.TextureId
						dstSm.Scale = srcSm.Scale
					elseif srcHead:IsA("MeshPart") then
						if srcHead.MeshId ~= "" and not srcHead.MeshId:find("head.mesh") then
							dstSm.MeshType = Enum.MeshType.FileMesh
							dstSm.MeshId = srcHead.MeshId
							dstSm.TextureId = srcHead.TextureID
							dstSm.Scale = Vector3.new(1.25, 1.25, 1.25)
						else
							dstSm.MeshType = Enum.MeshType.Head
							dstSm.MeshId = ""
							dstSm.TextureId = ""
							dstSm.Scale = Vector3.new(1.25, 1.25, 1.25)
						end
					end
				end
			else
				head.Transparency = 0
				if description.Head and description.Head > 0 then
					task.spawn(function()
						local res = cached_get_obj(description.Head)
						if current_token ~= apply_token or not head or not head.Parent then return end
						if res and #res > 0 then
							local headContainer = res[1]
							local headMeshPart = (headContainer:IsA("MeshPart") and headContainer) or headContainer:FindFirstChildWhichIsA("MeshPart", true)
							local headSpecialMesh = (headContainer:IsA("SpecialMesh") and headContainer) or headContainer:FindFirstChildWhichIsA("SpecialMesh", true)

							local mId = (headSpecialMesh and headSpecialMesh.MeshId) or (headMeshPart and headMeshPart.MeshId)
							local tId = (headSpecialMesh and headSpecialMesh.TextureId) or (headMeshPart and headMeshPart.TextureID)

							if mId == "rbxassetid://134079402" or (headSpecialMesh and headSpecialMesh.Scale == Vector3.zero) then
								head.Transparency = 1
								local face = head:FindFirstChild("face") or head:FindFirstChild("Face")
								if face then face.Transparency = 1 end
								return
							end

							if head:IsA("MeshPart") then
								if headMeshPart then
									pcall(function() head:ApplyMesh(headMeshPart) end)
									local wt = headMeshPart:FindFirstChildOfClass("WrapTarget")
									if wt then
										pcall(function()
											local oldWt = head:FindFirstChildOfClass("WrapTarget")
											if oldWt then safe_destroy_item(oldWt) end
											wt:Clone().Parent = head
										end)
									end
								end
								if mId and mId ~= "" then
									if mId:find("123480233606534") or mId:find(".mesh$") then
										mId = "https://assetdelivery.roblox.com/v1/asset/?id=14478743918"
										tId = ""
									end
									head.MeshId = mId
								end
								head.TextureID = tId or ""
							else
								local existingMesh = head:FindFirstChildOfClass("SpecialMesh") or Instance.new("SpecialMesh", head)
								if mId and mId ~= "" then
									if mId:find("123480233606534") then
										existingMesh.MeshType = Enum.MeshType.Head
										existingMesh.MeshId = ""
										tId = ""
									else
										existingMesh.MeshType = Enum.MeshType.FileMesh
										existingMesh.MeshId = mId
									end
								end
								existingMesh.TextureId = tId or ""
							end
						end
					end)
				else
					if head:IsA("MeshPart") then
						local origMId = default_avatar_state.head_mesh_id or ""
						local isOrigDynamic = (origMId:find("123480233606534") ~= nil)
						if not isOrigDynamic and default_avatar_state.head_extra_instances then
							for _, savedExtra in ipairs(default_avatar_state.head_extra_instances) do
								if savedExtra:IsA("FaceControls") then
									isOrigDynamic = true
									break
								end
							end
						end
						local mId = origMId
						local targetTex = default_avatar_state.head_texture_id or ""
						if mId == "" or isOrigDynamic or mId:find(".mesh$") then
							mId = "https://assetdelivery.roblox.com/v1/asset/?id=14478743918"
							targetTex = ""
						elseif default_avatar_state.head_mesh_part_clone then
							pcall(function()
								head:ApplyMesh(default_avatar_state.head_mesh_part_clone)
							end)
						end
						if default_avatar_state.head_extra_instances then
							for _, savedExtra in ipairs(default_avatar_state.head_extra_instances) do
								if savedExtra:IsA("WrapTarget") then
									pcall(function()
										local oldWt = head:FindFirstChildOfClass("WrapTarget")
										if oldWt then safe_destroy_item(oldWt) end
										savedExtra:Clone().Parent = head
									end)
								end
							end
						end
						head.MeshId = mId
						head.TextureID = targetTex
					else
						local existingMesh = head:FindFirstChildOfClass("SpecialMesh")
						if existingMesh then
							local origMId = default_avatar_state.head_mesh_id or ""
							if origMId:find("123480233606534") then
								existingMesh.MeshType = Enum.MeshType.Head
								existingMesh.MeshId = ""
								existingMesh.TextureId = ""
							else
								if default_avatar_state.head_mesh_type then existingMesh.MeshType = default_avatar_state.head_mesh_type end
								existingMesh.MeshId = origMId
								existingMesh.TextureId = default_avatar_state.head_texture_id or ""
							end
						end
					end
				end
			end
		end

		-- 6. Apply Clothing (Shirt, Pants, GraphicTShirt)
		if skipGenSteps then
			-- Already cloned 1:1 from CreateHumanoidModelFromDescription
		elseif optional_source_char then
			for _, item in ipairs(optional_source_char:GetChildren()) do
				if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
					item:Clone().Parent = char
				end
			end
			if charIsR6 and not srcIsR6 then
				local srcUt = optional_source_char:FindFirstChild("UpperTorso")
				local dstTorso = char:FindFirstChild("Torso")
				if srcUt and dstTorso then
					for _, ch in ipairs(srcUt:GetChildren()) do
						if ch:IsA("Decal") or ch:IsA("Texture") then
							ch:Clone().Parent = dstTorso
						end
					end
				end
			end
		else
			local rawShirtAttr = description:GetAttribute("NVL_ShirtTemplate")
			local rawPantsAttr = description:GetAttribute("NVL_PantsTemplate")
			local rawTShirtAttr = description:GetAttribute("NVL_TShirtGraphic")

			if rawShirtAttr and rawShirtAttr ~= "" then
				local s = Instance.new("Shirt", char)
				s.Name = "Shirt"
				s.ShirtTemplate = rawShirtAttr
			elseif description.Shirt and description.Shirt > 0 then
				task.spawn(function()
					local res = cached_get_obj(description.Shirt)
					if current_token ~= apply_token or not char or not char.Parent then return end
					local applied = false
					if res and #res > 0 then
						for _, obj in ipairs(res) do
							if obj:IsA("Shirt") then
								obj.Parent = char
								applied = true
								break
							end
						end
					end
					if not applied then
						local s = Instance.new("Shirt", char)
						s.Name = "Shirt"
						s.ShirtTemplate = "rbxassetid://" .. tostring(description.Shirt)
					end
				end)
			end

			if rawPantsAttr and rawPantsAttr ~= "" then
				local p = Instance.new("Pants", char)
				p.Name = "Pants"
				p.PantsTemplate = rawPantsAttr
			elseif description.Pants and description.Pants > 0 then
				task.spawn(function()
					local res = cached_get_obj(description.Pants)
					if current_token ~= apply_token or not char or not char.Parent then return end
					local applied = false
					if res and #res > 0 then
						for _, obj in ipairs(res) do
							if obj:IsA("Pants") then
								obj.Parent = char
								applied = true
								break
							end
						end
					end
					if not applied then
						local p = Instance.new("Pants", char)
						p.Name = "Pants"
						p.PantsTemplate = "rbxassetid://" .. tostring(description.Pants)
					end
				end)
			end

			if rawTShirtAttr and rawTShirtAttr ~= "" then
				local tg = Instance.new("ShirtGraphic", char)
				tg.Name = "Shirt Graphic"
				tg.Graphic = rawTShirtAttr
			elseif description.GraphicTShirt and description.GraphicTShirt > 0 then
				task.spawn(function()
					local res = cached_get_obj(description.GraphicTShirt)
					if current_token ~= apply_token or not char or not char.Parent then return end
					local applied = false
					if res and #res > 0 then
						for _, obj in ipairs(res) do
							if obj:IsA("ShirtGraphic") then
								obj.Parent = char
								applied = true
								break
							end
						end
					end
					if not applied then
						local tg = Instance.new("ShirtGraphic", char)
						tg.Name = "Shirt Graphic"
						tg.Graphic = "rbxassetid://" .. tostring(description.GraphicTShirt)
					end
				end)
			end
		end

		-- 7. Apply Face Decal
		if head and not is_headless and not skipGenSteps then
			local existingFace = head:FindFirstChild("face") or head:FindFirstChild("Face") or Instance.new("Decal", head)
			existingFace.Name = "face"
			existingFace.Transparency = 0

			if optional_source_char and optional_source_char:FindFirstChild("Head") then
				local srcHead = optional_source_char.Head
				local srcFace = srcHead:FindFirstChild("face") or srcHead:FindFirstChild("Face") or srcHead:FindFirstChildOfClass("Decal")
				if srcFace and srcFace:IsA("Decal") and srcFace.Transparency < 1 and srcFace.Texture ~= "" then
					existingFace.Name = srcFace.Name
					existingFace.Texture = srcFace.Texture
					existingFace.Color3 = srcFace.Color3
					existingFace.Transparency = srcFace.Transparency
				else
					if default_avatar_state.has_face_decal and default_avatar_state.face_texture then
						existingFace.Texture = default_avatar_state.face_texture
						existingFace.Transparency = (default_avatar_state.face_transparency ~= nil and default_avatar_state.face_transparency < 1 and default_avatar_state.face_transparency) or 0
					elseif not description.Head or description.Head == 0 then
						existingFace.Texture = "rbxasset://textures/face.png"
						existingFace.Transparency = 0
					else
						safe_destroy_item(existingFace)
					end
				end
			else
				local rawFaceAttr = description:GetAttribute("NVL_FaceTexture")
				if rawFaceAttr and rawFaceAttr ~= "" then
					existingFace.Texture = rawFaceAttr
					existingFace.Transparency = 0
				elseif description.Face and description.Face > 0 then
					task.spawn(function()
						local res = cached_get_obj(description.Face)
						if current_token ~= apply_token or not head or not head.Parent then return end
						local f = head:FindFirstChild("face") or head:FindFirstChild("Face") or existingFace
						if res and #res > 0 then
							local decal = res[1]:IsA("Decal") and res[1] or res[1]:FindFirstChildOfClass("Decal")
							if decal and decal.Texture ~= "" then
								f.Texture = decal.Texture
								f.Transparency = 0
								return
							end
						end
						f.Texture = "rbxassetid://" .. tostring(description.Face)
						f.Transparency = 0
					end)
				else
					if default_avatar_state.has_face_decal and default_avatar_state.face_texture then
						existingFace.Texture = default_avatar_state.face_texture
						existingFace.Transparency = (default_avatar_state.face_transparency ~= nil and default_avatar_state.face_transparency < 1 and default_avatar_state.face_transparency) or 0
					elseif not description.Head or description.Head == 0 then
						existingFace.Texture = "rbxasset://textures/face.png"
						existingFace.Transparency = 0
					else
						safe_destroy_item(existingFace)
					end
				end
			end
		end

		-- 8. Apply Accessories & Rebuild WrapLayers sau khi gắn xong
		if skipGenSteps then
			-- Already welded & WrapLayer-rebuilt from CreateHumanoidModelFromDescription
		elseif optional_source_char then
			for _, item in ipairs(optional_source_char:GetChildren()) do
				if item:IsA("Accessory") then
					pcall(function()
						item.Archivable = true
						local clonedAcc = item:Clone()
						if clonedAcc then
							local h = clonedAcc:FindFirstChild("Handle")
							local wl = h and h:FindFirstChildOfClass("WrapLayer")
							local accSpec = nil
							if wl then
								accSpec = {
									Order = wl.Order,
									Puffiness = wl.Puffiness,
									IsLayered = true,
									AccessoryType = clonedAcc.AccessoryType,
								}
							end
							weld_accessory_to_char(clonedAcc, char, head, accSpec, nil)
						end
					end)
				end
			end
			realign_and_rebuild_layered_clothing(char)
		else
			local ok_acc, accList = pcall(function() return description:GetAccessories(true) end)
			if ok_acc and type(accList) == "table" then
				for _, accData in ipairs(accList) do
					if accData.AssetId == 17797342887 then
						continue
					end
					task.spawn(function()
						local res = cached_get_obj(accData.AssetId)
						if current_token ~= apply_token or not char or not char.Parent then return end
						if res and #res > 0 then
							local inst = (res[1]:IsA("Accessory") and res[1]) or res[1]:FindFirstChildWhichIsA("Accessory", true)
							if inst and inst:IsA("Accessory") then
								weld_accessory_to_char(inst, char, head, accData, nil)
								realign_and_rebuild_layered_clothing(char)
								if _NVL_CC_Bridge and _NVL_CC_Bridge.apply_scales_if_needed then
									_NVL_CC_Bridge.apply_scales_if_needed()
								end
							end
						end
					end)
				end
			end
		end

		if _NVL_CC_Bridge and _NVL_CC_Bridge.reset_scale_cache then
			_NVL_CC_Bridge.reset_scale_cache()
		end
		if _NVL_CC_Bridge and _NVL_CC_Bridge.apply_scales_if_needed then
			_NVL_CC_Bridge.apply_scales_if_needed()
		end

		-- 9. Universal Locomotion Engine (0ms direct copy when optional_source_char is provided; skips network GetObjects!)
		task.spawn(function()
			local customAnimIds = {
				run  = "http://www.roblox.com/asset/?id=10921240218",
				walk = "http://www.roblox.com/asset/?id=10921240218",
				idle = "http://www.roblox.com/asset/?id=10921230744",
				jump = "http://www.roblox.com/asset/?id=10921242013",
				fall = "http://www.roblox.com/asset/?id=10921241244",
			}

			if optional_source_char then
				local srcAnim = optional_source_char:FindFirstChild("Animate")
				if srcAnim then
					local function getDirectAnimUri(slotName)
						local slot = srcAnim:FindFirstChild(slotName)
						if slot then
							for _, c in ipairs(slot:GetChildren()) do
								if c:IsA("Animation") and c.AnimationId ~= "" then
									return c.AnimationId
								end
							end
						end
						return nil
					end
					customAnimIds.idle = getDirectAnimUri("idle") or customAnimIds.idle
					customAnimIds.run  = getDirectAnimUri("run") or getDirectAnimUri("walk") or customAnimIds.run
					customAnimIds.walk = getDirectAnimUri("walk") or customAnimIds.run
					customAnimIds.jump = getDirectAnimUri("jump") or customAnimIds.jump
					customAnimIds.fall = getDirectAnimUri("fall") or customAnimIds.fall
				end
			elseif not charIsR6 then
				local function extractFirstAnimId(assetId, slotName)
					if not assetId or assetId <= 0 then return nil end
					-- Fast-path for known direct Animation AssetIds (skips GetObjects completely!)
					if assetId == 10921240218 or assetId == 10921230744 or assetId == 10921242013 or assetId == 10921241244 then
						return "http://www.roblox.com/asset/?id=" .. tostring(assetId)
					end
					local res = cached_get_obj(assetId)
					if res and #res > 0 then
						local root = res[1]
						local slotFolder = root:FindFirstChild(slotName)
						if not slotFolder then
							for _, child in ipairs(root:GetChildren()) do
								if (child:IsA("StringValue") or child:IsA("Folder")) and child.Name:lower() == slotName:lower() then
									slotFolder = child
									break
								end
							end
						end
						if slotFolder then
							for _, c in ipairs(slotFolder:GetChildren()) do
								if c:IsA("Animation") and c.AnimationId ~= "" then
									return c.AnimationId
								end
							end
						end
						if root:IsA("Animation") and root.AnimationId ~= "" then
							return root.AnimationId
						end
					end
					return "http://www.roblox.com/asset/?id=" .. tostring(assetId)
				end

				if description.RunAnimation and description.RunAnimation > 0 then
					local ext = extractFirstAnimId(description.RunAnimation, "run")
					if ext then customAnimIds.run = ext end
				elseif description.WalkAnimation and description.WalkAnimation > 0 then
					local ext = extractFirstAnimId(description.WalkAnimation, "walk")
					if ext then customAnimIds.run = ext end
				end
				if description.IdleAnimation and description.IdleAnimation > 0 then
					local ext = extractFirstAnimId(description.IdleAnimation, "idle")
					if ext then customAnimIds.idle = ext end
				end
				if description.JumpAnimation and description.JumpAnimation > 0 then
					local ext = extractFirstAnimId(description.JumpAnimation, "jump")
					if ext then customAnimIds.jump = ext end
				end
				if description.FallAnimation and description.FallAnimation > 0 then
					local ext = extractFirstAnimId(description.FallAnimation, "fall")
					if ext then customAnimIds.fall = ext end
				end
			end

			if current_token == apply_token and char and char.Parent then
				if flags["enable_animation"] ~= false and flags["custom_char_enable_animation"] ~= false then
					start_action_locomotion(char, customAnimIds, srcIsR6)
				else
					stop_action_locomotion(char)
					local anim = char:FindFirstChild("Animate")
					if anim then anim.Disabled = false end
				end
			end
		end)

		-- 10. Rig Realignment & Dynamic HipHeight Stabilization
		align_joints(char, optional_source_char)

		if is_korblox_skin then
			apply_v2uni_korblox(char)
		end

		recalculate_and_fix_hipheight(char)

		task.spawn(function()
			game:GetService("RunService").Stepped:Wait()
			if current_token == apply_token and char and char.Parent then
				align_joints(char, optional_source_char)
				if is_korblox_skin then
					apply_v2uni_korblox(char)
				end
				recalculate_and_fix_hipheight(char)
				realign_and_rebuild_layered_clothing(char)
			end
		end)

		-- Chốt kiểm tra lại HipHeight sau 0.15s và 0.4s (đảm bảo khi mạng chậm, gói LeftLeg/RightLeg vừa tải xong vẫn được tính lại HipHeight chuẩn 100%)
		task.delay(0.15, function()
			if current_token == apply_token and char and char.Parent and humanoid and humanoid.Parent then
				recalculate_and_fix_hipheight(char)
				humanoid:ChangeState(Enum.HumanoidStateType.Landed)
			end
		end)
		task.delay(0.4, function()
			if current_token == apply_token and char and char.Parent and humanoid and humanoid.Parent then
				recalculate_and_fix_hipheight(char)
			end
		end)
	end
	getgenv().apply_custom_character = apply_custom_character

	local AvatarCopier = {}

	local ENUM_TO_RBM_ASSET_TYPE = {
		[Enum.AccessoryType.Hat] = "Hat",
		[Enum.AccessoryType.Hair] = "HairAccessory",
		[Enum.AccessoryType.Face] = "FaceAccessory",
		[Enum.AccessoryType.Neck] = "NeckAccessory",
		[Enum.AccessoryType.Shoulder] = "ShoulderAccessory",
		[Enum.AccessoryType.Front] = "FrontAccessory",
		[Enum.AccessoryType.Back] = "BackAccessory",
		[Enum.AccessoryType.Waist] = "WaistAccessory",
		[Enum.AccessoryType.TShirt] = "TShirtAccessory",
		[Enum.AccessoryType.Shirt] = "ShirtAccessory",
		[Enum.AccessoryType.Pants] = "PantsAccessory",
		[Enum.AccessoryType.Jacket] = "JacketAccessory",
		[Enum.AccessoryType.Sweater] = "SweaterAccessory",
		[Enum.AccessoryType.Shorts] = "ShortsAccessory",
		[Enum.AccessoryType.DressSkirt] = "DressSkirtAccessory",
		[Enum.AccessoryType.Eyebrow] = "EyebrowAccessory",
		[Enum.AccessoryType.Eyelash] = "EyelashAccessory",
	}

	local function color3_to_hex(col)
		if typeof(col) ~= "Color3" then return "#FFFFFF" end
		return string.format(
			"#%02X%02X%02X",
			math.clamp(math.round(col.R * 255), 0, 255),
			math.clamp(math.round(col.G * 255), 0, 255),
			math.clamp(math.round(col.B * 255), 0, 255)
		)
	end

	-- 5.1. Trich xuat HumanoidDescription & Data tu Model nhan vat bat ky trong Server
	function AvatarCopier.ExtractAppearance(targetModel)
		if not targetModel or not targetModel:IsA("Model") then return nil, nil end
		local hum = targetModel:FindFirstChildOfClass("Humanoid")
		local head = targetModel:FindFirstChild("Head")
		if not hum or not head then return nil, nil end

		local ok, desc = pcall(function()
			return hum:GetAppliedDescription()
		end)
		if not ok or not desc then return nil, nil end

		local accSpecs = {}
		local classicIds = {}
		local ok_acc, rawAccs = pcall(function()
			return desc:GetAccessories(true)
		end)
		if ok_acc and type(rawAccs) == "table" then
			for _, item in ipairs(rawAccs) do
				local aid = tonumber(item.AssetId) or 0
				if aid > 0 then
					table.insert(accSpecs, {
						AssetId = aid,
						AccessoryType = item.AccessoryType,
						IsLayered = item.IsLayered == true,
						Order = item.Order or 0,
						Puffiness = item.Puffiness,
						Position = item.Position,
						Rotation = item.Rotation,
						Scale = item.Scale,
					})
					if not item.IsLayered then
						table.insert(classicIds, aid)
					end
				end
			end
		end

		local structuredData = {
			RigType = hum.RigType,
			Shirt = desc.Shirt,
			Pants = desc.Pants,
			GraphicTShirt = desc.GraphicTShirt,
			Face = desc.Face,
			Head = desc.Head,
			Torso = desc.Torso,
			LeftArm = desc.LeftArm,
			RightArm = desc.RightArm,
			LeftLeg = desc.LeftLeg,
			RightLeg = desc.RightLeg,
			Animations = {
				Idle = desc.IdleAnimation,
				Walk = desc.WalkAnimation,
				Run = desc.RunAnimation,
				Jump = desc.JumpAnimation,
				Fall = desc.FallAnimation,
				Climb = desc.ClimbAnimation,
				Swim = desc.SwimAnimation,
			},
			BodyColors = {
				HeadColor3 = desc.HeadColor,
				TorsoColor3 = desc.TorsoColor,
				LeftArmColor3 = desc.LeftArmColor,
				RightArmColor3 = desc.RightArmColor,
				LeftLegColor3 = desc.LeftLegColor,
				RightLegColor3 = desc.RightLegColor,
			},
			Scales = {
				HeightScale = desc.HeightScale,
				WidthScale = desc.WidthScale,
				HeadScale = desc.HeadScale,
				DepthScale = desc.DepthScale,
				BodyTypeScale = desc.BodyTypeScale,
				ProportionScale = desc.ProportionScale,
			},
			Accessories = accSpecs,
			ClassicAssetIds = classicIds,
		}

		return structuredData, desc
	end

	-- 5.2. Copy truc tiep ngoai hinh cua 1 Model trong Server de len LocalPlayer (Tuong thich Snapshot/Restore)
	function AvatarCopier.ApplyLocal(targetModel)
		local lp = LocalPlayer
		if not lp or not lp.Character or not targetModel or targetModel == lp.Character then
			return false
		end

		local _, desc = AvatarCopier.ExtractAppearance(targetModel)
		if desc then
			-- Su dung chung pipeline apply_custom_character kem source_char de clone phu kien tuc thi (0ms network wait)
			apply_custom_character(desc, targetModel)
			return true
		end

		return false
	end

	-- 5.3. Xuat ra bang Asset List & JSON tuong thich 100% voi dinh dang .rbm cua NVL.lua
	function AvatarCopier.ExportToAssetList(targetModel)
		local data, _ = AvatarCopier.ExtractAppearance(targetModel)
		if not data then return {} end

		local allAssetIds = {}
		local rbmAssets = {}

		local function pushAsset(id, typeName, orderNum, puffiness, isLayered)
			if id and tonumber(id) and tonumber(id) > 0 then
				local numId = tonumber(id)
				table.insert(allAssetIds, numId)
				local entry = {
					id = numId,
					assetType = { name = typeName }
				}
				local meta = {}
				if orderNum then meta.order = orderNum end
				if puffiness then meta.puffiness = puffiness end
				if isLayered then meta.isLayered = isLayered end
				if next(meta) ~= nil then
					entry.meta = meta
				end
				table.insert(rbmAssets, entry)
			end
		end

		pushAsset(data.Shirt, "Shirt")
		pushAsset(data.Pants, "Pants")
		pushAsset(data.GraphicTShirt, "TShirt")
		pushAsset(data.Face, "Face")
		pushAsset(data.Head, "Head")
		pushAsset(data.Torso, "Torso")
		pushAsset(data.RightArm, "RightArm")
		pushAsset(data.LeftArm, "LeftArm")
		pushAsset(data.RightLeg, "RightLeg")
		pushAsset(data.LeftLeg, "LeftLeg")

		pushAsset(data.Animations.Idle, "IdleAnimation")
		pushAsset(data.Animations.Walk, "WalkAnimation")
		pushAsset(data.Animations.Run, "RunAnimation")
		pushAsset(data.Animations.Jump, "JumpAnimation")
		pushAsset(data.Animations.Fall, "FallAnimation")
		pushAsset(data.Animations.Climb, "ClimbAnimation")
		pushAsset(data.Animations.Swim, "SwimAnimation")

		for _, acc in ipairs(data.Accessories) do
			local rbmType = ENUM_TO_RBM_ASSET_TYPE[acc.AccessoryType] or "Hat"
			pushAsset(acc.AssetId, rbmType, acc.Order, acc.Puffiness, acc.IsLayered)
		end

		-- Cau truc rbmPayload khop chinh xac voi ham build_description_from_rbm_data(data) trong source cua ban
		local rbmCompatibleTable = {
			avatarData = {
				scales = {
					height = data.Scales.HeightScale,
					width = data.Scales.WidthScale,
					head = data.Scales.HeadScale,
					depth = data.Scales.DepthScale,
					proportion = data.Scales.ProportionScale,
					bodyType = data.Scales.BodyTypeScale,
				},
				bodyColor3s = {
					headColor3 = color3_to_hex(data.BodyColors.HeadColor3),
					torsoColor3 = color3_to_hex(data.BodyColors.TorsoColor3),
					rightArmColor3 = color3_to_hex(data.BodyColors.RightArmColor3),
					leftArmColor3 = color3_to_hex(data.BodyColors.LeftArmColor3),
					rightLegColor3 = color3_to_hex(data.BodyColors.RightLegColor3),
					leftLegColor3 = color3_to_hex(data.BodyColors.LeftLegColor3),
				},
				assets = rbmAssets,
			},
			AllAssetIds = allAssetIds,
		}

		return rbmCompatibleTable
	end

	-- 5.4. Luu truc tiep Outfit cua bat ky Player nao trong Server thanh file .rbm vao thu muc Character
	function AvatarCopier.SaveTargetToRbmFile(targetPlayerOrModel, customTag)
		local model = nil
		local uid = "0"
		local uname = "CopiedOutfit"

		if typeof(targetPlayerOrModel) == "Instance" then
			if targetPlayerOrModel:IsA("Player") then
				model = targetPlayerOrModel.Character
				uid = tostring(targetPlayerOrModel.UserId)
				uname = targetPlayerOrModel.Name
			elseif targetPlayerOrModel:IsA("Model") then
				model = targetPlayerOrModel
				uname = targetPlayerOrModel.Name
				local p = Players:GetPlayerFromCharacter(model)
				if p then
					uid = tostring(p.UserId)
					uname = p.Name
				end
			end
		end

		if not model or not writefile then return false, nil end
		local exported = AvatarCopier.ExportToAssetList(model)
		if not exported or not exported.avatarData then return false, nil end

		local ok_json, jsonStr = pcall(function()
			return game:GetService("HttpService"):JSONEncode(exported)
		end)
		if not ok_json or not jsonStr then return false, nil end

		local dir = (library and library.directory and (library.directory .. "/Character")) or "Character"
		if isfolder and not isfolder(dir) and makefolder then
			pcall(makefolder, dir)
		end

		local tagSuffix = (customTag and customTag ~= "" and ("_" .. customTag .. "_")) or ""
		local fileName = string.format("%s_%s%s.rbm", uid, uname, tagSuffix)
		local fullPath = dir .. "/" .. fileName

		local ok_write = pcall(writefile, fullPath, jsonStr)
		if ok_write and library and library.notification then
			library:notification({ text = "💾 Saved Outfit to RBM: " .. fileName, time = 3.5 })
		end
		return ok_write, fileName
	end

	getgenv().NVL_AvatarCopier = AvatarCopier
	end

	local function get_rbm_file_list()
		local found = {}
		local search_dirs = {
			library.directory .. "/FilePlusPlus",
			library.directory .. "/Character",
			"inactivity/Character",
			"assets/Character",
			"assest/Character",
			"Character"
		}
		local seen_ids = {}
		local dup_alerted = {}
		for _, char_dir in ipairs(search_dirs) do
			if isfolder and isfolder(char_dir) and listfiles then
				pcall(function()
					for _, f in ipairs(listfiles(char_dir)) do
						local fn = string.match(f, "([^/\\]+%.rbm)$")
						if fn and not table.find(found, fn) then
							table.insert(found, fn)
							local uid = fn:match("^(%d+)_")
							if uid then
								if seen_ids[uid] and not dup_alerted[uid] then
									dup_alerted[uid] = true
									task.defer(function()
										library:notification({ text = "⚠️ Duplicate ID in File: " .. uid .. " (" .. seen_ids[uid] .. " & " .. fn .. ")", time = 4 })
									end)
								else
									seen_ids[uid] = fn
								end
							end
						end
					end
				end)
			end
		end
		for i, fn in ipairs(found) do
			local clean = fn:gsub("^[%s*⭐★]+", "")
			local uid = clean:match("^(%d+)")
			if (uid and nvl_fav_ctx and nvl_fav_ctx.is_favourite and nvl_fav_ctx.is_favourite(uid)) or (nvl_fav_ctx and nvl_fav_ctx.is_favourite and nvl_fav_ctx.is_favourite(clean)) then
				if not fn:find("⭐") then
					found[i] = "⭐ " .. fn
				end
			end
		end
		if nvl_fav_ctx and nvl_fav_ctx.organize_items then
			return nvl_fav_ctx.organize_items(found)
		end
		return found
	end
	if nvl_fav_ctx then nvl_fav_ctx.get_rbm_file_list = get_rbm_file_list end

	local function build_description_from_rbm_data(data)
		if not data then return nil end
		local av = data.avatarData or data
		if not av then return nil end

		local ok_create, desc = pcall(function() return Instance.new("HumanoidDescription") end)
		if not ok_create or not desc then return nil end

		pcall(function()
			if av.scales then
				if av.scales.height then desc.HeightScale = tonumber(av.scales.height) or 1 end
				if av.scales.width then desc.WidthScale = tonumber(av.scales.width) or 1 end
				if av.scales.head then desc.HeadScale = tonumber(av.scales.head) or 1 end
				if av.scales.depth then desc.DepthScale = tonumber(av.scales.depth) or 1 end
				if av.scales.proportion then desc.ProportionScale = tonumber(av.scales.proportion) or 0 end
				if av.scales.bodyType then desc.BodyTypeScale = tonumber(av.scales.bodyType) or 0 end
			end

			local function parse_hex(h)
				if not h then return nil end
				if typeof and typeof(h) == "Color3" then return h end
				if type(h) == "string" then
					local clean = h:gsub("^#", "")
					if #clean == 6 and clean:match("^%x+$") then
						local ok, col = pcall(function() return Color3.fromHex(clean) end)
						if ok and col then return col end
					end
				end
				return nil
			end

			local function parse_color(c)
				if not c then return nil end
				if typeof and typeof(c) == "Color3" then return c end
				if type(c) == "string" then
					local clean = c:gsub("^#", "")
					if #clean == 6 and clean:match("^%x+$") then
						local ok, col = pcall(function() return Color3.fromHex(clean) end)
						if ok and col then return col end
					end
					local ok_bc, bc = pcall(function() return BrickColor.new(c) end)
					if ok_bc and bc then return bc.Color end
				end
				if tonumber(c) then
					local ok_bc, bc = pcall(function() return BrickColor.new(tonumber(c)) end)
					if ok_bc and bc then return bc.Color end
				end
				return nil
			end

			if av.bodyColor3s then
				local hc = parse_hex(av.bodyColor3s.headColor3 or av.bodyColor3s.HeadColor3)
				local tc = parse_hex(av.bodyColor3s.torsoColor3 or av.bodyColor3s.TorsoColor3)
				local rac = parse_hex(av.bodyColor3s.rightArmColor3 or av.bodyColor3s.RightArmColor3)
				local lac = parse_hex(av.bodyColor3s.leftArmColor3 or av.bodyColor3s.LeftArmColor3)
				local rlc = parse_hex(av.bodyColor3s.rightLegColor3 or av.bodyColor3s.RightLegColor3)
				local llc = parse_hex(av.bodyColor3s.leftLegColor3 or av.bodyColor3s.LeftLegColor3)
				if hc then desc.HeadColor = hc end
				if tc then desc.TorsoColor = tc end
				if rac then desc.RightArmColor = rac end
				if lac then desc.LeftArmColor = lac end
				if rlc then desc.RightLegColor = rlc end
				if llc then desc.LeftLegColor = llc end
			elseif av.bodyColors then
				local hc = parse_color(av.bodyColors.headColor or av.bodyColors.headColor3 or av.bodyColors.headColorId)
				local tc = parse_color(av.bodyColors.torsoColor or av.bodyColors.torsoColor3 or av.bodyColors.torsoColorId)
				local rac = parse_color(av.bodyColors.rightArmColor or av.bodyColors.rightArmColor3 or av.bodyColors.rightArmColorId)
				local lac = parse_color(av.bodyColors.leftArmColor or av.bodyColors.leftArmColor3 or av.bodyColors.leftArmColorId)
				local rlc = parse_color(av.bodyColors.rightLegColor or av.bodyColors.rightLegColor3 or av.bodyColors.rightLegColorId)
				local llc = parse_color(av.bodyColors.leftLegColor or av.bodyColors.leftLegColor3 or av.bodyColors.leftLegColorId)
				if hc then desc.HeadColor = hc end
				if tc then desc.TorsoColor = tc end
				if rac then desc.RightArmColor = rac end
				if lac then desc.LeftArmColor = lac end
				if rlc then desc.RightLegColor = rlc end
				if llc then desc.LeftLegColor = llc end
			else
				local defSkin = Color3.fromRGB(232, 185, 149)
				desc.HeadColor = defSkin; desc.TorsoColor = defSkin
				desc.LeftArmColor = defSkin; desc.RightArmColor = defSkin
				desc.LeftLegColor = defSkin; desc.RightLegColor = defSkin
			end

			if tonumber(av.shirt) and tonumber(av.shirt) > 0 then desc.Shirt = tonumber(av.shirt) end
			if tonumber(av.pants) and tonumber(av.pants) > 0 then desc.Pants = tonumber(av.pants) end
			if tonumber(av.graphicTShirt) and tonumber(av.graphicTShirt) > 0 then desc.GraphicTShirt = tonumber(av.graphicTShirt) end
			if tonumber(av.face) and tonumber(av.face) > 0 then desc.Face = tonumber(av.face) end
			if tonumber(av.head) and tonumber(av.head) > 0 then desc.Head = tonumber(av.head) end
			if tonumber(av.torso) and tonumber(av.torso) > 0 then desc.Torso = tonumber(av.torso) end
			if tonumber(av.leftArm) and tonumber(av.leftArm) > 0 then desc.LeftArm = tonumber(av.leftArm) end
			if tonumber(av.rightArm) and tonumber(av.rightArm) > 0 then desc.RightArm = tonumber(av.rightArm) end
			if tonumber(av.leftLeg) and tonumber(av.leftLeg) > 0 then desc.LeftLeg = tonumber(av.leftLeg) end
			if tonumber(av.rightLeg) and tonumber(av.rightLeg) > 0 then desc.RightLeg = tonumber(av.rightLeg) end

			local accTypeMap = {
				Hat = Enum.AccessoryType.Hat,
				HairAccessory = Enum.AccessoryType.Hair,
				FaceAccessory = Enum.AccessoryType.Face,
				NeckAccessory = Enum.AccessoryType.Neck,
				ShoulderAccessory = Enum.AccessoryType.Shoulder,
				FrontAccessory = Enum.AccessoryType.Front,
				BackAccessory = Enum.AccessoryType.Back,
				WaistAccessory = Enum.AccessoryType.Waist,
				TShirtAccessory = Enum.AccessoryType.TShirt,
				ShirtAccessory = Enum.AccessoryType.Shirt,
				PantsAccessory = Enum.AccessoryType.Pants,
				JacketAccessory = Enum.AccessoryType.Jacket,
				SweaterAccessory = Enum.AccessoryType.Sweater,
				ShortsAccessory = Enum.AccessoryType.Shorts,
				LeftShoeAccessory = Enum.AccessoryType.LeftShoe,
				RightShoeAccessory = Enum.AccessoryType.RightShoe,
				LeftShoe = Enum.AccessoryType.LeftShoe,
				RightShoe = Enum.AccessoryType.RightShoe,
				DressSkirtAccessory = Enum.AccessoryType.DressSkirt,
				EyebrowAccessory = Enum.AccessoryType.Eyebrow,
				EyelashAccessory = Enum.AccessoryType.Eyelash,
			}

			local accTable = {}
			if av.assets and type(av.assets) == "table" then
				for _, asset in ipairs(av.assets) do
					local aid = tonumber(asset.id)
					local atype = asset.assetType and asset.assetType.name
					if aid and atype then
						if atype == "Shirt" then
							desc.Shirt = aid
						elseif atype == "Pants" then
							desc.Pants = aid
						elseif atype == "T-Shirt" or atype == "GraphicTShirt" or atype == "TShirt" then
							desc.GraphicTShirt = aid
						elseif atype == "Face" then
							desc.Face = aid
						elseif atype == "Head" or atype == "DynamicHead" then
							desc.Head = aid
						elseif atype == "Torso" then
							desc.Torso = aid
						elseif atype == "RightArm" then
							desc.RightArm = aid
						elseif atype == "LeftArm" then
							desc.LeftArm = aid
						elseif atype == "RightLeg" then
							desc.RightLeg = aid
						elseif atype == "LeftLeg" then
							desc.LeftLeg = aid
						elseif atype == "ClimbAnimation" then
							desc.ClimbAnimation = aid
						elseif atype == "FallAnimation" then
							desc.FallAnimation = aid
						elseif atype == "IdleAnimation" then
							desc.IdleAnimation = aid
						elseif atype == "JumpAnimation" then
							desc.JumpAnimation = aid
						elseif atype == "RunAnimation" then
							desc.RunAnimation = aid
						elseif atype == "SwimAnimation" then
							desc.SwimAnimation = aid
						elseif atype == "WalkAnimation" then
							desc.WalkAnimation = aid
						elseif atype == "MoodAnimation" then
							desc.MoodAnimation = aid
						else
							local accEnum = accTypeMap[atype] or Enum.AccessoryType.Hat
							local orderNum = asset.meta and tonumber(asset.meta.order)
							local puffiness = asset.meta and tonumber(asset.meta.puffiness)
							local isLayered = (asset.meta and asset.meta.isLayered) or (orderNum ~= nil) or (puffiness ~= nil)
							local entry = {
								AssetId = aid,
								AccessoryType = accEnum,
								Order = orderNum or 0,
							}
							if puffiness then entry.Puffiness = puffiness end
							if isLayered then entry.IsLayered = true end
							table.insert(accTable, entry)
						end
					end
				end
			end
			if #accTable > 0 and desc.SetAccessories then
				pcall(function() desc:SetAccessories(accTable, true) end)
			end
		end)

		return desc
	end

	local rbm_desc_cache = {}
	local function invalidate_rbm_cache(fileName)
		if not fileName then
			table.clear(rbm_desc_cache)
			return
		end
		local clean = tostring(fileName):gsub("^[%s*⭐★]+", ""):match("([^/\\]+)$") or tostring(fileName)
		if not clean:match("%.rbm$") then clean = clean .. ".rbm" end
		rbm_desc_cache[clean] = nil
	end
	local function load_description_from_rbm(target_str)
		if not target_str or target_str == "" then return nil end
		local raw = tostring(target_str):gsub("^[%s*⭐★]+", "")
		local bracket_stripped = raw:gsub("^%s*%b[]%s*", ""):gsub("%s+%-%s+[^%-]+$", ""):gsub("^%s+", ""):gsub("%s+$", "")
		local clean_name = bracket_stripped:match("([^/\\]+%.rbm)$") or bracket_stripped:match("([^/\\]+)$") or bracket_stripped
		if not clean_name:match("%.rbm$") then
			clean_name = clean_name .. ".rbm"
		end

		if rbm_desc_cache[clean_name] then
			return rbm_desc_cache[clean_name]
		end

		local search_dirs = {
			library.directory .. "/IngameCopier",
			library.directory .. "/Character",
			library.directory .. "/FilePlusPlus",
			"inactivity/IngameCopier",
			"inactivity/Character",
			"inactivity/FilePlusPlus",
			"assets/Character",
			"assest/Character",
			"IngameCopier",
			"FilePlusPlus",
			"Character"
		}

		local content = nil

		-- Direct path check
		if isfile and isfile(raw) and readfile then
			local ok, c = pcall(readfile, raw)
			if ok and c and c ~= "" then content = c end
		end

		-- Search across all character directories
		if not content and isfile and readfile then
			for _, sdir in ipairs(search_dirs) do
				local test_p = sdir .. "/" .. clean_name
				if isfile(test_p) then
					local ok, c = pcall(readfile, test_p)
					if ok and c and c ~= "" then
						content = c
						break
					end
				end
			end
		end

		-- Search by numeric User ID prefix across directories
		if not content and isfolder and listfiles and readfile then
			local num_id = clean_name:match("^(%d+)")
			if num_id then
				for _, sdir in ipairs(search_dirs) do
					if isfolder(sdir) then
						pcall(function()
							for _, f in ipairs(listfiles(sdir)) do
								local base_f = f:match("([^/\\]+%.rbm)$")
								if base_f and base_f:find(num_id, 1, true) then
									if isfile(f) then
										local ok, c = pcall(readfile, f)
										if ok and c and c ~= "" then
											content = c
											break
										end
									end
								end
							end
						end)
						if content then break end
					end
				end
			end
		end

		-- Fallback to remote GitHub repository
		if not content and game and game.HttpGet then
			local gh_url = "https://raw.githubusercontent.com/koli0463/liuuuzuuu/main/assets/Character/" .. clean_name
			local ok, c = pcall(function() return game:HttpGet(gh_url) end)
			if ok and c and c ~= "" and not c:find("404: Not Found") then
				content = c
				pcall(function()
					local local_dest = (library.directory .. "/Character/") .. clean_name
					if writefile then writefile(local_dest, c) end
				end)
			end
		end

		if content and content ~= "" then
			local ok_dec, data = pcall(function()
				return game:GetService("HttpService"):JSONDecode(content)
			end)
			if ok_dec and type(data) == "table" then
				local desc = build_description_from_rbm_data(data)
				if desc then
					rbm_desc_cache[clean_name] = desc
					return desc
				end
			end
		end

		return nil
	end

	-- KORBLOX (HIGH-FIDELITY RESTORATION ENGINE - ZERO BLOATING)
	-- =========================================================================
	do_korblox = function(bool)
		local char = LocalPlayer and LocalPlayer.Character
		if not char then return end

		local rul = char:FindFirstChild("RightUpperLeg")
		local rll = char:FindFirstChild("RightLowerLeg")
		local rf = char:FindFirstChild("RightFoot")
		local r6_rl = char:FindFirstChild("Right Leg")

		if rul and rll and rf then
			if bool then
				if apply_v2uni_korblox then
					apply_v2uni_korblox(char)
				end
			else
				if revert_v2uni_korblox then
					revert_v2uni_korblox(char)
				end

				-- If Custom Character is active and uses a non-Korblox RightLeg package, restore that package's RightLeg mesh
				if flags["custom_character"] and active_custom_desc and active_custom_desc.RightLeg and active_custom_desc.RightLeg > 0
					and active_custom_desc.RightLeg ~= 139607718 and active_custom_desc.RightLeg ~= 139607671 and active_custom_desc.RightLeg ~= 9598310133
				then
					task.spawn(function()
						local res = cached_get_obj(active_custom_desc.RightLeg)
						if not char or not char.Parent then return end
						if res and #res > 0 then
							local pkgParts = extract_r15_package_parts(res[1])
							for _, child in ipairs(pkgParts) do
								local charPart = char:FindFirstChild(child.Name)
								if charPart and charPart:IsA("MeshPart") then
									pcall(function() charPart:ApplyMesh(child) end)
									charPart.MeshId = child.MeshId
									charPart.TextureID = child.TextureID
									charPart.Transparency = 0
								end
							end
							align_joints(char)
						end
					end)
				end
			end
		elseif r6_rl then
			if bool then
				local cm = char:FindFirstChild("KorbloxCharacterMesh") or Instance.new("CharacterMesh")
				cm.Name = "KorbloxCharacterMesh"
				cm.BodyPart = Enum.BodyPart.RightLeg
				cm.MeshId = 101851696
				cm.OverlayTextureId = 902843398
				cm.Parent = char
			else
				local cm = char:FindFirstChild("KorbloxCharacterMesh")
				if cm then safe_destroy_item(cm) end
			end
		end
	end
		local ENUM_TO_SHORT_TAG = {
			[Enum.AccessoryType.Hat] = "Hat",
			[Enum.AccessoryType.Hair] = "Hair",
			[Enum.AccessoryType.Face] = "Face",
			[Enum.AccessoryType.Neck] = "Neck",
			[Enum.AccessoryType.Shoulder] = "Shoulder",
			[Enum.AccessoryType.Front] = "Front",
			[Enum.AccessoryType.Back] = "Back",
			[Enum.AccessoryType.Waist] = "Waist",
			[Enum.AccessoryType.TShirt] = "3D-TShirt",
			[Enum.AccessoryType.Shirt] = "3D-Shirt",
			[Enum.AccessoryType.Pants] = "3D-Pants",
			[Enum.AccessoryType.Jacket] = "Jacket",
			[Enum.AccessoryType.Sweater] = "Sweater",
			[Enum.AccessoryType.Shorts] = "Shorts",
			[Enum.AccessoryType.LeftShoe] = "LeftShoe",
			[Enum.AccessoryType.RightShoe] = "RightShoe",
			[Enum.AccessoryType.DressSkirt] = "Dress",
			[Enum.AccessoryType.Eyebrow] = "Eyebrow",
			[Enum.AccessoryType.Eyelash] = "Eyelash",
		}

		local ENUM_TO_RBM_NAME = {
			[Enum.AccessoryType.Hat] = "Hat",
			[Enum.AccessoryType.Hair] = "HairAccessory",
			[Enum.AccessoryType.Face] = "FaceAccessory",
			[Enum.AccessoryType.Neck] = "NeckAccessory",
			[Enum.AccessoryType.Shoulder] = "ShoulderAccessory",
			[Enum.AccessoryType.Front] = "FrontAccessory",
			[Enum.AccessoryType.Back] = "BackAccessory",
			[Enum.AccessoryType.Waist] = "WaistAccessory",
			[Enum.AccessoryType.TShirt] = "TShirtAccessory",
			[Enum.AccessoryType.Shirt] = "ShirtAccessory",
			[Enum.AccessoryType.Pants] = "PantsAccessory",
			[Enum.AccessoryType.Jacket] = "JacketAccessory",
			[Enum.AccessoryType.Sweater] = "SweaterAccessory",
			[Enum.AccessoryType.Shorts] = "ShortsAccessory",
			[Enum.AccessoryType.LeftShoe] = "LeftShoeAccessory",
			[Enum.AccessoryType.RightShoe] = "RightShoeAccessory",
			[Enum.AccessoryType.DressSkirt] = "DressSkirtAccessory",
			[Enum.AccessoryType.Eyebrow] = "EyebrowAccessory",
			[Enum.AccessoryType.Eyelash] = "EyelashAccessory",
		}

		local RBM_NAME_TO_SHORT_TAG = {
			["Hat"] = "Hat", ["HairAccessory"] = "Hair", ["FaceAccessory"] = "Face",
			["NeckAccessory"] = "Neck", ["ShoulderAccessory"] = "Shoulder",
			["FrontAccessory"] = "Front", ["BackAccessory"] = "Back", ["WaistAccessory"] = "Waist",
			["TShirtAccessory"] = "3D-TShirt", ["ShirtAccessory"] = "3D-Shirt", ["PantsAccessory"] = "3D-Pants",
			["JacketAccessory"] = "Jacket", ["SweaterAccessory"] = "Sweater", ["ShortsAccessory"] = "Shorts",
			["LeftShoeAccessory"] = "LeftShoe", ["RightShoeAccessory"] = "RightShoe",
			["DressSkirtAccessory"] = "Dress", ["EyebrowAccessory"] = "Eyebrow", ["EyelashAccessory"] = "Eyelash",
			["Shirt"] = "Shirt", ["Pants"] = "Pants", ["TShirt"] = "T-Shirt",
			["Face"] = "Face", ["Head"] = "Head", ["Torso"] = "Torso",
			["RightArm"] = "RightArm", ["LeftArm"] = "LeftArm",
			["RightLeg"] = "RightLeg", ["LeftLeg"] = "LeftLeg",
			["IdleAnimation"] = "Anim", ["WalkAnimation"] = "Anim", ["RunAnimation"] = "Anim",
			["JumpAnimation"] = "Anim", ["FallAnimation"] = "Anim", ["ClimbAnimation"] = "Anim", ["SwimAnimation"] = "Anim",
		}

		local function c3_to_hex(col)
			if typeof(col) ~= "Color3" then return "#FFFFFF" end
			return string.format("#%02X%02X%02X",
				math.clamp(math.round(col.R * 255), 0, 255),
				math.clamp(math.round(col.G * 255), 0, 255),
				math.clamp(math.round(col.B * 255), 0, 255)
			)
		end

		local function clean_item_name(rawName)
			local s = tostring(rawName or "")
			local inside = s:match("^Accessory%s*%(%s*(.-)%s*%)$")
			if inside and inside ~= "" then return inside end
			local prefix = s:match("^Accessory%s*%(?%s*(.-)%s*%)?$")
			if prefix and prefix ~= "" then return prefix end
			return s
		end

		local item_name_cache = {}
		local pending_name_fetches = {}
		local name_fetch_listeners = {}
		local schedule_inspect_ui_refresh = nil

		local function resolve_product_name(assetId, fallback, on_resolved_cb)
			local num = tonumber(assetId)
			if not num or num <= 0 then return fallback or "Item" end
			if item_name_cache[num] then
				if on_resolved_cb then
					task.defer(on_resolved_cb, item_name_cache[num])
				end
				return item_name_cache[num]
			end
			if on_resolved_cb then
				name_fetch_listeners[num] = name_fetch_listeners[num] or {}
				table.insert(name_fetch_listeners[num], on_resolved_cb)
			end
			if not pending_name_fetches[num] then
				pending_name_fetches[num] = true
				task.spawn(function()
					local ok, info = pcall(function() return MarketplaceService:GetProductInfo(num) end)
					if ok and info and info.Name and info.Name ~= "" then
						item_name_cache[num] = info.Name
						local cbs = name_fetch_listeners[num]
						if cbs then
							for _, cb in ipairs(cbs) do
								pcall(cb, info.Name)
							end
							name_fetch_listeners[num] = nil
						end
					end
					pending_name_fetches[num] = nil
				end)
			end
			return (fallback and fallback ~= "" and fallback) or ("Asset_" .. tostring(num))
		end

		-- Extract complete Outfit from any Character Model (Supports both R15 and R6, plus optional overrideBaseDesc & serverOnly)
		local function extract_character_outfit(targetChar, targetPlr, overrideBaseDesc, serverOnly)
			if not targetChar and not overrideBaseDesc then return nil, nil, {}, "", {} end
			local hum = targetChar and targetChar:IsA("Model") and targetChar:FindFirstChildOfClass("Humanoid") or nil
			if not hum and not overrideBaseDesc then return nil, nil, {}, "", {} end

			targetPlr = targetPlr or (targetChar and game:GetService("Players"):GetPlayerFromCharacter(targetChar)) or nil

			local desc = nil
			local ok = false
			if overrideBaseDesc and typeof(overrideBaseDesc) == "Instance" and overrideBaseDesc:IsA("HumanoidDescription") then
				local okClone, cloned = pcall(function() return overrideBaseDesc:Clone() end)
				if okClone and cloned then
					desc = cloned
					ok = true
				end
			end
			if not desc and hum then
				ok, desc = pcall(function() return hum:GetAppliedDescription() end)
			end
			local has_items = ok and desc and (
				#desc:GetAccessories(true) > 0
				or (desc.Shirt and desc.Shirt > 0)
				or (desc.Pants and desc.Pants > 0)
				or (desc.Torso and desc.Torso > 0)
				or (desc.Head and desc.Head > 0)
			)
			if (not ok or not desc or not has_items) and targetPlr and not overrideBaseDesc then
				pcall(function()
					local Players = game:GetService("Players")
					local pdesc = Players:GetHumanoidDescriptionFromUserId(targetPlr.UserId)
					if pdesc then desc = pdesc end
				end)
			end
			if not desc then
				desc = Instance.new("HumanoidDescription")
			end

			if targetChar and not serverOnly then

			local charShirt = targetChar:FindFirstChildOfClass("Shirt")
			local charPants = targetChar:FindFirstChildOfClass("Pants")
			local charGraphic = targetChar:FindFirstChildOfClass("ShirtGraphic")

			if charShirt and charShirt.ShirtTemplate ~= "" then
				desc:SetAttribute("NVL_ShirtTemplate", charShirt.ShirtTemplate)
				if not desc.Shirt or desc.Shirt == 0 then
					desc.Shirt = tonumber(charShirt.ShirtTemplate:match("%d+")) or 0
				end
			end
			if charPants and charPants.PantsTemplate ~= "" then
				desc:SetAttribute("NVL_PantsTemplate", charPants.PantsTemplate)
				if not desc.Pants or desc.Pants == 0 then
					desc.Pants = tonumber(charPants.PantsTemplate:match("%d+")) or 0
			end
			end
			if charGraphic and charGraphic.Graphic ~= "" then
				desc:SetAttribute("NVL_TShirtGraphic", charGraphic.Graphic)
				if not desc.GraphicTShirt or desc.GraphicTShirt == 0 then
					desc.GraphicTShirt = tonumber(charGraphic.Graphic:match("%d+")) or 0
				end
			end

			local rul = targetChar:FindFirstChild("RightUpperLeg")
			local r6_k = targetChar:FindFirstChild("KorbloxCharacterMesh")
			local is_korblox = (
				desc.RightLeg == 139607718
				or desc.RightLeg == 139607671
				or desc.RightLeg == 9598310133
				or (rul and rul:IsA("MeshPart") and rul.MeshId:find("9598310133") ~= nil)
				or (r6_k ~= nil)
			)
			-- Check R6 CharacterMeshes for Korblox or other R6 body packages
			for _, ch in ipairs(targetChar:GetChildren()) do
				if ch:IsA("CharacterMesh") and ch.MeshId > 0 then
					if ch.MeshId == 101851696 then
						is_korblox = true
						desc.RightLeg = 139607718
					elseif ch.BodyPart == Enum.BodyPart.Torso and (not desc.Torso or desc.Torso == 0) then
						desc.Torso = (ch.MeshId == 48112070 and 82987757) or ch.MeshId
					elseif ch.BodyPart == Enum.BodyPart.LeftArm and (not desc.LeftArm or desc.LeftArm == 0) then
						desc.LeftArm = (ch.MeshId == 83001137 and 86499716) or ch.MeshId
					elseif ch.BodyPart == Enum.BodyPart.RightArm and (not desc.RightArm or desc.RightArm == 0) then
						desc.RightArm = (ch.MeshId == 83001181 and 86499698) or ch.MeshId
					elseif ch.BodyPart == Enum.BodyPart.LeftLeg and (not desc.LeftLeg or desc.LeftLeg == 0) then
						desc.LeftLeg = (ch.MeshId == 81628361 and 86499708) or ch.MeshId
					elseif ch.BodyPart == Enum.BodyPart.RightLeg and (not desc.RightLeg or desc.RightLeg == 0) then
						desc.RightLeg = (ch.MeshId == 81628308 and 86499753) or ch.MeshId
					end
				end
			end
			if is_korblox then
				desc.RightLeg = 139607718
			end

			local charHead = targetChar:FindFirstChild("Head")
			local is_headless = (
				desc.Head == 134082579
				or desc.Head == 134082578
				or desc.Head == 15093053680
				or (charHead and charHead:IsA("MeshPart") and charHead.MeshId:find("134079402"))
				or (charHead and charHead:FindFirstChildOfClass("SpecialMesh") and (charHead:FindFirstChildOfClass("SpecialMesh").MeshId:find("134079402") or charHead:FindFirstChildOfClass("SpecialMesh").Scale == Vector3.zero))
				or (targetChar ~= LocalPlayer.Character and charHead and charHead.Transparency > 0.9)
			) and true or false
			if is_headless and (not desc.Head or desc.Head == 0) then
				desc.Head = 134082579
			end
			if charHead and not is_headless then
				local faceDecal = charHead:FindFirstChild("face") or charHead:FindFirstChild("Face") or charHead:FindFirstChildOfClass("Decal")
				if faceDecal and faceDecal:IsA("Decal") and faceDecal.Texture ~= "" then
					desc:SetAttribute("NVL_FaceTexture", faceDecal.Texture)
					if not desc.Face or desc.Face == 0 then
						desc.Face = tonumber(faceDecal.Texture:match("%d+")) or 0
					end
				end
			end

			local ut = targetChar:FindFirstChild("UpperTorso")
			if (not desc.Torso or desc.Torso == 0) and ut and ut:IsA("MeshPart") then
				if ut.MeshId:find("75250324413064") then
					desc.Torso = 115745153758680
				elseif ut.MeshId:find("7430071038") or ut.MeshId:find("82987757") then
					desc.Torso = 82987757
				end
			end

			local ra = targetChar:FindFirstChild("RightUpperArm")
			if (not desc.RightArm or desc.RightArm == 0) and ra and ra:IsA("MeshPart") then
				if ra.MeshId:find("8997173999") or ra.MeshId:find("7430071041") then
					desc.RightArm = 86499698
				end
			end

			local la = targetChar:FindFirstChild("LeftUpperArm")
			if (not desc.LeftArm or desc.LeftArm == 0) and la and la:IsA("MeshPart") then
				if la.MeshId:find("8997174089") or la.MeshId:find("7430071044") then
					desc.LeftArm = 86499716
				end
			end

			local ll = targetChar:FindFirstChild("LeftUpperLeg")
			if (not desc.LeftLeg or desc.LeftLeg == 0) and ll and ll:IsA("MeshPart") then
				if ll.MeshId:find("7430071065") or ll.MeshId:find("8997173925") then
					desc.LeftLeg = 86499708
				end
			end

			local bc = targetChar:FindFirstChildOfClass("BodyColors")
			if bc then
				desc.HeadColor = bc.HeadColor3
				desc.TorsoColor = bc.TorsoColor3
				desc.LeftArmColor = bc.LeftArmColor3
				desc.RightArmColor = bc.RightArmColor3
				desc.LeftLegColor = bc.LeftLegColor3
				desc.RightLegColor = bc.RightLegColor3
			end

			local animate = targetChar:FindFirstChild("Animate")
			if animate then
				local function extractSlotId(slotName)
					local f = animate:FindFirstChild(slotName)
					if f then
						for _, c in ipairs(f:GetChildren()) do
							if c:IsA("Animation") and c.AnimationId ~= "" then
								local num = tonumber(c.AnimationId:match("%d+"))
								if num and num > 0 then return num end
							end
						end
					end
					return nil
				end
				if not desc.IdleAnimation or desc.IdleAnimation == 0 then desc.IdleAnimation = extractSlotId("idle") or 10921230744 end
				if not desc.WalkAnimation or desc.WalkAnimation == 0 then desc.WalkAnimation = extractSlotId("walk") or 10921240218 end
				if not desc.RunAnimation or desc.RunAnimation == 0 then desc.RunAnimation = extractSlotId("run") or 10921240218 end
				if not desc.JumpAnimation or desc.JumpAnimation == 0 then desc.JumpAnimation = extractSlotId("jump") or 10921242013 end
				if not desc.FallAnimation or desc.FallAnimation == 0 then desc.FallAnimation = extractSlotId("fall") or 10921241244 end
			end
			end -- end if targetChar and not serverOnly

			local rbmAssets = {}
			local inspectList = {}
			local rawIdList = {}
			local nameToIdMap = {}
			local processed_ids = {}

			local function addEntry(id, rbmType, tag, displayLabel, orderNum, puffiness, isLayered)
				local num = tonumber(id)
				if num and num > 0 and not processed_ids[num] then
					processed_ids[num] = true
					local cleanLabel = clean_item_name(displayLabel)
					if not cleanLabel or cleanLabel == "" or cleanLabel == tag or cleanLabel == rbmType then
						cleanLabel = tag
					end
					local realName = item_name_cache[num] or (cleanLabel ~= tag and cleanLabel) or resolve_product_name(num, cleanLabel, function(resolved)
						if schedule_inspect_ui_refresh then
							schedule_inspect_ui_refresh()
						end
					end)
					local formatted = string.format("[%s] %s", tag or rbmType, realName)

					local item = { id = num, name = realName, assetType = { name = rbmType } }
					local meta = {}
					if orderNum then meta.order = orderNum end
					if puffiness then meta.puffiness = puffiness end
					if isLayered then meta.isLayered = isLayered end
					if next(meta) ~= nil then item.meta = meta end
					table.insert(rbmAssets, item)

					table.insert(inspectList, formatted)
					table.insert(rawIdList, tostring(num))
					nameToIdMap[formatted] = tostring(num)
					nameToIdMap[realName] = tostring(num)
					nameToIdMap[tostring(num)] = tostring(num)
				end
			end

			-- 1. Body & Limbs
			if desc.Head and desc.Head > 0 then addEntry(desc.Head, "Head", "Head", is_headless and "Headless Head" or "Head") end
			if desc.Torso and desc.Torso > 0 then addEntry(desc.Torso, "Torso", "Torso", "Torso Package") end
			if desc.LeftArm and desc.LeftArm > 0 then addEntry(desc.LeftArm, "LeftArm", "LeftArm", "Left Arm Package") end
			if desc.RightArm and desc.RightArm > 0 then addEntry(desc.RightArm, "RightArm", "RightArm", "Right Arm Package") end
			if desc.LeftLeg and desc.LeftLeg > 0 then addEntry(desc.LeftLeg, "LeftLeg", "LeftLeg", "Left Leg Package") end
			if desc.RightLeg and desc.RightLeg > 0 then addEntry(desc.RightLeg, "RightLeg", "RightLeg", is_korblox and "Korblox Deathspeaker Right Leg" or "Right Leg Package") end

			-- 2. Clothing
			if desc.Shirt and desc.Shirt > 0 then
				addEntry(desc.Shirt, "Shirt", "Shirt", "Shirt")
			end
			if desc.Pants and desc.Pants > 0 then
				addEntry(desc.Pants, "Pants", "Pants", "Pants")
			end
			if desc.GraphicTShirt and desc.GraphicTShirt > 0 then
				addEntry(desc.GraphicTShirt, "TShirt", "T-Shirt", "T-Shirt")
			end
			if desc.Face and desc.Face > 0 then
				addEntry(desc.Face, "Face", "Face", "Face")
			end

			-- 3. Accessories (Sync live character accessories, WrapLayer order/puffiness, and accurate layered types)
			local combinedAccSpecs = {}
			local char_accessories_by_id = {}
			if targetChar and not serverOnly then
				for _, item in ipairs(targetChar:GetChildren()) do
					if item:IsA("Accessory") then
						local aid = tonumber(item:GetAttribute("AssetId") or item:GetAttribute("NVL_Wardrobe_ID"))
						if aid then
							char_accessories_by_id[aid] = item
						end
					end
				end
			end

			local ok_acc, accs = pcall(function() return desc:GetAccessories(true) end)
			local hasDescAccs = (ok_acc and type(accs) == "table" and #accs > 0)
			if hasDescAccs then
				for _, a in ipairs(accs) do
					local rbmName = ENUM_TO_RBM_NAME[a.AccessoryType] or "Hat"
					local tag = ENUM_TO_SHORT_TAG[a.AccessoryType] or "Acc"
					local liveAcc = char_accessories_by_id[a.AssetId]
					local liveHandle = liveAcc and liveAcc:FindFirstChild("Handle")
					local liveWl = liveHandle and liveHandle:FindFirstChildOfClass("WrapLayer")
					local orderNum = a.Order or (liveWl and liveWl.Order) or nil
					local puffiness = a.Puffiness or (liveWl and liveWl.Puffiness) or nil
					local isLayered = (a.IsLayered == true) or (liveWl ~= nil)
					local displayLabel = (liveAcc and clean_item_name(liveAcc.Name)) or tag
					addEntry(a.AssetId, rbmName, tag, displayLabel, orderNum, puffiness, isLayered)
					table.insert(combinedAccSpecs, {
						AssetId = a.AssetId,
						AccessoryType = a.AccessoryType,
						Order = orderNum or (#combinedAccSpecs + 1),
						Puffiness = puffiness,
						IsLayered = isLayered,
					})
				end
			end

			if targetChar and not serverOnly then
			for _, item in ipairs(targetChar:GetChildren()) do
				if item:IsA("Accessory") then
					local rawName = clean_item_name(item.Name)
					local explicitAid = tonumber(item:GetAttribute("AssetId") or item:GetAttribute("NVL_Wardrobe_ID"))
					local aid = explicitAid
					local handle = item:FindFirstChild("Handle")
					-- NEVER scrape Handle.MeshId when desc:GetAccessories(true) already supplied real Catalog AssetIds!
					-- Handle.MeshId is a raw mesh ID, not a Catalog Accessory ID, and would pollute .rbm files.
					if not aid and not hasDescAccs and handle then
						local sm = handle:FindFirstChildOfClass("SpecialMesh")
						if sm and sm.MeshId ~= "" then aid = tonumber(sm.MeshId:match("%d+"))
						elseif handle:IsA("MeshPart") and handle.MeshId ~= "" then aid = tonumber(handle.MeshId:match("%d+")) end
					end

					local detectedTag = "Acc"
					local detectedEnum = item.AccessoryType or Enum.AccessoryType.Hat
					local liveWl = handle and handle:FindFirstChildOfClass("WrapLayer")
					local isLayered = (liveWl ~= nil)
					local orderNum = (liveWl and liveWl.Order) or nil
					local puffiness = (liveWl and liveWl.Puffiness) or nil

					if liveWl then
						local lname = item.Name:lower()
						if item.AccessoryType and item.AccessoryType ~= Enum.AccessoryType.Unknown and item.AccessoryType ~= Enum.AccessoryType.Hat then
							detectedEnum = item.AccessoryType
							detectedTag = ENUM_TO_SHORT_TAG[detectedEnum] or "Layered"
						elseif lname:find("sleeve") or lname:find("jacket") or lname:find("coat") then
							detectedEnum = Enum.AccessoryType.Jacket
							detectedTag = "Jacket"
						elseif lname:find("sweater") or lname:find("cardigan") or lname:find("hoodie") then
							detectedEnum = Enum.AccessoryType.Sweater
							detectedTag = "Sweater"
						elseif lname:find("shirt") or lname:find("top") then
							detectedEnum = Enum.AccessoryType.Shirt
							detectedTag = "3D-Shirt"
						elseif lname:find("pant") or lname:find("jean") then
							detectedEnum = Enum.AccessoryType.Pants
							detectedTag = "3D-Pants"
						elseif lname:find("skirt") or lname:find("dress") then
							detectedEnum = Enum.AccessoryType.DressSkirt
							detectedTag = "Dress"
						else
							detectedEnum = Enum.AccessoryType.Jacket
							detectedTag = "Jacket"
						end
					else
						if item:FindFirstChild("HairAttachment", true) then detectedTag = "Hair"; detectedEnum = Enum.AccessoryType.Hair
						elseif item:FindFirstChild("HatAttachment", true) then detectedTag = "Hat"; detectedEnum = Enum.AccessoryType.Hat
						elseif item:FindFirstChild("FaceCenterAttachment", true) or item:FindFirstChild("FaceFrontAttachment", true) then detectedTag = "Face"; detectedEnum = Enum.AccessoryType.Face
						elseif item:FindFirstChild("NeckAttachment", true) then detectedTag = "Neck"; detectedEnum = Enum.AccessoryType.Neck
						elseif item:FindFirstChild("WaistCenterAttachment", true) or item:FindFirstChild("WaistBackAttachment", true) then detectedTag = "Waist"; detectedEnum = Enum.AccessoryType.Waist
						elseif item:FindFirstChild("RightShoulderAttachment", true) or item:FindFirstChild("LeftShoulderAttachment", true) then detectedTag = "Shoulder"; detectedEnum = Enum.AccessoryType.Shoulder
						elseif item:FindFirstChild("BodyBackAttachment", true) then detectedTag = "Back"; detectedEnum = Enum.AccessoryType.Back
						end
					end

					if aid and aid > 1000 and not processed_ids[aid] then
						local rbmName = ENUM_TO_RBM_NAME[detectedEnum] or "Hat"
						addEntry(aid, rbmName, detectedTag, rawName, orderNum, puffiness, isLayered)
						table.insert(combinedAccSpecs, {
							AssetId = aid,
							AccessoryType = detectedEnum,
							Order = orderNum or (#combinedAccSpecs + 1),
							Puffiness = puffiness,
							IsLayered = isLayered,
						})
					end
				end
			end
			end -- end if targetChar and not serverOnly
			if #combinedAccSpecs > 0 and desc.SetAccessories then
				pcall(function() desc:SetAccessories(combinedAccSpecs, true) end)
			end

			-- 4. Animations
			if desc.IdleAnimation and desc.IdleAnimation > 0 then addEntry(desc.IdleAnimation, "IdleAnimation", "Anim", "Idle Animation") end
			if desc.WalkAnimation and desc.WalkAnimation > 0 then addEntry(desc.WalkAnimation, "WalkAnimation", "Anim", "Walk Animation") end
			if desc.RunAnimation and desc.RunAnimation > 0 then addEntry(desc.RunAnimation, "RunAnimation", "Anim", "Run Animation") end
			if desc.JumpAnimation and desc.JumpAnimation > 0 then addEntry(desc.JumpAnimation, "JumpAnimation", "Anim", "Jump Animation") end
			if desc.FallAnimation and desc.FallAnimation > 0 then addEntry(desc.FallAnimation, "FallAnimation", "Anim", "Fall Animation") end

			local rbmPayload = {
				avatarData = {
					scales = {
						height = desc.HeightScale, width = desc.WidthScale,
						head = desc.HeadScale, depth = desc.DepthScale,
						proportion = desc.ProportionScale, bodyType = desc.BodyTypeScale,
					},
					bodyColor3s = {
						headColor3 = c3_to_hex(desc.HeadColor),
						torsoColor3 = c3_to_hex(desc.TorsoColor),
						rightArmColor3 = c3_to_hex(desc.RightArmColor),
						leftArmColor3 = c3_to_hex(desc.LeftArmColor),
						rightLegColor3 = c3_to_hex(desc.RightLegColor),
						leftLegColor3 = c3_to_hex(desc.LeftLegColor),
					},
					assets = rbmAssets,
				}
			}

			return desc, rbmPayload, inspectList, table.concat(rawIdList, ", "), nameToIdMap
		end

	local default_wardrobe_catalog = {
		["1. Accessories"] = {
			["Head"] = {
				{ name = "Blue Kawaii Cat Earmuffs", id = "13998107412" },
				{ name = "Kawaii Happy Nyan Face - Blue", id = "16724001949" },
				{ name = "Earl of the Federation", id = "146134358" },
				{ name = "(^^) fairycore babys breath", id = "74456484274389" },
				{ name = "Bunny Ears", id = "112639760513612" },
				{ name = "Bow cute", id = "78306465669965" },
				{ name = "Cute Winter Earmufs w Bows In Blue", id = "112846298130522" },
				{ name = "cute angelic halo with bows  (white)", id = "88910978618761" },
				{ name = "Cute Silly Boy Shark Hood", id = "17665157607" },
				{ name = "Cute silly cat box on top of head black", id = "17538526624" },
				{ name = "Cat Ears", id = "12171969688" },
				{ name = "Black Ruffle Hat", id = "6598332297" },
				{ name = "Sleep Expression", id = "16107564886" },
				{ name = "Cutesy Pink Sailor Paw Bow Hat", id = "79087523351682" },
				{ name = "cute pink heart struck miffy bunny w bow", id = "79633643165182" },
				{ name = "Easter Bunny Ears White", id = "15885627928" },
				{ name = "Pink Dollette Lace Coquette Headband", id = "75280716570714" },
				{ name = "Kawaii Fluffy Cat Ears + Piercings And Bows", id = "18789230826" },
				{ name = "Red Void Star", id = "1191135761" },
				{ name = "Confetti Leaf Crown", id = "17081325399" },
				{ name = "White Sparkle Time Fedora", id = "1016143686" },
				{ name = "Cute Rabbit Hat with long ears", id = "11979364434" },
				{ name = "Frozen Horns of the Frigid Planes", id = "74891470" },
				{ name = "Silver King of the Night", id = "439945661" },
				{ name = ".   pink sakura addon for stormbreak horns", id = "100131191240063" },
				{ name = "The Classic ROBLOX Fedora", id = "1029025" },
				{ name = "The Void Star", id = "1125510" },
				{ name = "cute black kitty ears filter", id = "85925973351261" },
				{ name = "[EMMISIVE] pretty glowing princess tiara", id = "127718832615720" },
				{ name = "Ribbons", id = "13071451260" },
				{ name = ": kawaii kitten maid ruffle headress with bow", id = "136426172848342" },
				{ name = "Sky Blue Sparkle Time Fedora", id = "493476042" },
				{ name = "Beloved Cupids Rose Tiara - pink/silver", id = "78805278763856" },
				{ name = "Valentines", id = "92344332433000" },
				{ name = "Angelic Valentines cupids arrow - pink/silver", id = "116878966817387" },
				{ name = "pink ribbon + cute heart clip", id = "127756161469740" },
				{ name = "Crown Angel Wings White", id = "103328121341912" },
				{ name = "Dark Royal Crown", id = "4962607618" },
				{ name = "Extreme Spiked Headphones", id = "111328258730652" },
				{ name = "Lace Kitty Maid Bow Heart Bonnet [Blue/White]", id = "14032998439" },
				{ name = "cute christmas cat ears in blue n white w bows", id = "104586353770043" },
				{ name = "Opal King of the Night", id = "101724952386134" },
				{ name = "CW Ultimate: Ruby Rapture", id = "583635712" },
				{ name = "Bloom spring hood - pink (left)", id = "71713364447558" },
				{ name = "Glasses", id = "76546982491357" },
				{ name = "Downfall Cowlick [Bright Red]", id = "11705406104" },
				{ name = "Black Dog Ears", id = "13840553897" },
				{ name = "White bow", id = "18313526640" },
				{ name = "Oversized White Neko Hood", id = "4584969837" },
				{ name = "Downfall Cowlick [Deep Purple]", id = "12993037239" },
				{ name = "Black Cowboy Hat With Rings", id = "108251161902684" },
				{ name = "Sweet Face Doll - Purple Eyes", id = "109604811986070" },
				{ name = "Sweet Closed Eyes Smile (White)", id = "12864330209" },
				{ name = "kawaii baby pink pastel bow headband", id = "14027730224" },
				{ name = "Downfall Cowlick [Dark Red]", id = "12563952028" },
				{ name = "kawaii star headphones pink", id = "15727311265" },
				{ name = "Icey Blue and White Angel Halo", id = "93026819082827" },
				{ name = "Goth buckle", id = "96358164266179" },
				{ name = "White Ram Horns", id = "13128026003" },
				{ name = "moe vkei black goth cat hat", id = "70623712098829" },
				{ name = "kawaii light pink low droopy cat ears", id = "102501479145224" },
				{ name = "White Pink Fluffy Bunny Ears (Original!)", id = "12728195237" },
				{ name = "kitsune mask (black/white)", id = "17345211942" },
				{ name = "Blue Japenese Koi Shark [Ears]", id = "92493817603615" },
				{ name = "Blue Japenese Koi Shark [Fluff]", id = "130550146575802" },
				{ name = "emo stitched dead pastel goth bat bunny hood", id = "73479528371976" },
				{ name = "Goth Punk Spiked Black Cat Ears", id = "130362290854072" },
				{ name = "Raised Y2k Punk Glasses (Hot Pink)", id = "136438738321385" },
				{ name = "Cute Head Ribbon(Black)", id = "13156797522" },
				{ name = "Black Glasses", id = "131424927075291" },
				{ name = "Ears Shark Black - White [ Shiny ]", id = "137519086744741" },
			},
			["Face"] = {
				{ name = "Low Glasses", id = "14315978454" },
				{ name = "Kawaii pastel blue confetti decora face filter", id = "101283013151949" },
				{ name = "Glasses", id = "116052871274191" },
				{ name = "Low eye glasses + Beauty mole *Black*", id = "16038757526" },
				{ name = "Smile Mouth (3D)", id = "12927374623" },
				{ name = "sad teary anime girl drawing", id = "89006067340861" },
				{ name = "(low) pink nurse eyepatch", id = "16234549573" },
				{ name = "Easter", id = "120646269220332" },
				{ name = "eyelashes", id = "17446787330" },
				{ name = "baddie lashes", id = "18475615867" },
				{ name = "cute gloomy bear sticky note in black", id = "100658260642141" },
				{ name = "black cutesy bow sparkle aura", id = "123289164352206" },
				{ name = "Glowing Emissive Black Heart Sparkle Confetti", id = "111135160300038" },
				{ name = "Realistic Face Bandage Blindfold White", id = "77447359811349" },
				{ name = "White Gothic Lace Blindfold w/ Charm", id = "108197702186154" },
				{ name = "CROSS EARRINGS", id = "15716540044" },
				{ name = ": (low) light pink jelly glasses with bow", id = "15632819149" },
				{ name = "Low Droopy Kitty Glasses w/ Pink Bow in Black", id = "14365048863" },
				{ name = ": bow aura kawaii sparkle black", id = "103268826265834" },
				{ name = "Heart Face Add-On", id = "93022207710023" },
				{ name = "Colorable Eyes Pompous Face - White", id = "108167808231219" },
				{ name = "Chibi Sparkling Doll Face  White", id = "123478680906069" },
				{ name = "cute confused chibi mask", id = "113836391524843" },
				{ name = "Blush Sticker II", id = "10790010186" },
				{ name = "Cute Sleepy Eyebags", id = "11683740671" },
				{ name = "Low Thin Round Glasses Black", id = "12014310349" },
				{ name = "Blush", id = "12726674231" },
				{ name = "Black Lace Blindfold", id = "123364166861547" },
				{ name = "black mustache", id = "78989566349825" },
				{ name = "Soft Light Blue Anime Droopy Eyes - White", id = "106064027871379" },
				{ name = "Round Glasses", id = "91523480111671" },
				{ name = "Summer", id = "77249836235469" },
				{ name = "Chibi Doll Face Mask", id = "17248000567" },
				{ name = "gyaru lashes", id = "123748362986025" },
				{ name = "serene lashes (pink)", id = "124360366746271" },
			},
			["Neck"] = {
				{ name = "tropical summer necklace", id = "14098900300" },
				{ name = "Neck (Chibi Doll Girl)", id = "15348443679" },
				{ name = "gothic ruffle choker w gem + necklace 3.0 white", id = "118327935735436" },
				{ name = "Chibi Doll Girl Neck+necklace", id = "73939185309615" },
				{ name = ": (3.0) kawaii black collar w/ giant bell", id = "113299753922459" },
				{ name = "Blue Lace Choker 3.0", id = "14851274666" },
				{ name = "3.0 Pink Lace Choker w Bow", id = "101877424285616" },
				{ name = "Chibi Doll Girl Neck3", id = "15653723118" },
				{ name = "studded gothic emo choker in black", id = "70664337553437" },
				{ name = "Lunaa Necklace 3.0", id = "76393488653539" },
				{ name = "3.0 Cute Kawaii White And Pink Ruffle Heart Choker", id = "17401857636" },
				{ name = "luna", id = "112929142933164" },
				{ name = "pastel pink collar w/ bell", id = "91101354426138" },
				{ name = "rem cute kawaii maid blue ribbon collar", id = "84333719480265" },
				{ name = "gothic ruffle choker w flower & cross black", id = "87200806546550" },
				{ name = "Y2K Triple Layered Necklace", id = "15135125473" },
				{ name = "black miffy choker", id = "105365558470485" },
				{ name = "[] Blooming Petals [3.0] - Pink", id = "117427154061327" },
				{ name = "cute bunny ruffle collar (white)", id = "91823423083327" },
				{ name = "black cat collar", id = "132695226278420" },
				{ name = "Simple Butterfly Drippy Necklace", id = "70426629957671" },
				{ name = "*AWEE* darling bunni collar (**)", id = "126418796299292" },
				{ name = "Y2K Star Necklace (White)", id = "106391512510357" },
				{ name = "maid: french collar", id = "17439899832" },
				{ name = "black adorable emo spikey choker", id = "75738188006044" },
				{ name = "Dark Red Gothic Ribbed Heart Choker", id = "86468646389777" },
				{ name = "pink bow dainty elegant pearl choker necklace", id = "99650015616285" },
				{ name = "Kawaii White Winter Shawl", id = "136190978898056" },
				{ name = "Bluesteel Bling $$ Necklace", id = "489196035" },
				{ name = "black  neck fur 3.0", id = "17407881136" },
				{ name = "Punk Gothic Moon Choker", id = "118095779971308" },
				{ name = "gothic ruffle choker w gem + necklace 3.0 black", id = "124955896724980" },
			},
			["Shoulder"] = {
				{ name = "Spiritfly Aura - White", id = "9866287477" },
				{ name = "Black Dark Devil Wings", id = "132641613427329" },
				{ name = "celebrity bling", id = "109063222161693" },
				{ name = "Melody Strawberry Cute Kawaii  Backpack", id = "104749432976603" },
				{ name = "Spring Fairy", id = "150381051" },
				{ name = "Black Shoulder Bow (3.0)", id = "6540918064" },
				{ name = "[] Outfit Extension - White Bows on Shoulders", id = "16285337434" },
				{ name = "[ANIMATED] White Heart Aura", id = "129868485129975" },
				{ name = "Moonwisp", id = "120575639902300" },
				{ name = "wings and heart aura (pink)", id = "103198957648025" },
				{ name = "Wing", id = "13704356410" },
				{ name = "Flying Cinnamoroll Pal(blue cloud)", id = "135946279933398" },
				{ name = "valentines day aura", id = "95600559237676" },
				{ name = "Blue Surprised Cute Anime Expression", id = "125889736800884" },
			},
			["Front"] = {
				{ name = "dollette plaid lace blue dress", id = "122092798602592" },
				{ name = "Cute Teddy Bear Overalls (3.0)", id = "18784665093" },
				{ name = "gothic black little plaid halter bow ruffled dress", id = "120590162539028" },
				{ name = "pretty in plaid frilly dollette dress white", id = "107777528582374" },
				{ name = "anime chii chobits white ruffle dress", id = "122331376769731" },
				{ name = "studded gothic emo bikini top in black", id = "101477403513463" },
				{ name = ": pink off shoulder gothic doll lace dress 3.0", id = "134267450283130" },
				{ name = "3.0 pretty pink heart belly piercing", id = "14774945058" },
				{ name = "cute little black dress with bow", id = "127742735356678" },
				{ name = "Cute Bear Purse Bag", id = "16426599277" },
				{ name = "gothic striped heartagram dress black white", id = "118708243576486" },
				{ name = "Bunny Tail", id = "16884733740" },
				{ name = "White Teddy Charm Satchel Bag", id = "104448459625332" },
				{ name = "3.0 Beautiful cottage-style pink plaid dress", id = "76458201003307" },
				{ name = "white pearl bow belly piercing (1.0)", id = "17486612748" },
			},
			["Back"] = {
				{ name = "Green Ethereal Butterfly Lantern", id = "137489869821176" },
				{ name = "Kawaii Heart Guitar w/ Bow (Pink & White)", id = "14798626141" },
				{ name = "Lunar Companion", id = "114062766927484" },
				{ name = "Pretty Cupid Wings w/ Pink Ribbons", id = "92176307241781" },
				{ name = "Hourglass white&blue Angel Wing", id = "15465102244" },
				{ name = "Cute Vintage Doll Winding Key with Bow in Black", id = "117043485063736" },
				{ name = "Angel Wings", id = "105352644851803" },
			},
			["Waist"] = {
				{ name = "Chibi Doll Mini Skirt  Blue / Pleated", id = "15081781815" },
				{ name = "Bunny Tail", id = "16738469346" },
				{ name = "Black Bunny Rabbit Tail", id = "18565658617" },
				{ name = "Cute Kawaii Light Blue Shark Tail w Bow & Rose", id = "18996672987" },
				{ name = "Demon Tail Black Devil Y2K Halloween Goth Emo Hell", id = "73342575980321" },
				{ name = "Fluffy White Bunny Tail", id = "92103418141452" },
				{ name = "Cute Pink Maid Kitty Tail", id = "90179688637370" },
				{ name = "Holdable Karambit - Firebrand Crimson Red", id = "132021813111875" },
				{ name = "studded gothic emo bikini skirt in black", id = "134273443434281" },
				{ name = "| cutesy doll black ruffles lace white bow skirt", id = "70730063180234" },
				{ name = "Cute White/Pink Baby Kitty Tail", id = "77028393779712" },
				{ name = "White Valentines Heart Cat Tail W Ribbons & Bow", id = "83636372825536" },
				{ name = "Y2K White Mini Skirt 3.0", id = "124208609253853" },
				{ name = "light blue cat tail", id = "127903707857099" },
				{ name = "White Bunny Tail", id = "73140141590647" },
				{ name = "[Blush Fashion] Y2K White Mini Skirt", id = "110425613772143" },
				{ name = "Black Short Fluffy Tail", id = "11414693287" },
				{ name = "Cute White Maid Kitty Tail", id = "113102861718340" },
				{ name = "White Mega Fluffy Tail", id = "7485988593" },
				{ name = "gothic victorian bustle skirt 3.0 black", id = "97176046066819" },
				{ name = "Chibi Doll - Y2K Blue Denim Skirt w Pink belt", id = "17365341091" },
				{ name = "Waist Lace Pink Ribbon", id = "16217798468" },
				{ name = "Harlequin Jester Clown Grey Skirt 3.0", id = "111232775444433" },
				{ name = "[Blush Fashion] Y2K Black Mini Skirt", id = "115352277168615" },
				{ name = "White Fluffy Bunny Tail", id = "9424089991" },
				{ name = "Black Fluffy Goth Chained Ball Tail", id = "131166441941620" },
				{ name = "adorable white and pink flower skirt", id = "98082082465701" },
				{ name = "() yarn kitty tail in white .. zZz !!", id = "104760657169333" },
				{ name = "Blue Japenese Koi Shark [Tail]", id = "80945728617076" },
				{ name = ": kawaii white bunny plushie holding onto u", id = "140186326901783" },
				{ name = "Black Shark Tail", id = "102699682109894" },
			},
			["Gear"] = {
				{ name = "Twin Kodachi", id = "51346471" },
				{ name = "Lightblox Jar", id = "113328094" },
				{ name = "Headless Horsemans New Head", id = "131592085" },
			},
		},
		["2. Clothing"] = {
			["Classic Shirts"] = {
				{ name = "Pastel blue heart kawaii cardigan", id = "8248195885" },
				{ name = "blue arm warmers", id = "14545712584" },
				{ name = "Festive green corset", id = "94100231443455" },
				{ name = "Blue Jellyfish Ruffle Bikini", id = "17618421308" },
				{ name = "pastel blue ruffle egl cuffs", id = "79402164224368" },
				{ name = "Black Oversized Cropped Off Shoulder Hoodie", id = "89892588488089" },
				{ name = "Valentine Knit Heart Tube Top Cutout in Black", id = "92512430867347" },
				{ name = "Blush", id = "82637339199786" },
				{ name = "White Oversized Warmers", id = "10789933479" },
				{ name = "Blue Cropped Off Shoulder Shirt", id = "74120907968293" },
				{ name = "Bikini Top Black String Tied Hawaiian Beach Y2K", id = "134729529204015" },
				{ name = "pastel blue!", id = "6278362825" },
				{ name = "white", id = "6557811484" },
				{ name = "top", id = "111582860785660" },
				{ name = "baddie cute flower pink top", id = "75755052726541" },
				{ name = "3.0 Clover Bracelet - White Pearl Silver", id = "15540703516" },
				{ name = "White & Black Cropped Striped Knitted Sweater", id = "14952181170" },
				{ name = "Black Beach Top", id = "106978852081669" },
				{ name = "My Favorite Pizza Shirt", id = "4047884939" },
				{ name = "in your head", id = "87041381940365" },
				{ name = ": sweet black and white ribbon wrist cuffs", id = "94864698140107" },
				{ name = "[3.0] Black Rose Ring", id = "128229714658278" },
				{ name = "my melo", id = "71004278694226" },
				{ name = "white pink hime doll kawaii cute egl ruffle cuffs", id = "99023928527140" },
				{ name = "sky blue khoi yin yang sweater", id = "8974546676" },
				{ name = "White Puff Sleeves Top", id = "9487750103" },
				{ name = "Kawaii Preppy Pink Christmas Bracelets", id = "77493231136926" },
				{ name = "holdable kawaii cutesy bunny plushie", id = "18876224761" },
				{ name = "Knitted Arm Warmers Very White", id = "11360863184" },
				{ name = "White Dress", id = "17760391387" },
				{ name = "white ruffle egl cuffs", id = "109767793840625" },
				{ name = "oversized white sweater", id = "15994034886" },
				{ name = "goth evade emo y2k black boy vamp", id = "13674055935" },
				{ name = "Paris Off Shoulder Oversized Sweater Cropped", id = "16600562011" },
				{ name = "knee blush", id = "75969763741513" },
				{ name = "Fluffy White Arm Warmers", id = "101195600518397" },
				{ name = "off-shoulders baggy white MISS shirt", id = "91157918841195" },
				{ name = "Teal Shirt", id = "382537702" },
				{ name = "White crop top", id = "7456591224" },
				{ name = "Off the Shoulder Sweater Dress Black", id = "92250275978892" },
				{ name = "Ruffle Puffy Long Arm Sleeves White", id = "10871965173" },
				{ name = "White Ruffled Crop Top", id = "18878360046" },
				{ name = "White Sweater", id = "79477522770221" },
				{ name = "coquette cute baby doll pink y2k lace ribbon top", id = "124306264241954" },
				{ name = "cinnamonroll cutie blue sanrio school cottagecore", id = "11882911210" },
				{ name = "Hot White belly bikini top y2k dh", id = "13670111227" },
				{ name = "Black Y2K Denim Strap Arm Warmers", id = "73956060408695" },
				{ name = "cutecore", id = "13366026922" },
				{ name = "kawaii kitty ruffled knitted sweater  pink", id = "93904967151063" },
				{ name = "Pink & white off shoulder kawaii shirt mezzo piano", id = "12531188286" },
				{ name = "Pastel Pink School Anime Girl uniform", id = "16178817854" },
				{ name = "doll", id = "18214753225" },
				{ name = ": kawaii black + white ribbon wrist cuffs", id = "114793972186884" },
				{ name = "pink fairy coquett doll y2k 2000s baby gyaru", id = "16710417580" },
				{ name = "Thin Dark Gloves (Jacket)", id = "101307118674881" },
				{ name = "Miami Off Shoulder Oversized Shirt Cropped", id = "16820071464" },
				{ name = ": kawaii pink ribbon wrist cuffs", id = "91092156169768" },
				{ name = "blush", id = "118199354392322" },
				{ name = "hope", id = "70619349583422" },
				{ name = "cat paws", id = "17899743388" },
				{ name = "Black Sport Street Bodysuit Top", id = "18753841366" },
				{ name = "Zombie and bones pastel purple shirt", id = "117985399279186" },
				{ name = "emo pastel goth stitched sleeves", id = "125900492112507" },
				{ name = "Metal Arm Spikes", id = "17382214059" },
				{ name = "Black bodysuit", id = "105928441444114" },
				{ name = "black and white shark - full fursuit [+]", id = "13687509746" },
			},
			["Classic Pants"] = {
				{ name = "white shorts w knee blush", id = "14704228778" },
				{ name = "La Perla Enchante in green", id = "128529740351140" },
				{ name = "blush", id = "131112026644105" },
				{ name = "blushy knees", id = "16086841833" },
				{ name = "Cute bear apron set", id = "14406965235" },
				{ name = "[B] Baby Blue Skirt w Oversized  Pastel Star Socks", id = "13979153101" },
				{ name = "Cute Kawaii Black Pink Cat Kitty Plush Dress", id = "17134735082" },
				{ name = "ruffled pink shorts w kitty socks", id = "81367730212199" },
				{ name = "Blush", id = "83695011026490" },
				{ name = "all black pants", id = "12285606043" },
				{ name = ": Medias cute de gatito con blush", id = "101882274396597" },
				{ name = ".. zZz lalalalaa ( *)", id = "135350295323844" },
				{ name = "Black Jeans", id = "382537569" },
				{ name = "cyber blood hk y2k dahood swag punk emo sanrio", id = "17597145020" },
				{ name = "XBored", id = "98796965846676" },
				{ name = "my melo", id = "131096287733093" },
				{ name = "COCOMELON", id = "10550751413" },
				{ name = "victorian doll  white", id = "16925635403" },
				{ name = "cute fishnet white blush", id = "111599131359228" },
				{ name = "black pant", id = "91321960147976" },
				{ name = "Black Sock Pant Blush +addon", id = "129643882272823" },
				{ name = "Short-y2k-emo", id = "12041436835" },
				{ name = "black mini skirt bypass string bow gyaru y2k doll", id = "14367097200" },
				{ name = "mm2 easter bloom flora set cute spring dress", id = "117559263227616" },
				{ name = "Knee blush", id = "85657168452500" },
				{ name = "Black and White Thigh Highs", id = "13606106892" },
				{ name = "White Christmas Y2k Aesthetic Shorts 90% OFF", id = "14627209808" },
				{ name = "y2k cutecore adorable kawaii sanrio dolly cute", id = "11885254509" },
				{ name = "gyaru blue mezzo plaid", id = "6730139207" },
				{ name = "blush pastel y2k envy doll fairy kawaii gyaru um", id = "10059553017" },
				{ name = "shirousa set", id = "11884733893" },
				{ name = "heaven sent", id = "16735745422" },
				{ name = "kawaii Pink soft white vamp goth y2k school skirt", id = "8482802767" },
				{ name = "Kawaii Bunny Blue Overalls", id = "15300138009" },
				{ name = "Cute", id = "85645748153466" },
				{ name = "* + blush + *", id = "13929275671" },
				{ name = "Blush pant Cat Paw", id = "126215735693420" },
				{ name = "cute pink", id = "121322491543545" },
				{ name = "black pants", id = "15168765523" },
				{ name = "Blush kawaii", id = "18787180975" },
				{ name = "Zombie and bones pastel purple socks", id = "110089424038814" },
				{ name = "black bodysuit socks w tattoos", id = "100041271093069" },
				{ name = "black and white shark - full fursuit [-]", id = "13687504979" },
			},
			["Classic T-Shirts"] = {
				{ name = "cinnamoroll cute soft y2k sanrio necklace chain", id = "12319712634" },
				{ name = "Blush", id = "15944123722" },
				{ name = "demon tattoo womb mark shading", id = "12940944776" },
				{ name = ": warm chest blush cutesy dh evade girl kawaii", id = "18121299308" },
				{ name = "White", id = "138719869118690" },
				{ name = "im blushing! (////)", id = "10976294539" },
				{ name = "blush", id = "14983484149" },
				{ name = "Black", id = "129259960445675" },
				{ name = "Top black jacket girl cute preppy y2k new trendy", id = "100047495601044" },
				{ name = "Belly Shading Y2K Piercing Tattoo", id = "10469276149" },
				{ name = "Y2K Goth Lace Up Top w/ Bell Sleeves (Pink)", id = "109287333181940" },
				{ name = "Emo Lace-Up Corset w/ Cross (Black)", id = "140008685034800" },
				{ name = "Elevate Crop Top", id = "124312839483899" },
				{ name = "belly button piercing og y2k cute shading stomach", id = "18669690501" },
				{ name = "Blush Fashion Doll Nails- Black", id = "121393834748415" },
				{ name = "belly piercing stomach shading", id = "18805856143" },
			},
			["Dresses & Skirts"] = {
				{ name = "Sweater Dress Pink Pastel Jirai Chic Ruffle Skirt", id = "139472069322247" },
				{ name = "Velvet Christmas Skirt White", id = "110919496265862" },
				{ name = "Kawaii Lace Dress (Blue)", id = "103061383883612" },
				{ name = "Skirt Black Chic Layered Ruffle Velvet Mini Short", id = "134431305301630" },
				{ name = "Black Pleated Mini Skirt + belt", id = "125693006242724" },
				{ name = "Vintage Ribbon Ruffle Skirt_White", id = "98321888453897" },
				{ name = "Pink Velvet Christmas Skirt w/ Snowflakes", id = "72211871130719" },
				{ name = "Goth Chain Skull Skirt (Black)", id = "112200264672200" },
			},
			["Bottoms"] = {
				{ name = "Doll Platform Shoes - Right Shoe Accessory", id = "76771439328614" },
				{ name = "Doll Platform Shoes - Left Shoe Accessory", id = "90018373285533" },
				{ name = "Cute Black Bikini", id = "133724789200583" },
				{ name = "Bikini Bottom Blue Cute Hawaiian Flowers Beach Y2K", id = "126541746797413" },
				{ name = "Y2K Fur Boots - Left Shoe Accessory", id = "79823013124534" },
				{ name = "Bikini", id = "101099726679278" },
				{ name = "Y2K Fur Boots - Right Shoe Accessory", id = "120376877054464" },
				{ name = "Cute Leg Bow Red R", id = "127445497717417" },
				{ name = "white neon silk bow twisted (korblox) [EMISSIVE]", id = "115748286637906" },
				{ name = "Cute Pink Bikini Bottom", id = "99592404785424" },
				{ name = "adidas White Pleated Skirt", id = "17340044837" },
				{ name = "Kawaii Ruffle Mini Skirt White", id = "15345212293" },
				{ name = "[3.0] Double Black Leg Belt Strap", id = "85283432399691" },
				{ name = "Y2K Fur Boots Pink - Right Shoe Accessory", id = "109965457170229" },
				{ name = "Y2K Fur Boots Pink - Left Shoe Accessory", id = "139929216393468" },
				{ name = "Athletic Dolphin Shorts Pink Mini Sweat Gym Y2K", id = "72923860092955" },
				{ name = "Cute Winter Bunny Slippe - Right Shoe Accessory", id = "90703446983794" },
				{ name = "Cute Winter Bunny Slipper - Left Shoe Accessory", id = "113874750371797" },
				{ name = "Light Pink Paws - Right Shoe Accessory", id = "99433589601581" },
				{ name = "Light Pink Paws - Left Shoe Accessory", id = "118500398796969" },
				{ name = "Black and White Cartoony Ki - Left Shoe Accessory", id = "72308051945141" },
				{ name = "Cute Bikini Bottom White", id = "97248955714767" },
				{ name = "Black and White Cartoony K - Right Shoe Accessory", id = "124899255657383" },
				{ name = "Cinto punk spikers preto", id = "127940532390111" },
			},
		},
		["3. Head & Body"] = {
			["Hair"] = {
				{ name = "Full Bangs with Butterfly Hairpin(Sky Blue)", id = "13292934901" },
				{ name = "Sky Blue Mermaid Waves w/ Bangs", id = "18194360579" },
				{ name = "White Lush Windy & Wispy Anime Hair", id = "82694372666875" },
				{ name = "White Fluffy Long Spikey Wolf Cut Hair", id = "86580941913243" },
				{ name = "Elegant Short Pigtails in Black", id = "85137998700020" },
				{ name = "Y2K Fairy Grunge Igari Ponytail (Black)", id = "92030603938757" },
				{ name = "Cute Hair  With Teddy Bear Clip(White)", id = "12895589403" },
				{ name = "Braided Low Buns(White)", id = "15895077610" },
				{ name = "White Cute Wavy Hair", id = "108088803806700" },
				{ name = "White Bangs", id = "137399901764068" },
				{ name = "Anime Girl Hairstyle(Sky Blue)", id = "17106937941" },
				{ name = "Anime Girl Hairstyle(Black)", id = "17106647465" },
				{ name = "Cute Long Brown Mystical Twirly Hair", id = "121105542155900" },
				{ name = "Blue&White Lush Straight Hair w/ Headphones", id = "72908545712444" },
				{ name = "Pastel Hair Beret w/ Bow Pink", id = "16383795509" },
				{ name = "Pink Mori Kei Igari Bob w/ Pink Bonnet", id = "115800881372879" },
				{ name = "Fluffy Wild Anime Kitty Hair w/ Face (White)", id = "108114603406541" },
				{ name = "White&Pink Lush Windy Hair w/ Cute Face & Beret", id = "110056299419735" },
				{ name = "Grunge Wolfcut Layered Hair", id = "117099007692404" },
				{ name = "emo black messy anime hair", id = "115965990214268" },
				{ name = ": black paw hair clip", id = "18942990676" },
				{ name = "Wavy Anime Ponytail Boy Hair (Black)", id = "74177284537047" },
				{ name = ": milk tea ashe kawaii dolly bangs", id = "18899213578" },
				{ name = ": milk tea ashe cute long dollie cut hair", id = "123504386789892" },
				{ name = "Down to Earth Hair", id = "1772336109" },
				{ name = "cute straight latina half up half down in black", id = "111762560476620" },
				{ name = "Newside Bangs Combo in Orignal Black", id = "117825516420618" },
				{ name = "Glowing White Hair Clips [Emissive]", id = "88829594840478" },
				{ name = "White", id = "93827839497165" },
				{ name = "Cute White Braided Pigtails with Pink Flowers", id = "115379140410376" },
				{ name = "White Messy Hairstyle", id = "7259147441" },
				{ name = "kawaii curly pink hair w heart curls", id = "90056490917120" },
				{ name = "Cute Long Hime Cut Hair (White)", id = "135048766935760" },
				{ name = "White Anime Loose Wavy Hair", id = "17764311021" },
				{ name = "Anime Stylish Messy Girl Bangs (White)", id = "94999990549392" },
				{ name = "Cute Bangs (White)", id = "16000431669" },
				{ name = "Mythical Back Braids (White)", id = "108355429460078" },
				{ name = "Black Messy Hair", id = "15214479618" },
				{ name = "Messy Spiky Anime Boys Emo Hair/Y2K (black) v18", id = "79228897952860" },
				{ name = "Pink Cute Anime Girl Hair", id = "86009852953271" },
				{ name = "Pink Layered Hair with Star Clip", id = "122352278700278" },
				{ name = "Sky Blue Lush Romantic Wavy Hair", id = "78726589525533" },
				{ name = "Voluminous Ponytail(White)", id = "13036966206" },
				{ name = "white messy long anime bangs with bows", id = "13725168487" },
				{ name = "cutesy plaid ruffled heart hairclip in black", id = "98178653142075" },
				{ name = "Cute Messy Anime Wolf Cut Bangs (White)", id = "100802248883284" },
				{ name = "White Anime Windy Bob", id = "98168497216515" },
				{ name = "Black Ponytail", id = "376527350" },
				{ name = ".   horror doll long pigtail hair light blond", id = "116759396060670" },
				{ name = "windy wispy split pink green shoujo anime hair", id = "100778500636207" },
				{ name = "Anime Fluffy Hair(White)", id = "13640757121" },
				{ name = "White Messy Hair", id = "15525896806" },
				{ name = "White Short Wolf Cut", id = "16199942276" },
				{ name = "Fluffy Wolf Cut(Black)", id = "15089852977" },
				{ name = "Short Wolf Cut(Black)", id = "16199722680" },
				{ name = "Short Anime Wispy Ponytail (Black)", id = "87974376605658" },
				{ name = "White Anime Cat Hair", id = "77302733250920" },
				{ name = "Messy Long Punk Anime Bangs (White)", id = "81794382184790" },
				{ name = "Long Light Blonde Curly Side Ponytail W Bangs", id = "71059169034143" },
				{ name = "Loose White Anime Side Buns", id = "6216526940" },
				{ name = "Anime Girl Hairstyle(White)", id = "17106982150" },
				{ name = "flowy magical pigtails white", id = "15953084546" },
				{ name = "White Anime Straight Bangs", id = "17549149532" },
				{ name = "Cute wavy white hair", id = "18196589551" },
				{ name = "magical girl straight hair in white", id = "110325688422609" },
				{ name = "Black Cute Layered Hair", id = "80309863813299" },
				{ name = "Pastel Pink Hair Bow", id = "16973166973" },
				{ name = "Shy Fluffy Wavy Girly Anime Hair (White)", id = "78761836930990" },
				{ name = "Pink Loose Wavy Hair w/ Bangs", id = "17568584148" },
				{ name = "Pink Anime Bob w/ Side Ponytail", id = "18310585008" },
				{ name = "Light Blue Anime Half-Up Hair", id = "99431762998902" },
				{ name = "Magic Black/White Hat For Hairs", id = "122345800715399" },
				{ name = "Kawaii Long Messy Anime Hair (Beige)", id = "128234346201932" },
				{ name = "Gloomy Girl Bang Covering Messy Long Hair White", id = "85634084494353" },
				{ name = "Big Hair Bow Black Basic Cute Ribbon Head Cutesy", id = "134591966634052" },
				{ name = "Cute Mini Pigtails with Bunny Hair Clip(Pink)", id = "14606466511" },
				{ name = "Cute Curly Side Pigtail Hair (White)", id = "116365380972897" },
				{ name = "White Cute Fluffy Anime Bangs w/ hairclips", id = "132565226362326" },
				{ name = "Pink Ombre Cute Anime Girl Hair", id = "95742437875722" },
				{ name = "Super Fluffy Messy Anime Girl Hair (White)", id = "92446260048980" },
				{ name = "Goth Doll Swirly Long Hair (White & Pink)", id = "104214733718299" },
				{ name = "Black Long Swirly Anime Pigtails Hair", id = "134400437923966" },
				{ name = "Cutesy Hair Black w Kitty Clip ears", id = "115636732740363" },
			},
			["Skin"] = {
				{ name = "Pale Light Orange (1001)", id = "1001" },
				{ name = "Pastel Tan (1002)", id = "1002" },
				{ name = "Shadow Obsidian (1003)", id = "1003" },
				{ name = "Pastel Brown (1004)", id = "1004" },
				{ name = "Light Orange (208)", id = "208" },
				{ name = "Warm Peach (1025)", id = "1025" },
				{ name = "Fair White (1)", id = "1" },
				{ name = "Light Gray (194)", id = "194" },
				{ name = "Medium Tan (18)", id = "18" },
				{ name = "Bronze (125)", id = "125" },
				{ name = "Porcelain (359)", id = "359" },
			},
			["Classic Heads"] = {
				{ name = "Faceless - Dynamic Head", id = "14488197116" },
				{ name = "Headless Head", id = "134082579" },
				{ name = "(Animated) Cute Elf Heart Eyes - Cabea dinmica", id = "77900712079957" },
				{ name = "Closed Eyes - Dynamic Head", id = "84246407938129" },
				{ name = "sweet doll - Dynamic Head", id = "83462244891523" },
				{ name = "Bubbly Chibi Girl - Dynamic Head", id = "18517279182" },
				{ name = "(Animated) Moe Heart Eyes - Cabea dinmica", id = "133443165577740" },
				{ name = "(animated) kawaii sweet doll cutie - Dynamic Head", id = "131728122801754" },
				{ name = "animated cute moe chibi eyes pink  - Dynamic Head", id = "107737194038576" },
				{ name = "(GLOWING) cute bright red glowy an - Dynamic Head", id = "96665593030785" },
				{ name = "smug dolly lashes cute moe face - Dynamic Head", id = "108733291201617" },
				{ name = "Stevie Standard - Head", id = "10638267973" },
				{ name = "[animated] Cute face of anime g - Cabeza dinmica", id = "129814020866043" },
				{ name = "Kawaii Anime Cute Star Sweet Fa - Dynamic Head", id = "86927332451600" },
				{ name = "Animated Kawaii Chibi Smug Face- H - Dynamic Head", id = "108052524034650" },
				{ name = "super happy face eyelashes fangs - Cabeza dinmica", id = "124139930702692" },
				{ name = "kawaii pastel starry pink eyes - Dynamic Head", id = "74440629589038" },
				{ name = "animated light brown kawaii kitty  - Dynamic Head", id = "98036293717247" },
				{ name = "Tiny Void Head - Dynamic Head", id = "81517313956199" },
				{ name = "(Animated) Cute Glow Love Heart Ey - Dynamic Head", id = "91999734898190" },
				{ name = "(animated) kawaii sweet doll blue  - Dynamic Head", id = "83615765520672" },
				{ name = "[Animated] Cute Shy Face with Foll - Dynamic Head", id = "134027300636443" },
				{ name = "cute angry mad chibi expression (r - Dynamic Head", id = "126324679472167" },
				{ name = "cute kawaii chibi happy neko face - Dynamic Head", id = "70619687243101" },
				{ name = "Lindsey - Head", id = "12945228337" },
				{ name = ":] - Head", id = "12937095639" },
				{ name = "dozing cat chibi face - Dynamic Head", id = "121813797178259" },
				{ name = "Animated Sleepy Chibi Doll Face  - Dynamic Head", id = "73928588934064" },
				{ name = "sweet sleeping chibi face (brown) - Dynamic Head", id = "124675966279036" },
				{ name = "pink lovestruck happy chibi moe fa - Dynamic Head", id = "73403736068786" },
				{ name = "Mini Plush - Dynamic Head", id = "103150699373275" },
				{ name = "Squint tired bunny Pout blush - Dynamic Head", id = "130460916351456" },
				{ name = "cute drooling chibi - Dynamic Head", id = "90593668270604" },
				{ name = "(Animated) Cute Chibi Smirk - Blac - Dynamic Head", id = "84685475143047" },
				{ name = "Anime Sakura Girl (Pink) - Dynamic Head", id = "135822906723742" },
				{ name = "cutest sleepy kawaii chibi face (r - Dynamic Head", id = "83678884010780" },
				{ name = "Cute Chibi Relaxed Stare Face - Li - Dynamic Head", id = "125704178548263" },
				{ name = "soft sweet bunny anime eyes bab - Dynamic Head", id = "112168477254639" },
				{ name = "faceless anime with neck - Dynamic Head", id = "18448816675" },
				{ name = "kawaii chibi smug foxy eyes face - Dynamic Head", id = "74972889775216" },
			},
			["Classic Faces"] = {
				{ name = "Super Super Happy Face", id = "49429054" },
				{ name = "Playful Vampire", id = "240928179" },
				{ name = "Joyful Smile", id = "7074729" },
				{ name = "Beast Mode", id = "128160408" },
				{ name = "Prankster", id = "20418658" },
				{ name = "Catching Smiles", id = "240928178" },
				{ name = "Giggle", id = "240928177" },
				{ name = "Cute Light Blush", id = "123316458229208" },
				{ name = "Light Pink Blush", id = "127948757356277" },
				{ name = "Heavy Pink Blush", id = "132320884166263" },
			},
			["Torso"] = {
				{ name = "Woman Torso", id = "86499666" },
				{ name = "Mini Plushie - Torso", id = "101678129797722" },
				{ name = "Model Cat - White - Torso", id = "114206707267907" },
				{ name = "Model Doll Mannequin [Colorable] - Torso", id = "134717005197652" },
				{ name = "NeoClassic C v2 - Torso", id = "4637151279" },
				{ name = "Blush Fashion Doll - Torso", id = "115745153758680" },
				{ name = "Woman Blocky Doll - Torso", id = "86011910816560" },
				{ name = "[] Stylish Girl Doll Body V2 - Torso", id = "84592442646372" },
				{ name = "Luna Cutie Doll 2d - Torso", id = "107410074963017" },
				{ name = "Model Cat V2 - Torso", id = "138472317810221" },
			},
			["Arms"] = {
				{ name = "Woman Arms", id = "86499716,86499698" },
				{ name = "Mini Plushie - Arms", id = "74948603903648,114267907635155" },
				{ name = "Model Cat - White - Arms", id = "116640907802005,90600642507141" },
				{ name = "Blush Fashion Doll - Arms", id = "75159926897589,76683091425509" },
				{ name = "Luna Cutie Doll 2d - Arms", id = "100247266052115,122191855488744" },
				{ name = "Kemono Furry [Colorable] - Arms", id = "105971633771130,92265803341463" },
				{ name = "NeoClassic C v2 - Arms", id = "4637119437,4637120775" },
				{ name = "Woman Blocky Doll - Arms", id = "133391142349126,102092914777402" },
				{ name = "[] Stylish Girl Doll Body V2 - Arms", id = "78297692627531,70671659005145" },
				{ name = "Woman Doll 3.0 - Arms", id = "135712695457861,112537953845737" },
			},
			["Legs"] = {
				{ name = "Blocky Girl (V3) - Legs", id = "14842193136,14842193436" },
				{ name = "Mini Plushie - Legs", id = "101387518276175,100840538291335" },
				{ name = "Woman Doll v2 - Legs", id = "138214327515475,94521569618008" },
				{ name = "Modern Woman 2 - Legs", id = "96587569156234,77406416765105" },
				{ name = "Korblox Deathspeaker Legs", id = "139607718" },
				{ name = "Plush Chibi Bunny - Legs", id = "70380761114055,70582373853805" },
				{ name = "Woman Legs", id = "86499753,86499793" },
				{ name = "Roblox diva 2.0 Light - Legs", id = "127241951574732" },
				{ name = "NeoClassic C v2 - Legs", id = "4637120072,4637122096" },
				{ name = "Diva 4.0 (Light) - Legs", id = "119392407702016,100695610012736" },
				{ name = "Woman Blocky Doll - Legs", id = "79536422048878,91479247090619" },
				{ name = "Malivinius - Legs", id = "2807146071" },
				{ name = "Blocky Girl - Legs", id = "14755628952,14755631027" },
				{ name = "Man Legs", id = "86500064,86500078" },
				{ name = "Woman Revamped - Legs", id = "17463697564,17463695529" },
				{ name = "Woman Icon Doll - Legs", id = "100249254609606,134139417639490" },
				{ name = "Luna Cutie Doll 2d - Legs", id = "125345556396314,88273993498454" },
				{ name = "Korblox Deathspeaker Leg", id = "139607718" },
			},
		},
	}

	-- Active in-memory catalog
	local wardrobe_catalog = {}
	for cat, slots in pairs(default_wardrobe_catalog) do
		wardrobe_catalog[cat] = {}
		for slot, list in pairs(slots) do
			wardrobe_catalog[cat][slot] = {}
			for _, item in ipairs(list) do
				table.insert(wardrobe_catalog[cat][slot], { name = item.name, id = item.id })
			end
		end
	end
	-- Sub-section 5.3 Custom Character Engine Method Adapters for Limbs, Head, Face, Skin
	local function apply_wardrobe_limb(limb_group, asset_id_str)
		local char = LocalPlayer.Character
		if not char then return end
		if not default_avatar_state.captured then
			snapshot_default_avatar(char)
		end

		if limb_group == "Legs" and (tostring(asset_id_str):find("139607718") or tostring(asset_id_str):find("139607671")) then
			apply_v2uni_korblox(char)
			return
		end

		local ids = {}
		for id in tostring(asset_id_str):gmatch("%d+") do
			table.insert(ids, id)
		end

		for _, single_id in ipairs(ids) do
			if single_id ~= "139607718" and single_id ~= "139607671" then
				task.spawn(function()
					local res = cached_get_obj(single_id)
					if not char or not char.Parent then return end
					if res and #res > 0 then
						for _, container in ipairs(res) do
							local artistFolder = container:FindFirstChild("R15ArtistIntent", true) or container:FindFirstChild("R15", true)
							local targetList = artistFolder and artistFolder:GetChildren() or container:GetDescendants()
							for _, child in ipairs(targetList) do
								if child:IsA("MeshPart") then
									local charPart = char:FindFirstChild(child.Name)
									if charPart and charPart:IsA("MeshPart") then
										pcall(function() charPart:ApplyMesh(child) end)
										charPart.MeshId = child.MeshId
										charPart.TextureID = child.TextureID
										charPart.Transparency = 0
									end
								end
							end
							if container:IsA("MeshPart") then
								local charPart = char:FindFirstChild(container.Name)
								if charPart and charPart:IsA("MeshPart") then
									pcall(function() charPart:ApplyMesh(container) end)
									charPart.MeshId = container.MeshId
									charPart.TextureID = container.TextureID
									charPart.Transparency = 0
								end
							end
						end
						align_joints(char)
					end
				end)
			end
		end
	end

	local function restore_wardrobe_limb(limb_group)
		local char = LocalPlayer.Character
		if not char then return end
		local limb_group_parts = {
			["Torso"] = { "UpperTorso", "LowerTorso" },
			["Arms"] = { "LeftUpperArm", "LeftLowerArm", "LeftHand", "RightUpperArm", "RightLowerArm", "RightHand" },
			["Legs"] = { "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", "RightUpperLeg", "RightLowerLeg", "RightFoot" },
		}

		local parts = limb_group_parts[limb_group]
		if parts and default_avatar_state and default_avatar_state.limbs then
			for _, partName in ipairs(parts) do
				local defLimb = default_avatar_state.limbs[partName]
				local charPart = char:FindFirstChild(partName)
				if defLimb and charPart and charPart:IsA("MeshPart") then
					charPart.MeshId = defLimb.meshId or ""
					charPart.TextureID = defLimb.textureId or ""
					if defLimb.size then
						charPart.Size = defLimb.size
						local orig = charPart:FindFirstChild("OriginalSize")
						if orig and orig:IsA("Vector3Value") then orig.Value = defLimb.size end
					end
					if defLimb.attachments then
						for attName, cf in pairs(defLimb.attachments) do
							local a = charPart:FindFirstChild(attName)
							if a and a:IsA("Attachment") then
								a.CFrame = cf
							end
						end
					end
					charPart.Transparency = 0
				end
			end
		end
		if limb_group == "Legs" then
			revert_v2uni_korblox(char)
		end
		align_joints(char)
	end

	-- ====================================================================
	-- NVL-WIN UI ADAPTERS & BRIDGE TO IMPORTED NVL.LUA ENGINE
	-- ====================================================================
	local function NVL_CachedGetObj(assetId)
		return cached_get_obj(assetId)
	end

	local function SnapshotOriginalAvatar()
		local char = lp and lp.Character
		if char and snapshot_default_avatar then
			snapshot_default_avatar(char)
		end
	end

	local _reset_scale_base_cache = nil
	local function ApplyHumanoidDescriptionToLocal(desc, labelText)
		if not desc then return end
		flags["custom_character"] = true
		BodySystemState.LastDescription = desc
		if _reset_scale_base_cache then _reset_scale_base_cache() end
		if apply_custom_character then
			apply_custom_character(desc)
		end
		if labelText and labelText ~= "" then
			MemoryUI:Notify({ Title = "Custom Character", Content = "Applied: " .. tostring(labelText), Duration = 2 })
		end
	end

	local function CopyOutfitFromPlayer(target)
		local targetChar = nil
		if typeof(target) == "Instance" then
			targetChar = target:IsA("Player") and target.Character or (target:IsA("Model") and target)
		elseif type(target) == "string" and target ~= "" and target ~= "No other players" then
			local plr = Players:FindFirstChild(target)
			targetChar = plr and plr.Character
		end
		if not targetChar then return end
		local exDesc = extract_character_outfit(targetChar)
		if exDesc and apply_custom_character then
			flags["custom_character"] = true
			BodySystemState.LastDescription = exDesc
			if _reset_scale_base_cache then _reset_scale_base_cache() end
			apply_custom_character(exDesc, targetChar)
			MemoryUI:Notify({ Title = "Custom Character", Content = "Copied outfit from " .. tostring(targetChar.Name), Duration = 2 })
		end
	end

	local apply_query_token = 0
	local function ApplyCustomCharacter(userQuery)
		local cleanQuery = tostring(userQuery or ""):gsub("^[%s*⭐★]+", ""):match("^%s*(.-)%s*$")
		if cleanQuery == "" then return end
		BodySystemState.LastUserQuery = cleanQuery

		apply_query_token = apply_query_token + 1
		local my_query_token = apply_query_token

		task.spawn(function()
			-- Only check .rbm if it explicitly looks like an .rbm filename or doesn't start with a numeric UserId
			local numId = tonumber(cleanQuery:match("^(%d+)"))
			if cleanQuery:match("%.rbm$") or not numId then
				local rbmDesc = load_description_from_rbm(cleanQuery)
				if my_query_token ~= apply_query_token then return end
				if rbmDesc then
					ApplyHumanoidDescriptionToLocal(rbmDesc, cleanQuery)
					return
				end
			end

			if not numId then
				local okId, resId = pcall(function() return Players:GetUserIdFromNameAsync(cleanQuery) end)
				if my_query_token ~= apply_query_token then return end
				if okId and resId then numId = resId end
			end
			if not numId then
				MemoryUI:Notify({ Title = "Custom Character", Content = "Could not resolve: " .. cleanQuery, Duration = 2.5 })
				return
			end

			local desc = _NVL_DescCache[numId]
			if not desc then
				local okDesc, resDesc = pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(numId) end)
				if my_query_token ~= apply_query_token then return end
				if okDesc and resDesc then
					desc = resDesc
					_NVL_DescCache[numId] = desc
				end
			end
			if desc then
				ApplyHumanoidDescriptionToLocal(desc, tostring(numId))
			else
				MemoryUI:Notify({ Title = "Custom Character", Content = "Failed to load UserId: " .. tostring(numId), Duration = 2.5 })
			end
		end)
	end
	getgenv().ApplyCustomCharacter = ApplyCustomCharacter

	local function ResetOriginalSkin()
		flags["custom_character"] = false
		active_custom_desc = nil
		if _reset_scale_base_cache then _reset_scale_base_cache() end
		local char = lp and lp.Character
		if stop_action_locomotion then stop_action_locomotion(char) end
		if char and restore_default_avatar then restore_default_avatar(char) end
		if _NVL_CC_Bridge and _NVL_CC_Bridge.apply_scales_if_needed then
			_NVL_CC_Bridge.apply_scales_if_needed()
		end
		MemoryUI:Notify({ Title = "Custom Character", Content = "Reset to original avatar.", Duration = 2 })
	end
	getgenv().ResetOriginalSkin = ResetOriginalSkin

	_NVL_CC_Bridge.restore = ResetOriginalSkin

	local function SetKorbloxLeg(v)
		BodySystemState.Korblox = (v == true)
		flags["misc_korblox"] = (v == true)
		if do_korblox then do_korblox(v == true) end
	end

	local function SetHeadless(v)
		BodySystemState.Headless = (v == true)
		local char = lp and lp.Character
		local head = char and char:FindFirstChild("Head")
		if not head then return end
		SnapshotOriginalAvatar()
		if v then
			head.Transparency = 1
			for _, d in ipairs(head:GetChildren()) do
				if d:IsA("Decal") then d.Transparency = 1 end
			end
		else
			head.Transparency = 0
			for _, d in ipairs(head:GetChildren()) do
				if d:IsA("Decal") then d.Transparency = 0 end
			end
		end
	end

	local function ApplyCatalogItem(idStr)
		local cleanId = tostring(idStr or ""):match("%d+")
		if not cleanId then return end
		local char = lp and lp.Character
		if not char then return end
		SnapshotOriginalAvatar()
		task.spawn(function()
			local res = cached_get_obj(cleanId)
			if not res or #res == 0 or not char.Parent then return end
			local head = char:FindFirstChild("Head")
			for _, obj in ipairs(res) do
				if obj:IsA("Accessory") and weld_accessory_to_char then
					weld_accessory_to_char(obj, char, head, { AssetId = tonumber(cleanId) }, nil)
				elseif obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
					for _, old in ipairs(char:GetChildren()) do
						if old.ClassName == obj.ClassName then safe_destroy_item(old) end
					end
					obj.Parent = char
				elseif obj:IsA("Decal") and head then
					local oldFace = head:FindFirstChild("face") or head:FindFirstChildOfClass("Decal")
					if oldFace then oldFace.Texture = obj.Texture else obj.Parent = head end
				end
			end
			if _NVL_CC_Bridge and _NVL_CC_Bridge.apply_scales_if_needed then
				_NVL_CC_Bridge.apply_scales_if_needed()
			end
		end)
	end

	local _scale_base_cache = { char_ref = nil, parts = {}, accessories = {}, humScales = {} }
	local _wl_scale_rebuild_token = 0
	_reset_scale_base_cache = function()
		_scale_base_cache.char_ref = nil
		table.clear(_scale_base_cache.parts)
		table.clear(_scale_base_cache.accessories)
		table.clear(_scale_base_cache.humScales)
	end
	_NVL_CC_Bridge.reset_scale_cache = _reset_scale_base_cache
	local _material_base_cache = { char_ref = nil, parts = {} }

	local function ApplyClientBodyScales()
		local char = lp and lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not char or not hum then return end
		SnapshotOriginalAvatar()

		if _scale_base_cache.char_ref ~= char then
			_scale_base_cache.char_ref = char
			table.clear(_scale_base_cache.parts)
			table.clear(_scale_base_cache.accessories)
			table.clear(_scale_base_cache.humScales)

			for _, part in ipairs(char:GetChildren()) do
				if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
					local attMap = {}
					for _, ch in ipairs(part:GetChildren()) do
						if ch:IsA("Attachment") then
							local origP = ch:FindFirstChild("OriginalPosition")
							attMap[ch.Name] = {
								cf = ch.CFrame,
								pos = (origP and origP:IsA("Vector3Value") and origP.Value) or ch.CFrame.Position,
							}
						end
					end
					local sm = (part.Name == "Head") and part:FindFirstChildOfClass("SpecialMesh") or nil
					_scale_base_cache.parts[part.Name] = {
						size = part.Size,
						atts = attMap,
						specialMeshScale = sm and sm.Scale or nil,
					}
				end
			end

			for _, nvName in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale", "BodyProportionScale", "BodyTypeScale" }) do
				local nv = hum:FindFirstChild(nvName)
				if nv and nv:IsA("NumberValue") then
					_scale_base_cache.humScales[nvName] = nv.Value
				end
			end
		end

		local sc = BodySystemState.Scales or { Height = 1, Width = 1, Depth = 1, Head = 1 }
		local hS = tonumber(sc.Height) or 1
		local wS = tonumber(sc.Width) or 1
		local dS = tonumber(sc.Depth) or 1
		local hdS = tonumber(sc.Head) or 1

		-- 1. Scale Body Parts & Rig Attachments (preserving modded skin proportions)
		for partName, baseInfo in pairs(_scale_base_cache.parts) do
			local part = char:FindFirstChild(partName)
			if part and part:IsA("BasePart") then
				local sx, sy, sz = wS, hS, dS
				if partName == "Head" then
					sx, sy, sz = hdS, hdS, hdS
					if baseInfo.specialMeshScale then
						local sm = part:FindFirstChildOfClass("SpecialMesh")
						if sm then
							local bs = baseInfo.specialMeshScale
							sm.Scale = Vector3.new(bs.X * sx, bs.Y * sy, bs.Z * sz)
						end
					end
				end
				local newSize = Vector3.new(baseInfo.size.X * sx, baseInfo.size.Y * sy, baseInfo.size.Z * sz)
				pcall(function() part.Size = newSize end)
				local origS = part:FindFirstChild("OriginalSize")
				if origS and origS:IsA("Vector3Value") then
					origS.Value = newSize
				end
				for attName, attData in pairs(baseInfo.atts) do
					local att = part:FindFirstChild(attName)
					if att and att:IsA("Attachment") then
						local scaledPos = Vector3.new(attData.pos.X * sx, attData.pos.Y * sy, attData.pos.Z * sz)
						att.CFrame = (attData.cf - attData.cf.Position) + scaledPos
						local origP = att:FindFirstChild("OriginalPosition")
						if origP and origP:IsA("Vector3Value") then
							origP.Value = scaledPos
						end
					end
				end
			end
		end

		-- 2. Align Motor6D Joints (R15 & R6)
		if align_joints then align_joints(char) end

		-- 3. Scale Accessories, SpecialMeshes, Welds & Refresh Layered Clothing (WrapLayer)
		for accKey, _ in pairs(_scale_base_cache.accessories) do
			if not accKey or not accKey.Parent or accKey.Parent ~= char then
				_scale_base_cache.accessories[accKey] = nil
			end
		end

		local pendingWrapLayers = {}
		for _, acc in ipairs(char:GetChildren()) do
			if acc:IsA("Accessory") then
				local handle = acc:FindFirstChild("Handle")
				if handle and handle:IsA("BasePart") then
					local accInfo = _scale_base_cache.accessories[acc]
					if not accInfo then
						local attMap = {}
						local primaryAttName = nil
						for _, ch in ipairs(handle:GetChildren()) do
							if ch:IsA("Attachment") then
								if not primaryAttName then primaryAttName = ch.Name end
								local origP = ch:FindFirstChild("OriginalPosition")
								attMap[ch.Name] = {
									cf = ch.CFrame,
									pos = (origP and origP:IsA("Vector3Value") and origP.Value) or ch.CFrame.Position,
								}
							end
						end
						local sm = handle:FindFirstChildOfClass("SpecialMesh")
						local weld = handle:FindFirstChild("AccessoryWeld") or handle:FindFirstChildOfClass("Weld")
						accInfo = {
							size = handle.Size,
							atts = attMap,
							primaryAttName = primaryAttName,
							meshScale = sm and sm.Scale or nil,
							weldC0 = weld and weld.C0 or nil,
							part1Name = (weld and weld.Part1 and weld.Part1.Name) or nil,
							hasWrapLayer = (handle:FindFirstChildOfClass("WrapLayer") ~= nil),
						}
						_scale_base_cache.accessories[acc] = accInfo
					end

					local weld = handle:FindFirstChild("AccessoryWeld") or handle:FindFirstChildOfClass("Weld")
					local p1 = weld and weld.Part1
					local p1Name = (p1 and p1.Name) or accInfo.part1Name or ""
					local isHeadAcc = (p1Name == "Head") and (not accInfo.hasWrapLayer or acc.AccessoryType == Enum.AccessoryType.Hair or acc.AccessoryType == Enum.AccessoryType.Hat or acc.AccessoryType == Enum.AccessoryType.Face)
					local sx, sy, sz = wS, hS, dS
					if isHeadAcc then
						sx, sy, sz = hdS, hdS, hdS
					end

					local newHSize = Vector3.new(accInfo.size.X * sx, accInfo.size.Y * sy, accInfo.size.Z * sz)
					pcall(function() handle.Size = newHSize end)
					local origHS = handle:FindFirstChild("OriginalSize")
					if origHS and origHS:IsA("Vector3Value") then
						origHS.Value = newHSize
					end
					if accInfo.meshScale then
						local sm = handle:FindFirstChildOfClass("SpecialMesh")
						if sm then
							local ms = accInfo.meshScale
							sm.Scale = Vector3.new(ms.X * sx, ms.Y * sy, ms.Z * sz)
						end
					end
					for attName, attData in pairs(accInfo.atts) do
						local att = handle:FindFirstChild(attName)
						if att and att:IsA("Attachment") then
							local scaledPos = Vector3.new(attData.pos.X * sx, attData.pos.Y * sy, attData.pos.Z * sz)
							att.CFrame = (attData.cf - attData.cf.Position) + scaledPos
							local origP = att:FindFirstChild("OriginalPosition")
							if origP and origP:IsA("Vector3Value") then
								origP.Value = scaledPos
							end
						end
					end
					if weld and p1 then
						if accInfo.weldC0 then
							local p0 = accInfo.weldC0.Position
							weld.C0 = (accInfo.weldC0 - p0) + Vector3.new(p0.X * sx, p0.Y * sy, p0.Z * sz)
						end
						local targetAtt = accInfo.primaryAttName and p1:FindFirstChild(accInfo.primaryAttName)
						if targetAtt and targetAtt:IsA("Attachment") then
							weld.C1 = targetAtt.CFrame
						end
						pcall(function() handle.CFrame = p1.CFrame * weld.C1 * weld.C0:Inverse() end)
					end
					if accInfo.hasWrapLayer then
						local wl = handle:FindFirstChildOfClass("WrapLayer")
						if wl then
							table.insert(pendingWrapLayers, wl)
						end
					end
				end
			end
		end

		if #pendingWrapLayers > 0 then
			_wl_scale_rebuild_token = _wl_scale_rebuild_token + 1
			local myWlToken = _wl_scale_rebuild_token
			for _, wl in ipairs(pendingWrapLayers) do
				pcall(function() wl.Enabled = false end)
			end
			task.defer(function()
				if myWlToken ~= _wl_scale_rebuild_token then return end
				for _, wl in ipairs(pendingWrapLayers) do
					if wl and wl.Parent then
						pcall(function() wl.Enabled = true end)
					end
				end
			end)
		end

		-- 4. Update Humanoid scale NumberValues relative to modded skin's base scales
		local baseSc = _scale_base_cache.humScales or {}
		local nvMap = {
			BodyHeightScale = (baseSc.BodyHeightScale or 1) * hS,
			BodyWidthScale = (baseSc.BodyWidthScale or 1) * wS,
			BodyDepthScale = (baseSc.BodyDepthScale or 1) * dS,
			HeadScale = (baseSc.HeadScale or 1) * hdS,
		}
		for n, v in pairs(nvMap) do
			local obj = hum:FindFirstChild(n) or Instance.new("NumberValue", hum)
			obj.Name = n
			obj.Value = v
		end

		-- 5. Recalculate HipHeight & Lift HRP cleanly so feet stay grounded
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if is_r6_character(char) then
			local targetHip = (hS - 1) * 2
			local deltaLift = targetHip - hum.HipHeight
			hum.HipHeight = targetHip
			if hrp and deltaLift > 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
				pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, deltaLift + 0.02, 0) end)
			end
		else
			local lt = char:FindFirstChild("LowerTorso")
			local uLeg = char:FindFirstChild("LeftUpperLeg") or char:FindFirstChild("RightUpperLeg")
			local lLeg = char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("RightLowerLeg")
			local foot = char:FindFirstChild("LeftFoot") or char:FindFirstChild("RightFoot")
			local side = char:FindFirstChild("LeftUpperLeg") and "Left" or "Right"
			if hrp and lt and uLeg and lLeg and foot then
				local rH = hrp:FindFirstChild("RootRigAttachment")
				local rL = lt:FindFirstChild("RootRigAttachment")
				local hL = lt:FindFirstChild(side .. "HipRigAttachment")
				local hU = uLeg:FindFirstChild(side .. "HipRigAttachment")
				local kU = uLeg:FindFirstChild(side .. "KneeRigAttachment")
				local kL = lLeg:FindFirstChild(side .. "KneeRigAttachment")
				local aL = lLeg:FindFirstChild(side .. "AnkleRigAttachment")
				local aF = foot:FindFirstChild(side .. "AnkleRigAttachment")
				if rH and rL and hL and hU and kU and kL and aL and aF then
					local legLen = math.abs(hU.Position.Y - kU.Position.Y) + math.abs(kL.Position.Y - aL.Position.Y) + math.abs(aF.Position.Y - (-foot.Size.Y * 0.5))
					local torsoOffset = rL.Position.Y - hL.Position.Y
					local hrpToRoot = hrp.Size.Y * 0.5 + rH.Position.Y
					local targetHip = (legLen + torsoOffset) - hrpToRoot
					if targetHip > 0.2 and targetHip < 25 then
						local deltaLift = targetHip - hum.HipHeight
						hum.HipHeight = targetHip
						if deltaLift > 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
							pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, deltaLift + 0.02, 0) end)
						end
					end
				end
			end

			-- 6. [Catalog Avatar Engine Reverse-Engineered Solver]:
			-- When BodyTypeScale or ProportionScale is set on R15, run CreateHumanoidModelFromDescription
			-- so Roblox's C++ Humanoid pipeline computes exact Rthro/tall limb taper, WrapTarget & HipHeight.
			if sc.BodyType ~= nil or sc.Proportion ~= nil then
				_NVL_CC_Bridge._shape_token = (_NVL_CC_Bridge._shape_token or 0) + 1
				local myShapeToken = _NVL_CC_Bridge._shape_token
				task.spawn(function()
					task.wait(0.05)
					if myShapeToken ~= _NVL_CC_Bridge._shape_token then return end
					if not char or not char.Parent or not hum or not hum.Parent or is_r6_character(char) then return end

					local baseDesc = nil
					if flags["custom_character"] and active_custom_desc then
						pcall(function() baseDesc = active_custom_desc:Clone() end)
					else
						pcall(function() baseDesc = hum:GetAppliedDescription() end)
					end
					if not baseDesc then return end

					baseDesc.HeightScale = math.clamp((baseSc.BodyHeightScale or 1) * hS, 0.2, 5.0)
					baseDesc.WidthScale = math.clamp((baseSc.BodyWidthScale or 1) * wS, 0.2, 5.0)
					baseDesc.DepthScale = math.clamp((baseSc.BodyDepthScale or 1) * dS, 0.2, 5.0)
					baseDesc.HeadScale = math.clamp((baseSc.HeadScale or 1) * hdS, 0.2, 5.0)
					if sc.BodyType ~= nil then
						baseDesc.BodyTypeScale = math.clamp(tonumber(sc.BodyType) or 0.3, 0, 1)
					end
					if sc.Proportion ~= nil then
						baseDesc.ProportionScale = math.clamp(tonumber(sc.Proportion) or 1, 0, 1)
					end

					local okGen, genModel = pcall(function()
						return Players:CreateHumanoidModelFromDescription(baseDesc, Enum.HumanoidRigType.R15)
					end)
					pcall(function() baseDesc:Destroy() end)
					if myShapeToken ~= _NVL_CC_Bridge._shape_token or not okGen or not genModel or not char.Parent then
						if genModel then safe_destroy_item(genModel) end
						return
					end

					for _, srcPart in ipairs(genModel:GetChildren()) do
						if srcPart:IsA("MeshPart") and srcPart.Name ~= "HumanoidRootPart" then
							local dstPart = char:FindFirstChild(srcPart.Name)
							if dstPart and dstPart:IsA("MeshPart") then
								dstPart.Size = srcPart.Size
								local dstOrig = dstPart:FindFirstChild("OriginalSize") or Instance.new("Vector3Value", dstPart)
								dstOrig.Name = "OriginalSize"
								local srcOrig = srcPart:FindFirstChild("OriginalSize")
								dstOrig.Value = (srcOrig and srcOrig:IsA("Vector3Value") and srcOrig.Value) or srcPart.Size
								for _, ch in ipairs(srcPart:GetChildren()) do
									if ch:IsA("Attachment") then
										local origAtt = ch:FindFirstChild("OriginalPosition")
										local origPos = (origAtt and origAtt:IsA("Vector3Value") and origAtt.Value) or ch.CFrame.Position
										setRigAttachment(dstPart, ch.Name, ch.CFrame, origPos)
									elseif ch:IsA("WrapTarget") then
										pcall(function()
											local oldWt = dstPart:FindFirstChildOfClass("WrapTarget")
											if oldWt then safe_destroy_item(oldWt) end
											ch:Clone().Parent = dstPart
										end)
									end
								end
								-- Refresh _scale_base_cache so subsequent Height/Width/Depth/Head drags stay proportional
								local invX = (srcPart.Name == "Head") and (1 / math.max(hdS, 0.01)) or (1 / math.max(wS, 0.01))
								local invY = (srcPart.Name == "Head") and (1 / math.max(hdS, 0.01)) or (1 / math.max(hS, 0.01))
								local invZ = (srcPart.Name == "Head") and (1 / math.max(hdS, 0.01)) or (1 / math.max(dS, 0.01))
								local attMap = {}
								for _, ch in ipairs(dstPart:GetChildren()) do
									if ch:IsA("Attachment") then
										attMap[ch.Name] = {
											cf = ch.CFrame,
											pos = Vector3.new(ch.CFrame.Position.X * invX, ch.CFrame.Position.Y * invY, ch.CFrame.Position.Z * invZ),
										}
									end
								end
								_scale_base_cache.parts[dstPart.Name] = {
									size = Vector3.new(dstPart.Size.X * invX, dstPart.Size.Y * invY, dstPart.Size.Z * invZ),
									atts = attMap,
								}
							end
						end
					end

					local genHum = genModel:FindFirstChildOfClass("Humanoid")
					if genHum then
						for _, nvName in ipairs({ "BodyHeightScale", "BodyWidthScale", "BodyDepthScale", "HeadScale", "BodyProportionScale", "BodyTypeScale" }) do
							local srcNv = genHum:FindFirstChild(nvName)
							if srcNv and srcNv:IsA("NumberValue") then
								local dstNv = hum:FindFirstChild(nvName) or Instance.new("NumberValue", hum)
								dstNv.Name = nvName
								dstNv.Value = srcNv.Value
							end
						end
						_scale_base_cache.humScales.BodyProportionScale = genHum:FindFirstChild("BodyProportionScale") and genHum.BodyProportionScale.Value or _scale_base_cache.humScales.BodyProportionScale
						_scale_base_cache.humScales.BodyTypeScale = genHum:FindFirstChild("BodyTypeScale") and genHum.BodyTypeScale.Value or _scale_base_cache.humScales.BodyTypeScale
					end

					if align_joints then align_joints(char, genModel) end
					if flags["misc_korblox"] == true or BodySystemState.Korblox == true then
						apply_v2uni_korblox(char)
					end

					-- Sync accessory welds & WrapLayers with newly morphed limbs
					local genWls = {}
					for _, acc in ipairs(char:GetChildren()) do
						if acc:IsA("Accessory") then
							local handle = acc:FindFirstChild("Handle")
							if handle and handle:IsA("BasePart") then
								local genAcc = genModel:FindFirstChild(acc.Name)
								local genHandle = genAcc and genAcc:FindFirstChild("Handle")
								if genHandle and genHandle:IsA("BasePart") then
									pcall(function() handle.Size = genHandle.Size end)
									local genSm = genHandle:FindFirstChildOfClass("SpecialMesh")
									local dstSm = handle:FindFirstChildOfClass("SpecialMesh")
									if genSm and dstSm then dstSm.Scale = genSm.Scale end
								end
								local att = handle:FindFirstChildOfClass("Attachment")
								local weld = handle:FindFirstChild("AccessoryWeld") or handle:FindFirstChildOfClass("Weld")
								if att and weld and weld.Part1 then
									local targetAtt = weld.Part1:FindFirstChild(att.Name)
									if targetAtt and targetAtt:IsA("Attachment") then
										weld.C1 = targetAtt.CFrame
										pcall(function() handle.CFrame = weld.Part1.CFrame * weld.C1 * weld.C0:Inverse() end)
									end
								end
								local wl = handle:FindFirstChildOfClass("WrapLayer")
								if wl then table.insert(genWls, wl) end
							end
						end
					end
					if #genWls > 0 then
						for _, wl in ipairs(genWls) do pcall(function() wl.Enabled = false end) end
						task.defer(function()
							for _, wl in ipairs(genWls) do
								if wl and wl.Parent then pcall(function() wl.Enabled = true end) end
							end
						end)
					end

					if genHum and genHum.HipHeight and genHum.HipHeight > 0.2 then
						local deltaLift = genHum.HipHeight - hum.HipHeight
						hum.HipHeight = genHum.HipHeight
						if hrp and deltaLift > 0.05 and hum.FloorMaterial ~= Enum.Material.Air then
							pcall(function() hrp.CFrame = hrp.CFrame + Vector3.new(0, deltaLift + 0.02, 0) end)
						end
					end

					safe_destroy_item(genModel)
				end)
			end
		end
	end

	_NVL_CC_Bridge.apply_scales_if_needed = function()
		local sc = BodySystemState and BodySystemState.Scales
		if not sc then return end
		if math.abs((tonumber(sc.Height) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Width) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Depth) or 1) - 1) > 0.001
			or math.abs((tonumber(sc.Head) or 1) - 1) > 0.001
			or sc.BodyType ~= nil
			or sc.Proportion ~= nil then
			ApplyClientBodyScales()
		end
	end

	local function ApplyBodyPreset(opt)
		BodySystemState.BodyPreset = opt
		local map = {
			["Default"] = { 1, 1, 1, 1, nil, nil },
			["Slim / Athletic"] = { 1.05, 0.85, 0.85, 0.95, nil, nil },
			["Chibi / Mini"] = { 0.65, 0.75, 0.75, 1.25, 0.0, 0.0 },
			["Tall / Giant"] = { 1.35, 1.1, 1.1, 1.0, nil, nil },
			["Buff / Heavy"] = { 1.1, 1.35, 1.3, 1.0, 0.5, 0.0 },
			["Blocky R6-Style"] = { 1.0, 1.0, 1.0, 1.0, 0.0, 0.0 },
			["Tall Rthro (Catalog)"] = { 1.05, 0.85, 0.92, 0.95, 1.0, 1.0 },
			["Rthro Slender"] = { 1.0, 0.8, 0.9, 0.95, 1.0, 0.0 },
		}
		local s = map[opt] or map["Default"]
		BodySystemState.Scales = { Height = s[1], Width = s[2], Depth = s[3], Head = s[4], BodyType = s[5], Proportion = s[6] }
		ApplyClientBodyScales()
	end

	local function SetBodyMaterial(matName)
		BodySystemState.Material = matName
		local char = lp and lp.Character
		if not char then return end
		local ok, mat = pcall(function() return Enum.Material[matName] end)
		if not ok or not mat then return end

		if _material_base_cache.char_ref ~= char then
			_material_base_cache.char_ref = char
			_material_base_cache.parts = {}
			for _, p in ipairs(char:GetChildren()) do
				if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
					local sa = p:FindFirstChildOfClass("SurfaceAppearance")
					_material_base_cache.parts[p] = {
						material = p.Material,
						textureId = p:IsA("MeshPart") and p.TextureID or nil,
						surfaceAppearance = sa,
					}
				end
			end
		end

		local isDefault = (matName == "SmoothPlastic")
		for _, p in ipairs(char:GetChildren()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				local cached = _material_base_cache.parts[p]
				pcall(function() p.Material = isDefault and (cached and cached.material or mat) or mat end)
				if p:IsA("MeshPart") and cached then
					if isDefault then
						pcall(function() p.TextureID = cached.textureId or "" end)
						if cached.surfaceAppearance and cached.surfaceAppearance.Parent == nil then
							pcall(function() cached.surfaceAppearance.Parent = p end)
						end
					elseif matName ~= "ForceField" then
						pcall(function() p.TextureID = "" end)
						if cached.surfaceAppearance and cached.surfaceAppearance.Parent == p then
							pcall(function() cached.surfaceAppearance.Parent = nil end)
						end
					end
				end
			end
		end
	end

	local function SetSkinColor(col)
		if typeof(col) ~= "Color3" then return end
		BodySystemState.SkinColor = col
		local char = lp and lp.Character
		if not char then return end
		local bc = char:FindFirstChildOfClass("BodyColors") or Instance.new("BodyColors", char)
		bc.HeadColor3 = col; bc.TorsoColor3 = col
		bc.LeftArmColor3 = col; bc.RightArmColor3 = col
		bc.LeftLegColor3 = col; bc.RightLegColor3 = col
		for _, p in ipairs(char:GetChildren()) do
			if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
				pcall(function() p.Color = col end)
			end
		end
	end

	local CloudRbmFiles = get_rbm_file_list()
	if #CloudRbmFiles == 0 then CloudRbmFiles = { "None" } end

	local function BuildDescFromRbmTable(data)
		return build_description_from_rbm_data(data)
	end

	local function LoadRbmDataAndDesc(fileNameOrLabel)
		local desc = load_description_from_rbm(fileNameOrLabel)
		return desc, nil
	end

	local function ScanRbmFolder(subFolders, includeCloud, prependNone)
		local list = {}
		local seen = {}
		if prependNone then
			seen["None"] = true
			table.insert(list, "None")
		end
		if listfiles and isfolder and type(subFolders) == "table" then
			for _, sub in ipairs(subFolders) do
				local dir = (sub:find(BASE_DIR, 1, true) == 1) and sub or (BASE_DIR .. "/" .. sub)
				if isfolder(dir) then
					local ok, files = pcall(listfiles, dir)
					if ok and type(files) == "table" then
						for _, fp in ipairs(files) do
							local fn = tostring(fp):match("([^/\\]+)$")
							if fn and fn:match("%.rbm$") and not seen[fn] then
								seen[fn] = true
								table.insert(list, fn)
							end
						end
					end
				elseif isfolder(sub) then
					local ok, files = pcall(listfiles, sub)
					if ok and type(files) == "table" then
						for _, fp in ipairs(files) do
							local fn = tostring(fp):match("([^/\\]+)$")
							if fn and fn:match("%.rbm$") and not seen[fn] then
								seen[fn] = true
								table.insert(list, fn)
							end
						end
					end
				end
			end
		end
		if includeCloud then
			for _, fn in ipairs(CloudRbmFiles) do
				if fn ~= "None" and not seen[fn] then
					seen[fn] = true
					table.insert(list, fn)
				end
			end
		end
		if #list == 0 then table.insert(list, "None") end
		return list
	end

	local function SaveUserIdToRbmFolder(userQuery, targetSubFolder, customTag)
		local cleanQuery = tostring(userQuery or ""):match("^%s*(.-)%s*$")
		if cleanQuery == "" then return false end
		local uid = tonumber(cleanQuery:match("^(%d+)"))
		if not uid then
			local okId, resId = pcall(function() return Players:GetUserIdFromNameAsync(cleanQuery) end)
			if okId and resId then uid = resId end
		end
		if not uid then
			MemoryUI:Notify({ Title = "Custom Character", Content = "Could not resolve User ID!", Duration = 2.5 })
			return false
		end
		local okD, desc = pcall(function() return Players:GetHumanoidDescriptionFromUserIdAsync(uid) end)
		if not okD or not desc then return false end
		local fn = tostring(customTag or cleanQuery):gsub("[^%w_%-]", "_") .. "_" .. tostring(uid) .. ".rbm"
		if writefile then
			EnsureFolders()
			local _, rbmPayload = extract_character_outfit(nil, nil, desc, true)
			if rbmPayload then
				rbmPayload.userId = uid
				rbmPayload.name = cleanQuery
			end
			invalidate_rbm_cache(fn)
			pcall(writefile, BASE_DIR .. "/" .. targetSubFolder .. "/" .. fn, HttpService:JSONEncode(rbmPayload))
			MemoryUI:Notify({ Title = "Custom Character", Content = "Saved " .. fn .. " to " .. targetSubFolder, Duration = 2.5 })
			return true
		end
		return false
	end

	local function ExtractCharacterToRbm(targetPlayerOrChar, overrideDesc, serverOnly)
		local targetChar = typeof(targetPlayerOrChar) == "Instance" and (targetPlayerOrChar:IsA("Player") and targetPlayerOrChar.Character or targetPlayerOrChar) or nil
		local targetPlr = typeof(targetPlayerOrChar) == "Instance" and (targetPlayerOrChar:IsA("Player") and targetPlayerOrChar or (targetChar and Players:GetPlayerFromCharacter(targetChar))) or nil
		local desc, rbmData, inspectList, _, nameToId = extract_character_outfit(targetChar, targetPlr, overrideDesc, serverOnly)
		if rbmData and targetPlr then
			rbmData.userId = targetPlr.UserId
			rbmData.name = targetPlr.Name
		end
		return desc, rbmData, inspectList or {}, nameToId or {}
	end

	-- Wardrobe 547-Item Catalog + State + Engine (Sub-section 5.4)
	local WARDROBE_SAVE_FILE = BASE_DIR .. "/nvl_win_wardrobe.json"
	local WardrobeSaved = SafeReadJSON({ WARDROBE_SAVE_FILE, "NVL_Private/neverlose_wardrobe_data.json" }, { custom = {}, selected = {} })
	WardrobeSaved.custom = WardrobeSaved.custom or {}
	WardrobeSaved.selected = WardrobeSaved.selected or {}
	local WardrobeCatalog = wardrobe_catalog
	for custKey, custId in pairs(WardrobeSaved.custom) do
		local cCat, cSlot, cName = tostring(custKey):match("^(.-)::(.-)::(.+)$")
		if cCat and cSlot and cName and WardrobeCatalog[cCat] and WardrobeCatalog[cCat][cSlot] then
			local exists = false
			for _, it in ipairs(WardrobeCatalog[cCat][cSlot]) do
				if it.name == cName then exists = true; break end
			end
			if not exists then
				table.insert(WardrobeCatalog[cCat][slot or cSlot], { name = cName, id = tostring(custId) })
			end
		end
	end

	local WardrobeState = {
		Enabled = false,
		Mode = "Freedom",
		Category = "1. Accessories",
		Slot = "Head",
		CustomIdInput = "",
		CustomNameInput = "",
		EquippedInstances = {},
	}
	local function SaveWardrobeState()
		SafeWriteJSON(WARDROBE_SAVE_FILE, WardrobeSaved)
	end
	local function ClearWardrobeEquipped()
		for k, inst in pairs(WardrobeState.EquippedInstances) do
			safe_destroy_item(inst)
			WardrobeState.EquippedInstances[k] = nil
		end
		local char = lp and lp.Character
		if char then
			for _, ch in ipairs(char:GetChildren()) do
				if ch:GetAttribute("NVL_Wardrobe") then
					safe_destroy_item(ch)
				end
			end
		end
	end
	local function SyncWardrobeItems()
		if not WardrobeState.Enabled then
			ClearWardrobeEquipped()
			return
		end
		local char = lp and lp.Character
		if not char then return end
		SnapshotOriginalAvatar()
		local head = char:FindFirstChild("Head")
		local wantedIds = {}
		local mode = WardrobeState.Mode
		for cat, slots in pairs(WardrobeCatalog) do
			for slot, list in pairs(slots) do
				local key = mode .. "::" .. cat .. "::" .. slot
				local selList = WardrobeSaved.selected[key] or {}
				for _, selName in ipairs(selList) do
					for _, it in ipairs(list) do
						if it.name == selName then
							if cat == "3. Head & Body" and (slot == "Torso" or slot == "Arms" or slot == "Legs") then
								apply_wardrobe_limb(slot, it.id)
							elseif cat == "3. Head & Body" and slot == "Skin" and tonumber(it.id) then
								local okBc, bcCol = pcall(function() return BrickColor.new(tonumber(it.id)).Color end)
								if okBc and bcCol then SetSkinColor(bcCol) end
							else
								for oneId in tostring(it.id):gmatch("%d+") do
									wantedIds[oneId] = true
								end
							end
							break
						end
					end
				end
			end
		end
		for instKey, inst in pairs(WardrobeState.EquippedInstances) do
			local wid = inst and inst:GetAttribute("NVL_Wardrobe_ID")
			if not wid or not wantedIds[wid] or not inst.Parent then
				safe_destroy_item(inst)
				WardrobeState.EquippedInstances[instKey] = nil
			end
		end
		for idStr, _ in pairs(wantedIds) do
			local instKey = "ID_" .. idStr
			if not WardrobeState.EquippedInstances[instKey] or not WardrobeState.EquippedInstances[instKey].Parent then
				task.spawn(function()
					local objs = cached_get_obj(idStr)
					if not objs or not char.Parent or not WardrobeState.Enabled then return end
					for _, obj in ipairs(objs) do
						local clone = obj:Clone()
						clone.Name = "NVL_Wardrobe_" .. idStr
						clone:SetAttribute("NVL_Wardrobe", true)
						clone:SetAttribute("NVL_Wardrobe_ID", idStr)
						if clone:IsA("Accessory") and weld_accessory_to_char then
							weld_accessory_to_char(clone, char, head, { AssetId = tonumber(idStr) }, nil)
							WardrobeState.EquippedInstances[instKey] = clone
							break
						elseif clone:IsA("Shirt") or clone:IsA("Pants") or clone:IsA("ShirtGraphic") then
							clone.Parent = char
							WardrobeState.EquippedInstances[instKey] = clone
							break
						end
					end
				end)
			end
		end
	end
	getgenv()._NVL_SyncWardrobeAfterChar = SyncWardrobeItems

	-- Auto-reapply Custom Character across Respawns
	NVL_Connect(lp.CharacterAdded, function(newChar)
		local hum = newChar:WaitForChild("Humanoid", 10)
		local head = newChar:WaitForChild("Head", 10)
		local hrp = newChar:WaitForChild("HumanoidRootPart", 10)
		if not hum or not head or not hrp then return end
		-- Wait for Roblox server appearance to finish loading (with 2.5s timeout) so it doesn't overwrite Custom Character
		if lp.HasAppearanceLoaded and not lp:HasAppearanceLoaded() then
			local loaded = false
			local conn = lp.CharacterAppearanceLoaded:Connect(function(loadedChar)
				if loadedChar == newChar then loaded = true end
			end)
			local t0 = os.clock()
			while not loaded and os.clock() - t0 < 2.5 and newChar.Parent do
				task.wait(0.05)
			end
			conn:Disconnect()
		end
		task.wait(0.15)
		if lp.Character ~= newChar or not newChar.Parent then return end
		pre_korblox_leg_state = nil
		hidden_right_foot_accs = {}
		snapshot_default_avatar(newChar)
		if flags["custom_character"] or BodySystemState.AutoReapply then
			if active_custom_desc then
				apply_custom_character(active_custom_desc)
			elseif BodySystemState.LastUserQuery then
				ApplyCustomCharacter(BodySystemState.LastUserQuery)
			end
		elseif flags["misc_korblox"] and do_korblox then
			do_korblox(true)
		end
		if WardrobeState.Enabled then
			task.delay(0.3, SyncWardrobeItems)
		end
	end)
	-- ====================================================================
	-- PART 3: FLOATING POPUPS (SKIN COLOR LEGEND + 3D PLAYER OUTFIT INSPECTOR)
	-- ====================================================================
	local LegendPopup = Instance.new("Frame")
	LegendPopup.Name = "NVL_SkinColorLegend"
	LegendPopup.Parent = OverlayGui
	LegendPopup.Size = UDim2.new(0, 290, 0, 215)
	LegendPopup.Position = UDim2.new(0.5, -145, 0.5, -108)
	LegendPopup.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
	LegendPopup.BorderSizePixel = 0
	LegendPopup.Visible = false
	LegendPopup.Active = true
	LegendPopup.ZIndex = 300
	Instance.new("UICorner", LegendPopup).CornerRadius = UDim.new(0, 8)
	local legStroke = Instance.new("UIStroke", LegendPopup)
	legStroke.Color = Color3.fromRGB(186, 145, 252)
	legStroke.Thickness = 1
	do
		local hdr = Instance.new("TextLabel", LegendPopup)
		hdr.Size = UDim2.new(1, -40, 0, 32)
		hdr.Position = UDim2.new(0, 12, 0, 0)
		hdr.BackgroundTransparency = 1
		hdr.Font = Enum.Font.GothamBold
		hdr.Text = "Skin Tag & Color Legend"
		hdr.TextColor3 = Color3.fromRGB(235, 235, 245)
		hdr.TextSize = 12
		hdr.TextXAlignment = Enum.TextXAlignment.Left
		hdr.ZIndex = 301

		local closeB = Instance.new("TextButton", LegendPopup)
		closeB.Size = UDim2.new(0, 24, 0, 24)
		closeB.Position = UDim2.new(1, -30, 0, 4)
		closeB.BackgroundColor3 = Color3.fromRGB(28, 16, 20)
		closeB.Text = "X"
		closeB.Font = Enum.Font.GothamBold
		closeB.TextSize = 11
		closeB.TextColor3 = Color3.fromRGB(240, 85, 85)
		closeB.ZIndex = 301
		Instance.new("UICorner", closeB).CornerRadius = UDim.new(0, 5)
		closeB.MouseButton1Click:Connect(function() LegendPopup.Visible = false end)

		local entries = {
			{ tag = "Rich / Korblox", col = Color3.fromRGB(85, 175, 255), desc = "High-value / Korblox / Headless outfits" },
			{ tag = "Y2K / Aesthetic", col = Color3.fromRGB(245, 130, 205), desc = "Soft pastel, doll, preppy & coquette" },
			{ tag = "Grunge / Dark", col = Color3.fromRGB(165, 120, 255), desc = "Gothic, street, dark tactical styles" },
			{ tag = "Favourite (⭐)", col = Color3.fromRGB(255, 205, 70), desc = "Pinned to top of preset & emote lists" },
			{ tag = "Cloud (.rbm)", col = Color3.fromRGB(80, 225, 150), desc = "Synced from GitHub Character repository" },
		}
		for i, e in ipairs(entries) do
			local row = Instance.new("Frame", LegendPopup)
			row.Size = UDim2.new(1, -24, 0, 30)
			row.Position = UDim2.new(0, 12, 0, 34 + (i - 1) * 34)
			row.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
			row.BorderSizePixel = 0
			row.ZIndex = 301
			Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

			local dot = Instance.new("Frame", row)
			dot.Size = UDim2.new(0, 8, 0, 8)
			dot.Position = UDim2.new(0, 10, 0.5, -4)
			dot.BackgroundColor3 = e.col
			dot.BorderSizePixel = 0
			dot.ZIndex = 302
			Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

			local t1 = Instance.new("TextLabel", row)
			t1.Size = UDim2.new(0, 105, 1, 0)
			t1.Position = UDim2.new(0, 24, 0, 0)
			t1.BackgroundTransparency = 1
			t1.Font = Enum.Font.GothamBold
			t1.Text = e.tag
			t1.TextColor3 = e.col
			t1.TextSize = 10.5
			t1.TextXAlignment = Enum.TextXAlignment.Left
			t1.ZIndex = 302

			local t2 = Instance.new("TextLabel", row)
			t2.Size = UDim2.new(1, -135, 1, 0)
			t2.Position = UDim2.new(0, 130, 0, 0)
			t2.BackgroundTransparency = 1
			t2.Font = Enum.Font.GothamMedium
			t2.Text = e.desc
			t2.TextColor3 = Color3.fromRGB(165, 168, 180)
			t2.TextSize = 9.5
			t2.TextXAlignment = Enum.TextXAlignment.Left
			t2.ZIndex = 302
		end
	end

	-- 3D Click-to-Inspect Outfit Panel (Imported from NVL.lua: Panel 1 Profile + Panel 2 View Outfit)
	local ClickInspectEnabled = false
	local OpenPlayerInspector = nil
	local OnCopierUpdatedCallback = nil
	;(function()
		-- PHAN 2: FLOATING PANEL "TARGET PLAYER INSPECTOR" (EXACT REPLICA CUA ANH)
		-- =====================================================================
		local last_extracted_desc = nil
		local last_extracted_rbm = nil
		local last_extracted_list = nil
		local last_extracted_csv = nil
		local function refresh_inspect_dropdown(inspectList, nameToId)
			if OnCopierUpdatedCallback then
				pcall(OnCopierUpdatedCallback, nil, inspectList, nameToId, last_extracted_desc, last_extracted_rbm)
			end
		end

		local inspected_desc = nil
		local inspected_inspect_list = {}
		local inspected_all_ids_csv = ""
		local inspected_rbm_data = nil
		-- =====================================================================
		-- PANEL-LEVEL BOUNDARY ISOLATION (Tách biệt riêng panel, tự do chuột game)
		-- =====================================================================
		local player_menu_panel = nil
		local view_outfit_panel = nil
		local open_view_outfit_window = nil
		local vo_target_model = nil
		local vo_local_template = nil
		local vo_active_preview_model = nil

		local function cleanup_vo_models()
			if vo_active_preview_model then
				pcall(function() vo_active_preview_model:Destroy() end)
				vo_active_preview_model = nil
			end
			if vo_target_model then
				pcall(function() vo_target_model:Destroy() end)
				vo_target_model = nil
			end
			if vo_local_template then
				pcall(function() vo_local_template:Destroy() end)
				vo_local_template = nil
			end
		end

		local function close_all_inspector_panels()
			getgenv()._nvl_inspector_open = false
			if player_menu_panel then player_menu_panel.Visible = false end
			if view_outfit_panel then view_outfit_panel.Visible = false end
			cleanup_vo_models()
		end

		-- =====================================================================
		-- [PANEL 1] AUTHENTIC CATALOG PLAYER PROFILE MENU (ANH 2)
		-- 360x300 Olive/Green theme, Avatar Headshot, 3D Preview, 6 Full Buttons
		-- =====================================================================
		player_menu_panel = library:create("Frame", {
			Parent = library.gui,
			Name = "NVL_CatalogPlayerMenuPanel",
			Size = UDim2.new(0, 360, 0, 300),
			Position = UDim2.new(0.5, -180, 0.5, -150),
			BackgroundColor3 = Color3.fromRGB(44, 60, 48),
			BorderSizePixel = 0,
			ZIndex = 400,
			Visible = false,
			Active = true,
			Selectable = true,
		})
		library:create("UICorner", { Parent = player_menu_panel, CornerRadius = UDim.new(0, 14) })
		library:create("UIStroke", {
			Parent = player_menu_panel,
			Color = Color3.fromRGB(60, 84, 68),
			Thickness = 1.5,
			Transparency = 0.2,
		})

		-- Drop Shadow / Depth Frame riêng biệt cho Panel 1 (Không ảnh hưởng toàn màn hình)
		local pm_shadow = library:create("Frame", {
			Parent = player_menu_panel,
			Name = "PanelShadow",
			Size = UDim2.new(1, 14, 1, 14),
			Position = UDim2.new(0, -7, 0, -7),
			BackgroundColor3 = Color3.fromRGB(15, 22, 17),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 399,
		})
		library:create("UICorner", { Parent = pm_shadow, CornerRadius = UDim.new(0, 18) })

		-- Header Bar (Draggable handle)
		local pm_header_bar = library:create("Frame", {
			Parent = player_menu_panel,
			Size = UDim2.new(1, 0, 0, 42),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 402,
		})

		local is_pm_dragging = false
		local pm_drag_start = nil
		local pm_start_pos = nil

		pm_header_bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				is_pm_dragging = true
				pm_drag_start = input.Position
				pm_start_pos = player_menu_panel.Position
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if is_pm_dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - pm_drag_start
				player_menu_panel.Position = UDim2.new(
					pm_start_pos.X.Scale, pm_start_pos.X.Offset + delta.X,
					pm_start_pos.Y.Scale, pm_start_pos.Y.Offset + delta.Y
				)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				is_pm_dragging = false
			end
		end)

		-- Avatar Headshot Image at Top Left
		local pm_avatar_icon = library:create("ImageLabel", {
			Parent = pm_header_bar,
			Size = UDim2.new(0, 28, 0, 28),
			Position = UDim2.new(0, 12, 0, 7),
			BackgroundTransparency = 1,
			Image = "rbxthumb://type=AvatarHeadShot&id=1&w=48&h=48",
			ZIndex = 403,
		})
		library:create("UICorner", { Parent = pm_avatar_icon, CornerRadius = UDim.new(1, 0) })

		-- Title Label: DisplayName (@Username)
		local pm_username_label = library:create("TextLabel", {
			Parent = pm_header_bar,
			Size = UDim2.new(1, -85, 1, 0),
			Position = UDim2.new(0, 46, 0, 0),
			BackgroundTransparency = 1,
			Text = "Player (@Username)",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 403,
		})

		-- Close Button: White 'X' (Crisp Gotham font, zero broken square glyph)
		local pm_close_btn = library:create("TextButton", {
			Parent = pm_header_bar,
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(1, -32, 0, 8),
			BackgroundTransparency = 1,
			Text = "X",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 18,
			ZIndex = 450,
		})
		pm_close_btn.MouseEnter:Connect(function() pm_close_btn.TextColor3 = Color3.fromRGB(255, 100, 100) end)
		pm_close_btn.MouseLeave:Connect(function() pm_close_btn.TextColor3 = Color3.fromRGB(255, 255, 255) end)
		pm_close_btn.MouseButton1Click:Connect(close_all_inspector_panels)

		-- Left Column: 3D Character Viewport Preview (360° Orbit)
		local pm_vp_frame = library:create("ViewportFrame", {
			Parent = player_menu_panel,
			Size = UDim2.new(0, 155, 0, 215),
			Position = UDim2.new(0, 14, 0, 42),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(180, 180, 180),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -1, -1),
			ZIndex = 401,
		})
		local pm_vp_cam = Instance.new("Camera")
		pm_vp_cam.Parent = pm_vp_frame
		pm_vp_frame.CurrentCamera = pm_vp_cam
		local pm_vp_world = Instance.new("WorldModel")
		pm_vp_world.Parent = pm_vp_frame

		local pm_preview_yaw = 0
		local is_pm_vp_dragging = false
		local pm_drag_start_x = 0

		pm_vp_frame.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2 then
				is_pm_vp_dragging = true
				pm_drag_start_x = inp.Position.X
			end
		end)

		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2 then
				is_pm_vp_dragging = false
			end
		end)

		UserInputService.InputChanged:Connect(function(inp)
			if is_pm_vp_dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
				local deltaX = inp.Position.X - pm_drag_start_x
				pm_drag_start_x = inp.Position.X
				pm_preview_yaw = pm_preview_yaw - (deltaX * 0.02)
				local root = pm_vp_world:FindFirstChild("HumanoidRootPart", true) or pm_vp_world:FindFirstChild("Torso", true) or pm_vp_world:FindFirstChild("UpperTorso", true)
				if root then
					root.CFrame = CFrame.new(0, 0, 0) * CFrame.Angles(0, pm_preview_yaw, 0)
				end
			end
		end)

		-- Pink Heart Box at Bottom-Left: ♡ 132
		local pm_heart_box = library:create("Frame", {
			Parent = player_menu_panel,
			Size = UDim2.new(0, 155, 0, 30),
			Position = UDim2.new(0, 14, 1, -38),
			BackgroundTransparency = 1,
			ZIndex = 402,
		})
		library:create("TextLabel", {
			Parent = pm_heart_box,
			Size = UDim2.new(0, 24, 1, 0),
			Position = UDim2.new(0, 4, 0, 0),
			BackgroundTransparency = 1,
			Text = "♡",
			TextColor3 = Color3.fromRGB(255, 120, 140),
			Font = Enum.Font.GothamBold,
			TextSize = 22,
			ZIndex = 403,
		})
		local pm_heart_count = library:create("TextLabel", {
			Parent = pm_heart_box,
			Size = UDim2.new(1, -32, 1, 0),
			Position = UDim2.new(0, 30, 0, 0),
			BackgroundTransparency = 1,
			Text = "132",
			TextColor3 = Color3.fromRGB(255, 135, 155),
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 403,
		})

		-- Right Column: 6 Full Action Buttons
		local pm_btn_col = library:create("Frame", {
			Parent = player_menu_panel,
			Size = UDim2.new(0, 165, 0, 246),
			Position = UDim2.new(0, 180, 0, 44),
			BackgroundTransparency = 1,
			ZIndex = 402,
		})
		local pm_btn_layout = Instance.new("UIListLayout")
		pm_btn_layout.FillDirection = Enum.FillDirection.Vertical
		pm_btn_layout.Padding = UDim.new(0, 6)
		pm_btn_layout.SortOrder = Enum.SortOrder.LayoutOrder
		pm_btn_layout.Parent = pm_btn_col

		local function make_catalog_action_btn(text, callback)
			local btn = library:create("TextButton", {
				Parent = pm_btn_col,
				Size = UDim2.new(1, 0, 0, 35),
				BackgroundColor3 = Color3.fromRGB(54, 74, 60),
				BorderSizePixel = 0,
				Text = text,
				TextColor3 = Color3.fromRGB(255, 255, 255),
				Font = Enum.Font.GothamBold,
				TextSize = 14,
				AutoButtonColor = false,
				ZIndex = 403,
			})
			library:create("UICorner", { Parent = btn, CornerRadius = UDim.new(0, 8) })
			btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(68, 96, 78) end)
			btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Color3.fromRGB(54, 74, 60) end)
			btn.MouseButton1Click:Connect(callback)
			return btn
		end

		-- Button 1: Wear Outfit
		make_catalog_action_btn("Wear Outfit", function()
			if inspected_player and inspected_player.Character then
				CopyOutfitFromPlayer(inspected_player); local ok = true
				if ok and library and library.notification then
					library:notification({ text = "👕 Applied outfit from " .. (inspected_player.DisplayName or inspected_player.Name), time = 2.5 })
				end
			end
		end)

		-- Button 2: View Outfit (Opens full View Outfit window Image 1)
		make_catalog_action_btn("View Outfit", function()
			if inspected_player then
				if open_view_outfit_window then
					open_view_outfit_window(inspected_player)
				end
			end
		end)

		-- Button 3: Send Robux
		make_catalog_action_btn("Send Robux", function()
			if inspected_player and library and library.notification then
				library:notification({ text = "💸 Send Robux to @" .. inspected_player.Name, time = 2.5 })
			end
		end)

		-- Button 4: Add Friend
		make_catalog_action_btn("Add Friend", function()
			if inspected_player and inspected_player ~= LocalPlayer then
				pcall(function() StarterGui:SetCore("PromptSendFriendRequest", inspected_player) end)
			end
		end)

		-- Button 5: Hide User / Unhide User
		local hide_btn = nil
		hide_btn = make_catalog_action_btn("Hide User", function()
			if inspected_player and inspected_player.Character then
				local isHidden = false
				for _, p in ipairs(inspected_player.Character:GetDescendants()) do
					if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
						p.LocalTransparencyModifier = (p.LocalTransparencyModifier > 0.5) and 0 or 1
						isHidden = (p.LocalTransparencyModifier > 0.5)
					end
				end
				hide_btn.Text = isHidden and "Unhide User" or "Hide User"
			end
		end)

		-- Button 6: Block User
		make_catalog_action_btn("Block User", function()
			if inspected_player and inspected_player ~= LocalPlayer then
				pcall(function() StarterGui:SetCore("PromptBlockPlayer", inspected_player) end)
			end
		end)

		-- =====================================================================
		-- [PANEL 2] VIEW OUTFIT CATALOG WINDOW (ANH 1)
		-- 360° XYZ Orbit Character, 2-Column Asset Grid, Real Robux Icon,
		-- 27-Category Hover Preview, Purchase Button
		-- =====================================================================
		view_outfit_panel = library:create("Frame", {
			Parent = library.gui,
			Name = "NVL_ViewOutfitPanel",
			Size = UDim2.new(0, 560, 0, 375),
			Position = UDim2.new(0.5, -280, 0.5, -187),
			BackgroundColor3 = Color3.fromRGB(28, 30, 36),
			BorderSizePixel = 0,
			ZIndex = 410,
			Visible = false,
			Active = true,
			Selectable = true,
		})
		library:create("UICorner", { Parent = view_outfit_panel, CornerRadius = UDim.new(0, 12) })
		library:create("UIStroke", {
			Parent = view_outfit_panel,
			Color = Color3.fromRGB(52, 56, 68),
			Thickness = 1.5,
			Transparency = 0.2,
		})

		-- Drop Shadow / Depth Frame riêng biệt cho Panel 2 (Không ảnh hưởng toàn màn hình)
		local vo_shadow = library:create("Frame", {
			Parent = view_outfit_panel,
			Name = "PanelShadow",
			Size = UDim2.new(1, 14, 1, 14),
			Position = UDim2.new(0, -7, 0, -7),
			BackgroundColor3 = Color3.fromRGB(10, 12, 16),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 409,
		})
		library:create("UICorner", { Parent = vo_shadow, CornerRadius = UDim.new(0, 16) })

		-- Header Bar (Draggable handle & Close button)
		local vo_header_bar = library:create("Frame", {
			Parent = view_outfit_panel,
			Size = UDim2.new(1, 0, 0, 38),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 412,
		})

		local is_vo_dragging = false
		local vo_drag_start = nil
		local vo_start_pos = nil

		vo_header_bar.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				is_vo_dragging = true
				vo_drag_start = input.Position
				vo_start_pos = view_outfit_panel.Position
			end
		end)

		UserInputService.InputChanged:Connect(function(input)
			if is_vo_dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
				local delta = input.Position - vo_drag_start
				view_outfit_panel.Position = UDim2.new(
					vo_start_pos.X.Scale, vo_start_pos.X.Offset + delta.X,
					vo_start_pos.Y.Scale, vo_start_pos.Y.Offset + delta.Y
				)
			end
		end)

		UserInputService.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				is_vo_dragging = false
			end
		end)

		-- Title Label: @Username's Outfit
		local vo_title_label = library:create("TextLabel", {
			Parent = vo_header_bar,
			Size = UDim2.new(1, -70, 1, 0),
			Position = UDim2.new(0, 216, 0, 0),
			BackgroundTransparency = 1,
			Text = "@Username's Outfit",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 17,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 413,
		})

		-- Close Button: White 'X'
		local vo_close_btn = library:create("TextButton", {
			Parent = vo_header_bar,
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(1, -34, 0, 6),
			BackgroundTransparency = 1,
			Text = "X",
			TextColor3 = Color3.fromRGB(240, 245, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			ZIndex = 450,
		})
		vo_close_btn.MouseEnter:Connect(function() vo_close_btn.TextColor3 = Color3.fromRGB(255, 90, 90) end)
		vo_close_btn.MouseLeave:Connect(function() vo_close_btn.TextColor3 = Color3.fromRGB(240, 245, 255) end)
		vo_close_btn.MouseButton1Click:Connect(close_all_inspector_panels)

		-- Left Column: Full 3D Character Viewport (360° XYZ Orbit, NO wear button)
		local vo_left_col = library:create("Frame", {
			Parent = view_outfit_panel,
			Size = UDim2.new(0, 195, 1, -48),
			Position = UDim2.new(0, 12, 0, 38),
			BackgroundColor3 = Color3.fromRGB(24, 26, 32),
			BorderSizePixel = 0,
			ZIndex = 411,
		})
		library:create("UICorner", { Parent = vo_left_col, CornerRadius = UDim.new(0, 10) })
		library:create("UIStroke", {
			Parent = vo_left_col,
			Color = Color3.fromRGB(42, 46, 56),
			Thickness = 1,
			Transparency = 0.5,
		})

		-- Reset Camera / 3D Orbit Badge
		local vo_reset_cam_btn = library:create("TextButton", {
			Parent = vo_left_col,
			Size = UDim2.new(0, 28, 0, 22),
			Position = UDim2.new(0, 8, 0, 8),
			BackgroundTransparency = 0.5,
			BackgroundColor3 = Color3.fromRGB(32, 36, 46),
			BorderSizePixel = 0,
			Text = "3D",
			TextColor3 = Color3.fromRGB(220, 225, 240),
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			ZIndex = 420,
		})
		library:create("UICorner", { Parent = vo_reset_cam_btn, CornerRadius = UDim.new(0, 6) })

		-- 3D Character ViewportFrame
		local vo_vp_frame = library:create("ViewportFrame", {
			Parent = vo_left_col,
			Size = UDim2.new(1, 0, 1, 0),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Ambient = Color3.fromRGB(200, 200, 200),
			LightColor = Color3.fromRGB(255, 255, 255),
			LightDirection = Vector3.new(-1, -1.5, -1),
			ZIndex = 415,
		})
		local vo_vp_cam = Instance.new("Camera")
		vo_vp_cam.Parent = vo_vp_frame
		vo_vp_frame.CurrentCamera = vo_vp_cam
		local vo_vp_world = Instance.new("WorldModel")
		vo_vp_world.Parent = vo_vp_frame

		-- 360° XYZ Camera Math
		local vo_cam_yaw = 0
		local vo_cam_pitch = 0
		local vo_cam_center = Vector3.new(0, 0.35, 0)
		local vo_cam_dist = 5.6
		local is_vo_vp_dragging = false
		local vo_last_mouse = Vector2.zero

		local function update_vo_vp_cam(override_center, override_dist, override_yaw)
			local c = override_center or vo_cam_center
			local d = override_dist or vo_cam_dist
			local y = override_yaw or vo_cam_yaw
			local p = vo_cam_pitch
			local rot = CFrame.Angles(0, y, 0) * CFrame.Angles(p, 0, 0)
			local pos = c + (rot * Vector3.new(0, 0, d))
			vo_vp_cam.CFrame = CFrame.lookAt(pos, c)
		end

		vo_reset_cam_btn.MouseButton1Click:Connect(function()
			vo_cam_yaw = 0
			vo_cam_pitch = 0
			vo_cam_dist = 5.6
			update_vo_vp_cam()
		end)

		vo_vp_frame.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2 then
				is_vo_vp_dragging = true
				vo_last_mouse = UserInputService:GetMouseLocation()
			end
		end)

		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.MouseButton2 then
				is_vo_vp_dragging = false
			end
		end)

		UserInputService.InputChanged:Connect(function(inp)
			if is_vo_vp_dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
				local cur_mouse = UserInputService:GetMouseLocation()
				local delta = cur_mouse - vo_last_mouse
				vo_last_mouse = cur_mouse
				vo_cam_yaw = vo_cam_yaw - (delta.X * 0.015)
				vo_cam_pitch = math.clamp(vo_cam_pitch + (delta.Y * 0.015), -1.2, 1.2)
				update_vo_vp_cam()
			elseif inp.UserInputType == Enum.UserInputType.MouseWheel then
				vo_cam_dist = math.clamp(vo_cam_dist - (inp.Position.Z * 0.5), 1.8, 10.0)
				update_vo_vp_cam()
			end
		end)

		-- Right Column: Asset Grid + Bottom Bar
		local vo_right_col = library:create("Frame", {
			Parent = view_outfit_panel,
			Size = UDim2.new(1, -224, 1, -48),
			Position = UDim2.new(0, 214, 0, 38),
			BackgroundTransparency = 1,
			ZIndex = 411,
		})

		local vo_asset_scroll = library:create("ScrollingFrame", {
			Parent = vo_right_col,
			Size = UDim2.new(1, 0, 1, -40),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 3,
			ScrollBarImageColor3 = Color3.fromRGB(80, 85, 105),
			CanvasSize = UDim2.new(0, 0, 0, 0),
			ZIndex = 415,
		})

		library:create("UIGridLayout", {
			Parent = vo_asset_scroll,
			CellSize = UDim2.new(0, 154, 0, 155),
			CellPadding = UDim2.new(0, 8, 0, 8),
			SortOrder = Enum.SortOrder.LayoutOrder,
		})

		-- Bottom Bar: Total Price + Purchase Button
		local vo_bottom_bar = library:create("Frame", {
			Parent = vo_right_col,
			Size = UDim2.new(1, 0, 0, 36),
			Position = UDim2.new(0, 0, 1, -36),
			BackgroundTransparency = 1,
			ZIndex = 415,
		})

		local vo_total_robux_icon = library:create("ImageLabel", {
			Parent = vo_bottom_bar,
			Size = UDim2.new(0, 16, 0, 16),
			Position = UDim2.new(0, 4, 0.5, -8),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/common/robux_small.png",
			ImageColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 417,
		})

		local vo_total_price_label = library:create("TextLabel", {
			Parent = vo_bottom_bar,
			Size = UDim2.new(0.5, -24, 1, 0),
			Position = UDim2.new(0, 24, 0, 0),
			BackgroundTransparency = 1,
			Text = "0",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 416,
		})

		local vo_purchase_btn = library:create("TextButton", {
			Parent = vo_bottom_bar,
			Size = UDim2.new(0, 100, 0, 30),
			Position = UDim2.new(1, -104, 0, 3),
			BackgroundColor3 = Color3.fromRGB(48, 52, 64),
			BorderSizePixel = 0,
			Text = "Purchase",
			TextColor3 = Color3.fromRGB(245, 248, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 12,
			ZIndex = 416,
		})
		library:create("UICorner", { Parent = vo_purchase_btn, CornerRadius = UDim.new(0, 6) })
		library:create("UIStroke", {
			Parent = vo_purchase_btn,
			Color = Color3.fromRGB(70, 75, 92),
			Thickness = 1,
			Transparency = 0.5,
		})
		vo_purchase_btn.MouseButton1Click:Connect(function()
			if setclipboard and inspected_all_ids_csv ~= "" then
				pcall(setclipboard, inspected_all_ids_csv)
				if library and library.notification then
					library:notification({ text = "📋 Copied all outfit Asset IDs!", time = 2.5 })
				end
			end
		end)

		-- Authentic Catalog Avatar Creator Camera CFrame Resolver
		local function get_cam_cframe_for_asset(npc, propName, assetTypeName)
			if not npc then return nil end
			local hrp = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Torso") or npc:FindFirstChild("UpperTorso")
			local head = npc:FindFirstChild("Head")
			if not hrp or not head then return nil end

			local p = propName or ""
			local t = string.lower(assetTypeName or "")
			local camPos, lookAtPos

			if p == "MoodAnimation" or p == "Face" or p == "Head" or p == "HatAccessory" or p == "HairAccessory" or p == "FaceAccessory"
				or t:find("hat") or t:find("hair") or t:find("face") or t:find("head") then
				camPos = (head.CFrame + head.CFrame.LookVector * 2.5).Position
				lookAtPos = head.Position
			elseif p == "Torso" or p == "GraphicTShirt" or p == "Shirt" or p == "FrontAccessory"
				or t:find("shirt") or t:find("jacket") or t:find("sweater") or t:find("front") or t:find("torso") then
				camPos = (hrp.CFrame + hrp.CFrame.LookVector * 3.25).Position + Vector3.new(0, 0.5, 0)
				lookAtPos = hrp.Position
			elseif p == "NeckAccessory" or p == "ShouldersAccessory" or t:find("neck") or t:find("shoulder") then
				camPos = (hrp.CFrame + hrp.CFrame.UpVector * (hrp.Size.Y * 0.5) + hrp.CFrame.LookVector * 2.25).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.UpVector * (hrp.Size.Y * 0.5)).Position
			elseif p == "WaistAccessory" or t:find("waist") then
				camPos = (hrp.CFrame + hrp.CFrame.UpVector * (-hrp.Size.Y * 0.4) + hrp.CFrame.LookVector * 2.25).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.UpVector * (-hrp.Size.Y * 0.4)).Position
			elseif p == "BackAccessory" or t:find("back") then
				camPos = (hrp.CFrame + hrp.CFrame.LookVector * -3).Position
				lookAtPos = hrp.Position
			elseif p == "LeftArm" or t:find("leftarm") then
				camPos = (hrp.CFrame + hrp.CFrame.RightVector * -1.5 + hrp.CFrame.LookVector * 2.5).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.RightVector * -1).Position
			elseif p == "RightArm" or t:find("rightarm") then
				camPos = (hrp.CFrame + hrp.CFrame.RightVector * 1.5 + hrp.CFrame.LookVector * 2.5).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.RightVector * 1).Position
			elseif p == "LeftLeg" or t:find("leftleg") or t:find("leftshoe") then
				camPos = (hrp.CFrame + hrp.CFrame.RightVector * -1.5 + hrp.CFrame.UpVector * -2 + hrp.CFrame.LookVector * 2.5).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.RightVector * -1 + hrp.CFrame.UpVector * -2).Position
			elseif p == "RightLeg" or t:find("rightleg") or t:find("rightshoe") then
				camPos = (hrp.CFrame + hrp.CFrame.RightVector * 1.5 + hrp.CFrame.UpVector * -2 + hrp.CFrame.LookVector * 2.5).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.RightVector * 1 + hrp.CFrame.UpVector * -2).Position
			elseif p == "Pants" or t:find("pants") or t:find("shorts") or t:find("dress") or t:find("skirt") then
				camPos = (hrp.CFrame + hrp.CFrame.UpVector * 0.25 + hrp.CFrame.LookVector * 3.75).Position
				lookAtPos = (hrp.CFrame + hrp.CFrame.UpVector * (-hrp.Size.Y * 0.5)).Position
			elseif t:find("animation") or t:find("emote") then
				camPos = (hrp.CFrame + hrp.CFrame.UpVector * 0.25 + hrp.CFrame.LookVector * 5).Position
				lookAtPos = hrp.Position
			else
				camPos = (hrp.CFrame + hrp.CFrame.UpVector * 5).Position
				lookAtPos = hrp.Position
			end
			return CFrame.lookAt(camPos, lookAtPos)
		end

		-- 27 Categories Exact Camera Position Hover Resolver (Fallback Orbit math):
		local function get_asset_focus_cam_params(asset)
			local rbmType = (asset.assetType and asset.assetType.name) or ""
			local name = string.lower(asset.name or "")
			local t = string.lower(rbmType)

			if t == "head" or t == "hat" or t == "hair" or t == "hairaccessory" or t == "face" or t == "faceaccessory" or name:find("hat") or name:find("hair") or name:find("cap") or name:find("beanie") or name:find("horns") or name:find("glasses") or name:find("mask") or name:find("blood") then
				return Vector3.new(0, 1.35, 0), 2.2, vo_cam_yaw
			elseif t == "neck" or t == "neckaccessory" or name:find("necklace") or name:find("choker") or name:find("scarf") or name:find("collar") then
				return Vector3.new(0, 0.95, 0), 2.3, vo_cam_yaw
			elseif t == "shoulder" or t == "shoulderaccessory" or name:find("shoulder") or name:find("epaulet") or name:find("cape") then
				return Vector3.new(0, 0.75, 0), 2.8, vo_cam_yaw
			elseif t == "shirt" or t == "shirtaccessory" or t == "3d-shirt" or t == "tshirt" or t == "t-shirt" or t == "tshirtaccessory" or t == "3d-tshirt" or t == "jacket" or t == "jacketaccessory" or t == "sweater" or t == "sweateraccessory" or t == "front" or t == "frontaccessory" or t == "torso" or name:find("hoodie") or name:find("jacket") or name:find("sweater") or name:find("shirt") or name:find("top") then
				return Vector3.new(0, 0.45, 0), 3.2, vo_cam_yaw
			elseif t == "back" or t == "backaccessory" or name:find("wings") or name:find("backpack") or name:find("sword") or name:find("tail") then
				return Vector3.new(0, 0.45, 0), 3.4, vo_cam_yaw + math.pi
			elseif t == "waist" or t == "waistaccessory" or t == "shorts" or t == "shortsaccessory" or name:find("belt") or name:find("waist") then
				return Vector3.new(0, -0.15, 0), 2.6, vo_cam_yaw
			elseif t == "pants" or t == "pantsaccessory" or t == "3d-pants" or t == "skirt" or t == "dress" or t == "dressskirt" or t == "dressskirtaccessory" or name:find("pants") or name:find("jeans") or name:find("skirt") or name:find("dress") then
				return Vector3.new(0, -0.65, 0), 3.5, vo_cam_yaw
			elseif t == "shoes" or t == "shoesaccessory" or t == "leftleg" or t == "rightleg" or name:find("shoe") or name:find("boot") or name:find("sneaker") or name:find("heels") then
				return Vector3.new(0, -1.35, 0), 2.4, vo_cam_yaw
			else
				return Vector3.new(0, 0.35, 0), 4.8, vo_cam_yaw
			end
		end

		local function populate_view_outfit_grid(rbmData)
			for _, c in ipairs(vo_asset_scroll:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end

			-- 100% Robust Asset Extraction (Extract from rbmData.assets, rbmData.avatarData.assets, or inspected_desc / character)
			local assets = {}
			if rbmData then
				if type(rbmData.assets) == "table" and #rbmData.assets > 0 then
					assets = rbmData.assets
				elseif rbmData.avatarData and type(rbmData.avatarData.assets) == "table" and #rbmData.avatarData.assets > 0 then
					assets = rbmData.avatarData.assets
				end
			end

			-- Fallback: If assets array is empty, reconstruct from inspected_desc and inspected_player
			if #assets == 0 then
				local seen = {}
				local function push_card_item(numId, defaultName, typeName, propName)
					local n = tonumber(numId)
					if n and n > 0 and not seen[n] then
						seen[n] = true
						table.insert(assets, {
							id = n,
							name = defaultName or ("Asset " .. tostring(n)),
							assetType = { name = typeName or "Accessory" },
							propName = propName or typeName or "Accessory",
						})
					end
				end

				if inspected_desc then
					pcall(function()
						for _, acc in ipairs(inspected_desc:GetAccessories(true)) do
							local rbmN = ENUM_TO_RBM_NAME[acc.AccessoryType] or "Accessory"
							push_card_item(acc.AssetId, nil, rbmN, acc.AccessoryType and acc.AccessoryType.Name)
						end
					end)
					if inspected_desc.Shirt and inspected_desc.Shirt > 0 then push_card_item(inspected_desc.Shirt, "Shirt", "Shirt", "Shirt") end
					if inspected_desc.Pants and inspected_desc.Pants > 0 then push_card_item(inspected_desc.Pants, "Pants", "Pants", "Pants") end
					if inspected_desc.GraphicTShirt and inspected_desc.GraphicTShirt > 0 then push_card_item(inspected_desc.GraphicTShirt, "T-Shirt", "TShirt", "GraphicTShirt") end
					if inspected_desc.Face and inspected_desc.Face > 0 then push_card_item(inspected_desc.Face, "Face", "Face", "Face") end
					if inspected_desc.Head and inspected_desc.Head > 0 then push_card_item(inspected_desc.Head, "Head", "Head", "Head") end
					if inspected_desc.Torso and inspected_desc.Torso > 0 then push_card_item(inspected_desc.Torso, "Torso", "Torso", "Torso") end
					if inspected_desc.RightLeg and inspected_desc.RightLeg > 0 then push_card_item(inspected_desc.RightLeg, "Right Leg", "RightLeg", "RightLeg") end
					if inspected_desc.LeftLeg and inspected_desc.LeftLeg > 0 then push_card_item(inspected_desc.LeftLeg, "Left Leg", "LeftLeg", "LeftLeg") end
					if inspected_desc.RightArm and inspected_desc.RightArm > 0 then push_card_item(inspected_desc.RightArm, "Right Arm", "RightArm", "RightArm") end
					if inspected_desc.LeftArm and inspected_desc.LeftArm > 0 then push_card_item(inspected_desc.LeftArm, "Left Arm", "LeftArm", "LeftArm") end
				end

				if inspected_player and inspected_player.Character then
					for _, item in ipairs(inspected_player.Character:GetChildren()) do
						if item:IsA("Accessory") then
							local aid = tonumber(item:GetAttribute("AssetId") or item:GetAttribute("NVL_Wardrobe_ID"))
							local handle = item:FindFirstChild("Handle")
							if not aid and handle then
								local sm = handle:FindFirstChildOfClass("SpecialMesh")
								if sm and sm.MeshId ~= "" then aid = tonumber(sm.MeshId:match("%d+"))
								elseif handle:IsA("MeshPart") and handle.MeshId ~= "" then aid = tonumber(handle.MeshId:match("%d+")) end
							end
							if aid then
								push_card_item(aid, clean_item_name(item.Name), "Accessory", "HatAccessory")
							end
						elseif item:IsA("Shirt") and item.ShirtTemplate ~= "" then
							local sid = tonumber(item.ShirtTemplate:match("%d+"))
							if sid then push_card_item(sid, "Shirt", "Shirt", "Shirt") end
						elseif item:IsA("Pants") and item.PantsTemplate ~= "" then
							local pid = tonumber(item.PantsTemplate:match("%d+"))
							if pid then push_card_item(pid, "Pants", "Pants", "Pants") end
						end
					end
				end
			end

			local totalPrice = 0
			vo_total_price_label.Text = "0"

			for i, asset in ipairs(assets) do
				local card = library:create("TextButton", {
					Parent = vo_asset_scroll,
					Name = "AssetCard_" .. tostring(asset.id),
					Text = "",
					BackgroundColor3 = Color3.fromRGB(38, 41, 50),
					BorderSizePixel = 0,
					AutoButtonColor = false,
					ZIndex = 416,
				})
				library:create("UICorner", { Parent = card, CornerRadius = UDim.new(0, 10) })
				local card_stroke = library:create("UIStroke", {
					Parent = card,
					Color = Color3.fromRGB(56, 60, 75),
					Thickness = 1,
					Transparency = 0.5,
				})

				-- Star (favorite) icon at top left
				library:create("TextLabel", {
					Parent = card,
					Size = UDim2.new(0, 18, 0, 18),
					Position = UDim2.new(0, 6, 0, 4),
					BackgroundTransparency = 1,
					Text = "☆",
					TextColor3 = Color3.fromRGB(160, 165, 180),
					Font = Enum.Font.GothamBold,
					TextSize = 13,
					ZIndex = 417,
				})

				-- Asset Thumbnail
				library:create("ImageLabel", {
					Parent = card,
					Size = UDim2.new(1, -20, 0, 85),
					Position = UDim2.new(0, 10, 0, 16),
					BackgroundTransparency = 1,
					ScaleType = Enum.ScaleType.Fit,
					Image = "rbxthumb://type=Asset&id=" .. tostring(asset.id) .. "&w=150&h=150",
					ZIndex = 417,
				})

				-- Item Name (2 lines, clean Gotham font)
				local name_label = library:create("TextLabel", {
					Parent = card,
					Size = UDim2.new(1, -12, 0, 26),
					Position = UDim2.new(0, 6, 0, 104),
					BackgroundTransparency = 1,
					Text = asset.name or ("Asset " .. tostring(asset.id)),
					TextColor3 = Color3.fromRGB(240, 245, 255),
					Font = Enum.Font.GothamMedium,
					TextSize = 10,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextTruncate = Enum.TextTruncate.AtEnd,
					ZIndex = 417,
				})

				-- Authentic Robux Icon + Price
				library:create("ImageLabel", {
					Parent = card,
					Size = UDim2.new(0, 11, 0, 11),
					Position = UDim2.new(0, 6, 1, -16),
					BackgroundTransparency = 1,
					Image = "rbxasset://textures/ui/common/robux_small.png",
					ImageColor3 = Color3.fromRGB(180, 185, 200),
					ZIndex = 418,
				})

				local price_label = library:create("TextLabel", {
					Parent = card,
					Size = UDim2.new(0.6, -14, 0, 16),
					Position = UDim2.new(0, 20, 1, -18),
					BackgroundTransparency = 1,
					Text = "...",
					TextColor3 = Color3.fromRGB(180, 185, 200),
					Font = Enum.Font.GothamBold,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = 417,
				})

				-- Fetch authentic name & price from Roblox Marketplace
				task.spawn(function()
					local p = 0
					local ok, info = pcall(function()
						return MarketplaceService:GetProductInfo(asset.id, Enum.InfoType.Asset)
					end)
					if ok and info then
						if info.Name and info.Name ~= "" then
							name_label.Text = info.Name
							asset.name = info.Name
						end
						p = info.PriceInRobux or 0
					end
					price_label.Text = tostring(p)
					totalPrice = totalPrice + p
					vo_total_price_label.Text = tostring(totalPrice)
				end)

				-- Green Checkmark badge at bottom right
				local check_badge = library:create("Frame", {
					Parent = card,
					Size = UDim2.new(0, 14, 0, 14),
					Position = UDim2.new(1, -18, 1, -18),
					BackgroundColor3 = Color3.fromRGB(40, 190, 85),
					BorderSizePixel = 0,
					ZIndex = 417,
				})
				library:create("UICorner", { Parent = check_badge, CornerRadius = UDim.new(1, 0) })
				library:create("TextLabel", {
					Parent = check_badge,
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Text = "✓",
					TextColor3 = Color3.fromRGB(255, 255, 255),
					Font = Enum.Font.GothamBold,
					TextSize = 10,
					ZIndex = 418,
				})

				-- HOVER ASSET PREVIEW: Previews on the MAIN CHARACTER (LocalPlayer) wearing the asset!
				card.MouseEnter:Connect(function()
					card_stroke.Color = Color3.fromRGB(100, 210, 255)
					card_stroke.Transparency = 0
					card.BackgroundColor3 = Color3.fromRGB(48, 52, 64)

					-- Hide target player dummy ("nhân vật gốc")
					if vo_target_model then
						vo_target_model.Parent = nil
					end

					-- Destroy any previous preview dummy
					if vo_active_preview_model then
						vo_active_preview_model:Destroy()
						vo_active_preview_model = nil
					end

					-- Clone fresh MAIN CHARACTER ("nhân vật chính") for Try-On Preview
					if vo_local_template then
						vo_active_preview_model = vo_local_template:Clone()
						vo_active_preview_model.Parent = vo_vp_world

						local rbmType = (asset.assetType and asset.assetType.name) or ""
						local t = string.lower(rbmType)
						local assetName = string.lower(asset.name or "")
						local applied = false

						-- 1. Check if asset exists on inspected target player to clone directly
						if inspected_player and inspected_player.Character then
							for _, item in ipairs(inspected_player.Character:GetChildren()) do
								if item:IsA("Accessory") then
									local aid = tonumber(item:GetAttribute("AssetId") or item:GetAttribute("NVL_Wardrobe_ID"))
									local handle = item:FindFirstChild("Handle")
									if not aid and handle then
										local sm = handle:FindFirstChildOfClass("SpecialMesh")
										if sm and sm.MeshId ~= "" then aid = tonumber(sm.MeshId:match("%d+"))
										elseif handle:IsA("MeshPart") and handle.MeshId ~= "" then aid = tonumber(handle.MeshId:match("%d+")) end
									end
									if aid == asset.id or string.lower(item.Name) == assetName then
										-- Hide conflicting hair or hat on main character clone
										if t:find("hair") then
											for _, ch in ipairs(vo_active_preview_model:GetChildren()) do
												if ch:IsA("Accessory") and (ch.Name:lower():find("hair") or (ch:FindFirstChild("Handle") and ch.Handle:FindFirstChild("HairAttachment"))) then
													ch:Destroy()
												end
											end
										elseif t:find("hat") then
											for _, ch in ipairs(vo_active_preview_model:GetChildren()) do
												if ch:IsA("Accessory") and (ch.Name:lower():find("hat") or (ch:FindFirstChild("Handle") and ch.Handle:FindFirstChild("HatAttachment"))) then
													ch:Destroy()
												end
											end
										end

										local cloned_acc = item:Clone()
										cloned_acc.Parent = vo_active_preview_model
										local cl_handle = cloned_acc:FindFirstChild("Handle")
										if cl_handle then
											cl_handle.Anchored = false
											local att = cl_handle:FindFirstChildOfClass("Attachment")
											local limb = nil
											if att then
												local limbAtt = vo_active_preview_model:FindFirstChild(att.Name, true)
												if limbAtt and limbAtt:IsA("Attachment") then limb = limbAtt.Parent end
											end
											if not limb then
												if t:find("hat") or t:find("hair") or t:find("face") or t:find("head") then
													limb = vo_active_preview_model:FindFirstChild("Head")
												else
													limb = vo_active_preview_model:FindFirstChild("UpperTorso") or vo_active_preview_model:FindFirstChild("Torso")
												end
											end
											if limb then
												local w = Instance.new("Weld")
												w.Name = "NVL_PreviewWeld"
												w.Part0 = cl_handle
												w.Part1 = limb
												w.C0 = att and att.CFrame or CFrame.identity
												local limbAtt = att and limb:FindFirstChild(att.Name)
												w.C1 = limbAtt and limbAtt.CFrame or CFrame.identity
												w.Parent = cl_handle
											end
										end
										applied = true
										break
									end
								elseif item:IsA("Shirt") and (t:find("shirt") or assetName:find("shirt")) then
									local s = vo_active_preview_model:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", vo_active_preview_model)
									s.ShirtTemplate = item.ShirtTemplate
									applied = true
								elseif item:IsA("Pants") and (t:find("pants") or assetName:find("pants")) then
									local p = vo_active_preview_model:FindFirstChildOfClass("Pants") or Instance.new("Pants", vo_active_preview_model)
									p.PantsTemplate = item.PantsTemplate
									applied = true
								end
							end
						end

						-- 2. Fallback: load asset directly via GetObjects if not present on target character
						if not applied and asset.id and asset.id > 0 then
							task.spawn(function()
								local ok, objs = pcall(game.GetObjects, game, "rbxassetid://" .. tostring(asset.id))
								if ok and objs and #objs > 0 and vo_active_preview_model and vo_active_preview_model.Parent then
									for _, obj in ipairs(objs) do
										if obj:IsA("Accessory") then
											obj.Parent = vo_active_preview_model
											local cl_handle = obj:FindFirstChild("Handle")
											if cl_handle then
												cl_handle.Anchored = false
												local att = cl_handle:FindFirstChildOfClass("Attachment")
												local limb = nil
												if att then
													local limbAtt = vo_active_preview_model:FindFirstChild(att.Name, true)
													if limbAtt and limbAtt:IsA("Attachment") then limb = limbAtt.Parent end
												end
												if not limb then
													limb = (t:find("hat") or t:find("hair") or t:find("face") or t:find("head")) and vo_active_preview_model:FindFirstChild("Head")
														or (vo_active_preview_model:FindFirstChild("UpperTorso") or vo_active_preview_model:FindFirstChild("Torso"))
												end
												if limb then
													local w = Instance.new("Weld")
													w.Name = "NVL_PreviewWeld"
													w.Part0 = cl_handle
													w.Part1 = limb
													w.C0 = att and att.CFrame or CFrame.identity
													local limbAtt = att and limb:FindFirstChild(att.Name)
													w.C1 = limbAtt and limbAtt.CFrame or CFrame.identity
													w.Parent = cl_handle
												end
											end
										elseif obj:IsA("Shirt") then
											local s = vo_active_preview_model:FindFirstChildOfClass("Shirt") or Instance.new("Shirt", vo_active_preview_model)
											s.ShirtTemplate = obj.ShirtTemplate
										elseif obj:IsA("Pants") then
											local p = vo_active_preview_model:FindFirstChildOfClass("Pants") or Instance.new("Pants", vo_active_preview_model)
											p.PantsTemplate = obj.PantsTemplate
										end
									end
								end
							end)
						end

						-- 3. Direct focus camera onto MAIN CHARACTER wearing the asset
						local camCF = get_cam_cframe_for_asset(vo_active_preview_model, asset.propName, rbmType)
						if camCF then
							vo_vp_cam.CFrame = camCF
						else
							local target_center, target_dist, target_yaw = get_asset_focus_cam_params(asset)
							update_vo_vp_cam(target_center, target_dist, target_yaw)
						end
					end
				end)

				card.MouseLeave:Connect(function()
					card_stroke.Color = Color3.fromRGB(56, 60, 75)
					card_stroke.Transparency = 0.5
					card.BackgroundColor3 = Color3.fromRGB(38, 41, 50)

					-- Destroy preview of main character
					if vo_active_preview_model then
						vo_active_preview_model:Destroy()
						vo_active_preview_model = nil
					end

					-- Restore target player dummy ("nhân vật gốc")
					if vo_target_model then
						vo_target_model.Parent = vo_vp_world
					end

					-- Reset camera to standard orbit view
					update_vo_vp_cam(vo_cam_center, vo_cam_dist, vo_cam_yaw)
				end)

				card.MouseButton1Click:Connect(function()
					if setclipboard then
						pcall(setclipboard, tostring(asset.id))
						if library and library.notification then
							library:notification({ text = "📋 Copied ID: " .. tostring(asset.id) .. " (" .. (asset.name or "") .. ")", time = 2 })
						end
					end
				end)
			end

			local rows = math.ceil(math.max(#assets, 1) / 2)
			vo_asset_scroll.CanvasSize = UDim2.new(0, 0, 0, rows * 163 + 10)
		end

		open_view_outfit_window = function(plr)
			if not plr or not plr.Character then return end

			getgenv()._nvl_inspector_open = true
			if player_menu_panel then player_menu_panel.Visible = false end

			vo_cam_yaw = 0
			vo_cam_pitch = 0
			vo_cam_dist = 5.6
			update_vo_vp_cam()

			vo_title_label.Text = string.format("@%s's Outfit", plr.Name)
			view_outfit_panel.Visible = true

			task.spawn(function()
				if not plr or not plr.Character then return end
				local desc, rbmData, inspectList, allCsv, nameToId = extract_character_outfit(plr.Character, plr)
				inspected_desc = desc
				inspected_rbm_data = rbmData
				inspected_inspect_list = inspectList
				inspected_all_ids_csv = allCsv
				last_extracted_desc = desc
				last_extracted_rbm = rbmData
				last_extracted_list = inspectList
				last_extracted_csv = allCsv
				populate_view_outfit_grid(rbmData)
				refresh_inspect_dropdown(inspectList, nameToId)
			end)

			task.spawn(function()
				cleanup_vo_models()
				for _, c in ipairs(vo_vp_world:GetChildren()) do c:Destroy() end

				-- 1. Create Target Player Model (Nhân vật gốc - target outfit)
				local char = plr.Character
				if char then
					local oldArch = char.Archivable
					char.Archivable = true
					local clone = char:Clone()
					char.Archivable = oldArch

					if clone then
						for _, item in ipairs(clone:GetDescendants()) do
							if item:IsA("LocalScript") or item:IsA("Script") or item:IsA("Sound") or item:IsA("BillboardGui") then
								item:Destroy()
							elseif item:IsA("BasePart") then
								item.Anchored = true
								item.CanCollide = false
							end
						end
						vo_target_model = clone
						vo_target_model.Parent = vo_vp_world
						local hrp = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
						if hrp then
							hrp.CFrame = CFrame.new(0, 0, 0)
						end
						update_vo_vp_cam()
					end
				end

				-- 2. Create LocalPlayer Template (Nhân vật chính - user avatar for Try-On Preview)
				local lchar = LocalPlayer.Character
				if lchar then
					local oldArch = lchar.Archivable
					lchar.Archivable = true
					local lclone = lchar:Clone()
					lchar.Archivable = oldArch

					if lclone then
						for _, item in ipairs(lclone:GetDescendants()) do
							if item:IsA("LocalScript") or item:IsA("Script") or item:IsA("Sound") or item:IsA("BillboardGui") then
								item:Destroy()
							elseif item:IsA("BasePart") then
								item.Anchored = true
								item.CanCollide = false
							end
						end
						local lhrp = lclone:FindFirstChild("HumanoidRootPart") or lclone:FindFirstChild("Torso") or lclone:FindFirstChild("UpperTorso")
						if lhrp then
							lhrp.CFrame = CFrame.new(0, 0, 0)
						end
						vo_local_template = lclone
						vo_local_template.Parent = nil
					end
				end
			end)
		end

		-- =====================================================================
		-- MAIN ENTRY POINT: When clicking on any player in the game
		-- =====================================================================
		OpenPlayerInspector = function(plr)
			if not plr or not plr.Character then return end
			inspected_player = plr
			pm_preview_yaw = 0

			getgenv()._nvl_inspector_open = true
			if view_outfit_panel then view_outfit_panel.Visible = false end

			pm_avatar_icon.Image = "rbxthumb://type=AvatarHeadShot&id=" .. tostring(plr.UserId) .. "&w=48&h=48"
			pm_username_label.Text = string.format("%s (@%s)", plr.DisplayName or plr.Name, plr.Name)
			pm_heart_count.Text = tostring(math.clamp((plr.UserId % 900) + 120, 100, 999))
			if hide_btn then hide_btn.Text = "Hide User" end

			-- Background pre-fetch outfit for Ingame Copier and View Outfit
			task.spawn(function()
				local desc, rbmData, inspectList, allCsv, nameToId = extract_character_outfit(plr.Character, plr)
				inspected_desc = desc
				inspected_rbm_data = rbmData
				inspected_inspect_list = inspectList
				inspected_all_ids_csv = allCsv
				last_extracted_desc = desc
				last_extracted_rbm = rbmData
				last_extracted_list = inspectList
				last_extracted_csv = allCsv
				refresh_inspect_dropdown(inspectList, nameToId)
			end)

			-- Clone character into Player Menu 3D Viewport
			task.spawn(function()
				for _, c in ipairs(pm_vp_world:GetChildren()) do c:Destroy() end
				local char = plr.Character
				if not char then return end

				local oldArch = char.Archivable
				char.Archivable = true
				local clone = char:Clone()
				char.Archivable = oldArch

				if clone then
					for _, item in ipairs(clone:GetDescendants()) do
						if item:IsA("LocalScript") or item:IsA("Script") or item:IsA("Sound") or item:IsA("BillboardGui") then
							item:Destroy()
						end
					end

					clone.Parent = pm_vp_world
					local hrp = clone:FindFirstChild("HumanoidRootPart") or clone:FindFirstChild("Torso") or clone:FindFirstChild("UpperTorso")
					if hrp then
						hrp.CFrame = CFrame.new(0, 0, 0)
						pm_vp_cam.CFrame = CFrame.new(Vector3.new(0, 0.4, 5.2), Vector3.new(0, 0, 0))
					end
				end
			end)

			player_menu_panel.Visible = true
		end

		IngameCopierCtx.open_inspector = OpenPlayerInspector
		IngameCopierCtx.open_view_outfit = open_view_outfit_window
		IngameCopierCtx.close_inspector = close_all_inspector_panels
		IngameCopierCtx.extract_character_outfit = extract_character_outfit

		getgenv().NVL_IngameCopierCtx = IngameCopierCtx
		getgenv().NVL_OpenInspector = OpenPlayerInspector
		getgenv().NVL_OpenViewOutfit = open_view_outfit_window
		getgenv().NVL_CloseInspector = close_all_inspector_panels
		getgenv().NVL_WearOutfitFromChar = wear_outfit_from_character
		getgenv().NVL_DoKorblox = do_korblox
		getgenv().NVL_SetCustomCharState = set_custom_character_state
		getgenv().NVL_SyncAllToggles = sync_all_toggles
		getgenv().NVL_ModelTypeDropdown = model_type_dd
		getgenv().NVL_KorbloxToggle = korblox_toggle
		getgenv().NVL_EnableAnimToggle = enable_anim_toggle
		getgenv().NVL_PresetDropdown = copier_preset_dd

		-- Click detection on other players: works reliably across ALL Places (handles sub-Models, invisible barriers, equipped tools, and never gets stuck)
		local function resolve_player_from_instance(inst)
			local cur = inst
			while cur and cur ~= workspace and cur ~= game do
				if cur:IsA("Model") then
					local p = Players:GetPlayerFromCharacter(cur)
					if p and p ~= LocalPlayer then
						return p
					end
				end
				cur = cur.Parent
			end
			return nil
		end

		local function is_point_inside_frame(frame, pt)
			if not frame or not frame.Visible then return false end
			local pPos = frame.AbsolutePosition
			local pSize = frame.AbsoluteSize
			return pt.X >= pPos.X and pt.X <= pPos.X + pSize.X and pt.Y >= pPos.Y and pt.Y <= pPos.Y + pSize.Y
		end

		UserInputService.InputBegan:Connect(function(input, gameProcessed)
			if input.UserInputType == Enum.UserInputType.MouseButton1 then
				if not ClickInspectEnabled and not flags["target_inspector_click_enabled"] then return end
				-- Clear any stale drag flags on fresh MouseButton1 press
				is_pm_dragging = false
				is_vo_dragging = false
				is_pm_vp_dragging = false
				is_vo_vp_dragging = false

				local mousePos = UserInputService:GetMouseLocation()
				local guiInset = GuiService:GetGuiInset().Y
				local screenPt = Vector2.new(mousePos.X, mousePos.Y - guiInset)

				if is_point_inside_frame(player_menu_panel, screenPt) then return end
				if is_point_inside_frame(view_outfit_panel, screenPt) then return end
				if is_point_inside_frame(LegendPopup, screenPt) then return end

				-- Ignore clicks on visible MemoryUI or interactive PlayerGui elements, but allow clicks when a Tool marks gameProcessed=true
				if gameProcessed then
					local pgui = LocalPlayer and LocalPlayer:FindFirstChildOfClass("PlayerGui")
					local blockedByGui = false
					if pgui then
						local okGui, hits = pcall(function() return pgui:GetGuiObjectsAtPosition(screenPt.X, screenPt.Y) end)
						if okGui and type(hits) == "table" then
							for _, g in ipairs(hits) do
								if g:IsA("GuiButton") or g:IsA("TextBox") or g.Active then
									blockedByGui = true
									break
								end
							end
						end
					end
					if blockedByGui or not (LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")) then
						return
					end
				end

				local hitPlr = nil
				local mouseTarget = LocalPlayer and LocalPlayer:GetMouse() and LocalPlayer:GetMouse().Target
				if mouseTarget then
					hitPlr = resolve_player_from_instance(mouseTarget)
				end

				if not hitPlr then
					local cam = workspace.CurrentCamera
					if cam then
						local unitRay = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
						local exclude = {}
						if LocalPlayer and LocalPlayer.Character then
							table.insert(exclude, LocalPlayer.Character)
						end
						local params = RaycastParams.new()
						params.FilterType = Enum.RaycastFilterType.Exclude
						for _ = 1, 6 do
							params.FilterDescendantsInstances = exclude
							local res = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, params)
							if not res or not res.Instance then break end
							local p = resolve_player_from_instance(res.Instance)
							if p then
								hitPlr = p
								break
							end
							-- Pass through invisible non-collidable barriers / hitboxes
							if res.Instance:IsA("BasePart") and (res.Instance.Transparency >= 0.95 or not res.Instance.CanCollide) then
								table.insert(exclude, res.Instance)
							else
								break
							end
						end
					end
				end

				if hitPlr then
					OpenPlayerInspector(hitPlr)
				end
			end
		end)
	end)()

	-- ====================================================================
	-- PART 4: FULL-WIDTH HORIZONTAL CUSTOM CHARACTER WINDOW
	--         (Sits directly below Self Aura Size, 100% Width, 2 Columns!)
	-- ====================================================================
	local HorizontalZone = Instance.new("Frame")
	HorizontalZone.Name = "Card_CustomCharacter_Horizontal"
	HorizontalZone.Parent = PlayersTab.Canvas
	HorizontalZone.Position = UDim2.new(0, 12, 0, 260)
	HorizontalZone.Size = UDim2.new(1, -24, 0, 0)
	HorizontalZone.AutomaticSize = Enum.AutomaticSize.Y
	HorizontalZone.BackgroundColor3 = Color3.fromRGB(11, 11, 13)
	HorizontalZone.BorderSizePixel = 0
	HorizontalZone.Visible = (PlayersTab.CurrentSubTab == "Self")
	HorizontalZone.ZIndex = 2
	Instance.new("UICorner", HorizontalZone).CornerRadius = UDim.new(0, 6)
	local hzStroke = Instance.new("UIStroke", HorizontalZone)
	hzStroke.Color = Color3.fromRGB(22, 22, 25)
	hzStroke.Thickness = 1

	-- Bottom spacer in LeftCol so TabCanvas AutomaticCanvasSize.Y always accounts for HorizontalZone height!
	local LeftColBottomSpacer = Instance.new("Frame")
	LeftColBottomSpacer.Name = "HorizontalZoneSpacer"
	LeftColBottomSpacer.Parent = PlayersTab.LeftCol
	LeftColBottomSpacer.BackgroundTransparency = 1
	LeftColBottomSpacer.Size = UDim2.new(1, 0, 0, 520)
	LeftColBottomSpacer.LayoutOrder = 999

	-- Sync exact Y-position right below Self Effects (and lock CardEmote height to match Self Effects so ZERO overlap!)
	local function SyncSelfZoneGeometry()
		local selfH = CardSelfEffects.Instance.AbsoluteSize.Y
		if selfH < 180 then selfH = 236 end
		if CardEmote and CardEmote.Instance then
			CardEmote.Instance.Size = UDim2.new(1, 0, 0, selfH)
		end
		HorizontalZone.Position = UDim2.new(0, 12, 0, 12 + selfH + 12)
		LeftColBottomSpacer.Size = UDim2.new(1, 0, 0, HorizontalZone.AbsoluteSize.Y + 24)
		LeftColBottomSpacer.Visible = HorizontalZone.Visible
	end
	NVL_Connect(CardSelfEffects.Instance:GetPropertyChangedSignal("AbsoluteSize"), SyncSelfZoneGeometry)
	NVL_Connect(HorizontalZone:GetPropertyChangedSignal("AbsoluteSize"), SyncSelfZoneGeometry)
	NVL_Connect(HorizontalZone:GetPropertyChangedSignal("Visible"), function()
		SyncSelfZoneGeometry()
		if HorizontalZone.Visible then
			local selfH = CardSelfEffects.Instance.AbsoluteSize.Y
			if selfH < 180 then selfH = 236 end
			HorizontalZone.Position = UDim2.new(0, 12, 0, 12 + selfH + 22)
			NVL_Tween(HorizontalZone, 0.22, { Position = UDim2.new(0, 12, 0, 12 + selfH + 12) })
		end
	end)
	task.defer(SyncSelfZoneGeometry)

	-- Top Header Bar of Horizontal Custom Character Window (With Palette, Note, Fav, Reusable Tick ✓ & Red X ✕)
	local HzHeader = Instance.new("Frame", HorizontalZone)
	HzHeader.Name = "Header"
	HzHeader.Size = UDim2.new(1, 0, 0, 36)
	HzHeader.BackgroundTransparency = 1
	HzHeader.ZIndex = 4

	if MemoryAssets.Icons.users and MemoryAssets.Icons.users ~= "" then
		local hIco = Instance.new("ImageLabel", HzHeader)
		hIco.Size = UDim2.new(0, 14, 0, 14)
		hIco.Position = UDim2.new(0, 12, 0.5, -7)
		hIco.BackgroundTransparency = 1
		hIco.Image = MemoryAssets.Icons.users
		hIco.ImageColor3 = Color3.fromRGB(186, 145, 252)
		hIco.ZIndex = 5
	end

	local HzTitle = Instance.new("TextLabel", HzHeader)
	HzTitle.Size = UDim2.new(1, -305, 1, 0)
	HzTitle.TextTruncate = Enum.TextTruncate.AtEnd
	HzTitle.Position = UDim2.new(0, (MemoryAssets.Icons.users and MemoryAssets.Icons.users ~= "") and 34 or 12, 0, 0)
	HzTitle.BackgroundTransparency = 1
	HzTitle.Font = Enum.Font.GothamBold
	HzTitle.Text = "Custom character  —  Full Avatar, Copier & Wardrobe"
	HzTitle.TextColor3 = Color3.fromRGB(235, 236, 242)
	HzTitle.TextSize = 12
	HzTitle.TextXAlignment = Enum.TextXAlignment.Left
	HzTitle.ZIndex = 5

	local HzDivider = Instance.new("Frame", HorizontalZone)
	HzDivider.Size = UDim2.new(1, 0, 0, 1)
	HzDivider.Position = UDim2.new(0, 0, 0, 36)
	HzDivider.BackgroundColor3 = Color3.fromRGB(17, 17, 20)
	HzDivider.BorderSizePixel = 0
	HzDivider.ZIndex = 4

	-- Note Drawer (Collapsible right below header when Note button is clicked)
	local NoteDrawer = Instance.new("Frame", HorizontalZone)
	NoteDrawer.Name = "NoteDrawer"
	NoteDrawer.Position = UDim2.new(0, 12, 0, 42)
	NoteDrawer.Size = UDim2.new(1, -24, 0, 32)
	NoteDrawer.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
	NoteDrawer.BorderSizePixel = 0
	NoteDrawer.Visible = false
	NoteDrawer.ZIndex = 5
	Instance.new("UICorner", NoteDrawer).CornerRadius = UDim.new(0, 6)
	Instance.new("UIStroke", NoteDrawer).Color = Color3.fromRGB(22, 22, 25)

	local NoteInputBox = Instance.new("TextBox", NoteDrawer)
	NoteInputBox.Size = UDim2.new(1, -110, 1, 0)
	NoteInputBox.Position = UDim2.new(0, 10, 0, 0)
	NoteInputBox.BackgroundTransparency = 1
	NoteInputBox.Font = Enum.Font.GothamMedium
	NoteInputBox.PlaceholderText = "Enter note / tag for current preset ID (e.g. Rich, Y2K, Main)..."
	NoteInputBox.PlaceholderColor3 = Color3.fromRGB(85, 90, 105)
	NoteInputBox.Text = ""
	NoteInputBox.TextColor3 = Color3.fromRGB(215, 218, 230)
	NoteInputBox.TextSize = 11
	NoteInputBox.TextXAlignment = Enum.TextXAlignment.Left
	NoteInputBox.ClearTextOnFocus = false
	NoteInputBox.ZIndex = 6

	-- 2-Column Body inside HorizontalZone
	local HzBody = Instance.new("Frame", HorizontalZone)
	HzBody.Name = "BodyColumns"
	HzBody.Position = UDim2.new(0, 0, 0, 38)
	HzBody.Size = UDim2.new(1, 0, 0, 0)
	HzBody.AutomaticSize = Enum.AutomaticSize.Y
	HzBody.BackgroundTransparency = 1
	HzBody.ZIndex = 3
	local hzBodyPad = Instance.new("UIPadding", HzBody)
	hzBodyPad.PaddingBottom = UDim.new(0, 8)

	local CenterVLine = Instance.new("Frame", HzBody)
	CenterVLine.Size = UDim2.new(0, 1, 1, -12)
	CenterVLine.Position = UDim2.new(0.5, 0, 0, 6)
	CenterVLine.BackgroundColor3 = Color3.fromRGB(17, 17, 20)
	CenterVLine.BorderSizePixel = 0
	CenterVLine.ZIndex = 4

	-- Create two genuine MemoryUI Cards and dock them seamlessly into LeftPane (50%) and RightPane (50%) of HorizontalZone!
	local CardCCLeft = PlayersTab:CreateCard({
		Title = "Custom Character",
		Side = "left",
		SubTab = "Self",
	})
	local CardCCRight = PlayersTab:CreateCard({
		Title = "Wardrobe & Accessory Adder",
		Side = "right",
		SubTab = "Self",
	})

	-- Remove both sub-cards from Tab.Cards and register HorizontalZone as the single unified SubTab="Self" card!
	for i = #PlayersTab.Cards, 1, -1 do
		local c = PlayersTab.Cards[i]
		if c == CardCCLeft or c == CardCCRight then
			table.remove(PlayersTab.Cards, i)
		end
	end

	local function StripCardChrome(cardObj, parentFrame, posUDim, sizeUDim, subHeadingText)
		local cf = cardObj.Instance
		cf.Parent = parentFrame
		cf.Position = posUDim
		cf.Size = sizeUDim
		cf.Visible = true
		cf.BackgroundTransparency = 1
		for _, ch in ipairs(cf:GetChildren()) do
			if ch:IsA("UIStroke") or ch:IsA("UICorner") or ch.Name == "Divider" then
				ch:Destroy()
			elseif ch.Name == "Header" then
				ch.Size = UDim2.new(1, 0, 0, 26)
				for _, hc in ipairs(ch:GetChildren()) do
					if hc:IsA("TextLabel") then
						hc.Position = UDim2.new(0, 12, 0, 2)
						hc.Text = subHeadingText
						hc.TextColor3 = Color3.fromRGB(186, 145, 252)
						hc.TextSize = 11
					elseif hc:IsA("ImageLabel") then
						hc.Visible = false
					end
				end
			elseif ch.Name == "Items" then
				ch.Position = UDim2.new(0, 0, 0, 26)
			end
		end
	end

	StripCardChrome(CardCCLeft, HzBody, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -2, 0, 0), "CHARACTER & MODEL ENGINE")
	StripCardChrome(CardCCRight, HzBody, UDim2.new(0.5, 2, 0, 0), UDim2.new(0.5, -2, 0, 0), "WARDROBE & ACCESSORY ADDER (547 ITEMS)")

	-- Merge searchable items into HorizontalZone's unified Card entry
	local UnifiedSearchItems = {}
	table.insert(PlayersTab.Cards, {
		Title = "Custom Character Wardrobe Avatar Korblox Copier",
		Instance = HorizontalZone,
		Items = UnifiedSearchItems,
		SubTab = "Self",
	})

	-- Helper to build horizontal multi-button rows matching MemoryUI
	local function CreateHorizontalBtnRow(parentItemsFrame, buttonsSpec)
		local row = Instance.new("Frame", parentItemsFrame)
		row.Size = UDim2.new(1, 0, 0, 34)
		row.BackgroundTransparency = 1
		row.ZIndex = 4
		local count = #buttonsSpec
		for idx, spec in ipairs(buttonsSpec) do
			local wScale = 1 / count
			local leftPad = (idx == 1) and 12 or 4
			local rightPad = (idx == count) and 12 or 4
			local btn = Instance.new("TextButton", row)
			btn.Size = UDim2.new(wScale, -(leftPad + rightPad), 0, 26)
			btn.Position = UDim2.new(wScale * (idx - 1), leftPad, 0.5, -13)
			local isDanger = spec.Danger == true
			local bg = isDanger and Color3.fromRGB(28, 14, 16) or (spec.Accent and Color3.fromRGB(32, 26, 52) or Color3.fromRGB(14, 14, 16))
			local txtCol = isDanger and Color3.fromRGB(240, 80, 80) or (spec.Accent and Color3.fromRGB(185, 165, 255) or Color3.fromRGB(190, 192, 204))
			btn.BackgroundColor3 = bg
			btn.BorderSizePixel = 0
			btn.Font = Enum.Font.GothamMedium
			btn.Text = spec.Text
			btn.TextColor3 = txtCol
			btn.TextSize = 10.5
			btn.AutoButtonColor = false
			btn.ZIndex = 5
			Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
			local st = Instance.new("UIStroke", btn)
			st.Color = isDanger and Color3.fromRGB(90, 28, 35) or (spec.Accent and Color3.fromRGB(95, 75, 175) or Color3.fromRGB(20, 20, 23))
			st.Thickness = 1
			local hoverBg = isDanger and Color3.fromRGB(45, 18, 22) or (spec.Accent and Color3.fromRGB(45, 36, 68) or Color3.fromRGB(20, 22, 27))
			local hoverSt = isDanger and Color3.fromRGB(160, 45, 55) or (spec.Accent and Color3.fromRGB(186, 145, 252) or Color3.fromRGB(45, 45, 55))
			NVL_AttachBtnAnim(btn, st, bg, hoverBg, st.Color, hoverSt, Color3.fromRGB(59, 51, 76))
			btn.MouseButton1Click:Connect(function() pcall(spec.Callback) end)
		end
		return row
	end

	-- ====================================================================
	-- LEFT PANE: CUSTOM CHARACTER CONTROLLER & ALL 7 MODEL TYPES
	-- ====================================================================
	local SAVED_IDS_FILE = BASE_DIR .. "/nvl_saved_char_ids.json"
	local DefaultBoyPresets = {
			"151597600 [kiyetso]",
			"314830316 [Flaxios]",
			"8804753087 [denofthieves10]",
			"817575794 [Z3YLV]",
			"1848492169 [Kart3r_plays]",
		}
	local DefaultGirlPresets = {
			"10442891740 [Kasumi_AFKs]",
			"4047332951 [QuarifiedAE33]",
			"10523593859 [miru552525]",
			"5584502586 [zyhzsacaas]",
			"11427346392 [Neko_Nhi247]",
			"8758488607 [btvl1233]",
			"3874600804 [Tookisaki_Kurumi2007]",
			"7705518679 [bcscuanhuan]",
			"8566974987 [lappham0]",
			"9862782458 [kkrxhkknnn]",
			"5192701081 [ziohakai]",
			"1552270686 [NyaNeedsYou]",
			"3400326891 [aurora_por1111]",
			"9047575583 [renin0050]",
			"10536288229 [Aiponn13]",
			"11711734348 [rinnghy_0]",
			"3281724087 [Esper0811]",
			"1046787815 [uninspiired]",
			"1477217827 [xIxAuroraxlx]",
			"2595137653 [sviIed]",
			"500490901 [RubySometimes]",
			"1103886788 [vWHYme]",
			"158550381 [kvllyx]",
			"4589742129 [w_hanoi]",
			"2928037181 [LunaaLunaw]",
			"8665870301 [Lenadechana] - cute",
			"4431628062 [junijo114012] - cute",
			"4478567325 [Dextra88] - cute",
			"10708887824 [mayuri67999] - cute shark",
			"7892175083 [nothingtosay3322]",
			"3174429680 [ucysjs] - angel",
			"8421388416 [taatata28] - cute y2k",
			"5672698430 [Afz_Alexsa01] - cute y2k",
			"5859976862 [Lee_99451] - cute y2k",
			"8083232680 [matcheliaa] - cute moew",
			"6007308499 [lixczyy28] - cute y2k",
			"3633336385 [nicholas_3386] - cute rikka",
			"10639617194 [chicken_comel] - girl",
			"10114750147 [shiseidangiu] - cute",
			"8805226794 [Dumybro_o123] - shark",
			"11313869523 [tnnalice] - cute rikka",
			"9816663003 [bonnie36828] - black",
			"1103193770 [TessyLunAry] - girl korblox",
			"11313869523 [tnnalice] - girl korblox",
			"5096622568 [isaacnetown] - cute",
			"10915292293 [tuithichban3667] - cute y2k",
			"8329080201 [SHY_FEAR] - cute",
			"4421297933 [zmamljen2k] - cute",
			"6204265848 [minasaking] - cuteeeeee",
			"5172594808 [Neko_Mochik] - black y2k",
			"5792973260 [jnhygssy2] - cute girl",
			"1480086043 [Luciver55] - cute girl",
			"5417684425 [Lottus26] - cute",
			"5319818758 [hatsuya_Minna] - cute",
			"8376724950 [iuiuiuiu_003] - Cute Pinky",
			"7934901555 [papan1301] - Cute pinky",
			"727286687 [maluonnn] - Cute",
			"8867544730 [dasum_400] - Cute",
			"9027827116 [SylviGigi] - Bunny",
			"1685994291 [AngeliqueDanielle] - cute girl",
			"1435705774 [dephexo57] - cute girl",
			"5192701081 [ziohakai] - shark",
		}
	local RawSavedPresets = SafeReadJSON({ SAVED_IDS_FILE, "NVL_Private/custom_char_presets.json" }, nil)
	local SavedCharLists = { boy = {}, girl = {} }
	do
		local seenB, seenG = {}, {}
		local function pushUnique(tbl, seen, list)
			if type(list) ~= "table" then return end
			for _, v in ipairs(list) do
				local s = tostring(v):gsub("[\r\n]+", ""):match("^%s*(.-)%s*$")
				if s ~= "" and not seen[s] then seen[s] = true; table.insert(tbl, s) end
			end
		end
		if RawSavedPresets then
			pushUnique(SavedCharLists.boy, seenB, RawSavedPresets.boy or RawSavedPresets.id1)
			pushUnique(SavedCharLists.girl, seenG, RawSavedPresets.girl or RawSavedPresets.id2)
		end
		pushUnique(SavedCharLists.boy, seenB, DefaultBoyPresets)
		pushUnique(SavedCharLists.girl, seenG, DefaultGirlPresets)
	end

	local IDPlusPresets = SafeReadJSON({ BASE_DIR .. "/nvl_id_plus_presets.json", "NVL_Private/neverlose_id_plus_plus.json" }, {
		["Default Korblox + Halo"] = "139607718,88910978618761",
	})

	local CustomCharState = {
		Enabled = false,
		ModelType = "None",
		SelectedBoy = SavedCharLists.boy[1],
		SelectedGirl = SavedCharLists.girl[1],
		LastActiveGender = "boy",
		CustomIdText = "",
		CustomGenderTarget = "ID 1 (Boy)",
		SelectedFile = CloudRbmFiles[1],
		SelectedFilePlus = "None",
		SelectedIdPlus = "Default Korblox + Halo",
		IdPlusNameInput = "",
		IdPlusCsvInput = "",
		CopierLivePlayer = "You",
		CopierSkinSource = "Server",
		CopierClientDesc = nil,
		CopierServerDesc = nil,
		CopierClientItems = nil,
		CopierClientMap = nil,
		CopierServerItems = nil,
		CopierServerMap = nil,
		CopierSavedPreset = "None",
		CopierPresetName = "",
		CopierLastItems = { "[Empty]" },
		CopierItemMap = {},
		CopierLastDesc = nil,
		CopierLastRbm = nil,
	}

	local CustomCharMainToggle = nil

	local function ApplyCurrentModelTarget()
		local mode = CustomCharState.ModelType
		if mode == "None" then return end

		if mode == "Available" then
			local chosen = (CustomCharState.LastActiveGender == "girl") and CustomCharState.SelectedGirl or CustomCharState.SelectedBoy
			if chosen and chosen ~= "" then
				ApplyCustomCharacter(chosen)
			end
		elseif mode == "Custom id" then
			if CustomCharState.CustomIdText ~= "" then
				ApplyCustomCharacter(CustomCharState.CustomIdText)
			else
				MemoryUI:Notify({ Title = "Custom Character", Content = "Enter a Username or User ID first!", Duration = 2.5 })
			end
		elseif mode == "File" then
			local desc = LoadRbmDataAndDesc(CustomCharState.SelectedFile)
			if desc then
				ApplyHumanoidDescriptionToLocal(desc, StripStar(CustomCharState.SelectedFile))
			else
				local fallbackId = StripStar(CustomCharState.SelectedFile):match("^(%d+)")
				if fallbackId then ApplyCustomCharacter(fallbackId) end
			end
		elseif mode == "File ++" then
			local desc = LoadRbmDataAndDesc(CustomCharState.SelectedFilePlus)
			if desc then
				ApplyHumanoidDescriptionToLocal(desc, StripStar(CustomCharState.SelectedFilePlus))
			else
				local fallbackId = StripStar(CustomCharState.SelectedFilePlus):match("^(%d+)")
				if fallbackId then ApplyCustomCharacter(fallbackId) end
			end
		elseif mode == "ID ++" then
			local entry = IDPlusPresets[StripStar(CustomCharState.SelectedIdPlus)] or CustomCharState.IdPlusCsvInput
			if type(entry) == "table" then
				local desc = Instance.new("HumanoidDescription")
				pcall(function()
					if entry.scales then
						desc.HeightScale = tonumber(entry.scales.height) or 1
						desc.WidthScale = tonumber(entry.scales.width) or 1
						desc.DepthScale = tonumber(entry.scales.depth) or 1
						desc.HeadScale = tonumber(entry.scales.head) or 1
						desc.ProportionScale = tonumber(entry.scales.proportion) or 0
						desc.BodyTypeScale = tonumber(entry.scales.bodyType) or 0
					end
					if entry.shirt and tonumber(entry.shirt) then desc.Shirt = tonumber(entry.shirt) end
					if entry.pants and tonumber(entry.pants) then desc.Pants = tonumber(entry.pants) end
					if entry.face and tonumber(entry.face) then desc.Face = tonumber(entry.face) end
					if type(entry.accessories) == "table" then
						local accTbl = {}
						for _, ac in ipairs(entry.accessories) do
							local aid = tonumber(type(ac) == "table" and ac.id or ac)
							if aid and aid > 0 then
								table.insert(accTbl, { AssetId = aid, AccessoryType = Enum.AccessoryType.Hat, Order = 0 })
							end
						end
						if #accTbl > 0 and desc.SetAccessories then desc:SetAccessories(accTbl, true) end
					end
				end)
				ApplyHumanoidDescriptionToLocal(desc, StripStar(CustomCharState.SelectedIdPlus))
			elseif entry and entry ~= "" then
				for idNum in tostring(entry):gmatch("%d+") do
					if idNum == "139607718" or idNum == "139607671" then
						SetKorbloxLeg(true)
					elseif idNum == "134082579" or idNum == "134082578" then
						SetHeadless(true)
					else
						ApplyCatalogItem(idNum)
					end
				end
			end
		elseif mode == "Ingame Copier" then
			if CustomCharState.CopierSavedPreset and CustomCharState.CopierSavedPreset ~= "None" then
				local desc = LoadRbmDataAndDesc(CustomCharState.CopierSavedPreset)
				if desc then
					ApplyHumanoidDescriptionToLocal(desc, StripStar(CustomCharState.CopierSavedPreset))
					return
				end
			end
			local targetName = CustomCharState.CopierLivePlayer
			local targetPlr = (targetName == "You") and lp or (targetName ~= "" and targetName ~= "No other players" and Players:FindFirstChild(targetName)) or nil
			if targetPlr and targetPlr.Character and getgenv()._NVL_BuildCopierOutfitBySource then
				local srcMode = CustomCharState.CopierSkinSource or "Server"
				local desc = getgenv()._NVL_BuildCopierOutfitBySource(targetPlr, srcMode)
				if desc then
					ApplyHumanoidDescriptionToLocal(desc, tostring(targetName) .. " [" .. srcMode .. "]")
					return
				end
			end
			if CustomCharState.CopierLastDesc then
				ApplyHumanoidDescriptionToLocal(CustomCharState.CopierLastDesc, "Copier Outfit")
			end
		end
	end

	-- Header inline buttons: Crisp Lucide/MemoryUI PNG Icons + Clean Pill Buttons (Zero emojis, zero tofu boxes!)
	do
		local function MakeHeaderPillBtn(labelText, iconAsset, rightOffset, widthPx, bg, fg, strokeCol, cb)
			local b = Instance.new("TextButton", HzHeader)
			b.Size = UDim2.new(0, widthPx, 0, 22)
			b.Position = UDim2.new(1, -rightOffset, 0.5, -11)
			b.BackgroundColor3 = bg
			b.BorderSizePixel = 0
			b.Text = ""
			b.AutoButtonColor = false
			b.ZIndex = 6
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
			local st = Instance.new("UIStroke", b)
			st.Color = strokeCol
			st.Thickness = 1

			local hasIcon = (iconAsset and iconAsset ~= "")
			if hasIcon then
				local ico = Instance.new("ImageLabel", b)
				ico.Size = UDim2.new(0, 12, 0, 12)
				ico.Position = (labelText ~= "") and UDim2.new(0, 6, 0.5, -6) or UDim2.new(0.5, -6, 0.5, -6)
				ico.BackgroundTransparency = 1
				ico.Image = iconAsset
				ico.ImageColor3 = fg
				ico.ScaleType = Enum.ScaleType.Fit
				ico.ZIndex = 7
			end
			if labelText ~= "" then
				local lbl = Instance.new("TextLabel", b)
				lbl.Size = UDim2.new(1, hasIcon and -20 or -8, 1, 0)
				lbl.Position = UDim2.new(0, hasIcon and 18 or 4, 0, 0)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBold
				lbl.Text = labelText
				lbl.TextColor3 = fg
				lbl.TextSize = 10
				lbl.TextXAlignment = Enum.TextXAlignment.Center
				lbl.ZIndex = 7
			end
			b.MouseButton1Click:Connect(cb)
			return b
		end

		local iconReset = MemoryAssets.Icons.reset or "rbxassetid://10734941499"
		local iconApply = MemoryAssets.Icons.right_fill or MemoryAssets.Icons.users or ""
		local iconFav = MemoryAssets.Icons.target_fill or ""
		local iconNote = MemoryAssets.Icons.pencil or MemoryAssets.Icons.sharp_edit or ""
		local iconLegend = MemoryAssets.Icons.eye or MemoryAssets.Icons.sliders or ""

		-- Reset Pill (Red)
		MakeHeaderPillBtn("Reset", iconReset, 68, 58, Color3.fromRGB(36, 16, 20), Color3.fromRGB(245, 85, 85), Color3.fromRGB(115, 36, 44), function()
			CustomCharState.Enabled = false
			if CustomCharMainToggle and CustomCharMainToggle.Set then
				CustomCharMainToggle.Set(false)
			else
				ResetOriginalSkin()
			end
		end)

		-- Apply Pill (Accent Purple/Green)
		MakeHeaderPillBtn("Apply", iconApply, 130, 58, Color3.fromRGB(22, 34, 28), Color3.fromRGB(95, 230, 150), Color3.fromRGB(45, 105, 70), function()
			CustomCharState.Enabled = true
			if CustomCharState.ModelType == "None" then
				CustomCharState.ModelType = "Available"
			end
			if CustomCharMainToggle and CustomCharMainToggle.Set then
				CustomCharMainToggle.Set(true)
			end
			ApplyCurrentModelTarget()
		end)

		-- Fav Icon Button
		local RefreshAllPresetDropdowns = nil
		MakeHeaderPillBtn("Fav", iconFav, 180, 46, Color3.fromRGB(32, 28, 18), Color3.fromRGB(250, 200, 75), Color3.fromRGB(100, 82, 32), function()
			local targetKey = nil
			if CustomCharState.ModelType == "Available" then
				targetKey = StripStar((CustomCharState.LastActiveGender == "girl") and CustomCharState.SelectedGirl or CustomCharState.SelectedBoy)
			elseif CustomCharState.ModelType == "File" then
				targetKey = StripStar(CustomCharState.SelectedFile)
			elseif CustomCharState.ModelType == "File ++" then
				targetKey = StripStar(CustomCharState.SelectedFilePlus)
			else
				targetKey = StripStar(EmoteState.Selected)
			end
			if targetKey and targetKey ~= "" and targetKey ~= "None" then
				FavSet[targetKey] = not FavSet[targetKey] or nil
				SafeWriteJSON(FAV_FILE, FavSet)
				if RefreshAllPresetDropdowns then pcall(RefreshAllPresetDropdowns) end
				EmotePresetDD.SetOptions(OrganizeFavList(EmoteNamesList))
				MemoryUI:Notify({
					Title = "Favourites",
					Content = (FavSet[targetKey] and "Pinned: " or "Unpinned: ") .. targetKey,
					Duration = 2,
				})
			end
		end)

		-- Note Icon Button
		MakeHeaderPillBtn("Note", iconNote, 232, 48, Color3.fromRGB(14, 14, 16), Color3.fromRGB(185, 190, 212), Color3.fromRGB(40, 44, 58), function()
			local opening = not NoteDrawer.Visible
			if opening then
				NoteDrawer.Visible = true
				NoteDrawer.Size = UDim2.new(1, -24, 0, 0)
				NVL_Tween(NoteDrawer, 0.22, { Size = UDim2.new(1, -24, 0, 32) })
				NVL_Tween(HzBody, 0.22, { Position = UDim2.new(0, 0, 0, 78) })
			else
				NVL_Tween(NoteDrawer, 0.18, { Size = UDim2.new(1, -24, 0, 0) })
				NVL_Tween(HzBody, 0.18, { Position = UDim2.new(0, 0, 0, 38) })
				task.delay(0.18, function()
					if HzBody.Position.Y.Offset <= 40 then NoteDrawer.Visible = false end
				end)
			end
		end)

		-- Legend Icon Button
		MakeHeaderPillBtn("Tags", iconLegend, 284, 48, Color3.fromRGB(26, 22, 38), Color3.fromRGB(186, 145, 252), Color3.fromRGB(72, 56, 125), function()
			if LegendPopup.Visible then LegendPopup.Visible = false else NVL_AnimatePopupOpen(LegendPopup, UDim2.new(0, 290, 0, 215)) end
		end)

		local saveNoteBtn = Instance.new("TextButton", NoteDrawer)
		saveNoteBtn.Size = UDim2.new(0, 88, 0, 22)
		saveNoteBtn.Position = UDim2.new(1, -94, 0.5, -11)
		saveNoteBtn.BackgroundColor3 = Color3.fromRGB(59, 51, 76)
		saveNoteBtn.Font = Enum.Font.GothamBold
		saveNoteBtn.Text = "Save Note"
		saveNoteBtn.TextColor3 = Color3.fromRGB(245, 245, 255)
		saveNoteBtn.TextSize = 10
		saveNoteBtn.ZIndex = 6
		Instance.new("UICorner", saveNoteBtn).CornerRadius = UDim.new(0, 5)
		saveNoteBtn.MouseButton1Click:Connect(function()
			local cur = StripStar((CustomCharState.LastActiveGender == "girl") and CustomCharState.SelectedGirl or CustomCharState.SelectedBoy)
			local idKey = cur:match("^(%d+)") or cur
			if idKey ~= "" then
				CharNotes[idKey] = NoteInputBox.Text
				SafeWriteJSON(NOTES_FILE, CharNotes)
				MemoryUI:Notify({ Title = "Note Saved", Content = idKey .. " -> " .. NoteInputBox.Text, Duration = 2 })
			end
		end)
	end

	local leftItemsContainer = CardCCLeft.Instance:FindFirstChild("Items")

	CustomCharMainToggle = CardCCLeft:CreateToggle({
		Name = "Custom character",
		Default = false,
		Callback = function(v)
			CustomCharState.Enabled = v
			if v then
				ApplyCurrentModelTarget()
			else
				ResetOriginalSkin()
			end
		end,
	})

	-- Helper to create sub-containers inside LeftPane that are NOT touched by FilterCardsBySubTab()
	local ModeContainers = {}
	local function CreateModeSubCard(modeName)
		local subCard = PlayersTab:CreateCard({ Title = modeName, Side = "left", SubTab = "Self" })
		for i = #PlayersTab.Cards, 1, -1 do
			if PlayersTab.Cards[i] == subCard then table.remove(PlayersTab.Cards, i); break end
		end
		local inst = subCard.Instance
		inst.Parent = leftItemsContainer
		inst.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
		inst.Visible = false
		for _, ch in ipairs(inst:GetChildren()) do
			if ch.Name == "Header" or ch.Name == "Divider" then
				ch:Destroy()
			elseif ch.Name == "Items" then
				ch.Position = UDim2.new(0, 0, 0, 0)
			end
		end
		ModeContainers[modeName] = inst
		return subCard, inst:FindFirstChild("Items")
	end

	local ModelTypeDD = CardCCLeft:CreateDropdown({
		Name = "Model type",
		Options = { "None", "Available", "Custom id", "File", "File ++", "ID ++", "Ingame Copier" },
		Default = "None",
		MaxVisible = 7,
		Callback = function(opt)
			CustomCharState.ModelType = opt
			for mName, frame in pairs(ModeContainers) do
				NVL_AnimateSubCardShow(frame, mName == opt)
			end
			if opt ~= "None" and CustomCharState.Enabled then
				ApplyCurrentModelTarget()
			end
		end,
	})

	-- [Mode 1: Available]
	local SubAvail, _ = CreateModeSubCard("Available")
	local BoyDD = SubAvail:CreateDropdown({
		Name = "ID 1 (Boy)",
		Options = OrganizeFavList(SavedCharLists.boy),
		Default = FormatWithFav(SavedCharLists.boy[1]),
		Callback = function(opt)
			CustomCharState.SelectedBoy = opt
			CustomCharState.LastActiveGender = "boy"
			local idKey = StripStar(opt):match("^(%d+)")
			if idKey and CharNotes[idKey] then NoteInputBox.Text = CharNotes[idKey] end
			if CustomCharState.Enabled and CustomCharState.ModelType == "Available" then
				ApplyCustomCharacter(opt)
			end
		end,
	})
	local GirlDD = SubAvail:CreateDropdown({
		Name = "ID 2 (Girl)",
		Options = OrganizeFavList(SavedCharLists.girl),
		Default = FormatWithFav(SavedCharLists.girl[1]),
		Callback = function(opt)
			CustomCharState.SelectedGirl = opt
			CustomCharState.LastActiveGender = "girl"
			local idKey = StripStar(opt):match("^(%d+)")
			if idKey and CharNotes[idKey] then NoteInputBox.Text = CharNotes[idKey] end
			if CustomCharState.Enabled and CustomCharState.ModelType == "Available" then
				ApplyCustomCharacter(opt)
			end
		end,
	})

	-- [Mode 2: Custom id]
	local SubCustomId, SubCustomIdItems = CreateModeSubCard("Custom id")
	SubCustomId:CreateInput({
		Placeholder = "Username or User ID (e.g. 151597600)",
		Callback = function(txt)
			CustomCharState.CustomIdText = txt
		end,
	})
	SubCustomId:CreateDropdown({
		Name = "Target List",
		Options = { "ID 1 (Boy)", "ID 2 (Girl)" },
		Default = "ID 1 (Boy)",
		Callback = function(opt)
			CustomCharState.CustomGenderTarget = opt
		end,
	})
	CreateHorizontalBtnRow(SubCustomIdItems, {
		{
			Text = "+ Add ID",
			Accent = true,
			Callback = function()
				local raw = CustomCharState.CustomIdText
				if not raw or raw == "" then return end
				local numId = tonumber(raw:match("%d+"))
				local uName = raw
				if numId then
					pcall(function() uName = Players:GetNameFromUserIdAsync(numId) end)
				else
					pcall(function() numId = Players:GetUserIdFromNameAsync(raw) end)
				end
				if not numId then
					MemoryUI:Notify({ Title = "Custom ID", Content = "Invalid User ID or Username!", Duration = 2.5 })
					return
				end
				local noteSuffix = (NoteInputBox.Text ~= "" and (" - " .. NoteInputBox.Text)) or ""
				local entry = tostring(numId) .. " [" .. tostring(uName) .. noteSuffix .. "]"
				local targetTbl = (CustomCharState.CustomGenderTarget == "ID 2 (Girl)") and SavedCharLists.girl or SavedCharLists.boy
				table.insert(targetTbl, entry)
				SafeWriteJSON(SAVED_IDS_FILE, SavedCharLists)
				BoyDD.SetOptions(OrganizeFavList(SavedCharLists.boy))
				GirlDD.SetOptions(OrganizeFavList(SavedCharLists.girl))
				MemoryUI:Notify({ Title = "Custom ID", Content = "Added: " .. entry, Duration = 2.5 })
			end,
		},
		{
			Text = "Apply Now",
			Callback = function()
				if CustomCharState.CustomIdText ~= "" then
					ApplyCustomCharacter(CustomCharState.CustomIdText)
				end
			end,
		},
		{
			Text = "Delete",
			Danger = true,
			Callback = function()
				local targetTbl = (CustomCharState.CustomGenderTarget == "ID 2 (Girl)") and SavedCharLists.girl or SavedCharLists.boy
				local chosen = StripStar((CustomCharState.CustomGenderTarget == "ID 2 (Girl)") and CustomCharState.SelectedGirl or CustomCharState.SelectedBoy)
				for i = #targetTbl, 1, -1 do
					if StripStar(targetTbl[i]) == chosen and #targetTbl > 1 then
						table.remove(targetTbl, i)
						SafeWriteJSON(SAVED_IDS_FILE, SavedCharLists)
						BoyDD.SetOptions(OrganizeFavList(SavedCharLists.boy))
						GirlDD.SetOptions(OrganizeFavList(SavedCharLists.girl))
						MemoryUI:Notify({ Title = "Custom ID", Content = "Deleted: " .. chosen, Duration = 2 })
						break
					end
				end
			end,
		},
	})

	-- [Mode 3: File (.rbm — 31 Built-in Cloud GitHub Presets + Local Character/)]
	local SubFile, SubFileItems = CreateModeSubCard("File")
	local FileRbmList = ScanRbmFolder({ BASE_DIR .. "/Character", "NVL_Private/Character", "Character" }, true)
	local FileDD = SubFile:CreateDropdown({
		Name = "File (.rbm)",
		Options = FileRbmList,
		Default = FileRbmList[1],
		Callback = function(opt)
			CustomCharState.SelectedFile = opt
			if CustomCharState.Enabled and CustomCharState.ModelType == "File" then
				ApplyCurrentModelTarget()
			end
		end,
	})
	CreateHorizontalBtnRow(SubFileItems, {
		{
			Text = "Wear .rbm",
			Accent = true,
			Callback = function()
				local d = LoadRbmDataAndDesc(CustomCharState.SelectedFile)
				if d then ApplyHumanoidDescriptionToLocal(d, StripStar(CustomCharState.SelectedFile)) end
			end,
		},
		{
			Text = "Save ID -> .rbm",
			Callback = function()
				local src = (CustomCharState.CustomIdText ~= "" and CustomCharState.CustomIdText) or CustomCharState.SelectedBoy
				local fn = SaveUserIdToRbmFolder(src, "Character", NoteInputBox.Text)
				if fn then
					local list = ScanRbmFolder({ BASE_DIR .. "/Character", "NVL_Private/Character", "Character" }, true)
					FileDD.SetOptions(list)
					FileDD.Set(fn)
				end
			end,
		},
		{
			Text = "Delete Local",
			Danger = true,
			Callback = function()
				local clean = StripStar(CustomCharState.SelectedFile)
				local p = BASE_DIR .. "/Character/" .. clean
				if isfile and delfile and isfile(p) then
					pcall(delfile, p)
					FileDD.SetOptions(ScanRbmFolder({ BASE_DIR .. "/Character", "Character" }, true))
					MemoryUI:Notify({ Title = "File", Content = "Deleted local cache: " .. clean, Duration = 2 })
				end
			end,
		},
	})

	-- [Mode 4: File ++ (.rbm)]
	local SubFilePlus, SubFilePlusItems = CreateModeSubCard("File ++")
	local FilePlusList = ScanRbmFolder({ BASE_DIR .. "/FilePlusPlus", "NVL_Private/FilePlusPlus", "FilePlusPlus" }, false)
	CustomCharState.SelectedFilePlus = FilePlusList[1]
	local FilePlusDD = SubFilePlus:CreateDropdown({
		Name = "File ++ (.rbm)",
		Options = FilePlusList,
		Default = FilePlusList[1],
		Callback = function(opt)
			CustomCharState.SelectedFilePlus = opt
			if CustomCharState.Enabled and CustomCharState.ModelType == "File ++" then
				ApplyCurrentModelTarget()
			end
		end,
	})
	CreateHorizontalBtnRow(SubFilePlusItems, {
		{
			Text = "Save ID -> File++",
			Accent = true,
			Callback = function()
				local src = (CustomCharState.CustomIdText ~= "" and CustomCharState.CustomIdText) or CustomCharState.SelectedGirl
				local fn = SaveUserIdToRbmFolder(src, "FilePlusPlus", NoteInputBox.Text)
				if fn then
					local list = ScanRbmFolder({ BASE_DIR .. "/FilePlusPlus", "FilePlusPlus" }, false)
					FilePlusDD.SetOptions(list)
					FilePlusDD.Set(fn)
				end
			end,
		},
		{
			Text = "Delete File++",
			Danger = true,
			Callback = function()
				local clean = StripStar(CustomCharState.SelectedFilePlus)
				local p = BASE_DIR .. "/FilePlusPlus/" .. clean
				if isfile and delfile and isfile(p) then
					pcall(delfile, p)
					FilePlusDD.SetOptions(ScanRbmFolder({ BASE_DIR .. "/FilePlusPlus", "FilePlusPlus" }, false))
					MemoryUI:Notify({ Title = "File ++", Content = "Deleted: " .. clean, Duration = 2 })
				end
			end,
		},
	})

	-- [Mode 5: ID ++ (Composite Multi-ID Outfit Manager)]
	local SubIdPlus, SubIdPlusItems = CreateModeSubCard("ID ++")
	local function GetIdPlusNames()
		local names = {}
		for k, _ in pairs(IDPlusPresets) do table.insert(names, k) end
		table.sort(names)
		if #names == 0 then table.insert(names, "None") end
		return names
	end
	local IdPlusDD = SubIdPlus:CreateDropdown({
		Name = "ID ++ Preset",
		Options = GetIdPlusNames(),
		Default = GetIdPlusNames()[1],
		Callback = function(opt)
			CustomCharState.SelectedIdPlus = opt
			if CustomCharState.Enabled and CustomCharState.ModelType == "ID ++" then
				ApplyCurrentModelTarget()
			end
		end,
	})
	SubIdPlus:CreateInput({
		Placeholder = "ID++ Preset Name (e.g. My Combo)",
		Callback = function(txt) CustomCharState.IdPlusNameInput = txt end,
	})
	SubIdPlus:CreateInput({
		Placeholder = "Asset IDs CSV (e.g. 139607718, 1029025, 14027730224)",
		Callback = function(txt) CustomCharState.IdPlusCsvInput = txt end,
	})
	CreateHorizontalBtnRow(SubIdPlusItems, {
		{
			Text = "Save ID++",
			Accent = true,
			Callback = function()
				local pName = (CustomCharState.IdPlusNameInput ~= "" and CustomCharState.IdPlusNameInput) or ("Combo_" .. os.time())
				if CustomCharState.IdPlusCsvInput == "" then return end
				IDPlusPresets[pName] = CustomCharState.IdPlusCsvInput
				SafeWriteJSON(BASE_DIR .. "/nvl_id_plus_presets.json", IDPlusPresets)
				IdPlusDD.SetOptions(GetIdPlusNames())
				IdPlusDD.Set(pName)
				MemoryUI:Notify({ Title = "ID ++", Content = "Saved composite preset: " .. pName, Duration = 2.5 })
			end,
		},
		{
			Text = "Wear CSV",
			Callback = function() ApplyCurrentModelTarget() end,
		},
		{
			Text = "Delete",
			Danger = true,
			Callback = function()
				local cur = CustomCharState.SelectedIdPlus
				if cur and IDPlusPresets[cur] then
					IDPlusPresets[cur] = nil
					SafeWriteJSON(BASE_DIR .. "/nvl_id_plus_presets.json", IDPlusPresets)
					IdPlusDD.SetOptions(GetIdPlusNames())
				end
			end,
		},
	})

	-- [Mode 6: Ingame Copier — Server In-Game Skin vs Client Custom Scale + Wardrobe Merged .rbm]
	local RefreshCopierPlayerData = nil
	local BuildCopierOutfitBySource = nil
	;(function()
	local WARDROBE_SLOT_TO_ACC_ENUM = {
		["Head"] = Enum.AccessoryType.Hat,
		["Face"] = Enum.AccessoryType.Face,
		["Neck"] = Enum.AccessoryType.Neck,
		["Shoulder"] = Enum.AccessoryType.Shoulder,
		["Front"] = Enum.AccessoryType.Front,
		["Back"] = Enum.AccessoryType.Back,
		["Waist"] = Enum.AccessoryType.Waist,
		["Gear"] = Enum.AccessoryType.Hat,
		["Hair"] = Enum.AccessoryType.Hair,
		["Dresses & Skirts"] = Enum.AccessoryType.DressSkirt,
		["Bottoms"] = Enum.AccessoryType.Pants,
	}

	-- Extract pure Server-worn outfit (Humanoid:GetAppliedDescription() replicated by the game server; NEVER Roblox.com web profile!)
	local function ExtractPureServerOutfit(targetPlr)
		if not targetPlr or not targetPlr.Character then
			return nil, nil, { "[Empty]" }, {}
		end
		local char = targetPlr.Character
		local hum = char:FindFirstChildOfClass("Humanoid")
		local okHd, serverHd = pcall(function() return hum and hum:GetAppliedDescription() end)
		if okHd and serverHd then
			local desc, rbmData, inspectList, nameToId = ExtractCharacterToRbm(targetPlr, serverHd, true)
			if not inspectList or #inspectList == 0 then inspectList = { "[Empty]" } end
			return desc, rbmData, inspectList, nameToId
		end
		local desc, rbmData, inspectList, nameToId = ExtractCharacterToRbm(targetPlr, nil, false)
		if not inspectList or #inspectList == 0 then inspectList = { "[Empty]" } end
		return desc, rbmData, inspectList, nameToId
	end

	-- Build complete Merged Client Outfit: Base Outfit + NVL-Win Body Scales / SkinColor / Korblox / Headless + Active Wardrobe Assets
	local function BuildMergedClientOutfit(targetPlr)
		if not targetPlr or not targetPlr.Character then
			return nil, nil, { "[Empty]" }, {}
		end
		local char = targetPlr.Character
		local baseDesc = nil

		if targetPlr == lp and (flags["custom_character"] or CustomCharState.Enabled) and active_custom_desc then
			pcall(function() baseDesc = active_custom_desc:Clone() end)
		end
		if not baseDesc then
			local hum = char:FindFirstChildOfClass("Humanoid")
			local okHd, hd = pcall(function() return hum and hum:GetAppliedDescription() end)
			if okHd and hd then
				baseDesc = hd
			end
		end
		if not baseDesc then
			baseDesc = Instance.new("HumanoidDescription")
		end

		-- Merge NVL-Win client modifications when targeting LocalPlayer ("You")
		if targetPlr == lp then
			-- 1. Body Scales (preserve base BodyTypeScale / ProportionScale, multiply custom slider scales)
			if BodySystemState.Scales then
				local sc = BodySystemState.Scales
				local hMul = tonumber(sc.Height) or 1
				local wMul = tonumber(sc.Width) or 1
				local dMul = tonumber(sc.Depth) or 1
				local hdMul = tonumber(sc.Head) or 1
				if hMul ~= 1 then baseDesc.HeightScale = math.clamp((tonumber(baseDesc.HeightScale) or 1) * hMul, 0.2, 5.0) end
				if wMul ~= 1 then baseDesc.WidthScale = math.clamp((tonumber(baseDesc.WidthScale) or 1) * wMul, 0.2, 5.0) end
				if dMul ~= 1 then baseDesc.DepthScale = math.clamp((tonumber(baseDesc.DepthScale) or 1) * dMul, 0.2, 5.0) end
				if hdMul ~= 1 then baseDesc.HeadScale = math.clamp((tonumber(baseDesc.HeadScale) or 1) * hdMul, 0.2, 5.0) end
				if sc.BodyType ~= nil then baseDesc.BodyTypeScale = math.clamp(tonumber(sc.BodyType) or 0.3, 0, 1) end
				if sc.Proportion ~= nil then baseDesc.ProportionScale = math.clamp(tonumber(sc.Proportion) or 1, 0, 1) end
			end

			-- 2. Skin Color
			if typeof(BodySystemState.SkinColor) == "Color3" then
				local c = BodySystemState.SkinColor
				baseDesc.HeadColor = c; baseDesc.TorsoColor = c
				baseDesc.LeftArmColor = c; baseDesc.RightArmColor = c
				baseDesc.LeftLegColor = c; baseDesc.RightLegColor = c
			else
				local bc = char:FindFirstChildOfClass("BodyColors")
				if bc then
					baseDesc.HeadColor = bc.HeadColor3; baseDesc.TorsoColor = bc.TorsoColor3
					baseDesc.LeftArmColor = bc.LeftArmColor3; baseDesc.RightArmColor = bc.RightArmColor3
					baseDesc.LeftLegColor = bc.LeftLegColor3; baseDesc.RightLegColor = bc.RightLegColor3
				end
			end

			-- 3. Korblox & Headless
			if BodySystemState.Korblox or flags["misc_korblox"] then
				baseDesc.RightLeg = 139607718
			end
			if BodySystemState.Headless then
				baseDesc.Head = 134082579
			end

			-- 4. Merge Active Wardrobe & Accessory Adder Items (547-item catalog + custom IDs)
			if WardrobeState and WardrobeState.Enabled then
				local accSpecs = {}
				local seenAccIds = {}
				local okExisting, existingAccs = pcall(function() return baseDesc:GetAccessories(true) end)
				if okExisting and type(existingAccs) == "table" then
					for _, a in ipairs(existingAccs) do
						local aid = tonumber(a.AssetId)
						if aid and aid > 0 and not seenAccIds[aid] then
							seenAccIds[aid] = true
							table.insert(accSpecs, {
								AssetId = aid,
								AccessoryType = a.AccessoryType,
								Order = a.Order or (#accSpecs + 1),
								Puffiness = a.Puffiness,
								IsLayered = a.IsLayered,
							})
						end
					end
				end

				local function applyLimbIdToDesc(slotName, idStr)
					local nums = {}
					for n in tostring(idStr):gmatch("%d+") do
						table.insert(nums, tonumber(n))
					end
					if #nums == 0 then return end
					if slotName == "Torso" then
						baseDesc.Torso = nums[1]
					elseif slotName == "Arms" then
						if #nums >= 2 then
							baseDesc.LeftArm = nums[1]
							baseDesc.RightArm = nums[2]
						else
							local objs = cached_get_obj(nums[1])
							local hasLeft = objs and objs[1] and objs[1]:FindFirstChild("LeftUpperArm", true) ~= nil
							local hasRight = objs and objs[1] and objs[1]:FindFirstChild("RightUpperArm", true) ~= nil
							if hasLeft and not hasRight then baseDesc.LeftArm = nums[1]
							elseif hasRight and not hasLeft then baseDesc.RightArm = nums[1]
							else baseDesc.LeftArm = nums[1]; baseDesc.RightArm = nums[1] end
						end
					elseif slotName == "Legs" then
						if tostring(idStr):find("139607718") or tostring(idStr):find("139607671") then
							baseDesc.RightLeg = 139607718
						elseif #nums >= 2 then
							baseDesc.LeftLeg = nums[1]
							baseDesc.RightLeg = nums[2]
						else
							local objs = cached_get_obj(nums[1])
							local hasLeft = objs and objs[1] and objs[1]:FindFirstChild("LeftUpperLeg", true) ~= nil
							local hasRight = objs and objs[1] and objs[1]:FindFirstChild("RightUpperLeg", true) ~= nil
							if hasLeft and not hasRight then baseDesc.LeftLeg = nums[1]
							elseif hasRight and not hasLeft then baseDesc.RightLeg = nums[1]
							else baseDesc.LeftLeg = nums[1]; baseDesc.RightLeg = nums[1] end
						end
					end
				end

				local wMode = WardrobeState.Mode
				for cat, slots in pairs(WardrobeCatalog) do
					for slot, list in pairs(slots) do
						local key = wMode .. "::" .. cat .. "::" .. slot
						local selList = WardrobeSaved.selected[key] or {}
						for _, selName in ipairs(selList) do
							for _, it in ipairs(list) do
								if it.name == selName then
									if cat == "3. Head & Body" and (slot == "Torso" or slot == "Arms" or slot == "Legs") then
										applyLimbIdToDesc(slot, it.id)
									elseif cat == "3. Head & Body" and slot == "Classic Heads" then
										local n = tonumber(tostring(it.id):match("%d+"))
										if n and n > 0 then baseDesc.Head = n end
									elseif cat == "3. Head & Body" and slot == "Classic Faces" then
										local n = tonumber(tostring(it.id):match("%d+"))
										if n and n > 0 then baseDesc.Face = n end
									elseif cat == "3. Head & Body" and slot == "Skin" and tonumber(it.id) then
										local okBc, bcCol = pcall(function() return BrickColor.new(tonumber(it.id)).Color end)
										if okBc and bcCol then
											baseDesc.HeadColor = bcCol; baseDesc.TorsoColor = bcCol
											baseDesc.LeftArmColor = bcCol; baseDesc.RightArmColor = bcCol
											baseDesc.LeftLegColor = bcCol; baseDesc.RightLegColor = bcCol
										end
									elseif cat == "2. Clothing" and slot == "Classic Shirts" then
										local n = tonumber(tostring(it.id):match("%d+"))
										if n and n > 0 then baseDesc.Shirt = n end
									elseif cat == "2. Clothing" and slot == "Classic Pants" then
										local n = tonumber(tostring(it.id):match("%d+"))
										if n and n > 0 then baseDesc.Pants = n end
									elseif cat == "2. Clothing" and slot == "Classic T-Shirts" then
										local n = tonumber(tostring(it.id):match("%d+"))
										if n and n > 0 then baseDesc.GraphicTShirt = n end
									else
										local fallbackEnum = WARDROBE_SLOT_TO_ACC_ENUM[slot] or Enum.AccessoryType.Hat
										local isSlotLayered = (slot == "Dresses & Skirts" or slot == "Bottoms")
										for oneId in tostring(it.id):gmatch("%d+") do
											local aid = tonumber(oneId)
											if aid and aid > 0 and not seenAccIds[aid] then
												seenAccIds[aid] = true
												local liveInst = WardrobeState.EquippedInstances and WardrobeState.EquippedInstances["ID_" .. oneId]
												local liveH = liveInst and liveInst:FindFirstChild("Handle")
												local liveWl = liveH and liveH:FindFirstChildOfClass("WrapLayer")
												local realEnum = (liveInst and liveInst:IsA("Accessory") and liveInst.AccessoryType ~= Enum.AccessoryType.Unknown and liveInst.AccessoryType) or fallbackEnum
												local isLay = (liveWl ~= nil) or isSlotLayered
												table.insert(accSpecs, {
													AssetId = aid,
													AccessoryType = realEnum,
													Order = (liveWl and liveWl.Order) or (#accSpecs + 1),
													Puffiness = liveWl and liveWl.Puffiness or nil,
													IsLayered = isLay,
												})
											end
										end
									end
									break
								end
							end
						end
					end
				end

				if #accSpecs > 0 and baseDesc.SetAccessories then
					pcall(function() baseDesc:SetAccessories(accSpecs, true) end)
				end
			end
		end

		local desc, rbmData, inspectList, nameToId = ExtractCharacterToRbm(targetPlr, baseDesc, true)
		if not inspectList or #inspectList == 0 then inspectList = { "[Empty]" } end
		return desc, rbmData, inspectList, nameToId
	end

	BuildCopierOutfitBySource = function(targetPlr, sourceMode)
		if sourceMode == "Server" then
			return ExtractPureServerOutfit(targetPlr)
		end
		return BuildMergedClientOutfit(targetPlr)
	end
	getgenv()._NVL_BuildCopierOutfitBySource = BuildCopierOutfitBySource
	end)()

	local SubCopier, SubCopierItems = CreateModeSubCard("Ingame Copier")
	local CopierLiveDD = SubCopier:CreateDropdown({
		Name = "Server Player",
		Options = GetServerPlayerNames(),
		Default = "You",
		Callback = function(opt)
			CustomCharState.CopierLivePlayer = opt
			if RefreshCopierPlayerData then
				RefreshCopierPlayerData(opt)
			end
		end,
	})
	NVL_Connect(Players.PlayerAdded, function() CopierLiveDD.SetOptions(GetServerPlayerNames()) end)
	NVL_Connect(Players.PlayerRemoving, function() task.defer(function() CopierLiveDD.SetOptions(GetServerPlayerNames()) end) end)

	local CopierFilesInit = ScanRbmFolder({ BASE_DIR .. "/IngameCopier", "NVL_Private/IngameCopier", "IngameCopier" }, false, true)
	local CopierPresetDD = SubCopier:CreateDropdown({
		Name = "Presets",
		Options = CopierFilesInit,
		Default = "None",
		Callback = function(opt)
			CustomCharState.CopierSavedPreset = opt
			if opt ~= "None" and CustomCharState.Enabled and CustomCharState.ModelType == "Ingame Copier" then
				local d = LoadRbmDataAndDesc(opt)
				if d then ApplyHumanoidDescriptionToLocal(d, StripStar(opt)) end
			end
		end,
	})
	-- Exclude Ingame Copier's transient Presets selector from config save/autoload so it always starts at "None"
	if MemoryUI and MemoryUI.Flags then
		MemoryUI.Flags["Presets"] = nil
	end
	SubCopier:CreateInput({
		Placeholder = "Preset Name (Auto if empty)",
		Callback = function(txt) CustomCharState.CopierPresetName = txt end,
	})
	local CopierItemsDD = SubCopier:CreateDropdown({
		Name = "Items (Copy ID)",
		Options = { "[Empty]" },
		Default = "[Empty]",
		Callback = function(opt)
			local idStr = CustomCharState.CopierItemMap[opt] or tostring(opt):match("(%d+)")
			if idStr and setclipboard then
				pcall(setclipboard, idStr)
				MemoryUI:Notify({ Title = "Ingame Copier", Content = "Copied Item ID: " .. idStr, Duration = 2 })
			end
		end,
	})

	-- Always-visible 2-mode Skin Source selector:
	--   Server = Exact outfit currently worn on the game server
	--   Client = Merged outfit + NVL-Win Body Scales + Wardrobe assets -> 1 complete .rbm
	;(function()
	local SkinSourceContainer = Instance.new("CanvasGroup")
	SkinSourceContainer.Name = "SkinSourceFadeSelector"
	SkinSourceContainer.Parent = SubCopierItems
	SkinSourceContainer.Size = UDim2.new(1, 0, 0, 34)
	SkinSourceContainer.BackgroundTransparency = 1
	SkinSourceContainer.BorderSizePixel = 0
	SkinSourceContainer.GroupTransparency = 0
	SkinSourceContainer.Visible = true
	SkinSourceContainer.ClipsDescendants = true
	SkinSourceContainer.ZIndex = 4

	local SkinSourceInner = Instance.new("Frame", SkinSourceContainer)
	SkinSourceInner.Size = UDim2.new(1, -24, 0, 30)
	SkinSourceInner.Position = UDim2.new(0, 12, 0, 2)
	SkinSourceInner.BackgroundTransparency = 1
	SkinSourceInner.ZIndex = 4

	local SkinSourceLabel = Instance.new("TextLabel", SkinSourceInner)
	SkinSourceLabel.Size = UDim2.new(0.42, 0, 1, 0)
	SkinSourceLabel.BackgroundTransparency = 1
	SkinSourceLabel.Font = Enum.Font.GothamMedium
	SkinSourceLabel.Text = "Skin Source:"
	SkinSourceLabel.TextColor3 = Color3.fromRGB(175, 178, 192)
	SkinSourceLabel.TextSize = 11
	SkinSourceLabel.TextXAlignment = Enum.TextXAlignment.Left
	SkinSourceLabel.ZIndex = 5

	local ClientSourceBtn = Instance.new("TextButton", SkinSourceInner)
	ClientSourceBtn.Size = UDim2.new(0.27, -3, 0, 24)
	ClientSourceBtn.Position = UDim2.new(0.44, 0, 0.5, -12)
	ClientSourceBtn.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	ClientSourceBtn.BorderSizePixel = 0
	ClientSourceBtn.Font = Enum.Font.GothamMedium
	ClientSourceBtn.Text = "Client"
	ClientSourceBtn.TextColor3 = Color3.fromRGB(170, 174, 188)
	ClientSourceBtn.TextSize = 10.5
	ClientSourceBtn.ZIndex = 5
	Instance.new("UICorner", ClientSourceBtn).CornerRadius = UDim.new(0, 5)
	local clientSrcStroke = Instance.new("UIStroke", ClientSourceBtn)
	clientSrcStroke.Color = Color3.fromRGB(36, 36, 42)
	clientSrcStroke.Thickness = 1

	local ServerSourceBtn = Instance.new("TextButton", SkinSourceInner)
	ServerSourceBtn.Size = UDim2.new(0.27, -3, 0, 24)
	ServerSourceBtn.Position = UDim2.new(0.73, 3, 0.5, -12)
	ServerSourceBtn.BackgroundColor3 = Color3.fromRGB(59, 51, 76)
	ServerSourceBtn.BorderSizePixel = 0
	ServerSourceBtn.Font = Enum.Font.GothamBold
	ServerSourceBtn.Text = "Server"
	ServerSourceBtn.TextColor3 = Color3.fromRGB(240, 240, 250)
	ServerSourceBtn.TextSize = 10.5
	ServerSourceBtn.ZIndex = 5
	Instance.new("UICorner", ServerSourceBtn).CornerRadius = UDim.new(0, 5)
	local serverSrcStroke = Instance.new("UIStroke", ServerSourceBtn)
	serverSrcStroke.Color = Color3.fromRGB(186, 145, 252)
	serverSrcStroke.Thickness = 1

	local function UpdateSkinSourceVisuals()
		local isClient = (CustomCharState.CopierSkinSource == "Client")
		NVL_Tween(ClientSourceBtn, 0.16, { BackgroundColor3 = isClient and Color3.fromRGB(59, 51, 76) or Color3.fromRGB(18, 18, 22) })
		NVL_Tween(clientSrcStroke, 0.16, { Color = isClient and Color3.fromRGB(186, 145, 252) or Color3.fromRGB(36, 36, 42) })
		ClientSourceBtn.TextColor3 = isClient and Color3.fromRGB(240, 240, 250) or Color3.fromRGB(170, 174, 188)
		ClientSourceBtn.Font = isClient and Enum.Font.GothamBold or Enum.Font.GothamMedium

		NVL_Tween(ServerSourceBtn, 0.16, { BackgroundColor3 = (not isClient) and Color3.fromRGB(59, 51, 76) or Color3.fromRGB(18, 18, 22) })
		NVL_Tween(serverSrcStroke, 0.16, { Color = (not isClient) and Color3.fromRGB(186, 145, 252) or Color3.fromRGB(36, 36, 42) })
		ServerSourceBtn.TextColor3 = (not isClient) and Color3.fromRGB(240, 240, 250) or Color3.fromRGB(170, 174, 188)
		ServerSourceBtn.Font = (not isClient) and Enum.Font.GothamBold or Enum.Font.GothamMedium
	end

	RefreshCopierPlayerData = function(opt)
		local targetPlr = (opt == "You") and lp or Players:FindFirstChild(opt or CustomCharState.CopierLivePlayer or "You")
		if not targetPlr or not targetPlr.Character then
			return
		end
		task.spawn(function()
			local srcMode = CustomCharState.CopierSkinSource or "Server"
			local desc, rbm, itemsList, itemMap = BuildCopierOutfitBySource(targetPlr, srcMode)
			if srcMode == "Server" then
				CustomCharState.CopierServerDesc = desc
				CustomCharState.CopierServerItems = itemsList
				CustomCharState.CopierServerMap = itemMap
			else
				CustomCharState.CopierClientDesc = desc
				CustomCharState.CopierClientItems = itemsList
				CustomCharState.CopierClientMap = itemMap
			end
			CustomCharState.CopierLastDesc = desc
			CustomCharState.CopierLastRbm = rbm
			CustomCharState.CopierLastItems = itemsList
			CustomCharState.CopierItemMap = itemMap or {}
			CopierItemsDD.SetOptions(itemsList)
		end)
	end

	local function SelectSkinSource(sourceName)
		CustomCharState.CopierSkinSource = sourceName
		UpdateSkinSourceVisuals()
		RefreshCopierPlayerData(CustomCharState.CopierLivePlayer)
	end

	ClientSourceBtn.MouseButton1Click:Connect(function() SelectSkinSource("Client") end)
	ServerSourceBtn.MouseButton1Click:Connect(function() SelectSkinSource("Server") end)
	UpdateSkinSourceVisuals()
	task.defer(function() RefreshCopierPlayerData("You") end)
	end)()

	OnCopierUpdatedCallback = function(newSavedFile, newItemsList, newMap, newDesc, newRbm)
		if newSavedFile then
			local list = ScanRbmFolder({ BASE_DIR .. "/IngameCopier", "NVL_Private/IngameCopier", "IngameCopier" }, false, true)
			CopierPresetDD.SetOptions(list)
			CopierPresetDD.Set(newSavedFile)
		end
		if newItemsList then
			CustomCharState.CopierLastItems = newItemsList
			CustomCharState.CopierItemMap = newMap or {}
			CopierItemsDD.SetOptions(newItemsList)
		end
		if newDesc then CustomCharState.CopierLastDesc = newDesc end
		if newRbm then CustomCharState.CopierLastRbm = newRbm end
	end

	CreateHorizontalBtnRow(SubCopierItems, {
		{
			Text = "Wear",
			Accent = true,
			Callback = function()
				CustomCharState.Enabled = true
				flags["custom_character"] = true
				if CustomCharMainToggle and CustomCharMainToggle.Set then
					pcall(CustomCharMainToggle.Set, true)
				end

				-- 1. If a saved .rbm preset is selected (Presets ~= "None"), wear that saved .rbm!
				local selectedPreset = StripStar(CustomCharState.CopierSavedPreset or "None")
				if selectedPreset ~= "" and selectedPreset ~= "None" then
					local d = LoadRbmDataAndDesc(selectedPreset)
					if d then
						ApplyHumanoidDescriptionToLocal(d, selectedPreset)
					else
						MemoryUI:Notify({ Title = "Copier", Content = "Failed to load preset: " .. selectedPreset, Duration = 2.5 })
					end
					return
				end

				-- 2. When Presets == "None", wear live Server or merged Client outfit from selected Server Player
				local targetName = CustomCharState.CopierLivePlayer
				local srcMode = CustomCharState.CopierSkinSource or "Server"
				local targetPlr = (targetName == "You") and lp or Players:FindFirstChild(targetName)
				if not targetPlr or not targetPlr.Character then
					MemoryUI:Notify({ Title = "Copier", Content = "Select a valid player in server!", Duration = 2.5 })
					return
				end

				local desc, rbm, itemsList, itemMap = BuildCopierOutfitBySource(targetPlr, srcMode)
				if desc then
					CustomCharState.CopierLastDesc = desc
					CustomCharState.CopierLastRbm = rbm
					CustomCharState.CopierLastItems = itemsList
					CustomCharState.CopierItemMap = itemMap or {}
					CopierItemsDD.SetOptions(itemsList)
					ApplyHumanoidDescriptionToLocal(desc, targetName .. " [" .. srcMode .. "]")
				end
			end,
		},
		{
			Text = "Inspect",
			Callback = function()
				local targetName = CustomCharState.CopierLivePlayer
				local targetPlr = (targetName == "You") and lp or Players:FindFirstChild(targetName)
				if targetPlr and OpenPlayerInspector then
					OpenPlayerInspector(targetPlr)
				else
					MemoryUI:Notify({ Title = "Ingame Copier", Content = "Select a valid player first!", Duration = 2 })
				end
			end,
		},
		{
			Text = "Save",
			Callback = function()
				local targetName = CustomCharState.CopierLivePlayer
				local p = (targetName == "You") and lp or Players:FindFirstChild(targetName)
				local srcMode = CustomCharState.CopierSkinSource or "Server"
				local savedDesc, rbmToSave, itemsList, itemMap = nil, nil, nil, nil
				if p and p.Character then
					savedDesc, rbmToSave, itemsList, itemMap = BuildCopierOutfitBySource(p, srcMode)
				else
					rbmToSave = CustomCharState.CopierLastRbm
				end
				if not rbmToSave or not writefile then
					MemoryUI:Notify({ Title = "Copier", Content = "Select a valid player in server first!", Duration = 2.5 })
					return
				end
				EnsureFolders()
				local typedName = tostring(CustomCharState.CopierPresetName or "")
				if typedName:match("^%s*$") and SubCopierItems then
					for _, d in ipairs(SubCopierItems:GetDescendants()) do
						if d:IsA("TextBox") and tostring(d.PlaceholderText):find("Preset Name", 1, true) then
							typedName = tostring(d.Text or "")
							break
						end
					end
				end
				local rawPreset = typedName:gsub("[\\/:*?\"<>|]", "_"):match("^%s*(.-)%s*$")
				local fn = (rawPreset ~= "" and rawPreset)
					or (targetName ~= "" and targetName .. "_" .. srcMode)
					or ("Copier_" .. os.time())
				if not fn:match("%.rbm$") then fn = fn .. ".rbm" end

				invalidate_rbm_cache(fn)
				pcall(writefile, BASE_DIR .. "/IngameCopier/" .. fn, HttpService:JSONEncode(rbmToSave))
				CustomCharState.CopierSavedPreset = fn
				OnCopierUpdatedCallback(fn, itemsList, itemMap, savedDesc, rbmToSave)
				MemoryUI:Notify({ Title = "Copier [" .. srcMode .. "]", Content = "Saved complete .rbm: " .. fn, Duration = 2.5 })
			end,
		},
		{
			Text = "Delete",
			Danger = true,
			Callback = function()
				local clean = StripStar(CustomCharState.CopierSavedPreset)
				if clean == "" or clean == "None" then
					MemoryUI:Notify({ Title = "Copier", Content = "Select a saved .rbm preset to delete!", Duration = 2 })
					return
				end
				local p = BASE_DIR .. "/IngameCopier/" .. clean
				if isfile and delfile and isfile(p) then
					pcall(delfile, p)
					invalidate_rbm_cache(clean)
					CustomCharState.CopierSavedPreset = "None"
					local list = ScanRbmFolder({ BASE_DIR .. "/IngameCopier", "NVL_Private/IngameCopier", "IngameCopier" }, false, true)
					CopierPresetDD.SetOptions(list)
					CopierPresetDD.Set("None")
					MemoryUI:Notify({ Title = "Copier", Content = "Deleted: " .. clean, Duration = 2 })
				end
			end,
		},
	})

	-- Core Character Toggles (Exact match with Image 1 + NVL-Win enhancements)
	CardCCLeft:CreateToggle({
		Name = "Korblox",
		Default = false,
		Callback = function(v)
			SetKorbloxLeg(v)
		end,
	})

	CardCCLeft:CreateToggle({
		Name = "Headless Mode",
		Default = false,
		Callback = function(v)
			SetHeadless(v)
		end,
	})

	CardCCLeft:CreateToggle({
		Name = "Enable Animation",
		Default = true,
		Callback = function(v)
			local is_enabled = (v == true)
			BodySystemState.EnableAnimation = is_enabled
			flags["enable_animation"] = is_enabled
			flags["custom_char_enable_animation"] = is_enabled
			local char = lp and lp.Character
			if not char then return end
			if is_enabled then
				if flags["custom_character"] or CustomCharState.Enabled then
					if active_custom_desc and apply_custom_character then
						apply_custom_character(active_custom_desc)
					else
						ApplyCurrentModelTarget()
					end
				end
			else
				if stop_action_locomotion then
					stop_action_locomotion(char)
				end
				local anim = char:FindFirstChild("Animate")
				if anim then anim.Disabled = false end
			end
		end,
	})

	CardCCLeft:CreateToggle({
		Name = "Click player to inspect outfit",
		Default = false,
		Callback = function(v)
			ClickInspectEnabled = v
			flags["target_inspector_click_enabled"] = (v == true)
			MemoryUI:Notify({
				Title = "Outfit Inspector",
				Content = v and "Click any player in-game to open 3D Outfit Inspector!" or "Click-to-Inspect disabled.",
				Duration = 2.5,
			})
		end,
	})

	-- Collapsible Body Scales, Material & Skin Tone Drawer inside LeftPane (keeps all NVL-Win avatar sliders clean & tidy!)
	;(function()
	local SubBodyExtra, _ = CreateModeSubCard("__BodyExtraDrawer")
	CardCCLeft:CreateToggle({
		Name = "Body Scales & Material Options",
		Default = false,
		Callback = function(v)
			NVL_AnimateSubCardShow(ModeContainers["__BodyExtraDrawer"], v)
		end,
	})
	ModeContainers["__BodyExtraDrawer"].Parent = leftItemsContainer

		local function CatalogDepthForWidth(w)
			local v = (1 - (1 - (tonumber(w) or 1)) * 0.5) / 0.01
			local fl = math.floor(v)
			local frac = v - fl
			if frac > 0.5 or (frac == 0.5 and fl % 2 ~= 0) then
				fl = math.ceil(v)
			end
			return fl * 0.01
		end
		local function SetBodyScaleVal(scaleName, val)
			BodySystemState.Scales = BodySystemState.Scales or { Height = 1, Width = 1, Depth = 1, Head = 1, BodyType = nil, Proportion = nil }
			if scaleName == "BodyHeightScale" then BodySystemState.Scales.Height = val
			elseif scaleName == "BodyWidthScale" then
				BodySystemState.Scales.Width = val
				if BodySystemState.CatalogAutoDepth then
					BodySystemState.Scales.Depth = CatalogDepthForWidth(val)
				end
			elseif scaleName == "BodyDepthScale" then BodySystemState.Scales.Depth = val
			elseif scaleName == "HeadScale" then BodySystemState.Scales.Head = val
			elseif scaleName == "BodyTypeScale" then BodySystemState.Scales.BodyType = val
			elseif scaleName == "ProportionScale" then BodySystemState.Scales.Proportion = val
			end
			ApplyClientBodyScales()
		end
		SubBodyExtra:CreateSlider({ Name = "Body Height", Min = 0.5, Max = 2.0, Default = 1.0, Step = 0.05, ResetValue = 1.0, Callback = function(v) SetBodyScaleVal("BodyHeightScale", v) end })
		SubBodyExtra:CreateSlider({ Name = "Body Width", Min = 0.5, Max = 2.0, Default = 1.0, Step = 0.05, ResetValue = 1.0, Callback = function(v) SetBodyScaleVal("BodyWidthScale", v) end })
		SubBodyExtra:CreateSlider({ Name = "Body Depth", Min = 0.5, Max = 2.0, Default = 1.0, Step = 0.05, ResetValue = 1.0, Callback = function(v) SetBodyScaleVal("BodyDepthScale", v) end })
		SubBodyExtra:CreateSlider({ Name = "Head Scale", Min = 0.5, Max = 2.0, Default = 1.0, Step = 0.05, ResetValue = 1.0, Callback = function(v) SetBodyScaleVal("HeadScale", v) end })
		SubBodyExtra:CreateSlider({ Name = "Body Type (Rthro)", Min = 0.0, Max = 1.0, Default = 0.3, Step = 0.05, ResetValue = 0.3, Callback = function(v) SetBodyScaleVal("BodyTypeScale", v) end })
		SubBodyExtra:CreateSlider({ Name = "Proportions", Min = 0.0, Max = 1.0, Default = 1.0, Step = 0.05, ResetValue = 1.0, Callback = function(v) SetBodyScaleVal("ProportionScale", v) end })
		SubBodyExtra:CreateToggle({
			Name = "Catalog Auto Depth (Width)",
			Default = false,
			Callback = function(v)
				BodySystemState.CatalogAutoDepth = (v == true)
				if v and BodySystemState.Scales then
					BodySystemState.Scales.Depth = CatalogDepthForWidth(BodySystemState.Scales.Width)
					ApplyClientBodyScales()
				end
			end,
		})
		SubBodyExtra:CreateDropdown({
			Name = "Body Preset",
			Options = { "Default", "Slim / Athletic", "Chibi / Mini", "Tall / Giant", "Buff / Heavy", "Blocky R6-Style", "Tall Rthro (Catalog)", "Rthro Slender" },
			Default = "Default",
			Callback = function(opt) ApplyBodyPreset(opt) end,
		})
		SubBodyExtra:CreateDropdown({
			Name = "Body Material",
			Options = { "SmoothPlastic", "Neon", "ForceField", "Glass", "Metal", "Ice", "Granite", "Foil" },
			Default = "SmoothPlastic",
			Callback = function(opt) SetBodyMaterial(opt) end,
		})
		SubBodyExtra:CreateColorPicker({
			Name = "Skin Tone Color",
			Default = Color3.fromRGB(255, 224, 189),
			Callback = function(c) SetSkinColor(c) end,
		})
		SubBodyExtra:CreateToggle({
			Name = "Auto-Reapply on Respawn",
			Default = false,
			Callback = function(v) BodySystemState.AutoReapply = v end,
		})
	end)()

	-- ====================================================================
	-- RIGHT PANE: WARDROBE & ACCESSORY ADDER (IMAGE 1 — 100% COMPLETE!)
	-- ====================================================================
	;(function()
	local CategorySlots = {
		["1. Accessories"] = { "Head", "Face", "Neck", "Shoulder", "Front", "Back", "Waist", "Gear" },
		["2. Clothing"] = { "Classic Shirts", "Classic Pants", "Classic T-Shirts", "Dresses & Skirts", "Bottoms" },
		["3. Head & Body"] = { "Hair", "Skin", "Classic Heads", "Classic Faces", "Torso", "Arms", "Legs" },
	}
	local rightItemsContainer = CardCCRight.Instance:FindFirstChild("Items")

	CardCCRight:CreateToggle({
		Name = "Wardrobe & Accessory adder",
		Default = false,
		Callback = function(v)
			WardrobeState.Enabled = v
			if v then
				SyncWardrobeItems()
			else
				ClearWardrobeEquipped()
			end
		end,
	})

	local RefreshMultiSelectUI = nil
	local SlotDD = nil

	CardCCRight:CreateDropdown({
		Name = "Mode",
		Options = { "Freedom", "By id" },
		Default = "Freedom",
		Callback = function(opt)
			WardrobeState.Mode = opt
			if RefreshMultiSelectUI then RefreshMultiSelectUI() end
			SyncWardrobeItems()
		end,
	})

	local CategoryDD = CardCCRight:CreateDropdown({
		Name = "Category (1, 2, 3.)",
		Options = { "1. Accessories", "2. Clothing", "3. Head & Body" },
		Default = "1. Accessories",
		Callback = function(cat)
			WardrobeState.Category = cat
			local slots = CategorySlots[cat] or { "Head" }
			WardrobeState.Slot = slots[1]
			if SlotDD then
				SlotDD.SetOptions(slots)
				SlotDD.Set(slots[1])
			end
			if RefreshMultiSelectUI then RefreshMultiSelectUI() end
		end,
	})

	SlotDD = CardCCRight:CreateDropdown({
		Name = "Slot",
		Options = CategorySlots["1. Accessories"],
		Default = "Head",
		Callback = function(slot)
			WardrobeState.Slot = slot
			if RefreshMultiSelectUI then RefreshMultiSelectUI() end
		end,
	})

	-- Custom Native-Styled Multi-Select Dropdown for "Items (Multi-Select)" (Scrollable + Searchable on OverlayGui!)
	do
		local msRow = Instance.new("Frame", rightItemsContainer)
		msRow.Name = "MultiSelect_Items"
		msRow.Size = UDim2.new(1, 0, 0, 42)
		msRow.BackgroundTransparency = 1
		msRow.ZIndex = 10

		local msLabel = Instance.new("TextLabel", msRow)
		msLabel.Size = UDim2.new(0, 96, 0, 32)
		msLabel.Position = UDim2.new(0, 12, 0.5, -16)
		msLabel.BackgroundTransparency = 1
		msLabel.Font = Enum.Font.GothamMedium
		msLabel.Text = "Items (Multi)"
		msLabel.TextColor3 = Color3.fromRGB(235, 236, 242)
		msLabel.TextSize = 11.5
		msLabel.TextXAlignment = Enum.TextXAlignment.Left
		msLabel.ZIndex = 11

		local msBtn = Instance.new("TextButton", msRow)
		msBtn.Size = UDim2.new(1, -120, 0, 28)
		msBtn.Position = UDim2.new(0, 108, 0.5, -14)
		msBtn.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
		msBtn.BorderSizePixel = 0
		msBtn.Text = ""
		msBtn.AutoButtonColor = false
		msBtn.ZIndex = 11
		Instance.new("UICorner", msBtn).CornerRadius = UDim.new(0, 6)
		local msStroke = Instance.new("UIStroke", msBtn)
		msStroke.Color = Color3.fromRGB(20, 20, 23)
		msStroke.Thickness = 1

		local msBtnText = Instance.new("TextLabel", msBtn)
		msBtnText.Size = UDim2.new(1, -28, 1, 0)
		msBtnText.Position = UDim2.new(0, 10, 0, 0)
		msBtnText.BackgroundTransparency = 1
		msBtnText.Font = Enum.Font.GothamMedium
		msBtnText.Text = "none"
		msBtnText.TextColor3 = Color3.fromRGB(189, 189, 192)
		msBtnText.TextSize = 11
		msBtnText.TextTruncate = Enum.TextTruncate.AtEnd
		msBtnText.TextXAlignment = Enum.TextXAlignment.Left
		msBtnText.ZIndex = 12

		local msPlus = Instance.new("TextLabel", msBtn)
		msPlus.Size = UDim2.new(0, 16, 1, 0)
		msPlus.Position = UDim2.new(1, -20, 0, 0)
		msPlus.BackgroundTransparency = 1
		msPlus.Font = Enum.Font.GothamBold
		msPlus.Text = "+"
		msPlus.TextColor3 = Color3.fromRGB(186, 145, 252)
		msPlus.TextSize = 13
		msPlus.ZIndex = 12

		local msPopup = Instance.new("Frame", OverlayGui)
		msPopup.Name = "WardrobeMultiPopup"
		msPopup.Size = UDim2.new(0, 240, 0, 250)
		msPopup.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
		msPopup.BorderSizePixel = 0
		msPopup.Visible = false
		msPopup.Active = true
		msPopup.ZIndex = 260
		Instance.new("UICorner", msPopup).CornerRadius = UDim.new(0, 6)
		local pStroke = Instance.new("UIStroke", msPopup)
		pStroke.Color = Color3.fromRGB(186, 145, 252)
		pStroke.Thickness = 1

		local msSearch = Instance.new("TextBox", msPopup)
		msSearch.Size = UDim2.new(1, -12, 0, 24)
		msSearch.Position = UDim2.new(0, 6, 0, 6)
		msSearch.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
		msSearch.BorderSizePixel = 0
		msSearch.Font = Enum.Font.GothamMedium
		msSearch.PlaceholderText = "Search items in slot..."
		msSearch.PlaceholderColor3 = Color3.fromRGB(95, 100, 115)
		msSearch.Text = ""
		msSearch.TextColor3 = Color3.fromRGB(220, 222, 232)
		msSearch.TextSize = 10.5
		msSearch.ClearTextOnFocus = false
		msSearch.ZIndex = 261
		Instance.new("UICorner", msSearch).CornerRadius = UDim.new(0, 4)

		local msScroll = Instance.new("ScrollingFrame", msPopup)
		msScroll.Size = UDim2.new(1, -8, 1, -38)
		msScroll.Position = UDim2.new(0, 4, 0, 34)
		msScroll.BackgroundTransparency = 1
		msScroll.BorderSizePixel = 0
		msScroll.ScrollBarThickness = 2
		msScroll.ScrollBarImageColor3 = Color3.fromRGB(186, 145, 252)
		msScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
		msScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
		msScroll.ZIndex = 261
		local msLayout = Instance.new("UIListLayout", msScroll)
		msLayout.Padding = UDim.new(0, 2)
		msLayout.SortOrder = Enum.SortOrder.LayoutOrder

		local function GetCurrentWardrobeKey()
			return WardrobeState.Mode .. "::" .. WardrobeState.Category .. "::" .. WardrobeState.Slot
		end

		local function RenderMultiSelectOptions()
			for _, ch in ipairs(msScroll:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			local key = GetCurrentWardrobeKey()
			local selectedList = WardrobeSaved.selected[key] or {}
			if #selectedList == 0 then
				msBtnText.Text = "none"
			elseif #selectedList == 1 then
				msBtnText.Text = selectedList[1]
			else
				msBtnText.Text = tostring(#selectedList) .. " selected: " .. table.concat(selectedList, ", ")
			end

			local slotItems = (WardrobeCatalog[WardrobeState.Category] and WardrobeCatalog[WardrobeState.Category][WardrobeState.Slot]) or {}
			local q = msSearch.Text:lower()
			for _, it in ipairs(slotItems) do
				if q == "" or it.name:lower():find(q, 1, true) or tostring(it.id):find(q, 1, true) then
					local isSel = table.find(selectedList, it.name) ~= nil
					local optB = Instance.new("TextButton", msScroll)
					optB.Size = UDim2.new(1, -4, 0, 24)
					optB.BackgroundColor3 = isSel and Color3.fromRGB(28, 25, 42) or Color3.fromRGB(17, 18, 22)
					optB.BorderSizePixel = 0
					optB.Font = Enum.Font.GothamMedium
					optB.Text = (isSel and "  ✓ " or "    ") .. it.name
					optB.TextColor3 = isSel and Color3.fromRGB(186, 145, 252) or Color3.fromRGB(190, 192, 202)
					optB.TextSize = 10.5
					optB.TextTruncate = Enum.TextTruncate.AtEnd
					optB.TextXAlignment = Enum.TextXAlignment.Left
					optB.AutoButtonColor = false
					optB.ZIndex = 262
					Instance.new("UICorner", optB).CornerRadius = UDim.new(0, 4)

					optB.MouseButton1Click:Connect(function()
						local curKey = GetCurrentWardrobeKey()
						WardrobeSaved.selected[curKey] = WardrobeSaved.selected[curKey] or {}
						local idx = table.find(WardrobeSaved.selected[curKey], it.name)
						if idx then
							table.remove(WardrobeSaved.selected[curKey], idx)
						else
							table.insert(WardrobeSaved.selected[curKey], it.name)
						end
						SaveWardrobeState()
						RenderMultiSelectOptions()
						SyncWardrobeItems()
					end)
				end
			end
		end

		RefreshMultiSelectUI = RenderMultiSelectOptions
		msSearch:GetPropertyChangedSignal("Text"):Connect(RenderMultiSelectOptions)
		RenderMultiSelectOptions()

		msBtn.MouseButton1Click:Connect(function()
			msPopup.Visible = not msPopup.Visible
			if msPopup.Visible then
				NVL_AnimatePopupOpen(msPopup, UDim2.new(0, math.max(220, msBtn.AbsoluteSize.X), 0, 250))
				msPopup.Position = UDim2.new(0, msBtn.AbsolutePosition.X, 0, msBtn.AbsolutePosition.Y + msBtn.AbsoluteSize.Y + 4)
				RenderMultiSelectOptions()
			end
		end)

		NVL_Connect(UserInputService.InputBegan, function(inp)
			if msPopup.Visible and inp.UserInputType == Enum.UserInputType.MouseButton1 then
				local m = UserInputService:GetMouseLocation()
				local pPos, pSize = msPopup.AbsolutePosition, msPopup.AbsoluteSize
				local bPos, bSize = msBtn.AbsolutePosition, msBtn.AbsoluteSize
				local inPopup = (m.X >= pPos.X and m.X <= pPos.X + pSize.X and m.Y >= pPos.Y and m.Y <= pPos.Y + pSize.Y)
				local inBtn = (m.X >= bPos.X and m.X <= bPos.X + bSize.X and m.Y >= bPos.Y and m.Y <= bPos.Y + bSize.Y)
				if not inPopup and not inBtn then
					msPopup.Visible = false
				end
			end
		end)
	end

	-- Quick View 1. 2. 3. Sub-Container
	local SubQuickView = PlayersTab:CreateCard({ Title = "QuickView", Side = "right", SubTab = "Self" })
	for i = #PlayersTab.Cards, 1, -1 do
		if PlayersTab.Cards[i] == SubQuickView then table.remove(PlayersTab.Cards, i); break end
	end
	SubQuickView.Instance.BackgroundColor3 = Color3.fromRGB(12, 12, 13)
	SubQuickView.Instance.Visible = false
	for _, ch in ipairs(SubQuickView.Instance:GetChildren()) do
		if ch.Name == "Header" or ch.Name == "Divider" then ch:Destroy()
		elseif ch.Name == "Items" then ch.Position = UDim2.new(0, 0, 0, 0) end
	end

	CardCCRight:CreateToggle({
		Name = "Add Dropdown 1. 2. 3. (Quick View)",
		Default = false,
		Callback = function(v)
			NVL_AnimateSubCardShow(SubQuickView.Instance, v)
		end,
	})
	SubQuickView.Instance.Parent = rightItemsContainer

	SubQuickView:CreateDropdown({
		Name = "1. Accessories",
		Options = CategorySlots["1. Accessories"],
		Default = "Head",
		Callback = function(slot)
			WardrobeState.Category = "1. Accessories"
			WardrobeState.Slot = slot
			CategoryDD.Set("1. Accessories")
			SlotDD.SetOptions(CategorySlots["1. Accessories"])
			SlotDD.Set(slot)
			RefreshMultiSelectUI()
		end,
	})
	SubQuickView:CreateDropdown({
		Name = "2. Clothing",
		Options = CategorySlots["2. Clothing"],
		Default = "Classic Shirts",
		Callback = function(slot)
			WardrobeState.Category = "2. Clothing"
			WardrobeState.Slot = slot
			CategoryDD.Set("2. Clothing")
			SlotDD.SetOptions(CategorySlots["2. Clothing"])
			SlotDD.Set(slot)
			RefreshMultiSelectUI()
		end,
	})
	SubQuickView:CreateDropdown({
		Name = "3. Head & Body",
		Options = CategorySlots["3. Head & Body"],
		Default = "Hair",
		Callback = function(slot)
			WardrobeState.Category = "3. Head & Body"
			WardrobeState.Slot = slot
			CategoryDD.Set("3. Head & Body")
			SlotDD.SetOptions(CategorySlots["3. Head & Body"])
			SlotDD.Set(slot)
			RefreshMultiSelectUI()
		end,
	})

	CardCCRight:CreateInput({
		Placeholder = "Asset ID / Template ID (CSV supported)",
		Callback = function(txt) WardrobeState.CustomIdInput = txt end,
	})

	CardCCRight:CreateInput({
		Placeholder = "Custom Item Name (Auto-fetches if empty)",
		Callback = function(txt) WardrobeState.CustomNameInput = txt end,
	})

	CardCCRight:CreateButton({
		Name = "Add ID to Current Slot",
		Callback = function()
			local raw = tostring(WardrobeState.CustomIdInput or "")
			local ids = {}
			for n in raw:gmatch("%d+") do table.insert(ids, n) end
			if #ids == 0 then
				MemoryUI:Notify({ Title = "Wardrobe", Content = "Please enter an Asset ID first!", Duration = 2.5 })
				return
			end
			local combinedId = table.concat(ids, ",")
			local itemName = tostring(WardrobeState.CustomNameInput or ""):match("^%s*(.-)%s*$")
			if not itemName or itemName == "" then
				local okI, info = pcall(function() return MarketplaceService:GetProductInfo(tonumber(ids[1])) end)
				itemName = (okI and info and info.Name and info.Name ~= "" and info.Name) or ("Custom " .. ids[1])
			end
			local slotList = WardrobeCatalog[WardrobeState.Category] and WardrobeCatalog[WardrobeState.Category][WardrobeState.Slot]
			if not slotList then return end
			table.insert(slotList, { name = itemName, id = combinedId })
			WardrobeSaved.custom[WardrobeState.Category .. "::" .. WardrobeState.Slot .. "::" .. itemName] = combinedId

			local curKey = WardrobeState.Mode .. "::" .. WardrobeState.Category .. "::" .. WardrobeState.Slot
			WardrobeSaved.selected[curKey] = WardrobeSaved.selected[curKey] or {}
			if not table.find(WardrobeSaved.selected[curKey], itemName) then
				table.insert(WardrobeSaved.selected[curKey], itemName)
			end
			SaveWardrobeState()
			RefreshMultiSelectUI()
			if WardrobeState.Enabled then SyncWardrobeItems() end
			MemoryUI:Notify({ Title = "Wardrobe", Content = "Added to " .. WardrobeState.Slot .. ": " .. itemName, Duration = 2.5 })
		end,
	})

	CardCCRight:CreateButton({
		Name = "Delete Selected ID",
		Callback = function()
			local curKey = WardrobeState.Mode .. "::" .. WardrobeState.Category .. "::" .. WardrobeState.Slot
			local sel = WardrobeSaved.selected[curKey] or {}
			if #sel == 0 then
				MemoryUI:Notify({ Title = "Wardrobe", Content = "No selected items in " .. WardrobeState.Slot, Duration = 2 })
				return
			end
			local slotList = WardrobeCatalog[WardrobeState.Category][WardrobeState.Slot]
			local removed = 0
			for _, sName in ipairs(sel) do
				local cKey = WardrobeState.Category .. "::" .. WardrobeState.Slot .. "::" .. sName
				if WardrobeSaved.custom[cKey] then
					WardrobeSaved.custom[cKey] = nil
					removed = removed + 1
					for idx = #slotList, 1, -1 do
						if slotList[idx].name == sName then table.remove(slotList, idx); break end
					end
				end
			end
			WardrobeSaved.selected[curKey] = {}
			SaveWardrobeState()
			RefreshMultiSelectUI()
			SyncWardrobeItems()
			MemoryUI:Notify({
				Title = "Wardrobe",
				Content = removed > 0 and ("Deleted " .. removed .. " custom item(s)") or "Deselected built-in item(s)",
				Duration = 2,
			})
		end,
	})

	CardCCRight:CreateButton({
		Name = "Equip / Synchronize All",
		Callback = function()
			WardrobeState.Enabled = true
			SyncWardrobeItems()
			MemoryUI:Notify({ Title = "Wardrobe", Content = "Synchronized all active wardrobe slots!", Duration = 2 })
		end,
	})

	CreateHorizontalBtnRow(rightItemsContainer, {
		{
			Text = "Clear Current Slot",
			Callback = function()
				local curKey = WardrobeState.Mode .. "::" .. WardrobeState.Category .. "::" .. WardrobeState.Slot
				WardrobeSaved.selected[curKey] = {}
				SaveWardrobeState()
				RefreshMultiSelectUI()
				SyncWardrobeItems()
				MemoryUI:Notify({ Title = "Wardrobe", Content = "Cleared " .. WardrobeState.Slot, Duration = 2 })
			end,
		},
		{
			Text = "Clear All Categories",
			Danger = true,
			Callback = function()
				local prefix = WardrobeState.Mode .. "::"
				for k, _ in pairs(WardrobeSaved.selected) do
					if k:sub(1, #prefix) == prefix then
						WardrobeSaved.selected[k] = {}
					end
				end
				SaveWardrobeState()
				RefreshMultiSelectUI()
				ClearWardrobeEquipped()
				MemoryUI:Notify({ Title = "Wardrobe", Content = "Cleared all wardrobe items!", Duration = 2 })
			end,
		},
	})
	end)()
end)()

-- ========================================================================
-- Movement Engine (New Method - CFrame / Velocity Speed & Fly, Bhop, Noclip)
-- ========================================================================
local MovementState = {
	SpeedEnabled = false,
	SpeedMode = "CFrame",
	SpeedValue = 32,
	BhopEnabled = false,
	FlyEnabled = false,
	FlyMode = "CFrame",
	FlySpeed = 60,
	NoclipEnabled = false,
	InfiniteJumpEnabled = false,
	SpinbotEnabled = false,
	SpinSpeed = 15,
}

-- Infinite Jump Listener (Event-driven, 0 FPS impact)
NVL_Connect(UserInputService.JumpRequest, function()
	if MovementState.InfiniteJumpEnabled then
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- Spinbot Anti-Aim Controller
local spinAngle = 0
NVL_Connect(RunService.RenderStepped, function(dt)
	if MovementState.SpinbotEnabled then
		local char = lp.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hrp and hum and hum.Health > 0 then
			hum.AutoRotate = false
			spinAngle = (spinAngle + (MovementState.SpinSpeed * dt * 60)) % 360
			hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(0, math.rad(spinAngle), 0)
		end
	else
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and not hum.AutoRotate then
			hum.AutoRotate = true
		end
	end
end)

NVL_Connect(RunService.Heartbeat, function(dt)
	local char = lp.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum then return end

	-- Speed Assist (7 rich movement modes, 0 impact)
	if MovementState.SpeedEnabled and hum.MoveDirection.Magnitude > 0 and hum.Health > 0 then
		local mode = MovementState.SpeedMode or "CFrame"
		if mode == "Velocity" then
			local vel = hum.MoveDirection * MovementState.SpeedValue
			hrp.AssemblyLinearVelocity = Vector3.new(vel.X, hrp.AssemblyLinearVelocity.Y, vel.Z)
		elseif mode == "Impulse Step" then
			local impulse = hum.MoveDirection * ((MovementState.SpeedValue - 16) * hrp.AssemblyMass * dt * 15)
			hrp:ApplyImpulse(Vector3.new(impulse.X, 0, impulse.Z))
		elseif mode == "Bhop Boost" then
			hum.Jump = true
			local mult = math.clamp(MovementState.SpeedValue / 16, 1, 4)
			hrp.AssemblyLinearVelocity = Vector3.new(hum.MoveDirection.X * 16 * mult, hrp.AssemblyLinearVelocity.Y, hum.MoveDirection.Z * 16 * mult)
		elseif mode == "TP Dash" then
			local dashDist = math.clamp(MovementState.SpeedValue * dt, 0.4, 3.5)
			hrp.CFrame = hrp.CFrame + (hum.MoveDirection * dashDist)
		elseif mode == "Frictionless" then
			local vel = hum.MoveDirection * MovementState.SpeedValue
			hrp.AssemblyLinearVelocity = Vector3.new(vel.X, hrp.AssemblyLinearVelocity.Y, vel.Z)
			pcall(function() hrp.CustomPhysicalProperties = PhysicalProperties.new(0, 0, 0, 0, 0) end)
		elseif mode == "Matrix Glide" then
			local targetHVel = hum.MoveDirection * MovementState.SpeedValue
			local curHVel = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
			local lerped = curHVel:Lerp(targetHVel, math.clamp(dt * 12, 0.1, 1))
			hrp.AssemblyLinearVelocity = Vector3.new(lerped.X, hrp.AssemblyLinearVelocity.Y, lerped.Z)
		else -- "CFrame"
			local speedBonus = math.max(MovementState.SpeedValue - 16, 0)
			hrp.CFrame = hrp.CFrame + (hum.MoveDirection * (speedBonus * dt))
		end
	end

	-- Bunny Hop
	if MovementState.BhopEnabled and UserInputService:IsKeyDown(Enum.KeyCode.Space) and hum.Health > 0 then
		if hum.FloorMaterial ~= Enum.Material.Air then
			hum.Jump = true
		end
	end
end)

-- Fly Controller (All 7 modes - Smooth PlatformStand, 0 physics jitter)
NVL_Connect(RunService.RenderStepped, function(dt)
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if not MovementState.FlyEnabled then
		if MovementState._wasFlying then
			MovementState._wasFlying = false
			MovementState._lockedFlyY = nil
			if hum then hum.PlatformStand = false end
		end
		return
	end
	if not hrp or not hum or hum.Health <= 0 then return end

	MovementState._wasFlying = true
	hum.PlatformStand = true
	hrp.AssemblyAngularVelocity = Vector3.zero

	-- Play Fall animation when standing still in Flight; stop immediately when moving
	if hum.MoveDirection.Magnitude <= 0.05 then
		local trk = getgenv()._NVL_FlyFallTrack
		if not trk or not trk.IsPlaying then
			pcall(function()
				local animator = hum:FindFirstChildOfClass("Animator") or hum
				local animate = char:FindFirstChild("Animate")
				local fallFolder = animate and animate:FindFirstChild("fall")
				local fallAnim = fallFolder and fallFolder:FindFirstChildOfClass("Animation")
				local animObj = Instance.new("Animation")
				animObj.AnimationId = (fallAnim and fallAnim.AnimationId ~= "" and fallAnim.AnimationId) or "rbxassetid://507767968"
				local newTrk = animator:LoadAnimation(animObj)
				newTrk.Priority = Enum.AnimationPriority.Action
				newTrk.Looped = true
				newTrk:Play(0.1)
				getgenv()._NVL_FlyFallTrack = newTrk
			end)
		end
	elseif getgenv()._NVL_FlyFallTrack and getgenv()._NVL_FlyFallTrack.IsPlaying then
		pcall(function() getgenv()._NVL_FlyFallTrack:Stop(0.1) end)
	end

	if not MovementState._lockedFlyY then
		MovementState._lockedFlyY = hrp.Position.Y
	end

	local camCF = Workspace.CurrentCamera.CFrame
	local moveDir = Vector3.zero

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camCF.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camCF.LookVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camCF.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camCF.RightVector end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end

	local isMovingVert = (moveDir.Magnitude > 0 and math.abs(moveDir.Unit.Y) > 0.01)
	local flyMode = MovementState.FlyMode or "CFrame"

	if flyMode == "Velocity" then
		if moveDir.Magnitude > 0 then
			hrp.AssemblyLinearVelocity = moveDir.Unit * MovementState.FlySpeed
		else
			hrp.AssemblyLinearVelocity = Vector3.zero
		end
	elseif flyMode == "Glide Vector" then
		if not MovementState._glideVel then MovementState._glideVel = Vector3.zero end
		local targetV = (moveDir.Magnitude > 0 and moveDir.Unit * MovementState.FlySpeed) or Vector3.zero
		MovementState._glideVel = MovementState._glideVel:Lerp(targetV, math.clamp(dt * 6, 0.05, 1))
		hrp.AssemblyLinearVelocity = MovementState._glideVel
	elseif flyMode == "Helicopter" then
		if not MovementState._heliY then MovementState._heliY = hrp.Position.Y end
		if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
			MovementState._heliY = MovementState._heliY + (MovementState.FlySpeed * dt * 0.7)
		elseif UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
			MovementState._heliY = MovementState._heliY - (MovementState.FlySpeed * dt * 0.7)
		end
		local pDir = Vector3.new(moveDir.X, 0, moveDir.Z)
		local pUnit = (pDir.Magnitude > 0 and pDir.Unit) or Vector3.zero
		hrp.CFrame = CFrame.new(Vector3.new(hrp.Position.X, MovementState._heliY, hrp.Position.Z) + (pUnit * (MovementState.FlySpeed * dt)), hrp.Position + camCF.LookVector)
		hrp.AssemblyLinearVelocity = Vector3.zero
		MovementState._lockedFlyY = MovementState._heliY
	elseif flyMode == "Hover Anti-Gravity" then
		hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 0, hrp.AssemblyLinearVelocity.Z)
		if moveDir.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + (moveDir.Unit * (MovementState.FlySpeed * dt))
		end
	elseif flyMode == "Camera Align" then
		hrp.AssemblyLinearVelocity = Vector3.zero
		local look = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
		if look.Magnitude > 0.01 then
			hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + look.Unit)
		end
		if moveDir.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + (moveDir.Unit * (MovementState.FlySpeed * dt))
		end
	elseif flyMode == "Bypass Step" then
		hrp.AssemblyLinearVelocity = Vector3.zero
		if moveDir.Magnitude > 0 then
			local steps = 4
			local stepDist = (MovementState.FlySpeed * dt) / steps
			for _ = 1, steps do
				hrp.CFrame = hrp.CFrame + (moveDir.Unit * stepDist)
			end
		end
	else -- "CFrame"
		hrp.AssemblyLinearVelocity = Vector3.zero
		if moveDir.Magnitude > 0 then
			hrp.CFrame = hrp.CFrame + (moveDir.Unit * (MovementState.FlySpeed * dt))
		end
	end

	-- Strictly hold Y altitude when not ascending/descending (prevents -Y gravity drift)
	if isMovingVert then
		MovementState._lockedFlyY = hrp.Position.Y
	elseif flyMode ~= "Helicopter" then
		local rot = hrp.CFrame - hrp.CFrame.Position
		hrp.CFrame = CFrame.new(hrp.Position.X, MovementState._lockedFlyY, hrp.Position.Z) * rot
		local curV = hrp.AssemblyLinearVelocity
		hrp.AssemblyLinearVelocity = Vector3.new(curV.X, 0, curV.Z)
	end
end)

NVL_Connect(RunService.Heartbeat, function()
	if not MovementState.FlyEnabled or not MovementState._lockedFlyY then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	if not UserInputService:IsKeyDown(Enum.KeyCode.Space) and not UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		local curV = hrp.AssemblyLinearVelocity
		if math.abs(curV.Y) > 0.01 then
			hrp.AssemblyLinearVelocity = Vector3.new(curV.X, 0, curV.Z)
		end
	end
end)

-- Noclip Controller
NVL_Connect(RunService.Stepped, function()
	if MovementState.NoclipEnabled then
		local char = lp.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
end)

-- ========================================================================
-- Populate Movement Tab
-- ========================================================================
local CardSpeed = MovementTab:CreateCard({
	Title = "Speed Assistance",
	Side = "left",
	Icon = MemoryAssets.Icons.gamepad_bold or "",
	SubTab = "Speed",
})
CardSpeed:CreateToggle({
	Name = "Enable Speed",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.C,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		MovementState.SpeedEnabled = v
	end,
})
CardSpeed:CreateDropdown({
	Name = "Speed Mode",
	Options = { "CFrame", "Velocity", "Impulse Step", "Bhop Boost", "TP Dash", "Frictionless", "Matrix Glide" },
	Default = "CFrame",
	Callback = function(opt)
		MovementState.SpeedMode = opt
	end,
})
CardSpeed:CreateSlider({
	Name = "Speed Value",
	Min = 16,
	Max = 120,
	Default = 32,
	Decimals = 0,
	Callback = function(v)
		MovementState.SpeedValue = v
	end,
})

local CardBhop = MovementTab:CreateCard({
	Title = "Bunny Hop & Jump",
	Side = "left",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Bhop",
})
CardBhop:CreateToggle({
	Name = "Auto Bunny Hop",
	Default = false,
	Callback = function(v)
		MovementState.BhopEnabled = v
	end,
})
CardBhop:CreateToggle({
	Name = "Infinite Jump",
	Default = false,
	Callback = function(v)
		MovementState.InfiniteJumpEnabled = v
	end,
})

local CardSpinbot = MovementTab:CreateCard({
	Title = "Spinbot Anti-Aim",
	Side = "right",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Bhop",
})
CardSpinbot:CreateToggle({
	Name = "Enable Spinbot",
	Default = false,
	Callback = function(v)
		MovementState.SpinbotEnabled = v
	end,
})
CardSpinbot:CreateSlider({
	Name = "Spin Speed",
	Min = 1,
	Max = 50,
	Default = 15,
	Decimals = 0,
	Callback = function(v)
		MovementState.SpinSpeed = v
	end,
})

local CardFlight = MovementTab:CreateCard({
	Title = "Flight & Noclip",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Flight",
})
CardFlight:CreateToggle({
	Name = "Fly",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.X,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		MovementState.FlyEnabled = v
		local char = lp.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if v and hum then
			for _, trk in ipairs(hum:GetPlayingAnimationTracks()) do
				pcall(function() trk:Stop(0.05) end)
			end
		elseif not v and char then
			if getgenv()._NVL_FlyFallTrack then
				pcall(function() getgenv()._NVL_FlyFallTrack:Stop(0.1) end)
				getgenv()._NVL_FlyFallTrack = nil
			end
			if hum then
				hum.PlatformStand = false
				hum:ChangeState(Enum.HumanoidStateType.GettingUp)
			end
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then hrp.AssemblyLinearVelocity = Vector3.zero end
		end
	end,
})
CardFlight:CreateDropdown({
	Name = "Fly Mode",
	Options = { "CFrame", "Velocity", "Glide Vector", "Helicopter", "Hover Anti-Gravity", "Camera Align", "Bypass Step" },
	Default = "CFrame",
	Callback = function(opt)
		MovementState.FlyMode = opt
	end,
})
CardFlight:CreateSlider({
	Name = "Fly Speed",
	Min = 20,
	Max = 200,
	Default = 60,
	Decimals = 0,
	Callback = function(v)
		MovementState.FlySpeed = v
	end,
})
CardFlight:CreateToggle({
	Name = "Noclip",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.N,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		MovementState.NoclipEnabled = v
	end,
})

-- ========================================================================
-- World & Ambience Engine (Expanded Single-Tab Environment Suite)
-- ========================================================================
local Lighting = cloneref and cloneref(game:GetService("Lighting")) or game:GetService("Lighting")

local WorldState = {
	-- Lighting & Time
	CustomTimeEnabled = false,
	ClockTime = 14,
	CustomAmbienceEnabled = false,
	Ambient = Color3.fromRGB(120, 100, 180),
	OutdoorAmbient = Color3.fromRGB(80, 70, 140),
	BrightnessEnabled = false,
	Brightness = 1,
	ExposureEnabled = false,
	Exposure = 0,
	ShadowSoftness = 0.2,
	GlobalShadows = true,
	Fullbright = false,

	-- Atmosphere & Fog
	AtmosphereEnabled = false,
	AtmospherePreset = "Vaporwave Violet",
	AtmosphereColor = Color3.fromRGB(180, 100, 255),
	AtmosphereDecay = Color3.fromRGB(255, 120, 200),
	AtmosphereDensity = 0.35,
	AtmosphereGlare = 1.5,
	AtmosphereHaze = 2.0,
	NoFog = false,
	FogEnabled = false,
	FogColor = Color3.fromRGB(30, 20, 50),
	FogStart = 0,
	FogEnd = 500,

	-- Post-Processing & Shaders
	ColorCorrectionEnabled = false,
	ColorPreset = "Custom",
	ColorTint = Color3.fromRGB(255, 255, 255),
	Saturation = 0.2,
	Contrast = 0.1,
	BloomEnabled = false,
	BloomIntensity = 1.0,
	BloomSize = 24,
	BloomThreshold = 1.2,
	SunRaysEnabled = false,
	SunRaysIntensity = 0.25,
	SunRaysSpread = 0.8,
	BlurEnabled = false,
	BlurSize = 4,

	-- Skybox & Space
	SkyboxEnabled = false,
	SkyboxPreset = "Purple Day",
	StarCount = 3000,
	CelestialBodies = true,
	SkyboxBk = "",
	SkyboxDn = "",
	SkyboxFt = "",
	SkyboxLf = "",
	SkyboxRt = "",
	SkyboxUp = "",

	-- Dynamic Weather
	WeatherEnabled = false,
	WeatherType = "Rain Storm",
	WeatherRate = 150,
	WeatherSpeed = 35,
	WeatherCustomColor = false,
	WeatherColor = Color3.fromRGB(200, 225, 255),
	WeatherLightning = false,

	-- Clouds & Utility
	CloudsEnabled = false,
	CloudsCover = 0.6,
	CloudsDensity = 0.7,
	CloudsColor = Color3.fromRGB(255, 255, 255),
	CleanWorld = false,

	-- Camera
	FieldOfView = 70,
}

local RefreshWorld
;(function()
local origLighting = {
	ClockTime = Lighting.ClockTime,
	Ambient = Lighting.Ambient,
	OutdoorAmbient = Lighting.OutdoorAmbient,
	Brightness = Lighting.Brightness,
	ExposureCompensation = Lighting.ExposureCompensation,
	ShadowSoftness = Lighting.ShadowSoftness,
	GlobalShadows = Lighting.GlobalShadows,
	FogColor = Lighting.FogColor,
	FogStart = Lighting.FogStart,
	FogEnd = Lighting.FogEnd,
}

local AtmospherePresets = {
	["Vaporwave Violet"] = { Color = Color3.fromRGB(180, 100, 255), Decay = Color3.fromRGB(255, 120, 200), Density = 0.45, Glare = 3.0, Haze = 4.5 },
	["Cyberpunk Cyan"] = { Color = Color3.fromRGB(0, 230, 255), Decay = Color3.fromRGB(255, 0, 128), Density = 0.4, Glare = 4.0, Haze = 3.5 },
	["Blood Moon Red"] = { Color = Color3.fromRGB(220, 30, 30), Decay = Color3.fromRGB(60, 0, 0), Density = 0.55, Glare = 2.0, Haze = 5.0 },
	["Silent Hill Fog"] = { Color = Color3.fromRGB(180, 185, 195), Decay = Color3.fromRGB(120, 125, 135), Density = 0.75, Glare = 0.5, Haze = 8.0 },
	["Toxic Wasteland"] = { Color = Color3.fromRGB(120, 255, 40), Decay = Color3.fromRGB(50, 100, 20), Density = 0.5, Glare = 2.5, Haze = 4.0 },
	["Sunset Amber"] = { Color = Color3.fromRGB(255, 160, 60), Decay = Color3.fromRGB(180, 40, 80), Density = 0.38, Glare = 5.0, Haze = 3.0 },
	["Ethereal Dream"] = { Color = Color3.fromRGB(220, 210, 255), Decay = Color3.fromRGB(255, 230, 240), Density = 0.3, Glare = 3.5, Haze = 2.5 },
	["Deep Void"] = { Color = Color3.fromRGB(20, 15, 35), Decay = Color3.fromRGB(5, 5, 15), Density = 0.7, Glare = 0, Haze = 7.0 },
}

local SkyboxPresets = {
	["Purple Day"] = { Bk = "rbxassetid://296908715", Dn = "rbxassetid://296908724", Ft = "rbxassetid://296908740", Lf = "rbxassetid://296908755", Rt = "rbxassetid://296908764", Up = "rbxassetid://296908769" },
	["Red Blood Sky"] = { Bk = "rbxassetid://401664839", Dn = "rbxassetid://401664862", Ft = "rbxassetid://401664960", Lf = "rbxassetid://401664881", Rt = "rbxassetid://401664901", Up = "rbxassetid://401664936" },
	["Blue Space"] = { Bk = "rbxassetid://15536110634", Dn = "rbxassetid://15536112543", Ft = "rbxassetid://15536116141", Lf = "rbxassetid://15536114370", Rt = "rbxassetid://15536118762", Up = "rbxassetid://15536117282" },
	["Pink Blossom"] = { Bk = "rbxassetid://12216109205", Dn = "rbxassetid://12216109875", Ft = "rbxassetid://12216109489", Lf = "rbxassetid://12216110170", Rt = "rbxassetid://12216110471", Up = "rbxassetid://12216108877" },
	["Black Storm"] = { Bk = "rbxassetid://15502511288", Dn = "rbxassetid://15502508460", Ft = "rbxassetid://15502510289", Lf = "rbxassetid://15502507918", Rt = "rbxassetid://15502509398", Up = "rbxassetid://15502511911" },
	["Realistic Sunset"] = { Bk = "rbxassetid://653719502", Dn = "rbxassetid://653718790", Ft = "rbxassetid://653719067", Lf = "rbxassetid://653719190", Rt = "rbxassetid://653718931", Up = "rbxassetid://653719321" },
	["Minecraft Day"] = { Bk = "rbxassetid://1876545003", Dn = "rbxassetid://1876544331", Ft = "rbxassetid://1876542941", Lf = "rbxassetid://1876543392", Rt = "rbxassetid://1876543764", Up = "rbxassetid://1876544642" },
	["Deep Space Stars"] = { Bk = "rbxassetid://149397692", Dn = "rbxassetid://149397686", Ft = "rbxassetid://149397697", Lf = "rbxassetid://149397684", Rt = "rbxassetid://149397688", Up = "rbxassetid://149397702" },
	["Vibe Morning"] = { Bk = "rbxassetid://1417494030", Dn = "rbxassetid://1417494146", Ft = "rbxassetid://1417494253", Lf = "rbxassetid://1417494402", Rt = "rbxassetid://1417494499", Up = "rbxassetid://1417494643" },
	["Vibe Night"] = { Bk = "rbxassetid://5084575798", Dn = "rbxassetid://5084575916", Ft = "rbxassetid://5103949679", Lf = "rbxassetid://5103948542", Rt = "rbxassetid://5103948784", Up = "rbxassetid://5084576140" },
}

local WeatherPresets = {
	["Rain Storm"] = { Texture = "rbxassetid://241594419", Color = Color3.fromRGB(190, 215, 255), Size = NumberSequence.new(0.35, 0.6), Spread = Vector2.new(6, 6), Lifetime = NumberRange.new(1.1, 1.6), Acceleration = Vector3.new(0, -90, 0), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.2 },
	["Winter Snow"] = { Texture = "rbxassetid://1347648356", Color = Color3.fromRGB(245, 250, 255), Size = NumberSequence.new(0.3, 0.8), Spread = Vector2.new(18, 18), Lifetime = NumberRange.new(3.5, 5.5), Acceleration = Vector3.new(5, -15, 2), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.1 },
	["Sakura Petals"] = { Texture = "rbxassetid://6810237739", Color = Color3.fromRGB(255, 182, 193), Size = NumberSequence.new(0.4, 0.85), Spread = Vector2.new(22, 22), Lifetime = NumberRange.new(4, 6.5), Acceleration = Vector3.new(8, -8, 5), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.15 },
	["Hell Embers"] = { Texture = "rbxassetid://258128463", Color = Color3.fromRGB(255, 120, 20), Size = NumberSequence.new(0.3, 0.65), Spread = Vector2.new(25, 25), Lifetime = NumberRange.new(2.5, 4.5), Acceleration = Vector3.new(0, 15, 0), EmissionDirection = Enum.NormalId.Top, LightEmission = 1.0 },
	["Cosmic Stardust"] = { Texture = "rbxassetid://258127529", Color = Color3.fromRGB(170, 120, 255), Size = NumberSequence.new(0.25, 0.75), Spread = Vector2.new(30, 30), Lifetime = NumberRange.new(3, 5), Acceleration = Vector3.new(0, -3, 0), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 1.0 },
	["Acid Rain"] = { Texture = "rbxassetid://241594419", Color = Color3.fromRGB(70, 255, 90), Size = NumberSequence.new(0.35, 0.6), Spread = Vector2.new(6, 6), Lifetime = NumberRange.new(1.1, 1.6), Acceleration = Vector3.new(0, -90, 0), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.6 },
	["Blood Rain"] = { Texture = "rbxassetid://241594419", Color = Color3.fromRGB(210, 25, 35), Size = NumberSequence.new(0.4, 0.65), Spread = Vector2.new(6, 6), Lifetime = NumberRange.new(1.1, 1.6), Acceleration = Vector3.new(0, -95, 0), EmissionDirection = Enum.NormalId.Bottom, LightEmission = 0.35 },
	["Night Fireflies"] = { Texture = "rbxassetid://258127045", Color = Color3.fromRGB(220, 255, 80), Size = NumberSequence.new(0.3, 0.7), Spread = Vector2.new(45, 45), Lifetime = NumberRange.new(4, 7), Acceleration = Vector3.new(0, 0, 0), EmissionDirection = Enum.NormalId.Top, LightEmission = 1.0 },
}

local ColorCorrectionPresets = {
	["Vibrant Contrast"] = { Saturation = 0.8, Contrast = 0.4, Tint = Color3.fromRGB(255, 255, 255) },
	["Cinematic Noir"] = { Saturation = -0.9, Contrast = 0.5, Tint = Color3.fromRGB(230, 235, 245) },
	["Cold Winter"] = { Saturation = -0.2, Contrast = 0.25, Tint = Color3.fromRGB(180, 215, 255) },
	["Warm Sunset"] = { Saturation = 0.5, Contrast = 0.3, Tint = Color3.fromRGB(255, 210, 180) },
	["Matrix Green"] = { Saturation = 0.2, Contrast = 0.45, Tint = Color3.fromRGB(140, 255, 160) },
	["Cyber Glitch"] = { Saturation = 1.2, Contrast = 0.6, Tint = Color3.fromRGB(255, 180, 240) },
	["Vintage Pastel"] = { Saturation = -0.3, Contrast = -0.1, Tint = Color3.fromRGB(255, 245, 220) },
}

local CC = Lighting:FindFirstChild("NVL_ColorCorrection")
if not CC then
	CC = Instance.new("ColorCorrectionEffect")
	CC.Name = "NVL_ColorCorrection"
	CC.Enabled = false
	CC.Parent = Lighting
end

local nvlAtmo = nil
local nvlBloom = nil
local nvlSunRays = nil
local nvlBlur = nil
local nvlSkybox = nil
local nvlWeatherPart = nil
local nvlWeatherEmitter = nil
local nvlClouds = nil
local lastWeatherType = nil

RefreshWorld = function()
	if WorldState.Fullbright then
		Lighting.ClockTime = 14
		Lighting.Brightness = 2
		Lighting.GlobalShadows = false
		Lighting.Ambient = Color3.fromRGB(200, 200, 200)
		Lighting.OutdoorAmbient = Color3.fromRGB(200, 200, 200)
	else
		Lighting.ClockTime = WorldState.CustomTimeEnabled and WorldState.ClockTime or origLighting.ClockTime
		Lighting.Brightness = WorldState.BrightnessEnabled and WorldState.Brightness or origLighting.Brightness
		Lighting.GlobalShadows = WorldState.GlobalShadows
		if WorldState.CustomAmbienceEnabled then
			Lighting.Ambient = WorldState.Ambient
			Lighting.OutdoorAmbient = WorldState.OutdoorAmbient
		else
			Lighting.Ambient = origLighting.Ambient
			Lighting.OutdoorAmbient = origLighting.OutdoorAmbient
		end
	end

	Lighting.ExposureCompensation = WorldState.ExposureEnabled and WorldState.Exposure or origLighting.ExposureCompensation
	Lighting.ShadowSoftness = WorldState.ShadowSoftness

	if WorldState.NoFog then
		Lighting.FogStart = 100000
		Lighting.FogEnd = 100000
	elseif WorldState.FogEnabled then
		Lighting.FogColor = WorldState.FogColor
		Lighting.FogStart = WorldState.FogStart
		Lighting.FogEnd = WorldState.FogEnd
	else
		Lighting.FogColor = origLighting.FogColor
		Lighting.FogStart = origLighting.FogStart
		Lighting.FogEnd = origLighting.FogEnd
	end

	-- Atmosphere
	if WorldState.AtmosphereEnabled then
		if not nvlAtmo or not nvlAtmo.Parent then
			nvlAtmo = Lighting:FindFirstChild("NVL_Atmosphere") or Instance.new("Atmosphere")
			nvlAtmo.Name = "NVL_Atmosphere"
			nvlAtmo.Parent = Lighting
		end
		local ap = AtmospherePresets[WorldState.AtmospherePreset]
		if ap and WorldState.AtmospherePreset ~= "Custom" then
			nvlAtmo.Color = ap.Color
			nvlAtmo.Decay = ap.Decay
			nvlAtmo.Density = ap.Density
			nvlAtmo.Glare = ap.Glare
			nvlAtmo.Haze = ap.Haze
		else
			nvlAtmo.Color = WorldState.AtmosphereColor
			nvlAtmo.Decay = WorldState.AtmosphereDecay
			nvlAtmo.Density = WorldState.AtmosphereDensity
			nvlAtmo.Glare = WorldState.AtmosphereGlare
			nvlAtmo.Haze = WorldState.AtmosphereHaze
		end
	elseif nvlAtmo then
		pcall(function() nvlAtmo:Destroy() end)
		nvlAtmo = nil
	end

	-- ColorCorrection
	if CC then
		CC.Enabled = WorldState.ColorCorrectionEnabled
		local cp = ColorCorrectionPresets[WorldState.ColorPreset]
		if cp and WorldState.ColorPreset ~= "Custom" then
			CC.TintColor = cp.Tint
			CC.Saturation = cp.Saturation
			CC.Contrast = cp.Contrast
		else
			CC.TintColor = WorldState.ColorTint
			CC.Saturation = WorldState.Saturation
			CC.Contrast = WorldState.Contrast
		end
	end

	-- Bloom
	if WorldState.BloomEnabled then
		if not nvlBloom or not nvlBloom.Parent then
			nvlBloom = Lighting:FindFirstChild("NVL_Bloom") or Instance.new("BloomEffect")
			nvlBloom.Name = "NVL_Bloom"
			nvlBloom.Parent = Lighting
		end
		nvlBloom.Intensity = WorldState.BloomIntensity
		nvlBloom.Size = WorldState.BloomSize
		nvlBloom.Threshold = WorldState.BloomThreshold
	elseif nvlBloom then
		pcall(function() nvlBloom:Destroy() end)
		nvlBloom = nil
	end

	-- SunRays
	if WorldState.SunRaysEnabled then
		if not nvlSunRays or not nvlSunRays.Parent then
			nvlSunRays = Lighting:FindFirstChild("NVL_SunRays") or Instance.new("SunRaysEffect")
			nvlSunRays.Name = "NVL_SunRays"
			nvlSunRays.Parent = Lighting
		end
		nvlSunRays.Intensity = WorldState.SunRaysIntensity
		nvlSunRays.Spread = WorldState.SunRaysSpread
	elseif nvlSunRays then
		pcall(function() nvlSunRays:Destroy() end)
		nvlSunRays = nil
	end

	-- Blur
	if WorldState.BlurEnabled then
		if not nvlBlur or not nvlBlur.Parent then
			nvlBlur = Lighting:FindFirstChild("NVL_Blur") or Instance.new("BlurEffect")
			nvlBlur.Name = "NVL_Blur"
			nvlBlur.Parent = Lighting
		end
		nvlBlur.Size = WorldState.BlurSize
	elseif nvlBlur then
		pcall(function() nvlBlur:Destroy() end)
		nvlBlur = nil
	end

	-- Skybox
	if WorldState.SkyboxEnabled then
		if not nvlSkybox or not nvlSkybox.Parent then
			nvlSkybox = Lighting:FindFirstChild("NVL_Skybox") or Instance.new("Sky")
			nvlSkybox.Name = "NVL_Skybox"
			nvlSkybox.Parent = Lighting
		end
		local sp = SkyboxPresets[WorldState.SkyboxPreset]
		if WorldState.SkyboxPreset == "Custom" then
			if WorldState.SkyboxBk ~= "" then nvlSkybox.SkyboxBk = WorldState.SkyboxBk end
			if WorldState.SkyboxDn ~= "" then nvlSkybox.SkyboxDn = WorldState.SkyboxDn end
			if WorldState.SkyboxFt ~= "" then nvlSkybox.SkyboxFt = WorldState.SkyboxFt end
			if WorldState.SkyboxLf ~= "" then nvlSkybox.SkyboxLf = WorldState.SkyboxLf end
			if WorldState.SkyboxRt ~= "" then nvlSkybox.SkyboxRt = WorldState.SkyboxRt end
			if WorldState.SkyboxUp ~= "" then nvlSkybox.SkyboxUp = WorldState.SkyboxUp end
		elseif sp then
			nvlSkybox.SkyboxBk = sp.Bk
			nvlSkybox.SkyboxDn = sp.Dn
			nvlSkybox.SkyboxFt = sp.Ft
			nvlSkybox.SkyboxLf = sp.Lf
			nvlSkybox.SkyboxRt = sp.Rt
			nvlSkybox.SkyboxUp = sp.Up
		end
		nvlSkybox.StarCount = WorldState.StarCount
		nvlSkybox.CelestialBodiesShown = WorldState.CelestialBodies
	elseif nvlSkybox then
		pcall(function() nvlSkybox:Destroy() end)
		nvlSkybox = nil
	end

	-- Weather
	if WorldState.WeatherEnabled then
		if not nvlWeatherPart or not nvlWeatherPart.Parent then
			nvlWeatherPart = Workspace:FindFirstChild("NVL_WeatherEmitter") or Instance.new("Part")
			nvlWeatherPart.Name = "NVL_WeatherEmitter"
			nvlWeatherPart.Transparency = 1
			nvlWeatherPart.CanCollide = false
			nvlWeatherPart.CanTouch = false
			nvlWeatherPart.CanQuery = false
			nvlWeatherPart.Anchored = true
			nvlWeatherPart.Size = Vector3.new(130, 2, 130)
			nvlWeatherPart.Parent = Workspace
		end
		if not nvlWeatherEmitter or not nvlWeatherEmitter.Parent then
			nvlWeatherEmitter = nvlWeatherPart:FindFirstChild("NVL_WeatherParticle") or Instance.new("ParticleEmitter")
			nvlWeatherEmitter.Name = "NVL_WeatherParticle"
			nvlWeatherEmitter.Parent = nvlWeatherPart
		end
		local cfg = WeatherPresets[WorldState.WeatherType] or WeatherPresets["Rain Storm"]
		if lastWeatherType ~= WorldState.WeatherType then
			lastWeatherType = WorldState.WeatherType
			nvlWeatherEmitter.Texture = cfg.Texture
			nvlWeatherEmitter.Size = cfg.Size
			nvlWeatherEmitter.SpreadAngle = cfg.Spread
			nvlWeatherEmitter.Lifetime = cfg.Lifetime
			nvlWeatherEmitter.Acceleration = cfg.Acceleration
			nvlWeatherEmitter.EmissionDirection = cfg.EmissionDirection
			nvlWeatherEmitter.LightEmission = cfg.LightEmission
		end
		nvlWeatherEmitter.Rate = WorldState.WeatherRate
		nvlWeatherEmitter.Speed = NumberRange.new(WorldState.WeatherSpeed * 0.85, WorldState.WeatherSpeed * 1.15)
		nvlWeatherEmitter.Color = ColorSequence.new(WorldState.WeatherCustomColor and WorldState.WeatherColor or cfg.Color)
	else
		lastWeatherType = nil
		if nvlWeatherPart then
			pcall(function() nvlWeatherPart:Destroy() end)
			nvlWeatherPart = nil
			nvlWeatherEmitter = nil
		end
	end

	-- Clouds
	if WorldState.CloudsEnabled then
		local terrain = Workspace:FindFirstChildOfClass("Terrain")
		if terrain then
			nvlClouds = terrain:FindFirstChild("NVL_Clouds") or Instance.new("Clouds")
			nvlClouds.Name = "NVL_Clouds"
			nvlClouds.Cover = WorldState.CloudsCover
			nvlClouds.Density = WorldState.CloudsDensity
			nvlClouds.Color = WorldState.CloudsColor
			nvlClouds.Parent = terrain
		end
	elseif nvlClouds then
		pcall(function() nvlClouds:Destroy() end)
		nvlClouds = nil
	end

	if Camera then
		Camera.FieldOfView = WorldState.FieldOfView
	end
end

-- Lightweight weather emitter follower (only active when WeatherEnabled == true)
local lastLightningAt = 0
NVL_Connect(RunService.Heartbeat, function()
	if not WorldState.WeatherEnabled or not nvlWeatherPart or not nvlWeatherPart.Parent then return end
	local camPos = Camera and Camera.CFrame.Position
	if camPos then
		nvlWeatherPart.CFrame = CFrame.new(camPos + Vector3.new(0, 42, 0))
	end
	if WorldState.WeatherLightning then
		local now = tick()
		if now - lastLightningAt > 6.5 then
			lastLightningAt = now
			task.spawn(function()
				local prevB = Lighting.Brightness
				Lighting.Brightness = prevB + 3
				task.wait(0.08)
				Lighting.Brightness = prevB
			end)
		end
	end
end)

-- ========================================================================
-- Populate World Tab (Single Unified Window) & View Tab
-- ========================================================================
local CardWorldLighting = WorldTab:CreateCard({
	Title = "Lighting & Time",
	Side = "left",
	Icon = MemoryAssets.Icons.world_2_fill or "",
})
CardWorldLighting:CreateToggle({
	Name = "Custom Time",
	Default = false,
	Callback = function(v) WorldState.CustomTimeEnabled = v; RefreshWorld() end,
})
CardWorldLighting:CreateSlider({
	Name = "Time of Day",
	Min = 0, Max = 24, Default = 14, Decimals = 1,
	Callback = function(v) WorldState.ClockTime = v; RefreshWorld() end,
})
CardWorldLighting:CreateToggle({
	Name = "Custom Ambient",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.Ambient,
	Callback = function(v) WorldState.CustomAmbienceEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.Ambient = c; RefreshWorld() end,
})
CardWorldLighting:CreateColorPicker({
	Name = "Outdoor Ambient",
	Default = WorldState.OutdoorAmbient,
	Callback = function(c) WorldState.OutdoorAmbient = c; RefreshWorld() end,
})
CardWorldLighting:CreateToggle({
	Name = "Custom Brightness",
	Default = false,
	Callback = function(v) WorldState.BrightnessEnabled = v; RefreshWorld() end,
})
CardWorldLighting:CreateSlider({
	Name = "Brightness",
	Min = 0, Max = 8, Default = 1, Decimals = 1,
	Callback = function(v) WorldState.Brightness = v; RefreshWorld() end,
})
CardWorldLighting:CreateToggle({
	Name = "Custom Exposure",
	Default = false,
	Callback = function(v) WorldState.ExposureEnabled = v; RefreshWorld() end,
})
CardWorldLighting:CreateSlider({
	Name = "Exposure",
	Min = -4, Max = 4, Default = 0, Decimals = 1,
	Callback = function(v) WorldState.Exposure = v; RefreshWorld() end,
})
CardWorldLighting:CreateSlider({
	Name = "Shadow Softness",
	Min = 0, Max = 1, Default = 0.2, Decimals = 2,
	Callback = function(v) WorldState.ShadowSoftness = v; RefreshWorld() end,
})
CardWorldLighting:CreateToggle({
	Name = "Global Shadows",
	Default = true,
	Callback = function(v) WorldState.GlobalShadows = v; RefreshWorld() end,
})
CardWorldLighting:CreateToggle({
	Name = "Fullbright (Nightvision)",
	Default = false,
	Callback = function(v) WorldState.Fullbright = v; RefreshWorld() end,
})

local CardWorldAtmosphere = WorldTab:CreateCard({
	Title = "Atmosphere & Fog",
	Side = "left",
	Icon = MemoryAssets.Icons.world_2_fill or "",
})
CardWorldAtmosphere:CreateToggle({
	Name = "Atmosphere Modulation",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.AtmosphereColor,
	Callback = function(v) WorldState.AtmosphereEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.AtmosphereColor = c; RefreshWorld() end,
})
CardWorldAtmosphere:CreateDropdown({
	Name = "Atmosphere Preset",
	Options = { "Custom", "Vaporwave Violet", "Cyberpunk Cyan", "Blood Moon Red", "Silent Hill Fog", "Toxic Wasteland", "Sunset Amber", "Ethereal Dream", "Deep Void" },
	Default = "Vaporwave Violet",
	Callback = function(opt) WorldState.AtmospherePreset = opt; RefreshWorld() end,
})
CardWorldAtmosphere:CreateSlider({
	Name = "Atmosphere Density",
	Min = 0, Max = 1, Default = 0.35, Decimals = 2,
	Callback = function(v) WorldState.AtmosphereDensity = v; RefreshWorld() end,
})
CardWorldAtmosphere:CreateSlider({
	Name = "Atmosphere Glare",
	Min = 0, Max = 10, Default = 1.5, Decimals = 1,
	Callback = function(v) WorldState.AtmosphereGlare = v; RefreshWorld() end,
})
CardWorldAtmosphere:CreateSlider({
	Name = "Atmosphere Haze",
	Min = 0, Max = 10, Default = 2.0, Decimals = 1,
	Callback = function(v) WorldState.AtmosphereHaze = v; RefreshWorld() end,
})
CardWorldAtmosphere:CreateToggle({
	Name = "Remove World Fog",
	Default = false,
	Callback = function(v) WorldState.NoFog = v; RefreshWorld() end,
})
CardWorldAtmosphere:CreateToggle({
	Name = "Custom Fog",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.FogColor,
	Callback = function(v) WorldState.FogEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.FogColor = c; RefreshWorld() end,
})
CardWorldAtmosphere:CreateSlider({
	Name = "Fog Distance",
	Min = 50, Max = 3000, Default = 500, Decimals = 0,
	Callback = function(v) WorldState.FogEnd = v; RefreshWorld() end,
})

local CardWorldEffects = WorldTab:CreateCard({
	Title = "Post-Processing & Shaders",
	Side = "left",
	Icon = MemoryAssets.Icons.dots_2 or "",
})
CardWorldEffects:CreateToggle({
	Name = "Color Correction",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.ColorTint,
	Callback = function(v) WorldState.ColorCorrectionEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.ColorTint = c; RefreshWorld() end,
})
CardWorldEffects:CreateDropdown({
	Name = "Color Preset",
	Options = { "Custom", "Vibrant Contrast", "Cinematic Noir", "Cold Winter", "Warm Sunset", "Matrix Green", "Cyber Glitch", "Vintage Pastel" },
	Default = "Custom",
	Callback = function(opt) WorldState.ColorPreset = opt; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Saturation",
	Min = -1, Max = 2, Default = 0.2, Decimals = 1,
	Callback = function(v) WorldState.Saturation = v; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Contrast",
	Min = -1, Max = 2, Default = 0.1, Decimals = 1,
	Callback = function(v) WorldState.Contrast = v; RefreshWorld() end,
})
CardWorldEffects:CreateToggle({
	Name = "Bloom Effect",
	Default = false,
	Callback = function(v) WorldState.BloomEnabled = v; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Bloom Intensity",
	Min = 0, Max = 5, Default = 1.0, Decimals = 1,
	Callback = function(v) WorldState.BloomIntensity = v; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Bloom Size",
	Min = 0, Max = 56, Default = 24, Decimals = 0,
	Callback = function(v) WorldState.BloomSize = v; RefreshWorld() end,
})
CardWorldEffects:CreateToggle({
	Name = "Sun Rays",
	Default = false,
	Callback = function(v) WorldState.SunRaysEnabled = v; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Sun Rays Intensity",
	Min = 0, Max = 1, Default = 0.25, Decimals = 2,
	Callback = function(v) WorldState.SunRaysIntensity = v; RefreshWorld() end,
})
CardWorldEffects:CreateToggle({
	Name = "Depth Blur",
	Default = false,
	Callback = function(v) WorldState.BlurEnabled = v; RefreshWorld() end,
})
CardWorldEffects:CreateSlider({
	Name = "Blur Size",
	Min = 0, Max = 24, Default = 4, Decimals = 0,
	Callback = function(v) WorldState.BlurSize = v; RefreshWorld() end,
})

local CardWorldSkybox = WorldTab:CreateCard({
	Title = "Skybox & Space",
	Side = "right",
	Icon = MemoryAssets.Icons.world_2_fill or "",
})
CardWorldSkybox:CreateToggle({
	Name = "Skybox Changer",
	Default = false,
	Callback = function(v) WorldState.SkyboxEnabled = v; RefreshWorld() end,
})
CardWorldSkybox:CreateDropdown({
	Name = "Skybox Preset",
	Options = { "Purple Day", "Red Blood Sky", "Blue Space", "Pink Blossom", "Black Storm", "Realistic Sunset", "Minecraft Day", "Deep Space Stars", "Vibe Morning", "Vibe Night", "Custom" },
	Default = "Purple Day",
	Callback = function(opt) WorldState.SkyboxPreset = opt; RefreshWorld() end,
})
CardWorldSkybox:CreateSlider({
	Name = "Star Density",
	Min = 0, Max = 5000, Default = 3000, Decimals = 0,
	Callback = function(v) WorldState.StarCount = v; RefreshWorld() end,
})
CardWorldSkybox:CreateToggle({
	Name = "Sun & Moon Visible",
	Default = true,
	Callback = function(v) WorldState.CelestialBodies = v; RefreshWorld() end,
})

local CardWorldWeather = WorldTab:CreateCard({
	Title = "Dynamic Weather System",
	Side = "right",
	Icon = MemoryAssets.Icons.dots_2 or "",
})
CardWorldWeather:CreateToggle({
	Name = "Weather Simulation",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.WeatherColor,
	Callback = function(v) WorldState.WeatherEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.WeatherCustomColor = true; WorldState.WeatherColor = c; RefreshWorld() end,
})
CardWorldWeather:CreateDropdown({
	Name = "Weather Type",
	Options = { "Rain Storm", "Winter Snow", "Sakura Petals", "Hell Embers", "Cosmic Stardust", "Acid Rain", "Blood Rain", "Night Fireflies" },
	Default = "Rain Storm",
	Callback = function(opt) WorldState.WeatherType = opt; RefreshWorld() end,
})
CardWorldWeather:CreateSlider({
	Name = "Emission Rate",
	Min = 10, Max = 400, Default = 150, Decimals = 0,
	Callback = function(v) WorldState.WeatherRate = v; RefreshWorld() end,
})
CardWorldWeather:CreateSlider({
	Name = "Falling Speed",
	Min = 1, Max = 60, Default = 35, Decimals = 0,
	Callback = function(v) WorldState.WeatherSpeed = v; RefreshWorld() end,
})
CardWorldWeather:CreateToggle({
	Name = "Thunder & Lightning",
	Default = false,
	Callback = function(v) WorldState.WeatherLightning = v end,
})

local CardWorldUtility = WorldTab:CreateCard({
	Title = "World Clouds & Utility",
	Side = "right",
	Icon = MemoryAssets.Icons.settings_bold or "",
})
CardWorldUtility:CreateToggle({
	Name = "Custom Clouds",
	Default = false,
	ColorBadge = true,
	ColorValue = WorldState.CloudsColor,
	Callback = function(v) WorldState.CloudsEnabled = v; RefreshWorld() end,
	ColorCallback = function(c) WorldState.CloudsColor = c; RefreshWorld() end,
})
CardWorldUtility:CreateSlider({
	Name = "Cloud Cover",
	Min = 0, Max = 1, Default = 0.6, Decimals = 2,
	Callback = function(v) WorldState.CloudsCover = v; RefreshWorld() end,
})
CardWorldUtility:CreateSlider({
	Name = "Cloud Density",
	Min = 0, Max = 1, Default = 0.7, Decimals = 2,
	Callback = function(v) WorldState.CloudsDensity = v; RefreshWorld() end,
})
CardWorldUtility:CreateButton({
	Text = "Reset All World Visuals",
	Danger = true,
	Callback = function()
		WorldState.CustomTimeEnabled = false
		WorldState.CustomAmbienceEnabled = false
		WorldState.BrightnessEnabled = false
		WorldState.ExposureEnabled = false
		WorldState.Fullbright = false
		WorldState.AtmosphereEnabled = false
		WorldState.NoFog = false
		WorldState.FogEnabled = false
		WorldState.ColorCorrectionEnabled = false
		WorldState.BloomEnabled = false
		WorldState.SunRaysEnabled = false
		WorldState.BlurEnabled = false
		WorldState.SkyboxEnabled = false
		WorldState.WeatherEnabled = false
		WorldState.CloudsEnabled = false
		RefreshWorld()
		MemoryUI:Notify({ Title = "World", Content = "Restored original Lighting & World visuals.", Duration = 2.5 })
	end,
})
end)()

local CardCamera = ViewTab:CreateCard({
	Title = "Camera View",
	Side = "left",
	Icon = MemoryAssets.Icons.eye or "",
	SubTab = "Camera",
})
CardCamera:CreateSlider({
	Name = "Field of View",
	Min = 60,
	Max = 120,
	Default = 70,
	Decimals = 0,
	Callback = function(v)
		WorldState.FieldOfView = v
		RefreshWorld()
	end,
})
CardCamera:CreateSlider({
	Name = "Max Zoom Distance",
	Min = 10,
	Max = 1000,
	Default = 128,
	Decimals = 0,
	Callback = function(v)
		lp.CameraMaxZoomDistance = v
	end,
})
CardCamera:CreateSlider({
	Name = "Min Zoom Distance",
	Min = 0.5,
	Max = 50,
	Default = 0.5,
	Decimals = 1,
	Callback = function(v)
		lp.CameraMinZoomDistance = v
	end,
})

local CamOffsetX = 0
local CamOffsetY = 0
local CamOffsetZ = 0
local function UpdateCamOffset()
	local char = lp.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.CameraOffset = Vector3.new(CamOffsetX, CamOffsetY, CamOffsetZ)
	end
end
NVL_Connect(lp.CharacterAdded, function(c)
	task.wait(0.2)
	UpdateCamOffset()
end)

local CardViewmodel = ViewTab:CreateCard({
	Title = "Camera Offset",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Camera",
})
CardViewmodel:CreateSlider({
	Name = "Offset X (Shoulder)",
	Min = -10,
	Max = 10,
	Default = 0,
	Decimals = 1,
	Callback = function(v)
		CamOffsetX = v
		UpdateCamOffset()
	end,
})
CardViewmodel:CreateSlider({
	Name = "Offset Y (Height)",
	Min = -10,
	Max = 10,
	Default = 0,
	Decimals = 1,
	Callback = function(v)
		CamOffsetY = v
		UpdateCamOffset()
	end,
})
CardViewmodel:CreateSlider({
	Name = "Offset Z (Distance)",
	Min = -10,
	Max = 10,
	Default = 0,
	Decimals = 1,
	Callback = function(v)
		CamOffsetZ = v
		UpdateCamOffset()
	end,
})

-- ========================================================================
-- Exploits & Desync Engine (New Method - Non-Colliding Ghost, Aura & Textures)
-- ========================================================================
local DesyncState = {
	Enabled = false,
	Mode = "Freeze",
	CustomX = 0,
	CustomY = 0,
	CustomZ = 0,
	RandomAmount = 20,
	Visualize = true,
	VizColor = Color3.fromRGB(186, 145, 252),
	VizMaterial = "Neon",
	VizTransparency = 0.4,
	ShowIndicator = true,
	IndicatorColor = Color3.fromRGB(255, 255, 255),
	PulseEffect = false,
	AuraEffect = "None",
	AuraColor = Color3.fromRGB(186, 145, 252),
	AuraSize = 3,
	TextureStyle = "Clean Shaded",
}
getgenv().NVL_DesyncState = DesyncState

local GhostClone = nil
local GhostMarkerGui = nil
local GhostScreenIndicator = nil

local lastAuraEffect = nil
local lastAuraColor = nil
local lastAuraSize = nil
local lastTextureStyle = nil
local lastVizMaterial = nil
local lastVizColor = nil

local function RemoveGhostClone()
	if GhostClone and GhostClone.Parent then
		GhostClone:Destroy()
	end
	GhostClone = nil

	lastAuraEffect = nil
	lastAuraColor = nil
	lastAuraSize = nil
	lastTextureStyle = nil
	lastVizMaterial = nil
	lastVizColor = nil

	if GhostMarkerGui and GhostMarkerGui.Parent then
		GhostMarkerGui:Destroy()
	end
	GhostMarkerGui = nil

	if GhostScreenIndicator and GhostScreenIndicator.Parent then
		GhostScreenIndicator:Destroy()
	end
	GhostScreenIndicator = nil

	local stray = Workspace:FindFirstChild("NVL_GhostClone")
	while stray do
		stray:Destroy()
		stray = Workspace:FindFirstChild("NVL_GhostClone")
	end
end

local function GetDesyncMaterialEnum(matName)
	if matName == "Neon" then return Enum.Material.Neon
	elseif matName == "ForceField" then return Enum.Material.ForceField
	elseif matName == "Glass" then return Enum.Material.Glass
	elseif matName == "SmoothPlastic" then return Enum.Material.SmoothPlastic
	elseif matName == "Ghost" then return Enum.Material.ForceField
	elseif matName == "Wireframe" then return Enum.Material.ForceField
	elseif matName == "Holographic" then return Enum.Material.ForceField
	elseif matName == "Foil Gloss" then return Enum.Material.Foil
	end
	return Enum.Material.Neon
end

local function GetHumanMarkerAsset()
	local a = (MemoryAssets and MemoryAssets.Icons and MemoryAssets.Icons.human_marker) or ""
	if (not a or a == "") and getgenv().Assets and getgenv().Assets.Icons and getgenv().Assets.Icons.human_marker then
		a = getgenv().Assets.Icons.human_marker
	end
	if (not a or a == "") and getcustomasset and isfile and isfile("uisimbl/assets/icons/human_marker.png") then
		a = getcustomasset("uisimbl/assets/icons/human_marker.png")
	end
	return a
end

local function ApplyGhostAura(ghostHrp)
	if not ghostHrp then return end
	local att = ghostHrp:FindFirstChild("GhostAuraAttachment")
	if not att then
		att = Instance.new("Attachment")
		att.Name = "GhostAuraAttachment"
		att.Position = Vector3.zero
		att.Parent = ghostHrp
	end

	local emitter = att:FindFirstChild("AuraEmitter")
	if DesyncState.AuraEffect == "None" then
		if emitter then emitter:Destroy() end
		return
	end

	if not emitter then
		emitter = Instance.new("ParticleEmitter")
		emitter.Name = "AuraEmitter"
		emitter.Parent = att
	end

	local szMul = math.clamp(DesyncState.AuraSize / 3, 0.4, 3)
	local auraCol = DesyncState.AuraColor

	if DesyncState.AuraEffect == "Electric Sparks" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 35
		emitter.Lifetime = NumberRange.new(0.3, 0.7)
		emitter.Speed = NumberRange.new(4, 8)
		emitter.SpreadAngle = Vector2.new(180, 180)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Cosmic Stardust" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 0.9
		emitter.LightInfluence = 0
		emitter.Rate = 25
		emitter.Lifetime = NumberRange.new(1.0, 1.8)
		emitter.Speed = NumberRange.new(0.5, 2.5)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.5 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Dark Flame" then
		emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
		emitter.Color = ColorSequence.new({ColorSequenceKeypoint.new(0, auraCol), ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 30))})
		emitter.LightEmission = 0.7
		emitter.LightInfluence = 0
		emitter.Rate = 40
		emitter.Lifetime = NumberRange.new(0.5, 1.0)
		emitter.Speed = NumberRange.new(2, 5)
		emitter.SpreadAngle = Vector2.new(45, 45)
		emitter.Acceleration = Vector3.new(0, 6, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6 * szMul), NumberSequenceKeypoint.new(1, 1.8 * szMul)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Cyber Matrix" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 45
		emitter.Lifetime = NumberRange.new(0.4, 0.9)
		emitter.Speed = NumberRange.new(5, 10)
		emitter.SpreadAngle = Vector2.new(90, 90)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Angelic Halo" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 20
		emitter.Lifetime = NumberRange.new(0.8, 1.4)
		emitter.Speed = NumberRange.new(0.2, 0.8)
		emitter.SpreadAngle = Vector2.new(20, 20)
		emitter.Acceleration = Vector3.new(0, 3, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2 * szMul), NumberSequenceKeypoint.new(0.5, 0.8 * szMul), NumberSequenceKeypoint.new(1, 0)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Pulsing Ring" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 18
		emitter.Lifetime = NumberRange.new(0.6, 1.2)
		emitter.Speed = NumberRange.new(3, 7)
		emitter.SpreadAngle = Vector2.new(180, 0)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3 * szMul), NumberSequenceKeypoint.new(1, 2.0 * szMul)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	elseif DesyncState.AuraEffect == "Vortex Singularity" then
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.Color = ColorSequence.new(auraCol)
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.Rate = 50
		emitter.Lifetime = NumberRange.new(0.4, 0.8)
		emitter.Speed = NumberRange.new(-5, -2)
		emitter.SpreadAngle = Vector2.new(360, 360)
		emitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 1.2 * szMul), NumberSequenceKeypoint.new(1, 0.1)})
		emitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.8)})
	end
end

local function ApplyGhostTextures(ghostModel)
	if not ghostModel then return end
	local style = DesyncState.TextureStyle
	local col = DesyncState.VizColor
	local matEnum = GetDesyncMaterialEnum(DesyncState.VizMaterial)

	for _, item in ipairs(ghostModel:GetDescendants()) do
		if item:IsA("BasePart") then
			item.Color = col
			if style == "Chrome" then
				item.Material = Enum.Material.Metal
				item.Reflectance = 0.85
			elseif style == "Carbon Grid" or style == "Grid Matrix" then
				item.Material = Enum.Material.DiamondPlate
				item.Reflectance = 0.25
			elseif style == "Hologram Scanlines" then
				item.Material = Enum.Material.ForceField
				item.Reflectance = 0.5
			elseif style == "Galaxy Nebula" then
				item.Material = Enum.Material.Glass
				item.Reflectance = 0.9
			elseif style == "Cyber Pulse" then
				item.Material = Enum.Material.Neon
				item.Reflectance = 0.4
			elseif style == "Quantum Grid" then
				item.Material = Enum.Material.DiamondPlate
				item.Reflectance = 0.6
			elseif style == "Original Outfit" then
				item.Material = Enum.Material.SmoothPlastic
				item.Reflectance = 0
			else -- "Clean Shaded"
				item.Material = matEnum
				item.Reflectance = 0
			end
		elseif item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
			if style ~= "Original Outfit" then
				item:Destroy()
			end
		end
	end
end

local function UpdateGhostClone(cframePos)
	local char = lp.Character
	if not char or not char:FindFirstChild("HumanoidRootPart") then
		RemoveGhostClone()
		return
	end

	local localHrp = char.HumanoidRootPart

	if not GhostClone or not GhostClone.Parent then
		local stray = Workspace:FindFirstChild("NVL_GhostClone")
		while stray do
			stray:Destroy()
			stray = Workspace:FindFirstChild("NVL_GhostClone")
		end

		char.Archivable = true
		GhostClone = char:Clone()
		char.Archivable = false
		GhostClone.Name = "NVL_GhostClone"

		local matEnum = GetDesyncMaterialEnum(DesyncState.VizMaterial)
		local isWireframe = (DesyncState.VizMaterial == "Wireframe")
		local isGhost = (DesyncState.VizMaterial == "Ghost")

		-- 100% Intangible Ghost Setup: Destroy Humanoid, joints, and physics hulls completely!
		for _, item in ipairs(GhostClone:GetDescendants()) do
			if item:IsA("Humanoid") or item:IsA("Script") or item:IsA("LocalScript") or item:IsA("Sound") or item:IsA("TouchTransmitter") or item:IsA("JointInstance") or item:IsA("WeldConstraint") then
				item:Destroy()
			elseif item:IsA("Decal") and DesyncState.TextureStyle ~= "Original Outfit" then
				item:Destroy()
			elseif item:IsA("BasePart") then
				item.CanCollide = false
				item.CanTouch = false
				item.CanQuery = false
				item.Massless = true
				item.Anchored = true -- Anchor ALL parts to eliminate physics collision & pushing completely
				item.CastShadow = false
				pcall(function() item.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0, 0, 0, 0) end)
				item.Transparency = isWireframe and 1 or (isGhost and 0.8 or DesyncState.VizTransparency)
				item.Material = matEnum
				item.Color = DesyncState.VizColor
			end
		end

		GhostClone.DescendantAdded:Connect(function(item)
			if item:IsA("BasePart") then
				item.CanCollide = false
				item.CanTouch = false
				item.CanQuery = false
				item.Massless = true
				item.Anchored = true
				pcall(function() item.CustomPhysicalProperties = PhysicalProperties.new(0.001, 0, 0, 0, 0) end)
			elseif item:IsA("JointInstance") or item:IsA("WeldConstraint") or item:IsA("Humanoid") or item:IsA("TouchTransmitter") then
				pcall(function() item:Destroy() end)
			end
		end)

		local ghostHrp = GhostClone:FindFirstChild("HumanoidRootPart")

		local hl = Instance.new("Highlight")
		hl.Name = "GhostHL"
		hl.FillColor = DesyncState.VizColor
		hl.FillTransparency = isWireframe and 1 or 0.6
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.OutlineTransparency = 0.1
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Parent = GhostClone

		-- Sharp Vector Human Marker Indicator (3D BillboardGui)
		if ghostHrp then
			local bbg = Instance.new("BillboardGui")
			bbg.Name = "GhostMarker"
			bbg.Adornee = ghostHrp
			bbg.Size = UDim2.new(0, 80, 0, 52)
			bbg.StudsOffset = Vector3.new(0, 3.8, 0)
			bbg.AlwaysOnTop = true
			bbg.LightInfluence = 0
			bbg.ClipsDescendants = false
			bbg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			bbg.Enabled = DesyncState.ShowIndicator
			bbg.Parent = ghostHrp

			local humanIcon = Instance.new("ImageLabel")
			humanIcon.Name = "HumanIcon"
			humanIcon.Size = UDim2.new(0, 24, 0, 24)
			humanIcon.Position = UDim2.new(0.5, -12, 0, 0)
			humanIcon.BackgroundTransparency = 1
			humanIcon.Image = GetHumanMarkerAsset()
			humanIcon.ImageColor3 = DesyncState.IndicatorColor
			humanIcon.ScaleType = Enum.ScaleType.Fit
			humanIcon.ZIndex = 20
			humanIcon.Parent = bbg

			local titleLbl = Instance.new("TextLabel")
			titleLbl.Name = "TitleLabel"
			titleLbl.Size = UDim2.new(1, 0, 0, 14)
			titleLbl.Position = UDim2.new(0, 0, 0, 24)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.Text = "DESYNC"
			titleLbl.TextSize = 10
			titleLbl.TextColor3 = DesyncState.IndicatorColor
			titleLbl.TextStrokeTransparency = 0
			titleLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			titleLbl.ZIndex = 20
			titleLbl.Parent = bbg

			local distLbl = Instance.new("TextLabel")
			distLbl.Name = "DistLabel"
			distLbl.Size = UDim2.new(1, 0, 0, 12)
			distLbl.Position = UDim2.new(0, 0, 0, 38)
			distLbl.BackgroundTransparency = 1
			distLbl.Font = Enum.Font.GothamMedium
			distLbl.TextSize = 9
			distLbl.TextColor3 = DesyncState.VizColor
			distLbl.TextStrokeTransparency = 0
			distLbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
			distLbl.Text = "[0.0m]"
			distLbl.ZIndex = 20
			distLbl.Parent = bbg

			GhostMarkerGui = bbg

			-- Apply Aura
			ApplyGhostAura(ghostHrp)
		end

		ApplyGhostTextures(GhostClone)
		GhostClone.Parent = Workspace
	end

	-- Reactive Aura & Texture update on parameter change
	local ghostHrp = GhostClone:FindFirstChild("HumanoidRootPart")
	if ghostHrp then
		if DesyncState.AuraEffect ~= lastAuraEffect or DesyncState.AuraColor ~= lastAuraColor or DesyncState.AuraSize ~= lastAuraSize then
			lastAuraEffect = DesyncState.AuraEffect
			lastAuraColor = DesyncState.AuraColor
			lastAuraSize = DesyncState.AuraSize
			ApplyGhostAura(ghostHrp)
		end
	end

	if DesyncState.TextureStyle ~= lastTextureStyle or DesyncState.VizMaterial ~= lastVizMaterial or DesyncState.VizColor ~= lastVizColor then
		lastTextureStyle = DesyncState.TextureStyle
		lastVizMaterial = DesyncState.VizMaterial
		lastVizColor = DesyncState.VizColor
		ApplyGhostTextures(GhostClone)
	end

	-- Live property synchronization & pulse animation
	local isWireframe = (DesyncState.VizMaterial == "Wireframe")
	local isGhost = (DesyncState.VizMaterial == "Ghost")

	local effectiveTrans = isWireframe and 1 or (isGhost and 0.8 or DesyncState.VizTransparency)
	if DesyncState.PulseEffect then
		local pulseOffset = (math.sin(tick() * 4) + 1) * 0.15
		effectiveTrans = math.clamp(effectiveTrans + pulseOffset, 0, 0.95)
	end

	-- Continuously enforce non-collision and visual parameters
	for _, item in ipairs(GhostClone:GetDescendants()) do
		if item:IsA("BasePart") then
			if item.CanCollide ~= false then item.CanCollide = false end
			if item.CanTouch ~= false then item.CanTouch = false end
			if item.CanQuery ~= false then item.CanQuery = false end
			if item.Color ~= DesyncState.VizColor then item.Color = DesyncState.VizColor end
			if item.Transparency ~= effectiveTrans then item.Transparency = effectiveTrans end
		elseif item:IsA("Highlight") then
			if item.FillColor ~= DesyncState.VizColor then item.FillColor = DesyncState.VizColor end
			item.FillTransparency = isWireframe and 1 or math.clamp(effectiveTrans + 0.1, 0, 0.95)
			item.OutlineColor = DesyncState.IndicatorColor
		end
	end

	-- Update 3D Marker
	if GhostMarkerGui and GhostMarkerGui.Parent then
		GhostMarkerGui.Enabled = DesyncState.ShowIndicator
		local icon = GhostMarkerGui:FindFirstChild("HumanIcon")
		if icon then
			icon.ImageColor3 = DesyncState.IndicatorColor
			if icon.Image == "" then icon.Image = GetHumanMarkerAsset() end
		end
		local title = GhostMarkerGui:FindFirstChild("TitleLabel")
		if title then title.TextColor3 = DesyncState.IndicatorColor end
		local dist = GhostMarkerGui:FindFirstChild("DistLabel")
		if dist then
			dist.TextColor3 = DesyncState.VizColor
			local distStuds = (localHrp.Position - cframePos.Position).Magnitude
			dist.Text = string.format("[%.1fm]", distStuds)
		end
	end

	-- Off-screen directional indicator
	if DesyncState.ShowIndicator and Camera then
		local screenPos, onScreen = Camera:WorldToViewportPoint(cframePos.Position)
		if not onScreen then
			if not GhostScreenIndicator or not GhostScreenIndicator.Parent then
				local gui = Instance.new("ScreenGui")
				gui.Name = "NVL_DesyncScreenIndicator"
				gui.ResetOnSpawn = false
				gui.DisplayOrder = 90
				gui.Parent = CoreGui

				local arrowFrame = Instance.new("Frame")
				arrowFrame.Name = "Pointer"
				arrowFrame.Size = UDim2.new(0, 36, 0, 36)
				arrowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
				arrowFrame.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
				arrowFrame.BorderSizePixel = 0
				arrowFrame.Parent = gui

				Instance.new("UICorner", { CornerRadius = UDim.new(0, 8), Parent = arrowFrame })
				local stroke = Instance.new("UIStroke")
				stroke.Name = "Stroke"
				stroke.Color = DesyncState.VizColor
				stroke.Thickness = 1.5
				stroke.Parent = arrowFrame

				local icon = Instance.new("ImageLabel")
				icon.Name = "Icon"
				icon.Size = UDim2.new(0, 20, 0, 20)
				icon.Position = UDim2.new(0.5, -10, 0.5, -10)
				icon.BackgroundTransparency = 1
				icon.Image = GetHumanMarkerAsset()
				icon.ImageColor3 = DesyncState.IndicatorColor
				icon.ScaleType = Enum.ScaleType.Fit
				icon.Parent = arrowFrame

				GhostScreenIndicator = gui
			end

			local pointer = GhostScreenIndicator:FindFirstChild("Pointer")
			if pointer then
				pointer.Visible = true
				local stroke = pointer:FindFirstChild("Stroke")
				if stroke then stroke.Color = DesyncState.VizColor end
				local icon = pointer:FindFirstChild("Icon")
				if icon then icon.ImageColor3 = DesyncState.IndicatorColor end

				local vpSize = Camera.ViewportSize
				local center = Vector2.new(vpSize.X / 2, vpSize.Y / 2)
				local dir = Vector2.new(screenPos.X - center.X, screenPos.Y - center.Y)
				if screenPos.Z < 0 then
					dir = -dir
				end
				local unitDir = dir.Magnitude > 0 and dir.Unit or Vector2.new(0, 1)
				local edgeMargin = 50
				local clampedX = math.clamp(center.X + unitDir.X * (center.X - edgeMargin), edgeMargin, vpSize.X - edgeMargin)
				local clampedY = math.clamp(center.Y + unitDir.Y * (center.Y - edgeMargin), edgeMargin, vpSize.Y - edgeMargin)
				pointer.Position = UDim2.new(0, clampedX, 0, clampedY)
			end
		else
			if GhostScreenIndicator and GhostScreenIndicator:FindFirstChild("Pointer") then
				GhostScreenIndicator.Pointer.Visible = false
			end
		end
	else
		if GhostScreenIndicator and GhostScreenIndicator:FindFirstChild("Pointer") then
			GhostScreenIndicator.Pointer.Visible = false
		end
	end

	GhostClone:PivotTo(cframePos)
end

local frozenDesyncCFrame = nil
local lastFreezeParams = nil

NVL_Connect(lp.CharacterAdded, function()
	RemoveGhostClone()
	frozenDesyncCFrame = nil
	lastFreezeParams = nil
end)

NVL_Connect(RunService.Heartbeat, function()
	if not DesyncState.Enabled then
		RemoveGhostClone()
		frozenDesyncCFrame = nil
		lastFreezeParams = nil
		return
	end

	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local desyncCF
	if DesyncState.Mode == "Freeze" then
		local curParams = string.format("%.2f,%.2f,%.2f", DesyncState.CustomX, DesyncState.CustomY, DesyncState.CustomZ)
		if not frozenDesyncCFrame or curParams ~= lastFreezeParams then
			lastFreezeParams = curParams
			frozenDesyncCFrame = hrp.CFrame + Vector3.new(DesyncState.CustomX, DesyncState.CustomY, DesyncState.CustomZ)
		end
		desyncCF = frozenDesyncCFrame
	else
		frozenDesyncCFrame = nil
		lastFreezeParams = nil
		local offset = Vector3.zero
		if DesyncState.Mode == "Jitter" then
			local tickSign = (math.floor(tick() * 15) % 2 == 0) and 1 or -1
			offset = Vector3.new(tickSign * DesyncState.RandomAmount, 0, -tickSign * DesyncState.RandomAmount)
		elseif DesyncState.Mode == "Custom" then
			offset = Vector3.new(DesyncState.CustomX, DesyncState.CustomY, DesyncState.CustomZ)
		elseif DesyncState.Mode == "Underground" then
			offset = Vector3.new(0, -12, 0)
		elseif DesyncState.Mode == "Void" then
			offset = Vector3.new(math.random(-5000, 5000), -500, math.random(-5000, 5000))
		elseif DesyncState.Mode == "Random" then
			offset = Vector3.new(math.random(-DesyncState.RandomAmount, DesyncState.RandomAmount), 0, math.random(-DesyncState.RandomAmount, DesyncState.RandomAmount))
		elseif DesyncState.Mode == "Safe Shoot" then
			offset = Vector3.new(math.random(-3, 3), -5, math.random(-3, 3))
		elseif DesyncState.Mode == "Orbital Spin" then
			local t = tick() * 6
			offset = Vector3.new(math.cos(t) * 12, 0, math.sin(t) * 12)
		elseif DesyncState.Mode == "Invert Centroid" then
			offset = -hrp.CFrame.LookVector * 16
		end
		desyncCF = hrp.CFrame + offset
	end

	-- Ultra-slow micro-spin to prevent Roblox network/physics sleeping when AFK during any Desync
	pcall(function()
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(0.08), 0)
	end)

	if DesyncState.Visualize then
		UpdateGhostClone(desyncCF)
	else
		RemoveGhostClone()
	end
end)

-- ========================================================================
-- Fake Lag Engine (Packet Choking & Network Throttling)
-- ========================================================================
local FakeLagState = {
	Enabled = false,
	ChokeTicks = 12,
	Mode = "Static", -- 7 modes: Static, Pulse, Random, Step Jitter, Fluctuate, Adaptive Peek, Velocity Choke
	Visualize = false,
}

local fakeLagTickCount = 0
NVL_Connect(RunService.Heartbeat, function()
	if not FakeLagState.Enabled then return end
	local char = lp.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	fakeLagTickCount = fakeLagTickCount + 1
	local limit = FakeLagState.ChokeTicks
	local mode = FakeLagState.Mode or "Static"

	if mode == "Random" then
		limit = math.random(3, FakeLagState.ChokeTicks)
	elseif mode == "Pulse" then
		limit = (fakeLagTickCount % 2 == 0) and 2 or FakeLagState.ChokeTicks
	elseif mode == "Step Jitter" then
		limit = ((math.floor(tick() * 10)) % FakeLagState.ChokeTicks) + 1
	elseif mode == "Fluctuate" then
		limit = math.floor(math.abs(math.sin(os.clock() * 4)) * math.max(FakeLagState.ChokeTicks - 2, 1)) + 2
	elseif mode == "Adaptive Peek" then
		local hum = char:FindFirstChildOfClass("Humanoid")
		limit = (hum and hum.MoveDirection.Magnitude > 0) and 2 or FakeLagState.ChokeTicks
	elseif mode == "Velocity Choke" then
		local spd = hrp.AssemblyLinearVelocity.Magnitude
		limit = math.clamp(math.floor((spd / 24) * FakeLagState.ChokeTicks), 2, FakeLagState.ChokeTicks)
	else -- "Static"
		limit = FakeLagState.ChokeTicks
	end

	if fakeLagTickCount >= limit then
		fakeLagTickCount = 0
		if sethiddenproperty then
			pcall(function() sethiddenproperty(Workspace, "InterpolationThrottling", Enum.InterpolationThrottlingMode.Default) end)
		end
	else
		if sethiddenproperty then
			pcall(function() sethiddenproperty(Workspace, "InterpolationThrottling", Enum.InterpolationThrottlingMode.Disabled) end)
		end
	end
end)

-- ========================================================================
-- Server Manager Engine (Safe Rejoin & Server Hop - Zero Teleport Crash)
-- ========================================================================
local HttpService = cloneref and cloneref(game:GetService("HttpService")) or game:GetService("HttpService")

local function RejoinServer()
	MemoryUI:Notify({ Title = "Server", Content = "Rejoining current server...", Duration = 3 })
	task.spawn(function()
		task.wait(0.15)
		local ts = game:GetService("TeleportService")
		local realPlr = game:GetService("Players").LocalPlayer
		if not ts or not realPlr then return end
		local ok = pcall(function()
			if #Players:GetPlayers() <= 1 or not game.JobId or game.JobId == "" then
				ts:Teleport(game.PlaceId, realPlr)
			else
				ts:TeleportToPlaceInstance(game.PlaceId, game.JobId, realPlr)
			end
		end)
		if not ok then
			pcall(function() ts:Teleport(game.PlaceId, realPlr) end)
		end
	end)
end

local function ServerHop()
	MemoryUI:Notify({ Title = "Server Hop", Content = "Searching for active public server...", Duration = 3 })
	task.spawn(function()
		local ts = game:GetService("TeleportService")
		local realPlr = game:GetService("Players").LocalPlayer
		local ok, res = pcall(function()
			local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
			local body = game:HttpGet(url)
			return HttpService:JSONDecode(body)
		end)
		if ok and res and res.data then
			for _, srv in ipairs(res.data) do
				if srv.id ~= game.JobId and srv.playing and srv.maxPlayers and srv.playing < srv.maxPlayers then
					MemoryUI:Notify({ Title = "Server Hop", Content = "Teleporting to server " .. tostring(srv.id):sub(1, 8) .. "...", Duration = 3 })
					pcall(function() ts:TeleportToPlaceInstance(game.PlaceId, srv.id, realPlr) end)
					return
				end
			end
		end
		MemoryUI:Notify({ Title = "Server Hop", Content = "No active alternative server found, reconnecting...", Duration = 3 })
		pcall(function() ts:Teleport(game.PlaceId, realPlr) end)
	end)
end

-- ========================================================================
-- Populate Exploits Tab (SubTabs: Desync, Fake Lag, Server)
-- ========================================================================
local CardDesync = ExploitsTab:CreateCard({
	Title = "Desync Anti-Aim",
	Side = "left",
	Icon = MemoryAssets.Icons.pencil or "",
	SubTab = "Desync",
})
CardDesync:CreateToggle({
	Name = "Enable Desync",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.H,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		DesyncState.Enabled = v
		if not v then RemoveGhostClone() end
	end,
})
CardDesync:CreateDropdown({
	Name = "Desync Mode",
	Options = { "Freeze", "Jitter", "Custom", "Underground", "Void", "Random", "Safe Shoot", "Orbital Spin", "Invert Centroid" },
	Default = "Freeze",
	Callback = function(opt)
		DesyncState.Mode = opt
	end,
})
CardDesync:CreateSlider({
	Name = "Custom X",
	Min = -500,
	Max = 500,
	Default = 0,
	Decimals = 0,
	Callback = function(v)
		DesyncState.CustomX = v
	end,
})
CardDesync:CreateSlider({
	Name = "Custom Y",
	Min = -500,
	Max = 500,
	Default = 0,
	Decimals = 0,
	Callback = function(v)
		DesyncState.CustomY = v
	end,
})
CardDesync:CreateSlider({
	Name = "Custom Z",
	Min = -500,
	Max = 500,
	Default = 0,
	Decimals = 0,
	Callback = function(v)
		DesyncState.CustomZ = v
	end,
})
CardDesync:CreateSlider({
	Name = "Random Amount",
	Min = 1,
	Max = 100,
	Default = 20,
	Decimals = 0,
	Callback = function(v)
		DesyncState.RandomAmount = v
	end,
})
CardDesync:CreateButton({
	Name = "Re-Freeze Current Position",
	Callback = function()
		local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
		if hrp then
			frozenDesyncCFrame = hrp.CFrame + Vector3.new(DesyncState.CustomX, DesyncState.CustomY, DesyncState.CustomZ)
			pcall(function()
				Window:SendNotification({
					Title = "Desync Anti-Aim",
					Description = "Freeze coordinates updated to current position.",
					Duration = 2,
				})
			end)
		end
	end,
})

local CardDesyncViz = ExploitsTab:CreateCard({
	Title = "Desync Visualizer",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Desync",
})
CardDesyncViz:CreateToggle({
	Name = "Visualize Desync",
	Default = true,
	ColorBadge = true,
	ColorValue = DesyncState.VizColor,
	Callback = function(v)
		DesyncState.Visualize = v
		if not v then RemoveGhostClone() end
	end,
	ColorCallback = function(c)
		DesyncState.VizColor = c
	end,
})
CardDesyncViz:CreateDropdown({
	Name = "Visualize Material",
	Options = { "Neon", "ForceField", "Glass", "Ghost", "Wireframe", "SmoothPlastic", "Holographic", "Foil Gloss" },
	Default = "Neon",
	Callback = function(opt)
		DesyncState.VizMaterial = opt
	end,
})
CardDesyncViz:CreateSlider({
	Name = "Ghost Transparency",
	Min = 0,
	Max = 1,
	Default = 0.4,
	Decimals = 2,
	Callback = function(v)
		DesyncState.VizTransparency = v
	end,
})
CardDesyncViz:CreateDropdown({
	Name = "Texture Style",
	Options = { "Clean Shaded", "Original Outfit", "Hologram Scanlines", "Grid Matrix", "Galaxy Nebula", "Chrome", "Cyber Pulse", "Quantum Grid" },
	Default = "Clean Shaded",
	Callback = function(opt)
		DesyncState.TextureStyle = opt
		if GhostClone then ApplyGhostTextures(GhostClone) end
	end,
})
CardDesyncViz:CreateDropdown({
	Name = "Aura Effect",
	Options = { "None", "Electric Sparks", "Cosmic Stardust", "Dark Flame", "Cyber Matrix", "Angelic Halo", "Pulsing Ring", "Vortex Singularity" },
	Default = "None",
	Callback = function(opt)
		DesyncState.AuraEffect = opt
		local ghostHrp = GhostClone and GhostClone:FindFirstChild("HumanoidRootPart")
		if ghostHrp then ApplyGhostAura(ghostHrp) end
	end,
})
CardDesyncViz:CreateToggle({
	Name = "Aura Color",
	Default = true,
	ColorBadge = true,
	ColorValue = DesyncState.AuraColor,
	Callback = function(v) end,
	ColorCallback = function(c)
		DesyncState.AuraColor = c
		local ghostHrp = GhostClone and GhostClone:FindFirstChild("HumanoidRootPart")
		if ghostHrp then ApplyGhostAura(ghostHrp) end
	end,
})
CardDesyncViz:CreateSlider({
	Name = "Aura Size",
	Min = 1,
	Max = 10,
	Default = 3,
	Decimals = 0,
	Callback = function(v)
		DesyncState.AuraSize = v
		local ghostHrp = GhostClone and GhostClone:FindFirstChild("HumanoidRootPart")
		if ghostHrp then ApplyGhostAura(ghostHrp) end
	end,
})
CardDesyncViz:CreateToggle({
	Name = "Human Marker Indicator",
	Default = true,
	ColorBadge = true,
	ColorValue = DesyncState.IndicatorColor,
	Callback = function(v)
		DesyncState.ShowIndicator = v
	end,
	ColorCallback = function(c)
		DesyncState.IndicatorColor = c
	end,
})
CardDesyncViz:CreateToggle({
	Name = "Pulse Animation",
	Default = false,
	Callback = function(v)
		DesyncState.PulseEffect = v
	end,
})

-- SubTab: Fake Lag
local CardFakeLag = ExploitsTab:CreateCard({
	Title = "Packet Choking",
	Side = "left",
	Icon = MemoryAssets.Icons.sliders or "",
	SubTab = "Fake Lag",
})
CardFakeLag:CreateToggle({
	Name = "Enable Fake Lag",
	Default = false,
	HasSettings = true,
	Keybind = Enum.KeyCode.Z,
	Mode = "Toggle",
	ShowInBinds = true,
	Callback = function(v)
		FakeLagState.Enabled = v
	end,
})
CardFakeLag:CreateSlider({
	Name = "Choke Ticks",
	Min = 1,
	Max = 20,
	Default = 12,
	Decimals = 0,
	Callback = function(v)
		FakeLagState.ChokeTicks = v
	end,
})
CardFakeLag:CreateDropdown({
	Name = "Lag Pattern",
	Options = { "Static", "Pulse", "Random", "Step Jitter", "Fluctuate", "Adaptive Peek", "Velocity Choke" },
	Default = "Static",
	Callback = function(opt)
		FakeLagState.Mode = opt
	end,
})

local CardFakeLagViz = ExploitsTab:CreateCard({
	Title = "Network Simulation",
	Side = "right",
	Icon = MemoryAssets.Icons.view_filled or "",
	SubTab = "Fake Lag",
})
CardFakeLagViz:CreateToggle({
	Name = "Visualize Choked Marker",
	Default = false,
	Callback = function(v)
		FakeLagState.Visualize = v
	end,
})

-- SubTab: Server
local CardServerActions = ExploitsTab:CreateCard({
	Title = "Server Operations",
	Side = "left",
	Icon = MemoryAssets.Icons.world_2_fill or "",
	SubTab = "Server",
})
CardServerActions:CreateButton({
	Text = "Rejoin Server",
	Callback = function()
		RejoinServer()
	end,
})
CardServerActions:CreateButton({
	Text = "Server Hop (Next Server)",
	Callback = function()
		ServerHop()
	end,
})
CardServerActions:CreateButton({
	Text = "Copy JobId",
	Callback = function()
		if setclipboard then
			setclipboard(tostring(game.JobId))
			MemoryUI:Notify({ Title = "Server", Content = "JobId copied to clipboard!", Duration = 2 })
		end
	end,
})
CardServerActions:CreateButton({
	Text = "Copy Join Script",
	Callback = function()
		if setclipboard then
			setclipboard('game:GetService("TeleportService"):TeleportToPlaceInstance(' .. tostring(game.PlaceId) .. ', "' .. tostring(game.JobId) .. '")')
			MemoryUI:Notify({ Title = "Server", Content = "Join script copied to clipboard!", Duration = 2 })
		end
	end,
})

local CardServerTelemetry = ExploitsTab:CreateCard({
	Title = "Server Telemetry",
	Side = "right",
	Icon = MemoryAssets.Icons.settings_bold or "",
	SubTab = "Server",
})
CardServerTelemetry:CreateToggle({
	Name = "Auto Rejoin on Kick",
	Default = false,
	Callback = function(v)
		print("[NVL-Win] Auto Rejoin on Kick:", v)
	end,
})

-- ========================================================================
-- External HUDs: Target Info HUD & Custom Dynamic Crosshair Overlay
-- ========================================================================
do
local TargetHUDState = {
	Enabled = false,
}
local CrosshairState = {
	Enabled = false,
	Style = "Neverlose",
	PositionMode = "Center", -- Center, Follow Mouse, Follow Target
	AnimMode = "None", -- None, Spin, Pulse Gap, Rainbow, Spin + Pulse, Recoil Kick, Heartbeat
	Color = Color3.fromRGB(186, 145, 252),
	Size = 10,
	Gap = 4,
	Thickness = 2,
	_recoilOffset = 0,
}

-- 1. Target Info HUD (Draggable Neverlose Card)
local TargetHUDFrame = nil
local TargetHUDScale = nil
local TargetHUDAvatar = nil
local TargetHUDName = nil
local TargetHUDInfo = nil
local TargetHUDHPFill = nil
local TargetHUDHPText = nil
local TargetHUDVisibleState = false

local function EnsureTargetHUD()
	if TargetHUDFrame and TargetHUDFrame.Parent then return end
	local parentGui = MemoryUI.ScreenGui or CoreGui:FindFirstChild("NVL_Memory_UI")
	if not parentGui then return end

	TargetHUDFrame = Instance.new("Frame")
	TargetHUDFrame.Name = "TargetHUDWindow"
	TargetHUDFrame.Size = UDim2.new(0, 230, 0, 68)
	TargetHUDFrame.Position = UDim2.new(0.5, -115, 0.72, 0)
	TargetHUDFrame.BackgroundColor3 = Color3.fromRGB(11, 11, 14)
	TargetHUDFrame.BorderSizePixel = 0
	TargetHUDFrame.Visible = false
	TargetHUDFrame.ZIndex = 75
	TargetHUDFrame.Parent = parentGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = TargetHUDFrame

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(28, 28, 36)
	stroke.Thickness = 1
	stroke.Parent = TargetHUDFrame

	TargetHUDScale = Instance.new("UIScale")
	TargetHUDScale.Scale = 0.94
	TargetHUDScale.Parent = TargetHUDFrame

	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, 0, 0, 2)
	topBar.BackgroundColor3 = Color3.fromRGB(186, 145, 252)
	topBar.BorderSizePixel = 0
	topBar.ZIndex = 76
	topBar.Parent = TargetHUDFrame

	TargetHUDAvatar = Instance.new("ImageLabel")
	TargetHUDAvatar.Size = UDim2.new(0, 44, 0, 44)
	TargetHUDAvatar.Position = UDim2.new(0, 10, 0, 13)
	TargetHUDAvatar.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
	TargetHUDAvatar.BorderSizePixel = 0
	TargetHUDAvatar.Image = ""
	TargetHUDAvatar.ZIndex = 76
	TargetHUDAvatar.Parent = TargetHUDFrame
	local avCorner = Instance.new("UICorner")
	avCorner.CornerRadius = UDim.new(0, 5)
	avCorner.Parent = TargetHUDAvatar

	TargetHUDName = Instance.new("TextLabel")
	TargetHUDName.Size = UDim2.new(1, -68, 0, 16)
	TargetHUDName.Position = UDim2.new(0, 62, 0, 12)
	TargetHUDName.BackgroundTransparency = 1
	TargetHUDName.Font = Enum.Font.GothamBold
	TargetHUDName.Text = "Target"
	TargetHUDName.TextColor3 = Color3.fromRGB(240, 240, 245)
	TargetHUDName.TextSize = 12
	TargetHUDName.TextXAlignment = Enum.TextXAlignment.Left
	TargetHUDName.TextTruncate = Enum.TextTruncate.AtEnd
	TargetHUDName.ZIndex = 76
	TargetHUDName.Parent = TargetHUDFrame

	TargetHUDInfo = Instance.new("TextLabel")
	TargetHUDInfo.Size = UDim2.new(1, -68, 0, 14)
	TargetHUDInfo.Position = UDim2.new(0, 62, 0, 28)
	TargetHUDInfo.BackgroundTransparency = 1
	TargetHUDInfo.Font = Enum.Font.GothamMedium
	TargetHUDInfo.Text = "0.0m | Resolver: ON"
	TargetHUDInfo.TextColor3 = Color3.fromRGB(150, 150, 165)
	TargetHUDInfo.TextSize = 10
	TargetHUDInfo.TextXAlignment = Enum.TextXAlignment.Left
	TargetHUDInfo.ZIndex = 76
	TargetHUDInfo.Parent = TargetHUDFrame

	local hpBg = Instance.new("Frame")
	hpBg.Size = UDim2.new(1, -110, 0, 6)
	hpBg.Position = UDim2.new(0, 62, 0, 48)
	hpBg.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
	hpBg.BorderSizePixel = 0
	hpBg.ZIndex = 76
	hpBg.Parent = TargetHUDFrame
	local hpBgC = Instance.new("UICorner")
	hpBgC.CornerRadius = UDim.new(1, 0)
	hpBgC.Parent = hpBg

	TargetHUDHPFill = Instance.new("Frame")
	TargetHUDHPFill.Size = UDim2.new(1, 0, 1, 0)
	TargetHUDHPFill.BackgroundColor3 = Color3.fromRGB(186, 145, 252)
	TargetHUDHPFill.BorderSizePixel = 0
	TargetHUDHPFill.ZIndex = 77
	TargetHUDHPFill.Parent = hpBg
	local hpFillC = Instance.new("UICorner")
	hpFillC.CornerRadius = UDim.new(1, 0)
	hpFillC.Parent = TargetHUDHPFill

	TargetHUDHPText = Instance.new("TextLabel")
	TargetHUDHPText.Size = UDim2.new(0, 40, 0, 14)
	TargetHUDHPText.Position = UDim2.new(1, -46, 0, 44)
	TargetHUDHPText.BackgroundTransparency = 1
	TargetHUDHPText.Font = Enum.Font.GothamBold
	TargetHUDHPText.Text = "100"
	TargetHUDHPText.TextColor3 = Color3.fromRGB(186, 145, 252)
	TargetHUDHPText.TextSize = 10
	TargetHUDHPText.TextXAlignment = Enum.TextXAlignment.Right
	TargetHUDHPText.ZIndex = 76
	TargetHUDHPText.Parent = TargetHUDFrame

	-- Draggable
	local dragging, dragStart, startPos
	TargetHUDFrame.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = inp.Position
			startPos = TargetHUDFrame.Position
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	NVL_Connect(UserInputService.InputChanged, function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local delta = inp.Position - dragStart
			TargetHUDFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
end

local lastTargetAvatarId = nil
task.spawn(function()
	while task.wait(0.1) do
		if not TargetHUDState.Enabled then
			if TargetHUDFrame and TargetHUDVisibleState then
				TargetHUDVisibleState = false
				TargetHUDFrame.Visible = false
			end
			continue
		end
		EnsureTargetHUD()
		if not TargetHUDFrame then continue end

		local tgt = CombatState.LockedPlayer or CurrentTarget
		if tgt then
			local isPlr = typeof(tgt) == "Instance" and tgt:IsA("Player")
			local char = isPlr and tgt.Character or tgt
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if char and hum and hum.Health > 0 and hrp then
				if not TargetHUDVisibleState then
					TargetHUDVisibleState = true
					TargetHUDFrame.Visible = true
					if TargetHUDScale then
						TargetHUDScale.Scale = 0.94
						TweenService:Create(TargetHUDScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
					end
				end
				TargetHUDName.Text = isPlr and (tgt.DisplayName .. " (@" .. tgt.Name .. ")") or char.Name
				local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				TargetHUDHPFill.Size = UDim2.new(hpPct, 0, 1, 0)
				TargetHUDHPFill.BackgroundColor3 = GetHealthColor(hpPct)
				TargetHUDHPText.Text = tostring(math.floor(hum.Health))

				local localHrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
				local dist = localHrp and (localHrp.Position - hrp.Position).Magnitude or 0
				TargetHUDInfo.Text = string.format("%.1fm | %s", dist, CombatState.Resolver and "Resolver: ON" or "Resolver: OFF")

				if isPlr and lastTargetAvatarId ~= tgt.UserId then
					lastTargetAvatarId = tgt.UserId
					task.spawn(function()
						local ok, thumb = pcall(function()
							return Players:GetUserThumbnailAsync(tgt.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
						end)
						if ok and thumb and TargetHUDAvatar then
							TargetHUDAvatar.Image = thumb
						end
					end)
				end
			else
				TargetHUDVisibleState = false
				TargetHUDFrame.Visible = false
			end
		else
			TargetHUDVisibleState = false
			TargetHUDFrame.Visible = false
		end
	end
end)

-- 2. Custom Dynamic Crosshair Overlay
local CrosshairGui = Instance.new("ScreenGui")
CrosshairGui.Name = "NVL_CrosshairHUD"
CrosshairGui.ResetOnSpawn = false
CrosshairGui.DisplayOrder = 95
CrosshairGui.IgnoreGuiInset = true
CrosshairGui.Parent = CoreGui

local CrosshairCenter = Instance.new("Frame")
CrosshairCenter.Name = "Center"
CrosshairCenter.Size = UDim2.new(0, 0, 0, 0)
CrosshairCenter.Position = UDim2.new(0.5, 0, 0.5, 0)
CrosshairCenter.BackgroundTransparency = 1
CrosshairCenter.Visible = false
CrosshairCenter.Parent = CrosshairGui

local chTop = Instance.new("Frame", CrosshairCenter)
local chBottom = Instance.new("Frame", CrosshairCenter)
local chLeft = Instance.new("Frame", CrosshairCenter)
local chRight = Instance.new("Frame", CrosshairCenter)
local chDot = Instance.new("Frame", CrosshairCenter)
Instance.new("UICorner", chDot).CornerRadius = UDim.new(1, 0)
local chRing = Instance.new("Frame", CrosshairCenter)
chRing.BackgroundTransparency = 1
Instance.new("UICorner", chRing).CornerRadius = UDim.new(1, 0)
local chRingStroke = Instance.new("UIStroke", chRing)

for _, f in ipairs({ chTop, chBottom, chLeft, chRight, chDot }) do
	f.BorderSizePixel = 0
end

local function RefreshCrosshair()
	CrosshairCenter.Visible = CrosshairState.Enabled
	if not CrosshairState.Enabled then return end

	local col = CrosshairState.Color
	local sz = CrosshairState.Size
	local gap = CrosshairState.Gap
	local th = CrosshairState.Thickness
	local style = CrosshairState.Style

	for _, f in ipairs({ chTop, chBottom, chLeft, chRight, chDot }) do
		f.BackgroundColor3 = col
		f.Visible = false
	end
	chRing.Visible = false
	chRingStroke.Color = col
	chRingStroke.Thickness = th

	if style ~= "Dynamic Spin" then
		CrosshairCenter.Rotation = 0
	end

	if style == "Dot" then
		chDot.Visible = true
		chDot.Size = UDim2.new(0, th * 2 + 2, 0, th * 2 + 2)
		chDot.Position = UDim2.new(0, -(th + 1), 0, -(th + 1))
	elseif style == "Circle" then
		chRing.Visible = true
		local d = (sz + gap) * 2
		chRing.Size = UDim2.new(0, d, 0, d)
		chRing.Position = UDim2.new(0, -d / 2, 0, -d / 2)
		chDot.Visible = true
		chDot.Size = UDim2.new(0, th + 1, 0, th + 1)
		chDot.Position = UDim2.new(0, -(th + 1) / 2, 0, -(th + 1) / 2)
	elseif style == "T-Cross" then
		chBottom.Visible = true; chLeft.Visible = true; chRight.Visible = true
		chBottom.Size = UDim2.new(0, th, 0, sz); chBottom.Position = UDim2.new(0, -th / 2, 0, gap)
		chLeft.Size = UDim2.new(0, sz, 0, th); chLeft.Position = UDim2.new(0, -(gap + sz), 0, -th / 2)
		chRight.Size = UDim2.new(0, sz, 0, th); chRight.Position = UDim2.new(0, gap, 0, -th / 2)
	elseif style == "Chevron" then
		chLeft.Visible = true; chRight.Visible = true; chDot.Visible = true
		chLeft.Rotation = -45; chRight.Rotation = 45
		chLeft.Size = UDim2.new(0, sz, 0, th); chLeft.Position = UDim2.new(0, -(sz * 0.7), 0, gap)
		chRight.Size = UDim2.new(0, sz, 0, th); chRight.Position = UDim2.new(0, 0, 0, gap)
		chDot.Size = UDim2.new(0, th + 1, 0, th + 1); chDot.Position = UDim2.new(0, -(th + 1) / 2, 0, -(th + 1) / 2)
	elseif style == "Neverlose" then
		chTop.Visible = true; chBottom.Visible = true; chLeft.Visible = true; chRight.Visible = true; chDot.Visible = true; chRing.Visible = true
		chLeft.Rotation = 0; chRight.Rotation = 0
		chTop.Size = UDim2.new(0, th, 0, sz); chTop.Position = UDim2.new(0, -th / 2, 0, -(gap + sz))
		chBottom.Size = UDim2.new(0, th, 0, sz); chBottom.Position = UDim2.new(0, -th / 2, 0, gap)
		chLeft.Size = UDim2.new(0, sz, 0, th); chLeft.Position = UDim2.new(0, -(gap + sz), 0, -th / 2)
		chRight.Size = UDim2.new(0, sz, 0, th); chRight.Position = UDim2.new(0, gap, 0, -th / 2)
		chDot.Size = UDim2.new(0, th + 2, 0, th + 2); chDot.Position = UDim2.new(0, -(th + 2) / 2, 0, -(th + 2) / 2)
		local d = (gap + sz * 0.6) * 2
		chRing.Size = UDim2.new(0, d, 0, d); chRing.Position = UDim2.new(0, -d / 2, 0, -d / 2)
		chRingStroke.Thickness = 1
	else -- "Cross" or "Dynamic Spin"
		chTop.Visible = true; chBottom.Visible = true; chLeft.Visible = true; chRight.Visible = true
		chLeft.Rotation = 0; chRight.Rotation = 0
		chTop.Size = UDim2.new(0, th, 0, sz); chTop.Position = UDim2.new(0, -th / 2, 0, -(gap + sz))
		chBottom.Size = UDim2.new(0, th, 0, sz); chBottom.Position = UDim2.new(0, -th / 2, 0, gap)
		chLeft.Size = UDim2.new(0, sz, 0, th); chLeft.Position = UDim2.new(0, -(gap + sz), 0, -th / 2)
		chRight.Size = UDim2.new(0, sz, 0, th); chRight.Position = UDim2.new(0, gap, 0, -th / 2)
	end
end

NVL_Connect(UserInputService.InputBegan, function(inp, gpe)
	if not gpe and CrosshairState.Enabled and inp.UserInputType == Enum.UserInputType.MouseButton1 then
		if CrosshairState.AnimMode == "Recoil Kick" then
			CrosshairState._recoilOffset = 8
		end
	end
end)

NVL_Connect(RunService.RenderStepped, function(dt)
	if not CrosshairState.Enabled then return end

	-- 1. Position Mode (Center / Follow Mouse / Follow Target)
	local posMode = CrosshairState.PositionMode or "Center"
	if posMode == "Follow Mouse" then
		local mp = UserInputService:GetMouseLocation()
		CrosshairCenter.Position = UDim2.new(0, mp.X, 0, mp.Y)
	elseif posMode == "Follow Target" then
		local placed = false
		local tgt = CombatState.LockedPlayer or CurrentTarget
		if tgt and Camera then
			local isPlr = typeof(tgt) == "Instance" and tgt:IsA("Player")
			local char = isPlr and tgt.Character or tgt
			local part = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
			if part then
				local sp, onS = Camera:WorldToViewportPoint(part.Position)
				if onS then
					CrosshairCenter.Position = UDim2.new(0, sp.X, 0, sp.Y)
					placed = true
				end
			end
		end
		if not placed then
			CrosshairCenter.Position = UDim2.new(0.5, 0, 0.5, 0)
		end
	else
		CrosshairCenter.Position = UDim2.new(0.5, 0, 0.5, 0)
	end

	-- 2. Animation Mode (7 modes)
	local anim = CrosshairState.AnimMode or "None"
	local t = os.clock()

	if anim == "Spin" or anim == "Spin + Pulse" or CrosshairState.Style == "Dynamic Spin" then
		CrosshairCenter.Rotation = (CrosshairCenter.Rotation + dt * 150) % 360
	else
		CrosshairCenter.Rotation = 0
	end

	if anim == "Rainbow" then
		local rCol = Color3.fromHSV((t * 0.35) % 1, 0.85, 1)
		for _, f in ipairs({ chTop, chBottom, chLeft, chRight, chDot }) do f.BackgroundColor3 = rCol end
		chRingStroke.Color = rCol
	end

	local dynGap = CrosshairState.Gap
	if anim == "Pulse Gap" or anim == "Spin + Pulse" then
		dynGap = CrosshairState.Gap + math.sin(t * 5) * 4
	elseif anim == "Heartbeat" then
		local beat = math.pow(math.abs(math.sin(t * 3.5)), 4)
		dynGap = CrosshairState.Gap + beat * 7
	elseif anim == "Recoil Kick" then
		CrosshairState._recoilOffset = math.max(0, CrosshairState._recoilOffset - dt * 28)
		dynGap = CrosshairState.Gap + CrosshairState._recoilOffset
	end

	if anim == "Pulse Gap" or anim == "Spin + Pulse" or anim == "Heartbeat" or anim == "Recoil Kick" then
		local sz, th = CrosshairState.Size, CrosshairState.Thickness
		chTop.Position = UDim2.new(0, -th / 2, 0, -(dynGap + sz))
		chBottom.Position = UDim2.new(0, -th / 2, 0, dynGap)
		chLeft.Position = UDim2.new(0, -(dynGap + sz), 0, -th / 2)
		chRight.Position = UDim2.new(0, dynGap, 0, -th / 2)
		if chRing.Visible then
			local d = (dynGap + sz * 0.6) * 2
			chRing.Size = UDim2.new(0, d, 0, d)
			chRing.Position = UDim2.new(0, -d / 2, 0, -d / 2)
		end
	end
end)

-- ========================================================================
-- Populate Config Tab (HUD Controls & Appearance)
-- ========================================================================
local HUDCard = ConfigTab:CreateCard({
	Title = "HUD Overlays & Menu Key",
	Side = "left",
	Icon = MemoryAssets.Icons.settings_bold or "",
})
HUDCard:CreateKeybind({
	Name = "Menu Toggle Key",
	Default = Enum.KeyCode.RightShift,
	Callback = function(newKey)
		if Window and Window.SetToggleKey then
			Window:SetToggleKey(newKey)
			MemoryUI:Notify({ Title = "Menu Keybind", Content = "Menu toggle key set to [" .. newKey.Name .. "]", Duration = 2 })
		end
	end,
})
HUDCard:CreateToggle({
	Name = "Live Watermark",
	Default = true,
	Callback = function(v)
		if Watermark and Watermark.SetVisible then
			Watermark.SetVisible(v)
		end
	end,
})
HUDCard:CreateToggle({
	Name = "Spectator Window",
	Default = true,
	Callback = function(v)
		if Spectators and Spectators.SetVisible then
			Spectators.SetVisible(v)
		end
	end,
})
HUDCard:CreateToggle({
	Name = "Keybinds HUD",
	Default = true,
	Callback = function(v)
		if Keybinds and Keybinds.SetVisible then
			Keybinds:SetVisible(v)
		end
	end,
})
HUDCard:CreateToggle({
	Name = "Show Key in Keybinds HUD",
	Default = true,
	Callback = function(v)
		if Keybinds and Keybinds.SetShowKeyName then
			Keybinds:SetShowKeyName(v)
		end
	end,
})
HUDCard:CreateToggle({
	Name = "Target Info HUD",
	Default = false,
	Callback = function(v)
		TargetHUDState.Enabled = v
	end,
})

local CrosshairCard = ConfigTab:CreateCard({
	Title = "Custom Crosshair Overlay",
	Side = "left",
	Icon = MemoryAssets.Icons.target_fill or "",
})
CrosshairCard:CreateToggle({
	Name = "Enable Crosshair",
	Default = false,
	ColorBadge = true,
	ColorValue = CrosshairState.Color,
	Callback = function(v)
		CrosshairState.Enabled = v
		RefreshCrosshair()
	end,
	ColorCallback = function(c)
		CrosshairState.Color = c
		RefreshCrosshair()
	end,
})
CrosshairCard:CreateDropdown({
	Name = "Crosshair Style",
	Options = { "Neverlose", "Cross", "Dot", "Circle", "Chevron", "T-Cross", "Dynamic Spin" },
	Default = "Neverlose",
	Callback = function(opt)
		CrosshairState.Style = opt
		RefreshCrosshair()
	end,
})
CrosshairCard:CreateDropdown({
	Name = "Crosshair Position",
	Options = { "Center", "Follow Mouse", "Follow Target" },
	Default = "Center",
	Callback = function(opt)
		CrosshairState.PositionMode = opt
	end,
})
CrosshairCard:CreateDropdown({
	Name = "Crosshair Animation",
	Options = { "None", "Spin", "Pulse Gap", "Rainbow", "Spin + Pulse", "Recoil Kick", "Heartbeat" },
	Default = "None",
	Callback = function(opt)
		CrosshairState.AnimMode = opt
		RefreshCrosshair()
	end,
})
CrosshairCard:CreateSlider({
	Name = "Crosshair Size",
	Min = 4,
	Max = 30,
	Default = 10,
	Decimals = 0,
	Callback = function(v)
		CrosshairState.Size = v
		RefreshCrosshair()
	end,
})
CrosshairCard:CreateSlider({
	Name = "Crosshair Gap",
	Min = 0,
	Max = 20,
	Default = 4,
	Decimals = 0,
	Callback = function(v)
		CrosshairState.Gap = v
		RefreshCrosshair()
	end,
})
CrosshairCard:CreateSlider({
	Name = "Crosshair Thickness",
	Min = 1,
	Max = 6,
	Default = 2,
	Decimals = 0,
	Callback = function(v)
		CrosshairState.Thickness = v
		RefreshCrosshair()
	end,
})

-- 3. Performance & Telemetry Mini-HUD
local PerfHUDState = { Enabled = false }
do
local PerfHUDFrame = nil
local PerfHUDFpsLbl, PerfHUDPingLbl, PerfHUDMemLbl

local function EnsurePerfHUD()
	if PerfHUDFrame and PerfHUDFrame.Parent then return end
	local parentGui = MemoryUI.ScreenGui or CoreGui:FindFirstChild("NVL_Memory_UI")
	if not parentGui then return end

	PerfHUDFrame = Instance.new("Frame")
	PerfHUDFrame.Name = "PerfHUDWindow"
	PerfHUDFrame.Size = UDim2.new(0, 195, 0, 56)
	PerfHUDFrame.Position = UDim2.new(0, 20, 0, 380)
	PerfHUDFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 13)
	PerfHUDFrame.BorderSizePixel = 0
	PerfHUDFrame.Visible = false
	PerfHUDFrame.ZIndex = 75
	PerfHUDFrame.Parent = parentGui
	Instance.new("UICorner", PerfHUDFrame).CornerRadius = UDim.new(0, 6)
	local st = Instance.new("UIStroke", PerfHUDFrame)
	st.Color = Color3.fromRGB(24, 26, 32)
	st.Thickness = 1

	local hdr = Instance.new("TextLabel", PerfHUDFrame)
	hdr.Size = UDim2.new(1, -16, 0, 20)
	hdr.Position = UDim2.new(0, 10, 0, 4)
	hdr.BackgroundTransparency = 1
	hdr.Font = Enum.Font.GothamBold
	hdr.Text = "TELEMETRY"
	hdr.TextColor3 = Color3.fromRGB(186, 145, 252)
	hdr.TextSize = 10
	hdr.TextXAlignment = Enum.TextXAlignment.Left
	hdr.ZIndex = 76

	local row = Instance.new("Frame", PerfHUDFrame)
	row.Size = UDim2.new(1, -20, 0, 22)
	row.Position = UDim2.new(0, 10, 0, 26)
	row.BackgroundTransparency = 1
	row.ZIndex = 76

	PerfHUDFpsLbl = Instance.new("TextLabel", row)
	PerfHUDFpsLbl.Size = UDim2.new(0.33, 0, 1, 0)
	PerfHUDFpsLbl.BackgroundTransparency = 1
	PerfHUDFpsLbl.Font = Enum.Font.GothamBold
	PerfHUDFpsLbl.Text = "60 FPS"
	PerfHUDFpsLbl.TextColor3 = Color3.fromRGB(141, 209, 130)
	PerfHUDFpsLbl.TextSize = 10.5
	PerfHUDFpsLbl.TextXAlignment = Enum.TextXAlignment.Left
	PerfHUDFpsLbl.ZIndex = 77

	PerfHUDPingLbl = Instance.new("TextLabel", row)
	PerfHUDPingLbl.Size = UDim2.new(0.33, 0, 1, 0)
	PerfHUDPingLbl.Position = UDim2.new(0.33, 0, 0, 0)
	PerfHUDPingLbl.BackgroundTransparency = 1
	PerfHUDPingLbl.Font = Enum.Font.GothamBold
	PerfHUDPingLbl.Text = "0 ms"
	PerfHUDPingLbl.TextColor3 = Color3.fromRGB(240, 240, 245)
	PerfHUDPingLbl.TextSize = 10.5
	PerfHUDPingLbl.ZIndex = 77

	PerfHUDMemLbl = Instance.new("TextLabel", row)
	PerfHUDMemLbl.Size = UDim2.new(0.34, 0, 1, 0)
	PerfHUDMemLbl.Position = UDim2.new(0.66, 0, 0, 0)
	PerfHUDMemLbl.BackgroundTransparency = 1
	PerfHUDMemLbl.Font = Enum.Font.GothamBold
	PerfHUDMemLbl.Text = "0 MB"
	PerfHUDMemLbl.TextColor3 = Color3.fromRGB(160, 165, 180)
	PerfHUDMemLbl.TextSize = 10.5
	PerfHUDMemLbl.TextXAlignment = Enum.TextXAlignment.Right
	PerfHUDMemLbl.ZIndex = 77

	local dragging, dragStart, startPos
	PerfHUDFrame.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true; dragStart = inp.Position; startPos = PerfHUDFrame.Position
			inp.Changed:Connect(function() if inp.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	NVL_Connect(UserInputService.InputChanged, function(inp)
		if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
			local d = inp.Position - dragStart
			PerfHUDFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

task.spawn(function()
	local StatsSvc = game:GetService("Stats")
	while task.wait(0.5) do
		if not PerfHUDState.Enabled then
			if PerfHUDFrame then PerfHUDFrame.Visible = false end
			continue
		end
		EnsurePerfHUD()
		if PerfHUDFrame then
			PerfHUDFrame.Visible = true
			local fps = math.floor(Workspace:GetRealPhysicsFPS())
			local ping = 0
			pcall(function() ping = math.floor(StatsSvc.Network.ServerStatsItem["Data Ping"]:GetValue()) end)
			local mem = math.floor(StatsSvc:GetTotalMemoryUsageMb())
			PerfHUDFpsLbl.Text = tostring(fps) .. " FPS"
			PerfHUDFpsLbl.TextColor3 = fps >= 50 and Color3.fromRGB(141, 209, 130) or Color3.fromRGB(236, 88, 92)
			PerfHUDPingLbl.Text = tostring(ping) .. " ms"
			PerfHUDMemLbl.Text = tostring(mem) .. " MB"
		end
	end
end)
end

-- 4. Screen Hitmarker Overlay
local HitmarkerState = { Enabled = false, Color = Color3.fromRGB(255, 255, 255) }
;(function()
local HitmarkerGui = Instance.new("ScreenGui")
HitmarkerGui.Name = "NVL_HitmarkerHUD"
HitmarkerGui.ResetOnSpawn = false
HitmarkerGui.DisplayOrder = 96
HitmarkerGui.IgnoreGuiInset = true
HitmarkerGui.Parent = CoreGui

local HitmarkerCenter = Instance.new("Frame", HitmarkerGui)
HitmarkerCenter.Size = UDim2.new(0, 0, 0, 0)
HitmarkerCenter.Position = UDim2.new(0.5, 0, 0.5, 0)
HitmarkerCenter.BackgroundTransparency = 1
HitmarkerCenter.Visible = false

local hmLines = {}
for i, angle in ipairs({ 45, -45 }) do
	local l1 = Instance.new("Frame", HitmarkerCenter)
	l1.Size = UDim2.new(0, 14, 0, 2)
	l1.Position = UDim2.new(0, -7, 0, -1)
	l1.Rotation = angle
	l1.BorderSizePixel = 0
	l1.BackgroundTransparency = 1
	table.insert(hmLines, l1)
end

local function FlashHitmarker()
	if not HitmarkerState.Enabled then return end
	HitmarkerCenter.Visible = true
	for _, l in ipairs(hmLines) do
		l.BackgroundColor3 = HitmarkerState.Color
		l.BackgroundTransparency = 0
		TweenService:Create(l, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
	end
end

NVL_Connect(UserInputService.InputBegan, function(inp, gpe)
	if not gpe and HitmarkerState.Enabled and inp.UserInputType == Enum.UserInputType.MouseButton1 then
		if CurrentTarget or CombatState.LockedPlayer then
			FlashHitmarker()
		end
	end
end)
end)()

do
local AppearanceCard = ConfigTab:CreateCard({
	Title = "UI Appearance & Effects",
	Side = "right",
	Icon = MemoryAssets.Icons.dots_2 or "",
})
local ThemePresets = {
	["Neverlose Purple"] = Color3.fromRGB(186, 145, 252),
	["Skeet Green"] = Color3.fromRGB(156, 224, 59),
	["Cyber Cyan"] = Color3.fromRGB(56, 217, 245),
	["Crimson Blood"] = Color3.fromRGB(245, 75, 94),
	["Golden Amber"] = Color3.fromRGB(255, 184, 48),
	["Sakura Pink"] = Color3.fromRGB(255, 126, 182),
	["Frost White"] = Color3.fromRGB(220, 228, 240),
}
AppearanceCard:CreateDropdown({
	Name = "UI Theme Preset",
	Options = { "Neverlose Purple", "Skeet Green", "Cyber Cyan", "Crimson Blood", "Golden Amber", "Sakura Pink", "Frost White" },
	Default = "Neverlose Purple",
	Callback = function(opt)
		local col = ThemePresets[opt]
		if col and Window and Window.SetAccentColor then
			Window:SetAccentColor(col)
			if Watermark and Watermark.SetAccentColor then Watermark.SetAccentColor(col) end
		end
	end,
})
AppearanceCard:CreateSlider({
	Name = "Menu Transparency",
	Min = 0,
	Max = 0.6,
	Default = 0,
	Decimals = 2,
	Callback = function(v)
		if Window and Window.SetMenuTransparency then
			Window:SetMenuTransparency(v)
		end
	end,
})
AppearanceCard:CreateToggle({
	Name = "Menu Snow Particles",
	Default = true,
	Callback = function(v)
		if Window and Window.SetParticlesEnabled then
			Window:SetParticlesEnabled(v)
		end
	end,
})
AppearanceCard:CreateToggle({
	Name = "UI Click Sounds",
	Default = false,
	Callback = function(v)
		if Window and Window.SetUISounds then
			Window:SetUISounds(v)
		end
	end,
})
AppearanceCard:CreateToggle({
	Name = "Keybind Toggle Sounds",
	Default = false,
	Callback = function(v)
		if Window and Window.SetKeybindSounds then
			Window:SetKeybindSounds(v)
		end
	end,
})
AppearanceCard:CreateToggle({
	Name = "Telemetry Mini-HUD",
	Default = false,
	Callback = function(v)
		PerfHUDState.Enabled = v
	end,
})
AppearanceCard:CreateToggle({
	Name = "Screen Hitmarker",
	Default = false,
	ColorBadge = true,
	ColorValue = HitmarkerState.Color,
	Callback = function(v)
		HitmarkerState.Enabled = v
	end,
	ColorCallback = function(c)
		HitmarkerState.Color = c
	end,
})
AppearanceCard:CreateToggle({
	Name = "Watermark Show FPS",
	Default = true,
	Callback = function(v)
		if Watermark and Watermark.SetShowFPS then Watermark.SetShowFPS(v) end
	end,
})
AppearanceCard:CreateToggle({
	Name = "Watermark Show Ping",
	Default = true,
	Callback = function(v)
		if Watermark and Watermark.SetShowPing then Watermark.SetShowPing(v) end
	end,
})
AppearanceCard:CreateToggle({
	Name = "Watermark Show Time",
	Default = true,
	Callback = function(v)
		if Watermark and Watermark.SetShowTime then Watermark.SetShowTime(v) end
	end,
})
end

;(function()
local ConfigCard = ConfigTab:CreateCard({
	Title = "Config Manager",
	Side = "right",
	Icon = MemoryAssets.Icons.gear or "",
})

local selectedConfig = "default"
local enteredConfigName = ""
local ConfigDropdown = nil

local function RefreshConfigs()
	local list = MemoryUI:GetConfigList()
	if ConfigDropdown and ConfigDropdown.SetOptions then
		ConfigDropdown.SetOptions(list)
	end
end

ConfigDropdown = ConfigCard:CreateDropdown({
	Name = "Select Config",
	Options = MemoryUI:GetConfigList(),
	Default = "default",
	Callback = function(cfg)
		selectedConfig = cfg
		print("[NVL-Win] Selected config:", cfg)
	end,
})

ConfigCard:CreateInput({
	Placeholder = "New config name...",
	Callback = function(txt)
		enteredConfigName = txt
	end,
})

-- 1. Save Button (Saves new or current config)
ConfigCard:CreateButton({
	Text = "Save",
	Callback = function()
		local targetName = (enteredConfigName ~= "" and enteredConfigName) or selectedConfig
		if MemoryUI:SaveConfig(targetName) then
			selectedConfig = targetName
			RefreshConfigs()
		end
	end,
})

-- 2. Delete Button (RED danger button)
ConfigCard:CreateButton({
	Text = "Delete",
	Danger = true,
	Red = true,
	Callback = function()
		if MemoryUI:DeleteConfig(selectedConfig) then
			selectedConfig = "default"
			RefreshConfigs()
		end
	end,
})

-- 3. Update Button (Overwrites currently selected config)
ConfigCard:CreateButton({
	Text = "Update",
	Callback = function()
		if MemoryUI:SaveConfig(selectedConfig) then
			MemoryUI:Notify({ Title = "Config", Content = "Updated config: " .. selectedConfig, Duration = 2 })
		end
	end,
})

-- 4. Set Autoload Button
ConfigCard:CreateButton({
	Text = "Set Autoload",
	Callback = function()
		MemoryUI:SetAutoload(selectedConfig)
	end,
})

-- 5. Load Button
ConfigCard:CreateButton({
	Text = "Load",
	Callback = function()
		MemoryUI:LoadConfig(selectedConfig)
	end,
})

-- Auto-Load Config if set
end)()
end
task.spawn(function()
	task.wait(0.5)
	local autoCfg = MemoryUI:GetAutoload()
	if autoCfg then
		print("[NVL-Win] Auto-loading config:", autoCfg)
		MemoryUI:LoadConfig(autoCfg)
	end
end)

print("[NVL-Win] Neverlose / Memory UI initialized with 100% precision!")

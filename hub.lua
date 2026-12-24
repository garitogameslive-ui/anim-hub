-- ============================================================================
-- ANIM HUB | hub.lua (Completo - R6 Modular + Fallback + Restore)
-- Suporte: Mobile, Tablet, PC e VR | made by giselecorreglian
-- ============================================================================

local args = ...
args = type(args) == "table" and args or {}

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local SoundService = game:GetService("SoundService")
local Workspace = workspace

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 15)
if not PlayerGui then return end

local HUB_NAME = "AnimHub_Main"
local MINI_NAME = "AnimHub_Mini"
local TOAST_NAME = "AnimHub_Toasts"
local CONFIG_FOLDER = "AnimHub"
local CONFIG_FILE = CONFIG_FOLDER .. "/config_v2.json"

local ICON_ASSET_ID = (type(args.iconAssetId) == "string" and args.iconAssetId ~= "")
	and args.iconAssetId
	or "rbxassetid://12434169015"
local DEVICE = tostring(args.device or "PC")
local AUTHOR = tostring(args.author or "giselecorreglian")
local fetchRaw = args.fetchRaw
local compileSource = args.compileSource

for _, name in ipairs({ HUB_NAME, MINI_NAME, TOAST_NAME }) do
	local old = PlayerGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end

local Config = {
	Defaults = {
		SpeedMult = 1.0,
		Freeze = false,
		WalkSpeedEnabled = false,
		WalkSpeed = 24,
		JumpPowerEnabled = false,
		JumpPower = 75,
		FOVEnabled = false,
		FOV = 80,
		Fullbright = false,
		ESPPlayers = false,
		ESPMaxDistance = 260,
		SoundAlert = true,
		UiScale = (DEVICE == "Mobile") and 0.86 or (DEVICE == "Tablet" and 0.94 or 1.0),
		UiTransparency = 0.04,
	},
	Values = {},
}
for k, v in pairs(Config.Defaults) do Config.Values[k] = v end

function Config.Load()
	pcall(function()
		if type(isfile) == "function" and type(readfile) == "function" and isfile(CONFIG_FILE) then
			local decoded = HttpService:JSONDecode(readfile(CONFIG_FILE))
			if type(decoded) == "table" then
				for k, def in pairs(Config.Defaults) do
					if decoded[k] ~= nil and type(decoded[k]) == type(def) then
						Config.Values[k] = decoded[k]
					end
				end
			end
		end
	end)
end

function Config.Save()
	pcall(function()
		if type(writefile) == "function" then
			if type(makefolder) == "function" and type(isfolder) == "function" and not isfolder(CONFIG_FOLDER) then
				makefolder(CONFIG_FOLDER)
			end
			writefile(CONFIG_FILE, HttpService:JSONEncode(Config.Values))
		end
	end)
end

function Config.Reset()
	for k, v in pairs(Config.Defaults) do Config.Values[k] = v end
	Config.Save()
end
Config.Load()

local State = {
	Destroyed = false,
	Connections = {},
	Modules = {},
	ActiveKey = nil,
	Clock = 0,
	ESP = {},
	SavedAnimateEnabled = nil,
	AnimateScript = nil,
	OriginalLighting = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		GlobalShadows = Lighting.GlobalShadows,
		ClockTime = Lighting.ClockTime,
	},
}

local function track(c)
	if c then table.insert(State.Connections, c) end
	return c
end

local function getRigAndJoints(char)
	if not char then return "Unknown", {} end
	local torso = char:FindFirstChild("Torso")
	local isR6 = torso ~= nil
	local joints = {}
	for _, d in ipairs(char:GetDescendants()) do
		if d:IsA("Motor6D") then
			joints[d.Name] = d
		end
	end
	return isR6 and "R6" or "R15", joints
end

local FALLBACK_STEPS = {
	["headbop.lua"] = function(t, j)
		local b = math.abs(math.sin(t))
		if j.Neck then j.Neck.Transform = CFrame.new(0, b * 0.08, 0) * CFrame.Angles(math.sin(t) * 0.28, math.cos(t * 0.5) * 0.14, 0) end
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -b * 0.14, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(0, 0, math.rad(-14 - b * 12)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(0, 0, math.rad(14 + b * 12)) end
	end,
	["tweenslop.lua"] = function(t, j)
		local s = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(s * 0.22, math.abs(math.cos(t)) * 0.25, 0) * CFrame.Angles(0, s * 0.45, s * 0.18) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(s * 0.2, -s * 0.35, -s * 0.22) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-45 + s * 40), 0, math.rad(-25)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-45 - s * 40), 0, math.rad(25)) end
	end,
	["dance.lua"] = function(t, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, math.abs(math.sin(t)) * 0.2, 0) * CFrame.Angles(0, math.sin(t * 0.5) * 0.35, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.sin(t) * 0.45, 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(-math.sin(t) * 0.45, 0, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-70 + math.cos(t) * 28), 0, math.rad(-18)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-70 - math.cos(t) * 28), 0, math.rad(18)) end
	end,
	["sugar_in_my_tongue.lua"] = function(t, j)
		local w = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(w * 0.14, -math.abs(w) * 0.12, 0) * CFrame.Angles(math.rad(6), w * 0.28, w * 0.12) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-8), -w * 0.25, math.rad(14) * w) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-105), math.rad(20), math.rad(28 + w * 18)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-25), 0, math.rad(-22 - w * 12)) end
	end,
	["passinho_do_jamal.lua"] = function(t, j)
		local k = math.sin(t)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(k * 0.28, -math.abs(k) * 0.22, 0) * CFrame.Angles(0, k * 0.5, -k * 0.15) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-38) * math.max(0, k), 0, math.rad(16)) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-38) * math.max(0, -k), 0, math.rad(-16)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-55), 0, math.rad(-35 + k * 25)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-30), 0, math.rad(35 - k * 25)) end
	end,
	["ela_peida_funk.lua"] = function(t, j)
		local p = math.abs(math.sin(t))
		local s = math.sin(t * 2)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -p * 0.34, 0) * CFrame.Angles(math.rad(14) * p, s * 0.32, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-25) * p, 0, math.rad(-22) * p) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-25) * p, 0, math.rad(22) * p) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-12) * p, s * 0.25, 0) end
	end,
	["sayori_morta.lua"] = function(_, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -0.35, 0) * CFrame.Angles(math.rad(18), 0, math.rad(-10)) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(26), math.rad(12), math.rad(-22)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-148), math.rad(18), math.rad(-24)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(12), 0, math.rad(-10)) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-16), 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(14), 0, 0) end
	end,
	["piggy_crouch.lua"] = function(_, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -0.95, 0.15) * CFrame.Angles(math.rad(12), 0, 0) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-10), 0, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-58), 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-58), 0, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-22), 0, math.rad(-12)) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-22), 0, math.rad(12)) end
	end,
	["minecraft_crouch.lua"] = function(_, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -0.78, 0.28) * CFrame.Angles(math.rad(28), 0, 0) end
		if j.Neck then j.Neck.Transform = CFrame.Angles(math.rad(-24), 0, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-42), 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-42), 0, 0) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(-18), 0, 0) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-18), 0, 0) end
	end,
	["funk_bounce.lua"] = function(t, j)
		local b = math.abs(math.sin(t))
		if j.RootJoint then j.RootJoint.Transform = CFrame.new(0, -b * 0.28, 0) * CFrame.Angles(0, math.sin(t * 0.5) * 0.2, 0) end
		if j.LeftHip then j.LeftHip.Transform = CFrame.Angles(math.rad(-32) * b, 0, 0) end
		if j.RightHip then j.RightHip.Transform = CFrame.Angles(math.rad(-32) * b, 0, 0) end
	end,
	["disco_spin.lua"] = function(t, j)
		if j.RootJoint then j.RootJoint.Transform = CFrame.Angles(0, t * 1.4, 0) end
		if j.RightShoulder then j.RightShoulder.Transform = CFrame.Angles(math.rad(-135), 0, math.rad(25)) end
		if j.LeftShoulder then j.LeftShoulder.Transform = CFrame.Angles(math.rad(35), 0, math.rad(-20)) end
	end,
}

local function setDefaultAnimateEnabled(enabled)
	local char = LocalPlayer.Character
	local animScript = char and char:FindFirstChild("Animate")
	if animScript and animScript:IsA("LocalScript") then
		State.AnimateScript = animScript
		if State.SavedAnimateEnabled == nil then
			State.SavedAnimateEnabled = animScript.Enabled
		end
		pcall(function() animScript.Enabled = enabled end)
	end
end

local function stopCurrentAnim()
	State.ActiveKey = nil
	State.Clock = 0
	Config.Values.Freeze = false
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		for _, tr in ipairs(hum:GetPlayingAnimationTracks()) do
			pcall(function() tr:Stop(0.1) end)
		end
	end
	if char then
		for _, d in ipairs(char:GetDescendants()) do
			if d:IsA("Motor6D") then
				pcall(function() d.Transform = CFrame.new() end)
			end
		end
	end
	setDefaultAnimateEnabled(true)
	State.SavedAnimateEnabled = nil
end

local function loadAnimModules()
	local list = {
		{ file = "headbop.lua",            name = "Headbop",              tag = "Ritmo",   speed = 7.5 },
		{ file = "tweenslop.lua",          name = "Tweenslop",            tag = "Meme",    speed = 9.0 },
		{ file = "dance.lua",              name = "Dance",                tag = "Danca",   speed = 6.2 },
		{ file = "sugar_in_my_tongue.lua", name = "Sugar in My Tongue",   tag = "Danca",   speed = 5.4 },
		{ file = "passinho_do_jamal.lua",  name = "Passinho do Jamal",    tag = "BR",      speed = 8.4 },
		{ file = "ela_peida_funk.lua",     name = "Ela Peida Funk",       tag = "BR",      speed = 9.6 },
		{ file = "sayori_morta.lua",       name = "Sayori Morta (R.Arm)", tag = "Pose",    speed = 1.0 },
		{ file = "piggy_crouch.lua",       name = "Piggy Crouch",         tag = "Agachar", speed = 1.0 },
		{ file = "minecraft_crouch.lua",   name = "Minecraft Crouch",     tag = "Agachar", speed = 1.0 },
		{ file = "funk_bounce.lua",        name = "Funk Bounce",          tag = "BR",      speed = 8.8 },
		{ file = "disco_spin.lua",         name = "Disco Spin",           tag = "Danca",   speed = 5.0 },
	}
	if type(fetchRaw) == "function" and type(compileSource) == "function" then
		local regSrc = fetchRaw("anim/registry.lua")
		if regSrc then
			local regFn = compileSource(regSrc, "@anim/registry.lua")
			if regFn then
				local ok, decoded = pcall(regFn)
				if ok and type(decoded) == "table" and #decoded > 0 then list = decoded end
			end
		end
		for _, item in ipairs(list) do
			local modSrc = fetchRaw("anim/" .. item.file)
			if modSrc then
				local fn = compileSource(modSrc, "@anim/" .. item.file)
				if fn then
					local ok, mod = pcall(fn)
					if ok and type(mod) == "table" then
						mod.name = mod.name or item.name
						mod.tag = mod.tag or item.tag
						mod.speed = mod.speed or item.speed or 6.5
						State.Modules[item.file] = mod
					end
				end
			end
		end
	end
	return list
end

local registryList = loadAnimModules()

-- Toasts
local toastGui = Instance.new("ScreenGui"); toastGui.Name = TOAST_NAME; toastGui.ResetOnSpawn = false; toastGui.IgnoreGuiInset = true

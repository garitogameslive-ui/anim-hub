-- ============================================================================
-- ANIM HUB | hub.lua (raiz)
-- Carrega modulos R6 de anim/*.lua com fallback para R15 (preparado)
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

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end
local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 15)
if not PlayerGui then return end

local HUB_NAME = "AnimHub_Main"
local MINI_NAME = "AnimHub_Mini"
local TOAST_NAME = "AnimHub_Toasts"
local ICON_ASSET_ID = tostring(args.iconAssetId or "rbxassetid://12434169015")
local DEVICE = tostring(args.device or "PC")
local AUTHOR = tostring(args.author or "giselecorreglian")
local fetchRaw = args.fetchRaw
local compileSource = args.compileSource

for _, name in ipairs({ HUB_NAME, MINI_NAME, TOAST_NAME }) do
	local old = PlayerGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end

local Config = {
	SpeedMult = 1.0,
	Freeze = false,
	WalkSpeedEnabled = false,
	WalkSpeed = 16,
	JumpPowerEnabled = false,
	JumpPower = 50,
	FOVEnabled = false,
	FOV = 70,
	Fullbright = false,
	ESPPlayers = false,
	ESPMaxDistance = 260,
	UiScale = (DEVICE == "Mobile") and 0.86 or (DEVICE == "Tablet" and 0.94 or 1.0),
}

local State = {
	Destroyed = false,
	Connections = {},
	Modules = {},
	ActiveKey = nil,
	Clock = 0,
	ESP = {},
}

local function track(c) if c then table.insert(State.Connections, c) end; return c end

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

local function loadAnimModules()
	local list = {
		{ file = "headbop.lua", name = "Headbop", tag = "Ritmo" },
		{ file = "tweenslop.lua", name = "Tweenslop", tag = "Meme" },
		{ file = "dance.lua", name = "Dance", tag = "Danca" },
		{ file = "sugar_in_my_tongue.lua", name = "Sugar in My Tongue", tag = "Danca" },
		{ file = "passinho_do_jamal.lua", name = "Passinho do Jamal", tag = "BR" },
		{ file = "ela_peida_funk.lua", name = "Ela Peida Funk", tag = "BR" },
		{ file = "sayori_morta.lua", name = "Sayori Morta (R.Arm)", tag = "Pose" },
		{ file = "piggy_crouch.lua", name = "Piggy Crouch", tag = "Agachar" },
		{ file = "minecraft_crouch.lua", name = "Minecraft Crouch", tag = "Agachar" },
		{ file = "funk_bounce.lua", name = "Funk Bounce", tag = "BR" },
		{ file = "disco_spin.lua", name = "Disco Spin", tag = "Danca" },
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
						State.Modules[item.file] = mod
					end
				end
			end
		end
	end
	return list
end

local registryList = loadAnimModules()

-- Toast
local toastGui = Instance.new("ScreenGui"); toastGui.Name = TOAST_NAME; toastGui.ResetOnSpawn = false; toastGui.IgnoreGuiInset = true; toastGui.DisplayOrder = 150; toastGui.Parent = PlayerGui
local toastHolder = Instance.new("Frame", toastGui); toastHolder.Size = UDim2.fromOffset(310, 180); toastHolder.Position = UDim2.new(1, -324, 0, 14); toastHolder.BackgroundTransparency = 1
local function pushToast(title, msg, col)
	col = col or Color3.fromRGB(45, 212, 191)
	local card = Instance.new("Frame", toastHolder); card.Size = UDim2.new(1, 0, 0, 50); card.BackgroundColor3 = Color3.fromRGB(18, 24, 32); card.BackgroundTransparency = 0.08; card.BorderSizePixel = 0; Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
	local st = Instance.new("UIStroke", card); st.Color = col; st.Thickness = 1.4
	local t = Instance.new("TextLabel", card); t.Size = UDim2.new(1, -14, 0, 18); t.Position = UDim2.fromOffset(7, 4); t.BackgroundTransparency = 1; t.Text = title; t.TextColor3 = col; t.Font = Enum.Font.GothamBold; t.TextSize = 12; t.TextXAlignment = Enum.TextXAlignment.Left
	local m = Instance.new("TextLabel", card); m.Size = UDim2.new(1, -14, 0, 24); m.Position = UDim2.fromOffset(7, 22); m.BackgroundTransparency = 1; m.Text = msg; m.TextColor3 = Color3.fromRGB(241, 245, 249); m.Font = Enum.Font.Gotham; m.TextSize = 11; m.TextXAlignment = Enum.TextXAlignment.Left
	task.delay(3.0, function() if card and card.Parent then pcall(function() card:Destroy() end) end end)
end

-- UI
local Theme = {
	Bg = Color3.fromRGB(15, 19, 24), Top = Color3.fromRGB(22, 30, 38), Side = Color3.fromRGB(18, 24, 31),
	Card = Color3.fromRGB(28, 37, 48), Teal = Color3.fromRGB(45, 212, 191), Purple = Color3.fromRGB(168, 85, 247),
	Text = Color3.fromRGB(241, 245, 249), Danger = Color3.fromRGB(220, 38, 38),
}
local gui = Instance.new("ScreenGui"); gui.Name = HUB_NAME; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 100; gui.Parent = PlayerGui
local uiScale = Instance.new("UIScale", gui); uiScale.Scale = Config.UiScale
local main = Instance.new("Frame", gui); main.Size = UDim2.fromOffset(670, 445); main.Position = UDim2.new(0.5, -335, 0.5, -222.5); main.BackgroundColor3 = Theme.Bg; main.BackgroundTransparency = 0.04; main.BorderSizePixel = 0; main.Active = true; main.Draggable = true; Instance.new("UICorner", main).CornerRadius = UDim.new(0, 14)
local stroke = Instance.new("UIStroke", main); stroke.Color = Theme.Teal; stroke.Thickness = 1.6

local top = Instance.new("Frame", main); top.Size = UDim2.new(1, 0, 0, 46); top.BackgroundColor3 = Theme.Top; top.BorderSizePixel = 0; Instance.new("UICorner", top).CornerRadius = UDim.new(0, 14)
local logo = Instance.new("ImageLabel", top); logo.Size = UDim2.fromOffset(30, 30); logo.Position = UDim2.fromOffset(10, 8); logo.Image = ICON_ASSET_ID; logo.ScaleType = Enum.ScaleType.Crop; Instance.new("UICorner", logo).CornerRadius = UDim.new(1, 0)
local title = Instance.new("TextLabel", top); title.Size = UDim2.new(1, -160, 1, 0); title.Position = UDim2.fromOffset(48, 0); title.BackgroundTransparency = 1; title.Text = "ANIM HUB (R6)  |  " .. DEVICE .. "  •  made by " .. AUTHOR; title.TextColor3 = Theme.Text; title.Font = Enum.Font.GothamBold; title.TextSize = 12; title.TextXAlignment = Enum.TextXAlignment.Left

local minBtn = Instance.new("TextButton", top); minBtn.Size = UDim2.fromOffset(30, 30); minBtn.Position = UDim2.new(1, -72, 0.5, -15); minBtn.BackgroundColor3 = Theme.Purple; minBtn.Text = "-"; minBtn.TextColor3 = Color3.new(1,1,1); minBtn.Font = Enum.Font.GothamBold; Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 8)
local closeBtn = Instance.new("TextButton", top); closeBtn.Size = UDim2.fromOffset(30, 30); closeBtn.Position = UDim2.new(1, -38, 0.5, -15); closeBtn.BackgroundColor3 = Theme.Danger; closeBtn.Text = "X"; closeBtn.TextColor3 = Color3.new(1,1,1); closeBtn.Font = Enum.Font.GothamBold; Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)
local miniBtn = Instance.new("ImageButton", gui); miniBtn.Name = MINI_NAME; miniBtn.Size = UDim2.fromOffset(56, 56); miniBtn.Position = UDim2.new(0, 16, 1, -74); miniBtn.Image = ICON_ASSET_ID; miniBtn.ScaleType = Enum.ScaleType.Crop; miniBtn.Active = true; miniBtn.Draggable = true; miniBtn.Visible = false; Instance.new("UICorner", miniBtn).CornerRadius = UDim.new(1, 0)

local side = Instance.new("ScrollingFrame", main); side.Size = UDim2.fromOffset(170, 375); side.Position = UDim2.fromOffset(10, 56); side.BackgroundColor3 = Theme.Side; side.BorderSizePixel = 0; side.ScrollBarThickness = 2; side.AutomaticCanvasSize = Enum.AutomaticSize.Y; side.CanvasSize = UDim2.new(0,0,0,0); Instance.new("UICorner", side).CornerRadius = UDim.new(0, 10)
local sLay = Instance.new("UIListLayout", side); sLay.Padding = UDim.new(0, 6); local sPad = Instance.new("UIPadding", side); sPad.PaddingTop = UDim.new(0, 8); sPad.PaddingLeft = UDim.new(0, 8); sPad.PaddingRight = UDim.new(0, 8); sPad.PaddingBottom = UDim.new(0, 8)
local body = Instance.new("Frame", main); body.Size = UDim2.new(1, -198, 0, 375); body.Position = UDim2.fromOffset(188, 56); body.BackgroundColor3 = Theme.Side; body.BorderSizePixel = 0; Instance.new("UICorner", body).CornerRadius = UDim.new(0, 10)

local pages, tabs = {}, {}
local function openTab(name)
	for k, p in pairs(pages) do p.Visible = (k == name) end
	for k, b in pairs(tabs) do b.BackgroundColor3 = (k == name) and Theme.Teal or Theme.Card; b.TextColor3 = (k == name) and Theme.Bg or Theme.Text end
end
local function makeTab(name)
	local b = Instance.new("TextButton", side); b.Size = UDim2.new(1, 0, 0, 34); b.BackgroundColor3 = Theme.Card; b.Text = name; b.TextColor3 = Theme.Text; b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.BorderSizePixel = 0; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8); tabs[name] = b
	local p = Instance.new("ScrollingFrame", body); p.Size = UDim2.new(1, -14, 1, -14); p.Position = UDim2.fromOffset(7, 7); p.BackgroundTransparency = 1; p.ScrollBarThickness = 4; p.AutomaticCanvasSize = Enum.AutomaticSize.Y; p.CanvasSize = UDim2.new(0,0,0,0); p.Visible = false
	local l = Instance.new("UIListLayout", p); l.Padding = UDim.new(0, 6); pages[name] = p
	b.MouseButton1Click:Connect(function() openTab(name) end); return p
end

local pAnim = makeTab("Animacoes R6")
local pPlayer = makeTab("Player")
local pSys = makeTab("Sistema")

local function addRow(page, text, btnText, col, cb)
	local r = Instance.new("Frame", page); r.Size = UDim2.new(1, -6, 0, 38); r.BackgroundColor3 = Theme.Card; r.BorderSizePixel = 0; Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)
	local l = Instance.new("TextLabel", r); l.Size = UDim2.new(1, -118, 1, 0); l.Position = UDim2.fromOffset(10, 0); l.BackgroundTransparency = 1; l.Text = text; l.TextColor3 = Theme.Text; l.Font = Enum.Font.GothamSemibold; l.TextSize = 12; l.TextXAlignment = Enum.TextXAlignment.Left
	local b = Instance.new("TextButton", r); b.Size = UDim2.fromOffset(98, 26); b.Position = UDim2.new(1, -106, 0.5, -13); b.BackgroundColor3 = col; b.Text = btnText; b.TextColor3 = Color3.new(1,1,1); b.Font = Enum.Font.GothamBold; b.TextSize = 11; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
	b.MouseButton1Click:Connect(function() pcall(cb, b) end)
end

addRow(pAnim, "Parar Animacao Atual", "Parar", Theme.Danger, function() State.ActiveKey = nil; pushToast("Anim Hub", "Animacao parada.", Theme.Teal) end)
for _, item in ipairs(registryList) do
	local mod = State.Modules[item.file]
	local label = string.format("%s [%s]%s", item.name, item.tag or "R6", mod and "" or " (fallback)")
	addRow(pAnim, label, "Tocar", Theme.Purple, function()
		State.ActiveKey = item.file
		State.Clock = 0
		pushToast("Anim Hub", "R6: " .. item.name, Theme.Purple)
	end)
end

addRow(pPlayer, "Velocidade +24", "Alternar", Theme.Teal, function(b) Config.WalkSpeedEnabled = not Config.WalkSpeedEnabled; b.Text = Config.WalkSpeedEnabled and "ON" or "Alternar" end)
addRow(pPlayer, "Pulo +75", "Alternar", Theme.Teal, function(b) Config.JumpPowerEnabled = not Config.JumpPowerEnabled; b.Text = Config.JumpPowerEnabled and "ON" or "Alternar" end)
addRow(pPlayer, "Fullbright", "Alternar", Theme.Teal, function(b) Config.Fullbright = not Config.Fullbright; b.Text = Config.Fullbright and "ON" or "Alternar" end)

addRow(pSys, "Reentrar no Servidor", "Rejoin", Theme.Purple, function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end)

minBtn.MouseButton1Click:Connect(function() main.Visible = false; miniBtn.Visible = true end)
miniBtn.MouseButton1Click:Connect(function() main.Visible = true; miniBtn.Visible = false end)
closeBtn.MouseButton1Click:Connect(function() State.Destroyed = true; for _, c in ipairs(State.Connections) do pcall(function() c:Disconnect() end) end; pcall(function() gui:Destroy() end); pcall(function() toastGui:Destroy() end) end)

track(RunService.RenderStepped:Connect(function(dt)
	if State.Destroyed then return end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		if Config.WalkSpeedEnabled then pcall(function() hum.WalkSpeed = 24 end) end
		if Config.JumpPowerEnabled then pcall(function() hum.UseJumpPower = true; hum.JumpPower = 75 end) end
	end
	if Config.Fullbright then Lighting.Brightness = 2.6; Lighting.GlobalShadows = false end

	if State.ActiveKey and char then
		local mod = State.Modules[State.ActiveKey]
		local rig, joints = getRigAndJoints(char)
		if mod and type(mod.step) == "function" then
			if rig ~= "R6" then
				pushToast("Aviso R15", "Modulo " .. (mod.name or State.ActiveKey) .. " ainda esta em R6.", Color3.fromRGB(250, 204, 21))
				State.ActiveKey = nil
				return
			end
			State.Clock += dt * (mod.speed or 6.0) * Config.SpeedMult
			pcall(mod.step, State.Clock, joints, rig)
		end
	end
end))

openTab("Animacoes R6")
pushToast("Anim Hub", "Pronto (R6 modular em anim/) • " .. DEVICE, Theme.Teal)

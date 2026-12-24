-- ============================================================================
-- ANIM HUB | loader.lua
-- Splash: "made by" (branco) -> "giselecorreglian" (roxo)
-- Icone: rbxassetid://12434169015
-- Carrega o hub.lua apos a tela de loading
-- ============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local SoundService = game:GetService("SoundService")

local ICON_ASSET_ID = "rbxassetid://12434169015"
local AUTHOR = "giselecorreglian"
local REPO_RAW = "https://raw.githubusercontent.com/garitogameslive-ui/anim-hub/main/"
local BUILD_ID = "anim-hub-v1.0"
local LOCAL_HUB_FILE = "AnimHub/hub.lua"

local HUB_CANDIDATES = {
	"hub.lua",
	"src/hub.lua",
}

local DEVICE_OPTIONS = {
	{ id = "Mobile", label = "Mobile (Celular)", desc = "Toque rapido + UI compacta" },
	{ id = "Tablet", label = "Tablet", desc = "Tela ampla + controles adaptados" },
	{ id = "PC", label = "PC", desc = "Teclado, mouse e atalho F8" },
	{ id = "VR", label = "VR", desc = "Modo launcher VR" },
}

local LocalPlayer = Players.LocalPlayer
if not LocalPlayer then return end

local PlayerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 15)
if not PlayerGui then return end

for _, oldName in ipairs({
	"AnimHub_Splash",
	"AnimHub_Loading",
	"AnimHub_Picker",
	"AnimHub_Main",
	"AnimHub_Mini",
	"AnimHub_Toasts",
}) do
	local old = PlayerGui:FindFirstChild(oldName)
	if old then pcall(function() old:Destroy() end) end
end

local function httpGetDetailed(url)
	local ok, body = pcall(function() return game:HttpGet(url, true) end)
	if not ok or type(body) ~= "string" then
		ok, body = pcall(function() return game:HttpGet(url) end)
	end
	if not ok then return nil, "HttpGet erro: " .. tostring(body) end
	if #body < 20 then return nil, "Resposta vazia" end
	body = body:gsub("\r\n", "\n")
	local head = body:sub(1, 220):lower()
	if head:find("<!doctype html", 1, true) or head:find("<html", 1, true) or head:find("404: not found", 1, true) then
		return nil, "404 / HTML"
	end
	return body, nil
end

local function fetchRaw(path)
	local clean = tostring(path or ""):gsub("^/+", "")
	local bases = {
		REPO_RAW,
		"https://raw.githubusercontent.com/garitogameslive-ui/anim-hub/refs/heads/main/",
	}
	local lastErr = "Falha ao baixar " .. clean
	for _, base in ipairs(bases) do
		local nonce = tostring(os.clock()):gsub("%.", "") .. "_" .. tostring(math.random(1000, 9999))
		local src, err = httpGetDetailed(base .. clean .. "?cb=" .. nonce)
		if src then return src, nil end
		src, err = httpGetDetailed(base .. clean)
		if src then return src, nil end
		lastErr = clean .. " -> " .. tostring(err)
	end
	return nil, lastErr
end

local function compileSource(src, chunkName)
	local loaderFn = (type(loadstring) == "function" and loadstring) or (type(load) == "function" and load)
	if not loaderFn then return nil, "Sem suporte a loadstring" end
	local ok, fnOrErr = pcall(loaderFn, src, chunkName)
	if not ok or type(fnOrErr) ~= "function" then return nil, tostring(fnOrErr) end
	return fnOrErr, nil
end

local function autoSuggestDevice()
	local okVR, vrEnabled = pcall(function() return game:GetService("VRService").VREnabled end)
	if okVR and vrEnabled then return "VR" end
	if GuiService:IsTenFootInterface() then return "PC" end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
		local diag = math.sqrt(vp.X * vp.X + vp.Y * vp.Y)
		return (diag >= 1350 and math.min(vp.X, vp.Y) >= 700) and "Tablet" or "Mobile"
	end
	return "PC"
end

-- 1) Splash: "made by" (branco) -> "giselecorreglian" (roxo)
local function showSplash()
	local gui = Instance.new("ScreenGui")
	gui.Name = "AnimHub_Splash"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true; gui.DisplayOrder = 1000; gui.Parent = PlayerGui
	local bg = Instance.new("Frame", gui); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(10, 9, 14); bg.BorderSizePixel = 0

	local madeBy = Instance.new("TextLabel", bg)
	madeBy.Size = UDim2.new(1, 0, 0, 36); madeBy.Position = UDim2.new(0, 0, 0.5, -36); madeBy.BackgroundTransparency = 1
	madeBy.Text = "made by"; madeBy.TextColor3 = Color3.new(1, 1, 1); madeBy.TextTransparency = 1; madeBy.Font = Enum.Font.GothamBold; madeBy.TextSize = 28

	local author = Instance.new("TextLabel", bg)
	author.Size = UDim2.new(1, 0, 0, 42); author.Position = UDim2.new(0, 0, 0.5, 14); author.BackgroundTransparency = 1
	author.Text = AUTHOR; author.TextColor3 = Color3.fromRGB(185, 105, 255); author.TextTransparency = 1; author.Font = Enum.Font.GothamBold; author.TextSize = 32

	pcall(function()
		local snd = Instance.new("Sound")
		snd.SoundId = "rbxassetid://4590662766"; snd.Volume = 0.4; snd.PlaybackSpeed = 1.05; snd.Parent = SoundService
		snd:Play(); task.delay(1.5, function() pcall(function() snd:Destroy() end) end)
	end)

	TweenService:Create(madeBy, TweenInfo.new(0.42), { TextTransparency = 0, Position = UDim2.new(0, 0, 0.5, -44) }):Play()
	task.wait(0.65)
	TweenService:Create(author, TweenInfo.new(0.52), { TextTransparency = 0, Position = UDim2.new(0, 0, 0.5, 2) }):Play()
	task.wait(1.25)
	TweenService:Create(madeBy, TweenInfo.new(0.32), { TextTransparency = 1 }):Play()
	TweenService:Create(author, TweenInfo.new(0.32), { TextTransparency = 1 }):Play()
	local fadeBg = TweenService:Create(bg, TweenInfo.new(0.32), { BackgroundTransparency = 1 })
	fadeBg:Play(); fadeBg.Completed:Wait()
	if gui.Parent then pcall(function() gui:Destroy() end) end
end

showSplash()

-- 2) Loading com headbop
local loadGui = Instance.new("ScreenGui")
loadGui.Name = "AnimHub_Loading"; loadGui.ResetOnSpawn = false; loadGui.IgnoreGuiInset = true; loadGui.DisplayOrder = 999; loadGui.Parent = PlayerGui

local panel = Instance.new("Frame", loadGui)
panel.Size = UDim2.fromOffset(420, 176); panel.Position = UDim2.new(0.5, -210, 0.5, -88)
panel.BackgroundColor3 = Color3.fromRGB(18, 16, 24); panel.BorderSizePixel = 0
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)
local pStroke = Instance.new("UIStroke", panel); pStroke.Color = Color3.fromRGB(45, 212, 191); pStroke.Thickness = 1.6

local iconX, iconY = 16, 22
local icon = Instance.new("ImageLabel", panel)
icon.Size = UDim2.fromOffset(68, 68); icon.Position = UDim2.fromOffset(iconX, iconY)
icon.BackgroundColor3 = Color3.fromRGB(34, 28, 42); icon.Image = ICON_ASSET_ID; icon.ScaleType = Enum.ScaleType.Crop
Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)

local title = Instance.new("TextLabel", panel)
title.Size = UDim2.new(1, -112, 0, 24); title.Position = UDim2.fromOffset(96, 18); title.BackgroundTransparency = 1
title.Text = "ANIM HUB"; title.TextColor3 = Color3.new(1, 1, 1); title.Font = Enum.Font.GothamBold; title.TextSize = 18; title.TextXAlignment = Enum.TextXAlignment.Left

local credit = Instance.new("TextLabel", panel)
credit.Size = UDim2.new(1, -112, 0, 18); credit.Position = UDim2.fromOffset(96, 42); credit.BackgroundTransparency = 1
credit.Text = "made by " .. AUTHOR; credit.TextColor3 = Color3.fromRGB(185, 105, 255); credit.Font = Enum.Font.GothamSemibold; credit.TextSize = 12; credit.TextXAlignment = Enum.TextXAlignment.Left

local statusLbl = Instance.new("TextLabel", panel)
statusLbl.Size = UDim2.new(1, -112, 0, 34); statusLbl.Position = UDim2.fromOffset(96, 66); statusLbl.BackgroundTransparency = 1
statusLbl.Text = "Baixando hub.lua..."; statusLbl.TextColor3 = Color3.fromRGB(226, 232, 240); statusLbl.Font = Enum.Font.Gotham; statusLbl.TextSize = 11; statusLbl.TextWrapped = true; statusLbl.TextXAlignment = Enum.TextXAlignment.Left

local barBg = Instance.new("Frame", panel)
barBg.Size = UDim2.new(1, -32, 0, 10); barBg.Position = UDim2.new(0, 16, 1, -28); barBg.BackgroundColor3 = Color3.fromRGB(36, 30, 48); barBg.BorderSizePixel = 0
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)
local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(0.1, 0, 1, 0); barFill.BackgroundColor3 = Color3.fromRGB(45, 212, 191); barFill.BorderSizePixel = 0
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local bopActive, bopClock = true, 0
local bopConn = RunService.RenderStepped:Connect(function(dt)
	if not bopActive or not icon.Parent then return end
	bopClock += math.min(dt, 0.05) * 7.5
	icon.Rotation = math.sin(bopClock * 0.5) * 5.0
	icon.Position = UDim2.fromOffset(iconX, iconY + math.abs(math.sin(bopClock)) * -4.0)
end)

local function setProgress(ratio, msg)
	barFill.Size = UDim2.new(math.clamp(ratio, 0, 1), 0, 1, 0)
	if msg then statusLbl.Text = msg end
end

local hubSrc, usedPath, lastErr = nil, nil, "hub.lua nao encontrado"
for i, path in ipairs(HUB_CANDIDATES) do
	setProgress(0.2 + i * 0.25, "Baixando " .. path .. "...")
	local src, err = fetchRaw(path)
	if src then hubSrc = src; usedPath = path; break end
	lastErr = err or lastErr
end

if not hubSrc and type(isfile) == "function" and type(readfile) == "function" and isfile(LOCAL_HUB_FILE) then
	local okRead, localSrc = pcall(readfile, LOCAL_HUB_FILE)
	if okRead and type(localSrc) == "string" and #localSrc >= 20 then
		hubSrc = localSrc; usedPath = LOCAL_HUB_FILE
	end
end

if not hubSrc and type(_G.AnimHubSource) == "string" and #_G.AnimHubSource >= 20 then
	hubSrc = _G.AnimHubSource; usedPath = "_G.AnimHubSource"
end

if not hubSrc then
	bopActive = false
	if bopConn then pcall(function() bopConn:Disconnect() end) end
	barFill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	setProgress(1, "Erro: " .. tostring(lastErr))
	return
end

setProgress(0.88, "Compilando " .. tostring(usedPath) .. "...")
local hubFn, compErr = compileSource(hubSrc, "@" .. tostring(usedPath))
if not hubFn then
	bopActive = false
	if bopConn then pcall(function() bopConn:Disconnect() end) end
	barFill.BackgroundColor3 = Color3.fromRGB(239, 68, 68)
	setProgress(1, "Sintaxe: " .. tostring(compErr))
	return
end

setProgress(1, "Pronto!")
task.wait(0.2)
bopActive = false
if bopConn then pcall(function() bopConn:Disconnect() end) end
if loadGui.Parent then pcall(function() loadGui:Destroy() end) end

-- 3) Seletor de dispositivo
local suggested = autoSuggestDevice()
local pickerGui = Instance.new("ScreenGui")
pickerGui.Name = "AnimHub_Picker"; pickerGui.ResetOnSpawn = false; pickerGui.IgnoreGuiInset = true; pickerGui.DisplayOrder = 999; pickerGui.Parent = PlayerGui
local box = Instance.new("Frame", pickerGui)
box.Size = UDim2.fromOffset(410, 290); box.Position = UDim2.new(0.5, -205, 0.5, -145); box.BackgroundColor3 = Color3.fromRGB(18, 16, 24); box.BorderSizePixel = 0
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 14)
local bStroke = Instance.new("UIStroke", box); bStroke.Color = Color3.fromRGB(185, 105, 255); bStroke.Thickness = 1.5

local pTitle = Instance.new("TextLabel", box)
pTitle.Size = UDim2.new(1, -24, 0, 28); pTitle.Position = UDim2.fromOffset(12, 12); pTitle.BackgroundTransparency = 1
pTitle.Text = "Dispositivo • Sugestao: " .. suggested; pTitle.TextColor3 = Color3.new(1, 1, 1); pTitle.Font = Enum.Font.GothamBold; pTitle.TextSize = 15; pTitle.TextXAlignment = Enum.TextXAlignment.Left

local grid = Instance.new("Frame", box); grid.Size = UDim2.new(1, -24, 1, -56); grid.Position = UDim2.fromOffset(12, 46); grid.BackgroundTransparency = 1
local layout = Instance.new("UIGridLayout", grid); layout.CellSize = UDim2.new(0.5, -6, 0.5, -6); layout.CellPadding = UDim2.fromOffset(12, 12)

local chosen, done = nil, false
for _, opt in ipairs(DEVICE_OPTIONS) do
	local btn = Instance.new("TextButton", grid)
	btn.BackgroundColor3 = (opt.id == suggested) and Color3.fromRGB(19, 78, 74) or Color3.fromRGB(34, 28, 44)
	btn.Text = opt.label .. "\n" .. opt.desc; btn.TextColor3 = Color3.fromRGB(248, 250, 252); btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 12; btn.TextWrapped = true
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
	btn.MouseButton1Click:Connect(function() chosen = opt.id; done = true end)
end

while not done and pickerGui.Parent do task.wait(0.05) end
if pickerGui.Parent then pcall(function() pickerGui:Destroy() end) end
if not chosen then return end

pcall(hubFn, {
	repoRaw = REPO_RAW,
	buildId = BUILD_ID,
	fetchRaw = fetchRaw,
	device = chosen,
	isVR = (chosen == "VR"),
	author = AUTHOR,
	iconAssetId = ICON_ASSET_ID,
})

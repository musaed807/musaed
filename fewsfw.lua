-- DEVIL HUB — Rebuilt Desktop UI
-- Single-pass replacement for the layered v10–v20 interface.
-- No image assets, emoji, legacy UI patches, or duplicate navigation systems.

local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local HUB_VERSION = "v20.1-rebuilt"
local SessionStarted = os.clock()
local SoundEnabled = true
local AnimationEnabled = true
local BackgroundMotionEnabled = true
local CurrentAccent = Color3.fromRGB(91, 178, 166)
local MenuTransparency = 0.03
local Notify

local Palette = {
    Canvas = Color3.fromRGB(13, 16, 19),
    Surface = Color3.fromRGB(19, 23, 27),
    Surface2 = Color3.fromRGB(25, 30, 35),
    Surface3 = Color3.fromRGB(31, 37, 42),
    Border = Color3.fromRGB(54, 63, 67),
    Muted = Color3.fromRGB(145, 155, 158),
    Text = Color3.fromRGB(235, 240, 238),
    Positive = Color3.fromRGB(111, 205, 168),
    Negative = Color3.fromRGB(224, 112, 112),
}

local function New(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do object[key] = value end
    if parent then object.Parent = parent end
    return object
end

local ScreenGui = New("ScreenGui", {
    Name = "MusaedAdvancedHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
if type(gethui) == "function" then
    ScreenGui.Parent = gethui()
elseif syn and type(syn.protect_gui) == "function" then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = CoreGui
else
    pcall(function() ScreenGui.Parent = CoreGui end)
    if not ScreenGui.Parent then ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

local function Corner(object, radius)
    return New("UICorner", {CornerRadius = UDim.new(0, radius)}, object)
end
local function Stroke(object, color, transparency, thickness)
    return New("UIStroke", {
        Color = color or Palette.Border,
        Transparency = transparency or 0,
        Thickness = thickness or 1,
    }, object)
end
local function Tween(object, properties, duration)
    if not AnimationEnabled then
        for key, value in pairs(properties) do object[key] = value end
        return
    end
    TweenService:Create(object, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), properties):Play()
end

local Sounds = {}
local function CreateSound(name, id, volume)
    local sound = New("Sound", {Name = name, SoundId = "rbxassetid://" .. tostring(id), Volume = volume}, ScreenGui)
    Sounds[name] = sound
    return sound
end
CreateSound("Click", 6895079853, 0.35)
CreateSound("Hover", 12221967, 0.12)
local function PlaySound(name)
    if not SoundEnabled or not Sounds[name] then return end
    Sounds[name]:Stop()
    Sounds[name]:Play()
end
local function PlayClick() PlaySound("Click") end

local ThemeObjects = {Text = {}, Background = {}, Stroke = {}}
local function RegisterTheme(object, kind)
    if ThemeObjects[kind] then table.insert(ThemeObjects[kind], object) end
end
local function UpdateTheme(color)
    CurrentAccent = color
    for _, object in ipairs(ThemeObjects.Text) do if object.Parent then Tween(object, {TextColor3 = color}, 0.2) end end
    for _, object in ipairs(ThemeObjects.Background) do if object.Parent then Tween(object, {BackgroundColor3 = color}, 0.2) end end
    for _, object in ipairs(ThemeObjects.Stroke) do if object.Parent then Tween(object, {Color = color}, 0.2) end end
    if type(_G.MUSAED_THEME_HOOK) == "function" then pcall(_G.MUSAED_THEME_HOOK, color) end
end

local Backgrounds = {
    {Name = "Graphite", Color = Color3.fromRGB(13, 16, 19)},
    {Name = "Slate", Color = Color3.fromRGB(17, 24, 28)},
    {Name = "Harbor", Color = Color3.fromRGB(14, 25, 29)},
    {Name = "Plum", Color = Color3.fromRGB(25, 18, 28)},
    {Name = "Umber", Color = Color3.fromRGB(28, 23, 18)},
    {Name = "Forest", Color = Color3.fromRGB(17, 27, 23)},
    {Name = "Midnight", Color = Color3.fromRGB(15, 19, 29)},
    {Name = "Smoke", Color = Color3.fromRGB(25, 27, 28)},
}
local SelectedBackground = 1
local MainBacking
local function ApplySelectedBackground(index)
    index = tonumber(index) or 1
    if not Backgrounds[index] then return end
    SelectedBackground = index
    if MainBacking then Tween(MainBacking, {BackgroundColor3 = Backgrounds[index].Color}, 0.3) end
    if type(_G.MUSAED_BG_HOOK) == "function" then pcall(_G.MUSAED_BG_HOOK, index) end
end
local function NextHubBackground() ApplySelectedBackground(SelectedBackground % #Backgrounds + 1) end
local function PreviousHubBackground() ApplySelectedBackground((SelectedBackground - 2) % #Backgrounds + 1) end

local MainFrame = New("Frame", {
    Name = "MainFrame", Size = UDim2.fromOffset(980, 620),
    Position = UDim2.new(0.5, -490, 0.5, -310),
    BackgroundColor3 = Palette.Surface, BackgroundTransparency = MenuTransparency,
    BorderSizePixel = 0, ClipsDescendants = true, Active = true,
}, ScreenGui)
MainBacking = New("Frame", {Name = "Background", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Backgrounds[1].Color, BorderSizePixel = 0, ZIndex = 0}, MainFrame)
Corner(MainBacking, 14)
local MainOverlay = New("Frame", {Name = "GlassOverlay", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Palette.Canvas, BackgroundTransparency = 0.22, BorderSizePixel = 0, ZIndex = 1}, MainFrame)
Corner(MainOverlay, 14)
Corner(MainFrame, 14)
local MainStroke = Stroke(MainFrame, CurrentAccent, 0.3, 1)
RegisterTheme(MainStroke, "Stroke")
local MainScale = New("UIScale", {Scale = 1}, MainFrame)

local ToggleBtn = New("TextButton", {
    Name = "UI_Toggle_Button", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 20, 0.5, -22),
    BackgroundColor3 = Palette.Surface2, Text = "DEVIL", TextColor3 = CurrentAccent, TextSize = 9,
    Font = Enum.Font.GothamBold, AutoButtonColor = false, Active = true, Draggable = true, ZIndex = 30,
}, ScreenGui)
Corner(ToggleBtn, 8); local ToggleStroke = Stroke(ToggleBtn, CurrentAccent, 0.15, 1); RegisterTheme(ToggleStroke, "Stroke")
RegisterTheme(ToggleBtn, "Text")

local Header = New("Frame", {Name = "Header", Size = UDim2.new(1, 0, 0, 68), BackgroundTransparency = 1, ZIndex = 4}, MainFrame)
local Brand = New("TextLabel", {Size = UDim2.fromOffset(220, 24), Position = UDim2.fromOffset(24, 13), BackgroundTransparency = 1, Text = "DEVIL HUB", TextColor3 = Palette.Text, TextSize = 18, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left}, Header)
local Version = New("TextLabel", {Size = UDim2.fromOffset(220, 18), Position = UDim2.fromOffset(25, 38), BackgroundTransparency = 1, Text = "DESKTOP CONTROL SURFACE  /  " .. HUB_VERSION, TextColor3 = Palette.Muted, TextSize = 9, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left}, Header)
RegisterTheme(Version, "Text")
local SearchBox = New("TextBox", {Name = "SearchBox", Size = UDim2.fromOffset(250, 34), Position = UDim2.new(1, -350, 0, 17), BackgroundColor3 = Palette.Surface2, BorderSizePixel = 0, PlaceholderText = "Search features", PlaceholderColor3 = Palette.Muted, Text = "", TextColor3 = Palette.Text, TextSize = 11, Font = Enum.Font.GothamMedium, ClearTextOnFocus = false}, Header)
Corner(SearchBox, 7); Stroke(SearchBox, Palette.Border, 0.15, 1)
local CloseBtn = New("TextButton", {Size = UDim2.fromOffset(32, 34), Position = UDim2.new(1, -48, 0, 17), BackgroundColor3 = Palette.Surface2, Text = "×", TextColor3 = Palette.Muted, TextSize = 18, Font = Enum.Font.GothamMedium, AutoButtonColor = false}, Header)
Corner(CloseBtn, 7)
local HeaderRule = New("Frame", {Size = UDim2.new(1, -48, 0, 1), Position = UDim2.fromOffset(24, 67), BackgroundColor3 = CurrentAccent, BackgroundTransparency = 0.5, BorderSizePixel = 0}, MainFrame)
RegisterTheme(HeaderRule, "Background")

local Sidebar = New("Frame", {Name = "Sidebar", Size = UDim2.fromOffset(202, 1), Position = UDim2.fromOffset(16, 84), BackgroundTransparency = 1, ZIndex = 3}, MainFrame)
local SidebarRule = New("Frame", {Size = UDim2.fromOffset(1, 1), Position = UDim2.new(1, 14, 0, 0), BackgroundColor3 = Palette.Border, BorderSizePixel = 0}, Sidebar)
local NavList = New("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, Sidebar)
local PageContainer = New("Frame", {Name = "PageContainer", Size = UDim2.new(1, -270, 1, -102), Position = UDim2.fromOffset(256, 84), BackgroundTransparency = 1, ZIndex = 3}, MainFrame)
local NotificationHolder = New("Frame", {Name = "NotificationHolder", Size = UDim2.fromOffset(310, 220), Position = UDim2.new(1, -330, 0, 76), BackgroundTransparency = 1, ZIndex = 40}, MainFrame)
local NotificationList = New("UIListLayout", {Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right}, NotificationHolder)

Notify = function(message, color)
    local note = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Palette.Surface3, BorderSizePixel = 0, ZIndex = 41}, NotificationHolder)
    Corner(note, 6); local line = New("Frame", {Size = UDim2.fromOffset(3, 30), Position = UDim2.fromOffset(10, 9), BackgroundColor3 = color or CurrentAccent, BorderSizePixel = 0, ZIndex = 42}, note)
    local text = New("TextLabel", {Size = UDim2.new(1, -30, 1, 0), Position = UDim2.fromOffset(22, 0), BackgroundTransparency = 1, Text = tostring(message), TextColor3 = Palette.Text, TextSize = 10, Font = Enum.Font.GothamMedium, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, note)
    note.Position = UDim2.new(1, 20, 0, 0); Tween(note, {Position = UDim2.new(0, 0, 0, 0)}, 0.2)
    task.delay(3.2, function() if note.Parent then Tween(note, {BackgroundTransparency = 1, Position = UDim2.new(1, 20, 0, 0)}, 0.2); task.delay(0.25, function() if note then note:Destroy() end end) end end)
end

local Tabs, Pages, AllCards = {}, {}, {}
local ActivePage
local function MakePage(key, title, subtitle)
    local page = New("ScrollingFrame", {Name = key .. "Page", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, ScrollBarImageColor3 = CurrentAccent, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, PageContainer)
    local pad = New("UIPadding", {PaddingTop = UDim.new(0, 3), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 16)}, page)
    New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    local heading = New("Frame", {Size = UDim2.new(1, -8, 0, 56), BackgroundTransparency = 1, LayoutOrder = 0}, page)
    New("TextLabel", {Size = UDim2.new(1, 0, 0, 25), BackgroundTransparency = 1, Text = title, TextColor3 = Palette.Text, TextSize = 19, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left}, heading)
    New("TextLabel", {Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(0, 28), BackgroundTransparency = 1, Text = subtitle, TextColor3 = Palette.Muted, TextSize = 10, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left}, heading)
    return page
end
local function SelectPage(page)
    for _, item in ipairs(Tabs) do
        local active = item.Page == page
        item.Page.Visible = active
        Tween(item.Button, {BackgroundColor3 = active and Palette.Surface3 or Palette.Surface, TextColor3 = active and Palette.Text or Palette.Muted}, 0.16)
        item.Marker.Visible = active
    end
    ActivePage = page
end
local function AddTab(key, title, subtitle)
    local page = MakePage(key, title, subtitle)
    local marker = New("Frame", {Size = UDim2.fromOffset(2, 22), Position = UDim2.fromOffset(0, 5), BackgroundColor3 = CurrentAccent, BorderSizePixel = 0, Visible = false}, Sidebar)
    local button = New("TextButton", {Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Palette.Surface, Text = title, TextColor3 = Palette.Muted, TextSize = 11, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false}, Sidebar)
    Corner(button, 5); New("UIPadding", {PaddingLeft = UDim.new(0, 17)}, button)
    button.MouseEnter:Connect(function() PlaySound("Hover"); if button ~= ActivePage then Tween(button, {BackgroundColor3 = Palette.Surface2}, 0.12) end end)
    button.MouseLeave:Connect(function() if page ~= ActivePage then Tween(button, {BackgroundColor3 = Palette.Surface}, 0.12) end end)
    local entry = {Key = key, Page = page, Button = button, Marker = marker}; table.insert(Tabs, entry)
    button.MouseButton1Click:Connect(function() PlayClick(); SelectPage(page) end)
    page.Visible = false
    return page
end

local HomePage = AddTab("Home", "Overview", "Session context and quick access")
local ScriptsPage = AddTab("Scripts", "Scripts", "Remote launchers preserved from the original hub")
local FixesPage = AddTab("Fixes", "Fixes", "Client-side gameplay utilities")
local AppearancePage = AddTab("Appearance", "Appearance", "Accent, surface, and background controls")
local ToolsPage = AddTab("Tools", "Tools", "Player, camera, server, and utility controls")
local SettingsPage = AddTab("Settings", "Settings", "Runtime preferences and persistence")
local FavoritesPage = AddTab("Favorites", "Favorites", "Your pinned controls")

local function MakeButton(parent, text, callback, width)
    local button = New("TextButton", {Size = UDim2.fromOffset(width or 94, 30), BackgroundColor3 = CurrentAccent, Text = text, TextColor3 = Palette.Canvas, TextSize = 10, Font = Enum.Font.GothamBold, AutoButtonColor = false}, parent)
    Corner(button, 5); RegisterTheme(button, "Background")
    button.MouseEnter:Connect(function() PlaySound("Hover"); Tween(button, {BackgroundColor3 = Palette.Text}, 0.12) end)
    button.MouseLeave:Connect(function() Tween(button, {BackgroundColor3 = CurrentAccent}, 0.12) end)
    button.MouseButton1Click:Connect(function() PlayClick(); if callback then local ok, err = pcall(callback, button); if not ok then warn(err); Notify("Action failed", Palette.Negative) end end end)
    return button
end
local function CreateCard(parent, title, description, actionText, callback)
    local card = New("Frame", {Name = title, Size = UDim2.new(1, -8, 0, 70), BackgroundColor3 = Palette.Surface, BorderSizePixel = 0}, parent)
    Corner(card, 6); local cardStroke = Stroke(card, Palette.Border, 0.2, 1)
    local titleLabel = New("TextLabel", {Size = UDim2.new(1, -150, 0, 20), Position = UDim2.fromOffset(16, 12), BackgroundTransparency = 1, Text = title, TextColor3 = Palette.Text, TextSize = 12, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left}, card)
    local descLabel = New("TextLabel", {Size = UDim2.new(1, -150, 0, 20), Position = UDim2.fromOffset(16, 36), BackgroundTransparency = 1, Text = description, TextColor3 = Palette.Muted, TextSize = 10, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd}, card)
    local favorite = New("TextButton", {Size = UDim2.fromOffset(24, 24), Position = UDim2.new(1, -132, 0.5, -12), BackgroundTransparency = 1, Text = "", AutoButtonColor = false}, card)
    local pin = New("Frame", {Size = UDim2.fromOffset(8, 8), Position = UDim2.fromOffset(8, 7), BackgroundColor3 = Palette.Muted, BorderSizePixel = 0}, favorite); Corner(pin, 2)
    local action = MakeButton(card, actionText, function(button) callback(button, cardStroke); Notify("Completed: " .. title, CurrentAccent) end, 94); action.Position = UDim2.new(1, -104, 0.5, -15)
    local isFavorite = false
    favorite.MouseButton1Click:Connect(function()
        isFavorite = not isFavorite; pin.BackgroundColor3 = isFavorite and CurrentAccent or Palette.Muted
        if isFavorite then card.Parent = FavoritesPage else card.Parent = parent end
    end)
    table.insert(AllCards, {Card = card, Title = title, Desc = description, OriginalParent = parent})
    return card, action, cardStroke
end

local hero = New("Frame", {Size = UDim2.new(1, -8, 0, 130), BackgroundColor3 = Palette.Surface2, BorderSizePixel = 0, LayoutOrder = 1}, HomePage); Corner(hero, 8); Stroke(hero, CurrentAccent, 0.5, 1)
New("TextLabel", {Size = UDim2.new(1, -30, 0, 24), Position = UDim2.fromOffset(16, 17), BackgroundTransparency = 1, Text = "DEVIL HUB / READY", TextColor3 = CurrentAccent, TextSize = 15, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left}, hero)
New("TextLabel", {Size = UDim2.new(1, -30, 0, 42), Position = UDim2.fromOffset(16, 49), BackgroundTransparency = 1, Text = "A precise control surface for the features already present in your script.\nNo decorative dashboard metrics are fabricated.", TextColor3 = Palette.Muted, TextSize = 11, Font = Enum.Font.GothamMedium, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left}, hero)
local HealthValue = New("TextLabel", {Size = UDim2.fromOffset(105, 20), Position = UDim2.new(1, -125, 0, 18), BackgroundTransparency = 1, Text = "HEALTH  —", TextColor3 = Palette.Text, TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right}, hero)
local SessionValue = New("TextLabel", {Size = UDim2.fromOffset(105, 20), Position = UDim2.new(1, -125, 0, 44), BackgroundTransparency = 1, Text = "SESSION  00:00", TextColor3 = Palette.Muted, TextSize = 9, Font = Enum.Font.GothamMedium, TextXAlignment = Enum.TextXAlignment.Right}, hero)

local function FindPlayerValue(names)
    for _, container in ipairs({LocalPlayer:FindFirstChild("leaderstats"), LocalPlayer}) do
        if container then for _, name in ipairs(names) do local item = container:FindFirstChild(name); if item and item:IsA("ValueBase") then return item end end end
    end
end
local function BindRealPlayerInfo()
    local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local humanoid = character:FindFirstChildOfClass("Humanoid") or character:WaitForChild("Humanoid", 5)
    if humanoid then
        local function update() HealthValue.Text = string.format("HEALTH  %d%%", math.floor(math.clamp(humanoid.Health / math.max(humanoid.MaxHealth, 1), 0, 1) * 100 + 0.5)) end
        update(); humanoid.HealthChanged:Connect(update); humanoid:GetPropertyChangedSignal("MaxHealth"):Connect(update)
    end
end
task.spawn(function() pcall(BindRealPlayerInfo); LocalPlayer.CharacterAdded:Connect(function() task.wait(0.25); pcall(BindRealPlayerInfo) end) end)
CreateCard(HomePage, "Session", "Current player: " .. LocalPlayer.Name, "Refresh", function() Notify("Session refreshed", CurrentAccent) end)
CreateCard(HomePage, "Background", "Cycle the quiet surface palette", "Next", function() NextHubBackground() end)
CreateCard(HomePage, "Shortcuts", "RightShift toggles the shell; Ctrl+K focuses search", "Show", function() Notify("RightShift: toggle shell   |   Ctrl+K: search", CurrentAccent) end)

local function RunRemoteScript(url)
    if type(loadstring) ~= "function" then Notify("loadstring is unavailable in this environment", Palette.Negative); return false end
    local body, lastError
    local requester = request or http_request or (syn and syn.request) or (http and http.request)
    if type(requester) == "function" then
        local ok, response = pcall(requester, {Url = url, Method = "GET"})
        if ok and response and response.Body and (not response.StatusCode or response.StatusCode < 400) then body = response.Body else lastError = tostring(response) end
    end
    if not body then local ok, result = pcall(function() return HttpService:GetAsync(url) end); if ok then body = result else lastError = tostring(result) end end
    if not body or body == "" then Notify("Remote script failed: " .. tostring(lastError), Palette.Negative); return false end
    local chunk, compileError = loadstring(body); if not chunk then Notify("Remote script compile failed", Palette.Negative); warn(compileError); return false end
    local ok, runtimeError = pcall(chunk); if not ok then Notify("Remote script runtime failed", Palette.Negative); warn(runtimeError); return false end
    Notify("Remote script executed", Palette.Positive); return true
end
local RemoteScripts = {
    {"Main script", "musaed.lua", "https://raw.githubusercontent.com/musaed807/codex.lua/refs/heads/main/musaed.lua"},
    {"DevilSight Plus", "NOKEY+", "https://raw.githubusercontent.com/musaed807/DEVILSG/refs/heads/main/NOKEY%2B"},
    {"DevilSight", "NOKEY", "https://raw.githubusercontent.com/musaed807/DEVILSG/refs/heads/main/NOKEY"},
    {"Secondary script", "18", "https://raw.githubusercontent.com/musaed807/codex.lua/refs/heads/main/18"},
    {"Graphics control", "pastebin", "https://pastebin.com/raw/qjT0fUm1"},
}
for _, item in ipairs(RemoteScripts) do CreateCard(ScriptsPage, item[1], "Preserved remote launcher: " .. item[2], "Run", function() RunRemoteScript(item[3]) end) end

local function ToggleState(button, enabled, onText, offText)
    button.Text = enabled and (offText or "Disable") or (onText or "Enable")
    button.BackgroundColor3 = enabled and Palette.Negative or CurrentAccent
end
local ShotFixEnabled, InfJumpEnabled, SpeedEnabled, FullbrightEnabled, EspEnabled, NoclipEnabled, JumpBoostEnabled, HitboxEnabled, FogEnabled, FlyEnabled = false, false, false, false, false, false, false, false, false, false
local ShotFixConnection, InfJumpConnection, NoclipConnection, FlyConnection
local OldBrightness, OldClockTime, OldGlobalShadows = Lighting.Brightness, Lighting.ClockTime, Lighting.GlobalShadows
local OldFogEnd = Lighting.FogEnd
local EspHighlights, OriginalSizes = {}, {}

CreateCard(FixesPage, "Shot correction", "Preserves the camera-resolution callback", "Enable", function(button) ShotFixEnabled = not ShotFixEnabled; ToggleState(button, ShotFixEnabled); if ShotFixEnabled then getgenv().Resolution = { [".gg/scripters"] = 0.65 }; ShotFixConnection = RunService.RenderStepped:Connect(function() local camera = workspace.CurrentCamera; if camera then camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, getgenv().Resolution[".gg/scripters"], 0, 0, 0, 1) end end) elseif ShotFixConnection then ShotFixConnection:Disconnect(); ShotFixConnection = nil end end)
CreateCard(FixesPage, "Infinite jump", "JumpRequest state override", "Enable", function(button) InfJumpEnabled = not InfJumpEnabled; ToggleState(button, InfJumpEnabled); if InfJumpEnabled then InfJumpConnection = UserInputService.JumpRequest:Connect(function() local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end end) elseif InfJumpConnection then InfJumpConnection:Disconnect(); InfJumpConnection = nil end end)
CreateCard(FixesPage, "Speed boost", "Set local WalkSpeed to 32", "Enable", function(button) SpeedEnabled = not SpeedEnabled; ToggleState(button, SpeedEnabled); local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.WalkSpeed = SpeedEnabled and 32 or 16 end end)
CreateCard(FixesPage, "Fullbright", "Preserve and restore Lighting values", "Enable", function(button) FullbrightEnabled = not FullbrightEnabled; ToggleState(button, FullbrightEnabled); if FullbrightEnabled then Lighting.Brightness = 2; Lighting.ClockTime = 14; Lighting.GlobalShadows = false else Lighting.Brightness = OldBrightness; Lighting.ClockTime = OldClockTime; Lighting.GlobalShadows = OldGlobalShadows end end)
CreateCard(FixesPage, "Player highlight ESP", "Highlight other player characters", "Enable", function(button) EspEnabled = not EspEnabled; ToggleState(button, EspEnabled); if EspEnabled then for _, player in ipairs(Players:GetPlayers()) do if player ~= LocalPlayer and player.Character then local highlight = New("Highlight", {Name = "MusaedESP", FillColor = CurrentAccent, OutlineColor = Palette.Text, FillTransparency = 0.5}, player.Character); table.insert(EspHighlights, highlight) end end else for _, highlight in ipairs(EspHighlights) do if highlight.Parent then highlight:Destroy() end end; EspHighlights = {} end end)
CreateCard(FixesPage, "Noclip", "Disable local character collisions", "Enable", function(button) NoclipEnabled = not NoclipEnabled; ToggleState(button, NoclipEnabled); if NoclipEnabled then NoclipConnection = RunService.Stepped:Connect(function() if LocalPlayer.Character then for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end end end) elseif NoclipConnection then NoclipConnection:Disconnect(); NoclipConnection = nil end end)
CreateCard(FixesPage, "Jump boost", "Set local JumpPower to 100", "Enable", function(button) JumpBoostEnabled = not JumpBoostEnabled; ToggleState(button, JumpBoostEnabled); local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.UseJumpPower = true; hum.JumpPower = JumpBoostEnabled and 100 or 50 end end)
CreateCard(FixesPage, "Expanded hitbox", "Preserve original root-part sizes", "Enable", function(button) HitboxEnabled = not HitboxEnabled; ToggleState(button, HitboxEnabled); for _, player in ipairs(Players:GetPlayers()) do if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then local root = player.Character.HumanoidRootPart; if HitboxEnabled then OriginalSizes[player] = root.Size; root.Size = Vector3.new(10, 10, 10); root.Transparency = 0.7; root.CanCollide = false else root.Size = OriginalSizes[player] or root.Size; root.Transparency = 1 end end end end)
CreateCard(FixesPage, "Remove fog", "Set Lighting.FogEnd to a distant value", "Enable", function(button) FogEnabled = not FogEnabled; ToggleState(button, FogEnabled); Lighting.FogEnd = FogEnabled and 9e9 or OldFogEnd end)
CreateCard(FixesPage, "Rejoin", "Teleport back into the current server", "Run", function() pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end) end)

local AccentInput = New("TextBox", {Size = UDim2.new(1, -8, 0, 36), BackgroundColor3 = Palette.Surface2, BorderSizePixel = 0, PlaceholderText = "HEX accent, for example #5BB2A6", Text = "#5BB2A6", TextColor3 = Palette.Text, TextSize = 11, Font = Enum.Font.GothamMedium, ClearTextOnFocus = false, LayoutOrder = 1}, AppearancePage); Corner(AccentInput, 6); Stroke(AccentInput, Palette.Border, 0.15, 1)
local function HexToColor(value)
    local hex = tostring(value or ""):gsub("#", ""); if #hex ~= 6 then return nil end
    local r, g, b = tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
    if not r or not g or not b then return nil end; return Color3.fromRGB(r, g, b)
end
CreateCard(AppearancePage, "Accent color", "Apply a restrained accent across the shell", "Apply", function() local color = HexToColor(AccentInput.Text); if color then UpdateTheme(color) else Notify("Invalid HEX color", Palette.Negative) end end)
local ThemeChoices = {{"Teal", Color3.fromRGB(91,178,166)}, {"Violet", Color3.fromRGB(151,124,190)}, {"Amber", Color3.fromRGB(202,166,94)}, {"Rose", Color3.fromRGB(195,112,126)}}
for _, choice in ipairs(ThemeChoices) do CreateCard(AppearancePage, choice[1], "Use the " .. string.lower(choice[1]) .. " accent", "Apply", function() UpdateTheme(choice[2]) end) end
for index, background in ipairs(Backgrounds) do CreateCard(AppearancePage, "Surface / " .. background.Name, "Switch to a flat, image-free surface palette", "Use", function() ApplySelectedBackground(index) end) end

CreateCard(ToolsPage, "Save position", "Store the current HumanoidRootPart CFrame", "Save", function() local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"); if root then _G.DEVIL_EXTRA = _G.DEVIL_EXTRA or {State = {}}; _G.DEVIL_EXTRA.State = _G.DEVIL_EXTRA.State or {}; _G.DEVIL_EXTRA.State.SavedCFrame = root.CFrame; Notify("Position saved", Palette.Positive) end end)
CreateCard(ToolsPage, "Return position", "Move to the previously stored position", "Return", function() local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart"); local state = _G.DEVIL_EXTRA and _G.DEVIL_EXTRA.State; if root and state and state.SavedCFrame then root.CFrame = state.SavedCFrame; Notify("Returned to saved position", CurrentAccent) else Notify("No saved position", Palette.Negative) end end)
CreateCard(ToolsPage, "FOV 100", "Toggle the local camera field of view", "Toggle", function(button) local camera = workspace.CurrentCamera; local enabled = button:GetAttribute("Enabled") ~= true; button:SetAttribute("Enabled", enabled); ToggleState(button, enabled); if camera then camera.FieldOfView = enabled and 100 or 70 end end)
CreateCard(ToolsPage, "Reset camera", "Restore the camera subject and type", "Reset", function() local camera = workspace.CurrentCamera; local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if camera then camera.CameraType = Enum.CameraType.Custom; camera.CameraSubject = hum; camera.FieldOfView = 70 end end)
CreateCard(ToolsPage, "Server details", "Show the current PlaceId and JobId", "Show", function() Notify("PlaceId: " .. tostring(game.PlaceId) .. "  /  JobId: " .. tostring(game.JobId), CurrentAccent) end)
CreateCard(ToolsPage, "Anti AFK", "Periodically request a local jump", "Enable", function(button) local enabled = button:GetAttribute("Enabled") ~= true; button:SetAttribute("Enabled", enabled); ToggleState(button, enabled); if enabled then task.spawn(function() while button:GetAttribute("Enabled") == true and ScreenGui.Parent do task.wait(45); local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.Jump = true end end end) end end)

local function SetWindowVisible(visible)
    PlayClick(); MainFrame.Visible = true
    if visible then Tween(MainFrame, {Size = UDim2.fromOffset(980, 620)}, 0.22) else Tween(MainFrame, {Size = UDim2.fromOffset(980, 0)}, 0.18); task.delay(0.2, function() if not visible then MainFrame.Visible = false end end) end
end
CloseBtn.MouseButton1Click:Connect(function() SetWindowVisible(false) end)
ToggleBtn.MouseButton1Click:Connect(function() SetWindowVisible(not MainFrame.Visible) end)

CreateCard(SettingsPage, "Interface sounds", "Toggle click and hover sounds", "Toggle", function(button) SoundEnabled = not SoundEnabled; ToggleState(button, SoundEnabled) end)
CreateCard(SettingsPage, "Animations", "Toggle subtle transitions", "Toggle", function(button) AnimationEnabled = not AnimationEnabled; ToggleState(button, AnimationEnabled) end)
CreateCard(SettingsPage, "Background motion", "Keep the shell static or gently moving", "Toggle", function(button) BackgroundMotionEnabled = not BackgroundMotionEnabled; ToggleState(button, BackgroundMotionEnabled) end)
CreateCard(SettingsPage, "Compact mode", "Resize the workspace for smaller screens", "Toggle", function(button) local compact = button:GetAttribute("Enabled") ~= true; button:SetAttribute("Enabled", compact); ToggleState(button, compact); MainFrame.Size = compact and UDim2.fromOffset(760, 500) or UDim2.fromOffset(980, 620) end)
CreateCard(SettingsPage, "Reset preferences", "Restore the default accent and surface", "Reset", function() SoundEnabled = true; AnimationEnabled = true; BackgroundMotionEnabled = true; UpdateTheme(Color3.fromRGB(91,178,166)); ApplySelectedBackground(1); Notify("Preferences reset", CurrentAccent) end)

local function FilterCards(query)
    query = string.lower(query or ""); local found = 0
    for _, item in ipairs(AllCards) do
        local match = query == "" or string.find(string.lower(item.Title), query, 1, true) or string.find(string.lower(item.Desc), query, 1, true)
        item.Card.Visible = match; if match then found += 1 end
    end
    if query ~= "" and found == 0 then Notify("No matching feature", Palette.Muted) end
end
SearchBox:GetPropertyChangedSignal("Text"):Connect(function() FilterCards(SearchBox.Text) end)
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.RightShift then SetWindowVisible(not MainFrame.Visible) end
    if input.KeyCode == Enum.KeyCode.K and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then SearchBox:CaptureFocus() end
end)

local function UpdateUIScale()
    local camera = workspace.CurrentCamera; if not camera then return end
    local viewport = camera.ViewportSize; MainScale.Scale = math.clamp(math.min(viewport.X / 1160, viewport.Y / 760), 0.62, 1.08)
end
if workspace.CurrentCamera then workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateUIScale) end
UpdateUIScale()

local function SaveConfig()
    if type(writefile) ~= "function" then return end
    pcall(function() writefile("MusaedHub_Config_v10.json", HttpService:JSONEncode({r = math.floor(CurrentAccent.R * 255 + 0.5), g = math.floor(CurrentAccent.G * 255 + 0.5), b = math.floor(CurrentAccent.B * 255 + 0.5), bg = SelectedBackground, sound = SoundEnabled, anim = AnimationEnabled, motion = BackgroundMotionEnabled})) end)
end
local function LoadConfig()
    if type(isfile) ~= "function" or type(readfile) ~= "function" then return end
    pcall(function()
        if not isfile("MusaedHub_Config_v10.json") then return end
        local data = HttpService:JSONDecode(readfile("MusaedHub_Config_v10.json"))
        if data.r and data.g and data.b then UpdateTheme(Color3.fromRGB(data.r, data.g, data.b)) end
        if data.bg then ApplySelectedBackground(data.bg) end
        if type(data.sound) == "boolean" then SoundEnabled = data.sound end
        if type(data.anim) == "boolean" then AnimationEnabled = data.anim end
        if type(data.motion) == "boolean" then BackgroundMotionEnabled = data.motion end
    end)
end
_G.MUSAED_THEME_HOOK = function() task.delay(0.4, SaveConfig) end
_G.MUSAED_BG_HOOK = function() task.delay(0.4, SaveConfig) end
LoadConfig()
task.spawn(function() while ScreenGui.Parent do task.wait(8); SaveConfig() end end)

RunService.Heartbeat:Connect(function()
    local elapsed = math.floor(os.clock() - SessionStarted); SessionValue.Text = string.format("SESSION  %02d:%02d", math.floor(elapsed / 60), elapsed % 60)
    if BackgroundMotionEnabled and MainFrame.Visible then MainOverlay.BackgroundTransparency = 0.20 + math.sin(os.clock() * 0.35) * 0.025 end
end)

_G.DEVIL_EXTRA = _G.DEVIL_EXTRA or {Pages = {}, Tabs = {}, State = {}}
_G.DEVIL_EXTRA.Pages = _G.DEVIL_EXTRA.Pages or {}; _G.DEVIL_EXTRA.Tabs = _G.DEVIL_EXTRA.Tabs or {}; _G.DEVIL_EXTRA.State = _G.DEVIL_EXTRA.State or {}
_G.DEVIL_EXTRA.State.CustomAccent = CurrentAccent
_G.DEVIL_EXTRA.State.SavedCFrame = _G.DEVIL_EXTRA.State.SavedCFrame
_G.DEVIL_EXTRA.Notify = Notify
_G.DEVIL_EXTRA.GetCharacter = function() local character = LocalPlayer.Character; return character, character and character:FindFirstChildOfClass("Humanoid"), character and character:FindFirstChild("HumanoidRootPart") end
_G.DEVIL_EXTRA.HexToColor = HexToColor
_G.DEVIL_EXTRA.OpenCommand = function() SearchBox:CaptureFocus() end
_G.DEVIL_EXTRA.Pages.Home = HomePage
_G.DEVIL_EXTRA.Pages.Scripts = ScriptsPage
_G.DEVIL_EXTRA.Pages.Fixes = FixesPage
_G.DEVIL_EXTRA.Pages.Appearance = AppearancePage
_G.DEVIL_EXTRA.Pages.Tools = ToolsPage
_G.DEVIL_EXTRA.Pages.Settings = SettingsPage
_G.DEVIL_EXTRA.Pages.Favorites = FavoritesPage

SelectPage(HomePage)
Notify("DEVIL HUB rebuilt shell ready", CurrentAccent)

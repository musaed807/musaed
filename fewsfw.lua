-- ==========================================
-- DEVIL HUB - DEVIL 3D UI v10 (ثيمات جديدة • معرض خلفيات بالصور • حفظ الإعدادات • FPS/Ping)
-- (نسخة كاملة + DEVIL UI FIX PACK في الآخر)
-- ==========================================
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")

local LocalPlayer = Players.LocalPlayer
local HUB_VERSION = "v10.0.0"
local SessionStarted = os.clock()
local SoundEnabled = true
local AnimationEnabled = true
local BackgroundMotionEnabled = true
local MenuTransparency = 0.12
local Notify

-- ==========================================
-- 1. الصوت وإعداد الحاوية الرئيسية
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MusaedAdvancedHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

if gethui then
    ScreenGui.Parent = gethui()
elseif syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = CoreGui
else
    pcall(function() ScreenGui.Parent = CoreGui end)
    if not ScreenGui.Parent then
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
end

local function CreateUISound(name, soundId, volume)
    local sound = Instance.new("Sound")
    sound.Name = name
    sound.SoundId = "rbxassetid://" .. tostring(soundId)
    sound.Volume = volume
    sound.Parent = ScreenGui
    return sound
end

local ClickSound = CreateUISound("ClickSound", "6895079853", 0.42)
local HoverSound = CreateUISound("HoverSound", "12221967", 0.16)
local SuccessSound = CreateUISound("SuccessSound", "6042053626", 0.38)
local ErrorSound = CreateUISound("ErrorSound", "138090596", 0.28)

local function PlaySound(sound)
    if not SoundEnabled or not sound then return end
    sound:Stop()
    sound:Play()
end

local function PlayClick()
    PlaySound(ClickSound)
end

local function AddButtonMotion(button)
    if not button then return end
    local originalSize = button.Size
    local hoverSize = UDim2.new(originalSize.X.Scale, originalSize.X.Offset + 4, originalSize.Y.Scale, originalSize.Y.Offset + 2)
    button.MouseEnter:Connect(function()
        PlaySound(HoverSound)
        if AnimationEnabled then
            TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = hoverSize
            }):Play()
        end
    end)
    button.MouseLeave:Connect(function()
        if AnimationEnabled then
            TweenService:Create(button, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Size = originalSize
            }):Play()
        end
    end)
end

-- ==========================================
-- 2. محرك الثيمات (Theme Engine)
-- ==========================================
local CurrentAccent = Color3.fromRGB(52, 182, 189)

local Backgrounds = {
    {Name = "Neon City", Id = "3445892210", Kind = "Image"},
    {Name = "Dark Matrix", Id = "562372164", Kind = "Image"},
    {Name = "Cyber Blue", Id = "8027497475", Kind = "Image"},
    {Name = "Phantom", Id = "1891941984", Kind = "Image"},

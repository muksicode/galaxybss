--[[
    ServerHop - Minimal Dark UI
    main.lua
    RightShift = toggle panel
    R = hop (same server / rejoin current JobId)
]]

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId
local JobId = game.JobId

-- Config
local THEME = {
    bg       = Color3.fromRGB(18, 18, 22),
    panel    = Color3.fromRGB(28, 28, 34),
    accent   = Color3.fromRGB(140, 140, 155),
    text     = Color3.fromRGB(220, 220, 230),
    textDim  = Color3.fromRGB(140, 140, 150),
    border   = Color3.fromRGB(45, 45, 55),
    hover    = Color3.fromRGB(38, 38, 46),
    danger   = Color3.fromRGB(180, 70, 70),
}

local function makeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function makeStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.border
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function tween(obj, props, time, style, dir)
    local t = TweenService:Create(
        obj,
        TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    t:Play()
    return t
end

-- Clean previous UI
pcall(function()
    local old = CoreGui:FindFirstChild("ServerHopUI")
    if old then old:Destroy() end
end)

-- Root
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ServerHopUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = CoreGui

-- Main frame
local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0, 220, 0, 120)
Main.Position = UDim2.new(0.5, -110, 0.5, -60)
Main.BackgroundColor3 = THEME.bg
Main.BorderSizePixel = 0
Main.Visible = true
Main.Parent = ScreenGui
makeCorner(Main, 8)
makeStroke(Main, THEME.border, 1)

-- Drag
local dragging, dragStart, startPos
Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Title bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 32)
TitleBar.BackgroundColor3 = THEME.panel
TitleBar.BorderSizePixel = 0
TitleBar.Parent = Main
makeCorner(TitleBar, 8)

local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1, 0, 0, 10)
TitleFix.Position = UDim2.new(0, 0, 1, -10)
TitleFix.BackgroundColor3 = THEME.panel
TitleFix.BorderSizePixel = 0
TitleFix.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "server hop"
Title.Font = Enum.Font.GothamMedium
Title.TextSize = 13
Title.TextColor3 = THEME.text
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 24, 0, 24)
CloseBtn.Position = UDim2.new(1, -28, 0.5, -12)
CloseBtn.BackgroundColor3 = THEME.bg
CloseBtn.BorderSizePixel = 0
CloseBtn.Text = "×"
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 16
CloseBtn.TextColor3 = THEME.textDim
CloseBtn.Parent = TitleBar
makeCorner(CloseBtn, 4)

CloseBtn.MouseEnter:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = THEME.danger, TextColor3 = THEME.text})
end)
CloseBtn.MouseLeave:Connect(function()
    tween(CloseBtn, {BackgroundColor3 = THEME.bg, TextColor3 = THEME.textDim})
end)

-- Content
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -24, 1, -48)
Content.Position = UDim2.new(0, 12, 0, 40)
Content.BackgroundTransparency = 1
Content.Parent = Main

local Status = Instance.new("TextLabel")
Status.Size = UDim2.new(1, 0, 0, 18)
Status.BackgroundTransparency = 1
Status.Text = "ready  ·  same server"
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextColor3 = THEME.textDim
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Content

local HopBtn = Instance.new("TextButton")
HopBtn.Size = UDim2.new(1, 0, 0, 34)
HopBtn.Position = UDim2.new(0, 0, 0, 28)
HopBtn.BackgroundColor3 = THEME.panel
HopBtn.BorderSizePixel = 0
HopBtn.Text = "hop"
HopBtn.Font = Enum.Font.GothamMedium
HopBtn.TextSize = 13
HopBtn.TextColor3 = THEME.text
HopBtn.AutoButtonColor = false
HopBtn.Parent = Content
makeCorner(HopBtn, 6)
makeStroke(HopBtn, THEME.border, 1)

HopBtn.MouseEnter:Connect(function()
    tween(HopBtn, {BackgroundColor3 = THEME.hover})
end)
HopBtn.MouseLeave:Connect(function()
    tween(HopBtn, {BackgroundColor3 = THEME.panel})
end)

local hopping = false
local panelOpen = true

local function setStatus(text, color)
    Status.Text = text
    if color then Status.TextColor3 = color end
end

local function togglePanel()
    panelOpen = not panelOpen
    if panelOpen then
        Main.Visible = true
        tween(Main, {BackgroundTransparency = 0}, 0.15)
    else
        tween(Main, {BackgroundTransparency = 1}, 0.12)
        task.delay(0.12, function()
            if not panelOpen then
                Main.Visible = false
            end
        end)
    end
end

CloseBtn.MouseButton1Click:Connect(function()
    if panelOpen then
        togglePanel()
    end
end)

local function serverHop()
    if hopping then return end
    hopping = true
    setStatus("rejoining...", THEME.accent)
    HopBtn.Text = "..."
    
    task.spawn(function()
        -- Same server: teleport to current JobId
        local ok = pcall(function()
            TeleportService:TeleportToPlaceInstance(PlaceId, JobId, LocalPlayer)
        end)
        
        if not ok then
            -- Fallback: plain place teleport (may land same instance)
            local ok2 = pcall(function()
                TeleportService:Teleport(PlaceId, LocalPlayer)
            end)
            if not ok2 then
                setStatus("failed", THEME.danger)
                HopBtn.Text = "hop"
                hopping = false
            end
        end
        -- On success player leaves, no reset needed
    end)
end

HopBtn.MouseButton1Click:Connect(serverHop)

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        togglePanel()
    elseif input.KeyCode == Enum.KeyCode.R then
        if panelOpen then
            serverHop()
        end
    end
end)

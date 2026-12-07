--[[
    galaxyhop - Minimal Dark UI
    main.lua
    RightShift = toggle panel
    Mode: same / random
    Random preference: low pop / high pop
    Auto re-executes after every hop
]]

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlaceId = game.PlaceId
local JobId = game.JobId

-- Persist across teleports
local SCRIPT_URL = "https://raw.githubusercontent.com/muksicode/galaxyhop/main/main.lua"
pcall(function()
    queue_on_teleport(([[
        loadstring(game:HttpGet("%s"))()
    ]]):format(SCRIPT_URL))
end)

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
Main.Size = UDim2.new(0, 220, 0, 186)
Main.Position = UDim2.new(0.5, -110, 0.5, -93)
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
Title.Text = "galaxyhop"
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
Status.Size = UDim2.new(1, 0, 0, 16)
Status.BackgroundTransparency = 1
Status.Text = "ready"
Status.Font = Enum.Font.Gotham
Status.TextSize = 11
Status.TextColor3 = THEME.textDim
Status.TextXAlignment = Enum.TextXAlignment.Left
Status.Parent = Content

-- Mode row
local ModeRow = Instance.new("Frame")
ModeRow.Size = UDim2.new(1, 0, 0, 28)
ModeRow.Position = UDim2.new(0, 0, 0, 22)
ModeRow.BackgroundTransparency = 1
ModeRow.Parent = Content

local mode = "same" -- "same" | "random"
local popPref = "low" -- "low" | "high"

local SameBtn = Instance.new("TextButton")
SameBtn.Size = UDim2.new(0.5, -4, 1, 0)
SameBtn.Position = UDim2.new(0, 0, 0, 0)
SameBtn.BackgroundColor3 = THEME.hover
SameBtn.BorderSizePixel = 0
SameBtn.Text = "same"
SameBtn.Font = Enum.Font.GothamMedium
SameBtn.TextSize = 12
SameBtn.TextColor3 = THEME.text
SameBtn.AutoButtonColor = false
SameBtn.Parent = ModeRow
makeCorner(SameBtn, 5)
makeStroke(SameBtn, THEME.border, 1)

local RandomBtn = Instance.new("TextButton")
RandomBtn.Size = UDim2.new(0.5, -4, 1, 0)
RandomBtn.Position = UDim2.new(0.5, 4, 0, 0)
RandomBtn.BackgroundColor3 = THEME.panel
RandomBtn.BorderSizePixel = 0
RandomBtn.Text = "random"
RandomBtn.Font = Enum.Font.GothamMedium
RandomBtn.TextSize = 12
RandomBtn.TextColor3 = THEME.textDim
RandomBtn.AutoButtonColor = false
RandomBtn.Parent = ModeRow
makeCorner(RandomBtn, 5)
makeStroke(RandomBtn, THEME.border, 1)

-- Pop preference row
local PopRow = Instance.new("Frame")
PopRow.Size = UDim2.new(1, 0, 0, 28)
PopRow.Position = UDim2.new(0, 0, 0, 56)
PopRow.BackgroundTransparency = 1
PopRow.Visible = false
PopRow.Parent = Content

local LowBtn = Instance.new("TextButton")
LowBtn.Size = UDim2.new(0.5, -4, 1, 0)
LowBtn.Position = UDim2.new(0, 0, 0, 0)
LowBtn.BackgroundColor3 = THEME.hover
LowBtn.BorderSizePixel = 0
LowBtn.Text = "low pop"
LowBtn.Font = Enum.Font.GothamMedium
LowBtn.TextSize = 12
LowBtn.TextColor3 = THEME.text
LowBtn.AutoButtonColor = false
LowBtn.Parent = PopRow
makeCorner(LowBtn, 5)
makeStroke(LowBtn, THEME.border, 1)

local HighBtn = Instance.new("TextButton")
HighBtn.Size = UDim2.new(0.5, -4, 1, 0)
HighBtn.Position = UDim2.new(0.5, 4, 0, 0)
HighBtn.BackgroundColor3 = THEME.panel
HighBtn.BorderSizePixel = 0
HighBtn.Text = "high pop"
HighBtn.Font = Enum.Font.GothamMedium
HighBtn.TextSize = 12
HighBtn.TextColor3 = THEME.textDim
HighBtn.AutoButtonColor = false
HighBtn.Parent = PopRow
makeCorner(HighBtn, 5)
makeStroke(HighBtn, THEME.border, 1)

local HopBtn = Instance.new("TextButton")
HopBtn.Size = UDim2.new(1, 0, 0, 34)
HopBtn.Position = UDim2.new(0, 0, 0, 58)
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
    if color then Status.TextColor3 = color else Status.TextColor3 = THEME.textDim end
end

local function layoutForMode()
    if mode == "random" then
        PopRow.Visible = true
        HopBtn.Position = UDim2.new(0, 0, 0, 92)
        Main.Size = UDim2.new(0, 220, 0, 186)
    else
        PopRow.Visible = false
        HopBtn.Position = UDim2.new(0, 0, 0, 58)
        Main.Size = UDim2.new(0, 220, 0, 148)
    end
end

local function updateModeUI()
    if mode == "same" then
        SameBtn.BackgroundColor3 = THEME.hover
        SameBtn.TextColor3 = THEME.text
        RandomBtn.BackgroundColor3 = THEME.panel
        RandomBtn.TextColor3 = THEME.textDim
    else
        RandomBtn.BackgroundColor3 = THEME.hover
        RandomBtn.TextColor3 = THEME.text
        SameBtn.BackgroundColor3 = THEME.panel
        SameBtn.TextColor3 = THEME.textDim
    end
    layoutForMode()
end

local function updatePopUI()
    if popPref == "low" then
        LowBtn.BackgroundColor3 = THEME.hover
        LowBtn.TextColor3 = THEME.text
        HighBtn.BackgroundColor3 = THEME.panel
        HighBtn.TextColor3 = THEME.textDim
    else
        HighBtn.BackgroundColor3 = THEME.hover
        HighBtn.TextColor3 = THEME.text
        LowBtn.BackgroundColor3 = THEME.panel
        LowBtn.TextColor3 = THEME.textDim
    end
end

SameBtn.MouseButton1Click:Connect(function()
    mode = "same"
    updateModeUI()
    setStatus("mode: same server")
end)

RandomBtn.MouseButton1Click:Connect(function()
    mode = "random"
    updateModeUI()
    setStatus("mode: random · " .. popPref .. " pop")
end)

LowBtn.MouseButton1Click:Connect(function()
    popPref = "low"
    updatePopUI()
    setStatus("prefer: low population")
end)

HighBtn.MouseButton1Click:Connect(function()
    popPref = "high"
    updatePopUI()
    setStatus("prefer: high population")
end)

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

local function getServers()
    local servers = {}
    local cursor = ""
    local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(PlaceId)

    while true do
        local fullUrl = url
        if cursor ~= "" then
            fullUrl = url .. "&cursor=" .. cursor
        end

        local success, result = pcall(function()
            return game:HttpGet(fullUrl)
        end)

        if not success then
            return nil, "request failed"
        end

        local data
        success, data = pcall(function()
            return HttpService:JSONDecode(result)
        end)

        if not success or not data or not data.data then
            return nil, "parse failed"
        end

        for _, server in ipairs(data.data) do
            if server.playing < server.maxPlayers and server.id ~= game.JobId then
                table.insert(servers, server)
            end
        end

        if data.nextPageCursor then
            cursor = data.nextPageCursor
        else
            break
        end

        if #servers > 60 then break end
    end

    return servers
end

local function serverHop()
    if hopping then return end
    hopping = true
    HopBtn.Text = "..."

    task.spawn(function()
        -- Re-queue so it survives the hop
        pcall(function()
            queue_on_teleport(([[
                loadstring(game:HttpGet("%s"))()
            ]]):format(SCRIPT_URL))
        end)

        if mode == "same" then
            setStatus("rejoining...", THEME.accent)
            local ok = pcall(function()
                TeleportService:TeleportToPlaceInstance(PlaceId, JobId, LocalPlayer)
            end)
            if not ok then
                local ok2 = pcall(function()
                    TeleportService:Teleport(PlaceId, LocalPlayer)
                end)
                if not ok2 then
                    setStatus("failed", THEME.danger)
                    HopBtn.Text = "hop"
                    hopping = false
                end
            end
        else
            setStatus("searching...", THEME.accent)
            local servers, err = getServers()
            if not servers or #servers == 0 then
                setStatus(err or "no servers", THEME.danger)
                HopBtn.Text = "hop"
                hopping = false
                return
            end

            if popPref == "low" then
                table.sort(servers, function(a, b)
                    return a.playing < b.playing
                end)
            else
                table.sort(servers, function(a, b)
                    return a.playing > b.playing
                end)
            end

            local pool = math.min(8, #servers)
            local target = servers[math.random(1, pool)]
            setStatus("hopping → " .. target.playing .. "p", THEME.accent)

            local ok = pcall(function()
                TeleportService:TeleportToPlaceInstance(PlaceId, target.id, LocalPlayer)
            end)
            if not ok then
                setStatus("failed", THEME.danger)
                HopBtn.Text = "hop"
                hopping = false
            end
        end
    end)
end

HopBtn.MouseButton1Click:Connect(serverHop)

-- Keybinds
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        togglePanel()
    end
end)

-- Init
updateModeUI()
updatePopUI()

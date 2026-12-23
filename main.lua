local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera

for _, name in ipairs({"GKHubGui", "GameUi", "NexusGui"}) do
    local old = playerGui:FindFirstChild(name)
    if old then old:Destroy() end
end

local Themes = {
    Dark = {
        TitleBar = Color3.fromRGB(24, 24, 24),
        Main = Color3.fromRGB(30, 30, 30),
        TabBar = Color3.fromRGB(26, 26, 26),
        TabActive = Color3.fromRGB(36, 36, 36),
        Card = Color3.fromRGB(40, 40, 40),
        CardHover = Color3.fromRGB(46, 46, 46),
        Input = Color3.fromRGB(48, 48, 48),
        Track = Color3.fromRGB(55, 55, 55),
        Accent = Color3.fromRGB(88, 140, 220),
        AccentDim = Color3.fromRGB(60, 100, 165),
        AccentSoft = Color3.fromRGB(120, 165, 235),
        TextPrimary = Color3.fromRGB(235, 235, 235),
        TextSecondary = Color3.fromRGB(160, 160, 160),
        TextMuted = Color3.fromRGB(110, 110, 110),
        TextAccent = Color3.fromRGB(140, 175, 230),
        Danger = Color3.fromRGB(176, 96, 112),
        Knob = Color3.fromRGB(245, 245, 245),
        Border = Color3.fromRGB(50, 50, 50),
        IconColor = Color3.fromRGB(150, 180, 230),
    },
    Light = {
        TitleBar = Color3.fromRGB(245, 245, 247),
        Main = Color3.fromRGB(235, 235, 238),
        TabBar = Color3.fromRGB(240, 240, 243),
        TabActive = Color3.fromRGB(255, 255, 255),
        Card = Color3.fromRGB(255, 255, 255),
        CardHover = Color3.fromRGB(248, 248, 250),
        Input = Color3.fromRGB(242, 242, 245),
        Track = Color3.fromRGB(210, 210, 215),
        Accent = Color3.fromRGB(70, 120, 210),
        AccentDim = Color3.fromRGB(55, 100, 180),
        AccentSoft = Color3.fromRGB(100, 145, 220),
        TextPrimary = Color3.fromRGB(30, 30, 35),
        TextSecondary = Color3.fromRGB(100, 100, 110),
        TextMuted = Color3.fromRGB(140, 140, 150),
        TextAccent = Color3.fromRGB(60, 110, 190),
        Danger = Color3.fromRGB(184, 90, 104),
        Knob = Color3.fromRGB(255, 255, 255),
        Border = Color3.fromRGB(220, 220, 225),
        IconColor = Color3.fromRGB(90, 100, 140),
    },
}

local CurrentThemeName = "Dark"
local Theme = Themes.Dark

local FRAME_WIDTH = 360
local FRAME_HEIGHT = 490
local BAR_HEIGHT = 38
local TAB_HEIGHT = 34
local OriginalWalkSpeed = 16

local Cheats = {
    ESP = {Enabled = false},
    Fly = {Enabled = false, Speed = 70},
    SuperJump = {Enabled = false, Power = 100},
    Speed = {Enabled = false, Value = 50},
    Noclip = {Enabled = false},
    InfiniteJump = {Enabled = false},
    Fullbright = {Enabled = false},
    ClickTP = {Enabled = false},
}

local Aimbot = {
    Enabled = false,
    SilentAim = true,
    FOV = 220,
    ShowFOV = true,
    Smoothness = 0.04,
    Prediction = 0.22,
    TargetPart = "Head",
    VisibleCheck = false,
    StickyTarget = true,
    MaxDistance = 1200,
    FOVCircle = nil,
    CurrentTarget = nil,
    SilentPart = nil,
    SilentPos = nil,
}

local Triggerbot = {
    Enabled = false,
    Delay = 0.03,
    OnlyWhenAimbot = true,
    HoldMode = false,
}

local noclipConnection = nil
local TargetPlayer = nil
local AttachConnection = nil
local flyConnection = nil
local jumpConn = nil
local ESPObjects = {}
local HasDrawing = false
local CurrentTab = "Universal"
local Tabs = {}
local TabButtons = {}
local ThemedElements = {}
local triggerConn = nil
local lastShot = 0

local function RegisterTheme(inst, prop, key)
    table.insert(ThemedElements, {inst = inst, prop = prop, key = key})
end

pcall(function()
    local test = Drawing.new("Line")
    test:Remove()
    HasDrawing = true
end)

local function getChar()
    return player.Character
end

local function getRoot()
    local char = getChar()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHum()
    local char = getChar()
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function worldToScreen(pos)
    local screenPos, onScreen = Camera:WorldToViewportPoint(pos)
    return Vector2.new(screenPos.X, screenPos.Y), onScreen and screenPos.Z > 0
end

local function getTeamColor(plr)
    if plr.Team and plr.Team.TeamColor then
        return plr.Team.TeamColor.Color
    end
    return Color3.fromRGB(176, 96, 112)
end

local function ClearChildren(parent)
    for _, c in ipairs(parent:GetChildren()) do
        if not c:IsA("UICorner") and not c:IsA("UIListLayout") and not c:IsA("UIPadding") then
            c:Destroy()
        end
    end
end

local function BuildSunIcon(container, color)
    ClearChildren(container)
    local core = Instance.new("Frame")
    core.Name = "Core"
    core.Size = UDim2.new(0, 10, 0, 10)
    core.Position = UDim2.new(0.5, -5, 0.5, -5)
    core.BackgroundColor3 = color
    core.BorderSizePixel = 0
    core.Parent = container
    Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)
    RegisterTheme(core, "BackgroundColor3", "IconColor")
    local dist = 8
    for i = 0, 7 do
        local angle = math.rad(i * 45)
        local ray = Instance.new("Frame")
        ray.Name = "Ray" .. i
        ray.Size = UDim2.new(0, 2, 0, 4)
        ray.AnchorPoint = Vector2.new(0.5, 0.5)
        ray.Position = UDim2.new(0.5, math.cos(angle) * dist, 0.5, math.sin(angle) * dist)
        ray.BackgroundColor3 = color
        ray.BorderSizePixel = 0
        ray.Rotation = i * 45
        ray.Parent = container
        Instance.new("UICorner", ray).CornerRadius = UDim.new(1, 0)
        RegisterTheme(ray, "BackgroundColor3", "IconColor")
    end
end

local function BuildMoonIcon(container, color)
    ClearChildren(container)
    local moon = Instance.new("Frame")
    moon.Name = "Moon"
    moon.Size = UDim2.new(0, 14, 0, 14)
    moon.Position = UDim2.new(0.5, -6, 0.5, -7)
    moon.BackgroundColor3 = color
    moon.BorderSizePixel = 0
    moon.Parent = container
    Instance.new("UICorner", moon).CornerRadius = UDim.new(1, 0)
    RegisterTheme(moon, "BackgroundColor3", "IconColor")
    local cutout = Instance.new("Frame")
    cutout.Name = "Cutout"
    cutout.Size = UDim2.new(0, 12, 0, 12)
    cutout.Position = UDim2.new(0.5, -2, 0.5, -8)
    cutout.BackgroundColor3 = Theme.TitleBar
    cutout.BorderSizePixel = 0
    cutout.Parent = container
    Instance.new("UICorner", cutout).CornerRadius = UDim.new(1, 0)
    RegisterTheme(cutout, "BackgroundColor3", "TitleBar")
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GKHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = playerGui

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(0, FRAME_WIDTH, 0, BAR_HEIGHT)
TitleBar.Position = UDim2.new(0.5, -FRAME_WIDTH / 2, 0.12, 0)
TitleBar.BackgroundColor3 = Theme.TitleBar
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ClipsDescendants = true
TitleBar.Parent = ScreenGui
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 10)
RegisterTheme(TitleBar, "BackgroundColor3", "TitleBar")

local BarBottomFix = Instance.new("Frame")
BarBottomFix.Size = UDim2.new(1, 0, 0.5, 0)
BarBottomFix.Position = UDim2.new(0, 0, 0.5, 0)
BarBottomFix.BackgroundColor3 = Theme.TitleBar
BarBottomFix.BorderSizePixel = 0
BarBottomFix.Parent = TitleBar
RegisterTheme(BarBottomFix, "BackgroundColor3", "TitleBar")

local Maintitle = Instance.new("TextLabel")
Maintitle.Size = UDim2.new(1, -100, 1, 0)
Maintitle.Position = UDim2.new(0, 14, 0, 0)
Maintitle.BackgroundTransparency = 1
Maintitle.Text = "GK Hub"
Maintitle.TextColor3 = Theme.TextPrimary
Maintitle.TextSize = 15
Maintitle.Font = Enum.Font.GothamBold
Maintitle.TextXAlignment = Enum.TextXAlignment.Left
Maintitle.Parent = TitleBar
RegisterTheme(Maintitle, "TextColor3", "TextPrimary")

local ThemeBtn = Instance.new("TextButton")
ThemeBtn.Name = "ThemeBtn"
ThemeBtn.Size = UDim2.new(0, 28, 0, 28)
ThemeBtn.Position = UDim2.new(1, -90, 0.5, -14)
ThemeBtn.BackgroundTransparency = 1
ThemeBtn.Text = ""
ThemeBtn.AutoButtonColor = false
ThemeBtn.Parent = TitleBar

local IconContainer = Instance.new("Frame")
IconContainer.Name = "IconContainer"
IconContainer.Size = UDim2.new(0, 22, 0, 22)
IconContainer.Position = UDim2.new(0.5, -11, 0.5, -11)
IconContainer.BackgroundTransparency = 1
IconContainer.ClipsDescendants = false
IconContainer.Parent = ThemeBtn
BuildSunIcon(IconContainer, Theme.IconColor)

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Size = UDim2.new(0, 28, 0, 28)
MinimizeButton.Position = UDim2.new(1, -58, 0.5, -14)
MinimizeButton.BackgroundTransparency = 1
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Theme.TextSecondary
MinimizeButton.TextSize = 20
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.AutoButtonColor = false
MinimizeButton.Parent = TitleBar
RegisterTheme(MinimizeButton, "TextColor3", "TextSecondary")

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 28, 0, 28)
CloseButton.Position = UDim2.new(1, -30, 0.5, -14)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "×"
CloseButton.TextColor3 = Theme.TextSecondary
CloseButton.TextSize = 20
CloseButton.Font = Enum.Font.Gotham
CloseButton.AutoButtonColor = false
CloseButton.Parent = TitleBar
RegisterTheme(CloseButton, "TextColor3", "TextSecondary")

MinimizeButton.MouseEnter:Connect(function() MinimizeButton.TextColor3 = Theme.TextPrimary end)
MinimizeButton.MouseLeave:Connect(function() MinimizeButton.TextColor3 = Theme.TextSecondary end)
CloseButton.MouseEnter:Connect(function() CloseButton.TextColor3 = Theme.Danger end)
CloseButton.MouseLeave:Connect(function() CloseButton.TextColor3 = Theme.TextSecondary end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, FRAME_WIDTH, 0, FRAME_HEIGHT)
MainFrame.Position = UDim2.new(0.5, -FRAME_WIDTH / 2, 0.12, BAR_HEIGHT)
MainFrame.BackgroundColor3 = Theme.Main
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)
RegisterTheme(MainFrame, "BackgroundColor3", "Main")

local MainTopFix = Instance.new("Frame")
MainTopFix.Size = UDim2.new(1, 0, 0, 12)
MainTopFix.Position = UDim2.new(0, 0, 0, 0)
MainTopFix.BackgroundColor3 = Theme.Main
MainTopFix.BorderSizePixel = 0
MainTopFix.ZIndex = 0
MainTopFix.Parent = MainFrame
RegisterTheme(MainTopFix, "BackgroundColor3", "Main")

local TabBar = Instance.new("Frame")
TabBar.Name = "TabBar"
TabBar.Size = UDim2.new(1, 0, 0, TAB_HEIGHT)
TabBar.Position = UDim2.new(0, 0, 0, 0)
TabBar.BackgroundColor3 = Theme.TabBar
TabBar.BorderSizePixel = 0
TabBar.ZIndex = 5
TabBar.Parent = MainFrame
RegisterTheme(TabBar, "BackgroundColor3", "TabBar")

local ContentHolder = Instance.new("Frame")
ContentHolder.Name = "ContentHolder"
ContentHolder.Size = UDim2.new(1, 0, 1, -TAB_HEIGHT)
ContentHolder.Position = UDim2.new(0, 0, 0, TAB_HEIGHT)
ContentHolder.BackgroundTransparency = 1
ContentHolder.ClipsDescendants = true
ContentHolder.ZIndex = 1
ContentHolder.Parent = MainFrame

local tabCount = 0
local tabButtonWidth = FRAME_WIDTH / 2

local function ApplyTheme(name)
    CurrentThemeName = name
    Theme = Themes[name]
    for _, entry in ipairs(ThemedElements) do
        if entry.inst and entry.inst.Parent then
            local val
            if type(entry.key) == "function" then
                val = entry.key()
            else
                val = Theme[entry.key]
            end
            if val then
                pcall(function() entry.inst[entry.prop] = val end)
            end
        end
    end
    if name == "Dark" then
        BuildSunIcon(IconContainer, Theme.IconColor)
    else
        BuildMoonIcon(IconContainer, Theme.IconColor)
    end
    if type(setTargetPartMode) == "function" then
        setTargetPartMode(Aimbot.TargetPart)
    end
end

ThemeBtn.MouseButton1Click:Connect(function()
    ApplyTheme((CurrentThemeName == "Dark") and "Light" or "Dark")
end)

local function CreateTab(name, order)
    tabCount = tabCount + 1
    local index = tabCount - 1

    local btn = Instance.new("TextButton")
    btn.Name = name
    btn.Size = UDim2.new(0, tabButtonWidth, 1, 0)
    btn.Position = UDim2.new(0, index * tabButtonWidth, 0, 0)
    btn.BackgroundColor3 = Theme.TabBar
    btn.BorderSizePixel = 0
    btn.Text = name
    btn.TextColor3 = Theme.TextSecondary
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamBold
    btn.AutoButtonColor = false
    btn.ZIndex = 6
    btn.Parent = TabBar
    RegisterTheme(btn, "BackgroundColor3", "TabBar")
    RegisterTheme(btn, "TextColor3", "TextSecondary")

    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.new(0.5, 0, 0, 2)
    indicator.Position = UDim2.new(0.25, 0, 1, -2)
    indicator.BackgroundColor3 = Theme.Accent
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.ZIndex = 7
    indicator.Parent = btn
    Instance.new("UICorner", indicator).CornerRadius = UDim.new(1, 0)
    RegisterTheme(indicator, "BackgroundColor3", "Accent")

    local page = Instance.new("ScrollingFrame")
    page.Name = name .. "Page"
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Theme.TextMuted
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 2
    page.Parent = ContentHolder
    RegisterTheme(page, "ScrollBarImageColor3", "TextMuted")

    local list = Instance.new("UIListLayout")
    list.Padding = UDim.new(0, 7)
    list.SortOrder = Enum.SortOrder.LayoutOrder
    list.Parent = page

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 10)
    pad.PaddingBottom = UDim.new(0, 14)
    pad.PaddingLeft = UDim.new(0, 10)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = page

    Tabs[name] = page
    TabButtons[name] = btn

    btn.MouseButton1Click:Connect(function()
        for tName, tPage in pairs(Tabs) do
            tPage.Visible = (tName == name)
            local tBtn = TabButtons[tName]
            local active = (tName == name)
            tBtn.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
            tBtn.BackgroundColor3 = active and Theme.TabActive or Theme.TabBar
            tBtn.Indicator.Visible = active
        end
        CurrentTab = name
    end)

    return page
end

local function CreateSection(parent, title)
    local section = Instance.new("TextLabel")
    section.Size = UDim2.new(1, 0, 0, 20)
    section.BackgroundTransparency = 1
    section.Text = title
    section.TextColor3 = Theme.TextMuted
    section.TextSize = 11
    section.Font = Enum.Font.GothamBold
    section.TextXAlignment = Enum.TextXAlignment.Left
    section.Parent = parent
    RegisterTheme(section, "TextColor3", "TextMuted")
    return section
end

local function CreateToggle(parent, text, default, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 38)
    frame.BackgroundColor3 = Theme.Card
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    RegisterTheme(frame, "BackgroundColor3", "Card")

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -58, 1, 0)
    label.Position = UDim2.new(0, 12, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.TextPrimary
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    RegisterTheme(label, "TextColor3", "TextPrimary")

    local switch = Instance.new("Frame")
    switch.Size = UDim2.new(0, 38, 0, 20)
    switch.Position = UDim2.new(1, -48, 0.5, -10)
    switch.BackgroundColor3 = default and Theme.Accent or Theme.Track
    switch.BorderSizePixel = 0
    switch.Parent = frame
    Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = default and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
    knob.BackgroundColor3 = Theme.Knob
    knob.BorderSizePixel = 0
    knob.Parent = switch
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    RegisterTheme(knob, "BackgroundColor3", "Knob")

    local state = default
    local function update()
        local tInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        TweenService:Create(switch, tInfo, {BackgroundColor3 = state and Theme.Accent or Theme.Track}):Play()
        TweenService:Create(knob, tInfo, {
            Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if callback then callback(state) end
    end

    RegisterTheme(switch, "BackgroundColor3", function()
        return state and Theme.Accent or Theme.Track
    end)

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            state = not state
            update()
        end
    end)

    return frame
end

local function CreateSlider(parent, text, min, max, default, step, callback)
    step = step or 1
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 56)
    frame.BackgroundColor3 = Theme.Card
    frame.BorderSizePixel = 0
    frame.Parent = parent
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    RegisterTheme(frame, "BackgroundColor3", "Card")

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.62, 0, 0, 20)
    label.Position = UDim2.new(0, 12, 0, 7)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Theme.TextPrimary
    label.TextSize = 13
    label.Font = Enum.Font.Gotham
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    RegisterTheme(label, "TextColor3", "TextPrimary")

    local valueLabel = Instance.new("TextLabel")
    valueLabel.Size = UDim2.new(0.32, 0, 0, 20)
    valueLabel.Position = UDim2.new(0.66, 0, 0, 7)
    valueLabel.BackgroundTransparency = 1
    valueLabel.Text = tostring(default)
    valueLabel.TextColor3 = Theme.TextAccent
    valueLabel.TextSize = 13
    valueLabel.Font = Enum.Font.GothamBold
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Parent = frame
    RegisterTheme(valueLabel, "TextColor3", "TextAccent")

    local trackContainer = Instance.new("Frame")
    trackContainer.Size = UDim2.new(1, -24, 0, 18)
    trackContainer.Position = UDim2.new(0, 12, 0, 30)
    trackContainer.BackgroundTransparency = 1
    trackContainer.Parent = frame

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, 0, 0, 5)
    track.Position = UDim2.new(0, 0, 0.5, -2.5)
    track.BackgroundColor3 = Theme.Track
    track.BorderSizePixel = 0
    track.Parent = trackContainer
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    RegisterTheme(track, "BackgroundColor3", "Track")

    local pct0 = (default - min) / (max - min)
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(pct0, 0, 1, 0)
    fill.BackgroundColor3 = Theme.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    RegisterTheme(fill, "BackgroundColor3", "Accent")

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 13, 0, 13)
    knob.Position = UDim2.new(pct0, -6.5, 0.5, -6.5)
    knob.BackgroundColor3 = Theme.Knob
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = track
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    RegisterTheme(knob, "BackgroundColor3", "Knob")

    local knobRing = Instance.new("Frame")
    knobRing.Size = UDim2.new(0, 17, 0, 17)
    knobRing.Position = UDim2.new(0.5, -8.5, 0.5, -8.5)
    knobRing.BackgroundColor3 = Theme.Accent
    knobRing.BackgroundTransparency = 0.7
    knobRing.BorderSizePixel = 0
    knobRing.ZIndex = 1
    knobRing.Parent = knob
    Instance.new("UICorner", knobRing).CornerRadius = UDim.new(1, 0)
    RegisterTheme(knobRing, "BackgroundColor3", "Accent")

    local value = default
    local dragging = false

    local function formatValue(v)
        if step < 1 then return string.format("%.2f", v) end
        return tostring(v)
    end

    local function setValue(v)
        v = math.clamp(v, min, max)
        v = math.floor(v / step + 0.5) * step
        if step < 1 then
            v = math.floor(v * 1000 + 0.5) / 1000
        end
        value = v
        local pct = (v - min) / (max - min)
        valueLabel.Text = formatValue(v)
        fill.Size = UDim2.new(pct, 0, 1, 0)
        knob.Position = UDim2.new(pct, -6.5, 0.5, -6.5)
        if callback then callback(v) end
    end

    local function updateFromInput(inputPos)
        local rel = math.clamp((inputPos.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        setValue(min + rel * (max - min))
    end

    trackContainer.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromInput(input.Position)
            TweenService:Create(knobRing, TweenInfo.new(0.1), {BackgroundTransparency = 0.35}):Play()
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input.Position)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                dragging = false
                TweenService:Create(knobRing, TweenInfo.new(0.15), {BackgroundTransparency = 0.7}):Play()
            end
        end
    end)

    return frame
end

local UniversalPage = CreateTab("Universal", 1)

Tabs["Universal"].Visible = true
TabButtons["Universal"].TextColor3 = Theme.TextPrimary
TabButtons["Universal"].BackgroundColor3 = Theme.TabActive
TabButtons["Universal"].Indicator.Visible = true

CreateSection(UniversalPage, "  PLAYER CONTROL")

local TeleportSection = Instance.new("Frame")
TeleportSection.Size = UDim2.new(1, 0, 0, 168)
TeleportSection.BackgroundColor3 = Theme.Card
TeleportSection.BorderSizePixel = 0
TeleportSection.Parent = UniversalPage
Instance.new("UICorner", TeleportSection).CornerRadius = UDim.new(0, 8)
RegisterTheme(TeleportSection, "BackgroundColor3", "Card")

local PlayerList = Instance.new("ScrollingFrame")
PlayerList.Size = UDim2.new(1, -12, 1, -12)
PlayerList.Position = UDim2.new(0, 6, 0, 6)
PlayerList.BackgroundTransparency = 1
PlayerList.BorderSizePixel = 0
PlayerList.ScrollBarThickness = 3
PlayerList.ScrollBarImageColor3 = Theme.TextMuted
PlayerList.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerList.Parent = TeleportSection
RegisterTheme(PlayerList, "ScrollBarImageColor3", "TextMuted")

local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Padding = UDim.new(0, 4)
PlayerListLayout.SortOrder = Enum.SortOrder.LayoutOrder
PlayerListLayout.Parent = PlayerList

local function StopAttach()
    if AttachConnection then
        AttachConnection:Disconnect()
        AttachConnection = nil
    end
    TargetPlayer = nil
end

local function StartAttach(target)
    StopAttach()
    TargetPlayer = target
    AttachConnection = RunService.Heartbeat:Connect(function()
        if not TargetPlayer or not TargetPlayer.Character or not player.Character then return end
        local myRoot = player.Character:FindFirstChild("HumanoidRootPart")
        local targetRoot = TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and targetRoot then
            myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 3, 0)
        end
    end)
end

local function CreatePlayerButton(plr)
    local BtnFrame = Instance.new("Frame")
    BtnFrame.Size = UDim2.new(1, -4, 0, 36)
    BtnFrame.BackgroundColor3 = Theme.Input
    BtnFrame.BorderSizePixel = 0
    BtnFrame.Parent = PlayerList
    Instance.new("UICorner", BtnFrame).CornerRadius = UDim.new(0, 8)
    RegisterTheme(BtnFrame, "BackgroundColor3", "Input")

    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(1, -94, 1, 0)
    NameLabel.Position = UDim2.new(0, 12, 0, 0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = plr.Name
    NameLabel.TextColor3 = Theme.TextPrimary
    NameLabel.TextSize = 13
    NameLabel.Font = Enum.Font.GothamMedium
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = BtnFrame
    RegisterTheme(NameLabel, "TextColor3", "TextPrimary")

    local TeleBtn = Instance.new("TextButton")
    TeleBtn.Size = UDim2.new(0, 36, 0, 24)
    TeleBtn.Position = UDim2.new(1, -82, 0.5, -12)
    TeleBtn.BackgroundColor3 = Theme.Track
    TeleBtn.BorderSizePixel = 0
    TeleBtn.Text = "TP"
    TeleBtn.TextColor3 = Theme.TextPrimary
    TeleBtn.TextSize = 10
    TeleBtn.Font = Enum.Font.Gotham
    TeleBtn.AutoButtonColor = false
    TeleBtn.Parent = BtnFrame
    Instance.new("UICorner", TeleBtn).CornerRadius = UDim.new(1, 0)
    RegisterTheme(TeleBtn, "BackgroundColor3", "Track")
    RegisterTheme(TeleBtn, "TextColor3", "TextPrimary")

    local AttachBtn = Instance.new("TextButton")
    AttachBtn.Size = UDim2.new(0, 36, 0, 24)
    AttachBtn.Position = UDim2.new(1, -42, 0.5, -12)
    AttachBtn.BackgroundColor3 = Theme.Track
    AttachBtn.BorderSizePixel = 0
    AttachBtn.Text = "AT"
    AttachBtn.TextColor3 = Theme.TextPrimary
    AttachBtn.TextSize = 10
    AttachBtn.Font = Enum.Font.Gotham
    AttachBtn.AutoButtonColor = false
    AttachBtn.Parent = BtnFrame
    Instance.new("UICorner", AttachBtn).CornerRadius = UDim.new(1, 0)
    RegisterTheme(AttachBtn, "BackgroundColor3", "Track")
    RegisterTheme(AttachBtn, "TextColor3", "TextPrimary")

    TeleBtn.MouseEnter:Connect(function()
        TweenService:Create(TeleBtn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.CardHover}):Play()
    end)
    TeleBtn.MouseLeave:Connect(function()
        TweenService:Create(TeleBtn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.Track}):Play()
    end)

    AttachBtn.MouseEnter:Connect(function()
        TweenService:Create(AttachBtn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.CardHover}):Play()
    end)
    AttachBtn.MouseLeave:Connect(function()
        TweenService:Create(AttachBtn, TweenInfo.new(0.12), {BackgroundColor3 = Theme.Track}):Play()
    end)

    TeleBtn.MouseButton1Click:Connect(function()
        local myRoot = getRoot()
        local targetChar = plr.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        if myRoot and targetRoot then
            myRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 3, 0)
        end
    end)

    AttachBtn.MouseButton1Click:Connect(function()
        if TargetPlayer == plr then
            StopAttach()
        else
            StartAttach(plr)
        end
    end)
end

local function UpdatePlayerList()
    for _, child in pairs(PlayerList:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            CreatePlayerButton(plr)
        end
    end
end

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    UpdatePlayerList()
end)
Players.PlayerRemoving:Connect(UpdatePlayerList)

CreateSection(UniversalPage, "  CHEATS")

local function ToggleNoclip(state)
    Cheats.Noclip.Enabled = state
    if noclipConnection then
        noclipConnection:Disconnect()
        noclipConnection = nil
    end
    if not state then
        local char = getChar()
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
        return
    end
    noclipConnection = RunService.Stepped:Connect(function()
        local char = getChar()
        if not char then return end
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end)
end

local function StopFly()
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

local function StartFly()
    StopFly()
    local hum = getHum()
    if hum then hum.PlatformStand = true end
    flyConnection = RunService.RenderStepped:Connect(function()
        if not Cheats.Fly.Enabled then
            StopFly()
            return
        end
        local root = getRoot()
        local hum = getHum()
        if not root then return end
        if hum then hum.PlatformStand = true end
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move = move + Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
            move = move - Vector3.new(0, 1, 0)
        end
        if move.Magnitude > 0 then
            root.AssemblyLinearVelocity = move.Unit * Cheats.Fly.Speed
        else
            root.AssemblyLinearVelocity = Vector3.zero
        end
    end)
end

local function SetupSuperJump(state)
    if jumpConn then
        jumpConn:Disconnect()
        jumpConn = nil
    end
    if not state then return end
    jumpConn = UserInputService.JumpRequest:Connect(function()
        if not Cheats.SuperJump.Enabled then return end
        local hum = getHum()
        local root = getRoot()
        if not hum or hum.FloorMaterial == Enum.Material.Air then return end
        if root then
            root.AssemblyLinearVelocity = Vector3.new(
                root.AssemblyLinearVelocity.X,
                Cheats.SuperJump.Power,
                root.AssemblyLinearVelocity.Z
            )
        end
    end)
end

local antiVoidConn = nil
local lastSafeCFrame = nil

local function SetupAntiVoid(state)
    if antiVoidConn then
        antiVoidConn:Disconnect()
        antiVoidConn = nil
    end
    lastSafeCFrame = nil
    if not state then return end
    antiVoidConn = RunService.Heartbeat:Connect(function()
        local root = getRoot()
        local hum = getHum()
        if not root or not hum or hum.Health <= 0 then return end
        local limit = math.max(workspace.FallenPartsDestroyHeight + 40, -10000)
        if hum.FloorMaterial ~= Enum.Material.Air and root.Position.Y > limit + 60 then
            lastSafeCFrame = root.CFrame
        end
        if root.Position.Y < limit and lastSafeCFrame then
            root.AssemblyLinearVelocity = Vector3.zero
            root.CFrame = lastSafeCFrame + Vector3.new(0, 5, 0)
        end
    end)
end

CreateToggle(UniversalPage, "Anti Void", false, function(v)
    SetupAntiVoid(v)
end)

CreateToggle(UniversalPage, "ESP", false, function(v)
    Cheats.ESP.Enabled = v
    if not v then
        for _, obj in pairs(ESPObjects) do pcall(function() obj:Remove() end) end
        ESPObjects = {}
    end
end)

CreateToggle(UniversalPage, "Fly", false, function(v)
    Cheats.Fly.Enabled = v
    if v then StartFly() else StopFly() end
end)

CreateToggle(UniversalPage, "Super Jump", false, function(v)
    Cheats.SuperJump.Enabled = v
    SetupSuperJump(v)
end)

CreateToggle(UniversalPage, "Speed Hack", false, function(v)
    Cheats.Speed.Enabled = v
    local hum = getHum()
    if hum then hum.WalkSpeed = v and Cheats.Speed.Value or OriginalWalkSpeed end
end)

CreateToggle(UniversalPage, "Noclip", false, function(v)
    ToggleNoclip(v)
end)

CreateSlider(UniversalPage, "Fly Speed", 20, 200, 70, 5, function(v)
    Cheats.Fly.Speed = v
end)

CreateSlider(UniversalPage, "Walk Speed", 16, 150, 50, 1, function(v)
    Cheats.Speed.Value = v
    if Cheats.Speed.Enabled then
        local hum = getHum()
        if hum then hum.WalkSpeed = v end
    end
end)

local Lighting = game:GetService("Lighting")
local Mouse = player:GetMouse()
local originalLighting = {}
local infJumpConn = nil
local clickTPConn = nil
local fullbrightConn = nil

local function saveLighting()
    originalLighting = {
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        FogEnd = Lighting.FogEnd,
        GlobalShadows = Lighting.GlobalShadows,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
    }
end

local function restoreLighting()
    if not originalLighting.Brightness then return end
    Lighting.Brightness = originalLighting.Brightness
    Lighting.ClockTime = originalLighting.ClockTime
    Lighting.FogEnd = originalLighting.FogEnd
    Lighting.GlobalShadows = originalLighting.GlobalShadows
    Lighting.OutdoorAmbient = originalLighting.OutdoorAmbient
    Lighting.Ambient = originalLighting.Ambient
end

local function applyFullbright()
    Lighting.Brightness = 2
    Lighting.ClockTime = 14
    Lighting.FogEnd = 100000
    Lighting.GlobalShadows = false
    Lighting.OutdoorAmbient = Color3.fromRGB(128, 128, 128)
    Lighting.Ambient = Color3.fromRGB(128, 128, 128)
end

local function SetupInfiniteJump(state)
    if infJumpConn then
        infJumpConn:Disconnect()
        infJumpConn = nil
    end
    Cheats.InfiniteJump.Enabled = state
    if not state then return end
    infJumpConn = UserInputService.JumpRequest:Connect(function()
        if not Cheats.InfiniteJump.Enabled then return end
        local root = getRoot()
        local hum = getHum()
        if root and hum and hum.Health > 0 then
            root.AssemblyLinearVelocity = Vector3.new(
                root.AssemblyLinearVelocity.X,
                50,
                root.AssemblyLinearVelocity.Z
            )
        end
    end)
end

local function SetupFullbright(state)
    if fullbrightConn then
        fullbrightConn:Disconnect()
        fullbrightConn = nil
    end
    Cheats.Fullbright.Enabled = state
    if state then
        if not originalLighting.Brightness then saveLighting() end
        applyFullbright()
        fullbrightConn = RunService.RenderStepped:Connect(function()
            if Cheats.Fullbright.Enabled then
                applyFullbright()
            end
        end)
    else
        restoreLighting()
    end
end

local function SetupClickTP(state)
    if clickTPConn then
        clickTPConn:Disconnect()
        clickTPConn = nil
    end
    Cheats.ClickTP.Enabled = state
    if not state then return end
    clickTPConn = UserInputService.InputBegan:Connect(function(input, gp)
        if gp then return end
        if not Cheats.ClickTP.Enabled then return end
        if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        local root = getRoot()
        if not root then return end
        local hit = Mouse.Hit
        if hit then
            root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
        end
    end)
end

CreateToggle(UniversalPage, "Infinite Jump", false, function(v)
    SetupInfiniteJump(v)
end)

CreateToggle(UniversalPage, "Fullbright", false, function(v)
    SetupFullbright(v)
end)

CreateToggle(UniversalPage, "Click TP", false, function(v)
    SetupClickTP(v)
end)

local function CreateActionButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 32)
    btn.BackgroundColor3 = Theme.Card
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Theme.TextPrimary
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    btn.AutoButtonColor = false
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    RegisterTheme(btn, "BackgroundColor3", "Card")
    RegisterTheme(btn, "TextColor3", "TextPrimary")
    btn.MouseEnter:Connect(function() btn.BackgroundColor3 = Theme.CardHover end)
    btn.MouseLeave:Connect(function() btn.BackgroundColor3 = Theme.Card end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

local RivalsPage = CreateTab("Rivals", 2)

CreateSection(RivalsPage, "  AIMBOT")

local function getScreenCenter()
    local vs = Camera.ViewportSize
    return Vector2.new(vs.X / 2, vs.Y / 2)
end

local function isTeammate(plr)
    return plr == player
end

local function isVisible(part, character)
    if not Aimbot.VisibleCheck then return true end
    if not part then return false end
    local origin = Camera.CFrame.Position
    local targetPos = part.Position
    local direction = targetPos - origin
    local distance = direction.Magnitude
    if distance < 1 then return true end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filterList = {}
    if player.Character then table.insert(filterList, player.Character) end
    if character then table.insert(filterList, character) end
    params.FilterDescendantsInstances = filterList
    params.IgnoreWater = true
    local result = workspace:Raycast(origin, direction.Unit * distance, params)
    if not result then return true end
    if character and result.Instance:IsDescendantOf(character) then return true end
    return false
end

local function getTargetPart(char)
    if not char then return nil end
    local mode = Aimbot.TargetPart

    local function findPart(names)
        for _, name in ipairs(names) do
            local p = char:FindFirstChild(name)
            if p and p:IsA("BasePart") then return p end
        end
        return nil
    end

    if mode == "Head" then
        return findPart({"Head"}) or findPart({"HumanoidRootPart"})
    elseif mode == "Torso" then
        return findPart({"UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart"})
    elseif mode == "Closest" then
        local center = getScreenCenter()
        local best, bestDist = nil, math.huge
        for _, name in ipairs({"Head", "UpperTorso", "Torso", "LowerTorso", "HumanoidRootPart"}) do
            local p = char:FindFirstChild(name)
            if p and p:IsA("BasePart") then
                local sp, on = Camera:WorldToViewportPoint(p.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d < bestDist then
                        bestDist = d
                        best = p
                    end
                end
            end
        end
        return best or findPart({"Head", "UpperTorso", "HumanoidRootPart"})
    end

    return findPart({mode, "Head", "UpperTorso", "HumanoidRootPart"})
end

local function getClosestEnemy()
    local center = getScreenCenter()
    local closest, closestDist, closestPart = nil, Aimbot.FOV, nil
    local myRoot = getRoot()

    if Aimbot.StickyTarget and Aimbot.CurrentTarget then
        local ct = Aimbot.CurrentTarget
        if ct and ct.Parent and ct.Character then
            local hum = ct.Character:FindFirstChildOfClass("Humanoid")
            local part = getTargetPart(ct.Character)
            if hum and hum.Health > 0 and part and not isTeammate(ct) and isVisible(part, ct.Character) then
                local sp, on = Camera:WorldToViewportPoint(part.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                    if d <= Aimbot.FOV * 1.5 then
                        return ct, part
                    end
                end
            end
        end
        Aimbot.CurrentTarget = nil
    end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and not isTeammate(plr) then
            local char = plr.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local part = getTargetPart(char)
                    if part then
                        local worldDist = myRoot and (part.Position - myRoot.Position).Magnitude or 0
                        if not myRoot or worldDist <= Aimbot.MaxDistance then
                            if isVisible(part, char) then
                                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                                if onScreen and screenPos.Z > 0 then
                                    local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                                    if dist < closestDist then
                                        closestDist = dist
                                        closest = plr
                                        closestPart = part
                                    end
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    if closest then
        Aimbot.CurrentTarget = closest
    end
    return closest, closestPart
end

local function predictPosition(part, plr)
    if not part then return nil end
    if Aimbot.Prediction <= 0 then return part.Position end
    local vel = part.AssemblyLinearVelocity
    if vel.Magnitude < 0.5 then
        local root = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
        if root then vel = root.AssemblyLinearVelocity end
    end
    return part.Position + vel * Aimbot.Prediction
end

pcall(function()
    local c = Drawing.new("Circle")
    c.Thickness = 1.5
    c.NumSides = 64
    c.Radius = Aimbot.FOV
    c.Filled = false
    c.Color = Color3.fromRGB(88, 140, 220)
    c.Transparency = 1
    c.Visible = false
    Aimbot.FOVCircle = c
end)

local function aimbotStep()
    Camera = workspace.CurrentCamera
    if not Camera then return end

    local center = getScreenCenter()

    if Aimbot.FOVCircle then
        local show = Aimbot.Enabled and Aimbot.ShowFOV
        Aimbot.FOVCircle.Visible = show
        if show then
            Aimbot.FOVCircle.Position = center
            Aimbot.FOVCircle.Radius = Aimbot.FOV
        end
    end

    if not Aimbot.Enabled then
        Aimbot.SilentPart = nil
        Aimbot.SilentPos = nil
        return
    end

    local target, part = getClosestEnemy()
    if not target or not part then
        Aimbot.SilentPart = nil
        Aimbot.SilentPos = nil
        return
    end

    local aimPos = predictPosition(part, target)
    if not aimPos then
        Aimbot.SilentPart = nil
        Aimbot.SilentPos = nil
        return
    end

    Aimbot.SilentPart = part
    Aimbot.SilentPos = aimPos
    Aimbot.CurrentTarget = target

    local currentCF = Camera.CFrame
    local targetCF = CFrame.lookAt(currentCF.Position, aimPos)
    local smooth = math.clamp(Aimbot.Smoothness, 0.01, 0.5)
    local alpha = 1 - smooth
    if alpha < 0.7 then alpha = 0.7 end
    Camera.CFrame = currentCF:Lerp(targetCF, alpha)
end

pcall(function()
    RunService:UnbindFromRenderStep("GKHubAimbot")
end)
RunService:BindToRenderStep("GKHubAimbot", Enum.RenderPriority.Last.Value, aimbotStep)

local ContextActionService = game:GetService("ContextActionService")

local function setRMBBlocked(blocked)
    pcall(function()
        ContextActionService:UnbindAction("GKHubBlockRMB")
    end)
    if blocked then
        ContextActionService:BindActionAtPriority(
            "GKHubBlockRMB",
            function()
                return Enum.ContextActionResult.Sink
            end,
            false,
            3000,
            Enum.UserInputType.MouseButton2
        )
    end
end

setRMBBlocked(false)

local Mouse = player:GetMouse()

pcall(function()
    local hookmeta = hookmetamethod or hook_metamethod
    local nc = newcclosure or function(f) return f end
    if not hookmeta then return end

    local oldIndex
    oldIndex = hookmeta(game, "__index", nc(function(self, key)
        if Aimbot.Enabled and Aimbot.SilentAim and Aimbot.SilentPos then
            if typeof(self) == "Instance" and self == Mouse then
                if key == "Hit" then
                    return CFrame.new(Aimbot.SilentPos)
                elseif key == "Target" then
                    return Aimbot.SilentPart
                elseif key == "UnitRay" then
                    local origin = Camera and Camera.CFrame.Position or Aimbot.SilentPos
                    local dir = (Aimbot.SilentPos - origin)
                    if dir.Magnitude > 0 then
                        return Ray.new(origin, dir.Unit * 1000)
                    end
                end
            end
        end
        return oldIndex(self, key)
    end))

    local oldNamecall
    oldNamecall = hookmeta(game, "__namecall", nc(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if Aimbot.Enabled and Aimbot.SilentAim and Aimbot.SilentPos then
            if method == "Raycast" and self == workspace then
                local origin = args[1]
                if typeof(origin) == "Vector3" then
                    local dir = (Aimbot.SilentPos - origin)
                    if dir.Magnitude > 0.1 then
                        args[2] = dir.Unit * math.max(dir.Magnitude, 500)
                        return oldNamecall(self, table.unpack(args))
                    end
                end
            elseif method == "FindPartOnRay" or method == "FindPartOnRayWithIgnoreList" or method == "FindPartOnRayWithWhitelist" then
                local ray = args[1]
                if typeof(ray) == "Ray" and Camera then
                    local origin = Camera.CFrame.Position
                    local dir = (Aimbot.SilentPos - origin)
                    if dir.Magnitude > 0.1 then
                        args[1] = Ray.new(origin, dir.Unit * 1000)
                        return oldNamecall(self, table.unpack(args))
                    end
                end
            elseif method == "ScreenPointToRay" or method == "ViewportPointToRay" then
                if self == Camera and Aimbot.SilentPos then
                    local origin = Camera.CFrame.Position
                    local dir = (Aimbot.SilentPos - origin)
                    if dir.Magnitude > 0.1 then
                        return Ray.new(origin, dir.Unit)
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end))
end)

local function isTargetVisibleForTrigger(part, character)
    if not part then return false end
    local origin = Camera.CFrame.Position
    local targetPos = part.Position
    local direction = targetPos - origin
    local distance = direction.Magnitude
    if distance < 1 then return true end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local filterList = {}
    if player.Character then table.insert(filterList, player.Character) end
    if character then table.insert(filterList, character) end
    params.FilterDescendantsInstances = filterList
    params.IgnoreWater = true

    local result = workspace:Raycast(origin, direction.Unit * distance, params)
    if not result then return true end
    if character and result.Instance:IsDescendantOf(character) then return true end
    return false
end

local function getTriggerTarget()
    if Aimbot.Enabled and Aimbot.SilentPart and Aimbot.SilentPos then
        local char = Aimbot.CurrentTarget and Aimbot.CurrentTarget.Character
        if isTargetVisibleForTrigger(Aimbot.SilentPart, char) then
            return Aimbot.SilentPart, char
        end
        return nil
    end

    local center = getScreenCenter()
    local closestPart, closestChar, closestDist = nil, nil, 25

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            if char then
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    local part = getTargetPart(char)
                    if part and isTargetVisibleForTrigger(part, char) then
                        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                        if onScreen and screenPos.Z > 0 then
                            local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
                            if dist < closestDist then
                                closestDist = dist
                                closestPart = part
                                closestChar = char
                            end
                        end
                    end
                end
            end
        end
    end

    return closestPart, closestChar
end

local function canTrigger()
    if not Triggerbot.Enabled then return false end

    if Triggerbot.HoldMode then
        if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            return false
        end
    end

    if Triggerbot.OnlyWhenAimbot and Aimbot.Enabled then
        return Aimbot.SilentPart ~= nil and Aimbot.SilentPos ~= nil
    end

    local part = getTriggerTarget()
    return part ~= nil
end

local function doTrigger()
    if not canTrigger() then return end

    local now = tick()
    if now - lastShot < Triggerbot.Delay then return end
    lastShot = now

    local part = select(1, getTriggerTarget())
    if not part then return end

    local char = player.Character
    if char then
        local tool = char:FindFirstChildOfClass("Tool")
        if tool then
            pcall(function()
                tool:Activate()
            end)
        end
    end

    pcall(function()
        if mouse1click then
            mouse1click()
        elseif mouse1press and mouse1release then
            mouse1press()
            task.delay(0.015, function()
                pcall(mouse1release)
            end)
        else
            local vim = game:GetService("VirtualInputManager")
            local mousePos = UserInputService:GetMouseLocation()
            vim:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, true, game, 0)
            task.delay(0.015, function()
                pcall(function()
                    vim:SendMouseButtonEvent(mousePos.X, mousePos.Y, 0, false, game, 0)
                end)
            end)
        end
    end)
end

local function SetupTriggerbot(state)
    if triggerConn then
        triggerConn:Disconnect()
        triggerConn = nil
    end
    if not state then return end

    triggerConn = RunService.RenderStepped:Connect(function()
        if not Triggerbot.Enabled then return end
        doTrigger()
    end)
end

CreateToggle(RivalsPage, "Enable Aimbot", false, function(v)
    Aimbot.Enabled = v
    if not v then
        Aimbot.CurrentTarget = nil
        Aimbot.SilentPart = nil
        Aimbot.SilentPos = nil
        if Aimbot.FOVCircle then Aimbot.FOVCircle.Visible = false end
    end
end)

CreateToggle(RivalsPage, "Silent Aim", true, function(v)
    Aimbot.SilentAim = v
end)

CreateToggle(RivalsPage, "Show FOV Circle", true, function(v)
    Aimbot.ShowFOV = v
end)

CreateToggle(RivalsPage, "Visible Check", false, function(v)
    Aimbot.VisibleCheck = v
end)

CreateToggle(RivalsPage, "Sticky Target", true, function(v)
    Aimbot.StickyTarget = v
end)

CreateSlider(RivalsPage, "FOV", 30, 600, 220, 5, function(v)
    Aimbot.FOV = v
end)

CreateSlider(RivalsPage, "Smoothness", 0.01, 0.5, 0.04, 0.01, function(v)
    Aimbot.Smoothness = v
end)

CreateSlider(RivalsPage, "Prediction", 0, 0.5, 0.15, 0.01, function(v)
    Aimbot.Prediction = v
end)

CreateSlider(RivalsPage, "Max Distance", 50, 2000, 1200, 50, function(v)
    Aimbot.MaxDistance = v
end)

CreateSection(RivalsPage, "  TRIGGERBOT")

CreateToggle(RivalsPage, "Enable Triggerbot", false, function(v)
    Triggerbot.Enabled = v
    SetupTriggerbot(v)
end)

CreateToggle(RivalsPage, "Only When Aimbot", true, function(v)
    Triggerbot.OnlyWhenAimbot = v
end)

CreateToggle(RivalsPage, "Hold Mode", false, function(v)
    Triggerbot.HoldMode = v
end)

CreateSlider(RivalsPage, "Trigger Delay", 0.01, 0.2, 0.03, 0.01, function(v)
    Triggerbot.Delay = v
end)

CreateSection(RivalsPage, "  TARGET PART")

local targetStatusLabel = Instance.new("TextLabel")
targetStatusLabel.Size = UDim2.new(1, -16, 0, 22)
targetStatusLabel.BackgroundTransparency = 1
targetStatusLabel.Text = "Target = Head"
targetStatusLabel.TextColor3 = Theme.TextAccent
targetStatusLabel.TextSize = 13
targetStatusLabel.Font = Enum.Font.GothamBold
targetStatusLabel.TextXAlignment = Enum.TextXAlignment.Left
targetStatusLabel.Parent = RivalsPage
RegisterTheme(targetStatusLabel, "TextColor3", "TextAccent")

local targetPartButtons = {}

local function setTargetPartMode(mode)
    Aimbot.TargetPart = mode
    targetStatusLabel.Text = "Target = " .. mode
    for name, btn in pairs(targetPartButtons) do
        local active = (name == mode)
        btn.BackgroundColor3 = active and Theme.Accent or Theme.Card
        btn.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Theme.TextPrimary
    end
end

local function makeTargetBtn(label, mode)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -16, 0, 32)
    btn.BackgroundColor3 = Theme.Card
    btn.BorderSizePixel = 0
    btn.Text = label
    btn.TextColor3 = Theme.TextPrimary
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    btn.AutoButtonColor = false
    btn.Parent = RivalsPage
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
    RegisterTheme(btn, "BackgroundColor3", "Card")
    RegisterTheme(btn, "TextColor3", "TextPrimary")
    btn.MouseButton1Click:Connect(function()
        setTargetPartMode(mode)
    end)
    targetPartButtons[mode] = btn
    return btn
end

makeTargetBtn("Head", "Head")
makeTargetBtn("Torso", "Torso")
makeTargetBtn("Closest", "Closest")
setTargetPartMode("Head")

local R15_Bones = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}
local R6_Bones = {
    {"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"},
    {"Torso", "Left Leg"}, {"Torso", "Right Leg"},
}

local function drawBoneLine(a, b, color)
    if not a or not b then return end
    local posA, onA = worldToScreen(a.Position)
    local posB, onB = worldToScreen(b.Position)
    if not (onA and onB) then return end
    pcall(function()
        local line = Drawing.new("Line")
        line.From = posA
        line.To = posB
        line.Color = color
        line.Thickness = 1.5
        line.Transparency = 1
        line.Visible = true
        table.insert(ESPObjects, line)
    end)
end

local function drawPartDot(part, color, size)
    if not part then return end
    local pos, onScreen = worldToScreen(part.Position)
    if not onScreen then return end
    pcall(function()
        local c = Drawing.new("Circle")
        c.Position = pos
        c.Radius = size or 3
        c.Color = color
        c.Filled = true
        c.Thickness = 1
        c.Transparency = 1
        c.Visible = true
        table.insert(ESPObjects, c)
    end)
end

RunService.RenderStepped:Connect(function()
    for _, obj in pairs(ESPObjects) do pcall(function() obj:Remove() end) end
    ESPObjects = {}
    if not Cheats.ESP.Enabled or not HasDrawing then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player then
            local char = plr.Character
            if char then
                local humanoid = char:FindFirstChildOfClass("Humanoid")
                local root = char:FindFirstChild("HumanoidRootPart")
                if humanoid and humanoid.Health > 0 and root then
                    local color = getTeamColor(plr)
                    local isR15 = char:FindFirstChild("UpperTorso") ~= nil
                    local bones = isR15 and R15_Bones or R6_Bones
                    for _, pair in ipairs(bones) do
                        drawBoneLine(char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2]), color)
                    end
                    local head = char:FindFirstChild("Head")
                    drawPartDot(head, color, 4)
                    if head then
                        local pos, onScreen = worldToScreen(head.Position + Vector3.new(0, 0.8, 0))
                        if onScreen then
                            pcall(function()
                                local name = Drawing.new("Text")
                                name.Text = plr.Name
                                name.Size = 14
                                name.Center = true
                                name.Outline = true
                                name.OutlineColor = Color3.new(0, 0, 0)
                                name.Color = color
                                name.Visible = true
                                name.Position = pos
                                table.insert(ESPObjects, name)
                            end)
                        end
                    end
                end
            end
        end
    end
end)

local isMinimized = false
local isAnimating = false
local isDragging = false
local dragStart, startPosBar
local tweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function setMinimized(state)
    if isAnimating then return end
    isAnimating = true
    isMinimized = state
    if state then
        local sizeTween = TweenService:Create(MainFrame, tweenInfo, {Size = UDim2.new(0, FRAME_WIDTH, 0, 0)})
        sizeTween:Play()
        sizeTween.Completed:Connect(function()
            MainFrame.Visible = false
            BarBottomFix.Visible = false
            MinimizeButton.Text = "+"
            isAnimating = false
        end)
    else
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, FRAME_WIDTH, 0, 0)
        BarBottomFix.Visible = true
        MinimizeButton.Text = "−"
        local sizeTween = TweenService:Create(MainFrame, tweenInfo, {Size = UDim2.new(0, FRAME_WIDTH, 0, FRAME_HEIGHT)})
        sizeTween:Play()
        sizeTween.Completed:Connect(function() isAnimating = false end)
    end
end

MinimizeButton.MouseButton1Click:Connect(function()
    setMinimized(not isMinimized)
end)

CloseButton.MouseButton1Click:Connect(function()
    StopFly()
    StopAttach()
    if noclipConnection then noclipConnection:Disconnect() end
    if jumpConn then jumpConn:Disconnect() end
    if antiVoidConn then antiVoidConn:Disconnect() end
    if infJumpConn then infJumpConn:Disconnect() end
    if clickTPConn then clickTPConn:Disconnect() end
    if fullbrightConn then fullbrightConn:Disconnect() end
    if triggerConn then triggerConn:Disconnect() triggerConn = nil end
    restoreLighting()
    Aimbot.Enabled = false
    pcall(function() RunService:UnbindFromRenderStep("GKHubAimbot") end)
    if Aimbot.FOVCircle then pcall(function() Aimbot.FOVCircle:Remove() end) end
    for _, obj in pairs(ESPObjects) do pcall(function() obj:Remove() end) end
    ScreenGui:Destroy()
end)

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = true
        dragStart = input.Position
        startPosBar = TitleBar.Position
    end
end)

TitleBar.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        local newBarPos = UDim2.new(
            startPosBar.X.Scale, startPosBar.X.Offset + delta.X,
            startPosBar.Y.Scale, startPosBar.Y.Offset + delta.Y
        )
        TitleBar.Position = newBarPos
        MainFrame.Position = UDim2.new(newBarPos.X.Scale, newBarPos.X.Offset, newBarPos.Y.Scale, newBarPos.Y.Offset + BAR_HEIGHT)
    end
end)

player.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    task.wait(0.3)
    lastSafeCFrame = nil
    if Cheats.Speed.Enabled and hum then hum.WalkSpeed = Cheats.Speed.Value end
    if Cheats.Noclip.Enabled then ToggleNoclip(true) end
    if Cheats.Fly.Enabled then StartFly() end
    if Cheats.SuperJump.Enabled then SetupSuperJump(true) end
end)

RunService.Heartbeat:Connect(function()
    local hum = getHum()
    if not hum then return end
    if Cheats.Speed.Enabled and hum.WalkSpeed ~= Cheats.Speed.Value then
        hum.WalkSpeed = Cheats.Speed.Value
    end
end)

UpdatePlayerList()
print("GK Hub Loaded")

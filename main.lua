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

local OriginalWalkSpeed = 16
local OriginalJumpPower = 50
local OriginalJumpHeight = 7.2
local FRAME_HEIGHT = 420
local BAR_HEIGHT = 38

local Cheats = {
    ESP = {Enabled = false},
    Fly = {Enabled = false, Speed = 70},
    SuperJump = {Enabled = false, Power = 100},
    Speed = {Enabled = false, Value = 50},
    Noclip = {Enabled = false},
}

local noclipConnection = nil
local TargetPlayer = nil
local AttachConnection = nil
local flyConnection = nil
local ESPObjects = {}
local HasDrawing = false

pcall(function()
    local test = Drawing.new("Line")
    test:Remove()
    HasDrawing = true
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "GKHubGui"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = playerGui

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(0, 340, 0, BAR_HEIGHT)
TitleBar.Position = UDim2.new(0.5, -170, 0.18, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
TitleBar.BorderSizePixel = 0
TitleBar.Active = true
TitleBar.ClipsDescendants = true
TitleBar.Parent = ScreenGui

local BarCorner = Instance.new("UICorner")
BarCorner.CornerRadius = UDim.new(0, 10)
BarCorner.Parent = TitleBar

local BarBottomFix = Instance.new("Frame")
BarBottomFix.Name = "BottomFix"
BarBottomFix.Size = UDim2.new(1, 0, 0.5, 0)
BarBottomFix.Position = UDim2.new(0, 0, 0.5, 0)
BarBottomFix.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
BarBottomFix.BorderSizePixel = 0
BarBottomFix.Parent = TitleBar

local Maintitle = Instance.new("TextLabel")
Maintitle.Name = "Title"
Maintitle.Size = UDim2.new(1, -70, 1, 0)
Maintitle.Position = UDim2.new(0, 14, 0, 0)
Maintitle.BackgroundTransparency = 1
Maintitle.Text = "GK Hub"
Maintitle.TextColor3 = Color3.fromRGB(255, 255, 255)
Maintitle.TextSize = 15
Maintitle.Font = Enum.Font.GothamBold
Maintitle.TextXAlignment = Enum.TextXAlignment.Left
Maintitle.Parent = TitleBar

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "Minimize"
MinimizeButton.Size = UDim2.new(0, 28, 0, 28)
MinimizeButton.Position = UDim2.new(1, -58, 0.5, -14)
MinimizeButton.BackgroundTransparency = 1
MinimizeButton.Text = "−"
MinimizeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
MinimizeButton.TextSize = 20
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.AutoButtonColor = false
MinimizeButton.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "Close"
CloseButton.Size = UDim2.new(0, 28, 0, 28)
CloseButton.Position = UDim2.new(1, -30, 0.5, -14)
CloseButton.BackgroundTransparency = 1
CloseButton.Text = "×"
CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseButton.TextSize = 20
CloseButton.Font = Enum.Font.Gotham
CloseButton.AutoButtonColor = false
CloseButton.Parent = TitleBar

MinimizeButton.MouseEnter:Connect(function()
    MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
end)
MinimizeButton.MouseLeave:Connect(function()
    MinimizeButton.TextColor3 = Color3.fromRGB(200, 200, 200)
end)
CloseButton.MouseEnter:Connect(function()
    CloseButton.TextColor3 = Color3.fromRGB(255, 100, 100)
end)
CloseButton.MouseLeave:Connect(function()
    CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 340, 0, FRAME_HEIGHT)
MainFrame.Position = UDim2.new(0.5, -170, 0.18, BAR_HEIGHT)
MainFrame.BackgroundColor3 = Color3.fromRGB(63, 63, 63)
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui

local FrameCorner = Instance.new("UICorner")
FrameCorner.CornerRadius = UDim.new(0, 10)
FrameCorner.Parent = MainFrame

local FrameTopFix = Instance.new("Frame")
FrameTopFix.Size = UDim2.new(1, 0, 0.04, 0)
FrameTopFix.BackgroundColor3 = Color3.fromRGB(63, 63, 63)
FrameTopFix.BorderSizePixel = 0
FrameTopFix.Parent = MainFrame

local Content = Instance.new("ScrollingFrame")
Content.Name = "Content"
Content.Size = UDim2.new(1, -20, 1, -16)
Content.Position = UDim2.new(0, 10, 0, 8)
Content.BackgroundTransparency = 1
Content.BorderSizePixel = 0
Content.ScrollBarThickness = 4
Content.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
Content.ScrollBarImageTransparency = 0.3
Content.CanvasSize = UDim2.new(0, 0, 0, 0)
Content.AutomaticCanvasSize = Enum.AutomaticSize.Y
Content.Parent = MainFrame

local ListLayout = Instance.new("UIListLayout")
ListLayout.Padding = UDim.new(0, 8)
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Parent = Content

local ListPadding = Instance.new("UIPadding")
ListPadding.PaddingTop = UDim.new(0, 4)
ListPadding.PaddingBottom = UDim.new(0, 8)
ListPadding.PaddingRight = UDim.new(0, 10)
ListPadding.Parent = Content

local function CreateToggle(text, default, callback)
    local Toggle = Instance.new("Frame")
    Toggle.Size = UDim2.new(1, 0, 0, 40)
    Toggle.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
    Toggle.BorderSizePixel = 0
    Toggle.Parent = Content

    local ToggleCorner = Instance.new("UICorner")
    ToggleCorner.CornerRadius = UDim.new(0, 8)
    ToggleCorner.Parent = Toggle

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0, 14, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextSize = 14
    Label.Font = Enum.Font.Gotham
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Toggle

    local Switch = Instance.new("Frame")
    Switch.Size = UDim2.new(0, 42, 0, 22)
    Switch.Position = UDim2.new(1, -54, 0.5, -11)
    Switch.BackgroundColor3 = default and Color3.fromRGB(100, 200, 120) or Color3.fromRGB(70, 70, 70)
    Switch.BorderSizePixel = 0
    Switch.Parent = Toggle

    local SwitchCorner = Instance.new("UICorner")
    SwitchCorner.CornerRadius = UDim.new(1, 0)
    SwitchCorner.Parent = Switch

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 18, 0, 18)
    Knob.Position = default and UDim2.new(0, 22, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.BorderSizePixel = 0
    Knob.Parent = Switch

    local KnobCorner = Instance.new("UICorner")
    KnobCorner.CornerRadius = UDim.new(1, 0)
    KnobCorner.Parent = Knob

    local enabled = default

    local function UpdateVisual()
        TweenService:Create(Switch, TweenInfo.new(0.18), {
            BackgroundColor3 = enabled and Color3.fromRGB(100, 200, 120) or Color3.fromRGB(70, 70, 70)
        }):Play()
        TweenService:Create(Knob, TweenInfo.new(0.18), {
            Position = enabled and UDim2.new(0, 22, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
        }):Play()
    end

    Toggle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            enabled = not enabled
            UpdateVisual()
            callback(enabled)
        end
    end)

    return Toggle
end

local function CreateSection(title)
    local Section = Instance.new("TextLabel")
    Section.Size = UDim2.new(1, 0, 0, 24)
    Section.BackgroundTransparency = 1
    Section.Text = title
    Section.TextColor3 = Color3.fromRGB(181, 181, 181)
    Section.TextSize = 12
    Section.Font = Enum.Font.GothamBold
    Section.TextXAlignment = Enum.TextXAlignment.Left
    Section.Parent = Content
    return Section
end

CreateSection("  PLAYER CONTROL")

local TeleportSection = Instance.new("Frame")
TeleportSection.Size = UDim2.new(1, 0, 0, 160)
TeleportSection.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
TeleportSection.BorderSizePixel = 0
TeleportSection.Parent = Content

local TeleCorner = Instance.new("UICorner")
TeleCorner.CornerRadius = UDim.new(0, 8)
TeleCorner.Parent = TeleportSection

local PlayerList = Instance.new("ScrollingFrame")
PlayerList.Size = UDim2.new(1, -14, 1, -12)
PlayerList.Position = UDim2.new(0, 6, 0, 6)
PlayerList.BackgroundTransparency = 1
PlayerList.BorderSizePixel = 0
PlayerList.ScrollBarThickness = 4
PlayerList.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
PlayerList.ScrollBarImageTransparency = 0.3
PlayerList.CanvasSize = UDim2.new(0, 0, 0, 0)
PlayerList.AutomaticCanvasSize = Enum.AutomaticSize.Y
PlayerList.Parent = TeleportSection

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
    BtnFrame.Size = UDim2.new(1, -4, 0, 30)
    BtnFrame.BackgroundTransparency = 1
    BtnFrame.Parent = PlayerList

    
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Size = UDim2.new(0.48, 0, 1, 0)
    NameLabel.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    NameLabel.BorderSizePixel = 0
    NameLabel.Text = "  " .. plr.Name
    NameLabel.TextColor3 = Color3.fromRGB(230, 230, 230)
    NameLabel.TextSize = 12
    NameLabel.Font = Enum.Font.Gotham
    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
    NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
    NameLabel.Parent = BtnFrame
    Instance.new("UICorner", NameLabel).CornerRadius = UDim.new(0, 6)

    local TeleBtn = Instance.new("TextButton")
    TeleBtn.Size = UDim2.new(0.20, -4, 1, 0)
    TeleBtn.Position = UDim2.new(0.50, 0, 0, 0)
    TeleBtn.BackgroundColor3 = Color3.fromRGB(70, 110, 170)
    TeleBtn.BorderSizePixel = 0
    TeleBtn.Text = "TP"
    TeleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    TeleBtn.TextSize = 11
    TeleBtn.Font = Enum.Font.GothamBold
    TeleBtn.Parent = BtnFrame
    Instance.new("UICorner", TeleBtn).CornerRadius = UDim.new(0, 6)

    local AttachBtn = Instance.new("TextButton")
    AttachBtn.Size = UDim2.new(0.28, -4, 1, 0)
    AttachBtn.Position = UDim2.new(0.72, 0, 0, 0)
    AttachBtn.BackgroundColor3 = Color3.fromRGB(170, 70, 70)
    AttachBtn.BorderSizePixel = 0
    AttachBtn.Text = "ATTACH"
    AttachBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    AttachBtn.TextSize = 10
    AttachBtn.Font = Enum.Font.GothamBold
    AttachBtn.Parent = BtnFrame
    Instance.new("UICorner", AttachBtn).CornerRadius = UDim.new(0, 6)

    TeleBtn.MouseButton1Click:Connect(function()
        local char = player.Character
        local targetChar = plr.Character
        if char and targetChar then
            local myRoot = char:FindFirstChild("HumanoidRootPart")
            local targetRoot = targetChar:FindFirstChild("HumanoidRootPart")
            if myRoot and targetRoot then
                myRoot.CFrame = targetRoot.CFrame + Vector3.new(0, 5, 0)
            end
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
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            CreatePlayerButton(plr)
        end
    end
end

Players.PlayerAdded:Connect(function()
    task.wait(0.5)
    UpdatePlayerList()
end)
Players.PlayerRemoving:Connect(UpdatePlayerList)

task.spawn(function()
    while ScreenGui.Parent do
        UpdatePlayerList()
        task.wait(2)
    end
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
    if hum then
        hum.PlatformStand = false
    end
end

local function StartFly()
    StopFly()
    local hum = getHum()
    if hum then
        hum.PlatformStand = true
    end

    flyConnection = RunService.RenderStepped:Connect(function(dt)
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

local jumpConn = nil
local function SetupSuperJump(state)
    if jumpConn then
        jumpConn:Disconnect()
        jumpConn = nil
    end
    if not state then return end

    jumpConn = UserInputService.JumpRequest:Connect(function()
        if not Cheats.SuperJump.Enabled then return end
        local root = getRoot()
        if root then
            root.AssemblyLinearVelocity = Vector3.new(
                root.AssemblyLinearVelocity.X,
                Cheats.SuperJump.Power,
                root.AssemblyLinearVelocity.Z
            )
        end
    end)
end

CreateSection("  CHEATS")

CreateToggle("ESP", false, function(v)
    Cheats.ESP.Enabled = v
    if not v then
        for _, obj in pairs(ESPObjects) do
            pcall(function() obj:Remove() end)
        end
        ESPObjects = {}
    end
end)

CreateToggle("Fly", false, function(v)
    Cheats.Fly.Enabled = v
    if v then
        StartFly()
    else
        StopFly()
    end
end)

CreateToggle("Super Jump", false, function(v)
    Cheats.SuperJump.Enabled = v
    SetupSuperJump(v)
end)

CreateToggle("Speed Hack", false, function(v)
    Cheats.Speed.Enabled = v
    local hum = getHum()
    if hum then
        hum.WalkSpeed = v and Cheats.Speed.Value or OriginalWalkSpeed
    end
end)

CreateToggle("Noclip", false, function(v)
    ToggleNoclip(v)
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
        local sizeTween = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 340, 0, 0)
        })
        sizeTween:Play()
        sizeTween.Completed:Connect(function()
            MainFrame.Visible = false
            BarBottomFix.Visible = false
            MinimizeButton.Text = "+"
            isAnimating = false
        end)
    else
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 340, 0, 0)
        BarBottomFix.Visible = true
        MinimizeButton.Text = "−"
        local sizeTween = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 340, 0, FRAME_HEIGHT)
        })
        sizeTween:Play()
        sizeTween.Completed:Connect(function()
            isAnimating = false
        end)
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
    for _, obj in pairs(ESPObjects) do
        pcall(function() obj:Remove() end)
    end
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
        MainFrame.Position = UDim2.new(
            newBarPos.X.Scale, newBarPos.X.Offset,
            newBarPos.Y.Scale, newBarPos.Y.Offset + BAR_HEIGHT
        )
    end
end)

player.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid", 5)
    task.wait(0.3)
    if Cheats.Speed.Enabled and hum then
        hum.WalkSpeed = Cheats.Speed.Value
    end
    if Cheats.Noclip.Enabled then ToggleNoclip(true) end
    if Cheats.Fly.Enabled then StartFly() end
    if Cheats.SuperJump.Enabled then SetupSuperJump(true) end
end)

RunService.Heartbeat:Connect(function()
    local hum = getHum()
    if not hum then return end
    if Cheats.Speed.Enabled then
        if hum.WalkSpeed ~= Cheats.Speed.Value then
            hum.WalkSpeed = Cheats.Speed.Value
        end
    end
end)

RunService.Heartbeat:Connect(function()
    if not Cheats.SuperJump.Enabled then return end
    if not UserInputService:IsKeyDown(Enum.KeyCode.Space) then return end
    local root = getRoot()
    local hum = getHum()
    if not root or not hum then return end
    
    if hum.FloorMaterial == Enum.Material.Air then
        local vel = root.AssemblyLinearVelocity
        if vel.Y < Cheats.SuperJump.Power then
            root.AssemblyLinearVelocity = Vector3.new(vel.X, math.min(vel.Y + 4, Cheats.SuperJump.Power), vel.Z)
        end
    end
end)

local R15_Bones = {
    {"Head", "UpperTorso"},
    {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"},
    {"LeftUpperArm", "LeftLowerArm"},
    {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"},
    {"RightUpperArm", "RightLowerArm"},
    {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"},
    {"LeftUpperLeg", "LeftLowerLeg"},
    {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"},
    {"RightLowerLeg", "RightFoot"},
}

local R6_Bones = {
    {"Head", "Torso"},
    {"Torso", "Left Arm"},
    {"Torso", "Right Arm"},
    {"Torso", "Left Leg"},
    {"Torso", "Right Leg"},
}

local function getTeamColor(plr)
    local ok, color = pcall(function()
        if plr.Team and plr.Team.TeamColor then
            return plr.Team.TeamColor.Color
        end
        return nil
    end)
    if ok and color then
        return color
    end
    return Color3.fromRGB(255, 80, 80)
end

local function worldToScreen(pos)
    local v, onScreen = Camera:WorldToViewportPoint(pos)
    return Vector2.new(v.X, v.Y), onScreen and v.Z > 0, v.Z
end

local function drawBoneLine(fromPart, toPart, color)
    if not fromPart or not toPart then return end
    local a, aOk = worldToScreen(fromPart.Position)
    local b, bOk = worldToScreen(toPart.Position)
    if not aOk or not bOk then return end
    local ok, line = pcall(function()
        local l = Drawing.new("Line")
        l.From = a
        l.To = b
        l.Color = color
        l.Thickness = 1.8
        l.Transparency = 1
        l.Visible = true
        return l
    end)
    if ok and line then
        table.insert(ESPObjects, line)
    end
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
    for _, obj in pairs(ESPObjects) do
        pcall(function() obj:Remove() end)
    end
    ESPObjects = {}

    if not Cheats.ESP.Enabled then return end
    if not HasDrawing then return end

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
                        local a = char:FindFirstChild(pair[1])
                        local b = char:FindFirstChild(pair[2])
                        drawBoneLine(a, b, color)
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

UpdatePlayerList()
print("✅ GK Hub Loaded")
if not HasDrawing then
    print("⚠️ Drawing API not available - ESP disabled on this executor")
end

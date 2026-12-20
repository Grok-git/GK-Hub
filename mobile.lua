local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local isMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

if isMobile then
    if playerGui:FindFirstChild("GKMobileWarn") then
        playerGui.GKMobileWarn:Destroy()
    end

    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "GKMobileWarn"
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = playerGui

    local TitleBar = Instance.new("Frame")
    TitleBar.Name = "TitleBar"
    TitleBar.Size = UDim2.new(0, 320, 0, 42)
    TitleBar.Position = UDim2.new(0.5, -160, 0.5, -90)
    TitleBar.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = ScreenGui

    local BarCorner = Instance.new("UICorner")
    BarCorner.CornerRadius = UDim.new(0, 12)
    BarCorner.Parent = TitleBar

    local BarCornerFix = Instance.new("Frame")
    BarCornerFix.Size = UDim2.new(1, 0, 0.5, 0)
    BarCornerFix.Position = UDim2.new(0, 0, 0.5, 0)
    BarCornerFix.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
    BarCornerFix.BorderSizePixel = 0
    BarCornerFix.Parent = TitleBar

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -50, 1, 0)
    Title.Position = UDim2.new(0, 16, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "GK Hub"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.TextSize = 16
    Title.Font = Enum.Font.GothamBold
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 28, 0, 28)
    CloseBtn.Position = UDim2.new(1, -34, 0.5, -14)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "×"
    CloseBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
    CloseBtn.TextSize = 18
    CloseBtn.Font = Enum.Font.Gotham
    CloseBtn.Parent = TitleBar

    CloseBtn.MouseButton1Click:Connect(function()
        ScreenGui:Destroy()
    end)

    local Content = Instance.new("Frame")
    Content.Name = "Content"
    Content.Size = UDim2.new(0, 320, 0, 130)
    Content.Position = UDim2.new(0.5, -160, 0.5, -48)
    Content.BackgroundColor3 = Color3.fromRGB(63, 63, 63)
    Content.BorderSizePixel = 0
    Content.Parent = ScreenGui

    local ContentCorner = Instance.new("UICorner")
    ContentCorner.CornerRadius = UDim.new(0, 12)
    ContentCorner.Parent = Content

    local ContentTopFix = Instance.new("Frame")
    ContentTopFix.Size = UDim2.new(1, 0, 0.3, 0)
    ContentTopFix.BackgroundColor3 = Color3.fromRGB(63, 63, 63)
    ContentTopFix.BorderSizePixel = 0
    ContentTopFix.Parent = Content

    local WarnTitle = Instance.new("TextLabel")
    WarnTitle.Size = UDim2.new(1, -32, 0, 28)
    WarnTitle.Position = UDim2.new(0, 16, 0, 16)
    WarnTitle.BackgroundTransparency = 1
    WarnTitle.Text = "Mobile Not Supported"
    WarnTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    WarnTitle.TextSize = 16
    WarnTitle.Font = Enum.Font.GothamBold
    WarnTitle.TextXAlignment = Enum.TextXAlignment.Left
    WarnTitle.Parent = Content

    local WarnMsg = Instance.new("TextLabel")
    WarnMsg.Size = UDim2.new(1, -32, 0, 50)
    WarnMsg.Position = UDim2.new(0, 16, 0, 48)
    WarnMsg.BackgroundTransparency = 1
    WarnMsg.Text = "Please execute this script on a PC.\nMobile devices are not supported."
    WarnMsg.TextColor3 = Color3.fromRGB(181, 181, 181)
    WarnMsg.TextSize = 13
    WarnMsg.Font = Enum.Font.Gotham
    WarnMsg.TextXAlignment = Enum.TextXAlignment.Left
    WarnMsg.TextYAlignment = Enum.TextYAlignment.Top
    WarnMsg.TextWrapped = true
    WarnMsg.Parent = Content

    return
end

loadstring(game:HttpGet("https://raw.githubusercontent.com/Grok-git/GK-Hub/refs/heads/main/main.lua", true))()

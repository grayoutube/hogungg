local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

pcall(function()
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    for _, name in ipairs({
        "HogunggMobileHubV1",
        "HogunggMobileHubV2",
        "HogunggMobileHubV3",
        "HogunggColorPickerGui"
    }) do
        local old = parent:FindFirstChild(name)
        if old then old:Destroy() end
    end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HogunggMobileHubV3"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1080
pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not gui.Parent then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

local Config = {
    ESP = false,
    ESPColor = Color3.fromRGB(0, 225, 255),
    SpeedEnabled = false,
    WalkSpeed = 36,
    JumpEnabled = false,
    JumpPower = 75,
    FlyEnabled = false,
    FlySpeed = 70,
    Noclip = false,
    InfJump = false,
    InfNitro = false,
    SpinBot = false,
    SpinSpeed = 14,
    ClickTP = false,
    CamLock = false,
    LowGravity = false,
    AutoJump = false,
    CustomFOV = false,
    FOVValue = 90,
    NoFog = false,
    Fullbright = false,
    AntiAFK = false,
    KillAura = false,
    KillAuraRange = 20,
    SavedCoords = {},
    SoundId = "",
    SoundVolume = 0.75
}

local function makeDraggable(frame)
    local dragging = false
    local activeInput, startPos, frameStart

    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            activeInput = input
            startPos = input.Position
            frameStart = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            activeInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == activeInput then
            local delta = input.Position - startPos
            frame.Position = UDim2.new(
                frameStart.X.Scale,
                frameStart.X.Offset + delta.X,
                frameStart.Y.Scale,
                frameStart.Y.Offset + delta.Y
            )
        end
    end)
end

local function getHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- دکمه شناور دایره‌ای گرادیانتی
local bubbleBtn = Instance.new("TextButton")
bubbleBtn.Name = "ToggleBubble"
bubbleBtn.Size = UDim2.new(0, 54, 0, 54)
bubbleBtn.Position = UDim2.new(0.04, 0, 0.24, 0)
bubbleBtn.BackgroundColor3 = Color3.fromRGB(20, 26, 44)
bubbleBtn.Text = "HG"
bubbleBtn.TextColor3 = Color3.fromRGB(90, 240, 255)
bubbleBtn.Font = Enum.Font.GothamBlack
bubbleBtn.TextSize = 16
bubbleBtn.Active = true
bubbleBtn.Parent = gui
Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
Instance.new("UIAspectRatioConstraint", bubbleBtn).AspectRatio = 1

local bGrad = Instance.new("UIGradient", bubbleBtn)
bGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 36, 62)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 18, 32))
})
bGrad.Rotation = 135

local bStroke = Instance.new("UIStroke", bubbleBtn)
bStroke.Color = Color3.fromRGB(70, 215, 255)
bStroke.Thickness = 2
makeDraggable(bubbleBtn)

-- پنجره اصلی با طراحی شیشه‌ای تیره و نوار وضعیت FPS/Ping
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 376, 0, 286)
mainFrame.Position = UDim2.new(0.5, -188, 0.5, -143)
mainFrame.BackgroundColor3 = Color3.fromRGB(13, 16, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 16)

local mainGrad = Instance.new("UIGradient", mainFrame)
mainGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 25, 42)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(14, 17, 28)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 12, 20))
})
mainGrad.Rotation = 120

local mStroke = Instance.new("UIStroke", mainFrame)
mStroke.Color = Color3.fromRGB(75, 125, 205)
mStroke.Thickness = 1.6
makeDraggable(mainFrame)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(22, 28, 46)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 16)

local accentLine = Instance.new("Frame")
accentLine.Size = UDim2.new(1, -24, 0, 2)
accentLine.Position = UDim2.new(0, 12, 1, -2)
accentLine.BackgroundColor3 = Color3.fromRGB(0, 210, 255)
accentLine.BorderSizePixel = 0
accentLine.Parent = topBar

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0.58, 0, 1, 0)
titleLbl.Position = UDim2.new(0, 14, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "HOGUNGG HUB v3"
titleLbl.TextColor3 = Color3.fromRGB(240, 248, 255)
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local statsLbl = Instance.new("TextLabel")
statsLbl.Size = UDim2.new(0.30, 0, 1, 0)
statsLbl.Position = UDim2.new(0.56, 0, 0, 0)
statsLbl.BackgroundTransparency = 1
statsLbl.Text = "FPS: 60 | --ms"
statsLbl.TextColor3 = Color3.fromRGB(115, 245, 180)
statsLbl.Font = Enum.Font.GothamBold
statsLbl.TextSize = 11
statsLbl.TextXAlignment = Enum.TextXAlignment.Right
statsLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 24)
closeBtn.Position = UDim2.new(1, -38, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(210, 52, 75)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

-- تب‌ها
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 30)
tabBar.Position = UDim2.new(0, 8, 0, 46)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)

local contentHolder = Instance.new("Frame")
contentHolder.Size = UDim2.new(1, -16, 1, -84)
contentHolder.Position = UDim2.new(0, 8, 0, 80)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = mainFrame

local pages = {}
local function createPage(name, index, canvasHeight)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, canvasHeight or 640)
    page.Visible = (index == 1)
    page.Parent = contentHolder

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0.25, -5, 1, 0)
    tabBtn.BackgroundColor3 = (index == 1) and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(25, 31, 48)
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabBtn.Font = Enum.Font.GothamBold
    tabBtn.TextSize = 12
    tabBtn.Parent = tabBar
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 8)

    tabBtn.MouseButton1Click:Connect(function()
        for pName, pFrame in pairs(pages) do
            pFrame.frame.Visible = (pName == name)
            pFrame.btn.BackgroundColor3 = (pName == name) and Color3.fromRGB(0, 150, 255) or Color3.fromRGB(25, 31, 48)
        end
    end)

    pages[name] = { frame = page, btn = tabBtn }
    return page
end

local movePage = createPage("Move", 1, 680)
local espPage = createPage("ESP", 2, 420)
local tpPage = createPage("TP/Cam", 3, 560)
local morePage = createPage("More", 4, 680)

local function addToggle(parent, labelText, initial, onToggle)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 34)
    btn.BackgroundColor3 = initial and Color3.fromRGB(24, 128, 86) or Color3.fromRGB(23, 28, 44)
    btn.Text = labelText .. "  •  " .. (initial and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = initial and Color3.fromRGB(80, 240, 165) or Color3.fromRGB(48, 60, 88)
    stroke.Thickness = 1

    local state = initial
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = labelText .. "  •  " .. (state and "ON" or "OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(24, 128, 86) or Color3.fromRGB(23, 28, 44)
        stroke.Color = state and Color3.fromRGB(80, 240, 165) or Color3.fromRGB(48, 60, 88)
        onToggle(state)
    end)
    return btn
end

local function addAction(parent, labelText, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 34)
    btn.BackgroundColor3 = Color3.fromRGB(28, 64, 122)
    btn.Text = labelText
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke", btn)
    stroke.Color = Color3.fromRGB(85, 145, 235)
    stroke.Thickness = 1
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

-- کنترل WalkSpeed با دکمه‌های کاهش/افزایش و ورودی مستقیم
local speedRow = Instance.new("Frame")
speedRow.Size = UDim2.new(1, -6, 0, 34)
speedRow.BackgroundColor3 = Color3.fromRGB(21, 26, 42)
speedRow.Parent = movePage
Instance.new("UICorner", speedRow).CornerRadius = UDim.new(0, 9)

local minusSpeed = Instance.new("TextButton")
minusSpeed.Size = UDim2.new(0.18, 0, 1, 0)
minusSpeed.BackgroundColor3 = Color3.fromRGB(45, 54, 80)
minusSpeed.Text = "-10"
minusSpeed.TextColor3 = Color3.fromRGB(255, 255, 255)
minusSpeed.Font = Enum.Font.GothamBold
minusSpeed.TextSize = 12
minusSpeed.Parent = speedRow
Instance.new("UICorner", minusSpeed).CornerRadius = UDim.new(0, 9)

local speedInput = Instance.new("TextBox")
speedInput.Size = UDim2.new(0.60, 0, 1, 0)
speedInput.Position = UDim2.new(0.20, 0, 0, 0)
speedInput.BackgroundTransparency = 1
speedInput.Text = "WalkSpeed: 36"
speedInput.TextColor3 = Color3.fromRGB(115, 238, 255)
speedInput.Font = Enum.Font.GothamBold
speedInput.TextSize = 12
speedInput.Parent = speedRow

local plusSpeed = Instance.new("TextButton")
plusSpeed.Size = UDim2.new(0.18, 0, 1, 0)
plusSpeed.Position = UDim2.new(0.82, 0, 0, 0)
plusSpeed.BackgroundColor3 = Color3.fromRGB(0, 140, 245)
plusSpeed.Text = "+10"
plusSpeed.TextColor3 = Color3.fromRGB(255, 255, 255)
plusSpeed.Font = Enum.Font.GothamBold
plusSpeed.TextSize = 12
plusSpeed.Parent = speedRow
Instance.new("UICorner", plusSpeed).CornerRadius = UDim.new(0, 9)

local function syncWalkSpeed(val)
    Config.WalkSpeed = math.clamp(math.floor(val), 8, 250)
    speedInput.Text = "WalkSpeed: " .. tostring(Config.WalkSpeed)
    local h = getHumanoid()
    if h and Config.SpeedEnabled then
        h.WalkSpeed = Config.WalkSpeed
    end
end

minusSpeed.MouseButton1Click:Connect(function() syncWalkSpeed(Config.WalkSpeed - 10) end)
plusSpeed.MouseButton1Click:Connect(function() syncWalkSpeed(Config.WalkSpeed + 10) end)
speedInput.FocusLost:Connect(function()
    local num = tonumber(string.match(speedInput.Text, "%d+"))
    if num then syncWalkSpeed(num) else speedInput.Text = "WalkSpeed: " .. tostring(Config.WalkSpeed) end
end)

-- تب Move
addToggle(movePage, "Speed Control", false, function(v)
    Config.SpeedEnabled = v
    local h = getHumanoid()
    if h then h.WalkSpeed = v and Config.WalkSpeed or 16 end
end)

addToggle(movePage, "High Jump", false, function(v)
    Config.JumpEnabled = v
    local h = getHumanoid()
    if h then
        h.UseJumpPower = true
        h.JumpPower = v and Config.JumpPower or 50
    end
end)

addToggle(movePage, "Low Gravity", false, function(v)
    Config.LowGravity = v
    Workspace.Gravity = v and 65 or 196.2
end)

addToggle(movePage, "Auto Jump", false, function(v)
    Config.AutoJump = v
end)

addToggle(movePage, "Fly Hack", false, function(v)
    Config.FlyEnabled = v
end)

addToggle(movePage, "Noclip", false, function(v)
    Config.Noclip = v
end)

addToggle(movePage, "Infinite Jump", false, function(v)
    Config.InfJump = v
end)

addToggle(movePage, "Spinbot", false, function(v)
    Config.SpinBot = v
end)

addToggle(movePage, "Infinite Nitro / Boost", false, function(v)
    Config.InfNitro = v
end)

-- پنجره گرافیکی انتخاب رنگ (Color Picker GUI) برای ESP
local function updateESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hl = plr.Character:FindFirstChild("HogunggESP")
            if Config.ESP then
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "HogunggESP"
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = plr.Character
                end
                hl.FillColor = Config.ESPColor
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            elseif hl then
                hl:Destroy()
            end
        end
    end
end

local pickerGui = Instance.new("Frame")
pickerGui.Name = "HogunggColorPickerGui"
pickerGui.Size = UDim2.new(0, 270, 0, 210)
pickerGui.Position = UDim2.new(0.5, -135, 0.5, -105)
pickerGui.BackgroundColor3 = Color3.fromRGB(16, 20, 32)
pickerGui.BorderSizePixel = 0
pickerGui.Active = true
pickerGui.Visible = false
pickerGui.Parent = gui
Instance.new("UICorner", pickerGui).CornerRadius = UDim.new(0, 14)
local pkStroke = Instance.new("UIStroke", pickerGui)
pkStroke.Color = Color3.fromRGB(0, 215, 255)
pkStroke.Thickness = 1.6
makeDraggable(pickerGui)

local pkTitle = Instance.new("TextLabel")
pkTitle.Size = UDim2.new(1, -40, 0, 32)
pkTitle.Position = UDim2.new(0, 12, 0, 0)
pkTitle.BackgroundTransparency = 1
pkTitle.Text = "ESP Color Picker GUI"
pkTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
pkTitle.Font = Enum.Font.GothamBold
pkTitle.TextSize = 13
pkTitle.TextXAlignment = Enum.TextXAlignment.Left
pkTitle.Parent = pickerGui

local pkClose = Instance.new("TextButton")
pkClose.Size = UDim2.new(0, 26, 0, 22)
pkClose.Position = UDim2.new(1, -34, 0, 5)
pkClose.BackgroundColor3 = Color3.fromRGB(190, 50, 70)
pkClose.Text = "X"
pkClose.TextColor3 = Color3.fromRGB(255, 255, 255)
pkClose.Font = Enum.Font.GothamBold
pkClose.TextSize = 12
pkClose.Parent = pickerGui
Instance.new("UICorner", pkClose).CornerRadius = UDim.new(0, 6)
pkClose.MouseButton1Click:Connect(function() pickerGui.Visible = false end)

local previewBox = Instance.new("Frame")
previewBox.Size = UDim2.new(1, -24, 0, 28)
previewBox.Position = UDim2.new(0, 12, 0, 34)
previewBox.BackgroundColor3 = Config.ESPColor
previewBox.Parent = pickerGui
Instance.new("UICorner", previewBox).CornerRadius = UDim.new(0, 8)

local rgbVal = { r = 0, g = 225, b = 255 }

local function createChannelControl(channelKey, labelPrefix, yPos)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -24, 0, 30)
    row.Position = UDim2.new(0, 12, 0, yPos)
    row.BackgroundColor3 = Color3.fromRGB(24, 30, 46)
    row.Parent = pickerGui
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local subBtn = Instance.new("TextButton")
    subBtn.Size = UDim2.new(0.18, 0, 1, 0)
    subBtn.BackgroundColor3 = Color3.fromRGB(48, 56, 82)
    subBtn.Text = "-25"
    subBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    subBtn.Font = Enum.Font.GothamBold
    subBtn.TextSize = 11
    subBtn.Parent = row
    Instance.new("UICorner", subBtn).CornerRadius = UDim.new(0, 7)

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0.64, 0, 1, 0)
    valLbl.Position = UDim2.new(0.18, 0, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = labelPrefix .. ": " .. tostring(rgbVal[channelKey])
    valLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.Parent = row

    local addBtn = Instance.new("TextButton")
    addBtn.Size = UDim2.new(0.18, 0, 1, 0)
    addBtn.Position = UDim2.new(0.82, 0, 0, 0)
    addBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 240)
    addBtn.Text = "+25"
    addBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addBtn.Font = Enum.Font.GothamBold
    addBtn.TextSize = 11
    addBtn.Parent = row
    Instance.new("UICorner", addBtn).CornerRadius = UDim.new(0, 7)

    local function step(delta)
        rgbVal[channelKey] = math.clamp(rgbVal[channelKey] + delta, 0, 255)
        valLbl.Text = labelPrefix .. ": " .. tostring(rgbVal[channelKey])
        local col = Color3.fromRGB(rgbVal.r, rgbVal.g, rgbVal.b)
        previewBox.BackgroundColor3 = col
        Config.ESPColor = col
        updateESP()
    end

    subBtn.MouseButton1Click:Connect(function() step(-25) end)
    addBtn.MouseButton1Click:Connect(function() step(25) end)
end

createChannelControl("r", "Red (R)", 70)
createChannelControl("g", "Green (G)", 106)
createChannelControl("b", "Blue (B)", 142)

local applyColorBtn = Instance.new("TextButton")
applyColorBtn.Size = UDim2.new(1, -24, 0, 26)
applyColorBtn.Position = UDim2.new(0, 12, 0, 178)
applyColorBtn.BackgroundColor3 = Color3.fromRGB(26, 132, 88)
applyColorBtn.Text = "Confirm ESP Color"
applyColorBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
applyColorBtn.Font = Enum.Font.GothamBold
applyColorBtn.TextSize = 12
applyColorBtn.Parent = pickerGui
Instance.new("UICorner", applyColorBtn).CornerRadius = UDim.new(0, 7)
applyColorBtn.MouseButton1Click:Connect(function()
    Config.ESPColor = Color3.fromRGB(rgbVal.r, rgbVal.g, rgbVal.b)
    updateESP()
    pickerGui.Visible = false
end)

-- تب ESP
addToggle(espPage, "Player ESP", false, function(v)
    Config.ESP = v
    updateESP()
end)

addAction(espPage, "Open ESP Color Picker GUI", function()
    pickerGui.Visible = not pickerGui.Visible
end)

-- تب TP/Cam (تلپورت، ذخیره مختصات، اسپکتیت و قفل دوربین)
local coordBox = Instance.new("TextBox")
coordBox.Size = UDim2.new(1, -6, 0, 32)
coordBox.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
coordBox.Text = ""
coordBox.PlaceholderText = "مختصات X, Y, Z..."
coordBox.TextColor3 = Color3.fromRGB(255, 255, 255)
coordBox.Font = Enum.Font.Gotham
coordBox.TextSize = 12
coordBox.Parent = tpPage
Instance.new("UICorner", coordBox).CornerRadius = UDim.new(0, 8)

addAction(tpPage, "Copy Current Coords", function()
    local hrp = getHRP()
    if hrp then
        local txt = string.format("%.1f, %.1f, %.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
        coordBox.Text = txt
        pcall(function()
            if setclipboard then setclipboard(txt) end
        end)
    end
end)

addAction(tpPage, "Save Location Slot", function()
    local hrp = getHRP()
    if hrp then
        table.insert(Config.SavedCoords, hrp.CFrame)
    end
end)

addAction(tpPage, "TP to Last Saved Slot", function()
    local hrp = getHRP()
    local last = Config.SavedCoords[#Config.SavedCoords]
    if hrp and last then
        hrp.CFrame = last
    end
end)

addAction(tpPage, "TP to Box Coords (X,Y,Z)", function()
    local hrp = getHRP()
    local x, y, z = string.match(coordBox.Text, "([%-?%d%.]+)%s*,%s*([%-?%d%.]+)%s*,%s*([%-?%d%.]+)")
    if hrp and x and y and z then
        hrp.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
    end
end)

addAction(tpPage, "TP to Nearest Player", function()
    local hrp = getHRP()
    if not hrp then return end
    local nearest, bestDist = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
            if pRoot then
                local d = (pRoot.Position - hrp.Position).Magnitude
                if d < bestDist then
                    bestDist = d
                    nearest = pRoot
                end
            end
        end
    end
    if nearest then
        hrp.CFrame = nearest.CFrame * CFrame.new(0, 0, -3)
    end
end)

addToggle(tpPage, "Click Teleport", false, function(v)
    Config.ClickTP = v
end)

addToggle(tpPage, "Camera Lock Nearest", false, function(v)
    Config.CamLock = v
end)

local spectateIndex = 0
addAction(tpPage, "Spectate Next / Reset Cam", function()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChildOfClass("Humanoid") then
            table.insert(list, plr.Character:FindFirstChildOfClass("Humanoid"))
        end
    end
    if #list == 0 then
        local myHum = getHumanoid()
        if myHum then Workspace.CurrentCamera.CameraSubject = myHum end
        return
    end
    spectateIndex += 1
    if spectateIndex > #list then
        spectateIndex = 0
        local myHum = getHumanoid()
        if myHum then Workspace.CurrentCamera.CameraSubject = myHum end
    else
        Workspace.CurrentCamera.CameraSubject = list[spectateIndex]
    end
end)

-- تب More
addToggle(morePage, "Custom FOV (90)", false, function(v)
    Config.CustomFOV = v
    Workspace.CurrentCamera.FieldOfView = v and Config.FOVValue or 70
end)

addToggle(morePage, "No Fog / Clear Sky", false, function(v)
    Config.NoFog = v
    if v then
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e6
    else
        Lighting.FogEnd = 1000
    end
end)

addToggle(morePage, "Fullbright", false, function(v)
    Config.Fullbright = v
    if v then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
    else
        Lighting.GlobalShadows = true
    end
end)

addToggle(morePage, "Anti-AFK", false, function(v)
    Config.AntiAFK = v
end)

addToggle(morePage, "Kill Aura (Nearby)", false, function(v)
    Config.KillAura = v
end)

addAction(morePage, "Rejoin Current Server", function()
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
    end)
end)

addAction(morePage, "Server Hop (New Server)", function()
    pcall(function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end)
end)

local soundInput = Instance.new("TextBox")
soundInput.Size = UDim2.new(1, -6, 0, 32)
soundInput.BackgroundColor3 = Color3.fromRGB(22, 26, 40)
soundInput.Text = ""
soundInput.PlaceholderText = "Sound ID (مثال: 1837849285)"
soundInput.TextColor3 = Color3.fromRGB(255, 255, 255)
soundInput.Font = Enum.Font.Gotham
soundInput.TextSize = 12
soundInput.Parent = morePage
Instance.new("UICorner", soundInput).CornerRadius = UDim.new(0, 8)

local customAudio = Instance.new("Sound")
customAudio.Name = "HogunggCustomSound"
customAudio.Looped = true
customAudio.Parent = gui

addAction(morePage, "Play / Stop Custom Sound", function()
    if customAudio.IsPlaying then
        customAudio:Stop()
    else
        local digits = string.match(soundInput.Text, "%d+")
        if digits then
            customAudio.SoundId = "rbxassetid://" .. digits
            customAudio.Volume = Config.SoundVolume
            customAudio:Play()
        end
    end
end)

-- رویدادها
closeBtn.MouseButton1Click:Connect(function() mainFrame.Visible = false end)
bubbleBtn.MouseButton1Click:Connect(function() mainFrame.Visible = not mainFrame.Visible end)

UserInputService.JumpRequest:Connect(function()
    if Config.InfJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed or not Config.ClickTP then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local hrp = getHRP()
        local cam = Workspace.CurrentCamera
        if hrp and cam then
            local pos = input.Position
            local unitRay = cam:ViewportPointToRay(pos.X, pos.Y)
            local hit = Workspace:Raycast(unitRay.Origin, unitRay.Direction * 500)
            if hit then
                hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
            end
        end
    end
end)

LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightBracket, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightBracket, false, game)
        end)
    end
end)

local flyBV, flyBG
local function resetFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
end

local fpsAccum, fpsFrames = 0, 0
RunService.Heartbeat:Connect(function(dt)
    fpsAccum += dt
    fpsFrames += 1
    if fpsAccum >= 0.6 then
        local fps = math.floor(fpsFrames / fpsAccum)
        local ping = 0
        pcall(function()
            ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        statsLbl.Text = string.format("FPS: %d | %dms", fps, ping)
        fpsAccum = 0
        fpsFrames = 0
    end

    local hrp = getHRP()
    local hum = getHumanoid()

    if hum and Config.SpeedEnabled then
        hum.WalkSpeed = Config.WalkSpeed
    end

    if hum and Config.JumpEnabled then
        hum.UseJumpPower = true
        hum.JumpPower = Config.JumpPower
    end

    if hum and Config.AutoJump and hum.FloorMaterial ~= Enum.Material.Air then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end

    if Config.SpinBot and hrp then
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Config.SpinSpeed), 0)
    end

    if Config.CamLock and hrp then
        local nearestRoot = nil
        local bestD = math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                local h = plr.Character:FindFirstChildOfClass("Humanoid")
                if r and h and h.Health > 0 then
                    local d = (r.Position - hrp.Position).Magnitude
                    if d < bestD then
                        bestD = d
                        nearestRoot = r
                    end
                end
            end
        end
        if nearestRoot then
            local cam = Workspace.CurrentCamera
            cam.CFrame = CFrame.lookAt(cam.CFrame.Position, nearestRoot.Position)
        end
    end

    if Config.FlyEnabled and hrp then
        if not flyBV or not flyBG then
            resetFly()
            flyBG = Instance.new("BodyGyro")
            flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
            flyBG.Parent = hrp

            flyBV = Instance.new("BodyVelocity")
            flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
            flyBV.Parent = hrp
        end
        local cam = Workspace.CurrentCamera
        local move = hum and hum.MoveDirection or Vector3.zero
        flyBG.CFrame = CFrame.lookAt(hrp.Position, hrp.Position + cam.CFrame.LookVector)
        flyBV.Velocity = move * Config.FlySpeed
    else
        resetFly()
    end

    if Config.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if Config.KillAura and hrp then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
                local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
                if pRoot and pHum and pHum.Health > 0 then
                    if (pRoot.Position - hrp.Position).Magnitude <= Config.KillAuraRange then
                        pcall(function()
                            if LocalPlayer.Character:FindFirstChildOfClass("Tool") then
                                LocalPlayer.Character:FindFirstChildOfClass("Tool"):Activate()
                            end
                        end)
                    end
                end
            end
        end
    end
end)

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Config.ESP then updateESP() end
    end)
end)

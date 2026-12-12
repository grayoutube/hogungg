local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

-- پاکسازی UI قبلی اگر دوباره اجرا شد
pcall(function()
    local parent = (gethui and gethui()) or game:GetService("CoreGui")
    local old = parent:FindFirstChild("HogunggMobileHubV1")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "HogunggMobileHubV1"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 1050
pcall(function()
    gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")
end)
if not gui.Parent then
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- وضعیت کلی قابلیت‌ها
local Config = {
    ESP = false,
    ESPColor = Color3.fromRGB(0, 225, 255),
    SpeedEnabled = false,
    WalkSpeed = 32,
    FlyEnabled = false,
    FlySpeed = 65,
    Noclip = false,
    InfJump = false,
    InfNitro = false,
    AntiAFK = false,
    KillAura = false,
    KillAuraRange = 18,
    SavedCoords = {},
    SoundId = "",
    SoundVolume = 0.7
}

-- تابع جابه‌جایی روان برای موبایل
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

-- دکمه شناور کوچک باز/بسته کردن پنل در موبایل
local bubbleBtn = Instance.new("TextButton")
bubbleBtn.Name = "ToggleBubble"
bubbleBtn.Size = UDim2.new(0, 56, 0, 56)
bubbleBtn.Position = UDim2.new(0.04, 0, 0.22, 0)
bubbleBtn.BackgroundColor3 = Color3.fromRGB(22, 24, 38)
bubbleBtn.Text = "HUB"
bubbleBtn.TextColor3 = Color3.fromRGB(0, 225, 255)
bubbleBtn.Font = Enum.Font.GothamBlack
bubbleBtn.TextSize = 15
bubbleBtn.Active = true
bubbleBtn.Parent = gui
Instance.new("UICorner", bubbleBtn).CornerRadius = UDim.new(1, 0)
local bStroke = Instance.new("UIStroke", bubbleBtn)
bStroke.Color = Color3.fromRGB(0, 225, 255)
bStroke.Thickness = 2
makeDraggable(bubbleBtn)

-- پنجره اصلی مدرن و جمع‌وجور برای موبایل
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 340, 0, 260)
mainFrame.Position = UDim2.new(0.5, -170, 0.5, -130)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 17, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Visible = true
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 14)
local mStroke = Instance.new("UIStroke", mainFrame)
mStroke.Color = Color3.fromRGB(60, 75, 110)
mStroke.Thickness = 1.5
makeDraggable(mainFrame)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundColor3 = Color3.fromRGB(22, 25, 38)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 14)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(1, -80, 1, 0)
titleLbl.Position = UDim2.new(0, 12, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "HOGUNGG MOBILE HUB"
titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 14
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 30, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 65)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 13
closeBtn.Parent = topBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

-- تب‌ها
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 28)
tabBar.Position = UDim2.new(0, 8, 0, 42)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabLayout = Instance.new("UIListLayout", tabBar)
tabLayout.FillDirection = Enum.FillDirection.Horizontal
tabLayout.Padding = UDim.new(0, 6)

local contentHolder = Instance.new("Frame")
contentHolder.Size = UDim2.new(1, -16, 1, -78)
contentHolder.Position = UDim2.new(0, 8, 0, 74)
contentHolder.BackgroundTransparency = 1
contentHolder.Parent = mainFrame

local pages = {}
local function createPage(name, index)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 4
    page.CanvasSize = UDim2.new(0, 0, 0, 520)
    page.Visible = (index == 1)
    page.Parent = contentHolder

    local layout = Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    local tabBtn = Instance.new("TextButton")
    tabBtn.Size = UDim2.new(0.24, -4, 1, 0)
    tabBtn.BackgroundColor3 = (index == 1) and Color3.fromRGB(0, 145, 255) or Color3.fromRGB(28, 32, 48)
    tabBtn.Text = name
    tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    tabBtn.Font = Enum.Font.GothamBold
    tabBtn.TextSize = 11
    tabBtn.Parent = tabBar
    Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)

    tabBtn.MouseButton1Click:Connect(function()
        for pName, pFrame in pairs(pages) do
            pFrame.frame.Visible = (pName == name)
            pFrame.btn.BackgroundColor3 = (pName == name) and Color3.fromRGB(0, 145, 255) or Color3.fromRGB(28, 32, 48)
        end
    end)

    pages[name] = { frame = page, btn = tabBtn }
    return page
end

local movePage = createPage("Move", 1)
local espPage = createPage("ESP", 2)
local tpPage = createPage("TP/Save", 3)
local miscPage = createPage("More", 4)

local function addToggle(parent, labelText, initial, onToggle)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 32)
    btn.BackgroundColor3 = initial and Color3.fromRGB(25, 115, 75) or Color3.fromRGB(26, 30, 44)
    btn.Text = labelText .. ": " .. (initial and "ON" or "OFF")
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)

    local state = initial
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = labelText .. ": " .. (state and "ON" or "OFF")
        btn.BackgroundColor3 = state and Color3.fromRGB(25, 115, 75) or Color3.fromRGB(26, 30, 44)
        onToggle(state)
    end)
end

local function addAction(parent, labelText, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -6, 0, 32)
    btn.BackgroundColor3 = Color3.fromRGB(32, 68, 120)
    btn.Text = labelText
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

-- توابع کمکی حرکت، ESP و تلپورت
local function getHRP()
    local c = LocalPlayer.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local c = LocalPlayer.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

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
                hl.OutlineColor = Config.ESPColor
            elseif hl then
                hl:Destroy()
            end
        end
    end
end

-- تب Move
addToggle(movePage, "Speed Hack", false, function(v)
    Config.SpeedEnabled = v
    local h = getHumanoid()
    if h and not v then h.WalkSpeed = 16 end
end)

addAction(movePage, "Boost Speed (+16)", function()
    Config.WalkSpeed = math.min(Config.WalkSpeed + 16, 150)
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

addToggle(movePage, "Infinite Nitro / Boost", false, function(v)
    Config.InfNitro = v
end)

-- تب ESP
addToggle(espPage, "Player ESP", false, function(v)
    Config.ESP = v
    updateESP()
end)

local colorPresets = {
    { name = "Cyan", col = Color3.fromRGB(0, 225, 255) },
    { name = "Red", col = Color3.fromRGB(255, 65, 95) },
    { name = "Green", col = Color3.fromRGB(60, 245, 130) },
    { name = "Yellow", col = Color3.fromRGB(255, 215, 0) }
}

for _, preset in ipairs(colorPresets) do
    addAction(espPage, "ESP Color: " .. preset.name, function()
        Config.ESPColor = preset.col
        updateESP()
    end)
end

-- تب TP/Save (تلپورت به پلیر، کپی و ذخیره مختصات)
local coordBox = Instance.new("TextBox")
coordBox.Size = UDim2.new(1, -6, 0, 32)
coordBox.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
coordBox.Text = ""
coordBox.PlaceholderText = "مختصات X, Y, Z یا کپی‌شده..."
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

-- تب More (Anti-AFK، Kill Aura، پخش کاستوم و...)
addToggle(miscPage, "Anti-AFK", false, function(v)
    Config.AntiAFK = v
end)

addToggle(miscPage, "Kill Aura (Nearby)", false, function(v)
    Config.KillAura = v
end)

local soundInput = Instance.new("TextBox")
soundInput.Size = UDim2.new(1, -6, 0, 32)
soundInput.BackgroundColor3 = Color3.fromRGB(24, 28, 42)
soundInput.Text = ""
soundInput.PlaceholderText = "Sound ID (مثال: 1837849285)"
soundInput.TextColor3 = Color3.fromRGB(255, 255, 255)
soundInput.Font = Enum.Font.Gotham
soundInput.TextSize = 12
soundInput.Parent = miscPage
Instance.new("UICorner", soundInput).CornerRadius = UDim.new(0, 8)

local customAudio = Instance.new("Sound")
customAudio.Name = "HogunggCustomSound"
customAudio.Looped = true
customAudio.Parent = gui

addAction(miscPage, "Play / Stop Custom Sound", function()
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

-- کنترل باز/بسته شدن
closeBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = false
end)

bubbleBtn.MouseButton1Click:Connect(function()
    mainFrame.Visible = not mainFrame.Visible
end)

-- پرش نامحدود
UserInputService.JumpRequest:Connect(function()
    if Config.InfJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Anti-AFK
LocalPlayer.Idled:Connect(function()
    if Config.AntiAFK then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightBracket, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightBracket, false, game)
        end)
    end
end)

-- حلقه اصلی حرکت، Noclip و Kill Aura
local flyBV, flyBG
local function resetFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
end

RunService.Heartbeat:Connect(function()
    local hrp = getHRP()
    local hum = getHumanoid()

    if hum and Config.SpeedEnabled then
        hum.WalkSpeed = Config.WalkSpeed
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

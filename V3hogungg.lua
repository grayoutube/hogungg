-- HOGUNGG MOBILE HUB v4 (Rayfield Edition)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local TeleportService = game:GetService("TeleportService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer

local Rayfield = nil
local ok, err = pcall(function()
    Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not ok or not Rayfield then
    warn("[Hogungg Hub] Rayfield failed to load:", tostring(err))
    return
end

local State = {
    SpeedEnabled = false,
    WalkSpeed = 36,
    JumpEnabled = false,
    JumpPower = 75,
    FlyEnabled = false,
    FlySpeed = 70,
    Noclip = false,
    InfJump = false,
    AutoJump = false,
    AirWalk = false,
    LowGravity = false,
    AntiVoid = false,
    AntiSit = false,
    SpinBot = false,
    SpinSpeed = 15,

    ESP = false,
    ESPNames = false,
    ESPColor = Color3.fromRGB(0, 225, 255),
    Fullbright = false,
    NoFog = false,
    CustomFOV = false,
    FOVValue = 90,
    XRay = false,

    KillAura = false,
    KillAuraRange = 20,
    HitboxEnabled = false,
    HitboxSize = 8,
    CamLock = false,
    AutoInteract = false,
    AutoCollect = false,

    ClickTP = false,
    SelectedPlayerName = "",
    SavedWaypoints = {},

    AntiAFK = true,
    SoundId = "",
    SoundVolume = 0.75
}

local function getHRP()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function notify(title, content, duration)
    pcall(function()
        Rayfield:Notify({
            Title = title,
            Content = content,
            Duration = duration or 3
        })
    end)
end

local Window = Rayfield:CreateWindow({
    Name = "HOGUNGG HUB v4  |  MOBILE",
    LoadingTitle = "HOGUNGG MOBILE HUB",
    LoadingSubtitle = "Loading Modules & Debugging...",
    ConfigurationSaving = {
        Enabled = false
    },
    KeySystem = false
})

local MoveTab = Window:CreateTab("Movement", 4483362458)
local VisualTab = Window:CreateTab("Visual & ESP", 4483362458)
local CombatTab = Window:CreateTab("Combat", 4483362458)
local TeleportTab = Window:CreateTab("Teleport", 4483362458)
local WorldTab = Window:CreateTab("World & Farm", 4483362458)
local MiscTab = Window:CreateTab("System & Audio", 4483362458)

----------------------------------------------------------------
-- 1. MOVEMENT TAB
----------------------------------------------------------------
MoveTab:CreateSection("Speed & Jump Control")

MoveTab:CreateToggle({
    Name = "Enable Speed Control",
    CurrentValue = false,
    Callback = function(v)
        State.SpeedEnabled = v
        local h = getHumanoid()
        if h and not v then h.WalkSpeed = 16 end
    end
})

MoveTab:CreateSlider({
    Name = "WalkSpeed Value",
    Range = {16, 250},
    Increment = 2,
    Suffix = " Speed",
    CurrentValue = 36,
    Callback = function(v)
        State.WalkSpeed = v
    end
})

MoveTab:CreateToggle({
    Name = "Enable High Jump",
    CurrentValue = false,
    Callback = function(v)
        State.JumpEnabled = v
        local h = getHumanoid()
        if h and not v then
            h.UseJumpPower = true
            h.JumpPower = 50
        end
    end
})

MoveTab:CreateSlider({
    Name = "JumpPower Value",
    Range = {50, 300},
    Increment = 5,
    Suffix = " Power",
    CurrentValue = 75,
    Callback = function(v)
        State.JumpPower = v
    end
})

MoveTab:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Callback = function(v) State.InfJump = v end
})

MoveTab:CreateToggle({
    Name = "Auto Jump (Bunny Hop)",
    CurrentValue = false,
    Callback = function(v) State.AutoJump = v end
})

MoveTab:CreateSection("Flight & Physics")

MoveTab:CreateToggle({
    Name = "Mobile Fly Hack",
    CurrentValue = false,
    Callback = function(v) State.FlyEnabled = v end
})

MoveTab:CreateSlider({
    Name = "Fly Speed",
    Range = {20, 220},
    Increment = 5,
    Suffix = " Fly",
    CurrentValue = 70,
    Callback = function(v) State.FlySpeed = v end
})

MoveTab:CreateToggle({
    Name = "Noclip (Pass Through Walls)",
    CurrentValue = false,
    Callback = function(v) State.Noclip = v end
})

MoveTab:CreateToggle({
    Name = "Air Walk (Invisible Floor)",
    CurrentValue = false,
    Callback = function(v) State.AirWalk = v end
})

MoveTab:CreateToggle({
    Name = "Low Gravity (Moon Mode)",
    CurrentValue = false,
    Callback = function(v)
        State.LowGravity = v
        Workspace.Gravity = v and 65 or 196.2
    end
})

MoveTab:CreateToggle({
    Name = "Anti-Void (Auto Rescue)",
    CurrentValue = false,
    Callback = function(v) State.AntiVoid = v end
})

MoveTab:CreateToggle({
    Name = "Anti-Sit (Prevent Seat Lock)",
    CurrentValue = false,
    Callback = function(v) State.AntiSit = v end
})

MoveTab:CreateToggle({
    Name = "Spinbot",
    CurrentValue = false,
    Callback = function(v) State.SpinBot = v end
})

MoveTab:CreateButton({
    Name = "Forward Dash (+25 Studs)",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.new(0, 0, -25)
        end
    end
})

----------------------------------------------------------------
-- 2. VISUAL & ESP TAB
----------------------------------------------------------------
VisualTab:CreateSection("Player ESP & Color Picker")

local function refreshESP()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local char = plr.Character
            local hl = char:FindFirstChild("HogunggESP_HL")
            local head = char:FindFirstChild("Head")
            local tag = head and head:FindFirstChild("HogunggESP_Tag")

            if State.ESP then
                if not hl then
                    hl = Instance.new("Highlight")
                    hl.Name = "HogunggESP_HL"
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = char
                end
                hl.FillColor = State.ESPColor
                hl.OutlineColor = Color3.fromRGB(255, 255, 255)
                hl.FillTransparency = 0.45
            elseif hl then
                hl:Destroy()
            end

            if State.ESP and State.ESPNames and head then
                if not tag then
                    tag = Instance.new("BillboardGui")
                    tag.Name = "HogunggESP_Tag"
                    tag.Size = UDim2.new(0, 140, 0, 36)
                    tag.StudsOffset = Vector3.new(0, 2.6, 0)
                    tag.AlwaysOnTop = true
                    tag.Parent = head

                    local lbl = Instance.new("TextLabel")
                    lbl.Name = "Info"
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.BackgroundTransparency = 1
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextSize = 12
                    lbl.TextStrokeTransparency = 0.3
                    lbl.Parent = tag
                end
                local infoLbl = tag:FindFirstChild("Info")
                if infoLbl then
                    local myRoot = getHRP()
                    local pRoot = char:FindFirstChild("HumanoidRootPart")
                    local dist = (myRoot and pRoot) and math.floor((myRoot.Position - pRoot.Position).Magnitude) or 0
                    infoLbl.Text = string.format("%s [%dm]", plr.DisplayName, dist)
                    infoLbl.TextColor3 = State.ESPColor
                end
            elseif tag then
                tag:Destroy()
            end
        end
    end
end

VisualTab:CreateToggle({
    Name = "Player Highlight ESP",
    CurrentValue = false,
    Callback = function(v)
        State.ESP = v
        refreshESP()
    end
})

VisualTab:CreateToggle({
    Name = "ESP Name & Distance Tag",
    CurrentValue = false,
    Callback = function(v)
        State.ESPNames = v
        refreshESP()
    end
})

VisualTab:CreateColorPicker({
    Name = "ESP Color Palette (Tap to Open)",
    Color = Color3.fromRGB(0, 225, 255),
    Callback = function(newColor)
        State.ESPColor = newColor
        refreshESP()
    end
})

VisualTab:CreateSection("Environment & Camera")

VisualTab:CreateToggle({
    Name = "Fullbright (Night Vision)",
    CurrentValue = false,
    Callback = function(v)
        State.Fullbright = v
        if v then
            Lighting.Brightness = 2.2
            Lighting.ClockTime = 14
            Lighting.GlobalShadows = false
        else
            Lighting.GlobalShadows = true
        end
    end
})

VisualTab:CreateToggle({
    Name = "No Fog / Clear Atmosphere",
    CurrentValue = false,
    Callback = function(v)
        State.NoFog = v
        Lighting.FogEnd = v and 1e6 or 1000
    end
})

VisualTab:CreateToggle({
    Name = "X-Ray Map Transparency",
    CurrentValue = false,
    Callback = function(v)
        State.XRay = v
        for _, obj in ipairs(Workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(LocalPlayer.Character or Instance.new("Folder")) then
                if v then
                    if obj.Transparency < 0.5 then
                        obj:SetAttribute("OrigTrans", obj.Transparency)
                        obj.Transparency = 0.65
                    end
                else
                    local orig = obj:GetAttribute("OrigTrans")
                    if orig ~= nil then
                        obj.Transparency = orig
                        obj:SetAttribute("OrigTrans", nil)
                    end
                end
            end
        end
    end
})

VisualTab:CreateToggle({
    Name = "Enable Custom FOV",
    CurrentValue = false,
    Callback = function(v)
        State.CustomFOV = v
        Workspace.CurrentCamera.FieldOfView = v and State.FOVValue or 70
    end
})

VisualTab:CreateSlider({
    Name = "Camera Field of View (FOV)",
    Range = {60, 120},
    Increment = 2,
    Suffix = " FOV",
    CurrentValue = 90,
    Callback = function(v)
        State.FOVValue = v
        if State.CustomFOV then
            Workspace.CurrentCamera.FieldOfView = v
        end
    end
})

----------------------------------------------------------------
-- 3. COMBAT TAB
----------------------------------------------------------------
CombatTab:CreateSection("Melee & Aim Assist")

CombatTab:CreateToggle({
    Name = "Kill Aura (Auto Tool Swing)",
    CurrentValue = false,
    Callback = function(v) State.KillAura = v end
})

CombatTab:CreateSlider({
    Name = "Kill Aura Range",
    Range = {8, 50},
    Increment = 2,
    Suffix = " Studs",
    CurrentValue = 20,
    Callback = function(v) State.KillAuraRange = v end
})

CombatTab:CreateToggle({
    Name = "Camera Lock on Nearest",
    CurrentValue = false,
    Callback = function(v) State.CamLock = v end
})

CombatTab:CreateToggle({
    Name = "Hitbox Expander (Visual/Local)",
    CurrentValue = false,
    Callback = function(v)
        State.HitboxEnabled = v
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    if v then
                        r.Size = Vector3.new(State.HitboxSize, State.HitboxSize, State.HitboxSize)
                        r.Transparency = 0.7
                        r.CanCollide = false
                    else
                        r.Size = Vector3.new(2, 2, 1)
                        r.Transparency = 1
                    end
                end
            end
        end
    end
})

CombatTab:CreateSlider({
    Name = "Hitbox Size",
    Range = {4, 24},
    Increment = 2,
    Suffix = " Size",
    CurrentValue = 8,
    Callback = function(v) State.HitboxSize = v end
})

----------------------------------------------------------------
-- 4. TELEPORT TAB
----------------------------------------------------------------
TeleportTab:CreateSection("Player Teleport")

local function getPlayerNames()
    local names = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            table.insert(names, plr.Name)
        end
    end
    if #names == 0 then
        table.insert(names, "No Other Players")
    end
    return names
end

local playerDropdown = TeleportTab:CreateDropdown({
    Name = "Select Target Player",
    Options = getPlayerNames(),
    CurrentOption = {getPlayerNames()[1]},
    Callback = function(option)
        State.SelectedPlayerName = type(option) == "table" and option[1] or option
    end
})

TeleportTab:CreateButton({
    Name = "Refresh Player List",
    Callback = function()
        local list = getPlayerNames()
        playerDropdown:Refresh(list)
        State.SelectedPlayerName = list[1]
        notify("Players", "Player list updated.")
    end
})

TeleportTab:CreateButton({
    Name = "TP to Selected Player",
    Callback = function()
        local target = Players:FindFirstChild(State.SelectedPlayerName)
        local myRoot = getHRP()
        local tRoot = target and target.Character and target.Character:FindFirstChild("HumanoidRootPart")
        if myRoot and tRoot then
            myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 0, -3)
        else
            notify("Teleport", "Target player not found or not spawned.")
        end
    end
})

TeleportTab:CreateButton({
    Name = "TP to Nearest Player",
    Callback = function()
        local myRoot = getHRP()
        if not myRoot then return end
        local bestRoot, bestDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = (r.Position - myRoot.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
                        bestRoot = r
                    end
                end
            end
        end
        if bestRoot then
            myRoot.CFrame = bestRoot.CFrame * CFrame.new(0, 0, -3)
        end
    end
})

TeleportTab:CreateSection("Coordinates & Waypoints")

local coordText = ""
local coordInput = TeleportTab:CreateInput({
    Name = "Coordinates (X, Y, Z)",
    PlaceholderText = "مثال: 120.5, 45.0, -310.2",
    RemoveTextAfterFocusLost = false,
    Callback = function(txt)
        coordText = txt
    end
})

TeleportTab:CreateButton({
    Name = "Copy Current Coordinates",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            local formatted = string.format("%.1f, %.1f, %.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
            coordText = formatted
            pcall(function() coordInput:Set(formatted) end)
            pcall(function()
                if setclipboard then setclipboard(formatted) end
            end)
            notify("Copied", "Coords: " .. formatted)
        end
    end
})

TeleportTab:CreateButton({
    Name = "TP to Input Coordinates",
    Callback = function()
        local hrp = getHRP()
        local x, y, z = string.match(coordText, "([%-?%d%.]+)%s*,%s*([%-?%d%.]+)%s*,%s*([%-?%d%.]+)")
        if hrp and x and y and z then
            hrp.CFrame = CFrame.new(tonumber(x), tonumber(y), tonumber(z))
        else
            notify("Invalid Format", "Use X, Y, Z format.")
        end
    end
})

TeleportTab:CreateButton({
    Name = "Save Current Location Slot",
    Callback = function()
        local hrp = getHRP()
        if hrp then
            table.insert(State.SavedWaypoints, hrp.CFrame)
            notify("Saved", "Waypoint #" .. tostring(#State.SavedWaypoints) .. " saved.")
        end
    end
})

TeleportTab:CreateButton({
    Name = "TP to Last Saved Location",
    Callback = function()
        local hrp = getHRP()
        local last = State.SavedWaypoints[#State.SavedWaypoints]
        if hrp and last then
            hrp.CFrame = last
        else
            notify("Empty", "No saved waypoint yet.")
        end
    end
})

TeleportTab:CreateToggle({
    Name = "Touch / Click Teleport",
    CurrentValue = false,
    Callback = function(v) State.ClickTP = v end
})

----------------------------------------------------------------
-- 5. WORLD & FARM TAB
----------------------------------------------------------------
WorldTab:CreateSection("Automation & Utilities")

WorldTab:CreateToggle({
    Name = "Auto Trigger ProximityPrompts",
    CurrentValue = false,
    Callback = function(v) State.AutoInteract = v end
})

WorldTab:CreateToggle({
    Name = "Auto Touch Nearby Pickups",
    CurrentValue = false,
    Callback = function(v) State.AutoCollect = v end
})

local spectateIdx = 0
WorldTab:CreateButton({
    Name = "Spectate Next Player / Reset",
    Callback = function()
        local hums = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local h = plr.Character:FindFirstChildOfClass("Humanoid")
                if h then table.insert(hums, h) end
            end
        end
        spectateIdx += 1
        if #hums == 0 or spectateIdx > #hums then
            spectateIdx = 0
            local myHum = getHumanoid()
            if myHum then Workspace.CurrentCamera.CameraSubject = myHum end
            notify("Spectate", "Camera returned to you.")
        else
            Workspace.CurrentCamera.CameraSubject = hums[spectateIdx]
        end
    end
})

WorldTab:CreateButton({
    Name = "Reset Character (Respawn)",
    Callback = function()
        local h = getHumanoid()
        if h then h.Health = 0 end
    end
})

----------------------------------------------------------------
-- 6. SYSTEM & AUDIO TAB
----------------------------------------------------------------
MiscTab:CreateSection("Custom Sound Player")

local customAudio = Instance.new("Sound")
customAudio.Name = "HogunggCustomAudio"
customAudio.Looped = true
customAudio.Parent = Workspace

MiscTab:CreateInput({
    Name = "Roblox Sound ID",
    PlaceholderText = "مثال: 1837849285",
    RemoveTextAfterFocusLost = false,
    Callback = function(txt)
        State.SoundId = txt
    end
})

MiscTab:CreateSlider({
    Name = "Sound Volume",
    Range = {0, 100},
    Increment = 5,
    Suffix = "%",
    CurrentValue = 75,
    Callback = function(v)
        State.SoundVolume = v / 100
        customAudio.Volume = State.SoundVolume
    end
})

MiscTab:CreateButton({
    Name = "Play / Stop Custom Sound",
    Callback = function()
        if customAudio.IsPlaying then
            customAudio:Stop()
            notify("Audio", "Stopped.")
        else
            local id = string.match(State.SoundId, "%d+")
            if id then
                customAudio.SoundId = "rbxassetid://" .. id
                customAudio.Volume = State.SoundVolume
                customAudio:Play()
                notify("Audio", "Playing ID: " .. id)
            else
                notify("Audio", "Enter a valid numeric Sound ID.")
            end
        end
    end
})

MiscTab:CreateSection("Server & Protection")

MiscTab:CreateToggle({
    Name = "Anti-AFK Protection",
    CurrentValue = true,
    Callback = function(v) State.AntiAFK = v end
})

MiscTab:CreateButton({
    Name = "Rejoin Current Server",
    Callback = function()
        pcall(function()
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        end)
    end
})

MiscTab:CreateButton({
    Name = "Server Hop (Join Another Server)",
    Callback = function()
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end
})

----------------------------------------------------------------
-- RUNTIME LOOPS & EVENT HANDLERS
----------------------------------------------------------------
UserInputService.JumpRequest:Connect(function()
    if State.InfJump then
        local h = getHumanoid()
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if processed or not State.ClickTP then return end
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        local hrp = getHRP()
        local cam = Workspace.CurrentCamera
        if hrp and cam then
            local ray = cam:ViewportPointToRay(input.Position.X, input.Position.Y)
            local hit = Workspace:Raycast(ray.Origin, ray.Direction * 600)
            if hit then
                hrp.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
            end
        end
    end
end)

LocalPlayer.Idled:Connect(function()
    if State.AntiAFK then
        pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.RightBracket, false, game)
            task.wait(0.05)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.RightBracket, false, game)
        end)
    end
end)

local airPart = Instance.new("Part")
airPart.Name = "HogunggAirPlatform"
airPart.Size = Vector3.new(12, 1, 12)
airPart.Anchored = true
airPart.Transparency = 1
airPart.CanCollide = false
airPart.Parent = Workspace

local flyBV, flyBG
local function clearFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
end

local lastSafePos = nil
local slowTimer = 0

RunService.Heartbeat:Connect(function(dt)
    local hrp = getHRP()
    local hum = getHumanoid()

    if hrp and hum then
        if hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > -30 then
            lastSafePos = hrp.CFrame
        end

        if State.AntiVoid and hrp.Position.Y < -85 and lastSafePos then
            hrp.CFrame = lastSafePos + Vector3.new(0, 5, 0)
        end

        if State.SpeedEnabled then
            hum.WalkSpeed = State.WalkSpeed
        end

        if State.JumpEnabled then
            hum.UseJumpPower = true
            hum.JumpPower = State.JumpPower
        end

        if State.AntiSit and hum.Sit then
            hum.Sit = false
        end

        if State.AutoJump and hum.FloorMaterial ~= Enum.Material.Air then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end

        if State.SpinBot then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(State.SpinSpeed), 0)
        end

        if State.AirWalk then
            airPart.CanCollide = true
            airPart.CFrame = CFrame.new(hrp.Position.X, hrp.Position.Y - 3.5, hrp.Position.Z)
        else
            airPart.CanCollide = false
        end
    else
        airPart.CanCollide = false
    end

    if State.FlyEnabled and hrp then
        if not flyBV or not flyBG then
            clearFly()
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
        flyBV.Velocity = move * State.FlySpeed
    else
        clearFly()
    end

    if State.Noclip and LocalPlayer.Character then
        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end

    if State.CamLock and hrp then
        local nearestRoot, bestDist = nil, math.huge
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                local h = plr.Character:FindFirstChildOfClass("Humanoid")
                if r and h and h.Health > 0 then
                    local d = (r.Position - hrp.Position).Magnitude
                    if d < bestDist then
                        bestDist = d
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

    if State.KillAura and hrp then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer and plr.Character then
                local r = plr.Character:FindFirstChild("HumanoidRootPart")
                local h = plr.Character:FindFirstChildOfClass("Humanoid")
                if r and h and h.Health > 0 and (r.Position - hrp.Position).Magnitude <= State.KillAuraRange then
                    pcall(function()
                        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                        if tool then tool:Activate() end
                    end)
                end
            end
        end
    end

    slowTimer += dt
    if slowTimer >= 0.45 then
        slowTimer = 0
        if State.ESP and State.ESPNames then
            refreshESP()
        end

        if State.AutoInteract and hrp and fireproximityprompt then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Enabled then
                    local parentPart = obj.Parent and obj.Parent:IsA("BasePart") and obj.Parent
                    if parentPart and (parentPart.Position - hrp.Position).Magnitude <= (obj.MaxActivationDistance + 4) then
                        pcall(function() fireproximityprompt(obj) end)
                    end
                end
            end
        end

        if State.AutoCollect and hrp and firetouchinterest then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") then
                    if (obj.Parent.Position - hrp.Position).Magnitude <= 35 then
                        pcall(function()
                            firetouchinterest(hrp, obj.Parent, 0)
                            firetouchinterest(hrp, obj.Parent, 1)
                        end)
                    end
                end
            end
        end
    end
end)

Players.PlayerAdded:Connect(function(plr)
    plr.CharacterAdded:Connect(function()
        task.wait(0.6)
        if State.ESP then refreshESP() end
    end)
end)

notify("HOGUNGG HUB v4", "Loaded successfully with 6 organized tabs!", 4)

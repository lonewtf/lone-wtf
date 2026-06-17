-- Lone Hub - Trident Survival
-- Silent Aim, ESP, Aimbot, and more
-- Place into your GitHub repo as lonehub.lua

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- // Utility Functions
local function GetNearestEnemy(range)
    local char = LocalPlayer.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bestDist = nil, range or math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local ehum = plr.Character:FindFirstChild("Humanoid")
            local ehrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if ehum and ehrp and ehum.Health > 0 then
                local dist = (hrp.Position - ehrp.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = plr
                end
            end
        end
    end
    return best
end

local function GetHead(plr)
    local char = plr.Character
    if char and char:FindFirstChild("Head") then
        return char.Head
    end
    return nil
end

-- // UI Creation
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "LoneHub"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 600, 0, 400)
MainFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
MainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Shadow
local Shadow = Instance.new("Frame")
Shadow.Size = UDim2.new(1,0,1,0)
Shadow.BackgroundColor3 = Color3.new(0,0,0)
Shadow.BackgroundTransparency = 0.4
Shadow.BorderSizePixel = 0
Shadow.ZIndex = MainFrame.ZIndex - 1
Shadow.Parent = MainFrame
Instance.new("UICorner", Shadow).CornerRadius = UDim.new(0,8)

-- Title Bar
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1,0,0,40)
TitleBar.BackgroundColor3 = Color3.fromRGB(20,20,25)
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0,8)
local TitleFix = Instance.new("Frame")
TitleFix.Size = UDim2.new(1,0,0,15)
TitleFix.Position = UDim2.new(0,0,0,35)
TitleFix.BackgroundColor3 = TitleBar.BackgroundColor3
TitleFix.BorderSizePixel = 0
TitleFix.ZIndex = 2
TitleFix.Parent = TitleBar

local Title = Instance.new("TextLabel")
Title.Text = "Lone Hub"
Title.TextColor3 = Color3.fromRGB(100, 180, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.Size = UDim2.new(0, 150, 1, 0)
Title.Position = UDim2.new(0, 15, 0, 0)
Title.BackgroundTransparency = 1
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local Ver = Instance.new("TextLabel")
Ver.Text = "v2.0 | Trident"
Ver.TextColor3 = Color3.fromRGB(120,120,140)
Ver.Font = Enum.Font.Gotham
Ver.TextSize = 12
Ver.Size = UDim2.new(0, 100, 0, 20)
Ver.Position = UDim2.new(0, 175, 0, 10)
Ver.BackgroundTransparency = 1
Ver.Parent = TitleBar

local Close = Instance.new("TextButton")
Close.Text = "X"
Close.TextColor3 = Color3.new(1,1,1)
Close.Font = Enum.Font.GothamBold
Close.TextSize = 16
Close.Size = UDim2.new(0, 32, 0, 32)
Close.Position = UDim2.new(1, -38, 0, 4)
Close.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Close.BackgroundTransparency = 0.9
Close.BorderSizePixel = 0
Close.Parent = TitleBar
Instance.new("UICorner", Close).CornerRadius = UDim.new(0,6)
Close.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Dragging
local dragging, dragStart, startPos
TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
TitleBar.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

-- Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, -40)
Sidebar.Position = UDim2.new(0,0,0,40)
Sidebar.BackgroundColor3 = Color3.fromRGB(18,18,22)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame

local SideFix = Instance.new("Frame")
SideFix.Size = UDim2.new(0,10,1,-10)
SideFix.BackgroundColor3 = Sidebar.BackgroundColor3
SideFix.BorderSizePixel = 0
SideFix.Parent = Sidebar

-- Content Area
local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, -170, 1, -50)
Content.Position = UDim2.new(0,170,0,50)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- Tab System
local Tabs = {}
local function AddTab(name, func)
    local Btn = Instance.new("TextButton")
    Btn.Text = name
    Btn.TextColor3 = Color3.fromRGB(180,180,190)
    Btn.Font = Enum.Font.GothamSemibold
    Btn.TextSize = 15
    Btn.Size = UDim2.new(1, -20, 0, 38)
    Btn.Position = UDim2.new(0,10,0, 10 + (#Tabs*46))
    Btn.BackgroundColor3 = Color3.fromRGB(30,30,35)
    Btn.BackgroundTransparency = 0.8
    Btn.BorderSizePixel = 0
    Btn.Parent = Sidebar
    Instance.new("UICorner", Btn).CornerRadius = UDim.new(0,6)

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1,0,1,0)
    Frame.BackgroundTransparency = 1
    Frame.Visible = false
    Frame.Parent = Content

    local tabData = {Button = Btn, Frame = Frame}
    table.insert(Tabs, tabData)

    Btn.MouseButton1Click:Connect(function()
        for _, t in pairs(Tabs) do
            t.Button.BackgroundTransparency = 0.8
            t.Frame.Visible = false
        end
        Btn.BackgroundTransparency = 0.3
        Frame.Visible = true
    end)

    func(Frame)
end

-- Helper UI Elements
local function CreateToggle(parent, label, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -20, 0, 35)
    container.Position = UDim2.new(0,10,0, (#parent:GetChildren()>0 and (#parent:GetChildren()*40+10) or 10))
    container.BackgroundTransparency = 1
    container.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.TextColor3 = Color3.fromRGB(220,220,230)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 14
    lbl.Size = UDim2.new(0,200,1,0)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = container

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 40, 0, 22)
    btn.Position = UDim2.new(1, -45, 0.5, -11)
    btn.BackgroundColor3 = default and Color3.fromRGB(80,120,255) or Color3.fromRGB(50,50,55)
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Parent = container
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1,0)

    local dot = Instance.new("Frame")
    dot.Size = UDim2.new(0,18,0,18)
    dot.Position = default and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)
    dot.BackgroundColor3 = Color3.fromRGB(255,255,255)
    dot.BackgroundTransparency = 0.1
    dot.BorderSizePixel = 0
    dot.Parent = btn
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)

    local state = default
    local function update()
        if state then
            btn.BackgroundColor3 = Color3.fromRGB(80,120,255)
            dot:TweenPosition(UDim2.new(1,-20,0.5,-9), "InOut", "Quad", 0.15)
        else
            btn.BackgroundColor3 = Color3.fromRGB(50,50,55)
            dot:TweenPosition(UDim2.new(0,2,0.5,-9), "InOut", "Quad", 0.15)
        end
    end

    btn.MouseButton1Click:Connect(function()
        state = not state
        update()
        callback(state)
    end)
end

local function CreateSlider(parent, label, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -20, 0, 50)
    container.Position = UDim2.new(0,10,0, (#parent:GetChildren()>0 and (#parent:GetChildren()*40+10) or 10))
    container.BackgroundTransparency = 1
    container.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Text = label .. ": " .. tostring(default)
    lbl.TextColor3 = Color3.fromRGB(220,220,230)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 14
    lbl.Size = UDim2.new(1,0,0,20)
    lbl.BackgroundTransparency = 1
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = container

    local sliderFrame = Instance.new("Frame")
    sliderFrame.Size = UDim2.new(1, -10, 0, 6)
    sliderFrame.Position = UDim2.new(0,5,0,28)
    sliderFrame.BackgroundColor3 = Color3.fromRGB(40,40,45)
    sliderFrame.BorderSizePixel = 0
    sliderFrame.Parent = container
    Instance.new("UICorner", sliderFrame).CornerRadius = UDim.new(1,0)

    local fill = Instance.new("Frame")
    local percent = (default - min) / (max - min)
    fill.Size = UDim2.new(percent, 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(80,120,255)
    fill.BorderSizePixel = 0
    fill.Parent = sliderFrame
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1,0)

    local knob = Instance.new("TextButton")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.Position = UDim2.new(percent, -8, 0.5, -8)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Text = ""
    knob.Parent = sliderFrame
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1,0)

    local draggingSlider = false
    local function setValue(input)
        local relPos = math.clamp((input.Position.X - sliderFrame.AbsolutePosition.X) / sliderFrame.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * relPos)
        local newPercent = (val - min) / (max - min)
        fill.Size = UDim2.new(newPercent, 0, 1, 0)
        knob.Position = UDim2.new(newPercent, -8, 0.5, -8)
        lbl.Text = label .. ": " .. tostring(val)
        callback(val)
    end

    knob.MouseButton1Down:Connect(function()
        draggingSlider = true
    end)
    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and input.UserInputType == Enum.UserInputType.MouseMovement then
            setValue(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            draggingSlider = false
        end
    end)
    sliderFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            setValue(input)
            draggingSlider = true
        end
    end)
end

local function CreateButton(parent, text, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 32)
    btn.Position = UDim2.new(0,10,0, (#parent:GetChildren()>0 and (#parent:GetChildren()*40+10) or 10))
    btn.BackgroundColor3 = Color3.fromRGB(35,35,40)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200,200,210)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 14
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0,5)
    btn.MouseButton1Click:Connect(callback)
end

-- // GLOBAL STATE
local Config = {
    SilentAim = false,
    SilentAimFOV = 200,
    SilentAimHitbox = "Head", -- "Head" or "Torso"
    Aimbot = false,
    AimbotFOV = 100,
    Triggerbot = false,
    ESP_Enabled = false,
    ESP_Boxes = true,
    ESP_Names = true,
    ESP_Tracers = true,
    SpeedBoost = false,
    SpeedValue = 40,
    InfJump = false,
    JumpPower = 100,
    NoClip = false,
    GodMode = false,
    Fullbright = false,
    AntiAFK = false
}

-- // FEATURE IMPLEMENTATIONS

-- Silent Aim (redirects gunfire)
local oldIndex = nil
local silentAimConnection = nil
local function SetupSilentAim()
    if silentAimConnection then silentAimConnection:Disconnect() end
    if not Config.SilentAim then return end

    -- Hook into the player's mouse click and redirect aim
    silentAimConnection = RunService.RenderStepped:Connect(function()
        if not Config.SilentAim then return end
        local char = LocalPlayer.Character
        if not char then return end
        local tool = char:FindFirstChildOfClass("Tool")
        if not tool then return end
        -- Check if player is clicking (this is a very basic check)
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
            local target = GetNearestEnemy(Config.SilentAimFOV)
            if target then
                local targetPart = Config.SilentAimHitbox == "Head" and GetHead(target) or target.Character:FindFirstChild("HumanoidRootPart")
                if targetPart then
                    -- Instantly set camera to look at the target, then the bullet will go there
                    -- This is the simplest client-side silent aim
                    local camPos = Camera.CFrame.Position
                    local aimPos = targetPart.Position
                    local newCFrame = CFrame.lookAt(camPos, aimPos)
                    Camera.CFrame = newCFrame
                end
            end
        end
    end)
end

-- Aimbot (smooth snap when holding right click or key)
local aimbotConnection = nil
local function SetupAimbot()
    if aimbotConnection then aimbotConnection:Disconnect() end
    if not Config.Aimbot then return end

    aimbotConnection = RunService.RenderStepped:Connect(function()
        if not Config.Aimbot then return end
        -- Right mouse button for aimbot
        if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
            local target = GetNearestEnemy(Config.AimbotFOV)
            if target then
                local targetPart = GetHead(target) or target.Character:FindFirstChild("HumanoidRootPart")
                if targetPart then
                    local camPos = Camera.CFrame.Position
                    local aimPos = targetPart.Position
                    local desiredCFrame = CFrame.lookAt(camPos, aimPos)
                    Camera.CFrame = Camera.CFrame:Lerp(desiredCFrame, 0.3) -- smooth
                end
            end
        end
    end)
end

-- Triggerbot (auto shoots when crosshair on enemy)
local triggerbotConnection = nil
local function SetupTriggerbot()
    if triggerbotConnection then triggerbotConnection:Disconnect() end
    if not Config.Triggerbot then return end

    triggerbotConnection = RunService.RenderStepped:Connect(function()
        if not Config.Triggerbot then return end
        local mousePos = UserInputService:GetMouseLocation()
        local ray = Camera:ViewportPointToRay(mousePos.X, mousePos.Y)
        local target = GetNearestEnemy(Config.SilentAimFOV) -- reuse FOV
        if target then
            local targetPart = GetHead(target) or target.Character:FindFirstChild("HumanoidRootPart")
            if targetPart then
                -- Check if the ray hits the target part
                local raycastParams = RaycastParams.new()
                raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
                raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
                if result and result.Instance:IsDescendantOf(target.Character) then
                    -- Auto click
                    local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool then
                        tool:Activate()
                    end
                end
            end
        end
    end)
end

-- ESP (drawing)
local espObjects = {}
local function CreateESP(plr)
    if not plr.Character then return end
    local char = plr.Character
    local highlight = Instance.new("Highlight")
    highlight.Name = "LoneESP"
    highlight.Adornee = char
    highlight.FillColor = Color3.fromRGB(80,120,255)
    highlight.OutlineColor = Color3.fromRGB(255,255,255)
    highlight.Parent = char
    table.insert(espObjects, highlight)
    -- Tracers (using LineDrawer? Roblox doesn't have built-in client tracers easily)
    -- We'll use a billboardgui on the enemy's head for name/health
    local bill = Instance.new("BillboardGui")
    bill.Name = "LoneESPInfo"
    bill.AlwaysOnTop = true
    bill.Size = UDim2.new(0,200,0,50)
    bill.StudsOffset = Vector3.new(0,2.5,0)
    bill.Parent = char:WaitForChild("Head")
    local nameLabel = Instance.new("TextLabel", bill)
    nameLabel.Size = UDim2.new(1,0,0,20)
    nameLabel.BackgroundTransparency = 1
    nameLabel.TextColor3 = Color3.fromRGB(255,255,255)
    nameLabel.TextStrokeTransparency = 0
    nameLabel.TextStrokeColor3 = Color3.new(0,0,0)
    nameLabel.Font = Enum.Font.GothamSemibold
    nameLabel.TextSize = 14
    nameLabel.Text = plr.Name
    local distLabel = Instance.new("TextLabel", bill)
    distLabel.Size = UDim2.new(1,0,0,20)
    distLabel.Position = UDim2.new(0,0,0,20)
    distLabel.BackgroundTransparency = 1
    distLabel.TextColor3 = Color3.fromRGB(200,200,200)
    distLabel.TextStrokeTransparency = 0
    distLabel.TextStrokeColor3 = Color3.new(0,0,0)
    distLabel.Font = Enum.Font.Gotham
    distLabel.TextSize = 12
    -- update distance dynamically
    local function updateDist()
        local charNow = plr.Character
        if not charNow or not charNow:FindFirstChild("HumanoidRootPart") then return end
        local localRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if localRoot then
            local dist = (localRoot.Position - charNow.HumanoidRootPart.Position).Magnitude
            distLabel.Text = string.format("%.0f studs", dist)
        end
    end
    table.insert(espObjects, {Billboard = bill, Update = updateDist})
end

local function ClearESP()
    for _, obj in ipairs(espObjects) do
        if typeof(obj) == "Instance" then
            obj:Destroy()
        elseif type(obj) == "table" and obj.Billboard then
            obj.Billboard:Destroy()
        end
    end
    espObjects = {}
end

local function SetupESP()
    ClearESP()
    if Config.ESP_Enabled then
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                CreateESP(plr)
            end
        end
        Players.PlayerAdded:Connect(function(plr)
            if Config.ESP_Enabled then
                plr.CharacterAdded:Connect(function()
                    wait(0.3)
                    CreateESP(plr)
                end)
            end
        end)
    end
end

-- Update ESP distance loop
coroutine.wrap(function()
    while RunService.RenderStepped:Wait() do
        if Config.ESP_Enabled then
            for _, obj in ipairs(espObjects) do
                if type(obj) == "table" and obj.Update then
                    obj.Update()
                end
            end
        end
    end
end)()

-- Player Features
local function ApplyPlayerFeatures()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChild("Humanoid")
    if hum then
        hum.WalkSpeed = Config.SpeedBoost and Config.SpeedValue or 16
        hum.UseJumpPower = true
        hum.JumpPower = Config.InfJump and Config.JumpPower or 50
    end
    -- Noclip
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not Config.NoClip
        end
    end
end

-- God Mode
coroutine.wrap(function()
    while RunService.Heartbeat:Wait() do
        if Config.GodMode then
            local char = LocalPlayer.Character
            if char then
                local hum = char:FindFirstChild("Humanoid")
                if hum and hum.Health > 0 then
                    hum.Health = hum.MaxHealth
                end
            end
        end
        wait(0.05)
    end
end)()

-- Anti AFK
local afkConnection = nil
coroutine.wrap(function()
    while RunService.Heartbeat:Wait() do
        if Config.AntiAFK then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local hrp = char.HumanoidRootPart
                hrp.Velocity = hrp.Velocity + Vector3.new(0, 0.2, 0)
            end
        end
        wait(1)
    end
end)()

-- Fullbright
coroutine.wrap(function()
    while RunService.Heartbeat:Wait() do
        if Config.Fullbright then
            local lighting = game:GetService("Lighting")
            lighting.Brightness = 2
            lighting.ClockTime = 14
            lighting.FogEnd = 100000
            lighting.GlobalShadows = false
        else
            local lighting = game:GetService("Lighting")
            lighting.Brightness = 2
            lighting.ClockTime = 14
            lighting.FogEnd = 100000
            lighting.GlobalShadows = true
        end
        wait(0.5)
    end
end)()

-- // TABS
AddTab("Combat", function(f)
    CreateToggle(f, "Silent Aim", false, function(v)
        Config.SilentAim = v
        SetupSilentAim()
    end)
    CreateSlider(f, "Silent Aim FOV", 50, 500, 200, function(v)
        Config.SilentAimFOV = v
    end)
    CreateToggle(f, "Aimbot (Hold RMB)", false, function(v)
        Config.Aimbot = v
        SetupAimbot()
    end)
    CreateSlider(f, "Aimbot FOV", 50, 300, 100, function(v)
        Config.AimbotFOV = v
    end)
    CreateToggle(f, "Triggerbot", false, function(v)
        Config.Triggerbot = v
        SetupTriggerbot()
    end)
    CreateToggle(f, "God Mode", false, function(v)
        Config.GodMode = v
    end)
end)

AddTab("Visuals", function(f)
    CreateToggle(f, "ESP", false, function(v)
        Config.ESP_Enabled = v
        SetupESP()
    end)
    CreateToggle(f, "Boxes", true, function(v)
        Config.ESP_Boxes = v
        SetupESP()
    end)
    CreateToggle(f, "Names", true, function(v)
        Config.ESP_Names = v
        SetupESP()
    end)
    CreateToggle(f, "Tracers", true, function(v)
        Config.ESP_Tracers = v
        SetupESP()
    end)
end)

AddTab("Player", function(f)
    CreateToggle(f, "Speed Boost", false, function(v)
        Config.SpeedBoost = v
        ApplyPlayerFeatures()
    end)
    CreateSlider(f, "Speed", 20, 100, 40, function(v)
        Config.SpeedValue = v
        ApplyPlayerFeatures()
    end)
    CreateToggle(f, "Infinite Jump", false, function(v)
        Config.InfJump = v
        ApplyPlayerFeatures()
    end)
    CreateSlider(f, "Jump Power", 50, 500, 100, function(v)
        Config.JumpPower = v
        ApplyPlayerFeatures()
    end)
    CreateToggle(f, "No Clip", false, function(v)
        Config.NoClip = v
        ApplyPlayerFeatures()
    end)
end)

AddTab("Teleports", function(f)
    local locs = {
        {"Spawn Island", Vector3.new(0, 50, 0)},
        {"Arena", Vector3.new(100, 30, 200)},
        {"Boss Lair", Vector3.new(-150, 20, -100)},
    }
    for _, loc in ipairs(locs) do
        CreateButton(f, loc[1], function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char:MoveTo(loc[2])
            end
        end)
    end
end)

AddTab("Misc", function(f)
    CreateToggle(f, "Fullbright", false, function(v)
        Config.Fullbright = v
    end)
    CreateToggle(f, "Anti-AFK", false, function(v)
        Config.AntiAFK = v
    end)
end)

-- Activate first tab
if Tabs[1] then
    Tabs[1].Button.BackgroundTransparency = 0.3
    Tabs[1].Frame.Visible = true
end

-- Reapply features on character change
LocalPlayer.CharacterAdded:Connect(function()
    ApplyPlayerFeatures()
    SetupESP()
end)
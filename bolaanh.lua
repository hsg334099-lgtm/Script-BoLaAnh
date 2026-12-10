--[[
   Name : -BoLaAnh-
    Created by: TuanAnhdz
]]

-- Auto Join Team Pirates
pcall(function()
    if game.Players.LocalPlayer.Team == nil or tostring(game.Players.LocalPlayer.Team) == "" then
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
    end
end)

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

-- Hàm tắt theo dõi Idled
local function BypassIdled()
    if getconnections then
        for _, conn in pairs(getconnections(LocalPlayer.Idled)) do
            if conn.Disable then
                conn:Disable()
            elseif conn.Disconnect then
                conn:Disconnect()
            end
        end
    end
end

-- Hàm thực hiện thao tác chống AFK
local function DoAntiAFK()
    pcall(function()
        BypassIdled()
        
        -- Nhảy vật lý để làm mới thời gian kết nối
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            humanoid.Jump = true
        end
        
        -- Xoay nhẹ Camera để gửi gói tin vị trí
        local camera = workspace.CurrentCamera
        if camera then
            camera.CFrame = camera.CFrame * CFrame.Angles(0, math.rad(0.1), 0)
            task.wait(0.1)
            camera.CFrame = camera.CFrame * CFrame.Angles(0, math.rad(-0.1), 0)
        end
    end)
end

-- Chạy ngay 1 lần đầu tiên khi mở menu
DoAntiAFK()

-- Chu kỳ lặp lại mỗi 15 phút (15 phút = 900 giây)
task.spawn(function()
    while task.wait(900) do
        DoAntiAFK()
    end
end)

-- UI Setup
local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local Title = Instance.new("TextLabel")
local SubTitle = Instance.new("TextLabel")
local Container = Instance.new("ScrollingFrame")
local UIListLayout = Instance.new("UIListLayout")
local ToggleBtn = Instance.new("TextButton")
local UICornerBtn = Instance.new("UICorner")
local UIStrokeBtn = Instance.new("UIStroke")

if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = game.CoreGui
elseif gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = game.CoreGui
end

ScreenGui.Name = "BoLaAnh"

-- Notification System (ZIndex = 100 để luôn đè lên Menu)
local function SendNotification(titleText, descText, timeSec)
    local NotifFrame = Instance.new("Frame")
    local NotifIcon = Instance.new("TextLabel")
    local NotifIconCorner = Instance.new("UICorner")
    local NotifTitle = Instance.new("TextLabel")
    local NotifDesc = Instance.new("TextLabel")
    local NotifUICorner = Instance.new("UICorner")

    NotifFrame.Name = "Notification"
    NotifFrame.Parent = ScreenGui
    NotifFrame.BackgroundColor3 = Color3.fromRGB(20, 30, 20)
    NotifFrame.BorderColor3 = Color3.fromRGB(40, 200, 80)
    NotifFrame.BorderSizePixel = 1
    NotifFrame.Position = UDim2.new(1, 10, 0.8, 0)
    NotifFrame.Size = UDim2.new(0, 280, 0, 70)
    NotifFrame.ZIndex = 100

    NotifUICorner.CornerRadius = UDim.new(0, 8)
    NotifUICorner.Parent = NotifFrame

    -- ICON ⭐ NỀN ĐỎ
    NotifIcon.Name = "NotifIcon"
    NotifIcon.Parent = NotifFrame
    NotifIcon.BackgroundColor3 = Color3.fromRGB(220, 35, 35) -- Nền đỏ
    NotifIcon.Position = UDim2.new(0, 10, 0.5, -20)
    NotifIcon.Size = UDim2.new(0, 40, 0, 40)
    NotifIcon.Font = Enum.Font.SourceSansBold
    NotifIcon.Text = "⭐️" -- Ngôi sao
    NotifIcon.TextSize = 22
    NotifIcon.ZIndex = 101

    NotifIconCorner.CornerRadius = UDim.new(0, 8)
    NotifIconCorner.Parent = NotifIcon

    NotifTitle.Parent = NotifFrame
    NotifTitle.BackgroundTransparency = 1
    NotifTitle.Position = UDim2.new(0, 58, 0, 8)
    NotifTitle.Size = UDim2.new(1, -68, 0, 20)
    NotifTitle.Font = Enum.Font.SourceSansBold
    NotifTitle.Text = titleText
    NotifTitle.TextColor3 = Color3.fromRGB(50, 220, 100)
    NotifTitle.TextSize = 16
    NotifTitle.TextXAlignment = Enum.TextXAlignment.Left
    NotifTitle.ZIndex = 101

    NotifDesc.Parent = NotifFrame
    NotifDesc.BackgroundTransparency = 1
    NotifDesc.Position = UDim2.new(0, 58, 0, 28)
    NotifDesc.Size = UDim2.new(1, -68, 0, 38)
    NotifDesc.Font = Enum.Font.SourceSans
    NotifDesc.Text = descText
    NotifDesc.TextColor3 = Color3.fromRGB(220, 220, 220)
    NotifDesc.TextSize = 13
    NotifDesc.TextWrapped = true
    NotifDesc.TextXAlignment = Enum.TextXAlignment.Left
    NotifDesc.ZIndex = 101

    NotifFrame:TweenPosition(UDim2.new(1, -290, 0.8, 0), "Out", "Quad", 0.4, true)

    task.delay(timeSec or 4, function()
        NotifFrame:TweenPosition(UDim2.new(1, 10, 0.8, 0), "In", "Quad", 0.4, true, function()
            NotifFrame:Destroy()
        end)
    end)
end

SendNotification("BoLaAnh Loaded!", "cảm ơn bạn đã dùng script này chúc bạn chơi vui vẻ!", 5)

-- NÚT BẬT TẮT MENU
ToggleBtn.Name = "ToggleButton"
ToggleBtn.Parent = ScreenGui
ToggleBtn.BackgroundColor3 = Color3.fromRGB(220, 35, 35)
ToggleBtn.Position = UDim2.new(0.02, 0, 0.2, 0)
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Text = "⭐️"
ToggleBtn.TextSize = 26
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.ZIndex = 10

UICornerBtn.CornerRadius = UDim.new(1, 0)
UICornerBtn.Parent = ToggleBtn

UIStrokeBtn.Thickness = 3
UIStrokeBtn.Color = Color3.fromRGB(40, 220, 80)
UIStrokeBtn.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStrokeBtn.Parent = ToggleBtn

-- KHUNG MENU CHÍNH (ĐÃ ĐƯỢC PHÓNG TO LÊN 400x320 VÀ CĂN GIỮA)
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 20, 15)
MainFrame.BackgroundTransparency = 0.25 
MainFrame.BorderColor3 = Color3.fromRGB(40, 200, 80)
MainFrame.BorderSizePixel = 2
MainFrame.Position = UDim2.new(0.5, -200, 0.5, -160)
MainFrame.Size = UDim2.new(0, 400, 0, 320)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ZIndex = 1

local UICornerMain = Instance.new("UICorner")
UICornerMain.CornerRadius = UDim.new(0, 10)
UICornerMain.Parent = MainFrame

Title.Name = "Title"
Title.Parent = MainFrame
Title.BackgroundTransparency = 1
Title.Position = UDim2.new(0, 15, 0, 8)
Title.Size = UDim2.new(0, 200, 0, 22)
Title.Font = Enum.Font.SourceSansBold
Title.Text = "BoLaAnh"
Title.TextColor3 = Color3.fromRGB(50, 220, 100)
Title.TextSize = 20.000
Title.TextXAlignment = Enum.TextXAlignment.Left

SubTitle.Name = "SubTitle"
SubTitle.Parent = MainFrame
SubTitle.BackgroundTransparency = 1
SubTitle.Position = UDim2.new(0, 15, 0, 28)
SubTitle.Size = UDim2.new(0, 200, 0, 15)
SubTitle.Font = Enum.Font.SourceSansItalic
SubTitle.Text = "by TuanAnhdz"
SubTitle.TextColor3 = Color3.fromRGB(150, 150, 150)
SubTitle.TextSize = 13.000
SubTitle.TextXAlignment = Enum.TextXAlignment.Left

Container.Name = "Container"
Container.Parent = MainFrame
Container.BackgroundTransparency = 1
Container.Position = UDim2.new(0, 8, 0, 50)
Container.Size = UDim2.new(1, -16, 1, -58)
Container.CanvasSize = UDim2.new(0, 0, 0, 0)
Container.AutomaticCanvasSize = Enum.AutomaticSize.Y
Container.ScrollBarThickness = 4
Container.ScrollBarImageColor3 = Color3.fromRGB(50, 220, 100)

UIListLayout.Parent = Container
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 6)

-- Variables
local Settings = {
    WalkOnWater = false,
    NoFog = false,
    FixLag = false
}

ToggleBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- Function Tạo Toggle Button
local function CreateToggle(name, default, callback)
    local ItemFrame = Instance.new("Frame")
    local ItemText = Instance.new("TextLabel")
    local CheckBox = Instance.new("TextButton")
    local CheckBoxCorner = Instance.new("UICorner")
    local CheckBoxStroke = Instance.new("UIStroke")
    local ItemCorner = Instance.new("UICorner")

    ItemFrame.Name = name .. "_Frame"
    ItemFrame.Parent = Container
    ItemFrame.Size = UDim2.new(1, -6, 0, 36)
    ItemFrame.BackgroundColor3 = Color3.fromRGB(25, 32, 25)
    ItemFrame.BackgroundTransparency = 0.2 

    ItemCorner.CornerRadius = UDim.new(0, 6)
    ItemCorner.Parent = ItemFrame

    ItemText.Name = "Label"
    ItemText.Parent = ItemFrame
    ItemText.BackgroundTransparency = 1
    ItemText.Position = UDim2.new(0, 10, 0, 0)
    ItemText.Size = UDim2.new(1, -45, 1, 0)
    ItemText.Font = Enum.Font.SourceSansSemibold
    ItemText.Text = name
    ItemText.TextColor3 = Color3.fromRGB(240, 240, 240)
    ItemText.TextSize = 14.000
    ItemText.TextXAlignment = Enum.TextXAlignment.Left

    CheckBox.Name = "CheckBox"
    CheckBox.Parent = ItemFrame
    CheckBox.Position = UDim2.new(1, -28, 0.5, -10)
    CheckBox.Size = UDim2.new(0, 20, 0, 20)
    CheckBox.Text = ""
    CheckBox.AutoButtonColor = false

    CheckBoxCorner.CornerRadius = UDim.new(0, 4)
    CheckBoxCorner.Parent = CheckBox

    CheckBoxStroke.Thickness = 2
    CheckBoxStroke.Color = Color3.fromRGB(40, 200, 80)
    CheckBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    CheckBoxStroke.Parent = CheckBox

    local state = default

    local function UpdateState()
        if state then
            CheckBox.BackgroundColor3 = Color3.fromRGB(40, 200, 80)
        else
            CheckBox.BackgroundColor3 = Color3.fromRGB(15, 20, 15)
        end
    end

    UpdateState()

    local function ToggleState()
        state = not state
        UpdateState()
        callback(state)
    end

    CheckBox.MouseButton1Click:Connect(ToggleState)
    
    local ClickArea = Instance.new("TextButton")
    ClickArea.Parent = ItemFrame
    ClickArea.Size = UDim2.new(1, -35, 1, 0)
    ClickArea.BackgroundTransparency = 1
    ClickArea.Text = ""
    ClickArea.MouseButton1Click:Connect(ToggleState)
end

-- FIX LAG LOGIC (Tối ưu tăng FPS cho Blox Fruits, giữ hiệu ứng đơn giản & mượt mà)
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local SavedMaterials = setmetatable({}, { __mode = "k" })
local SavedTextureIds = setmetatable({}, { __mode = "k" })
local SavedDecalTrans = setmetatable({}, { __mode = "k" })
local SavedLightingProps = nil
local SavedTerrainProps = nil
local FixLagConnection = nil
local FixLagRunning = false

local HeavyFpsClasses = {
    "ParticleEmitter",
    "Trail",
    "Beam",
    "Fire",
    "Smoke",
    "Sparkles",
    "Explosion",
    "PointLight",
    "SpotLight",
    "SurfaceLight"
}

local CoreBodyNames = {
    ["HumanoidRootPart"] = true,
    ["Head"] = true,
    ["Torso"] = true,
    ["UpperTorso"] = true,
    ["LowerTorso"] = true,
    ["Left Arm"] = true,
    ["Right Arm"] = true,
    ["Left Leg"] = true,
    ["Right Leg"] = true,
    ["LeftUpperArm"] = true,
    ["LeftLowerArm"] = true,
    ["LeftHand"] = true,
    ["RightUpperArm"] = true,
    ["RightLowerArm"] = true,
    ["RightHand"] = true,
    ["LeftUpperLeg"] = true,
    ["LeftLowerLeg"] = true,
    ["LeftFoot"] = true,
    ["RightUpperLeg"] = true,
    ["RightLowerLeg"] = true,
    ["RightFoot"] = true,
    ["Handle"] = true
}

local function IsHeavyFpsEffect(inst)
    for _, className in ipairs(HeavyFpsClasses) do
        if inst:IsA(className) then
            return true
        end
    end
    return false
end

local function IsCoreVisualPart(part)
    if not part or not part:IsA("BasePart") then return false end
    if part.Name == "ZetkitWaterPart" then return true end
    if not CoreBodyNames[part.Name] then return false end

    local lp = game.Players.LocalPlayer
    if lp.Character and part:IsDescendantOf(lp.Character) then
        return true
    end
    if workspace:FindFirstChild("Enemies") and part:IsDescendantOf(workspace.Enemies) then
        return true
    end
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr.Character and part:IsDescendantOf(plr.Character) then
            return true
        end
    end
    return false
end

local function BoostFpsOnInstance(inst)
    if not Settings.FixLag then return end
    pcall(function()
        if IsHeavyFpsEffect(inst) then
            if inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") then
                inst.Enabled = false
                inst.Lifetime = NumberRange.new(0, 0)
            elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
                inst.Enabled = false
            else
                inst:Destroy()
            end
        elseif inst:IsA("BasePart") and not IsCoreVisualPart(inst) then
            if SavedMaterials[inst] == nil then
                SavedMaterials[inst] = inst.Material
            end
            inst.Material = Enum.Material.SmoothPlastic
            if inst:IsA("MeshPart") then
                if SavedTextureIds[inst] == nil then
                    SavedTextureIds[inst] = inst.TextureID
                end
                inst.TextureID = ""
            end
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            if not IsCoreVisualPart(inst.Parent) then
                if SavedDecalTrans[inst] == nil then
                    SavedDecalTrans[inst] = inst.Transparency
                end
                inst.Transparency = 1
            end
        end
    end)
end

local function ApplyFpsBoostEnvironment()
    pcall(function()
        if not SavedLightingProps then
            SavedLightingProps = {
                GlobalShadows = Lighting.GlobalShadows,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale
            }
        end
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0

        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then
                v.Enabled = false
            end
        end

        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            if not SavedTerrainProps then
                SavedTerrainProps = {
                    WaterWaveSize = terrain.WaterWaveSize,
                    WaterWaveSpeed = terrain.WaterWaveSpeed,
                    WaterReflectance = terrain.WaterReflectance,
                    WaterTransparency = terrain.WaterTransparency
                }
            end
            terrain.WaterWaveSize = 0
            terrain.WaterWaveSpeed = 0
            terrain.WaterReflectance = 0
            terrain.WaterTransparency = 0.2
        end
    end)
end

local function RestoreFpsEnvironment()
    pcall(function()
        if SavedLightingProps then
            Lighting.GlobalShadows = SavedLightingProps.GlobalShadows
            Lighting.EnvironmentDiffuseScale = SavedLightingProps.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = SavedLightingProps.EnvironmentSpecularScale
        end

        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("PostEffect") then
                v.Enabled = true
            end
        end

        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain and SavedTerrainProps then
            terrain.WaterWaveSize = SavedTerrainProps.WaterWaveSize
            terrain.WaterWaveSpeed = SavedTerrainProps.WaterWaveSpeed
            terrain.WaterReflectance = SavedTerrainProps.WaterReflectance
            terrain.WaterTransparency = SavedTerrainProps.WaterTransparency
        end

        for part, mat in pairs(SavedMaterials) do
            if part and part.Parent then
                part.Material = mat
            end
        end

        for mesh, tex in pairs(SavedTextureIds) do
            if mesh and mesh.Parent then
                mesh.TextureID = tex
            end
        end

        for decal, trans in pairs(SavedDecalTrans) do
            if decal and decal.Parent then
                decal.Transparency = trans
            end
        end
    end)
end

local function SetFixLag(enabled)
    Settings.FixLag = enabled
    if enabled then
        ApplyFpsBoostEnvironment()

        if not FixLagConnection then
            FixLagConnection = workspace.DescendantAdded:Connect(function(desc)
                if Settings.FixLag then
                    task.defer(function()
                        BoostFpsOnInstance(desc)
                    end)
                end
            end)
        end

        if not FixLagRunning then
            FixLagRunning = true
            task.spawn(function()
                local descendants = workspace:GetDescendants()
                local batchSize = 300
                for i = 1, #descendants do
                    if not Settings.FixLag then break end
                    BoostFpsOnInstance(descendants[i])
                    if i % batchSize == 0 then
                        RunService.Heartbeat:Wait()
                    end
                end
                FixLagRunning = false
            end)
        end
    else
        if FixLagConnection then
            FixLagConnection:Disconnect()
            FixLagConnection = nil
        end
        RestoreFpsEnvironment()
    end
end

-- Chức năng
CreateToggle("Walk On Water", false, function(val) Settings.WalkOnWater = val end)
CreateToggle("No Fog", false, function(val) Settings.NoFog = val end)
CreateToggle("Fix Lag", false, function(val) SetFixLag(val) end)

-- Walk On Water
local WaterPlatform = Instance.new("Part")
WaterPlatform.Name = "ZetkitWaterPart"
WaterPlatform.Size = Vector3.new(1000, 1, 1000)
WaterPlatform.Transparency = 1
WaterPlatform.Anchored = true
WaterPlatform.CanCollide = false
WaterPlatform.Parent = workspace

task.spawn(function()
    while task.wait() do
        pcall(function()
            local plr = game.Players.LocalPlayer
            if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
                local rootPos = plr.Character.HumanoidRootPart.Position
                WaterPlatform.Position = Vector3.new(rootPos.X, -0.5, rootPos.Z)
                WaterPlatform.CanCollide = Settings.WalkOnWater
            end
        end)
    end
end)

-- XÓA SƯƠNG MÙ
RunService.RenderStepped:Connect(function()
    if Settings.NoFog then
        pcall(function()
            Lighting.FogEnd = 9e9
            Lighting.FogStart = 9e9
            Lighting.GlobalShadows = false

            for _, v in pairs(Lighting:GetChildren()) do
                if v:IsA("Atmosphere") then
                    v:Destroy()
                elseif v:IsA("DepthOfFieldEffect") or v:IsA("BlurEffect") or v:IsA("BloomEffect") or v:IsA("SunRaysEffect") then
                    v.Enabled = false
                end
            end

            if workspace.CurrentCamera then
                for _, v in pairs(workspace.CurrentCamera:GetChildren()) do
                    if v:IsA("Atmosphere") then
                        v:Destroy()
                    elseif v:IsA("DepthOfFieldEffect") or v:IsA("BlurEffect") or v:IsA("PostEffect") then
                        v.Enabled = false
                    end
                end
            end
        end)
    end
end)

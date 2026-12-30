--[[
    BoLaAnh - Auto Click Attack Aura Edition
    Created by: TuanAnhdz
    Theme: Green Modern + Dynamic Island
]]

-- Auto Join Team Pirates
pcall(function()
    if game.Players.LocalPlayer.Team == nil or tostring(game.Players.LocalPlayer.Team) == "" then
        game:GetService("ReplicatedStorage").Remotes.CommF_:InvokeServer("SetTeam", "Pirates")
    end
end)

-- UI Setup
local TweenService = game:GetService("TweenService")
local LOGO = "rbxthumb://type=Asset&id=103887132488776&w=150&h=150"
local GREEN = Color3.fromRGB(40, 220, 80)
local WHITE = Color3.fromRGB(240, 240, 240)
local DARK = Color3.fromRGB(28, 34, 28)

local Settings = { WalkOnWater = false, NoFog = false, FixLag = false }

local function New(class, props)
    local obj = Instance.new(class)
    local parent = props.Parent
    props.Parent = nil
    for k, v in pairs(props) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function Corner(obj, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r), Parent = obj })
end

local function Tween(obj, time, props, style)
    TweenService:Create(obj, TweenInfo.new(time, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
end

local function Text(props)
    props.BackgroundTransparency = 1
    props.Font = props.Font or Enum.Font.SourceSansSemibold
    props.TextColor3 = props.TextColor3 or WHITE
    props.TextSize = props.TextSize or 15
    props.TextXAlignment = Enum.TextXAlignment.Left
    return New("TextLabel", props)
end

-- Xóa giao diện cũ khi chạy lại script
pcall(function()
    local places = { game:GetService("CoreGui") }
    if gethui then table.insert(places, gethui()) end
    for _, place in ipairs(places) do
        for _, old in ipairs(place:GetChildren()) do
            if old.Name == "BoLaAnh" then old:Destroy() end
        end
    end
end)

local TOP = 14 -- số càng nhỏ thì càng cao
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.IgnoreGuiInset = true
ScreenGui.DisplayOrder = 999
ScreenGui.Name = "BoLaAnh"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
if syn and syn.protect_gui then
    syn.protect_gui(ScreenGui)
    ScreenGui.Parent = game.CoreGui
elseif gethui then
    ScreenGui.Parent = gethui()
else
    ScreenGui.Parent = game.CoreGui
end

-- HIỆU ỨNG 7 MÀU
local Rainbow = {}
local menuOpen, lastColor = false, 0
local RAINBOW_SPEED = 0.35 -- số càng lớn thì màu chạy càng nhanh

local function AddRainbow(parent)
    local gradient = New("UIGradient", { Parent = parent })
    table.insert(Rainbow, gradient)
    return gradient
end

local function RainbowBorder(obj, thickness)
    local stroke = New("UIStroke", { Parent = obj, Color = Color3.new(1, 1, 1), Thickness = thickness,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
    AddRainbow(stroke)
    return stroke
end

local rainbowConnection
rainbowConnection = game:GetService("RunService").RenderStepped:Connect(function()
    if not ScreenGui.Parent then rainbowConnection:Disconnect() return end
    if os.clock() - lastColor < 1 / 15 then return end
    lastColor = os.clock()
    local t = lastColor * RAINBOW_SPEED
    local keys = {}
    for i = 0, 6 do
        keys[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((t - i / 7) % 1, 0.85, 1))
    end
    local colors = ColorSequence.new(keys)
    for i = 1, menuOpen and #Rainbow or math.min(1, #Rainbow) do Rainbow[i].Color = colors end
end)

-- DYNAMIC ISLAND
local SIZES = { pill = UDim2.fromOffset(190, 36), notif = UDim2.fromOffset(330, 72), menu = UDim2.fromOffset(380, 270) }
local RADII = { pill = 18, notif = 28, menu = 24 }
local state, notifId = "pill", 0

local Island = New("Frame", { Parent = ScreenGui, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, TOP),
    Size = SIZES.pill, BackgroundColor3 = Color3.fromRGB(8, 10, 8), BorderSizePixel = 0, ClipsDescendants = true, Active = true })
local IslandCorner = Corner(Island, 18)
local IslandStroke = RainbowBorder(Island, 2.5)
-- Viền sáng nhấp nháy
TweenService:Create(IslandStroke, TweenInfo.new(1.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.65 }):Play()

local Header = New("TextButton", { Parent = Island, Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, Text = "" })
local Logo = New("ImageLabel", { Parent = Header, AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 6, 0.5, 0),
    Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1, Image = LOGO })
Corner(Logo, 100)
local Title = Text({ Parent = Header, Position = UDim2.fromOffset(42, 8), Size = UDim2.new(1, -50, 0, 20),
    Text = "BoLaAnh", Font = Enum.Font.SourceSansBold, TextSize = 18, TextColor3 = GREEN })
local SubTitle = Text({ Parent = Header, Visible = false, TextSize = 13, TextWrapped = true,
    TextYAlignment = Enum.TextYAlignment.Top, TextColor3 = Color3.fromRGB(170, 170, 170) })

local FpsText = Text({ Parent = Header, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0),
    Size = UDim2.new(0, 60, 1, 0), Text = "-- FPS", Font = Enum.Font.SourceSansBold, TextColor3 = GREEN })
FpsText.TextXAlignment = Enum.TextXAlignment.Right

local Body = New("Frame", { Parent = Island, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 50),
    Size = UDim2.fromOffset(380, 220), BackgroundTransparency = 1, Visible = false })

local function SetState(new, title, desc)
    local size = SIZES[new]
    local growing = size.Y.Offset > Island.Size.Y.Offset
    state = new
    menuOpen = new == "menu"
    local pill, menu = new == "pill", new == "menu"
    local logo = pill and 28 or (menu and 36 or 46)
    local x = logo + 14

    Tween(Island, growing and 0.55 or 0.35, { Size = size }, growing and Enum.EasingStyle.Back or Enum.EasingStyle.Quint)
    Tween(IslandCorner, 0.35, { CornerRadius = UDim.new(0, RADII[new]) })
    FpsText.Visible = new ~= "notif"
    Tween(Header, 0.35, { Size = UDim2.new(1, 0, 0, menu and 48 or size.Y.Offset) })
    Tween(Logo, 0.45, { Size = UDim2.fromOffset(logo, logo) }, Enum.EasingStyle.Back)
    Tween(Logo, 0.7, { Rotation = menu and 360 or 0 }, Enum.EasingStyle.Back) -- ảnh xoay

    Title.Text = title or "BoLaAnh"
    SubTitle.Text = desc or "by TuanAnhdz"
    SubTitle.Visible = not pill
    SubTitle.Position = UDim2.fromOffset(x, menu and 26 or 30)
    SubTitle.Size = UDim2.new(1, -x - 8, 0, menu and 16 or 36)
    Tween(Title, 0.35, { Position = UDim2.fromOffset(x, pill and 8 or 6), Size = UDim2.new(1, -x - 8, 0, 20) })

    Body.Visible = menu
end

Header.Activated:Connect(function()
    SetState(state == "menu" and "pill" or "menu")
end)

local function SendNotification(titleText, descText, timeSec)
    if state == "menu" then return end
    notifId = notifId + 1
    local id = notifId
    SetState("notif", titleText, descText)
    task.delay(timeSec or 4, function()
        if id == notifId and state == "notif" then SetState("pill") end
    end)
end

-- TAB
-- Hiệu ứng nhấn nút
local function Press(button)
    local scale = New("UIScale", { Parent = button })
    button.InputBegan:Connect(function(input)
        local kind = input.UserInputType
        if kind ~= Enum.UserInputType.Touch and kind ~= Enum.UserInputType.MouseButton1 then return end
        Tween(scale, 0.1, { Scale = 0.94 })
        local connection
        connection = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                connection:Disconnect()
                Tween(scale, 0.4, { Scale = 1 }, Enum.EasingStyle.Back)
            end
        end)
    end)
end

-- Các dòng nảy ra lần lượt
local function AnimateRows(page)
    local n = 0
    for _, row in ipairs(page:GetChildren()) do
        local scale = row:FindFirstChildOfClass("UIScale")
        if scale then
            scale.Scale = 0.5
            task.delay(n * 0.08, function() Tween(scale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back) end)
            n = n + 1
        end
    end
end

local TAB_NAMES = { "Thông tin", "Server", "Chính", "Tab 4", "Tab 5", "Tab 6", "Tab 7", "Tab 8", "Đồ họa", "Setting" }
local TAB_W = 88 -- độ rộng mỗi tab
local TabBar = New("ScrollingFrame", { Parent = Body, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -20, 0, 34),
    BackgroundColor3 = DARK, BorderSizePixel = 0, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X,
    CanvasSize = UDim2.fromOffset(#TAB_NAMES * TAB_W, 0) })
Corner(TabBar, 15)
local Indicator = New("Frame", { Parent = TabBar, Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(TAB_W - 4, 30), BackgroundTransparency = 1 })
Corner(Indicator, 13)
RainbowBorder(Indicator, 2)
local Pages = {}
local TabButtons, currentTab = {}, 1
local MUTED = Color3.fromRGB(150, 160, 150)

local function SelectTab(index)
    Tween(Indicator, 0.45, { Position = UDim2.fromOffset((index - 1) * TAB_W + 2, 2) }, Enum.EasingStyle.Back)
    local view = TabBar.AbsoluteSize.X
    local scroll = math.clamp((index - 0.5) * TAB_W - view / 2, 0, math.max(0, #TAB_NAMES * TAB_W - view))
    Tween(TabBar, 0.35, { CanvasPosition = Vector2.new(scroll, 0) })
    for i, page in ipairs(Pages) do page.Visible = i == index end
    currentTab = index
    for i, tab in ipairs(TabButtons) do Tween(tab, 0.25, { TextColor3 = i == index and WHITE or MUTED }) end
end

for i, name in ipairs(TAB_NAMES) do
    local button = New("TextButton", { Parent = TabBar, Position = UDim2.fromOffset((i - 1) * TAB_W, 0), Size = UDim2.fromOffset(TAB_W, 34),
        BackgroundTransparency = 1, Text = name, Font = Enum.Font.SourceSansBold, TextSize = 14, TextColor3 = WHITE, ZIndex = 2 })
    local page = New("ScrollingFrame", { Parent = Body, Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 1, -46),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = i == 1 })
    New("UIListLayout", { Parent = page, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder })
    New("UIPadding", { Parent = page, PaddingLeft = UDim.new(0, 2), PaddingTop = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2) })
    Pages[i] = page
    TabButtons[i] = button
    button.TextColor3 = i == 1 and WHITE or MUTED
    button.TextStrokeTransparency = 0.3
    button.Activated:Connect(function() SelectTab(i) end)
end

Body:GetPropertyChangedSignal("Visible"):Connect(function()
    if Body.Visible then AnimateRows(Pages[currentTab]) end
end)

local function CreateRow(page, name)
    local row = New("TextButton", { Parent = page, Size = UDim2.new(1, -6, 0, 36), BackgroundColor3 = DARK, Text = "", AutoButtonColor = false })
    Corner(row, 12)
    Press(row)
    RainbowBorder(row, 1.5)
    local label = Text({ Parent = row, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -64, 1, 0), Text = name })
    return row, label
end

local function CreateToggle(page, name, default, callback)
    local row = CreateRow(page, name)
    local track = New("Frame", { Parent = row, Position = UDim2.new(1, -52, 0.5, -11), Size = UDim2.fromOffset(42, 22) })
    Corner(track, 11)
    local glow = AddRainbow(track)
    local knob = New("Frame", { Parent = track, Size = UDim2.fromOffset(18, 18), BackgroundColor3 = WHITE })
    Corner(knob, 9)
    local on = default
    local function Update()
        glow.Enabled = on
        Tween(track, 0.25, { BackgroundColor3 = on and Color3.new(1, 1, 1) or Color3.fromRGB(70, 75, 70) })
        Tween(knob, 0.35, { Position = UDim2.fromOffset(on and 22 or 2, 2) }, Enum.EasingStyle.Back)
    end
    Update()
    row.Activated:Connect(function()
        on = not on
        Update()
        callback(on)
    end)
end

local function CreateButton(page, name, callback)
    local row, label = CreateRow(page, name)
    row.Activated:Connect(function()
        local ok, result = pcall(callback)
        label.Text = ok and (result or name) or "Không thực hiện được"
        task.delay(1.5, function() label.Text = name end)
    end)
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
-- Tab Chính
CreateToggle(Pages[3], "Walk On Water", false, function(val) Settings.WalkOnWater = val end)

-- Tab Đồ họa
CreateToggle(Pages[9], "No Fog", false, function(val) Settings.NoFog = val end)
CreateToggle(Pages[9], "Fix Lag", false, function(val) SetFixLag(val) end)

local brightConnection, oldLight
CreateToggle(Pages[9], "Full Bright", false, function(val)
    if val then
        oldLight = { Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness }
        brightConnection = RunService.RenderStepped:Connect(function()
            Lighting.Ambient = Color3.new(1, 1, 1)
            Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
            Lighting.Brightness = 2
        end)
    elseif brightConnection then
        brightConnection:Disconnect()
        Lighting.Ambient, Lighting.OutdoorAmbient, Lighting.Brightness = oldLight[1], oldLight[2], oldLight[3]
    end
end)

-- Tab Server
CreateButton(Pages[2], "Vào lại server", function()
    game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId, game.Players.LocalPlayer)
    return "Đang vào lại..."
end)
CreateButton(Pages[2], "Sao chép Job ID", function()
    setclipboard(game.JobId)
    return "Đã sao chép ✓"
end)

-- Tab Thông tin
local _, fpsLabel = CreateRow(Pages[1], "FPS: ...")
local _, timeLabel = CreateRow(Pages[1], "Đã chạy: 00:00")
CreateRow(Pages[1], "Tác giả: TuanAnhdz")

local frames, started = 0, os.clock()
RunService.RenderStepped:Connect(function() frames = frames + 1 end)
task.spawn(function()
    while task.wait(1) do
        local seconds = math.floor(os.clock() - started)
        fpsLabel.Text = "FPS: " .. frames
        FpsText.Text = frames .. " FPS"
        timeLabel.Text = string.format("Đã chạy: %02d:%02d", math.floor(seconds / 60), seconds % 60)
        frames = 0
    end
end)

SendNotification("BoLaAnh Loaded!", "cảm ơn bạn đã dùng script này chúc bạn chơi vui vẻ!", 5)

-- Walk On Water
local PLATFORM_THICK = 4
local WATER_TOP = -2.5 -- độ cao mặt sàn: số càng nhỏ thì đứng càng thấp
for _, old in ipairs(workspace:GetChildren()) do
    if old.Name == "ZetkitWaterPart" then old:Destroy() end
end

local WaterPlatform = Instance.new("Part")
WaterPlatform.Name = "ZetkitWaterPart"
WaterPlatform.Size = Vector3.new(1000, PLATFORM_THICK, 1000)
WaterPlatform.Transparency = 1
WaterPlatform.Anchored = true
WaterPlatform.CanCollide = false
WaterPlatform.CanTouch = false
WaterPlatform.CanQuery = false
WaterPlatform.Parent = workspace

local waterConnection
waterConnection = RunService.Stepped:Connect(function()
    if not WaterPlatform.Parent then waterConnection:Disconnect() return end

    local char = game.Players.LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    -- tắt sàn khi đang ngồi thuyền để thuyền không bị đội lên
    local active = Settings.WalkOnWater and root ~= nil and hum ~= nil and hum.Health > 0 and hum.SeatPart == nil
        and root.Position.Y > -20 -- đang ở sâu thì tắt sàn để không bị kẹt bên dưới
    WaterPlatform.CanCollide = active
    WaterPlatform.CanQuery = active
    if not active then return end

    local top = WATER_TOP
    local pos = root.Position
    local platform = WaterPlatform.Position
    local y = top - PLATFORM_THICK / 2
    -- sàn đứng yên, chỉ dời khi bạn đi xa để đỡ bị giật
    if math.abs(pos.X - platform.X) > 200 or math.abs(pos.Z - platform.Z) > 200 or platform.Y ~= y then
        WaterPlatform.Position = Vector3.new(pos.X, y, pos.Z)
    end

    -- bình thường để vật lý tự xử lý như trên đất, chỉ kéo lên khi đã lọt xuống dưới mặt sàn
    local height = hum.RigType == Enum.HumanoidRigType.R6 and 3 or hum.HipHeight + root.Size.Y / 2
    local standY = top + height
    if pos.Y < top + 1.5 then
        root.CFrame = root.CFrame + Vector3.new(0, standY + 0.5 - pos.Y, 0)
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, math.max(v.Y, 0), v.Z)
    end
end)

-- XÓA SƯƠNG MÙ
local lastFog = 0
RunService.Heartbeat:Connect(function()
    if Settings.NoFog and os.clock() - lastFog > 0.5 then
        lastFog = os.clock()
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

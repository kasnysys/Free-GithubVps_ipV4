--[[
    FLACONIUM V2 | Refreshed Neverlose-inspired mobile UI
    Standalone client-side interface.
    Visual highlighting is restricted to NPCs/training dummies, never player characters.
    No anti-cheat bypass, ban evasion, or player-targeting cheat features.
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
if not player then return end

pcall(function()
    local old = CoreGui:FindFirstChild("Flaconium")
    if old then old:Destroy() end
end)
pcall(function()
    local old = player:WaitForChild("PlayerGui"):FindFirstChild("Flaconium")
    if old then old:Destroy() end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "Flaconium"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Global
local ok = pcall(function() gui.Parent = CoreGui end)
if not ok then gui.Parent = player:WaitForChild("PlayerGui") end

local theme = {
    bg = Color3.fromRGB(13, 14, 20),
    panel = Color3.fromRGB(20, 21, 29),
    panel2 = Color3.fromRGB(27, 29, 39),
    panel3 = Color3.fromRGB(35, 37, 49),
    line = Color3.fromRGB(49, 51, 67),
    text = Color3.fromRGB(237, 238, 246),
    muted = Color3.fromRGB(139, 143, 162),
    accent = Color3.fromRGB(160, 105, 255),
    accentDark = Color3.fromRGB(105, 69, 184),
    green = Color3.fromRGB(105, 220, 160),
}
local saved = {}
local controls = {}
local highlights = {}
local crosshairGui
local fovCircle

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end
local function round(obj, radius)
    new("UICorner", {CornerRadius = UDim.new(0, radius or 7)}, obj)
end
local function outline(obj, color)
    new("UIStroke", {Color = color or theme.line, Thickness = 1}, obj)
end
local function label(parent, text, size, color, bold)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextColor3 = color or theme.text,
        TextSize = size or 12, Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end
local function button(parent, text, size)
    local b = new("TextButton", {
        Size = size or UDim2.new(1, 0, 0, 32), BackgroundColor3 = theme.panel3,
        Text = text, TextColor3 = theme.text, TextSize = 11,
        Font = Enum.Font.GothamMedium, AutoButtonColor = false,
    }, parent)
    round(b, 6)
    return b
end
local function addButton(parent, text, size)
    return button(parent, text, size)
end
local function tween(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local status
local function notify(message)
    if not status then return end
    status.Text = message
    status.TextColor3 = theme.green
    task.delay(2.2, function()
        if status and status.Parent then status.Text = "FLACONIUM V2  •  READY" status.TextColor3 = theme.muted end
    end)
end

-- Watermark
local watermark = button(gui, "✦  FLACONIUM  ▾", UDim2.fromOffset(158, 34))
watermark.Name = "Watermark"
watermark.Position = UDim2.fromOffset(12, 12)
watermark.BackgroundColor3 = theme.panel
watermark.ZIndex = 20
outline(watermark, theme.accent)

-- Main window
local window = new("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(690, 475),
    BackgroundColor3 = theme.bg, BorderSizePixel = 0, Visible = false,
}, gui)
round(window, 10)
outline(window, theme.line)
new("UISizeConstraint", {MinSize = Vector2.new(310, 280), MaxSize = Vector2.new(900, 720)}, window)

local function fit()
    local camera = Workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    window.Size = UDim2.fromOffset(math.max(310, math.min(690, v.X - 18)), math.max(280, math.min(475, v.Y - 34)))
end
fit()
if Workspace.CurrentCamera then
    Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)
end

local top = new("Frame", {Size = UDim2.new(1, 0, 0, 52), BackgroundColor3 = theme.panel, BorderSizePixel = 0}, window)
round(top, 10)
new("Frame", {Position = UDim2.new(0,0,1,-10), Size = UDim2.new(1,0,0,10), BackgroundColor3 = theme.panel, BorderSizePixel = 0}, top)
local brand = label(top, "FLACONIUM  /  V2", 15, theme.text, true)
brand.Position = UDim2.fromOffset(15, 5)
brand.Size = UDim2.new(0, 150, 0, 22)
local sub = label(top, "REBUILT INTERFACE  •  MOBILE + PC", 8, theme.muted, true)
sub.Position = UDim2.fromOffset(16, 27)
sub.Size = UDim2.new(0, 220, 0, 15)
status = label(top, "FLACONIUM V2  •  READY", 9, theme.muted, true)
status.AnchorPoint = Vector2.new(1, 0)
status.Position = UDim2.new(1, -52, 0, 16)
status.Size = UDim2.new(0, 180, 0, 18)
status.TextXAlignment = Enum.TextXAlignment.Right
local close = button(top, "×", UDim2.fromOffset(28, 27))
close.Position = UDim2.new(1, -38, 0, 12)
close.TextSize = 18
close.Activated:Connect(function() window.Visible = false end)

-- Sidebar and page host
local sidebar = new("Frame", {
    Position = UDim2.fromOffset(10, 62), Size = UDim2.new(0, 142, 1, -72),
    BackgroundColor3 = theme.panel, BorderSizePixel = 0,
}, window)
round(sidebar, 8)
new("UIPadding", {PaddingTop = UDim.new(0, 9), PaddingLeft = UDim.new(0, 7), PaddingRight = UDim.new(0, 7)}, sidebar)
new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)
local pagesHost = new("Frame", {
    Position = UDim2.fromOffset(162, 62), Size = UDim2.new(1, -172, 1, -72),
    BackgroundTransparency = 1,
}, window)

local pages = {}
local function makePage(name, icon)
    local nav = button(sidebar, icon .. "   " .. name, UDim2.new(1, 0, 0, 34))
    nav.TextXAlignment = Enum.TextXAlignment.Left
    nav.TextSize = 11
    new("UIPadding", {PaddingLeft = UDim.new(0, 9)}, nav)
    local page = new("ScrollingFrame", {
        Name = name, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = theme.accent,
        CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Visible = false,
    }, pagesHost)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2),
        PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8),
    }, page)
    new("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, page)
    local entry = {nav = nav, page = page, name = name}
    table.insert(pages, entry)
    nav.Activated:Connect(function()
        for _, p in ipairs(pages) do
            p.page.Visible = false
            p.nav.BackgroundColor3 = theme.panel3
            p.nav.TextColor3 = theme.muted
        end
        page.Visible = true
        nav.BackgroundColor3 = theme.accentDark
        nav.TextColor3 = theme.text
    end)
    if #pages == 1 then
        page.Visible = true
        nav.BackgroundColor3 = theme.accentDark
        nav.TextColor3 = theme.text
    else
        nav.TextColor3 = theme.muted
    end
    return page
end

local function group(parent, titleText, description)
    local frame = new("Frame", {
        Size = UDim2.new(1, -3, 0, 42), AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = theme.panel, BorderSizePixel = 0,
    }, parent)
    round(frame, 8)
    outline(frame, theme.line)
    new("UIPadding", {
        PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10),
        PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11),
    }, frame)
    new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, frame)
    label(frame, titleText, 12, theme.text, true)
    if description then
        local d = label(frame, description, 9, theme.muted, false)
        d.TextWrapped = true
        d.AutomaticSize = Enum.AutomaticSize.Y
    end
    return frame
end

local function addToggle(parent, name, default, callback, key)
    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1}, parent)
    local txt = label(row, name, 11, theme.text, false)
    txt.Size = UDim2.new(1, -60, 1, 0)
    local sw = button(row, "", UDim2.fromOffset(39, 21))
    sw.AnchorPoint = Vector2.new(1, 0.5)
    sw.Position = UDim2.new(1, 0, 0.5, 0)
    round(sw, 11)
    local dot = new("Frame", {Size = UDim2.fromOffset(13, 13), BackgroundColor3 = theme.text, BorderSizePixel = 0}, sw)
    round(dot, 8)
    local state = default == true
    local function set(v, quiet)
        state = v == true
        tween(sw, {BackgroundColor3 = state and theme.accent or theme.panel3})
        tween(dot, {Position = state and UDim2.new(1, -17, 0.5, -6) or UDim2.new(0, 4, 0.5, -6)})
        if key then saved[key] = state end
        if callback and not quiet then callback(state) end
    end
    set(state, true)
    sw.Activated:Connect(function() set(not state) end)
    controls[key or name] = {Set = set, Get = function() return state end}
    return controls[key or name]
end

local function addSlider(parent, name, min, max, initial, callback, key)
    local row = new("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, parent)
    local value = math.clamp(initial or min, min, max)
    local txt = label(row, name .. "  " .. tostring(value), 10, theme.text, false)
    txt.Size = UDim2.new(1, 0, 0, 17)
    local bar = new("TextButton", {
        Position = UDim2.fromOffset(0, 27), Size = UDim2.new(1, 0, 0, 7),
        BackgroundColor3 = theme.panel3, Text = "", AutoButtonColor = false,
    }, row)
    round(bar, 5)
    local fill = new("Frame", {Size = UDim2.new((value-min)/(max-min), 0, 1, 0), BackgroundColor3 = theme.accent, BorderSizePixel = 0}, bar)
    round(fill, 5)
    local function set(v, quiet)
        value = math.clamp(math.floor(v + 0.5), min, max)
        local ratio = (value-min)/(max-min)
        txt.Text = name .. "  " .. tostring(value)
        tween(fill, {Size = UDim2.new(ratio, 0, 1, 0)}, 0.08)
        if key then saved[key] = value end
        if callback and not quiet then callback(value) end
    end
    local function fromX(x)
        set(min + math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X, 1), 0, 1)*(max-min))
    end
    local sliding = false
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = true
            fromX(input.Position.X)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            fromX(input.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            sliding = false
        end
    end)
    controls[key or name] = {Set = set, Get = function() return value end}
    return controls[key or name]
end

-- NPC-only highlighting. Player characters are explicitly excluded.
local function isPlayerCharacter(model)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr.Character == model then return true end
    end
    return false
end
local function clearHighlights()
    for model, h in pairs(highlights) do
        if h then h:Destroy() end
        highlights[model] = nil
    end
end
local function refreshHighlights()
    clearHighlights()
    local seen = {}
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("Model") and inst:FindFirstChildOfClass("Humanoid")
            and not isPlayerCharacter(inst) and not seen[inst] then
            seen[inst] = true
            local h = new("Highlight", {
                Name = "FlaconiumNPCHighlight",
                FillColor = theme.accent,
                OutlineColor = theme.text,
                FillTransparency = 0.72,
                OutlineTransparency = 0.08,
                DepthMode = Enum.HighlightDepthMode.Occluded,
                Adornee = inst,
            }, gui)
            highlights[inst] = h
        end
    end
end

-- NPC label callbacks are forward-declared so earlier UI callbacks resolve the local functions.
local npcLabelsEnabled = false
local clearNpcLabels
local refreshNpcLabels

-- Combat tab: settings are for local practice/training UI only.
local combat = makePage("Combat", "◎")
local aimGroup = group(combat, "TRAINING", "Practice-only display options. No player targeting or automated attacks.")
addToggle(aimGroup, "Training mode indicator", false, function(on)
    notify(on and "Training indicator enabled" or "Training indicator disabled")
end, "training_indicator")
addSlider(aimGroup, "Practice FOV display", 30, 180, 90, function(v)
    saved.practice_fov = v
end, "practice_fov")

local visuals = makePage("Visuals", "◈")
local espGroup = group(visuals, "NPC VISUALS", "Highlights NPC models with a Humanoid. Player characters are excluded.")
addToggle(espGroup, "NPC highlight", false, function(on)
    if on then
        refreshHighlights()
        if npcLabelsEnabled then refreshNpcLabels() end
    else
        clearHighlights()
        clearNpcLabels()
    end
end, "npc_highlight")
addButton(espGroup, "Refresh NPC highlights", UDim2.new(1, 0, 0, 30)).Activated:Connect(function()
    if controls.npc_highlight and controls.npc_highlight:Get() then refreshHighlights() end
end)
local hudGroup = group(visuals, "HUD")
addToggle(hudGroup, "Center crosshair", false, function(on)
    if crosshairGui then crosshairGui:Destroy() crosshairGui = nil end
    if on then
        crosshairGui = new("Frame", {
            Name = "FlaconiumCrosshair", AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(5, 5),
            BackgroundColor3 = theme.text, BorderSizePixel = 0, ZIndex = 50,
        }, gui)
        round(crosshairGui, 5)
    end
end, "crosshair")

local misc = makePage("Misc", "⚙")
local cameraGroup = group(misc, "CAMERA", "Local camera presentation settings.")
addSlider(cameraGroup, "Field of view", 50, 100, 70, function(v)
    local camera = Workspace.CurrentCamera
    if camera then camera.FieldOfView = v end
end, "camera_fov")
addButton(cameraGroup, "Reset camera FOV", UDim2.new(1, 0, 0, 30)).Activated:Connect(function()
    if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView = 70 end
    if controls.camera_fov then controls.camera_fov:Set(70, true) end
end)
local uiGroup = group(misc, "INTERFACE")
addToggle(uiGroup, "Watermark visible", true, function(on) watermark.Visible = on end, "watermark")
addToggle(uiGroup, "Compact window", false, function(on)
    if on then
        local v = Workspace.CurrentCamera.ViewportSize
        window.Size = UDim2.fromOffset(math.max(310, math.min(520, v.X - 18)), math.max(280, math.min(390, v.Y - 34)))
    else fit() end
end, "compact")

local config = makePage("Config", "▤")
local cfgGroup = group(config, "CONFIGURATION", "Save and restore supported settings for this session.")
addButton(cfgGroup, "Save configuration", UDim2.new(1, 0, 0, 32)).Activated:Connect(function()
    for key, control in pairs(controls) do
        if control.Get then saved[key] = control.Get() end
    end
    notify("Configuration saved in memory")
end)
addButton(cfgGroup, "Load configuration", UDim2.new(1, 0, 0, 32)).Activated:Connect(function()
    for key, value in pairs(saved) do
        local control = controls[key]
        if control and control.Set then control.Set(value) end
    end
    notify("Configuration loaded")
end)
addButton(cfgGroup, "Reset interface", UDim2.new(1, 0, 0, 32)).Activated:Connect(function()
    for key, control in pairs(controls) do
        if key == "npc_highlight" or key == "crosshair" or key == "watermark" or key == "compact" or key == "training_indicator" then
            control.Set(false)
        elseif key == "camera_fov" then control.Set(70)
        elseif key == "practice_fov" then control.Set(90) end
    end
    watermark.Visible = true
    fit()
    notify("Interface reset")
end)

local luaPage = makePage("About", "✦")
local about = group(luaPage, "FLACONIUM", "Neverlose-inspired layout • Mobile-friendly • Client-side UI")
local info = label(about, "Tap the watermark to open or hide the menu. Drag the top bar to move the window. Configurations are kept in memory for the current session.", 10, theme.muted, false)
info.TextWrapped = true
info.AutomaticSize = Enum.AutomaticSize.Y

watermark.Activated:Connect(function() window.Visible = not window.Visible end)

-- Touch + mouse dragging.
local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, window.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)
UIS.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)


-- Additional feature pages: safe training tools and local-only presentation controls.
local rage = makePage("Ragebot", "✧")
local trainerGroup = group(rage, "TARGET PRACTICE", "Training-only target finder for NPC dummies. It does not aim, fire, or target players.")
local targetStatus = label(trainerGroup, "Target: none", 10, theme.muted, true)
targetStatus.Size = UDim2.new(1, 0, 0, 24)
local targetRadius = 140
local targetFinderEnabled = false
local targetFovEnabled = false
local fovRing = new("Frame", {
    Name = "PracticeFOV",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(targetRadius * 2, targetRadius * 2),
    BackgroundTransparency = 1,
    Visible = false,
    ZIndex = 40,
}, gui)
round(fovRing, 500)
local ringStroke = new("UIStroke", {Color = theme.accent, Thickness = 1.5, Transparency = 0.15}, fovRing)
addToggle(trainerGroup, "Practice FOV ring", false, function(on)
    targetFovEnabled = on
    fovRing.Visible = on
end, "practice_fov_ring")
addSlider(trainerGroup, "Practice radius", 60, 300, 140, function(v)
    targetRadius = v
    fovRing.Size = UDim2.fromOffset(v * 2, v * 2)
end, "practice_radius")
addToggle(trainerGroup, "NPC target finder", false, function(on)
    targetFinderEnabled = on
    if not on then targetStatus.Text = "Target: none" end
end, "npc_target_finder")
local targetHint = label(trainerGroup, "Nearest eligible NPC inside the practice radius is displayed here.", 9, theme.muted, false)
targetHint.TextWrapped = true
targetHint.AutomaticSize = Enum.AutomaticSize.Y

local anti = makePage("Anti-Aim", "⟳")
local antiGroup = group(anti, "LOCAL VISUAL PRESETS", "These are UI-only demonstrations; they do not manipulate character hitboxes or other players.")
local antiMode = label(antiGroup, "Preview mode: Off", 10, theme.muted, true)
antiMode.Size = UDim2.new(1, 0, 0, 22)
local antiModes = {"Off", "Spin", "Jitter", "Left", "Right", "Backward"}
for _, mode in ipairs(antiModes) do
    local b = button(antiGroup, mode, UDim2.new(1, 0, 0, 29))
    b.Activated:Connect(function()
        antiMode.Text = "Preview mode: " .. mode
        notify("Local pose preview: " .. mode)
    end)
end

local extraVisuals = group(visuals, "NPC LABELS", "Name tags are attached only to eligible NPC dummy models.")
local npcLabels = {}
clearNpcLabels = function()
    for model, tag in pairs(npcLabels) do
        if tag then tag:Destroy() end
        npcLabels[model] = nil
    end
end
refreshNpcLabels = function()
    clearNpcLabels()
    for model, h in pairs(highlights) do
        if model and model.Parent and not isPlayerCharacter(model) then
            local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
            if head then
                local tag = new("BillboardGui", {
                    Name = "FlaconiumNPCLabel", Adornee = head, AlwaysOnTop = true,
                    Size = UDim2.fromOffset(150, 28), StudsOffset = Vector3.new(0, 2.4, 0),
                }, gui)
                local text = new("TextLabel", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
                    Text = model.Name, TextColor3 = theme.text,
                    TextStrokeTransparency = 0.25, TextSize = 11,
                    Font = Enum.Font.GothamBold,
                }, tag)
                npcLabels[model] = tag
            end
        end
    end
end
addToggle(extraVisuals, "NPC name tags", false, function(on)
    npcLabelsEnabled = on
    if on then
        if controls.npc_highlight and controls.npc_highlight:Get() then refreshNpcLabels()
        else notify("Enable NPC highlight first") end
    else
        clearNpcLabels()
    end
end, "npc_name_tags")
addButton(extraVisuals, "Refresh NPC labels", UDim2.new(1, 0, 0, 30)).Activated:Connect(function()
    if npcLabelsEnabled then refreshNpcLabels() end
end)

local moveGroup = group(misc, "PLAYER CAMERA")
local thirdPersonEnabled = false
addToggle(moveGroup, "Third-person camera", false, function(on)
    thirdPersonEnabled = on
    if on then
        player.CameraMode = Enum.CameraMode.Classic
        player.CameraMinZoomDistance = 6
        player.CameraMaxZoomDistance = 18
    else
        player.CameraMinZoomDistance = 0.5
        player.CameraMaxZoomDistance = 128
    end
end, "third_person")
addButton(moveGroup, "Reset camera zoom", UDim2.new(1, 0, 0, 30)).Activated:Connect(function()
    player.CameraMode = Enum.CameraMode.Classic
    player.CameraMinZoomDistance = 0.5
    player.CameraMaxZoomDistance = 128
    if controls.third_person then controls.third_person.Set(false) end
end)

-- Keep practice ring centered after viewport changes and find only non-player humanoid models.
local function isEligibleNpc(model)
    return model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") ~= nil
        and not isPlayerCharacter(model)
end
local targetConnection
local scanElapsed = 0
local cachedTargetName = nil
targetConnection = RunService.RenderStepped:Connect(function(dt)
    local camera = Workspace.CurrentCamera
    if not camera then return end
    fovRing.Position = UDim2.fromOffset(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    if not targetFinderEnabled then return end
    scanElapsed = scanElapsed + dt
    if scanElapsed < 0.15 then return end
    scanElapsed = 0
    local bestName, bestDistance = nil, targetRadius
    local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
    for _, model in ipairs(Workspace:GetDescendants()) do
        if isEligibleNpc(model) then
            local rootPart = model:FindFirstChild("HumanoidRootPart") or model:FindFirstChild("Head")
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            if rootPart and humanoid and humanoid.Health > 0 then
                local point, visible = camera:WorldToViewportPoint(rootPart.Position)
                if visible then
                    local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                    if distance < bestDistance then
                        bestDistance = distance
                        bestName = model.Name
                    end
                end
            end
        end
    end
    cachedTargetName = bestName
    targetStatus.Text = bestName and ("Practice target: " .. bestName) or "Target: none"
end)


print("[Flaconium V2] Loaded successfully.")

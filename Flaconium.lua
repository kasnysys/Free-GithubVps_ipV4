--[[
    FLACONIUM MOBILE
    Standalone client UI for Roblox-compatible Lua environments.
    Tap the watermark to open/close the menu.
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
if not player then
    warn("[Flaconium] Run this from a client context.")
    return
end

-- Remove an earlier copy.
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

local parented = pcall(function() gui.Parent = CoreGui end)
if not parented then
    gui.Parent = player:WaitForChild("PlayerGui")
end

local C = {
    bg = Color3.fromRGB(17, 18, 25),
    panel = Color3.fromRGB(25, 26, 36),
    panel2 = Color3.fromRGB(34, 35, 48),
    border = Color3.fromRGB(55, 56, 75),
    text = Color3.fromRGB(242, 242, 250),
    muted = Color3.fromRGB(155, 157, 177),
    accent = Color3.fromRGB(145, 95, 255),
    accent2 = Color3.fromRGB(105, 68, 205),
    white = Color3.fromRGB(255, 255, 255),
}

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, object)
end

local function outline(object, color)
    make("UIStroke", {Color = color or C.border, Thickness = 1}, object)
end

local function label(parent, text, size, color, bold)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or C.text,
        TextSize = size or 13,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        Size = UDim2.new(1, 0, 0, 22),
    }, parent)
end

local watermark = make("TextButton", {
    Name = "Watermark",
    Position = UDim2.fromOffset(12, 12),
    Size = UDim2.fromOffset(142, 36),
    BackgroundColor3 = C.panel,
    Text = "✦ FLACONIUM",
    TextColor3 = C.text,
    TextSize = 12,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    ZIndex = 100,
}, gui)
round(watermark, 9)
outline(watermark, C.accent)

local window = make("Frame", {
    Name = "MainWindow",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.52),
    Size = UDim2.fromOffset(560, 390),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = false,
}, gui)
round(window, 12)
outline(window, C.border)
make("UISizeConstraint", {
    MinSize = Vector2.new(290, 250),
    MaxSize = Vector2.new(760, 600),
}, window)

local function fitWindow()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local view = camera.ViewportSize
    window.Size = UDim2.fromOffset(
        math.max(290, math.min(560, view.X - 20)),
        math.max(250, math.min(390, view.Y - 36))
    )
end
fitWindow()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindow)
end

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 56),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, window)
round(top, 12)
make("Frame", {
    Position = UDim2.new(0, 0, 1, -12),
    Size = UDim2.new(1, 0, 0, 12),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, top)

local heading = label(top, "FLACONIUM", 16, C.text, true)
heading.Position = UDim2.fromOffset(16, 7)
heading.Size = UDim2.new(1, -70, 0, 23)
local subheading = label(top, "Mobile interface", 10, C.muted, false)
subheading.Position = UDim2.fromOffset(17, 30)
subheading.Size = UDim2.new(1, -70, 0, 16)

local close = make("TextButton", {
    Position = UDim2.new(1, -42, 0, 14),
    Size = UDim2.fromOffset(28, 28),
    BackgroundColor3 = C.panel2,
    Text = "×",
    TextColor3 = C.text,
    TextSize = 20,
    Font = Enum.Font.Gotham,
    AutoButtonColor = false,
}, top)
round(close, 7)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(10, 66),
    Size = UDim2.new(0, 126, 1, -76),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
}, window)
round(sidebar, 9)

local sideLayout = make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)
make("UIPadding", {
    PaddingTop = UDim.new(0, 9),
    PaddingLeft = UDim.new(0, 7),
    PaddingRight = UDim.new(0, 7),
}, sidebar)

local content = make("Frame", {
    Position = UDim2.fromOffset(146, 66),
    Size = UDim2.new(1, -156, 1, -76),
    BackgroundTransparency = 1,
}, window)

local pages = {}
local function createPage(name)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.panel2,
        Text = name,
        TextColor3 = C.muted,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    }, sidebar)
    round(button, 7)

    local page = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.accent,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    round(page, 9)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingBottom = UDim.new(0, 12),
    }, page)
    make("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)

    local function activate()
        for _, item in ipairs(pages) do
            item.page.Visible = false
            item.button.BackgroundColor3 = C.panel2
            item.button.TextColor3 = C.muted
        end
        page.Visible = true
        button.BackgroundColor3 = C.accent2
        button.TextColor3 = C.white
    end
    button.Activated:Connect(activate)
    table.insert(pages, {page = page, button = button})
    if #pages == 1 then activate() end
    return page
end

local function section(parent, titleText)
    local frame = make("Frame", {
        Size = UDim2.new(1, -2, 0, 48),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = C.panel2,
        BorderSizePixel = 0,
    }, parent)
    round(frame, 8)
    make("UIPadding", {
        PaddingTop = UDim.new(0, 9),
        PaddingBottom = UDim.new(0, 9),
        PaddingLeft = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 10),
    }, frame)
    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, frame)
    label(frame, titleText, 12, C.text, true)
    return frame
end

local function addButton(parent, text, callback)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.bg,
        Text = text,
        TextColor3 = C.text,
        TextSize = 12,
        Font = Enum.Font.GothamMedium,
        AutoButtonColor = false,
    }, parent)
    round(button, 7)
    button.Activated:Connect(function()
        if callback then
            local ok, err = pcall(callback)
            if not ok then warn("[Flaconium] " .. tostring(err)) end
        end
    end)
    return button
end

local function addToggle(parent, text, initial, callback)
    local state = initial == true
    local row = make("Frame", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundTransparency = 1,
    }, parent)
    local caption = label(row, text, 12, C.text, false)
    caption.Size = UDim2.new(1, -60, 1, 0)

    local switch = make("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(44, 23),
        BackgroundColor3 = state and C.accent or C.border,
        Text = "",
        AutoButtonColor = false,
    }, row)
    round(switch, 12)
    local knob = make("Frame", {
        Position = state and UDim2.new(1, -19, 0.5, -7) or UDim2.new(0, 5, 0.5, -7),
        Size = UDim2.fromOffset(14, 14),
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
    }, switch)
    round(knob, 8)

    local function set(value)
        state = value == true
        TweenService:Create(switch, TweenInfo.new(0.12), {
            BackgroundColor3 = state and C.accent or C.border,
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.12), {
            Position = state and UDim2.new(1, -19, 0.5, -7) or UDim2.new(0, 5, 0.5, -7),
        }):Play()
        if callback then callback(state) end
    end
    switch.Activated:Connect(function() set(not state) end)
    return {Set = set, Get = function() return state end}
end

local function addInfo(parent, text)
    local info = label(parent, text, 11, C.muted, false)
    info.TextWrapped = true
    info.AutomaticSize = Enum.AutomaticSize.Y
    return info
end

-- Home tab
local home = createPage("Home")
local welcome = section(home, "Welcome")
addInfo(welcome, "Flaconium is running. Use the watermark in the top-left corner to hide or reopen this menu.")
addButton(welcome, "Hide menu", function() window.Visible = false end)

local settings = createPage("Settings")
local settingsSection = section(settings, "Interface")
addToggle(settingsSection, "Show watermark", true, function(enabled)
    watermark.Visible = enabled
end)
addToggle(settingsSection, "Compact layout", false, function(enabled)
    if enabled then
        window.Size = UDim2.fromOffset(
            math.max(290, math.min(430, workspace.CurrentCamera.ViewportSize.X - 20)),
            math.max(250, math.min(330, workspace.CurrentCamera.ViewportSize.Y - 36))
        )
    else
        fitWindow()
    end
end)
addButton(settingsSection, "Recenter window", function()
    window.Position = UDim2.fromScale(0.5, 0.52)
    fitWindow()
end)

local about = createPage("About")
local aboutSection = section(about, "About Flaconium")
addInfo(aboutSection, "Standalone mobile-friendly interface template. Add your own legitimate game UI controls in this file.")

watermark.Activated:Connect(function()
    window.Visible = not window.Visible
end)
close.Activated:Connect(function()
    window.Visible = false
end)

-- Drag the window using the title bar; supports mouse and touch.
local dragging = false
local dragStart
local startPosition
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = window.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        window.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

print("[Flaconium] Loaded successfully.")

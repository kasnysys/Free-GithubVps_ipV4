--[[
    Flaconium UI
    Lightweight Roblox UI library for Roblox Studio LocalScripts.
    Place this ModuleScript in ReplicatedStorage or adapt it as a LocalScript.
    Usage:
        local Flaconium = require(path.To.Flaconium)
        local window = Flaconium:CreateWindow({Title = "Flaconium", Subtitle = "Developer tools"})
        local tab = window:CreateTab("Main")
        local section = tab:CreateSection("Controls")
        section:CreateButton("Test button", function() print("Clicked") end)
        section:CreateToggle("Enabled", false, function(value) print(value) end)
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Flaconium = {}
Flaconium.__index = Flaconium

local COLORS = {
    Background = Color3.fromRGB(17, 18, 24),
    Panel = Color3.fromRGB(23, 25, 33),
    PanelAlt = Color3.fromRGB(30, 32, 42),
    Border = Color3.fromRGB(48, 51, 65),
    Text = Color3.fromRGB(238, 240, 248),
    Muted = Color3.fromRGB(148, 153, 170),
    Accent = Color3.fromRGB(132, 103, 255),
    AccentDark = Color3.fromRGB(94, 72, 196),
    White = Color3.fromRGB(255, 255, 255),
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function corner(parent, radius)
    return make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function stroke(parent, color, transparency)
    return make("UIStroke", {
        Color = color or COLORS.Border,
        Transparency = transparency or 0,
        Thickness = 1,
    }, parent)
end

local function tween(object, duration, properties)
    local animation = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
        properties
    )
    animation:Play()
    return animation
end

local function textLabel(parent, text, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = text or "",
        TextColor3 = color or COLORS.Text,
        TextSize = size or 14,
        Font = font or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        AutomaticSize = Enum.AutomaticSize.Y,
        Size = UDim2.new(1, 0, 0, 20),
    }, parent)
end

local function addPadding(parent, left, right, top, bottom)
    make("UIPadding", {
        PaddingLeft = UDim.new(0, left or 0),
        PaddingRight = UDim.new(0, right or 0),
        PaddingTop = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or 0),
    }, parent)
end

function Flaconium:CreateWindow(options)
    options = options or {}
    local player = Players.LocalPlayer
    assert(player, "Flaconium must be required from a client LocalScript")

    local playerGui = player:WaitForChild("PlayerGui")
    local gui = make("ScreenGui", {
        Name = "FlaconiumUI",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 9999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, playerGui)

    -- Persistent watermark: tap it to show/hide the interface (including on touch devices).
    local watermark = make("TextButton", {
        Name = "FlaconiumWatermark",
        Position = UDim2.fromOffset(12, 12),
        Size = UDim2.fromOffset(132, 32),
        BackgroundColor3 = COLORS.Panel,
        Text = "✦ FLACONIUM",
        TextColor3 = COLORS.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 10000,
    }, gui)
    corner(watermark, 8)
    stroke(watermark, COLORS.Accent)

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(options.Width or 620, options.Height or 410),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0,
    }, gui)
    corner(root, 12)
    stroke(root, COLORS.Border)
    make("UISizeConstraint", {
        MinSize = Vector2.new(300, 260),
        MaxSize = Vector2.new(900, 650),
    }, root)

    -- Fit the window to small phone screens while retaining desktop sizing.
    local camera = workspace.CurrentCamera
    local function fitToScreen()
        if not camera then return end
        local viewport = camera.ViewportSize
        local width = math.max(300, math.min(options.Width or 620, viewport.X - 20))
        local height = math.max(260, math.min(options.Height or 410, viewport.Y - 40))
        root.Size = UDim2.fromOffset(width, height)
        root.Position = UDim2.fromScale(0.5, 0.5)
    end
    fitToScreen()
    root.Visible = false -- open the menu by tapping the persistent watermark
    if camera then
        camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitToScreen)
    end

    local topbar = make("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, root)
    corner(topbar, 12)
    local topbarCover = make("Frame", {
        Position = UDim2.new(0, 0, 1, -12),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, topbar)

    local title = textLabel(topbar, options.Title or "Flaconium", 17, COLORS.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(18, 8)
    title.Size = UDim2.new(1, -100, 0, 23)
    local subtitle = textLabel(topbar, options.Subtitle or "Roblox UI Library", 11, COLORS.Muted)
    subtitle.Position = UDim2.fromOffset(19, 32)
    subtitle.Size = UDim2.new(1, -100, 0, 16)

    local close = make("TextButton", {
        Name = "Close",
        Position = UDim2.new(1, -42, 0, 15),
        Size = UDim2.fromOffset(26, 26),
        BackgroundColor3 = COLORS.PanelAlt,
        Text = "×",
        TextColor3 = COLORS.Muted,
        TextSize = 20,
        Font = Enum.Font.Gotham,
        AutoButtonColor = false,
    }, topbar)
    corner(close, 7)
    close.MouseButton1Click:Connect(function()
        root.Visible = false
    end)

    watermark.MouseButton1Click:Connect(function()
        root.Visible = not root.Visible
        if root.Visible then
            root.BackgroundTransparency = 0
            tween(root, 0.14, {Size = UDim2.fromOffset(options.Width or 620, options.Height or 410)})
        end
    end)
    close.MouseEnter:Connect(function() tween(close, 0.12, {TextColor3 = COLORS.White, BackgroundColor3 = Color3.fromRGB(150, 65, 75)}) end)
    close.MouseLeave:Connect(function() tween(close, 0.12, {TextColor3 = COLORS.Muted, BackgroundColor3 = COLORS.PanelAlt}) end)

    -- Dragging is limited to the title bar.
    local dragging, dragInput, dragStart, startPosition
    topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = root.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    topbar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            root.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
        end
    end)

    local sidebar = make("Frame", {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 70),
        Size = UDim2.new(0, 148, 1, -82),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
    }, root)
    corner(sidebar, 9)
    addPadding(sidebar, 8, 8, 8, 8)
    make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, sidebar)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(170, 70),
        Size = UDim2.new(1, -182, 1, -82),
        BackgroundTransparency = 1,
    }, root)

    local window = {Gui = gui, Root = root, Sidebar = sidebar, Content = content, Tabs = {}, ActiveTab = nil}

    function window:CreateTab(tabName)
        local tabButton = make("TextButton", {
            Name = tabName .. "Tab",
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = COLORS.Panel,
            Text = tabName,
            TextColor3 = COLORS.Muted,
            TextSize = 12,
            Font = Enum.Font.GothamMedium,
            AutoButtonColor = false,
        }, self.Sidebar)
        corner(tabButton, 7)

        local page = make("ScrollingFrame", {
            Name = tabName .. "Page",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = COLORS.Accent,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, self.Content)
        addPadding(page, 2, 8, 2, 8)
        make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, page)

        local tab = {Button = tabButton, Page = page}
        function tab:CreateSection(sectionName)
            local sectionFrame = make("Frame", {
                Name = sectionName,
                Size = UDim2.new(1, -4, 0, 40),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = COLORS.Panel,
                BorderSizePixel = 0,
            }, self.Page)
            corner(sectionFrame, 9)
            stroke(sectionFrame, COLORS.Border)
            addPadding(sectionFrame, 12, 12, 10, 12)
            local layout = make("UIListLayout", {Padding = UDim.new(0, 9), SortOrder = Enum.SortOrder.LayoutOrder}, sectionFrame)
            textLabel(sectionFrame, sectionName, 13, COLORS.Text, Enum.Font.GothamBold)

            local section = {Frame = sectionFrame}

            function section:CreateLabel(value)
                local label = textLabel(sectionFrame, tostring(value), 12, COLORS.Muted)
                return {
                    Set = function(_, newValue) label.Text = tostring(newValue) end,
                    Object = label,
                }
            end

            function section:CreateButton(label, callback)
                local button = make("TextButton", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundColor3 = COLORS.PanelAlt,
                    Text = label,
                    TextColor3 = COLORS.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    AutoButtonColor = false,
                }, sectionFrame)
                corner(button, 7)
                button.MouseEnter:Connect(function() tween(button, 0.12, {BackgroundColor3 = COLORS.Border}) end)
                button.MouseLeave:Connect(function() tween(button, 0.12, {BackgroundColor3 = COLORS.PanelAlt}) end)
                button.MouseButton1Click:Connect(function()
                    tween(button, 0.08, {BackgroundColor3 = COLORS.AccentDark})
                    task.delay(0.1, function()
                        if button.Parent then tween(button, 0.12, {BackgroundColor3 = COLORS.PanelAlt}) end
                    end)
                    if callback then
                        local ok, err = pcall(callback)
                        if not ok then warn("[Flaconium] Button callback:", err) end
                    end
                end)
                return button
            end

            function section:CreateToggle(label, defaultValue, callback)
                local state = defaultValue == true
                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1}, sectionFrame)
                textLabel(row, label, 12, COLORS.Text).Size = UDim2.new(1, -58, 1, 0)
                local switch = make("TextButton", {
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, 0, 0.5, 0),
                    Size = UDim2.fromOffset(42, 22),
                    BackgroundColor3 = state and COLORS.Accent or COLORS.Border,
                    Text = "",
                    AutoButtonColor = false,
                }, row)
                corner(switch, 11)
                local knob = make("Frame", {
                    Position = state and UDim2.new(1, -19, 0.5, -7) or UDim2.new(0, 5, 0.5, -7),
                    Size = UDim2.fromOffset(14, 14),
                    BackgroundColor3 = COLORS.White,
                    BorderSizePixel = 0,
                }, switch)
                corner(knob, 7)
                local control = {}
                function control:Set(value)
                    state = value == true
                    tween(switch, 0.15, {BackgroundColor3 = state and COLORS.Accent or COLORS.Border})
                    tween(knob, 0.15, {Position = state and UDim2.new(1, -19, 0.5, -7) or UDim2.new(0, 5, 0.5, -7)})
                    if callback then callback(state) end
                end
                function control:Get() return state end
                switch.MouseButton1Click:Connect(function() control:Set(not state) end)
                return control
            end

            function section:CreateSlider(label, minValue, maxValue, defaultValue, callback)
                minValue, maxValue = minValue or 0, maxValue or 100
                assert(maxValue > minValue, "Slider maximum must exceed minimum")
                local value = math.clamp(defaultValue or minValue, minValue, maxValue)
                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1}, sectionFrame)
                local caption = textLabel(row, label .. ": " .. tostring(value), 12, COLORS.Text)
                caption.Size = UDim2.new(1, 0, 0, 18)
                local bar = make("TextButton", {
                    Position = UDim2.fromOffset(0, 27),
                    Size = UDim2.new(1, 0, 0, 7),
                    BackgroundColor3 = COLORS.Border,
                    Text = "",
                    AutoButtonColor = false,
                }, row)
                corner(bar, 5)
                local fill = make("Frame", {
                    Size = UDim2.new((value - minValue) / (maxValue - minValue), 0, 1, 0),
                    BackgroundColor3 = COLORS.Accent,
                    BorderSizePixel = 0,
                }, bar)
                corner(fill, 5)
                local function setFromX(x)
                    local ratio = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
                    value = math.floor(minValue + (maxValue - minValue) * ratio + 0.5)
                    caption.Text = label .. ": " .. tostring(value)
                    tween(fill, 0.06, {Size = UDim2.new(ratio, 0, 1, 0)})
                    if callback then callback(value) end
                end
                bar.MouseButton1Down:Connect(function(x) setFromX(x) end)
                bar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.Touch then setFromX(input.Position.X) end
                end)
                local control = {}
                function control:Set(newValue)
                    value = math.clamp(newValue, minValue, maxValue)
                    local ratio = (value - minValue) / (maxValue - minValue)
                    caption.Text = label .. ": " .. tostring(value)
                    tween(fill, 0.12, {Size = UDim2.new(ratio, 0, 1, 0)})
                    if callback then callback(value) end
                end
                function control:Get() return value end
                return control
            end

            function section:CreateTextBox(label, placeholder, callback)
                local row = make("Frame", {Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1}, sectionFrame)
                local caption = textLabel(row, label, 12, COLORS.Text)
                caption.Size = UDim2.new(1, 0, 0, 18)
                local box = make("TextBox", {
                    Position = UDim2.fromOffset(0, 23),
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = COLORS.PanelAlt,
                    Text = "",
                    PlaceholderText = placeholder or "Enter text...",
                    PlaceholderColor3 = COLORS.Muted,
                    TextColor3 = COLORS.Text,
                    TextSize = 12,
                    Font = Enum.Font.Gotham,
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                }, row)
                corner(box, 7)
                addPadding(box, 9, 9, 0, 0)
                box.FocusLost:Connect(function(enterPressed)
                    if callback then callback(box.Text, enterPressed) end
                end)
                return box
            end

            return section
        end

        local function activate()
            for _, existing in ipairs(self.Tabs) do
                existing.Page.Visible = false
                tween(existing.Button, 0.12, {BackgroundColor3 = COLORS.Panel, TextColor3 = COLORS.Muted})
            end
            page.Visible = true
            tween(tabButton, 0.12, {BackgroundColor3 = COLORS.AccentDark, TextColor3 = COLORS.White})
            self.ActiveTab = tab
        end

        tabButton.MouseButton1Click:Connect(activate)
        table.insert(self.Tabs, tab)
        if #self.Tabs == 1 then activate() else page.Visible = false end
        return tab
    end

    function window:Destroy()
        if self.Gui then self.Gui:Destroy() end
    end

    return window
end

return Flaconium

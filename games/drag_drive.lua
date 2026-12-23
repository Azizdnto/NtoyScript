-- NtoyScript | Drag Drive Simulator
-- Modern Control Center UI (Self-contained, no external HttpGet dependency)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local env = (type(getgenv) == "function" and getgenv()) or _G

if env.NtoyScript and type(env.NtoyScript.Cleanup) == "function" then
    pcall(env.NtoyScript.Cleanup)
end

-- Remotes
local spawnEvents = ReplicatedStorage:FindFirstChild("SpawnCarEvents")
local spawnRemote = spawnEvents and spawnEvents:FindFirstChild("SpawnCar")
local despawnRemote = spawnEvents and spawnEvents:FindFirstChild("DespawnCar")

-- State
local state = {
    running = true,
    minimized = false,
    visible = true,
    activeTab = "Main",
    motorName = "Yamahax-MioSporty",
    autoSpawn = false,
    spawnDelay = 2,
    autoRideGo = false,
    autoBridge = false,
    isAutoMoving = false,
    rideSpeed = 80,
    autoBarista = false,
    baristaCleanTables = false,
    baristaRestock = false,
    baristaAutoTeleport = false,
    baristaNoclipWalk = false,
    baristaWalkSpeed = 16,
    isBaristaWalking = false,
    baristaTasksDone = 0,
    autoCourier = false,
    courierSpeed = 80,
    walkSpeed = 16,
    jumpPower = 50,
    noclip = false,
    fly = false,
    flySpeed = 60,
    antiAfk = false,
    autoRejoin = false,
    antiStaff = false,
    espPlayers = false,
    privateServerCode = env.NtoyScriptPSCode or "",
    fakeNameEnabled = false,
    fakeName = "NtoyPlayer",
}

local connections = {}
local function track(conn)
    table.insert(connections, conn)
    return conn
end

-- Palette
local THEME = {
    Bg = Color3.fromRGB(13, 17, 26),
    Sidebar = Color3.fromRGB(16, 21, 32),
    Card = Color3.fromRGB(22, 28, 42),
    CardInner = Color3.fromRGB(18, 23, 35),
    Input = Color3.fromRGB(14, 18, 28),
    Border = Color3.fromRGB(36, 46, 68),
    Accent = Color3.fromRGB(0, 210, 255),
    AccentDark = Color3.fromRGB(16, 48, 66),
    Green = Color3.fromRGB(52, 211, 153),
    Text = Color3.fromRGB(240, 244, 252),
    Muted = Color3.fromRGB(138, 150, 172),
    ToggleOff = Color3.fromRGB(45, 55, 75),
}

local function attachGui(gui)
    if type(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok and ui then
            local okParent = pcall(function()
                gui.Parent = ui
            end)
            if okParent then
                return
            end
        end
    end

    local okCore = pcall(function()
        gui.Parent = CoreGui
    end)
    if okCore then
        return
    end

    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- UI Helpers
local function addCorner(inst, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = inst
    return c
end

local function addStroke(inst, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Border
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = inst
    return s
end

local function makeLabel(parent, props)
    local lbl = Instance.new("TextLabel")
    lbl.BackgroundTransparency = 1
    lbl.Font = props.Font or Enum.Font.Gotham
    lbl.TextSize = props.TextSize or 13
    lbl.TextColor3 = props.TextColor3 or THEME.Text
    lbl.TextXAlignment = props.XAlign or Enum.TextXAlignment.Left
    lbl.TextYAlignment = props.YAlign or Enum.TextYAlignment.Center
    lbl.Text = props.Text or ""
    lbl.Size = props.Size or UDim2.new(1, 0, 0, 20)
    lbl.Position = props.Position or UDim2.new(0, 0, 0, 0)
    lbl.TextWrapped = props.Wrapped or false
    lbl.Parent = parent
    return lbl
end

local function makePill(parent, text, textColor, strokeColor, width)
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, width or 100, 0, 26)
    pill.BackgroundColor3 = THEME.CardInner
    pill.BorderSizePixel = 0
    pill.Parent = parent
    addCorner(pill, 13)
    addStroke(pill, strokeColor or THEME.Border, 1, 0.2)
    local lbl = makeLabel(pill, {
        Text = text,
        TextColor3 = textColor or THEME.Text,
        TextSize = 11,
        Font = Enum.Font.GothamSemibold,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, -12, 1, 0),
        Position = UDim2.new(0, 6, 0, 0),
    })
    return pill, lbl
end

-- Root ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NtoyScriptHub"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
attachGui(screenGui)

-- Main Window
local window = Instance.new("Frame")
window.Name = "MainWindow"
window.Size = UDim2.new(0, 720, 0, 470)
window.Position = UDim2.new(0.5, -360, 0.5, -235)
window.BackgroundColor3 = THEME.Bg
window.BorderSizePixel = 0
window.ClipsDescendants = true
window.Parent = screenGui
addCorner(window, 12)
addStroke(window, THEME.Accent, 1.2, 0.45)

-- Top Bar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 48)
topBar.BackgroundColor3 = THEME.Bg
topBar.BorderSizePixel = 0
topBar.Parent = window

local topDivider = Instance.new("Frame")
topDivider.Size = UDim2.new(1, 0, 0, 1)
topDivider.Position = UDim2.new(0, 0, 1, -1)
topDivider.BackgroundColor3 = THEME.Border
topDivider.BorderSizePixel = 0
topDivider.Parent = topBar

-- Brand
local logoLbl = makeLabel(topBar, {
    Text = "N",
    TextColor3 = THEME.Accent,
    Font = Enum.Font.GothamBlack,
    TextSize = 22,
    XAlign = Enum.TextXAlignment.Center,
    Size = UDim2.new(0, 28, 0, 28),
    Position = UDim2.new(0, 14, 0.5, -14),
})

makeLabel(topBar, {
    Text = "NtoyScript",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Size = UDim2.new(0, 110, 0, 18),
    Position = UDim2.new(0, 48, 0, 8),
})

makeLabel(topBar, {
    Text = "CONTROL CENTER",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    Size = UDim2.new(0, 110, 0, 12),
    Position = UDim2.new(0, 48, 0, 27),
})

-- Top Pills
local pillsHolder = Instance.new("Frame")
pillsHolder.Size = UDim2.new(0, 340, 0, 28)
pillsHolder.Position = UDim2.new(0, 165, 0.5, -14)
pillsHolder.BackgroundTransparency = 1
pillsHolder.Parent = topBar

local pillsLayout = Instance.new("UIListLayout")
pillsLayout.FillDirection = Enum.FillDirection.Horizontal
pillsLayout.Padding = UDim.new(0, 8)
pillsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
pillsLayout.Parent = pillsHolder

makePill(pillsHolder, "Drag Drive Simulator", THEME.Text, THEME.Accent, 155)
local _, fpsLbl = makePill(pillsHolder, "60 FPS", THEME.Green, THEME.Border, 72)
local _, pingLbl = makePill(pillsHolder, "0 MS", THEME.Accent, THEME.Border, 72)

-- Window Controls
local function makeWinBtn(text, xOffset, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.Position = UDim2.new(1, xOffset, 0.5, -13)
    btn.BackgroundTransparency = 1
    btn.Text = text
    btn.TextColor3 = THEME.Muted
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Parent = topBar
    btn.MouseEnter:Connect(function()
        btn.TextColor3 = THEME.Text
    end)
    btn.MouseLeave:Connect(function()
        btn.TextColor3 = THEME.Muted
    end)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

-- Custom Dragging on TopBar
do
    local dragging = false
    local dragStart, startPos
    track(topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 178, 1, -48)
sidebar.Position = UDim2.new(0, 0, 0, 48)
sidebar.BackgroundColor3 = THEME.Sidebar
sidebar.BorderSizePixel = 0
sidebar.Parent = window

local sideDivider = Instance.new("Frame")
sideDivider.Size = UDim2.new(0, 1, 1, 0)
sideDivider.Position = UDim2.new(1, -1, 0, 0)
sideDivider.BackgroundColor3 = THEME.Border
sideDivider.BorderSizePixel = 0
sideDivider.Parent = sidebar

-- Search Box
local searchBoxFrame = Instance.new("Frame")
searchBoxFrame.Size = UDim2.new(1, -20, 0, 32)
searchBoxFrame.Position = UDim2.new(0, 10, 0, 12)
searchBoxFrame.BackgroundColor3 = THEME.Input
searchBoxFrame.BorderSizePixel = 0
searchBoxFrame.Parent = sidebar
addCorner(searchBoxFrame, 8)
addStroke(searchBoxFrame, THEME.Border, 1, 0.1)

local searchInput = Instance.new("TextBox")
searchInput.Size = UDim2.new(1, -16, 1, 0)
searchInput.Position = UDim2.new(0, 10, 0, 0)
searchInput.BackgroundTransparency = 1
searchInput.PlaceholderText = "Quick Search..."
searchInput.PlaceholderColor3 = THEME.Muted
searchInput.Text = ""
searchInput.TextColor3 = THEME.Text
searchInput.Font = Enum.Font.Gotham
searchInput.TextSize = 12
searchInput.TextXAlignment = Enum.TextXAlignment.Left
searchInput.ClearTextOnFocus = false
searchInput.Parent = searchBoxFrame

makeLabel(sidebar, {
    Text = "WORKSPACE",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    Size = UDim2.new(1, -24, 0, 14),
    Position = UDim2.new(0, 14, 0, 56),
})

local navList = Instance.new("Frame")
navList.Size = UDim2.new(1, -20, 1, -148)
navList.Position = UDim2.new(0, 10, 0, 76)
navList.BackgroundTransparency = 1
navList.Parent = sidebar

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 6)
navLayout.Parent = navList

-- User Profile Card (Bottom Sidebar)
local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, -20, 0, 52)
profileCard.Position = UDim2.new(0, 10, 1, -62)
profileCard.BackgroundColor3 = THEME.CardInner
profileCard.BorderSizePixel = 0
profileCard.Parent = sidebar
addCorner(profileCard, 10)
addStroke(profileCard, THEME.Border, 1, 0.2)

local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(0, 32, 0, 32)
avatarImg.Position = UDim2.new(0, 10, 0.5, -16)
avatarImg.BackgroundColor3 = THEME.Card
avatarImg.BorderSizePixel = 0
avatarImg.Parent = profileCard
addCorner(avatarImg, 16)

task.spawn(function()
    local ok, thumb = pcall(function()
        return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
    end)
    if ok and thumb and avatarImg.Parent then
        avatarImg.Image = thumb
    end
end)

local onlineDot = Instance.new("Frame")
onlineDot.Size = UDim2.new(0, 8, 0, 8)
onlineDot.Position = UDim2.new(0, 34, 0, 34)
onlineDot.BackgroundColor3 = THEME.Green
onlineDot.BorderSizePixel = 0
onlineDot.Parent = profileCard
addCorner(onlineDot, 4)

local profileNameLbl = makeLabel(profileCard, {
    Text = LocalPlayer.Name,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    Size = UDim2.new(1, -54, 0, 16),
    Position = UDim2.new(0, 48, 0, 10),
})

makeLabel(profileCard, {
    Text = "Connected • DDS",
    TextColor3 = THEME.Green,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    Size = UDim2.new(1, -54, 0, 14),
    Position = UDim2.new(0, 48, 0, 27),
})

-- Content Area
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -178, 1, -48)
contentArea.Position = UDim2.new(0, 178, 0, 48)
contentArea.BackgroundColor3 = THEME.Bg
contentArea.BorderSizePixel = 0
contentArea.Parent = window

-- Tab Pages & Controls Builder
local pages = {}
local navButtons = {}
local searchableCards = {}

local function switchTab(tabName)
    state.activeTab = tabName
    for name, page in pairs(pages) do
        page.Visible = (name == tabName)
    end
    for name, info in pairs(navButtons) do
        local active = (name == tabName)
        info.Button.BackgroundColor3 = active and THEME.Card or THEME.Sidebar
        info.Button.BackgroundTransparency = active and 0 or 1
        info.Stroke.Transparency = active and 0.2 or 1
        info.Stroke.Color = active and THEME.Accent or THEME.Border
        info.Indicator.Visible = active
        info.Label.TextColor3 = active and THEME.Text or THEME.Muted
    end
end

local function createTab(name, iconText, headerTitle, headerSub)
    -- Nav button
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = THEME.Card
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = navList
    addCorner(btn, 8)
    local stroke = addStroke(btn, THEME.Accent, 1, 1)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 18)
    indicator.Position = UDim2.new(0, 0, 0.5, -9)
    indicator.BackgroundColor3 = THEME.Accent
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    addCorner(indicator, 2)

    makeLabel(btn, {
        Text = iconText,
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(0, 24, 1, 0),
        Position = UDim2.new(0, 8, 0, 0),
    })

    local lbl = makeLabel(btn, {
        Text = name,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 36, 0, 0),
    })

    btn.MouseButton1Click:Connect(function()
        switchTab(name)
    end)

    navButtons[name] = {
        Button = btn,
        Stroke = stroke,
        Indicator = indicator,
        Label = lbl,
    }

    -- Page ScrollFrame
    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -24, 1, -20)
    page.Position = UDim2.new(0, 12, 0, 10)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = THEME.Border
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = contentArea

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 10)
    layout.Parent = page

    -- Header Banner
    local banner = Instance.new("Frame")
    banner.Size = UDim2.new(1, -6, 0, 60)
    banner.BackgroundColor3 = THEME.CardInner
    banner.BorderSizePixel = 0
    banner.Parent = page
    addCorner(banner, 10)
    addStroke(banner, THEME.Border, 1, 0.2)

    local iconBox = Instance.new("Frame")
    iconBox.Size = UDim2.new(0, 36, 0, 36)
    iconBox.Position = UDim2.new(0, 12, 0.5, -18)
    iconBox.BackgroundColor3 = THEME.AccentDark
    iconBox.BorderSizePixel = 0
    iconBox.Parent = banner
    addCorner(iconBox, 8)
    addStroke(iconBox, THEME.Accent, 1, 0.35)

    makeLabel(iconBox, {
        Text = iconText,
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    })

    makeLabel(banner, {
        Text = headerTitle,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        Size = UDim2.new(1, -68, 0, 20),
        Position = UDim2.new(0, 58, 0, 10),
    })

    makeLabel(banner, {
        Text = headerSub,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -68, 0, 16),
        Position = UDim2.new(0, 58, 0, 32),
    })

    pages[name] = page
    return page
end

local function createCard(parent, height, searchKey)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, height)
    card.BackgroundColor3 = THEME.Card
    card.BorderSizePixel = 0
    card.Parent = parent
    addCorner(card, 10)
    addStroke(card, THEME.Border, 1, 0.25)
    if searchKey then
        table.insert(searchableCards, { Card = card, Key = string.lower(searchKey) })
    end
    return card
end

local function createToggle(parent, titleText, subText, defaultVal, onChange)
    local card = createCard(parent, 58, titleText .. " " .. subText)
    local value = defaultVal == true

    makeLabel(card, {
        Text = titleText,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        Size = UDim2.new(1, -80, 0, 18),
        Position = UDim2.new(0, 14, 0, 11),
    })

    makeLabel(card, {
        Text = subText,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -80, 0, 14),
        Position = UDim2.new(0, 14, 0, 31),
    })

    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 44, 0, 24)
    pill.Position = UDim2.new(1, -58, 0.5, -12)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.BorderSizePixel = 0
    pill.Parent = card
    addCorner(pill, 12)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    addCorner(knob, 9)

    local function render()
        pill.BackgroundColor3 = value and THEME.Accent or THEME.ToggleOff
        knob.Position = value and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    end

    render()
    pill.MouseButton1Click:Connect(function()
        value = not value
        render()
        if onChange then
            onChange(value)
        end
    end)

    return {
        Set = function(v)
            value = v == true
            render()
            if onChange then
                onChange(value)
            end
        end,
    }
end

local function createSlider(parent, titleText, minVal, maxVal, defaultVal, onChange)
    local card = createCard(parent, 64, titleText)
    local current = math.clamp(defaultVal, minVal, maxVal)

    makeLabel(card, {
        Text = titleText,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        Size = UDim2.new(1, -90, 0, 18),
        Position = UDim2.new(0, 14, 0, 10),
    })

    local valPill = Instance.new("Frame")
    valPill.Size = UDim2.new(0, 56, 0, 22)
    valPill.Position = UDim2.new(1, -70, 0, 8)
    valPill.BackgroundColor3 = THEME.Input
    valPill.BorderSizePixel = 0
    valPill.Parent = card
    addCorner(valPill, 6)
    addStroke(valPill, THEME.Border, 1, 0.2)

    local valLbl = makeLabel(valPill, {
        Text = tostring(current),
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    })

    local trackBg = Instance.new("Frame")
    trackBg.Size = UDim2.new(1, -28, 0, 6)
    trackBg.Position = UDim2.new(0, 14, 0, 44)
    trackBg.BackgroundColor3 = THEME.ToggleOff
    trackBg.BorderSizePixel = 0
    trackBg.Parent = card
    addCorner(trackBg, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = THEME.Accent
    fill.BorderSizePixel = 0
    fill.Parent = trackBg
    addCorner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = trackBg
    addCorner(knob, 7)

    local function updateFromRatio(ratio)
        ratio = math.clamp(ratio, 0, 1)
        current = math.floor(minVal + (maxVal - minVal) * ratio + 0.5)
        local finalRatio = (current - minVal) / math.max(1, maxVal - minVal)
        fill.Size = UDim2.new(finalRatio, 0, 1, 0)
        knob.Position = UDim2.new(finalRatio, 0, 0.5, 0)
        valLbl.Text = tostring(current)
        if onChange then
            onChange(current)
        end
    end

    updateFromRatio((current - minVal) / math.max(1, maxVal - minVal))

    local sliding = false
    track(trackBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            local absSize = math.max(1, trackBg.AbsoluteSize.X)
            updateFromRatio((input.Position.X - trackBg.AbsolutePosition.X) / absSize)
        end
    end))
    track(UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local absSize = math.max(1, trackBg.AbsoluteSize.X)
            updateFromRatio((input.Position.X - trackBg.AbsolutePosition.X) / absSize)
        end
    end))
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end))

    return {
        Set = function(v)
            local clamped = math.clamp(tonumber(v) or minVal, minVal, maxVal)
            updateFromRatio((clamped - minVal) / math.max(1, maxVal - minVal))
        end,
    }
end

local function createDropdownGroup(parent, titleText, subText, defaultExpanded)
    local wrapper = Instance.new("Frame")
    wrapper.Size = UDim2.new(1, -6, 0, 0)
    wrapper.AutomaticSize = Enum.AutomaticSize.Y
    wrapper.BackgroundTransparency = 1
    wrapper.Parent = parent

    local wrapLayout = Instance.new("UIListLayout")
    wrapLayout.Padding = UDim.new(0, 8)
    wrapLayout.SortOrder = Enum.SortOrder.LayoutOrder
    wrapLayout.Parent = wrapper

    local headerBtn = Instance.new("TextButton")
    headerBtn.Size = UDim2.new(1, 0, 0, 52)
    headerBtn.BackgroundColor3 = THEME.CardInner
    headerBtn.Text = ""
    headerBtn.AutoButtonColor = false
    headerBtn.BorderSizePixel = 0
    headerBtn.LayoutOrder = 1
    headerBtn.Parent = wrapper
    addCorner(headerBtn, 10)
    addStroke(headerBtn, THEME.Accent, 1, 0.35)

    local arrowLbl = makeLabel(headerBtn, {
        Text = defaultExpanded and "v" or ">",
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(0, 28, 1, 0),
        Position = UDim2.new(1, -36, 0, 0),
    })

    makeLabel(headerBtn, {
        Text = titleText,
        TextColor3 = THEME.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        Size = UDim2.new(1, -56, 0, 20),
        Position = UDim2.new(0, 14, 0, 7),
    })

    makeLabel(headerBtn, {
        Text = subText,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -56, 0, 16),
        Position = UDim2.new(0, 14, 0, 28),
    })

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    body.BackgroundTransparency = 1
    body.Visible = (defaultExpanded == true)
    body.LayoutOrder = 2
    body.Parent = wrapper

    local bodyLayout = Instance.new("UIListLayout")
    bodyLayout.Padding = UDim.new(0, 8)
    bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
    bodyLayout.Parent = body

    local expanded = (defaultExpanded == true)
    headerBtn.MouseButton1Click:Connect(function()
        expanded = not expanded
        body.Visible = expanded
        arrowLbl.Text = expanded and "v" or ">"
    end)

    table.insert(searchableCards, { Card = wrapper, Key = string.lower(titleText .. " " .. subText) })

    return {
        Wrapper = wrapper,
        Body = body,
    }
end

local controls = {}

-- Build Pages
local mainPage = createTab("Main", "H", "Main Dashboard", "Character enhancements, noclip, walkspeed & player utilities.")
local farmPage = createTab("Farm", "F", "Jobs Auto Farm", "Pilih job GoRide, Barista, atau Courier dalam grup dropdown.")
local vehiclePage = createTab("Vehicle", "V", "Vehicle Manager", "Auto spawn motor, despawn & quick vehicle controls for DDS.")
local espPage = createTab("ESP", "E", "Player ESP & Teleport", "Lihat posisi seluruh player di server dan teleport ke player target.")
local settingsPage = createTab("Settings", "S", "Settings", "UI keybinds, status & script management.")

-- Main Page Controls
controls.walkSpeed = createSlider(mainPage, "Walk Speed", 16, 150, state.walkSpeed, function(v)
    state.walkSpeed = v
end)

controls.jumpPower = createSlider(mainPage, "Jump Power", 50, 200, state.jumpPower, function(v)
    state.jumpPower = v
end)

controls.noclip = createToggle(mainPage, "Character Noclip", "Walk through walls and barriers seamlessly", false, function(v)
    state.noclip = v
end)

controls.fly = createToggle(mainPage, "Character Fly", "Fly in any direction using camera look angles", false, function(v)
    state.fly = v
end)

controls.flySpeed = createSlider(mainPage, "Fly Speed", 20, 200, state.flySpeed, function(v)
    state.flySpeed = v
end)

local applyFakeUsername
controls.fakeNameEnabled = createToggle(mainPage, "Fake Username (Lokal)", "Palsukan tampilan username di UI & kepala karakter secara lokal", false, function(v)
    state.fakeNameEnabled = v
    if applyFakeUsername then
        pcall(applyFakeUsername, v)
    end
end)

local fakeNameCard = createCard(mainPage, 66, "Fake Username Nama Palsu Lokal")
makeLabel(fakeNameCard, {
    Text = "Username Palsu (Lokal)",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 8),
})

local fakeNameBox = Instance.new("TextBox")
fakeNameBox.Size = UDim2.new(1, -28, 0, 28)
fakeNameBox.Position = UDim2.new(0, 14, 0, 30)
fakeNameBox.BackgroundColor3 = THEME.Input
fakeNameBox.Text = state.fakeName
fakeNameBox.PlaceholderText = "NtoyPlayer"
fakeNameBox.TextColor3 = THEME.Accent
fakeNameBox.Font = Enum.Font.GothamSemibold
fakeNameBox.TextSize = 12
fakeNameBox.ClearTextOnFocus = false
fakeNameBox.Parent = fakeNameCard
addCorner(fakeNameBox, 6)
addStroke(fakeNameBox, THEME.Border, 1, 0.2)

fakeNameBox:GetPropertyChangedSignal("Text"):Connect(function()
    local txt = string.gsub(fakeNameBox.Text or "", "^%s*(.-)%s*$", "%1")
    if txt ~= "" then
        state.fakeName = txt
        if state.fakeNameEnabled and applyFakeUsername then
            pcall(applyFakeUsername, true)
        end
    end
end)

fakeNameBox.FocusLost:Connect(function()
    local txt = string.gsub(fakeNameBox.Text or "", "^%s*(.-)%s*$", "%1")
    if txt ~= "" then
        state.fakeName = txt
    else
        fakeNameBox.Text = state.fakeName
    end
    if state.fakeNameEnabled and applyFakeUsername then
        pcall(applyFakeUsername, true)
    end
end)

-- Farm Page: Grup Dropdown Jobs (GoRide, Barista, Courier)
local goRideGroup = createDropdownGroup(farmPage, "GoRide (RideGO)", "Auto select RideGO job, go online, pickup & drop-off", true)
local rideStatusLbl
controls.autoRideGo = createToggle(goRideGroup.Body, "Auto RideGO (Full 1-7 Otomatis)", "Pilih job, Go Online, spawn/naik motor, Accept, Pickup, Dropoff & Anti-Void", false, function(v)
    state.autoRideGo = v
    if v and not state.autoRejoin then
        if controls.autoRejoin and type(controls.autoRejoin.Set) == "function" then
            controls.autoRejoin.Set(true)
        else
            state.autoRejoin = true
        end
    end
    if rideStatusLbl then
        rideStatusLbl.Text = v and "Status: Memulai Auto RideGO..." or "Status: Auto RideGO berhenti"
    end
end)

controls.autoBridge = createToggle(goRideGroup.Body, "Anti-Jurang & Teleport Alas (Mode Manual)", "Untuk nyetir manual / jalan kaki: teleport ke alas depan saat kosong/terbang", false, function(v)
    state.autoBridge = v
end)

controls.rideSpeed = createSlider(goRideGroup.Body, "Kecepatan RideGO (Studs/s)", 15, 200, state.rideSpeed, function(v)
    state.rideSpeed = v
end)

local rideActionCard = createCard(goRideGroup.Body, 78, "RideGO Job Team6 Done")
local selectJobBtn = Instance.new("TextButton")
selectJobBtn.Size = UDim2.new(0.5, -18, 0, 32)
selectJobBtn.Position = UDim2.new(0, 14, 0, 10)
selectJobBtn.BackgroundColor3 = THEME.AccentDark
selectJobBtn.Text = "Pilih Job RideGO"
selectJobBtn.TextColor3 = THEME.Accent
selectJobBtn.Font = Enum.Font.GothamBold
selectJobBtn.TextSize = 12
selectJobBtn.Parent = rideActionCard
addCorner(selectJobBtn, 8)
addStroke(selectJobBtn, THEME.Accent, 1, 0.3)

local openPhoneBtn = Instance.new("TextButton")
openPhoneBtn.Size = UDim2.new(0.5, -18, 0, 32)
openPhoneBtn.Position = UDim2.new(0.5, 4, 0, 10)
openPhoneBtn.BackgroundColor3 = Color3.fromRGB(28, 46, 38)
openPhoneBtn.Text = "Klik DONE / GotIt"
openPhoneBtn.TextColor3 = THEME.Green
openPhoneBtn.Font = Enum.Font.GothamBold
openPhoneBtn.TextSize = 12
openPhoneBtn.Parent = rideActionCard
addCorner(openPhoneBtn, 8)
addStroke(openPhoneBtn, THEME.Green, 1, 0.4)

rideStatusLbl = makeLabel(rideActionCard, {
    Text = "Status: Siap (Naik motor dulu untuk hasil terbaik)",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 50),
})

-- Barista Dropdown Group (di dalam Farm)
local baristaGroup = createDropdownGroup(farmPage, "Barista (Cafe)", "Auto pilih team Barista, ke Cafe, brew, serve, restock & clean meja", false)
local baristaStatusLbl, baristaStatsLbl
controls.autoBarista = createToggle(baristaGroup.Body, "Auto Barista (Full Otomatis + Gerak)", "Pilih team, ke Cafe, Start Shift, Brew, Serve, Restock & Clean meja", false, function(v)
    state.autoBarista = v
    if baristaStatusLbl then
        baristaStatusLbl.Text = v and "Status: Memulai Auto Barista..." or "Status: Auto Barista berhenti"
    end
end)

controls.baristaCleanTables = createToggle(baristaGroup.Body, "Auto Clean Meja Kotor", "Otomatis jalan ke Table 1-8 yang kotor dan bersihkan", false, function(v)
    state.baristaCleanTables = v
end)

controls.baristaRestock = createToggle(baristaGroup.Body, "Auto Restock Warehouse", "Otomatis jalan ke Warehouse saat stok habis", false, function(v)
    state.baristaRestock = v
end)

controls.baristaNoclipWalk = createToggle(baristaGroup.Body, "Noclip Saat Jalan (Opsional Anti Nyangkut)", "Aktifkan hanya jika tersangkut (default mati demi keamanan anti-cheat)", false, function(v)
    state.baristaNoclipWalk = v
end)

controls.baristaAutoTeleport = createToggle(baristaGroup.Body, "Auto Teleport Halus ke Cafe (Jika Jauh)", "Teleport bertahap & halus ke Cafe jika jarak > 220 studs sebelum ambil job", false, function(v)
    state.baristaAutoTeleport = v
end)

controls.baristaWalkSpeed = createSlider(baristaGroup.Body, "Kecepatan Jalan Barista (WalkSpeed)", 16, 50, state.baristaWalkSpeed, function(v)
    state.baristaWalkSpeed = v
end)

local baristaActionCard = createCard(baristaGroup.Body, 96, "Barista Team5 Cafe Shift Teleport")
local function makeBaristaBtn(text, posScale, offsetX, bg, fg)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.33, -12, 0, 30)
    btn.Position = UDim2.new(posScale, offsetX, 0, 10)
    btn.BackgroundColor3 = bg
    btn.Text = text
    btn.TextColor3 = fg
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = baristaActionCard
    addCorner(btn, 7)
    addStroke(btn, fg, 1, 0.35)
    return btn
end

local baristaTeamBtn = makeBaristaBtn("Pilih Team Barista", 0, 14, THEME.AccentDark, THEME.Accent)
local baristaTpBtn = makeBaristaBtn("Teleport ke Cafe", 0.33, 6, Color3.fromRGB(24, 42, 58), Color3.fromRGB(96, 165, 250))
local baristaShiftBtn = makeBaristaBtn("Start Shift", 0.66, -2, Color3.fromRGB(28, 46, 38), THEME.Green)

baristaStatusLbl = makeLabel(baristaActionCard, {
    Text = "Status: Siap (Aktifkan Auto Barista untuk mulai)",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 48),
})

baristaStatsLbl = makeLabel(baristaActionCard, {
    Text = "Aksi selesai: 0 | Team: -",
    TextColor3 = THEME.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 68),
})

-- Courier Dropdown Group (di dalam Farm)
local courierGroup = createDropdownGroup(farmPage, "Courier (Paket)", "Auto pilih team Courier, ambil paket & antar ke tujuan", false)
local courierStatusLbl
controls.autoCourier = createToggle(courierGroup.Body, "Auto Courier (Tanpa Kendaraan)", "Pilih team Courier, teleport ke Take Packages & antar paket ke tujuan", false, function(v)
    state.autoCourier = v
    if v and not state.autoRejoin then
        if controls.autoRejoin and type(controls.autoRejoin.Set) == "function" then
            controls.autoRejoin.Set(true)
        else
            state.autoRejoin = true
        end
    end
    if courierStatusLbl then
        courierStatusLbl.Text = v and "Status: Memulai Auto Courier..." or "Status: Auto Courier berhenti"
    end
end)

controls.courierSpeed = createSlider(courierGroup.Body, "Kecepatan Courier (Studs/s)", 15, 200, state.courierSpeed, function(v)
    state.courierSpeed = v
end)

local courierActionCard = createCard(courierGroup.Body, 78, "Courier Job Paket Antar")
local selectCourierBtn = Instance.new("TextButton")
selectCourierBtn.Size = UDim2.new(1, -28, 0, 32)
selectCourierBtn.Position = UDim2.new(0, 14, 0, 10)
selectCourierBtn.BackgroundColor3 = THEME.AccentDark
selectCourierBtn.Text = "Pilih Job Courier"
selectCourierBtn.TextColor3 = THEME.Accent
selectCourierBtn.Font = Enum.Font.GothamBold
selectCourierBtn.TextSize = 12
selectCourierBtn.Parent = courierActionCard
addCorner(selectCourierBtn, 8)
addStroke(selectCourierBtn, THEME.Accent, 1, 0.3)

courierStatusLbl = makeLabel(courierActionCard, {
    Text = "Status: Siap (Aktifkan Auto Courier untuk mulai)",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 50),
})

-- Vehicle Page Controls
local motorInputCard = createCard(vehiclePage, 66, "Nama Motor SpawnCar")
makeLabel(motorInputCard, {
    Text = "Nama Motor Target (Auto-detect saat spawn manual)",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 8),
})

local motorBox = Instance.new("TextBox")
motorBox.Size = UDim2.new(1, -28, 0, 28)
motorBox.Position = UDim2.new(0, 14, 0, 30)
motorBox.BackgroundColor3 = THEME.Input
motorBox.Text = state.motorName
motorBox.PlaceholderText = "Yamahax-MioSporty"
motorBox.TextColor3 = THEME.Accent
motorBox.Font = Enum.Font.GothamSemibold
motorBox.TextSize = 12
motorBox.ClearTextOnFocus = false
motorBox.Parent = motorInputCard
addCorner(motorBox, 6)
addStroke(motorBox, THEME.Border, 1, 0.2)

motorBox.FocusLost:Connect(function()
    if motorBox.Text ~= "" then
        state.motorName = motorBox.Text
    end
end)

local vehicleStatusLbl
local function spawnMotor()
    if not spawnRemote or not spawnRemote:IsA("RemoteEvent") then
        if vehicleStatusLbl then
            vehicleStatusLbl.Text = "Status: SpawnCar remote tidak ditemukan!"
        end
        return
    end
    local target = motorBox.Text ~= "" and motorBox.Text or state.motorName
    state.motorName = target
    spawnRemote:FireServer(target)
    if vehicleStatusLbl then
        vehicleStatusLbl.Text = "Status: Spawned -> " .. target
    end
end

local function despawnMotor()
    if despawnRemote and despawnRemote:IsA("RemoteEvent") then
        despawnRemote:FireServer()
        if vehicleStatusLbl then
            vehicleStatusLbl.Text = "Status: Motor di-despawn"
        end
    end
end

controls.autoSpawn = createToggle(vehiclePage, "Auto Spawn Motor", "Otomatis memanggil SpawnCar sesuai interval delay", false, function(v)
    state.autoSpawn = v
    if vehicleStatusLbl then
        vehicleStatusLbl.Text = v and ("Status: Auto Spawn aktif (" .. state.motorName .. ")") or "Status: Auto Spawn berhenti"
    end
end)

controls.spawnDelay = createSlider(vehiclePage, "Auto Spawn Delay (Detik)", 1, 10, state.spawnDelay, function(v)
    state.spawnDelay = v
end)

local actionCard = createCard(vehiclePage, 78, "Spawn 1x Despawn Actions")
local spawnBtn = Instance.new("TextButton")
spawnBtn.Size = UDim2.new(0.5, -18, 0, 32)
spawnBtn.Position = UDim2.new(0, 14, 0, 10)
spawnBtn.BackgroundColor3 = THEME.AccentDark
spawnBtn.Text = "Spawn Motor 1x"
spawnBtn.TextColor3 = THEME.Accent
spawnBtn.Font = Enum.Font.GothamBold
spawnBtn.TextSize = 12
spawnBtn.Parent = actionCard
addCorner(spawnBtn, 8)
addStroke(spawnBtn, THEME.Accent, 1, 0.3)
spawnBtn.MouseButton1Click:Connect(function()
    pcall(spawnMotor)
end)

local despawnBtn = Instance.new("TextButton")
despawnBtn.Size = UDim2.new(0.5, -18, 0, 32)
despawnBtn.Position = UDim2.new(0.5, 4, 0, 10)
despawnBtn.BackgroundColor3 = Color3.fromRGB(52, 26, 30)
despawnBtn.Text = "Despawn Motor"
despawnBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
despawnBtn.Font = Enum.Font.GothamBold
despawnBtn.TextSize = 12
despawnBtn.Parent = actionCard
addCorner(despawnBtn, 8)
addStroke(despawnBtn, Color3.fromRGB(248, 113, 113), 1, 0.4)
despawnBtn.MouseButton1Click:Connect(function()
    pcall(despawnMotor)
end)

vehicleStatusLbl = makeLabel(actionCard, {
    Text = "Status: Siap (" .. state.motorName .. ")",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 50),
})

-- ESP & Player Teleport Page Controls
local applyEspPlayers
local espCtx = {}
controls.espPlayers = createToggle(espPage, "ESP Player (Seluruh Server)", "Tampilkan highlight, nama & jarak seluruh player yang ada di server", false, function(v)
    state.espPlayers = v
    if applyEspPlayers then
        pcall(applyEspPlayers, v)
    end
end)

;(function()
    local tpCard = createCard(espPage, 146, "Teleport Player Target ESP Server")
    makeLabel(tpCard, {
        Text = "Teleport ke Player Target",
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 8),
    })

    local tpDropBtn = Instance.new("TextButton")
    tpDropBtn.Size = UDim2.new(1, -28, 0, 28)
    tpDropBtn.Position = UDim2.new(0, 14, 0, 30)
    tpDropBtn.BackgroundColor3 = THEME.Input
    tpDropBtn.Text = "Pilih Target Player (Belum dipilih)   >"
    tpDropBtn.TextColor3 = THEME.Text
    tpDropBtn.Font = Enum.Font.GothamSemibold
    tpDropBtn.TextSize = 11
    tpDropBtn.Parent = tpCard
    addCorner(tpDropBtn, 6)
    addStroke(tpDropBtn, THEME.Border, 1, 0.25)

    local tpListScroll = Instance.new("ScrollingFrame")
    tpListScroll.Size = UDim2.new(1, -28, 0, 108)
    tpListScroll.Position = UDim2.new(0, 14, 0, 62)
    tpListScroll.BackgroundColor3 = THEME.Input
    tpListScroll.BorderSizePixel = 0
    tpListScroll.ScrollBarThickness = 4
    tpListScroll.ScrollBarImageColor3 = THEME.Accent
    tpListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    tpListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    tpListScroll.Visible = false
    tpListScroll.Parent = tpCard
    addCorner(tpListScroll, 6)
    addStroke(tpListScroll, THEME.Border, 1, 0.2)

    local tpListLayout = Instance.new("UIListLayout")
    tpListLayout.Padding = UDim.new(0, 4)
    tpListLayout.SortOrder = Enum.SortOrder.Name
    tpListLayout.Parent = tpListScroll

    local tpListPad = Instance.new("UIPadding")
    tpListPad.PaddingTop = UDim.new(0, 5)
    tpListPad.PaddingBottom = UDim.new(0, 5)
    tpListPad.PaddingLeft = UDim.new(0, 5)
    tpListPad.PaddingRight = UDim.new(0, 5)
    tpListPad.Parent = tpListScroll

    local tpExecBtn = Instance.new("TextButton")
    tpExecBtn.Size = UDim2.new(0.65, -14, 0, 30)
    tpExecBtn.Position = UDim2.new(0, 14, 0, 66)
    tpExecBtn.BackgroundColor3 = THEME.AccentDark
    tpExecBtn.Text = "Teleport ke Player"
    tpExecBtn.TextColor3 = THEME.Accent
    tpExecBtn.Font = Enum.Font.GothamBold
    tpExecBtn.TextSize = 12
    tpExecBtn.Parent = tpCard
    addCorner(tpExecBtn, 6)
    addStroke(tpExecBtn, THEME.Accent, 1, 0.3)

    local tpRefreshBtn = Instance.new("TextButton")
    tpRefreshBtn.Size = UDim2.new(0.35, -18, 0, 30)
    tpRefreshBtn.Position = UDim2.new(0.65, 4, 0, 66)
    tpRefreshBtn.BackgroundColor3 = THEME.CardInner
    tpRefreshBtn.Text = "Refresh"
    tpRefreshBtn.TextColor3 = THEME.Text
    tpRefreshBtn.Font = Enum.Font.GothamBold
    tpRefreshBtn.TextSize = 12
    tpRefreshBtn.Parent = tpCard
    addCorner(tpRefreshBtn, 6)
    addStroke(tpRefreshBtn, THEME.Border, 1, 0.3)

    local tpStatusLbl = makeLabel(tpCard, {
        Text = "Status: Pilih player di dropdown lalu klik Teleport",
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 106),
    })

    espCtx.tpExecBtn = tpExecBtn
    espCtx.tpStatusLbl = tpStatusLbl

    local function updateTpDropButtonText()
        local label = (espCtx.selectedTpPlayer and espCtx.selectedTpPlayer.Parent) and espCtx.selectedTpPlayer.Name or "Belum dipilih"
        tpDropBtn.Text = string.format("Pilih Target Player (%s)   %s", label, espCtx.tpDropOpen and "v" or ">")
    end

    local function setTpDropdownOpen(open)
        espCtx.tpDropOpen = (open == true)
        tpListScroll.Visible = espCtx.tpDropOpen
        tpCard.Size = UDim2.new(1, -6, 0, espCtx.tpDropOpen and 258 or 146)
        tpExecBtn.Position = UDim2.new(0, 14, 0, espCtx.tpDropOpen and 178 or 66)
        tpRefreshBtn.Position = UDim2.new(0.65, 4, 0, espCtx.tpDropOpen and 178 or 66)
        tpStatusLbl.Position = UDim2.new(0, 14, 0, espCtx.tpDropOpen and 218 or 106)
        updateTpDropButtonText()
    end

    espCtx.refreshTpPlayerList = function()
        for _, ch in ipairs(tpListScroll:GetChildren()) do
            if ch:IsA("TextButton") then
                ch:Destroy()
            end
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                local rowBtn = Instance.new("TextButton")
                rowBtn.Name = plr.Name
                rowBtn.Size = UDim2.new(1, 0, 0, 24)
                rowBtn.BackgroundColor3 = THEME.CardInner
                local disp = (plr.DisplayName and plr.DisplayName ~= "" and plr.DisplayName ~= plr.Name)
                    and (plr.DisplayName .. " (@" .. plr.Name .. ")")
                    or plr.Name
                rowBtn.Text = "  " .. disp
                rowBtn.TextXAlignment = Enum.TextXAlignment.Left
                rowBtn.TextColor3 = THEME.Text
                rowBtn.Font = Enum.Font.GothamSemibold
                rowBtn.TextSize = 11
                rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
                rowBtn.Parent = tpListScroll
                addCorner(rowBtn, 5)
                addStroke(rowBtn, THEME.Border, 1, 0.3)
                rowBtn.MouseButton1Click:Connect(function()
                    espCtx.selectedTpPlayer = plr
                    setTpDropdownOpen(false)
                    tpStatusLbl.Text = "Target dipilih: " .. plr.Name
                end)
            end
        end
        if espCtx.selectedTpPlayer and not espCtx.selectedTpPlayer.Parent then
            espCtx.selectedTpPlayer = nil
        end
        updateTpDropButtonText()
    end

    tpDropBtn.MouseButton1Click:Connect(function()
        if not espCtx.tpDropOpen then
            espCtx.refreshTpPlayerList()
        end
        setTpDropdownOpen(not espCtx.tpDropOpen)
    end)

    tpRefreshBtn.MouseButton1Click:Connect(function()
        espCtx.refreshTpPlayerList()
        tpStatusLbl.Text = "Daftar player diperbarui (" .. tostring(math.max(0, #Players:GetPlayers() - 1)) .. " player)"
    end)

    espCtx.refreshTpPlayerList()
end)()

;(function()
    local locCard = createCard(espPage, 146, "Teleport Lokasi Tempat Map Game ESP")
    makeLabel(locCard, {
        Text = "Teleport ke Tempat (Lokasi Game)",
        Font = Enum.Font.GothamSemibold,
        TextSize = 12,
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 8),
    })

    local locDropBtn = Instance.new("TextButton")
    locDropBtn.Size = UDim2.new(1, -28, 0, 28)
    locDropBtn.Position = UDim2.new(0, 14, 0, 30)
    locDropBtn.BackgroundColor3 = THEME.Input
    locDropBtn.Text = "Pilih Lokasi (Belum dipilih)   >"
    locDropBtn.TextColor3 = THEME.Text
    locDropBtn.Font = Enum.Font.GothamSemibold
    locDropBtn.TextSize = 11
    locDropBtn.Parent = locCard
    addCorner(locDropBtn, 6)
    addStroke(locDropBtn, THEME.Border, 1, 0.25)

    local locListScroll = Instance.new("ScrollingFrame")
    locListScroll.Size = UDim2.new(1, -28, 0, 128)
    locListScroll.Position = UDim2.new(0, 14, 0, 62)
    locListScroll.BackgroundColor3 = THEME.Input
    locListScroll.BorderSizePixel = 0
    locListScroll.ScrollBarThickness = 4
    locListScroll.ScrollBarImageColor3 = THEME.Accent
    locListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    locListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    locListScroll.Visible = false
    locListScroll.Parent = locCard
    addCorner(locListScroll, 6)
    addStroke(locListScroll, THEME.Border, 1, 0.2)

    local locListLayout = Instance.new("UIListLayout")
    locListLayout.Padding = UDim.new(0, 4)
    locListLayout.SortOrder = Enum.SortOrder.Name
    locListLayout.Parent = locListScroll

    local locListPad = Instance.new("UIPadding")
    locListPad.PaddingTop = UDim.new(0, 5)
    locListPad.PaddingBottom = UDim.new(0, 5)
    locListPad.PaddingLeft = UDim.new(0, 5)
    locListPad.PaddingRight = UDim.new(0, 5)
    locListPad.Parent = locListScroll

    local locExecBtn = Instance.new("TextButton")
    locExecBtn.Size = UDim2.new(0.65, -14, 0, 30)
    locExecBtn.Position = UDim2.new(0, 14, 0, 66)
    locExecBtn.BackgroundColor3 = Color3.fromRGB(28, 46, 38)
    locExecBtn.Text = "Teleport ke Lokasi"
    locExecBtn.TextColor3 = THEME.Green
    locExecBtn.Font = Enum.Font.GothamBold
    locExecBtn.TextSize = 12
    locExecBtn.Parent = locCard
    addCorner(locExecBtn, 6)
    addStroke(locExecBtn, THEME.Green, 1, 0.4)

    local locRefreshBtn = Instance.new("TextButton")
    locRefreshBtn.Size = UDim2.new(0.35, -18, 0, 30)
    locRefreshBtn.Position = UDim2.new(0.65, 4, 0, 66)
    locRefreshBtn.BackgroundColor3 = THEME.CardInner
    locRefreshBtn.Text = "Scan"
    locRefreshBtn.TextColor3 = THEME.Text
    locRefreshBtn.Font = Enum.Font.GothamBold
    locRefreshBtn.TextSize = 12
    locRefreshBtn.Parent = locCard
    addCorner(locRefreshBtn, 6)
    addStroke(locRefreshBtn, THEME.Border, 1, 0.3)

    local locStatusLbl = makeLabel(locCard, {
        Text = "Status: Klik dropdown atau Scan untuk lihat daftar tempat",
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -28, 0, 18),
        Position = UDim2.new(0, 14, 0, 106),
    })

    espCtx.locExecBtn = locExecBtn
    espCtx.locStatusLbl = locStatusLbl
    espCtx.locListScroll = locListScroll

    local function updateLocDropText()
        local label = espCtx.selectedLoc and espCtx.selectedLoc.Name or "Belum dipilih"
        locDropBtn.Text = string.format("Pilih Lokasi (%s)   %s", label, espCtx.locDropOpen and "v" or ">")
    end

    local function setLocDropdownOpen(open)
        espCtx.locDropOpen = (open == true)
        locListScroll.Visible = espCtx.locDropOpen
        locCard.Size = UDim2.new(1, -6, 0, espCtx.locDropOpen and 278 or 146)
        locExecBtn.Position = UDim2.new(0, 14, 0, espCtx.locDropOpen and 198 or 66)
        locRefreshBtn.Position = UDim2.new(0.65, 4, 0, espCtx.locDropOpen and 198 or 66)
        locStatusLbl.Position = UDim2.new(0, 14, 0, espCtx.locDropOpen and 238 or 106)
        updateLocDropText()
    end

    espCtx.setLocDropdownOpen = setLocDropdownOpen
    espCtx.updateLocDropText = updateLocDropText

    locDropBtn.MouseButton1Click:Connect(function()
        if not espCtx.locDropOpen and espCtx.refreshLocationList then
            espCtx.refreshLocationList()
        end
        setLocDropdownOpen(not espCtx.locDropOpen)
    end)

    locRefreshBtn.MouseButton1Click:Connect(function()
        if espCtx.refreshLocationList then
            local count = espCtx.refreshLocationList()
            locStatusLbl.Text = string.format("Ditemukan %d lokasi di game", count or 0)
        end
    end)
end)()

-- Settings Page
local applyAntiAfk
controls.antiAfk = createToggle(settingsPage, "Anti-AFK (Anti Kick 20 Menit)", "Mencegah kick idle 20 menit tanpa service terlarang", false, function(v)
    state.antiAfk = v
    if applyAntiAfk then
        pcall(applyAntiAfk, v)
    end
end)

controls.autoRejoin = createToggle(settingsPage, "Auto Rejoin saat Kick / Disconnect", "Otomatis masuk ulang saat terkena kick atau timeout", false, function(v)
    state.autoRejoin = v
end)

local checkAllPlayersForStaff
controls.antiStaff = createToggle(settingsPage, "Auto Disconnect Jika Ada Owner / Mod", "Otomatis keluar & putuskan koneksi jika Owner/Moderator/Admin terdeteksi", false, function(v)
    state.antiStaff = v
    if v and checkAllPlayersForStaff then
        task.spawn(checkAllPlayersForStaff)
    end
end)

local psCard = createCard(settingsPage, 102, "Private Server Code Join")
makeLabel(psCard, {
    Text = "Kode Private Server In-Game (otomatis masuk ulang setelah rejoin)",
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 8),
})

local psBox = Instance.new("TextBox")
psBox.Size = UDim2.new(1, -28, 0, 28)
psBox.Position = UDim2.new(0, 14, 0, 28)
psBox.BackgroundColor3 = THEME.Input
psBox.Text = state.privateServerCode
psBox.PlaceholderText = "Masukkan kode Private Server DDS (opsional)"
psBox.TextColor3 = THEME.Accent
psBox.Font = Enum.Font.GothamSemibold
psBox.TextSize = 12
psBox.ClearTextOnFocus = false
psBox.Parent = psCard
addCorner(psBox, 6)
addStroke(psBox, THEME.Border, 1, 0.2)

local joinPsBtn = Instance.new("TextButton")
joinPsBtn.Size = UDim2.new(0.5, -18, 0, 28)
joinPsBtn.Position = UDim2.new(0, 14, 0, 64)
joinPsBtn.BackgroundColor3 = THEME.AccentDark
joinPsBtn.Text = "Join Private Server"
joinPsBtn.TextColor3 = THEME.Accent
joinPsBtn.Font = Enum.Font.GothamBold
joinPsBtn.TextSize = 12
joinPsBtn.Parent = psCard
addCorner(joinPsBtn, 6)
addStroke(joinPsBtn, THEME.Accent, 1, 0.3)

do
    local joinPublicBtn = Instance.new("TextButton")
    joinPublicBtn.Size = UDim2.new(0.5, -18, 0, 28)
    joinPublicBtn.Position = UDim2.new(0.5, 4, 0, 64)
    joinPublicBtn.BackgroundColor3 = Color3.fromRGB(28, 46, 38)
    joinPublicBtn.Text = "Join Public Server"
    joinPublicBtn.TextColor3 = THEME.Green
    joinPublicBtn.Font = Enum.Font.GothamBold
    joinPublicBtn.TextSize = 12
    joinPublicBtn.Parent = psCard
    addCorner(joinPublicBtn, 6)
    addStroke(joinPublicBtn, THEME.Green, 1, 0.4)

    joinPublicBtn.MouseButton1Click:Connect(function()
        state.privateServerCode = ""
        env.NtoyScriptPSCode = ""
        if psBox and psBox.Parent then
            psBox.Text = ""
        end
        pcall(saveConfig)
        local qot = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
        if type(qot) == "function" and not env.NtoyScriptQueued then
            env.NtoyScriptQueued = true
            local payload = 'pcall(function() if type(getgenv)=="function" then getgenv().NtoyScriptPSCode=""; getgenv().NtoyScriptJustRejoined=true end end)\nloadstring(game:HttpGet("https://raw.githubusercontent.com/Azizdnto/NtoyScript/refs/heads/main/main.lua?t="..tostring(os.time())))()'
            pcall(qot, payload)
        end
        pcall(function()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)
    end)
end

psBox.FocusLost:Connect(function()
    state.privateServerCode = psBox.Text
    env.NtoyScriptPSCode = psBox.Text
end)

local psEvents = ReplicatedStorage:FindFirstChild("PrivateServerEvents")
local joinPsRemote = psEvents and psEvents:FindFirstChild("JoinPrivateServer")
local getPsCodeRemote = psEvents and psEvents:FindFirstChild("GetCurrentCode")

local function joinInGamePrivateServer(code)
    if code and code ~= "" and joinPsRemote and joinPsRemote:IsA("RemoteEvent") then
        pcall(function()
            joinPsRemote:FireServer(code)
        end)
    end
end

joinPsBtn.MouseButton1Click:Connect(function()
    state.privateServerCode = psBox.Text
    env.NtoyScriptPSCode = psBox.Text
    joinInGamePrivateServer(state.privateServerCode)
end)

if getPsCodeRemote and getPsCodeRemote:IsA("RemoteEvent") then
    track(getPsCodeRemote.OnClientEvent:Connect(function(code)
        if type(code) == "string" and code ~= "" then
            state.privateServerCode = code
            env.NtoyScriptPSCode = code
            if psBox and psBox.Parent then
                psBox.Text = code
            end
        end
    end))
end

local CONFIG_DIR = "NtoyScript_Configs"
local LEGACY_CONFIG_FILE = "NtoyScript_DDS_Config.json"
local AUTOSAVE_FILE = CONFIG_DIR .. "/_autosave_" .. tostring(LocalPlayer.UserId) .. ".json"
local CONFIG_KEYS = {
    "motorName", "spawnDelay", "autoSpawn",
    "autoRideGo", "autoBridge", "rideSpeed",
    "autoBarista", "baristaCleanTables", "baristaRestock",
    "baristaAutoTeleport", "baristaNoclipWalk", "baristaWalkSpeed",
    "autoCourier", "courierSpeed",
    "walkSpeed", "jumpPower", "noclip", "fly", "flySpeed",
    "antiAfk", "autoRejoin", "antiStaff", "espPlayers", "privateServerCode",
    "fakeNameEnabled", "fakeName",
}

local DEFAULT_CONFIG = {
    motorName = "Yamahax-MioSporty",
    spawnDelay = 2,
    autoSpawn = false,
    autoRideGo = false,
    autoBridge = false,
    rideSpeed = 80,
    autoBarista = false,
    baristaCleanTables = false,
    baristaRestock = false,
    baristaAutoTeleport = false,
    baristaNoclipWalk = false,
    baristaWalkSpeed = 16,
    autoCourier = false,
    courierSpeed = 80,
    walkSpeed = 16,
    jumpPower = 50,
    noclip = false,
    fly = false,
    flySpeed = 60,
    antiAfk = false,
    autoRejoin = false,
    antiStaff = false,
    espPlayers = false,
    privateServerCode = "",
    fakeNameEnabled = false,
    fakeName = "NtoyPlayer",
}

local function ensureConfigFolder()
    if type(isfolder) == "function" and type(makefolder) == "function" then
        local okExists, exists = pcall(isfolder, CONFIG_DIR)
        if okExists and not exists then
            pcall(makefolder, CONFIG_DIR)
        end
    end
end

local function sanitizeConfigName(rawName)
    local cleaned = string.gsub(tostring(rawName or ""), '[\\/:*?"<>|]', "")
    cleaned = string.gsub(cleaned, "%.json$", "")
    cleaned = string.gsub(cleaned, "^%s*(.-)%s*$", "%1")
    if cleaned == "" then
        cleaned = "default"
    end
    return cleaned
end

local function getConfigFilePath(name)
    return CONFIG_DIR .. "/" .. sanitizeConfigName(name) .. ".json"
end

local cfgCard = createCard(settingsPage, 154, "Save Load Reset Config Folder Dropdown Settings")
makeLabel(cfgCard, {
    Text = "Config Manager (Folder: " .. CONFIG_DIR .. ")",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 8),
})

local cfgNameBox = Instance.new("TextBox")
cfgNameBox.Size = UDim2.new(1, -28, 0, 28)
cfgNameBox.Position = UDim2.new(0, 14, 0, 30)
cfgNameBox.BackgroundColor3 = THEME.Input
cfgNameBox.Text = "default"
cfgNameBox.PlaceholderText = "Nama config (misal: config 25)"
cfgNameBox.TextColor3 = THEME.Accent
cfgNameBox.Font = Enum.Font.GothamSemibold
cfgNameBox.TextSize = 12
cfgNameBox.ClearTextOnFocus = false
cfgNameBox.Parent = cfgCard
addCorner(cfgNameBox, 6)
addStroke(cfgNameBox, THEME.Border, 1, 0.2)

local saveCfgBtn = Instance.new("TextButton")
saveCfgBtn.Size = UDim2.new(0.25, -10, 0, 30)
saveCfgBtn.Position = UDim2.new(0, 14, 0, 64)
saveCfgBtn.BackgroundColor3 = Color3.fromRGB(28, 46, 38)
saveCfgBtn.Text = "Save"
saveCfgBtn.TextColor3 = THEME.Green
saveCfgBtn.Font = Enum.Font.GothamBold
saveCfgBtn.TextSize = 12
saveCfgBtn.Parent = cfgCard
addCorner(saveCfgBtn, 6)
addStroke(saveCfgBtn, THEME.Green, 1, 0.4)

local loadCfgBtn = Instance.new("TextButton")
loadCfgBtn.Size = UDim2.new(0.25, -10, 0, 30)
loadCfgBtn.Position = UDim2.new(0.25, 8, 0, 64)
loadCfgBtn.BackgroundColor3 = THEME.AccentDark
loadCfgBtn.Text = "Load"
loadCfgBtn.TextColor3 = THEME.Accent
loadCfgBtn.Font = Enum.Font.GothamBold
loadCfgBtn.TextSize = 12
loadCfgBtn.Parent = cfgCard
addCorner(loadCfgBtn, 6)
addStroke(loadCfgBtn, THEME.Accent, 1, 0.3)

local delCfgBtn = Instance.new("TextButton")
delCfgBtn.Size = UDim2.new(0.25, -10, 0, 30)
delCfgBtn.Position = UDim2.new(0.5, 2, 0, 64)
delCfgBtn.BackgroundColor3 = Color3.fromRGB(58, 34, 24)
delCfgBtn.Text = "Hapus"
delCfgBtn.TextColor3 = Color3.fromRGB(251, 146, 60)
delCfgBtn.Font = Enum.Font.GothamBold
delCfgBtn.TextSize = 12
delCfgBtn.Parent = cfgCard
addCorner(delCfgBtn, 6)
addStroke(delCfgBtn, Color3.fromRGB(251, 146, 60), 1, 0.4)

local resetCfgBtn = Instance.new("TextButton")
resetCfgBtn.Size = UDim2.new(0.25, -10, 0, 30)
resetCfgBtn.Position = UDim2.new(0.75, -4, 0, 64)
resetCfgBtn.BackgroundColor3 = Color3.fromRGB(52, 26, 30)
resetCfgBtn.Text = "Reset"
resetCfgBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
resetCfgBtn.Font = Enum.Font.GothamBold
resetCfgBtn.TextSize = 12
resetCfgBtn.Parent = cfgCard
addCorner(resetCfgBtn, 6)
addStroke(resetCfgBtn, Color3.fromRGB(248, 113, 113), 1, 0.4)

local cfgDropdownOpen = false
local cfgDropBtn = Instance.new("TextButton")
cfgDropBtn.Size = UDim2.new(1, -28, 0, 28)
cfgDropBtn.Position = UDim2.new(0, 14, 0, 100)
cfgDropBtn.BackgroundColor3 = THEME.Input
cfgDropBtn.Text = "Pilih Config Tersimpan (default)   >"
cfgDropBtn.TextColor3 = THEME.Text
cfgDropBtn.Font = Enum.Font.GothamSemibold
cfgDropBtn.TextSize = 11
cfgDropBtn.Parent = cfgCard
addCorner(cfgDropBtn, 6)
addStroke(cfgDropBtn, THEME.Border, 1, 0.25)

local cfgListScroll = Instance.new("ScrollingFrame")
cfgListScroll.Size = UDim2.new(1, -28, 0, 88)
cfgListScroll.Position = UDim2.new(0, 14, 0, 132)
cfgListScroll.BackgroundColor3 = THEME.Input
cfgListScroll.BorderSizePixel = 0
cfgListScroll.ScrollBarThickness = 4
cfgListScroll.ScrollBarImageColor3 = THEME.Accent
cfgListScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
cfgListScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
cfgListScroll.Visible = false
cfgListScroll.Parent = cfgCard
addCorner(cfgListScroll, 6)
addStroke(cfgListScroll, THEME.Border, 1, 0.2)

local cfgListLayout = Instance.new("UIListLayout")
cfgListLayout.Padding = UDim.new(0, 4)
cfgListLayout.SortOrder = Enum.SortOrder.Name
cfgListLayout.Parent = cfgListScroll

local cfgListPad = Instance.new("UIPadding")
cfgListPad.PaddingTop = UDim.new(0, 5)
cfgListPad.PaddingBottom = UDim.new(0, 5)
cfgListPad.PaddingLeft = UDim.new(0, 5)
cfgListPad.PaddingRight = UDim.new(0, 5)
cfgListPad.Parent = cfgListScroll

local cfgStatusLbl = makeLabel(cfgCard, {
    Text = "Status: Belum ada aksi config",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 132),
})

local function setCfgDropdownOpen(open)
    cfgDropdownOpen = (open == true)
    cfgListScroll.Visible = cfgDropdownOpen
    cfgCard.Size = UDim2.new(1, -6, 0, cfgDropdownOpen and 246 or 154)
    cfgStatusLbl.Position = UDim2.new(0, 14, 0, cfgDropdownOpen and 224 or 132)
    local curName = sanitizeConfigName(cfgNameBox and cfgNameBox.Text)
    cfgDropBtn.Text = string.format("Pilih Config Tersimpan (%s)   %s", curName, cfgDropdownOpen and "v" or ">")
end

local function applyConfigTable(tbl)
    if type(tbl) ~= "table" then return end
    for _, k in ipairs(CONFIG_KEYS) do
        local v = tbl[k]
        if v ~= nil then
            state[k] = v
            if k == "motorName" then
                state.motorName = tostring(v)
                if motorBox and motorBox.Parent then
                    motorBox.Text = state.motorName
                end
            elseif k == "privateServerCode" then
                state.privateServerCode = tostring(v)
                env.NtoyScriptPSCode = state.privateServerCode
                if psBox and psBox.Parent then
                    psBox.Text = state.privateServerCode
                end
            elseif k == "fakeName" then
                state.fakeName = tostring(v)
                if fakeNameBox and fakeNameBox.Parent then
                    fakeNameBox.Text = state.fakeName
                end
                if state.fakeNameEnabled and applyFakeUsername then
                    pcall(applyFakeUsername, true)
                end
            elseif controls[k] and type(controls[k].Set) == "function" then
                controls[k].Set(v)
            end
        end
    end
end

local function readConfigFileTable(path)
    if type(isfile) == "function" and type(readfile) == "function" then
        local okExists, exists = pcall(isfile, path)
        if okExists and exists then
            local okRead, raw = pcall(readfile, path)
            if okRead and type(raw) == "string" and raw ~= "" then
                local okDec, decoded = pcall(function()
                    return HttpService:JSONDecode(raw)
                end)
                if okDec and type(decoded) == "table" then
                    return decoded
                end
            end
        end
    end
    return nil
end

local loadConfig, deleteConfig
local function refreshConfigList()
    for _, ch in ipairs(cfgListScroll:GetChildren()) do
        if ch:IsA("TextButton") or ch:IsA("Frame") then
            ch:Destroy()
        end
    end
    ensureConfigFolder()
    if type(listfiles) ~= "function" then return end
    local okList, files = pcall(listfiles, CONFIG_DIR)
    if not okList or type(files) ~= "table" then return end

    for _, fullPath in ipairs(files) do
        local fileName = string.match(tostring(fullPath), "([^/\\]+)$") or ""
        local baseName = string.match(fileName, "^(.+)%.json$")
        if baseName and not string.match(baseName, "^_autosave_") then
            local row = Instance.new("Frame")
            row.Name = baseName
            row.Size = UDim2.new(1, 0, 0, 24)
            row.BackgroundTransparency = 1
            row.Parent = cfgListScroll

            local chip = Instance.new("TextButton")
            chip.Size = UDim2.new(1, -30, 1, 0)
            chip.Position = UDim2.new(0, 0, 0, 0)
            chip.BackgroundColor3 = THEME.CardInner
            chip.Text = "  " .. baseName
            chip.TextXAlignment = Enum.TextXAlignment.Left
            chip.TextColor3 = THEME.Text
            chip.Font = Enum.Font.GothamSemibold
            chip.TextSize = 11
            chip.TextTruncate = Enum.TextTruncate.AtEnd
            chip.Parent = row
            addCorner(chip, 5)
            addStroke(chip, THEME.Border, 1, 0.3)
            chip.MouseButton1Click:Connect(function()
                cfgNameBox.Text = baseName
                setCfgDropdownOpen(false)
                pcall(loadConfig, false, baseName)
            end)

            local delRowBtn = Instance.new("TextButton")
            delRowBtn.Size = UDim2.new(0, 26, 1, 0)
            delRowBtn.Position = UDim2.new(1, -26, 0, 0)
            delRowBtn.BackgroundColor3 = Color3.fromRGB(58, 28, 30)
            delRowBtn.Text = "X"
            delRowBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
            delRowBtn.Font = Enum.Font.GothamBold
            delRowBtn.TextSize = 11
            delRowBtn.Parent = row
            addCorner(delRowBtn, 5)
            addStroke(delRowBtn, Color3.fromRGB(248, 113, 113), 1, 0.35)
            delRowBtn.MouseButton1Click:Connect(function()
                if deleteConfig then
                    pcall(deleteConfig, baseName)
                end
            end)
        end
    end
    local curName = sanitizeConfigName(cfgNameBox and cfgNameBox.Text)
    cfgDropBtn.Text = string.format("Pilih Config Tersimpan (%s)   %s", curName, cfgDropdownOpen and "v" or ">")
end

cfgDropBtn.MouseButton1Click:Connect(function()
    if not cfgDropdownOpen then
        refreshConfigList()
    end
    setCfgDropdownOpen(not cfgDropdownOpen)
end)

local configInitialized = false
local lastAutosaveHash = ""

local function buildConfigSnapshotTable()
    local data = {
        _lastConfigName = sanitizeConfigName(cfgNameBox and cfgNameBox.Text),
    }
    for _, k in ipairs(CONFIG_KEYS) do
        data[k] = state[k]
    end
    return data
end

local function writeAutosaveNow()
    if not configInitialized then return end
    ensureConfigFolder()
    local data = buildConfigSnapshotTable()
    env.NtoyScriptSavedConfig = data
    local okJson, encoded = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if okJson and encoded ~= lastAutosaveHash then
        lastAutosaveHash = encoded
        if type(writefile) == "function" then
            pcall(writefile, AUTOSAVE_FILE, encoded)
        end
    end
end

local function saveConfig(customName)
    ensureConfigFolder()
    local cfgName = sanitizeConfigName(customName or (cfgNameBox and cfgNameBox.Text))
    if cfgNameBox and cfgNameBox.Parent then
        cfgNameBox.Text = cfgName
    end

    local data = buildConfigSnapshotTable()
    data._lastConfigName = cfgName
    env.NtoyScriptSavedConfig = data

    local okJson, encoded = pcall(function()
        return HttpService:JSONEncode(data)
    end)
    if okJson and type(writefile) == "function" then
        local targetPath = getConfigFilePath(cfgName)
        local okWrite = pcall(writefile, targetPath, encoded)
        lastAutosaveHash = encoded
        pcall(writefile, AUTOSAVE_FILE, encoded)
        if okWrite then
            refreshConfigList()
            setCfgDropdownOpen(cfgDropdownOpen)
            cfgStatusLbl.Text = "Status: Tersimpan ke " .. targetPath
            return true
        end
    end
    cfgStatusLbl.Text = "Status: Tersimpan di memori sesi (writefile tidak tersedia)"
    return true
end

loadConfig = function(silentIfMissing, customName)
    ensureConfigFolder()
    local cfgName = sanitizeConfigName(customName or (cfgNameBox and cfgNameBox.Text))
    local loaded = nil

    if silentIfMissing then
        loaded = readConfigFileTable(AUTOSAVE_FILE)
            or readConfigFileTable(getConfigFilePath(cfgName))
            or readConfigFileTable(LEGACY_CONFIG_FILE)
    else
        loaded = readConfigFileTable(getConfigFilePath(cfgName))
    end

    if not loaded and silentIfMissing and type(env.NtoyScriptSavedConfig) == "table" then
        loaded = env.NtoyScriptSavedConfig
    end

    if loaded then
        applyConfigTable(loaded)
        local restoredName = (silentIfMissing and type(loaded._lastConfigName) == "string" and loaded._lastConfigName ~= "")
            and sanitizeConfigName(loaded._lastConfigName)
            or cfgName
        if silentIfMissing and restoredName == "default" and type(listfiles) == "function" then
            local okList, files = pcall(listfiles, CONFIG_DIR)
            if okList and type(files) == "table" then
                for _, fullPath in ipairs(files) do
                    local fn = string.match(tostring(fullPath), "([^/\\]+)$") or ""
                    local bn = string.match(fn, "^(.+)%.json$")
                    if bn and not string.match(bn, "^_autosave_") then
                        local cand = readConfigFileTable(fullPath)
                        if cand then
                            local same = true
                            for _, k in ipairs(CONFIG_KEYS) do
                                if cand[k] ~= loaded[k] then
                                    same = false
                                    break
                                end
                            end
                            if same then
                                restoredName = bn
                                break
                            end
                        end
                    end
                end
            end
        end
        if cfgNameBox and cfgNameBox.Parent then
            cfgNameBox.Text = restoredName
        end
        setCfgDropdownOpen(false)
        cfgStatusLbl.Text = silentIfMissing
            and ("Status: Config terakhir (" .. restoredName .. ") dimuat!")
            or ("Status: Config '" .. cfgName .. "' berhasil dimuat!")
        if not silentIfMissing then
            configInitialized = true
            writeAutosaveNow()
        end
        return true
    elseif not silentIfMissing then
        cfgStatusLbl.Text = "Status: Config '" .. cfgName .. "' tidak ditemukan"
    end
    return false
end

local function resetConfigToDefault()
    ensureConfigFolder()
    applyConfigTable(DEFAULT_CONFIG)
    env.NtoyScriptSavedConfig = nil

    local cfgName = sanitizeConfigName(cfgNameBox and cfgNameBox.Text)
    local targetPath = getConfigFilePath(cfgName)
    local okJson, encoded = pcall(function()
        return HttpService:JSONEncode(DEFAULT_CONFIG)
    end)
    if okJson and type(writefile) == "function" then
        pcall(writefile, AUTOSAVE_FILE, encoded)
        if type(isfile) == "function" then
            local okEx, exists = pcall(isfile, targetPath)
            if okEx and exists then
                pcall(writefile, targetPath, encoded)
            end
        end
    end
    refreshConfigList()
    cfgStatusLbl.Text = "Status: Config direset ke default!"
end

deleteConfig = function(customName)
    ensureConfigFolder()
    local cfgName = sanitizeConfigName(customName or (cfgNameBox and cfgNameBox.Text))
    local targetPath = getConfigFilePath(cfgName)

    if type(isfile) == "function" then
        local okEx, exists = pcall(isfile, targetPath)
        if not okEx or not exists then
            cfgStatusLbl.Text = "Status: Config '" .. cfgName .. "' tidak ada"
            return false
        end
    end

    local deleted = false
    if type(delfile) == "function" then
        deleted = pcall(delfile, targetPath)
    end

    if deleted then
        if cfgNameBox and cfgNameBox.Parent and sanitizeConfigName(cfgNameBox.Text) == cfgName then
            cfgNameBox.Text = "default"
            writeAutosaveNow()
        end
        refreshConfigList()
        setCfgDropdownOpen(cfgDropdownOpen)
        cfgStatusLbl.Text = "Status: Config '" .. cfgName .. "' berhasil dihapus!"
        return true
    end

    cfgStatusLbl.Text = "Status: Executor tidak mendukung delfile"
    return false
end

saveCfgBtn.MouseButton1Click:Connect(function()
    pcall(saveConfig)
end)

loadCfgBtn.MouseButton1Click:Connect(function()
    pcall(loadConfig, false)
end)

delCfgBtn.MouseButton1Click:Connect(function()
    pcall(deleteConfig)
end)

resetCfgBtn.MouseButton1Click:Connect(function()
    pcall(resetConfigToDefault)
end)

refreshConfigList()

-- Autosave otomatis setiap perubahan settingan & saat keluar map agar saat masuk kembali langsung pakai yang terakhir
task.spawn(function()
    while state.running do
        task.wait(2.0)
        if configInitialized then
            pcall(writeAutosaveNow)
        end
    end
end)

track(Players.PlayerRemoving:Connect(function(plr)
    if plr == LocalPlayer then
        pcall(writeAutosaveNow)
    end
end))

local infoCard = createCard(settingsPage, 74, "Keybind RightShift Unload")
makeLabel(infoCard, {
    Text = "Shortcut: Tekan RightShift untuk sembunyikan/tampilkan UI",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 10),
})

local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(0, 140, 0, 30)
unloadBtn.Position = UDim2.new(0, 14, 0, 34)
unloadBtn.BackgroundColor3 = Color3.fromRGB(52, 26, 30)
unloadBtn.Text = "Unload NtoyScript"
unloadBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.TextSize = 12
unloadBtn.Parent = infoCard
addCorner(unloadBtn, 7)
addStroke(unloadBtn, Color3.fromRGB(248, 113, 113), 1, 0.4)

-- Quick Search Filtering
searchInput:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(searchInput.Text)
    for _, item in ipairs(searchableCards) do
        item.Card.Visible = (q == "" or string.find(item.Key, q, 1, true) ~= nil)
    end
end)

-- Window Control Actions
local clearFly
local function cleanup()
    state.running = false
    state.autoSpawn = false
    state.autoRideGo = false
    state.autoBarista = false
    state.autoCourier = false
    state.isBaristaWalking = false
    state.noclip = false
    state.fly = false
    state.antiAfk = false
    state.espPlayers = false
    if applyEspPlayers then
        pcall(applyEspPlayers, false)
    end
    state.fakeNameEnabled = false
    if applyFakeUsername then
        pcall(applyFakeUsername, false)
    end
    if applyAntiAfk then
        pcall(applyAntiAfk, false)
    end
    if clearFly then
        pcall(clearFly)
    end
    for _, conn in ipairs(connections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    if screenGui then
        screenGui:Destroy()
    end
end

unloadBtn.MouseButton1Click:Connect(cleanup)

makeWinBtn("X", -34, cleanup)
makeWinBtn("—", -66, function()
    state.minimized = not state.minimized
    window.Size = state.minimized and UDim2.new(0, 720, 0, 48) or UDim2.new(0, 720, 0, 470)
    sidebar.Visible = not state.minimized
    contentArea.Visible = not state.minimized
end)

track(UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        state.visible = not state.visible
        window.Visible = state.visible
    end
end))

-- Gameplay Loops (Movement, Noclip, Fly, FPS/Ping)
local flyBodyVel, flyBodyGyro
clearFly = function()
    if flyBodyVel then
        flyBodyVel:Destroy()
        flyBodyVel = nil
    end
    if flyBodyGyro then
        flyBodyGyro:Destroy()
        flyBodyGyro = nil
    end
end

local frameCount, lastFpsTick = 0, os.clock()
track(RunService.RenderStepped:Connect(function()
    if not state.running then
        return
    end
    frameCount = frameCount + 1
    local now = os.clock()
    if now - lastFpsTick >= 0.5 then
        local fps = math.floor(frameCount / (now - lastFpsTick) + 0.5)
        fpsLbl.Text = tostring(fps) .. " FPS"
        frameCount = 0
        lastFpsTick = now

        local okPing, pingVal = pcall(function()
            return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if okPing and pingVal then
            pingLbl.Text = tostring(pingVal) .. " MS"
        end
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        local targetWalkSpeed = state.autoBarista and state.baristaWalkSpeed or state.walkSpeed
        if hum.WalkSpeed ~= targetWalkSpeed then
            hum.WalkSpeed = targetWalkSpeed
        end
        if hum.JumpPower ~= state.jumpPower then
            hum.JumpPower = state.jumpPower
        end
    end

    -- Fly update (mendukung jalan kaki maupun saat naik motor)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local flyTarget = (hum and hum.SeatPart) or root
    if state.fly and flyTarget and Camera then
        if not flyBodyVel or flyBodyVel.Parent ~= flyTarget then
            clearFly()
            flyBodyVel = Instance.new("BodyVelocity")
            flyBodyVel.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            flyBodyVel.Parent = flyTarget

            flyBodyGyro = Instance.new("BodyGyro")
            flyBodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            flyBodyGyro.P = 9e4
            flyBodyGyro.Parent = flyTarget
        end

        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0, 1, 0) end

        flyBodyVel.Velocity = (move.Magnitude > 0 and move.Unit or Vector3.zero) * state.flySpeed
        flyBodyGyro.CFrame = Camera.CFrame
    else
        clearFly()
    end
end))

track(RunService.Stepped:Connect(function()
    if state.running and state.noclip and LocalPlayer.Character then
        local char = LocalPlayer.Character
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        if seat then
            local veh = seat:FindFirstAncestorOfClass("Model")
            while veh and veh.Parent and veh.Parent ~= workspace and veh.Parent:IsA("Model") do
                veh = veh.Parent
            end
            if veh then
                for _, part in ipairs(veh:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        local lname = string.lower(part.Name)
                        if state.fly or state.isAutoMoving or (not lname:find("wheel") and not lname:find("tire") and not lname:find("ban")) then
                            part.CanCollide = false
                        end
                    end
                end
            end
        end
        local missions = workspace:FindFirstChild("ActiveMissions")
        local passenger = missions and missions:FindFirstChild("RideGO_Passenger")
        if passenger then
            for _, part in ipairs(passenger:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end
end))

-- Auto Spawn Loop
task.spawn(function()
    while state.running do
        if state.autoSpawn then
            pcall(spawnMotor)
        end
        task.wait(state.spawnDelay)
    end
end)

-- RideGO Helpers & 7-Step Full Auto Loop
local taxiAssets = ReplicatedStorage:FindFirstChild("TaxiAssets")
local taxiEventsFolder = taxiAssets and taxiAssets:FindFirstChild("Events")
local taxiEvent = taxiEventsFolder and taxiEventsFolder:FindFirstChild("TaxiEvent")
local lastOrderToken = nil
local lastOnlineAt = 0
local lastSpawnAt = 0
local lastAcceptAt = 0
local lastJobAt = 0
local lastAckAt = 0
local lastMissionTarget = nil

local function fireButtonSignals(guiObj, includePress)
    if not guiObj or type(firesignal) ~= "function" then
        return false
    end
    local btn = guiObj:IsA("GuiButton") and guiObj or guiObj:FindFirstChildWhichIsA("GuiButton", true)
    if not btn then
        return false
    end
    if includePress then
        pcall(function() firesignal(btn.MouseButton1Down) end)
    end
    pcall(function() firesignal(btn.MouseButton1Click) end)
    pcall(function() firesignal(btn.Activated) end)
    if includePress then
        pcall(function() firesignal(btn.MouseButton1Up) end)
    end
    return true
end

local function clickGuiButton(btn)
    return fireButtonSignals(btn, false)
end

local function slideHorizontal(sliderFrame, handle)
    return fireButtonSignals(handle, true) or fireButtonSignals(sliderFrame, true)
end

local function isOnRideGoTeam()
    local team = LocalPlayer.Team
    return team ~= nil and string.find(string.lower(team.Name), "ridego") ~= nil
end

local function selectRideGoJob()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    local teamChanger = pGui and pGui:FindFirstChild("TeamChanger")
    local sections = teamChanger and teamChanger:FindFirstChild("Sections")
    local scroll = sections and sections:FindFirstChild("ScrollingFrame")
    local team6 = scroll and scroll:FindFirstChild("Team6")
    if team6 then
        clickGuiButton(team6)
        return true
    end
    return false
end

local function getRideGoApp()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    local phone = pGui and pGui:FindFirstChild("Phone")
    local mainFrame = phone and phone:FindFirstChild("MainFrame")
    local outline = mainFrame and mainFrame:FindFirstChild("PhoneOutline")
    local screen = outline and outline:FindFirstChild("Screen")
    local main = screen and screen:FindFirstChild("Main")
    local mainScreen = main and main:FindFirstChild("MainScreen")
    local apps = mainScreen and mainScreen:FindFirstChild("Apps")
    local rideGo = apps and apps:FindFirstChild("RideGO")
    return rideGo and rideGo:FindFirstChild("AppFrame")
end

local function dismissRideGoPopups(app)
    if not app then return false end
    local acted = false
    local intro = app:FindFirstChild("IntroOverlay")
    if intro and intro.Visible then
        if taxiEvent then
            pcall(function() taxiEvent:FireServer("DismissIntro") end)
        end
        local card = intro:FindFirstChild("Card")
        clickGuiButton((card and card:FindFirstChild("GotItBtn", true)) or intro:FindFirstChild("GotItBtn", true))
        acted = true
    end
    local rankUp = app:FindFirstChild("RankUpOverlay")
    if rankUp and rankUp.Visible then
        clickGuiButton(rankUp:FindFirstChild("ContinueButton", true))
        acted = true
    end
    local complete = app:FindFirstChild("CompleteOverlay")
    if complete and complete.Visible then
        if taxiEvent and (os.clock() - lastAckAt >= 0.8) then
            lastAckAt = os.clock()
            pcall(function() taxiEvent:FireServer("AckTripComplete") end)
        end
        clickGuiButton(complete:FindFirstChild("DoneButton", true))
        acted = true
    end
    return acted
end

local function ensureRideGoOnline(app)
    if not app then return false end
    local pagesFolder = app:FindFirstChild("PageContainer")
    local homePage = pagesFolder and pagesFolder:FindFirstChild("HomePage")
    local goSlider = homePage and homePage:FindFirstChild("GoSlider")
    local lbl = goSlider and goSlider:FindFirstChild("Label")
    local handle = goSlider and (goSlider:FindFirstChild("Handle") or goSlider:FindFirstChild("Knob"))
    local upTxt = lbl and string.upper(lbl.Text or "") or ""
    local isHandleLeft = (handle and handle:IsA("GuiObject") and goSlider.AbsoluteSize.X > 10
        and handle.AbsolutePosition.X < (goSlider.AbsolutePosition.X + goSlider.AbsoluteSize.X * 0.35))
    local needsOnline = (upTxt:find("SLIDE TO GO ONLINE", 1, true)
        or upTxt:find("GESER UNTUK ONLINE", 1, true)
        or isHandleLeft)
        and not upTxt:find("OFFLINE", 1, true)
    if goSlider and needsOnline then
        if os.clock() - lastOnlineAt >= 1.2 then
            lastOnlineAt = os.clock()
            if rideStatusLbl then
                rideStatusLbl.Text = "Status: 2. Slide to Go Online..."
            end
            if taxiEvent then
                pcall(function()
                    taxiEvent:FireServer("GoOnline")
                end)
            end
            slideHorizontal(goSlider, handle or goSlider)
        end
        return false
    end
    return true
end

local function isDriverSeat(seatObj)
    local n = string.lower(seatObj.Name)
    return n == "driveseat" or n:find("drive") ~= nil
end

local function isPassengerSeat(seatObj)
    local n = string.lower(seatObj.Name)
    return n == "seats" or n:find("passenger") ~= nil or n:find("penumpang") ~= nil
        or n:find("back") ~= nil or n:find("rear") ~= nil or n:find("bonceng") ~= nil
end

local function getVehicleRootModel(seat)
    local veh = seat and seat:FindFirstAncestorOfClass("Model")
    while veh and veh.Parent and veh.Parent ~= workspace and veh.Parent:IsA("Model") do
        veh = veh.Parent
    end
    return veh
end

local function isIgnoredWorldModel(inst)
    local cur = inst
    while cur and cur ~= workspace do
        local ln = string.lower(cur.Name)
        if ln == "vehicle_display_dealer" or ln == "activemissions" or ln == "modificationgarage"
            or ln:find("dealer") or ln:find("display") then
            return true
        end
        cur = cur.Parent
    end
    return false
end

local function getPassengerModel()
    local m = workspace:FindFirstChild("ActiveMissions")
    return m and m:FindFirstChild("RideGO_Passenger")
end

local function getActiveGuideTarget(missions)
    if not missions then return nil end
    local fallback = nil
    for _, child in ipairs(missions:GetChildren()) do
        if child.Name == "RideGO_GuideTarget" and child:IsA("BasePart") then
            local beam = child:FindFirstChildWhichIsA("Beam", true)
            if beam and beam.Enabled then
                return child
            end
            fallback = child
        end
    end
    return fallback or missions:FindFirstChild("RideGO_GuideTarget")
end

local function getTargetPos(targetPart)
    if not targetPart then return Vector3.zero end
    local char = LocalPlayer.Character
    local beam = targetPart:FindFirstChildWhichIsA("Beam", true)
    if beam then
        for _, att in ipairs({ beam.Attachment1, beam.Attachment0 }) do
            if att and att:IsA("Attachment") and (not char or not att:IsDescendantOf(char)) then
                return att.WorldPosition
            end
        end
    end
    local att = targetPart:FindFirstChild("RideGO_TargetAtt", true)
    if att and att:IsA("Attachment") then
        return att.WorldPosition
    end
    return targetPart.Position
end

local function buildGroundParams(vehicle, char)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    pcall(function()
        params.RespectCanCollide = true
    end)
    local exclude = {}
    if vehicle then table.insert(exclude, vehicle) end
    if char then table.insert(exclude, char) end
    local missions = workspace:FindFirstChild("ActiveMissions")
    if missions then table.insert(exclude, missions) end
    params.FilterDescendantsInstances = exclude
    return params
end

local function getFlatLookDir(fallbackCFrame)
    local cam = workspace.CurrentCamera or Camera
    if cam then
        local look = cam.CFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.05 then
            return flat.Unit
        end
    end
    if fallbackCFrame then
        local look = fallbackCFrame.LookVector
        local flat = Vector3.new(look.X, 0, look.Z)
        if flat.Magnitude > 0.05 then
            return flat.Unit
        end
    end
    return Vector3.new(0, 0, -1)
end

-- Raycast bertingkat dari bawah (+4 studs dulu) agar tidak tertipu atap/jembatan/part tembus
local function findGroundAt(pos, refY, groundParams, maxUp, maxDown)
    local upCap = maxUp or 4
    local heights = { math.min(4, upCap) }
    if upCap > 10 then
        table.insert(heights, 14)
    end
    if upCap > 20 then
        table.insert(heights, upCap)
    end
    local totalDown = maxDown or 30
    for _, up in ipairs(heights) do
        local origin = Vector3.new(pos.X, refY + up, pos.Z)
        local h = workspace:Raycast(origin, Vector3.new(0, -(up + totalDown), 0), groundParams)
        if h and h.Normal.Y >= 0.5 and h.Instance and (h.Instance:IsA("Terrain") or h.Instance.CanCollide) then
            return h
        end
    end
    return nil
end

local function resolveForwardDir(hum, seat, root)
    if seat and seat:IsA("VehicleSeat") then
        local vel = seat.AssemblyLinearVelocity
        local flatVel = Vector3.new(vel.X, 0, vel.Z)
        if not state.fly and flatVel.Magnitude > 4 and seat.Throttle > 0 then
            return flatVel.Unit, true
        end
        return getFlatLookDir(seat.CFrame), false
    elseif hum and root then
        local moveFlat = Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z)
        if moveFlat.Magnitude > 0.1 then
            return moveFlat.Unit, true
        end
        return getFlatLookDir(root.CFrame), false
    end
    return getFlatLookDir(nil), false
end

local function requestForwardStream(originPos, dirXZ)
    task.spawn(function()
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(originPos + dirXZ * 85)
            LocalPlayer:RequestStreamAroundAsync(originPos + dirXZ * 175)
            LocalPlayer:RequestStreamAroundAsync(originPos + dirXZ * 260)
        end)
    end)
end

local function findForwardGround(originPos, dirXZ, groundParams, minDist, maxDist, stepDist, maxUp, maxDown, wideAngles)
    local flatDir = Vector3.new(dirXZ.X, 0, dirXZ.Z)
    if flatDir.Magnitude < 0.05 then
        flatDir = getFlatLookDir(nil)
    else
        flatDir = flatDir.Unit
    end

    local dMin = minDist or 8
    local dMax = maxDist or 272
    local step = stepDist or 8
    local up = maxUp or 32
    local down = maxDown or 150

    for d = dMin, dMax, step do
        local h = findGroundAt(originPos + flatDir * d, originPos.Y, groundParams, up, down)
        if h then
            return h
        end
    end

    local angles = wideAngles and { -15, 15, -30, 30, -45, 45 } or { -15, 15, -30, 30 }
    for _, deg in ipairs(angles) do
        local angledDir = (CFrame.Angles(0, math.rad(deg), 0):VectorToWorldSpace(flatDir)).Unit
        for d = dMin, dMax, step do
            local h = findGroundAt(originPos + angledDir * d, originPos.Y, groundParams, up, down)
            if h then
                return h
            end
        end
    end

    return nil
end

local function measureSeatClearance(vehicle, seat)
    if not vehicle or not seat then
        return 3.2
    end
    local minLocalY = 0
    for _, p in ipairs(vehicle:GetDescendants()) do
        if p:IsA("BasePart") and p.Size.Magnitude > 0.2 and (p.Transparency < 1 or p == seat) then
            local localPos = seat.CFrame:PointToObjectSpace(p.Position)
            local bottomY = localPos.Y - (p.Size.Y * 0.5)
            if bottomY < minLocalY then
                minLocalY = bottomY
            end
        end
    end
    return math.clamp(-minLocalY + 0.28, 2.4, 5.5)
end

local function zeroModelPhysics(vehicle, char)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
    end
    if vehicle then
        for _, p in ipairs(vehicle:GetDescendants()) do
            if p:IsA("BasePart") then
                p.AssemblyLinearVelocity = Vector3.zero
                p.AssemblyAngularVelocity = Vector3.zero
            end
        end
    end
end

local function teleportVehicleToSeatPos(vehicle, seat, char, targetSeatPos, lookDirXZ)
    local curPivot = vehicle:GetPivot()
    local seatToPivotLocal = seat.CFrame:ToObjectSpace(curPivot)
    local yaw
    if lookDirXZ and Vector3.new(lookDirXZ.X, 0, lookDirXZ.Z).Magnitude > 0.05 then
        local flatLook = Vector3.new(lookDirXZ.X, 0, lookDirXZ.Z).Unit
        local lookCF = CFrame.lookAt(Vector3.zero, flatLook)
        local _, targetYaw, _ = lookCF:ToEulerAnglesYXZ()
        yaw = targetYaw
    else
        local _, curYaw, _ = seat.CFrame:ToEulerAnglesYXZ()
        yaw = curYaw
    end

    local newSeatCF = CFrame.new(targetSeatPos) * CFrame.Angles(0, yaw, 0)
    vehicle:PivotTo(newSeatCF * seatToPivotLocal)

    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root and (not hum or hum.SeatPart ~= seat) then
        root.CFrame = seat.CFrame + Vector3.new(0, 1.2, 0)
    end
    zeroModelPhysics(vehicle, char)

    if hum and hum.SeatPart ~= seat then
        pcall(function()
            seat:Sit(hum)
        end)
    end
end

local function tryBridgeAcrossGap(hum, seat, vehicle, char, dirXZ, groundParams, underHit)
    if not seat or not vehicle or not seat.Parent then return false end
    local savedAnchor = seat.Anchored
    seat.Anchored = true
    zeroModelPhysics(vehicle, char)

    if rideStatusLbl then
        rideStatusLbl.Text = underHit
            and "Status: Depan kosong! Mencari alas di seberang..."
            or "Status: Bawah/depan kosong! Mencari alas depan..."
    end

    local bridgeHit = nil
    local deadline = os.clock() + (underHit and 1.2 or 0.7)
    while state.running and os.clock() < deadline do
        if underHit and seat.Throttle < 0 then
            break
        end
        local scanDir = underHit and dirXZ or resolveForwardDir(hum, seat, nil)
        requestForwardStream(seat.Position, scanDir)
        bridgeHit = findForwardGround(seat.Position, scanDir, groundParams, underHit and 14 or 8, 280, 8, 32, 150, true)
        if bridgeHit then
            break
        end
        task.wait(0.15)
    end

    if bridgeHit then
        local clearance = measureSeatClearance(vehicle, seat)
        local targetSeatPos = Vector3.new(bridgeHit.Position.X, bridgeHit.Position.Y + clearance + 0.5, bridgeHit.Position.Z)
        teleportVehicleToSeatPos(vehicle, seat, char, targetSeatPos)
        if rideStatusLbl then
            local dist = math.floor((bridgeHit.Position - seat.Position).Magnitude)
            rideStatusLbl.Text = "Status: Teleport ke alas depan (" .. dist .. " studs)"
        end
        task.wait(0.18)
        seat.Anchored = savedAnchor
        return true
    else
        if underHit then
            local clearance = measureSeatClearance(vehicle, seat)
            local safeBack = seat.Position - dirXZ * 4
            local targetSeatPos = Vector3.new(safeBack.X, underHit.Position.Y + clearance + 0.3, safeBack.Z)
            teleportVehicleToSeatPos(vehicle, seat, char, targetSeatPos)
        end
        if rideStatusLbl then
            rideStatusLbl.Text = "Status: Alas depan belum termuat, arahkan kamera/motor"
        end
        seat.Anchored = savedAnchor
        return false
    end
end

local function tryTeleportFootToAheadGround(char, hum, root, dirXZ, groundParams, showSearchingStatus)
    if not char or not root or not root.Parent then return false end
    if showSearchingStatus and rideStatusLbl then
        rideStatusLbl.Text = "Status: Bawah kosong! Mencari alas depan..."
    end

    local bridgeHit = nil
    local deadline = os.clock() + (showSearchingStatus and 0.55 or 0.15)
    while state.running and os.clock() < deadline do
        local scanDir = showSearchingStatus and resolveForwardDir(hum, nil, root) or dirXZ
        requestForwardStream(root.Position, scanDir)
        bridgeHit = findForwardGround(root.Position, scanDir, groundParams, 6, 272, 8, 32, 150, true)
        if bridgeHit then
            break
        end
        task.wait(0.12)
    end

    if bridgeHit then
        local dist = math.floor((bridgeHit.Position - root.Position).Magnitude)
        local targetPos = Vector3.new(bridgeHit.Position.X, bridgeHit.Position.Y + 3.5, bridgeHit.Position.Z)
        local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(targetPos) * CFrame.Angles(0, yaw, 0)
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        if hum then
            hum.PlatformStand = false
        end
        if rideStatusLbl then
            rideStatusLbl.Text = "Status: Teleport ke alas depan (" .. dist .. " studs)"
        end
        return true
    end
    return false
end

-- Anti-Jurang / Anti-Void Manual (saat nyetir manual atau jalan kaki di luar Auto RideGO)
task.spawn(function()
    local bridging = false
    while state.running do
        if state.autoBridge and not state.isAutoMoving and not bridging then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local seat = hum and hum.SeatPart

            if seat and seat:IsA("VehicleSeat") and not isPassengerSeat(seat) then
                local vehicle = getVehicleRootModel(seat)
                if vehicle then
                    local dirXZ, isMoving = resolveForwardDir(hum, seat, nil)
                    local gp = buildGroundParams(vehicle, char)
                    local underHit = findGroundAt(seat.Position, seat.Position.Y, gp, 4, 22)

                    if not underHit then
                        bridging = true
                        local okCall, didTp = pcall(tryBridgeAcrossGap, hum, seat, vehicle, char, dirXZ, gp, nil)
                        task.wait((okCall and didTp) and 0.5 or 0.2)
                        bridging = false
                    elseif isMoving then
                        local aheadHit = findGroundAt(seat.Position + dirXZ * 14, seat.Position.Y, gp, 6, 30)
                        if not aheadHit then
                            bridging = true
                            pcall(tryBridgeAcrossGap, hum, seat, vehicle, char, dirXZ, gp, underHit)
                            task.wait(0.6)
                            bridging = false
                        end
                    end
                end
            elseif hum and root and not seat then
                local gp = buildGroundParams(nil, char)
                local dirXZ, isMoving = resolveForwardDir(hum, nil, root)
                local isGrounded = (not state.fly) and (hum.FloorMaterial ~= Enum.Material.Air)
                local underHit = isGrounded or findGroundAt(root.Position, root.Position.Y, gp, 4, 18)

                if not underHit then
                    bridging = true
                    local okCall, didTp = pcall(tryTeleportFootToAheadGround, char, hum, root, dirXZ, gp, true)
                    task.wait((okCall and didTp) and 0.45 or 0.2)
                    bridging = false
                elseif isMoving then
                    local aheadHit = findGroundAt(root.Position + dirXZ * 8, root.Position.Y, gp, 4, 18)
                    if not aheadHit then
                        bridging = true
                        local okCall, didTp = pcall(tryTeleportFootToAheadGround, char, hum, root, dirXZ, gp, false)
                        task.wait((okCall and didTp) and 0.5 or 0.2)
                        bridging = false
                    end
                end
            end
        end
        task.wait(0.05)
    end
end)

-- Step 3 helper: Cari & naiki seat pertama (DriveSeat / driver VehicleSeat)
local function pickBestDriverSeatInModel(vehicle)
    local pivotCF = vehicle:GetPivot()
    local forward = pivotCF.LookVector
    local bestDrive, bestDriveScore = nil, -1e9
    local bestOther, bestOtherScore = nil, -1e9

    for _, obj in ipairs(vehicle:GetDescendants()) do
        if obj:IsA("VehicleSeat") then
            if obj.Occupant then
                return nil
            end
            local forwardScore = (obj.Position - pivotCF.Position):Dot(forward)
            if isDriverSeat(obj) then
                if forwardScore > bestDriveScore then
                    bestDriveScore = forwardScore
                    bestDrive = obj
                end
            elseif not isPassengerSeat(obj) and obj.MaxSpeed > 0 then
                if forwardScore > bestOtherScore then
                    bestOtherScore = forwardScore
                    bestOther = obj
                end
            end
        end
    end

    return bestDrive or bestOther
end

local function findNearestDriverSeat(maxDist)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil, nil end

    local bestSeat, bestVehicle, bestScore = nil, nil, (maxDist or 55)
    local seenModels = {}

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("VehicleSeat") and not obj.Occupant and not isIgnoredWorldModel(obj) then
            local veh = getVehicleRootModel(obj)
            if veh and not seenModels[veh] then
                seenModels[veh] = true
                local seat = pickBestDriverSeatInModel(veh)
                if seat then
                    local d = (seat.Position - root.Position).Magnitude
                    if d <= (maxDist or 55) then
                        local score = d
                        if string.find(string.lower(veh.Name), string.lower(LocalPlayer.Name), 1, true) then
                            score = score - 15
                        end
                        if score < bestScore then
                            bestScore = score
                            bestSeat = seat
                            bestVehicle = veh
                        end
                    end
                end
            end
        end
    end
    return bestSeat, bestVehicle
end

local function ensureSeatedDriverSeat(shouldContinueFn)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then
        return nil, nil
    end

    -- Jika duduk di jok penumpang / bukan driver seat, turun dulu agar tidak salah kursi
    if hum.SeatPart then
        local curSeat = hum.SeatPart
        if curSeat:IsA("VehicleSeat") and not isPassengerSeat(curSeat) then
            local veh = getVehicleRootModel(curSeat)
            if veh and not isIgnoredWorldModel(veh) then
                return curSeat, veh
            end
        end
        hum.Sit = false
        task.wait(0.25)
        root.CFrame = root.CFrame + Vector3.new(0, 2.5, 0)
        root.AssemblyLinearVelocity = Vector3.zero
    end

    -- Pastikan karakter berpijak di alas sebelum spawn/naik motor
    local gp = buildGroundParams(nil, char)
    if hum.FloorMaterial == Enum.Material.Air and not findGroundAt(root.Position, root.Position.Y, gp, 4, 22) then
        tryTeleportFootToAheadGround(char, hum, root, resolveForwardDir(hum, nil, root), gp, true)
    end

    local seat, veh = findNearestDriverSeat(45)
    if not seat and (os.clock() - lastSpawnAt >= 2.5) then
        lastSpawnAt = os.clock()
        if rideStatusLbl then
            rideStatusLbl.Text = "Status: 3. Spawn motor (" .. state.motorName .. ")..."
        end
        pcall(spawnMotor)
        local waitEnd = os.clock() + 2.5
        while state.running and (not shouldContinueFn or shouldContinueFn()) and os.clock() < waitEnd do
            task.wait(0.2)
            seat, veh = findNearestDriverSeat(60)
            if seat then
                break
            end
        end
    end

    if seat and not hum.SeatPart then
        if rideStatusLbl then
            rideStatusLbl.Text = "Status: 3. Naik ke seat pertama (pengemudi)..."
        end
        for _ = 1, 2 do
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            root.CFrame = seat.CFrame + Vector3.new(0, 1.2, 0)
            pcall(function()
                seat:Sit(hum)
            end)
            task.wait(0.25)
            if hum.SeatPart == seat then
                return seat, veh
            elseif hum.SeatPart then
                -- Jika sempat tersangkut di jok belakang, lepas dan coba tepat di DriveSeat
                hum.Sit = false
                task.wait(0.2)
            end
        end
    end

    if hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") and not isPassengerSeat(hum.SeatPart) then
        return hum.SeatPart, getVehicleRootModel(hum.SeatPart)
    end
    return nil, nil
end

-- Step 5 & 6 helper: Deteksi fase Pickup vs Dropoff (hindari false-match header statis "DROP-OFF" & penumpang lama)
local function isPassengerInVehicleSeat2(vehicle, driverSeat)
    if not vehicle then return false end
    local myHum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    for _, desc in ipairs(vehicle:GetDescendants()) do
        if (desc:IsA("Seat") or desc:IsA("VehicleSeat")) and desc ~= driverSeat and desc.Occupant ~= nil and desc.Occupant ~= myHum then
            return true
        end
    end
    return false
end

local function getMissionPhase(app, guideTarget, seat)
    local vehicle = seat and getVehicleRootModel(seat)
    local seatedPass = isPassengerInVehicleSeat2(vehicle, seat)
    if seatedPass then
        return "dropoff"
    end

    if app then
        local sawDroppingOff = false
        for _, inst in ipairs(app:GetDescendants()) do
            if inst:IsA("TextLabel") and inst.Visible and type(inst.Text) == "string" then
                local lt = string.lower(inst.Text)
                if lt:find("picking up", 1, true) or lt:find("menjemput", 1, true)
                    or lt:find("jemput ", 1, true) or lt:find("to passenger", 1, true)
                    or lt:find("ke penumpang", 1, true) then
                    return "pickup"
                elseif lt:find("dropping off", 1, true) or lt:find("mengantar", 1, true)
                    or lt:find("menurunkan", 1, true) or lt:find("antar ", 1, true)
                    or lt:find("turunkan", 1, true) or lt:find("to destination", 1, true)
                    or lt:find("ke tujuan", 1, true) or lt:find("menuju tujuan", 1, true) then
                    sawDroppingOff = true
                end
            end
        end
        if sawDroppingOff then
            local passenger = getPassengerModel()
            local pPart = passenger and (passenger.PrimaryPart or passenger:FindFirstChildWhichIsA("BasePart"))
            if not passenger or (pPart and seat and (pPart.Position - seat.Position).Magnitude <= 18) then
                return "dropoff"
            end
        end
    end

    return guideTarget and "pickup" or "idle"
end

local function teleportVehicleSafeToXZ(seat, vehicle, char, destPos, facePos, groundParams, seatClearance)
    if not seat or not vehicle or not seat.Parent then return false end
    seat.Anchored = true
    zeroModelPhysics(vehicle, char)

    for _ = 1, 3 do
        local streamDone = false
        task.spawn(function()
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(destPos)
            end)
            streamDone = true
        end)
        local streamDeadline = os.clock() + 0.5
        while state.running and not streamDone and os.clock() < streamDeadline do
            task.wait(0.05)
        end
        local hit = findGroundAt(destPos, destPos.Y, groundParams, 35, 140)
        if hit then
            local lookDir = facePos and Vector3.new(facePos.X - destPos.X, 0, facePos.Z - destPos.Z) or nil
            local landY = hit.Position.Y + seatClearance + 0.25
            teleportVehicleToSeatPos(vehicle, seat, char, Vector3.new(destPos.X, landY, destPos.Z), lookDir)
            zeroModelPhysics(vehicle, char)
            return true
        end
        task.wait(0.2)
    end

    local lookDir = facePos and Vector3.new(facePos.X - destPos.X, 0, facePos.Z - destPos.Z) or nil
    teleportVehicleToSeatPos(vehicle, seat, char, Vector3.new(destPos.X, destPos.Y + seatClearance + 1.0, destPos.Z), lookDir)
    zeroModelPhysics(vehicle, char)
    return false
end

local TELEPORT_PROGRESS = 0.50

local function findSafeRouteGroundForDropoff(originPos, targetPos, groundParams, maxScanDist)
    local flatDiff = Vector3.new(targetPos.X - originPos.X, 0, targetPos.Z - originPos.Z)
    local remainDist = flatDiff.Magnitude
    local dirXZ = (remainDist > 0.1) and flatDiff.Unit or Vector3.new(0, 0, -1)
    local refY = originPos.Y

    local directHit = findGroundAt(originPos, refY, groundParams, 35, 160)
    if directHit then
        return directHit
    end

    local scanCap = math.min(remainDist, maxScanDist or 800)
    if scanCap >= 8 then
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(originPos + dirXZ * math.min(150, scanCap))
            if scanCap > 250 then
                LocalPlayer:RequestStreamAroundAsync(originPos + dirXZ * math.min(400, scanCap))
            end
        end)
        local fwdHit = findForwardGround(originPos, dirXZ, groundParams, 8, math.min(scanCap, 450), 10, 45, 180, true)
        if fwdHit then
            return fwdHit
        end
        if scanCap > 450 then
            fwdHit = findForwardGround(originPos, dirXZ, groundParams, 455, scanCap, 16, 45, 180, true)
            if fwdHit then
                return fwdHit
            end
        end
    end

    -- Jika di depan masih kosong, cek mundur sedikit di sepanjang rute
    local backHit = findForwardGround(originPos, -dirXZ, groundParams, 10, 240, 12, 45, 180, true)
    if backHit then
        return backHit
    end

    return findGroundAt(targetPos, targetPos.Y, groundParams, 35, 160)
end

local dropoffTrack = {
    key = nil,
    startPos = nil,
    totalDistance = 0,
    teleportDone = false,
    pauseDone = false,
}

-- Step 5, 6, 7: Pickup (TP 40 studs sebelum pickup -> jalan pelan -> anchor) & Dropoff (20% -> TP sisa 1000 studs -> lanjut jalan)
local function driveToTargetGroundSafe(guideTarget, phase)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local vehicle = seat and getVehicleRootModel(seat)
    if not seat or not seat:IsA("VehicleSeat") or isPassengerSeat(seat) or not vehicle or not guideTarget or not guideTarget.Parent then
        return "no_vehicle"
    end

    local savedCollide = {}
    local savedWorldCollide = {}
    local function setModelNoclip(model, enabled)
        if not model then return end
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then
                if enabled then
                    if savedCollide[p] == nil then
                        savedCollide[p] = p.CanCollide
                    end
                    p.CanCollide = false
                elseif savedCollide[p] ~= nil then
                    p.CanCollide = savedCollide[p]
                end
            end
        end
    end

    local function noclipPickupObstaclesAhead(originPos, dir)
        if phase ~= "pickup" then return end
        for _, yOff in ipairs({ 0.5, 2.5, 4.5 }) do
            local rayOrigin = originPos + Vector3.new(0, yOff, 0)
            local hit = workspace:Raycast(rayOrigin, dir * 14, groundParams)
            if hit and hit.Instance and hit.Instance:IsA("BasePart") and hit.Instance.CanCollide then
                -- Abaikan permukaan jalan datar (Normal.Y >= 0.65); tembuskan spanduk, tiang, pagar, rintangan di depan
                if hit.Normal.Y < 0.65 and not hit.Instance:IsA("Terrain") then
                    if savedWorldCollide[hit.Instance] == nil then
                        savedWorldCollide[hit.Instance] = hit.Instance.CanCollide
                    end
                    hit.Instance.CanCollide = false
                end
            end
        end
    end

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Velocity = Vector3.zero
    bv.Parent = seat

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.P = 9e4
    bg.CFrame = seat.CFrame
    bg.Parent = seat

    local groundParams = buildGroundParams(vehicle, char)
    local seatClearance = measureSeatClearance(vehicle, seat)
    local initialTargetPos = getTargetPos(guideTarget)
    local stopDist = (phase == "dropoff") and 2.5 or 4.0
    local startHoriz = Vector3.new(initialTargetPos.X - seat.Position.X, 0, initialTargetPos.Z - seat.Position.Z).Magnitude
    print(string.format("[NtoyScript RideGO] Start phase=%s dist=%.1f target=(%.1f,%.1f,%.1f) seat=(%.1f,%.1f,%.1f)",
        phase, startHoriz, initialTargetPos.X, initialTargetPos.Y, initialTargetPos.Z, seat.Position.X, seat.Position.Y, seat.Position.Z))

    state.isAutoMoving = true
    local stepConn = RunService.Stepped:Connect(function()
        setModelNoclip(vehicle, true)
        setModelNoclip(char, true)
        setModelNoclip(getPassengerModel(), true)
    end)

    local reason = "arrived"
    local lastStreamAt = 0
    local lastLogAt = os.clock()
    local savedSeatAnchor = false
    seat.Anchored = false

    -- Flowchart Pickup: langsung teleport ke 40 studs sebelum titik pickup, lalu jalan pelan ke penumpang
    if phase == "pickup" and startHoriz > 45 then
        local dirToPickup = Vector3.new(initialTargetPos.X - seat.Position.X, 0, initialTargetPos.Z - seat.Position.Z).Unit
        local prePickupPos = Vector3.new(
            initialTargetPos.X - dirToPickup.X * 40,
            initialTargetPos.Y,
            initialTargetPos.Z - dirToPickup.Z * 40
        )
        if rideStatusLbl then
            rideStatusLbl.Text = "Status: Teleport ke 40 studs sebelum Pickup..."
        end
        teleportVehicleSafeToXZ(seat, vehicle, char, prePickupPos, initialTargetPos, groundParams, seatClearance)
        task.wait(0.25)
        seat.Anchored = savedSeatAnchor
    end

    local dropoffStartDist = startHoriz
    if phase == "dropoff" then
        local targetKey = string.format("%d_%d", math.floor(initialTargetPos.X / 15), math.floor(initialTargetPos.Z / 15))
        if dropoffTrack.key ~= targetKey or not dropoffTrack.startPos then
            dropoffTrack.key = targetKey
            dropoffTrack.startPos = seat.Position
            dropoffTrack.totalDistance = startHoriz
            dropoffTrack.teleportDone = true
            dropoffTrack.pauseDone = true
        end
        dropoffStartDist = dropoffTrack.totalDistance
    else
        dropoffTrack.key = nil
        dropoffTrack.startPos = nil
        dropoffTrack.totalDistance = 0
        dropoffTrack.teleportDone = false
        dropoffTrack.pauseDone = false
    end

    local lastProgressDist = Vector3.new(initialTargetPos.X - seat.Position.X, 0, initialTargetPos.Z - seat.Position.Z).Magnitude
    local lastProgressAt = os.clock()
    local glideActive = false
    local curMoveSpeed = math.clamp(Vector3.new(seat.AssemblyLinearVelocity.X, 0, seat.AssemblyLinearVelocity.Z).Magnitude, 8, state.rideSpeed)
    if phase == "dropoff" then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum.PlatformStand = false
        end)
    end

    while state.running and state.autoRideGo and guideTarget.Parent do
        if not hum or hum.Health <= 0 or not seat or not seat.Parent then
            reason = "unseated"
            break
        end
        if hum.SeatPart ~= seat then
            bv.Velocity = Vector3.zero
            zeroModelPhysics(vehicle, char)
            seat.Anchored = true
            local recovered = false
            local recoverEnd = os.clock() + 0.8
            while state.running and state.autoRideGo and guideTarget.Parent and hum.Health > 0 and seat.Parent and os.clock() < recoverEnd do
                if hum.SeatPart == seat then
                    recovered = true
                    break
                end
                if hum.SeatPart and hum.SeatPart ~= seat then
                    hum.Sit = false
                    task.wait(0.05)
                end
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.CFrame = seat.CFrame + Vector3.new(0, 1.2, 0)
                end
                pcall(function() seat:Sit(hum) end)
                task.wait(0.08)
            end
            seat.Anchored = savedSeatAnchor
            if not recovered and hum.SeatPart ~= seat then
                reason = "unseated"
                break
            end
            lastProgressAt = os.clock()
        end

        setModelNoclip(vehicle, true)
        setModelNoclip(char, true)
        setModelNoclip(getPassengerModel(), true)
        local dt = math.clamp(RunService.Heartbeat:Wait(), 0.005, 0.05)

        local targetPos = getTargetPos(guideTarget)
        if phase == "pickup" and (targetPos - initialTargetPos).Magnitude > 25 then
            reason = "phase_changed"
            break
        end

        local horizDiff = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z)
        local horizDist = horizDiff.Magnitude
        if horizDist <= stopDist then
            reason = "arrived"
            break
        end

        local dirXZ = (horizDist > 0.1) and horizDiff.Unit or Vector3.new(0, 0, -1)

        -- Dropoff: setelah teleport 30% (sisa <= 70% dari total jarak dropoff), berhenti aman dulu lalu lanjut ke titik dropoff
        if phase == "dropoff" and not dropoffTrack.pauseDone and horizDist <= (dropoffStartDist * (1 - TELEPORT_PROGRESS) + 5)
         and horizDist > stopDist then
            dropoffTrack.pauseDone = true
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
                hum.PlatformStand = false
            end)
            seat.Throttle = 0
            seat.Steer = 0
            for _ = 1, 6 do
                bv.Velocity = bv.Velocity * 0.5
                RunService.Heartbeat:Wait()
            end
            bv.Velocity = Vector3.zero
            zeroModelPhysics(vehicle, char)

            local pauseHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 12, 40)
            if not pauseHit then
                pauseHit = findSafeRouteGroundForDropoff(seat.Position, targetPos, groundParams, 600)
            end
            if pauseHit then
                local safeY = pauseHit.Position.Y + seatClearance + 0.45
                local pausePos = Vector3.new(pauseHit.Position.X, safeY, pauseHit.Position.Z)
                local lookAfterPause = Vector3.new(targetPos.X - pausePos.X, 0, targetPos.Z - pausePos.Z)
                teleportVehicleToSeatPos(vehicle, seat, char, pausePos, (lookAfterPause.Magnitude > 0.1) and lookAfterPause.Unit or dirXZ)
                zeroModelPhysics(vehicle, char)
            end

            seat.Anchored = true
            local pauseEnd = os.clock() + 10
            while state.running and state.autoRideGo and guideTarget.Parent and os.clock() < pauseEnd do
                if rideStatusLbl then
                    local remainSec = math.max(1, math.ceil(pauseEnd - os.clock()))
                    rideStatusLbl.Text = string.format("Status: Berhenti aman di %d studs (%ds) sebelum Dropoff...", math.floor(horizDist), remainSec)
                end
                seat.Throttle = 0
                seat.Steer = 0
                bv.Velocity = Vector3.zero
                zeroModelPhysics(vehicle, char)
                if hum and hum.SeatPart ~= seat then
                    pcall(function() seat:Sit(hum) end)
                end
                task.wait(0.2)
            end
            zeroModelPhysics(vehicle, char)
            seat.Anchored = savedSeatAnchor
            for _ = 1, 3 do
                bv.Velocity = Vector3.zero
                zeroModelPhysics(vehicle, char)
                RunService.Heartbeat:Wait()
            end
            pcall(function()
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            end)
            lastProgressDist = horizDist
            lastProgressAt = os.clock()
        end

        bg.CFrame = CFrame.lookAt(seat.Position, seat.Position + dirXZ)

        -- Profil kecepatan: perlambat secara halus bertahap dari 90 studs agar tidak kena impact damage
        local targetSpeed = state.rideSpeed
        if horizDist <= 16 then
            targetSpeed = math.clamp(horizDist * 1.1, 6, 12)
        elseif horizDist <= 30 then
            targetSpeed = math.min(targetSpeed, 20)
        elseif horizDist <= 60 then
            targetSpeed = math.min(targetSpeed, 40)
        elseif horizDist <= 90 then
            targetSpeed = math.min(targetSpeed, 60)
        end
        local maxDeltaSpd = 95 * dt
        if curMoveSpeed > targetSpeed then
            curMoveSpeed = math.max(targetSpeed, curMoveSpeed - maxDeltaSpd)
        else
            curMoveSpeed = math.min(targetSpeed, curMoveSpeed + maxDeltaSpd)
        end
        local moveSpeed = (phase == "dropoff") and curMoveSpeed or targetSpeed

        if rideStatusLbl then
            if phase == "dropoff" then
                local pct = (dropoffStartDist > 0.1) and math.clamp(math.floor(((dropoffStartDist - horizDist) / dropoffStartDist) * 100), 0, 100) or 100
                rideStatusLbl.Text = string.format("Status: 6. Dropoff %d%% (%d studs)", pct, math.floor(horizDist))
            else
                rideStatusLbl.Text = string.format("Status: 5. Jemput (%d studs | %d sp)", math.floor(horizDist), math.floor(moveSpeed))
            end
        end

        if os.clock() - lastLogAt >= 2.0 then
            lastLogAt = os.clock()
            local pass = getPassengerModel()
            local pPart = pass and (pass.PrimaryPart or pass:FindFirstChildWhichIsA("BasePart"))
            local pDist = pPart and Vector3.new(pPart.Position.X - seat.Position.X, 0, pPart.Position.Z - seat.Position.Z).Magnitude or -1
            print(string.format("[NtoyScript RideGO] Move phase=%s dist=%.1f passDist=%.1f spd=%.1f", phase, horizDist, pDist, moveSpeed))
        end

        if horizDist > 20 and (os.clock() - lastStreamAt >= 0.35) then
            lastStreamAt = os.clock()
            requestForwardStream(seat.Position, dirXZ)
        end

        if phase == "dropoff" then
            seat.Anchored = false
            local underHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 6, 30)
            local aheadGround = findGroundAt(seat.Position + dirXZ * 20, seat.Position.Y, groundParams, 18, 40)
            if not underHit or (horizDist > 65 and not aheadGround) then
                -- Bawah berlubang/kosong: tanpa berhenti, langsung cari alas yang tidak bolong (agak ke dalam, tidak di pinggir)
                local landHit = nil
                local maxScan = math.min(horizDist, 4000)
                if maxScan >= 10 then
                    landHit = findForwardGround(seat.Position, dirXZ, groundParams, 10, maxScan, 10, 45, 180, true)
                end
                if landHit then
                    -- Geser agak ke dalam (+12 atau +6 studs) supaya tidak mendarat tepat di pinggir lubang
                    local innerHit = findGroundAt(landHit.Position + dirXZ * 12, landHit.Position.Y, groundParams, 18, 40)
                        or findGroundAt(landHit.Position + dirXZ * 6, landHit.Position.Y, groundParams, 18, 40)
                    if innerHit then
                        landHit = innerHit
                    end
                    local tpY = landHit.Position.Y + seatClearance + 0.25
                    teleportVehicleToSeatPos(vehicle, seat, char, Vector3.new(landHit.Position.X, tpY, landHit.Position.Z), dirXZ)
                    bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, 0, dirXZ.Z * moveSpeed)
                else
                    bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, 0, dirXZ.Z * moveSpeed)
                end
            else
                local groundY = aheadGround and math.max(underHit.Position.Y, aheadGround.Position.Y) or underHit.Position.Y
                local desiredY = groundY + seatClearance
                local vy = math.clamp((desiredY - seat.Position.Y) * 6, -22, 22)
                bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, vy, dirXZ.Z * moveSpeed)
            end
        else
            -- Step 7: Deteksi bawah kosong atau depan kosong -> teleport langsung ke alas berikutnya (jangan terbang di atas void)
            local underHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 4, 24)
            local aheadDist = math.clamp(moveSpeed * 0.22, 1, 10000)
            local needAheadCheck = (horizDist > aheadDist + 6)
            local aheadUp = (phase == "dropoff") and 18 or 6
            local aheadDown = (phase == "dropoff") and 40 or 30
            local aheadHit = needAheadCheck and findGroundAt(seat.Position + dirXZ * aheadDist, seat.Position.Y, groundParams, aheadUp, aheadDown) or underHit

            if not underHit or (needAheadCheck and not aheadHit) then
                bv.Velocity = Vector3.zero
                zeroModelPhysics(vehicle, char)
                local wasVoid = (not underHit)
                if wasVoid then
                    seat.Anchored = true
                end

                requestForwardStream(seat.Position, dirXZ)
                local scanMin = wasVoid and 6 or (aheadDist + 2)
                local maxScan = math.min(horizDist, 280)
                local bridgeHit = nil
                if maxScan >= scanMin then
                    bridgeHit = findForwardGround(seat.Position, dirXZ, groundParams, scanMin, maxScan, 8, 35, 150, true)
                end

                if not bridgeHit and horizDist > 280 then
                    bridgeHit = findForwardGround(seat.Position, dirXZ, groundParams, 288, math.min(horizDist, 450), 12, 40, 180, true)
                end

                if not bridgeHit and horizDist <= 16 then
                    bridgeHit = findGroundAt(targetPos, targetPos.Y, groundParams, 8, 60)
                end

                if bridgeHit then
                    local tpY = bridgeHit.Position.Y + seatClearance + 0.25
                    local targetSeatPos = Vector3.new(bridgeHit.Position.X, tpY, bridgeHit.Position.Z)
                    teleportVehicleToSeatPos(vehicle, seat, char, targetSeatPos, dirXZ)
                    seat.Anchored = savedSeatAnchor
                    underHit = bridgeHit
                    if rideStatusLbl then
                        rideStatusLbl.Text = "Status: 7. Teleport ke alas depan (" .. math.floor(horizDist) .. " studs)"
                    end
                else
                    if wasVoid then
                        -- Tahan posisi aman di atas tempat sekarang sambil tunggu chunk termuat; jangan terbang di atas void
                        if rideStatusLbl then
                            rideStatusLbl.Text = "Status: 7. Bawah kosong! Tunggu alas depan termuat..."
                        end
                        task.wait(0.18)
                    else
                        -- Masih ada alas di bawah (`underHit`), maju pelan mendekati tepi lalu pindai ulang
                        seat.Anchored = savedSeatAnchor
                        if (lastProgressDist - horizDist) >= 2 then
                            lastProgressDist = horizDist
                            lastProgressAt = os.clock()
                        elseif not glideActive and (os.clock() - lastProgressAt >= 1.0) then
                            lastProgressAt = os.clock()
                            glideActive = true
                        end
                        local desiredY = underHit.Position.Y + seatClearance
                        if glideActive then
                            bv.Velocity = Vector3.zero
                            local stepDist = math.min(horizDist, math.min(moveSpeed, 45) * dt)
                            local nextPos = Vector3.new(seat.Position.X + dirXZ.X * stepDist, desiredY, seat.Position.Z + dirXZ.Z * stepDist)
                            teleportVehicleToSeatPos(vehicle, seat, char, nextPos, dirXZ)
                            zeroModelPhysics(vehicle, char)
                        else
                            local vy = math.clamp((desiredY - seat.Position.Y) * 6, -15, 15)
                            bv.Velocity = Vector3.new(dirXZ.X * math.min(moveSpeed, 25), vy, dirXZ.Z * math.min(moveSpeed, 25))
                        end
                    end
                end
            else
                seat.Anchored = false
                if (lastProgressDist - horizDist) >= 2 then
                    lastProgressDist = horizDist
                    lastProgressAt = os.clock()
                elseif not glideActive and (os.clock() - lastProgressAt >= 1.0) then
                    lastProgressAt = os.clock()
                    glideActive = true
                    for _, p in ipairs(vehicle:GetDescendants()) do
                        if p:IsA("BasePart") and p.Anchored then
                            p.Anchored = false
                        end
                    end
                    if char then
                        for _, p in ipairs(char:GetDescendants()) do
                            if p:IsA("BasePart") and p.Anchored then
                                p.Anchored = false
                            end
                        end
                    end
                end
                if phase == "pickup" then
                    noclipPickupObstaclesAhead(seat.Position, dirXZ)
                end
                local aheadGround = findGroundAt(seat.Position + dirXZ * 6, seat.Position.Y, groundParams, 6, 24)
                if phase == "pickup" and aheadGround and aheadGround.Position.Y > underHit.Position.Y + 2.5 then
                    aheadGround = nil
                end
                local groundY = aheadGround and math.max(underHit.Position.Y, aheadGround.Position.Y) or underHit.Position.Y
                local desiredY = groundY + seatClearance
                if glideActive then
                    bv.Velocity = Vector3.zero
                    local stepDist = math.min(horizDist, moveSpeed * dt)
                    local nextPos = Vector3.new(seat.Position.X + dirXZ.X * stepDist, desiredY, seat.Position.Z + dirXZ.Z * stepDist)
                    teleportVehicleToSeatPos(vehicle, seat, char, nextPos, dirXZ)
                    zeroModelPhysics(vehicle, char)
                else
                    local vy = math.clamp((desiredY - seat.Position.Y) * 6, -22, 22)
                    bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, vy, dirXZ.Z * moveSpeed)
                end
            end
        end
    end

    -- Rem halus lalu ratakan posisi di atas permukaan jalan agar tidak meledak/mati saat berhenti
    seat.Anchored = savedSeatAnchor
    seat.Throttle = 0
    seat.Steer = 0
    for _ = 1, 8 do
        if not state.running then break end
        if bv.Velocity.Magnitude <= 2 then break end
        bv.Velocity = bv.Velocity * 0.6
        RunService.Heartbeat:Wait()
    end
    bv.Velocity = Vector3.zero

    if reason ~= "unseated" then
        local settleHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 12, 100)
        if settleHit then
            local targetY = settleHit.Position.Y + seatClearance + 0.45
            local alignEnd = os.clock() + 1.0
            while state.running and os.clock() < alignEnd do
                local dy = targetY - seat.Position.Y
                if math.abs(dy) <= 0.35 then
                    break
                end
                bv.Velocity = Vector3.new(0, math.clamp(dy * 6, -10, 14), 0)
                RunService.Heartbeat:Wait()
            end
            bv.Velocity = Vector3.zero
            if phase ~= "dropoff" then
                teleportVehicleToSeatPos(vehicle, seat, char, Vector3.new(seat.Position.X, targetY, seat.Position.Z))
            end
        end
    end

    if stepConn then
        stepConn:Disconnect()
    end
    seat.Anchored = (phase ~= "dropoff")
    zeroModelPhysics(vehicle, char)
    setModelNoclip(vehicle, false)
    setModelNoclip(char, false)
    setModelNoclip(getPassengerModel(), true)
    for part, wasCollide in pairs(savedWorldCollide) do
        if part and part.Parent then
            part.CanCollide = wasCollide
        end
    end

    local holdUntil = os.clock() + 0.25
    while state.running and os.clock() < holdUntil do
        bv.Velocity = Vector3.zero
        zeroModelPhysics(vehicle, char)
        RunService.Heartbeat:Wait()
    end
    if phase == "pickup" and reason == "arrived" then
        seat.Anchored = true
    else
        seat.Anchored = savedSeatAnchor
    end

    bv:Destroy()
    bg:Destroy()
    if phase == "dropoff" and hum then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        end)
    end
    zeroModelPhysics(vehicle, char)
    if reason == "arrived" and phase == "dropoff" then
        dropoffTrack.key = nil
        dropoffTrack.startPos = nil
        dropoffTrack.totalDistance = 0
        dropoffTrack.teleportDone = false
        dropoffTrack.pauseDone = false
    end
    state.isAutoMoving = false
    local endTarget = guideTarget.Parent and getTargetPos(guideTarget) or initialTargetPos
    local remainDist = Vector3.new(endTarget.X - seat.Position.X, 0, endTarget.Z - seat.Position.Z).Magnitude
    print(string.format("[NtoyScript RideGO] Stop phase=%s reason=%s remain=%.1f", phase, reason, remainDist))
    return reason
end

selectJobBtn.MouseButton1Click:Connect(function()
    if selectRideGoJob() then
        rideStatusLbl.Text = "Status: Memilih job RideGO Driver..."
    else
        rideStatusLbl.Text = "Status: Tombol Team6 tidak ditemukan"
    end
end)

openPhoneBtn.MouseButton1Click:Connect(function()
    dismissRideGoPopups(getRideGoApp())
    rideStatusLbl.Text = "Status: Overlay DONE/GotIt diklik"
end)

-- Step 4 listener: Tangkap token order dari TaxiEvent.OnClientEvent lalu AcceptOrder
if taxiEvent and taxiEvent:IsA("RemoteEvent") then
    track(taxiEvent.OnClientEvent:Connect(function(...)
        local args = { ... }
        local foundToken = nil
        for _, v in ipairs(args) do
            if type(v) == "table" then
                foundToken = v.Token or v.token or v.OrderToken or v.orderToken or foundToken
            end
        end
        if not foundToken and type(args[1]) == "string" and string.find(string.lower(args[1]), "order") and type(args[2]) == "string" then
            foundToken = args[2]
        end
        if foundToken then
            lastOrderToken = foundToken
            if state.running and state.autoRideGo then
                local missions = workspace:FindFirstChild("ActiveMissions")
                local hasActive = missions and missions:FindFirstChild("RideGO_GuideTarget")
                if not hasActive then
                    if rideStatusLbl then
                        rideStatusLbl.Text = "Status: 4. Slide to Accept orderan..."
                    end
                    pcall(function()
                        taxiEvent:FireServer("AcceptOrder", foundToken)
                    end)
                end
            end
        end
    end))
end

-- Deteksi notifikasi "Verifying your trip route..." -> otomatis respawn agar tidak macet
do
    local lastVerifyRespawnAt = 0
    local VERIFY_KEYWORDS = {
        "verifying your trip route", "memverifikasi rute", "verifikasi rute",
        "verificando", "vérification", "überprüfen", "mengesahkan",
    }
    local function isVerifyRouteMessage(lt)
        for _, kw in ipairs(VERIFY_KEYWORDS) do
            if lt:find(kw, 1, true) then
                return true
            end
        end
        local hasVerify = lt:find("verify", 1, true) or lt:find("verif", 1, true) or lt:find("sah", 1, true)
        local hasRoute = lt:find("route", 1, true) or lt:find("rute", 1, true) or lt:find("ruta", 1, true)
            or lt:find("trajet", 1, true) or lt:find("laluan", 1, true) or lt:find("trip", 1, true)
            or lt:find("perjalanan", 1, true)
        return (hasVerify and hasRoute) == true
    end

    local function checkVerifyRouteText(txt)
        if not (state.running and state.autoRideGo) then return end
        if type(txt) ~= "string" or txt == "" then return end
        local lt = string.lower(txt)
        -- Abaikan notifikasi verify saat fase pickup / penumpang akan naik
        if lt:find("penumpang", 1, true) or lt:find("akan naik", 1, true) or lt:find("sebentar lagi", 1, true)
            or lt:find("passenger", 1, true) or lt:find("board", 1, true) or lt:find("hop on", 1, true) then
            return
        end
        if isVerifyRouteMessage(lt) then
            if not dropoffTrack.startPos then
                return
            end
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local seat = hum and hum.SeatPart
            local missions = workspace:FindFirstChild("ActiveMissions")
            local gt = getActiveGuideTarget(missions)
            if getMissionPhase(getRideGoApp(), gt, seat) ~= "dropoff" then
                return
            end
            if os.clock() - lastVerifyRespawnAt < 3.0 then return end
            lastVerifyRespawnAt = os.clock()
            if rideStatusLbl then
                rideStatusLbl.Text = "Status: Verify route (dropoff) muncul! Respawn karakter..."
            end
            print("[NtoyScript RideGO] Verify trip route (dropoff) terdeteksi -> Respawn karakter")
            if hum and hum.Health > 0 then
                pcall(function()
                    hum.Sit = false
                    hum.Health = 0
                end)
            elseif char then
                pcall(function()
                    char:BreakJoints()
                end)
            end
        end
    end

    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        track(pGui.DescendantAdded:Connect(function(desc)
            if desc:IsA("TextLabel") and not desc:IsDescendantOf(screenGui) then
                task.defer(function()
                    if desc and desc.Parent then
                        checkVerifyRouteText(desc.Text)
                    end
                end)
                track(desc:GetPropertyChangedSignal("Text"):Connect(function()
                    if desc and desc.Parent then
                        checkVerifyRouteText(desc.Text)
                    end
                end))
            end
        end))
    end
end

local function tryAcceptOrderOverlay(app)
    local orderOverlay = app and app:FindFirstChild("OrderOverlay")
    if not orderOverlay or not orderOverlay.Visible then
        return false
    end
    if os.clock() - lastAcceptAt < 0.8 then
        return true
    end
    lastAcceptAt = os.clock()
    if rideStatusLbl then
        rideStatusLbl.Text = "Status: 4. Slide to Accept orderan..."
    end
    if lastOrderToken and taxiEvent then
        pcall(function()
            taxiEvent:FireServer("AcceptOrder", lastOrderToken)
        end)
    end
    for _, desc in ipairs(orderOverlay:GetDescendants()) do
        if desc:IsA("GuiObject") and string.find(string.lower(desc.Name), "slider") then
            local handle = desc:FindFirstChild("Handle") or desc:FindFirstChild("Knob") or desc
            slideHorizontal(desc, handle)
        end
    end
    return true
end

local function waitAtMissionPoint(guideTarget, phase, app, arrivedPos, vehicle, char, seat)
    local timeout = 12.0
    local waitEnd = os.clock() + timeout
    if rideStatusLbl then
        rideStatusLbl.Text = (phase == "dropoff")
            and "Status: 6. Tiba di Dropoff, menurunkan penumpang..."
            or "Status: 5. Tiba di Pickup, menunggu penumpang naik..."
    end

    local holdBv = nil
    if seat and seat.Parent then
        seat.Throttle = 0
        seat.Steer = 0
        seat.Anchored = (phase ~= "dropoff")
        zeroModelPhysics(vehicle, char)
        holdBv = Instance.new("BodyVelocity")
        holdBv.MaxForce = Vector3.new(1e9, 0, 1e9)
        holdBv.Velocity = Vector3.zero
        holdBv.Parent = seat
    end

    local function isPassengerInSeat2()
        if not vehicle then return false end
        for _, desc in ipairs(vehicle:GetDescendants()) do
            if (desc:IsA("Seat") or desc:IsA("VehicleSeat")) and desc ~= seat and isPassengerSeat(desc) and desc.Occupant ~= nil then
                return true
            end
        end
        return false
    end

    while state.running and state.autoRideGo and guideTarget.Parent and os.clock() < waitEnd do
        local curHum = char and char:FindFirstChildOfClass("Humanoid")
        if not char or not char.Parent or not curHum or curHum.Health <= 0 then
            break
        end
        dismissRideGoPopups(app)
        if seat then
            seat.Throttle = 0
            seat.Steer = 0
            seat.Anchored = (phase ~= "dropoff")
        end
        local pass = getPassengerModel()
        if pass then
            for _, p in ipairs(pass:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then
                    p.CanCollide = false
                end
            end
        end
        zeroModelPhysics(vehicle, char)

        local curPos = getTargetPos(guideTarget)
        if phase == "pickup" and (isPassengerInSeat2() or (curPos - arrivedPos).Magnitude > 25 or getMissionPhase(app, guideTarget, seat) == "dropoff") then
            if rideStatusLbl then
                rideStatusLbl.Text = "Status: Penumpang sudah duduk di seat 2! Lanjut antar..."
            end
            break
        elseif phase == "dropoff" then
            local complete = app and app:FindFirstChild("CompleteOverlay")
            if (complete and complete.Visible) or (not isPassengerInSeat2() and not getPassengerModel()) then
                dismissRideGoPopups(app)
                if rideStatusLbl then
                    rideStatusLbl.Text = "Status: Penumpang sudah turun! Menunggu orderan baru..."
                end
                task.wait(0.25)
                break
            end
        end
        task.wait(0.12)
    end

    if seat and seat.Parent then
        seat.Anchored = false
    end
    if holdBv then
        holdBv:Destroy()
    end
end

-- Main 7-Step RideGO Controller
task.spawn(function()
    local lastRideChar = LocalPlayer.Character
    local searchingSince = nil
    while state.running do
        if state.autoRideGo then
            local okLoop, errLoop = pcall(function()
                local curChar = LocalPlayer.Character
                local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
                local curRoot = curChar and curChar:FindFirstChild("HumanoidRootPart")
                if curChar ~= lastRideChar or not curChar or not curHum or not curRoot or curHum.Health <= 0 then
                    lastRideChar = curChar
                    searchingSince = nil
                    state.isAutoMoving = false
                    lastMissionTarget = nil
                    dropoffTrack.key = nil
                    dropoffTrack.startPos = nil
                    dropoffTrack.totalDistance = 0
                    dropoffTrack.teleportDone = false
                    dropoffTrack.pauseDone = false
                    if not curChar or not curHum or not curRoot or curHum.Health <= 0 then
                        if rideStatusLbl then
                            rideStatusLbl.Text = "Status: Karakter mati/reset! Menunggu respawn untuk ulangi Pickup..."
                        end
                        return
                    end
                    task.wait(0.6)
                end

                -- Step 1: Pilih job RideGO Driver
                if not isOnRideGoTeam() then
                    if os.clock() - lastJobAt >= 1.5 then
                        lastJobAt = os.clock()
                        if rideStatusLbl then
                            rideStatusLbl.Text = "Status: 1. Memilih job RideGO Driver..."
                        end
                        selectRideGoJob()
                    end
                    local deadline = os.clock() + 1.2
                    while state.running and state.autoRideGo and os.clock() < deadline and not isOnRideGoTeam() do
                        task.wait(0.2)
                    end
                end

                -- Step 2: Tutup popup & Slide to Go Online
                local app = getRideGoApp()
                if app then
                    dismissRideGoPopups(app)
                    ensureRideGoOnline(app)
                end

                -- Step 3: Spawn motor & pastikan duduk di seat pertama (DriveSeat)
                local seat, vehicle = ensureSeatedDriverSeat()

                -- Step 4 & 5 & 6: Cek order masuk atau misi aktif
                local missions = workspace:FindFirstChild("ActiveMissions")
                local guideTarget = getActiveGuideTarget(missions)

                if guideTarget and guideTarget:IsA("BasePart") then
                    searchingSince = nil
                    if guideTarget ~= lastMissionTarget then
                        lastMissionTarget = guideTarget
                        lastOrderToken = nil
                    end
                    if seat and vehicle then
                        local phase = getMissionPhase(app, guideTarget, seat)
                        local targetPos = getTargetPos(guideTarget)
                        local horizDist = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Magnitude
                        local stopDist = (phase == "dropoff") and 6.0 or 4.0

                        if horizDist > stopDist then
                            local res = driveToTargetGroundSafe(guideTarget, phase)
                            if res == "arrived" and guideTarget.Parent then
                                waitAtMissionPoint(guideTarget, phase, app, getTargetPos(guideTarget), vehicle, LocalPlayer.Character, seat)
                            end
                        else
                            waitAtMissionPoint(guideTarget, phase, app, targetPos, vehicle, LocalPlayer.Character, seat)
                        end
                    end
                else
                    lastMissionTarget = nil
                    dropoffTrack.key = nil
                    dropoffTrack.startPos = nil
                    dropoffTrack.totalDistance = 0
                    dropoffTrack.teleportDone = false
                    dropoffTrack.pauseDone = false
                    if lastOrderToken and taxiEvent and (os.clock() - lastAcceptAt >= 0.8) then
                        lastAcceptAt = os.clock()
                        if rideStatusLbl then
                            rideStatusLbl.Text = "Status: 4. Slide to Accept orderan..."
                        end
                        pcall(function()
                            taxiEvent:FireServer("AcceptOrder", lastOrderToken)
                        end)
                    end
                    if app then
                        tryAcceptOrderOverlay(app)
                    end
                    if seat and rideStatusLbl then
                        local waitSec = searchingSince and math.floor(os.clock() - searchingSince) or 0
                        rideStatusLbl.Text = string.format("Status: 3. Online di motor, menunggu orderan... (%ds/120s)", waitSec)
                    end
                    if not searchingSince then
                        searchingSince = os.clock()
                    elseif os.clock() - searchingSince >= 120 then
                        searchingSince = nil
                        lastOrderToken = nil
                        if rideStatusLbl then
                            rideStatusLbl.Text = "Status: Searching order > 2 menit! Respawn karakter..."
                        end
                        print("[NtoyScript RideGO] Searching for orders > 2 menit -> Respawn karakter")
                        if curHum and curHum.Health > 0 then
                            pcall(function()
                                curHum.Sit = false
                                curHum.Health = 0
                            end)
                        elseif curChar then
                            pcall(function()
                                curChar:BreakJoints()
                            end)
                        end
                        return
                    end
                end
            end)
            if not okLoop then
                state.isAutoMoving = false
                warn("[NtoyScript RideGO Error]", errLoop)
                if rideStatusLbl then
                    rideStatusLbl.Text = "Error: " .. tostring(errLoop)
                end
            end
        else
            searchingSince = nil
            state.isAutoMoving = false
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function()
                    h:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                end)
            end
        end
        task.wait(0.25)
    end
end)

-- =========================================================================
-- Auto Barista + Pergerakan Karakter (Pathfinding + Smooth Walk + Noclip)
-- =========================================================================
local CAFE_START_POS = Vector3.new(-4989.8, 5.3, -715.0)
local CAFE_CENTER_POS = Vector3.new(-5000.0, 5.3, -755.0)

local baristaAssets = ReplicatedStorage:FindFirstChild("BaristaAssets")
local baristaEventsFolder = baristaAssets and baristaAssets:FindFirstChild("Events")
local baristaEvent = baristaEventsFolder and baristaEventsFolder:FindFirstChild("BaristaEvent")

local function setBaristaStatus(msg)
    if baristaStatusLbl and baristaStatusLbl.Parent then
        baristaStatusLbl.Text = "Status: " .. tostring(msg)
    end
end

local function updateBaristaStats()
    if baristaStatsLbl and baristaStatsLbl.Parent then
        local teamName = LocalPlayer.Team and LocalPlayer.Team.Name or "None"
        baristaStatsLbl.Text = string.format("Aksi selesai: %d | Team: %s", state.baristaTasksDone, teamName)
    end
end

local function isOnBaristaTeam()
    local team = LocalPlayer.Team
    return team ~= nil and string.find(string.lower(team.Name), "barista") ~= nil
end

local function selectBaristaJob()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return false end

    local teamChanger = pGui:FindFirstChild("TeamChanger")
    local sections = teamChanger and teamChanger:FindFirstChild("Sections")
    local scroll = sections and sections:FindFirstChild("ScrollingFrame")
    local team5 = scroll and scroll:FindFirstChild("Team5")
    if team5 then
        clickGuiButton(team5)
        return true
    end

    local mainMenu = pGui:FindFirstChild("mainMenuSystem")
    local baseFrame = mainMenu and mainMenu:FindFirstChild("baseFrame")
    local playFrame = baseFrame and baseFrame:FindFirstChild("playFrame")
    local menuScroll = playFrame and playFrame:FindFirstChild("ScrollingFrame")
    local menuTeam5 = menuScroll and menuScroll:FindFirstChild("teamFiveTeamSelect")
    if menuTeam5 then
        clickGuiButton(menuTeam5)
        return true
    end
    return false
end

local function getBaristaPromptPosition(prompt)
    if not prompt or not prompt.Parent then return nil end
    local p = prompt.Parent
    if p:IsA("Attachment") then
        return p.WorldPosition
    elseif p:IsA("BasePart") then
        return p.Position
    elseif p:IsA("Model") then
        local bp = p.PrimaryPart or p:FindFirstChildWhichIsA("BasePart", true)
        return bp and bp.Position
    end
    local anc = prompt:FindFirstAncestorWhichIsA("BasePart")
    return anc and anc.Position
end

local function getBaristaCharParts()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local function ensureBaristaStanding()
    local _, hum = getBaristaCharParts()
    if hum and hum.SeatPart then
        hum.Sit = false
        task.wait(0.25)
    end
end

-- Teleport halus bertahap ke Cafe (tidak loncat sekaligus / tidak grasak-grusuk)
local function smoothTeleportToCafe(isManual)
    local char, hum, root = getBaristaCharParts()
    if not char or not hum or not root then
        return false
    end

    ensureBaristaStanding()
    char, hum, root = getBaristaCharParts()
    if not root then return false end

    setBaristaStatus("Menyiapkan teleport halus ke Cafe...")
    local savedAnchor = root.Anchored
    root.Anchored = true
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    task.wait(0.25)

    local stepSize = 70
    local stepDelay = 0.10
    local lastStreamDist = math.huge
    local arrived = false

    while state.running and (isManual or state.autoBarista) do
        char, hum, root = getBaristaCharParts()
        if not root or not hum or hum.Health <= 0 then
            break
        end

        local diffXZ = Vector3.new(CAFE_START_POS.X - root.Position.X, 0, CAFE_START_POS.Z - root.Position.Z)
        local distXZ = diffXZ.Magnitude
        if distXZ <= 12 then
            arrived = true
            break
        end

        if math.abs(lastStreamDist - distXZ) >= 350 or distXZ <= 180 then
            lastStreamDist = distXZ
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(root.Position + diffXZ.Unit * math.min(distXZ, 140))
            end)
        end

        local hopDist = math.min(distXZ, stepSize)
        local nextPosXZ = root.Position + diffXZ.Unit * hopDist
        local hoverY = math.max(root.Position.Y, CAFE_START_POS.Y + 18)
        if distXZ <= stepSize + 15 then
            hoverY = CAFE_START_POS.Y + 6
        end

        local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(nextPosXZ.X, hoverY, nextPosXZ.Z) * CFrame.Angles(0, yaw, 0)
        setBaristaStatus(string.format("Teleport halus ke Cafe (%d studs)...", math.floor(distXZ)))
        task.wait(stepDelay)
    end

    char, hum, root = getBaristaCharParts()
    if root then
        pcall(function()
            LocalPlayer:RequestStreamAroundAsync(CAFE_START_POS)
        end)
        local gp = buildGroundParams(nil, char)
        local groundHit = findGroundAt(CAFE_START_POS, CAFE_START_POS.Y, gp, 14, 45)
        local landY = groundHit and (groundHit.Position.Y + 3.2) or (CAFE_START_POS.Y + 3.2)
        local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
        root.AssemblyLinearVelocity = Vector3.zero
        root.AssemblyAngularVelocity = Vector3.zero
        root.CFrame = CFrame.new(CAFE_START_POS.X, landY, CAFE_START_POS.Z) * CFrame.Angles(0, yaw, 0)
        if hum then
            hum.PlatformStand = false
        end
        task.wait(0.3)
        root.Anchored = savedAnchor
    end

    if arrived then
        setBaristaStatus("Tiba di Cafe! Menstabilkan posisi...")
    end
    return arrived
end

local function walkBaristaToPosition(targetPos, stopDist, labelText, checkStillValid)
    local char, hum, root = getBaristaCharParts()
    if not char or not hum or not root or hum.Health <= 0 then
        return false
    end
    ensureBaristaStanding()

    local maxStop = stopDist or 5.5
    local startDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
    if startDist <= maxStop then
        return true
    end

    if startDist > 220 then
        if state.baristaAutoTeleport then
            smoothTeleportToCafe(false)
            task.wait(0.35)
            char, hum, root = getBaristaCharParts()
            if not root then return false end
        else
            setBaristaStatus("Terlalu jauh dari Cafe (" .. math.floor(startDist) .. " studs)")
            return false
        end
    end

    state.isBaristaWalking = true
    local savedCollide = {}
    local stepConn = RunService.Stepped:Connect(function()
        if not state.running or not state.isBaristaWalking then return end
        if state.baristaNoclipWalk and char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then
                    if savedCollide[p] == nil then
                        savedCollide[p] = p.CanCollide
                    end
                    p.CanCollide = false
                end
            end
        end
    end)

    local function restoreCollide()
        state.isBaristaWalking = false
        if stepConn then
            stepConn:Disconnect()
            stepConn = nil
        end
        for p, was in pairs(savedCollide) do
            if p and p.Parent then
                p.CanCollide = was
            end
        end
    end

    local arrived = false
    local okWalk = pcall(function()
        local path = PathfindingService:CreatePath({
            AgentRadius = 2,
            AgentHeight = 5,
            AgentCanJump = true,
            WaypointSpacing = 4,
        })
        local okCompute = pcall(function()
            path:ComputeAsync(root.Position, targetPos)
        end)

        local waypoints = (okCompute and path.Status == Enum.PathStatus.Success) and path:GetWaypoints() or nil
        if waypoints and #waypoints > 1 then
            for i = 2, #waypoints do
                if not state.running or not state.autoBarista or hum.Health <= 0 then break end
                if checkStillValid and not checkStillValid() then break end

                local curDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
                if curDist <= maxStop then
                    arrived = true
                    break
                end

                local wp = waypoints[i]
                if wp.Action == Enum.PathWaypointAction.Jump then
                    hum.Jump = true
                end

                hum.WalkSpeed = state.baristaWalkSpeed
                hum:MoveTo(wp.Position)
                if labelText then
                    setBaristaStatus(string.format("%s (%d studs)", labelText, math.floor(curDist)))
                end

                local wpDeadline = os.clock() + 1.8
                while state.running and state.autoBarista and hum.Health > 0 and os.clock() < wpDeadline do
                    if checkStillValid and not checkStillValid() then break end
                    local wpDist = Vector3.new(wp.Position.X - root.Position.X, 0, wp.Position.Z - root.Position.Z).Magnitude
                    local totalDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
                    if totalDist <= maxStop then
                        arrived = true
                        break
                    end
                    if wpDist <= 3.0 then
                        break
                    end
                    hum.WalkSpeed = state.baristaWalkSpeed
                    hum:MoveTo(wp.Position)
                    task.wait(0.08)
                end
                if arrived then break end
            end
        end

        local directDeadline = os.clock() + 6.0
        local lastProgressPos = root.Position
        local lastProgressAt = os.clock()
        while not arrived and state.running and state.autoBarista and hum.Health > 0 and os.clock() < directDeadline do
            if checkStillValid and not checkStillValid() then break end
            local distXZ = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
            if distXZ <= maxStop then
                arrived = true
                break
            end

            hum.WalkSpeed = state.baristaWalkSpeed
            hum:MoveTo(targetPos)
            if labelText then
                setBaristaStatus(string.format("%s (%d studs)", labelText, math.floor(distXZ)))
            end

            if (root.Position - lastProgressPos).Magnitude >= 1.5 then
                lastProgressPos = root.Position
                lastProgressAt = os.clock()
            elseif os.clock() - lastProgressAt >= 1.4 then
                hum.Jump = true
                lastProgressPos = root.Position
                lastProgressAt = os.clock()
            end
            task.wait(0.1)
        end

        hum:MoveTo(root.Position)
    end)

    restoreCollide()
    if not okWalk then return false end
    local finalDist = root and Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude or 999
    return arrived or finalDist <= (maxStop + 1.5)
end

local function triggerBaristaPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end

    -- Gunakan input native ProximityPrompt tanpa fireproximityprompt agar aman dari anti-cheat
    local hold = math.max(0, prompt.HoldDuration or 0)
    local okBegin = pcall(function()
        prompt:InputHoldBegin()
    end)
    task.wait(hold + 0.25)
    pcall(function()
        prompt:InputHoldEnd()
    end)
    task.wait(0.2)
    return okBegin
end

local function equipBaristaToolIfAny()
    local char, hum = getBaristaCharParts()
    if not char or not hum then return nil end
    for _, child in ipairs(char:GetChildren()) do
        if child:IsA("Tool") then
            return child
        end
    end
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") then
                local ln = string.lower(tool.Name)
                if ln:find("coffee") or ln:find("kopi") or ln:find("cup") or ln:find("latte")
                    or ln:find("drink") or ln:find("box") or ln:find("supply") or ln:find("crate")
                    or ln:find("order") or ln:find("tray") or ln:find("espresso") or ln:find("tea") then
                    pcall(function() hum:EquipTool(tool) end)
                    return tool
                end
            end
        end
    end
    return nil
end

local lastBaristaUiAt = 0
local function handleBaristaUiPopups()
    if os.clock() - lastBaristaUiAt < 0.35 then return false end
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return false end

    local SAFE_WORDS = {
        "done", "serve", "brew", "make", "finish", "complete",
        "confirm", "collect", "claim", "got it", "gotit", "continue", "ok", "start",
        "selesai", "sajikan", "seduh", "buat", "konfirmasi", "ambil", "klaim", "mengerti", "lanjut", "oke", "mulai",
    }

    for _, gui in ipairs(pGui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled then
            local gn = string.lower(gui.Name)
            if gn:find("barista") or gn:find("coffee") or gn:find("cafe") or gn:find("brew") or gn:find("drink") then
                for _, desc in ipairs(gui:GetDescendants()) do
                    if (desc:IsA("TextButton") or desc:IsA("ImageButton")) and desc.Visible then
                        local txt = desc:IsA("TextButton") and string.lower(desc.Text) or string.lower(desc.Name)
                        local nameL = string.lower(desc.Name)
                        if not txt:find("close") and not txt:find("cancel") and not txt:find("end") and not txt:find("quit") and not txt:find("exit")
                            and not txt:find("tutup") and not txt:find("batal") and not txt:find("keluar") then
                            for _, kw in ipairs(SAFE_WORDS) do
                                if txt:find(kw, 1, true) or nameL:find(kw, 1, true) then
                                    lastBaristaUiAt = os.clock()
                                    clickGuiButton(desc)
                                    return true
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return false
end

if baristaEvent and baristaEvent:IsA("RemoteEvent") then
    track(baristaEvent.OnClientEvent:Connect(function(...)
        local args = { ... }
        local parts = {}
        for i, v in ipairs(args) do
            parts[i] = tostring(v)
        end
        print("[NtoyScript BaristaEvent]", table.concat(parts, " | "))
    end))
end

local function findNearestDirtyTablePrompt(baristaJob, rootPos)
    local tables = baristaJob and baristaJob:FindFirstChild("Tables")
    if not tables then return nil, nil end

    local bestPrompt, bestName, bestDist = nil, nil, math.huge
    for _, tbl in ipairs(tables:GetChildren()) do
        local clickPart = tbl:FindFirstChild("ClickPart")
        local prompt = clickPart and clickPart:FindFirstChild("CleanPrompt")
        if prompt and prompt:IsA("ProximityPrompt") and prompt.Enabled then
            local pos = getBaristaPromptPosition(prompt)
            local d = (pos and rootPos) and (pos - rootPos).Magnitude or 999
            if d < bestDist then
                bestDist = d
                bestPrompt = prompt
                bestName = tbl.Name
            end
        end
    end
    return bestPrompt, bestName
end

local function runBaristaPromptTask(prompt, taskLabel, stopDist)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end
    local pos = getBaristaPromptPosition(prompt)
    if not pos then return false end

    local reached = walkBaristaToPosition(pos, stopDist or math.max(3.5, math.min((prompt.MaxActivationDistance or 8) - 1.5, 6.5)), taskLabel, function()
        return prompt.Parent ~= nil and prompt.Enabled
    end)
    if not reached or not state.running or not state.autoBarista or not prompt.Enabled then
        return false
    end

    equipBaristaToolIfAny()
    setBaristaStatus(taskLabel .. " (interaksi)...")
    local ok = triggerBaristaPrompt(prompt)
    if ok then
        state.baristaTasksDone += 1
        updateBaristaStats()
        task.wait(0.25)
        equipBaristaToolIfAny()
    end
    return ok
end

baristaTeamBtn.MouseButton1Click:Connect(function()
    if selectBaristaJob() then
        setBaristaStatus("Memilih team Barista (Team5)...")
    else
        setBaristaStatus("Tombol Team5 tidak ditemukan")
    end
end)

local manualCafeTripActive = false
baristaTpBtn.MouseButton1Click:Connect(function()
    if manualCafeTripActive then return end
    manualCafeTripActive = true
    task.spawn(function()
        pcall(smoothTeleportToCafe, true)
        manualCafeTripActive = false
    end)
end)

baristaShiftBtn.MouseButton1Click:Connect(function()
    local bj = workspace:FindFirstChild("BaristaJob")
    local interactions = bj and bj:FindFirstChild("Interactions")
    local startPart = interactions and interactions:FindFirstChild("StartPart")
    local inner = startPart and startPart:FindFirstChild("StartPart")
    local prompt = inner and inner:FindFirstChild("JobPrompt")
    if prompt and prompt.Enabled and string.find(string.lower(prompt.ActionText or ""), "start") then
        triggerBaristaPrompt(prompt)
        setBaristaStatus("Shift Barista dimulai!")
    else
        setBaristaStatus("Shift sudah aktif atau StartPart belum termuat")
    end
end)

local lastBaristaJobAt = 0
local lastBaristaStandbyAt = 0
local lastBaristaStreamAt = 0
task.spawn(function()
    while state.running do
        updateBaristaStats()
        if state.autoBarista then
            local okLoop, errLoop = pcall(function()
                local _, _, root = getBaristaCharParts()
                if not root then
                    task.wait(0.3)
                    return
                end

                -- 1. Jika masih jauh dari Cafe, teleport halus bertahap ke Cafe dulu SEBELUM ambil job Barista
                local cafeDist = (root.Position - CAFE_CENTER_POS).Magnitude
                if cafeDist > 220 then
                    if state.baristaAutoTeleport then
                        smoothTeleportToCafe(false)
                    else
                        setBaristaStatus("Pergi ke Cafe (-4990, -715) dulu atau klik Teleport ke Cafe")
                        task.wait(0.6)
                    end
                    return
                end

                -- 2. Sudah sampai di area Cafe -> baru ambil job Barista
                if not isOnBaristaTeam() then
                    if os.clock() - lastBaristaJobAt >= 1.5 then
                        lastBaristaJobAt = os.clock()
                        setBaristaStatus("2. Di Cafe, memilih team Barista...")
                        selectBaristaJob()
                    end
                    task.wait(0.5)
                    return
                end

                local bj = workspace:FindFirstChild("BaristaJob")
                if not bj then
                    if os.clock() - lastBaristaStreamAt >= 3.0 then
                        lastBaristaStreamAt = os.clock()
                        pcall(function()
                            LocalPlayer:RequestStreamAroundAsync(CAFE_CENTER_POS)
                        end)
                    end
                    setBaristaStatus("Menunggu area BaristaJob termuat...")
                    task.wait(0.5)
                    return
                end

                handleBaristaUiPopups()
                equipBaristaToolIfAny()

                local interactions = bj:FindFirstChild("Interactions")
                local startPrompt = interactions and interactions:FindFirstChild("StartPart")
                    and interactions.StartPart:FindFirstChild("StartPart")
                    and interactions.StartPart.StartPart:FindFirstChild("JobPrompt")
                local machinePrompt = interactions and interactions:FindFirstChild("MachinePart")
                    and interactions.MachinePart:FindFirstChild("MachinePart")
                    and interactions.MachinePart.MachinePart:FindFirstChild("MachinePrompt")
                local registerPrompt = interactions and interactions:FindFirstChild("RegisterPart")
                    and interactions.RegisterPart:FindFirstChild("RegisterPart")
                    and interactions.RegisterPart.RegisterPart:FindFirstChild("RegisterPrompt")
                local supplyPrompt = interactions and interactions:FindFirstChild("SupplyPart")
                    and interactions.SupplyPart:FindFirstChild("SupplyPart")
                    and interactions.SupplyPart.SupplyPart:FindFirstChild("SupplyPrompt")

                if startPrompt and startPrompt.Enabled then
                    local actLower = string.lower(startPrompt.ActionText or "")
                    if (actLower:find("start") or actLower:find("mulai"))
                        and not actLower:find("end") and not actLower:find("stop") and not actLower:find("berhenti") then
                        runBaristaPromptTask(startPrompt, "Jalan ke Start Shift")
                        return
                    end
                end

                if state.baristaRestock and supplyPrompt and supplyPrompt.Enabled then
                    runBaristaPromptTask(supplyPrompt, "Jalan ke Warehouse (Restock)")
                    return
                end

                if machinePrompt and machinePrompt.Enabled then
                    runBaristaPromptTask(machinePrompt, "Jalan ke Coffee Machine (Brew)")
                    handleBaristaUiPopups()
                    return
                end

                if registerPrompt and registerPrompt.Enabled then
                    runBaristaPromptTask(registerPrompt, "Jalan ke Kasir (Serve Order)")
                    handleBaristaUiPopups()
                    return
                end

                if state.baristaCleanTables then
                    local cleanPrompt, tableName = findNearestDirtyTablePrompt(bj, root.Position)
                    if cleanPrompt then
                        runBaristaPromptTask(cleanPrompt, "Jalan ke " .. tostring(tableName) .. " (Bersihkan)")
                        return
                    end
                end

                local standbyPos = (registerPrompt and getBaristaPromptPosition(registerPrompt)) or CAFE_CENTER_POS
                local distStandby = Vector3.new(standbyPos.X - root.Position.X, 0, standbyPos.Z - root.Position.Z).Magnitude
                if distStandby > 10 and os.clock() - lastBaristaStandbyAt >= 2.0 then
                    lastBaristaStandbyAt = os.clock()
                    walkBaristaToPosition(standbyPos, 7, "Jalan ke posisi standby kasir")
                else
                    setBaristaStatus("Standby di Cafe, menunggu order/meja kotor...")
                end
            end)
            if not okLoop then
                state.isBaristaWalking = false
                warn("[NtoyScript Barista Error]", errLoop)
                setBaristaStatus("Error: " .. tostring(errLoop))
            end
        else
            state.isBaristaWalking = false
        end
        task.wait(0.25)
    end
end)

-- =========================================================================
-- Auto Courier (Job Paket)
-- =========================================================================
local function isOnCourierTeam()
    local team = LocalPlayer.Team
    return team ~= nil and string.find(string.lower(team.Name), "courier") ~= nil
end

local function selectCourierJob()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return false end
    local teamChanger = pGui:FindFirstChild("TeamChanger")
    local sections = teamChanger and teamChanger:FindFirstChild("Sections")
    local scroll = sections and sections:FindFirstChild("ScrollingFrame")
    if scroll then
        for _, child in ipairs(scroll:GetChildren()) do
            local ln = string.lower(child.Name)
            local lt = (child:IsA("TextButton") and string.lower(child.Text or "")) or ""
            local lbl = child:FindFirstChildWhichIsA("TextLabel", true)
            local ll = (lbl and string.lower(lbl.Text or "")) or ""
            if ln:find("courier", 1, true) or lt:find("courier", 1, true) or ll:find("courier", 1, true) then
                clickGuiButton(child)
                return true
            end
        end
    end
    for _, desc in ipairs(pGui:GetDescendants()) do
        if desc:IsA("GuiButton") and desc.Parent and not desc:IsDescendantOf(screenGui) then
            local ln = string.lower(desc.Name)
            local lt = (desc:IsA("TextButton") and string.lower(desc.Text or "")) or ""
            local lbl = desc:FindFirstChildWhichIsA("TextLabel", true)
            local ll = (lbl and string.lower(lbl.Text or "")) or ""
            if ln:find("courier", 1, true) or lt:find("courier", 1, true) or ll:find("courier", 1, true) then
                clickGuiButton(desc)
                return true
            end
        end
    end
    return false
end

selectCourierBtn.MouseButton1Click:Connect(function()
    if selectCourierJob() then
        if courierStatusLbl then
            courierStatusLbl.Text = "Status: Memilih job Courier..."
        end
    elseif courierStatusLbl then
        courierStatusLbl.Text = "Status: Tombol team Courier tidak ditemukan"
    end
end)

local delivSysFolder = ReplicatedStorage:FindFirstChild("Delivery System")
local delivSettings = delivSysFolder and delivSysFolder:FindFirstChild("Settings")
local delivServiceEvent = delivSettings and delivSettings:FindFirstChild("ServiceEvent")

local function getCourierBoxTool()
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local equipped = char and char:FindFirstChild("Box")
    if equipped and equipped:IsA("Tool") then
        return equipped, true
    end
    local inBp = bp and bp:FindFirstChild("Box")
    if inBp and inBp:IsA("Tool") then
        return inBp, false
    end
    return nil, false
end

local function findCourierBeamTarget(char)
    if not char then return nil, nil end
    local fallbackPos, fallbackAtt = nil, nil
    for _, container in ipairs({ char, workspace }) do
        if container then
            for _, inst in ipairs(container:GetDescendants()) do
                if inst:IsA("Beam") and inst.Enabled then
                    local a0, a1 = inst.Attachment0, inst.Attachment1
                    local charHas0 = a0 and a0:IsDescendantOf(char)
                    local charHas1 = a1 and a1:IsDescendantOf(char)
                    -- Hanya ambil Beam yang benar-benar terpasang ke karakter kita (bukan milik player lain)
                    if inst:IsDescendantOf(char) or charHas0 or charHas1 then
                        local isInd = string.find(string.lower(inst.Name), "indicateur", 1, true) ~= nil
                        for _, att in ipairs({ a1, a0 }) do
                            if att and att:IsA("Attachment") and not att:IsDescendantOf(char)
                                and not string.find(string.lower(att.Name), "ridego", 1, true) then
                                if isInd then
                                    return att.WorldPosition, att
                                elseif not fallbackPos then
                                    fallbackPos, fallbackAtt = att.WorldPosition, att
                                end
                            end
                        end
                    end
                end
            end
        end
    end
    return fallbackPos, fallbackAtt
end

local function findNearestCourierPoint(originPos)
    local jobPoint = workspace:FindFirstChild("Job_Point")
    if not jobPoint then return nil, nil end
    local bestPos, bestPart, bestDist = nil, nil, math.huge
    for _, child in ipairs(jobPoint:GetChildren()) do
        if string.find(string.lower(child.Name), "courier_point", 1, true) then
            local part = child:FindFirstChild("Part") or child:FindFirstChildWhichIsA("BasePart", true)
            if part and part:IsA("BasePart") then
                local d = (part.Position - originPos).Magnitude
                if d < bestDist then
                    bestDist = d
                    bestPos = part.Position
                    bestPart = part
                end
            end
        end
    end
    return bestPos, bestPart
end

local function findCourierTargetPos(originPos)
    local char = LocalPlayer.Character
    local beamPos, beamObj = findCourierBeamTarget(char)
    if beamPos then
        return beamPos, beamObj, "deliver"
    end

    local missions = workspace:FindFirstChild("ActiveMissions")
    if missions then
        for _, child in ipairs(missions:GetDescendants()) do
            if (child:IsA("BasePart") or child:IsA("Attachment")) and string.find(string.lower(child.Name), "courier") then
                local pos = child:IsA("Attachment") and child.WorldPosition or child.Position
                return pos, child, "deliver"
            end
        end
    end

    local boxTool = getCourierBoxTool()
    if not boxTool and originPos then
        local ptPos, ptPart = findNearestCourierPoint(originPos)
        if ptPos then
            return ptPos, ptPart, "pickup_box"
        end
    end

    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and inst.Enabled then
            local full = string.lower(inst:GetFullName())
            local act = string.lower(inst.ActionText or "")
            local objTxt = string.lower(inst.ObjectText or "")
            if full:find("courier", 1, true) or full:find("parcel", 1, true) or full:find("delivery", 1, true) or full:find("paket", 1, true)
                or full:find("kurir", 1, true) or act:find("take package", 1, true) or act:find("package", 1, true)
                or act:find("ambil", 1, true) or act:find("paket", 1, true) or objTxt:find("start job", 1, true)
                or objTxt:find("mulai", 1, true) then
                local p = inst.Parent
                local pos = (p and p:IsA("BasePart") and p.Position) or (p and p:IsA("Attachment") and p.WorldPosition)
                if pos then
                    return pos, inst, "prompt"
                end
            end
        end
    end
    return nil, nil, "idle"
end

local function findNearbyCourierPrompt(originPos, maxDist)
    local bestPrompt, bestD = nil, maxDist or 22
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and inst.Enabled then
            local p = inst.Parent
            local pos = (p and p:IsA("BasePart") and p.Position) or (p and p:IsA("Attachment") and p.WorldPosition)
            if pos then
                local d = (pos - originPos).Magnitude
                if d <= bestD then
                    local full = string.lower(inst:GetFullName())
                    local act = string.lower(inst.ActionText or "")
                    local objTxt = string.lower(inst.ObjectText or "")
                    if full:find("courier", 1, true) or full:find("delivery", 1, true) or full:find("job_point", 1, true) or full:find("kurir", 1, true)
                        or act:find("take", 1, true) or act:find("package", 1, true) or act:find("deliver", 1, true)
                        or act:find("ambil", 1, true) or act:find("paket", 1, true) or act:find("antar", 1, true)
                        or objTxt:find("start job", 1, true) or objTxt:find("mulai", 1, true) or objTxt:find("courier", 1, true) or objTxt:find("kurir", 1, true) then
                        bestD = d
                        bestPrompt = inst
                    end
                end
            end
        end
    end
    return bestPrompt
end

local function driveCourierToTarget(targetPos, targetObj, mode)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local vehicle = seat and getVehicleRootModel(seat)
    if not seat or not seat:IsA("VehicleSeat") or isPassengerSeat(seat) or not vehicle then
        return "no_vehicle"
    end

    local savedCollide = {}
    local savedWorldCollide = {}
    local function setModelNoclip(model, enabled)
        if not model then return end
        for _, p in ipairs(model:GetDescendants()) do
            if p:IsA("BasePart") then
                if enabled then
                    if savedCollide[p] == nil then
                        savedCollide[p] = p.CanCollide
                    end
                    p.CanCollide = false
                elseif savedCollide[p] ~= nil then
                    p.CanCollide = savedCollide[p]
                end
            end
        end
    end

    local function noclipPickupObstaclesAhead(originPos, dir)
        if phase ~= "pickup" then return end
        for _, yOff in ipairs({ 0.5, 2.5, 4.5 }) do
            local rayOrigin = originPos + Vector3.new(0, yOff, 0)
            local hit = workspace:Raycast(rayOrigin, dir * 14, groundParams)
            if hit and hit.Instance and hit.Instance:IsA("BasePart") and hit.Instance.CanCollide then
                -- Abaikan permukaan jalan datar (Normal.Y >= 0.65); tembuskan spanduk, tiang, pagar, rintangan di depan
                if hit.Normal.Y < 0.65 and not hit.Instance:IsA("Terrain") then
                    if savedWorldCollide[hit.Instance] == nil then
                        savedWorldCollide[hit.Instance] = hit.Instance.CanCollide
                    end
                    hit.Instance.CanCollide = false
                end
            end
        end
    end

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Velocity = Vector3.zero
    bv.Parent = seat

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.P = 9e4
    bg.CFrame = seat.CFrame
    bg.Parent = seat

    local groundParams = buildGroundParams(vehicle, char)
    local seatClearance = measureSeatClearance(vehicle, seat)
    local stopDist = (mode == "deliver") and 3.0 or 4.0
    local startHoriz = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Magnitude

    state.isAutoMoving = true
    local stepConn = RunService.Stepped:Connect(function()
        setModelNoclip(vehicle, true)
        setModelNoclip(char, true)
    end)

    local reason = "arrived"
    local lastStreamAt = 0
    local savedSeatAnchor = false
    seat.Anchored = false

    -- Courier: langsung teleport ke titik tujuan (baik ambil box maupun antar paket)
    if startHoriz > 16 then
        local dirToTarget = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Unit
        local preTargetPos = Vector3.new(
            targetPos.X - dirToTarget.X * 12,
            targetPos.Y,
            targetPos.Z - dirToTarget.Z * 12
        )
        if courierStatusLbl then
            courierStatusLbl.Text = (mode == "pickup_box")
                and "Status: Teleport ke Box Courier..."
                or "Status: Teleport ke Tujuan Paket Courier..."
        end
        teleportVehicleSafeToXZ(seat, vehicle, char, preTargetPos, targetPos, groundParams, seatClearance)
        task.wait(0.2)
    end
    teleportVehicleSafeToXZ(seat, vehicle, char, targetPos, targetPos, groundParams, seatClearance)
    task.wait(0.15)
    seat.Anchored = savedSeatAnchor

    if mode == "deliver" then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            hum.PlatformStand = false
        end)
    end

    while state.running and state.autoCourier do
        if not hum or hum.Health <= 0 or not seat or not seat.Parent then
            reason = "unseated"
            break
        end
        if hum.SeatPart ~= seat then
            bv.Velocity = Vector3.zero
            zeroModelPhysics(vehicle, char)
            seat.Anchored = true
            local recovered = false
            local recoverEnd = os.clock() + 0.8
            while state.running and state.autoCourier and hum.Health > 0 and seat.Parent and os.clock() < recoverEnd do
                if hum.SeatPart == seat then
                    recovered = true
                    break
                end
                if hum.SeatPart and hum.SeatPart ~= seat then
                    hum.Sit = false
                    task.wait(0.05)
                end
                local root = char and char:FindFirstChild("HumanoidRootPart")
                if root then
                    root.AssemblyLinearVelocity = Vector3.zero
                    root.AssemblyAngularVelocity = Vector3.zero
                    root.CFrame = seat.CFrame + Vector3.new(0, 1.2, 0)
                end
                pcall(function() seat:Sit(hum) end)
                task.wait(0.08)
            end
            seat.Anchored = savedSeatAnchor
            if not recovered and hum.SeatPart ~= seat then
                reason = "unseated"
                break
            end
        end

        setModelNoclip(vehicle, true)
        setModelNoclip(char, true)
        RunService.Heartbeat:Wait()

        if mode == "pickup_box" then
            local beamPos = findCourierBeamTarget(char)
            if beamPos or getCourierBoxTool() then
                reason = "phase_changed"
                break
            end
        elseif mode == "deliver" then
            local beamPos = findCourierBeamTarget(char)
            if not beamPos and not getCourierBoxTool() then
                reason = "phase_changed"
                break
            end
            local boxTool, isEquipped = getCourierBoxTool()
            if boxTool and not isEquipped then
                pcall(function() hum:EquipTool(boxTool) end)
            end
        end

        local curPos = (targetObj and targetObj.Parent and ((targetObj:IsA("Attachment") and targetObj.WorldPosition) or (targetObj:IsA("BasePart") and targetObj.Position))) or targetPos
        local horizDiff = Vector3.new(curPos.X - seat.Position.X, 0, curPos.Z - seat.Position.Z)
        local horizDist = horizDiff.Magnitude
        if horizDist <= stopDist then
            reason = "arrived"
            break
        end

        local dirXZ = (horizDist > 0.1) and horizDiff.Unit or Vector3.new(0, 0, -1)
        bg.CFrame = CFrame.lookAt(seat.Position, seat.Position + dirXZ)

        local moveSpeed = state.courierSpeed
        if horizDist <= 16 then
            moveSpeed = math.clamp(horizDist * 1.1, 6, 12)
        elseif horizDist <= 30 then
            moveSpeed = math.min(moveSpeed, 18)
        elseif horizDist <= 55 then
            moveSpeed = math.min(moveSpeed, 35)
        end

        if courierStatusLbl then
            if mode == "pickup_box" then
                courierStatusLbl.Text = string.format("Status: Ambil Box Courier (%d studs | %d sp)", math.floor(horizDist), math.floor(moveSpeed))
            else
                local pct = (startHoriz > 0.1) and math.clamp(math.floor(((startHoriz - horizDist) / startHoriz) * 100), 0, 100) or 100
                courierStatusLbl.Text = string.format("Status: Antar Paket %d%% (%d studs)", pct, math.floor(horizDist))
            end
        end

        if horizDist > 20 and (os.clock() - lastStreamAt >= 0.35) then
            lastStreamAt = os.clock()
            requestForwardStream(seat.Position, dirXZ)
        end

        if mode == "deliver" then
            seat.Anchored = false
            local underHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 6, 30)
            local aheadGround = findGroundAt(seat.Position + dirXZ * 20, seat.Position.Y, groundParams, 18, 40)
            if not underHit or (horizDist > 20 and not aheadGround) then
                local landHit = nil
                local scanStart = underHit and 24 or 10
                local maxScan = math.min(horizDist, 4000)
                if maxScan >= scanStart then
                    landHit = findForwardGround(seat.Position, dirXZ, groundParams, scanStart, maxScan, 10, 45, 180, true)
                end
                if landHit then
                    local innerHit = findGroundAt(landHit.Position + dirXZ * 12, landHit.Position.Y, groundParams, 18, 40)
                        or findGroundAt(landHit.Position + dirXZ * 6, landHit.Position.Y, groundParams, 18, 40)
                    if innerHit then
                        landHit = innerHit
                    end
                    local curPivot = vehicle:GetPivot()
                    local seatToPivotLocal = seat.CFrame:ToObjectSpace(curPivot)
                    local lookCF = CFrame.lookAt(Vector3.zero, dirXZ)
                    local _, yaw, _ = lookCF:ToEulerAnglesYXZ()
                    local tpY = landHit.Position.Y + seatClearance + 0.35
                    local newSeatCF = CFrame.new(Vector3.new(landHit.Position.X, tpY, landHit.Position.Z)) * CFrame.Angles(0, yaw, 0)
                    vehicle:PivotTo(newSeatCF * seatToPivotLocal)
                    bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, 0, dirXZ.Z * moveSpeed)
                else
                    bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, 0, dirXZ.Z * moveSpeed)
                end
            else
                local groundY = aheadGround and math.max(underHit.Position.Y, aheadGround.Position.Y) or underHit.Position.Y
                local desiredY = groundY + seatClearance
                local vy = math.clamp((desiredY - seat.Position.Y) * 6, -22, 22)
                bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, vy, dirXZ.Z * moveSpeed)
            end
        else
            seat.Anchored = false
            local underHit = findGroundAt(seat.Position, seat.Position.Y, groundParams, 4, 24)
            local desiredY = underHit and (underHit.Position.Y + seatClearance) or seat.Position.Y
            local vy = underHit and math.clamp((desiredY - seat.Position.Y) * 6, -22, 22) or 0
            bv.Velocity = Vector3.new(dirXZ.X * moveSpeed, vy, dirXZ.Z * moveSpeed)
        end
    end

    seat.Anchored = savedSeatAnchor
    seat.Throttle = 0
    seat.Steer = 0
    for _ = 1, 8 do
        if not state.running then break end
        if bv.Velocity.Magnitude <= 2 then break end
        bv.Velocity = bv.Velocity * 0.6
        RunService.Heartbeat:Wait()
    end
    bv.Velocity = Vector3.zero

    if stepConn then
        stepConn:Disconnect()
    end
    setModelNoclip(vehicle, false)
    setModelNoclip(char, false)
    bv:Destroy()
    bg:Destroy()
    if mode == "deliver" and hum then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        end)
    end
    zeroModelPhysics(vehicle, char)
    state.isAutoMoving = false
    return reason
end

local function teleportFootSafeToXZ(char, hum, root, destPos, facePos, groundParams)
    if not char or not hum or not root or not root.Parent then return false end
    if hum.SeatPart then
        hum.Sit = false
        task.wait(0.15)
    end
    root.Anchored = true
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero

    local lookDir = facePos and Vector3.new(facePos.X - destPos.X, 0, facePos.Z - destPos.Z) or Vector3.new(0, 0, -1)
    local flatLook = (lookDir.Magnitude > 0.05) and lookDir.Unit or Vector3.new(0, 0, -1)

    for _ = 1, 3 do
        local streamDone = false
        task.spawn(function()
            pcall(function()
                LocalPlayer:RequestStreamAroundAsync(destPos)
            end)
            streamDone = true
        end)
        local streamDeadline = os.clock() + 0.5
        while state.running and not streamDone and os.clock() < streamDeadline do
            task.wait(0.05)
        end
        local hit = findGroundAt(destPos, destPos.Y, groundParams, 35, 140)
        if hit then
            local landY = hit.Position.Y + 3.2
            root.CFrame = CFrame.lookAt(Vector3.new(destPos.X, landY, destPos.Z), Vector3.new(destPos.X, landY, destPos.Z) + flatLook)
            root.AssemblyLinearVelocity = Vector3.zero
            root.Anchored = false
            return true
        end
        task.wait(0.15)
    end

    local fallbackY = destPos.Y + 3.5
    root.CFrame = CFrame.lookAt(Vector3.new(destPos.X, fallbackY, destPos.Z), Vector3.new(destPos.X, fallbackY, destPos.Z) + flatLook)
    root.AssemblyLinearVelocity = Vector3.zero
    root.Anchored = false
    return false
end

local function walkCourierToPosition(targetPos, arriveDist, labelPrefix)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then
        return false
    end

    local savedWS = hum.WalkSpeed
    hum.WalkSpeed = math.clamp(state.courierSpeed or 40, 16, 80)

    local arrived = false
    local lastMoveAt = 0
    local lastJumpAt = 0
    local lastCheckPos = root.Position
    local stuckSince = os.clock()
    local deadline = os.clock() + 45

    while state.running and state.autoCourier and hum.Parent and root.Parent and hum.Health > 0 and os.clock() < deadline do
        local curPos = root.Position
        local flatDiff = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z)
        local dist = flatDiff.Magnitude
        if dist <= (arriveDist or 5) then
            arrived = true
            break
        end

        if courierStatusLbl and labelPrefix then
            courierStatusLbl.Text = string.format("Status: %s (%d studs)", labelPrefix, math.floor(dist))
        end

        if os.clock() - lastMoveAt >= 0.2 then
            lastMoveAt = os.clock()
            hum:MoveTo(targetPos)
        end

        if (curPos - lastCheckPos).Magnitude > 1.2 then
            lastCheckPos = curPos
            stuckSince = os.clock()
        elseif os.clock() - stuckSince >= 0.65 and os.clock() - lastJumpAt >= 0.8 then
            lastJumpAt = os.clock()
            hum.Jump = true
            stuckSince = os.clock()
        end

        RunService.Heartbeat:Wait()
    end

    if hum.Parent then
        hum:MoveTo(root.Position)
        hum.WalkSpeed = savedWS
    end
    return arrived
end

local function findAnyNearbyPrompt(originPos, maxDist)
    local p = findNearbyCourierPrompt(originPos, maxDist)
    if p then return p end
    local best, bestD = nil, maxDist or 18
    for _, inst in ipairs(workspace:GetDescendants()) do
        if inst:IsA("ProximityPrompt") and inst.Enabled then
            local par = inst.Parent
            local pos = (par and par:IsA("BasePart") and par.Position) or (par and par:IsA("Attachment") and par.WorldPosition)
            if pos then
                local d = (pos - originPos).Magnitude
                if d <= bestD then
                    bestD = d
                    best = inst
                end
            end
        end
    end
    return best
end

local function flyCourierToPosition(targetPos, arriveDist, labelPrefix)
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not hum or not root or hum.Health <= 0 then
        return false
    end

    local groundParams = buildGroundParams(nil, char)
    local savedCollide = {}
    local function setCharNoclip(enabled)
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then
                if enabled then
                    if savedCollide[p] == nil then
                        savedCollide[p] = p.CanCollide
                    end
                    p.CanCollide = false
                elseif savedCollide[p] ~= nil then
                    p.CanCollide = savedCollide[p]
                end
            end
        end
    end

    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    bv.Velocity = Vector3.zero
    bv.Parent = root

    local bg = Instance.new("BodyGyro")
    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
    bg.P = 9e4
    bg.CFrame = root.CFrame
    bg.Parent = root

    local stepConn = RunService.Stepped:Connect(function()
        setCharNoclip(true)
        if hum and hum.Parent then
            hum.PlatformStand = true
            if hum.SeatPart then
                hum.Sit = false
            end
        end
    end)

    pcall(function()
        hum.PlatformStand = true
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
        hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
        if hum.SeatPart then
            hum.Sit = false
        end
    end)

    local arrived = false
    local initDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
    local deadline = os.clock() + math.max(90, initDist / 12)
    local lastStreamAt = 0
    local lastBridgeAt = 0

    local cam = workspace.CurrentCamera
    if cam and hum then
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = hum
    end

    while state.running and state.autoCourier and hum.Parent and root.Parent and hum.Health > 0 and os.clock() < deadline do
        setCharNoclip(true)
        hum.PlatformStand = true
        if hum.SeatPart then
            hum.Sit = false
        end
        if cam and cam.CameraType ~= Enum.CameraType.Custom then
            cam.CameraType = Enum.CameraType.Custom
            cam.CameraSubject = hum
        end
        local curPos = root.Position
        local flatDiff = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z)
        local horizDist = flatDiff.Magnitude
        if horizDist <= (arriveDist or 5) then
            local hit = findGroundAt(targetPos, targetPos.Y, groundParams, 20, 80)
            local landY = hit and (hit.Position.Y + 3.2) or (targetPos.Y + 3.2)
            local dy = landY - curPos.Y
            if math.abs(dy) <= 2.5 then
                arrived = true
                break
            end
            bv.Velocity = Vector3.new(0, math.clamp(dy * 6, -22, 22), 0)
        else
            local dirXZ = flatDiff.Unit
            bg.CFrame = CFrame.lookAt(curPos, curPos + dirXZ)
            local spd = state.courierSpeed or 80
            if horizDist <= 16 then
                spd = math.clamp(horizDist * 1.4, 10, 22)
            elseif horizDist <= 35 then
                spd = math.min(spd, 40)
            end

            if horizDist > 20 and (os.clock() - lastStreamAt >= 0.35) then
                lastStreamAt = os.clock()
                requestForwardStream(curPos, dirXZ)
            end

            -- Hanya teleport jika lubang lebar (>= 60 studs) dan depan juga kosong; lubang kecil cukup melintas mulus tanpa teleport
            local underHit = findGroundAt(curPos, curPos.Y, groundParams, 6, 30)
            local aheadGround = findGroundAt(curPos + dirXZ * 12, curPos.Y, groundParams, 18, 40)
            if not underHit and not aheadGround and (os.clock() - lastBridgeAt >= 2.5) then
                local landHit = nil
                local maxScan = math.min(horizDist, 10000)
                if maxScan >= 100 then
                    landHit = findForwardGround(curPos, dirXZ, groundParams, 60, maxScan, 12, 45, 180, true)
                end
                if landHit then
                    lastBridgeAt = os.clock()
                    local innerHit = findGroundAt(landHit.Position + dirXZ * 12, landHit.Position.Y, groundParams, 18, 40)
                        or findGroundAt(landHit.Position + dirXZ * 6, landHit.Position.Y, groundParams, 18, 40)
                    if innerHit then
                        landHit = innerHit
                    end
                    local tpPos = Vector3.new(landHit.Position.X, landHit.Position.Y + 3.5, landHit.Position.Z)
                    root.CFrame = CFrame.lookAt(tpPos, tpPos + dirXZ)
                end
                bv.Velocity = Vector3.new(dirXZ.X * spd, 0, dirXZ.Z * spd)
            else
                local vy = 0
                if underHit or aheadGround then
                    local groundY = (underHit and aheadGround) and math.max(underHit.Position.Y, aheadGround.Position.Y)
                        or (underHit and underHit.Position.Y)
                        or aheadGround.Position.Y
                    local desiredY = groundY + 3.5
                    vy = math.clamp((desiredY - curPos.Y) * 6, -22, 22)
                end
                bv.Velocity = Vector3.new(dirXZ.X * spd, vy, dirXZ.Z * spd)
            end
        end

        if courierStatusLbl and labelPrefix then
            courierStatusLbl.Text = string.format("Status: %s (%d studs)", labelPrefix, math.floor(horizDist))
        end
        RunService.Heartbeat:Wait()
    end

    bv.Velocity = Vector3.zero
    if stepConn then
        stepConn:Disconnect()
    end
    setCharNoclip(false)
    bv:Destroy()
    bg:Destroy()
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    pcall(function()
        hum.PlatformStand = false
        hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
        hum:SetStateEnabled(Enum.HumanoidStateType.Climbing, true)
    end)
    return arrived
end

task.spawn(function()
    local lastCourierJobAt = 0
    local lastCourierChar = LocalPlayer.Character
    while state.running do
        if state.autoCourier then
            local okCourier, errCourier = pcall(function()
                local curChar = LocalPlayer.Character
                local curHum = curChar and curChar:FindFirstChildOfClass("Humanoid")
                local curRoot = curChar and curChar:FindFirstChild("HumanoidRootPart")
                if curChar ~= lastCourierChar or not curChar or not curHum or not curRoot or curHum.Health <= 0 then
                    lastCourierChar = curChar
                    state.isAutoMoving = false
                    if not curChar or not curHum or not curRoot or curHum.Health <= 0 then
                        if courierStatusLbl then
                            courierStatusLbl.Text = "Status: Karakter mati/reset! Menunggu respawn..."
                        end
                        return
                    end
                    task.wait(0.6)
                end

                local pGuiMenu = LocalPlayer:FindFirstChild("PlayerGui")
                local menuSys = pGuiMenu and pGuiMenu:FindFirstChild("mainMenuSystem")
                local baseFrame = menuSys and menuSys:FindFirstChild("baseFrame")
                if menuSys and menuSys.Enabled and baseFrame and baseFrame.Visible then
                    if courierStatusLbl then
                        courierStatusLbl.Text = "Status: Menunggu menu utama selesai..."
                    end
                    task.wait(0.4)
                    return
                end

                if not isOnCourierTeam() then
                    if os.clock() - lastCourierJobAt >= 1.5 then
                        lastCourierJobAt = os.clock()
                        if courierStatusLbl then
                            courierStatusLbl.Text = "Status: Memilih team Courier..."
                        end
                        selectCourierJob()
                    end
                    task.wait(0.6)
                    return
                end

                if curHum.SeatPart then
                    curHum.Sit = false
                    task.wait(0.15)
                end
                pcall(function()
                    curHum:SetStateEnabled(Enum.HumanoidStateType.Seated, false)
                end)

                local camNow = workspace.CurrentCamera
                if camNow and (camNow.CameraType ~= Enum.CameraType.Custom or camNow.CameraSubject ~= curHum) then
                    camNow.CameraType = Enum.CameraType.Custom
                    camNow.CameraSubject = curHum
                end

                local boxTool, isEquipped = getCourierBoxTool()
                local beamPos, beamObj = findCourierBeamTarget(curChar)

                if beamPos or boxTool then
                    -- Ikuti tanda rute ijo-ijo (Indicateur) dari tujuan ke tujuan berikutnya
                    if boxTool and not isEquipped then
                        pcall(function() curHum:EquipTool(boxTool) end)
                    end
                    local destPos = beamPos
                    local destObj = beamObj
                    if not destPos then
                        local tPos, tObj, tMode = findCourierTargetPos(curRoot.Position)
                        if tMode == "deliver" then
                            destPos, destObj = tPos, tObj
                        end
                    end

                    if destPos then
                        flyCourierToPosition(destPos, 6, "Terbang ikuti rute ijo ke tujuan")
                        -- Pastikan Box terpasang, lalu picu prompt/touch di titik tujuan
                        local bNow, bEq = getCourierBoxTool()
                        if bNow and not bEq then
                            pcall(function() curHum:EquipTool(bNow) end)
                        end
                        curHum:MoveTo(destPos)
                        local prompt = findAnyNearbyPrompt(curRoot.Position, 22)
                        if prompt and prompt.Enabled then
                            pcall(function() prompt.RequiresLineOfSight = false end)
                            triggerBaristaPrompt(prompt)
                        else
                            local touchPart = nil
                            if destObj and destObj.Parent then
                                if destObj:IsA("BasePart") then
                                    touchPart = destObj
                                elseif destObj:IsA("Attachment") and destObj.Parent:IsA("BasePart") then
                                    touchPart = destObj.Parent
                                end
                            end
                            if touchPart and type(firetouchinterest) == "function" then
                                pcall(firetouchinterest, curRoot, touchPart, 0)
                                task.wait(0.05)
                                pcall(firetouchinterest, curRoot, touchPart, 1)
                            end
                        end
                        -- Tunggu hingga rute ijo berpindah ke tujuan berikutnya (maks 1.8s) sebelum memutuskan ambil box baru
                        local nextWaitEnd = os.clock() + 1.8
                        while state.running and state.autoCourier and os.clock() < nextWaitEnd do
                            local nextBeam = findCourierBeamTarget(curChar)
                            if nextBeam and (nextBeam - destPos).Magnitude > 15 then
                                break
                            end
                            task.wait(0.15)
                        end
                        curHum:MoveTo(curRoot.Position)
                    elseif courierStatusLbl then
                        courierStatusLbl.Text = "Status: Memegang Box, menunggu rute ijo berikutnya..."
                    end
                else
                    -- Belum pegang Box -> dekati rak Start Job / Take Packages, diam sebentar, lalu tahan F tanpa terbang ulang
                    local ptPos, ptPart = findNearestCourierPoint(curRoot.Position)
                    if not ptPos then
                        ptPos, ptPart = findCourierTargetPos(curRoot.Position)
                    end
                    if ptPos then
                        local distToPt = Vector3.new(ptPos.X - curRoot.Position.X, 0, ptPos.Z - curRoot.Position.Z).Magnitude
                        if distToPt > 10 then
                            flyCourierToPosition(ptPos, 4, "Terbang ke Start Job / Take Packages")
                        end

                        local prompt = (ptPart and ptPart.Parent and (ptPart:IsA("ProximityPrompt") and ptPart or ptPart:FindFirstChildWhichIsA("ProximityPrompt", true)))
                            or findAnyNearbyPrompt(curRoot.Position, 24)
                        local promptPos = ptPos
                        if prompt and prompt.Parent then
                            local pPar = prompt.Parent
                            if pPar:IsA("BasePart") then
                                promptPos = pPar.Position
                            elseif pPar:IsA("Attachment") then
                                promptPos = pPar.WorldPosition
                            end
                        end

                        -- Jalan pelan hingga <= 5 studs dari prompt lalu berhenti diam agar tombol F tidak kedap-kedip
                        local dPrompt = Vector3.new(promptPos.X - curRoot.Position.X, 0, promptPos.Z - curRoot.Position.Z).Magnitude
                        if dPrompt > 5 then
                            curHum:MoveTo(promptPos)
                            local walkEnd = os.clock() + 1.8
                            while state.running and state.autoCourier and curHum.Health > 0 and os.clock() < walkEnd do
                                if Vector3.new(promptPos.X - curRoot.Position.X, 0, promptPos.Z - curRoot.Position.Z).Magnitude <= 5 then
                                    break
                                end
                                task.wait(0.08)
                            end
                        end
                        curHum:MoveTo(curRoot.Position)
                        curRoot.AssemblyLinearVelocity = Vector3.zero
                        task.wait(0.15)

                        prompt = prompt or findAnyNearbyPrompt(curRoot.Position, 24)
                        if prompt and prompt.Enabled then
                            pcall(function() prompt.RequiresLineOfSight = false end)
                            if Camera and promptPos then
                                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, promptPos)
                            end
                            if courierStatusLbl then
                                courierStatusLbl.Text = string.format("Status: Menekan [%s] Start Job / Take Packages...", tostring(prompt.KeyboardKeyCode.Name))
                            end
                            local hold = math.max(0, prompt.HoldDuration or 0)
                            pcall(function() prompt:InputHoldBegin() end)
                            task.wait(hold + 0.45)
                            pcall(function() prompt:InputHoldEnd() end)
                            -- Tunggu server memberi Box hingga 0.9 detik; jika masih belum dapat (misal prompt tidak terlihat), pakai fireproximityprompt
                            local waitBoxEnd = os.clock() + 0.9
                            while state.running and state.autoCourier and os.clock() < waitBoxEnd do
                                if getCourierBoxTool() or findCourierBeamTarget(curChar) then
                                    break
                                end
                                task.wait(0.1)
                            end
                            if not getCourierBoxTool() and not findCourierBeamTarget(curChar) and prompt.Enabled and type(fireproximityprompt) == "function" then
                                pcall(fireproximityprompt, prompt)
                                task.wait(0.4)
                            end
                        else
                            local pGui = LocalPlayer:FindFirstChild("PlayerGui")
                            local ppGui = pGui and pGui:FindFirstChild("ProximityPrompts")
                            local ppBtn = ppGui and ppGui:FindFirstChild("TextButton", true)
                            if ppBtn and ppBtn.Visible then
                                clickGuiButton(ppBtn)
                            end
                            task.wait(0.35)
                        end
                    elseif courierStatusLbl then
                        courierStatusLbl.Text = "Status: Standby Courier, mencari titik job..."
                    end
                end
            end)
            if not okCourier then
                state.isAutoMoving = false
                if courierStatusLbl then
                    courierStatusLbl.Text = "Error Courier: " .. tostring(errCourier)
                end
            end
        else
            state.isAutoMoving = false
            local c = LocalPlayer.Character
            local h = c and c:FindFirstChildOfClass("Humanoid")
            if h then
                pcall(function()
                    h:SetStateEnabled(Enum.HumanoidStateType.Seated, true)
                end)
            end
        end
        task.wait(0.3)
    end
end)

-- =========================================================================
-- ESP Player (Server) & Teleport ke Player Target
-- =========================================================================
;(function()
    local espFolder = Instance.new("Folder")
    espFolder.Name = "NtoyScript_ESP"
    espFolder.Parent = screenGui

    local espEntries = {}

    local function removePlayerEsp(plr)
        local entry = espEntries[plr]
        if entry then
            if entry.hl then pcall(function() entry.hl:Destroy() end) end
            if entry.bb then pcall(function() entry.bb:Destroy() end) end
            espEntries[plr] = nil
        end
    end

    local function ensurePlayerEsp(plr)
        if not plr or plr == LocalPlayer or not state.running or not state.espPlayers then return end
        local char = plr.Character
        if not char or not char.Parent then
            removePlayerEsp(plr)
            return
        end
        local root = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char:FindFirstChildWhichIsA("BasePart")
        if not root then return end

        local entry = espEntries[plr]
        if not entry or entry.char ~= char or not entry.hl or not entry.hl.Parent or not entry.bb or not entry.bb.Parent then
            removePlayerEsp(plr)
            local hl = Instance.new("Highlight")
            hl.Name = "ESP_HL_" .. plr.Name
            hl.Adornee = char
            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            hl.FillColor = THEME.Accent
            hl.FillTransparency = 0.72
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.OutlineTransparency = 0.1
            hl.Parent = espFolder

            local bb = Instance.new("BillboardGui")
            bb.Name = "ESP_BB_" .. plr.Name
            bb.Adornee = char:FindFirstChild("Head") or root
            bb.Size = UDim2.new(0, 170, 0, 36)
            bb.StudsOffset = Vector3.new(0, 3.2, 0)
            bb.AlwaysOnTop = true
            bb.MaxDistance = 100000
            bb.Parent = espFolder

            local lbl = Instance.new("TextLabel")
            lbl.Size = UDim2.new(1, 0, 1, 0)
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 12
            lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            lbl.TextStrokeTransparency = 0.35
            lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            lbl.Text = plr.Name
            lbl.Parent = bb

            entry = { char = char, hl = hl, bb = bb, lbl = lbl, root = root }
            espEntries[plr] = entry
        end

        local myChar = LocalPlayer.Character
        local myRoot = myChar and (myChar:FindFirstChild("HumanoidRootPart") or myChar:FindFirstChildWhichIsA("BasePart"))
        local distTxt = ""
        if myRoot and root and root.Parent then
            local d = (root.Position - myRoot.Position).Magnitude
            distTxt = string.format(" [%d st]", math.floor(d))
        end
        local nameShow = (plr.DisplayName and plr.DisplayName ~= "" and plr.DisplayName ~= plr.Name)
            and (plr.DisplayName .. " (@" .. plr.Name .. ")")
            or plr.Name
        entry.lbl.Text = nameShow .. distTxt
    end

    applyEspPlayers = function(enabled)
        if not enabled then
            for plr, _ in pairs(espEntries) do
                removePlayerEsp(plr)
            end
            espFolder:ClearAllChildren()
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            ensurePlayerEsp(plr)
        end
    end

    task.spawn(function()
        while state.running do
            if state.espPlayers then
                for _, plr in ipairs(Players:GetPlayers()) do
                    pcall(ensurePlayerEsp, plr)
                end
                for plr, _ in pairs(espEntries) do
                    if not plr.Parent then
                        removePlayerEsp(plr)
                    end
                end
            end
            task.wait(0.2)
        end
    end)

    track(Players.PlayerRemoving:Connect(function(plr)
        removePlayerEsp(plr)
        if espCtx.selectedTpPlayer == plr then
            espCtx.selectedTpPlayer = nil
        end
        if state.running and espCtx.refreshTpPlayerList then
            task.defer(espCtx.refreshTpPlayerList)
        end
    end))

    track(Players.PlayerAdded:Connect(function(plr)
        if state.running then
            if espCtx.refreshTpPlayerList then
                task.defer(espCtx.refreshTpPlayerList)
            end
            if state.espPlayers then
                task.delay(1.0, function()
                    if state.running and state.espPlayers then
                        pcall(ensurePlayerEsp, plr)
                    end
                end)
            end
        end
    end))

    local function teleportToWorldPos(destPos, label, statusLbl)
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not hum or not root or hum.Health <= 0 then
            if statusLbl then
                statusLbl.Text = "Status: Karakter kamu belum siap"
            end
            return
        end

        espCtx.tpToken = (espCtx.tpToken or 0) + 1
        local myToken = espCtx.tpToken

        if statusLbl then
            statusLbl.Text = "Status: Menuju " .. tostring(label) .. "..."
        end

        task.spawn(function()
            local savedCollide = {}
            local function setNoclip(model, enabled)
                if not model then return end
                for _, p in ipairs(model:GetDescendants()) do
                    if p:IsA("BasePart") then
                        if enabled then
                            if savedCollide[p] == nil then
                                savedCollide[p] = p.CanCollide
                            end
                            p.CanCollide = false
                        elseif savedCollide[p] ~= nil then
                            p.CanCollide = savedCollide[p]
                        end
                    end
                end
            end

            local function findTopGround(xzPos, refY, gp, maxSurfaceY)
                local origin = Vector3.new(xzPos.X, refY + 40, xzPos.Z)
                local h = workspace:Raycast(origin, Vector3.new(0, -160, 0), gp)
                if h and h.Normal.Y >= 0.5 and h.Instance and (h.Instance:IsA("Terrain") or h.Instance.CanCollide) then
                    if not maxSurfaceY or h.Position.Y <= maxSurfaceY then
                        return h
                    end
                end
                return findGroundAt(xzPos, refY, gp, 14, 120)
            end

            local seat = hum.SeatPart
            if seat and seat:IsA("VehicleSeat") and not isPassengerSeat(seat) then
                local vehicle = getVehicleRootModel(seat)
                if vehicle and not isIgnoredWorldModel(vehicle) then
                    local gp = buildGroundParams(vehicle, char)
                    local clearance = measureSeatClearance(vehicle, seat)
                    local targetPos = destPos + Vector3.new(4, 0, 0)
                    seat.Anchored = false

                    local bv = Instance.new("BodyVelocity")
                    bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
                    bv.Velocity = Vector3.zero
                    bv.Parent = seat

                    local bg = Instance.new("BodyGyro")
                    bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
                    bg.P = 9e4
                    bg.CFrame = seat.CFrame
                    bg.Parent = seat

                    local stepConn = RunService.Stepped:Connect(function()
                        setNoclip(vehicle, true)
                        setNoclip(char, true)
                    end)

                    -- Sama seperti Pickup RideGO: pasang bv/bg/noclip dulu, lalu teleport ke 100 studs sebelum tujuan dan lanjut jalan mulus
                    local startHoriz = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Magnitude
                    if startHoriz > 110 then
                        local dirToDest = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Unit
                        local prePos = Vector3.new(
                            targetPos.X - dirToDest.X * 100,
                            targetPos.Y,
                            targetPos.Z - dirToDest.Z * 100
                        )
                        if statusLbl then
                            statusLbl.Text = "Status: Teleport ke 100 studs sebelum " .. tostring(label) .. "..."
                        end
                        teleportVehicleSafeToXZ(seat, vehicle, char, prePos, targetPos, gp, clearance)
                        task.wait(0.25)
                        seat.Anchored = false
                    end

                    local lastStreamAt = 0
                    local lastBridgeAt = 0
                    local arrived = false
                    local initDist = Vector3.new(targetPos.X - seat.Position.X, 0, targetPos.Z - seat.Position.Z).Magnitude
                    local deadline = os.clock() + math.max(90, initDist / 12)

                    while espCtx.tpToken == myToken and state.running and hum.Parent and seat.Parent and hum.Health > 0 and os.clock() < deadline do
                        if hum.SeatPart ~= seat then break end
                        local curPos = seat.Position
                        local flatDiff = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z)
                        local horizDist = flatDiff.Magnitude

                        if horizDist <= 8 then
                            local hit = findTopGround(targetPos, math.max(curPos.Y, targetPos.Y), gp, targetPos.Y + 12)
                            if not hit then
                                pcall(function()
                                    LocalPlayer:RequestStreamAroundAsync(targetPos)
                                end)
                                hit = findTopGround(targetPos, math.max(curPos.Y, targetPos.Y), gp, targetPos.Y + 12)
                            end
                            local landY = hit and (hit.Position.Y + clearance + 1.5) or (targetPos.Y + clearance + 1.5)
                            local dy = landY - curPos.Y
                            if curPos.Y >= landY - 0.3 and math.abs(dy) <= 1.5 then
                                arrived = true
                                break
                            end
                            bv.Velocity = Vector3.new(0, math.clamp(dy * 6, -22, 22), 0)
                        else
                            local dirXZ = flatDiff.Unit
                            bg.CFrame = CFrame.lookAt(curPos, curPos + dirXZ)
                            local spd = 80
                            if horizDist <= 16 then
                                spd = math.clamp(horizDist * 1.4, 10, 22)
                            elseif horizDist <= 35 then
                                spd = 40
                            end

                            if horizDist > 20 and (os.clock() - lastStreamAt >= 0.35) then
                                lastStreamAt = os.clock()
                                requestForwardStream(curPos, dirXZ)
                            end

                            local underHit = findGroundAt(curPos, curPos.Y, gp, 6, 30)
                            local aheadGround = findGroundAt(curPos + dirXZ * 12, curPos.Y, gp, 18, 40)
                            if not underHit and not aheadGround and (os.clock() - lastBridgeAt >= 2.5) then
                                local landHit = nil
                                local maxScan = math.min(horizDist, 10000)
                                if maxScan >= 100 then
                                    landHit = findForwardGround(curPos, dirXZ, gp, 60, maxScan, 12, 45, 180, true)
                                end
                                if landHit then
                                    lastBridgeAt = os.clock()
                                    local tpPos = Vector3.new(landHit.Position.X, landHit.Position.Y + clearance + 1.0, landHit.Position.Z)
                                    seat.CFrame = CFrame.lookAt(tpPos, tpPos + dirXZ)
                                end
                                bv.Velocity = Vector3.new(dirXZ.X * spd, 0, dirXZ.Z * spd)
                            else
                                local vy = 0
                                if underHit or aheadGround then
                                    local groundY = (underHit and aheadGround) and math.max(underHit.Position.Y, aheadGround.Position.Y)
                                        or (underHit and underHit.Position.Y)
                                        or aheadGround.Position.Y
                                    local desiredY = groundY + clearance + 1.0
                                    vy = math.clamp((desiredY - curPos.Y) * 6, -22, 22)
                                end
                                bv.Velocity = Vector3.new(dirXZ.X * spd, vy, dirXZ.Z * spd)
                            end
                        end

                        if statusLbl then
                            statusLbl.Text = string.format("Status: Menuju %s (%d studs)", tostring(label), math.floor(horizDist))
                        end
                        RunService.Heartbeat:Wait()
                    end

                    bv.Velocity = Vector3.zero
                    if stepConn then stepConn:Disconnect() end
                    seat.Anchored = true
                    if arrived then
                        local landHit = findTopGround(seat.Position, math.max(seat.Position.Y, targetPos.Y), gp, targetPos.Y + 12)
                        if landHit then
                            local minSafeY = landHit.Position.Y + clearance + 1.8
                            local safePos = Vector3.new(seat.Position.X, math.max(seat.Position.Y, minSafeY), seat.Position.Z)
                            teleportVehicleToSeatPos(vehicle, seat, char, safePos, nil)
                        end
                    end
                    zeroModelPhysics(vehicle, char)
                    setNoclip(vehicle, false)
                    setNoclip(char, false)
                    for _, partName in ipairs({ "HumanoidRootPart", "UpperTorso", "LowerTorso", "Torso", "Head" }) do
                        local cp = char:FindFirstChild(partName)
                        if cp and cp:IsA("BasePart") then
                            cp.CanCollide = true
                        end
                    end
                    local holdUntil = os.clock() + 0.25
                    while state.running and os.clock() < holdUntil do
                        bv.Velocity = Vector3.zero
                        zeroModelPhysics(vehicle, char)
                        RunService.Heartbeat:Wait()
                    end
                    seat.Anchored = false
                    bv:Destroy()
                    bg:Destroy()
                    zeroModelPhysics(vehicle, char)

                    if statusLbl and espCtx.tpToken == myToken then
                        statusLbl.Text = arrived
                            and ("Status: Sampai di " .. tostring(label) .. " (kendaraan)")
                            or ("Status: Perjalanan ke " .. tostring(label) .. " dihentikan")
                    end
                    return
                end
            end

            if hum.SeatPart then
                hum.Sit = false
                task.wait(0.15)
            end

            local gp = buildGroundParams(nil, char)
            local targetPos = destPos + Vector3.new(0, 0, 3)

            local bv = Instance.new("BodyVelocity")
            bv.MaxForce = Vector3.new(1e9, 1e9, 1e9)
            bv.Velocity = Vector3.zero
            bv.Parent = root

            local bg = Instance.new("BodyGyro")
            bg.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
            bg.P = 9e4
            bg.CFrame = root.CFrame
            bg.Parent = root

            local stepConn = RunService.Stepped:Connect(function()
                setNoclip(char, true)
                if hum and hum.Parent then
                    hum.PlatformStand = true
                end
            end)

            pcall(function()
                hum.PlatformStand = true
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
            end)

            local lastStreamAt = 0
            local lastBridgeAt = 0
            local arrived = false
            local initDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
            local deadline = os.clock() + math.max(90, initDist / 12)

            while espCtx.tpToken == myToken and state.running and hum.Parent and root.Parent and hum.Health > 0 and os.clock() < deadline do
                local curPos = root.Position
                local flatDiff = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z)
                local horizDist = flatDiff.Magnitude

                if horizDist <= 5 then
                    local hit = findTopGround(targetPos, math.max(curPos.Y, targetPos.Y), gp, targetPos.Y + 12)
                    if not hit then
                        pcall(function()
                            LocalPlayer:RequestStreamAroundAsync(targetPos)
                        end)
                        hit = findTopGround(targetPos, math.max(curPos.Y, targetPos.Y), gp, targetPos.Y + 12)
                    end
                    local landY = hit and (hit.Position.Y + 4.0) or (targetPos.Y + 4.0)
                    local dy = landY - curPos.Y
                    if curPos.Y >= landY - 0.3 and math.abs(dy) <= 1.5 then
                        arrived = true
                        break
                    end
                    bv.Velocity = Vector3.new(0, math.clamp(dy * 6, -22, 22), 0)
                else
                    local dirXZ = flatDiff.Unit
                    bg.CFrame = CFrame.lookAt(curPos, curPos + dirXZ)
                    local spd = 80
                    if horizDist <= 16 then
                        spd = math.clamp(horizDist * 1.4, 10, 22)
                    elseif horizDist <= 35 then
                        spd = 40
                    end

                    if horizDist > 20 and (os.clock() - lastStreamAt >= 0.35) then
                        lastStreamAt = os.clock()
                        requestForwardStream(curPos, dirXZ)
                    end

                    local underHit = findGroundAt(curPos, curPos.Y, gp, 6, 30)
                    local aheadGround = findGroundAt(curPos + dirXZ * 12, curPos.Y, gp, 18, 40)
                    if not underHit and not aheadGround and (os.clock() - lastBridgeAt >= 2.5) then
                        local landHit = nil
                        local maxScan = math.min(horizDist, 10000)
                        if maxScan >= 100 then
                            landHit = findForwardGround(curPos, dirXZ, gp, 60, maxScan, 12, 45, 180, true)
                        end
                        if landHit then
                            lastBridgeAt = os.clock()
                            local tpPos = Vector3.new(landHit.Position.X, landHit.Position.Y + 3.5, landHit.Position.Z)
                            root.CFrame = CFrame.lookAt(tpPos, tpPos + dirXZ)
                        end
                        bv.Velocity = Vector3.new(dirXZ.X * spd, 0, dirXZ.Z * spd)
                    else
                        local vy = 0
                        if underHit or aheadGround then
                            local groundY = (underHit and aheadGround) and math.max(underHit.Position.Y, aheadGround.Position.Y)
                                or (underHit and underHit.Position.Y)
                                or aheadGround.Position.Y
                            local desiredY = groundY + 3.5
                            vy = math.clamp((desiredY - curPos.Y) * 6, -22, 22)
                        end
                        bv.Velocity = Vector3.new(dirXZ.X * spd, vy, dirXZ.Z * spd)
                    end
                end

                if statusLbl then
                    statusLbl.Text = string.format("Status: Menuju %s (%d studs)", tostring(label), math.floor(horizDist))
                end
                RunService.Heartbeat:Wait()
            end

            bv.Velocity = Vector3.zero
            if stepConn then stepConn:Disconnect() end
            if arrived then
                local landHit = findTopGround(root.Position, math.max(root.Position.Y, targetPos.Y), gp, targetPos.Y + 12)
                if landHit and root.Position.Y < landHit.Position.Y + 3.8 then
                    local safePos = Vector3.new(root.Position.X, landHit.Position.Y + 4.0, root.Position.Z)
                    root.CFrame = CFrame.new(safePos) * root.CFrame.Rotation
                end
            end
            setNoclip(char, false)
            bv:Destroy()
            bg:Destroy()
            root.AssemblyLinearVelocity = Vector3.zero
            root.AssemblyAngularVelocity = Vector3.zero
            pcall(function()
                hum.PlatformStand = false
                hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, true)
            end)

            if statusLbl and espCtx.tpToken == myToken then
                statusLbl.Text = arrived
                    and ("Status: Sampai di " .. tostring(label))
                    or ("Status: Perjalanan ke " .. tostring(label) .. " dihentikan")
            end
        end)
    end

    local function teleportToTargetPlayer(plr)
        if not plr or not plr.Parent then
            espCtx.tpStatusLbl.Text = "Status: Player target tidak valid / sudah keluar"
            return
        end
        local targetChar = plr.Character
        local targetRoot = targetChar and (targetChar:FindFirstChild("HumanoidRootPart") or targetChar:FindFirstChildWhichIsA("BasePart"))
        if not targetRoot then
            espCtx.tpStatusLbl.Text = "Status: Karakter " .. plr.Name .. " belum termuat"
            return
        end
        teleportToWorldPos(targetRoot.Position, plr.Name, espCtx.tpStatusLbl)
    end

    espCtx.tpExecBtn.MouseButton1Click:Connect(function()
        if not espCtx.selectedTpPlayer then
            espCtx.tpStatusLbl.Text = "Status: Pilih player dulu di dropdown!"
            return
        end
        teleportToTargetPlayer(espCtx.selectedTpPlayer)
    end)

    local function getInstPos(inst)
        if not inst then return nil end
        if inst:IsA("BasePart") then return inst.Position end
        if inst:IsA("Attachment") then return inst.WorldPosition end
        if inst:IsA("Vector3Value") then return inst.Value end
        if inst:IsA("CFrameValue") then return inst.Value.Position end
        if inst:IsA("Model") then
            if inst.PrimaryPart then return inst.PrimaryPart.Position end
            local bp = inst:FindFirstChildWhichIsA("BasePart", true)
            if bp then return bp.Position end
        end
        return nil
    end

    local function scanGameLocations()
        local list = {}
        local function addLoc(name, pos)
            if not name or name == "" or not pos then return end
            for _, item in ipairs(list) do
                if (item.Pos - pos).Magnitude < 25 then
                    return
                end
            end
            table.insert(list, { Name = name, Pos = pos })
        end

        -- Lokasi tetap yang sudah diketahui
        addLoc("Cafe Barista", Vector3.new(-5000.0, 5.3, -755.0))

        -- Folder Job_Point (Courier, dll)
        local jobPoint = workspace:FindFirstChild("Job_Point")
        if jobPoint then
            for _, child in ipairs(jobPoint:GetChildren()) do
                addLoc("Job: " .. child.Name, getInstPos(child))
            end
        end

        -- Landmark / Bangunan / Folder umum di Workspace
        local folderNames = {
            "Locations", "Places", "Waypoints", "TeleportPoints", "Teleports",
            "FastTravel", "Spawns", "JobPoints", "Destinations",
        }
        for _, fn in ipairs(folderNames) do
            local folder = workspace:FindFirstChild(fn)
            if folder then
                for _, child in ipairs(folder:GetChildren()) do
                    addLoc(child.Name, getInstPos(child))
                end
            end
        end

        local singleModels = {
            { "ModificationGarage", "Bengkel / Modifikasi" },
            { "Dealership", "Dealership" },
            { "VEHICLE_DISPLAY_DEALER", "Dealer Kendaraan" },
            { "BaristaJob", "Cafe Barista" },
        }
        for _, pair in ipairs(singleModels) do
            local m = workspace:FindFirstChild(pair[1])
            if m then
                addLoc(pair[2], getInstPos(m))
            end
        end

        -- SpawnLocation, BillboardGui penanda tempat, & ProximityPrompt lokasi di Workspace
        local spawnIdx = 0
        for _, desc in ipairs(workspace:GetDescendants()) do
            if desc:IsA("SpawnLocation") then
                spawnIdx = spawnIdx + 1
                local sName = (desc.Name ~= "SpawnLocation" and desc.Name ~= "") and desc.Name or ("Spawn #" .. tostring(spawnIdx))
                addLoc("Spawn: " .. sName, desc.Position)
            elseif desc:IsA("BillboardGui") and desc.Parent and not desc:FindFirstAncestor("Players") then
                local lbl = desc:FindFirstChildWhichIsA("TextLabel", true)
                local txt = lbl and string.gsub(tostring(lbl.Text or ""), "^%s*(.-)%s*$", "%1") or ""
                if txt ~= "" and #txt <= 40 then
                    local low = string.lower(txt)
                    if not low:find("member", 1, true)
                        and not low:find("level", 1, true)
                        and not low:find("rp.", 1, true)
                        and not low:find("studs", 1, true)
                        and not low:find("hp", 1, true) then
                        local pos = getInstPos(desc.Parent)
                        if pos then
                            addLoc(txt, pos)
                        end
                    end
                end
            elseif desc:IsA("ProximityPrompt") and desc.Parent and not desc:FindFirstAncestor("Players") then
                local objTxt = string.gsub(tostring(desc.ObjectText or ""), "^%s*(.-)%s*$", "%1")
                local actTxt = string.gsub(tostring(desc.ActionText or ""), "^%s*(.-)%s*$", "%1")
                local label = (objTxt ~= "" and objTxt) or actTxt
                if label ~= "" and #label <= 40 then
                    local low = string.lower(label)
                    if not low:find("sit", 1, true)
                        and not low:find("drive", 1, true)
                        and not low:find("enter", 1, true)
                        and not low:find("exit", 1, true)
                        and not low:find("seat", 1, true)
                        and not low:find("passenger", 1, true)
                        and not low:find("duduk", 1, true)
                        and not low:find("naik", 1, true) then
                        local pos = getInstPos(desc.Parent)
                        if pos then
                            addLoc(label, pos)
                        end
                    end
                end
            end
        end

        table.sort(list, function(a, b)
            return string.lower(a.Name) < string.lower(b.Name)
        end)
        return list
    end

    espCtx.refreshLocationList = function()
        local scroll = espCtx.locListScroll
        if not scroll then return 0 end
        for _, ch in ipairs(scroll:GetChildren()) do
            if ch:IsA("TextButton") then
                ch:Destroy()
            end
        end

        local locations = scanGameLocations()
        for idx, loc in ipairs(locations) do
            local rowBtn = Instance.new("TextButton")
            rowBtn.Name = string.format("%03d_%s", idx, loc.Name)
            rowBtn.Size = UDim2.new(1, 0, 0, 24)
            rowBtn.BackgroundColor3 = THEME.CardInner
            rowBtn.Text = "  " .. loc.Name
            rowBtn.TextXAlignment = Enum.TextXAlignment.Left
            rowBtn.TextColor3 = THEME.Text
            rowBtn.Font = Enum.Font.GothamSemibold
            rowBtn.TextSize = 11
            rowBtn.TextTruncate = Enum.TextTruncate.AtEnd
            rowBtn.Parent = scroll
            addCorner(rowBtn, 5)
            addStroke(rowBtn, THEME.Border, 1, 0.3)
            rowBtn.MouseButton1Click:Connect(function()
                espCtx.selectedLoc = loc
                if espCtx.setLocDropdownOpen then
                    espCtx.setLocDropdownOpen(false)
                end
                if espCtx.locStatusLbl then
                    espCtx.locStatusLbl.Text = string.format("Lokasi dipilih: %s (%d, %d, %d)", loc.Name, math.floor(loc.Pos.X), math.floor(loc.Pos.Y), math.floor(loc.Pos.Z))
                end
            end)
        end
        if espCtx.updateLocDropText then
            espCtx.updateLocDropText()
        end
        return #locations
    end

    if espCtx.locExecBtn then
        espCtx.locExecBtn.MouseButton1Click:Connect(function()
            if not espCtx.selectedLoc then
                espCtx.locStatusLbl.Text = "Status: Pilih lokasi dulu di dropdown!"
                return
            end
            teleportToWorldPos(espCtx.selectedLoc.Pos, espCtx.selectedLoc.Name, espCtx.locStatusLbl)
        end)
    end

    espCtx.refreshLocationList()
end)()

-- =========================================================================
-- Auto Disconnect Saat Owner / Moderator / Staff / Akses Ban Terdeteksi
-- =========================================================================
;(function()
local staffLeaveTriggered = false
local STAFF_KEYWORDS = {
    "owner", "co-owner", "coowner", "founder", "creator",
    "moderator", "mod", "admin", "administrator", "staff",
    "developer", "dev", "head admin", "lead", "manager",
    "ban", "enforcer", "trial mod", "junior mod", "senior mod",
}

local function hasStaffKeyword(str)
    if type(str) ~= "string" or str == "" then return false end
    local lower = string.lower(str)
    for _, kw in ipairs(STAFF_KEYWORDS) do
        if kw == "mod" or kw == "dev" or kw == "ban" then
            if string.match(lower, "%f[%a]" .. kw .. "%f[%A]") then
                return true
            end
        elseif string.find(lower, kw, 1, true) then
            return true
        end
    end
    return false
end

local function isPlayerStaffOrOwner(plr)
    if not plr or plr == LocalPlayer then return false, nil end

    if game.CreatorType == Enum.CreatorType.User and plr.UserId == game.CreatorId then
        return true, "Game Owner"
    end

    if game.CreatorType == Enum.CreatorType.Group and game.CreatorId > 0 then
        local okRank, rank = pcall(function() return plr:GetRankInGroup(game.CreatorId) end)
        if okRank and type(rank) == "number" and rank >= 200 then
            return true, "Group Rank " .. tostring(rank)
        end
        local okRole, role = pcall(function() return plr:GetRoleInGroup(game.CreatorId) end)
        if okRole and hasStaffKeyword(role) then
            return true, "Group Role: " .. tostring(role)
        end
    end

    if plr.Team and hasStaffKeyword(plr.Team.Name) then
        return true, "Team: " .. tostring(plr.Team.Name)
    end

    local okAttr, attrs = pcall(function() return plr:GetAttributes() end)
    if okAttr and type(attrs) == "table" then
        for k, v in pairs(attrs) do
            if hasStaffKeyword(tostring(k)) and (v == true or (type(v) == "number" and v > 0)) then
                return true, "Attribute: " .. tostring(k)
            end
            if type(v) == "string" and hasStaffKeyword(v) then
                return true, "Attribute " .. tostring(k) .. ": " .. v
            end
        end
    end

    for _, child in ipairs(plr:GetDescendants()) do
        if child:IsA("BoolValue") and child.Value and hasStaffKeyword(child.Name) then
            return true, "Value: " .. child.Name
        elseif child:IsA("StringValue") and hasStaffKeyword(child.Value) then
            return true, child.Name .. ": " .. child.Value
        end
    end

    return false, nil
end

local function triggerStaffDisconnect(plr, reasonText)
    if staffLeaveTriggered or not state.running or not state.antiStaff then return end
    staffLeaveTriggered = true
    warn(string.format("[NtoyScript Anti-Staff] Terdeteksi %s (%s) -> Keluar & Disconnect!", tostring(plr.Name), tostring(reasonText)))

    -- Matikan autoRejoin & seluruh farm agar tidak otomatis masuk lagi ke server yang ada staff
    state.autoRejoin = false
    state.autoRideGo = false
    state.autoBarista = false
    state.autoCourier = false
    state.autoSpawn = false
    state.running = false

    pcall(function()
        LocalPlayer:Kick(string.format("[NtoyScript Anti-Staff] Terdeteksi %s (%s). Koneksi diputus demi keamanan.", tostring(plr.Name), tostring(reasonText)))
    end)
    task.delay(1.5, function()
        pcall(function()
            game:Shutdown()
        end)
    end)
end

checkAllPlayersForStaff = function()
    if not state.running or not state.antiStaff or staffLeaveTriggered then return end
    for _, plr in ipairs(Players:GetPlayers()) do
        local isStaff, reasonText = isPlayerStaffOrOwner(plr)
        if isStaff then
            triggerStaffDisconnect(plr, reasonText)
            return
        end
    end
end

track(Players.PlayerAdded:Connect(function(plr)
    if state.running and state.antiStaff then
        task.defer(function()
            if not state.running or not state.antiStaff then return end
            local isStaff, reasonText = isPlayerStaffOrOwner(plr)
            if isStaff then
                triggerStaffDisconnect(plr, reasonText)
            end
        end)
        task.delay(2.0, function()
            if plr and plr.Parent and state.running and state.antiStaff then
                local isStaff, reasonText = isPlayerStaffOrOwner(plr)
                if isStaff then
                    triggerStaffDisconnect(plr, reasonText)
                end
            end
        end)
    end
end))

task.spawn(function()
    while state.running do
        if state.antiStaff and not staffLeaveTriggered then
            pcall(checkAllPlayersForStaff)
        end
        task.wait(5)
    end
end)
end)()

local rejoining = false
local teleportFailed = false
track(TeleportService.TeleportInitFailed:Connect(function()
    teleportFailed = true
end))

local function isDisconnectedNow()
    local okErr, hasErr = pcall(function()
        local msg = GuiService:GetErrorMessage()
        return type(msg) == "string" and msg ~= ""
    end)
    return okErr and hasErr
end

local function tryRejoinServer()
    if rejoining or not state.running or not state.autoRejoin then
        return
    end
    rejoining = true
    pcall(saveConfig)

    local qot = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
    if type(qot) == "function" and not env.NtoyScriptQueued then
        env.NtoyScriptQueued = true
        local savedCode = string.gsub(tostring(state.privateServerCode or ""), '"', '\\"')
        local payload = string.format(
            'pcall(function() if type(getgenv)=="function" then getgenv().NtoyScriptPSCode="%s"; getgenv().NtoyScriptJustRejoined=true end end)\nloadstring(game:HttpGet("https://raw.githubusercontent.com/Azizdnto/NtoyScript/refs/heads/main/main.lua"))()',
            savedCode
        )
        pcall(qot, payload)
    end

    task.spawn(function()
        local attempt = 0
        local isPrivate = (game.PrivateServerId ~= nil and game.PrivateServerId ~= "")
        while state.running and state.autoRejoin do
            attempt = attempt + 1
            teleportFailed = false
            pcall(function()
                if attempt == 1 and not isPrivate and game.JobId ~= "" then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
                else
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end
            end)
            task.wait(3)
            if not teleportFailed and not isDisconnectedNow() then
                break
            end
        end
        rejoining = false
    end)
end

track(GuiService.ErrorMessageChanged:Connect(function(msg)
    if state.running and state.autoRejoin and msg and msg ~= "" then
        tryRejoinServer()
    end
end))

task.spawn(function()
    if env.NtoyScriptJustRejoined and state.privateServerCode ~= "" and (game.PrivateServerId == nil or game.PrivateServerId == "") then
        env.NtoyScriptJustRejoined = false
        task.wait(4)
        if state.running and state.privateServerCode ~= "" then
            joinInGamePrivateServer(state.privateServerCode)
        end
    end
end)

-- Anti-AFK (menonaktifkan listener LocalPlayer.Idled tanpa VirtualInputManager/VirtualUser)
local disabledIdledConns = {}
applyAntiAfk = function(enabled)
    if enabled then
        if type(getconnections) == "function" then
            local ok, list = pcall(getconnections, LocalPlayer.Idled)
            if ok and type(list) == "table" then
                for _, conn in ipairs(list) do
                    if conn and conn.Function and type(conn.Disable) == "function" then
                        pcall(function()
                            conn:Disable()
                            table.insert(disabledIdledConns, conn)
                        end)
                    end
                end
            end
        end
    else
        for _, conn in ipairs(disabledIdledConns) do
            if conn and type(conn.Enable) == "function" then
                pcall(function()
                    conn:Enable()
                end)
            end
        end
        table.clear(disabledIdledConns)
    end
end

track(LocalPlayer.Idled:Connect(function()
    if state.running and state.antiAfk then
        applyAntiAfk(true)
        if type(mousemoverel) == "function" then
            pcall(mousemoverel, 1, 0)
            task.wait(0.05)
            pcall(mousemoverel, -1, 0)
        end
    end
end))

-- Fake Username (Lokal Client-Side)
local fakeNameOriginals = setmetatable({}, { __mode = "k" })
local lastAppliedFakeName = nil

local function replaceCaseInsensitive(str, target, repl)
    if not target or target == "" then return str end
    local lowerStr = string.lower(str)
    local lowerTarget = string.lower(target)
    local out = {}
    local idx = 1
    while true do
        local s, e = string.find(lowerStr, lowerTarget, idx, true)
        if not s then
            table.insert(out, string.sub(str, idx))
            break
        end
        table.insert(out, string.sub(str, idx, s - 1))
        table.insert(out, repl)
        idx = e + 1
    end
    return table.concat(out)
end

local function spoofTextInstance(inst, enabled, fakeName)
    if not inst or inst == fakeNameBox then return end
    if not (inst:IsA("TextLabel") or inst:IsA("TextButton")) then return end
    local cur = inst.Text
    if type(cur) ~= "string" or cur == "" then return end

    if enabled then
        local orig = fakeNameOriginals[inst]
        local realName = LocalPlayer.Name
        local realDisp = LocalPlayer.DisplayName
        if orig then
            local updated = replaceCaseInsensitive(orig, realName, fakeName)
            if realDisp ~= "" and string.lower(realDisp) ~= string.lower(realName) then
                updated = replaceCaseInsensitive(updated, realDisp, fakeName)
            end
            if inst.Text ~= updated then
                inst.Text = updated
            end
        else
            local lowerCur = string.lower(cur)
            if string.find(lowerCur, string.lower(realName), 1, true)
                or (realDisp ~= "" and string.find(lowerCur, string.lower(realDisp), 1, true)) then
                fakeNameOriginals[inst] = cur
                local updated = replaceCaseInsensitive(cur, realName, fakeName)
                if realDisp ~= "" and string.lower(realDisp) ~= string.lower(realName) then
                    updated = replaceCaseInsensitive(updated, realDisp, fakeName)
                end
                if inst.Text ~= updated then
                    inst.Text = updated
                end
            elseif lastAppliedFakeName and lastAppliedFakeName ~= "" and string.find(lowerCur, string.lower(lastAppliedFakeName), 1, true) then
                local updated = replaceCaseInsensitive(cur, lastAppliedFakeName, fakeName)
                if inst.Text ~= updated then
                    inst.Text = updated
                end
            end
        end
    elseif fakeNameOriginals[inst] ~= nil then
        inst.Text = fakeNameOriginals[inst]
        fakeNameOriginals[inst] = nil
    end
end

applyFakeUsername = function(enabled)
    local fake = (state.fakeName and state.fakeName ~= "") and state.fakeName or "NtoyPlayer"
    if profileNameLbl and profileNameLbl.Parent then
        profileNameLbl.Text = enabled and fake or LocalPlayer.Name
    end

    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.DisplayName = enabled and fake or LocalPlayer.DisplayName
    end

    local roots = { LocalPlayer:FindFirstChild("PlayerGui"), workspace }
    pcall(function() table.insert(roots, CoreGui) end)
    for _, rootContainer in ipairs(roots) do
        if rootContainer then
            for _, desc in ipairs(rootContainer:GetDescendants()) do
                if desc:IsA("TextLabel") or desc:IsA("TextButton") then
                    spoofTextInstance(desc, enabled, fake)
                end
            end
        end
    end
    lastAppliedFakeName = enabled and fake or nil
end

do
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if pGui then
        track(pGui.DescendantAdded:Connect(function(desc)
            if state.running and state.fakeNameEnabled and (desc:IsA("TextLabel") or desc:IsA("TextButton")) then
                task.defer(function()
                    if state.running and state.fakeNameEnabled then
                        local fake = (state.fakeName and state.fakeName ~= "") and state.fakeName or "NtoyPlayer"
                        spoofTextInstance(desc, true, fake)
                    end
                end)
            end
        end))
    end
    track(LocalPlayer.CharacterAdded:Connect(function(newChar)
        if state.running and state.fakeNameEnabled then
            local hum = newChar:WaitForChild("Humanoid", 5)
            if hum and state.fakeNameEnabled then
                local fake = (state.fakeName and state.fakeName ~= "") and state.fakeName or "NtoyPlayer"
                hum.DisplayName = fake
            end
        end
    end))
end

applyAntiAfk(state.antiAfk)
pcall(loadConfig, true)
configInitialized = true
pcall(writeAutosaveNow)

-- Auto klik PLAY (Home -> Join Game & Teams -> Play) saat Auto Rejoin aktif & fitur tersimpan menyala
local function isGuiChainVisible(inst)
    local cur = inst
    while cur and cur ~= game do
        if cur:IsA("ScreenGui") then
            if not cur.Enabled then return false end
            break
        elseif cur:IsA("GuiObject") then
            if not cur.Visible then return false end
        end
        cur = cur.Parent
    end
    return true
end

local function findVisibleMenuPlayButton()
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return nil end

    -- Prioritaskan tombol PLAY resmi di mainMenuSystem (bukan tombol tab sidebar)
    local menuSys = pGui:FindFirstChild("mainMenuSystem")
    if menuSys and menuSys:IsA("ScreenGui") and menuSys.Enabled then
        local baseFrame = menuSys:FindFirstChild("baseFrame")
        if baseFrame and isGuiChainVisible(baseFrame) then
            local homePlay = baseFrame:FindFirstChild("homeFrame")
            homePlay = homePlay and homePlay:FindFirstChild("playFrame")
            homePlay = homePlay and homePlay:FindFirstChild("applySelect")
            if homePlay and homePlay:IsA("GuiButton") and isGuiChainVisible(homePlay) then
                return homePlay
            end
            local deployBtn = baseFrame:FindFirstChild("playFrame")
            deployBtn = deployBtn and deployBtn:FindFirstChild("deploySelect")
            if deployBtn and deployBtn:IsA("GuiButton") and isGuiChainVisible(deployBtn) then
                return deployBtn
            end
        end
    end

    for _, sg in ipairs(pGui:GetChildren()) do
        if sg ~= screenGui and sg:IsA("ScreenGui") and sg.Enabled then
            for _, desc in ipairs(sg:GetDescendants()) do
                if desc:IsA("GuiButton") and isGuiChainVisible(desc) and desc.AbsoluteSize.X >= 80 and desc.AbsoluteSize.Y >= 25
                    and not desc:FindFirstAncestor("sideBarSelection") then
                    local txt = ""
                    if desc:IsA("TextButton") and type(desc.Text) == "string" and desc.Text ~= "" then
                        txt = desc.Text
                    else
                        local lbl = desc:FindFirstChildWhichIsA("TextLabel", true)
                        if lbl and type(lbl.Text) == "string" then
                            txt = lbl.Text
                        end
                    end
                    local up = string.upper(txt)
                    local isPlayWord = up:find("PLAY", 1, true) or up:find("MAIN", 1, true)
                    local isBlockedWord = up:find("LOW DEVICE", 1, true) or up:find("PERANGKAT RENDAH", 1, true)
                        or up:find("DISPLAY", 1, true) or up:find("PLAYER", 1, true) or up:find("PEMAIN", 1, true)
                    if isPlayWord and not isBlockedWord then
                        return desc
                    end
                end
            end
        end
    end
    return nil
end

task.spawn(function()
    if not (state.running and state.autoRejoin and (state.autoRideGo or state.autoBarista or state.autoCourier or state.autoSpawn or env.NtoyScriptJustRejoined)) then
        return
    end
    local deadline = os.clock() + 25
    local noPlayCount = 0
    while state.running and state.autoRejoin and os.clock() < deadline do
        if state.autoRideGo and not isOnRideGoTeam() then
            pcall(selectRideGoJob)
        elseif state.autoCourier and not isOnCourierTeam() then
            pcall(selectCourierJob)
        end
        local playBtn = findVisibleMenuPlayButton()
        if playBtn then
            noPlayCount = 0
            fireButtonSignals(playBtn, true)
            task.wait(0.6)
        else
            noPlayCount = noPlayCount + 1
            if LocalPlayer.Team ~= nil and noPlayCount >= 3 then
                break
            end
            task.wait(0.4)
        end
    end
    -- Pastikan tidak ada sisa BlurEffect menu & kamera kembali mengikuti karakter (tidak nyangkut di langit)
    for _, svc in ipairs({ game:GetService("Lighting"), workspace.CurrentCamera }) do
        if svc then
            for _, eff in ipairs(svc:GetChildren()) do
                if (eff:IsA("BlurEffect") or eff:IsA("DepthOfFieldEffect")) and eff.Enabled then
                    eff.Enabled = false
                end
            end
        end
    end
    local cam = workspace.CurrentCamera
    local c = LocalPlayer.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    if cam and h then
        cam.CameraType = Enum.CameraType.Custom
        cam.CameraSubject = h
    end
end)

switchTab("Main")

env.NtoyScript = {
    State = state,
    Spawn = spawnMotor,
    Despawn = despawnMotor,
    Cleanup = cleanup,
}

print("[NtoyScript] Control Center UI loaded!")

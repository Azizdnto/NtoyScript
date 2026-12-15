-- NtoyScript | Auto Barista (Drag Drive Simulator)
-- Standalone script di folder games/ (Aman, Tanpa Hook / Anti-Cheat Safe)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local PathfindingService = game:GetService("PathfindingService")
local CoreGui = game:GetService("CoreGui")
local TeleportService = game:GetService("TeleportService")
local GuiService = game:GetService("GuiService")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local env = (type(getgenv) == "function" and getgenv()) or _G

if env.NtoyBarista and type(env.NtoyBarista.Cleanup) == "function" then
    pcall(env.NtoyBarista.Cleanup)
end

-- Lokasi utama Barista Cafe dari workspace Drag Drive Simulator
local CAFE_START_POS = Vector3.new(-4989.8, 5.3, -715.0)
local CAFE_CENTER_POS = Vector3.new(-5000.0, 5.3, -755.0)

local baristaAssets = ReplicatedStorage:FindFirstChild("BaristaAssets")
local baristaEvents = baristaAssets and baristaAssets:FindFirstChild("Events")
local baristaEvent = baristaEvents and baristaEvents:FindFirstChild("BaristaEvent")

local state = {
    running = true,
    minimized = false,
    visible = true,
    activeTab = "Barista",
    autoBarista = false,
    autoCleanTables = true,
    autoRestock = true,
    autoTeleportCafe = false,
    noclipWalk = false,
    walkSpeed = 16,
    antiAfk = true,
    autoRejoin = false,
    isWalking = false,
    tasksDone = 0,
}

local connections = {}
local function track(conn)
    table.insert(connections, conn)
    return conn
end

local THEME = {
    Bg = Color3.fromRGB(13, 17, 26),
    Sidebar = Color3.fromRGB(16, 21, 32),
    Card = Color3.fromRGB(22, 28, 42),
    CardInner = Color3.fromRGB(18, 23, 35),
    Input = Color3.fromRGB(14, 18, 28),
    Border = Color3.fromRGB(36, 46, 68),
    Accent = Color3.fromRGB(245, 158, 11),
    AccentDark = Color3.fromRGB(66, 44, 16),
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
            if okParent then return end
        end
    end
    local okCore = pcall(function()
        gui.Parent = CoreGui
    end)
    if okCore then return end
    gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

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
    lbl.TextColor3 = props.TextColor3 or THEME.Text
    lbl.Font = props.Font or Enum.Font.Gotham
    lbl.TextSize = props.TextSize or 13
    lbl.TextXAlignment = props.XAlign or Enum.TextXAlignment.Left
    lbl.TextYAlignment = props.YAlign or Enum.TextYAlignment.Center
    lbl.TextWrapped = props.Wrapped or false
    lbl.Text = props.Text or ""
    lbl.Size = props.Size or UDim2.new(1, 0, 0, 20)
    lbl.Position = props.Position or UDim2.new(0, 0, 0, 0)
    lbl.Parent = parent
    return lbl
end

local function createPill(parent, text, textColor, width)
    local pill = Instance.new("Frame")
    pill.Size = UDim2.new(0, width or 72, 0, 24)
    pill.BackgroundColor3 = THEME.CardInner
    pill.Parent = parent
    addCorner(pill, 12)
    addStroke(pill, THEME.Border, 1, 0.2)
    local lbl = makeLabel(pill, {
        Text = text,
        TextColor3 = textColor or THEME.Muted,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    })
    return pill, lbl
end

-- Build ScreenGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NtoyScriptBaristaUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
attachGui(screenGui)

local window = Instance.new("Frame")
window.Name = "MainWindow"
window.Size = UDim2.new(0, 640, 0, 420)
window.Position = UDim2.new(0.5, -260, 0.5, -180)
window.BackgroundColor3 = THEME.Bg
window.ClipsDescendants = true
window.Parent = screenGui
addCorner(window, 12)
addStroke(window, THEME.Border, 1.5, 0)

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

local logoBadge = Instance.new("Frame")
logoBadge.Size = UDim2.new(0, 28, 0, 28)
logoBadge.Position = UDim2.new(0, 14, 0.5, -14)
logoBadge.BackgroundColor3 = THEME.AccentDark
logoBadge.Parent = topBar
addCorner(logoBadge, 8)
addStroke(logoBadge, THEME.Accent, 1.2, 0.2)

makeLabel(logoBadge, {
    Text = "B",
    TextColor3 = THEME.Accent,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    XAlign = Enum.TextXAlignment.Center,
    Size = UDim2.new(1, 0, 1, 0),
})

makeLabel(topBar, {
    Text = "NtoyScript | Barista",
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    Size = UDim2.new(0, 180, 1, 0),
    Position = UDim2.new(0, 50, 0, 0),
})

local pillsHolder = Instance.new("Frame")
pillsHolder.Size = UDim2.new(0, 220, 1, 0)
pillsHolder.Position = UDim2.new(1, -305, 0, 0)
pillsHolder.BackgroundTransparency = 1
pillsHolder.Parent = topBar

local pillsLayout = Instance.new("UIListLayout")
pillsLayout.FillDirection = Enum.FillDirection.Horizontal
pillsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
pillsLayout.VerticalAlignment = Enum.VerticalAlignment.Center
pillsLayout.Padding = UDim.new(0, 6)
pillsLayout.Parent = pillsHolder

local _, fpsLbl = createPill(pillsHolder, "60 FPS", THEME.Green, 68)
local _, pingLbl = createPill(pillsHolder, "0 MS", THEME.Accent, 64)

local function makeWinBtn(symbol, offsetX, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 26, 0, 26)
    btn.Position = UDim2.new(1, offsetX, 0.5, -13)
    btn.BackgroundTransparency = 1
    btn.Text = symbol
    btn.TextColor3 = THEME.Muted
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Parent = topBar
    addCorner(btn, 6)
    btn.MouseEnter:Connect(function()
        btn.BackgroundTransparency = 0
        btn.BackgroundColor3 = THEME.Card
        btn.TextColor3 = THEME.Text
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundTransparency = 1
        btn.TextColor3 = THEME.Muted
    end)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

-- Drag window
do
    local dragging, dragStart, startPos
    topBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = window.Position
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            window.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

-- Sidebar
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 170, 1, -48)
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

local navList = Instance.new("Frame")
navList.Size = UDim2.new(1, -20, 1, -80)
navList.Position = UDim2.new(0, 10, 0, 14)
navList.BackgroundTransparency = 1
navList.Parent = sidebar

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 4)
navLayout.Parent = navList

local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, -20, 0, 52)
profileCard.Position = UDim2.new(0, 10, 1, -62)
profileCard.BackgroundColor3 = THEME.CardInner
profileCard.Parent = sidebar
addCorner(profileCard, 10)
addStroke(profileCard, THEME.Border, 1, 0.25)

makeLabel(profileCard, {
    Text = LocalPlayer.DisplayName,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    Size = UDim2.new(1, -20, 0, 16),
    Position = UDim2.new(0, 10, 0, 8),
})

makeLabel(profileCard, {
    Text = "Drag Drive Simulator",
    TextColor3 = THEME.Accent,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    Size = UDim2.new(1, -20, 0, 14),
    Position = UDim2.new(0, 10, 0, 26),
})

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -170, 1, -48)
contentArea.Position = UDim2.new(0, 170, 0, 48)
contentArea.BackgroundColor3 = THEME.Bg
contentArea.BorderSizePixel = 0
contentArea.Parent = window

local pages, navButtons = {}, {}

local function switchTab(tabName)
    state.activeTab = tabName
    for name, info in pairs(navButtons) do
        local active = (name == tabName)
        info.Button.BackgroundColor3 = active and THEME.Card or THEME.Sidebar
        info.Button.BackgroundTransparency = active and 0 or 1
        info.Label.TextColor3 = active and THEME.Text or THEME.Muted
        info.Icon.TextColor3 = active and THEME.Accent or THEME.Muted
        info.Indicator.Visible = active
        info.Stroke.Transparency = active and 0.25 or 1
    end
    for name, page in pairs(pages) do
        page.Visible = (name == tabName)
    end
end

local function createTab(name, iconChar, titleText, subtitleText)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = THEME.Card
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.Parent = navList
    addCorner(btn, 8)
    local stroke = addStroke(btn, THEME.Border, 1, 1)

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 3, 0, 18)
    indicator.Position = UDim2.new(0, 0, 0.5, -9)
    indicator.BackgroundColor3 = THEME.Accent
    indicator.BorderSizePixel = 0
    indicator.Visible = false
    indicator.Parent = btn
    addCorner(indicator, 2)

    local icon = makeLabel(btn, {
        Text = iconChar,
        TextColor3 = THEME.Muted,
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
        TextSize = 13,
        Size = UDim2.new(1, -38, 1, 0),
        Position = UDim2.new(0, 36, 0, 0),
    })

    navButtons[name] = {
        Button = btn,
        Label = lbl,
        Icon = icon,
        Indicator = indicator,
        Stroke = stroke,
    }
    btn.MouseButton1Click:Connect(function()
        switchTab(name)
    end)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -24, 1, -20)
    page.Position = UDim2.new(0, 12, 0, 10)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 4
    page.ScrollBarImageColor3 = THEME.Border
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.Visible = false
    page.Parent = contentArea

    local pageLayout = Instance.new("UIListLayout")
    pageLayout.Padding = UDim.new(0, 8)
    pageLayout.Parent = page

    local banner = Instance.new("Frame")
    banner.Size = UDim2.new(1, -4, 0, 58)
    banner.BackgroundColor3 = THEME.CardInner
    banner.Parent = page
    addCorner(banner, 10)
    addStroke(banner, THEME.Border, 1, 0.25)

    local iconBox = Instance.new("Frame")
    iconBox.Size = UDim2.new(0, 34, 0, 34)
    iconBox.Position = UDim2.new(0, 12, 0.5, -17)
    iconBox.BackgroundColor3 = THEME.AccentDark
    iconBox.Parent = banner
    addCorner(iconBox, 8)
    addStroke(iconBox, THEME.Accent, 1, 0.35)

    makeLabel(iconBox, {
        Text = iconChar,
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    })

    makeLabel(banner, {
        Text = titleText,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        Size = UDim2.new(1, -64, 0, 20),
        Position = UDim2.new(0, 56, 0, 10),
    })

    makeLabel(banner, {
        Text = subtitleText,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -64, 0, 16),
        Position = UDim2.new(0, 56, 0, 31),
    })

    pages[name] = page
    return page
end

local function createCard(parent, height)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -4, 0, height)
    card.BackgroundColor3 = THEME.Card
    card.Parent = parent
    addCorner(card, 10)
    addStroke(card, THEME.Border, 1, 0.25)
    return card
end

local function createToggle(parent, title, desc, defaultVal, onChange)
    local card = createCard(parent, 54)
    makeLabel(card, {
        Text = title,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        Size = UDim2.new(1, -80, 0, 18),
        Position = UDim2.new(0, 14, 0, 9),
    })
    makeLabel(card, {
        Text = desc,
        TextColor3 = THEME.Muted,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        Size = UDim2.new(1, -80, 0, 16),
        Position = UDim2.new(0, 14, 0, 29),
    })

    local value = defaultVal == true
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.new(0, 44, 0, 22)
    pill.Position = UDim2.new(1, -58, 0.5, -11)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.Parent = card
    addCorner(pill, 11)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 16, 0, 16)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = pill
    addCorner(knob, 8)

    local function render()
        pill.BackgroundColor3 = value and THEME.Accent or THEME.ToggleOff
        knob.Position = value and UDim2.new(1, -19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8)
    end
    render()

    local function setValue(v)
        value = v == true
        render()
        if onChange then onChange(value) end
    end

    pill.MouseButton1Click:Connect(function()
        setValue(not value)
    end)

    return { Set = setValue, Get = function() return value end }
end

local function createSlider(parent, title, minVal, maxVal, defaultVal, onChange)
    local card = createCard(parent, 60)
    makeLabel(card, {
        Text = title,
        Font = Enum.Font.GothamSemibold,
        TextSize = 13,
        Size = UDim2.new(1, -80, 0, 18),
        Position = UDim2.new(0, 14, 0, 8),
    })

    local valPill = Instance.new("Frame")
    valPill.Size = UDim2.new(0, 46, 0, 20)
    valPill.Position = UDim2.new(1, -60, 0, 8)
    valPill.BackgroundColor3 = THEME.Input
    valPill.Parent = card
    addCorner(valPill, 6)
    addStroke(valPill, THEME.Border, 1, 0.3)

    local valLbl = makeLabel(valPill, {
        Text = tostring(defaultVal),
        TextColor3 = THEME.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        XAlign = Enum.TextXAlignment.Center,
        Size = UDim2.new(1, 0, 1, 0),
    })

    local trackBg = Instance.new("Frame")
    trackBg.Size = UDim2.new(1, -28, 0, 6)
    trackBg.Position = UDim2.new(0, 14, 0, 40)
    trackBg.BackgroundColor3 = THEME.ToggleOff
    trackBg.Parent = card
    addCorner(trackBg, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(0, 0, 1, 0)
    fill.BackgroundColor3 = THEME.Accent
    fill.Parent = trackBg
    addCorner(fill, 3)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.Parent = trackBg
    addCorner(knob, 7)

    local currentVal = defaultVal
    local function setVal(v)
        local clamped = math.clamp(math.floor(v + 0.5), minVal, maxVal)
        currentVal = clamped
        local alpha = (clamped - minVal) / math.max(1, (maxVal - minVal))
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, -7, 0.5, -7)
        valLbl.Text = tostring(clamped)
        if onChange then onChange(clamped) end
    end
    setVal(defaultVal)

    local sliding = false
    local function updateFromInput(input)
        local absX = trackBg.AbsolutePosition.X
        local absW = math.max(1, trackBg.AbsoluteSize.X)
        local alpha = math.clamp((input.Position.X - absX) / absW, 0, 1)
        setVal(minVal + alpha * (maxVal - minVal))
    end

    trackBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = true
            updateFromInput(input)
        end
    end)
    track(UserInputService.InputChanged:Connect(function(input)
        if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromInput(input)
        end
    end)
    track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            sliding = false
        end
    end))

    return { Set = setVal, Get = function() return currentVal end }
end

-- Build Pages
local baristaPage = createTab("Barista", "B", "Auto Barista & Gerak", "Otomatis pilih team Barista, jalan ke stasiun, racik, layani & bersihkan meja.")
local settingsPage = createTab("Settings", "S", "Settings", "Anti-AFK, Auto Rejoin, shortcut & kontrol script Barista.")

-- Barista Page Controls
local baristaStatusLbl
local baristaStatsLbl

createToggle(baristaPage, "Auto Barista (Full Otomatis + Gerak)", "Pilih team, ke Cafe, Start Shift, Brew, Serve, Restock & Clean meja", false, function(v)
    state.autoBarista = v
    if baristaStatusLbl then
        baristaStatusLbl.Text = v and "Status: Memulai Auto Barista..." or "Status: Auto Barista berhenti"
    end
end)

createToggle(baristaPage, "Auto Clean Meja Kotor", "Otomatis jalan ke Table 1-8 yang kotor dan bersihkan", true, function(v)
    state.autoCleanTables = v
end)

createToggle(baristaPage, "Auto Restock Warehouse", "Otomatis jalan ke Warehouse saat stok habis", true, function(v)
    state.autoRestock = v
end)

createToggle(baristaPage, "Noclip Saat Jalan (Opsional Anti Nyangkut)", "Aktifkan hanya jika tersangkut (default mati demi keamanan anti-cheat)", false, function(v)
    state.noclipWalk = v
end)

createToggle(baristaPage, "Auto Teleport ke Cafe Jika Jauh", "Opsional: jika jarak > 220 studs teleport ke Cafe (lebih aman naik motor ke Cafe)", false, function(v)
    state.autoTeleportCafe = v
end)

createSlider(baristaPage, "Kecepatan Jalan (WalkSpeed)", 16, 50, state.walkSpeed, function(v)
    state.walkSpeed = v
end)

local actionCard = createCard(baristaPage, 96)

local function makeActionBtn(text, posScale, offsetX, bg, fg, onClick)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.33, -12, 0, 30)
    btn.Position = UDim2.new(posScale, offsetX, 0, 10)
    btn.BackgroundColor3 = bg
    btn.Text = text
    btn.TextColor3 = fg
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = actionCard
    addCorner(btn, 7)
    addStroke(btn, fg, 1, 0.35)
    btn.MouseButton1Click:Connect(onClick)
    return btn
end

baristaStatusLbl = makeLabel(actionCard, {
    Text = "Status: Siap (Aktifkan Auto Barista untuk mulai)",
    TextColor3 = THEME.Muted,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 48),
})

baristaStatsLbl = makeLabel(actionCard, {
    Text = "Aksi selesai: 0 | Team: -",
    TextColor3 = THEME.Accent,
    Font = Enum.Font.GothamSemibold,
    TextSize = 11,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 68),
})

-- Settings Controls
local applyAntiAfk
createToggle(settingsPage, "Anti-AFK (Anti Idle Kick)", "Mencegah kick otomatis saat idle kerja Barista", true, function(v)
    state.antiAfk = v
    if applyAntiAfk then pcall(applyAntiAfk, v) end
end)

createToggle(settingsPage, "Auto Rejoin Server", "Otomatis rejoin jika terputus dari server", false, function(v)
    state.autoRejoin = v
end)

local infoCard = createCard(settingsPage, 74)
makeLabel(infoCard, {
    Text = "Shortcut: Tekan RightShift untuk sembunyikan/tampilkan UI",
    Font = Enum.Font.GothamSemibold,
    TextSize = 12,
    Size = UDim2.new(1, -28, 0, 18),
    Position = UDim2.new(0, 14, 0, 10),
})

local unloadBtn = Instance.new("TextButton")
unloadBtn.Size = UDim2.new(0, 150, 0, 30)
unloadBtn.Position = UDim2.new(0, 14, 0, 34)
unloadBtn.BackgroundColor3 = Color3.fromRGB(52, 26, 30)
unloadBtn.Text = "Unload Barista UI"
unloadBtn.TextColor3 = Color3.fromRGB(248, 113, 113)
unloadBtn.Font = Enum.Font.GothamBold
unloadBtn.TextSize = 12
unloadBtn.Parent = infoCard
addCorner(unloadBtn, 7)
addStroke(unloadBtn, Color3.fromRGB(248, 113, 113), 1, 0.4)

-- =========================================================================
-- Helpers: Team, UI, Prompt, Movement (Pathfinding + Smooth Walk Fallback)
-- =========================================================================

local function setStatus(msg)
    if baristaStatusLbl and baristaStatusLbl.Parent then
        baristaStatusLbl.Text = "Status: " .. tostring(msg)
    end
end

local function updateStatsLabel()
    if baristaStatsLbl and baristaStatsLbl.Parent then
        local teamName = LocalPlayer.Team and LocalPlayer.Team.Name or "None"
        baristaStatsLbl.Text = string.format("Aksi selesai: %d | Team: %s", state.tasksDone, teamName)
    end
end

local function clickGuiButton(guiObj)
    if not guiObj or type(firesignal) ~= "function" then
        return false
    end
    local btn = guiObj:IsA("GuiButton") and guiObj or guiObj:FindFirstChildWhichIsA("GuiButton", true)
    if not btn then return false end
    pcall(function() firesignal(btn.MouseButton1Click) end)
    pcall(function() firesignal(btn.Activated) end)
    return true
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

    -- Fallback jika masih di main menu awal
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

local function getPromptPosition(prompt)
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

local function getCharParts()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return char, hum, root
end

local function ensureStanding()
    local _, hum = getCharParts()
    if hum and hum.SeatPart then
        hum.Sit = false
        task.wait(0.25)
    end
end

local function teleportNearPos(pos)
    local char, hum, root = getCharParts()
    if not char or not root then return false end
    ensureStanding()
    pcall(function()
        LocalPlayer:RequestStreamAroundAsync(pos)
    end)
    local _, yaw, _ = root.CFrame:ToEulerAnglesYXZ()
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
    root.CFrame = CFrame.new(pos + Vector3.new(0, 3.2, 0)) * CFrame.Angles(0, yaw, 0)
    if hum then
        hum.PlatformStand = false
    end
    return true
end

local function teleportToCafe()
    setStatus("Teleport ke area Barista Cafe...")
    teleportNearPos(CAFE_START_POS)
    task.wait(0.4)
end

-- Berjalan ke titik tujuan: PathfindingService + MoveTo langsung + Noclip anti nyangkut
local function walkToPosition(targetPos, stopDist, labelText, checkStillValid)
    local char, hum, root = getCharParts()
    if not char or not hum or not root or hum.Health <= 0 then
        return false
    end
    ensureStanding()

    local maxStop = stopDist or 5.5
    local startDist = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z).Magnitude
    if startDist <= maxStop then
        return true
    end

    if startDist > 220 then
        if state.autoTeleportCafe then
            teleportNearPos(CAFE_CENTER_POS)
            task.wait(0.35)
            char, hum, root = getCharParts()
            if not root then return false end
        else
            setStatus("Terlalu jauh dari Cafe (" .. math.floor(startDist) .. " studs)")
            return false
        end
    end

    state.isWalking = true
    local savedCollide = {}
    local stepConn = RunService.Stepped:Connect(function()
        if not state.running or not state.isWalking then return end
        if state.noclipWalk and char then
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
        state.isWalking = false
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

                hum.WalkSpeed = state.walkSpeed
                hum:MoveTo(wp.Position)
                if labelText then
                    setStatus(string.format("%s (%d studs)", labelText, math.floor(curDist)))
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
                    hum.WalkSpeed = state.walkSpeed
                    hum:MoveTo(wp.Position)
                    task.wait(0.08)
                end
                if arrived then break end
            end
        end

        -- Fase jalan langsung (jika pathfinding gagal / sisa jarak dekat)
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

            hum.WalkSpeed = state.walkSpeed
            hum:MoveTo(targetPos)
            if labelText then
                setStatus(string.format("%s (%d studs)", labelText, math.floor(distXZ)))
            end

            if (root.Position - lastProgressPos).Magnitude >= 1.5 then
                lastProgressPos = root.Position
                lastProgressAt = os.clock()
            elseif os.clock() - lastProgressAt >= 1.4 then
                -- Jika tersangkut tembok/kursi, lompat atau geser mendekati target
                hum.Jump = true
                if state.noclipWalk then
                    local dir = Vector3.new(targetPos.X - root.Position.X, 0, targetPos.Z - root.Position.Z)
                    local step = dir.Magnitude > 0 and dir.Unit * math.min(dir.Magnitude, 8) or Vector3.zero
                    root.CFrame = CFrame.new(root.Position + step) * (root.CFrame - root.CFrame.Position)
                end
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

local function triggerPrompt(prompt)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end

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
    local char, hum = getCharParts()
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

-- Tangani popup/minigame Barista jika ada UI yang muncul saat Shift/Brewing/Order
local lastUiClickAt = 0
local function handleBaristaUiPopups()
    if os.clock() - lastUiClickAt < 0.35 then return false end
    local pGui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pGui then return false end

    local SAFE_ACTION_WORDS = {
        "done", "serve", "brew", "make", "finish", "complete",
        "confirm", "collect", "claim", "got it", "gotit", "continue", "ok", "start"
    }

    for _, gui in ipairs(pGui:GetChildren()) do
        if gui:IsA("ScreenGui") and gui.Enabled then
            local gn = string.lower(gui.Name)
            if gn:find("barista") or gn:find("coffee") or gn:find("cafe") or gn:find("brew") or gn:find("drink") then
                for _, desc in ipairs(gui:GetDescendants()) do
                    if (desc:IsA("TextButton") or desc:IsA("ImageButton")) and desc.Visible then
                        local txt = desc:IsA("TextButton") and string.lower(desc.Text) or string.lower(desc.Name)
                        local nameL = string.lower(desc.Name)
                        if not txt:find("close") and not txt:find("cancel") and not txt:find("end") and not txt:find("quit") and not txt:find("exit") then
                            for _, kw in ipairs(SAFE_ACTION_WORDS) do
                                if txt:find(kw, 1, true) or nameL:find(kw, 1, true) then
                                    lastUiClickAt = os.clock()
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

-- Listener read-only BaristaEvent (tanpa hook)
if baristaEvent and baristaEvent:IsA("RemoteEvent") then
    track(baristaEvent.OnClientEvent:Connect(function(...)
        local args = { ... }
        local parts = {}
        for i, v in ipairs(args) do
            parts[i] = tostring(v)
        end
        print("[NtoyBarista Event]", table.concat(parts, " | "))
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
            local pos = getPromptPosition(prompt)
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

local function runPromptTask(prompt, taskLabel, stopDist)
    if not prompt or not prompt.Parent or not prompt.Enabled then
        return false
    end
    local pos = getPromptPosition(prompt)
    if not pos then return false end

    local reached = walkToPosition(pos, stopDist or math.max(3.5, math.min((prompt.MaxActivationDistance or 8) - 1.5, 6.5)), taskLabel, function()
        return prompt.Parent ~= nil and prompt.Enabled
    end)
    if not reached or not state.running or not state.autoBarista or not prompt.Enabled then
        return false
    end

    equipBaristaToolIfAny()
    setStatus(taskLabel .. " (interaksi)...")
    local ok = triggerPrompt(prompt)
    if ok then
        state.tasksDone += 1
        updateStatsLabel()
        task.wait(0.25)
        equipBaristaToolIfAny()
    end
    return ok
end

-- Action Buttons
makeActionBtn("Pilih Team Barista", 0, 14, THEME.AccentDark, THEME.Accent, function()
    if selectBaristaJob() then
        setStatus("Memilih team Barista (Team5)...")
    else
        setStatus("Tombol Team5 tidak ditemukan")
    end
end)

makeActionBtn("Teleport ke Cafe", 0.33, 6, Color3.fromRGB(24, 42, 58), Color3.fromRGB(96, 165, 250), function()
    teleportToCafe()
end)

makeActionBtn("Start Shift", 0.66, -2, Color3.fromRGB(28, 46, 38), THEME.Green, function()
    local bj = workspace:FindFirstChild("BaristaJob")
    local interactions = bj and bj:FindFirstChild("Interactions")
    local startPart = interactions and interactions:FindFirstChild("StartPart")
    local inner = startPart and startPart:FindFirstChild("StartPart")
    local prompt = inner and inner:FindFirstChild("JobPrompt")
    if prompt and prompt.Enabled and string.find(string.lower(prompt.ActionText or ""), "start") then
        triggerPrompt(prompt)
        setStatus("Shift Barista dimulai!")
    else
        setStatus("Shift sudah aktif atau StartPart belum termuat")
    end
end)

-- Main Auto Barista Loop
local lastJobClickAt = 0
local lastStandbyAt = 0
local lastBaristaStreamAt = 0
task.spawn(function()
    while state.running do
        updateStatsLabel()
        if state.autoBarista then
            local okLoop, errLoop = pcall(function()
                -- 1. Pastikan Team Barista
                if not isOnBaristaTeam() then
                    if os.clock() - lastJobClickAt >= 1.5 then
                        lastJobClickAt = os.clock()
                        setStatus("1. Memilih team Barista...")
                        selectBaristaJob()
                    end
                    task.wait(0.5)
                    return
                end

                -- 2. Pastikan berada di dekat Cafe agar BaristaJob ter-stream
                local _, _, root = getCharParts()
                if not root then
                    task.wait(0.3)
                    return
                end

                local cafeDist = (root.Position - CAFE_CENTER_POS).Magnitude
                if cafeDist > 220 then
                    if state.autoTeleportCafe then
                        teleportToCafe()
                    else
                        setStatus("Pergi ke Cafe (-4990, -715) dulu atau klik Teleport ke Cafe")
                        task.wait(0.6)
                    end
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
                    setStatus("Menunggu area BaristaJob termuat...")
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

                -- 3. Start Shift jika JobPrompt aktif dengan Action "Start Shift"
                if startPrompt and startPrompt.Enabled then
                    local actLower = string.lower(startPrompt.ActionText or "")
                    if actLower:find("start") and not actLower:find("end") and not actLower:find("stop") then
                        runPromptTask(startPrompt, "Jalan ke Start Shift")
                        return
                    end
                end

                -- 4. Prioritas tugas Barista (Restock -> Brew -> Serve -> Clean Meja)
                if state.autoRestock and supplyPrompt and supplyPrompt.Enabled then
                    runPromptTask(supplyPrompt, "Jalan ke Warehouse (Restock)")
                    return
                end

                if machinePrompt and machinePrompt.Enabled then
                    runPromptTask(machinePrompt, "Jalan ke Coffee Machine (Brew)")
                    handleBaristaUiPopups()
                    return
                end

                if registerPrompt and registerPrompt.Enabled then
                    runPromptTask(registerPrompt, "Jalan ke Kasir (Serve Order)")
                    handleBaristaUiPopups()
                    return
                end

                if state.autoCleanTables then
                    local cleanPrompt, tableName = findNearestDirtyTablePrompt(bj, root.Position)
                    if cleanPrompt then
                        runPromptTask(cleanPrompt, "Jalan ke " .. tostring(tableName) .. " (Bersihkan)")
                        return
                    end
                end

                -- 5. Jika sedang tidak ada tugas aktif, jalan ke area kasir untuk standby
                local standbyPos = (registerPrompt and getPromptPosition(registerPrompt)) or CAFE_CENTER_POS
                local distStandby = Vector3.new(standbyPos.X - root.Position.X, 0, standbyPos.Z - root.Position.Z).Magnitude
                if distStandby > 10 and os.clock() - lastStandbyAt >= 2.0 then
                    lastStandbyAt = os.clock()
                    walkToPosition(standbyPos, 7, "Jalan ke posisi standby kasir")
                else
                    setStatus("Standby di Cafe, menunggu order/meja kotor...")
                end
            end)
            if not okLoop then
                warn("[NtoyBarista Error]", errLoop)
                setStatus("Error: " .. tostring(errLoop))
            end
        end
        task.wait(0.25)
    end
end)

-- FPS / Ping & WalkSpeed loop
local frameCount, lastFpsTick = 0, os.clock()
track(RunService.RenderStepped:Connect(function()
    if not state.running then return end
    frameCount += 1
    local now = os.clock()
    if now - lastFpsTick >= 0.5 then
        fpsLbl.Text = tostring(math.floor(frameCount / (now - lastFpsTick) + 0.5)) .. " FPS"
        frameCount = 0
        lastFpsTick = now
        local okPing, pingVal = pcall(function()
            return math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
        end)
        if okPing and pingVal then
            pingLbl.Text = tostring(pingVal) .. " MS"
        end
    end

    if state.autoBarista then
        local _, hum = getCharParts()
        if hum and hum.WalkSpeed ~= state.walkSpeed then
            hum.WalkSpeed = state.walkSpeed
        end
    end
end))

-- Keybind RightShift & Window controls
track(UserInputService.InputBegan:Connect(function(input, gp)
    if not gp and input.KeyCode == Enum.KeyCode.RightShift then
        state.visible = not state.visible
        window.Visible = state.visible
    end
end))

-- Anti-AFK (tanpa hook)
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
                pcall(function() conn:Enable() end)
            end
        end
        table.clear(disabledIdledConns)
    end
end

track(LocalPlayer.Idled:Connect(function()
    if state.running and state.antiAfk then
        applyAntiAfk(true)
    end
end))
applyAntiAfk(state.antiAfk)

-- Auto Rejoin
local rejoining = false
track(GuiService.ErrorMessageChanged:Connect(function(msg)
    if not rejoining and state.running and state.autoRejoin and msg and msg ~= "" then
        rejoining = true
        task.spawn(function()
            pcall(function()
                if game.JobId ~= "" then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
                else
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end
            end)
            task.wait(3)
            rejoining = false
        end)
    end
end))

local function cleanup()
    state.running = false
    state.autoBarista = false
    state.isWalking = false
    state.antiAfk = false
    pcall(applyAntiAfk, false)
    for _, conn in ipairs(connections) do
        pcall(function() conn:Disconnect() end)
    end
    if screenGui then
        screenGui:Destroy()
    end
end

unloadBtn.MouseButton1Click:Connect(cleanup)
makeWinBtn("X", -34, cleanup)
makeWinBtn("—", -66, function()
    state.minimized = not state.minimized
    window.Size = state.minimized and UDim2.new(0, 640, 0, 48) or UDim2.new(0, 640, 0, 420)
    sidebar.Visible = not state.minimized
    contentArea.Visible = not state.minimized
end)

switchTab("Barista")

env.NtoyBarista = {
    State = state,
    TeleportToCafe = teleportToCafe,
    SetVisible = function(v)
        state.visible = (v == nil) and (not state.visible) or (v == true)
        if window and window.Parent then
            window.Visible = state.visible
        end
    end,
    Cleanup = cleanup,
}

print("[NtoyScript] Auto Barista UI loaded!")

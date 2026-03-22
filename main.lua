local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local LocalPlayer      = Players.LocalPlayer

local Data = {
    Locais = {
        { n = "🕳  Boeiro",     x = 916.96,  y = 78.70,   z = 2100.62 },
        { n = "🍳  Cozinha",    x = 868.30,  y = 102.31,  z = 2241.60 },
        { n = "🚶  Corredor",   x = 968.79,  y = 100.39,  z = 2288.09 },
        { n = "🚪  Entrada",    x = 734.60,  y = 100.12,  z = 2235.39 },
        { n = "🛏  Dormitório", x = 882.76,  y = 114.79,  z = 2433.37 },
    },
    Taticos = {
        { n = "☕  Sala de Café",  x = 794.44,  y = 102.11,  z = 2234.58 },
        { n = "🔫  Sala de Armas", x = 803.29,  y = 108.19,  z = 2257.24 },
        { n = "🏠  Telhado",       x = 917.32,  y = 131.99,  z = 2243.60 },
        { n = "📦  Cabine 01",     x = 839.19,  y = 122.04,  z = 2593.19 },
        { n = "📦  Cabine 02",     x = 517.21,  y = 122.04,  z = 2592.70 },
        { n = "📦  Cabine 03",     x = 493.84,  y = 102.04,  z = 2263.10 },
        { n = "🧱  Barricada 01",  x = 508.97,  y = 122.04,  z = 2325.91 },
        { n = "🧱  Barricada 02",  x = 623.76,  y = 122.04,  z = 2593.07 },
        { n = "🧱  Barricada 03",  x = 731.29,  y = 122.04,  z = 2583.98 },
    },
    Criminal = {
        { n = "🏚  Base",         x = -966.38, y = 94.13, z = 2080.06 },
        { n = "🌿  Fora da Base", x = -984.20, y = 93.86, z = 2034.10 },
        { n = "🏠  Casa",         x = -982.19, y = 94.17, z = 2208.48 },
    },
    Armas = {
        { section = "🚔  Polícia" },
        { n = "Remington 870", x = 820.75,  y = 100.74, z = 2229.34 },
        { n = "MP5",           x = 813.56,  y = 100.94, z = 2229.11 },
        { n = "M700",          x = 836.25,  y = 100.74, z = 2229.44 },
        { n = "M4A1",          x = 847.67,  y = 100.88, z = 2228.83 },
        { section = "💀  Criminal" },
        { n = "Remington 870", x = -938.51, y = 94.31,  z = 2039.86 },
        { n = "AK-47",         x = -931.78, y = 94.37,  z = 2039.48 },
        { n = "M700",          x = -919.98, y = 95.01,  z = 2035.96 },
        { n = "FAL",           x = -902.20, y = 94.30,  z = 2048.44 },
    },
    Carros = {
        { n = "🚔  Spawn Policial", x = 589.79,  y = 98.40, z = 2493.44 },
        { n = "🚗  Spawn Criminal", x = -909.21, y = 95.29, z = 2165.54 },
    },
    Cidade = {
        { n = "⛽  Posto de Gasolina", x = -577.30, y = 54.95,  z = 1645.36 },
        { n = "🏢  Prédio 01",         x = -327.83, y = 114.24, z = 1970.89 },
        { n = "🏢  Prédio 02",         x = -394.99, y = 84.24,  z = 1936.20 },
        { n = "🚗  Spawn Carro",       x = -191.59, y = 54.77,  z = 1880.07 },
        { n = "🔫  Loja de Armas",     x =  413.94, y = 11.83,  z = 1115.25 },
    },
}

local ALERT_WEAPONS = {
    ["Crude Knifer"] = true, ["Hammer"] = true, ["C4 Explosive"] = true,
    ["Ak-47"] = true, ["AK-47"] = true, ["FAL"] = true, ["M4A1"] = true,
    ["M700"] = true, ["M9"] = true, ["MP5"] = true,
    ["Remington 870"] = true, ["Revolver"] = true,
}

local function getContainer()
    if gethui then return gethui() end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local function teleportTo(x, y, z)
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if root then root.CFrame = CFrame.new(x, y + 3, z) end
end

local function ForceKill()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    task.spawn(function()
        for _ = 1, 8 do
            if hum and hum.Parent then hum.Health = 0 end
            if char and char.Parent then pcall(function() char:BreakJoints() end) end
            task.wait()
        end
    end)
end

local function isEnemy(pl)
    return LocalPlayer.Team == nil or pl.Team ~= LocalPlayer.Team
end

local function isGuard()
    local t = LocalPlayer.Team
    if not t then return false end
    local n = string.lower(t.Name)
    return n:find("guard") or n:find("police") or n:find("cop")
end

local C = {
    BG      = Color3.fromRGB(12, 12, 16),
    Surface = Color3.fromRGB(20, 20, 26),
    SurfHi  = Color3.fromRGB(28, 28, 38),
    Border  = Color3.fromRGB(42, 42, 55),
    Accent  = Color3.fromRGB(110, 88, 230),
    AccDim  = Color3.fromRGB(55, 44, 115),
    AccLine = Color3.fromRGB(80, 60, 180),
    Text    = Color3.fromRGB(218, 218, 228),
    Muted   = Color3.fromRGB(95, 95, 118),
    Red     = Color3.fromRGB(210, 55, 55),
    Green   = Color3.fromRGB(72, 200, 110),
    Orange  = Color3.fromRGB(230, 140, 50),
}

local function tw(obj, props, t, style, dir)
    TweenService:Create(obj,
        TweenInfo.new(t or 0.12, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out),
        props):Play()
end

local W, H, SIDEBAR, HEADER = 460, 400, 110, 32

local Gui = Instance.new("ScreenGui")
Gui.Name = "PrisonLifeTP"; Gui.ResetOnSpawn = false
Gui.DisplayOrder = 9999; Gui.IgnoreGuiInset = true
Gui.Parent = getContainer()

local Win = Instance.new("Frame")
Win.Size = UDim2.new(0, W, 0, H); Win.Position = UDim2.new(0.5, -W/2, 0.5, -H/2)
Win.BackgroundColor3 = C.BG; Win.BorderSizePixel = 0; Win.ClipsDescendants = true
Win.Parent = Gui
Instance.new("UICorner", Win).CornerRadius = UDim.new(0, 8)
local _ws = Instance.new("UIStroke", Win); _ws.Color = C.Border; _ws.Thickness = 1

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, HEADER); Header.BackgroundColor3 = C.Surface
Header.BorderSizePixel = 0; Header.Parent = Win
Instance.new("UICorner", Header).CornerRadius = UDim.new(0, 8)
local _hfix = Instance.new("Frame", Header)
_hfix.Size = UDim2.new(1,0,0,8); _hfix.Position = UDim2.new(0,0,1,-8)
_hfix.BackgroundColor3 = C.Surface; _hfix.BorderSizePixel = 0

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Text = "🔒  Prison Life  —  Menu"; TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 12; TitleLbl.TextColor3 = C.Text; TitleLbl.BackgroundTransparency = 1
TitleLbl.Size = UDim2.new(1,-90,1,0); TitleLbl.Position = UDim2.new(0,12,0,0)
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left; TitleLbl.Parent = Header

local HintLbl = Instance.new("TextLabel")
HintLbl.Text = "RCtrl  •  toggle"; HintLbl.Font = Enum.Font.Gotham
HintLbl.TextSize = 9; HintLbl.TextColor3 = C.Muted; HintLbl.BackgroundTransparency = 1
HintLbl.Size = UDim2.new(0,80,1,0); HintLbl.Position = UDim2.new(1,-112,0,0)
HintLbl.TextXAlignment = Enum.TextXAlignment.Right; HintLbl.Parent = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "✕"; CloseBtn.Font = Enum.Font.GothamBold; CloseBtn.TextSize = 12
CloseBtn.TextColor3 = C.Red; CloseBtn.BackgroundTransparency = 1
CloseBtn.Size = UDim2.new(0,32,1,0); CloseBtn.Position = UDim2.new(1,-32,0,0)
CloseBtn.BorderSizePixel = 0; CloseBtn.Parent = Header
CloseBtn.MouseEnter:Connect(function() tw(CloseBtn, {TextColor3 = Color3.fromRGB(255,80,80)}, 0.08) end)
CloseBtn.MouseLeave:Connect(function() tw(CloseBtn, {TextColor3 = C.Red}, 0.08) end)

local Body = Instance.new("Frame")
Body.Size = UDim2.new(1,0,1,-HEADER); Body.Position = UDim2.new(0,0,0,HEADER)
Body.BackgroundTransparency = 1; Body.BorderSizePixel = 0; Body.Parent = Win

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0,SIDEBAR,1,0); Sidebar.BackgroundColor3 = C.Surface
Sidebar.BorderSizePixel = 0; Sidebar.Parent = Body
local _sl = Instance.new("UIListLayout", Sidebar)
_sl.SortOrder = Enum.SortOrder.LayoutOrder; _sl.Padding = UDim.new(0,2)
local _sp = Instance.new("UIPadding", Sidebar)
_sp.PaddingTop = UDim.new(0,8); _sp.PaddingLeft = UDim.new(0,6); _sp.PaddingRight = UDim.new(0,6)

local _div = Instance.new("Frame", Body)
_div.Size = UDim2.new(0,1,1,0); _div.Position = UDim2.new(0,SIDEBAR,0,0)
_div.BackgroundColor3 = C.Border; _div.BorderSizePixel = 0

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1,-(SIDEBAR+1),1,0); Content.Position = UDim2.new(0,SIDEBAR+1,0,0)
Content.BackgroundTransparency = 1; Content.ClipsDescendants = true
Content.BorderSizePixel = 0; Content.Parent = Body

local FeedLbl = Instance.new("TextLabel")
FeedLbl.Text = ""; FeedLbl.Font = Enum.Font.GothamBold; FeedLbl.TextSize = 10
FeedLbl.TextColor3 = C.Green; FeedLbl.BackgroundTransparency = 1
FeedLbl.Size = UDim2.new(1,0,0,14); FeedLbl.Position = UDim2.new(0,0,1,-16)
FeedLbl.TextXAlignment = Enum.TextXAlignment.Center; FeedLbl.ZIndex = 10; FeedLbl.Parent = Win

local feedTask
local function showFeed(msg, color)
    if feedTask then task.cancel(feedTask) end
    FeedLbl.Text = msg; FeedLbl.TextColor3 = color or C.Green; FeedLbl.TextTransparency = 0
    feedTask = task.delay(2.5, function()
        tw(FeedLbl, {TextTransparency = 1}, 0.4)
        task.delay(0.4, function() FeedLbl.Text = "" end)
    end)
end

local tabList = {}
local activeTab = nil

local function createTab(icon, label)
    local btn = Instance.new("TextButton")
    btn.Text = icon .. " " .. label; btn.Font = Enum.Font.Gotham; btn.TextSize = 11
    btn.TextColor3 = C.Muted; btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.BackgroundColor3 = C.Accent; btn.BackgroundTransparency = 1
    btn.Size = UDim2.new(1,0,0,30); btn.BorderSizePixel = 0
    btn.LayoutOrder = #tabList + 1; btn.Parent = Sidebar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local _bp = Instance.new("UIPadding", btn); _bp.PaddingLeft = UDim.new(0, 8)

    local ind = Instance.new("Frame", btn)
    ind.Size = UDim2.new(0,3,0.5,0); ind.Position = UDim2.new(0,-6,0.25,0)
    ind.BackgroundColor3 = C.Accent; ind.BackgroundTransparency = 1; ind.BorderSizePixel = 0
    Instance.new("UICorner", ind).CornerRadius = UDim.new(1, 0)

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1,0,1,-16); page.BackgroundTransparency = 1
    page.BorderSizePixel = 0; page.ScrollBarThickness = 2
    page.ScrollBarImageColor3 = C.Border; page.CanvasSize = UDim2.new(0,0,0,0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y; page.Visible = false; page.Parent = Content
    local _pl = Instance.new("UIListLayout", page)
    _pl.SortOrder = Enum.SortOrder.LayoutOrder; _pl.Padding = UDim.new(0, 4)
    local _pp = Instance.new("UIPadding", page)
    _pp.PaddingTop = UDim.new(0,8); _pp.PaddingLeft = UDim.new(0,8)
    _pp.PaddingRight = UDim.new(0,8); _pp.PaddingBottom = UDim.new(0,8)

    local tab = { btn = btn, ind = ind, page = page }
    table.insert(tabList, tab)

    btn.MouseEnter:Connect(function()
        if activeTab ~= tab then tw(btn, {BackgroundTransparency = 0.88}, 0.1) end
    end)
    btn.MouseLeave:Connect(function()
        if activeTab ~= tab then tw(btn, {BackgroundTransparency = 1}, 0.1) end
    end)
    btn.MouseButton1Click:Connect(function()
        if activeTab == tab then return end
        if activeTab then
            tw(activeTab.btn, {BackgroundTransparency = 1, TextColor3 = C.Muted}, 0.12)
            tw(activeTab.ind, {BackgroundTransparency = 1}, 0.12)
            activeTab.page.Visible = false
        end
        activeTab = tab; page.Visible = true
        tw(btn, {BackgroundTransparency = 0.82, TextColor3 = C.Text}, 0.12)
        tw(ind, {BackgroundTransparency = 0}, 0.12)
    end)
    return tab
end

local function activateFirst(tab)
    activeTab = tab; tab.page.Visible = true
    tab.btn.BackgroundTransparency = 0.82; tab.btn.TextColor3 = C.Text
    tab.ind.BackgroundTransparency = 0
end

local function addSection(page, text)
    local f = Instance.new("Frame")
    f.BackgroundTransparency = 1; f.Size = UDim2.new(1,0,0,18)
    f.BorderSizePixel = 0; f.Parent = page
    local lbl = Instance.new("TextLabel", f)
    lbl.Text = string.upper(text); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 9
    lbl.TextColor3 = C.Accent; lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1,-4,1,0); lbl.Position = UDim2.new(0,2,0,0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local line = Instance.new("Frame", f)
    line.Size = UDim2.new(1,-2,0,1); line.Position = UDim2.new(0,2,1,-1)
    line.BackgroundColor3 = C.AccLine; line.BackgroundTransparency = 0.5; line.BorderSizePixel = 0
end

local function newCard(page, h)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1,0,0,h or 30); card.BackgroundColor3 = C.Surface
    card.BorderSizePixel = 0; card.Parent = page
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 5)
    local s = Instance.new("UIStroke", card); s.Color = C.Border; s.Thickness = 0.8
    return card
end

local function addTpButton(page, name, x, y, z)
    local card = newCard(page, 30)
    local btn = Instance.new("TextButton")
    btn.Text = name; btn.Font = Enum.Font.GothamSemibold; btn.TextSize = 11
    btn.TextColor3 = C.Text; btn.BackgroundTransparency = 1
    btn.Size = UDim2.new(1,-100,1,0); btn.Position = UDim2.new(0,10,0,0)
    btn.TextXAlignment = Enum.TextXAlignment.Left; btn.BorderSizePixel = 0; btn.Parent = card
    local coords = Instance.new("TextLabel", card)
    coords.Text = string.format("%.0f  %.0f  %.0f", x, y, z)
    coords.Font = Enum.Font.Gotham; coords.TextSize = 9; coords.TextColor3 = C.Muted
    coords.BackgroundTransparency = 1; coords.Size = UDim2.new(0,90,1,0)
    coords.Position = UDim2.new(1,-96,0,0); coords.TextXAlignment = Enum.TextXAlignment.Right
    local _cp = Instance.new("UIPadding", coords); _cp.PaddingRight = UDim.new(0, 6)
    card.MouseEnter:Connect(function()
        tw(card, {BackgroundColor3 = C.SurfHi}, 0.1)
        tw(coords, {TextColor3 = C.Accent}, 0.1)
    end)
    card.MouseLeave:Connect(function()
        tw(card, {BackgroundColor3 = C.Surface}, 0.1)
        tw(coords, {TextColor3 = C.Muted}, 0.1)
    end)
    btn.MouseButton1Click:Connect(function()
        tw(card, {BackgroundColor3 = C.AccDim}, 0.07)
        task.delay(0.15, function() tw(card, {BackgroundColor3 = C.Surface}, 0.12) end)
        teleportTo(x, y, z)
        showFeed("✔  " .. name:gsub("^.-%s+", ""), C.Green)
    end)
end

local function addGunButton(page, name, x, y, z)
    local running = false
    local card = newCard(page, 30)
    local nameLbl = Instance.new("TextLabel", card)
    nameLbl.Text = "🔫  " .. name; nameLbl.Font = Enum.Font.GothamSemibold; nameLbl.TextSize = 11
    nameLbl.TextColor3 = C.Text; nameLbl.BackgroundTransparency = 1
    nameLbl.Size = UDim2.new(1,-86,1,0); nameLbl.Position = UDim2.new(0,10,0,0)
    nameLbl.TextXAlignment = Enum.TextXAlignment.Left
    local goBtn = Instance.new("TextButton", card)
    goBtn.Text = "IR"; goBtn.Font = Enum.Font.GothamBold; goBtn.TextSize = 10
    goBtn.TextColor3 = C.Text; goBtn.BackgroundColor3 = C.Accent; goBtn.BorderSizePixel = 0
    goBtn.Size = UDim2.new(0,66,0,20); goBtn.Position = UDim2.new(1,-74,0.5,-10)
    Instance.new("UICorner", goBtn).CornerRadius = UDim.new(0, 4)
    local cdBar = Instance.new("Frame", goBtn)
    cdBar.Size = UDim2.new(0,0,1,0); cdBar.BackgroundColor3 = C.Green
    cdBar.BackgroundTransparency = 0.6; cdBar.BorderSizePixel = 0; cdBar.ZIndex = 2
    Instance.new("UICorner", cdBar).CornerRadius = UDim.new(0, 4)
    card.MouseEnter:Connect(function()
        if not running then tw(card, {BackgroundColor3 = C.SurfHi}, 0.1) end
    end)
    card.MouseLeave:Connect(function()
        if not running then tw(card, {BackgroundColor3 = C.Surface}, 0.1) end
    end)
    goBtn.MouseEnter:Connect(function()
        if not running then tw(goBtn, {BackgroundColor3 = Color3.fromRGB(130,105,255)}, 0.08) end
    end)
    goBtn.MouseLeave:Connect(function()
        if not running then tw(goBtn, {BackgroundColor3 = C.Accent}, 0.08) end
    end)
    goBtn.MouseButton1Click:Connect(function()
        if running then return end
        local char = LocalPlayer.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if not root then showFeed("⚠  Personagem não encontrado.", C.Red); return end
        running = true
        local origin = root.CFrame
        root.CFrame = CFrame.new(x, y + 3, z)
        goBtn.Text = "..."; tw(goBtn, {BackgroundColor3 = C.Orange}, 0.1)
        showFeed("⚡  Indo buscar " .. name .. "...", C.Orange)
        cdBar.Size = UDim2.new(0,0,1,0)
        tw(cdBar, {Size = UDim2.new(1,0,1,0)}, 1.0, Enum.EasingStyle.Linear)
        task.delay(1.0, function()
            local c2 = LocalPlayer.Character
            local r2 = c2 and c2:FindFirstChild("HumanoidRootPart")
            if r2 then r2.CFrame = origin end
            cdBar.Size = UDim2.new(0,0,1,0); goBtn.Text = "IR"
            tw(goBtn, {BackgroundColor3 = C.Accent}, 0.15)
            tw(card,  {BackgroundColor3 = C.Surface}, 0.15)
            running = false
            showFeed("↩  " .. name .. " pega! Retornado.", C.Green)
        end)
    end)
end

local function makeToggle(parent, label, defaultOn, onCb, offCb)
    local state = defaultOn
    local card = newCard(parent, 30)
    local lbl = Instance.new("TextLabel", card)
    lbl.Text = label; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11
    lbl.TextColor3 = C.Text; lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1,-60,1,0); lbl.Position = UDim2.new(0,10,0,0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local track = Instance.new("Frame", card)
    track.Size = UDim2.new(0,32,0,17); track.Position = UDim2.new(1,-42,0.5,-8)
    track.BackgroundColor3 = state and C.Green or C.Border; track.BorderSizePixel = 0
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame", track)
    knob.Size = UDim2.new(0,11,0,11)
    knob.Position = state and UDim2.new(1,-14,0.5,-5) or UDim2.new(0,3,0.5,-5)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255); knob.BorderSizePixel = 0
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local hit = Instance.new("TextButton", card)
    hit.Text = ""; hit.BackgroundTransparency = 1
    hit.Size = UDim2.new(1,0,1,0); hit.BorderSizePixel = 0
    hit.MouseButton1Click:Connect(function()
        state = not state
        tw(track, {BackgroundColor3 = state and C.Green or C.Border}, 0.14)
        tw(knob,  {Position = state and UDim2.new(1,-14,0.5,-5) or UDim2.new(0,3,0.5,-5)}, 0.14)
        if state and onCb  then onCb()  end
        if not state and offCb then offCb() end
    end)
    return {
        setOn  = function() state = true;  track.BackgroundColor3 = C.Green;  knob.Position = UDim2.new(1,-14,0.5,-5) end,
        setOff = function() state = false; track.BackgroundColor3 = C.Border; knob.Position = UDim2.new(0,3,0.5,-5)   end,
        get    = function() return state end,
    }
end

local function makeSlider(parent, label, min, max, default, cb)
    local card = newCard(parent, 46)
    local lbl = Instance.new("TextLabel", card)
    lbl.Text = label; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11; lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(0.65,0,0,18); lbl.Position = UDim2.new(0,10,0,5)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local valLbl = Instance.new("TextLabel", card)
    valLbl.Text = tostring(default); valLbl.Font = Enum.Font.GothamBold; valLbl.TextSize = 11
    valLbl.TextColor3 = C.Accent; valLbl.BackgroundTransparency = 1
    valLbl.Size = UDim2.new(0.35,-10,0,18); valLbl.Position = UDim2.new(0.65,0,0,5)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    local rail = Instance.new("Frame", card)
    rail.Size = UDim2.new(1,-20,0,4); rail.Position = UDim2.new(0,10,0,30)
    rail.BackgroundColor3 = C.Border; rail.BorderSizePixel = 0
    Instance.new("UICorner", rail).CornerRadius = UDim.new(1, 0)
    local fill = Instance.new("Frame", rail)
    fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
    fill.BackgroundColor3 = C.Accent; fill.BorderSizePixel = 0
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)
    local value = default
    local sliding = false
    local function compute(inp)
        local pct = math.clamp((inp.Position.X - rail.AbsolutePosition.X) / rail.AbsoluteSize.X, 0, 1)
        value = math.floor(min + (max-min) * pct + 0.5)
        fill.Size = UDim2.new(pct,0,1,0); valLbl.Text = tostring(value)
        if cb then cb(value) end
    end
    rail.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; compute(inp) end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if sliding and inp.UserInputType == Enum.UserInputType.MouseMovement then compute(inp) end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
    end)
end

local function makeKeybind(parent, label, cb)
    local card = newCard(parent, 30)
    local lbl = Instance.new("TextLabel", card)
    lbl.Text = label; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11; lbl.TextColor3 = C.Text
    lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-120,1,0); lbl.Position = UDim2.new(0,10,0,0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    local kbBtn = Instance.new("TextButton", card)
    kbBtn.Text = "[ Nenhum ]"; kbBtn.Font = Enum.Font.GothamBold; kbBtn.TextSize = 10
    kbBtn.TextColor3 = C.Accent; kbBtn.BackgroundColor3 = C.SurfHi; kbBtn.BorderSizePixel = 0
    kbBtn.Size = UDim2.new(0,100,0,20); kbBtn.Position = UDim2.new(1,-108,0.5,-10)
    Instance.new("UICorner", kbBtn).CornerRadius = UDim.new(0, 4)
    local boundKey = nil
    local waiting  = false
    kbBtn.MouseButton1Click:Connect(function()
        waiting = true; kbBtn.Text = "[ ... ]"
        tw(kbBtn, {TextColor3 = Color3.fromRGB(255,200,50)}, 0.1)
    end)
    UserInputService.InputBegan:Connect(function(inp, gpe)
        if waiting and inp.UserInputType == Enum.UserInputType.Keyboard then
            waiting = false
            if inp.KeyCode == Enum.KeyCode.Escape then
                boundKey = nil; kbBtn.Text = "[ Nenhum ]"
                tw(kbBtn, {TextColor3 = C.Muted}, 0.1)
            else
                boundKey = inp.KeyCode
                kbBtn.Text = "[ " .. inp.KeyCode.Name .. " ]"
                tw(kbBtn, {TextColor3 = C.Accent}, 0.1)
            end
            return
        end
        if not gpe and boundKey and inp.KeyCode == boundKey then
            if cb then cb() end
        end
    end)
end

local wsActive = false; local wsSpeed = 24; local wsConn
local function setWalkSpeed(v)
    wsActive = v
    if wsConn then wsConn:Disconnect(); wsConn = nil end
    if v then
        wsConn = RunService.Heartbeat:Connect(function()
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if h then h.WalkSpeed = wsSpeed end
        end)
    else
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = 16 end
    end
end

local jpActive = false; local jpPower = 80; local jpConn
local function setJumpPower(v)
    jpActive = v
    if jpConn then jpConn:Disconnect(); jpConn = nil end
    if v then
        jpConn = RunService.Heartbeat:Connect(function()
            local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if h then h.UseJumpPower = true; h.JumpPower = jpPower end
        end)
    else
        local h = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.UseJumpPower = true; h.JumpPower = 50 end
    end
end

local ncActive = false; local ncConn
local function setNoclip(v)
    ncActive = v
    if ncConn then ncConn:Disconnect(); ncConn = nil end
    if v then
        ncConn = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if not char then return end
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
            end
        end)
    else
        local char = LocalPlayer.Character
        if char then
            for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.CanCollide = true end
            end
        end
    end
end

local flyActive = false; local flySpeed = 40
local flyConn; local flyBody; local flyGyro
local function setFly(v)
    flyActive = v
    if not v then
        if flyConn  then flyConn:Disconnect();  flyConn  = nil end
        if flyBody  then flyBody:Destroy();      flyBody  = nil end
        if flyGyro  then flyGyro:Destroy();      flyGyro  = nil end
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
        return
    end
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local hum  = char and char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then flyActive = false; return end
    hum.PlatformStand = true
    flyBody = Instance.new("BodyVelocity", root)
    flyBody.Velocity = Vector3.zero; flyBody.MaxForce = Vector3.new(1e5,1e5,1e5)
    flyGyro = Instance.new("BodyGyro", root)
    flyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5); flyGyro.D = 100; flyGyro.CFrame = root.CFrame
    local camera = workspace.CurrentCamera
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyActive then return end
        local dir = Vector3.zero; local cf = camera.CFrame
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir = dir + cf.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir = dir - cf.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir = dir - cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir = dir + cf.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space)       then dir = dir + Vector3.new(0,1,0)  end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir = dir - Vector3.new(0,1,0) end
        if dir.Magnitude > 0 then
            flyBody.Velocity = dir.Unit * flySpeed; flyGyro.CFrame = CFrame.new(Vector3.zero, dir)
        else
            flyBody.Velocity = Vector3.zero
        end
    end)
end

local specConn
local function stopSpectate()
    if specConn then specConn:Disconnect(); specConn = nil end
    local camera = workspace.CurrentCamera
    camera.CameraSubject = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    camera.CameraType = Enum.CameraType.Custom
    showFeed("📷  Spectate encerrado.", C.Muted)
end
local function spectatePlayer(target)
    if specConn then specConn:Disconnect(); specConn = nil end
    local camera = workspace.CurrentCamera
    local function attach()
        local char = target.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if hum then camera.CameraSubject = hum; camera.CameraType = Enum.CameraType.Custom end
    end
    attach()
    specConn = RunService.Heartbeat:Connect(function()
        if not target.Parent then stopSpectate(); return end
        if camera.CameraSubject == nil then attach() end
    end)
    showFeed("📷  Spectating: " .. target.Name, C.Accent)
end

local function rejoinServer()
    game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end
local function hopServer()
    local TpService   = game:GetService("TeleportService")
    local HttpService = game:GetService("HttpService")
    local ok, result = pcall(function()
        local resp = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
        local servers = HttpService:JSONDecode(resp).data
        local cur = game.JobId
        for _, s in ipairs(servers) do
            if s.id ~= cur and s.playing < s.maxPlayers then
                TpService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                showFeed("🌐  Conectando a novo servidor...", C.Accent)
                return
            end
        end
        showFeed("⚠  Nenhum servidor disponível.", C.Red)
    end)
    if not ok then showFeed("⚠  Erro ao buscar servidores.", C.Red) end
end

local espState = { enabled = false, maxDist = 200, teamCheck = true, showInventory = true }
local espDrawings = {}
local Camera = workspace.CurrentCamera

local function newD(t) local d = Drawing.new(t); d.Visible = false; return d end
local function createDrawings(pl)
    espDrawings[pl] = { box = newD("Square"), name = newD("Text"), dist = newD("Text"), weapons = newD("Text"), alert = newD("Text") }
    local e = espDrawings[pl]
    e.box.Thickness = 1.2; e.box.Filled = false; e.box.Transparency = 1
    for _, k in ipairs({"name","dist","weapons","alert"}) do
        e[k].Size = (k=="name" or k=="alert") and 13 or k=="dist" and 11 or 10
        e[k].Center = true; e[k].Outline = true; e[k].Font = 2
    end
end
local function removeDrawings(pl)
    if espDrawings[pl] then
        for _, d in pairs(espDrawings[pl]) do d:Remove() end
        espDrawings[pl] = nil
    end
end
local function hideDrawings(pl)
    if espDrawings[pl] then for _, d in pairs(espDrawings[pl]) do d.Visible = false end end
end
local function getWeapons(pl)
    local found = {}
    local function scan(c)
        if not c then return end
        for _, item in ipairs(c:GetChildren()) do
            if item:IsA("Tool") then found[#found+1] = item.Name end
        end
    end
    scan(pl:FindFirstChild("Backpack")); scan(pl.Character)
    return found
end
local function hasAlert(wlist)
    for _, w in ipairs(wlist) do if ALERT_WEAPONS[w] then return true, w end end
    return false, nil
end

local espConn
local function startESP()
    if espConn then espConn:Disconnect() end
    espConn = RunService.RenderStepped:Connect(function()
        if not espState.enabled then
            for pl in pairs(espDrawings) do hideDrawings(pl) end; return
        end
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl == LocalPlayer then continue end
            if espState.teamCheck and not isEnemy(pl) then hideDrawings(pl); continue end
            local char = pl.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            if not root or not hum or hum.Health <= 0 then hideDrawings(pl); continue end
            local dist = myRoot and (myRoot.Position - root.Position).Magnitude or 9999
            if dist > espState.maxDist then hideDrawings(pl); continue end
            local pos, onScreen = Camera:WorldToViewportPoint(root.Position)
            if not onScreen then hideDrawings(pl); continue end
            if not espDrawings[pl] then createDrawings(pl) end
            local e = espDrawings[pl]
            local weapons = getWeapons(pl)
            local armed, alertWep = hasAlert(weapons)
            local colN = Color3.fromRGB(80,160,255); local colA = Color3.fromRGB(255,60,60)
            local boxColor = armed and colA or colN
            local sX = 1800/pos.Z; local sY = 2800/pos.Z
            local bX = pos.X - sX/2; local bY = pos.Y - sY/2
            e.box.Size = Vector2.new(sX,sY); e.box.Position = Vector2.new(bX,bY)
            e.box.Color = boxColor; e.box.Visible = true
            e.name.Text = pl.Name; e.name.Position = Vector2.new(pos.X, bY-16)
            e.name.Color = boxColor; e.name.Visible = true
            e.dist.Text = string.format("%.0f m", dist); e.dist.Position = Vector2.new(pos.X, bY+sY+2)
            e.dist.Color = Color3.fromRGB(200,200,200); e.dist.Visible = true
            if espState.showInventory then
                local wText = ""
                for i, w in ipairs(weapons) do
                    if i > 3 then wText = wText .. "\n+" .. (#weapons-3) .. " mais"; break end
                    wText = wText .. (i > 1 and "\n" or "") .. w
                end
                if wText == "" then wText = "[ sem armas ]" end
                e.weapons.Text = wText; e.weapons.Position = Vector2.new(pos.X, bY+sY+14)
                e.weapons.Color = armed and Color3.fromRGB(255,180,60) or Color3.fromRGB(150,150,150)
                e.weapons.Visible = true
            else
                e.weapons.Visible = false
            end
            if armed then
                e.alert.Text = "! " .. (alertWep or "ARMADO") .. " !"
                e.alert.Position = Vector2.new(pos.X, bY-30)
                e.alert.Color = Color3.fromRGB(255,50,50); e.alert.Visible = true
            else
                e.alert.Visible = false
            end
        end
        for pl in pairs(espDrawings) do if not pl.Parent then removeDrawings(pl) end end
    end)
end

Players.PlayerRemoving:Connect(removeDrawings)
startESP()

local TabLocais   = createTab("🏠", "Locais")
local TabTaticos  = createTab("⚔",  "Táticos")
local TabCriminal = createTab("💀", "Criminal")
local TabArmas    = createTab("🔫", "Armas")
local TabCarros   = createTab("🚗", "Carros")
local TabCidade   = createTab("🏙", "Cidade")
local TabUtils    = createTab("⚙",  "Utils")
local TabESP      = createTab("👁",  "ESP")
local TabKeyCard  = createTab("🔑", "KeyCard")

activateFirst(TabLocais)

do
    local p = TabLocais.page
    addSection(p, "Locais Principais")
    for _, d in ipairs(Data.Locais) do addTpButton(p, d.n, d.x, d.y, d.z) end
end

do
    local p = TabTaticos.page
    addSection(p, "Posições Táticas")
    for _, d in ipairs(Data.Taticos) do addTpButton(p, d.n, d.x, d.y, d.z) end
end

do
    local p = TabCriminal.page
    addSection(p, "Base Criminal")
    for _, d in ipairs(Data.Criminal) do addTpButton(p, d.n, d.x, d.y, d.z) end
end

do
    local p = TabArmas.page
    for _, d in ipairs(Data.Armas) do
        if d.section then addSection(p, d.section)
        else addGunButton(p, d.n, d.x, d.y, d.z) end
    end
end

do
    local p = TabCarros.page
    addSection(p, "Spawn de Veículos")
    for _, d in ipairs(Data.Carros) do addTpButton(p, d.n, d.x, d.y, d.z) end
end

do
    local p = TabCidade.page
    addSection(p, "Pontos da Cidade")
    for _, d in ipairs(Data.Cidade) do addTpButton(p, d.n, d.x, d.y, d.z) end
end

do
    local p = TabUtils.page
    addSection(p, "Movimento")
    makeToggle(p, "🏃  WalkSpeed", false, function() setWalkSpeed(true) end, function() setWalkSpeed(false) end)
    makeSlider(p, "Velocidade", 16, 250, 24, function(v) wsSpeed = v; if wsActive then setWalkSpeed(true) end end)
    makeToggle(p, "⬆  JumpPower", false, function() setJumpPower(true) end, function() setJumpPower(false) end)
    makeSlider(p, "Força do Pulo", 50, 400, 80, function(v) jpPower = v; if jpActive then setJumpPower(true) end end)

    addSection(p, "Voo  (W/A/S/D + Espaço + LCtrl)")
    makeToggle(p, "✈  Fly", false, function() setFly(true) end, function() setFly(false) end)
    makeSlider(p, "Velocidade do Fly", 10, 120, 40, function(v) flySpeed = v end)

    addSection(p, "Colisão")
    makeToggle(p, "👻  NoClip", false, function() setNoclip(true) end, function() setNoclip(false) end)

    addSection(p, "Spectate")
    local specDrop = newCard(p, 30)
    local specLbl = Instance.new("TextLabel", specDrop)
    specLbl.Text = "📷  Alvo"; specLbl.Font = Enum.Font.Gotham; specLbl.TextSize = 11
    specLbl.TextColor3 = C.Muted; specLbl.BackgroundTransparency = 1
    specLbl.Size = UDim2.new(0.38,0,1,0); specLbl.Position = UDim2.new(0,10,0,0)
    specLbl.TextXAlignment = Enum.TextXAlignment.Left
    local specSelBtn = Instance.new("TextButton", specDrop)
    specSelBtn.Text = "Selecionar  ▾"; specSelBtn.Font = Enum.Font.Gotham; specSelBtn.TextSize = 10
    specSelBtn.TextColor3 = C.Text; specSelBtn.BackgroundColor3 = C.SurfHi; specSelBtn.BorderSizePixel = 0
    specSelBtn.Size = UDim2.new(0.58,0,0,22); specSelBtn.Position = UDim2.new(0.4,0,0.5,-11)
    Instance.new("UICorner", specSelBtn).CornerRadius = UDim.new(0, 4)
    local specPopup = Instance.new("Frame", Gui)
    specPopup.BackgroundColor3 = C.SurfHi; specPopup.BorderSizePixel = 0
    specPopup.Size = UDim2.new(0,1,0,0); specPopup.ZIndex = 50; specPopup.Visible = false
    specPopup.ClipsDescendants = true
    Instance.new("UICorner", specPopup).CornerRadius = UDim.new(0, 5)
    local _sps = Instance.new("UIStroke", specPopup); _sps.Color = C.Border; _sps.Thickness = 0.8
    local _spl = Instance.new("UIListLayout", specPopup); _spl.SortOrder = Enum.SortOrder.LayoutOrder
    local specOpen = false; local specTarget = nil
    local function closeSpecPopup()
        specOpen = false
        tw(specPopup, {Size = UDim2.new(0,specPopup.AbsoluteSize.X,0,0)}, 0.1)
        task.delay(0.12, function() specPopup.Visible = false end)
    end
    local function refreshSpecPopup()
        for _, c in ipairs(specPopup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        local count = 0
        for _, pl in ipairs(Players:GetPlayers()) do
            if pl ~= LocalPlayer then
                count += 1
                local item = Instance.new("TextButton", specPopup)
                item.Text = pl.Name; item.Font = Enum.Font.Gotham; item.TextSize = 11
                item.TextColor3 = C.Text; item.BackgroundTransparency = 1
                item.Size = UDim2.new(1,0,0,24); item.BorderSizePixel = 0
                item.ZIndex = 51; item.LayoutOrder = count
                item.MouseEnter:Connect(function() item.BackgroundTransparency = 0.75; item.BackgroundColor3 = C.Accent end)
                item.MouseLeave:Connect(function() item.BackgroundTransparency = 1 end)
                item.MouseButton1Click:Connect(function()
                    specTarget = pl; specSelBtn.Text = pl.Name .. "  ▾"; closeSpecPopup()
                end)
            end
        end
        return count * 24
    end
    specSelBtn.MouseButton1Click:Connect(function()
        specOpen = not specOpen
        if specOpen then
            local h = refreshSpecPopup()
            local ap = specSelBtn.AbsolutePosition; local as = specSelBtn.AbsoluteSize
            specPopup.Size = UDim2.new(0,as.X,0,0); specPopup.Position = UDim2.new(0,ap.X,0,ap.Y+as.Y+2)
            specPopup.Visible = true
            tw(specPopup, {Size = UDim2.new(0,as.X,0,math.min(h,120))}, 0.12)
        else closeSpecPopup() end
    end)
    UserInputService.InputBegan:Connect(function(inp)
        if specOpen and inp.UserInputType == Enum.UserInputType.MouseButton1 then
            local mp = inp.Position; local pp = specPopup.AbsolutePosition; local ps = specPopup.AbsoluteSize
            if mp.X < pp.X or mp.X > pp.X+ps.X or mp.Y < pp.Y or mp.Y > pp.Y+ps.Y then closeSpecPopup() end
        end
    end)
    local specRow = Instance.new("Frame", p)
    specRow.Size = UDim2.new(1,0,0,30); specRow.BackgroundTransparency = 1; specRow.BorderSizePixel = 0
    local startSpec = Instance.new("TextButton", specRow)
    startSpec.Text = "▶  Spectate"; startSpec.Font = Enum.Font.GothamBold; startSpec.TextSize = 11
    startSpec.TextColor3 = C.Text; startSpec.BackgroundColor3 = C.Accent; startSpec.BorderSizePixel = 0
    startSpec.Size = UDim2.new(0.48,0,1,0); Instance.new("UICorner", startSpec).CornerRadius = UDim.new(0,5)
    local stopSpec = Instance.new("TextButton", specRow)
    stopSpec.Text = "■  Parar"; stopSpec.Font = Enum.Font.GothamBold; stopSpec.TextSize = 11
    stopSpec.TextColor3 = C.Text; stopSpec.BackgroundColor3 = C.SurfHi; stopSpec.BorderSizePixel = 0
    stopSpec.Size = UDim2.new(0.48,0,1,0); stopSpec.Position = UDim2.new(0.52,0,0,0)
    Instance.new("UICorner", stopSpec).CornerRadius = UDim.new(0, 5)
    startSpec.MouseButton1Click:Connect(function()
        if not specTarget then showFeed("⚠  Selecione um jogador.", C.Red); return end
        spectatePlayer(specTarget)
    end)
    stopSpec.MouseButton1Click:Connect(stopSpectate)

    addSection(p, "Respawn")
    local killCard = newCard(p, 30)
    local killBtn = Instance.new("TextButton", killCard)
    killBtn.Text = "💀  Force Respawn"; killBtn.Font = Enum.Font.GothamBold; killBtn.TextSize = 12
    killBtn.TextColor3 = C.Text; killBtn.BackgroundTransparency = 1
    killBtn.Size = UDim2.new(1,0,1,0); killBtn.BorderSizePixel = 0
    local _ks = Instance.new("UIStroke", killCard); _ks.Color = C.Red; _ks.Thickness = 0.8
    local killCd = false
    killBtn.MouseButton1Click:Connect(function()
        if killCd then return end; killCd = true
        tw(killCard, {BackgroundColor3 = Color3.fromRGB(80,15,15)}, 0.08)
        ForceKill(); showFeed("💀  Respawn forçado...", C.Red)
        task.delay(2, function() killCd = false; tw(killCard, {BackgroundColor3 = C.Surface}, 0.15) end)
    end)
    makeKeybind(p, "Keybind Kill", function() ForceKill(); showFeed("💀  Respawn forçado...", C.Red) end)

    addSection(p, "Servidor")
    local rejCard = newCard(p, 30)
    local rejBtn = Instance.new("TextButton", rejCard)
    rejBtn.Text = "🔄  Rejoin"; rejBtn.Font = Enum.Font.GothamSemibold; rejBtn.TextSize = 11
    rejBtn.TextColor3 = C.Text; rejBtn.BackgroundTransparency = 1
    rejBtn.Size = UDim2.new(1,0,1,0); rejBtn.BorderSizePixel = 0
    rejCard.MouseEnter:Connect(function() tw(rejCard, {BackgroundColor3 = C.SurfHi}, 0.1) end)
    rejCard.MouseLeave:Connect(function() tw(rejCard, {BackgroundColor3 = C.Surface}, 0.1) end)
    rejBtn.MouseButton1Click:Connect(function() showFeed("🔄  Reconectando...", C.Accent); task.delay(0.5, rejoinServer) end)

    local hopCard = newCard(p, 30)
    local hopBtn = Instance.new("TextButton", hopCard)
    hopBtn.Text = "🌐  Server Hop"; hopBtn.Font = Enum.Font.GothamSemibold; hopBtn.TextSize = 11
    hopBtn.TextColor3 = C.Text; hopBtn.BackgroundTransparency = 1
    hopBtn.Size = UDim2.new(1,0,1,0); hopBtn.BorderSizePixel = 0
    hopCard.MouseEnter:Connect(function() tw(hopCard, {BackgroundColor3 = C.SurfHi}, 0.1) end)
    hopCard.MouseLeave:Connect(function() tw(hopCard, {BackgroundColor3 = C.Surface}, 0.1) end)
    hopBtn.MouseButton1Click:Connect(function() showFeed("🌐  Buscando servidor...", C.Accent); task.spawn(hopServer) end)
end

do
    local p = TabESP.page
    addSection(p, "Inventário ESP")
    makeToggle(p, "👁  ESP Ativo", false,
        function() espState.enabled = true;  showFeed("👁  ESP ativado", C.Green) end,
        function() espState.enabled = false; showFeed("👁  ESP desativado", C.Muted) end)
    addSection(p, "Filtros")
    makeToggle(p, "👥  Team Check (oculta aliados)", true,
        function() espState.teamCheck = true  end,
        function() espState.teamCheck = false end)
    makeToggle(p, "🎒  Mostrar Inventário", true,
        function() espState.showInventory = true  end,
        function() espState.showInventory = false end)
    addSection(p, "Distância Máxima")
    makeSlider(p, "Distância", 30, 500, 200, function(v) espState.maxDist = v end)
    addSection(p, "Legenda")
    local function addLegendItem(page, color, text)
        local row = Instance.new("Frame", page)
        row.Size = UDim2.new(1,0,0,22); row.BackgroundTransparency = 1; row.BorderSizePixel = 0
        local dot = Instance.new("Frame", row)
        dot.Size = UDim2.new(0,10,0,10); dot.Position = UDim2.new(0,10,0.5,-5)
        dot.BackgroundColor3 = color; dot.BorderSizePixel = 0
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
        local lbl = Instance.new("TextLabel", row)
        lbl.Text = text; lbl.Font = Enum.Font.Gotham; lbl.TextSize = 11; lbl.TextColor3 = C.Muted
        lbl.BackgroundTransparency = 1; lbl.Size = UDim2.new(1,-30,1,0); lbl.Position = UDim2.new(0,26,0,0)
        lbl.TextXAlignment = Enum.TextXAlignment.Left
    end
    addLegendItem(p, Color3.fromRGB(80,160,255),  "Sem armas perigosas")
    addLegendItem(p, Color3.fromRGB(255,60,60),   "Jogador ARMADO")
    addLegendItem(p, Color3.fromRGB(255,180,60),  "Arma detectada no inventário")
    addLegendItem(p, Color3.fromRGB(255,50,50),   "⚠  Alerta acima do jogador")
end

do
    local p = TabKeyCard.page
    local ReplicatedStorage = game:GetService("ReplicatedStorage")

    local BlockNotif = Instance.new("Frame", Gui)
    BlockNotif.Size = UDim2.new(0,260,0,48); BlockNotif.Position = UDim2.new(0.5,-130,0,-60)
    BlockNotif.BackgroundColor3 = Color3.fromRGB(180,30,30); BlockNotif.BorderSizePixel = 0
    BlockNotif.ZIndex = 50; BlockNotif.Visible = false
    Instance.new("UICorner", BlockNotif).CornerRadius = UDim.new(0, 8)
    local _bns = Instance.new("UIStroke", BlockNotif); _bns.Color = Color3.fromRGB(255,80,80); _bns.Thickness = 1
    local _bni = Instance.new("TextLabel", BlockNotif)
    _bni.Text = "🔒"; _bni.Font = Enum.Font.GothamBold; _bni.TextSize = 20
    _bni.BackgroundTransparency = 1; _bni.Size = UDim2.new(0,36,1,0); _bni.Position = UDim2.new(0,8,0,0); _bni.ZIndex = 51
    local _bnm = Instance.new("TextLabel", BlockNotif)
    _bnm.Text = "Você não precisa disso"; _bnm.Font = Enum.Font.GothamBold; _bnm.TextSize = 12
    _bnm.TextColor3 = Color3.fromRGB(255,220,220); _bnm.BackgroundTransparency = 1
    _bnm.Size = UDim2.new(1,-50,0,20); _bnm.Position = UDim2.new(0,46,0,6)
    _bnm.TextXAlignment = Enum.TextXAlignment.Left; _bnm.ZIndex = 51
    local _bns2 = Instance.new("TextLabel", BlockNotif)
    _bns2.Text = "Guards já têm acesso às portas."; _bns2.Font = Enum.Font.Gotham; _bns2.TextSize = 10
    _bns2.TextColor3 = Color3.fromRGB(255,170,170); _bns2.BackgroundTransparency = 1
    _bns2.Size = UDim2.new(1,-50,0,14); _bns2.Position = UDim2.new(0,46,0,27)
    _bns2.TextXAlignment = Enum.TextXAlignment.Left; _bns2.ZIndex = 51
    local function showBlockNotif()
        BlockNotif.Visible = true
        TweenService:Create(BlockNotif, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5,-130,0,12)}):Play()
        task.delay(3, function()
            TweenService:Create(BlockNotif, TweenInfo.new(0.18), {Position = UDim2.new(0.5,-130,0,-60)}):Play()
            task.delay(0.2, function() BlockNotif.Visible = false end)
        end)
    end

    local SucNotif = Instance.new("Frame", Gui)
    SucNotif.Size = UDim2.new(0,260,0,48); SucNotif.Position = UDim2.new(0.5,-130,0,-60)
    SucNotif.BackgroundColor3 = Color3.fromRGB(22,100,50); SucNotif.BorderSizePixel = 0
    SucNotif.ZIndex = 50; SucNotif.Visible = false
    Instance.new("UICorner", SucNotif).CornerRadius = UDim.new(0, 8)
    local _sns = Instance.new("UIStroke", SucNotif); _sns.Color = Color3.fromRGB(72,200,110); _sns.Thickness = 1
    local _sni = Instance.new("TextLabel", SucNotif)
    _sni.Text = "🔑"; _sni.Font = Enum.Font.GothamBold; _sni.TextSize = 20
    _sni.BackgroundTransparency = 1; _sni.Size = UDim2.new(0,36,1,0); _sni.Position = UDim2.new(0,8,0,0); _sni.ZIndex = 51
    local _snm = Instance.new("TextLabel", SucNotif)
    _snm.Text = "Key Card Gerada com Sucesso!"; _snm.Font = Enum.Font.GothamBold; _snm.TextSize = 12
    _snm.TextColor3 = Color3.fromRGB(180,255,200); _snm.BackgroundTransparency = 1
    _snm.Size = UDim2.new(1,-50,0,20); _snm.Position = UDim2.new(0,46,0,6)
    _snm.TextXAlignment = Enum.TextXAlignment.Left; _snm.ZIndex = 51
    local _sns2 = Instance.new("TextLabel", SucNotif)
    _sns2.Text = "Verifique seu inventário (G)."; _sns2.Font = Enum.Font.Gotham; _sns2.TextSize = 10
    _sns2.TextColor3 = Color3.fromRGB(130,220,160); _sns2.BackgroundTransparency = 1
    _sns2.Size = UDim2.new(1,-50,0,14); _sns2.Position = UDim2.new(0,46,0,27)
    _sns2.TextXAlignment = Enum.TextXAlignment.Left; _sns2.ZIndex = 51
    local function showSuccessNotif()
        SucNotif.Visible = true
        TweenService:Create(SucNotif, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.5,-130,0,12)}):Play()
        task.delay(3.5, function()
            TweenService:Create(SucNotif, TweenInfo.new(0.18), {Position = UDim2.new(0.5,-130,0,-60)}):Play()
            task.delay(0.2, function() SucNotif.Visible = false end)
        end)
    end

    local function generateKeyCard()
        if isGuard() then showBlockNotif(); return end
        local toolsFolder = ReplicatedStorage:FindFirstChild("Tools")
        if not toolsFolder then showFeed("⚠  Pasta 'Tools' não encontrada.", C.Red); return end
        local keyCardTool = toolsFolder:FindFirstChild("Key Card")
        if not keyCardTool then
            for _, child in ipairs(toolsFolder:GetChildren()) do
                if string.lower(child.Name):find("key") and string.lower(child.Name):find("card") then
                    keyCardTool = child; break
                end
            end
        end
        if not keyCardTool then showFeed("⚠  Key Card não encontrada.", C.Red); return end
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if not bp then showFeed("⚠  Backpack não encontrado.", C.Red); return end
        if bp:FindFirstChild(keyCardTool.Name) or
           (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(keyCardTool.Name)) then
            showFeed("ℹ  Você já possui um Key Card.", C.Orange); return
        end
        keyCardTool:Clone().Parent = bp
        showSuccessNotif()
    end

    addSection(p, "Key Card")
    local infoCard = newCard(p, 52)
    local infoText = Instance.new("TextLabel", infoCard)
    infoText.Text = "Gera um Key Card no seu inventário.\nBloqueado para o time Guards."
    infoText.Font = Enum.Font.Gotham; infoText.TextSize = 11; infoText.TextColor3 = C.Muted
    infoText.BackgroundTransparency = 1; infoText.Size = UDim2.new(1,-20,1,0); infoText.Position = UDim2.new(0,12,0,0)
    infoText.TextXAlignment = Enum.TextXAlignment.Left; infoText.TextWrapped = true
    local _ics = Instance.new("UIStroke", infoCard); _ics.Color = C.Accent; _ics.Thickness = 0.8

    local genCard = newCard(p, 36)
    local genBtn = Instance.new("TextButton", genCard)
    genBtn.Text = "🔑  Gerar Key Card"; genBtn.Font = Enum.Font.GothamBold; genBtn.TextSize = 13
    genBtn.TextColor3 = C.Text; genBtn.BackgroundColor3 = C.Accent; genBtn.BorderSizePixel = 0
    genBtn.Size = UDim2.new(1,-20,0,26); genBtn.Position = UDim2.new(0,10,0.5,-13)
    Instance.new("UICorner", genBtn).CornerRadius = UDim.new(0, 5)
    local genCd = false
    genBtn.MouseEnter:Connect(function() if not genCd then tw(genBtn, {BackgroundColor3 = Color3.fromRGB(130,105,255)}, 0.08) end end)
    genBtn.MouseLeave:Connect(function() if not genCd then tw(genBtn, {BackgroundColor3 = C.Accent}, 0.08) end end)
    genBtn.MouseButton1Click:Connect(function()
        if genCd then return end; genCd = true
        tw(genBtn, {BackgroundColor3 = C.AccDim}, 0.08)
        generateKeyCard()
        task.delay(2, function() genCd = false; tw(genBtn, {BackgroundColor3 = C.Accent}, 0.15) end)
    end)

    addSection(p, "Seu Time Atual")
    local teamCard = newCard(p, 30)
    local teamLbl = Instance.new("TextLabel", teamCard)
    teamLbl.Font = Enum.Font.GothamBold; teamLbl.TextSize = 11; teamLbl.BackgroundTransparency = 1
    teamLbl.Size = UDim2.new(1,-16,1,0); teamLbl.Position = UDim2.new(0,10,0,0)
    teamLbl.TextXAlignment = Enum.TextXAlignment.Left
    local function updateTeamLabel()
        local team = LocalPlayer.Team
        if team then
            local blocked = isGuard()
            teamLbl.Text       = "Time: " .. team.Name .. (blocked and "  🔒 Bloqueado" or "  ✔ Liberado")
            teamLbl.TextColor3 = blocked and C.Red or C.Green
        else
            teamLbl.Text = "Time: Sem time"; teamLbl.TextColor3 = C.Muted
        end
    end
    updateTeamLabel()
    RunService.Heartbeat:Connect(updateTeamLabel)
end

do
    local dragging, dragStart, startPos
    Header.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = inp.Position; startPos = Win.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            local d = inp.Position - dragStart
            Win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X,
                                     startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
end

local isOpen = true
local function setOpen(v)
    isOpen = v
    if v then
        Win.Visible = true; Win.Size = UDim2.new(0,W,0,10)
        TweenService:Create(Win, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0,W,0,H)}):Play()
    else
        TweenService:Create(Win, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(0,W,0,10)}):Play()
        task.delay(0.18, function() Win.Visible = false end)
    end
end

CloseBtn.MouseButton1Click:Connect(function() setOpen(false) end)
UserInputService.InputBegan:Connect(function(inp)
    if inp.KeyCode == Enum.KeyCode.RightControl then setOpen(not isOpen) end
end)

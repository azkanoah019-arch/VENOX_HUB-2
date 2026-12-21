-- VENOX HUB V21.3 | FLY V5.2 (PATCH #11 — FLY FIX)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- ===== ANTI DOUBLE-RUN =====
if _G.VENOX_RUNNING_GLOBAL then
    _G.VENOX_RUNNING_GLOBAL = false
    task.wait(0.6)
end
_G.VENOX_RUNNING_GLOBAL = true

if _G.VENOX_HUB and _G.VENOX_HUB.kill then
    pcall(_G.VENOX_HUB.kill)
    task.wait(0.5)
end
for _, v in pairs(LocalPlayer.PlayerGui:GetChildren()) do
    if v:IsA("ScreenGui") and (v.Name == "VENOXHUB" or v.Name == "VENOX_GAVZ") then
        pcall(function() v:Destroy() end)
    end
end
for _, v in pairs(Workspace:GetDescendants()) do
    if v.Name == "VenoxFloat" or v.Name == "VenoxFly" then
        pcall(function() v:Destroy() end)
    end
end

local VENOX_RUNNING = true
local SCRIPT_START_TICK = tick()

-- ===== CONNECTION REGISTRY =====
local conns = {}
local tweenConns = {}
local pageConns = {}
local cameraViewportConn = nil
local function addConn(c)
    if c then table.insert(conns, c) end
    return c
end
local function addTweenConn(t)
    if t then table.insert(tweenConns, t) end
    return t
end
local function addPageConn(c)
    if c then table.insert(pageConns, c) end
    return c
end
local function clearPageConns()
    for _, c in ipairs(pageConns) do pcall(function() c:Disconnect() end) end
    table.clear(pageConns)
end
local function pruneTweenConns()
    local keep = {}
    for _, t in ipairs(tweenConns) do
        local ok, state = pcall(function() return t.PlaybackState end)
        if ok and state == Enum.PlaybackState.Playing then
            table.insert(keep, t)
        else
            pcall(function() t:Cancel() end)
        end
    end
    tweenConns = keep
end
local function cleanupConns()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    for _, t in ipairs(tweenConns) do pcall(function() t:Cancel() end) end
    table.clear(tweenConns)
    clearPageConns()
    if cameraViewportConn then
        pcall(function() cameraViewportConn:Disconnect() end)
        cameraViewportConn = nil
    end
end

-- ===== REMOTES =====
local RemotesFolder = ReplicatedStorage:WaitForChild("Remotes", 15)
local CommF = nil
if RemotesFolder then
    CommF = RemotesFolder:WaitForChild("CommF_", 10)
end
local function getCommF()
    if CommF and CommF.Parent then return CommF end
    if RemotesFolder then
        CommF = RemotesFolder:FindFirstChild("CommF_")
    end
    return CommF
end

-- ===== COMBAT REMOTES (dari kode lama) =====
local CombatRemotes = {}
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") then
        local n = obj.Name:lower()
        if n:find("combat") or n:find("melee") or n:find("sword")
        or n:find("attack") or n:find("hit") then
            table.insert(CombatRemotes, obj)
        end
    end
end

-- ===== COLORS =====
local GREEN  = Color3.fromRGB(0, 210, 110)
local DARK   = Color3.fromRGB(10, 20, 15)
local PANEL  = Color3.fromRGB(15, 30, 22)
local WHITE  = Color3.fromRGB(255, 255, 255)
local YELLOW = Color3.fromRGB(255, 215, 0)
local RED    = Color3.fromRGB(255, 80, 80)
local CYAN   = Color3.fromRGB(80, 220, 255)
local SIDEBAR= Color3.fromRGB(5, 12, 8)

local UIState = _G.VENOX_UI_STATE or {
    scale = 1.0,
    accent = GREEN,
    showNotif = true,
}
_G.VENOX_UI_STATE = UIState
if UIState.accent == nil then UIState.accent = GREEN end
if UIState.scale == nil then UIState.scale = 1.0 end
if UIState.showNotif == nil then UIState.showNotif = true end

local QuestCache = _G.VENOX_QUEST_CACHE or {}
_G.VENOX_QUEST_CACHE = QuestCache

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "VENOXHUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local function getCamera()
    return workspace.CurrentCamera
end

local function calcUISize()
    local cam = getCamera()
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local vx, vy = vp.X, vp.Y
    local baseW = math.min(600, math.max(280, vx - 20))
    local baseH = math.min(380, math.max(200, vy - 40))
    local w = math.clamp(math.floor(baseW * UIState.scale), 240, math.max(240, vx - 10))
    local h = math.clamp(math.floor(baseH * UIState.scale), 180, math.max(180, vy - 20))
    return w, h
end
local function calcSidebarW(totalW)
    return math.clamp(math.floor(totalW * 0.28), 110, 150)
end
local maxW, maxH = calcUISize()

local main = Instance.new("Frame")
main.Name = "MainFrame"
main.Size = UDim2.new(0, maxW, 0, maxH)
main.Position = UDim2.new(0.5, -maxW/2, 0.5, -maxH/2)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.ZIndex = 2
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main); mainStroke.Color = UIState.accent; mainStroke.Thickness = 1.5

local sidebar = Instance.new("Frame")
local sidebarW = calcSidebarW(maxW)
sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
sidebar.BackgroundColor3 = SIDEBAR
sidebar.ZIndex = 3
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 12)
local sideCover = Instance.new("Frame")
sideCover.Size = UDim2.new(0, 20, 1, 0); sideCover.Position = UDim2.new(1, -20, 0, 0)
sideCover.BackgroundColor3 = SIDEBAR; sideCover.BorderSizePixel = 0; sideCover.ZIndex = 3; sideCover.Parent = sidebar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 30); title.Position = UDim2.fromOffset(15, 12)
title.BackgroundTransparency = 1; title.Text = "MILIK @NoahBusted404"
title.TextColor3 = WHITE; title.Font = Enum.Font.GothamBold; title.TextSize = 12
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 4; title.Parent = sidebar

local dragBar = Instance.new("TextButton")
dragBar.Size = UDim2.new(1, 0, 0, 52)
dragBar.Position = UDim2.new(0, 0, 0, 0)
dragBar.BackgroundTransparency = 1
dragBar.Text = ""
dragBar.ZIndex = 20
dragBar.Active = true
dragBar.Parent = sidebar

local function navButton(text, icon, yPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.85, 0, 0, 32); b.Position = UDim2.new(0.075, 0, 0, yPos)
    b.BackgroundColor3 = SIDEBAR; b.Text = ""
    b.ZIndex = 4; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, -38, 1, 0); txt.Position = UDim2.fromOffset(38, 0)
    txt.BackgroundTransparency = 1; txt.Text = text
    txt.TextColor3 = WHITE; txt.Font = Enum.Font.GothamBold; txt.TextSize = 12
    txt.TextXAlignment = Enum.TextXAlignment.Left; txt.ZIndex = 5; txt.Parent = b
    local icn = Instance.new("TextLabel")
    icn.Size = UDim2.fromOffset(28, 28); icn.Position = UDim2.new(0, 8, 0.5, -14)
    icn.BackgroundTransparency = 1; icn.Text = icon
    icn.TextColor3 = WHITE; icn.Font = Enum.Font.GothamBold; icn.TextSize = 15
    icn.ZIndex = 5; icn.Parent = b
    return b, txt, icn
end

local homeBtn, homeTxt, homeIcn = navButton("Home", "🏠", 57)
local farmBtn, farmTxt, farmIcn = navButton("Farming", "⚔️", 94)
local shopBtn, shopTxt, shopIcn = navButton("Toko", "🛒", 131)
local guideBtn, guideTxt, guideIcn = navButton("Guide", "📖", 168)
local setBtn, setTxt, setIcn = navButton("Settings", "⚙️", 205)
local aboutBtn, aboutTxt, aboutIcn = navButton("About", "ℹ️", 242)

local function allNavBtns()
    return {
        {homeBtn, homeTxt, homeIcn}, {farmBtn, farmTxt, farmIcn},
        {shopBtn, shopTxt, shopIcn}, {guideBtn, guideTxt, guideIcn},
        {setBtn, setTxt, setIcn}, {aboutBtn, aboutTxt, aboutIcn},
    }
end

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30); close.Position = UDim2.new(1, -45, 0, 15)
close.BackgroundColor3 = DARK; close.Text = "X"; close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold; close.TextSize = 14; close.ZIndex = 5; close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
local closeStroke = Instance.new("UIStroke", close); closeStroke.Color = UIState.accent

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 30); minimize.Position = UDim2.new(1, -85, 0, 15)
minimize.BackgroundColor3 = DARK; minimize.Text = "-"; minimize.TextColor3 = WHITE
minimize.Font = Enum.Font.GothamBold; minimize.TextSize = 14; minimize.ZIndex = 5; minimize.Parent = main
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)
local minStroke = Instance.new("UIStroke", minimize); minStroke.Color = UIState.accent

local function repositionTopButtons()
    local w = main.Size.X.Offset
    if w <= 0 then return end
    if w < 200 then
        close.Position = UDim2.new(1, -45, 0, 15)
        minimize.Position = UDim2.new(1, -45, 0, 50)
    else
        close.Position = UDim2.new(1, -45, 0, 15)
        minimize.Position = UDim2.new(1, -85, 0, 15)
    end
end

local floatingLogo = Instance.new("TextButton")
floatingLogo.Size = UDim2.fromOffset(50, 50); floatingLogo.Position = UDim2.new(0, 15, 0.5, -25)
floatingLogo.BackgroundColor3 = DARK; floatingLogo.Text = "VX"
floatingLogo.TextColor3 = UIState.accent; floatingLogo.TextSize = 18; floatingLogo.Font = Enum.Font.GothamBold
floatingLogo.Visible = false; floatingLogo.ZIndex = 10; floatingLogo.Parent = gui
Instance.new("UICorner", floatingLogo).CornerRadius = UDim.new(1, 0)
local floatStroke = Instance.new("UIStroke", floatingLogo); floatStroke.Color = UIState.accent

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -sidebarW, 1, 0); content.Position = UDim2.fromOffset(sidebarW, 0)
content.BackgroundTransparency = 1; content.ZIndex = 3; content.Parent = main
local contentScroll = Instance.new("ScrollingFrame", content)
contentScroll.Size = UDim2.new(1, -10, 1, -10); contentScroll.Position = UDim2.fromOffset(5, 5)
contentScroll.BackgroundTransparency = 1; contentScroll.BorderSizePixel = 0
contentScroll.ScrollBarThickness = 2; contentScroll.ScrollBarImageColor3 = UIState.accent
contentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

local currentPage = "Home"

local function clearContent()
    clearPageConns()
    for _, v in ipairs(contentScroll:GetChildren()) do
        if v:IsA("GuiObject") then pcall(function() v:Destroy() end) end
    end
end

-- ===== NOTIFICATIONS =====
local notifContainer = Instance.new("Frame")
notifContainer.Name = "NotifContainer"
notifContainer.Size = UDim2.new(0, 260, 1, -40)
notifContainer.Position = UDim2.new(1, -270, 0, 20)
notifContainer.BackgroundTransparency = 1
notifContainer.ZIndex = 50
notifContainer.Parent = gui
local notifList = Instance.new("UIListLayout", notifContainer)
notifList.SortOrder = Enum.SortOrder.LayoutOrder
notifList.Padding = UDim.new(0, 6)
notifList.VerticalAlignment = Enum.VerticalAlignment.Top

local function updateNotifLayout()
    local cam = getCamera()
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local w = math.min(260, math.max(140, math.floor(vp.X * 0.55)))
    notifContainer.Size = UDim2.new(0, w, 1, -40)
    notifContainer.Position = UDim2.new(1, -(w + 10), 0, 20)
end

local notifCounter = 0
local notifActiveCount = 0
local function pushNotif(msg, color)
    if not UIState.showNotif then return end
    if not msg or msg == "" then return end
    if notifActiveCount >= 6 then
        local oldest = nil
        for _, child in ipairs(notifContainer:GetChildren()) do
            if child:IsA("Frame") then
                if not oldest or child.LayoutOrder < oldest.LayoutOrder then
                    oldest = child
                end
            end
        end
        if oldest then
            notifActiveCount = notifActiveCount - 1
            oldest:Destroy()
        end
    end
    notifCounter = notifCounter + 1
    if notifCounter > 10000 then notifCounter = 1 end
    notifActiveCount = notifActiveCount + 1
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 40)
    f.BackgroundColor3 = Color3.fromRGB(20, 40, 30)
    f.BackgroundTransparency = 0.1
    f.BorderSizePixel = 0
    f.ZIndex = 51
    f.LayoutOrder = notifCounter
    f.Parent = notifContainer
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 6)
    local st = Instance.new("UIStroke", f); st.Color = color or UIState.accent; st.Thickness = 1.5
    local lbl = Instance.new("TextLabel", f)
    lbl.Size = UDim2.new(1, -16, 1, 0); lbl.Position = UDim2.fromOffset(8, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = msg
    lbl.TextColor3 = WHITE; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.TextTruncate = Enum.TextTruncate.AtEnd
    lbl.ZIndex = 52
    task.delay(2.5, function()
        if not f.Parent then return end
        local tw1 = TweenService:Create(f, TweenInfo.new(0.5), {BackgroundTransparency = 1})
        local tw2 = TweenService:Create(lbl, TweenInfo.new(0.5), {TextTransparency = 1})
        addTweenConn(tw1); addTweenConn(tw2)
        tw1:Play(); tw2:Play()
        task.delay(0.5, function()
            if f and f.Parent then
                f:Destroy()
                notifActiveCount = math.max(0, notifActiveCount - 1)
            end
        end)
    end)
end

-- ===== DATA =====
local SHOP = {
    Swords = {
        {"Katana", "Katana", 1000}, {"Cutlass", "Cutlass", 1000}, {"Iron Mace", "Iron Mace", 25000},
        {"Dual Katana", "Dual Katana", 15000}, {"Triple Katana", "Triple Katana", 60000},
        {"Dark Blade", "Dark Blade", 800000}, {"Shisui", "Shisui", 100000}
    },
    Fruits = {
        {"Rocket", "Rocket-Rocket", 50000}, {"Spin", "Spin-Spin", 75000}, {"Chop", "Chop-Chop", 100000},
        {"Spring", "Spring-Spring", 150000}, {"Bomb", "Bomb-Bomb", 180000}, {"Smoke", "Smoke-Smoke", 200000},
        {"Flame", "Flame-Flame", 250000}, {"Ice", "Ice-Ice", 350000}, {"Sand", "Sand-Sand", 420000},
        {"Dark", "Dark-Dark", 500000}, {"Light", "Light-Light", 650000}, {"Magma", "Magma-Magma", 850000},
        {"Quake", "Quake-Quake", 1000000}, {"Buddha", "Buddha-Buddha", 1200000}, {"Love", "Love-Love", 1300000},
        {"Spider", "Spider-Spider", 1500000}, {"Sound", "Sound-Sound", 1700000}, {"Phoenix", "Phoenix-Phoenix", 1800000},
        {"Portal", "Portal-Portal", 1900000}, {"Rumble", "Rumble-Rumble", 2100000}, {"Dough", "Dough-Dough", 2800000},
        {"Shadow", "Shadow-Shadow", 2900000}, {"Venom", "Venom-Venom", 3000000}, {"Control", "Control-Control", 3200000},
        {"Spirit", "Spirit-Spirit", 3400000}, {"Dragon", "Dragon-Dragon", 3500000}, {"Leopard", "Leopard-Leopard", 5000000}
    },
    Haki = {
        {"Buso (Armament)", "Buso", "2.5M"}, {"Ken (Observation)", "Ken", "2.5M"}, {"Haoshoku (Conqueror)", "Haoshoku", "Event"}
    }
}

local BOSS_LIST = {
    "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral",
    "Saber Expert", "Warden", "Chief Warden", "Swan", "Magma Admiral",
    "Fishman Lord", "Wysper", "Thunder God", "Dragon", "Cyborg", "Ice Admiral",
    "Darkbeard", "Longma", "Soul Reaper", "Cursed Captain", "Cake Queen"
}

local BOSS_SET = {}
for _, b in ipairs(BOSS_LIST) do BOSS_SET[b:lower()] = true end

local function isBossName(nm)
    if type(nm) ~= "string" then return false end
    local low = nm:lower()
    if BOSS_SET[low] then return true end
    for _, b in ipairs(BOSS_LIST) do
        local bl = b:lower()
        if low == bl then return true end
        local idx = 1
        while true do
            local start = low:find(bl, idx, true)
            if not start then break end
            local beforeOk = (start == 1) or (low:sub(start - 1, start - 1):match("%W") ~= nil)
            local afterPos = start + #bl
            local afterOk = (afterPos > #low) or (low:sub(afterPos, afterPos):match("%W") ~= nil)
            if beforeOk and afterOk then return true end
            idx = start + 1
        end
    end
    return false
end

local function bossNameMatches(enemyName, selected)
    if selected == "Semua Boss" then return true end
    local low = enemyName:lower()
    local selLow = selected:lower()
    if low == selLow then return true end
    local idx = 1
    while true do
        local start = low:find(selLow, idx, true)
        if not start then break end
        local beforeOk = (start == 1) or (low:sub(start - 1, start - 1):match("%W") ~= nil)
        local afterPos = start + #selLow
        local afterOk = (afterPos > #low) or (low:sub(afterPos, afterPos):match("%W") ~= nil)
        if beforeOk and afterOk then return true end
        idx = start + 1
    end
    return false
end

local QUEST_LIST = {
    {Name="Bandit",     Lv=1,   Pos=Vector3.new(1040, 16, 1180),     NPC="Bandit",     QuestName="Bandit"},
    {Name="Jungle",     Lv=10,  Pos=Vector3.new(-1600, 30, 150),     NPC="Monkey",     QuestName="Monkey"},
    {Name="Pirate",     Lv=15,  Pos=Vector3.new(-1010, 30, 3560),    NPC="Pirate",     QuestName="Pirate"},
    {Name="Desert",     Lv=30,  Pos=Vector3.new(1100, 30, 500),      NPC="Brute",      QuestName="Brute"},
    {Name="Frozen",     Lv=60,  Pos=Vector3.new(-1100, 30, -1100),   NPC="Snow",       QuestName="Snow"},
    {Name="Marine",     Lv=90,  Pos=Vector3.new(-5000, 30, 4000),    NPC="Marine",     QuestName="Marine"},
    {Name="Sky",        Lv=120, Pos=Vector3.new(-5000, 500, -1500),  NPC="Sky",        QuestName="Sky"},
    {Name="Prison",     Lv=150, Pos=Vector3.new(5000, 30, 500),      NPC="Prisoner",   QuestName="Prisoner"},
    {Name="Colosseum",  Lv=190, Pos=Vector3.new(-1500, 30, -3000),   NPC="Colosseum",  QuestName="Colosseum"},
    {Name="Magma",      Lv=220, Pos=Vector3.new(-5000, 30, -5000),   NPC="Magma",      QuestName="Magma"},
    {Name="Cursed",     Lv=300, Pos=Vector3.new(9000, 30, 1500),     NPC="Cursed",     QuestName="Cursed"},
    {Name="Haunted",    Lv=350, Pos=Vector3.new(-9000, 30, 5000),    NPC="Haunted",    QuestName="Haunted"},
    {Name="Hydra",      Lv=400, Pos=Vector3.new(6000, 30, -3000),    NPC="Hydra",      QuestName="Hydra"},
}

local function isValidQuest(q)
    if not q or not q.Pos then return false end
    local p = q.Pos
    if math.abs(p.X) > 12000 or math.abs(p.Z) > 12000 then return false end
    if p.Y < 10 or p.Y > 600 then return false end
    return true
end

local QUEST_ARRIVAL_RADIUS = 32
local QUEST_FLY_SPEED_FAR = 75
local QUEST_FLY_SPEED_NEAR = 22
local QUEST_SLOW_RADIUS = 300
local QUEST_NOCLIP = true
local QUEST_FLY_HEIGHT = 15

local ShopLog = {}
local shopTab = "Swords"
local AutoBuySword, AutoBuyFruit, AutoBuyHaki = false, false, false
local BossDropdownOpen = false
local SelectedBoss = "Semua Boss"
local FarmMobMode = false
local FarmBossMode = false
local AutoQuest = false
local movementLock = nil
local buyCooldown = {}
local ownedItems = {}
local myCash = 0
local cashKnown = false
local lastLevelSeen = nil
local lastScanTime = 0
local SCAN_THROTTLE = 0.3
local respawnToken = 0
local noclipActive = false
local questNilCount = {}

local function addLog(msg, color)
    local elapsed = tick() - SCRIPT_START_TICK
    local mm = math.floor(elapsed / 60)
    local ss = math.floor(elapsed % 60)
    local stamp = string.format("[%02d:%02d]", mm, ss)
    table.insert(ShopLog, {msg = stamp .. " " .. msg, color = color or WHITE, t = tick()})
    if #ShopLog > 8 then table.remove(ShopLog, 1) end
end

-- ===== INVENTORY / CASH =====
local function syncInventory()
    local commF = getCommF()
    if not commF then return end
    ownedItems = {}
    local ok, inv = pcall(function() return commF:InvokeServer("getInventory") end)
    if ok and type(inv) == "table" then
        if inv.Fruits and type(inv.Fruits) == "table" then
            for name in pairs(inv.Fruits) do
                ownedItems[name] = true
                ownedItems[name .. "-" .. name] = true
            end
        end
        if inv.Swords and type(inv.Swords) == "table" then
            for name in pairs(inv.Swords) do ownedItems[name] = true end
        end
        if inv.Inventory and type(inv.Inventory) == "table" then
            for name in pairs(inv.Inventory) do ownedItems[name] = true end
        end
    end
    local ok2, info = pcall(function() return commF:InvokeServer("getPlayerCash") end)
    if ok2 and type(info) == "number" then
        myCash = info; cashKnown = true
    else
        local ok3, info2 = pcall(function() return commF:InvokeServer("GetInfo") end)
        if ok3 and type(info2) == "table" and type(info2.Money) == "number" then
            myCash = info2.Money; cashKnown = true
        end
    end
end

local function refreshCash()
    local commF = getCommF()
    if not commF then return end
    local ok, info = pcall(function() return commF:InvokeServer("getPlayerCash") end)
    if ok and type(info) == "number" then
        myCash = info; cashKnown = true; return
    end
    local ok2, info2 = pcall(function() return commF:InvokeServer("GetInfo") end)
    if ok2 and type(info2) == "table" and type(info2.Money) == "number" then
        myCash = info2.Money; cashKnown = true
    end
end

local function hasItem(itemName)
    if ownedItems[itemName] then return true end
    if itemName == "Buso" or itemName == "Ken" or itemName == "Haoshoku" then
        local commF = getCommF()
        if commF then
            local ok, info = pcall(function() return commF:InvokeServer("GetInfo") end)
            if ok and type(info) == "table" then
                local haki = info.Haki or info.Hakis or info.Buso
                if type(haki) == "table" and haki[itemName] then
                    ownedItems[itemName] = true
                    return true
                end
            end
        end
        return false
    end
    local commF = getCommF()
    if commF then
        local ok, res = pcall(function() return commF:InvokeServer("HasItem", itemName) end)
        if ok and res == true then
            ownedItems[itemName] = true
            return true
        end
    end
    return false
end

-- ===== BUY =====
local function isSuccessResult(res)
    return res == true or res == "success" or res == "ok" or res == "accepted"
end

local function buyItem(itemName, price)
    local commF = getCommF()
    if not commF then addLog("CommF_ not found", RED); return "error" end
    if hasItem(itemName) then addLog("Udah punya: " .. itemName, YELLOW); return "owned" end
    if price and cashKnown and myCash < price then
        addLog("UANG LU BELUM CUKUP BEGOK", RED)
        pushNotif("UANG LU BELUM CUKUP BEGOK", RED)
        return "nocash"
    end
    local names = {itemName}
    local short = itemName:match("^([^%-]+)")
    if short and short ~= itemName then table.insert(names, short) end
    for _, nm in ipairs(names) do
        local ok, res = pcall(function() return commF:InvokeServer("BuyItem", nm) end)
        if ok then
            if isSuccessResult(res) then
                addLog("Bought: " .. nm, GREEN)
                ownedItems[nm] = true
                refreshCash()
                pushNotif("Bought: " .. nm, GREEN)
                return "bought"
            elseif res == false then
                refreshCash()
                if price and cashKnown and myCash < price then
                    addLog("UANG LU BELUM CUKUP BEGOK", RED)
                    pushNotif("UANG LU BELUM CUKUP BEGOK", RED)
                    return "nocash"
                else
                    addLog("Rejected: " .. nm, RED)
                    return "rejected"
                end
            end
        end
    end
    for _, nm in ipairs(names) do
        local ok, res = pcall(function() return commF:InvokeServer("Buy", nm) end)
        if ok and isSuccessResult(res) then
            addLog("Bought: " .. nm, GREEN)
            ownedItems[nm] = true
            refreshCash()
            return "bought"
        end
    end
    refreshCash()
    if price and cashKnown and myCash < price then
        addLog("UANG LU BELUM CUKUP BEGOK", RED)
        return "nocash"
    end
    addLog("Failed: " .. itemName, RED)
    return "error"
end

local function buyHaki(hakiName)
    local commF = getCommF()
    if not commF then return "error" end
    local ok, res = pcall(function() return commF:InvokeServer(hakiName) end)
    if ok and isSuccessResult(res) then
        addLog("Haki: " .. hakiName, GREEN)
        pushNotif("Haki: " .. hakiName, GREEN)
        ownedItems[hakiName] = true
        return "bought"
    end
    addLog("Haki Failed: " .. hakiName, RED)
    return "rejected"
end

-- ===== COMBAT =====
local currentTarget = nil
local floatBV = nil
local noclipConn = nil
local C = { AllInOne = false }
local origCollide = {}

local function getMyLevel()
    local sources = {
        LocalPlayer:FindFirstChild("Data"),
        LocalPlayer:FindFirstChild("leaderstats")
    }
    for _, src in ipairs(sources) do
        if src then
            local lvl = src:FindFirstChild("Level") or src:FindFirstChild("Lvl")
            if lvl and lvl:IsA("ValueBase") then return lvl.Value end
        end
    end
    return nil
end

local function getMyHP()
    local char = LocalPlayer.Character
    if not char then return nil, nil end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then return math.floor(hum.Health), math.floor(hum.MaxHealth) end
    return nil, nil
end

local lastAttackTime = 0
local ATTACK_INTERVAL = 0.15
local lastLevelQuery = 0

local function doAttack()
    local commF = getCommF()
    if not commF then return end
    local char = LocalPlayer.Character
    if not char then return end
    local now = tick()
    if now - lastAttackTime < ATTACK_INTERVAL then return end
    lastAttackTime = now
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        local toolName = tool.Name
        local ok1, res1 = pcall(function() return commF:InvokeServer("RegisterAttack", toolName) end)
        if not ok1 or res1 == nil or res1 == false then
            pcall(function() commF:InvokeServer("RegisterAttack", toolName, toolName) end)
        end
        pcall(function() commF:InvokeServer("RegisterHit", toolName, 1, 1) end)
        pcall(function() tool:Activate() end)
    else
        local okInfo, info = pcall(function() return commF:InvokeServer("GetInfo") end)
        local fruitName = nil
        if okInfo and type(info) == "table" then
            fruitName = info.Fruit or info.FruitName or info.DevilFruit
        end
        if fruitName and fruitName ~= "" then
            pcall(function() commF:InvokeServer("RegisterAttack", fruitName) end)
            pcall(function() commF:InvokeServer("RegisterHit", fruitName, 1, 1) end)
        else
            pcall(function() commF:InvokeServer("RegisterAttack", "Fruit") end)
            pcall(function() commF:InvokeServer("RegisterHit", "Fruit", 1, 1) end)
        end
    end
end

local function isAccessoryPart(p)
    local parent = p.Parent
    while parent and parent ~= LocalPlayer.Character do
        if parent:IsA("Accessory") or parent:IsA("Tool") then return true end
        parent = parent.Parent
    end
    return false
end

local function resetCharacterCollide()
    local char = LocalPlayer.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and not isAccessoryPart(p) then
            local orig = origCollide[p]
            if orig ~= nil then
                pcall(function() p.CanCollide = orig end)
                origCollide[p] = nil
            else
                pcall(function() p.CanCollide = true end)
            end
        end
    end
end

local function stopFloat()
    if floatBV then
        pcall(function() floatBV:Destroy() end)
        floatBV = nil
    end
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hrp then pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end) end
        if hum then pcall(function() hum.PlatformStand = false end) end
    end
end

-- ===== QUEST STATE =====
local questTargetPos = nil
local questLastProgress = 0
local questLastPos = nil
local questNoclipConn = nil
local questFlying = false
local questReached = false
local questBlacklist = {}
local questLastIslandName = nil
local questAccepted = QuestCache
local questAcceptPending = false

local function questEnableNoclip()
    if not QUEST_NOCLIP then return end
    if questNoclipConn then return end
    noclipActive = true
    questNoclipConn = RunService.Stepped:Connect(function()
        if not noclipActive then return end
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") and not isAccessoryPart(p) then
                    if origCollide[p] == nil then origCollide[p] = p.CanCollide end
                    p.CanCollide = false
                end
            end
        end
    end)
    addConn(questNoclipConn)
end

local function questStopFly()
    questFlying = false
    if questNoclipConn then
        pcall(function() questNoclipConn:Disconnect() end)
        questNoclipConn = nil
    end
    noclipActive = false
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
    end
    resetCharacterCollide()
    movementLock = nil
    questTargetPos = nil
    questLastProgress = 0
    questLastPos = nil
end

local function cleanUtility()
    local char = LocalPlayer.Character
    if char then
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if hrp then pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end) end
    end
    if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
    if questNoclipConn then pcall(function() questNoclipConn:Disconnect() end) questNoclipConn = nil end
    noclipActive = false
    questTargetPos = nil
    questLastProgress = 0
    questLastPos = nil
    questFlying = false
    questReached = false
    questLastIslandName = nil
    questAcceptPending = false
    currentTarget = nil
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            pcall(function()
                if hum.PlatformStand then hum.PlatformStand = false end
                if hum:GetState() == Enum.HumanoidStateType.Physics then
                    hum:ChangeState(Enum.HumanoidStateType.Freefall)
                end
            end)
        end
    end
    resetCharacterCollide()
    movementLock = nil
end

local function tryAcceptQuest(islandName, npcName)
    if not islandName or not npcName then return false end
    if questAccepted[islandName] then return true end
    if questAcceptPending then return false end
    questAcceptPending = true
    local commF = getCommF()
    if not commF then questAcceptPending = false; return false end
    local attempts = {
        {"StartQuest", npcName},
        {"AcceptQuest", npcName},
        {"StartQuest", islandName},
        {"AcceptQuest", islandName},
    }
    local success = false
    local gotNil = false
    for _, pair in ipairs(attempts) do
        local ok, res = pcall(function() return commF:InvokeServer(pair[1], pair[2]) end)
        if ok then
            if isSuccessResult(res) then
                success = true
                break
            elseif res == nil then
                gotNil = true
            end
        end
        task.wait(0.2)
    end
    questAcceptPending = false
    if success then
        questAccepted[islandName] = true
        questNilCount[islandName] = 0
        pushNotif("Quest accepted: " .. islandName, UIState.accent)
        return true
    end
    if gotNil then
        questNilCount[islandName] = (questNilCount[islandName] or 0) + 1
        if questNilCount[islandName] >= 3 then
            questBlacklist[islandName] = tick()
            questNilCount[islandName] = 0
            addLog("Quest gagal 3x: " .. islandName, RED)
        end
        return false
    end
    questBlacklist[islandName] = tick()
    return false
end

-- ===== AUTO FARM (LEGACY — float 9 studs, P=2500) =====
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        if not gui or not gui.Parent then
            task.wait(0.5)
        else
            task.wait(0.1)
            if movementLock == nil or movementLock == "farm" then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    local hrp = char.HumanoidRootPart
                    local hum = char:FindFirstChildOfClass("Humanoid")
                    local center = hrp.Position
                    if C.AllInOne then
                        if movementLock == nil then movementLock = "farm" end
                        if movementLock == "farm" then
                            if not noclipConn then
                                noclipActive = true
                                noclipConn = RunService.Stepped:Connect(function()
                                    if not noclipActive then return end
                                    local c = LocalPlayer.Character
                                    if c then
                                        for _, p in ipairs(c:GetDescendants()) do
                                            if p:IsA("BasePart") and not isAccessoryPart(p) then
                                                if origCollide[p] == nil then origCollide[p] = p.CanCollide end
                                                p.CanCollide = false
                                            end
                                        end
                                    end
                                end)
                                addConn(noclipConn)
                            end
                            local scanNow = tick()
                            if scanNow - lastScanTime >= SCAN_THROTTLE then
                                lastScanTime = scanNow
                                local enemies = Workspace:FindFirstChild("Enemies")
                                if enemies then
                                    local best, dist = nil, 500
                                    for _, e in ipairs(enemies:GetChildren()) do
                                        if e:FindFirstChild("HumanoidRootPart") and e:FindFirstChild("Humanoid") and e.Humanoid.Health > 0 then
                                            local nm = e.Name
                                            local isBoss = isBossName(nm)
                                            local okPick = false
                                            if FarmMobMode and not isBoss then okPick = true end
                                            if FarmBossMode and isBoss and bossNameMatches(nm, SelectedBoss) then okPick = true end
                                            if okPick then
                                                local d = (center - e.HumanoidRootPart.Position).Magnitude
                                                if d < dist then dist = d; best = e end
                                            end
                                        end
                                    end
                                    currentTarget = best
                                else
                                    currentTarget = nil
                                end
                            end
                            if currentTarget and not currentTarget.Parent then currentTarget = nil end
                            if currentTarget and currentTarget:FindFirstChild("Humanoid") and currentTarget.Humanoid.Health <= 0 then currentTarget = nil end
                            if currentTarget and currentTarget.Parent and currentTarget:FindFirstChild("HumanoidRootPart") then
                                local targetPos = currentTarget.HumanoidRootPart.Position + Vector3.new(0, 9, 0)
                                if not floatBV or not floatBV.Parent then
                                    if hum then hum.PlatformStand = true end
                                    floatBV = Instance.new("BodyVelocity")
                                    floatBV.Name = "VenoxFloat"
                                    floatBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                                    floatBV.Velocity = Vector3.zero
                                    floatBV.P = 2500
                                    floatBV.Parent = hrp
                                end
                                local delta = targetPos - hrp.Position
                                if delta.Magnitude > 1 then
                                    floatBV.Velocity = delta.Unit * math.clamp(delta.Magnitude * 5, 0, 50)
                                else
                                    floatBV.Velocity = Vector3.zero
                                    local look = CFrame.lookAt(hrp.Position, Vector3.new(currentTarget.HumanoidRootPart.Position.X, hrp.Position.Y, currentTarget.HumanoidRootPart.Position.Z))
                                    hrp.CFrame = hrp.CFrame:Lerp(look, 0.3)
                                end
                            else
                                if floatBV or noclipConn then cleanUtility() end
                            end
                        end
                    else
                        if movementLock ~= "quest" and (floatBV or noclipConn) then
                            cleanUtility()
                        end
                        currentTarget = nil
                    end
                end
            end
        end
    end
end)

-- ===== AUTO HIT (V20.9 LOGIC — fire semua CombatRemotes + VirtualUser) =====
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        if not gui or not gui.Parent then
            task.wait(0.5)
        else
            task.wait(0.02)
            if currentTarget and currentTarget.Parent and currentTarget:FindFirstChild("HumanoidRootPart") and C.AllInOne then
                local char = LocalPlayer.Character
                if char then
                    for _, remote in ipairs(CombatRemotes) do
                        pcall(function() remote:FireServer(currentTarget.HumanoidRootPart) end)
                    end
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then pcall(function() tool:Activate() end) end
                    pcall(function()
                        VirtualUser:CaptureController()
                        VirtualUser:ClickButton1(Vector2.new())
                    end)
                end
            end
        end
    end
end)

-- ===== QUEST LOOP (FLY — PATCH #11 ANTI LONCAT-LONCAT + ANTI STUCK) =====
local function pickQuestIsland(lvl)
    if not lvl then return nil end
    for i = #QUEST_LIST, 1, -1 do
        local isl = QUEST_LIST[i]
        if isValidQuest(isl) and lvl >= isl.Lv then
            local bl = questBlacklist[isl.Name]
            if not bl or (tick() - bl) > 15 then
                return isl
            end
        end
    end
    return nil
end

addConn(RunService.RenderStepped:Connect(function(dt)
    if not VENOX_RUNNING or not _G.VENOX_RUNNING_GLOBAL then return end
    if not AutoQuest then
        if questFlying then questStopFly() end
        return
    end
    if movementLock ~= nil and movementLock ~= "quest" then
        if questFlying then questStopFly() end
        return
    end
    if movementLock == nil then movementLock = "quest" end

    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChildOfClass("Humanoid") then return end
    local hrp = char.HumanoidRootPart
    local hum = char:FindFirstChildOfClass("Humanoid")

    -- PATCH #11: Destroy floatBV kalau nyangkut dari Auto Farm
    if floatBV then
        pcall(function() floatBV:Destroy() end)
        floatBV = nil
    end

    local lvl = getMyLevel()
    if not lvl then
        if tick() - lastLevelQuery > 5 then
            lastLevelQuery = tick()
            local commF = getCommF()
            if commF then
                local ok, res = pcall(function() return commF:InvokeServer("getPlayerLevel") end)
                if ok and type(res) == "number" then lvl = res end
            end
        end
    end
    if not lvl then return end

    -- Level up → reset state
    if lastLevelSeen and lvl > lastLevelSeen then
        questReached = false
        questBlacklist = {}
        questLastIslandName = nil
        questNilCount = {}
    end
    lastLevelSeen = lvl

    local bestIsland = pickQuestIsland(lvl)
    if not bestIsland then
        if questFlying then questStopFly() end
        return
    end

    -- PATCH #11: Validasi koordinat pulau
    if not isValidQuest(bestIsland) or bestIsland.Pos.Y < 10 then
        questBlacklist[bestIsland.Name] = tick()
        pushNotif("Invalid pos: " .. bestIsland.Name, RED)
        return
    end

    -- PATCH #11: Kalau udah sampai pulau ini, diam di tempat
    if questReached and questLastIslandName == bestIsland.Name then
        if questFlying then questStopFly() end
        return
    end

    -- Set target baru kalau ganti pulau
    if questLastIslandName ~= bestIsland.Name then
        questLastIslandName = bestIsland.Name
        questTargetPos = bestIsland.Pos + Vector3.new(0, QUEST_FLY_HEIGHT, 0)
        questLastProgress = tick()
        questLastPos = hrp.Position
        questReached = false
        questAcceptPending = false
        pushNotif("Fly ke: " .. bestIsland.Name .. " (Lv " .. bestIsland.Lv .. ")", UIState.accent)
    elseif not questTargetPos then
        questTargetPos = bestIsland.Pos + Vector3.new(0, QUEST_FLY_HEIGHT, 0)
        questLastProgress = tick()
        questLastPos = hrp.Position
    end

    local targetPos = questTargetPos
    local delta = targetPos - hrp.Position
    local dist = delta.Magnitude

    -- PATCH #11: Anti-stuck — cuma blacklist kalau BETUL-BETUL gak gerak
    if dist > QUEST_ARRIVAL_RADIUS and questLastPos then
        local moved = (hrp.Position - questLastPos).Magnitude
        if moved < 0.3 then
            -- Gak gerak sama sekali
            if (tick() - questLastProgress) > 5 then
                questBlacklist[bestIsland.Name] = tick()
                questTargetPos = nil
                questLastProgress = tick()
                questLastPos = hrp.Position
                pushNotif("Stuck! Skip: " .. bestIsland.Name, YELLOW)
                return
            end
        else
            -- Gerak — update posisi + reset timer
            questLastProgress = tick()
            questLastPos = hrp.Position
        end
    end

    -- Fly ke target
    if dist > QUEST_ARRIVAL_RADIUS then
        questFlying = true
        questEnableNoclip()

        -- PATCH #11: PlatformStand cuma di-set sekali
        if not hum.PlatformStand then
            hum.PlatformStand = true
        end

        -- PATCH #11: Guard kalau karakter jatuh ke laut
        local curPos = hrp.Position
        if curPos.Y < -50 then
            questStopFly()
            return
        end

        -- Speed adaptif
        local speed = QUEST_FLY_SPEED_FAR
        if dist < QUEST_SLOW_RADIUS then
            local ratio = dist / QUEST_SLOW_RADIUS
            speed = QUEST_FLY_SPEED_NEAR + (QUEST_FLY_SPEED_FAR - QUEST_FLY_SPEED_NEAR) * ratio
            speed = math.max(QUEST_FLY_SPEED_NEAR, speed)
        end

        -- CFrame movement halus
        local dir = (dist > 0.1) and delta.Unit or Vector3.zero
        local step = math.min(speed * dt, dist)
        local nextPos = curPos + dir * step

        -- Smooth Y
        local targetY = targetPos.Y
        local newY = curPos.Y + (targetY - curPos.Y) * math.min(dt * 3, 1)
        nextPos = Vector3.new(nextPos.X, newY, nextPos.Z)

        -- Face target
        if dist > 5 then
            if dir.Magnitude > 0.01 then
                hrp.CFrame = CFrame.lookAt(nextPos, Vector3.new(targetPos.X, newY, targetPos.Z))
            else
                hrp.CFrame = CFrame.new(nextPos)
            end
        else
            hrp.CFrame = CFrame.new(nextPos)
        end

        -- PATCH #11: Zero velocity cuma kalau kenceng (anti glitch)
        if hrp.AssemblyLinearVelocity.Magnitude > 50 then
            pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
        end
    else
        -- Sampai pulau
        questStopFly()
        questReached = true
        if not questAccepted[bestIsland.Name] and not questAcceptPending then
            task.spawn(function()
                tryAcceptQuest(bestIsland.Name, bestIsland.NPC)
            end)
        end
    end
end))

-- ===== AUTO BUY =====
task.spawn(function()
    task.wait(2)
    syncInventory()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        if not gui or not gui.Parent then
            task.wait(0.5)
        else
            task.wait(3)
            if not AutoBuySword and not AutoBuyFruit and not AutoBuyHaki then
                -- skip
            else
                refreshCash()
                if AutoBuySword then
                    for _, s in ipairs(SHOP.Swords) do
                        if not VENOX_RUNNING then break end
                        if not hasItem(s[2]) then
                            local status = buyItem(s[2], s[3])
                            if status == "nocash" then break end
                            task.wait(0.5)
                        end
                    end
                end
                if AutoBuyFruit then
                    for _, f in ipairs(SHOP.Fruits) do
                        if not VENOX_RUNNING then break end
                        if not hasItem(f[2]) then
                            local status = buyItem(f[2], f[3])
                            if status == "nocash" then break end
                            task.wait(0.5)
                        end
                    end
                end
                if AutoBuyHaki then
                    for _, h in ipairs(SHOP.Haki) do
                        if not VENOX_RUNNING then break end
                        if not hasItem(h[2]) then
                            buyHaki(h[2])
                            task.wait(0.5)
                        end
                    end
                end
            end
        end
    end
end)

-- ===== PRUNE TWEEN PERIODIC =====
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        task.wait(5)
        pruneTweenConns()
    end
end)

-- ===== UI HELPERS =====
local function makeBox(titleTxt, bodyTxt, icon, pos, size, parentOverride)
    local box = Instance.new("Frame")
    box.Size = size; box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box.BackgroundTransparency = 0.2
    box.ZIndex = 4; box.Parent = parentOverride or contentScroll
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", box)
    st.Color = Color3.fromRGB(30, 100, 60); st.Thickness = 1.5
    local t = Instance.new("TextLabel", box)
    t.Size = UDim2.new(1, -20, 0, 25); t.Position = UDim2.fromOffset(10, 5)
    t.BackgroundTransparency = 1; t.Text = icon .. "  " .. titleTxt
    t.TextColor3 = UIState.accent; t.Font = Enum.Font.GothamBold; t.TextSize = 13
    t.TextXAlignment = Enum.TextXAlignment.Left; t.ZIndex = 5
    local b = Instance.new("TextLabel", box)
    b.Name = "BodyText"
    b.Size = UDim2.new(1, -20, 1, -30); b.Position = UDim2.fromOffset(10, 25)
    b.BackgroundTransparency = 1; b.Text = bodyTxt
    b.TextColor3 = WHITE; b.Font = Enum.Font.Gotham; b.TextSize = 11
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left; b.TextYAlignment = Enum.TextYAlignment.Top
    b.ZIndex = 5
    return box, b
end

local function makeToggle(parent, label, getter, setter, yPos)
    local row = Instance.new("Frame", parent)
    row.Size = UDim2.new(1, -20, 0, 40); row.Position = UDim2.fromOffset(10, yPos)
    row.BackgroundColor3 = PANEL; row.ZIndex = 5
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
    local lbl = Instance.new("TextLabel", row)
    lbl.Size = UDim2.new(0.75, 0, 1, 0); lbl.Position = UDim2.fromOffset(10, 0)
    lbl.BackgroundTransparency = 1; lbl.Text = label
    lbl.TextColor3 = WHITE; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.ZIndex = 6
    local btn = Instance.new("TextButton", row)
    btn.Size = UDim2.fromOffset(50, 24); btn.Position = UDim2.new(1, -60, 0.5, -12)
    btn.BackgroundColor3 = Color3.fromRGB(40, 65, 52); btn.Text = ""
    btn.BorderSizePixel = 0; btn.ZIndex = 6
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)
    local circle = Instance.new("Frame", btn)
    circle.Size = UDim2.fromOffset(18, 18); circle.BackgroundColor3 = WHITE; circle.ZIndex = 7
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
    local function update()
        if getter() then btn.BackgroundColor3 = UIState.accent; circle.Position = UDim2.new(1, -22, 0, 3)
        else btn.BackgroundColor3 = Color3.fromRGB(40, 65, 52); circle.Position = UDim2.fromOffset(3, 3) end
    end
    update()
    addPageConn(btn.MouseButton1Click:Connect(function() setter(not getter()); update() end))
    return row
end

-- ===== PAGE ROUTER =====
local homeLevelBody = nil
local homeHPBody = nil
local homeBeliBody = nil
local homeStatusBody = nil

local showPage
local updateUISize
local uiTransitionId = 0
local activeTween = nil
local lastPos = main.Position

updateUISize = function()
    local w, h = calcUISize()
    maxW, maxH = w, h
    sidebarW = calcSidebarW(w)
    sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
    content.Position = UDim2.fromOffset(sidebarW, 0)
    content.Size = UDim2.new(1, -sidebarW, 1, 0)
    if not main.Visible then
        updateNotifLayout()
        return
    end
    if activeTween then
        updateNotifLayout()
        return
    end
    main.Size = UDim2.new(0, w, 0, h)
    repositionTopButtons()
    local cam = getCamera()
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local px = main.Position.X.Offset
    local py = main.Position.Y.Offset
    px = math.clamp(px, -w + 60, vp.X - 60)
    py = math.clamp(py, -h + 60, vp.Y - 60)
    main.Position = UDim2.new(main.Position.X.Scale, px, main.Position.Y.Scale, py)
    lastPos = main.Position
    updateNotifLayout()
end

showPage = function(page, force)
    if not force and page == currentPage and page ~= "Farming" then return end
    currentPage = page
    clearContent()
    buyCooldown = {}
    homeLevelBody = nil
    homeHPBody = nil
    homeBeliBody = nil
    homeStatusBody = nil
    if page ~= "Farming" then BossDropdownOpen = false end
    for _, entry in ipairs(allNavBtns()) do
        entry[1].BackgroundColor3 = SIDEBAR
        entry[2].TextColor3 = WHITE
        entry[3].TextColor3 = WHITE
    end

    if page == "Home" then
        homeBtn.BackgroundColor3 = UIState.accent; homeTxt.TextColor3 = DARK; homeIcn.TextColor3 = DARK
        local topBar = Instance.new("Frame", contentScroll)
        topBar.Size = UDim2.new(1, -20, 0, 80); topBar.Position = UDim2.fromOffset(10, 10)
        topBar.BackgroundTransparency = 1
        local logoBox = Instance.new("TextLabel", topBar)
        logoBox.Size = UDim2.fromOffset(70, 70); logoBox.Position = UDim2.fromOffset(10, 5)
        logoBox.BackgroundColor3 = DARK; logoBox.Text = "VX"
        logoBox.TextColor3 = UIState.accent; logoBox.TextSize = 30; logoBox.Font = Enum.Font.GothamBold
        logoBox.ZIndex = 5
        local lc = Instance.new("UICorner", logoBox); lc.CornerRadius = UDim.new(1, 0)
        local ls = Instance.new("UIStroke", logoBox); ls.Color = UIState.accent; ls.Thickness = 2
        local t1 = Instance.new("TextLabel", topBar)
        t1.Size = UDim2.new(1, -100, 0, 30); t1.Position = UDim2.fromOffset(90, 5)
        t1.BackgroundTransparency = 1; t1.Text = "VENOX HUB"
        t1.TextColor3 = WHITE; t1.Font = Enum.Font.GothamBlack; t1.TextSize = 26
        t1.TextXAlignment = Enum.TextXAlignment.Left; t1.ZIndex = 5
        local t2 = Instance.new("TextLabel", topBar)
        t2.Size = UDim2.new(1, -100, 0, 20); t2.Position = UDim2.fromOffset(90, 35)
        t2.BackgroundTransparency = 1; t2.Text = "V21.3 • FLY V5.2"
        t2.TextColor3 = UIState.accent; t2.Font = Enum.Font.GothamBold; t2.TextSize = 12
        t2.TextXAlignment = Enum.TextXAlignment.Left; t2.ZIndex = 5
        local t3 = Instance.new("TextLabel", topBar)
        t3.Size = UDim2.new(1, -100, 0, 20); t3.Position = UDim2.fromOffset(90, 55)
        t3.BackgroundTransparency = 1; t3.Text = "👋 Welcome to VENOX HUB!"
        t3.TextColor3 = WHITE; t3.Font = Enum.Font.Gotham; t3.TextSize = 12
        t3.TextXAlignment = Enum.TextXAlignment.Left; t3.ZIndex = 5

        local dash = Instance.new("Frame", contentScroll)
        dash.Size = UDim2.new(1, -20, 0, 130); dash.Position = UDim2.fromOffset(10, 100)
        dash.BackgroundColor3 = PANEL; dash.ZIndex = 4
        Instance.new("UICorner", dash).CornerRadius = UDim.new(0, 8)
        local dashSt = Instance.new("UIStroke", dash); dashSt.Color = UIState.accent; dashSt.Thickness = 1.5
        local dashTitle = Instance.new("TextLabel", dash)
        dashTitle.Size = UDim2.new(1, -20, 0, 25); dashTitle.Position = UDim2.fromOffset(10, 5)
        dashTitle.BackgroundTransparency = 1; dashTitle.Text = "👤 PLAYER DASHBOARD"
        dashTitle.TextColor3 = UIState.accent; dashTitle.Font = Enum.Font.GothamBold; dashTitle.TextSize = 13
        dashTitle.TextXAlignment = Enum.TextXAlignment.Left; dashTitle.ZIndex = 5

        local lvlRow = Instance.new("Frame", dash)
        lvlRow.Size = UDim2.new(0.5, -15, 0, 40); lvlRow.Position = UDim2.fromOffset(10, 35)
        lvlRow.BackgroundColor3 = Color3.fromRGB(10, 25, 15); lvlRow.ZIndex = 5
        Instance.new("UICorner", lvlRow).CornerRadius = UDim.new(0, 6)
        local lvlLbl = Instance.new("TextLabel", lvlRow)
        lvlLbl.Size = UDim2.new(1, -10, 1, 0); lvlLbl.Position = UDim2.fromOffset(10, 0)
        lvlLbl.BackgroundTransparency = 1; lvlLbl.Text = "LEVEL: ..."
        lvlLbl.TextColor3 = WHITE; lvlLbl.Font = Enum.Font.GothamBold; lvlLbl.TextSize = 12
        lvlLbl.TextXAlignment = Enum.TextXAlignment.Left; lvlLbl.ZIndex = 6
        homeLevelBody = lvlLbl

        local hpRow = Instance.new("Frame", dash)
        hpRow.Size = UDim2.new(0.5, -15, 0, 40); hpRow.Position = UDim2.new(0.5, 5, 0, 35)
        hpRow.BackgroundColor3 = Color3.fromRGB(10, 25, 15); hpRow.ZIndex = 5
        Instance.new("UICorner", hpRow).CornerRadius = UDim.new(0, 6)
        local hpLbl = Instance.new("TextLabel", hpRow)
        hpLbl.Size = UDim2.new(1, -10, 1, 0); hpLbl.Position = UDim2.fromOffset(10, 0)
        hpLbl.BackgroundTransparency = 1; hpLbl.Text = "HP: ..."
        hpLbl.TextColor3 = WHITE; hpLbl.Font = Enum.Font.GothamBold; hpLbl.TextSize = 12
        hpLbl.TextXAlignment = Enum.TextXAlignment.Left; hpLbl.ZIndex = 6
        homeHPBody = hpLbl

        local beliRow = Instance.new("Frame", dash)
        beliRow.Size = UDim2.new(0.5, -15, 0, 40); beliRow.Position = UDim2.fromOffset(10, 80)
        beliRow.BackgroundColor3 = Color3.fromRGB(10, 25, 15); beliRow.ZIndex = 5
        Instance.new("UICorner", beliRow).CornerRadius = UDim.new(0, 6)
        local beliLbl = Instance.new("TextLabel", beliRow)
        beliLbl.Size = UDim2.new(1, -10, 1, 0); beliLbl.Position = UDim2.fromOffset(10, 0)
        beliLbl.BackgroundTransparency = 1; beliLbl.Text = "BELI: ..."
        beliLbl.TextColor3 = YELLOW; beliLbl.Font = Enum.Font.GothamBold; beliLbl.TextSize = 12
        beliLbl.TextXAlignment = Enum.TextXAlignment.Left; beliLbl.ZIndex = 6
        homeBeliBody = beliLbl

        local statusRow = Instance.new("Frame", dash)
        statusRow.Size = UDim2.new(0.5, -15, 0, 40); statusRow.Position = UDim2.new(0.5, 5, 0, 80)
        statusRow.BackgroundColor3 = Color3.fromRGB(10, 25, 15); statusRow.ZIndex = 5
        Instance.new("UICorner", statusRow).CornerRadius = UDim.new(0, 6)
        local statusLbl = Instance.new("TextLabel", statusRow)
        statusLbl.Size = UDim2.new(1, -10, 1, 0); statusLbl.Position = UDim2.fromOffset(10, 0)
        statusLbl.BackgroundTransparency = 1; statusLbl.Text = "STATUS: Online"
        statusLbl.TextColor3 = CYAN; statusLbl.Font = Enum.Font.GothamBold; statusLbl.TextSize = 12
        statusLbl.TextXAlignment = Enum.TextXAlignment.Left; statusLbl.ZIndex = 6
        homeStatusBody = statusLbl

        makeBox("Game Information", "Game        : Blox Fruits\nPlace ID    : "..game.PlaceId.."\nServer      : Join Server 📶", "🎮", UDim2.fromOffset(10, 240), UDim2.new(0.5, -15, 0, 100))
        makeBox("Update Information", "Version       : 21.3\nFly Engine    : V5.2", "🔄", UDim2.new(0.5, 5, 0, 240), UDim2.new(0.5, -15, 0, 100))
        local banner = Instance.new("Frame", contentScroll)
        banner.Size = UDim2.new(1, -20, 0, 60); banner.Position = UDim2.fromOffset(10, 350)
        banner.BackgroundColor3 = Color3.fromRGB(0, 30, 15); banner.BackgroundTransparency = 0.3
        banner.ZIndex = 4
        Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 8)
        local bs = Instance.new("UIStroke", banner); bs.Color = UIState.accent; bs.Thickness = 1
        local bt = Instance.new("TextLabel", banner)
        bt.Size = UDim2.new(1, 0, 1, 0); bt.BackgroundTransparency = 1
        bt.Text = "VENOX HUB\nPLAY SMARTER • WIN EASIER"
        bt.TextColor3 = UIState.accent; bt.Font = Enum.Font.GothamBlack; bt.TextSize = 12; bt.ZIndex = 5

    elseif page == "Farming" then
        farmBtn.BackgroundColor3 = UIState.accent; farmTxt.TextColor3 = DARK; farmIcn.TextColor3 = DARK
        local title = Instance.new("TextLabel", contentScroll)
        title.Size = UDim2.new(1, -20, 0, 40); title.Position = UDim2.fromOffset(10, 20)
        title.BackgroundTransparency = 1; title.Text = "⚔️ AUTO PROGRESS FARM"
        title.TextColor3 = UIState.accent; title.Font = Enum.Font.GothamBlack; title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 5
        local box1 = Instance.new("Frame", contentScroll)
        box1.Size = UDim2.new(1, -20, 0, 60); box1.Position = UDim2.fromOffset(10, 70)
        box1.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box1.ZIndex = 4
        Instance.new("UICorner", box1).CornerRadius = UDim.new(0, 8)
        local st1 = Instance.new("UIStroke", box1); st1.Color = Color3.fromRGB(30, 100, 60); st1.Thickness = 1.5
        makeToggle(box1, "Auto Farm + Hit + Float", function() return C.AllInOne end, function(v)
            C.AllInOne = v
            if v then
                FarmMobMode = true
                FarmBossMode = false
                currentTarget = nil
                lastScanTime = 0
                if floatBV then floatBV.Velocity = Vector3.zero end
                if AutoQuest then AutoQuest = false; questStopFly() end
                pushNotif("Auto Farm ON", UIState.accent)
            else
                FarmMobMode = false
                FarmBossMode = false
                lastScanTime = 0
                if movementLock ~= "quest" then
                    cleanUtility()
                else
                    if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
                    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
                    noclipActive = false
                    currentTarget = nil
                end
                movementLock = nil
                pushNotif("Auto Farm OFF", RED)
            end
        end, 15)

        local box2 = Instance.new("Frame", contentScroll)
        box2.Size = UDim2.new(1, -20, 0, 170); box2.Position = UDim2.fromOffset(10, 140)
        box2.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box2.ZIndex = 4
        box2.ClipsDescendants = true
        Instance.new("UICorner", box2).CornerRadius = UDim.new(0, 8)
        local st2 = Instance.new("UIStroke", box2); st2.Color = Color3.fromRGB(30, 100, 60); st2.Thickness = 1.5
        makeToggle(box2, "Auto Farm Boss", function() return C.AllInOne and FarmBossMode end, function(v)
            C.AllInOne = v
            if v then
                FarmBossMode = true
                FarmMobMode = false
                currentTarget = nil
                lastScanTime = 0
                if floatBV then floatBV.Velocity = Vector3.zero end
                if AutoQuest then AutoQuest = false; questStopFly() end
                pushNotif("Auto Farm Boss ON", UIState.accent)
            else
                FarmBossMode = false
                FarmMobMode = false
                lastScanTime = 0
                if movementLock ~= "quest" then
                    cleanUtility()
                else
                    if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
                    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
                    noclipActive = false
                    currentTarget = nil
                end
                movementLock = nil
            end
        end, 10)

        local dropBtn = Instance.new("TextButton", box2)
        dropBtn.Size = UDim2.new(1, -20, 0, 25); dropBtn.Position = UDim2.fromOffset(10, 55)
        dropBtn.BackgroundColor3 = PANEL; dropBtn.Text = (BossDropdownOpen and "▼  " or "▲  ") .. "Pilih Boss: " .. SelectedBoss
        dropBtn.TextColor3 = WHITE; dropBtn.Font = Enum.Font.GothamBold; dropBtn.TextSize = 11; dropBtn.ZIndex = 6
        Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 6)
        addPageConn(dropBtn.MouseButton1Click:Connect(function() BossDropdownOpen = not BossDropdownOpen; showPage("Farming", true) end))

        if BossDropdownOpen then
            local listFrame = Instance.new("ScrollingFrame", box2)
            listFrame.Size = UDim2.new(1, -20, 0, 85); listFrame.Position = UDim2.fromOffset(10, 85)
            listFrame.BackgroundColor3 = Color3.fromRGB(20, 40, 30); listFrame.BorderSizePixel = 0; listFrame.ZIndex = 7
            listFrame.ScrollBarThickness = 2; listFrame.ScrollBarImageColor3 = UIState.accent
            Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 6)
            local allBossBtn = Instance.new("TextButton", listFrame)
            allBossBtn.Size = UDim2.new(1, 0, 0, 25); allBossBtn.BackgroundTransparency = 1
            allBossBtn.Text = "Semua Boss"; allBossBtn.TextColor3 = UIState.accent; allBossBtn.Font = Enum.Font.GothamBold; allBossBtn.TextSize = 11; allBossBtn.ZIndex = 8
            addPageConn(allBossBtn.MouseButton1Click:Connect(function()
                SelectedBoss = "Semua Boss"; BossDropdownOpen = false
                currentTarget = nil
                if floatBV then floatBV.Velocity = Vector3.zero end
                showPage("Farming", true)
            end))
            for i, bName in ipairs(BOSS_LIST) do
                local bBtn = Instance.new("TextButton", listFrame)
                bBtn.Size = UDim2.new(1, 0, 0, 25); bBtn.Position = UDim2.fromOffset(0, i * 25)
                bBtn.BackgroundTransparency = 1
                bBtn.Text = bName; bBtn.TextColor3 = WHITE; bBtn.Font = Enum.Font.GothamBold; bBtn.TextSize = 11; bBtn.ZIndex = 8
                addPageConn(bBtn.MouseButton1Click:Connect(function()
                    SelectedBoss = bName; BossDropdownOpen = false
                    currentTarget = nil
                    if floatBV then floatBV.Velocity = Vector3.zero end
                    pushNotif("Boss target: " .. bName, YELLOW)
                    showPage("Farming", true)
                end))
            end
            listFrame.CanvasSize = UDim2.new(0,0,0, (#BOSS_LIST + 1) * 25)
        end

        local box3 = Instance.new("Frame", contentScroll)
        box3.Size = UDim2.new(1, -20, 0, 60); box3.Position = UDim2.fromOffset(10, 320)
        box3.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box3.ZIndex = 4
        Instance.new("UICorner", box3).CornerRadius = UDim.new(0, 8)
        local st3 = Instance.new("UIStroke", box3); st3.Color = Color3.fromRGB(30, 100, 60); st3.Thickness = 1.5
        -- PATCH #11: Toggle Auto Quest dengan reset lengkap
        makeToggle(box3, "Auto Pindah Pulau (Fly)", function() return AutoQuest end, function(v)
            AutoQuest = v
            if v then
                if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
                if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
                noclipActive = false
                if C.AllInOne then
                    C.AllInOne = false
                    currentTarget = nil
                end
                movementLock = "quest"
                questReached = false
                questLastIslandName = nil
                questTargetPos = nil
                questLastProgress = 0
                questLastPos = nil
                questAcceptPending = false
                questBlacklist = {}
                questNilCount = {}
                pushNotif("Auto Quest ON", UIState.accent)
            else
                questStopFly()
                movementLock = nil
                questReached = false
                questTargetPos = nil
                questLastIslandName = nil
                questLastProgress = 0
                questLastPos = nil
                pushNotif("Auto Quest OFF", RED)
            end
        end, 15)

    elseif page == "Toko" then
        shopBtn.BackgroundColor3 = UIState.accent; shopTxt.TextColor3 = DARK; shopIcn.TextColor3 = DARK
        task.spawn(function()
            task.wait(0.1)
            syncInventory()
        end)
        local tabBar = Instance.new("Frame", contentScroll)
        tabBar.Size = UDim2.new(1, -20, 0, 35); tabBar.Position = UDim2.fromOffset(10, 10)
        tabBar.BackgroundColor3 = PANEL; tabBar.ZIndex = 4
        Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)
        local tabs = {"Swords", "Fruits", "Haki"}
        local tabW = 1/#tabs
        for i, t in ipairs(tabs) do
            local b = Instance.new("TextButton", tabBar)
            b.Size = UDim2.new(tabW, -4, 1, -8); b.Position = UDim2.new((i-1)*tabW, 2, 0, 4)
            b.BackgroundColor3 = (shopTab == t) and UIState.accent or PANEL
            b.Text = t; b.TextColor3 = (shopTab == t) and DARK or WHITE
            b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.BorderSizePixel = 0; b.ZIndex = 5
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            addPageConn(b.MouseButton1Click:Connect(function() shopTab = t; showPage("Toko", true) end))
        end
        local ab = Instance.new("Frame", contentScroll)
        ab.Size = UDim2.new(1, -20, 0, 130); ab.Position = UDim2.fromOffset(10, 55)
        ab.BackgroundColor3 = Color3.fromRGB(15, 35, 25); ab.ZIndex = 4
        Instance.new("UICorner", ab).CornerRadius = UDim.new(0, 8)
        local stAb = Instance.new("UIStroke", ab); stAb.Color = Color3.fromRGB(30, 100, 60); stAb.Thickness = 1.5
        makeToggle(ab, "Auto-Buy Swords", function() return AutoBuySword end, function(v) AutoBuySword = v; pushNotif("AutoBuy Sword "..(v and "ON" or "OFF"), v and UIState.accent or RED) end, 10)
        makeToggle(ab, "Auto-Buy Fruits", function() return AutoBuyFruit end, function(v) AutoBuyFruit = v; pushNotif("AutoBuy Fruit "..(v and "ON" or "OFF"), v and UIState.accent or RED) end, 55)
        makeToggle(ab, "Auto-Buy Haki", function() return AutoBuyHaki end, function(v) AutoBuyHaki = v; pushNotif("AutoBuy Haki "..(v and "ON" or "OFF"), v and UIState.accent or RED) end, 100)

        local listY = 200
        local data = SHOP[shopTab] or {}
        for i, item in ipairs(data) do
            local row = Instance.new("Frame", contentScroll)
            row.Size = UDim2.new(1, -20, 0, 35); row.Position = UDim2.fromOffset(10, listY)
            row.BackgroundColor3 = (i%2==0) and PANEL or Color3.fromRGB(20, 45, 32); row.ZIndex = 4
            Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
            local nm = Instance.new("TextLabel", row)
            nm.Size = UDim2.new(0.5, 0, 1, 0); nm.Position = UDim2.fromOffset(10, 0)
            nm.BackgroundTransparency = 1; nm.Text = item[1]
            nm.TextColor3 = WHITE; nm.Font = Enum.Font.GothamBold; nm.TextSize = 11
            nm.TextXAlignment = Enum.TextXAlignment.Left; nm.ZIndex = 5
            local pr = Instance.new("TextLabel", row)
            pr.Size = UDim2.new(0.3, 0, 1, 0); pr.Position = UDim2.new(0.5, 0, 0, 0)
            pr.BackgroundTransparency = 1
            local priceNum = type(item[3]) == "number" and item[3] or nil
            pr.Text = priceNum and (tostring(priceNum) .. " Beli") or tostring(item[3] or "Event/Boss")
            pr.TextColor3 = priceNum and YELLOW or Color3.fromRGB(150, 150, 150)
            pr.Font = Enum.Font.Gotham; pr.TextSize = 10
            pr.TextXAlignment = Enum.TextXAlignment.Left; pr.ZIndex = 5
            local buyBtn = Instance.new("TextButton", row)
            buyBtn.Size = UDim2.fromOffset(60, 28); buyBtn.Position = UDim2.new(1, -70, 0.5, -14)
            local isOwned = hasItem(item[2])
            buyBtn.BackgroundColor3 = isOwned and Color3.fromRGB(60, 60, 60) or UIState.accent
            buyBtn.Text = isOwned and "OWNED" or "BUY"
            buyBtn.TextColor3 = DARK; buyBtn.Font = Enum.Font.GothamBold; buyBtn.TextSize = 11; buyBtn.ZIndex = 5
            Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 6)
            addPageConn(buyBtn.MouseButton1Click:Connect(function()
                local key = shopTab .. ":" .. item[2]
                local now = tick()
                if buyCooldown[key] and (now - buyCooldown[key]) < 1.5 then return end
                buyCooldown[key] = now
                buyBtn.Text = "..."
                local status
                if shopTab == "Haki" then status = buyHaki(item[2]) else status = buyItem(item[2], priceNum) end
                task.delay(0.5, function()
                    if not buyBtn or not buyBtn.Parent then return end
                    if status == "bought" or hasItem(item[2]) then
                        buyBtn.Text = "OWNED"
                        buyBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                    elseif status == "nocash" then
                        buyBtn.Text = "NO CASH"
                        buyBtn.BackgroundColor3 = RED
                        task.delay(1.5, function()
                            if buyBtn and buyBtn.Parent and buyBtn.Text == "NO CASH" then
                                buyBtn.Text = "BUY"
                                buyBtn.BackgroundColor3 = UIState.accent
                            end
                        end)
                    else
                        buyBtn.Text = "BUY"
                        buyBtn.BackgroundColor3 = UIState.accent
                    end
                end)
            end))
            listY = listY + 40
        end

        local logBox = Instance.new("Frame", contentScroll)
        logBox.Name = "LogBox"
        logBox.Size = UDim2.new(1, -20, 0, 100); logBox.Position = UDim2.fromOffset(10, listY + 10)
        logBox.BackgroundColor3 = Color3.fromRGB(10, 25, 15); logBox.ZIndex = 4
        Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 8)
        local stLog = Instance.new("UIStroke", logBox); stLog.Color = UIState.accent; stLog.Thickness = 1.5
        local logTxt = Instance.new("TextLabel", logBox)
        logTxt.Name = "LogText"
        logTxt.Size = UDim2.new(1, -20, 1, -20); logTxt.Position = UDim2.fromOffset(10, 10)
        logTxt.BackgroundTransparency = 1; logTxt.Text = "Log..."; logTxt.TextColor3 = WHITE
        logTxt.Font = Enum.Font.Gotham; logTxt.TextSize = 11; logTxt.TextXAlignment = Enum.TextXAlignment.Left
        logTxt.TextYAlignment = Enum.TextYAlignment.Top; logTxt.ZIndex = 5

    elseif page == "Guide" then
        guideBtn.BackgroundColor3 = UIState.accent; guideTxt.TextColor3 = DARK; guideIcn.TextColor3 = DARK
        local title = Instance.new("TextLabel", contentScroll)
        title.Size = UDim2.new(1, -20, 0, 40); title.Position = UDim2.fromOffset(10, 20)
        title.BackgroundTransparency = 1; title.Text = "📖 GUIDE & REFERENCE"
        title.TextColor3 = UIState.accent; title.Font = Enum.Font.GothamBlack; title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 5

        local qGuide, qBody = makeBox("Quest Guide by Level", "", "🧭", UDim2.fromOffset(10, 70), UDim2.new(1, -20, 0, 260))
        local qLines = {}
        table.insert(qLines, "Pulau Tujuan berdasarkan Level:")
        for i = #QUEST_LIST, 1, -1 do
            local isl = QUEST_LIST[i]
            if isValidQuest(isl) then
                table.insert(qLines, string.format("• %s — Lv %d — NPC: %s", isl.Name, isl.Lv, isl.NPC))
            end
        end
        qBody.Text = table.concat(qLines, "\n")

        local bGuide, bBody = makeBox("Boss & Equipment Guide", "", "🗡️", UDim2.fromOffset(10, 340), UDim2.new(1, -20, 0, 260))
        local bLines = {}
        table.insert(bLines, "BOSS LIST (muncul di Enemies folder):")
        for _, b in ipairs(BOSS_LIST) do table.insert(bLines, "• " .. b) end
        table.insert(bLines, "")
        table.insert(bLines, "SWORD TIER:")
        table.insert(bLines, "• Katana → Cutlass → Dual Katana → Iron Mace → Triple Katana")
        table.insert(bLines, "• Shisui → Dark Blade → Triple Dark Blade → Yama")
        table.insert(bLines, "FIGHTING STYLE:")
        table.insert(bLines, "• Black Leg → Electro → Fishman Karate → Dragon Breath")
        table.insert(bLines, "• Superhuman → Godhuman → Sanguine Art")
        bBody.Text = table.concat(bLines, "\n")

        local locBox, locBody = makeBox("Location Info", "", "📍", UDim2.fromOffset(10, 610), UDim2.new(1, -20, 0, 90))
        local locLines = {}
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local p = char.HumanoidRootPart.Position
            table.insert(locLines, string.format("Posisi: X=%.0f Y=%.0f Z=%.0f", p.X, p.Y, p.Z))
        else
            table.insert(locLines, "Posisi: -")
        end
        local lvlNow = getMyLevel()
        table.insert(locLines, "Level: " .. tostring(lvlNow or "?"))
        table.insert(locLines, "Quest di-accept otomatis setelah sampai pulau")
        locBody.Text = table.concat(locLines, "\n")

    elseif page == "Settings" then
        setBtn.BackgroundColor3 = UIState.accent; setTxt.TextColor3 = DARK; setIcn.TextColor3 = DARK
        local title = Instance.new("TextLabel", contentScroll)
        title.Size = UDim2.new(1, -20, 0, 40); title.Position = UDim2.fromOffset(10, 20)
        title.BackgroundTransparency = 1; title.Text = "⚙️ ADVANCED SETTINGS"
        title.TextColor3 = UIState.accent; title.Font = Enum.Font.GothamBlack; title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 5

        local box1 = Instance.new("Frame", contentScroll)
        box1.Size = UDim2.new(1, -20, 0, 200); box1.Position = UDim2.fromOffset(10, 70)
        box1.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box1.ZIndex = 4
        Instance.new("UICorner", box1).CornerRadius = UDim.new(0, 8)
        local st = Instance.new("UIStroke", box1); st.Color = UIState.accent; st.Thickness = 1.5

        makeToggle(box1, "Notification System", function() return UIState.showNotif end, function(v) UIState.showNotif = v end, 10)

        local scaleRow = Instance.new("Frame", box1)
        scaleRow.Size = UDim2.new(1, -20, 0, 40); scaleRow.Position = UDim2.fromOffset(10, 60)
        scaleRow.BackgroundColor3 = PANEL; scaleRow.ZIndex = 5
        Instance.new("UICorner", scaleRow).CornerRadius = UDim.new(0, 8)
        local scLbl = Instance.new("TextLabel", scaleRow)
        scLbl.Size = UDim2.new(0.5, 0, 1, 0); scLbl.Position = UDim2.fromOffset(10, 0)
        scLbl.BackgroundTransparency = 1; scLbl.Text = "UI Scale: " .. string.format("%.0f%%", UIState.scale * 100)
        scLbl.TextColor3 = WHITE; scLbl.Font = Enum.Font.GothamBold; scLbl.TextSize = 12
        scLbl.TextXAlignment = Enum.TextXAlignment.Left; scLbl.ZIndex = 6
        local minusBtn = Instance.new("TextButton", scaleRow)
        minusBtn.Size = UDim2.fromOffset(30, 24); minusBtn.Position = UDim2.new(1, -75, 0.5, -12)
        minusBtn.BackgroundColor3 = PANEL; minusBtn.Text = "-"; minusBtn.TextColor3 = WHITE
        minusBtn.Font = Enum.Font.GothamBold; minusBtn.TextSize = 14; minusBtn.ZIndex = 6
        Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 6)
        local plusBtn = Instance.new("TextButton", scaleRow)
        plusBtn.Size = UDim2.fromOffset(30, 24); plusBtn.Position = UDim2.new(1, -40, 0.5, -12)
        plusBtn.BackgroundColor3 = UIState.accent; plusBtn.Text = "+"; plusBtn.TextColor3 = DARK
        plusBtn.Font = Enum.Font.GothamBold; plusBtn.TextSize = 14; plusBtn.ZIndex = 6
        Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 6)
        addPageConn(minusBtn.MouseButton1Click:Connect(function()
            UIState.scale = math.clamp(UIState.scale - 0.1, 0.7, 1.3)
            updateUISize()
            showPage("Settings", true)
        end))
        addPageConn(plusBtn.MouseButton1Click:Connect(function()
            UIState.scale = math.clamp(UIState.scale + 0.1, 0.7, 1.3)
            updateUISize()
            showPage("Settings", true)
        end))

        local colorRow = Instance.new("Frame", box1)
        colorRow.Size = UDim2.new(1, -20, 0, 40); colorRow.Position = UDim2.fromOffset(10, 110)
        colorRow.BackgroundColor3 = PANEL; colorRow.ZIndex = 5
        Instance.new("UICorner", colorRow).CornerRadius = UDim.new(0, 8)
        local cLbl = Instance.new("TextLabel", colorRow)
        cLbl.Size = UDim2.new(0.5, 0, 1, 0); cLbl.Position = UDim2.fromOffset(10, 0)
        cLbl.BackgroundTransparency = 1; cLbl.Text = "Accent Color"
        cLbl.TextColor3 = WHITE; cLbl.Font = Enum.Font.GothamBold; cLbl.TextSize = 12
        cLbl.TextXAlignment = Enum.TextXAlignment.Left; cLbl.ZIndex = 6
        local palette = {GREEN, CYAN, Color3.fromRGB(255, 100, 200), Color3.fromRGB(255, 160, 50)}
        for i, col in ipairs(palette) do
            local cb = Instance.new("TextButton", colorRow)
            cb.Size = UDim2.fromOffset(24, 24); cb.Position = UDim2.new(1, -30 * (5 - i), 0.5, -12)
            cb.BackgroundColor3 = col; cb.Text = ""; cb.BorderSizePixel = 0; cb.ZIndex = 6
            Instance.new("UICorner", cb).CornerRadius = UDim.new(1, 0)
            addPageConn(cb.MouseButton1Click:Connect(function()
                UIState.accent = col
                mainStroke.Color = col
                closeStroke.Color = col
                minStroke.Color = col
                floatStroke.Color = col
                floatingLogo.TextColor3 = col
                contentScroll.ScrollBarImageColor3 = col
                showPage("Settings", true)
            end))
        end

        local resetBtn = Instance.new("TextButton", box1)
        resetBtn.Size = UDim2.new(1, -20, 0, 30); resetBtn.Position = UDim2.fromOffset(10, 160)
        resetBtn.BackgroundColor3 = RED; resetBtn.Text = "RESET SETTINGS"
        resetBtn.TextColor3 = WHITE; resetBtn.Font = Enum.Font.GothamBold; resetBtn.TextSize = 11; resetBtn.ZIndex = 6
        Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 6)
        addPageConn(resetBtn.MouseButton1Click:Connect(function()
            UIState.scale = 1.0
            UIState.accent = GREEN
            UIState.showNotif = true
            _G.VENOX_UI_STATE = UIState
            mainStroke.Color = GREEN
            closeStroke.Color = GREEN
            minStroke.Color = GREEN
            floatStroke.Color = GREEN
            floatingLogo.TextColor3 = GREEN
            contentScroll.ScrollBarImageColor3 = GREEN
            notifCounter = 0
            updateUISize()
            pushNotif("Settings reset", YELLOW)
            showPage("Settings", true)
        end))

        makeBox("Info", "Perubahan langsung diterapkan. UI Scale dipakai global.\nNotification bisa dimatikan jika ganggu.", "💡", UDim2.fromOffset(10, 290), UDim2.new(1, -20, 0, 80))

    elseif page == "About" then
        aboutBtn.BackgroundColor3 = UIState.accent; aboutTxt.TextColor3 = DARK; aboutIcn.TextColor3 = DARK
        local topBar = Instance.new("Frame", contentScroll)
        topBar.Size = UDim2.new(1, -20, 0, 70); topBar.Position = UDim2.fromOffset(10, 10)
        topBar.BackgroundTransparency = 1
        local logoBox = Instance.new("TextLabel", topBar)
        logoBox.Size = UDim2.fromOffset(60, 60); logoBox.Position = UDim2.fromOffset(10, 5)
        logoBox.BackgroundColor3 = DARK; logoBox.Text = "ℹ️"
        logoBox.TextColor3 = UIState.accent; logoBox.TextSize = 30; logoBox.Font = Enum.Font.GothamBold
        logoBox.ZIndex = 5
        local lc = Instance.new("UICorner", logoBox); lc.CornerRadius = UDim.new(1, 0)
        local ls = Instance.new("UIStroke", logoBox); ls.Color = UIState.accent; ls.Thickness = 2
        local t1 = Instance.new("TextLabel", topBar)
        t1.Size = UDim2.new(1, -100, 0, 30); t1.Position = UDim2.fromOffset(80, 5)
        t1.BackgroundTransparency = 1; t1.Text = "ABOUT VENOX HUB"
        t1.TextColor3 = WHITE; t1.Font = Enum.Font.GothamBlack; t1.TextSize = 20
        t1.TextXAlignment = Enum.TextXAlignment.Left; t1.ZIndex = 5
        local t2 = Instance.new("TextLabel", topBar)
        t2.Size = UDim2.new(1, -100, 0, 20); t2.Position = UDim2.fromOffset(80, 30)
        t2.BackgroundTransparency = 1; t2.Text = "Informasi lengkap tentang script ini."
        t2.TextColor3 = WHITE; t2.Font = Enum.Font.Gotham; t2.TextSize = 11
        t2.TextXAlignment = Enum.TextXAlignment.Left; t2.ZIndex = 5

        local row1 = Instance.new("Frame", contentScroll)
        row1.Size = UDim2.new(1, -20, 0, 100); row1.Position = UDim2.fromOffset(10, 90)
        row1.BackgroundTransparency = 1; row1.ZIndex = 4
        local infoBox = Instance.new("Frame", row1)
        infoBox.Size = UDim2.new(0.5, -5, 1, 0); infoBox.BackgroundColor3 = PANEL
        infoBox.ZIndex = 5; Instance.new("UICorner", infoBox).CornerRadius = UDim.new(0, 8)
        local stInfo = Instance.new("UIStroke", infoBox); stInfo.Color = UIState.accent
        local it = Instance.new("TextLabel", infoBox)
        it.Size = UDim2.new(1, -20, 0, 25); it.Position = UDim2.fromOffset(10, 5)
        it.BackgroundTransparency = 1; it.Text = "👑 VENOX HUB INFO"
        it.TextColor3 = UIState.accent; it.Font = Enum.Font.GothamBold; it.TextSize = 13
        it.TextXAlignment = Enum.TextXAlignment.Left; it.ZIndex = 6
        local ib = Instance.new("TextLabel", infoBox)
        ib.Size = UDim2.new(1, -20, 1, -30); ib.Position = UDim2.fromOffset(10, 30)
        ib.BackgroundTransparency = 1; ib.Text = "Nama    : VENOX HUB\nVersi     : V21.3\nFly      : V5.2"
        ib.TextColor3 = WHITE; ib.Font = Enum.Font.Gotham; ib.TextSize = 11
        ib.TextWrapped = true; ib.TextXAlignment = Enum.TextXAlignment.Left; ib.TextYAlignment = Enum.TextYAlignment.Top; ib.ZIndex = 6

        local devBox = Instance.new("Frame", row1)
        devBox.Size = UDim2.new(0.5, -5, 1, 0); devBox.Position = UDim2.new(0.5, 5, 0, 0)
        devBox.BackgroundColor3 = PANEL; devBox.ZIndex = 5; Instance.new("UICorner", devBox).CornerRadius = UDim.new(0, 8)
        local stDev = Instance.new("UIStroke", devBox); stDev.Color = UIState.accent
        local dt = Instance.new("TextLabel", devBox)
        dt.Size = UDim2.new(1, -20, 0, 25); dt.Position = UDim2.fromOffset(10, 5)
        dt.BackgroundTransparency = 1; dt.Text = "👤 DEVELOPER"
        dt.TextColor3 = UIState.accent; dt.Font = Enum.Font.GothamBold; dt.TextSize = 13
        dt.TextXAlignment = Enum.TextXAlignment.Left; dt.ZIndex = 6
        local db = Instance.new("TextLabel", devBox)
        db.Size = UDim2.new(1, -20, 1, -30); db.Position = UDim2.fromOffset(10, 30)
        db.BackgroundTransparency = 1; db.Text = "Developer  : VENOX TEAM\nCreator     : VENOX"
        db.TextColor3 = WHITE; db.Font = Enum.Font.Gotham; db.TextSize = 11
        db.TextWrapped = true; db.TextXAlignment = Enum.TextXAlignment.Left; db.TextYAlignment = Enum.TextYAlignment.Top; db.ZIndex = 6

        local row2 = Instance.new("Frame", contentScroll)
        row2.Size = UDim2.new(1, -20, 0, 130); row2.Position = UDim2.fromOffset(10, 200)
        row2.BackgroundColor3 = PANEL; row2.ZIndex = 4; Instance.new("UICorner", row2).CornerRadius = UDim.new(0, 8)
        local stRow2 = Instance.new("UIStroke", row2); stRow2.Color = UIState.accent
        local ct = Instance.new("TextLabel", row2)
        ct.Size = UDim2.new(1, -20, 0, 25); ct.Position = UDim2.fromOffset(10, 5)
        ct.BackgroundTransparency = 1; ct.Text = "📌 LATEST CHANGELOG"
        ct.TextColor3 = UIState.accent; ct.Font = Enum.Font.GothamBold; ct.TextSize = 13
        ct.TextXAlignment = Enum.TextXAlignment.Left; ct.ZIndex = 6
        local cb = Instance.new("TextLabel", row2)
        cb.Size = UDim2.new(1, -20, 1, -30); cb.Position = UDim2.fromOffset(10, 30)
        cb.BackgroundTransparency = 1; cb.Text = "• PATCH #11: Fly anti loncat-loncat\n• Destroy floatBV sebelum fly\n• PlatformStand set sekali\n• Anti-stuck threshold 0.3 stud\n• Guard Y < -50 (jatuh laut)\n• QUEST_FLY_HEIGHT 25 → 15\n• Toggle reset semua state"
        cb.TextColor3 = WHITE; cb.Font = Enum.Font.Gotham; cb.TextSize = 10
        cb.TextWrapped = true; cb.TextXAlignment = Enum.TextXAlignment.Left; cb.TextYAlignment = Enum.TextYAlignment.Top; cb.ZIndex = 6

        local row3 = Instance.new("Frame", contentScroll)
        row3.Size = UDim2.new(1, -20, 0, 100); row3.Position = UDim2.fromOffset(10, 340)
        row3.BackgroundTransparency = 1; row3.ZIndex = 4
        local helpBox = Instance.new("Frame", row3)
        helpBox.Size = UDim2.new(0.5, -5, 1, 0); helpBox.BackgroundColor3 = PANEL
        helpBox.ZIndex = 5; Instance.new("UICorner", helpBox).CornerRadius = UDim.new(0, 8)
        local stHelp = Instance.new("UIStroke", helpBox); stHelp.Color = UIState.accent
        local ht = Instance.new("TextLabel", helpBox)
        ht.Size = UDim2.new(1, -20, 0, 25); ht.Position = UDim2.fromOffset(10, 5)
        ht.BackgroundTransparency = 1; ht.Text = "📞 HELP & INFORMATION"
        ht.TextColor3 = UIState.accent; ht.Font = Enum.Font.GothamBold; ht.TextSize = 13
        ht.TextXAlignment = Enum.TextXAlignment.Left; ht.ZIndex = 6
        local hb = Instance.new("TextLabel", helpBox)
        hb.Size = UDim2.new(1, -20, 1, -30); hb.Position = UDim2.fromOffset(10, 30)
        hb.BackgroundTransparency = 1; hb.Text = "JIKA ADA MASALAH ATAU KENDALA DI DALAM SC INI SILAKAN HUBUNGIN NO WA INI : 6288289265240"
        hb.TextColor3 = YELLOW; hb.Font = Enum.Font.GothamBold; hb.TextSize = 11
        hb.TextWrapped = true; hb.TextXAlignment = Enum.TextXAlignment.Left; hb.TextYAlignment = Enum.TextYAlignment.Top; hb.ZIndex = 6

        local thanksBox = Instance.new("Frame", row3)
        thanksBox.Size = UDim2.new(0.5, -5, 1, 0); thanksBox.Position = UDim2.new(0.5, 5, 0, 0)
        thanksBox.BackgroundColor3 = PANEL; thanksBox.ZIndex = 5; Instance.new("UICorner", thanksBox).CornerRadius = UDim.new(0, 8)
        local stThanks = Instance.new("UIStroke", thanksBox); stThanks.Color = UIState.accent
        local tt = Instance.new("TextLabel", thanksBox)
        tt.Size = UDim2.new(1, -20, 0, 25); tt.Position = UDim2.fromOffset(10, 5)
        tt.BackgroundTransparency = 1; tt.Text = "⭐ THANKS FOR USING"
        tt.TextColor3 = UIState.accent; tt.Font = Enum.Font.GothamBold; tt.TextSize = 13
        tt.TextXAlignment = Enum.TextXAlignment.Left; tt.ZIndex = 6
        local tb = Instance.new("TextLabel", thanksBox)
        tb.Size = UDim2.new(1, -20, 1, -30); tb.Position = UDim2.fromOffset(10, 30)
        tb.BackgroundTransparency = 1; tb.Text = "Terima kasih sudah menggunakan VENOX HUB! Semoga script ini bermanfaat untukmu!"
        tb.TextColor3 = WHITE; tb.Font = Enum.Font.Gotham; tb.TextSize = 11
        tb.TextWrapped = true; tb.TextXAlignment = Enum.TextXAlignment.Left; tb.TextYAlignment = Enum.TextYAlignment.Top; tb.ZIndex = 6
    end
end

-- ===== LIVE UPDATE HOME =====
local homeTick = 0
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        task.wait(1)
        if currentPage == "Home" then
            if homeLevelBody and homeLevelBody.Parent then
                local lvl = getMyLevel()
                if not lvl and tick() - lastLevelQuery > 5 then
                    lastLevelQuery = tick()
                    local commF = getCommF()
                    if commF then
                        local ok, res = pcall(function() return commF:InvokeServer("getPlayerLevel") end)
                        if ok and type(res) == "number" then lvl = res end
                    end
                end
                homeLevelBody.Text = "LEVEL: " .. tostring(lvl or "?")
            end
            if homeHPBody and homeHPBody.Parent then
                local hp, maxHp = getMyHP()
                if hp and maxHp then
                    if hp <= 0 then
                        homeHPBody.Text = "HP: DEAD"
                        homeHPBody.TextColor3 = RED
                    else
                        homeHPBody.Text = "HP: " .. hp .. "/" .. maxHp
                        homeHPBody.TextColor3 = WHITE
                    end
                else
                    homeHPBody.Text = "HP: -"
                end
            end
            if homeBeliBody and homeBeliBody.Parent then
                homeTick = homeTick + 1
                if homeTick % 3 == 0 then refreshCash() end
                homeBeliBody.Text = "BELI: " .. (cashKnown and ("Rp " .. tostring(myCash)) or "?")
            end
            if homeStatusBody and homeStatusBody.Parent then
                local status = "Online"
                if AutoQuest then status = "AutoQuest"
                elseif C.AllInOne then status = "AutoFarm" end
                homeStatusBody.Text = "STATUS: " .. status
            end
        end
    end
end)

task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        task.wait(0.5)
        if currentPage == "Toko" then
            for _, v in ipairs(contentScroll:GetChildren()) do
                if v.Name == "LogBox" then
                    local logTxt = v:FindFirstChild("LogText")
                    if logTxt and logTxt:IsA("TextLabel") then
                        local t = ""
                        for i = math.max(1, #ShopLog - 4), #ShopLog do
                            if ShopLog[i] then t = t .. "• " .. ShopLog[i].msg .. "\n" end
                        end
                        logTxt.Text = t
                    end
                end
            end
        end
    end
end)

task.spawn(function()
    local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    task.wait(1)
    local commF = getCommF()
    if commF then
        local ok, res = pcall(function() return commF:InvokeServer("getPlayerLevel") end)
        if ok and type(res) == "number" then lastLevelSeen = res end
    end
end)

-- ===== NAV BINDINGS =====
addConn(homeBtn.MouseButton1Click:Connect(function() pushNotif("Menu: Home", UIState.accent); showPage("Home") end))
addConn(farmBtn.MouseButton1Click:Connect(function() pushNotif("Menu: Farming", UIState.accent); showPage("Farming") end))
addConn(shopBtn.MouseButton1Click:Connect(function() pushNotif("Menu: Toko", UIState.accent); showPage("Toko") end))
addConn(guideBtn.MouseButton1Click:Connect(function() pushNotif("Menu: Guide", UIState.accent); showPage("Guide") end))
addConn(setBtn.MouseButton1Click:Connect(function() pushNotif("Menu: Settings", UIState.accent); showPage("Settings") end))
addConn(aboutBtn.MouseButton1Click:Connect(function() pushNotif("Menu: About", UIState.accent); showPage("About") end))

-- ===== RESPAWN CLEANUP =====
addConn(LocalPlayer.CharacterAdded:Connect(function(char)
    respawnToken = respawnToken + 1
    local myToken = respawnToken
    questStopFly()
    stopFloat()
    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
    noclipActive = false
    movementLock = nil
    questTargetPos = nil
    questReached = false
    questLastIslandName = nil
    currentTarget = nil
    FarmMobMode = false
    FarmBossMode = false
    lastScanTime = 0
    table.clear(origCollide)
    task.wait(0.3)
    if myToken ~= respawnToken then return end
    if char and char:FindFirstChild("Humanoid") then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") and not isAccessoryPart(p) then
                pcall(function() p.CanCollide = true end)
            end
        end
    end
end))

-- ===== MINIMIZE / RESTORE =====
local function toggleUI(show)
    if not VENOX_RUNNING then return end
    uiTransitionId = uiTransitionId + 1
    local currentId = uiTransitionId

    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end

    if show then
        floatingLogo.Visible = false
        main.Visible = true
        local w, h = calcUISize()
        maxW, maxH = w, h
        sidebarW = calcSidebarW(w)
        sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
        content.Position = UDim2.fromOffset(sidebarW, 0)
        content.Size = UDim2.new(1, -sidebarW, 1, 0)

        local cam = getCamera()
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local lpx = lastPos.X.Offset
        local lpy = lastPos.Y.Offset
        lpx = math.clamp(lpx, -w + 60, vp.X - 60)
        lpy = math.clamp(lpy, -h + 60, vp.Y - 60)
        lastPos = UDim2.new(lastPos.X.Scale, lpx, lastPos.Y.Scale, lpy)

        main.Position = lastPos
        main.Size = UDim2.new(0, 0, 0, 0)

        local t = TweenService:Create(
            main,
            TweenInfo.new(0.25, Enum.EasingStyle.Back),
            {
                Size = UDim2.new(0, maxW, 0, maxH),
                Position = lastPos
            }
        )
        activeTween = t
        addTweenConn(t)
        t:Play()

        t.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed
                and currentId == uiTransitionId
                and VENOX_RUNNING then
                local nw, nh = calcUISize()
                if math.abs(nw - maxW) > 2 or math.abs(nh - maxH) > 2 then
                    maxW, maxH = nw, nh
                    main.Size = UDim2.new(0, nw, 0, nh)
                end
                repositionTopButtons()
                activeTween = nil
            end
        end)
    else
        lastPos = main.Position
        floatingLogo.Visible = true

        local t = TweenService:Create(
            main,
            TweenInfo.new(0.2, Enum.EasingStyle.Quad),
            {
                Size = UDim2.new(0, 0, 0, 0)
            }
        )
        activeTween = t
        addTweenConn(t)
        t:Play()

        t.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed
                and currentId == uiTransitionId
                and VENOX_RUNNING then
                main.Visible = false
                activeTween = nil
            end
        end)
    end
end

-- ===== FULL SHUTDOWN =====
local function fullShutdown()
    uiTransitionId = uiTransitionId + 1
    if activeTween then
        pcall(function() activeTween:Cancel() end)
        activeTween = nil
    end

    VENOX_RUNNING = false
    _G.VENOX_RUNNING_GLOBAL = false
    questStopFly()
    stopFloat()
    cleanUtility()
    cleanupConns()
    ownedItems = {}
    table.clear(origCollide)
    currentTarget = nil
    FarmMobMode = false
    FarmBossMode = false
    lastScanTime = 0
    if gui then pcall(function() gui:Destroy() end) end
    _G.VENOX_HUB = nil
end

addConn(minimize.MouseButton1Click:Connect(function() toggleUI(false); pushNotif("Minimized", YELLOW) end))
addConn(floatingLogo.MouseButton1Click:Connect(function() toggleUI(true); pushNotif("Restored", UIState.accent) end))
addConn(close.MouseButton1Click:Connect(function() fullShutdown() end))

-- ===== DRAG =====
local dragging = false
local dragInput, dragStart, startPos
local dragInputEndConn = nil
local function clampPos(x, y)
    local cam = getCamera()
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local w = main.Size.X.Offset
    local h = main.Size.Y.Offset
    if w <= 0 then w = 60 end
    if h <= 0 then h = 60 end
    x = math.clamp(x, -w + 60, vp.X - 60)
    y = math.clamp(y, -h + 60, vp.Y - 60)
    return x, y
end
local function updateDrag(input)
    if not main.Visible then return end
    if main.Size.X.Offset <= 0 then return end
    local delta = input.Position - dragStart
    local nx = startPos.X.Offset + delta.X
    local ny = startPos.Y.Offset + delta.Y
    nx, ny = clampPos(nx, ny)
    main.Position = UDim2.new(startPos.X.Scale, nx, startPos.Y.Scale, ny)
    lastPos = main.Position
end
addConn(dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        if dragInputEndConn then pcall(function() dragInputEndConn:Disconnect() end) end
        dragInputEndConn = input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
                dragInput = nil
                if dragInputEndConn then
                    pcall(function() dragInputEndConn:Disconnect() end)
                    dragInputEndConn = nil
                end
            end
        end)
        addConn(dragInputEndConn)
    end
end))
addConn(dragBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end))
addConn(UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then updateDrag(input) end
end))
addConn(UserInputService.TouchEnded:Connect(function()
    if dragging then
        dragging = false
        dragInput = nil
        if dragInputEndConn then
            pcall(function() dragInputEndConn:Disconnect() end)
            dragInputEndConn = nil
        end
    end
end))

-- ===== CAMERA =====
local function bindCamera()
    local cam = getCamera()
    if not cam then return end
    if cameraViewportConn then
        pcall(function() cameraViewportConn:Disconnect() end)
        cameraViewportConn = nil
    end
    cameraViewportConn = cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateUISize)
end

local function watchCameraChange()
    task.spawn(function()
        while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
            local cam = getCamera()
            if cam then
                bindCamera()
                break
            end
            task.wait(0.5)
        end
    end)
end

addConn(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    updateUISize()
    bindCamera()
    watchCameraChange()
end))

bindCamera()
watchCameraChange()

-- initial render
updateUISize()
showPage("Home")
_G.VENOX_HUB = {kill = fullShutdown}
pushNotif("VENOX HUB V21.3 loaded", GREEN)
print("[VENOX HUB V21.3] Fly V5.2 - Patch #11 (Fly Fix)")

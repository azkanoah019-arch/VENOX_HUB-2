-- VENOX HUB V21.3 | FLY V5.2 FINAL (AUDIT PATCHED + COMBAT FIX)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- ===== GLOBAL FLAG ANTI DOUBLE-RUN =====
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
local conns = {}
local function addConn(c)
    if c then table.insert(conns, c) end
    return c
end

-- ===== GUI =====
local gui = Instance.new("ScreenGui")
gui.Name = "VENOXHUB"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 999
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local GREEN  = Color3.fromRGB(0, 210, 110)
local DARK   = Color3.fromRGB(10, 20, 15)
local PANEL  = Color3.fromRGB(15, 30, 22)
local WHITE  = Color3.fromRGB(255, 255, 255)
local YELLOW = Color3.fromRGB(255, 215, 0)
local RED    = Color3.fromRGB(255, 80, 80)
local SIDEBAR= Color3.fromRGB(5, 12, 8)

local cam = workspace.CurrentCamera
local function getUISize()
    local vp = cam.ViewportSize
    return math.min(600, vp.X - 20), math.min(380, vp.Y - 40), vp.X
end
local maxW, maxH = getUISize()

local main = Instance.new("Frame")
main.Name = "MainFrame"
main.Size = UDim2.new(0, maxW, 0, maxH)
main.Position = UDim2.new(0.5, -maxW/2, 0.5, -maxH/2)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.ZIndex = 2
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local mainStroke = Instance.new("UIStroke", main); mainStroke.Color = GREEN; mainStroke.Thickness = 1.5

local sidebar = Instance.new("Frame")
local sidebarW = math.clamp(math.floor(maxW * 0.28), 110, 150)
sidebar.Size = UDim2.new(0, sidebarW, 1, 0)
sidebar.BackgroundColor3 = SIDEBAR
sidebar.ZIndex = 3
sidebar.Parent = main
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 12)
local sideCover = Instance.new("Frame")
sideCover.Size = UDim2.new(0, 20, 1, 0); sideCover.Position = UDim2.new(1, -20, 0, 0)
sideCover.BackgroundColor3 = SIDEBAR; sideCover.BorderSizePixel = 0; sideCover.ZIndex = 3; sideCover.Parent = sidebar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40); title.Position = UDim2.fromOffset(15, 15)
title.BackgroundTransparency = 1; title.Text = "MILIK @NoahBusted404"
title.TextColor3 = WHITE; title.Font = Enum.Font.GothamBold; title.TextSize = 13
title.TextXAlignment = Enum.TextXAlignment.Left
title.ZIndex = 4; title.Parent = sidebar
title.Active = false

local dragBar = Instance.new("TextButton")
dragBar.Size = UDim2.new(1, 0, 0, 55)
dragBar.Position = UDim2.new(0, 0, 0, 0)
dragBar.BackgroundTransparency = 1
dragBar.Text = ""
dragBar.ZIndex = 20
dragBar.Parent = sidebar

local function navButton(text, icon, yPos)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.85, 0, 0, 35); b.Position = UDim2.new(0.075, 0, 0, yPos)
    b.BackgroundColor3 = SIDEBAR; b.Text = ""
    b.ZIndex = 4; b.BorderSizePixel = 0; b.AutoButtonColor = false; b.Parent = sidebar
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local txt = Instance.new("TextLabel")
    txt.Size = UDim2.new(1, -40, 1, 0); txt.Position = UDim2.fromOffset(40, 0)
    txt.BackgroundTransparency = 1; txt.Text = text
    txt.TextColor3 = WHITE; txt.Font = Enum.Font.GothamBold; txt.TextSize = 13
    txt.TextXAlignment = Enum.TextXAlignment.Left; txt.ZIndex = 5; txt.Parent = b
    local icn = Instance.new("TextLabel")
    icn.Size = UDim2.fromOffset(30, 30); icn.Position = UDim2.new(0, 10, 0.5, -15)
    icn.BackgroundTransparency = 1; icn.Text = icon
    icn.TextColor3 = WHITE; icn.Font = Enum.Font.GothamBold; icn.TextSize = 16
    icn.ZIndex = 5; icn.Parent = b
    return b, txt, icn
end

local homeBtn, homeTxt, homeIcn = navButton("Home", "🏠", 60)
local farmBtn, farmTxt, farmIcn = navButton("Farming", "⚔️", 100)
local shopBtn, shopTxt, shopIcn = navButton("Toko", "🛒", 140)
local aboutBtn, aboutTxt, aboutIcn = navButton("About", "ℹ️", 180)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 30); close.Position = UDim2.new(1, -45, 0, 15)
close.BackgroundColor3 = DARK; close.Text = "X"; close.TextColor3 = WHITE
close.Font = Enum.Font.GothamBold; close.TextSize = 14; close.ZIndex = 5; close.Parent = main
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
local closeStroke = Instance.new("UIStroke", close); closeStroke.Color = GREEN

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 30); minimize.Position = UDim2.new(1, -85, 0, 15)
minimize.BackgroundColor3 = DARK; minimize.Text = "-"; minimize.TextColor3 = WHITE
minimize.Font = Enum.Font.GothamBold; minimize.TextSize = 14; minimize.ZIndex = 5; minimize.Parent = main
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 6)
local minStroke = Instance.new("UIStroke", minimize); minStroke.Color = GREEN

local floatingLogo = Instance.new("TextButton")
floatingLogo.Size = UDim2.fromOffset(50, 50); floatingLogo.Position = UDim2.new(0, 15, 0.5, -25)
floatingLogo.BackgroundColor3 = DARK; floatingLogo.Text = "VX"
floatingLogo.TextColor3 = GREEN; floatingLogo.TextSize = 18; floatingLogo.Font = Enum.Font.GothamBold
floatingLogo.Visible = false; floatingLogo.ZIndex = 10; floatingLogo.Parent = gui
Instance.new("UICorner", floatingLogo).CornerRadius = UDim.new(1, 0)
local floatStroke = Instance.new("UIStroke", floatingLogo); floatStroke.Color = GREEN

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -sidebarW, 1, 0); content.Position = UDim2.fromOffset(sidebarW, 0)
content.BackgroundTransparency = 1; content.ZIndex = 3; content.Parent = main
local contentScroll = Instance.new("ScrollingFrame", content)
contentScroll.Size = UDim2.new(1, -10, 1, -10); contentScroll.Position = UDim2.fromOffset(5, 5)
contentScroll.BackgroundTransparency = 1; contentScroll.BorderSizePixel = 0
contentScroll.ScrollBarThickness = 2; contentScroll.ScrollBarImageColor3 = GREEN
contentScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
contentScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y

local function clearContent()
    for _, v in ipairs(contentScroll:GetChildren()) do
        if v:IsA("GuiObject") then pcall(function() v:Destroy() end) end
    end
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
        {"Buso (Armament)", "Buso"}, {"Ken (Observation)", "Ken"}, {"Haoshoku (Conqueror)", "Haoshoku"}
    }
}

local BOSS_LIST = {
    "The Gorilla King", "Bobby", "The Saw", "Yeti", "Mob Leader", "Vice Admiral",
    "Saber Expert", "Warden", "Chief Warden", "Swan", "Magma Admiral",
    "Fishman Lord", "Wysper", "Thunder God", "Dragon", "Cyborg", "Ice Admiral",
    "Darkbeard", "Longma", "Soul Reaper", "Cursed Captain", "Cake Queen"
}

local QUEST_LIST = {
    {Name="Bandit",     Lv=1,   Pos=Vector3.new(1040, 16, 1180)},
    {Name="Monkey",     Lv=10,  Pos=Vector3.new(-1600, 30, 150)},
    {Name="Pirate",     Lv=15,  Pos=Vector3.new(-1010, 30, 3560)},
    {Name="Brute",      Lv=30,  Pos=Vector3.new(1500, 30, 1000)},
    {Name="Desert",     Lv=60,  Pos=Vector3.new(1100, 30, 500)},
    {Name="Snow",       Lv=90,  Pos=Vector3.new(-1100, 30, -1100)},
    {Name="Marine",     Lv=120, Pos=Vector3.new(-5000, 30, 4000)},
    {Name="Sky",        Lv=150, Pos=Vector3.new(-5000, 500, -1500)},
    {Name="Prisoner",   Lv=190, Pos=Vector3.new(5000, 30, 500)},
    {Name="Colosseum",  Lv=220, Pos=Vector3.new(-1500, 30, -3000)},
    {Name="Magma",      Lv=300, Pos=Vector3.new(-5000, 30, -5000)},
    {Name="Cursed",     Lv=350, Pos=Vector3.new(9000, 30, 1500)},
    {Name="Haunted",    Lv=400, Pos=Vector3.new(-9000, 30, 5000)},
}

local QUEST_ARRIVAL_RADIUS = 32
local QUEST_FLY_SPEED_FAR = 75
local QUEST_FLY_SPEED_NEAR = 22
local QUEST_SLOW_RADIUS = 300
local QUEST_NOCLIP = true
local QUEST_FLY_HEIGHT = 25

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
local cachedCommF = nil

local function getCommF()
    if cachedCommF and cachedCommF.Parent then return cachedCommF end
    local rem = ReplicatedStorage:FindFirstChild("Remotes")
    if rem then
        cachedCommF = rem:FindFirstChild("CommF_")
        return cachedCommF
    end
    return nil
end

local function addLog(msg, color)
    table.insert(ShopLog, {msg=msg, color=color or WHITE, t=tick()})
    if #ShopLog > 8 then table.remove(ShopLog, 1) end
end

local function buyItem(itemName)
    local commF = getCommF()
    if not commF then addLog("CommF_ not found", RED); return false end
    local names = {itemName}
    local short = itemName:match("^([^%-]+)")
    if short and short ~= itemName then table.insert(names, short) end
    for _, nm in ipairs(names) do
        local ok, res = pcall(function() return commF:InvokeServer("BuyItem", nm) end)
        if ok and res == true then addLog("Bought: "..nm, GREEN); return true end
    end
    for _, nm in ipairs(names) do
        local ok, res = pcall(function() return commF:InvokeServer("Buy", nm) end)
        if ok and res == true then addLog("Bought: "..nm, GREEN); return true end
    end
    addLog("Failed: "..itemName, RED)
    return false
end

local function buyHaki(hakiName)
    local commF = getCommF()
    if not commF then return false end
    local ok, res = pcall(function() return commF:InvokeServer(hakiName) end)
    if ok and res == true then addLog("Haki: "..hakiName, GREEN); return true end
    addLog("Haki Failed: "..hakiName, RED)
    return false
end

-- ===== COMBAT REMOTES (FIXED) =====
local CombatRemotes = {}
local RegisterAttackRemote = nil
local lastCombatRescan = 0

local function rescanCombat()
    table.clear(CombatRemotes)
    RegisterAttackRemote = nil
    for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") then
            local n = obj.Name:lower()
            if n:find("combat") or n:find("melee") or n:find("sword")
            or n:find("attack") or n:find("hit") then
                table.insert(CombatRemotes, obj)
            end
            if obj.Name == "RegisterAttack" then
                RegisterAttackRemote = obj
            end
        end
    end
end
rescanCombat()

local C = { AllInOne = false }
local currentTarget = nil
local lastAttackTime = 0
local floatBV = nil
local noclipConn = nil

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

local questTargetPos = nil
local questLastProgress = 0
local questLastPos = nil
local questNoclipConn = nil
local questFlying = false
local questReached = false
local questBlacklist = {}
local origCollide = {}

local function questEnableNoclip()
    if not QUEST_NOCLIP then return end
    if questNoclipConn then return end
    questNoclipConn = RunService.Stepped:Connect(function()
        local c = LocalPlayer.Character
        if c then
            for _, p in ipairs(c:GetDescendants()) do
                if p:IsA("BasePart") then
                    if origCollide[p] == nil then origCollide[p] = p.CanCollide end
                    p.CanCollide = false
                end
            end
        end
    end)
end

local function questDisableNoclip()
    if questNoclipConn then
        pcall(function() questNoclipConn:Disconnect() end)
        questNoclipConn = nil
    end
    local c = LocalPlayer.Character
    if c then
        for _, p in ipairs(c:GetDescendants()) do
            if p:IsA("BasePart") then
                local orig = origCollide[p]
                p.CanCollide = (orig == nil) and true or orig
                origCollide[p] = nil
            end
        end
    end
end

local function questStopFly()
    questFlying = false
    questDisableNoclip()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then pcall(function() hum.PlatformStand = false end) end
    end
    if movementLock == "quest" then movementLock = nil end
    questTargetPos = nil
end

local function cleanUtility()
    if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
    if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
    if questFlying or movementLock == "quest" then return end
    questTargetPos = nil
    questLastProgress = 0
    questLastPos = nil
    local char = LocalPlayer.Character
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
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
        end
    end
    if movementLock == "farm" then movementLock = nil end
end

-- ===== AUTO FARM =====
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        if not gui or not gui.Parent then task.wait(0.5) continue end
        task.wait(0.1)
        if AutoQuest then continue end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            local hrp = char.HumanoidRootPart
            local hum = char:FindFirstChildOfClass("Humanoid")
            local center = hrp.Position
            if C.AllInOne then
                if movementLock == nil then movementLock = "farm" end
                if movementLock == "farm" then
                    if not noclipConn then
                        noclipConn = RunService.Stepped:Connect(function()
                            local c = LocalPlayer.Character
                            if c then
                                for _, p in ipairs(c:GetDescendants()) do
                                    if p:IsA("BasePart") then p.CanCollide = false end
                                end
                            end
                        end)
                    end
                    local enemies = Workspace:FindFirstChild("Enemies")
                    if enemies then
                        local best, dist = nil, 500
                        for _, e in ipairs(enemies:GetChildren()) do
                            if e:FindFirstChild("HumanoidRootPart") and e:FindFirstChild("Humanoid") and e.Humanoid.Health > 0 then
                                local nm = e.Name:lower()
                                local isBoss = false
                                for _, b in ipairs(BOSS_LIST) do
                                    if nm:find(b:lower()) then isBoss = true break end
                                end
                                if FarmMobMode and isBoss then continue end
                                if FarmBossMode and not isBoss then continue end
                                if FarmBossMode and SelectedBoss ~= "Semua Boss" and not nm:find(SelectedBoss:lower()) then continue end
                                local d = (center - e.HumanoidRootPart.Position).Magnitude
                                if d < dist then dist = d; best = e end
                            end
                        end
                        if best then currentTarget = best else currentTarget = nil end
                    end
                    if currentTarget and currentTarget.Parent and currentTarget:FindFirstChild("HumanoidRootPart") then
                        local targetPos = currentTarget.HumanoidRootPart.Position + Vector3.new(0, 9, 0)
                        if not floatBV or not floatBV.Parent then
                            if hum then hum.PlatformStand = true end
                            floatBV = Instance.new("BodyVelocity")
                            floatBV.Name = "VenoxFloat"; floatBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                            floatBV.Velocity = Vector3.zero; floatBV.P = 2500; floatBV.Parent = hrp
                        end
                        local delta = targetPos - hrp.Position
                        if delta.Magnitude > 1 then
                            floatBV.Velocity = delta.Unit * math.clamp(delta.Magnitude * 5, 0, 50)
                        else
                            floatBV.Velocity = Vector3.zero
                            local look = CFrame.lookAt(hrp.Position, Vector3.new(currentTarget.HumanoidRootPart.Position.X, hrp.Position.Y, currentTarget.HumanoidRootPart.Position.Z))
                            hrp.CFrame = hrp.CFrame:Lerp(look, 0.3)
                        end
                        if tick() - lastAttackTime > 0.33 then
                            lastAttackTime = tick()

                            -- refresh remote list tiap 5 detik
                            if tick() - lastCombatRescan > 5 then
                                rescanCombat()
                                lastCombatRescan = tick()
                            end

                            -- 1. Serangan senjata (Dual Katana / tool di karakter)
                            local tool = char:FindFirstChildOfClass("Tool")
                            if tool then
                                local re = tool:FindFirstChild("RemoteEvent")
                                if re and re:IsA("RemoteEvent") then
                                    pcall(function() re:FireServer(currentTarget.HumanoidRootPart.Position) end)
                                    pcall(function() re:FireServer(true) end)
                                    pcall(function() re:FireServer(false) end)
                                end
                                pcall(function() tool:Activate() end)
                            end

                            -- 2. RegisterAttack (validasi damage — log lo nunjukin ini yang dipake Lunar)
                            if RegisterAttackRemote then
                                pcall(function() RegisterAttackRemote:FireServer(0.4, 1) end)
                            end
                        end
                    else
                        if floatBV or noclipConn then cleanUtility() end
                    end
                end
            else
                currentTarget = nil
                if floatBV or noclipConn then cleanUtility() end
            end
        end
    end
end)

-- ===== FLY LOOP =====
addConn(RunService.RenderStepped:Connect(function(dt)
    if not VENOX_RUNNING or not _G.VENOX_RUNNING_GLOBAL then return end
    if not AutoQuest then
        if questFlying then questStopFly() end
        return
    end
    if questReached then return end
    if movementLock ~= nil and movementLock ~= "quest" then
        if questFlying then questStopFly() end
        return
    end
    if movementLock == nil then movementLock = "quest" end
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") or not char:FindFirstChildOfClass("Humanoid") then return end
    local hrp = char.HumanoidRootPart
    local hum = char:FindFirstChildOfClass("Humanoid")
    local lvl = getMyLevel()
    if not lvl then return end
    local bestIsland = nil
    for i = #QUEST_LIST, 1, -1 do
        local isl = QUEST_LIST[i]
        if lvl >= isl.Lv then
            local bl = questBlacklist[isl.Name]
            if not bl or (tick() - bl) > 15 then
                bestIsland = isl
                break
            end
        end
    end
    if not bestIsland then
        questStopFly()
        return
    end
    questFlying = true
    questEnableNoclip()
    if not questTargetPos then
        questTargetPos = bestIsland.Pos + Vector3.new(0, QUEST_FLY_HEIGHT, 0)
        questLastProgress = tick()
        questLastPos = hrp.Position
    end
    local targetPos = questTargetPos
    local delta = targetPos - hrp.Position
    local dist = delta.Magnitude
    if (tick() - questLastProgress) > 3 and dist > QUEST_ARRIVAL_RADIUS then
        if questLastPos and (hrp.Position - questLastPos).Magnitude < 1 then
            for _, q in ipairs(QUEST_LIST) do
                if questTargetPos and (questTargetPos - (q.Pos + Vector3.new(0, QUEST_FLY_HEIGHT, 0))).Magnitude < 5 then
                    questBlacklist[q.Name] = tick()
                    break
                end
            end
            questTargetPos = nil
            questLastProgress = tick()
        else
            questLastProgress = tick()
            questLastPos = hrp.Position
        end
    end
    if dist > QUEST_ARRIVAL_RADIUS then
        hum.PlatformStand = true
        local speed = QUEST_FLY_SPEED_FAR
        if dist < QUEST_SLOW_RADIUS then
            local ratio = dist / QUEST_SLOW_RADIUS
            speed = QUEST_FLY_SPEED_NEAR + (QUEST_FLY_SPEED_FAR - QUEST_FLY_SPEED_NEAR) * ratio
            speed = math.max(QUEST_FLY_SPEED_NEAR, speed)
        end
        local dir = (dist > 0.1) and delta.Unit or Vector3.zero
        local step = math.min(speed * dt, dist)
        local nextPos = hrp.Position + dir * step
        local targetY = targetPos.Y
        local curY = hrp.Position.Y
        local newY = curY + (targetY - curY) * math.min(dt * 4, 1)
        nextPos = Vector3.new(nextPos.X, newY, nextPos.Z)
        if dir.Magnitude > 0.01 then
            hrp.CFrame = CFrame.lookAt(nextPos, Vector3.new(targetPos.X, nextPos.Y, targetPos.Z))
        else
            hrp.CFrame = CFrame.new(nextPos)
        end
    else
        questStopFly()
        questReached = true
    end
end))

-- ===== AUTO BUY =====
task.spawn(function()
    while VENOX_RUNNING and _G.VENOX_RUNNING_GLOBAL do
        if not gui or not gui.Parent then task.wait(0.5) continue end
        task.wait(3)
        if AutoBuySword then
            for _, s in ipairs(SHOP.Swords) do
                if not VENOX_RUNNING then break end
                buyItem(s[2]); task.wait(0.5)
            end
        end
        if AutoBuyFruit then
            for _, f in ipairs(SHOP.Fruits) do
                if not VENOX_RUNNING then break end
                buyItem(f[2]); task.wait(0.5)
            end
        end
        if AutoBuyHaki then
            for _, h in ipairs(SHOP.Haki) do
                if not VENOX_RUNNING then break end
                buyHaki(h[2]); task.wait(0.5)
            end
        end
    end
end)

-- ===== UI HELPER =====
local function makeBox(titleTxt, bodyTxt, icon, pos, size)
    local box = Instance.new("Frame")
    box.Size = size; box.Position = pos
    box.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box.BackgroundTransparency = 0.2
    box.ZIndex = 4; box.Parent = contentScroll
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke", box)
    st.Color = Color3.fromRGB(30, 100, 60)
    st.Thickness = 1.5
    local t = Instance.new("TextLabel", box)
    t.Size = UDim2.new(1, -20, 0, 25); t.Position = UDim2.fromOffset(10, 5)
    t.BackgroundTransparency = 1; t.Text = icon .. "  " .. titleTxt
    t.TextColor3 = GREEN; t.Font = Enum.Font.GothamBold; t.TextSize = 13
    t.TextXAlignment = Enum.TextXAlignment.Left; t.ZIndex = 5
    local b = Instance.new("TextLabel", box)
    b.Size = UDim2.new(1, -20, 1, -30); b.Position = UDim2.fromOffset(10, 25)
    b.BackgroundTransparency = 1; b.Text = bodyTxt
    b.TextColor3 = WHITE; b.Font = Enum.Font.Gotham; b.TextSize = 12
    b.TextWrapped = true
    b.TextXAlignment = Enum.TextXAlignment.Left; b.TextYAlignment = Enum.TextYAlignment.Top
    b.ZIndex = 5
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
        if getter() then btn.BackgroundColor3 = GREEN; circle.Position = UDim2.new(1, -22, 0, 3)
        else btn.BackgroundColor3 = Color3.fromRGB(40, 65, 52); circle.Position = UDim2.fromOffset(3, 3) end
    end
    update()
    addConn(btn.MouseButton1Click:Connect(function() setter(not getter()); update() end))
end

-- ===== PAGE ROUTER =====
local function showPage(page)
    clearContent()
    buyCooldown = {}
    homeBtn.BackgroundColor3 = SIDEBAR; farmBtn.BackgroundColor3 = SIDEBAR; shopBtn.BackgroundColor3 = SIDEBAR; aboutBtn.BackgroundColor3 = SIDEBAR
    homeTxt.TextColor3 = WHITE; farmTxt.TextColor3 = WHITE; shopTxt.TextColor3 = WHITE; aboutTxt.TextColor3 = WHITE
    homeIcn.TextColor3 = WHITE; farmIcn.TextColor3 = WHITE; shopIcn.TextColor3 = WHITE; aboutIcn.TextColor3 = WHITE

    if page == "Home" then
        homeBtn.BackgroundColor3 = GREEN; homeTxt.TextColor3 = DARK; homeIcn.TextColor3 = DARK
        local topBar = Instance.new("Frame", contentScroll)
        topBar.Size = UDim2.new(1, -20, 0, 80); topBar.Position = UDim2.fromOffset(10, 10)
        topBar.BackgroundTransparency = 1
        local logoBox = Instance.new("TextLabel", topBar)
        logoBox.Size = UDim2.fromOffset(70, 70); logoBox.Position = UDim2.fromOffset(10, 5)
        logoBox.BackgroundColor3 = DARK; logoBox.Text = "VX"
        logoBox.TextColor3 = GREEN; logoBox.TextSize = 30; logoBox.Font = Enum.Font.GothamBold
        logoBox.ZIndex = 5
        local lc = Instance.new("UICorner", logoBox); lc.CornerRadius = UDim.new(1, 0)
        local ls = Instance.new("UIStroke", logoBox); ls.Color = GREEN; ls.Thickness = 2
        local t1 = Instance.new("TextLabel", topBar)
        t1.Size = UDim2.new(1, -100, 0, 30); t1.Position = UDim2.fromOffset(90, 5)
        t1.BackgroundTransparency = 1; t1.Text = "VENOX HUB"
        t1.TextColor3 = WHITE; t1.Font = Enum.Font.GothamBlack; t1.TextSize = 26
        t1.TextXAlignment = Enum.TextXAlignment.Left; t1.ZIndex = 5
        local t2 = Instance.new("TextLabel", topBar)
        t2.Size = UDim2.new(1, -100, 0, 20); t2.Position = UDim2.fromOffset(90, 35)
        t2.BackgroundTransparency = 1; t2.Text = "V21.3 • FLY V5.2"
        t2.TextColor3 = GREEN; t2.Font = Enum.Font.GothamBold; t2.TextSize = 12
        t2.TextXAlignment = Enum.TextXAlignment.Left; t2.ZIndex = 5
        local t3 = Instance.new("TextLabel", topBar)
        t3.Size = UDim2.new(1, -100, 0, 20); t3.Position = UDim2.fromOffset(90, 55)
        t3.BackgroundTransparency = 1; t3.Text = "👋 Welcome to VENOX HUB!"
        t3.TextColor3 = WHITE; t3.Font = Enum.Font.Gotham; t3.TextSize = 12
        t3.TextXAlignment = Enum.TextXAlignment.Left; t3.ZIndex = 5

        local lvlTxt = getMyLevel() or "?"
        makeBox("Player Information", "Username    : "..LocalPlayer.Name.."\nDisplay Name : "..LocalPlayer.DisplayName.."\nUser ID      : "..LocalPlayer.UserId.."\nLevel          : "..tostring(lvlTxt), "👤", UDim2.fromOffset(10, 100), UDim2.new(0.5, -15, 0, 100))
        makeBox("Game Information", "Game        : Blox Fruits\nPlace ID    : "..game.PlaceId.."\nServer      : Join Server 📶", "🎮", UDim2.new(0.5, 5, 0, 100), UDim2.new(0.5, -15, 0, 100))
        makeBox("Update Information", "Version       : 21.3\nFly Engine    : V5.2", "🔄", UDim2.fromOffset(10, 210), UDim2.new(0.5, -15, 0, 85))
        local banner = Instance.new("Frame", contentScroll)
        banner.Size = UDim2.new(0.5, -15, 0, 85); banner.Position = UDim2.new(0.5, 5, 0, 210)
        banner.BackgroundColor3 = Color3.fromRGB(0, 30, 15); banner.BackgroundTransparency = 0.3
        banner.ZIndex = 4
        Instance.new("UICorner", banner).CornerRadius = UDim.new(0, 8)
        local bs = Instance.new("UIStroke", banner); bs.Color = GREEN; bs.Thickness = 1
        local bt = Instance.new("TextLabel", banner)
        bt.Size = UDim2.new(1, 0, 1, 0); bt.BackgroundTransparency = 1
        bt.Text = "VENOX HUB\nPLAY SMARTER • WIN EASIER"
        bt.TextColor3 = GREEN; bt.Font = Enum.Font.GothamBlack; bt.TextSize = 12; bt.ZIndex = 5

    elseif page == "Farming" then
        farmBtn.BackgroundColor3 = GREEN; farmTxt.TextColor3 = DARK; farmIcn.TextColor3 = DARK
        local title = Instance.new("TextLabel", contentScroll)
        title.Size = UDim2.new(1, -20, 0, 40); title.Position = UDim2.fromOffset(10, 20)
        title.BackgroundTransparency = 1; title.Text = "⚔️ AUTO PROGRESS FARM"
        title.TextColor3 = GREEN; title.Font = Enum.Font.GothamBlack; title.TextSize = 18
        title.TextXAlignment = Enum.TextXAlignment.Left; title.ZIndex = 5
        local box1 = Instance.new("Frame", contentScroll)
        box1.Size = UDim2.new(1, -20, 0, 60); box1.Position = UDim2.fromOffset(10, 70)
        box1.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box1.ZIndex = 4
        Instance.new("UICorner", box1).CornerRadius = UDim.new(0, 8)
        local st1 = Instance.new("UIStroke", box1); st1.Color = Color3.fromRGB(30, 100, 60); st1.Thickness = 1.5
        makeToggle(box1, "Auto Farm + Hit + Float", function() return C.AllInOne end, function(v)
            C.AllInOne = v
            if v then FarmMobMode = true; FarmBossMode = false; showPage("Farming") end
            if not v then cleanUtility() end
        end, 15)

        local box2 = Instance.new("Frame", contentScroll)
        box2.Size = UDim2.new(1, -20, 0, 120); box2.Position = UDim2.fromOffset(10, 140)
        box2.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box2.ZIndex = 4
        Instance.new("UICorner", box2).CornerRadius = UDim.new(0, 8)
        local st2 = Instance.new("UIStroke", box2); st2.Color = Color3.fromRGB(30, 100, 60); st2.Thickness = 1.5
        makeToggle(box2, "Auto Farm Boss", function() return C.AllInOne and FarmBossMode end, function(v)
            C.AllInOne = v
            if v then FarmBossMode = true; FarmMobMode = false; showPage("Farming") end
            if not v then cleanUtility() end
        end, 10)

        local dropBtn = Instance.new("TextButton", box2)
        dropBtn.Size = UDim2.new(1, -20, 0, 25); dropBtn.Position = UDim2.fromOffset(10, 55)
        dropBtn.BackgroundColor3 = PANEL; dropBtn.Text = (BossDropdownOpen and "v  " or "^  ") .. "Pilih Boss: " .. SelectedBoss .. "  " .. (BossDropdownOpen and "v" or "^")
        dropBtn.TextColor3 = WHITE; dropBtn.Font = Enum.Font.GothamBold; dropBtn.TextSize = 11; dropBtn.ZIndex = 6
        Instance.new("UICorner", dropBtn).CornerRadius = UDim.new(0, 6)
        addConn(dropBtn.MouseButton1Click:Connect(function() BossDropdownOpen = not BossDropdownOpen; showPage("Farming") end))

        if BossDropdownOpen then
            local listFrame = Instance.new("ScrollingFrame", box2)
            listFrame.Size = UDim2.new(1, -20, 0, 100); listFrame.Position = UDim2.fromOffset(10, 85)
            listFrame.BackgroundColor3 = Color3.fromRGB(20, 40, 30); listFrame.BorderSizePixel = 0; listFrame.ZIndex = 7
            listFrame.ScrollBarThickness = 2; listFrame.ScrollBarImageColor3 = GREEN
            Instance.new("UICorner", listFrame).CornerRadius = UDim.new(0, 6)
            local allBossBtn = Instance.new("TextButton", listFrame)
            allBossBtn.Size = UDim2.new(1, 0, 0, 25); allBossBtn.BackgroundTransparency = 1
            allBossBtn.Text = "Semua Boss"; allBossBtn.TextColor3 = GREEN; allBossBtn.Font = Enum.Font.GothamBold; allBossBtn.TextSize = 11; allBossBtn.ZIndex = 8
            addConn(allBossBtn.MouseButton1Click:Connect(function() SelectedBoss = "Semua Boss"; BossDropdownOpen = false; showPage("Farming") end))
            for i, bName in ipairs(BOSS_LIST) do
                local bBtn = Instance.new("TextButton", listFrame)
                bBtn.Size = UDim2.new(1, 0, 0, 25); bBtn.Position = UDim2.fromOffset(0, i * 25)
                bBtn.BackgroundTransparency = 1
                bBtn.Text = bName; bBtn.TextColor3 = WHITE; bBtn.Font = Enum.Font.GothamBold; bBtn.TextSize = 11; bBtn.ZIndex = 8
                addConn(bBtn.MouseButton1Click:Connect(function() SelectedBoss = bName; BossDropdownOpen = false; showPage("Farming") end))
            end
            listFrame.CanvasSize = UDim2.new(0,0,0, (#BOSS_LIST + 1) * 25)
        end

        local box3 = Instance.new("Frame", contentScroll)
        box3.Size = UDim2.new(1, -20, 0, 60); box3.Position = UDim2.fromOffset(10, 270)
        box3.BackgroundColor3 = Color3.fromRGB(15, 35, 25); box3.ZIndex = 4
        Instance.new("UICorner", box3).CornerRadius = UDim.new(0, 8)
        local st3 = Instance.new("UIStroke", box3); st3.Color = Color3.fromRGB(30, 100, 60); st3.Thickness = 1.5
        makeToggle(box3, "Auto Pindah Pulau (Fly)", function() return AutoQuest end, function(v)
            AutoQuest = v
            if v then
                if movementLock == "farm" then cleanUtility() end
                movementLock = "quest"
                questReached = false
            else
                questStopFly()
            end
        end, 15)

    elseif page == "Toko" then
        shopBtn.BackgroundColor3 = GREEN; shopTxt.TextColor3 = DARK; shopIcn.TextColor3 = DARK
        local tabBar = Instance.new("Frame", contentScroll)
        tabBar.Size = UDim2.new(1, -20, 0, 35); tabBar.Position = UDim2.fromOffset(10, 10)
        tabBar.BackgroundColor3 = PANEL; tabBar.ZIndex = 4
        Instance.new("UICorner", tabBar).CornerRadius = UDim.new(0, 8)
        local tabs = {"Swords", "Fruits", "Haki"}
        local tabW = 1/#tabs
        for i, t in ipairs(tabs) do
            local b = Instance.new("TextButton", tabBar)
            b.Size = UDim2.new(tabW, -4, 1, -8); b.Position = UDim2.new((i-1)*tabW, 2, 0, 4)
            b.BackgroundColor3 = (shopTab == t) and GREEN or PANEL
            b.Text = t; b.TextColor3 = (shopTab == t) and DARK or WHITE
            b.Font = Enum.Font.GothamBold; b.TextSize = 11; b.BorderSizePixel = 0; b.ZIndex = 5
            Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
            b.MouseButton1Click:Connect(function() shopTab = t; showPage("Toko") end)
        end
        local ab = Instance.new("Frame", contentScroll)
        ab.Size = UDim2.new(1, -20, 0, 130); ab.Position = UDim2.fromOffset(10, 55)
        ab.BackgroundColor3 = Color3.fromRGB(15, 35, 25); ab.ZIndex = 4
        Instance.new("UICorner", ab).CornerRadius = UDim.new(0, 8)
        local stAb = Instance.new("UIStroke", ab); stAb.Color = Color3.fromRGB(30, 100, 60); stAb.Thickness = 1.5
        makeToggle(ab, "Auto-Buy Swords", function() return AutoBuySword end, function(v) AutoBuySword = v end, 10)
        makeToggle(ab, "Auto-Buy Fruits", function() return AutoBuyFruit end, function(v) AutoBuyFruit = v end, 55)
        makeToggle(ab, "Auto-Buy Haki", function() return AutoBuyHaki end, function(v) AutoBuyHaki = v end, 100)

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
            pr.BackgroundTransparency = 1; pr.Text = (item[3] and (tostring(item[3]).." Beli") or "Event/Boss")
            pr.TextColor3 = (item[3] and YELLOW or Color3.fromRGB(150, 150, 150))
            pr.Font = Enum.Font.Gotham; pr.TextSize = 10
            pr.TextXAlignment = Enum.TextXAlignment.Left; pr.ZIndex = 5
            local buyBtn = Instance.new("TextButton", row)
            buyBtn.Size = UDim2.fromOffset(50, 22); buyBtn.Position = UDim2.new(1, -60, 0.5, -11)
            buyBtn.BackgroundColor3 = GREEN; buyBtn.Text = "BUY"
            buyBtn.TextColor3 = DARK; buyBtn.Font = Enum.Font.GothamBold; buyBtn.TextSize = 10; buyBtn.ZIndex = 5
            Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 6)
            buyBtn.MouseButton1Click:Connect(function()
                local key = shopTab .. ":" .. item[2]
                local now = tick()
                if buyCooldown[key] and (now - buyCooldown[key]) < 1.5 then return end
                buyCooldown[key] = now
                buyBtn.Text = "..."
                if shopTab == "Haki" then buyHaki(item[2]) else buyItem(item[2]) end
                task.delay(0.5, function() if buyBtn and buyBtn.Parent then buyBtn.Text = "BUY" end end)
            end)
            listY = listY + 40
        end

        local logBox = Instance.new("Frame", contentScroll)
        logBox.Size = UDim2.new(1, -20, 0, 100); logBox.Position = UDim2.fromOffset(10, listY + 10)
        logBox.BackgroundColor3 = Color3.fromRGB(10, 25, 15); logBox.ZIndex = 4
        Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 8)
        local stLog = Instance.new("UIStroke", logBox); stLog.Color = GREEN; stLog.Thickness = 1.5
        local logTxt = Instance.new("TextLabel", logBox)
        logTxt.Size = UDim2.new(1, -20, 1, -20); logTxt.Position = UDim2.fromOffset(10, 10)
        logTxt.BackgroundTransparency = 1; logTxt.Text = "Log..."; logTxt.TextColor3 = WHITE
        logTxt.Font = Enum.Font.Gotham; logTxt.TextSize = 11; logTxt.TextXAlignment = Enum.TextXAlignment.Left
        logTxt.TextYAlignment = Enum.TextYAlignment.Top; logTxt.ZIndex = 5
        task.spawn(function()
            while logTxt.Parent and VENOX_RUNNING do
                task.wait(0.5)
                local t = ""
                for i = math.max(1, #ShopLog - 4), #ShopLog do
                    if ShopLog[i] then t = t .. "• " .. ShopLog[i].msg .. "\n" end
                end
                logTxt.Text = t
            end
        end)

    elseif page == "About" then
        aboutBtn.BackgroundColor3 = GREEN; aboutTxt.TextColor3 = DARK; aboutIcn.TextColor3 = DARK
        local topBar = Instance.new("Frame", contentScroll)
        topBar.Size = UDim2.new(1, -20, 0, 70); topBar.Position = UDim2.fromOffset(10, 10)
        topBar.BackgroundTransparency = 1
        local logoBox = Instance.new("TextLabel", topBar)
        logoBox.Size = UDim2.fromOffset(60, 60); logoBox.Position = UDim2.fromOffset(10, 5)
        logoBox.BackgroundColor3 = DARK; logoBox.Text = "ℹ️"
        logoBox.TextColor3 = GREEN; logoBox.TextSize = 30; logoBox.Font = Enum.Font.GothamBold
        logoBox.ZIndex = 5
        local lc = Instance.new("UICorner", logoBox); lc.CornerRadius = UDim.new(1, 0)
        local ls = Instance.new("UIStroke", logoBox); ls.Color = GREEN; ls.Thickness = 2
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
        local stInfo = Instance.new("UIStroke", infoBox); stInfo.Color = GREEN
        local it = Instance.new("TextLabel", infoBox)
        it.Size = UDim2.new(1, -20, 0, 25); it.Position = UDim2.fromOffset(10, 5)
        it.BackgroundTransparency = 1; it.Text = "👑 VENOX HUB INFO"
        it.TextColor3 = GREEN; it.Font = Enum.Font.GothamBold; it.TextSize = 13
        it.TextXAlignment = Enum.TextXAlignment.Left; it.ZIndex = 6
        local ib = Instance.new("TextLabel", infoBox)
        ib.Size = UDim2.new(1, -20, 1, -30); ib.Position = UDim2.fromOffset(10, 30)
        ib.BackgroundTransparency = 1; ib.Text = "Nama    : VENOX HUB\nVersi     : V21.3\nFly      : V5.2"
        ib.TextColor3 = WHITE; ib.Font = Enum.Font.Gotham; ib.TextSize = 11
        ib.TextWrapped = true; ib.TextXAlignment = Enum.TextXAlignment.Left; ib.TextYAlignment = Enum.TextYAlignment.Top; ib.ZIndex = 6

        local devBox = Instance.new("Frame", row1)
        devBox.Size = UDim2.new(0.5, -5, 1, 0); devBox.Position = UDim2.new(0.5, 5, 0, 0)
        devBox.BackgroundColor3 = PANEL; devBox.ZIndex = 5; Instance.new("UICorner", devBox).CornerRadius = UDim.new(0, 8)
        local stDev = Instance.new("UIStroke", devBox); stDev.Color = GREEN
        local dt = Instance.new("TextLabel", devBox)
        dt.Size = UDim2.new(1, -20, 0, 25); dt.Position = UDim2.fromOffset(10, 5)
        dt.BackgroundTransparency = 1; dt.Text = "👤 DEVELOPER"
        dt.TextColor3 = GREEN; dt.Font = Enum.Font.GothamBold; dt.TextSize = 13
        dt.TextXAlignment = Enum.TextXAlignment.Left; dt.ZIndex = 6
        local db = Instance.new("TextLabel", devBox)
        db.Size = UDim2.new(1, -20, 1, -30); db.Position = UDim2.fromOffset(10, 30)
        db.BackgroundTransparency = 1; db.Text = "Developer  : VENOX TEAM\nCreator     : VENOX"
        db.TextColor3 = WHITE; db.Font = Enum.Font.Gotham; db.TextSize = 11
        db.TextWrapped = true; db.TextXAlignment = Enum.TextXAlignment.Left; db.TextYAlignment = Enum.TextYAlignment.Top; db.ZIndex = 6

        local row2 = Instance.new("Frame", contentScroll)
        row2.Size = UDim2.new(1, -20, 0, 100); row2.Position = UDim2.fromOffset(10, 200)
        row2.BackgroundColor3 = PANEL; row2.ZIndex = 4; Instance.new("UICorner", row2).CornerRadius = UDim.new(0, 8)
        local stRow2 = Instance.new("UIStroke", row2); stRow2.Color = GREEN
        local ct = Instance.new("TextLabel", row2)
        ct.Size = UDim2.new(1, -20, 0, 25); ct.Position = UDim2.fromOffset(10, 5)
        ct.BackgroundTransparency = 1; ct.Text = "📌 LATEST CHANGELOG"
        ct.TextColor3 = GREEN; ct.Font = Enum.Font.GothamBold; ct.TextSize = 13
        ct.TextXAlignment = Enum.TextXAlignment.Left; ct.ZIndex = 6
        local cb = Instance.new("TextLabel", row2)
        cb.Size = UDim2.new(1, -20, 1, -30); cb.Position = UDim2.fromOffset(10, 30)
        cb.BackgroundTransparency = 1; cb.Text = "• Combat fix: Dual Katana Vector3 + RegisterAttack\n• Fly V5.2 CFrame murni\n• Audit patch lengkap\n• NoClip otomatis saat fly"
        cb.TextColor3 = WHITE; cb.Font = Enum.Font.Gotham; cb.TextSize = 11
        cb.TextWrapped = true; cb.TextXAlignment = Enum.TextXAlignment.Left; cb.TextYAlignment = Enum.TextYAlignment.Top; cb.ZIndex = 6

        local row3 = Instance.new("Frame", contentScroll)
        row3.Size = UDim2.new(1, -20, 0, 100); row3.Position = UDim2.fromOffset(10, 310)
        row3.BackgroundTransparency = 1; row3.ZIndex = 4
        local helpBox = Instance.new("Frame", row3)
        helpBox.Size = UDim2.new(0.5, -5, 1, 0); helpBox.BackgroundColor3 = PANEL
        helpBox.ZIndex = 5; Instance.new("UICorner", helpBox).CornerRadius = UDim.new(0, 8)
        local stHelp = Instance.new("UIStroke", helpBox); stHelp.Color = GREEN
        local ht = Instance.new("TextLabel", helpBox)
        ht.Size = UDim2.new(1, -20, 0, 25); ht.Position = UDim2.fromOffset(10, 5)
        ht.BackgroundTransparency = 1; ht.Text = "📞 HELP & INFORMATION"
        ht.TextColor3 = GREEN; ht.Font = Enum.Font.GothamBold; ht.TextSize = 13
        ht.TextXAlignment = Enum.TextXAlignment.Left; ht.ZIndex = 6
        local hb = Instance.new("TextLabel", helpBox)
        hb.Size = UDim2.new(1, -20, 1, -30); hb.Position = UDim2.fromOffset(10, 30)
        hb.BackgroundTransparency = 1; hb.Text = "JIKA ADA MASALAH ATAU KENDALA DI DALAM SC INI SILAKAN HUBUNGIN NO WA INI : 6288289265240"
        hb.TextColor3 = YELLOW; hb.Font = Enum.Font.GothamBold; hb.TextSize = 11
        hb.TextWrapped = true; hb.TextXAlignment = Enum.TextXAlignment.Left; hb.TextYAlignment = Enum.TextYAlignment.Top; hb.ZIndex = 6

        local thanksBox = Instance.new("Frame", row3)
        thanksBox.Size = UDim2.new(0.5, -5, 1, 0); thanksBox.Position = UDim2.new(0.5, 5, 0, 0)
        thanksBox.BackgroundColor3 = PANEL; thanksBox.ZIndex = 5; Instance.new("UICorner", thanksBox).CornerRadius = UDim.new(0, 8)
        local stThanks = Instance.new("UIStroke", thanksBox); stThanks.Color = GREEN
        local tt = Instance.new("TextLabel", thanksBox)
        tt.Size = UDim2.new(1, -20, 0, 25); tt.Position = UDim2.fromOffset(10, 5)
        tt.BackgroundTransparency = 1; tt.Text = "⭐ THANKS FOR USING"
        tt.TextColor3 = GREEN; tt.Font = Enum.Font.GothamBold; tt.TextSize = 13
        tt.TextXAlignment = Enum.TextXAlignment.Left; tt.ZIndex = 6
        local tb = Instance.new("TextLabel", thanksBox)
        tb.Size = UDim2.new(1, -20, 1, -30); tb.Position = UDim2.fromOffset(10, 30)
        tb.BackgroundTransparency = 1; tb.Text = "Terima kasih sudah menggunakan VENOX HUB! Semoga script ini bermanfaat untukmu!"
        tb.TextColor3 = WHITE; tb.Font = Enum.Font.Gotham; tb.TextSize = 11
        tb.TextWrapped = true; tb.TextXAlignment = Enum.TextXAlignment.Left; tb.TextYAlignment = Enum.TextYAlignment.Top; tb.ZIndex = 6
    end
end

homeBtn.MouseButton1Click:Connect(function() showPage("Home") end)
farmBtn.MouseButton1Click:Connect(function() showPage("Farming") end)
shopBtn.MouseButton1Click:Connect(function() showPage("Toko") end)
aboutBtn.MouseButton1Click:Connect(function() showPage("About") end)

-- ===== RESPAWN CLEANUP =====
addConn(LocalPlayer.CharacterAdded:Connect(function(char)
    questStopFly()
    cleanUtility()
    if floatBV then pcall(function() floatBV:Destroy() end) floatBV = nil end
    movementLock = nil
    questTargetPos = nil
    task.wait(0.2)
    if char and char:FindFirstChild("Humanoid") then
        for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then pcall(function() p.CanCollide = true end) end
        end
    end
end))

-- ===== MINIMIZE / RESTORE =====
local ianim = false
local lastPos = main.Position
local function toggleUI(show)
    if ianim or not VENOX_RUNNING then return end
    ianim = true
    if show then
        floatingLogo.Visible = false
        main.Visible = true
        local t = TweenService:Create(main, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Size = UDim2.new(0, maxW, 0, maxH), Position = lastPos})
        t:Play()
        t.Completed:Connect(function() ianim = false end)
    else
        lastPos = main.Position
        local t = TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {Size = UDim2.new(0, 0, 0, 0), Position = floatingLogo.Position})
        t:Play()
        t.Completed:Connect(function()
            main.Visible = false
            floatingLogo.Visible = true
            ianim = false
        end)
    end
end

local function fullShutdown()
    VENOX_RUNNING = false
    _G.VENOX_RUNNING_GLOBAL = false
    questStopFly()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(conns)
    cleanUtility()
    if gui then pcall(function() gui:Destroy() end) end
    _G.VENOX_HUB = nil
end

addConn(minimize.MouseButton1Click:Connect(function() toggleUI(false) end))
addConn(floatingLogo.MouseButton1Click:Connect(function() toggleUI(true) end))
addConn(close.MouseButton1Click:Connect(function()
    fullShutdown()
end))

-- ===== DRAG LOGIC =====
local dragging = false
local dragInput, dragStart, startPos
local function updateDrag(input)
    local delta = input.Position - dragStart
    main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
dragBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true; dragStart = input.Position; startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
dragBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
addConn(UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then updateDrag(input) end
end))

-- ===== RESPONSIVE UI SIZE =====
local function updateUISize()
    local vp = workspace.CurrentCamera.ViewportSize
    local w = math.min(600, vp.X - 20)
    local h = math.min(380, vp.Y - 40)
    main.Size = UDim2.new(0, w, 0, h)
    local sw = math.clamp(math.floor(w * 0.28), 110, 150)
    sidebar.Size = UDim2.new(0, sw, 1, 0)
    content.Position = UDim2.fromOffset(sw, 0)
    content.Size = UDim2.new(1, -sw, 1, 0)
end
addConn(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateUISize))

showPage("Home")
_G.VENOX_HUB = {kill = fullShutdown}
print("[VENOX HUB V21.3] Fly V5.2 Final - Audit Patched + Combat Fix")

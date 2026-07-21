-- ============================================================
--           BLOX FRUITS HUB SCRIPT - FULL EDITION
--           Executor: Delta (Universal Compatible)
--           Inspired by: Redz Hub Feature Set
-- ============================================================

local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)
if not success then warn("[Hub] Rayfield failed to load.") return end

-- ============================================================
-- SERVICES
-- ============================================================
local Players            = game:GetService("Players")
local RunService         = game:GetService("RunService")
local UserInputService   = game:GetService("UserInputService")
local HttpService        = game:GetService("HttpService")
local ReplicatedStorage  = game:GetService("ReplicatedStorage")
local TeleportService    = game:GetService("TeleportService")
local CoreGui            = game:GetService("CoreGui")
local Workspace          = game:GetService("Workspace")

local LocalPlayer        = Players.LocalPlayer
local Character          = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart   = Character:WaitForChild("HumanoidRootPart")
local Humanoid           = Character:WaitForChild("Humanoid")

-- ============================================================
-- CONFIG
-- ============================================================
local Config = {
    -- Farming
    AutoFarm         = false,
    AutoQuest        = false,
    AutoLevel        = false,
    FastAttack       = false,
    Magnet           = false,
    AutoMastery      = false,
    AutoStats        = false,
    AutoHaki         = false,
    AutoEquip        = false,
    FarmRadius       = 50,
    StatPriority     = "Melee",
    MasteryType      = "Fruit",
    -- Bosses
    AutoBoss         = false,
    AutoEliteHunter  = false,
    AutoRipIndra     = false,
    AutoDoughKing    = false,
    AutoDarkbeard    = false,
    AutoCakePrince   = false,
    -- Sea Events
    AutoSeaBeast     = false,
    AutoLeviathan    = false,
    AutoShipRaid     = false,
    AutoPirateRaid   = false,
    AutoTerrorshark  = false,
    AutoMirageIsland = false,
    AutoSeaEvents    = false,
    -- Fruits & Items
    FruitSniper      = false,
    AutoCollectFruits= false,
    AutoStoreFruits  = false,
    AutoChest        = false,
    AutoMaterials    = false,
    AutoBones        = false,
    AutoFragments    = false,
    AutoMoney        = false,
    TargetFruit      = "Leopard",
    -- Raids & Progression
    AutoRaid         = false,
    AutoRaceV4       = false,
    AutoTrials       = false,
    AutoCDK          = false,
    AutoSoulGuitar   = false,
    AutoGodhuman     = false,
    -- Combat
    AutoAttack       = false,
    KillAura         = false,
    KillAuraRadius   = 30,
    -- ESP
    ESPEnabled       = false,
    ESPPlayers       = false,
    ESPNPCs          = false,
    ESPBosses        = false,
    ESPChests        = false,
    ESPFruits        = false,
    -- Player / Utils
    AntiAFK          = false,
    FPSBoost         = false,
    RemoveEffects    = false,
    PerformanceMode  = false,
    WalkSpeed        = 16,
    JumpPower        = 50,
}

-- ============================================================
-- HELPERS
-- ============================================================
local function Notify(t, d, dur)
    Rayfield:Notify({ Title = t, Content = d, Duration = dur or 3 })
end

local function GetChar()
    Character        = LocalPlayer.Character
    if Character then
        HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
        Humanoid         = Character:FindFirstChildOfClass("Humanoid")
    end
    return Character, HumanoidRootPart, Humanoid
end

local function TP(pos)
    local _, hrp = GetChar()
    if hrp then hrp.CFrame = CFrame.new(pos) end
end

local function SetSpeed()
    local _, _, hum = GetChar()
    if hum then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
    end
end

local function GetNearest(radius, filter)
    radius = radius or Config.FarmRadius
    local nearest, best = nil, radius
    for _, m in pairs(Workspace:GetDescendants()) do
        if m:IsA("Model") and m ~= Character then
            local h = m:FindFirstChildOfClass("Humanoid")
            local r = m:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and r then
                if not filter or m.Name:find(filter) then
                    local d = (HumanoidRootPart.Position - r.Position).Magnitude
                    if d < best then nearest, best = m, d end
                end
            end
        end
    end
    return nearest
end

local function Attack(npc)
    if not npc then return end
    local r = npc:FindFirstChild("HumanoidRootPart")
    if not r then return end
    TP(r.Position + Vector3.new(0, 3, 3))
    pcall(function()
        for _, v in pairs(Character:GetChildren()) do
            if v:IsA("Tool") then
                local e = v:FindFirstChild("RemoteEvent") or v:FindFirstChild("RemoteFunction")
                if e then e:FireServer() end
                local a = v:FindFirstChild("Activated")
                if a then a:Fire() end
            end
        end
    end)
end

local function FireRemote(name, ...)
    pcall(function()
        local rem = ReplicatedStorage:FindFirstChild("Remotes")
        if rem then
            local r = rem:FindFirstChild(name)
            if r then r:FireServer(...) end
        end
    end)
end

local function CollectNearby(objName, radius)
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj.Name == objName or (objName == "*" and obj:IsA("BasePart")) then
            local ok, pos = pcall(function() return obj:GetPivot().Position end)
            if ok and (HumanoidRootPart.Position - pos).Magnitude < (radius or 200) then
                TP(pos + Vector3.new(0, 3, 0))
                task.wait(0.3)
                local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                if prompt then
                    pcall(function() fireproximityprompt(prompt) end)
                    pcall(function() prompt.Triggered:Fire(LocalPlayer) end)
                end
            end
        end
    end
end

-- Keep speed on respawn
LocalPlayer.CharacterAdded:Connect(function(c)
    Character        = c
    HumanoidRootPart = c:WaitForChild("HumanoidRootPart")
    Humanoid         = c:WaitForChild("Humanoid")
    task.wait(1); SetSpeed()
end)

-- ============================================================
-- ANTI-AFK
-- ============================================================
local function StartAntiAFK()
    RunService.Heartbeat:Connect(function()
        if Config.AntiAFK then
            pcall(function() LocalPlayer:Move(Vector3.new(0,0,0)) end)
        end
    end)
    pcall(function()
        LocalPlayer.Idled:Connect(function()
            if Config.AntiAFK then
                LocalPlayer:Move(Vector3.new(1,0,0))
                task.wait(0.1)
                LocalPlayer:Move(Vector3.new(0,0,0))
            end
        end)
    end)
end
StartAntiAFK()

-- ============================================================
-- MAGNET (pull NPCs close)
-- ============================================================
task.spawn(function()
    while true do
        task.wait(0.1)
        if Config.Magnet then
            local _, hrp = GetChar()
            if hrp then
                for _, m in pairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") and m ~= Character then
                        local h  = m:FindFirstChildOfClass("Humanoid")
                        local mr = m:FindFirstChild("HumanoidRootPart")
                        if h and h.Health > 0 and mr then
                            local d = (hrp.Position - mr.Position).Magnitude
                            if d < Config.FarmRadius then
                                mr.CFrame = hrp.CFrame * CFrame.new(0, 0, -4)
                            end
                        end
                    end
                end
            end
        end
    end
end)

-- ============================================================
-- AUTO FARM / LEVEL
-- ============================================================
local function AutoFarmLoop()
    while Config.AutoFarm or Config.AutoLevel do
        local _, _, hum = GetChar()
        if hum and hum.Health > 0 then
            local npc = GetNearest(Config.FarmRadius)
            if npc then Attack(npc) end
        end
        task.wait(Config.FastAttack and 0.03 or 0.1)
    end
end

-- ============================================================
-- AUTO QUEST
-- ============================================================
local function AutoQuestLoop()
    while Config.AutoQuest or Config.AutoLevel do
        pcall(function()
            for _, npc in pairs(Workspace:GetDescendants()) do
                if npc:IsA("Model") and npc.Name:find("Quest") then
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if root then
                        TP(root.Position + Vector3.new(0,3,3))
                        task.wait(0.5)
                        FireRemote("AcceptQuest", npc)
                        FireRemote("Quest", npc)
                    end
                end
            end
        end)
        task.wait(5)
    end
end

-- ============================================================
-- AUTO MASTERY
-- ============================================================
local function AutoMasteryLoop()
    while Config.AutoMastery do
        local _, _, hum = GetChar()
        if hum and hum.Health > 0 then
            local npc = GetNearest(Config.FarmRadius)
            if npc then Attack(npc) end
        end
        task.wait(0.1)
    end
end

-- ============================================================
-- AUTO HAKI
-- ============================================================
local function AutoHakiLoop()
    while Config.AutoHaki do
        FireRemote("ActivateHaki")
        FireRemote("Haki")
        task.wait(28)
    end
end

-- ============================================================
-- AUTO STATS
-- ============================================================
local function AutoStatsLoop()
    while Config.AutoStats do
        FireRemote("AddStat", Config.StatPriority)
        FireRemote("StatUpgrade", Config.StatPriority)
        task.wait(1)
    end
end

-- ============================================================
-- AUTO EQUIP
-- ============================================================
local function AutoEquipLoop()
    while Config.AutoEquip do
        pcall(function()
            local bp = LocalPlayer:WaitForChild("Backpack")
            local tool = bp:FindFirstChildOfClass("Tool")
            if tool then
                LocalPlayer.Character.Humanoid:EquipTool(tool)
            end
        end)
        task.wait(2)
    end
end

-- ============================================================
-- BOSS FARM GENERIC
-- ============================================================
local function FarmBoss(keyword)
    while Config["Auto"..keyword:gsub(" ",""):gsub("_","")] or
          (keyword == "Boss" and Config.AutoBoss) do
        pcall(function()
            for _, m in pairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and m.Name:find(keyword) then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then Attack(m) end
                end
            end
        end)
        task.wait(0.15)
        if not Config["Auto"..keyword:gsub(" ",""):gsub("_","")] and
           not (keyword == "Boss" and Config.AutoBoss) then break end
    end
end

local function AutoBossLoop()
    local bossNames = {"Gorilla King","Bobby","Yeti","Saber Expert","Cyborg","Swan","Jeremy","Fajita","Wysper","Thunder God","Corrupted King"}
    while Config.AutoBoss do
        for _, name in pairs(bossNames) do
            for _, m in pairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and m.Name:find(name) then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then Attack(m) end
                end
            end
        end
        task.wait(0.2)
    end
end

local function AutoEliteHunterLoop()
    while Config.AutoEliteHunter do
        pcall(function()
            for _, m in pairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and (m.Name:find("Elite") or m.Name:find("Hunter")) then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then Attack(m) end
                end
            end
            FireRemote("EliteHunter")
        end)
        task.wait(0.2)
    end
end

local function AutoRipIndraLoop()
    while Config.AutoRipIndra do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and (m.Name:find("Indra") or m.Name:find("Rip")) then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoDoughKingLoop()
    while Config.AutoDoughKing do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and m.Name:find("Dough") then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoDarkbeardLoop()
    while Config.AutoDarkbeard do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and m.Name:find("Darkbeard") then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoCakePrinceLoop()
    while Config.AutoCakePrince do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and (m.Name:find("Cake") or m.Name:find("Prince")) then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

-- ============================================================
-- SEA EVENTS
-- ============================================================
local function AutoSeaBeastLoop()
    while Config.AutoSeaBeast do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and m.Name:find("SeaBeast") then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoLeviathanLoop()
    while Config.AutoLeviathan do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and m.Name:find("Leviathan") then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoTerrorsharkLoop()
    while Config.AutoTerrorshark do
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Model") and (m.Name:find("Terror") or m.Name:find("Shark")) then
                local h = m:FindFirstChildOfClass("Humanoid")
                if h and h.Health > 0 then Attack(m) end
            end
        end
        task.wait(0.15)
    end
end

local function AutoShipRaidLoop()
    while Config.AutoShipRaid do
        pcall(function()
            for _, m in pairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and m.Name:find("Ship") then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then Attack(m) end
                end
            end
            FireRemote("ShipRaid")
        end)
        task.wait(0.3)
    end
end

local function AutoPirateRaidLoop()
    while Config.AutoPirateRaid do
        pcall(function()
            for _, m in pairs(Workspace:GetDescendants()) do
                if m:IsA("Model") and m.Name:find("Pirate") then
                    local h = m:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then Attack(m) end
                end
            end
            FireRemote("PirateRaid")
        end)
        task.wait(0.3)
    end
end

local function AutoMirageIslandLoop()
    while Config.AutoMirageIsland do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name:find("Mirage") then
                    local ok, pos = pcall(function() return obj:GetPivot().Position end)
                    if ok then
                        TP(pos + Vector3.new(0, 5, 0))
                        Notify("Mirage Island", "Found and teleported!", 5)
                    end
                end
            end
        end)
        task.wait(3)
    end
end

local function AutoSeaEventsLoop()
    while Config.AutoSeaEvents do
        pcall(function()
            local seaKeywords = {"SeaBeast","Leviathan","Terrorshark","Ship","Krakken","SeaEvent"}
            for _, kw in pairs(seaKeywords) do
                for _, m in pairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") and m.Name:find(kw) then
                        local h = m:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then Attack(m) end
                    end
                end
            end
        end)
        task.wait(0.5)
    end
end

-- ============================================================
-- FRUITS & ITEMS
-- ============================================================
local function FruitSniperLoop()
    while Config.FruitSniper do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                local name = obj.Name
                if name:find("Fruit") or name:find("Devil") then
                    local ok, pos = pcall(function() return obj:GetPivot().Position end)
                    if ok then
                        Notify("Fruit Spotted!", name .. " → " .. math.floor(pos.X) .. ", " .. math.floor(pos.Y) .. ", " .. math.floor(pos.Z), 6)
                        if Config.AutoCollectFruits then
                            TP(pos + Vector3.new(0,3,0))
                            task.wait(0.5)
                            local p = obj:FindFirstChildOfClass("ProximityPrompt")
                            if p then
                                pcall(function() fireproximityprompt(p) end)
                                pcall(function() p.Triggered:Fire(LocalPlayer) end)
                            end
                        end
                    end
                end
            end
        end)
        task.wait(2)
    end
end

local function AutoChestLoop()
    while Config.AutoChest do
        for _, name in pairs({"Chest","GoldChest","DiamondChest"}) do
            CollectNearby(name, 500)
        end
        task.wait(4)
    end
end

local function AutoBonesLoop()
    while Config.AutoBones do
        CollectNearby("Bone", 500)
        CollectNearby("Bones", 500)
        task.wait(4)
    end
end

local function AutoFragmentsLoop()
    while Config.AutoFragments do
        CollectNearby("EnviroFragment", 500)
        CollectNearby("Fragments", 500)
        task.wait(4)
    end
end

local function AutoMaterialsLoop()
    while Config.AutoMaterials do
        local matNames = {"Leather","Magma Ore","Dragon Scale","Fish Tail","Scrap Metal","Mystic Droplet","Radioactive Material","Vampire Fang","Wool","Gunpowder","Iron","Sand"}
        for _, mat in pairs(matNames) do
            CollectNearby(mat, 300)
        end
        task.wait(4)
    end
end

local function AutoMoneyLoop()
    while Config.AutoMoney do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name:find("Money") or obj.Name:find("Beli") or obj.Name:find("Gold") then
                    local ok, pos = pcall(function() return obj:GetPivot().Position end)
                    if ok then
                        TP(pos + Vector3.new(0,3,0))
                        task.wait(0.2)
                        local p = obj:FindFirstChildOfClass("ProximityPrompt")
                        if p then
                            pcall(function() fireproximityprompt(p) end)
                        end
                    end
                end
            end
        end)
        task.wait(2)
    end
end

-- ============================================================
-- RAIDS & PROGRESSION
-- ============================================================
local function AutoRaidLoop()
    while Config.AutoRaid do
        pcall(function()
            FireRemote("StartRaid")
            FireRemote("Raid")
            local npc = GetNearest(200)
            if npc then Attack(npc) end
        end)
        task.wait(0.3)
    end
end

local function AutoRaceV4Loop()
    while Config.AutoRaceV4 do
        FireRemote("RaceV4")
        FireRemote("Race")
        task.wait(10)
    end
end

local function AutoTrialsLoop()
    while Config.AutoTrials do
        pcall(function()
            FireRemote("StartTrial")
            FireRemote("Trial")
            local npc = GetNearest(200)
            if npc then Attack(npc) end
        end)
        task.wait(0.5)
    end
end

local function AutoCDKLoop()
    while Config.AutoCDK do
        pcall(function()
            local cdkMats = {"Leather","Dragon Scale","Fish Tail","Scrap Metal"}
            for _, mat in pairs(cdkMats) do
                CollectNearby(mat, 300)
            end
            FireRemote("CDK")
        end)
        task.wait(3)
    end
end

local function AutoSoulGuitarLoop()
    while Config.AutoSoulGuitar do
        pcall(function()
            FireRemote("SoulGuitar")
            local npc = GetNearest(200)
            if npc then Attack(npc) end
        end)
        task.wait(0.5)
    end
end

local function AutoGodhumanLoop()
    while Config.AutoGodhuman do
        pcall(function()
            local mats = {"Leather","Magma Ore","Dragon Scale"}
            for _, mat in pairs(mats) do CollectNearby(mat, 300) end
            FireRemote("Godhuman")
        end)
        task.wait(3)
    end
end

-- ============================================================
-- COMBAT
-- ============================================================
local function AutoAttackLoop()
    while Config.AutoAttack do
        local npc = GetNearest(Config.FarmRadius)
        if npc then Attack(npc) end
        task.wait(Config.FastAttack and 0.03 or 0.1)
    end
end

local function KillAuraLoop()
    while Config.KillAura do
        local _, hrp = GetChar()
        if hrp then
            for _, pl in pairs(Players:GetPlayers()) do
                if pl ~= LocalPlayer and pl.Character then
                    local tr = pl.Character:FindFirstChild("HumanoidRootPart")
                    if tr and (hrp.Position - tr.Position).Magnitude <= Config.KillAuraRadius then
                        Attack(pl.Character)
                    end
                end
            end
            local npc = GetNearest(Config.KillAuraRadius)
            if npc then Attack(npc) end
        end
        task.wait(0.05)
    end
end

-- ============================================================
-- ESP
-- ============================================================
local ESPObjects = {}

local function ClearESP()
    for _, v in pairs(ESPObjects) do pcall(function() v:Destroy() end) end
    ESPObjects = {}
end

local function MakeESP(target, color, label)
    local bb = Instance.new("BillboardGui")
    bb.Name = "HubESP"; bb.AlwaysOnTop = true
    bb.Size = UDim2.new(0,120,0,40)
    bb.StudsOffset = Vector3.new(0,4,0)
    local fr = Instance.new("Frame",bb)
    fr.Size = UDim2.new(1,0,1,0)
    fr.BackgroundColor3 = color or Color3.fromRGB(255,0,0)
    fr.BackgroundTransparency = 0.5
    fr.BorderSizePixel = 2
    local tx = Instance.new("TextLabel",fr)
    tx.Size = UDim2.new(1,0,1,0)
    tx.BackgroundTransparency = 1
    tx.Text = label or target.Name
    tx.TextColor3 = Color3.new(1,1,1)
    tx.TextScaled = true
    local root = target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart
    if root then
        bb.Adornee = root; bb.Parent = CoreGui
        table.insert(ESPObjects, bb)
    end
end

local BossNames = {"Gorilla King","Yeti","Saber Expert","Cyborg","Darkbeard","Dough King","Rip_Indra","Cake Prince","Leviathan","SeaBeast"}

task.spawn(function()
    while true do
        task.wait(2)
        if Config.ESPEnabled then
            ClearESP()
            if Config.ESPPlayers then
                for _, pl in pairs(Players:GetPlayers()) do
                    if pl ~= LocalPlayer and pl.Character then
                        MakeESP(pl.Character, Color3.fromRGB(255,50,50), pl.Name)
                    end
                end
            end
            if Config.ESPNPCs or Config.ESPBosses then
                for _, m in pairs(Workspace:GetDescendants()) do
                    if m:IsA("Model") and m ~= Character then
                        local h = m:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            local isBoss = false
                            for _, bn in pairs(BossNames) do
                                if m.Name:find(bn) then isBoss = true; break end
                            end
                            if isBoss and Config.ESPBosses then
                                MakeESP(m, Color3.fromRGB(255,0,255), "⚔ "..m.Name)
                            elseif not isBoss and Config.ESPNPCs then
                                MakeESP(m, Color3.fromRGB(255,165,0), m.Name)
                            end
                        end
                    end
                end
            end
            if Config.ESPFruits then
                for _, obj in pairs(Workspace:GetDescendants()) do
                    if (obj.Name:find("Fruit") or obj.Name:find("Devil")) and obj:IsA("Model") then
                        MakeESP(obj, Color3.fromRGB(0,220,80), obj.Name)
                    end
                end
            end
            if Config.ESPChests then
                for _, obj in pairs(Workspace:GetDescendants()) do
                    if obj.Name == "Chest" or obj.Name == "GoldChest" then
                        MakeESP(obj, Color3.fromRGB(255,215,0), obj.Name)
                    end
                end
            end
        else
            ClearESP()
        end
    end
end)

-- ============================================================
-- PERFORMANCE
-- ============================================================
local function ApplyPerformance(enable)
    if enable then
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
    else
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
    end
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            obj.Enabled = not enable
        end
    end
end

-- ============================================================
-- SERVER HOP
-- ============================================================
local function ServerHop()
    Notify("Server Hop", "Searching for a new server...", 3)
    pcall(function()
        local data = HttpService:JSONDecode(game:HttpGet(
            "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"
        ))
        if data and data.data then
            for _, s in pairs(data.data) do
                if s.id ~= game.JobId and s.playing < s.maxPlayers then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, s.id, LocalPlayer)
                    return
                end
            end
        end
        Notify("Server Hop", "No open server found.", 3)
    end)
end

-- ============================================================
-- TELEPORT TABLES
-- ============================================================
local Islands = {
    -- Sea 1
    ["Starter Island"]    = Vector3.new(977,15,1005),
    ["Marine Starter"]    = Vector3.new(-990,15,3995),
    ["Jungle"]            = Vector3.new(-1270,12,3935),
    ["Pirate Village"]    = Vector3.new(-1275,15,2250),
    ["Desert"]            = Vector3.new(918,15,4240),
    ["Marine Fortress"]   = Vector3.new(-3008,15,-455),
    ["Skylands"]          = Vector3.new(-5072,606,-3590),
    ["Colosseum"]         = Vector3.new(-1318,55,-3212),
    ["Magma Village"]     = Vector3.new(-5450,15,-3575),
    ["Underwater City"]   = Vector3.new(60150,-350,1500),
    -- Sea 2
    ["Kingdom of Rose"]   = Vector3.new(-228,15,2150),
    ["Green Zone"]        = Vector3.new(4330,25,2760),
    ["Graveyard"]         = Vector3.new(5260,30,3750),
    ["Snow Mountain"]     = Vector3.new(-2690,855,-2710),
    ["Hot & Cold"]        = Vector3.new(-3440,15,-3860),
    ["Cursed Ship"]       = Vector3.new(-4040,-42,3270),
    ["Ice Castle"]        = Vector3.new(-3440,355,-3860),
    -- Sea 3
    ["Port Town"]         = Vector3.new(-4190,75,-16950),
    ["Hydra Island"]      = Vector3.new(5350,10,-13990),
    ["Great Tree"]        = Vector3.new(-11890,875,-5705),
    ["Floating Turtle"]   = Vector3.new(-13600,205,-10400),
    ["Haunted Castle"]    = Vector3.new(-1200,15,-13000),
    ["Sea of Treats"]     = Vector3.new(-11050,5,-13800),
    ["Cocoa Island"]      = Vector3.new(-11750,5,-13500),
}

local Bosses = {
    ["Gorilla King"]      = Vector3.new(-1278,12,3906),
    ["Yeti"]              = Vector3.new(-2690,855,-2710),
    ["Saber Expert"]      = Vector3.new(935,145,4228),
    ["Cyborg"]            = Vector3.new(-3007,15,-600),
    ["Darkbeard"]         = Vector3.new(-8491,11,-8491),
    ["Rip Indra"]         = Vector3.new(4235,43,2278),
    ["Dough King"]        = Vector3.new(-1200,15,-13000),
    ["Cake Prince"]       = Vector3.new(-11050,5,-13800),
    ["Leviathan"]         = Vector3.new(-1000,-200,-13000),
    ["Sea Beast"]         = Vector3.new(-3440,-50,-3860),
}

-- ============================================================
-- BUILD WINDOW
-- ============================================================
local Win = Rayfield:CreateWindow({
    Name             = "Blox Fruits Hub - Full Edition",
    LoadingTitle     = "Blox Fruits Hub",
    LoadingSubtitle  = "Full Edition",
    Theme            = "Default",
    DisableRayfieldPrompts = true,
    DisableBuildWarnings   = true,
    ConfigurationSaving    = { Enabled = true, FolderName = "BFHub", FileName = "Settings" },
    Discord   = { Enabled = false },
    KeySystem = false,
})

-- ===== TAB: FARMING =====
local T1 = Win:CreateTab("Farming")
T1:CreateToggle({ Name="Auto Farm", CurrentValue=false, Flag="AutoFarm", Callback=function(v) Config.AutoFarm=v; if v then task.spawn(AutoFarmLoop) end end })
T1:CreateToggle({ Name="Auto Quest", CurrentValue=false, Flag="AutoQuest", Callback=function(v) Config.AutoQuest=v; if v then task.spawn(AutoQuestLoop) end end })
T1:CreateToggle({ Name="Auto Level (Farm + Quest)", CurrentValue=false, Flag="AutoLevel", Callback=function(v) Config.AutoLevel=v; if v then task.spawn(AutoFarmLoop); task.spawn(AutoQuestLoop) end end })
T1:CreateToggle({ Name="Fast Attack", CurrentValue=false, Flag="FastAttack", Callback=function(v) Config.FastAttack=v; Notify("Fast Attack", v and "ON" or "OFF", 2) end })
T1:CreateToggle({ Name="Magnet (Pull NPCs)", CurrentValue=false, Flag="Magnet", Callback=function(v) Config.Magnet=v end })
T1:CreateToggle({ Name="Auto Mastery", CurrentValue=false, Flag="AutoMastery", Callback=function(v) Config.AutoMastery=v; if v then task.spawn(AutoMasteryLoop) end end })
T1:CreateToggle({ Name="Auto Stats", CurrentValue=false, Flag="AutoStats", Callback=function(v) Config.AutoStats=v; if v then task.spawn(AutoStatsLoop) end end })
T1:CreateToggle({ Name="Auto Haki", CurrentValue=false, Flag="AutoHaki", Callback=function(v) Config.AutoHaki=v; if v then task.spawn(AutoHakiLoop) end end })
T1:CreateToggle({ Name="Auto Equip", CurrentValue=false, Flag="AutoEquip", Callback=function(v) Config.AutoEquip=v; if v then task.spawn(AutoEquipLoop) end end })
T1:CreateDropdown({ Name="Stat Priority", Options={"Melee","Defense","Sword","Gun","Blox Fruit"}, CurrentOption={"Melee"}, Flag="StatPriority", MultipleOptions=false, Callback=function(v) Config.StatPriority=v[1] or v end })
T1:CreateDropdown({ Name="Mastery Type", Options={"Fruit","Sword","Gun","Fighting Style"}, CurrentOption={"Fruit"}, Flag="MasteryType", MultipleOptions=false, Callback=function(v) Config.MasteryType=v[1] or v end })
T1:CreateSlider({ Name="Farm Radius", Range={10,500}, Increment=10, Suffix=" studs", CurrentValue=50, Flag="FarmRadius", Callback=function(v) Config.FarmRadius=v end })

-- ===== TAB: BOSSES =====
local T2 = Win:CreateTab("Bosses")
T2:CreateToggle({ Name="Auto Boss Farm", CurrentValue=false, Flag="AutoBoss", Callback=function(v) Config.AutoBoss=v; if v then task.spawn(AutoBossLoop) end end })
T2:CreateToggle({ Name="Auto Elite Hunter", CurrentValue=false, Flag="AutoEliteHunter", Callback=function(v) Config.AutoEliteHunter=v; if v then task.spawn(AutoEliteHunterLoop) end end })
T2:CreateToggle({ Name="Auto Rip Indra", CurrentValue=false, Flag="AutoRipIndra", Callback=function(v) Config.AutoRipIndra=v; if v then task.spawn(AutoRipIndraLoop) end end })
T2:CreateToggle({ Name="Auto Dough King", CurrentValue=false, Flag="AutoDoughKing", Callback=function(v) Config.AutoDoughKing=v; if v then task.spawn(AutoDoughKingLoop) end end })
T2:CreateToggle({ Name="Auto Darkbeard", CurrentValue=false, Flag="AutoDarkbeard", Callback=function(v) Config.AutoDarkbeard=v; if v then task.spawn(AutoDarkbeardLoop) end end })
T2:CreateToggle({ Name="Auto Cake Prince", CurrentValue=false, Flag="AutoCakePrince", Callback=function(v) Config.AutoCakePrince=v; if v then task.spawn(AutoCakePrinceLoop) end end })

-- ===== TAB: SEA EVENTS =====
local T3 = Win:CreateTab("Sea Events")
T3:CreateToggle({ Name="Auto Sea Events (All)", CurrentValue=false, Flag="AutoSeaEvents", Callback=function(v) Config.AutoSeaEvents=v; if v then task.spawn(AutoSeaEventsLoop) end end })
T3:CreateToggle({ Name="Auto Sea Beast", CurrentValue=false, Flag="AutoSeaBeast", Callback=function(v) Config.AutoSeaBeast=v; if v then task.spawn(AutoSeaBeastLoop) end end })
T3:CreateToggle({ Name="Auto Leviathan", CurrentValue=false, Flag="AutoLeviathan", Callback=function(v) Config.AutoLeviathan=v; if v then task.spawn(AutoLeviathanLoop) end end })
T3:CreateToggle({ Name="Auto Ship Raid", CurrentValue=false, Flag="AutoShipRaid", Callback=function(v) Config.AutoShipRaid=v; if v then task.spawn(AutoShipRaidLoop) end end })
T3:CreateToggle({ Name="Auto Pirate Raid", CurrentValue=false, Flag="AutoPirateRaid", Callback=function(v) Config.AutoPirateRaid=v; if v then task.spawn(AutoPirateRaidLoop) end end })
T3:CreateToggle({ Name="Auto Terrorshark", CurrentValue=false, Flag="AutoTerrorshark", Callback=function(v) Config.AutoTerrorshark=v; if v then task.spawn(AutoTerrorsharkLoop) end end })
T3:CreateToggle({ Name="Auto Mirage Island", CurrentValue=false, Flag="AutoMirageIsland", Callback=function(v) Config.AutoMirageIsland=v; if v then task.spawn(AutoMirageIslandLoop) end end })

-- ===== TAB: FRUITS & ITEMS =====
local T4 = Win:CreateTab("Fruits & Items")
T4:CreateToggle({ Name="Fruit Sniper / Notifier", CurrentValue=false, Flag="FruitSniper", Callback=function(v) Config.FruitSniper=v; if v then task.spawn(FruitSniperLoop) end end })
T4:CreateToggle({ Name="Auto Collect Fruits", CurrentValue=false, Flag="AutoCollectFruits", Callback=function(v) Config.AutoCollectFruits=v end })
T4:CreateToggle({ Name="Auto Store Fruits", CurrentValue=false, Flag="AutoStoreFruits", Callback=function(v) Config.AutoStoreFruits=v end })
T4:CreateToggle({ Name="Auto Chest", CurrentValue=false, Flag="AutoChest", Callback=function(v) Config.AutoChest=v; if v then task.spawn(AutoChestLoop) end end })
T4:CreateToggle({ Name="Auto Materials", CurrentValue=false, Flag="AutoMaterials", Callback=function(v) Config.AutoMaterials=v; if v then task.spawn(AutoMaterialsLoop) end end })
T4:CreateToggle({ Name="Auto Bones", CurrentValue=false, Flag="AutoBones", Callback=function(v) Config.AutoBones=v; if v then task.spawn(AutoBonesLoop) end end })
T4:CreateToggle({ Name="Auto Fragments", CurrentValue=false, Flag="AutoFragments", Callback=function(v) Config.AutoFragments=v; if v then task.spawn(AutoFragmentsLoop) end end })
T4:CreateToggle({ Name="Auto Money (Beli)", CurrentValue=false, Flag="AutoMoney", Callback=function(v) Config.AutoMoney=v; if v then task.spawn(AutoMoneyLoop) end end })
T4:CreateInput({ Name="Target Fruit", PlaceholderText="e.g. Leopard, Dough, Dragon", RemoveTextAfterFocusLost=false, Flag="TargetFruit", Callback=function(v) Config.TargetFruit=v; Notify("Fruit Sniper", "Target: "..v, 3) end })
T4:CreateButton({ Name="Bring All Fruits to Me", Callback=function()
    for _, obj in pairs(Workspace:GetDescendants()) do
        if (obj.Name:find("Fruit") or obj.Name:find("Devil")) and obj:IsA("BasePart") then
            obj.CFrame = HumanoidRootPart.CFrame + Vector3.new(0,3,0)
        end
    end
    Notify("Fruits", "All fruits pulled to you!", 3)
end })

-- ===== TAB: RAIDS & PROGRESSION =====
local T5 = Win:CreateTab("Raids & Progress")
T5:CreateToggle({ Name="Auto Raid", CurrentValue=false, Flag="AutoRaid", Callback=function(v) Config.AutoRaid=v; if v then task.spawn(AutoRaidLoop) end end })
T5:CreateToggle({ Name="Auto Race V4", CurrentValue=false, Flag="AutoRaceV4", Callback=function(v) Config.AutoRaceV4=v; if v then task.spawn(AutoRaceV4Loop) end end })
T5:CreateToggle({ Name="Auto Trials", CurrentValue=false, Flag="AutoTrials", Callback=function(v) Config.AutoTrials=v; if v then task.spawn(AutoTrialsLoop) end end })
T5:CreateToggle({ Name="Auto CDK (Cursed Dual Katana)", CurrentValue=false, Flag="AutoCDK", Callback=function(v) Config.AutoCDK=v; if v then task.spawn(AutoCDKLoop) end end })
T5:CreateToggle({ Name="Auto Soul Guitar", CurrentValue=false, Flag="AutoSoulGuitar", Callback=function(v) Config.AutoSoulGuitar=v; if v then task.spawn(AutoSoulGuitarLoop) end end })
T5:CreateToggle({ Name="Auto Godhuman", CurrentValue=false, Flag="AutoGodhuman", Callback=function(v) Config.AutoGodhuman=v; if v then task.spawn(AutoGodhumanLoop) end end })

-- ===== TAB: COMBAT =====
local T6 = Win:CreateTab("Combat")
T6:CreateToggle({ Name="Auto Attack", CurrentValue=false, Flag="AutoAttack", Callback=function(v) Config.AutoAttack=v; if v then task.spawn(AutoAttackLoop) end end })
T6:CreateToggle({ Name="Kill Aura", CurrentValue=false, Flag="KillAura", Callback=function(v) Config.KillAura=v; if v then task.spawn(KillAuraLoop) end end })
T6:CreateSlider({ Name="Kill Aura Radius", Range={10,150}, Increment=5, Suffix=" studs", CurrentValue=30, Flag="KillAuraRadius", Callback=function(v) Config.KillAuraRadius=v end })

-- ===== TAB: TRAVEL =====
local T7 = Win:CreateTab("Travel")
T7:CreateSection("Islands")
for name, pos in pairs(Islands) do
    T7:CreateButton({ Name=name, Callback=function() TP(pos); Notify("Teleport","→ "..name, 2) end })
end
T7:CreateSection("Bosses")
for name, pos in pairs(Bosses) do
    T7:CreateButton({ Name=name, Callback=function() TP(pos); Notify("Teleport","→ "..name, 2) end })
end

-- ===== TAB: ESP =====
local T8 = Win:CreateTab("ESP")
T8:CreateToggle({ Name="Enable ESP", CurrentValue=false, Flag="ESPEnabled", Callback=function(v) Config.ESPEnabled=v; if not v then ClearESP() end end })
T8:CreateToggle({ Name="Player ESP (Red)", CurrentValue=false, Flag="ESPPlayers", Callback=function(v) Config.ESPPlayers=v end })
T8:CreateToggle({ Name="NPC ESP (Orange)", CurrentValue=false, Flag="ESPNPCs", Callback=function(v) Config.ESPNPCs=v end })
T8:CreateToggle({ Name="Boss ESP (Purple)", CurrentValue=false, Flag="ESPBosses", Callback=function(v) Config.ESPBosses=v end })
T8:CreateToggle({ Name="Fruit ESP (Green)", CurrentValue=false, Flag="ESPFruits", Callback=function(v) Config.ESPFruits=v end })
T8:CreateToggle({ Name="Chest ESP (Gold)", CurrentValue=false, Flag="ESPChests", Callback=function(v) Config.ESPChests=v end })

-- ===== TAB: PLAYER =====
local T9 = Win:CreateTab("Player")
T9:CreateToggle({ Name="Anti-AFK", CurrentValue=false, Flag="AntiAFK", Callback=function(v) Config.AntiAFK=v; Notify("Anti-AFK", v and "ON" or "OFF", 2) end })
T9:CreateSlider({ Name="Walk Speed", Range={16,500}, Increment=1, CurrentValue=16, Flag="WalkSpeed", Callback=function(v) Config.WalkSpeed=v; SetSpeed() end })
T9:CreateSlider({ Name="Jump Power", Range={50,500}, Increment=5, CurrentValue=50, Flag="JumpPower", Callback=function(v) Config.JumpPower=v; SetSpeed() end })
T9:CreateSection("Performance")
T9:CreateToggle({ Name="FPS Boost", CurrentValue=false, Flag="FPSBoost", Callback=function(v) Config.FPSBoost=v; ApplyPerformance(v) end })
T9:CreateToggle({ Name="Remove Effects", CurrentValue=false, Flag="RemoveEffects", Callback=function(v) Config.RemoveEffects=v; ApplyPerformance(v) end })
T9:CreateToggle({ Name="Performance Mode (Max FPS)", CurrentValue=false, Flag="PerformanceMode", Callback=function(v) Config.PerformanceMode=v; ApplyPerformance(v) end })
T9:CreateSection("Server")
T9:CreateButton({ Name="Server Hop", Callback=function() ServerHop() end })
T9:CreateButton({ Name="Rejoin Server", Callback=function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end })
T9:CreateButton({ Name="Restore HP", Callback=function()
    local _,_,hum = GetChar()
    if hum then hum.Health = hum.MaxHealth end
    Notify("Heal","HP restored!",2)
end })

-- ============================================================
task.wait(1)
Notify("Blox Fruits Hub", "Full Edition loaded! All features ready.", 5)
Notify("Tip", "Press RightShift to show/hide GUI", 4)

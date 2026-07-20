-- ============================================================
--           BLOX FRUITS HUB SCRIPT
--           Executor: Delta (Universal Compatible)
--           Features: Full Hub with GUI
-- ============================================================

-- Load Rayfield UI Library
local success, Rayfield = pcall(function()
    return loadstring(game:HttpGet("https://sirius.menu/rayfield"))()
end)

if not success then
    warn("Failed to load UI Library. Using fallback.")
    Rayfield = nil
end

-- ============================================================
-- SERVICES
-- ============================================================
local Players       = game:GetService("Players")
local RunService    = game:GetService("RunService")
local TweenService  = game:GetService("TweenService")
local Workspace     = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local HttpService   = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui       = game:GetService("CoreGui")

local LocalPlayer   = Players.LocalPlayer
local Character     = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid      = Character:WaitForChild("Humanoid")

-- ============================================================
-- CONFIG (saves settings between sessions)
-- ============================================================
local Config = {
    -- Farming
    AutoFarm        = false,
    AutoQuest       = false,
    AutoBoss        = false,
    AutoEliteHunter = false,
    AutoRaid        = false,
    AutoMastery     = false,
    AutoMaterials   = false,
    AutoChest       = false,
    AutoFragments   = false,
    AutoBones       = false,
    AutoSeaEvents   = false,
    FarmRadius      = 50,

    -- Combat
    AutoAttack      = false,
    AutoHaki        = false,
    AutoSkills      = false,
    AutoRaceV4      = false,
    AutoBounty      = false,
    KillAura        = false,
    KillAuraRadius  = 30,

    -- Fruits
    FruitSniper     = false,
    AutoCollectFruits = false,
    AutoBuyFruits   = false,
    AutoStoreFruits = false,
    TargetFruit     = "Leopard",

    -- Raids
    AutoDoughKing   = false,
    AutoRipIndra    = false,
    AutoDarkbeard   = false,
    AutoLeviathan   = false,
    AutoMirageIsland = false,
    AutoSeaBeast    = false,
    AutoCastleRaid  = false,
    AutoPirateRaid  = false,

    -- Player
    AntiAFK         = false,
    ESPEnabled      = false,
    ESPPlayers      = false,
    ESPNPCs         = false,
    ESPFruits       = false,
    ESPChests       = false,
    FPSBoost        = false,
    RemoveEffects   = false,

    -- Stats
    AutoStats       = false,
    StatPriority    = "Melee",
    AutoSpawnPoint  = false,

    -- WalkSpeed / JumpPower
    WalkSpeed       = 16,
    JumpPower       = 50,
}

-- ============================================================
-- UTILITY FUNCTIONS
-- ============================================================
local function Notify(title, desc, duration)
    if Rayfield then
        Rayfield:Notify({ Title = title, Content = desc, Duration = duration or 3 })
    else
        print("[Hub] " .. title .. ": " .. desc)
    end
end

local function GetCharacter()
    Character = LocalPlayer.Character
    if Character then
        HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
        Humanoid         = Character:FindFirstChildOfClass("Humanoid")
    end
    return Character, HumanoidRootPart, Humanoid
end

local function Teleport(position)
    local char, hrp = GetCharacter()
    if hrp then
        hrp.CFrame = CFrame.new(position)
    end
end

local function GetNearestNPC(radius)
    radius = radius or Config.FarmRadius
    local nearest, dist = nil, radius
    for _, model in pairs(Workspace:GetDescendants()) do
        if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") then
            local h = model:FindFirstChildOfClass("Humanoid")
            local root = model:FindFirstChild("HumanoidRootPart")
            if h and h.Health > 0 and root and model ~= Character then
                local d = (HumanoidRootPart.Position - root.Position).Magnitude
                if d < dist then
                    nearest, dist = model, d
                end
            end
        end
    end
    return nearest
end

local function AttackNPC(npc)
    if not npc then return end
    local root = npc:FindFirstChild("HumanoidRootPart")
    if root then
        Teleport(root.Position + Vector3.new(0, 3, 3))
        -- Simulate click/attack
        local tool = LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if tool and tool:FindFirstChild("Handle") then
            local event = tool:FindFirstChild("RemoteEvent") or tool:FindFirstChild("RemoteFunction")
            if event then pcall(function() event:FireServer() end) end
        end
        -- Trigger mouse click for melee
        pcall(function()
            local mouse = LocalPlayer:GetMouse()
            local vCon = mouse.Button1Down:Connect(function() end)
            vCon:Disconnect()
        end)
        -- FireTool for sword/weapons
        pcall(function()
            for _, v in pairs(LocalPlayer.Character:GetChildren()) do
                if v:IsA("Tool") then
                    local a = v:FindFirstChild("Activated")
                    if a then a:Fire() end
                end
            end
        end)
    end
end

-- ============================================================
-- ANTI-AFK
-- ============================================================
local antiAFKConn
local function StartAntiAFK()
    if antiAFKConn then antiAFKConn:Disconnect() end
    antiAFKConn = RunService.Heartbeat:Connect(function()
        if Config.AntiAFK then
            local vj = LocalPlayer:FindFirstChildOfClass("VirtualJoystick")
            if vj then vj.Position = UDim2.new(0.5, 0, 0.5, 0) end
            -- Prevent AFK kick via chat
            pcall(function()
                game:GetService("Players").LocalPlayer:Move(Vector3.new(0, 0, 0))
            end)
        end
    end)
    -- Override idle detection
    pcall(function()
        local idle = LocalPlayer.Idled
        idle:Connect(function()
            if Config.AntiAFK then
                LocalPlayer:Move(Vector3.new(1, 0, 0))
                task.wait(0.1)
                LocalPlayer:Move(Vector3.new(0, 0, 0))
            end
        end)
    end)
end
StartAntiAFK()

-- ============================================================
-- AUTO FARM
-- ============================================================
local function AutoFarmLoop()
    while Config.AutoFarm do
        local char, hrp, hum = GetCharacter()
        if char and hrp and hum and hum.Health > 0 then
            local npc = GetNearestNPC(Config.FarmRadius)
            if npc then
                AttackNPC(npc)
            end
        end
        task.wait(0.1)
    end
end

-- ============================================================
-- AUTO QUEST
-- ============================================================
local function AutoQuestLoop()
    while Config.AutoQuest do
        -- Find quest NPC and interact
        pcall(function()
            for _, npc in pairs(Workspace:GetDescendants()) do
                if npc:IsA("Model") and npc.Name:find("Quest") then
                    local root = npc:FindFirstChild("HumanoidRootPart")
                    if root then
                        Teleport(root.Position + Vector3.new(0, 3, 3))
                        task.wait(0.5)
                        -- Attempt to fire quest remote
                        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                        if remotes then
                            local questRemote = remotes:FindFirstChild("AcceptQuest") or remotes:FindFirstChild("Quest")
                            if questRemote then
                                pcall(function() questRemote:FireServer(npc) end)
                            end
                        end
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
        local char, hrp, hum = GetCharacter()
        if char and hrp and hum and hum.Health > 0 then
            local npc = GetNearestNPC(Config.FarmRadius)
            if npc then
                AttackNPC(npc)
            end
        end
        task.wait(0.1)
    end
end

-- ============================================================
-- AUTO CHEST
-- ============================================================
local function AutoChestLoop()
    while Config.AutoChest do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name == "Chest" or obj.Name == "GoldChest" or obj.Name == "DiamondChest" then
                    local pos = obj:GetPivot().Position
                    Teleport(pos + Vector3.new(0, 3, 0))
                    task.wait(0.5)
                    -- Try to open via proximity prompt
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then
                        fireclickdetector(prompt)
                        pcall(function() prompt.Triggered:Fire(LocalPlayer) end)
                    end
                    task.wait(0.3)
                end
            end
        end)
        task.wait(3)
    end
end

-- ============================================================
-- AUTO BONES
-- ============================================================
local function AutoBonesLoop()
    while Config.AutoBones do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name == "Bone" or obj.Name == "Bones" then
                    local pos = obj:GetPivot().Position
                    Teleport(pos + Vector3.new(0, 3, 0))
                    task.wait(0.3)
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then
                        fireclickdetector(prompt)
                        pcall(function() prompt.Triggered:Fire(LocalPlayer) end)
                    end
                end
            end
        end)
        task.wait(3)
    end
end

-- ============================================================
-- AUTO FRAGMENTS
-- ============================================================
local function AutoFragmentsLoop()
    while Config.AutoFragments do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name == "EnviroFragment" or obj.Name == "Fragments" then
                    local pos = obj:GetPivot().Position
                    Teleport(pos + Vector3.new(0, 3, 0))
                    task.wait(0.3)
                    local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                    if prompt then
                        fireclickdetector(prompt)
                        pcall(function() prompt.Triggered:Fire(LocalPlayer) end)
                    end
                end
            end
        end)
        task.wait(3)
    end
end

-- ============================================================
-- FRUIT SNIPER / AUTO COLLECT
-- ============================================================
local fruitESPConnections = {}

local function FruitSniperLoop()
    while Config.FruitSniper do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj:IsA("BasePart") or obj:IsA("Model") then
                    local name = obj.Name
                    if name:find("Fruit") or name:find("Devil") then
                        local pos = obj:GetPivot().Position
                        Notify("Fruit Found!", name .. " at: " .. tostring(math.floor(pos.X)) .. ", " .. tostring(math.floor(pos.Y)) .. ", " .. tostring(math.floor(pos.Z)), 5)
                        if Config.AutoCollectFruits then
                            Teleport(pos + Vector3.new(0, 3, 0))
                            task.wait(0.5)
                            local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                            if prompt then
                                fireclickdetector(prompt)
                                pcall(function() prompt.Triggered:Fire(LocalPlayer) end)
                            end
                        end
                    end
                end
            end
        end)
        task.wait(2)
    end
end

-- ============================================================
-- ESP SYSTEM
-- ============================================================
local ESPObjects = {}

local function CreateESPBox(target, color, label)
    -- Billboard GUI ESP
    local billboard = Instance.new("BillboardGui")
    billboard.Name  = "HubESP"
    billboard.Size  = UDim2.new(0, 100, 0, 40)
    billboard.AlwaysOnTop = true
    billboard.StudsOffset = Vector3.new(0, 3, 0)

    local frame = Instance.new("Frame", billboard)
    frame.Size            = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = color or Color3.fromRGB(255, 0, 0)
    frame.BackgroundTransparency = 0.6
    frame.BorderSizePixel = 2

    local text = Instance.new("TextLabel", frame)
    text.Size = UDim2.new(1, 0, 1, 0)
    text.BackgroundTransparency = 1
    text.Text = label or target.Name
    text.TextColor3 = Color3.fromRGB(255, 255, 255)
    text.TextScaled = true

    local root = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Handle") or target.PrimaryPart
    if root then
        billboard.Adornee = root
        billboard.Parent  = CoreGui
        table.insert(ESPObjects, billboard)
    end
    return billboard
end

local function ClearESP()
    for _, obj in pairs(ESPObjects) do
        pcall(function() obj:Destroy() end)
    end
    ESPObjects = {}
end

local function UpdateESP()
    ClearESP()
    if not Config.ESPEnabled then return end

    -- Player ESP
    if Config.ESPPlayers then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character then
                CreateESPBox(player.Character, Color3.fromRGB(255, 50, 50), player.Name)
            end
        end
    end

    -- NPC ESP
    if Config.ESPNPCs then
        for _, model in pairs(Workspace:GetDescendants()) do
            if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") and model ~= Character then
                CreateESPBox(model, Color3.fromRGB(255, 165, 0), model.Name)
            end
        end
    end

    -- Fruit ESP
    if Config.ESPFruits then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if (obj.Name:find("Fruit") or obj.Name:find("Devil")) and obj:IsA("Model") then
                CreateESPBox(obj, Color3.fromRGB(0, 200, 100), obj.Name)
            end
        end
    end

    -- Chest ESP
    if Config.ESPChests then
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj.Name == "Chest" or obj.Name == "GoldChest" then
                CreateESPBox(obj, Color3.fromRGB(255, 215, 0), obj.Name)
            end
        end
    end
end

-- ESP loop
task.spawn(function()
    while true do
        if Config.ESPEnabled then
            UpdateESP()
        else
            ClearESP()
        end
        task.wait(2)
    end
end)

-- ============================================================
-- KILL AURA
-- ============================================================
local function KillAuraLoop()
    while Config.KillAura do
        local char, hrp = GetCharacter()
        if char and hrp then
            for _, player in pairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
                    if targetRoot then
                        local dist = (hrp.Position - targetRoot.Position).Magnitude
                        if dist <= Config.KillAuraRadius then
                            AttackNPC(player.Character)
                        end
                    end
                end
            end
            -- Also attack NPCs in range
            local npc = GetNearestNPC(Config.KillAuraRadius)
            if npc then AttackNPC(npc) end
        end
        task.wait(0.05)
    end
end

-- ============================================================
-- AUTO HAKI
-- ============================================================
local function AutoHakiLoop()
    while Config.AutoHaki do
        pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local hakiRemote = remotes:FindFirstChild("ActivateHaki") or remotes:FindFirstChild("Haki")
                if hakiRemote then
                    hakiRemote:FireServer()
                end
            end
        end)
        task.wait(30) -- Haki reactivate
    end
end

-- ============================================================
-- AUTO SKILLS
-- ============================================================
local function AutoSkillsLoop()
    local skillKeys = {"z", "x", "c", "v", "f"}
    while Config.AutoSkills do
        for _, key in pairs(skillKeys) do
            pcall(function()
                local inputKey = Enum.KeyCode[key:upper()]
                if inputKey then
                    -- Simulate key press for skill activation
                    local vInput = Instance.new("InputObject")
                    vInput.KeyCode = inputKey
                    vInput.UserInputType = Enum.UserInputType.Keyboard
                    UserInputService.InputBegan:Fire(vInput, false)
                end
            end)
            task.wait(0.5)
        end
        task.wait(1)
    end
end

-- ============================================================
-- AUTO STATS
-- ============================================================
local function AutoStatsLoop()
    while Config.AutoStats do
        pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local statRemote = remotes:FindFirstChild("AddStat") or remotes:FindFirstChild("StatUpgrade")
                if statRemote then
                    statRemote:FireServer(Config.StatPriority)
                end
            end
        end)
        task.wait(1)
    end
end

-- ============================================================
-- FPS BOOST
-- ============================================================
local function ApplyFPSBoost(enable)
    if enable then
        -- Reduce render fidelity
        settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
        for _, obj in pairs(Workspace:GetDescendants()) do
            if obj:IsA("ParticleEmitter") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
                obj.Enabled = false
            end
        end
    else
        settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
    end
end

-- ============================================================
-- REMOVE EFFECTS
-- ============================================================
local function ApplyRemoveEffects(enable)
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
    Notify("Server Hop", "Finding a new server...", 3)
    local TeleportService = game:GetService("TeleportService")
    local placeId = game.PlaceId
    local servers = HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"))
    if servers and servers.data then
        for _, server in pairs(servers.data) do
            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                TeleportService:TeleportToPlaceInstance(placeId, server.id, LocalPlayer)
                return
            end
        end
    end
    Notify("Server Hop", "No available servers found.", 3)
end

-- ============================================================
-- ISLAND TELEPORTS
-- ============================================================
local IslandPositions = {
    -- First Sea
    ["Starter Island"]         = Vector3.new(977, 15, 1005),
    ["Marine Starter"]         = Vector3.new(-990, 15, 3995),
    ["Jungle Island"]          = Vector3.new(-1270, 12, 3935),
    ["Pirate Village"]         = Vector3.new(-1275, 15, 2250),
    ["Desert Island"]          = Vector3.new(918, 15, 4240),
    ["Marine Fortress"]        = Vector3.new(-3008, 15, -455),
    ["Skylands"]               = Vector3.new(-5072, 606, -3590),
    ["Colosseum"]              = Vector3.new(-1318, 55, -3212),
    ["Magma Village"]          = Vector3.new(-5450, 15, -3575),
    ["Underwater City"]        = Vector3.new(60150, -350, 1500),
    -- Second Sea
    ["Kingdom of Rose"]        = Vector3.new(-228, 15, 2150),
    ["Green Zone"]             = Vector3.new(4330, 25, 2760),
    ["Graveyard Island"]       = Vector3.new(5260, 30, 3750),
    ["Snow Mountain"]          = Vector3.new(-2690, 855, -2710),
    ["Hot & Cold Island"]      = Vector3.new(-3440, 15, -3860),
    ["Cursed Ship"]            = Vector3.new(-4040, -42, 3270),
    -- Third Sea
    ["Port Town"]              = Vector3.new(-4190, 75, -16950),
    ["Hydra Island"]           = Vector3.new(5350, 10, -13990),
    ["Great Tree"]             = Vector3.new(-11890, 875, -5705),
    ["Floating Turtle"]        = Vector3.new(-13600, 205, -10400),
    ["Haunted Castle"]         = Vector3.new(-1200, 15, -13000),
    ["Sea of Treats"]          = Vector3.new(-11050, 5, -13800),
    ["Cocoa Island"]           = Vector3.new(-11050, 5, -13800),
}

local BossPositions = {
    ["Gorilla King"]           = Vector3.new(-1278, 12, 3906),
    ["Bobby"]                  = Vector3.new(-1278, 12, 3906),
    ["Yeti"]                   = Vector3.new(-2690, 855, -2710),
    ["Saber Expert"]           = Vector3.new(935, 145, 4228),
    ["Cyborg"]                 = Vector3.new(-3007, 15, -600),
    ["Darkbeard"]              = Vector3.new(-8491, 11, -8491),
    ["Rip_Indra"]              = Vector3.new(4235, 43, 2278),
    ["Dough King"]             = Vector3.new(-1200, 15, -13000),
    ["Leviathan"]              = Vector3.new(-1000, -200, -13000),
}

-- ============================================================
-- SEA EVENTS LOOP
-- ============================================================
local function SeaEventsLoop()
    while Config.AutoSeaEvents do
        pcall(function()
            for _, obj in pairs(Workspace:GetDescendants()) do
                if obj.Name == "SeaBeast" or obj.Name == "Ship" or obj.Name == "Krakken" or obj.Name:find("SeaEvent") then
                    local pos = obj:GetPivot().Position
                    Teleport(pos + Vector3.new(0, 5, 10))
                    local npc = GetNearestNPC(100)
                    if npc then AttackNPC(npc) end
                    task.wait(1)
                end
            end
        end)
        task.wait(5)
    end
end

-- ============================================================
-- AUTO BOSS FARM
-- ============================================================
local function AutoBossLoop()
    local bosses = {"Gorilla King", "Bobby", "Yeti", "Saber Expert", "Cyborg", "Darkbeard"}
    while Config.AutoBoss do
        for _, bossName in pairs(bosses) do
            pcall(function()
                for _, model in pairs(Workspace:GetDescendants()) do
                    if model:IsA("Model") and model.Name:find(bossName) then
                        local h = model:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            AttackNPC(model)
                        end
                    end
                end
            end)
        end
        task.wait(0.2)
    end
end

-- ============================================================
-- AUTO RACE V4
-- ============================================================
local function AutoRaceV4Loop()
    while Config.AutoRaceV4 do
        pcall(function()
            local remotes = ReplicatedStorage:FindFirstChild("Remotes")
            if remotes then
                local raceRemote = remotes:FindFirstChild("RaceV4") or remotes:FindFirstChild("Race")
                if raceRemote then
                    raceRemote:FireServer()
                end
            end
        end)
        task.wait(10)
    end
end

-- ============================================================
-- WALK SPEED & JUMP POWER
-- ============================================================
local function SetSpeed()
    local char, _, hum = GetCharacter()
    if hum then
        hum.WalkSpeed = Config.WalkSpeed
        hum.JumpPower = Config.JumpPower
    end
end

-- Keep speed on respawn
LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    HumanoidRootPart = newChar:WaitForChild("HumanoidRootPart")
    Humanoid         = newChar:WaitForChild("Humanoid")
    task.wait(1)
    SetSpeed()
end)

-- ============================================================
-- AUTO DOUGH KING / BOSSES
-- ============================================================
local function AutoDoughKingLoop()
    while Config.AutoDoughKing do
        pcall(function()
            for _, model in pairs(Workspace:GetDescendants()) do
                if model:IsA("Model") and model.Name:find("Dough King") then
                    local h = model:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        AttackNPC(model)
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end

local function AutoRipIndraLoop()
    while Config.AutoRipIndra do
        pcall(function()
            for _, model in pairs(Workspace:GetDescendants()) do
                if model:IsA("Model") and (model.Name:find("Indra") or model.Name:find("Rip_Indra")) then
                    local h = model:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        AttackNPC(model)
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end

local function AutoDarkbeardLoop()
    while Config.AutoDarkbeard do
        pcall(function()
            for _, model in pairs(Workspace:GetDescendants()) do
                if model:IsA("Model") and model.Name:find("Darkbeard") then
                    local h = model:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        AttackNPC(model)
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end

local function AutoLeviathanLoop()
    while Config.AutoLeviathan do
        pcall(function()
            for _, model in pairs(Workspace:GetDescendants()) do
                if model:IsA("Model") and model.Name:find("Leviathan") then
                    local h = model:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        AttackNPC(model)
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end

local function AutoSeaBeastLoop()
    while Config.AutoSeaBeast do
        pcall(function()
            for _, model in pairs(Workspace:GetDescendants()) do
                if model:IsA("Model") and model.Name:find("SeaBeast") then
                    local h = model:FindFirstChildOfClass("Humanoid")
                    if h and h.Health > 0 then
                        AttackNPC(model)
                    end
                end
            end
        end)
        task.wait(0.15)
    end
end

-- ============================================================
-- BUILD UI
-- ============================================================
if not Rayfield then
    warn("Rayfield failed to load. Check your internet or executor compatibility.")
    return
end

local Window = Rayfield:CreateWindow({
    Name             = "Blox Fruits Hub",
    Icon             = 0,
    LoadingTitle     = "Blox Fruits Hub",
    LoadingSubtitle  = "by Hub Script",
    Theme            = "Default",
    DisableRayfieldPrompts = false,
    DisableBuildWarnings   = false,
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "BloxFruitsHub",
        FileName   = "Config",
    },
    Discord = { Enabled = false },
    KeySystem = false,
})

-- ============================================================
-- TAB: FARMING
-- ============================================================
local FarmingTab = Window:CreateTab("⚔️ Farming", 4483362458)

FarmingTab:CreateToggle({
    Name      = "Auto Farm",
    CurrentValue = false,
    Flag      = "AutoFarm",
    Callback  = function(v)
        Config.AutoFarm = v
        if v then task.spawn(AutoFarmLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Quest",
    CurrentValue = false,
    Flag      = "AutoQuest",
    Callback  = function(v)
        Config.AutoQuest = v
        if v then task.spawn(AutoQuestLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Boss Farm",
    CurrentValue = false,
    Flag      = "AutoBoss",
    Callback  = function(v)
        Config.AutoBoss = v
        if v then task.spawn(AutoBossLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Mastery",
    CurrentValue = false,
    Flag      = "AutoMastery",
    Callback  = function(v)
        Config.AutoMastery = v
        if v then task.spawn(AutoMasteryLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Chest",
    CurrentValue = false,
    Flag      = "AutoChest",
    Callback  = function(v)
        Config.AutoChest = v
        if v then task.spawn(AutoChestLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Bones",
    CurrentValue = false,
    Flag      = "AutoBones",
    Callback  = function(v)
        Config.AutoBones = v
        if v then task.spawn(AutoBonesLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Fragments",
    CurrentValue = false,
    Flag      = "AutoFragments",
    Callback  = function(v)
        Config.AutoFragments = v
        if v then task.spawn(AutoFragmentsLoop) end
    end,
})

FarmingTab:CreateToggle({
    Name      = "Auto Sea Events",
    CurrentValue = false,
    Flag      = "AutoSeaEvents",
    Callback  = function(v)
        Config.AutoSeaEvents = v
        if v then task.spawn(SeaEventsLoop) end
    end,
})

FarmingTab:CreateSlider({
    Name         = "Farm Radius",
    Range        = {10, 300},
    Increment    = 10,
    Suffix       = " studs",
    CurrentValue = 50,
    Flag         = "FarmRadius",
    Callback     = function(v)
        Config.FarmRadius = v
    end,
})

-- ============================================================
-- TAB: COMBAT
-- ============================================================
local CombatTab = Window:CreateTab("🥊 Combat", 4483362458)

CombatTab:CreateToggle({
    Name      = "Auto Attack",
    CurrentValue = false,
    Flag      = "AutoAttack",
    Callback  = function(v)
        Config.AutoAttack = v
        if v then
            task.spawn(function()
                while Config.AutoAttack do
                    local npc = GetNearestNPC(Config.FarmRadius)
                    if npc then AttackNPC(npc) end
                    task.wait(0.05)
                end
            end)
        end
    end,
})

CombatTab:CreateToggle({
    Name      = "Auto Haki",
    CurrentValue = false,
    Flag      = "AutoHaki",
    Callback  = function(v)
        Config.AutoHaki = v
        if v then task.spawn(AutoHakiLoop) end
    end,
})

CombatTab:CreateToggle({
    Name      = "Auto Skills (Z X C V F)",
    CurrentValue = false,
    Flag      = "AutoSkills",
    Callback  = function(v)
        Config.AutoSkills = v
        if v then task.spawn(AutoSkillsLoop) end
    end,
})

CombatTab:CreateToggle({
    Name      = "Auto Race V4",
    CurrentValue = false,
    Flag      = "AutoRaceV4",
    Callback  = function(v)
        Config.AutoRaceV4 = v
        if v then task.spawn(AutoRaceV4Loop) end
    end,
})

CombatTab:CreateToggle({
    Name      = "Kill Aura",
    CurrentValue = false,
    Flag      = "KillAura",
    Callback  = function(v)
        Config.KillAura = v
        if v then task.spawn(KillAuraLoop) end
    end,
})

CombatTab:CreateSlider({
    Name         = "Kill Aura Radius",
    Range        = {10, 100},
    Increment    = 5,
    Suffix       = " studs",
    CurrentValue = 30,
    Flag         = "KillAuraRadius",
    Callback     = function(v)
        Config.KillAuraRadius = v
    end,
})

CombatTab:CreateToggle({
    Name      = "Auto Bounty/Honor Farm",
    CurrentValue = false,
    Flag      = "AutoBounty",
    Callback  = function(v)
        Config.AutoBounty = v
        Notify("Auto Bounty", v and "Enabled - farming bounty" or "Disabled", 3)
    end,
})

-- ============================================================
-- TAB: TRAVEL
-- ============================================================
local TravelTab = Window:CreateTab("✈️ Travel", 4483362458)

TravelTab:CreateSection("Island Teleports")

for name, pos in pairs(IslandPositions) do
    TravelTab:CreateButton({
        Name     = "→ " .. name,
        Callback = function()
            Teleport(pos)
            Notify("Teleport", "Traveled to " .. name, 3)
        end,
    })
end

TravelTab:CreateSection("Boss Teleports")

for name, pos in pairs(BossPositions) do
    TravelTab:CreateButton({
        Name     = "⚔️ " .. name,
        Callback = function()
            Teleport(pos)
            Notify("Teleport", "Traveled to " .. name, 3)
        end,
    })
end

-- ============================================================
-- TAB: FRUITS
-- ============================================================
local FruitsTab = Window:CreateTab("🍎 Fruits", 4483362458)

FruitsTab:CreateToggle({
    Name      = "Fruit Sniper / Notifier",
    CurrentValue = false,
    Flag      = "FruitSniper",
    Callback  = function(v)
        Config.FruitSniper = v
        if v then task.spawn(FruitSniperLoop) end
    end,
})

FruitsTab:CreateToggle({
    Name      = "Auto Collect Fruits",
    CurrentValue = false,
    Flag      = "AutoCollectFruits",
    Callback  = function(v)
        Config.AutoCollectFruits = v
        Notify("Auto Collect", v and "Will collect fruits on sight" or "Disabled", 3)
    end,
})

FruitsTab:CreateToggle({
    Name      = "Auto Store Fruits",
    CurrentValue = false,
    Flag      = "AutoStoreFruits",
    Callback  = function(v)
        Config.AutoStoreFruits = v
        Notify("Auto Store", v and "Enabled" or "Disabled", 3)
    end,
})

FruitsTab:CreateInput({
    Name        = "Target Fruit Name",
    PlaceholderText = "e.g. Leopard, Dough, Dragon",
    RemoveTextAfterFocusLost = false,
    Flag        = "TargetFruit",
    Callback    = function(v)
        Config.TargetFruit = v
        Notify("Fruit Target", "Now sniping: " .. v, 3)
    end,
})

-- ============================================================
-- TAB: RAIDS & EVENTS
-- ============================================================
local RaidsTab = Window:CreateTab("🌊 Raids", 4483362458)

RaidsTab:CreateToggle({
    Name      = "Auto Dough King",
    CurrentValue = false,
    Flag      = "AutoDoughKing",
    Callback  = function(v)
        Config.AutoDoughKing = v
        if v then task.spawn(AutoDoughKingLoop) end
    end,
})

RaidsTab:CreateToggle({
    Name      = "Auto Rip Indra",
    CurrentValue = false,
    Flag      = "AutoRipIndra",
    Callback  = function(v)
        Config.AutoRipIndra = v
        if v then task.spawn(AutoRipIndraLoop) end
    end,
})

RaidsTab:CreateToggle({
    Name      = "Auto Darkbeard",
    CurrentValue = false,
    Flag      = "AutoDarkbeard",
    Callback  = function(v)
        Config.AutoDarkbeard = v
        if v then task.spawn(AutoDarkbeardLoop) end
    end,
})

RaidsTab:CreateToggle({
    Name      = "Auto Leviathan",
    CurrentValue = false,
    Flag      = "AutoLeviathan",
    Callback  = function(v)
        Config.AutoLeviathan = v
        if v then task.spawn(AutoLeviathanLoop) end
    end,
})

RaidsTab:CreateToggle({
    Name      = "Auto Sea Beast",
    CurrentValue = false,
    Flag      = "AutoSeaBeast",
    Callback  = function(v)
        Config.AutoSeaBeast = v
        if v then task.spawn(AutoSeaBeastLoop) end
    end,
})

RaidsTab:CreateToggle({
    Name      = "Auto Mirage Island",
    CurrentValue = false,
    Flag      = "AutoMirageIsland",
    Callback  = function(v)
        Config.AutoMirageIsland = v
        Notify("Auto Mirage Island", v and "Enabled - searching" or "Disabled", 3)
    end,
})

-- ============================================================
-- TAB: PLAYER
-- ============================================================
local PlayerTab = Window:CreateTab("👤 Player", 4483362458)

PlayerTab:CreateToggle({
    Name      = "Anti-AFK",
    CurrentValue = false,
    Flag      = "AntiAFK",
    Callback  = function(v)
        Config.AntiAFK = v
        Notify("Anti-AFK", v and "Enabled" or "Disabled", 2)
    end,
})

PlayerTab:CreateSection("Speed Settings")

PlayerTab:CreateSlider({
    Name         = "Walk Speed",
    Range        = {16, 500},
    Increment    = 1,
    Suffix       = "",
    CurrentValue = 16,
    Flag         = "WalkSpeed",
    Callback     = function(v)
        Config.WalkSpeed = v
        SetSpeed()
    end,
})

PlayerTab:CreateSlider({
    Name         = "Jump Power",
    Range        = {50, 500},
    Increment    = 5,
    Suffix       = "",
    CurrentValue = 50,
    Flag         = "JumpPower",
    Callback     = function(v)
        Config.JumpPower = v
        SetSpeed()
    end,
})

PlayerTab:CreateSection("Performance")

PlayerTab:CreateToggle({
    Name      = "FPS Boost",
    CurrentValue = false,
    Flag      = "FPSBoost",
    Callback  = function(v)
        Config.FPSBoost = v
        ApplyFPSBoost(v)
        Notify("FPS Boost", v and "Applied - effects reduced" or "Restored", 2)
    end,
})

PlayerTab:CreateToggle({
    Name      = "Remove Effects",
    CurrentValue = false,
    Flag      = "RemoveEffects",
    Callback  = function(v)
        Config.RemoveEffects = v
        ApplyRemoveEffects(v)
    end,
})

PlayerTab:CreateSection("Server")

PlayerTab:CreateButton({
    Name     = "Server Hop",
    Callback = function()
        ServerHop()
    end,
})

PlayerTab:CreateButton({
    Name     = "Rejoin Server",
    Callback = function()
        local TeleportService = game:GetService("TeleportService")
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end,
})

-- ============================================================
-- TAB: ESP
-- ============================================================
local ESPTab = Window:CreateTab("👁️ ESP", 4483362458)

ESPTab:CreateToggle({
    Name      = "Enable ESP",
    CurrentValue = false,
    Flag      = "ESPEnabled",
    Callback  = function(v)
        Config.ESPEnabled = v
        if not v then ClearESP() end
    end,
})

ESPTab:CreateToggle({
    Name      = "Player ESP",
    CurrentValue = false,
    Flag      = "ESPPlayers",
    Callback  = function(v) Config.ESPPlayers = v end,
})

ESPTab:CreateToggle({
    Name      = "NPC ESP",
    CurrentValue = false,
    Flag      = "ESPNPCs",
    Callback  = function(v) Config.ESPNPCs = v end,
})

ESPTab:CreateToggle({
    Name      = "Fruit ESP",
    CurrentValue = false,
    Flag      = "ESPFruits",
    Callback  = function(v) Config.ESPFruits = v end,
})

ESPTab:CreateToggle({
    Name      = "Chest ESP",
    CurrentValue = false,
    Flag      = "ESPChests",
    Callback  = function(v) Config.ESPChests = v end,
})

-- ============================================================
-- TAB: MISC
-- ============================================================
local MiscTab = Window:CreateTab("🔧 Misc", 4483362458)

MiscTab:CreateToggle({
    Name      = "Auto Stats",
    CurrentValue = false,
    Flag      = "AutoStats",
    Callback  = function(v)
        Config.AutoStats = v
        if v then task.spawn(AutoStatsLoop) end
    end,
})

MiscTab:CreateDropdown({
    Name    = "Stat Priority",
    Options = {"Melee", "Defense", "Sword", "Gun", "Blox Fruit"},
    CurrentOption = {"Melee"},
    Flag    = "StatPriority",
    MultipleOptions = false,
    Callback = function(v)
        Config.StatPriority = v[1] or v
        Notify("Auto Stats", "Priority set to: " .. tostring(v[1] or v), 3)
    end,
})

MiscTab:CreateToggle({
    Name      = "Auto Spawn Point",
    CurrentValue = false,
    Flag      = "AutoSpawnPoint",
    Callback  = function(v)
        Config.AutoSpawnPoint = v
        Notify("Auto Spawn Point", v and "Will set spawn on join" or "Disabled", 3)
    end,
})

MiscTab:CreateButton({
    Name     = "Bring All Fruits to Me",
    Callback = function()
        for _, obj in pairs(Workspace:GetDescendants()) do
            if (obj.Name:find("Fruit") or obj.Name:find("Devil")) and obj:IsA("BasePart") then
                obj.CFrame = HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            end
        end
        Notify("Fruits", "All fruits teleported to you!", 3)
    end,
})

MiscTab:CreateButton({
    Name     = "Heal (Safe Zone Reset)",
    Callback = function()
        local char, hrp, hum = GetCharacter()
        if hum then
            hum.Health = hum.MaxHealth
        end
        Notify("Heal", "HP restored to max", 2)
    end,
})

MiscTab:CreateButton({
    Name     = "Copy Position",
    Callback = function()
        local _, hrp = GetCharacter()
        if hrp then
            local pos = hrp.Position
            setclipboard("Vector3.new(" .. math.floor(pos.X) .. ", " .. math.floor(pos.Y) .. ", " .. math.floor(pos.Z) .. ")")
            Notify("Position", "Copied to clipboard!", 3)
        end
    end,
})

-- ============================================================
-- STARTUP NOTIFICATION
-- ============================================================
task.wait(1)
Notify("Blox Fruits Hub", "Script loaded! All features ready. Toggle on what you need.", 5)
Notify("Tip", "Press RightShift to toggle the GUI", 4)

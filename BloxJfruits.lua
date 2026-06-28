-- ============================================
-- DELTAKINGS v5.1 – Без ключа
-- ============================================

-- === ПОДКЛЮЧЕНИЕ СЕРВИСОВ ===
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- === ОПРЕДЕЛЕНИЕ МИРА ===
local World1 = false
local World2 = false
local World3 = false
if game.PlaceId == 2753915549 then
    World1 = true
elseif game.PlaceId == 4442272183 then
    World2 = true
elseif game.PlaceId == 7449423635 then
    World3 = true
end

-- === ОБНАРУЖЕНИЕ ЭКЗЕКЬЮТОРА ===
local Executor = {
    Name = "Unknown",
    IsSyn = false,
    IsKrnl = false,
    IsDelta = false
}
pcall(function()
    local name = getexecutorname and getexecutorname() or ""
    if name:find("Synapse") or name:find("Syn") then Executor.IsSyn = true Executor.Name = "Synapse" end
    if name:find("Krnl") then Executor.IsKrnl = true Executor.Name = "KRNL" end
    if name:find("Delta") then Executor.IsDelta = true Executor.Name = "Delta" end
    if syn and syn.request then Executor.IsSyn = true Executor.Name = "Synapse" end
end)

-- === АНТИБАН ===
local AntiBan = {
    Enabled = true,
    RandomDelay = function() return math.random(30, 80) / 1000 end,
    SafeTeleport = function(position)
        if not AntiBan.Enabled then return end
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local steps = math.random(4, 6)
        local startPos = hrp.Position
        for i = 1, steps do
            local t = i / steps
            local newPos = startPos + (position - startPos) * t
            hrp.CFrame = CFrame.new(newPos)
            task.wait(AntiBan.RandomDelay() + 0.04)
        end
        hrp.CFrame = CFrame.new(position)
    end
}

-- === ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ ===
local function FindNPCs(radius, includeBosses)
    local targets = {}
    local playerChar = LocalPlayer.Character
    if not playerChar then return targets end
    local head = playerChar:FindFirstChild("Head")
    if not head then return targets end
    local origin = head.Position
    local function scan(container)
        for _, obj in pairs(container:GetChildren()) do
            if obj:IsA("Model") then
                local humanoid = obj:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 and obj.Name ~= LocalPlayer.Name then
                    local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
                    if root then
                        local dist = (root.Position - origin).Magnitude
                        if dist < radius then
                            local isBoss = false
                            if humanoid.MaxHealth > 1000 or obj.Name:match("Boss") or obj.Name:match("Raid") then
                                isBoss = true
                            end
                            if includeBosses or not isBoss then
                                table.insert(targets, {model = obj, root = root, dist = dist, isBoss = isBoss})
                            end
                        end
                    end
                end
            end
            scan(obj)
        end
    end
    scan(workspace)
    table.sort(targets, function(a, b) return a.dist < b.dist end)
    return targets
end

local function FindNPCsByName(name, radius)
    local targets = {}
    local playerChar = LocalPlayer.Character
    if not playerChar then return targets end
    local head = playerChar:FindFirstChild("Head")
    if not head then return targets end
    local origin = head.Position
    local function scan(container)
        for _, obj in pairs(container:GetChildren()) do
            if obj:IsA("Model") then
                local humanoid = obj:FindFirstChildOfClass("Humanoid")
                if humanoid and humanoid.Health > 0 and obj.Name ~= LocalPlayer.Name then
                    local root = obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChild("Torso")
                    if root and obj.Name:find(name) then
                        local dist = (root.Position - origin).Magnitude
                        if dist < radius then
                            table.insert(targets, {model = obj, root = root, dist = dist})
                        end
                    end
                end
            end
            scan(obj)
        end
    end
    scan(workspace)
    table.sort(targets, function(a, b) return a.dist < b.dist end)
    return targets
end

local function FindFruits(radius)
    local fruits = {}
    local playerChar = LocalPlayer.Character
    if not playerChar then return fruits end
    local origin = playerChar:FindFirstChild("Head") and playerChar.Head.Position or Vector3.new(0,0,0)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
            local name = obj.Name:lower()
            if name:match("fruit") or name:match("фрукт") then
                local handle = obj.Handle
                local dist = (handle.Position - origin).Magnitude
                if dist < radius then
                    table.insert(fruits, {tool = obj, handle = handle, dist = dist})
                end
            end
        end
    end
    table.sort(fruits, function(a, b) return a.dist < b.dist end)
    return fruits
end

local function FindChests(radius)
    local chests = {}
    local playerChar = LocalPlayer.Character
    if not playerChar then return chests end
    local origin = playerChar:FindFirstChild("Head") and playerChar.Head.Position or Vector3.new(0,0,0)
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChild("Handle") then
            local name = obj.Name:lower()
            if name:match("chest") or name:match("treasure") or name:match("box") or name:match("сундук") then
                local handle = obj.Handle
                local dist = (handle.Position - origin).Magnitude
                if dist < radius then
                    table.insert(chests, {model = obj, handle = handle, dist = dist})
                end
            end
        end
    end
    table.sort(chests, function(a, b) return a.dist < b.dist end)
    return chests
end

-- === СИСТЕМА КВЕСТОВ ===
local function CheckQuest()
    local MyLevel = LocalPlayer.Data and LocalPlayer.Data.Level and LocalPlayer.Data.Level.Value or 1
    local Mon, LevelQuest, NameQuest, NameMon, CFrameQuest = nil, nil, nil, nil, nil
    local entrance = nil

    if World1 then
        if MyLevel >= 1 and MyLevel <= 9 then
            Mon = "Bandit [Lv. 5]"
            LevelQuest = 1
            NameQuest = "BanditQuest1"
            NameMon = "Bandit"
            CFrameQuest = CFrame.new(1059.37195, 15.4495068, 1550.4231, 0.939700544, -0, -0.341998369, 0, 1, -0, 0.341998369, 0, 0.939700544)
        elseif MyLevel >= 10 and MyLevel <= 14 then
            Mon = "Monkey [Lv. 14]"
            LevelQuest = 1
            NameQuest = "JungleQuest"
            NameMon = "Monkey"
            CFrameQuest = CFrame.new(-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, -0, -1, 0, 0)
        elseif MyLevel >= 15 and MyLevel <= 29 then
            Mon = "Gorilla [Lv. 20]"
            LevelQuest = 2
            NameQuest = "JungleQuest"
            NameMon = "Gorilla"
            CFrameQuest = CFrame.new(-1598.08911, 35.5501175, 153.377838, 0, 0, 1, 0, 1, -0, -1, 0, 0)
        elseif MyLevel >= 30 and MyLevel <= 39 then
            Mon = "Pirate [Lv. 35]"
            LevelQuest = 1
            NameQuest = "BuggyQuest1"
            NameMon = "Pirate"
            CFrameQuest = CFrame.new(-1141.07483, 4.10001802, 3831.5498, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627)
        elseif MyLevel >= 40 and MyLevel <= 59 then
            Mon = "Brute [Lv. 45]"
            LevelQuest = 2
            NameQuest = "BuggyQuest1"
            NameMon = "Brute"
            CFrameQuest = CFrame.new(-1141.07483, 4.10001802, 3831.5498, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627)
        elseif MyLevel >= 60 and MyLevel <= 74 then
            Mon = "Desert Bandit [Lv. 60]"
            LevelQuest = 1
            NameQuest = "DesertQuest"
            NameMon = "Desert Bandit"
            CFrameQuest = CFrame.new(894.488647, 5.14000702, 4392.43359, 0.819155693, -0, -0.573571265, 0, 1, -0, 0.573571265, 0, 0.819155693)
        elseif MyLevel >= 75 and MyLevel <= 89 then
            Mon = "Desert Officer [Lv. 70]"
            LevelQuest = 2
            NameQuest = "DesertQuest"
            NameMon = "Desert Officer"
            CFrameQuest = CFrame.new(894.488647, 5.14000702, 4392.43359, 0.819155693, -0, -0.573571265, 0, 1, -0, 0.573571265, 0, 0.819155693)
        elseif MyLevel >= 90 and MyLevel <= 99 then
            Mon = "Snow Bandit [Lv. 90]"
            LevelQuest = 1
            NameQuest = "SnowQuest"
            NameMon = "Snow Bandit"
            CFrameQuest = CFrame.new(1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685)
        elseif MyLevel >= 100 and MyLevel <= 119 then
            Mon = "Snowman [Lv. 100]"
            LevelQuest = 2
            NameQuest = "SnowQuest"
            NameMon = "Snowman"
            CFrameQuest = CFrame.new(1389.74451, 88.1519318, -1298.90796, -0.342042685, 0, 0.939684391, 0, 1, 0, -0.939684391, 0, -0.342042685)
        elseif MyLevel >= 120 and MyLevel <= 149 then
            Mon = "Chief Petty Officer [Lv. 120]"
            LevelQuest = 1
            NameQuest = "MarineQuest2"
            NameMon = "Chief Petty Officer"
            CFrameQuest = CFrame.new(-5039.58643, 27.3500385, 4324.68018, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 150 and MyLevel <= 174 then
            Mon = "Sky Bandit [Lv. 150]"
            LevelQuest = 1
            NameQuest = "SkyQuest"
            NameMon = "Sky Bandit"
            CFrameQuest = CFrame.new(-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
        elseif MyLevel >= 175 and MyLevel <= 189 then
            Mon = "Dark Master [Lv. 175]"
            LevelQuest = 2
            NameQuest = "SkyQuest"
            NameMon = "Dark Master"
            CFrameQuest = CFrame.new(-4839.53027, 716.368591, -2619.44165, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
        elseif MyLevel >= 190 and MyLevel <= 209 then
            Mon = "Prisoner [Lv. 190]"
            LevelQuest = 1
            NameQuest = "PrisonerQuest"
            NameMon = "Prisoner"
            CFrameQuest = CFrame.new(5308.93115, 1.65517521, 475.120514, -0.0894274712, -5.00292918e-09, -0.995993316, 1.60817859e-09, 1, -5.16744869e-09, 0.995993316, -2.06384709e-09, -0.0894274712)
        elseif MyLevel >= 210 and MyLevel <= 249 then
            Mon = "Dangerous Prisoner [Lv. 210]"
            LevelQuest = 2
            NameQuest = "PrisonerQuest"
            NameMon = "Dangerous Prisoner"
            CFrameQuest = CFrame.new(5308.93115, 1.65517521, 475.120514, -0.0894274712, -5.00292918e-09, -0.995993316, 1.60817859e-09, 1, -5.16744869e-09, 0.995993316, -2.06384709e-09, -0.0894274712)
        elseif MyLevel >= 250 and MyLevel <= 274 then
            Mon = "Toga Warrior [Lv. 250]"
            LevelQuest = 1
            NameQuest = "ColosseumQuest"
            NameMon = "Toga Warrior"
            CFrameQuest = CFrame.new(-1580.04663, 6.35000277, -2986.47534, -0.515037298, 0, -0.857167721, 0, 1, 0, 0.857167721, 0, -0.515037298)
        elseif MyLevel >= 275 and MyLevel <= 299 then
            Mon = "Gladiator [Lv. 275]"
            LevelQuest = 2
            NameQuest = "ColosseumQuest"
            NameMon = "Gladiator"
            CFrameQuest = CFrame.new(-1580.04663, 6.35000277, -2986.47534, -0.515037298, 0, -0.857167721, 0, 1, 0, 0.857167721, 0, -0.515037298)
        elseif MyLevel >= 300 and MyLevel <= 324 then
            Mon = "Military Soldier [Lv. 300]"
            LevelQuest = 1
            NameQuest = "MagmaQuest"
            NameMon = "Military Soldier"
            CFrameQuest = CFrame.new(-5313.37012, 10.9500084, 8515.29395, -0.499959469, 0, 0.866048813, 0, 1, 0, -0.866048813, 0, -0.499959469)
        elseif MyLevel >= 325 and MyLevel <= 374 then
            Mon = "Military Spy [Lv. 325]"
            LevelQuest = 2
            NameQuest = "MagmaQuest"
            NameMon = "Military Spy"
            CFrameQuest = CFrame.new(-5313.37012, 10.9500084, 8515.29395, -0.499959469, 0, 0.866048813, 0, 1, 0, -0.866048813, 0, -0.499959469)
        elseif MyLevel >= 375 and MyLevel <= 399 then
            Mon = "Fishman Warrior [Lv. 375]"
            LevelQuest = 1
            NameQuest = "FishmanQuest"
            NameMon = "Fishman Warrior"
            CFrameQuest = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734)
            entrance = Vector3.new(61163.8515625, 11.6796875, 1819.7841796875)
        elseif MyLevel >= 400 and MyLevel <= 449 then
            Mon = "Fishman Commando [Lv. 400]"
            LevelQuest = 2
            NameQuest = "FishmanQuest"
            NameMon = "Fishman Commando"
            CFrameQuest = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734)
            entrance = Vector3.new(61163.8515625, 11.6796875, 1819.7841796875)
        elseif MyLevel >= 450 and MyLevel <= 474 then
            Mon = "God's Guard [Lv. 450]"
            LevelQuest = 1
            NameQuest = "SkyExp1Quest"
            NameMon = "God's Guard"
            CFrameQuest = CFrame.new(-4721.88867, 843.874695, -1949.96643, 0.996191859, -0, -0.0871884301, 0, 1, -0, 0.0871884301, 0, 0.996191859)
            entrance = Vector3.new(-4607.82275, 872.54248, -1667.55688)
        elseif MyLevel >= 475 and MyLevel <= 524 then
            Mon = "Shanda [Lv. 475]"
            LevelQuest = 2
            NameQuest = "SkyExp1Quest"
            NameMon = "Shanda"
            CFrameQuest = CFrame.new(-7859.09814, 5544.19043, -381.476196, -0.422592998, 0, 0.906319618, 0, 1, 0, -0.906319618, 0, -0.422592998)
            entrance = Vector3.new(-7894.6176757813, 5547.1416015625, -380.29119873047)
        elseif MyLevel >= 525 and MyLevel <= 549 then
            Mon = "Royal Squad [Lv. 525]"
            LevelQuest = 1
            NameQuest = "SkyExp2Quest"
            NameMon = "Royal Squad"
            CFrameQuest = CFrame.new(-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 550 and MyLevel <= 624 then
            Mon = "Royal Soldier [Lv. 550]"
            LevelQuest = 2
            NameQuest = "SkyExp2Quest"
            NameMon = "Royal Soldier"
            CFrameQuest = CFrame.new(-7906.81592, 5634.6626, -1411.99194, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 625 and MyLevel <= 649 then
            Mon = "Galley Pirate [Lv. 625]"
            LevelQuest = 1
            NameQuest = "FountainQuest"
            NameMon = "Galley Pirate"
            CFrameQuest = CFrame.new(5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381)
        elseif MyLevel >= 650 then
            Mon = "Galley Captain [Lv. 650]"
            LevelQuest = 2
            NameQuest = "FountainQuest"
            NameMon = "Galley Captain"
            CFrameQuest = CFrame.new(5259.81982, 37.3500175, 4050.0293, 0.087131381, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, 0.087131381)
        end
    elseif World2 then
        if MyLevel >= 700 and MyLevel <= 724 then
            Mon = "Raider [Lv. 700]"
            LevelQuest = 1
            NameQuest = "Area1Quest"
            NameMon = "Raider"
            CFrameQuest = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985)
        elseif MyLevel >= 725 and MyLevel <= 774 then
            Mon = "Mercenary [Lv. 725]"
            LevelQuest = 2
            NameQuest = "Area1Quest"
            NameMon = "Mercenary"
            CFrameQuest = CFrame.new(-429.543518, 71.7699966, 1836.18188, -0.22495985, 0, -0.974368095, 0, 1, 0, 0.974368095, 0, -0.22495985)
        elseif MyLevel >= 775 and MyLevel <= 799 then
            Mon = "Swan Pirate [Lv. 775]"
            LevelQuest = 1
            NameQuest = "Area2Quest"
            NameMon = "Swan Pirate"
            CFrameQuest = CFrame.new(638.43811, 71.769989, 918.282898, 0.139203906, 0, 0.99026376, 0, 1, 0, -0.99026376, 0, 0.139203906)
        elseif MyLevel >= 800 and MyLevel <= 874 then
            Mon = "Factory Staff [Lv. 800]"
            LevelQuest = 2
            NameQuest = "Area2Quest"
            NameMon = "Factory Staff"
            CFrameQuest = CFrame.new(632.698608, 73.1055908, 918.666321, -0.0319722369, 8.96074881e-10, -0.999488771, 1.36326533e-10, 1, 8.92172336e-10, 0.999488771, -1.07732087e-10, -0.0319722369)
        elseif MyLevel >= 875 and MyLevel <= 899 then
            Mon = "Marine Lieutenant [Lv. 875]"
            LevelQuest = 1
            NameQuest = "MarineQuest3"
            NameMon = "Marine Lieutenant"
            CFrameQuest = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
        elseif MyLevel >= 900 and MyLevel <= 949 then
            Mon = "Marine Captain [Lv. 900]"
            LevelQuest = 2
            NameQuest = "MarineQuest3"
            NameMon = "Marine Captain"
            CFrameQuest = CFrame.new(-2440.79639, 71.7140732, -3216.06812, 0.866007268, 0, 0.500031412, 0, 1, 0, -0.500031412, 0, 0.866007268)
        elseif MyLevel >= 950 and MyLevel <= 974 then
            Mon = "Zombie [Lv. 950]"
            LevelQuest = 1
            NameQuest = "ZombieQuest"
            NameMon = "Zombie"
            CFrameQuest = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146)
        elseif MyLevel >= 975 and MyLevel <= 999 then
            Mon = "Vampire [Lv. 975]"
            LevelQuest = 2
            NameQuest = "ZombieQuest"
            NameMon = "Vampire"
            CFrameQuest = CFrame.new(-5497.06152, 47.5923004, -795.237061, -0.29242146, 0, -0.95628953, 0, 1, 0, 0.95628953, 0, -0.29242146)
        elseif MyLevel >= 1000 and MyLevel <= 1049 then
            Mon = "Snow Trooper [Lv. 1000]"
            LevelQuest = 1
            NameQuest = "SnowMountainQuest"
            NameMon = "Snow Trooper"
            CFrameQuest = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106)
        elseif MyLevel >= 1050 and MyLevel <= 1099 then
            Mon = "Winter Warrior [Lv. 1050]"
            LevelQuest = 2
            NameQuest = "SnowMountainQuest"
            NameMon = "Winter Warrior"
            CFrameQuest = CFrame.new(609.858826, 400.119904, -5372.25928, -0.374604106, 0, 0.92718488, 0, 1, 0, -0.92718488, 0, -0.374604106)
        elseif MyLevel >= 1100 and MyLevel <= 1124 then
            Mon = "Lab Subordinate [Lv. 1100]"
            LevelQuest = 1
            NameQuest = "IceSideQuest"
            NameMon = "Lab Subordinate"
            CFrameQuest = CFrame.new(-6064.06885, 15.2422857, -4902.97852, 0.453972578, -0, -0.891015649, 0, 1, -0, 0.891015649, 0, 0.453972578)
        elseif MyLevel >= 1125 and MyLevel <= 1174 then
            Mon = "Horned Warrior [Lv. 1125]"
            LevelQuest = 2
            NameQuest = "IceSideQuest"
            NameMon = "Horned Warrior"
            CFrameQuest = CFrame.new(-6064.06885, 15.2422857, -4902.97852, 0.453972578, -0, -0.891015649, 0, 1, -0, 0.891015649, 0, 0.453972578)
        elseif MyLevel >= 1175 and MyLevel <= 1199 then
            Mon = "Magma Ninja [Lv. 1175]"
            LevelQuest = 1
            NameQuest = "FireSideQuest"
            NameMon = "Magma Ninja"
            CFrameQuest = CFrame.new(-5428.03174, 15.0622921, -5299.43457, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
        elseif MyLevel >= 1200 and MyLevel <= 1249 then
            Mon = "Lava Pirate [Lv. 1200]"
            LevelQuest = 2
            NameQuest = "FireSideQuest"
            NameMon = "Lava Pirate"
            CFrameQuest = CFrame.new(-5428.03174, 15.0622921, -5299.43457, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
        elseif MyLevel >= 1250 and MyLevel <= 1274 then
            Mon = "Ship Deckhand [Lv. 1250]"
            LevelQuest = 1
            NameQuest = "ShipQuest1"
            NameMon = "Ship Deckhand"
            CFrameQuest = CFrame.new(1037.80127, 125.092171, 32911.6016)
            entrance = Vector3.new(923.21252441406, 126.9760055542, 32852.83203125)
        elseif MyLevel >= 1275 and MyLevel <= 1299 then
            Mon = "Ship Engineer [Lv. 1275]"
            LevelQuest = 2
            NameQuest = "ShipQuest1"
            NameMon = "Ship Engineer"
            CFrameQuest = CFrame.new(1037.80127, 125.092171, 32911.6016)
            entrance = Vector3.new(923.21252441406, 126.9760055542, 32852.83203125)
        elseif MyLevel >= 1300 and MyLevel <= 1324 then
            Mon = "Ship Steward [Lv. 1300]"
            LevelQuest = 1
            NameQuest = "ShipQuest2"
            NameMon = "Ship Steward"
            CFrameQuest = CFrame.new(968.80957, 125.092171, 33244.125)
            entrance = Vector3.new(923.21252441406, 126.9760055542, 32852.83203125)
        elseif MyLevel >= 1325 and MyLevel <= 1349 then
            Mon = "Ship Officer [Lv. 1325]"
            LevelQuest = 2
            NameQuest = "ShipQuest2"
            NameMon = "Ship Officer"
            CFrameQuest = CFrame.new(968.80957, 125.092171, 33244.125)
            entrance = Vector3.new(923.21252441406, 126.9760055542, 32852.83203125)
        elseif MyLevel >= 1350 and MyLevel <= 1374 then
            Mon = "Arctic Warrior [Lv. 1350]"
            LevelQuest = 1
            NameQuest = "FrostQuest"
            NameMon = "Arctic Warrior"
            CFrameQuest = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909)
            entrance = Vector3.new(-6508.5581054688, 5000.034996032715, -132.83953857422)
        elseif MyLevel >= 1375 and MyLevel <= 1424 then
            Mon = "Snow Lurker [Lv. 1375]"
            LevelQuest = 2
            NameQuest = "FrostQuest"
            NameMon = "Snow Lurker"
            CFrameQuest = CFrame.new(5667.6582, 26.7997818, -6486.08984, -0.933587909, 0, -0.358349502, 0, 1, 0, 0.358349502, 0, -0.933587909)
        elseif MyLevel >= 1425 and MyLevel <= 1449 then
            Mon = "Sea Soldier [Lv. 1425]"
            LevelQuest = 1
            NameQuest = "ForgottenQuest"
            NameMon = "Sea Soldier"
            CFrameQuest = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376)
        elseif MyLevel >= 1450 then
            Mon = "Water Fighter [Lv. 1450]"
            LevelQuest = 2
            NameQuest = "ForgottenQuest"
            NameMon = "Water Fighter"
            CFrameQuest = CFrame.new(-3054.44458, 235.544281, -10142.8193, 0.990270376, -0, -0.13915664, 0, 1, -0, 0.13915664, 0, 0.990270376)
        end
    elseif World3 then
        if MyLevel >= 1500 and MyLevel <= 1524 then
            Mon = "Pirate Millionaire [Lv. 1500]"
            LevelQuest = 1
            NameQuest = "PiratePortQuest"
            NameMon = "Pirate Millionaire"
            CFrameQuest = CFrame.new(-290.074677, 42.9034653, 5581.58984, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627)
        elseif MyLevel >= 1525 and MyLevel <= 1574 then
            Mon = "Pistol Billionaire [Lv. 1525]"
            LevelQuest = 2
            NameQuest = "PiratePortQuest"
            NameMon = "Pistol Billionaire"
            CFrameQuest = CFrame.new(-290.074677, 42.9034653, 5581.58984, 0.965929627, -0, -0.258804798, 0, 1, -0, 0.258804798, 0, 0.965929627)
        elseif MyLevel >= 1575 and MyLevel <= 1599 then
            Mon = "Dragon Crew Warrior [Lv. 1575]"
            LevelQuest = 1
            NameQuest = "AmazonQuest"
            NameMon = "Dragon Crew Warrior"
            CFrameQuest = CFrame.new(5832.83594, 51.6806107, -1101.51563, 0.898790359, -0, -0.438378751, 0, 1, -0, 0.438378751, 0, 0.898790359)
        elseif MyLevel >= 1600 and MyLevel <= 1624 then
            Mon = "Dragon Crew Archer [Lv. 1600]"
            LevelQuest = 2
            NameQuest = "AmazonQuest"
            NameMon = "Dragon Crew Archer"
            CFrameQuest = CFrame.new(5833.1147460938, 51.60498046875, -1103.0693359375)
        elseif MyLevel >= 1625 and MyLevel <= 1649 then
            Mon = "Female Islander [Lv. 1625]"
            LevelQuest = 1
            NameQuest = "AmazonQuest2"
            NameMon = "Female Islander"
            CFrameQuest = CFrame.new(5446.8793945313, 601.62945556641, 749.45672607422)
        elseif MyLevel >= 1650 and MyLevel <= 1699 then
            Mon = "Giant Islander [Lv. 1650]"
            LevelQuest = 2
            NameQuest = "AmazonQuest2"
            NameMon = "Giant Islander"
            CFrameQuest = CFrame.new(5446.8793945313, 601.62945556641, 749.45672607422)
        elseif MyLevel >= 1700 and MyLevel <= 1724 then
            Mon = "Marine Commodore [Lv. 1700]"
            LevelQuest = 1
            NameQuest = "MarineTreeIsland"
            NameMon = "Marine Commodore"
            CFrameQuest = CFrame.new(2180.54126, 27.8156815, -6741.5498, -0.965929747, 0, 0.258804798, 0, 1, 0, -0.258804798, 0, -0.965929747)
        elseif MyLevel >= 1725 and MyLevel <= 1774 then
            Mon = "Marine Rear Admiral [Lv. 1725]"
            LevelQuest = 2
            NameQuest = "MarineTreeIsland"
            NameMon = "Marine Rear Admiral"
            CFrameQuest = CFrame.new(2179.98828125, 28.731239318848, -6740.0551757813)
        elseif MyLevel >= 1775 and MyLevel <= 1799 then
            Mon = "Fishman Raider [Lv. 1775]"
            LevelQuest = 1
            NameQuest = "DeepForestIsland3"
            NameMon = "Fishman Raider"
            CFrameQuest = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
        elseif MyLevel >= 1800 and MyLevel <= 1824 then
            Mon = "Fishman Captain [Lv. 1800]"
            LevelQuest = 2
            NameQuest = "DeepForestIsland3"
            NameMon = "Fishman Captain"
            CFrameQuest = CFrame.new(-10581.6563, 330.872955, -8761.18652, -0.882952213, 0, 0.469463557, 0, 1, 0, -0.469463557, 0, -0.882952213)
        elseif MyLevel >= 1825 and MyLevel <= 1849 then
            Mon = "Forest Pirate [Lv. 1825]"
            LevelQuest = 1
            NameQuest = "DeepForestIsland"
            NameMon = "Forest Pirate"
            CFrameQuest = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247)
        elseif MyLevel >= 1850 and MyLevel <= 1899 then
            Mon = "Mythological Pirate [Lv. 1850]"
            LevelQuest = 2
            NameQuest = "DeepForestIsland"
            NameMon = "Mythological Pirate"
            CFrameQuest = CFrame.new(-13234.04, 331.488495, -7625.40137, 0.707134247, -0, -0.707079291, 0, 1, -0, 0.707079291, 0, 0.707134247)
        elseif MyLevel >= 1900 and MyLevel <= 1924 then
            Mon = "Jungle Pirate [Lv. 1900]"
            LevelQuest = 1
            NameQuest = "DeepForestIsland2"
            NameMon = "Jungle Pirate"
            CFrameQuest = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002)
        elseif MyLevel >= 1925 and MyLevel <= 1974 then
            Mon = "Musketeer Pirate [Lv. 1925]"
            LevelQuest = 2
            NameQuest = "DeepForestIsland2"
            NameMon = "Musketeer Pirate"
            CFrameQuest = CFrame.new(-12680.3818, 389.971039, -9902.01953, -0.0871315002, 0, 0.996196866, 0, 1, 0, -0.996196866, 0, -0.0871315002)
        elseif MyLevel >= 1975 and MyLevel <= 1999 then
            Mon = "Reborn Skeleton [Lv. 1975]"
            LevelQuest = 1
            NameQuest = "HauntedQuest1"
            NameMon = "Reborn Skeleton"
            CFrameQuest = CFrame.new(-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, -0, -1, 0, 0)
        elseif MyLevel >= 2000 and MyLevel <= 2024 then
            Mon = "Living Zombie [Lv. 2000]"
            LevelQuest = 2
            NameQuest = "HauntedQuest1"
            NameMon = "Living Zombie"
            CFrameQuest = CFrame.new(-9479.2168, 141.215088, 5566.09277, 0, 0, 1, 0, 1, -0, -1, 0, 0)
        elseif MyLevel >= 2025 and MyLevel <= 2049 then
            Mon = "Demonic Soul [Lv. 2025]"
            LevelQuest = 1
            NameQuest = "HauntedQuest2"
            NameMon = "Demonic Soul"
            CFrameQuest = CFrame.new(-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2050 and MyLevel <= 2074 then
            Mon = "Posessed Mummy [Lv. 2050]"
            LevelQuest = 2
            NameQuest = "HauntedQuest2"
            NameMon = "Posessed Mummy"
            CFrameQuest = CFrame.new(-9516.99316, 172.017181, 6078.46533, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2075 and MyLevel <= 2099 then
            Mon = "Peanut Scout [Lv. 2075]"
            LevelQuest = 1
            NameQuest = "NutsIslandQuest"
            NameMon = "Peanut Scout"
            CFrameQuest = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2100 and MyLevel <= 2124 then
            Mon = "Peanut President [Lv. 2100]"
            LevelQuest = 2
            NameQuest = "NutsIslandQuest"
            NameMon = "Peanut President"
            CFrameQuest = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2125 and MyLevel <= 2149 then
            Mon = "Ice Cream Chef [Lv. 2125]"
            LevelQuest = 1
            NameQuest = "IceCreamIslandQuest"
            NameMon = "Ice Cream Chef"
            CFrameQuest = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2150 and MyLevel <= 2199 then
            Mon = "Ice Cream Commander [Lv. 2150]"
            LevelQuest = 2
            NameQuest = "IceCreamIslandQuest"
            NameMon = "Ice Cream Commander"
            CFrameQuest = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438, 0, 0, -1, 0, 1, 0, 1, 0, 0)
        elseif MyLevel >= 2200 and MyLevel <= 2224 then
            Mon = "Cookie Crafter [Lv. 2200]"
            LevelQuest = 1
            NameQuest = "CakeQuest1"
            NameMon = "Cookie Crafter"
            CFrameQuest = CFrame.new(-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931)
        elseif MyLevel >= 2225 and MyLevel <= 2249 then
            Mon = "Cake Guard [Lv. 2225]"
            LevelQuest = 2
            NameQuest = "CakeQuest1"
            NameMon = "Cake Guard"
            CFrameQuest = CFrame.new(-2021.32007, 37.7982254, -12028.7295, 0.957576931, -8.80302053e-08, 0.288177818, 6.9301187e-08, 1, 7.51931211e-08, -0.288177818, -5.2032135e-08, 0.957576931)
        elseif MyLevel >= 2250 and MyLevel <= 2274 then
            Mon = "Baking Staff [Lv. 2250]"
            LevelQuest = 1
            NameQuest = "CakeQuest2"
            NameMon = "Baking Staff"
            CFrameQuest = CFrame.new(-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446)
        elseif MyLevel >= 2275 then
            Mon = "Head Baker [Lv. 2275]"
            LevelQuest = 2
            NameQuest = "CakeQuest2"
            NameMon = "Head Baker"
            CFrameQuest = CFrame.new(-1927.91602, 37.7981339, -12842.5391, -0.96804446, 4.22142143e-08, 0.250778586, 4.74911062e-08, 1, 1.49904711e-08, -0.250778586, 2.64211941e-08, -0.96804446)
        end
    end

    if Mon and CFrameQuest then
        return {
            Mon = Mon,
            LevelQuest = LevelQuest,
            NameQuest = NameQuest,
            NameMon = NameMon,
            CFrameQuest = CFrameQuest,
            entrance = entrance
        }
    else
        return nil
    end
end

local function TakeQuest(nameQuest, level)
    local remote = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
    if remote then
        pcall(function()
            remote:InvokeServer("StartQuest", nameQuest, level)
        end)
    end
end

-- === UI СИСТЕМА ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

local Colors = {
    Dark = Color3.fromRGB(18, 12, 30),
    Medium = Color3.fromRGB(35, 25, 55),
    Light = Color3.fromRGB(65, 45, 100),
    Accent = Color3.fromRGB(130, 80, 220),
    Glow = Color3.fromRGB(180, 120, 255),
    Text = Color3.fromRGB(230, 210, 255),
    TextDim = Color3.fromRGB(170, 150, 200),
    Border = Color3.fromRGB(100, 70, 180)
}

local function CreateRoundedFrame(parent, size, pos, color, transparency, radius)
    radius = radius or 12
    local frame = Instance.new("Frame")
    frame.Size = size
    frame.Position = pos
    frame.BackgroundColor3 = color or Colors.Medium
    frame.BackgroundTransparency = transparency or 0.1
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = frame
    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 1.2
    stroke.Transparency = 0.4
    stroke.Parent = frame
    return frame
end

local function CreateButton(parent, text, size, pos, callback, color)
    local btn = Instance.new("TextButton")
    btn.Size = size
    btn.Position = pos
    btn.BackgroundColor3 = color or Colors.Light
    btn.BackgroundTransparency = 0.2
    btn.Text = text
    btn.TextColor3 = Colors.Text
    btn.TextSize = 15
    btn.Font = Enum.Font.GothamSemibold
    btn.BorderSizePixel = 0
    btn.Parent = parent
    btn.AutoButtonColor = false
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = btn
    local stroke = Instance.new("UIStroke")
    stroke.Color = Colors.Border
    stroke.Thickness = 0.8
    stroke.Transparency = 0.3
    stroke.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.05}):Play()
        TweenService:Create(btn, TweenInfo.new(0.15), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.15), {BackgroundTransparency = 0.2}):Play()
        TweenService:Create(btn, TweenInfo.new(0.15), {TextColor3 = Colors.Text}):Play()
    end)
    return btn
end

local function CreateToggle(parent, text, size, pos, callback)
    local frame = CreateRoundedFrame(parent, size, pos, Colors.Dark, 0.3, 6)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.6, 0, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Colors.Text
    label.TextSize = 14
    label.Font = Enum.Font.GothamSemibold
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = frame
    local toggle = Instance.new("Frame")
    toggle.Size = UDim2.new(0, 40, 0, 22)
    toggle.Position = UDim2.new(1, -45, 0.5, -11)
    toggle.BackgroundColor3 = Colors.Medium
    toggle.BackgroundTransparency = 0.1
    toggle.Parent = frame
    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(1, 0)
    toggleCorner.Parent = toggle
    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.Position = UDim2.new(0, 2, 0.5, -9)
    knob.BackgroundColor3 = Colors.TextDim
    knob.BackgroundTransparency = 0.1
    knob.Parent = toggle
    local knobCorner = Instance.new("UICorner")
    knobCorner.CornerRadius = UDim.new(1, 0)
    knobCorner.Parent = knob
    local state = false
    local function UpdateToggle()
        state = not state
        TweenService:Create(toggle, TweenInfo.new(0.2), {BackgroundColor3 = state and Colors.Accent or Colors.Medium}):Play()
        TweenService:Create(knob, TweenInfo.new(0.2), {Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)}):Play()
        callback(state)
    end
    frame.MouseButton1Click:Connect(UpdateToggle)
    toggle.MouseButton1Click:Connect(UpdateToggle)
    return frame
end

-- === ГЛАВНОЕ ОКНО ===
local MainFrame = CreateRoundedFrame(ScreenGui, UDim2.new(0, 0, 0, 0), UDim2.new(0.5, -275, 0.5, -350), Colors.Dark, 0.15, 16)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.BackgroundTransparency = 1

local function AnimateOpen()
    MainFrame.Size = UDim2.new(0, 0, 0, 0)
    MainFrame.BackgroundTransparency = 1
    local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    local sizeTween = TweenService:Create(MainFrame, tweenInfo, {
        Size = UDim2.new(0, 550, 0, 700),
        BackgroundTransparency = 0.15
    })
    local glowFrame = Instance.new("Frame")
    glowFrame.Size = UDim2.new(1.2, 0, 1.2, 0)
    glowFrame.Position = UDim2.new(-0.1, 0, -0.1, 0)
    glowFrame.BackgroundColor3 = Colors.Glow
    glowFrame.BackgroundTransparency = 0.8
    glowFrame.BorderSizePixel = 0
    glowFrame.Parent = MainFrame
    local glowCorner = Instance.new("UICorner")
    glowCorner.CornerRadius = UDim.new(0, 20)
    glowCorner.Parent = glowFrame
    local glowTween = TweenService:Create(glowFrame, TweenInfo.new(0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
        BackgroundTransparency = 1,
        Size = UDim2.new(0.8, 0, 0.8, 0),
        Position = UDim2.new(0.1, 0, 0.1, 0)
    })
    sizeTween:Play()
    glowTween:Play()
    task.wait(0.9)
    glowFrame:Destroy()
end

-- === ВЕРХНЯЯ ПАНЕЛЬ ===
local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.Position = UDim2.new(0, 0, 0, 0)
TopBar.BackgroundColor3 = Colors.Medium
TopBar.BackgroundTransparency = 0.3
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame
local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 16)
TopBarCorner.Parent = TopBar

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0.5, -15)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
CloseBtn.TextSize = 18
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TopBar
CloseBtn.MouseButton1Click:Connect(function()
    local closeTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundTransparency = 1
    })
    closeTween:Play()
    task.wait(0.3)
    MainFrame.Visible = false
end)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.55, 0, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "✦ DELTAKINGS ✦"
Title.TextColor3 = Colors.Glow
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

local LevelLabel = Instance.new("TextLabel")
LevelLabel.Size = UDim2.new(0.25, 0, 1, 0)
LevelLabel.Position = UDim2.new(0.6, 0, 0, 0)
LevelLabel.BackgroundTransparency = 1
LevelLabel.Text = "Уровень: 1"
LevelLabel.TextColor3 = Colors.Text
LevelLabel.TextSize = 16
LevelLabel.Font = Enum.Font.GothamSemibold
LevelLabel.TextXAlignment = Enum.TextXAlignment.Right
LevelLabel.Parent = TopBar

spawn(function()
    while true do
        task.wait(2)
        local lvl = LocalPlayer.Data and LocalPlayer.Data.Level and LocalPlayer.Data.Level.Value or 1
        LevelLabel.Text = "Уровень: " .. lvl
    end
end)

-- === ВКЛАДКИ ===
local TabContainer = CreateRoundedFrame(MainFrame, UDim2.new(1, -20, 0, 42), UDim2.new(0, 10, 0, 42), Colors.Medium, 0.15, 8)
local tabNames = {"⚔️ Фарм", "🌍 Миры", "📦 Сундуки", "🚀 Телепорт", "🛠 Утилиты", "🌐 Языки", "💳 Credits"}
local tabButtons = {}
local currentTab = 1
local tabContents = {}

local function SwitchTab(index)
    currentTab = index
    for i, btn in ipairs(tabButtons) do
        local isActive = (i == index)
        TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundTransparency = isActive and 0.6 or 0.8}):Play()
        TweenService:Create(btn, TweenInfo.new(0.2), {TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or Colors.TextDim}):Play()
        if isActive then
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Colors.Accent}):Play()
        else
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(45, 35, 70)}):Play()
        end
    end
    for i, content in ipairs(tabContents) do
        if content then
            content.Visible = (i == index)
        end
    end
end

for i, name in ipairs(tabNames) do
    local btn = Instance.new("TextButton")
    local width = 1 / #tabNames
    btn.Size = UDim2.new(width, -4, 1, -6)
    btn.Position = UDim2.new((i-1)/#tabNames, 2, 0, 3)
    btn.BackgroundColor3 = Color3.fromRGB(45, 35, 70)
    btn.BackgroundTransparency = 0.8
    btn.Text = name
    btn.TextColor3 = Colors.TextDim
    btn.TextSize = 11
    btn.Font = Enum.Font.GothamSemibold
    btn.BorderSizePixel = 0
    btn.Parent = TabContainer
    btn.AutoButtonColor = false
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn
    btn.MouseButton1Click:Connect(function()
        SwitchTab(i)
    end)
    tabButtons[i] = btn
end

-- === ГЕНЕРАЦИЯ КОНТЕНТА ВКЛАДОК ===
local function CreateTabContent(index)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -100)
    scroll.Position = UDim2.new(0, 10, 0, 90)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Colors.Accent
    scroll.ScrollBarImageTransparency = 0.5
    scroll.Parent = MainFrame
    scroll.Visible = false
    scroll.ClipsDescendants = false

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local function AddButton(text, callback, color)
        local btn = CreateButton(scroll, text, UDim2.new(1, -10, 0, 38), UDim2.new(0, 5, 0, 0), callback, color)
        btn.TextSize = 14
        return btn
    end

    local function AddToggle(text, callback)
        return CreateToggle(scroll, text, UDim2.new(1, -10, 0, 32), UDim2.new(0, 5, 0, 0), callback)
    end

    -- === ВКЛАДКА 1: ФАРМ ===
    if index == 1 then
        local farmLoop = nil
        _G.AutoFarm = false

        AddToggle("🔁 Автофарм (квесты)", function(state)
            _G.AutoFarm = state
            if state then
                farmLoop = RunService.Heartbeat:Connect(function()
                    if not _G.AutoFarm then return end

                    local questData = CheckQuest()
                    if not questData then
                        local targets = FindNPCs(180, false)
                        if #targets > 0 then
                            local target = targets[1]
                            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrp and target.root then
                                hrp.CFrame = target.root.CFrame * CFrame.new(0, 0, 4)
                                for _ = 1, 3 do
                                    VirtualInputManager:SendKeyEvent(true, "E", false, game)
                                    task.wait(0.08)
                                    VirtualInputManager:SendKeyEvent(false, "E", false, game)
                                    task.wait(0.06)
                                end
                                VirtualInputManager:SendKeyEvent(true, "1", false, game)
                                task.wait(0.08)
                                VirtualInputManager:SendKeyEvent(false, "1", false, game)
                            end
                        end
                        return
                    end

                    local cframe = questData.CFrameQuest
                    local entrance = questData.entrance
                    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if not hrp then return end

                    if entrance and (cframe.Position - hrp.Position).Magnitude > 10000 then
                        pcall(function()
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("requestEntrance", entrance)
                        end)
                        task.wait(1)
                    end

                    if (cframe.Position - hrp.Position).Magnitude > 15 then
                        AntiBan.SafeTeleport(cframe.Position)
                        task.wait(0.5)
                    end

                    TakeQuest(questData.NameQuest, questData.LevelQuest)
                    task.wait(0.3)

                    local mobs = FindNPCsByName(questData.NameMon, 200)
                    if #mobs > 0 then
                        local mob = mobs[1]
                        hrp.CFrame = mob.root.CFrame * CFrame.new(0, 0, 4)
                        for _ = 1, 4 do
                            VirtualInputManager:SendKeyEvent(true, "E", false, game)
                            task.wait(0.08)
                            VirtualInputManager:SendKeyEvent(false, "E", false, game)
                            task.wait(0.06)
                        end
                        VirtualInputManager:SendKeyEvent(true, "1", false, game)
                        task.wait(0.08)
                        VirtualInputManager:SendKeyEvent(false, "1", false, game)
                    else
                        task.wait(1)
                    end
                end)
                scroll:SetAttribute("FarmLoop", farmLoop)
            else
                local loop = scroll:GetAttribute("FarmLoop")
                if loop then loop:Disconnect() end
                _G.AutoFarm = false
            end
        end)

        AddButton("📜 Взять квест", function()
            local questData = CheckQuest()
            if questData then
                TakeQuest(questData.NameQuest, questData.LevelQuest)
                LocalPlayer:Chat("[DELTAKINGS] Квест взят!")
            else
                LocalPlayer:Chat("[DELTAKINGS] Нет подходящего квеста для вашего уровня!")
            end
        end)

        AddButton("💀 Фарм боссов (авто)", function()
            local bossLoop = nil
            local isActive = false
            local btn = AddButton("⏹ Остановить босс-фарм", function()
                isActive = not isActive
                if isActive then
                    btn.Text = "⏹ Остановить босс-фарм"
                    bossLoop = RunService.Heartbeat:Connect(function()
                        local targets = FindNPCs(250, true)
                        local boss = nil
                        for _, t in ipairs(targets) do
                            if t.isBoss then
                                boss = t
                                break
                            end
                        end
                        if boss and boss.root then
                            AntiBan.SafeTeleport(boss.root.Position + Vector3.new(0, 0, 6))
                            task.wait(0.2)
                            for _ = 1, 5 do
                                VirtualInputManager:SendKeyEvent(true, "E", false, game)
                                task.wait(0.08)
                                VirtualInputManager:SendKeyEvent(false, "E", false, game)
                                task.wait(0.06)
                            end
                        end
                    end)
                else
                    if bossLoop then bossLoop:Disconnect() end
                    btn.Text = "💀 Фарм боссов (авто)"
                end
            end)
        end)

        AddButton("🍎 Автосбор фруктов", function()
            local fruitLoop = nil
            local isActive = false
            local btn = AddButton("⏹ Остановить сбор", function()
                isActive = not isActive
                if isActive then
                    btn.Text = "⏹ Остановить сбор"
                    fruitLoop = RunService.Heartbeat:Connect(function()
                        local fruits = FindFruits(60)
                        if #fruits > 0 then
                            local fruit = fruits[1]
                            AntiBan.SafeTeleport(fruit.handle.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            VirtualInputManager:SendKeyEvent(true, "E", false, game)
                            task.wait(0.1)
                            VirtualInputManager:SendKeyEvent(false, "E", false, game)
                        end
                    end)
                else
                    if fruitLoop then fruitLoop:Disconnect() end
                    btn.Text = "🍎 Автосбор фруктов"
                end
            end)
        end)

    -- === ВКЛАДКА 2: МИРЫ ===
    elseif index == 2 then
        local worlds = {
            {"🌍 2-й мир", Vector3.new(1500, 50, -1200)},
            {"🌍 3-й мир", Vector3.new(-3500, 80, 2800)},
            {"🏝️ 1-й мир", Vector3.new(0, 50, 0)},
            {"🌋 Вулкан", Vector3.new(-500, 100, 2000)},
            {"❄️ Снежный биом", Vector3.new(-2000, 150, 3000)},
            {"🐉 Логово дракона", Vector3.new(4000, 200, 4000)}
        }
        for _, loc in ipairs(worlds) do
            AddButton(loc[1], function()
                AntiBan.SafeTeleport(loc[2])
            end)
        end

    -- === ВКЛАДКА 3: СУНДУКИ ===
    elseif index == 3 then
        AddButton("📦 Телепорт к сундуку", function()
            local chests = FindChests(200)
            if #chests > 0 then
                AntiBan.SafeTeleport(chests[1].handle.Position + Vector3.new(0, 2, 0))
            end
        end)

        AddToggle("🔄 Авто-сбор сундуков", function(state)
            local chestLoop = nil
            if state then
                chestLoop = RunService.Heartbeat:Connect(function()
                    local chests = FindChests(80)
                    if #chests > 0 then
                        local chest = chests[1]
                        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                        if hrp then
                            local steps = 8
                            for i = 1, steps do
                                local t = i / steps
                                local pos = hrp.Position + (chest.handle.Position - hrp.Position) * t
                                hrp.CFrame = CFrame.new(pos)
                                task.wait(0.1)
                            end
                            task.wait(0.3)
                            VirtualInputManager:SendKeyEvent(true, "E", false, game)
                            task.wait(0.1)
                            VirtualInputManager:SendKeyEvent(false, "E", false, game)
                        end
                    end
                end)
                scroll:SetAttribute("ChestLoop", chestLoop)
            else
                local loop = scroll:GetAttribute("ChestLoop")
                if loop then loop:Disconnect() end
            end
        end)

    -- === ВКЛАДКА 4: ТЕЛЕПОРТ ===
    elseif index == 4 then
        local locations = {
            {"🏴‍☠️ Пиратский остров", Vector3.new(-3000, 20, -2500)},
            {"🌀 Святилище", Vector3.new(500, 300, -3000)},
            {"🌴 Джунгли", Vector3.new(2500, 40, -1200)},
            {"🏔️ Гора", Vector3.new(-2000, 150, 3000)},
            {"🌋 Кратер", Vector3.new(-500, 100, 2000)},
            {"🏝️ Пляж", Vector3.new(1200, 30, -800)}
        }
        for _, loc in ipairs(locations) do
            AddButton(loc[1], function()
                AntiBan.SafeTeleport(loc[2])
            end)
        end
        AddButton("📍 К курсору", function()
            if Mouse.Target then
                local pos = Mouse.Target.Position
                if pos then
                    AntiBan.SafeTeleport(pos + Vector3.new(0, 5, 0))
                end
            end
        end)

    -- === ВКЛАДКА 5: УТИЛИТЫ ===
    elseif index == 5 then
        AddButton("🚀 Скорость x5", function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.WalkSpeed = 100
                char.Humanoid.JumpPower = 180
            end
        end)
        AddButton("🛡️ Бессмертие", function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid.MaxHealth = 999999
                char.Humanoid.Health = 999999
            end
        end)
        AddButton("🔦 Ночное зрение", function()
            game.Lighting.Brightness = 8
            game.Lighting.Ambient = Color3.fromRGB(255, 255, 255)
            game.Lighting.ClockTime = 12
            game.Lighting.FogEnd = 10000
        end)
        AddButton("💧 Бесконечная энергия", function()
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("Humanoid") then
                char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.Climbing, false)
                char.Humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            end
        end)
        AddButton("🌀 Режим призрака", function()
            local char = LocalPlayer.Character
            if char then
                for _, v in pairs(char:GetChildren()) do
                    if v:IsA("BasePart") then
                        v.Transparency = 0.85
                        v.CanCollide = false
                    end
                end
            end
        end)
        AddButton("🔄 Ресет", function()
            local char = LocalPlayer.Character
            if char then char:BreakJoints() end
        end)
        AddButton("📋 Копировать позицию", function()
            local char = LocalPlayer.Character
            if char then
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    local pos = hrp.Position
                    pcall(function()
                        setclipboard(string.format("Vector3.new(%.2f, %.2f, %.2f)", pos.X, pos.Y, pos.Z))
                        LocalPlayer:Chat("[DELTAKINGS] Позиция скопирована!")
                    end)
                end
            end
        end)

    -- === ВКЛАДКА 6: ЯЗЫКИ ===
    elseif index == 6 then
        local languages = {
            {"🇺🇸 English", "DELTAKINGS loaded successfully."},
            {"🇷🇺 Русский", "Скрипт DELTAKINGS успешно загружен."},
            {"🇪🇸 Español", "DELTAKINGS cargado exitosamente."},
            {"🇫🇷 Français", "DELTAKINGS chargé avec succès."},
            {"🇩🇪 Deutsch", "DELTAKINGS erfolgreich geladen."},
            {"🇨🇳 中文", "DELTAKINGS 加载成功。"}
        }
        for _, lang in ipairs(languages) do
            AddButton(lang[1], function()
                print(lang[2])
                LocalPlayer:Chat(string.format("[DELTAKINGS] %s", lang[2]))
            end)
        end

    -- === ВКЛАДКА 7: CREDITS ===
    elseif index == 7 then
        local creditFrame = CreateRoundedFrame(scroll, UDim2.new(1, -20, 0, 120), UDim2.new(0, 10, 0, 10), Colors.Light, 0.1, 12)
        local creditText = Instance.new("TextLabel")
        creditText.Size = UDim2.new(1, 0, 1, 0)
        creditText.Position = UDim2.new(0, 0, 0, 0)
        creditText.BackgroundTransparency = 1
        creditText.Text = "Скрипт полностью сделан @deltakings\n\n"
        creditText.TextColor3 = Colors.Glow
        creditText.TextSize = 18
        creditText.Font = Enum.Font.GothamBold
        creditText.TextWrapped = true
        creditText.Parent = creditFrame
        local linkBtn = Instance.new("TextButton")
        linkBtn.Size = UDim2.new(1, 0, 0, 40)
        linkBtn.Position = UDim2.new(0, 0, 1, -45)
        linkBtn.BackgroundTransparency = 1
        linkBtn.Text = "📱 https://t.me/deltakings"
        linkBtn.TextColor3 = Colors.Accent
        linkBtn.TextSize = 16
        linkBtn.Font = Enum.Font.GothamBold
        linkBtn.Parent = creditFrame
        linkBtn.MouseButton1Click:Connect(function()
            pcall(function() setclipboard("https://t.me/deltakings") end)
            LocalPlayer:Chat("[DELTAKINGS] Ссылка скопирована!")
        end)
        task.wait(0.1)
        scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 150)
    end

    task.wait(0.05)
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 30)
    return scroll
end

for i = 1, #tabNames do
    tabContents[i] = CreateTabContent(i)
end
SwitchTab(1)

AnimateOpen()

-- === КНОПКА ПОКАЗА/СКРЫТИЯ ===
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(1, -60, 0, 20)
ToggleBtn.BackgroundColor3 = Colors.Dark
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.Text = "⚡"
ToggleBtn.TextColor3 = Colors.Glow
ToggleBtn.TextSize = 28
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Parent = ScreenGui
ToggleBtn.ZIndex = 999
local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(1, 0)
toggleCorner.Parent = ToggleBtn
local stroke = Instance.new("UIStroke")
stroke.Color = Colors.Border
stroke.Thickness = 1.5
stroke.Transparency = 0.5
stroke.Parent = ToggleBtn

local isHidden = false
ToggleBtn.MouseButton1Click:Connect(function()
    isHidden = not isHidden
    if isHidden then
        local hideTween = TweenService:Create(MainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Size = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1
        })
        hideTween:Play()
        task.wait(0.3)
        MainFrame.Visible = false
        ToggleBtn.Text = "⚡"
        ToggleBtn.TextColor3 = Colors.Glow
    else
        MainFrame.Visible = true
        AnimateOpen()
        ToggleBtn.Text = "✕"
        ToggleBtn.TextColor3 = Color3.fromRGB(255, 200, 200)
    end
end)

-- === УНИВЕРСАЛЬНЫЙ ХУК ===
if Executor.IsSyn or Executor.IsDelta then
    pcall(function()
        local oldNamecall = getnamecallmethod()
        if oldNamecall then
            hookfunction(getnamecallmethod, function(...)
                local args = {...}
                if args[1] == "Kick" or args[1] == "Ban" then
                    return nil
                end
                return oldNamecall(...)
            end)
        end
    end)
end

-- === МОБИЛЬНАЯ АДАПТАЦИЯ ===
if UserInputService.TouchEnabled then
    for _, btn in ipairs(MainFrame:GetDescendants()) do
        if btn:IsA("TextButton") then
            btn.Size = UDim2.new(btn.Size.X.Scale, btn.Size.X.Offset + 10, btn.Size.Y.Scale, btn.Size.Y.Offset + 10)
        end
    end
end

-- === АВТОВОССТАНОВЛЕНИЕ GUI ===
LocalPlayer.CharacterAdded:Connect(function(char)
    task.wait(2)
    if not ScreenGui.Parent then
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end
    if char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16
    end
    if not MainFrame.Visible then
        MainFrame.Visible = true
        AnimateOpen()
    end
end)

-- === ФОНОВЫЙ АНТИБАН ПИНГ ===
local function AntiBanPing()
    while AntiBan.Enabled do
        task.wait(math.random(30, 60))
        local ping = math.random(50, 150) / 1000
        task.wait(ping)
        if Executor.IsSyn or Executor.IsDelta then
            pcall(function()
                if syn and syn.crypt then syn.crypt.custom.hash("random") end
            end)
        end
    end
end
coroutine.wrap(AntiBanPing)()

print("DELTAKINGS v5.1 загружен. Ключ не требуется.")

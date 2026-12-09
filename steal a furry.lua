-- ============================================================
-- EGG NEST TELEPORTER (10 STUD CHUNKS)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

-- Clean up old GUI
local oldGui = CoreGui:FindFirstChild("EggTeleportGui")
if oldGui then oldGui:Destroy() end

-- State variables
local isTeleporting = false
local teleportConnection = nil

-- ============================================================
-- FIND A RANDOM NEST
-- ============================================================
local function getRandomNestPosition()
    local world = Workspace:FindFirstChild("World1")
    if not world then return nil end
    
    local nestSpawns = world:FindFirstChild("NestSpawns")
    if not nestSpawns then return nil end

    local spawns = nestSpawns:GetChildren()
    if #spawns == 0 then return nil end

    -- Pick a random spawn
    local randomSpawn = spawns[math.random(1, #spawns)]
    
    -- Get the position (works for Parts or Models)
    if randomSpawn:IsA("BasePart") then
        return randomSpawn.Position
    elseif randomSpawn:IsA("Model") and randomSpawn.PrimaryPart then
        return randomSpawn.PrimaryPart.Position
    end
    
    return nil
end

-- ============================================================
-- TELEPORT IN CHUNKS (10 Studs / 500ms)
-- ============================================================
local function startTeleport()
    if isTeleporting then return end
    
    local targetPos = getRandomNestPosition()
    if not targetPos then
        warn("[Egg TP] Could not find a valid NestSpawn!")
        return
    end

    isTeleporting = true
    print("[Egg TP] Starting teleport to: " .. tostring(targetPos))

    teleportConnection = task.spawn(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        
        if not hrp then
            isTeleporting = false
            return
        end

        while isTeleporting do
            local currentPos = hrp.Position
            local distance = (targetPos - currentPos).Magnitude
            
            -- If we are within 10 studs of the target, snap directly
            if distance <= 10 then
                hrp.CFrame = CFrame.new(targetPos)
                break
            end
            
            -- Calculate direction and move 10 studs
            local direction = (targetPos - currentPos).Unit
            local newPos = currentPos + (direction * 10)
            
            -- Teleport 10 studs
            hrp.CFrame = CFrame.new(newPos)
            
            -- Wait 500ms before the next chunk
            task.wait(0.5)
        end
        
        isTeleporting = false
        print("[Egg TP] Arrived at nest.")
    end)
end

local function stopTeleport()
    isTeleporting = false
    print("[Egg TP] Teleport stopped.")
end

-- ============================================================
-- GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "EggTeleportGui"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 100)
frame.Position = UDim2.new(0.5, -100, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 0, 20)
title.BackgroundTransparency = 1
title.Text = "Nest Teleporter"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 20, 0, 20)
closeBtn.Position = UDim2.new(1, -25, 0, 2)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "X"
closeBtn.Parent = frame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    stopTeleport()
    gui:Destroy()
end)

-- Teleport Button
local tpBtn = Instance.new("TextButton")
tpBtn.Size = UDim2.new(1, -20, 0, 30)
tpBtn.Position = UDim2.new(0, 10, 0, 30)
tpBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
tpBtn.BorderSizePixel = 0
tpBtn.Font = Enum.Font.GothamBold
tpBtn.TextSize = 13
tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tpBtn.Text = "Teleport to Random Nest"
tpBtn.Parent = frame

local tpCorner = Instance.new("UICorner")
tpCorner.CornerRadius = UDim.new(0, 4)
tpCorner.Parent = tpBtn

tpBtn.MouseButton1Click:Connect(function()
    startTeleport()
end)

-- Stop Button
local stopBtn = Instance.new("TextButton")
stopBtn.Size = UDim2.new(1, -20, 0, 20)
stopBtn.Position = UDim2.new(0, 10, 0, 70)
stopBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
stopBtn.BorderSizePixel = 0
stopBtn.Font = Enum.Font.GothamBold
stopBtn.TextSize = 12
stopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
stopBtn.Text = "Stop Teleport"
stopBtn.Parent = frame

local stopCorner = Instance.new("UICorner")
stopCorner.CornerRadius = UDim.new(0, 4)
stopCorner.Parent = stopBtn

stopBtn.MouseButton1Click:Connect(function()
    stopTeleport()
end)

print("[Egg TP] Loaded. GUI ready.")

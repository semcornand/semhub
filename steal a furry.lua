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

-- State
local isTeleporting = false
local teleportThread = nil
local currentStatus = "Ready."

-- ============================================================
-- GET NEST
-- ============================================================
local function getRandomNestPosition()
    local success, result = pcall(function()
        local world = Workspace:WaitForChild("World1", 5) -- Wait up to 5 seconds for it
        local nestSpawns = world:WaitForChild("NestSpawns", 5)
        
        local spawns = nestSpawns:GetChildren()
        if #spawns == 0 then return nil, "No nests inside NestSpawns" end

        local randomSpawn = spawns[math.random(1, #spawns)]
        
        if randomSpawn:IsA("BasePart") then
            return randomSpawn.Position
        elseif randomSpawn:IsA("Model") and randomSpawn.PrimaryPart then
            return randomSpawn.PrimaryPart.Position
        end
        return nil, "Nest has no valid Position"
    end)
    
    if not success then
        return nil, "World1 or NestSpawns not found"
    end
    
    return result
end

-- ============================================================
-- TELEPORT LOGIC
-- ============================================================
local function startTeleport()
    local targetPos, err = getRandomNestPosition()
    
    if not targetPos then
        currentStatus = "Error: " .. tostring(err)
        return false
    end

    isTeleporting = true
    currentStatus = "Teleporting..."
    
    teleportThread = task.spawn(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        
        if not hrp then
            isTeleporting = false
            currentStatus = "Character not found!"
            return
        end

        while isTeleporting do
            local currentPos = hrp.Position
            local distance = (targetPos - currentPos).Magnitude
            
            if distance <= 10 then
                hrp.CFrame = CFrame.new(targetPos)
                break
            end
            
            local direction = (targetPos - currentPos).Unit
            local newPos = currentPos + (direction * 10)
            
            hrp.CFrame = CFrame.new(newPos)
            task.wait(0.5) 
        end
        
        isTeleporting = false
        currentStatus = "Arrived!"
    end)
    
    return true
end

-- ============================================================
-- GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "EggTeleportGui"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 150)
frame.Position = UDim2.new(0.5, -110, 0.5, -75)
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
    isTeleporting = false
    gui:Destroy()
end)

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -20, 0, 20)
statusLabel.Position = UDim2.new(0, 10, 0, 25)
statusLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
statusLabel.BorderSizePixel = 0
statusLabel.Text = currentStatus
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.Parent = frame

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 35)
toggleBtn.Position = UDim2.new(0, 10, 0, 55)
toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Text = "Start Teleport"
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 4)
btnCorner.Parent = toggleBtn

-- The Loop that updates the GUI text
task.spawn(function()
    while gui.Parent do
        statusLabel.Text = currentStatus
        
        if isTeleporting then
            toggleBtn.Text = "Stop Teleport"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
        else
            toggleBtn.Text = "Start Teleport"
            toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 100, 200)
        end
        
        task.wait(0.1)
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    if not isTeleporting then
        startTeleport()
    else
        isTeleporting = false
        currentStatus = "Stopped."
    end
end)

print("[Egg TP] Loaded. GUI ready.")

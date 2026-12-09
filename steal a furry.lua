-- ============================================================
-- EGG NEST TELEPORTER (TOGGLE SWITCH)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

-- Clean up old GUI
local oldGui = CoreGui:FindFirstChild("EggTeleportGui")
if oldGui then oldGui:Destroy() end

local isTeleporting = false

-- ============================================================
-- GET NEST (No Yielding)
-- ============================================================
local function getRandomNestPosition()
    local world = Workspace:FindFirstChild("World1")
    if not world then return nil end
    
    local nestSpawns = world:FindFirstChild("NestSpawns")
    if not nestSpawns then return nil end

    local spawns = nestSpawns:GetChildren()
    if #spawns == 0 then return nil end

    local randomSpawn = spawns[math.random(1, #spawns)]
    
    if randomSpawn:IsA("BasePart") then
        return randomSpawn.Position
    elseif randomSpawn:IsA("Model") and randomSpawn.PrimaryPart then
        return randomSpawn.PrimaryPart.Position
    end
    
    return nil
end

-- ============================================================
-- TOGGLE LOGIC
-- ============================================================
local function toggleTeleport(state)
    isTeleporting = state
    
    if isTeleporting then
        task.spawn(function()
            while isTeleporting do
                local targetPos = getRandomNestPosition()
                
                if targetPos then
                    local char = LP.Character
                    local hrp = char and char:FindFirstChild("HumanoidRootPart")
                    
                    if hrp then
                        -- Teleport in chunks
                        local currentPos = hrp.Position
                        while isTeleporting and (targetPos - currentPos).Magnitude > 10 do
                            local direction = (targetPos - currentPos).Unit
                            hrp.CFrame = CFrame.new(currentPos + (direction * 10))
                            task.wait(0.5) -- 500ms delay
                            currentPos = hrp.Position
                        end
                        
                        -- Snap to final position
                        if isTeleporting then
                            hrp.CFrame = CFrame.new(targetPos)
                        end
                    end
                end
                
                task.wait(0.5) -- Wait before picking a new nest
            end
        end)
    end
end

-- ============================================================
-- GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "EggTeleportGui"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 80)
frame.Position = UDim2.new(0.5, -100, 0.5, -40)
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

-- Toggle Button
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 30)
toggleBtn.Position = UDim2.new(0, 10, 0, 35)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Text = "Teleport: OFF"
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 4)
btnCorner.Parent = toggleBtn

toggleBtn.MouseButton1Click:Connect(function()
    if not isTeleporting then
        toggleBtn.Text = "Teleport: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        toggleTeleport(true)
    else
        toggleBtn.Text = "Teleport: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        toggleTeleport(false)
    end
end)

print("[Egg TP] Loaded. Toggle ready.")

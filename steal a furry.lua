-- ============================================================
-- STEAL A FURRY (SMOOTH FOLLOW PLATFORM)
-- ============================================================
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local CoreGui = game:GetService("CoreGui")

-- Clean up old GUI if it exists
local oldGui = CoreGui:FindFirstChild("FurryPlatformGui")
if oldGui then oldGui:Destroy() end

local platformActive = false
local platformFolder = nil
local followConnection = nil

local function spawnPlatform()
    if platformFolder then
        platformFolder:Destroy()
    end
    if followConnection then
        followConnection:Disconnect()
    end

    platformFolder = Instance.new("Folder")
    platformFolder.Name = "FurryPlatform"
    platformFolder.Parent = Workspace

    local part = Instance.new("Part")
    part.Size = Vector3.new(10, 1, 10)
    part.Anchored = true
    part.CanCollide = true
    part.Material = Enum.Material.SmoothPlastic
    part.Color = Color3.fromRGB(255, 50, 50) -- Red so you can see it clearly
    part.Transparency = 0.5
    part.Parent = platformFolder
    
    followConnection = RunService.RenderStepped:Connect(function()
        local char = LP.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        
        if hrp and part.Parent then
            -- Exactly X and Z of your character, Y is locked to 0
            -- (Subtracting 3 from your Y ensures it's slightly below your feet)
            local targetX = hrp.Position.X
            local targetZ = hrp.Position.Z
            local targetY = 0
            
            part.Position = Vector3.new(targetX, targetY, targetZ)
        end
    end)
end

-- ============================================================
-- GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "FurryPlatformGui"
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
title.Text = "Steal a Furry Platform"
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
    gui:Destroy()
    if followConnection then followConnection:Disconnect() end
    if platformFolder then
        platformFolder:Destroy()
    end
end)

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 28)
toggleBtn.Position = UDim2.new(0, 10, 0, 40)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Text = "Platform OFF"
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 4)
btnCorner.Parent = toggleBtn

toggleBtn.MouseButton1Click:Connect(function()
    platformActive = not platformActive
    
    if platformActive then
        toggleBtn.Text = "Platform ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        spawnPlatform()
    else
        toggleBtn.Text = "Platform OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        if followConnection then 
            followConnection:Disconnect() 
            followConnection = nil 
        end
        if platformFolder then
            platformFolder:Destroy()
            platformFolder = nil
        end
    end
end)

print("[Steal a Furry] Loaded. GUI ready.")

-- ============================================================
-- STEAL A FURRY (BACKGROUND PLATFORM SPAWNER)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer
local PlayerGui = LP:WaitForChild("PlayerGui")

print("[Steal a Furry] Started.")

-- Clean up old GUI
local oldGui = PlayerGui:FindFirstChild("FurryPlatformGui")
if oldGui then oldGui:Destroy() end

local platformActive = false
local platformFolder = nil

-- ============================================================
-- SPAWNER LOGIC (Runs in the background)
-- ============================================================
local function spawnPlatform()
    if platformFolder then
        platformFolder:Destroy()
    end

    platformFolder = Instance.new("Folder")
    platformFolder.Name = "FurryPlatform"
    platformFolder.Parent = Workspace

    local centerPos = Vector3.new(-98, 0, -285)
    local partSize = 100000
    local overlap = 50 
    local gridRadius = 20 -- 40x40 grid = 4,000,000 studs (smaller to prevent crashes)

    task.spawn(function()
        local count = 0
        for x = -gridRadius, gridRadius do
            for z = -gridRadius, gridRadius do
                local part = Instance.new("Part")
                part.Size = Vector3.new(partSize, 5, partSize)
                
                local offsetX = x * (partSize - overlap)
                local offsetZ = z * (partSize - overlap)
                
                part.Position = centerPos + Vector3.new(offsetX, 0, offsetZ)
                
                part.Anchored = true
                part.CanCollide = true
                part.Material = Enum.Material.SmoothPlastic
                part.Color = Color3.fromRGB(100, 100, 100)
                part.TopSurface = Enum.SurfaceType.Smooth
                part.BottomSurface = Enum.SurfaceType.Smooth
                part.Parent = platformFolder
                
                count = count + 1
                if count % 50 == 0 then
                    task.wait() -- Yield every 50 parts
                end
            end
        end
        print("[Steal a Furry] Platform finished spawning.")
    end)
end

-- ============================================================
-- GUI (Loads instantly)
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "FurryPlatformGui"
gui.ResetOnSpawn = false
gui.Parent = PlayerGui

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
        if platformFolder then
            platformFolder:Destroy()
            platformFolder = nil
        end
    end
end)

print("[Steal a Furry] GUI Loaded successfully.")

-- ============================================================
-- UNIVERSAL ESP (PLAYERS, BOTS, SOCKS)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Camera = Workspace.CurrentCamera
local CoreGui = game:GetService("CoreGui")

-- Clean up old GUI
local oldGui = CoreGui:FindFirstChild("ClientVisuals")
if oldGui then oldGui:Destroy() end

local espGui = Instance.new("ScreenGui")
espGui.Name = "ClientVisuals"
espGui.ResetOnSpawn = false
espGui.Parent = CoreGui

local espActive = false
local espEntries = {} -- [Model/Part] = Highlight
local stealthFolder = Instance.new("Folder")
stealthFolder.Name = "ESP_Highlights"
stealthFolder.Parent = Camera

-- ============================================================
-- CREATION & CLEANUP
-- ============================================================
local function createHighlight(obj, isSock)
    if espEntries[obj] then return end
    
    local hl = Instance.new("Highlight")
    hl.Adornee = obj
    hl.Name = "SelectionBox" -- Disguised name
    
    if isSock then
        hl.FillColor = Color3.fromRGB(50, 255, 50) -- Green
        hl.OutlineColor = Color3.fromRGB(50, 255, 50)
    else
        hl.FillColor = Color3.fromRGB(255, 50, 50) -- Red
        hl.OutlineColor = Color3.fromRGB(255, 50, 50)
    end
    
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Parent = stealthFolder
    espEntries[obj] = hl
end

local function clearESP()
    for obj, hl in pairs(espEntries) do
        pcall(function() hl:Destroy() end)
    end
    espEntries = {}
    if stealthFolder then
        stealthFolder:ClearAllChildren()
    end
end

-- ============================================================
-- SCANNING LOGIC
-- ============================================================
local function scanAll()
    if not espActive then return end

    -- 1. Socks
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    if socksFolder then
        for _, obj in ipairs(socksFolder:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                createHighlight(obj, true)
            end
        end
    end

    -- 2. Players & Bots
    for _, obj in ipairs(Workspace:GetChildren()) do
        if obj:IsA("Model") and obj ~= Players.LocalPlayer.Character then
            local isPlayer = false
            local isBot = false
            
            -- Check for Camera (Players have a camera)
            if obj:FindFirstChildOfClass("Camera") then
                isPlayer = true
            end
            
            -- Check for Humanoid
            if obj:FindFirstChildOfClass("Humanoid") then
                isPlayer = true
            end
            
            -- Check for Torso/UpperTorso/HumanoidRootPart (Bots)
            if obj:FindFirstChild("Torso") or obj:FindFirstChild("UpperTorso") or obj:FindFirstChild("HumanoidRootPart") then
                isBot = true
            end

            if isPlayer or isBot then
                createHighlight(obj, false)
            end
        end
    end
end

-- ============================================================
-- GUI
-- ============================================================
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 80)
frame.Position = UDim2.new(0.5, -100, 0.5, -40)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = espGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -30, 0, 20)
title.BackgroundTransparency = 1
title.Text = "Universal ESP"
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

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 30)
toggleBtn.Position = UDim2.new(0, 10, 0, 35)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
toggleBtn.BorderSizePixel = 0
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Text = "ESP: OFF"
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 4)
btnCorner.Parent = toggleBtn

-- ============================================================
-- LOOP
-- ============================================================
task.spawn(function()
    while true do
        task.wait(1)
        if espActive then
            scanAll()
            
            -- Cleanup dead highlights
            for obj, hl in pairs(espEntries) do
                if not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    espEntries[obj] = nil
                end
            end
        end
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    espActive = not espActive
    if espActive then
        toggleBtn.Text = "ESP: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        scanAll()
    else
        toggleBtn.Text = "ESP: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        clearESP()
    end
end)

closeBtn.MouseButton1Click:Connect(function()
    espActive = false
    clearESP()
    espGui:Destroy()
end)

print("[Universal ESP] Loaded.")

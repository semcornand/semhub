-- ============================================================
-- HIGHLIGHT ESP (EGGS & NESTS)
-- ============================================================
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")

local oldGui = CoreGui:FindFirstChild("XenoESP")
if oldGui then oldGui:Destroy() end

local espGui = Instance.new("ScreenGui")
espGui.Name = "XenoESP"
espGui.ResetOnSpawn = false
espGui.Parent = CoreGui

local espActive = false
local espHighlights = {}

local function clearESP()
    for _, hl in ipairs(espHighlights) do
        pcall(function() hl:Destroy() end)
    end
    espHighlights = {}
end

local function createESP()
    clearESP()
    if not espActive then return end

    local world = Workspace:FindFirstChild("World1")
    if not world then return end

    -- Highlight Eggs (Red)
    local eggsFolder = world:FindFirstChild("Eggs")
    if eggsFolder then
        for _, egg in ipairs(eggsFolder:GetChildren()) do
            if egg:IsA("Model") or egg:IsA("BasePart") then
                local hl = Instance.new("Highlight")
                hl.Adornee = egg
                hl.FillColor = Color3.fromRGB(255, 50, 50)
                hl.OutlineColor = Color3.fromRGB(255, 50, 50)
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = egg
                table.insert(espHighlights, hl)
            end
        end
    end

    -- Highlight Nests (Green)
    local nestsFolder = world:FindFirstChild("Nests")
    if nestsFolder then
        for _, nest in ipairs(nestsFolder:GetDescendants()) do
            if nest:IsA("BasePart") and nest.Name == "Part" then
                local hl = Instance.new("Highlight")
                hl.Adornee = nest
                hl.FillColor = Color3.fromRGB(50, 255, 50)
                hl.OutlineColor = Color3.fromRGB(50, 255, 50)
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = nest
                table.insert(espHighlights, hl)
            end
        end
    end
end

-- ============================================================
-- GUI
-- ============================================================
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 180, 0, 60)
frame.Position = UDim2.new(0.5, -90, 0.5, -30)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = espGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 20)
title.Text = "Highlight ESP"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -20, 0, 30)
toggleBtn.Position = UDim2.new(0, 10, 0, 25)
toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
toggleBtn.Text = "ESP: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 13
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 4)
btnCorner.Parent = toggleBtn

toggleBtn.MouseButton1Click:Connect(function()
    espActive = not espActive
    if espActive then
        toggleBtn.Text = "ESP: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        createESP()
        
        -- Refresh ESP every 5 seconds to catch new eggs spawning
        task.spawn(function()
            while espActive do
                task.wait(5)
                if espActive then createESP() end
            end
        end)
    else
        toggleBtn.Text = "ESP: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        clearESP()
    end
end)

print("[Highlight ESP] Loaded successfully.")

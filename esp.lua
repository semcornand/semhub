-- ============================================================
-- WORKING ESP (SOCKS & PLAYERS)
-- ============================================================
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

-- Clean up old GUI
local oldGui = CoreGui:FindFirstChild("XenoESP")
if oldGui then oldGui:Destroy() end

local espGui = Instance.new("ScreenGui")
espGui.Name = "XenoESP"
espGui.ResetOnSpawn = false
espGui.Parent = CoreGui

local espActive = false
local espEntries = {} -- [object] = Highlight

-- ============================================================
-- ESP LOGIC
-- ============================================================
local function clearESP()
    for _, hl in pairs(espEntries) do
        pcall(function() hl:Destroy() end)
    end
    espEntries = {}
end

local function updateESP()
    if not espActive then return end
    
    local currentObjects = {}

    -- 1. Highlight Socks (Green)
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    if socksFolder then
        for _, sock in ipairs(socksFolder:GetChildren()) do
            if sock:IsA("Model") or sock:IsA("BasePart") or sock:IsA("MeshPart") then
                currentObjects[sock] = true
                if not espEntries[sock] then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = sock
                    hl.FillColor = Color3.fromRGB(50, 255, 50) -- Green
                    hl.OutlineColor = Color3.fromRGB(50, 255, 50)
                    hl.FillTransparency = 0.5
                    hl.OutlineTransparency = 0
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.Parent = sock
                    espEntries[sock] = hl
                end
            end
        end
    end

    -- 2. Highlight Players/Bots (Red)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= Players.LocalPlayer and plr.Character then
            local char = plr.Character
            if not espEntries[char] then
                local hl = Instance.new("Highlight")
                hl.Adornee = char
                hl.FillColor = Color3.fromRGB(255, 50, 50) -- Red
                hl.OutlineColor = Color3.fromRGB(255, 50, 50)
                hl.FillTransparency = 0.5
                hl.OutlineTransparency = 0
                hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                hl.Parent = char
                espEntries[char] = hl
            end
            currentObjects[char] = true
        end
    end

    -- 3. Cleanup old highlights
    for obj, hl in pairs(espEntries) do
        if not currentObjects[obj] and not obj:IsDescendantOf(socksFolder or Workspace) then
            pcall(function() hl:Destroy() end)
            espEntries[obj] = nil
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
title.Text = "Socks & Players ESP"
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

-- Update Loop
task.spawn(function()
    while true do
        task.wait(1)
        if espActive then
            updateESP()
        end
    end
end)

toggleBtn.MouseButton1Click:Connect(function()
    espActive = not espActive
    if espActive then
        toggleBtn.Text = "ESP: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        updateESP()
    else
        toggleBtn.Text = "ESP: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        clearESP()
    end
end)

print("[ESP] Socks & Players loaded.")

-- ============================================================
-- CLEANUP: REMOVE ANY PAST ESP
-- ============================================================
for _, obj in ipairs(game:GetDescendants()) do
    if obj:IsA("Highlight") then
        pcall(function() obj:Destroy() end)
    end
end

if type(Drawing) == "table" then
    local success, clearFunc = pcall(function() return Drawing["clear"] end)
    if success and type(clearFunc) == "function" then
        pcall(function() Drawing["clear"]() end)
    end
end

-- ============================================================
-- PURE CHAMS ESP (SOCKS & PLAYERS/BOTS)
-- ============================================================
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Config = {
    PlayerColor = Color3.fromRGB(255, 50, 50),   -- Red
    SockColor = Color3.fromRGB(50, 255, 50),     -- Green
    FillTransparency = 0.5,
    OutlineTransparency = 0.0,
}

local ESP_Entries = {} 
local unloaded = false

-- Create a new highlight
local function createESP(model, isSock)
    if ESP_Entries[model] or unloaded then return end
    
    local e = { isSock = isSock }
    local hl = Instance.new("Highlight")
    hl.Adornee = model
    
    if isSock then
        hl.FillColor = Config.SockColor
        hl.OutlineColor = Config.SockColor
    else
        hl.FillColor = Config.PlayerColor
        hl.OutlineColor = Config.PlayerColor
    end
    
    hl.FillTransparency = Config.FillTransparency
    hl.OutlineTransparency = Config.OutlineTransparency
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = false
    hl.Parent = model
    
    e.hl = hl
    ESP_Entries[model] = e
end

local function removeESP(model)
    local e = ESP_Entries[model]
    if not e then return end
    if e.hl then pcall(function() e.hl:Destroy() end) end
    ESP_Entries[model] = nil
end

-- Scan for Socks and Players
local function scanObject(obj)
    if not obj then return end
    
    local isSock = false
    local isPlayer = false

    -- 1. Check if it's inside ChristmasSocks
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    if socksFolder and obj:IsDescendantOf(socksFolder) then
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("MeshPart") then
            isSock = true
        end
    else
        -- 2. Check if it's a Player/Bot (Must be a Model with a Humanoid)
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
            isPlayer = true
        end
    end

    if isSock or isPlayer then
        createESP(obj, isSock)
    end
end

-- Loop to manage highlights (toggles based on distance)
local function updateESP()
    if unloaded then return end

    local camPos = Workspace.CurrentCamera.CFrame.Position

    for model, e in pairs(ESP_Entries) do
        if not model.Parent then
            removeESP(model)
            continue
        end

        -- Calculate distance to the center of the model
        local pos
        if model:IsA("Model") then
            local cf = model:GetBoundingBox()
            pos = cf.Position
        else
            pos = model.Position
        end

        local dist = (camPos - pos).Magnitude

        -- Toggle highlight based on distance (hide if within 5 studs)
        if dist < 5 then
            if e.hl then e.hl.Enabled = false end
        else
            if e.hl and not e.hl.Enabled then e.hl.Enabled = true end
        end
    end
end

RunService.RenderStepped:Connect(function()
    pcall(updateESP)
end)

-- ============================================================
-- 10-SECOND CHAM RESET (Anti-Glitch)
-- ============================================================
task.spawn(function()
    while not unloaded do
        task.wait(10)
        for model, e in pairs(ESP_Entries) do
            if e.hl and model.Parent then
                e.hl.Enabled = false
                task.wait() 
                e.hl.Enabled = true
            end
        end
    end
end)

-- ============================================================
-- GUI
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "XenoESP"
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
title.Text = "Socks & Players ESP"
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

local isESPOn = false

local function toggleESP()
    isESPOn = not isESPOn
    if isESPOn then
        toggleBtn.Text = "ESP: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 180, 40)
        
        -- Initial scan
        for _, obj in ipairs(Workspace:GetDescendants()) do
            scanObject(obj)
        end

        -- Listen for new objects
        Workspace.DescendantAdded:Connect(function(obj)
            if isESPOn then scanObject(obj) end
        end)
        Workspace.DescendantRemoving:Connect(function(obj)
            if ESP_Entries[obj] then removeESP(obj) end
        end)
    else
        toggleBtn.Text = "ESP: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
        for model, _ in pairs(ESP_Entries) do
            removeESP(model)
        end
    end
end

toggleBtn.MouseButton1Click:Connect(toggleESP)
closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
    for model, _ in pairs(ESP_Entries) do
        removeESP(model)
    end
end)

print("[ESP] Exact old version loaded.")

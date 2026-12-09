-- ============================================================
-- SILENT ESP (NO GUI, CATCHES ALL BOTS)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Camera = Workspace.CurrentCamera

_G.SemESP_Active = not _G.SemESP_Active
local espActive = _G.SemESP_Active

_G.SemESP_Highlights = _G.SemESP_Highlights or {}
local espEntries = _G.SemESP_Highlights

-- Cleanup function
local function clearESP()
    for obj, hl in pairs(espEntries) do
        pcall(function() hl:Destroy() end)
    end
    _G.SemESP_Highlights = {}
end

if not espActive then
    clearESP()
    print("[ESP] Turned OFF.")
    return
end

print("[ESP] Turned ON. Scanning for Enemies & Socks...")

-- Hidden folder in camera for stealth
local stealthFolder = Camera:FindFirstChild("ESP_Highlights")
if not stealthFolder then
    stealthFolder = Instance.new("Folder")
    stealthFolder.Name = "ESP_Highlights"
    stealthFolder.Parent = Camera
end

local function createHighlight(obj, isSock)
    if espEntries[obj] then return end
    
    local hl = Instance.new("Highlight")
    hl.Adornee = obj
    hl.Name = "SelectionBox"
    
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

local function scanAll()
    if not _G.SemESP_Active then return end

    -- 1. Find Socks (Green)
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    if socksFolder then
        for _, obj in ipairs(socksFolder:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                createHighlight(obj, true)
            end
        end
    end

    -- 2. Find Enemies (Red)
    -- Scans EVERY model in the game
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj ~= Players.LocalPlayer.Character then
            local isEnemy = false
            
            -- Check for Humanoid, Camera, Torso, or Head
            if obj:FindFirstChildOfClass("Humanoid") 
            or obj:FindFirstChildOfClass("Camera")
            or obj:FindFirstChild("Torso") 
            or obj:FindFirstChild("UpperTorso") 
            or obj:FindFirstChild("HumanoidRootPart")
            or obj:FindFirstChild("Head") then
                isEnemy = true
            end

            if isEnemy then
                createHighlight(obj, false)
            end
        end
    end
end

-- Run initial scan
scanAll()

-- Loop to keep finding new enemies
task.spawn(function()
    while _G.SemESP_Active do
        task.wait(1)
        if _G.SemESP_Active then
            scanAll()
            
            -- Cleanup dead objects
            for obj, hl in pairs(espEntries) do
                if not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    espEntries[obj] = nil
                end
            end
        end
    end
end)

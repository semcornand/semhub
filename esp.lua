-- ============================================================
-- SILENT ESP (NO GUI, NO SELF-HIGHLIGHT)
-- ============================================================
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")
local Camera = Workspace.CurrentCamera
local LP = Players.LocalPlayer

_G.SemESP_Active = not _G.SemESP_Active
local espActive = _G.SemESP_Active

_G.SemESP_Highlights = _G.SemESP_Highlights or {}
local espEntries = _G.SemESP_Highlights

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

-- Hidden folder in camera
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
        hl.FillColor = Color3.fromRGB(50, 255, 50)
        hl.OutlineColor = Color3.fromRGB(50, 255, 50)
    else
        hl.FillColor = Color3.fromRGB(255, 50, 50)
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
    for _, obj in ipairs(Workspace:GetDescendants()) do
        -- Make sure it's a Model and not yourself
        if obj:IsA("Model") and obj ~= LP.Character and obj ~= LP.Character.Parent then
            
            local isEnemy = false
            
            -- Check for Character features
            local hum = obj:FindFirstChildOfClass("Humanoid")
            local hrp = obj:FindFirstChild("HumanoidRootPart")
            local head = obj:FindFirstChild("Head")
            local torso = obj:FindFirstChild("Torso") or obj:FindFirstChild("UpperTorso")
            
            -- If it has a humanoid, a HRP, or a Head/Torso combination
            if hum or hrp or (head and torso) then
                -- Prevent highlighting random accessories or tools
                if obj.Name ~= "Accessory" and not obj:FindFirstChildOfClass("Tool") then
                    isEnemy = true
                end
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

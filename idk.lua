-- ============================================================
-- CLEANUP: REMOVE ANY PAST ESP
-- ============================================================
for _, obj in ipairs(game:GetDescendants()) do
    if obj:IsA("Highlight") or obj.Name == "StealthESP" then
        pcall(function() obj:Destroy() end)
    end
end

-- ============================================================
-- STEALTH CHAMS (HIGHLIGHTS DISGUISED)
-- ============================================================
local RunService = game:GetService("RunService")
local Workspace  = game:GetService("Workspace")
local Camera     = Workspace.CurrentCamera

local Config = {
    Enabled             = true,
    PlayerColor         = Color3.fromRGB(255, 50, 50),   -- Red
    SockColor           = Color3.fromRGB(50, 255, 50),   -- Green
    GoldenSockColor     = Color3.fromRGB(255, 215, 0),   -- Gold
    FillTransparency    = 0.5,
    OutlineTransparency = 0.0,
    MinDistance         = 5,
    MaxDistance         = math.huge,
}

-- Create a hidden folder in the Camera to store Highlights safely
local espFolder = Instance.new("Folder")
espFolder.Name = "ClientVisuals"
espFolder.Parent = Camera

local ESP_Entries = {} 
local unloaded = false

local function createESP(model, espType)
    if ESP_Entries[model] or unloaded then return end
    
    local e = { espType = espType }

    local hl = Instance.new("Highlight")
    -- DISGUISE: Name it something that looks like a normal Roblox UI element
    hl.Name = "SelectionBox" 
    hl.Adornee = model
    
    if espType == "Player" then
        hl.FillColor = Config.PlayerColor
        hl.OutlineColor = Config.PlayerColor
    elseif espType == "GoldenSock" then
        hl.FillColor = Config.GoldenSockColor
        hl.OutlineColor = Config.GoldenSockColor
    else
        hl.FillColor = Config.SockColor
        hl.OutlineColor = Config.SockColor
    end
    
    hl.FillTransparency    = Config.FillTransparency
    hl.OutlineTransparency = Config.OutlineTransparency
    hl.DepthMode           = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled             = false
    
    -- SAFETY: Parent to the Camera folder, not the character!
    hl.Parent = espFolder 
    
    e.hl = hl
    ESP_Entries[model] = e
end

local function removeESP(model)
    local e = ESP_Entries[model]
    if not e then return end
    if e.hl then pcall(function() e.hl:Destroy() end) end
    ESP_Entries[model] = nil
end

local function isGolden(part)
    local nameLower = string.lower(part.Name)
    if string.find(nameLower, "gold") or string.find(nameLower, "10x") then return true end
    if part.Parent and part.Parent:IsA("Model") then
        local parentName = string.lower(part.Parent.Name)
        if string.find(parentName, "gold") or string.find(parentName, "10x") then return true end
    end
    if part:IsA("BasePart") then
        local r, g, b = part.Color.R, part.Color.G, part.Color.B
        if r > 0.5 and g > 0.3 and b < 0.5 then return true end
        if part.Material == Enum.Material.Neon and r > 0.8 and g > 0.5 and b < 0.2 then return true end
        if part.Material == Enum.Material.Foil or part.Material == Enum.Material.Metal then return true end
    end
    return false
end

local function scanObject(obj)
    if not obj then return end
    local isSock, isGoldenSock, isPlayer = false, false, false
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    
    if socksFolder and obj:IsDescendantOf(socksFolder) then
        if obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("MeshPart") then
            isSock = true
            if isGolden(obj) then
                isGoldenSock = true
            elseif obj:IsA("Model") then
                for _, child in ipairs(obj:GetDescendants()) do
                    if isGolden(child) then isGoldenSock = true; break end
                end
            end
        end
    else
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
            isPlayer = true
        end
    end

    if isGoldenSock then createESP(obj, "GoldenSock")
    elseif isSock then createESP(obj, "Sock")
    elseif isPlayer then createESP(obj, "Player") end
end

local function updateESP()
    if unloaded then return end

    if not Config.Enabled then
        for _, e in pairs(ESP_Entries) do 
            if e.hl then e.hl.Enabled = false end
        end
        return
    end

    local camPos = Camera.CFrame.Position

    for model, e in pairs(ESP_Entries) do
        if not model.Parent then
            removeESP(model)
            continue
        end

        local pos = model:IsA("Model") and model:GetBoundingBox().Position or model.Position
        local dist = (camPos - pos).Magnitude

        if e.hl then
            if dist < Config.MinDistance or dist > Config.MaxDistance then
                e.hl.Enabled = false
            else
                if not e.hl.Enabled then e.hl.Enabled = true end
            end
        end
    end
end

RunService.RenderStepped:Connect(function() pcall(updateESP) end)

for _, obj in ipairs(Workspace:GetDescendants()) do scanObject(obj) end
Workspace.DescendantAdded:Connect(function(obj) scanObject(obj) end)
Workspace.DescendantRemoving:Connect(function(obj)
    if ESP_Entries[obj] then removeESP(obj) end
end)

print("[ESP] Stealth Chams Loaded (Disguised Highlights).")

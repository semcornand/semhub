-- ============================================================
-- SILENT ESP (CONTROLLED BY LOADER)
-- ============================================================
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

-- Global State (Allows toggling from the loader)
_G.SemESP_Active = not _G.SemESP_Active
local espActive = _G.SemESP_Active

-- Global table to store highlights
_G.SemESP_Highlights = _G.SemESP_Highlights or {}

local function clearESP()
    for obj, hl in pairs(_G.SemESP_Highlights) do
        pcall(function() hl:Destroy() end)
    end
    _G.SemESP_Highlights = {}
end

-- If it was already on, turn it off and clear
if not espActive then
    clearESP()
    print("[ESP] Turned OFF.")
    return
end

print("[ESP] Turned ON. Scanning...")

-- Clean up old GUI if it exists (for safety)
local oldGui = CoreGui:FindFirstChild("XenoESP")
if oldGui then oldGui:Destroy() end

-- ============================================================
-- ESP LOGIC
-- ============================================================
local function createHighlight(obj, isSock)
    if _G.SemESP_Highlights[obj] then return end
    
    local hl = Instance.new("Highlight")
    hl.Adornee = obj
    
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
    hl.Parent = obj
    _G.SemESP_Highlights[obj] = hl
end

local function scanAll()
    if not _G.SemESP_Active then return end

    -- 1. Find Socks
    local socksFolder = Workspace:FindFirstChild("ChristmasSocks")
    if socksFolder then
        for _, obj in ipairs(socksFolder:GetDescendants()) do
            if obj:IsA("Model") or obj:IsA("BasePart") then
                createHighlight(obj, true)
            end
        end
    end

    -- 2. Find Players/Bots
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and obj:FindFirstChildOfClass("Humanoid") then
            if obj ~= Players.LocalPlayer.Character then
                createHighlight(obj, false)
            end
        end
    end
end

-- Run initial scan
scanAll()

-- Loop
task.spawn(function()
    while _G.SemESP_Active do
        task.wait(1)
        if _G.SemESP_Active then
            scanAll()
            
            -- Cleanup
            for obj, hl in pairs(_G.SemESP_Highlights) do
                if not obj.Parent then
                    pcall(function() hl:Destroy() end)
                    _G.SemESP_Highlights[obj] = nil
                end
            end
        end
    end
end)

-- ============================================================
-- SEM HUB (FIXED CLOSE & DEBOUNCE)
-- ============================================================
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- Configuration
local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" 

-- Prevent multiple keybinds from stacking up
if _G.SemHubKeybindConnection then
    _G.SemHubKeybindConnection:Disconnect()
end

-- Clean up any existing GUI on injection
local existingGui = LP:WaitForChild("PlayerGui"):FindFirstChild("SemHubConsole")
if existingGui then existingGui:Destroy() end

local espEnabled = false
local espGui = nil
local espHighlights = {} 

-- ============================================================
-- DOWNLOAD FUNCTION
-- ============================================================
local function downloadScript(fileName)
    local safeName = string.gsub(fileName, " ", "%%20")
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, safeName)
    
    print("------------------------------------------------")
    print("[SemHub] Fetching: " .. fileName)
    
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)
    
    if success and body and body ~= "" and not string.find(body, "404: Not Found") then
        print("[SemHub] SUCCESS: Downloaded " .. fileName)
        return body
    end
    
    print("[SemHub] ERROR: Failed to download " .. fileName)
    return nil
end

-- ============================================================
-- ESP TOGGLE LOGIC
-- ============================================================
local function toggleESP()
    espEnabled = not espEnabled
    
    if espEnabled then
        print("[SemHub] Turning ESP ON...")
        local body = downloadScript("idk.lua")
        
        if body then
            local func, err = loadstring(body)
            if func then
                local oldInstanceNew = Instance.new
                Instance.new = function(class, parent)
                    local obj = oldInstanceNew(class, parent)
                    if class == "Highlight" then
                        table.insert(espHighlights, obj)
                    end
                    return obj
                end

                local success, runErr = pcall(func)
                Instance.new = oldInstanceNew

                if success then
                    print("[SemHub] ESP loaded successfully.")
                else
                    warn("[SemHub] ESP RUNTIME ERROR: " .. tostring(runErr))
                    espEnabled = false
                end
            else
                warn("[SemHub] ESP SYNTAX ERROR: " .. tostring(err))
                espEnabled = false
            end
        else
            espEnabled = false
        end
    else
        print("[SemHub] Turning ESP OFF...")
        for _, hl in ipairs(espHighlights) do
            pcall(function() hl:Destroy() end)
        end
        espHighlights = {}
        print("[SemHub] ESP turned off.")
    end
end

-- ============================================================
-- "STEAL A FURRY" LOADER
-- ============================================================
local function runFurry()
    print("[SemHub] Loading Steal a Furry...")
    local body = downloadScript("steal a furry.lua") -- Lowercase to match GitHub
    if body then
        local func, err = loadstring(body)
        if func then
            local success, runErr = pcall(func)
            if not success then
                warn("[SemHub] FURRY RUNTIME ERROR: " .. tostring(runErr))
            end
        else
            warn("[SemHub] FURRY SYNTAX ERROR: " .. tostring(err))
        end
    end
end

-- ============================================================
-- TERMINAL GUI
-- ============================================================
local function openMenu()
    -- If it already exists, just destroy it and stop
    if espGui and espGui.Parent then
        espGui:Destroy()
        espGui = nil
        return
    end

    espGui = Instance.new("ScreenGui")
    espGui.Name = "SemHubConsole"
    espGui.ResetOnSpawn = false
    espGui.Parent = LP:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 240)
    frame.Position = UDim2.new(0.5, -150, 0.5, -120)
    frame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = espGui
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Sem Hub (Press H to toggle)"
    title.TextColor3 = Color3.fromRGB(0, 255, 0)
    title.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    title.Font = Enum.Font.Code
    title.TextSize = 14
    title.Parent = frame
    
    local function makeBtn(name, y, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 30)
        btn.Position = UDim2.new(0, 10, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        btn.Text = "> " .. name
        btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        btn.Font = Enum.Font.Code
        btn.TextSize = 14
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = frame
        
        btn.MouseButton1Click:Connect(callback)
        return btn
    end
    
    local espBtn = makeBtn("Toggle ESP", 40, function()
        toggleESP()
        if espEnabled then
            espBtn.Text = "> Toggle ESP [ON]"
            espBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        else
            espBtn.Text = "> Toggle ESP [OFF]"
            espBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
        end
    end)
    if espEnabled then
        espBtn.Text = "> Toggle ESP [ON]"
    else
        espBtn.Text = "> Toggle ESP [OFF]"
        espBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
    end

    makeBtn("Load Steal a Furry", 80, runFurry)
    
    local closeHubBtn = Instance.new("TextButton")
    closeHubBtn.Size = UDim2.new(1, -20, 0, 30)
    closeHubBtn.Position = UDim2.new(0, 10, 0, 120)
    closeHubBtn.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
    closeHubBtn.Text = "> Close Hub & Destroy UI"
    closeHubBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeHubBtn.Font = Enum.Font.Code
    closeHubBtn.TextSize = 14
    closeHubBtn.TextXAlignment = Enum.TextXAlignment.Left
    closeHubBtn.Parent = frame
    
    closeHubBtn.MouseButton1Click:Connect(function()
        if espEnabled then toggleESP() end
        espGui:Destroy()
        espGui = nil
        print("[SemHub] Hub closed.")
    end)

    local close = Instance.new("TextButton")
    close.Size = UDim2.new(1, -20, 0, 20)
    close.Position = UDim2.new(0, 10, 1, -30)
    close.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    close.Text = "Close Menu (or press H)"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.Code
    close.TextSize = 12
    close.Parent = frame
    
    close.MouseButton1Click:Connect(function()
        espGui:Destroy()
        espGui = nil
    end)
end

-- Bind the key once and save it to a global variable
_G.SemHubKeybindConnection = UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.H then
        openMenu()
    end
end)

print("[SemHub] Ready. Press 'H' to open the terminal menu.")

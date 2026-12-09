-- ============================================================
-- SEM HUB (AUTO-UPDATING BULLETPROOF LOADER)
-- ============================================================
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

-- Configuration
local GithubUser = "semcornand"
local GithubRepo = "semhub"
-- ⚠️ CHANGE THIS TO "master" IF YOUR REPO USES MASTER
local GithubBranch = "main" 
local LoaderFile = "loader.lua"

-- ============================================================
-- BULLETPROOF DOWNLOAD FUNCTION
-- ============================================================
local function downloadScript(fileName)
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, fileName)
    
    -- Try game:HttpGet first (most compatible)
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)
    
    -- If HttpGet fails, try request
    if not success or not body or body == "" or string.find(body, "404: Not Found") then
        success, body = pcall(function()
            local req = request or http_request or syn.request
            if req then
                local response = req({Url = url, Method = "GET"})
                return response.Body
            end
            return nil
        end)
    end
    
    return success and body or nil
end

-- ============================================================
-- AUTO-UPDATE CHECK
-- ============================================================
local function checkForUpdates()
    local body = downloadScript(LoaderFile)
    if body and #body > 100 then
        local newFunc, err = loadstring(body)
        if newFunc then
            local oldGui = CoreGui:FindFirstChild("SemHubGui")
            if oldGui then oldGui:Destroy() end
            newFunc()
            return true
        end
    end
    return false
end

if checkForUpdates() then return end

-- ============================================================
-- HUB GUI CREATION
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "SemHubGui"
gui.ResetOnSpawn = false
gui.Parent = CoreGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 250, 0, 300)
mainFrame.Position = UDim2.new(0.5, -125, 0.5, -150)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 35)
topBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local topCorner = Instance.new("UICorner")
topCorner.CornerRadius = UDim.new(0, 8)
topCorner.Parent = topBar

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -60, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.BackgroundTransparency = 1
title.Text = "Sem Hub"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 25, 0, 25)
closeBtn.Position = UDim2.new(1, -30, 0, 5)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
closeBtn.BorderSizePixel = 0
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Text = "X"
closeBtn.Parent = topBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeBtn

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -50)
scrollFrame.Position = UDim2.new(0, 10, 0, 45)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 100)
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- ============================================================
-- SCRIPT LOADING LOGIC
-- ============================================================
local function loadScript(fileName, destroyHubAfter)
    local safeName = string.gsub(fileName, " ", "%%20")
    local body = downloadScript(safeName)
    
    if body then
        local func, err = loadstring(body)
        if func then
            func()
            if destroyHubAfter then
                gui:Destroy()
            end
        else
            warn("[SemHub] Syntax error in " .. fileName .. ": " .. tostring(err))
        end
    else
        warn("[SemHub] Failed to download " .. fileName)
    end
end

local function addScriptButton(displayName, fileName, closeHub)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -5, 0, 35)
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 13
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Text = displayName
    btn.Parent = scrollFrame

    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn

    btn.MouseButton1Click:Connect(function()
        loadScript(fileName, closeHub)
    end)
end

-- ADD YOUR SCRIPTS HERE
addScriptButton("ESP (idk.lua)", "idk.lua", false) 
addScriptButton("Steal a Furry", "Steal a Furry.lua", true) 

task.spawn(function()
    task.wait(0.1)
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
end)

print("[SemHub] Loaded successfully.")

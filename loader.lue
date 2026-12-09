-- ============================================================
-- SEM HUB (MAIN LOADER)
-- ============================================================
local UIS = game:GetService("UserInputService")

-- Configuration
local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" -- Usually 'main' or 'master'

-- Function to load scripts
local function loadScript(scriptName, button)
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, scriptName)
    
    button.Text = "Loading..."
    button.BackgroundColor3 = Color3.fromRGB(200, 200, 50) -- Yellow

    local success, err = pcall(function()
        local response = request({
            Url = url,
            Method = "GET"
        })
        
        if response.StatusCode == 200 or response.Success then
            local func, loadErr = loadstring(response.Body)
            if func then
                func()
                button.Text = scriptName .. " (Loaded)"
                button.BackgroundColor3 = Color3.fromRGB(50, 200, 50) -- Green
            else
                error("Syntax error in script: " .. tostring(loadErr))
            end
        else
            error("Failed to download file. (404 Not Found?)")
        end
    end)

    if not success then
        warn("[SemHub] Error loading " .. scriptName .. ": " .. tostring(err))
        button.Text = "Error! (Check console)"
        button.BackgroundColor3 = Color3.fromRGB(200, 50, 50) -- Red
        task.wait(2)
        button.Text = scriptName
        button.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    end
end

-- ============================================================
-- GUI CREATION
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "SemHubGui"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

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

-- Top Bar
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

-- Close Button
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

-- Scrolling Frame for Scripts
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
-- SCRIPT BUTTONS
-- ============================================================
-- Function to easily add new script buttons later
local function addScriptButton(displayName, fileName)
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
        loadScript(fileName, btn)
    end)
end

-- ADD YOUR SCRIPTS HERE
-- Format: addScriptButton("Button Name", "filename.lua")

addScriptButton("ESP (idk.lua)", "idk.lua") 

-- Example of how to add another later:
-- addScriptButton("Auto Farm", "autofarm.lua")
-- addScriptButton("Aimbot", "aimbot.lua")

-- Adjust scrolling frame size for layout
task.spawn(function()
    task.wait(0.1)
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
end)

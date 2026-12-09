
-- ============================================================
-- SEM HUB (ULTIMATE BULLETPROOF VERSION)
-- ============================================================
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- Safely check if CoreGui works, otherwise use PlayerGui
local ParentGui
pcall(function()
    local test = Instance.new("ScreenGui")
    test.Parent = CoreGui
    test:Destroy()
    ParentGui = CoreGui
end)

if not ParentGui then
    ParentGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    print("[SemHub] CoreGui blocked, using PlayerGui instead.")
end

-- Configuration
local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" 

-- ============================================================
-- DOWNLOAD FUNCTION
-- ============================================================
local function downloadScript(fileName)
    local safeName = string.gsub(fileName, " ", "%%20")
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, safeName)
    
    print("[SemHub] Downloading: " .. url)
    
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)
    
    if success and body and body ~= "" and not string.find(body, "404: Not Found") then
        print("[SemHub] Download success: " .. fileName)
        return body
    end
    
    print("[SemHub] Download failed for: " .. fileName)
    return nil
end

-- ============================================================
-- GUI CREATION
-- ============================================================
local gui = Instance.new("ScreenGui")
gui.Name = "SemHubGui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = ParentGui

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

closeBtn.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -50)
scrollFrame.Position = UDim2.new(0, 10, 0, 45)
scrollFrame.BackgroundTransparency = 1
scrollFrame.BorderSizePixel = 0
scrollFrame.ScrollBarThickness = 4
scrollFrame.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 8)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scrollFrame

-- ============================================================
-- BUTTON LOGIC
-- ============================================================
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
        local body = downloadScript(fileName)
        if body then
            local func, err = loadstring(body)
            if func then
                func()
                if closeHub then
                    gui:Destroy()
                end
            else
                warn("[SemHub] Syntax error in " .. fileName .. ": " .. tostring(err))
            end
        end
    end)
end

-- ADD YOUR SCRIPTS
addScriptButton("ESP (idk.lua)", "idk.lua", false) 
addScriptButton("Steal a Furry", "Steal a Furry.lua", true) 

-- Safe sizing loop (prevents the GUIListLayout crash)
task.spawn(function()
    for i = 1, 5 do
        task.wait(0.1)
        pcall(function()
            scrollFrame.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y + 10)
        end)
    end
end)

print("[SemHub] Loaded successfully.")

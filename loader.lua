-- ============================================================
-- SEM HUB (AUTO-SCANNING LOADER)
-- ============================================================
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

-- Configuration
local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" 

local espEnabled = false
local espGui = nil
local espHighlights = {} 

-- ============================================================
-- GITHUB API FETCHER
-- ============================================================
local function fetchScriptList()
    local url = string.format("https://api.github.com/repos/%s/%s/contents", GithubUser, GithubRepo)
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)

    if not success or not body then
        warn("[SemHub] Failed to fetch repo contents.")
        return {}
    end

    local success2, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)

    if not success2 or not data then
        warn("[SemHub] Failed to parse GitHub JSON.")
        return {}
    end

    local scripts = {}
    for _, item in ipairs(data) do
        if item.name:match("%.lua$") and item.name ~= "loader.lua" then
            -- Remove the .lua extension for the display name
            local cleanName = item.name:gsub("%.lua$", "")
            table.insert(scripts, { name = cleanName, file = item.name })
        end
    end
    return scripts
end

-- ============================================================
-- DOWNLOAD FUNCTION
-- ============================================================
local function downloadScript(fileName)
    local safeName = string.gsub(fileName, " ", "%%20")
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, safeName)
    
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)
    
    if success and body and body ~= "" and not string.find(body, "404: Not Found") then
        return body
    end
    return nil
end

-- ============================================================
-- ESP TOGGLE LOGIC
-- ============================================================
local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        local body = downloadScript("idk.lua") -- Change this if your ESP file has a different name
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
                if not success then warn("[SemHub] ESP Error: " .. tostring(runErr)) end
            end
        end
    else
        for _, hl in ipairs(espHighlights) do
            pcall(function() hl:Destroy() end)
        end
        espHighlights = {}
    end
end

-- ============================================================
-- TERMINAL GUI
-- ============================================================
local function openMenu()
    if espGui and espGui.Parent then
        espGui:Destroy()
        return
    end

    espGui = Instance.new("ScreenGui")
    espGui.Name = "SemHubConsole"
    espGui.ResetOnSpawn = false
    espGui.Parent = LP:WaitForChild("PlayerGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 350)
    frame.Position = UDim2.new(0.5, -150, 0.5, -175)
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

    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, 0, 1, -40)
    scroll.Position = UDim2.new(0, 0, 0, 35)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 5)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local function makeBtn(name, y, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -10, 0, 30)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        btn.Text = "> " .. name
        btn.TextColor3 = Color3.fromRGB(0, 255, 0)
        btn.Font = Enum.Font.Code
        btn.TextSize = 14
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = scroll
        
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local yOffset = 0

    -- Add ESP Toggle manually since it has custom logic
    local espBtn = makeBtn("Toggle ESP", yOffset, function()
        toggleESP()
        if espEnabled then
            espBtn.Text = "> Toggle ESP [ON]"
        else
            espBtn.Text = "> Toggle ESP [OFF]"
        end
    end)
    yOffset = yOffset + 35

    -- Fetch and add all other scripts from GitHub
    local scripts = fetchScriptList()
    for _, scriptData in ipairs(scripts) do
        makeBtn("Run " .. scriptData.name, yOffset, function()
            local body = downloadScript(scriptData.file)
            if body then
                local func, err = loadstring(body)
                if func then
                    local success, runErr = pcall(func)
                    if not success then warn("[SemHub] Error in " .. scriptData.name .. ": " .. tostring(runErr)) end
                end
            end
        end)
        yOffset = yOffset + 35
    end

    -- Update scroll size
    task.wait(0.1)
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)

    -- Close Button
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 30, 0, 30)
    close.Position = UDim2.new(1, -35, 0, 0)
    close.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.Code
    close.TextSize = 14
    close.Parent = frame
    
    close.MouseButton1Click:Connect(function()
        espGui:Destroy()
    end)
end

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.H then
        openMenu()
    end
end)

print("[SemHub] Ready. Press 'H' to open the auto-scanning menu.")

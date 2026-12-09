-- ============================================================
-- SEM HUB (CLEAN UI LOADER)
-- ============================================================
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer

local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" 

local semGui = nil

-- ============================================================
-- GITHUB API FETCHER
-- ============================================================
local function fetchScriptList()
    local url = string.format("https://api.github.com/repos/%s/%s/contents", GithubUser, GithubRepo)
    local success, body = pcall(function()
        return game:HttpGet(url)
    end)

    if not success or not body then return {} end

    local success2, data = pcall(function()
        return HttpService:JSONDecode(body)
    end)

    if not success2 or not data then return {} end

    local scripts = {}
    for _, item in ipairs(data) do
        if item.name:match("%.lua$") and item.name ~= "loader.lua" then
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
-- MODERN GUI
-- ============================================================
local function openMenu()
    if semGui and semGui.Parent then
        semGui:Destroy()
        return
    end

    semGui = Instance.new("ScreenGui")
    semGui.Name = "SemHubConsole"
    semGui.ResetOnSpawn = false
    semGui.Parent = LP:WaitForChild("PlayerGui")
    
    -- Main Frame
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 320, 0, 400)
    frame.Position = UDim2.new(0.5, -160, 0.5, -200)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = semGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = frame

    -- Top Bar
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 40)
    topBar.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    topBar.BorderSizePixel = 0
    topBar.Parent = frame
    
    local topCorner = Instance.new("UICorner")
    topCorner.CornerRadius = UDim.new(0, 10)
    topCorner.Parent = topBar

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 1, 0)
    title.Position = UDim2.new(0, 15, 0, 0)
    title.Text = "SEM HUB"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = topBar

    -- Close Button
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 25, 0, 25)
    close.Position = UDim2.new(1, -35, 0, 7)
    close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 14
    close.Parent = topBar
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = close

    close.MouseButton1Click:Connect(function()
        semGui:Destroy()
    end)

    -- Scrolling List
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -20, 1, -60)
    scroll.Position = UDim2.new(0, 10, 0, 50)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
    scroll.Parent = frame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local function makeBtn(name, y, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -5, 0, 35)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        btn.Text = "  " .. name
        btn.TextColor3 = Color3.fromRGB(200, 200, 220)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 14
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Parent = scroll
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 6)
        btnCorner.Parent = btn

        -- Hover Effect
        btn.MouseEnter:Connect(function()
            btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        end)
        btn.MouseLeave:Connect(function()
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
            btn.TextColor3 = Color3.fromRGB(200, 200, 220)
        end)

        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local yOffset = 0
    local scripts = fetchScriptList()
    
    if #scripts == 0 then
        local emptyLabel = Instance.new("TextLabel")
        emptyLabel.Size = UDim2.new(1, -10, 0, 40)
        emptyLabel.Position = UDim2.new(0, 5, 0, 0)
        emptyLabel.Text = "No scripts found on GitHub."
        emptyLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
        emptyLabel.Font = Enum.Font.Gotham
        emptyLabel.TextSize = 14
        emptyLabel.Parent = scroll
    else
        for _, scriptData in ipairs(scripts) do
            makeBtn(scriptData.name, yOffset, function()
                local body = downloadScript(scriptData.file)
                if body then
                    local func, err = loadstring(body)
                    if func then
                        local success, runErr = pcall(func)
                        if not success then warn("[SemHub] Error in " .. scriptData.name .. ": " .. tostring(runErr)) end
                    end
                end
            end)
            yOffset = yOffset + 43
        end
    end

    task.wait(0.1)
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
end

UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.H then
        openMenu()
    end
end)

print("[SemHub] Modern UI Loaded. Press 'H' to open.")

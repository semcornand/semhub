-- ============================================================
-- SEM HUB (FIXED DRAGGING & NO SECOND GUI)
-- ============================================================
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer

local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main" 

local semGui = nil
local toggleBtn = nil
local mainFrame = nil
local keybindConnection = nil
local isMenuOpen = true

-- ============================================================
-- STEALTH HTTP REQUEST
-- ============================================================
local function stealthHttpGet(url)
    local req = xeno and xeno.request or request or syn.request or http_request
    if req then
        local success, res = pcall(function()
            return req({Url = url, Method = "GET"})
        end)
        if success and res and res.Body then
            return res.Body
        end
    end
    local success, body = pcall(function() return game:HttpGet(url) end)
    if success then return body end
    return nil
end

-- ============================================================
-- GITHUB API FETCHER
-- ============================================================
local function fetchScriptList()
    local url = string.format("https://api.github.com/repos/%s/%s/contents", GithubUser, GithubRepo)
    local body = stealthHttpGet(url)
    if not body then return {} end

    local success, data = pcall(function() return HttpService:JSONDecode(body) end)
    if not success or not data then return {} end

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
    return stealthHttpGet(url)
end

-- ============================================================
-- GUI CREATION
-- ============================================================
local function openMenu()
    if semGui and semGui.Parent then
        semGui:Destroy()
    end

    semGui = Instance.new("ScreenGui")
    semGui.Name = "ClientVisuals"
    semGui.ResetOnSpawn = false
    semGui.IgnoreGuiInset = true
    semGui.DisplayOrder = 999 
    semGui.Parent = LP:WaitForChild("PlayerGui")
    
    -- FLOATING TOGGLE BUTTON
    toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 45, 0, 45)
    toggleBtn.Position = UDim2.new(0, 20, 0.5, -22.5)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    toggleBtn.Text = "S"
    toggleBtn.TextColor3 = Color3.fromRGB(240, 240, 255)
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.TextSize = 18
    toggleBtn.AutoButtonColor = false
    toggleBtn.Active = true
    toggleBtn.Draggable = true
    toggleBtn.Parent = semGui

    local toggleCorner = Instance.new("UICorner")
    toggleCorner.CornerRadius = UDim.new(0, 12)
    toggleCorner.Parent = toggleBtn

    local toggleStroke = Instance.new("UIStroke")
    toggleStroke.Color = Color3.fromRGB(80, 80, 120)
    toggleStroke.Thickness = 1.5
    toggleStroke.Transparency = 0.5
    toggleStroke.Parent = toggleBtn

    toggleBtn.MouseEnter:Connect(function()
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 50, 70)}):Play()
    end)
    toggleBtn.MouseLeave:Connect(function()
        TweenService:Create(toggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(30, 30, 45)}):Play()
    end)

    -- MAIN MENU
    mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 320, 0, 420)
    mainFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
    mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
    mainFrame.BorderSizePixel = 0
    mainFrame.Active = true
    -- mainFrame.Draggable = true -- Removed to fix dragging conflict
    mainFrame.Parent = semGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = mainFrame
    
    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 25, 35)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(15, 15, 20))
    }
    gradient.Rotation = 90
    gradient.Parent = mainFrame

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(80, 80, 120)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.5
    stroke.Parent = mainFrame

    -- Top Bar (Only draggable part)
    local topBar = Instance.new("Frame")
    topBar.Size = UDim2.new(1, 0, 0, 50)
    topBar.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    topBar.BackgroundTransparency = 0.2
    topBar.BorderSizePixel = 0
    topBar.Active = true
    topBar.Draggable = true -- Top bar is draggable!
    topBar.Parent = mainFrame
    
    local topCorner = Instance.new("UICorner")
    topCorner.CornerRadius = UDim.new(0, 12)
    topCorner.Parent = topBar

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -60, 1, 0)
    title.Position = UDim2.new(0, 20, 0, 0)
    title.Text = "SEM HUB"
    title.TextColor3 = Color3.fromRGB(240, 240, 255)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = topBar

    -- Close Button
    local close = Instance.new("TextButton")
    close.Size = UDim2.new(0, 28, 0, 28)
    close.Position = UDim2.new(1, -38, 0, 11)
    close.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    close.Text = "X"
    close.TextColor3 = Color3.fromRGB(255, 255, 255)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 14
    close.AutoButtonColor = false
    close.Parent = topBar
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = close

    close.MouseEnter:Connect(function()
        TweenService:Create(close, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(255, 80, 80)}):Play()
    end)
    close.MouseLeave:Connect(function()
        TweenService:Create(close, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(200, 60, 60)}):Play()
    end)
    
    local function toggleMenu()
        isMenuOpen = not isMenuOpen
        mainFrame.Visible = isMenuOpen
        if isMenuOpen then
            toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
        else
            toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
        end
    end

    close.MouseButton1Click:Connect(toggleMenu)
    toggleBtn.MouseButton1Click:Connect(toggleMenu)

    -- Script List
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = UDim2.new(1, -30, 1, -70)
    scroll.Position = UDim2.new(0, 15, 0, 60)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 140)
    scroll.Parent = mainFrame

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = scroll

    local loadingText = Instance.new("TextLabel")
    loadingText.Size = UDim2.new(1, -10, 0, 30)
    loadingText.Position = UDim2.new(0, 5, 0, 0)
    loadingText.Text = "Fetching scripts..."
    loadingText.TextColor3 = Color3.fromRGB(150, 150, 170)
    loadingText.BackgroundTransparency = 1
    loadingText.Font = Enum.Font.Gotham
    loadingText.TextSize = 14
    loadingText.Parent = scroll

    task.wait(0.1)

    local function makeBtn(name, y, callback)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -5, 0, 40)
        btn.Position = UDim2.new(0, 5, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        btn.Text = ""
        btn.AutoButtonColor = false
        btn.Parent = scroll
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = Color3.fromRGB(70, 70, 100)
        btnStroke.Thickness = 1
        btnStroke.Transparency = 0.5
        btnStroke.Parent = btn

        local btnText = Instance.new("TextLabel")
        btnText.Size = UDim2.new(1, -20, 1, 0)
        btnText.Position = UDim2.new(0, 15, 0, 0)
        btnText.BackgroundTransparency = 1
        btnText.Text = name
        btnText.TextColor3 = Color3.fromRGB(200, 200, 220)
        btnText.Font = Enum.Font.GothamBold
        btnText.TextSize = 14
        btnText.TextXAlignment = Enum.TextXAlignment.Left
        btnText.Parent = btn

        btn.MouseEnter:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(50, 50, 70)}):Play()
            TweenService:Create(btnText, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
            TweenService:Create(btnStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(120, 120, 180), Transparency = 0.2}):Play()
        end)
        
        btn.MouseLeave:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(35, 35, 50)}):Play()
            TweenService:Create(btnText, TweenInfo.new(0.2), {TextColor3 = Color3.fromRGB(200, 200, 220)}):Play()
            TweenService:Create(btnStroke, TweenInfo.new(0.2), {Color = Color3.fromRGB(70, 70, 100), Transparency = 0.5}):Play()
        end)

        -- (Inside loader.lua, update the button click logic)
        btn.MouseButton1Click:Connect(function()
            TweenService:Create(btn, TweenInfo.new(0.1), {BackgroundColor3 = Color3.fromRGB(60, 160, 60)}):Play()
            task.wait(0.2)
            TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(35, 35, 50)}):Play()
            
            -- HIDE THE LOADER WHEN A SCRIPT IS CLICKED
            if mainFrame then mainFrame.Visible = false end
            if toggleBtn then toggleBtn.Visible = false end
            isMenuOpen = false
            
            local body = downloadScript(callback)
            if body then
                local executorLoadstring = xeno and xeno.loadstring or loadstring
                local func, err = executorLoadstring(body)
                if func then
                    local success, runErr = pcall(func)
                    if not success then warn("[SemHub] Error: " .. tostring(runErr)) end
                end
            end
        end)
            
            local body = downloadScript(callback)
            if body then
                local executorLoadstring = xeno and xeno.loadstring or loadstring
                local func, err = executorLoadstring(body)
                if func then
                    local success, runErr = pcall(func)
                    if not success then warn("[SemHub] Error: " .. tostring(runErr)) end
                end
            end
        end)
        return btn
    end

    local scripts = fetchScriptList()
    loadingText:Destroy()

    if #scripts == 0 then
        local emptyLabel = Instance.new("TextLabel")
        emptyLabel.Size = UDim2.new(1, -10, 0, 50)
        emptyLabel.Position = UDim2.new(0, 5, 0, 0)
        emptyLabel.Text = "No scripts found on GitHub."
        emptyLabel.TextColor3 = Color3.fromRGB(120, 120, 140)
        emptyLabel.Font = Enum.Font.Gotham
        emptyLabel.TextSize = 14
        emptyLabel.Parent = scroll
    else
        local yOffset = 0
        for _, scriptData in ipairs(scripts) do
            makeBtn(scriptData.name, yOffset, scriptData.file)
            yOffset = yOffset + 48
            task.wait(0.05)
        end
    end

    task.wait(0.1)
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 10)
    
    isMenuOpen = true
    mainFrame.Visible = true
end

-- ============================================================
-- INSTANT OPEN + KEYBIND
-- ============================================================
openMenu()

keybindConnection = UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.H then
        if semGui and semGui.Parent then
            isMenuOpen = not isMenuOpen
            if mainFrame then mainFrame.Visible = isMenuOpen end
            if toggleBtn then
                if isMenuOpen then
                    toggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
                else
                    toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
                end
            end
        else
            openMenu()
        end
    end
end)

print("[SemHub] Loaded with Fixed Dragging.")

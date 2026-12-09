-- ============================================================
-- XENO COMPATIBLE LOADER
-- ============================================================
local UIS = game:GetService("UserInputService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local GithubUser = "semcornand"
local GithubRepo = "semhub"
local GithubBranch = "main"

local function httpGet(url)
    -- Xeno uses 'request' or 'xeno.request'
    local req = request or xeno.request or syn.request or http_request
    if req then
        local res = req({Url = url, Method = "GET"})
        return res.Body
    end
    -- Fallback to HttpGet if request fails
    return game:HttpGet(url)
end

local function loadScript(fileName)
    local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, fileName)
    local body = httpGet(url)
    if body then
        local func = loadstring(body)
        if func then func() end
    end
end

-- Simple GUI for Xeno
local gui = Instance.new("ScreenGui")
gui.Name = "XenoLoader"
gui.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 200, 0, 100)
frame.Position = UDim2.new(0.5, -100, 0.5, -50)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.Parent = gui

local btn1 = Instance.new("TextButton")
btn1.Size = UDim2.new(1, -20, 0, 30)
btn1.Position = UDim2.new(0, 10, 0, 10)
btn1.Text = "Load Egg Farmer"
btn1.Parent = frame
btn1.MouseButton1Click:Connect(function() loadScript("steal a furry.lua") end)

local btn2 = Instance.new("TextButton")
btn2.Size = UDim2.new(1, -20, 0, 30)
btn2.Position = UDim2.new(0, 10, 0, 50)
btn2.Text = "Load ESP"
btn2.Parent = frame
btn2.MouseButton1Click:Connect(function() loadScript("idk.lua") end)

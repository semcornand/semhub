-- Inside your loader.lua, near the top
local espActive = false

-- Update your addScriptButton function to handle toggles
local function addToggleButton(displayName, fileName)
    local btn = Instance.new("TextButton")
    -- ... (same GUI properties as before) ...
    btn.Text = displayName .. " [OFF]"
    btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    
    btn.MouseButton1Click:Connect(function()
        espActive = not espActive
        
        if espActive then
            btn.Text = displayName .. " [ON]"
            btn.BackgroundColor3 = Color3.fromRGB(40, 180, 40) -- Green
            
            -- Load and run the script
            local url = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", GithubUser, GithubRepo, GithubBranch, fileName)
            pcall(function()
                local response = request({Url = url, Method = "GET"})
                if response.Success then
                    local func = loadstring(response.Body)
                    if func then func() end
                end
            end)
        else
            btn.Text = displayName .. " [OFF]"
            btn.BackgroundColor3 = Color3.fromRGB(30, 30, 40) -- Dark
            -- Note: To truly "turn off" the ESP, you would need to run a cleanup function
            -- that destroys the Highlights/Drawings. For simplicity, you can just
            -- tell the user to re-execute the hub, or add a cleanup script.
        end
    end)
end

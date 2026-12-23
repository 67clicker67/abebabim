-- language: Luau, target: any Roblox executor
-- GitHub-hosted loader — collects the key, then hands off to Vampauth's hosted loader.
-- Vampauth validates the key server-side and serves the panel payload.
-- Player runs: loadstring(game:HttpGet("https://raw.githubusercontent.com/67clicker67/abebabim/main/loader.lua"))()

local Players = game:GetService("Players")
local LP = Players.LocalPlayer

local URL_FLOW   = "https://vampauth.com/49EC712DD2694288/flow"
local URL_LOADER = "https://vampauth.com/v1/loaders/790f1ee151cd99058dd2458e168428fa.lua"

-- ===== Browser opener — tries every executor-native path, clipboard as safety net =====
local function open_url(url)
    local function try(fn)
        local ok, ret = pcall(fn)
        return ok and ret == true
    end
    local opened =
        try(function() if type(openbrowser) == "function" then openbrowser(url) return true end return false end)
        or try(function() if type(open_browser) == "function" then open_browser(url) return true end return false end)
        or try(function() if syn and syn.open_browser then syn.open_browser(url) return true end return false end)
        or try(function() if fluxus and fluxus.open_browser then fluxus.open_browser(url) return true end return false end)
        or try(function()
            local gs = game:GetService("GuiService")
            if gs and gs.OpenBrowserWindow then gs:OpenBrowserWindow(url) return true end
            return false
        end)
    pcall(function() if setclipboard then setclipboard(url) end end)
    return opened
end

local function toast(msg)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Key",
            Text  = msg,
            Duration = 4,
        })
    end)
end

-- ===== UI =====
local gui = Instance.new("ScreenGui")
gui.Name = "KeyGate"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = LP:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 380, 0, 240)
frame.Position = UDim2.new(0.5, -190, 0.5, -120)
frame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
frame.BorderSizePixel = 0
frame.Parent = gui
local fc = Instance.new("UICorner") fc.CornerRadius = UDim.new(0, 10) fc.Parent = frame
local fs = Instance.new("UIStroke") fs.Color = Color3.fromRGB(45, 50, 65) fs.Thickness = 1 fs.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -24, 0, 34)
title.Position = UDim2.new(0, 12, 0, 8)
title.BackgroundTransparency = 1
title.Text = "Key Required"
title.TextColor3 = Color3.fromRGB(230, 230, 240)
title.TextSize = 16
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local hint = Instance.new("TextLabel")
hint.Size = UDim2.new(1, -24, 0, 36)
hint.Position = UDim2.new(0, 12, 0, 42)
hint.BackgroundTransparency = 1
hint.Text = "Click 'Get Key' — your browser opens Work.ink, complete the checkpoint, then paste your key below."
hint.TextColor3 = Color3.fromRGB(160, 165, 180)
hint.TextSize = 12
hint.Font = Enum.Font.Gotham
hint.TextWrapped = true
hint.TextXAlignment = Enum.TextXAlignment.Left
hint.TextYAlignment = Enum.TextYAlignment.Top
hint.Parent = frame

local getbtn = Instance.new("TextButton")
getbtn.Size = UDim2.new(1, -24, 0, 34)
getbtn.Position = UDim2.new(0, 12, 0, 86)
getbtn.BackgroundColor3 = Color3.fromRGB(45, 100, 180)
getbtn.BorderSizePixel = 0
getbtn.Text = "Get Key  (Work.ink link)"
getbtn.TextColor3 = Color3.fromRGB(255, 255, 255)
getbtn.TextSize = 13
getbtn.Font = Enum.Font.GothamBold
getbtn.AutoButtonColor = true
getbtn.Parent = frame
local gbc = Instance.new("UICorner") gbc.CornerRadius = UDim.new(0, 6) gbc.Parent = getbtn

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -24, 0, 36)
box.Position = UDim2.new(0, 12, 0, 130)
box.BackgroundColor3 = Color3.fromRGB(34, 37, 46)
box.BorderSizePixel = 0
box.PlaceholderText = "Paste your key here"
box.Text = ""
box.TextColor3 = Color3.fromRGB(230, 230, 240)
box.PlaceholderColor3 = Color3.fromRGB(110, 115, 130)
box.TextSize = 14
box.Font = Enum.Font.Gotham
box.ClearTextOnFocus = false
box.Parent = frame
local bxc = Instance.new("UICorner") bxc.CornerRadius = UDim.new(0, 6) bxc.Parent = box

local submit = Instance.new("TextButton")
submit.Size = UDim2.new(1, -24, 0, 34)
submit.Position = UDim2.new(0, 12, 0, 174)
submit.BackgroundColor3 = Color3.fromRGB(70, 130, 220)
submit.BorderSizePixel = 0
submit.Text = "Continue"
submit.TextColor3 = Color3.fromRGB(255, 255, 255)
submit.TextSize = 14
submit.Font = Enum.Font.GothamBold
submit.AutoButtonColor = true
submit.Parent = frame
local sbc = Instance.new("UICorner") sbc.CornerRadius = UDim.new(0, 6) sbc.Parent = submit

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -24, 0, 16)
status.Position = UDim2.new(0, 12, 0, 214)
status.BackgroundTransparency = 1
status.Text = ""
status.TextColor3 = Color3.fromRGB(240, 90, 90)
status.TextSize = 11
status.Font = Enum.Font.Gotham
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

-- ===== Get Key — opens the flow page (Work.ink checkpoint) in the browser =====
getbtn.MouseButton1Click:Connect(function()
    getbtn.Text = "Opening..."
    getbtn.AutoButtonColor = false
    task.spawn(function()
        local opened = open_url(URL_FLOW)
        if opened then
            status.TextColor3 = Color3.fromRGB(120, 220, 140)
            status.Text = "Opened in your browser. Complete Work.ink, then paste your key."
            toast("Browser opened — complete Work.ink, then paste your key.")
        else
            status.TextColor3 = Color3.fromRGB(120, 220, 140)
            status.Text = "Link copied. Paste it in your browser to complete Work.ink."
            toast("Link copied — paste in browser to complete Work.ink.")
        end
        task.wait(1.5)
        getbtn.Text = "Get Key  (Work.ink link)"
        getbtn.AutoButtonColor = true
    end)
end)

-- ===== Continue — set key, fetch hosted loader, run payload =====
submit.MouseButton1Click:Connect(function()
    local key = box.Text:gsub("%s+", "")
    if #key == 0 then
        status.TextColor3 = Color3.fromRGB(240, 90, 90)
        status.Text = "Paste a key first."
        return
    end
    status.TextColor3 = Color3.fromRGB(160, 165, 180)
    status.Text = "Validating..."

    task.spawn(function()
        getgenv().script_key = key
        script_key = key

        local ok, err = pcall(function()
            local body = game:HttpGet(URL_LOADER)
            local fn = loadstring(body)
            if not fn then
                error(body)
            end
            local lower = body:lower()
            if lower:find("^%s*error")
               or lower:find("invalid key")
               or lower:find("key not found")
               or lower:find("expired")
               or lower:find("hwid") then
                error(body)
            end
            fn()
        end)

        if ok then
            gui:Destroy()
        else
            status.TextColor3 = Color3.fromRGB(240, 90, 90)
            status.Text = tostring(err)
        end
    end)
end)

box.FocusLost:Connect(function(enter)
    if enter then submit:Fire() end
end)

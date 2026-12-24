local Menu = {}

local function protect(gui)
    if syn and syn.protect_gui then
        pcall(function() syn.protect_gui(gui) end)
    end
    if gethui then
        pcall(function() gui.Parent = gethui() end)
    end
end

function Menu.build(Config)
    local Players = game:GetService("Players")
    local UIS = game:GetService("UserInputService")
    local gui = Instance.new("ScreenGui")
    gui.Name = "DDS_Menu_" .. tostring(math.random(1e6))
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    protect(gui)
    if not gui.Parent then
        gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
    end

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 260, 0, 420)
    frame.Position = UDim2.new(0, 20, 0, 80)
    frame.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
    frame.BorderSizePixel = 0
    frame.Parent = gui

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 30)
    title.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
    title.Text = "DDS_Roblox"
    title.TextColor3 = Color3.fromRGB(0, 255, 140)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.Parent = frame

    local drag = false
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end
    end)
    title.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)
    UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
            frame.Position = UDim2.new(0, frame.Position.X.Offset + i.Delta.X, 0, frame.Position.Y.Offset + i.Delta.Y)
        end
    end)

    local y = 36

    local function addToggle(label, get, set)
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, -20, 0, 28)
        btn.Position = UDim2.new(0, 10, 0, y)
        btn.BackgroundColor3 = get() and Color3.fromRGB(0, 110, 70) or Color3.fromRGB(40, 40, 50)
        btn.Text = label .. ": " .. (get() and "ON" or "OFF")
        btn.TextColor3 = Color3.fromRGB(220, 220, 220)
        btn.Font = Enum.Font.Gotham
        btn.TextSize = 13
        btn.Parent = frame
        btn.MouseButton1Click:Connect(function()
            set(not get())
            btn.Text = label .. ": " .. (get() and "ON" or "OFF")
            btn.BackgroundColor3 = get() and Color3.fromRGB(0, 110, 70) or Color3.fromRGB(40, 40, 50)
        end)
        y = y + 32
    end

    local function addSlider(label, min, max, get, set)
        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(1, -20, 0, 18)
        lbl.Position = UDim2.new(0, 10, 0, y)
        lbl.BackgroundTransparency = 1
        lbl.Text = label .. ": " .. string.format("%.1f", get())
        lbl.TextColor3 = Color3.fromRGB(200, 200, 200)
        lbl.Font = Enum.Font.Gotham
        lbl.TextSize = 12
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.Parent = frame
        y = y + 20

        local bar = Instance.new("Frame")
        bar.Size = UDim2.new(1, -20, 0, 10)
        bar.Position = UDim2.new(0, 10, 0, y)
        bar.BackgroundColor3 = Color3.fromRGB(50, 50, 60)
        bar.Parent = frame

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(math.clamp((get() - min) / (max - min), 0, 1), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 200, 120)
        fill.BorderSizePixel = 0
        fill.Parent = bar
        y = y + 18

        local dragging = false
        bar.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = true end
        end)
        UIS.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
        end)
        UIS.InputChanged:Connect(function(i)
            if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
                local mx = i.Position.X - bar.AbsolutePosition.X
                local pct = math.clamp(mx / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                local val = min + (max - min) * pct
                set(val)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                lbl.Text = label .. ": " .. string.format("%.1f", val)
            end
        end)
    end

    addToggle("ESP",        function() return Config.ESP.Enabled end,      function(v) Config.ESP.Enabled = v end)
    addToggle("Aimbot",     function() return Config.Aimbot.Enabled end,   function(v) Config.Aimbot.Enabled = v end)
    addToggle("Skeleton",   function() return Config.Skeleton.Enabled end, function(v) Config.Skeleton.Enabled = v end)
    addToggle("Item ESP",   function() return Config.ItemESP.Enabled end,  function(v) Config.ItemESP.Enabled = v end)
    addToggle("Silent Aim", function() return Config.Silent.Enabled end,   function(v)
        Config.Silent.Enabled = v
        local ok, S = pcall(function()
            return require(script.Parent.Parent.lib.silentaim)
        end)
        if ok and S then
            if v then S.enable() else S.disable() end
        end
    end)
    addToggle("TriggerBot", function() return Config.Trigger.Enabled end,  function(v) Config.Trigger.Enabled = v end)

    addSlider("Aimbot FOV", 10, 400, function() return Config.Aimbot.FOV end, function(v) Config.Aimbot.FOV = v end)
    addSlider("Smoothness", 0.05, 1, function() return Config.Aimbot.Smoothness end, function(v) Config.Aimbot.Smoothness = v end)
    addSlider("MaxRange",   50, 1000, function() return Config.Aimbot.MaxRange end, function(v) Config.Aimbot.MaxRange = v end)

    local save = Instance.new("TextButton")
    save.Size = UDim2.new(0.5, -15, 0, 30)
    save.Position = UDim2.new(0, 10, 1, -40)
    save.BackgroundColor3 = Color3.fromRGB(0, 130, 90)
    save.Text = "Save"
    save.TextColor3 = Color3.new(1, 1, 1)
    save.Font = Enum.Font.GothamBold
    save.Parent = frame

    local load = save:Clone()
    load.Position = UDim2.new(0.5, 5, 1, -40)
    load.Text = "Load"
    load.Parent = frame

    local ok, cfgmod = pcall(function()
        return require(script.Parent.Parent.lib.configio)
    end)
    if ok and cfgmod then
        save.MouseButton1Click:Connect(function() cfgmod.save(Config) end)
        load.MouseButton1Click:Connect(function() cfgmod.load(Config) end)
    end

    return gui
end

return Menu

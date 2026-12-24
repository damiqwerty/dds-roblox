-- DDS_Roblox.lua — single-file build

local Config = (function()
    local Config = {}
    Config.ESP = {
        Enabled = true, Box = true, Name = true, Health = true, Distance = true,
        Tracer = true, Snapline = true, TeamCheck = true, MaxDistance = 500,
        BoxColor = Color3.fromRGB(0,255,120), TeamColor = Color3.fromRGB(80,160,255),
        EnemyColor = Color3.fromRGB(255,60,60), TextSize = 14,
    }
    Config.Aimbot = {
        Enabled = true, Key = Enum.UserInputType.MouseButton2, FOV = 120,
        Smoothness = 0.25, TeamCheck = true, RangeCheck = true, MaxRange = 400,
        VisibleOnly = true, HitPart = "Head", ShowFOV = true,
        FOVColor = Color3.fromRGB(255,255,255),
    }
    Config.Skeleton = { Enabled = true }
    Config.ItemESP = {
        Enabled = true,
        Names = {"Gun","Weapon","Ammo","Pickup","Item","Loot","Health","Armor"},
        Color = Color3.fromRGB(255,220,0), ScanInterval = 1.0,
    }
    Config.Silent = { Enabled = false, TeamCheck = true, FOV = 150, MaxRange = 400, HitPart = "Head" }
    Config.Trigger = { Enabled = false, Radius = 12, Cooldown = 0.08, TeamCheck = true, MaxRange = 300, HitPart = "Head" }
    return Config
end)()

local Camera = (function()
    local Camera = {}
    function Camera.get() return workspace.CurrentCamera end
    function Camera.worldToScreen(v)
        local cam = Camera.get()
        if not cam then return nil end
        local s, on = cam:WorldToViewportPoint(v)
        if not on then return nil end
        return Vector2.new(s.X, s.Y)
    end
    function Camera.viewportSize()
        local cam = Camera.get()
        return cam and cam.ViewportSize or Vector2.new(1920,1080)
    end
    return Camera
end)()

local PlayersLib = (function()
    local Players = game:GetService("Players")
    local LP = Players.LocalPlayer
    local P = {}
    function P.getCharacter(plr)
        local c = plr.Character
        if not c then return nil end
        local h = c:FindFirstChild("HumanoidRootPart")
        local hum = c:FindFirstChildOfClass("Humanoid")
        if not h or not hum or hum.Health <= 0 then return nil end
        return c, h, hum
    end
    function P.isSameTeam(plr)
        if plr == LP then return true end
        if LP.Team and plr.Team == LP.Team then return true end
        return false
    end
    function P.distance(hrp)
        local lc = LP.Character
        local lh = lc and lc:FindFirstChild("HumanoidRootPart")
        if not lh then return math.huge end
        return (hrp.Position - lh.Position).Magnitude
    end
    function P.getTargets(cfg)
        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LP then
                local c, h, hum = P.getCharacter(plr)
                if c then
                    local skip = false
                    if cfg.TeamCheck and P.isSameTeam(plr) then skip = true end
                    if cfg.MaxDistance and P.distance(h) > cfg.MaxDistance then skip = true end
                    if not skip then
                        table.insert(list, { player = plr, char = c, hrp = h, hum = hum, dist = P.distance(h) })
                    end
                end
            end
        end
        return list
    end
    return P
end)()

local Visibility = (function()
    local V = {}
    function V.check(part)
        local cam = workspace.CurrentCamera
        if not cam then return true end
        local origin = cam.CFrame.Position
        local dir = part.Position - origin
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        local char = game.Players.LocalPlayer.Character
        params.FilterDescendantsInstances = char and {char} or {}
        local r = workspace:Raycast(origin, dir, params)
        if not r then return true end
        return r.Instance:IsDescendantOf(part.Parent)
    end
    return V
end)()

local Render = (function()
    local R = {}
    local espObjects = {}
    local function newDraw(class)
        if not Drawing then return nil end
        return Drawing.new(class)
    end
    local function clearFor(plr)
        local set = espObjects[plr]
        if not set then return end
        for _, o in pairs(set) do if o and o.Remove then o:Remove() end end
        espObjects[plr] = nil
    end
    function R.clearAll() for plr in pairs(espObjects) do clearFor(plr) end end
    function R.drawPlayer(entry, cfg)
        local plr, char, hrp, hum, dist = entry.player, entry.char, entry.hrp, entry.hum, entry.dist
        local set = espObjects[plr] or {}
        espObjects[plr] = set
        local head = char:FindFirstChild("Head")
        if not head then return end
        local hp = Camera.worldToScreen(head.Position + Vector3.new(0,0.5,0))
        local fp = Camera.worldToScreen(hrp.Position - Vector3.new(0,3,0))
        if not hp or not fp then
            for _, o in pairs(set) do if o.Visible ~= nil then o.Visible = false end end
            return
        end
        local height = math.abs(fp.Y - hp.Y)
        local width = height * 0.55
        local top = Vector2.new(hp.X - width/2, hp.Y)
        local bottom = Vector2.new(fp.X - width/2, fp.Y)
        local color = cfg.EnemyColor
        if cfg.TeamCheck and plr.Team == game:GetService("Players").LocalPlayer.Team then color = cfg.TeamColor end

        if cfg.Box then
            set.box = set.box or newDraw("Square")
            if set.box then
                set.box.Size = Vector2.new(width, height)
                set.box.Position = top
                set.box.Color = color
                set.box.Thickness = 1
                set.box.Filled = false
                set.box.Visible = true
            end
        end
        if cfg.Name then
            set.name = set.name or newDraw("Text")
            if set.name then
                set.name.Text = plr.Name
                set.name.Size = cfg.TextSize
                set.name.Color = color
                set.name.Position = Vector2.new(top.X, top.Y - cfg.TextSize - 2)
                set.name.Center = true
                set.name.Visible = true
            end
        end
        if cfg.Health then
            local pct = math.clamp(hum.Health / math.max(hum.MaxHealth,1), 0, 1)
            set.hpBg = set.hpBg or newDraw("Square")
            if set.hpBg then
                set.hpBg.Size = Vector2.new(3, height)
                set.hpBg.Position = Vector2.new(top.X - 6, top.Y)
                set.hpBg.Color = Color3.fromRGB(40,40,40)
                set.hpBg.Filled = true
                set.hpBg.Visible = true
            end
            set.hp = set.hp or newDraw("Square")
            if set.hp then
                set.hp.Size = Vector2.new(3, height * pct)
                set.hp.Position = Vector2.new(top.X - 6, top.Y + height * (1 - pct))
                set.hp.Color = Color3.fromRGB(0,255,0)
                set.hp.Filled = true
                set.hp.Visible = true
            end
        end
        if cfg.Distance then
            set.dist = set.dist or newDraw("Text")
            if set.dist then
                set.dist.Text = string.format("%dm", math.floor(dist))
                set.dist.Size = cfg.TextSize - 2
                set.dist.Color = color
                set.dist.Position = Vector2.new(top.X, bottom.Y + 2)
                set.dist.Center = true
                set.dist.Visible = true
            end
        end
        if cfg.Tracer then
            local vs = Camera.viewportSize()
            set.tracer = set.tracer or newDraw("Line")
            if set.tracer then
                set.tracer.From = Vector2.new(vs.X/2, vs.Y)
                set.tracer.To = Vector2.new(hp.X, hp.Y)
                set.tracer.Color = color
                set.tracer.Thickness = 1
                set.tracer.Visible = true
            end
        end
        if cfg.Snapline then
            local vs = Camera.viewportSize()
            set.snap = set.snap or newDraw("Line")
            if set.snap then
                set.snap.From = Vector2.new(vs.X/2, vs.Y/2)
                set.snap.To = Vector2.new(hp.X, hp.Y)
                set.snap.Color = color
                set.snap.Thickness = 1
                set.snap.Visible = true
            end
        end
    end
    return R
end)()

local Aimbot = (function()
    local A = {}
    function A.getBestTarget(cfg)
        local center = Vector2.new(Camera.viewportSize().X/2, Camera.viewportSize().Y/2)
        local targets = PlayersLib.getTargets({ TeamCheck = cfg.TeamCheck, MaxDistance = cfg.MaxRange })
        local best, bestDist = nil, cfg.FOV
        for _, e in ipairs(targets) do
            local part = e.char:FindFirstChild(cfg.HitPart) or e.char:FindFirstChild("Head") or e.hrp
            if part and ((not cfg.VisibleOnly) or Visibility.check(part)) then
                local sp = Camera.worldToScreen(part.Position)
                if sp then
                    local d = (sp - center).Magnitude
                    if d < bestDist then bestDist = d; best = { entry = e, part = part } end
                end
            end
        end
        return best
    end
    function A.smoothMove(pos, smooth)
        local cam = Camera.get()
        if not cam then return end
        local cur = cam.CFrame
        cam.CFrame = cur:Lerp(CFrame.new(cur.Position, pos), smooth)
    end
    function A.tick(cfg, mouseDown)
        if not cfg.Enabled or not mouseDown then return end
        local t = A.getBestTarget(cfg)
        if t then A.smoothMove(t.part.Position, cfg.Smoothness) end
    end
    function A.drawFOV(cfg)
        if not cfg.ShowFOV or not Drawing then return end
        A._c = A._c or Drawing.new("Circle")
        local c = A._c
        local vs = Camera.viewportSize()
        c.Position = Vector2.new(vs.X/2, vs.Y/2)
        c.Radius = cfg.FOV
        c.Color = cfg.FOVColor
        c.Thickness = 1
        c.Filled = false
        c.Visible = cfg.Enabled
    end
    return A
end)()

local Skeleton = (function()
    local S = {}
    local cache = {}
    local BONES = 14
    local links = {
        {"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
        {"UpperTorso","LeftUpperArm"},{"UpperTorso","RightUpperArm"},
        {"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
        {"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
        {"LowerTorso","LeftUpperLeg"},{"LowerTorso","RightUpperLeg"},
        {"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
        {"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
    }
    function S.clearAll()
        for plr, set in pairs(cache) do
            for _, o in pairs(set) do if o and o.Remove then o:Remove() end end
            cache[plr] = nil
        end
    end
    function S.draw(entry, cfg)
        if not Drawing then return end
        local plr, char = entry.player, entry.char
        local set = cache[plr]
        if not set then
            set = {}
            cache[plr] = set
            for i = 1, BONES do set[i] = Drawing.new("Line") end
        end
        local color = cfg.EnemyColor
        if cfg.TeamCheck and plr.Team == game:GetService("Players").LocalPlayer.Team then color = cfg.TeamColor end
        for i = 1, BONES do
            local a = char:FindFirstChild(links[i][1])
            local b = char:FindFirstChild(links[i][2])
            local line = set[i]
            if a and b then
                local s1 = Camera.worldToScreen(a.Position)
                local s2 = Camera.worldToScreen(b.Position)
                if s1 and s2 then
                    line.From = s1; line.To = s2
                    line.Color = color; line.Thickness = 1; line.Visible = true
                else
                    line.Visible = false
                end
            else
                line.Visible = false
            end
        end
    end
    return S
end)()

local ItemESP = (function()
    local I = {}
    local tracked = {}
    local function isTarget(inst, cfg)
        if not inst:IsA("BasePart") then return false end
        local lpc = game.Players.LocalPlayer.Character
        if lpc and inst:IsDescendantOf(lpc) then return false end
        for _, n in ipairs(cfg.Names) do
            if string.find(string.lower(inst.Name), string.lower(n), 1, true) then return true end
        end
        return false
    end
    function I.scan(cfg)
        if not cfg.Enabled then return end
        for _, inst in ipairs(workspace:GetDescendants()) do
            if isTarget(inst, cfg) and not tracked[inst] and Drawing then
                tracked[inst] = { box = Drawing.new("Square"), text = Drawing.new("Text") }
            end
        end
        for inst, objs in pairs(tracked) do
            if not inst.Parent then
                if objs.box then objs.box:Remove() end
                if objs.text then objs.text:Remove() end
                tracked[inst] = nil
            end
        end
    end
    function I.draw(cfg)
        if not Drawing then return end
        for inst, objs in pairs(tracked) do
            if not cfg.Enabled then
                objs.box.Visible = false; objs.text.Visible = false
            else
                local sp = inst.Parent and Camera.worldToScreen(inst.Position)
                if sp then
                    objs.box.Size = Vector2.new(30,30)
                    objs.box.Position = Vector2.new(sp.X - 15, sp.Y - 15)
                    objs.box.Color = cfg.Color
                    objs.box.Thickness = 1; objs.box.Filled = false; objs.box.Visible = true
                    objs.text.Text = inst.Name
                    objs.text.Size = 12; objs.text.Color = cfg.Color
                    objs.text.Position = Vector2.new(sp.X - 15, sp.Y + 18)
                    objs.text.Center = true; objs.text.Visible = true
                else
                    objs.box.Visible = false; objs.text.Visible = false
                end
            end
        end
    end
    return I
end)()

local Silent = (function()
    local S = {}
    local enabled = false
    local cfgRef = nil
    local function getPos(cfg)
        if not cfg then return nil end
        local targets = PlayersLib.getTargets({ TeamCheck = cfg.TeamCheck, MaxDistance = cfg.MaxRange })
        local center = Vector2.new(Camera.viewportSize().X/2, Camera.viewportSize().Y/2)
        local best, bestDist = nil, cfg.FOV
        for _, e in ipairs(targets) do
            local part = e.char:FindFirstChild(cfg.HitPart) or e.char:FindFirstChild("Head") or e.hrp
            if part then
                local sp = Camera.worldToScreen(part.Position)
                if sp then
                    local d = (sp - center).Magnitude
                    if d < bestDist then bestDist = d; best = part end
                end
            end
        end
        return best and best.Position or nil
    end
    local function hookNamecall()
        if not getrawmetatable or not setreadonly then return end
        local mt = getrawmetatable(game)
        if not mt then return end
        local old = mt.__namecall
        setreadonly(mt, false)
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if enabled and (method == "FireServer" or method == "InvokeServer") then
                local args = {...}
                local target = getPos(cfgRef)
                if target then
                    local changed = false
                    for i, v in ipairs(args) do
                        if typeof(v) == "CFrame" then args[i] = CFrame.new(target); changed = true
                        elseif typeof(v) == "Vector3" then args[i] = target; changed = true end
                    end
                    if changed then return old(self, table.unpack(args)) end
                end
            end
            return old(self, ...)
        end)
        setreadonly(mt, true)
    end
    local function hookMouse()
        if not hookmetamethod then return end
        local old
        old = hookmetamethod(game, "__index", function(self, key)
            if enabled and key == "Hit" and tostring(self) == "Mouse" then
                local target = getPos(cfgRef)
                if target then return CFrame.new(target) end
            end
            return old(self, key)
        end)
    end
    hookNamecall(); hookMouse()
    function S.setConfig(c) cfgRef = c end
    function S.enable() enabled = true end
    function S.disable() enabled = false end
    return S
end)()

local Trigger = (function()
    local T = {}
    local last = 0
    function T.tick(cfg)
        if not cfg.Enabled then return end
        local now = tick()
        if now - last < cfg.Cooldown then return end
        local center = Vector2.new(Camera.viewportSize().X/2, Camera.viewportSize().Y/2)
        local targets = PlayersLib.getTargets({ TeamCheck = cfg.TeamCheck, MaxDistance = cfg.MaxRange })
        for _, e in ipairs(targets) do
            local part = e.char:FindFirstChild(cfg.HitPart) or e.char:FindFirstChild("Head") or e.hrp
            if part then
                local sp = Camera.worldToScreen(part.Position)
                if sp and (sp - center).Magnitude <= cfg.Radius then
                    local vim = game:GetService("VirtualInputManager")
                    vim:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
                    task.wait(0.01)
                    vim:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
                    last = now
                    return
                end
            end
        end
    end
    return T
end)()

local ConfigIO = (function()
    local C = {}
    local FILE = "DDS_Roblox_config.json"
    local function hasFS() return writefile and readfile and isfile end
    function C.save(cfg)
        if not hasFS() then return false end
        local data = {
            ESP = { Enabled = cfg.ESP.Enabled, Box = cfg.ESP.Box, Tracer = cfg.ESP.Tracer, MaxDistance = cfg.ESP.MaxDistance },
            Aimbot = { Enabled = cfg.Aimbot.Enabled, FOV = cfg.Aimbot.FOV, Smoothness = cfg.Aimbot.Smoothness, MaxRange = cfg.Aimbot.MaxRange },
            Skeleton = { Enabled = cfg.Skeleton.Enabled },
            ItemESP = { Enabled = cfg.ItemESP.Enabled },
            Silent = { Enabled = cfg.Silent.Enabled },
            Trigger = { Enabled = cfg.Trigger.Enabled, Radius = cfg.Trigger.Radius },
        }
        local ok = pcall(function() writefile(FILE, game:GetService("HttpService"):JSONEncode(data)) end)
        return ok
    end
    function C.load(cfg)
        if not hasFS() or not isfile(FILE) then return false end
        local ok, data = pcall(function() return game:GetService("HttpService"):JSONDecode(readfile(FILE)) end)
        if not ok or not data then return false end
        for sec, vals in pairs(data) do
            if cfg[sec] then for k, v in pairs(vals) do cfg[sec][k] = v end end
        end
        return true
    end
    return C
end)()

local Menu = (function()
    local M = {}
    function M.build(Config)
        local Players = game:GetService("Players")
        local UIS = game:GetService("UserInputService")
        local gui = Instance.new("ScreenGui")
        gui.Name = "DDS_Menu_" .. math.random(1e6)
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        if syn and syn.protect_gui then pcall(function() syn.protect_gui(gui) end) end
        if gethui then pcall(function() gui.Parent = gethui() end) end
        if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(0, 260, 0, 420)
        frame.Position = UDim2.new(0, 20, 0, 80)
        frame.BackgroundColor3 = Color3.fromRGB(22,22,28)
        frame.BorderSizePixel = 0
        frame.Parent = gui

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1,0,0,30)
        title.BackgroundColor3 = Color3.fromRGB(32,32,40)
        title.Text = "DDS_Roblox"
        title.TextColor3 = Color3.fromRGB(0,255,140)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 16
        title.Parent = frame

        local drag = false
        title.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true end end)
        title.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
        UIS.InputChanged:Connect(function(i)
            if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
                frame.Position = UDim2.new(0, frame.Position.X.Offset + i.Delta.X, 0, frame.Position.Y.Offset + i.Delta.Y)
            end
        end)

        local y = 36
        local function addToggle(label, get, set)
            local b = Instance.new("TextButton")
            b.Size = UDim2.new(1,-20,0,28)
            b.Position = UDim2.new(0,10,0,y)
            b.BackgroundColor3 = get() and Color3.fromRGB(0,110,70) or Color3.fromRGB(40,40,50)
            b.Text = label .. ": " .. (get() and "ON" or "OFF")
            b.TextColor3 = Color3.fromRGB(220,220,220)
            b.Font = Enum.Font.Gotham
            b.TextSize = 13
            b.Parent = frame
            b.MouseButton1Click:Connect(function()
                set(not get())
                b.Text = label .. ": " .. (get() and "ON" or "OFF")
                b.BackgroundColor3 = get() and Color3.fromRGB(0,110,70) or Color3.fromRGB(40,40,50)
            end)
            y = y + 32
        end
        local function addSlider(label, min, max, get, set)
            local l = Instance.new("TextLabel")
            l.Size = UDim2.new(1,-20,0,18)
            l.Position = UDim2.new(0,10,0,y)
            l.BackgroundTransparency = 1
            l.Text = label .. ": " .. string.format("%.1f", get())
            l.TextColor3 = Color3.fromRGB(200,200,200)
            l.Font = Enum.Font.Gotham
            l.TextSize = 12
            l.TextXAlignment = Enum.TextXAlignment.Left
            l.Parent = frame
            y = y + 20
            local bar = Instance.new("Frame")
            bar.Size = UDim2.new(1,-20,0,10)
            bar.Position = UDim2.new(0,10,0,y)
            bar.BackgroundColor3 = Color3.fromRGB(50,50,60)
            bar.Parent = frame
            local fill = Instance.new("Frame")
            fill.Size = UDim2.new(math.clamp((get()-min)/(max-min),0,1),0,1,0)
            fill.BackgroundColor3 = Color3.fromRGB(0,200,120)
            fill.BorderSizePixel = 0
            fill.Parent = bar
            y = y + 18
            local dr = false
            bar.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dr = true end end)
            UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then dr = false end end)
            UIS.InputChanged:Connect(function(i)
                if dr and i.UserInputType == Enum.UserInputType.MouseMovement then
                    local mx = i.Position.X - bar.AbsolutePosition.X
                    local pct = math.clamp(mx / math.max(bar.AbsoluteSize.X,1), 0, 1)
                    local val = min + (max - min) * pct
                    set(val)
                    fill.Size = UDim2.new(pct,0,1,0)
                    l.Text = label .. ": " .. string.format("%.1f", val)
                end
            end)
        end

        addToggle("ESP",        function() return Config.ESP.Enabled end,      function(v) Config.ESP.Enabled = v end)
        addToggle("Aimbot",     function() return Config.Aimbot.Enabled end,   function(v) Config.Aimbot.Enabled = v end)
        addToggle("Skeleton",   function() return Config.Skeleton.Enabled end, function(v) Config.Skeleton.Enabled = v end)
        addToggle("Item ESP",   function() return Config.ItemESP.Enabled end,  function(v) Config.ItemESP.Enabled = v end)
        addToggle("Silent Aim", function() return Config.Silent.Enabled end,   function(v)
            Config.Silent.Enabled = v
            if v then Silent.enable() else Silent.disable() end
        end)
        addToggle("TriggerBot", function() return Config.Trigger.Enabled end,  function(v) Config.Trigger.Enabled = v end)
        addSlider("Aimbot FOV", 10, 400, function() return Config.Aimbot.FOV end, function(v) Config.Aimbot.FOV = v end)
        addSlider("Smoothness", 0.05, 1, function() return Config.Aimbot.Smoothness end, function(v) Config.Aimbot.Smoothness = v end)
        addSlider("MaxRange", 50, 1000, function() return Config.Aimbot.MaxRange end, function(v) Config.Aimbot.MaxRange = v end)

        local save = Instance.new("TextButton")
        save.Size = UDim2.new(0.5,-15,0,30)
        save.Position = UDim2.new(0,10,1,-40)
        save.BackgroundColor3 = Color3.fromRGB(0,130,90)
        save.Text = "Save"
        save.TextColor3 = Color3.new(1,1,1)
        save.Font = Enum.Font.GothamBold
        save.Parent = frame
        local load = save:Clone()
        load.Position = UDim2.new(0.5,5,1,-40)
        load.Text = "Load"
        load.Parent = frame
        save.MouseButton1Click:Connect(function() ConfigIO.save(Config) end)
        load.MouseButton1Click:Connect(function() ConfigIO.load(Config) end)
        return gui
    end
    return M
end)()

local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
repeat task.wait() until Players.LocalPlayer.Character

Silent.setConfig(Config.Silent)
if Config.Silent.Enabled then Silent.enable() else Silent.disable() end

local mouseDown = false
UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.UserInputType == Config.Aimbot.Key then mouseDown = true end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Config.Aimbot.Key then mouseDown = false end
end)

local lastScan = 0
RunService.RenderStepped:Connect(function()
    if Config.ESP.Enabled then
        for _, e in ipairs(PlayersLib.getTargets(Config.ESP)) do Render.drawPlayer(e, Config.ESP) end
    else Render.clearAll() end
    if Config.Skeleton.Enabled then
        for _, e in ipairs(PlayersLib.getTargets(Config.ESP)) do Skeleton.draw(e, Config.ESP) end
    else Skeleton.clearAll() end
    local now = tick()
    if now - lastScan >= (Config.ItemESP.ScanInterval or 1) then
        lastScan = now; ItemESP.scan(Config.ItemESP)
    end
    ItemESP.draw(Config.ItemESP)
    Aimbot.tick(Config.Aimbot, mouseDown)
    Aimbot.drawFOV(Config.Aimbot)
    Trigger.tick(Config.Trigger)
end)

Menu.build(Config)
print("[DDS_Roblox] Loaded (full)")

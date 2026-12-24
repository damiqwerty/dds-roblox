local Camera = require(script.Parent.camera)
local Render = {}

local espObjects = {}

local function newDraw(class, props)
    if not Drawing then return nil end
    local obj = Drawing.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    return obj
end

local function clearFor(plr)
    local set = espObjects[plr]
    if not set then return end
    for _, obj in pairs(set) do
        if obj and obj.Remove then obj:Remove() end
    end
    espObjects[plr] = nil
end

function Render.clearAll()
    for plr in pairs(espObjects) do clearFor(plr) end
end

function Render.drawPlayer(entry, cfg)
    local plr, char, hrp, hum, dist = entry.player, entry.char, entry.hrp, entry.hum, entry.dist
    local set = espObjects[plr] or {}
    espObjects[plr] = set

    local head = char:FindFirstChild("Head")
    if not head then return end

    local headPos = Camera.worldToScreen(head.Position + Vector3.new(0, 0.5, 0))
    local footPos = Camera.worldToScreen(hrp.Position - Vector3.new(0, 3, 0))
    if not headPos or not footPos then
        for _, obj in pairs(set) do
            if obj.Visible ~= nil then obj.Visible = false end
        end
        return
    end

    local height = math.abs(footPos.Y - headPos.Y)
    local width  = height * 0.55
    local top    = Vector2.new(headPos.X - width / 2, headPos.Y)
    local bottom = Vector2.new(footPos.X - width / 2, footPos.Y)

    local color = cfg.EnemyColor
    if cfg.TeamCheck and plr.Team == game:GetService("Players").LocalPlayer.Team then
        color = cfg.TeamColor
    end

    if cfg.Box then
        set.box = set.box or newDraw("Square", {})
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
        set.name = set.name or newDraw("Text", {})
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
        local pct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
        set.hpBg = set.hpBg or newDraw("Square", {})
        if set.hpBg then
            set.hpBg.Size = Vector2.new(3, height)
            set.hpBg.Position = Vector2.new(top.X - 6, top.Y)
            set.hpBg.Color = Color3.fromRGB(40, 40, 40)
            set.hpBg.Filled = true
            set.hpBg.Visible = true
        end
        set.hp = set.hp or newDraw("Square", {})
        if set.hp then
            set.hp.Size = Vector2.new(3, height * pct)
            set.hp.Position = Vector2.new(top.X - 6, top.Y + height * (1 - pct))
            set.hp.Color = Color3.fromRGB(0, 255, 0)
            set.hp.Filled = true
            set.hp.Visible = true
        end
    end

    if cfg.Distance then
        set.dist = set.dist or newDraw("Text", {})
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
        set.tracer = set.tracer or newDraw("Line", {})
        if set.tracer then
            set.tracer.From = Vector2.new(vs.X / 2, vs.Y)
            set.tracer.To   = Vector2.new(headPos.X, headPos.Y)
            set.tracer.Color = color
            set.tracer.Thickness = 1
            set.tracer.Visible = true
        end
    end

    if cfg.Snapline then
        local vs = Camera.viewportSize()
        set.snap = set.snap or newDraw("Line", {})
        if set.snap then
            set.snap.From = Vector2.new(vs.X / 2, vs.Y / 2)
            set.snap.To   = Vector2.new(headPos.X, headPos.Y)
            set.snap.Color = color
            set.snap.Thickness = 1
            set.snap.Visible = true
        end
    end
end

return Render

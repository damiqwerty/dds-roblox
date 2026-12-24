local Camera = require(script.Parent.camera)
local PlayersLib = require(script.Parent.players)
local Visibility = require(script.Parent.visibility)

local Aimbot = {}

function Aimbot.getBestTarget(cfg)
    local center = Vector2.new(Camera.viewportSize().X / 2, Camera.viewportSize().Y / 2)
    local targets = PlayersLib.getTargets({
        TeamCheck   = cfg.TeamCheck,
        MaxDistance = cfg.MaxRange,
    })

    local best, bestDist = nil, cfg.FOV
    for _, entry in ipairs(targets) do
        local part = entry.char:FindFirstChild(cfg.HitPart)
            or entry.char:FindFirstChild("Head")
            or entry.hrp
        if part then
            if (not cfg.VisibleOnly) or Visibility.check(part) then
                local sp = Camera.worldToScreen(part.Position)
                if sp then
                    local d = (sp - center).Magnitude
                    if d < bestDist then
                        bestDist = d
                        best = { entry = entry, part = part, screen = sp }
                    end
                end
            end
        end
    end
    return best
end

function Aimbot.smoothMove(targetPos, smoothness)
    local cam = Camera.get()
    if not cam then return end
    local current = cam.CFrame
    local desired = CFrame.new(current.Position, targetPos)
    cam.CFrame = current:Lerp(desired, smoothness)
end

function Aimbot.tick(cfg, mouseDown)
    if not cfg.Enabled or not mouseDown then return end
    local target = Aimbot.getBestTarget(cfg)
    if target then
        Aimbot.smoothMove(target.part.Position, cfg.Smoothness)
    end
end

function Aimbot.drawFOV(cfg)
    if not cfg.ShowFOV or not Drawing then return end
    Aimbot._fovCircle = Aimbot._fovCircle or Drawing.new("Circle")
    local c = Aimbot._fovCircle
    local vs = Camera.viewportSize()
    c.Position = Vector2.new(vs.X / 2, vs.Y / 2)
    c.Radius = cfg.FOV
    c.Color = cfg.FOVColor
    c.Thickness = 1
    c.Filled = false
    c.Visible = cfg.Enabled
end

return Aimbot

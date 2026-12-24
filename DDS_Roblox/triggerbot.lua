local Camera = require(script.Parent.camera)
local PlayersLib = require(script.Parent.players)
local Trigger = {}

local lastShot = 0

function Trigger.tick(cfg)
    if not cfg.Enabled then return end
    local now = tick()
    if now - lastShot < cfg.Cooldown then return end

    local center = Vector2.new(Camera.viewportSize().X / 2, Camera.viewportSize().Y / 2)
    local targets = PlayersLib.getTargets({
        TeamCheck = cfg.TeamCheck,
        MaxDistance = cfg.MaxRange,
    })
    for _, e in ipairs(targets) do
        local part = e.char:FindFirstChild(cfg.HitPart) or e.char:FindFirstChild("Head") or e.hrp
        if part then
            local sp = Camera.worldToScreen(part.Position)
            if sp and (sp - center).Magnitude <= cfg.Radius then
                local vim = game:GetService("VirtualInputManager")
                vim:SendMouseButtonEvent(center.X, center.Y, 0, true, game, 1)
                task.wait(0.01)
                vim:SendMouseButtonEvent(center.X, center.Y, 0, false, game, 1)
                lastShot = now
                return
            end
        end
    end
end

return Trigger

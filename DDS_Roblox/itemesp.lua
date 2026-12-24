local Camera = require(script.Parent.camera)
local ItemESP = {}

local tracked = {}

local function isTarget(inst, cfg)
    if not inst:IsA("BasePart") then return false end
    local lpc = game.Players.LocalPlayer.Character
    if lpc and inst:IsDescendantOf(lpc) then return false end
    for _, name in ipairs(cfg.Names) do
        if string.find(string.lower(inst.Name), string.lower(name), 1, true) then
            return true
        end
    end
    return false
end

function ItemESP.scan(cfg)
    if not cfg.Enabled then return end
    for _, inst in ipairs(workspace:GetDescendants()) do
        if isTarget(inst, cfg) then
            if not tracked[inst] and Drawing then
                tracked[inst] = {
                    box  = Drawing.new("Square"),
                    text = Drawing.new("Text"),
                }
            end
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

function ItemESP.draw(cfg)
    if not Drawing then return end
    for inst, objs in pairs(tracked) do
        if not cfg.Enabled then
            if objs.box then objs.box.Visible = false end
            if objs.text then objs.text.Visible = false end
        else
            local sp = inst.Parent and Camera.worldToScreen(inst.Position)
            if sp then
                objs.box.Size = Vector2.new(30, 30)
                objs.box.Position = Vector2.new(sp.X - 15, sp.Y - 15)
                objs.box.Color = cfg.Color
                objs.box.Thickness = 1
                objs.box.Filled = false
                objs.box.Visible = true

                objs.text.Text = inst.Name
                objs.text.Size = 12
                objs.text.Color = cfg.Color
                objs.text.Position = Vector2.new(sp.X - 15, sp.Y + 18)
                objs.text.Center = true
                objs.text.Visible = true
            else
                objs.box.Visible = false
                objs.text.Visible = false
            end
        end
    end
end

return ItemESP

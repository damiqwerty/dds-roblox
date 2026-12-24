local Camera = require(script.Parent.camera)
local Skeleton = {}

local drawCache = {}
local BONE_COUNT = 14

local function clear(plr)
    local set = drawCache[plr]
    if not set then return end
    for _, o in pairs(set) do
        if o and o.Remove then o:Remove() end
    end
    drawCache[plr] = nil
end

function Skeleton.clearAll()
    for plr in pairs(drawCache) do clear(plr) end
end

function Skeleton.draw(entry, cfg)
    if not Drawing then return end
    local plr, char = entry.player, entry.char
    local set = drawCache[plr]
    if not set then
        set = {}
        drawCache[plr] = set
        for i = 1, BONE_COUNT do
            set[i] = Drawing.new("Line")
        end
    end

    local color = cfg.EnemyColor
    if cfg.TeamCheck and plr.Team == game:GetService("Players").LocalPlayer.Team then
        color = cfg.TeamColor
    end

    local links = {
        { "Head", "UpperTorso" },
        { "UpperTorso", "LowerTorso" },
        { "UpperTorso", "LeftUpperArm" },
        { "UpperTorso", "RightUpperArm" },
        { "LeftUpperArm", "LeftLowerArm" },
        { "LeftLowerArm", "LeftHand" },
        { "RightUpperArm", "RightLowerArm" },
        { "RightLowerArm", "RightHand" },
        { "LowerTorso", "LeftUpperLeg" },
        { "LowerTorso", "RightUpperLeg" },
        { "LeftUpperLeg", "LeftLowerLeg" },
        { "LeftLowerLeg", "LeftFoot" },
        { "RightUpperLeg", "RightLowerLeg" },
        { "RightLowerLeg", "RightFoot" },
    }

    for i = 1, BONE_COUNT do
        local line = set[i]
        local link = links[i]
        local a = link[1] and char:FindFirstChild(link[1])
        local b = link[2] and char:FindFirstChild(link[2])
        if a and b then
            local s1 = Camera.worldToScreen(a.Position)
            local s2 = Camera.worldToScreen(b.Position)
            if s1 and s2 then
                line.From = s1
                line.To = s2
                line.Color = color
                line.Thickness = 1
                line.Visible = true
            else
                line.Visible = false
            end
        else
            line.Visible = false
        end
    end
end

return Skeleton

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local PlayersLib = {}

function PlayersLib.getCharacter(plr)
    local char = plr.Character
    if not char then return nil end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return nil end
    return char, hrp, hum
end

function PlayersLib.isSameTeam(plr)
    if plr == LocalPlayer then return true end
    local lpTeam = LocalPlayer.Team
    if lpTeam and plr.Team == lpTeam then return true end
    return false
end

function PlayersLib.distance(hrp)
    local lchar = LocalPlayer.Character
    local lhrp = lchar and lchar:FindFirstChild("HumanoidRootPart")
    if not lhrp then return math.huge end
    return (hrp.Position - lhrp.Position).Magnitude
end

function PlayersLib.getTargets(cfg)
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer then
            local char, hrp, hum = PlayersLib.getCharacter(plr)
            if char then
                local skip = false
                if cfg.TeamCheck and PlayersLib.isSameTeam(plr) then
                    skip = true
                end
                if cfg.MaxDistance and PlayersLib.distance(hrp) > cfg.MaxDistance then
                    skip = true
                end
                if not skip then
                    table.insert(list, {
                        player = plr,
                        char   = char,
                        hrp    = hrp,
                        hum    = hum,
                        dist   = PlayersLib.distance(hrp),
                    })
                end
            end
        end
    end
    return list
end

return PlayersLib

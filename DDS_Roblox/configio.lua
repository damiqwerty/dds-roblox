local ConfigIO = {}
local FILE = "DDS_Roblox_config.json"

local function supportsFS()
    return writefile and readfile and isfile
end

function ConfigIO.save(cfg)
    if not supportsFS() then return false end
    local data = {
        ESP = {
            Enabled = cfg.ESP.Enabled,
            Box = cfg.ESP.Box,
            Tracer = cfg.ESP.Tracer,
            MaxDistance = cfg.ESP.MaxDistance,
        },
        Aimbot = {
            Enabled = cfg.Aimbot.Enabled,
            FOV = cfg.Aimbot.FOV,
            Smoothness = cfg.Aimbot.Smoothness,
            MaxRange = cfg.Aimbot.MaxRange,
        },
        Skeleton = { Enabled = cfg.Skeleton.Enabled },
        ItemESP = { Enabled = cfg.ItemESP.Enabled },
        Silent = { Enabled = cfg.Silent.Enabled },
        Trigger = { Enabled = cfg.Trigger.Enabled, Radius = cfg.Trigger.Radius },
    }
    local ok = pcall(function()
        writefile(FILE, game:GetService("HttpService"):JSONEncode(data))
    end)
    return ok
end

function ConfigIO.load(cfg)
    if not supportsFS() then return false end
    if not isfile(FILE) then return false end
    local ok, data = pcall(function()
        return game:GetService("HttpService"):JSONDecode(readfile(FILE))
    end)
    if not ok or not data then return false end
    for section, vals in pairs(data) do
        if cfg[section] then
            for k, v in pairs(vals) do
                cfg[section][k] = v
            end
        end
    end
    return true
end

return ConfigIO

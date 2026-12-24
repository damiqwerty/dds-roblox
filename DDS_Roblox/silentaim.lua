local Camera = require(script.Parent.camera)
local PlayersLib = require(script.Parent.players)

local Silent = {}
local enabled = false
local cfgRef = nil

local function getTargetPosition(cfg)
    if not cfg then return nil end
    local targets = PlayersLib.getTargets({
        TeamCheck = cfg.TeamCheck,
        MaxDistance = cfg.MaxRange,
    })
    local center = Vector2.new(Camera.viewportSize().X / 2, Camera.viewportSize().Y / 2)
    local best, bestDist = nil, cfg.FOV
    for _, e in ipairs(targets) do
        local part = e.char:FindFirstChild(cfg.HitPart) or e.char:FindFirstChild("Head") or e.hrp
        if part then
            local sp = Camera.worldToScreen(part.Position)
            if sp then
                local d = (sp - center).Magnitude
                if d < bestDist then
                    bestDist = d
                    best = part
                end
            end
        end
    end
    return best and best.Position or nil
end

local function hookNamecall()
    if not getrawmetatable or not setreadonly then return end
    local mt = getrawmetatable(game)
    if not mt then return end
    local oldNamecall = mt.__namecall
    setreadonly(mt, false)
    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        if enabled and (method == "FireServer" or method == "InvokeServer") then
            local args = { ... }
            local target = getTargetPosition(cfgRef)
            if target then
                local changed = false
                for i, v in ipairs(args) do
                    if typeof(v) == "CFrame" then
                        args[i] = CFrame.new(target)
                        changed = true
                    elseif typeof(v) == "Vector3" then
                        args[i] = target
                        changed = true
                    end
                end
                if changed then
                    return oldNamecall(self, table.unpack(args))
                end
            end
        end
        return oldNamecall(self, ...)
    end)
    setreadonly(mt, true)
end

local function hookMouseHit()
    if not hookmetamethod then return end
    local old
    old = hookmetamethod(game, "__index", function(self, key)
        if enabled and key == "Hit" and tostring(self) == "Mouse" then
            local target = getTargetPosition(cfgRef)
            if target then
                return CFrame.new(target)
            end
        end
        return old(self, key)
    end)
end

hookNamecall()
hookMouseHit()

function Silent.setConfig(cfg) cfgRef = cfg end
function Silent.enable() enabled = true end
function Silent.disable() enabled = false end

return Silent

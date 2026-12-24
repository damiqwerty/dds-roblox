local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
repeat task.wait() until LocalPlayer.Character

local Config     = require(script.config)
local Render     = require(script.lib.render)
local PlayersLib = require(script.lib.players)
local Aimbot     = require(script.lib.aimbot)
local Skeleton   = require(script.lib.skeleton)
local ItemESP    = require(script.lib.itemesp)
local Silent     = require(script.lib.silentaim)
local Trigger    = require(script.lib.triggerbot)
local Menu       = require(script.ui.menu)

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
        for _, e in ipairs(PlayersLib.getTargets(Config.ESP)) do
            Render.drawPlayer(e, Config.ESP)
        end
    else
        Render.clearAll()
    end

    if Config.Skeleton.Enabled then
        for _, e in ipairs(PlayersLib.getTargets(Config.ESP)) do
            Skeleton.draw(e, Config.ESP)
        end
    else
        Skeleton.clearAll()
    end

    local now = tick()
    if now - lastScan >= (Config.ItemESP.ScanInterval or 1) then
        lastScan = now
        ItemESP.scan(Config.ItemESP)
    end
    ItemESP.draw(Config.ItemESP)

    Aimbot.tick(Config.Aimbot, mouseDown)
    Aimbot.drawFOV(Config.Aimbot)
    Trigger.tick(Config.Trigger)
end)

Menu.build(Config)
print("[DDS_Roblox] Loaded (full)")

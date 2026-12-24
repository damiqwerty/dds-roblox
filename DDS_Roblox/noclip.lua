local RunService = game:GetService("RunService")
local Noclip = {}
local conn

function Noclip.enable()
    if conn then return end
    conn = RunService.Stepped:Connect(function()
        local char = game.Players.LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
end

function Noclip.disable()
    if conn then
        conn:Disconnect()
        conn = nil
    end
end

return Noclip

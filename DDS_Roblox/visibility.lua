local Visibility = {}

function Visibility.check(targetPart)
    local cam = workspace.CurrentCamera
    if not cam then return true end
    local origin = cam.CFrame.Position
    local dir = targetPart.Position - origin
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    local char = game.Players.LocalPlayer.Character
    params.FilterDescendantsInstances = char and { char } or {}
    local result = workspace:Raycast(origin, dir, params)
    if not result then return true end
    return result.Instance:IsDescendantOf(targetPart.Parent)
end

return Visibility

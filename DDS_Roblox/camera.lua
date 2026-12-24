local Workspace = game:GetService("Workspace")
local Camera = {}

function Camera.get()
    return Workspace.CurrentCamera
end

function Camera.worldToScreen(vec3)
    local cam = Camera.get()
    if not cam then return nil end
    local screen, onScreen = cam:WorldToViewportPoint(vec3)
    if not onScreen then return nil end
    return Vector2.new(screen.X, screen.Y)
end

function Camera.viewportSize()
    local cam = Camera.get()
    return cam and cam.ViewportSize or Vector2.new(1920, 1080)
end

return Camera

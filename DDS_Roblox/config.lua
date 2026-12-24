local Config = {}

Config.ESP = {
    Enabled     = true,
    Box         = true,
    Name        = true,
    Health      = true,
    Distance    = true,
    Tracer      = true,
    Snapline    = true,
    TeamCheck   = true,
    MaxDistance = 500,
    BoxColor    = Color3.fromRGB(0, 255, 120),
    TeamColor   = Color3.fromRGB(80, 160, 255),
    EnemyColor  = Color3.fromRGB(255, 60, 60),
    TextSize    = 14,
}

Config.Aimbot = {
    Enabled    = true,
    Key        = Enum.UserInputType.MouseButton2,
    FOV        = 120,
    Smoothness = 0.25,
    TeamCheck  = true,
    RangeCheck = true,
    MaxRange   = 400,
    VisibleOnly = true,
    HitPart    = "Head",
    ShowFOV    = true,
    FOVColor   = Color3.fromRGB(255, 255, 255),
}

Config.Skeleton = {
    Enabled = true,
}

Config.ItemESP = {
    Enabled      = true,
    Names        = { "Gun", "Weapon", "Ammo", "Pickup", "Item", "Loot", "Health", "Armor" },
    Color        = Color3.fromRGB(255, 220, 0),
    ScanInterval = 1.0,
}

Config.Silent = {
    Enabled   = false,
    TeamCheck = true,
    FOV       = 150,
    MaxRange  = 400,
    HitPart   = "Head",
}

Config.Trigger = {
    Enabled   = false,
    Radius    = 12,
    Cooldown  = 0.08,
    TeamCheck = true,
    MaxRange  = 300,
    HitPart   = "Head",
}

return Config

local lastScan = 0

function ItemESP.scan(cfg)
    if not cfg.Enabled then return end
    local now = tick()
    if now - lastScan < 5 then return end
    lastScan = now

    local seen = {}

    for _, top in ipairs(workspace:GetChildren()) do
        if top:IsA("BasePart") and isTarget(top, cfg) then
            seen[top] = true
        elseif top:IsA("Model") or top:IsA("Folder") then
            for _, child in ipairs(top:GetChildren()) do
                if child:IsA("BasePart") and isTarget(child, cfg) then
                    seen[child] = true
                end
            end
        end
    end

    for inst in pairs(tracked) do
        if not seen[inst] then
            if tracked[inst].box then tracked[inst].box:Remove() end
            if tracked[inst].text then tracked[inst].text:Remove() end
            tracked[inst] = nil
        end
    end
    for inst in pairs(seen) do
        if not tracked[inst] and Drawing then
            tracked[inst] = { box = Drawing.new("Square"), text = Drawing.new("Text") }
        end
    end
end

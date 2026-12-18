-- ============================================
-- Разведка: показывает имена всех объектов рядом
-- Зажми R — в консоль выводится список объектов
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local RADIUS = 60
local INTERVAL = 1.0
local lastScan = 0
local conn = nil

local function getPos(obj)
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Model") then
        local ok, p = pcall(function() return obj:GetPivot().Position end)
        if ok then return p end
    end
    return nil
end

local function scan()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local rp = root.Position

    warn("===== SCAN =====")
    local seen = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj == char or obj:IsDescendantOf(char) then continue end
        local pos = getPos(obj)
        if not pos then continue end
        if (pos - rp).Magnitude > RADIUS then continue end

        local key = obj.Name .. "|" .. obj.ClassName
        if not seen[key] then
            seen[key] = true
            local dist = math.floor((pos - rp).Magnitude)
            warn(string.format("[%dm] %s | Class: %s | Path: %s",
                dist, obj.Name, obj.ClassName, obj:GetFullName()))
        end
    end
    warn("===== END =====")
end

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.R then
        if conn then return end
        conn = RunService.Heartbeat:Connect(function()
            local now = tick()
            if now - lastScan >= INTERVAL then
                lastScan = now
                pcall(scan)
            end
        end)
        warn("[Recon] ON")
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.R then
        if conn then conn:Disconnect() conn = nil end
        warn("[Recon] OFF")
    end
end)

warn("[Recon] Loaded. Hold R near presents.")
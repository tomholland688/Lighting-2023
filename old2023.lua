-- OLD LIGHTING 2023 V8 (ANTI-FLICKER SUN-GAP SHADOW)
-- DELTA EXECUTOR

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local player = Players.LocalPlayer

-- 0. MATIKAN LOOP LAMA JIKA SCRIPT DIJALANKAN ULANG
local env = (typeof(getgenv) == "function" and getgenv()) or _G
if env.Old2023Heartbeat then
    env.Old2023Heartbeat:Disconnect()
    env.Old2023Heartbeat = nil
end
if env.Old2023ModifiedParts then
    for part, data in pairs(env.Old2023ModifiedParts) do
        if part and part.Parent then
            part.CastShadow = data.orig
        end
    end
    table.clear(env.Old2023ModifiedParts)
end

-- 1. HAPUS EFEK LAMA
for _, v in ipairs(Lighting:GetChildren()) do
    if v.Name == "Old2023Color"
    or v.Name == "Old2023Bloom"
    or v.Name == "Old2023SunRays" then
        v:Destroy()
    end
end

local oldShadow = Workspace:FindFirstChild("Old2023IndoorShadow")
if oldShadow then
    oldShadow:Destroy()
end

-- 2. SET TECHNOLOGY KE FUTURE
if typeof(sethiddenproperty) == "function" then
    pcall(function()
        sethiddenproperty(Lighting, "Technology", Enum.Technology.Future)
    end)
else
    pcall(function()
        Lighting.Technology = Enum.Technology.Future
    end)
end

-- 3. SETTING LIGHTING 2023
Lighting.GlobalShadows = true
Lighting.Brightness = 1.6
Lighting.ClockTime = 14
Lighting.ExposureCompensation = -0.15

Lighting.Ambient = Color3.fromRGB(70, 72, 78)
Lighting.OutdoorAmbient = Color3.fromRGB(95, 100, 110)

Lighting.EnvironmentDiffuseScale = 0.5
Lighting.EnvironmentSpecularScale = 0.55
Lighting.ShadowSoftness = 0.25

-- 4. COLOR CORRECTION
local color = Instance.new("ColorCorrectionEffect")
color.Name = "Old2023Color"
color.Brightness = -0.02
color.Contrast = 0.14
color.Saturation = 0.05
color.Parent = Lighting

-- 5. BLOOM
local bloom = Instance.new("BloomEffect")
bloom.Name = "Old2023Bloom"
bloom.Intensity = 0.65
bloom.Size = 24
bloom.Threshold = 1.2
bloom.Parent = Lighting

-- 6. SUNRAYS HALUS
local sunRays = Instance.new("SunRaysEffect")
sunRays.Name = "Old2023SunRays"
sunRays.Intensity = 0.05
sunRays.Spread = 0.6
sunRays.Parent = Lighting

-- 7. AKTIFKAN SHADOW PADA LAMPU RUANGAN
local function enableLightShadow(obj)
    if obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
        pcall(function()
            obj.Shadows = true
        end)
    end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    enableLightShadow(obj)
end
Workspace.DescendantAdded:Connect(enableLightShadow)

-- 8. CHARACTER CAST SHADOW
local function setupCharacter(char)
    for _, obj in ipairs(char:GetDescendants()) do
        if obj:IsA("BasePart") then
            obj.CastShadow = true
        end
    end

    char.DescendantAdded:Connect(function(obj)
        if obj:IsA("BasePart") then
            obj.CastShadow = true
        end
    end)
end

if player.Character then
    setupCharacter(player.Character)
end
player.CharacterAdded:Connect(setupCharacter)

-- 9. CELAH CAHAYA ANTI-KEDIP (DENGAN JEDA PEMULIHAN 1.5 DETIK)
local modifiedParts = {} -- [BasePart] = { orig = bool, lastSeen = number }
env.Old2023ModifiedParts = modifiedParts

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true

local CHECK_INTERVAL = 0.1 -- Cek setiap 0.1 detik agar ringan dan stabil
local RESTORE_DELAY = 1.5  -- Tunggu 1.5 detik sebelum menutup atap lagi (anti kedip)
local lastCheck = 0

env.Old2023Heartbeat = RunService.Heartbeat:Connect(function()
    local now = os.clock()
    if now - lastCheck < CHECK_INTERVAL then return end
    lastCheck = now

    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local sunDir = Lighting:GetSunDirection()
    if sunDir.Y > 0.05 then
        local origin = root.Position + Vector3.new(0, 2.5, 0)
        local ignoreList = { char }

        for _ = 1, 5 do
            rayParams.FilterDescendantsInstances = ignoreList
            local result = Workspace:Raycast(origin, sunDir * 250, rayParams)
            if not result then
                break
            end

            local hitPart = result.Instance
            if hitPart:IsA("BasePart") and result.Position.Y > root.Position.Y + 2.5 then
                -- Abaikan objek transparan penuh
                if hitPart.Transparency < 0.95 then
                    if modifiedParts[hitPart] == nil then
                        modifiedParts[hitPart] = {
                            orig = hitPart.CastShadow,
                            lastSeen = now
                        }
                    else
                        modifiedParts[hitPart].lastSeen = now
                    end
                    if hitPart.CastShadow ~= false then
                        hitPart.CastShadow = false
                    end
                end
            end

            table.insert(ignoreList, hitPart)
        end
    end

    -- Pulihkan atap hanya setelah tidak menghalangi selama >= RESTORE_DELAY detik
    for part, data in pairs(modifiedParts) do
        if not part or not part.Parent then
            modifiedParts[part] = nil
        elseif (now - data.lastSeen) >= RESTORE_DELAY then
            part.CastShadow = data.orig
            modifiedParts[part] = nil
        end
    end
end)

print("OLD LIGHTING 2023 V8 (ANTI-FLICKER) ACTIVATED")

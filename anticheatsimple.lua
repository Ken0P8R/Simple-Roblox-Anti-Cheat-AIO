--[[
 SCRIPT ANTI CHEAT + AFK + ALT-TAB (ALL-IN-ONE)
Tempat: LocalScript di StarterPlayerScripts

- Catatan: Efektif hanya di PC/Laptop (beberapa fitur tidak jalan di HP)
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoidRootPart = character:WaitForChild("HumanoidRootPart")

-- Buat GUI Peringatan
local warningGui = Instance.new("ScreenGui")
warningGui.Name = "SystemWarningGui"
warningGui.ResetOnSpawn = false
warningGui.Parent = player:WaitForChild("PlayerGui")

local warningLabel = Instance.new("TextLabel")
warningLabel.Size = UDim2.new(0.6, 0, 0.1, 0)
warningLabel.Position = UDim2.new(0.2, 0, 0.4, 0)
warningLabel.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
warningLabel.TextColor3 = Color3.new(1, 1, 1)
warningLabel.TextScaled = true
warningLabel.Font = Enum.Font.SourceSansBold
warningLabel.Visible = false
warningLabel.Parent = warningGui

-- Configurable Settings
local afkKickDelay = 120 -- Detik tidak aktif = kick
local altTabKickDelay = 60
local maxSpeed = 60 -- studs/detik

-- Variabel Kontrol
local lastInputTime = tick()
local focusLostTime = 0
local altTabDetected = false

-- Deteksi Input (untuk AFK)
UserInputService.InputBegan:Connect(function()
    lastInputTime = tick()
end)

-- Deteksi ALT+TAB
UserInputService.WindowFocusReleased:Connect(function()
    altTabDetected = true
    focusLostTime = tick()
    warningLabel.Text = "⚠ Kamu keluar dari game! Kembali dalam 60 detik atau akan dikeluarkan."
    warningLabel.Visible = true
end)

UserInputService.WindowFocused:Connect(function()
    altTabDetected = false
    warningLabel.Visible = false
end)

-- Deteksi Speed Hack
local lastPosition = humanoidRootPart.Position
RunService.Heartbeat:Connect(function(deltaTime)
    local currentPosition = humanoidRootPart.Position
    local distance = (currentPosition - lastPosition).Magnitude
    local speed = distance / deltaTime

    if speed > maxSpeed then
        warningLabel.Text = "Cheat terdeteksi! (Kecepatan mencurigakan)"
        warningLabel.Visible = true
        wait(2)
        player:Kick("Dikeluarkan karena kecurangan kecepatan (speed hack).")
    end

    lastPosition = currentPosition
end)

-- Loop Cek AFK dan ALT+TAB
while true do
    wait(1)
    local currentTime = tick()

    -- Cek AFK
    if currentTime - lastInputTime >= afkKickDelay then
        warningLabel.Text = "Kamu telah dikeluarkan karena AFK terlalu lama."
        warningLabel.Visible = true
        wait(2)
        player:Kick("Kamu dikeluarkan karena AFK terlalu lama (tidak ada input selama 2 menit).")
        break
    end

    -- Cek ALT+TAB
    if altTabDetected and (currentTime - focusLostTime >= altTabKickDelay) then
        warningLabel.Text = "Kamu dikeluarkan karena keluar dari game terlalu lama."
        wait(2)
        player:Kick("Dikeluarkan karena tidak fokus ke game (ALT+TAB atau minimize terlalu lama).")
        break
    end
end

-- NtoyScript | Drag Drive Simulator
-- Starter template (executor-agnostic)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- Fallback global environment agar aman di berbagai executor
local env = (type(getgenv) == "function" and getgenv()) or _G

-- Hentikan instance lama jika script dijalankan ulang
if env.NtoyScript and type(env.NtoyScript.Cleanup) == "function" then
    pcall(env.NtoyScript.Cleanup)
end

local state = {
    autoSpawn = false,
    delaySeconds = 2,
    running = true,
}

-- Tentukan parent UI yang paling aman
local function getUiParent()
    if type(gethui) == "function" then
        local ok, ui = pcall(gethui)
        if ok and ui then
            return ui
        end
    end
    local okCore = pcall(function()
        return CoreGui.Name
    end)
    if okCore then
        return CoreGui
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Buat UI sederhana
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "NtoyScriptUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = getUiParent()

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 230, 0, 125)
frame.Position = UDim2.new(0, 20, 0.5, -62)
frame.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true
frame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -16, 0, 30)
title.Position = UDim2.new(0, 8, 0, 6)
title.BackgroundTransparency = 1
title.Text = "NtoyScript - Drag Drive"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = frame

local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(1, -16, 0, 36)
toggleBtn.Position = UDim2.new(0, 8, 0, 44)
toggleBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 60)
toggleBtn.Text = "Auto Spawn Motor: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamSemibold
toggleBtn.TextSize = 13
toggleBtn.Parent = frame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 6)
btnCorner.Parent = toggleBtn

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, -16, 0, 24)
statusLabel.Position = UDim2.new(0, 8, 0, 88)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: Siap (perlu isi target remote)"
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 195)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 11
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = frame

-- TODO: Ganti fungsi ini dengan RemoteEvent / tombol GUI asli dari Drag Drive Simulator
-- Gunakan tools/inspect_drag_drive.lua untuk melihat nama remote/tombol yang benar.
local function spawnMotor()
    -- Contoh jika nanti ketemu RemoteEvent:
    -- local remote = ReplicatedStorage:FindFirstChild("NamaRemote", true)
    -- if remote and remote:IsA("RemoteEvent") then
    --     remote:FireServer("NamaMotor")
    -- end
    print("[NtoyScript] Menjalankan spawnMotor()...")
end

toggleBtn.MouseButton1Click:Connect(function()
    state.autoSpawn = not state.autoSpawn
    if state.autoSpawn then
        toggleBtn.Text = "Auto Spawn Motor: ON"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(46, 160, 67)
        statusLabel.Text = "Status: Auto Spawn berjalan"
    else
        toggleBtn.Text = "Auto Spawn Motor: OFF"
        toggleBtn.BackgroundColor3 = Color3.fromRGB(48, 48, 60)
        statusLabel.Text = "Status: Berhenti"
    end
end)

task.spawn(function()
    while state.running do
        if state.autoSpawn then
            local ok, err = pcall(spawnMotor)
            if not ok then
                warn("[NtoyScript] Error spawnMotor:", err)
            end
        end
        task.wait(state.delaySeconds)
    end
end)

env.NtoyScript = {
    State = state,
    Cleanup = function()
        state.running = false
        state.autoSpawn = false
        if screenGui then
            screenGui:Destroy()
        end
    end,
}

print("[NtoyScript] Berhasil dimuat!")

-- Jalankan script ini di Madium, lalu klik Spawn Motor 1 kali secara manual di dalam game.
-- Lihat Console (F9 / Madium Console) untuk melihat argumen SpawnCar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local spawnRemote = ReplicatedStorage:WaitForChild("SpawnCarEvents"):WaitForChild("SpawnCar")

local function formatArgs(...)
    local args = { ... }
    local out = {}
    for i = 1, select("#", ...) do
        local v = args[i]
        if typeof(v) == "table" then
            local parts = {}
            for k, val in pairs(v) do
                table.insert(parts, tostring(k) .. "=" .. tostring(val))
            end
            table.insert(out, "{" .. table.concat(parts, ", ") .. "}")
        else
            table.insert(out, "[" .. typeof(v) .. "] " .. tostring(v))
        end
    end
    return table.concat(out, " | ")
end

-- 1. Coba hook FireServer untuk menangkap argumen saat kamu klik spawn manual
if type(hookmetamethod) == "function" and type(getnamecallmethod) == "function" then
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if self == spawnRemote and method == "FireServer" then
            print("[Spy SpawnCar]", formatArgs(...))
        end
        return oldNamecall(self, ...)
    end)
    print("[NtoyScript Spy] Hook aktif! Silakan klik Spawn Motor 1x di game.")
else
    print("[NtoyScript Spy] hookmetamethod tidak tersedia di executor ini.")
end

-- 2. Cek isi UI Spawn di MainUI
local spawnUi = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("MainUI"):WaitForChild("Spawn")
print("--- Isi MainUI.Spawn ---")
for _, child in ipairs(spawnUi:GetDescendants()) do
    if child:IsA("TextLabel") or child:IsA("TextButton") then
        if child.Text ~= "" then
            print(child.ClassName, "->", child:GetFullName(), "| Text:", child.Text)
        end
    end
end

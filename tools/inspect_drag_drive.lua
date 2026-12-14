-- Jalankan script ini di Madium saat berada di dalam Drag Drive Simulator
-- Lalu buka Console (F9) untuk melihat nama RemoteEvent dan tombol GUI.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("========== [NtoyScript Inspector] ==========")
print("--- 1. RemoteEvent / RemoteFunction di ReplicatedStorage ---")
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        local n = obj.Name:lower()
        if n:find("spawn") or n:find("motor") or n:find("vehicle") or n:find("bike") or n:find("car") then
            print(obj.ClassName, "->", obj:GetFullName())
        end
    end
end

print("--- 2. Tombol Spawn di PlayerGui ---")
local pGui = Players.LocalPlayer:WaitForChild("PlayerGui")
for _, obj in ipairs(pGui:GetDescendants()) do
    if obj:IsA("TextButton") or obj:IsA("ImageButton") then
        local n = obj.Name:lower()
        local txt = (obj:IsA("TextButton") and obj.Text:lower()) or ""
        if n:find("spawn") or n:find("motor") or n:find("vehicle") or txt:find("spawn") then
            print(obj.ClassName, "->", obj:GetFullName(), "| Text:", (obj:IsA("TextButton") and obj.Text or "-"))
        end
    end
end
print("============================================")

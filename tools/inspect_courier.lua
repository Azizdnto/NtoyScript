-- NtoyScript | Courier / Delivery System Read-Only Inspector (Tanpa hook)
-- Jalankan setelah masuk team Courier lalu lihat Console (F9).

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

print("========== [NtoyScript Courier Inspector] ==========")
print("--- 1. ReplicatedStorage.Delivery System ---")
local delivSys = ReplicatedStorage:FindFirstChild("Delivery System")
if delivSys then
    for _, obj in ipairs(delivSys:GetDescendants()) do
        print(obj.ClassName, "->", obj:GetFullName())
    end
else
    print("(Delivery System tidak ditemukan di ReplicatedStorage)")
end

print("--- 2. UI Delivery / Courier di PlayerGui ---")
local pGui = Players.LocalPlayer:WaitForChild("PlayerGui")
for _, obj in ipairs(pGui:GetDescendants()) do
    local n = obj:GetFullName():lower()
    if n:find("deliver", 1, true) or n:find("courier", 1, true) or n:find("paket", 1, true) or n:find("cargo", 1, true) then
        if obj:IsA("ScreenGui") or obj:IsA("TextButton") or obj:IsA("ImageButton") or obj:IsA("TextLabel") then
            local txt = (obj:IsA("TextButton") or obj:IsA("TextLabel")) and obj.Text or "-"
            print(obj.ClassName, "->", obj:GetFullName(), "| Vis:", (obj:IsA("ScreenGui") and tostring(obj.Enabled) or tostring(obj.Visible)), "| Text:", txt)
        end
    end
end

print("--- 3. Objek Delivery / Courier / Prompt di Workspace ---")
for _, obj in ipairs(Workspace:GetDescendants()) do
    local n = obj.Name:lower()
    local full = obj:GetFullName():lower()
    if full:find("deliver", 1, true) or full:find("courier", 1, true) or full:find("paket", 1, true) or full:find("parcel", 1, true)
        or (obj:IsA("ProximityPrompt") and obj.Enabled and (n:find("deliver") or n:find("pick") or n:find("box") or n:find("cargo"))) then
        print(obj.ClassName, "->", obj:GetFullName())
    end
end
print("====================================================")

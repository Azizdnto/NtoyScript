-- NtoyScript | RideGO Read-Only Inspector (Tanpa hook)
-- Hanya membaca daftar Remote dan objek UI/Workspace tanpa hookmetamethod.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

print("========== [NtoyScript RideGO Inspector] ==========")
print("--- 1. Remote di ReplicatedStorage ---")
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        local n = obj:GetFullName():lower()
        if n:find("job") or n:find("ride") or n:find("order") or n:find("driver")
            or n:find("online") or n:find("accept") or n:find("pick") or n:find("drop")
            or n:find("deliver") or n:find("quest") or n:find("work") then
            print(obj.ClassName, "->", obj:GetFullName())
        end
    end
end

print("--- 2. UI RideGO / Job di PlayerGui ---")
local pGui = Players.LocalPlayer:WaitForChild("PlayerGui")
for _, obj in ipairs(pGui:GetDescendants()) do
    if obj:IsA("TextButton") or obj:IsA("ImageButton") then
        local n = obj:GetFullName():lower()
        local txt = (obj:IsA("TextButton") and obj.Text:lower()) or ""
        if n:find("ride") or n:find("job") or n:find("order") or n:find("online") or n:find("accept")
            or txt:find("online") or txt:find("accept") or txt:find("ridego") then
            print(obj.ClassName, "->", obj:GetFullName(), "| Text:", (obj:IsA("TextButton") and obj.Text or "-"))
        end
    end
end

print("--- 3. Marker di Workspace ---")
for _, obj in ipairs(Workspace:GetDescendants()) do
    local n = obj.Name:lower()
    if n:find("pickup") or n:find("dropoff") or n:find("passenger") or n:find("waypoint") or n:find("ridego") then
        print(obj.ClassName, "->", obj:GetFullName())
    end
end
print("===================================================")

-- NtoyScript | RideGO Detail Inspector (Read-Only, Tanpa Hook)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

print("========== [RideGO Detail] ==========")
local appFrame = Players.LocalPlayer:WaitForChild("PlayerGui")
    :WaitForChild("Phone")
    :WaitForChild("MainFrame")
    :WaitForChild("PhoneOutline")
    :WaitForChild("Screen")
    :WaitForChild("Main")
    :WaitForChild("MainScreen")
    :WaitForChild("Apps")
    :WaitForChild("RideGO")
    :WaitForChild("AppFrame")

print("--- 1. Elemen di RideGO.AppFrame ---")
for _, obj in ipairs(appFrame:GetDescendants()) do
    if obj:IsA("TextButton") or obj:IsA("ImageButton") or obj:IsA("TextLabel") or obj:IsA("LocalScript") then
        local txt = (obj:IsA("TextButton") or obj:IsA("TextLabel")) and obj.Text or "-"
        if txt ~= "" then
            print(obj.ClassName, "->", obj:GetFullName(), "| Text:", txt)
        else
            print(obj.ClassName, "->", obj:GetFullName())
        end
    end
end

print("--- 2. Remote lain di ReplicatedStorage ---")
for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
    if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
        local full = obj:GetFullName()
        local lower = full:lower()
        if not lower:find("dealership") and not lower:find("modification")
            and not lower:find("gang") and not lower:find("eventevents")
            and not lower:find("placement") and not lower:find("dailyquest") then
            print(obj.ClassName, "->", full)
        end
    end
end
print("=====================================")

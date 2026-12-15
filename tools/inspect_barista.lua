-- NtoyScript | Barista Detail Inspector (Read-Only, Tanpa Hook)
-- Jalankan saat sudah jadi team Barista & (jika bisa) setelah Start Shift di Cafe (-4989, 5, -715).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer
local pGui = LocalPlayer:WaitForChild("PlayerGui")

print("========== [Barista Detail Inspector (Tanpa Hook)] ==========")
print("Team saat ini:", LocalPlayer.Team and LocalPlayer.Team.Name or "nil")

print("--- 1. ReplicatedStorage.BaristaAssets ---")
local assets = ReplicatedStorage:FindFirstChild("BaristaAssets")
if assets then
    for _, obj in ipairs(assets:GetDescendants()) do
        local extra = ""
        if obj:IsA("ValueBase") then
            extra = " | Value=" .. tostring(obj.Value)
        elseif obj:IsA("TextLabel") or obj:IsA("TextButton") then
            extra = " | Text=" .. tostring(obj.Text)
        end
        print(obj.ClassName, "->", obj:GetFullName() .. extra)
    end
else
    print("BaristaAssets tidak ditemukan")
end

print("--- 2. Workspace.BaristaJob ---")
local bj = workspace:FindFirstChild("BaristaJob")
if bj then
    for k, v in pairs(bj:GetAttributes()) do
        print("Attr BaristaJob:", k, "=", tostring(v))
    end
    for _, obj in ipairs(bj:GetDescendants()) do
        if obj:IsA("ProximityPrompt") then
            print(string.format("Prompt -> %s | Enabled=%s | Hold=%.2f | Action='%s' | Object='%s'",
                obj:GetFullName(), tostring(obj.Enabled), obj.HoldDuration, tostring(obj.ActionText), tostring(obj.ObjectText)))
        elseif obj:IsA("ValueBase") then
            print(obj.ClassName, "->", obj:GetFullName(), "| Value=", tostring(obj.Value))
        elseif obj:IsA("BillboardGui") or obj:IsA("SurfaceGui") or obj:IsA("TextLabel") or obj:IsA("ClickDetector") then
            local txt = obj:IsA("TextLabel") and (" | Text=" .. tostring(obj.Text)) or ""
            print(obj.ClassName, "->", obj:GetFullName() .. txt)
        elseif #obj:GetAttributes() > 0 then
            for k, v in pairs(obj:GetAttributes()) do
                print("Attr", obj:GetFullName(), ":", k, "=", tostring(v))
            end
        end
    end
else
    print("Workspace.BaristaJob tidak ditemukan (coba mendekat ke Cafe -4990, 5, -715 agar ter-stream)")
end

print("--- 3. PlayerGui yang berhubungan dengan Barista / Minigame ---")
for _, gui in ipairs(pGui:GetChildren()) do
    local lower = string.lower(gui.Name)
    if lower:find("barista") or lower:find("cafe") or lower:find("coffee") or lower:find("brew")
        or lower:find("order") or lower:find("job") or lower:find("minigame") or lower:find("drink") then
        print("ScreenGui:", gui.Name, "| Enabled:", gui.Enabled)
        for _, d in ipairs(gui:GetDescendants()) do
            if d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("TextLabel") or d:IsA("Frame") then
                local txt = (d:IsA("TextButton") or d:IsA("TextLabel")) and d.Text or ""
                print("  ", d.ClassName, d:GetFullName(), "| Vis:", d.Visible, txt ~= "" and ("| Text: " .. txt) or "")
            end
        end
    end
end

print("--- 4. Character Tools / Attributes ---")
local char = LocalPlayer.Character
if char then
    for k, v in pairs(char:GetAttributes()) do
        print("Char Attr:", k, "=", tostring(v))
    end
    for _, t in ipairs(char:GetChildren()) do
        if t:IsA("Tool") then print("Equipped Tool:", t.Name) end
    end
end
for _, t in ipairs(LocalPlayer.Backpack:GetChildren()) do
    if t:IsA("Tool") then print("Backpack Tool:", t.Name) end
end
print("==============================================================")

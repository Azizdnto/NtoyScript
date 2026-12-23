-- Jalankan script ini (read-only, aman tanpa hook) di dalam Drag Drive Simulator
-- Lalu buka Console (F9) untuk melihat semua lokasi & koordinatnya.
-- Jika executor mendukung setclipboard, hasilnya juga otomatis disalin ke clipboard.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local lp = Players.LocalPlayer

local lines = {}
local function log(msg)
    table.insert(lines, tostring(msg))
    print(msg)
end

local function fmtPos(v)
    return string.format("(%.1f, %.1f, %.1f)", v.X, v.Y, v.Z)
end

local function getObjPos(obj)
    if obj:IsA("BasePart") then
        return obj.Position
    elseif obj:IsA("Model") then
        local ok, cf = pcall(function() return obj:GetPivot() end)
        if ok and cf then return cf.Position end
    end
    local part = obj:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.Position end
    return nil
end

log("========== [NtoyScript Location Inspector] ==========")

-- 1. Workspace: Folder lokasi & Job_Point
log("--- 1. Folder Lokasi & Job_Point di Workspace ---")
local folderNames = {
    "Job_Point", "Locations", "Places", "Waypoints",
    "TeleportPoints", "Teleports", "FastTravel", "Spawns",
    "JobPoints", "Destinations"
}
for _, fname in ipairs(folderNames) do
    local folder = Workspace:FindFirstChild(fname)
    if folder then
        log("[Folder] " .. folder:GetFullName())
        for _, child in ipairs(folder:GetChildren()) do
            local pos = getObjPos(child)
            if pos then
                log(string.format("  - %s (%s) -> %s", child.Name, child.ClassName, fmtPos(pos)))
            else
                log(string.format("  - %s (%s)", child.Name, child.ClassName))
            end
        end
    end
end

-- 2. SpawnLocation
log("--- 2. SpawnLocation ---")
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("SpawnLocation") then
        log(string.format("  - %s -> %s", obj:GetFullName(), fmtPos(obj.Position)))
    end
end

-- 3. BillboardGui dengan TextLabel (Penanda Tempat di Map)
log("--- 3. Penanda BillboardGui di Workspace ---")
local seenBillboards = {}
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BillboardGui") then
        local lbl = obj:FindFirstChildWhichIsA("TextLabel", true)
        if lbl and lbl.Text and lbl.Text ~= "" then
            local clean = lbl.Text:gsub("%s+", " "):gsub("^%s+", ""):gsub("%s+$", "")
            if clean ~= "" and #clean <= 60 then
                local pos = getObjPos(obj.Parent)
                if pos then
                    local key = clean .. "@" .. fmtPos(pos)
                    if not seenBillboards[key] then
                        seenBillboards[key] = true
                        log(string.format("  - [%s] (%s) -> %s", clean, obj.Parent.Name, fmtPos(pos)))
                    end
                end
            end
        end
    end
end

-- 4. ProximityPrompt (Interaksi Lokasi/Job/Toko)
log("--- 4. ProximityPrompt di Workspace ---")
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("ProximityPrompt") then
        local pos = getObjPos(obj.Parent)
        if pos then
            log(string.format("  - Action='%s' | Object='%s' | %s -> %s",
                tostring(obj.ActionText), tostring(obj.ObjectText), obj:GetFullName(), fmtPos(pos)))
        end
    end
end

-- 5. ReplicatedStorage.TaxiAssets (Skip NPCs, Anomalies, WardrobeAccessories agar output ringkas)
log("--- 5. ReplicatedStorage.TaxiAssets (Lokasi/Lainnya) ---")
local taxiAssets = ReplicatedStorage:FindFirstChild("TaxiAssets")
local skipTaxi = { NPCs = true, Anomalies = true, WardrobeAccessories = true }
if taxiAssets then
    for _, obj in ipairs(taxiAssets:GetChildren()) do
        if not skipTaxi[obj.Name] then
            local pos = getObjPos(obj)
            if pos then
                log(string.format("  - %s (%s) -> %s", obj.Name, obj.ClassName, fmtPos(pos)))
            else
                log(string.format("  - %s (%s)", obj.Name, obj.ClassName))
            end
            for _, sub in ipairs(obj:GetDescendants()) do
                if sub:IsA("Vector3Value") then
                    log(string.format("    * Vector3Value %s -> %s", sub:GetFullName(), fmtPos(sub.Value)))
                elseif sub:IsA("CFrameValue") then
                    log(string.format("    * CFrameValue %s -> %s", sub:GetFullName(), fmtPos(sub.Value.Position)))
                elseif sub:IsA("ModuleScript") then
                    log(string.format("    * ModuleScript %s", sub:GetFullName()))
                elseif sub:IsA("BasePart") or sub:IsA("Model") then
                    local spos = getObjPos(sub)
                    if spos then
                        log(string.format("    * %s (%s) -> %s", sub.Name, sub.ClassName, fmtPos(spos)))
                    end
                end
            end
        end
    end
else
    log("  (TaxiAssets tidak ditemukan)")
end

-- 6. PlayerGui.TeleportGui (Daftar tombol teleport bawaan game)
log("--- 6. PlayerGui.TeleportGui ---")
local pGui = lp:FindFirstChild("PlayerGui")
local tpGui = pGui and pGui:FindFirstChild("TeleportGui")
if tpGui then
    for _, obj in ipairs(tpGui:GetDescendants()) do
        if obj:IsA("TextButton") or obj:IsA("TextLabel") then
            local txt = obj.Text and obj.Text:gsub("%s+", " ") or ""
            if txt ~= "" then
                log(string.format("  - %s -> %s", obj:GetFullName(), txt))
            end
        end
    end
else
    log("  (TeleportGui tidak ditemukan)")
end

log("=====================================================")

local out = table.concat(lines, "\n")
if typeof(writefile) == "function" then
    pcall(writefile, "ntoy_locations.txt", out)
    print("[NtoyScript] Hasil scan juga disimpan ke workspace/ntoy_locations.txt!")
end
if typeof(setclipboard) == "function" then
    pcall(setclipboard, out)
    print("[NtoyScript] Hasil scan lokasi sudah disalin ke clipboard!")
end

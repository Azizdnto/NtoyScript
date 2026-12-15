-- NtoyScript | RideGO Route Verification Tester (Read-Only, Tanpa Hook)
-- Aman dari anti-cheat Error Code 267.
-- Jalankan sebelum atau saat melakukan 1 trip RideGO (Pickup -> Dropoff), lalu lihat Console (F9).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local pGui = LocalPlayer:WaitForChild("PlayerGui")

print("========== [NtoyScript RideGO Route Tester] ==========")

local trip = {
    active = false,
    phase = "idle",
    startTime = 0,
    dropoffStartTime = 0,
    dropoffStartPos = nil,
    dropoffTargetPos = nil,
    dropoffInitDist = 0,
    lastPos = nil,
    maxJumpStuds = 0,
    totalMovedStuds = 0,
    verifySeenAt = nil,
}

local function getSeatOrRoot()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local seat = hum and hum.SeatPart
    local root = char and char:FindFirstChild("HumanoidRootPart")
    return seat or root
end

local function getGuideTargetPos()
    local missions = workspace:FindFirstChild("ActiveMissions")
    local gt = missions and missions:FindFirstChild("RideGO_GuideTarget")
    if not gt or not gt:IsA("BasePart") then return nil end
    local att = gt:FindFirstChild("RideGO_TargetAtt", true)
    return (att and att:IsA("Attachment") and att.WorldPosition) or gt.Position
end

-- 1. Pantau notifikasi "Verifying your trip route..." di PlayerGui
local notifGui = pGui:FindFirstChild("Notification System")
if notifGui then
    notifGui.DescendantAdded:Connect(function(desc)
        if desc:IsA("TextLabel") then
            task.defer(function()
                local txt = tostring(desc.Text or "")
                if txt ~= "" then
                    local elapsed = (trip.dropoffStartTime > 0) and (os.clock() - trip.dropoffStartTime) or 0
                    print(string.format("[Notif @ +%.2fs] %s", elapsed, txt))
                    if string.find(string.lower(txt), "verify") then
                        trip.verifySeenAt = os.clock()
                        print(string.format(
                            "  >>> VERIFY MUNCUL! DurasiDropoff=%.2fs | InitDist=%.1f | TotalJalan=%.1f | MaxLoncat=%.1f",
                            elapsed, trip.dropoffInitDist, trip.totalMovedStuds, trip.maxJumpStuds
                        ))
                    end
                end
            end)
        end
    end)
end

-- 2. Pantau TaxiEvent.OnClientEvent (tanpa hook)
local taxiAssets = ReplicatedStorage:FindFirstChild("TaxiAssets")
local taxiEvents = taxiAssets and taxiAssets:FindFirstChild("Events")
local taxiEvent = taxiEvents and taxiEvents:FindFirstChild("TaxiEvent")
if taxiEvent and taxiEvent:IsA("RemoteEvent") then
    taxiEvent.OnClientEvent:Connect(function(...)
        local args = { ... }
        local out = {}
        for i, v in ipairs(args) do
            if type(v) == "table" then
                local sub = {}
                for k, val in pairs(v) do
                    table.insert(sub, tostring(k) .. "=" .. tostring(val))
                end
                out[i] = "{" .. table.concat(sub, ", ") .. "}"
            else
                out[i] = tostring(v)
            end
        end
        print("[TaxiEvent Client]", table.concat(out, " | "))
    end)
end

-- 3. Pantau pergerakan & jarak per frame selama misi aktif
local lastTarget = nil
local lastPrintAt = 0
RunService.Heartbeat:Connect(function()
    local targetPos = getGuideTargetPos()
    local mover = getSeatOrRoot()
    if targetPos and mover then
        local curPos = mover.Position
        if not trip.active then
            trip.active = true
            trip.phase = "pickup"
            trip.startTime = os.clock()
            trip.dropoffStartTime = 0
            trip.maxJumpStuds = 0
            trip.totalMovedStuds = 0
            trip.verifySeenAt = nil
            trip.lastPos = curPos
            lastTarget = targetPos
            print(string.format("[Trip Start] PickupDist=%.1f", (targetPos - curPos).Magnitude))
        end

        -- Deteksi pindah dari Pickup ke Dropoff saat target berpindah jauh (> 30 studs)
        if lastTarget and (targetPos - lastTarget).Magnitude > 30 and trip.phase == "pickup" then
            trip.phase = "dropoff"
            trip.dropoffStartTime = os.clock()
            trip.dropoffStartPos = curPos
            trip.dropoffTargetPos = targetPos
            trip.dropoffInitDist = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z).Magnitude
            trip.maxJumpStuds = 0
            trip.totalMovedStuds = 0
            print(string.format("[Dropoff Start] JarakAwal=%.1f studs (%.2f km)", trip.dropoffInitDist, trip.dropoffInitDist / 1000))
        end
        lastTarget = targetPos

        if trip.lastPos then
            local step = Vector3.new(curPos.X - trip.lastPos.X, 0, curPos.Z - trip.lastPos.Z).Magnitude
            if trip.phase == "dropoff" then
                trip.totalMovedStuds += step
                if step > trip.maxJumpStuds then
                    trip.maxJumpStuds = step
                end
            end
        end
        trip.lastPos = curPos

        if trip.phase == "dropoff" and os.clock() - lastPrintAt >= 2.0 then
            lastPrintAt = os.clock()
            local remain = Vector3.new(targetPos.X - curPos.X, 0, targetPos.Z - curPos.Z).Magnitude
            local elapsed = os.clock() - trip.dropoffStartTime
            local avgSpd = (elapsed > 0.1) and (trip.totalMovedStuds / elapsed) or 0
            print(string.format(
                "[Monitor] Elapsed=%.1fs | Remain=%.1f | AvgSpd=%.1f st/s | MaxJump=%.1f",
                elapsed, remain, avgSpd, trip.maxJumpStuds
            ))
        end
    elseif trip.active then
        local totalSec = (trip.dropoffStartTime > 0) and (os.clock() - trip.dropoffStartTime) or 0
        local avgSpd = (totalSec > 0.1) and (trip.totalMovedStuds / totalSec) or 0
        print(string.format(
            "[Trip Selesai] DurasiDropoff=%.2fs | InitDist=%.1f | TotalJalan=%.1f | AvgSpd=%.1f st/s | MaxLoncat=%.1f | VerifyMuncul=%s",
            totalSec, trip.dropoffInitDist, trip.totalMovedStuds, avgSpd, trip.maxJumpStuds, tostring(trip.verifySeenAt ~= nil)
        ))
        trip.active = false
        trip.phase = "idle"
        lastTarget = nil
    end
end)

print("Tester aktif! Jalankan 1 orderan RideGO untuk melihat penyebab Verify Route.")

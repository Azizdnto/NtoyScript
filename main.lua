-- NtoyScript | Universal Loader
-- Mendeteksi game yang sedang dimainkan; berhenti jika game belum terdaftar.

local MarketplaceService = game:GetService("MarketplaceService")

local BASE_URL = "https://raw.githubusercontent.com/Azizdnto/NtoyScript/refs/heads/main/games/"

-- Daftar game berdasarkan PlaceId (tambahkan PlaceId game lain di sini)
local GAMES_BY_PLACE_ID = {
    [131378148336503] = BASE_URL .. "drag_drive.lua",
}

-- Daftar game berdasarkan GameId / UniverseId (mencakup semua sub-place)
local GAMES_BY_GAME_ID = {
    [7089588429] = BASE_URL .. "drag_drive.lua",
}

-- Fallback deteksi berdasarkan kata kunci nama game
local GAMES_BY_NAME = {
    { Keyword = "Drag Drive Simulator", Script = BASE_URL .. "drag_drive.lua" },
}

local function httpGet(url)
    local sep = string.find(url, "?", 1, true) and "&" or "?"
    local freshUrl = url .. sep .. "t=" .. tostring(os.time()) .. "_" .. tostring(math.random(1000, 9999))

    local req = request or http_request or (syn and syn.request) or (http and http.request)
    if type(req) == "function" then
        local okReq, res = pcall(req, {
            Url = freshUrl,
            Method = "GET",
            Headers = {
                ["Cache-Control"] = "no-cache, no-store, must-revalidate",
                ["Pragma"] = "no-cache",
            },
        })
        if okReq and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then
            return true, res.Body
        end
    end

    local ok, body = pcall(function()
        return game:HttpGet(freshUrl)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return true, body
    end

    return false, body or "Gagal mengambil script dari URL"
end

local function resolveScriptUrl()
    local placeId = game.PlaceId
    if GAMES_BY_PLACE_ID[placeId] then
        return GAMES_BY_PLACE_ID[placeId]
    end

    local gameId = game.GameId
    if GAMES_BY_GAME_ID[gameId] then
        return GAMES_BY_GAME_ID[gameId]
    end

    local ok, info = pcall(function()
        return MarketplaceService:GetProductInfo(placeId)
    end)
    if ok and type(info) == "table" and type(info.Name) == "string" then
        for _, entry in ipairs(GAMES_BY_NAME) do
            if string.find(info.Name, entry.Keyword, 1, true) then
                return entry.Script
            end
        end
    end

    return nil
end

local targetUrl = resolveScriptUrl()
if not targetUrl then
    warn(string.format("[NtoyScript] Game belum didukung! (PlaceId: %d, GameId: %d)", game.PlaceId, game.GameId))
    return
end

local okFetch, source = httpGet(targetUrl)
if not okFetch then
    warn("[NtoyScript] Gagal download script:", source)
    return
end

local fn, compileErr = loadstring(source)
if not fn then
    warn("[NtoyScript] Compile error:", compileErr)
    return
end

fn()

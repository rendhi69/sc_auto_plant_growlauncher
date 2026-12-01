-- ============================================================================
-- LOADER BOREN AUTO PLANT & SPLICE (NATIVE GL)
-- File: script/native_ui_gl/plant/loader_plant.lua
-- ONLINE-FIRST: Mengunduh auto_plant.lua (Native UI GL) terbaru dari GitHub / CDN.
-- Fallback otomatis ke file lokal bila offline.
-- ============================================================================

local SCRIPT_TAG = "`5[BOREN PLANT LOADER]`w"

local function logMsg(msg)
    local s = SCRIPT_TAG .. " " .. tostring(msg)
    if LogToConsole then pcall(LogToConsole, s) end
    if printConsole then pcall(printConsole, s) end
    if print        then pcall(print,        s) end
end

local function notifyUser(msg)
    if sendNotification then pcall(sendNotification, tostring(msg))
    elseif growtopia and growtopia.notify then pcall(growtopia.notify, tostring(msg)) end
end

local function getScriptDir()
    if debug and debug.getinfo then
        local ok, info = pcall(debug.getinfo, 1, "S")
        if ok and info and type(info.source) == "string" then
            local src = info.source:gsub("^@", "")
            local dir = src:match("^(.*[/\\])")
            if dir then return dir end
        end
    end
    return ""
end

local current_dir = getScriptDir()

local LOCAL_PATHS = {
    current_dir .. "auto_plant.lua",
    "script/native_ui_gl/plant/auto_plant.lua",
    "native_ui_gl/plant/auto_plant.lua",
    "plant/auto_plant.lua",
    "/storage/emulated/0/Android/media/launcher.powerkuy.growlauncher/ScriptLua/native_ui_gl/plant/auto_plant.lua",
    "/storage/emulated/0/Android/media/launcher.powerkuy.growlauncher/ScriptLua/plant/auto_plant.lua",
    "/storage/emulated/0/Android/media/launcher.powerkuy.growlauncher/ScriptLua/auto_plant.lua",
    "/storage/emulated/0/Android/data/launcher.powerkuy.growlauncher/files/ScriptLua/native_ui_gl/plant/auto_plant.lua",
    "/storage/emulated/0/Android/data/launcher.powerkuy.growlauncher/files/ScriptLua/plant/auto_plant.lua",
    "/storage/emulated/0/Android/data/launcher.powerkuy.growlauncher/files/ScriptLua/auto_plant.lua",
    "/storage/emulated/0/Download/native_ui_gl/plant/auto_plant.lua",
    "/storage/emulated/0/Download/auto_plant.lua",
    "auto_plant.lua",
}

local function makeAntiCacheTag()
    local t = 0
    if os and os.time then
        local ok, res = pcall(os.time)
        if ok and res then t = res end
    end
    return tostring(t) .. "_" .. tostring(math.random(10000, 99999))
end

local ONLINE_URLS = {
    "https://raw.githubusercontent.com/rendhi69/sc_auto_plant_growlauncher/main/auto_plant.lua",
    "https://cdn.jsdelivr.net/gh/rendhi69/sc_auto_plant_growlauncher@main/auto_plant.lua",
    "https://raw.githubusercontent.com/rendhi69/sc_auto_plant_growlauncher/main/sc_plant_native/auto_plant.lua",
    "https://cdn.jsdelivr.net/gh/rendhi69/sc_auto_plant_growlauncher@main/sc_plant_native/auto_plant.lua",
    "https://fastly.jsdelivr.net/gh/rendhi69/sc_auto_plant_growlauncher@main/auto_plant.lua",
    "https://raw.githubusercontent.com/rendhi69/sc_auto_plant_growlauncher/main/auto_plant.lua?v=" .. makeAntiCacheTag(),
}

local function tryFetchOnline()
    local fetchers = {}
    if type(fetch) == "function" then table.insert(fetchers, fetch) end
    if http and type(http.get) == "function" then table.insert(fetchers, http.get) end
    if client and type(client.fetch) == "function" then table.insert(fetchers, client.fetch) end
    if growtopia and type(growtopia.fetch) == "function" then table.insert(fetchers, growtopia.fetch) end
    if #fetchers == 0 then return nil, nil end

    for _, u in ipairs(ONLINE_URLS) do
        for _, fFn in ipairs(fetchers) do
            local okF, res = pcall(fFn, u)
            if okF and res then
                local body = nil
                if type(res) == "string" then
                    body = res
                elseif type(res) == "table" then
                    body = res.body or res.data or res.content or res[1]
                end
                if type(body) == "string" and #body > 1000 and (not body:match("^404")) and (not body:match("^<!DOCTYPE")) and (not body:match("^Not Found")) then
                    return body, u
                end
            end
        end
    end
    return nil, nil
end

local function tryReadLocal()
    if not (io and io.open) then return nil, nil end
    local seen = {}
    for _, p in ipairs(LOCAL_PATHS) do
        if p and p ~= "" and not seen[p] then
            seen[p] = true
            local okF, f = pcall(io.open, p, "rb")
            if okF and f then
                local okR, content = pcall(function() return f:read("*a") end)
                pcall(function() f:close() end)
                if okR and type(content) == "string" and #content > 1000 then
                    return content, p
                end
            end
        end
    end
    return nil, nil
end

logMsg("`9Menghubungkan ke GitHub untuk memuat BOREN AUTO PLANT & SPLICE (NATIVE GL)...")
notifyUser("Memuat BOREN AUTO PLANT & SPLICE (NATIVE GL)...")

local content, loadedFrom = tryFetchOnline()
local sourceType = "GitHub Online"

if content then
    -- Sinkronkan cache lokal otomatis
    if io and io.open then
        for _, targetPath in ipairs({ (current_dir ~= "" and (current_dir .. "auto_plant.lua")) or "", "script/native_ui_gl/plant/auto_plant.lua" }) do
            if targetPath ~= "" then
                local okW, fW = pcall(io.open, targetPath, "wb")
                if okW and fW then
                    pcall(function() fW:write(content) end)
                    pcall(function() fW:close() end)
                    break
                end
            end
        end
    end
else
    logMsg("`eGagal unduh dari GitHub / offline, menggunakan fallback file lokal...")
    content, loadedFrom = tryReadLocal()
    sourceType = "Lokal Fallback"
end

if not content then
    local errMsg = "Gagal memuat auto_plant.lua dari GitHub maupun folder lokal!"
    logMsg("`4" .. errMsg)
    notifyUser(errMsg)
    return
end

logMsg(string.format("`2Berhasil memuat %s (%d bytes) dari %s: %s", "auto_plant.lua", #content, sourceType, tostring(loadedFrom)))

local loaderFn = loadstring or load
if not loaderFn then
    logMsg("`4Fungsi loadstring/load tidak tersedia!")
    return
end

local chunk, compErr = loaderFn(content, "auto_plant")
if not chunk then
    logMsg("`4Gagal kompilasi auto_plant.lua: " .. tostring(compErr))
    notifyUser("Error compile: " .. tostring(compErr))
    return
end

local okExec, execRes = pcall(chunk)
if not okExec then
    logMsg("`4Error eksekusi auto_plant.lua: " .. tostring(execRes))
    notifyUser("Error eksekusi: " .. tostring(execRes))
    return
end

return execRes

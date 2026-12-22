local _L = {}
_L.SHIFT = {
    name         = "Shift Proxy",
    edition      = "discord.gg/shiftpr",
    version      = "2.3.0",
    cloudUrl     = "http://78.154.103.40:14819",
    cloudSecret  = "shiftproxy",
    api          = "CGT Lua API (Lua 5.4)",
    whitelistUrl = "https://raw.githubusercontent.com/dodgedgit/whitelist/refs/heads/main/whitelist_cgt.txt",
    crimson      = { r = 220, g = 20,  b = 60  },
    darkRed      = { r = 120, g = 10,  b = 30  },
    charcoal     = { r = 28,  g = 28,  b = 32  },
    grey         = { r = 165, g = 165, b = 170 },
}

function _L.trim(s) return (tostring(s or ""):match("^%s*(.-)%s*$")) end
function _L.stripColor(s) return (tostring(s or ""):gsub("`.", "")) end

function _L.fmtNum(n)
    n = tonumber(n) or 0
    local neg = n < 0
    local s = string.format("%.0f", math.abs(n))
    local out = s:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
    return (neg and "-" or "") .. out
end

function _L.clockUTC()
    local t = os.time() % 86400
    return string.format("%02d:%02d:%02d", t // 3600, (t % 3600) // 60, t % 60)
end

function _L.fmtDuration(ms)
    local s = math.floor((ms or 0) / 1000)
    return string.format("%02d:%02d:%02d", s // 3600, (s % 3600) // 60, s % 60)
end

function _L.cleanName(s)
    s = _L.stripColor(s):gsub("%[.-%]", ""):gsub("%(.-%)", "")
    return _L.trim(s:gsub("%s+", " "))
end

function _L.tidyCodes(s)
    s = tostring(s or ""):gsub("`d", "`p")
    local prev
    repeat
        prev = s
        s = s:gsub("`[^`](%s*)(`[^`])", "%1%2")
        s = s:gsub("``(%s*)(`[^`])", "%1%2")
    until s == prev
    s = s:gsub("`[^`]%s*$", ""):gsub("`+$", "")
    return s
end

function _L.cutSafe(s, max)
    if #s <= max then return s end
    s = s:sub(1, max)
    s = s:gsub("`$", "")
    return _L.tidyCodes(s)
end

_L.SAY = { console = true, prefix = "`4[`cS`6H`eI`2F`3T`4] `w" }
function _L.say(msg)
    msg = tostring(msg)
    local line = msg:sub(1, 3) == "`4[" and msg:find("`3T`4]", 1, true) and msg or (_L.SAY.prefix .. msg)
    line = _L.tidyCodes(line)
    if _L.SAY.console then pcall(LogToConsole, line)
    else pcall(SendVariantList, { [0] = "OnConsoleMessage", [1] = line }) end
end

function _L.overlay(msg)
    pcall(SendVariantList, { [0] = "OnTextOverlay", [1] = tostring(msg) })
end

function _L.missingApi()
    local missing = {}
    local function need(path, value)
        if value == nil then missing[#missing + 1] = path end
    end
    need("AddHook/Script.On", Script and Script.On)
    need("Script.Off", Script and Script.Off)
    need("Script.GetTime", Script and Script.GetTime)
    need("UI.Create", UI and UI.Create)
    need("UI.Set", UI and UI.Set)
    need("UI.Get", UI and UI.Get)
    need("Render.Begin", Render and Render.Begin)
    need("Client.GetPlayers", Client and Client.GetPlayers)
    need("Client.GetObjects", Client and Client.GetObjects)
    need("Client.GetTiles", Client and Client.GetTiles)
    need("Client.ShowDialog", Client and Client.ShowDialog)
    need("GetLocal", GetLocal)
    need("GetWorld", GetWorld)
    need("GetInventory", GetInventory)
    need("GetItemInfo", GetItemInfo)
    need("GetItemInfoList", GetItemInfoList)
    need("SendPacket", SendPacket)
    need("SendPacketRaw", SendPacketRaw)
    need("SendVariantList", SendVariantList)
    need("MakeRequest", MakeRequest)
    need("Sleep", Sleep)
    return missing
end

do
    local missing = _L.missingApi()
    if #missing > 0 then
        _L.say("`4Cannot start: this is not a compatible CGT environment. Missing: " .. table.concat(missing, ", "))
        return
    end
end

_L.S = {
    authorized = false,
    authStatus = "Verifying whitelist...",
    retryAuth  = false,
    unloaded   = false,
    section    = "Welcome",
    startedAt  = Script.GetTime(),
    hooks      = {},
    lastRefresh = 0,
    lastRender  = 0,
    logDirty    = true,
    pullCooldown = {},
    donateX = 0, donateY = 0,
    tradeTarget = "None",
    calcResult = "Waiting for input...",
    calcHistory = {},
    itemResults = "Type a name or ID and press Search.",
    fish = { enabled = false, state = "idle", bite = false, until_ = 0, x = 0, y = 0, cast = 0, caught = 0 },
    mag  = { running = false, queue = {}, idx = 0, waitUntil = 0, data = {}, report = "No scan yet.", progress = "" },
    afkSince = 0,
    showXY = false,
}

_L.SCHEMA = {
    ShowWindow     = { false },
    AntiDC = { false }, AfkAntiDC = { true }, AntiDCInterval = { 30, 10, 120 }, AntiDCMode = { 1, 1, 2 },
    BTKMode = { 1, 1, 2 }, BTKChandTiles = { 3, 1, 3 },
    BTKPhone = { 53785, 0, 999999999 }, BTKAutoTimeout = { 90, 30, 1800 }, BTKStopWait = { 15, 3, 60 },
    BTKJoinWord = { "?gas" }, BTKTaxPct = { 5, 0, 50 }, BTKTaxShare = { 50, 0, 100 },
    BTKBet1List = { "" }, BTKBet2List = { "" }, BTKBreak1List = { "" }, BTKBreak2List = { "" }, BTKTaxList = { "" },
    BTKCenterX = { 0, 0, 5000 }, BTKCenterY = { 0, 0, 5000 },
    BTKSpot1X = { 0, 0, 5000 }, BTKSpot1Y = { 0, 0, 5000 }, BTKSpot2X = { 0, 0, 5000 }, BTKSpot2Y = { 0, 0, 5000 },
    BTKBet1X = { 0, 0, 5000 }, BTKBet1Y = { 0, 0, 5000 }, BTKBet2X = { 0, 0, 5000 }, BTKBet2Y = { 0, 0, 5000 },
    BTKTaxX = { 0, 0, 5000 }, BTKTaxY = { 0, 0, 5000 },
    GemTileOverlay = { true }, GemPop = { true }, FastDisp = { true },
    FastDrop = { false }, FastTrash = { false },
    ZoomEntity = { "" }, PullMinWL = { 0, 0, 2000000000 }, PullUnknown = { false }, PullBlacklistNames = { "" }, PullBlacklist = { "" },
    GhostFly       = { false }, TilePrediction = { false }, IndexedSprites = { false }, FrameCounter = { false },
    AntiPickup     = { false },
    MessageFilter  = { false }, FilterKeywords = { "" },
    WrenchMode     = { 0, 0, 4 },
    WrenchPullText = { "" }, WrenchKickText = { "" }, WrenchBanText = { "" },
    AutoPull       = { false },
    DonateMode     = { false },
    TeleMode       = { 0, 0, 6 }, AutoCVLocks = { true }, BodyWrench = { false },
    Watermark      = { false }, ColorIdx = { 1, 1, 11 }, EmojiIdx = { 1, 1, 9 },
    FishDir        = { 1, 1, 2 }, FishBait = { 5528, 1, 999999 },
    AfkMessage     = { "AFK - I'll be back soon." }, AfkBackMessage = { "I'm back!" },
    DonateAmount   = { 1, 1, 200 }, TradeAmount = { 1, 1, 200 },
}
for i = 1, 5 do _L.SCHEMA["Pull" .. i .. "X"] = { 0, 0, 9999 }; _L.SCHEMA["Pull" .. i .. "Y"] = { 0, 0, 9999 } end
_L.SCHEMA.CasinoMode = { 7, 0, 7 }; _L.SCHEMA.CasinoFormat = { 1, 1, 2 }; _L.SCHEMA.CasinoLewaMulti = { 5, 5, 7 }
_L.SCHEMA.CasinoLong = { true }; _L.SCHEMA.CasinoEcho = { false }; _L.SCHEMA.CasinoAlert = { true }
_L.SCHEMA.SpamEnabled = { false }; _L.SCHEMA.SpamTexts = { "" }; _L.SCHEMA.SpamInterval = { 5000, 2000, 600000 }
_L.SCHEMA.SBCopyText = { false }; _L.SCHEMA.SBText = { "" }; _L.SCHEMA.SBTag = { "`c#Shift" }; _L.SCHEMA.SBMax = { 1, 1, 999 }; _L.SCHEMA.SBDelay = { 3, 1, 60 }
_L.SCHEMA.SDBLine1 = { "" }; _L.SCHEMA.SDBLine2 = { "" }; _L.SCHEMA.SDBLine3 = { "" }
_L.SCHEMA.SDBMax = { 1, 1, 999 }; _L.SCHEMA.SDBExtraTimer = { 0, 0, 60 }

_L.cfg = {}
_L.Config = {}

function _L.Config.reset()
    for key, spec in pairs(_L.SCHEMA) do _L.cfg[key] = spec[1] end
end

function _L.Config.set(key, value)
    local spec = _L.SCHEMA[key]
    if not spec then return nil end
    local want = type(spec[1])
    if want == "boolean" then
        _L.cfg[key] = (value == true or value == 1 or value == "1" or value == "true")
    elseif want == "number" then
        local n = tonumber(value)
        if not n then n = spec[1] end
        n = math.floor(n)
        if spec[2] and n < spec[2] then n = spec[2] end
        if spec[3] and n > spec[3] then n = spec[3] end
        if key == "BTKChandTiles" then n = (n <= 1) and 1 or 3 end
        _L.cfg[key] = n
    else
        _L.cfg[key] = tostring(value or ""):gsub("[\r\n]", " "):sub(1, 200)
    end
    if _L.CLOUD and _L.CLOUD.touch then _L.CLOUD.touch(key) end
    return _L.cfg[key]
end

_L.Config.reset()
_L.LOG_ORDER = { "General", "Commands", "Inventory", "Casino", "Errors" }
_L.LOGS = {}
for _, c in ipairs(_L.LOG_ORDER) do _L.LOGS[c] = {} end
_L.MAX_LOGS = 150

function _L.addLog(category, msg)
    local list = _L.LOGS[category] or _L.LOGS.General
    msg = _L.stripColor(msg)
    if list[1] and list[1].msg == msg then
        list[1].count = list[1].count + 1
    else
        table.insert(list, 1, { msg = msg, count = 1, at = _L.clockUTC() })
        if #list > _L.MAX_LOGS then table.remove(list) end
    end
    _L.S.logDirty = true
    if category == "Errors" then pcall(Log, "[Shift] " .. msg) end
end

_L.LEDGER = { since = os.time(), totals = { Collected = {}, Dropped = {} }, n = { Collected = 0, Dropped = 0 }, worlds = {}, events = {} }
function _L.ledgerReset() _L.LEDGER = { since = os.time(), totals = { Collected = {}, Dropped = {} }, n = { Collected = 0, Dropped = 0 }, worlds = {}, events = {} } end
function _L.ledgerWorld()
    local ok, w = pcall(GetWorld)
    if ok and type(w) == "table" and w.name and tostring(w.name) ~= "" then return _L.stripColor(tostring(w.name)):upper() end
    return "NONE"
end
function _L.ledgerAdd(kind, item, count)
    count = tonumber(count) or 0
    item = _L.trim(tostring(item or ""))
    if count <= 0 or item == "" or not _L.LEDGER.totals[kind] then return end
    local L, w = _L.LEDGER, _L.ledgerWorld()
    L.totals[kind][item] = (L.totals[kind][item] or 0) + count
    L.n[kind] = L.n[kind] + count
    L.worlds[w] = L.worlds[w] or { Collected = {}, Dropped = {} }
    L.worlds[w][kind][item] = (L.worlds[w][kind][item] or 0) + count
    table.insert(L.events, 1, { at = _L.clockUTC(), kind = kind, item = item, count = count, world = w })
    if #L.events > 300 then L.events[#L.events] = nil end
    _L.S.logDirty = true
end
function _L.ledgerTop(map, limit)
    local arr = {}
    for item, n in pairs(map) do arr[#arr + 1] = { item = item, n = n } end
    table.sort(arr, function(a, b) if a.n ~= b.n then return a.n > b.n end return a.item < b.item end)
    local out = {}
    for i = 1, math.min(limit or 8, #arr) do out[#out + 1] = arr[i].n .. " " .. arr[i].item end
    local more = #arr - #out
    return out, more, #arr
end
function _L.ledgerAge()
    local t = math.max(0, os.time() - _L.LEDGER.since)
    if t >= 3600 then return string.format("%dh %02dm", t // 3600, (t % 3600) // 60) end
    return string.format("%dm %02ds", t // 60, t % 60)
end
function _L.ledgerLines(mode, arg)
    local L, lines = _L.LEDGER, {}
    local function block(title, map, limit)
        local top, more, kinds = _L.ledgerTop(map, limit)
        lines[#lines + 1] = "`9" .. title .. " `8(" .. kinds .. " kinds)"
        if #top == 0 then lines[#lines + 1] = "  `8nothing yet"; return end
        for _, t in ipairs(top) do lines[#lines + 1] = "  `w" .. t end
        if more > 0 then lines[#lines + 1] = "  `8+" .. more .. " more (use /logs all)" end
    end
    local function locks(map)
        local parts = {}
        for _, label in ipairs(_L.COLLECT.LABELS) do
            local n = 0
            for item, c in pairs(map) do if item:find(label, 1, true) then n = n + c end end
            if n > 0 then parts[#parts + 1] = n .. " " .. label end
        end
        return table.concat(parts, ", ")
    end
    if mode == "recent" then
        local n = math.max(1, math.min(30, tonumber(arg) or 10))
        lines[#lines + 1] = "`9Latest " .. n .. " events"
        for i = 1, math.min(n, #L.events) do
            local e = L.events[i]
            lines[#lines + 1] = "  `8" .. e.at .. " " .. (e.kind == "Collected" and "`2+" or "`4-") .. e.count .. " `w" .. e.item .. " `8@ " .. e.world
        end
        if #L.events == 0 then lines[#lines + 1] = "  `8nothing yet" end
    elseif mode == "world" then
        local w = _L.ledgerWorld()
        local d = L.worlds[w]
        lines[#lines + 1] = "`9This world`0: `c" .. w
        if not d then lines[#lines + 1] = "  `8nothing recorded here yet"; return lines end
        block("Collected", d.Collected, tonumber(arg) or 10); block("Dropped", d.Dropped, tonumber(arg) or 10)
    elseif mode == "worlds" then
        local arr = {}
        for w, d in pairs(L.worlds) do
            local c, dr = 0, 0
            for _, n in pairs(d.Collected) do c = c + n end
            for _, n in pairs(d.Dropped) do dr = dr + n end
            arr[#arr + 1] = { w = w, c = c, d = dr }
        end
        table.sort(arr, function(a, b) return a.c + a.d > b.c + b.d end)
        lines[#lines + 1] = "`9Worlds this session `8(" .. #arr .. ")"
        for i = 1, math.min(tonumber(arg) or 10, #arr) do lines[#lines + 1] = "  `c" .. arr[i].w .. " `8| `2+" .. arr[i].c .. " `4-" .. arr[i].d end
        if #arr == 0 then lines[#lines + 1] = "  `8nothing yet" end
    elseif mode == "collected" or mode == "drops" or mode == "all" then
        local limit = tonumber(arg) or (mode == "all" and 40 or 15)
        if mode ~= "drops" then block("Collected", L.totals.Collected, limit) end
        if mode ~= "collected" then block("Dropped", L.totals.Dropped, limit) end
    else
        lines[#lines + 1] = "`9Session ledger `8(" .. _L.ledgerAge() .. ")`9  Collected`0: `2" .. L.n.Collected .. "`9  Dropped`0: `4" .. L.n.Dropped
        local lk = locks(L.totals.Collected)
        if lk ~= "" then lines[#lines + 1] = "`9Locks collected`0: `c" .. lk end
        block("Top collected", L.totals.Collected, 6)
        block("Top dropped", L.totals.Dropped, 6)
        lines[#lines + 1] = "`8/logs collected | drops | recent [n] | world | worlds | all | clear"
    end
    return lines
end
function _L.ledgerSummary()
    local L = _L.LEDGER
    return "`9Ledger `8(" .. _L.ledgerAge() .. ")`9  Collected`0: `2" .. L.n.Collected .. "`9  Dropped`0: `4" .. L.n.Dropped .. "`9  Worlds`0: `c" .. (function() local c = 0; for _ in pairs(L.worlds) do c = c + 1 end; return c end)()
end

_L.OUT = { q = {}, count = 0, lastAt = 0, lastText = nil, lastTries = 0,
    gap = 800, baseGap = 800, minGap = 400, maxGap = 4000, holdUntil = 0, lastSpamAt = 0, spamHits = 0,
    MAXQ = 40, recent = {}, now = function() return Script.GetTime() end }
_L.OUT.on = function() return true end
_L.OUT.PREFIX = "`4[`cS`6H`eI`2F`3T`4] "
_L.OUT.PALETTE = { "`p", "`3", "`a", "`5", "`2", "`c" }
function _L.OUT.tint(s)
    local i = 0
    s = s:gsub("`w", function() i = i + 1; return _L.OUT.PALETTE[(i - 1) % #_L.OUT.PALETTE + 1] end)
    return (s:gsub("``", function() i = i + 1; return _L.OUT.PALETTE[(i - 1) % #_L.OUT.PALETTE + 1] end))
end
_L.OUT.WORDS = {
    { "Enabled", "`2" }, { "Disabled", "`4" }, { "started", "`2" }, { "stopped", "`4" }, { "Collected", "`a" }, { "Injected", "`2" },
    { "Dropped", "`6" }, { "Prize", "`6" }, { "wins", "`2" }, { "WIN", "`2" }, { "DRAW", "`9" }, { "Draw", "`9" },
    { "Left", "`3" }, { "Right", "`c" }, { "Tax", "`c" }, { "tax", "`c" }, { "Bets", "`5" }, { "bets", "`5" },
    { "Round", "`5" }, { "Chandelier", "`p" }, { "Remote", "`a" }, { "Auto", "`3" }, { "Waiting", "`3" },
}
function _L.OUT.fmt(msg)
    local s = _L.stripColor(msg)
    local name = s:match("^(.-)%s+is now ON%s*$")
    if name then s = "Enabled " .. name else
        name = s:match("^(.-)%s+is now OFF%s*$")
        if name then s = "Disabled " .. name end
    end
    for _, w in ipairs(_L.OUT.WORDS) do s = s:gsub("%f[%a]" .. w[1] .. "%f[%A]", w[2] .. "%0`w") end
    s = s:gsub("(%d[%d,]*) (Black GL)", "\1`b%1 %2`w"):gsub("(%d[%d,]*) (BGL)", "\1`e%1 %2`w")
    s = s:gsub("(%d[%d,]*) (DL)", "\1`1%1 %2`w"):gsub("(%d[%d,]*) (WL)", "\1`9%1 %2`w")
    local src = s
    s = src:gsub("()(%d[%d,%.]*)", function(pos, n)
        if src:sub(pos - 1, pos - 1) == "`" or src:sub(pos - 2, pos - 2) == "`" or src:sub(pos - 1, pos - 1) == "\1" then return nil end
        return "`6" .. n .. "`w"
    end)
    s = s:gsub("\1", "")
    local k = 0
    s = s:gsub("%S+", function(tok)
        if tok:find("`", 1, true) then return nil end
        k = k + 1
        return _L.OUT.PALETTE[(k * 3) % #_L.OUT.PALETTE + 1] .. tok
    end)
    return _L.OUT.tint(_L.OUT.PREFIX .. s)
end
function _L.OUT.name(raw)
    raw = tostring(raw or "nil")
    local code = raw:match("^`(.)")
    if code and code ~= "w" and code ~= "0" and code ~= "o" then return raw end
    local plain = _L.stripColor(raw)
    local sum = 0
    for i = 1, #plain do sum = sum + plain:byte(i) end
    return _L.OUT.PALETTE[sum % #_L.OUT.PALETTE + 1] .. plain
end
function _L.OUT.push(text, front, raw)
    text = _L.tidyCodes(text)
    if #text > 120 then text = _L.OUT.PREFIX .. _L.stripColor(text):gsub("^%[SHIFT%]%s*", "") end
    text = _L.cutSafe(text, 120)
    if text == "" then return end
    local t = _L.OUT.now()
    if not raw then
        if _L.OUT.recent[text] and t - _L.OUT.recent[text] < 1200 then return end
        _L.OUT.recent[text] = t
        if _L.OUT.q[#_L.OUT.q] == text then return end
        if (_L.OUT.pruneAt or 0) < t then
            _L.OUT.pruneAt = t + 30000
            for k, at in pairs(_L.OUT.recent) do if t - at > 5000 then _L.OUT.recent[k] = nil end end
        end
    end
    if front then table.insert(_L.OUT.q, 1, text) else _L.OUT.q[#_L.OUT.q + 1] = text end
    if #_L.OUT.q > _L.OUT.MAXQ then
        table.remove(_L.OUT.q, front and #_L.OUT.q or 1)
        _L.OUT.dropped = (_L.OUT.dropped or 0) + 1
        if _L.addLog then _L.addLog("Errors", "Chat queue full: dropped a message (" .. _L.OUT.dropped .. " total). Try /chatgap lower or wait for it to drain.") end
    end
end
function _L.OUT.onConsole(d)
    local low = _L.stripColor(d):lower()
    if not (low:find("spam detected", 1, true) or low:find("before typing anything else", 1, true)) then return end
    local O, t = _L.OUT, _L.OUT.now()
    O.spamHits, O.lastSpamAt = O.spamHits + 1, t
    O.gap = math.min(O.maxGap, O.gap + 400)
    O.holdUntil = t + 2500
    if O.lastText and t - O.lastAt < 4000 and O.lastTries < 3 and O.q[1] ~= O.lastText then
        O.lastTries = O.lastTries + 1
        table.insert(O.q, 1, O.lastText)
    end
    _L.addLog("General", "Server flagged chat as spam: slowing announcements to " .. O.gap .. " ms.")
end
function _L.OUT.send(msg, force)
    msg = tostring(msg or "")
    _L.OUT.count = _L.OUT.count + 1
    if msg == "" or (not force and msg:sub(1, 2) == "`4") then return end
    if not _L.OUT.on() then return end
    _L.OUT.push(_L.OUT.fmt(msg))
end
function _L.OUT.sendRaw(text)
    _L.OUT.count = _L.OUT.count + 1
    if _L.OUT.on() then _L.OUT.push(_L.OUT.tint(_L.OUT.PREFIX .. tostring(text or ""))) end
end
function _L.OUT.chat(text, front)
    _L.OUT.count = _L.OUT.count + 1
    _L.OUT.push(tostring(text or ""), front, true)
end
function _L.OUT.pump()
    local O = _L.OUT
    if #O.q == 0 then return end
    local t = O.now()
    if t < O.holdUntil or t - O.lastAt < O.gap then return end
    O.lastAt = t
    local text = table.remove(O.q, 1)
    if text ~= O.lastText then O.lastTries = 0 end
    O.lastText = text
    pcall(SendPacket, 2, "action|input\n|text|" .. text)
    if O.gap > O.baseGap and t - O.lastSpamAt > 30000 then O.gap = math.max(O.baseGap, O.gap - 100) end
end

function _L.notify(msg)
    if tostring(msg):sub(1, 2) == "`4" or not _L.OUT.on() then _L.say(_L.OUT.fmt(msg)) end
    _L.addLog("General", msg)
    _L.OUT.send(msg)
end

_L.LOCKS = {
    { key = "wl",  name = "Creativeps World Lock",     fallback = 242,   label = "World Lock" },
    { key = "dl",  name = "Creativeps Diamond Lock",   fallback = 1796,  label = "Diamond Lock" },
    { key = "bgl", name = "Creativeps Blue Gem Lock",  fallback = 7188,  label = "Blue Gem Lock" },
    { key = "blk", name = "Creativeps Black Gem Lock", fallback = 11550, label = "Black Gem Lock" },
}

function _L.lockId(lock)
    if lock.id then return lock.id end
    local ok, info = pcall(GetItemInfo, lock.name)
    if ok and type(info) == "table" and (info.id or 0) > 0 then lock.id = info.id else lock.id = lock.fallback end
    return lock.id
end

function _L.lockByKey(key) for _, l in ipairs(_L.LOCKS) do if l.key == key then return l end end end

function _L.itemCount(id)
    local total = 0
    local ok, inv = pcall(GetInventory)
    if ok and type(inv) == "table" then
        for _, it in ipairs(inv) do if it.id == id then total = total + (it.amount or 0) end end
    end
    return total
end

function _L.localPlayer()
    local ok, me = pcall(GetLocal)
    if not ok or type(me) ~= "table" then return nil end
    local id = tonumber(me.netid or me.netID) or -1
    local px = tonumber(me.pos and me.pos.x or me.posX) or 0
    local py = tonumber(me.pos and me.pos.y or me.posY) or 0
    if id ~= -1 or px ~= 0 or py ~= 0 then return me end
end

function _L.tilePos()
    local me = _L.localPlayer()
    if not me then return nil end
    local px = tonumber(me.pos and me.pos.x or me.posX)
    local py = tonumber(me.pos and me.pos.y or me.posY)
    if px and py then
        local tx, ty = math.floor(px / 32), math.floor(py / 32)
        _L.S.lastPos = { x = tx, y = ty }
        return tx, ty
    end
end
function _L.tilePosAny()
    local x, y = _L.tilePos()
    if x then return x, y end
    if _L.S.lastPos then return _L.S.lastPos.x, _L.S.lastPos.y end
end

function _L.playerName(netid)
    netid = tonumber(netid)
    local ok, p = pcall(GetPlayer, netid)
    if ok and type(p) == "table" and p.name then
        local n = _L.cleanName(p.name)
        return n ~= "" and n or "Player"
    end
    return "Player"
end

function _L.sendChat(text, front) _L.OUT.chat(text, front) end

function _L.sendDialogReturn(body) SendPacket(2, "action|dialog_return\n" .. body) end

function _L.expand(template, who)
    return (tostring(template):gsub("{GrowID}", function() return who end))
end

function _L.verifyWhitelist()
    local uid
    for _ = 1, 240 do
        local ok, me = pcall(GetLocal)
        uid = ok and type(me) == "table" and tonumber(me.userid or me.userID) or nil
        if uid and uid > 0 then break end
        Sleep(250)
        if _L.S.unloaded then return false, "Stopped." end
    end
    if not uid or uid <= 0 then return false, "Not logged in: could not read your account ID." end

    local ok, resp = pcall(MakeRequest, _L.SHIFT.whitelistUrl, "GET", {}, "", 10000)
    if not ok or type(resp) ~= "table" then return false, "Whitelist service unreachable." end
    if resp.status ~= 200 then
        return false, "Whitelist service returned HTTP " .. tostring(resp.status) .. "."
    end
    local body = resp.content
    if type(body) ~= "string" or body == "" then return false, "Whitelist response was empty." end

    local entries = 0
    for line in body:gmatch("[^\r\n]+") do
        local id = line:match("^%s*(%d+)")
        if id then
            entries = entries + 1
            if tonumber(id) == uid then return true, "Authorized" end
        end
    end
    if entries == 0 then return false, "Whitelist response was malformed (no valid entries)." end
    return false, "Access denied: this account is not on the CGT whitelist."
end

_L.commands, _L.commandList = {}, {}
function _L.registerCommand(name, usage, desc, fn)
    if _L.commands[name] then _L.addLog("Errors", "Duplicate command ignored: /" .. name); return end
    _L.commands[name] = fn
    _L.commandList[#_L.commandList + 1] = { name = name, usage = usage, desc = desc }
end

_L.GENERAL = {
    { key = "GhostFly",       label = "Ghost Fly (Modfly equivalent)", apply = function(v) return EditToggle("Ghost Fly", v) end },
    { key = "TilePrediction", label = "Tile Prediction",               apply = function(v) return EditToggle("Tile Prediction", v) end },
    { key = "IndexedSprites", label = "Indexed sprite rendering",      apply = function(v) return EditToggle("Indexed sprite rendering", v) end },
    { key = "FrameCounter",   label = "Frame counter",                 apply = function(v) return Client.SetSetting("frameCounter", v) end },
    { key = "AntiPickup",     label = "Anti-Pickup (cancel pickup packets)" },
    { key = "MessageFilter",  label = "Console message filter (Hide Spammer / Block SB)" },
}

function _L.setToggle(key, value)
    value = _L.Config.set(key, value)
    for _, t in ipairs(_L.GENERAL) do
        if t.key == key and t.apply then
            local ok, queued = pcall(t.apply, value)
            if not ok or queued == false then
                _L.addLog("Errors", t.label .. ": the client refused or could not queue this change.")
            end
        end
    end
end

function _L.filterMatches(message)
    if not _L.cfg.MessageFilter or _L.cfg.FilterKeywords == "" then return false end
    local clean = _L.stripColor(message):lower()
    for word in _L.cfg.FilterKeywords:gmatch("[^,]+") do
        word = _L.trim(word):lower()
        if word ~= "" and clean:find(word, 1, true) then return true end
    end
    return false
end

_L.WRENCH_LABELS  = { "Off", "Pull", "Kick", "Ban", "Trade" }
_L.WRENCH_BUTTONS = { nil, "pull", "kick", "world_ban", "trade" }
_L.WRENCH_TEXT    = { nil, "WrenchPullText", "WrenchKickText", "WrenchBanText" }

function _L.runWrench(netid)
    local mode = _L.cfg.WrenchMode
    local button = _L.WRENCH_BUTTONS[mode + 1]
    if not button then return false end
    _L.sendDialogReturn("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|" .. button)
    local who = _L.playerName(netid)
    if mode == 4 then _L.S.tradeTarget = who end
    local key = _L.WRENCH_TEXT[mode + 1]
    if key and _L.cfg[key] ~= "" then _L.sendChat(_L.expand(_L.cfg[key], who))
    else
        local okp, pl = pcall(GetPlayer, netid)
        _L.OUT.sendRaw("`w" .. _L.WRENCH_LABELS[mode + 1] .. " `w" .. _L.OUT.name((okp and type(pl) == "table" and pl.name) or who) .. "`w")
    end
    _L.addLog("General", "Wrench " .. _L.WRENCH_LABELS[mode + 1] .. " -> " .. who)
    return true
end

function _L.donateReady()
    if not _L.cfg.DonateMode or _L.S.donateX == 0 then
        _L.notify("`4Enable Donate Mode and wrench a Donation Box first.")
        return false
    end
    return true
end

function _L.donateBody(id, amount)
    return string.format("dialog_name|donate_item|\nx|%d|\ny|%d|\nitem|%d|\ndoncount|%d|\noptNote|",
        _L.S.donateX, _L.S.donateY, id, amount)
end

_L.jobs = {}
function _L.queueJob(delayMs, fn) _L.jobs[#_L.jobs + 1] = { at = Script.GetTime() + delayMs, fn = fn } end

function _L.donate(lock, amount)
    if not _L.donateReady() then return end
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 then _L.notify("`4Enter an amount of 1 or more."); return end
    local id = _L.lockId(lock)
    if _L.itemCount(id) < amount then _L.notify("`4Not enough " .. lock.label .. "."); return end
    _L.sendDialogReturn(_L.donateBody(id, amount))
    _L.notify("Donating " .. amount .. " " .. lock.label)
end

function _L.forEachOwnedLock(fn)
    local step = 0
    for i = #_L.LOCKS, 1, -1 do
        local id = _L.lockId(_L.LOCKS[i]); local n = _L.itemCount(id)
        if n > 0 then step = step + 1; _L.queueJob(step * 750, function() fn(id, n) end) end
    end
    return step
end

function _L.donateAll()
    if not _L.donateReady() then return end
    local n = _L.forEachOwnedLock(function(id, count) _L.sendDialogReturn(_L.donateBody(id, count)) end)
    _L.notify(n > 0 and "Donating all locks..." or "`4No locks to donate.")
end

function _L.takeAllDonations()
    if not _L.donateReady() then return end
    _L.sendDialogReturn(string.format("dialog_name|donate_edit|\nx|%d|\ny|%d|\nbuttonClicked|withdrawall", _L.S.donateX, _L.S.donateY))
end

function _L.tradeAdd(lock, amount)
    amount = math.floor(tonumber(amount) or 0)
    if amount < 1 then _L.notify("`4Enter an amount of 1 or more."); return end
    local id = _L.lockId(lock)
    if _L.itemCount(id) < amount then _L.notify("`4Not enough " .. lock.label .. "."); return end
    _L.sendDialogReturn("dialog_name|trade\nitem_trade|" .. id .. "|\nitem_count|" .. amount)
end

function _L.tradeAll()
    local n = _L.forEachOwnedLock(function(id, count)
        _L.sendDialogReturn("dialog_name|trade\nitem_trade|" .. id .. "|\nitem_count|" .. count)
    end)
    if n == 0 then _L.notify("`4No locks to trade.") end
end

function _L.tradeClear()
    for i = 1, #_L.LOCKS do
        _L.queueJob(i * 750, function() SendPacket(2, "action|rem_trade\nitemID|" .. _L.lockId(_L.LOCKS[i]) .. "\n") end)
    end
end

_L.MENU = {}
_L.BK = {}
function _L.dropLock(lock, amount)
    amount = math.floor(tonumber(amount) or 0)
    if not lock or amount < 1 then _L.notify("`4Usage: enter an amount of 1 or more."); return end
    _L.BK.dropCmd(_L.lockId(lock), amount)
end

function _L.balanceSummary()
    local parts = {}
    for _, l in ipairs(_L.LOCKS) do
        local n = _L.itemCount(_L.lockId(l))
        if n > 0 then parts[#parts + 1] = n .. " " .. l.label end
    end
    local gems
    local ok, info = pcall(GetPlayerInfo)
    if ok and type(info) == "table" then gems = info.gems end
    return "Locks: " .. (#parts > 0 and table.concat(parts, ", ") or "none")
        .. (gems and ("  |  Gems: " .. _L.fmtNum(gems)) or "")
end

_L.TELE_LABELS  = { "Off", "Buy Diamond Lock", "Buy Blue Gem Lock", "Convert DL to BGL",
                       "Buy Champagne", "Buy Champagne (Black Gems)", "Buy Champagne (Bulk)" }
_L.TELE_ACTIONS = { nil, "dlconvert", "bglconvert2", "bglconvert", "getchamp", "getchamp2", "getchamp3" }
_L.TEL = { NUM = 53785,
              ID  = 3898,
              autoUntil = 0 }
_L.TEL.RESULT_DIALOGS = { "Wow, that's fast delivery", "One Champagne Bottle", "exchange for 100 Diamond Lock" }

function _L.TEL.action() return _L.TELE_ACTIONS[(tonumber(_L.cfg.TeleMode) or 0) + 1] end

function _L.TEL.set(mode)
    mode = math.floor(tonumber(mode) or 0)
    if mode < 0 or mode >= #_L.TELE_LABELS then mode = 0 end
    _L.Config.set("TeleMode", mode)
    _L.notify(mode == 0 and "Disabled Telephone Auto-Buy" or ("Enabled Telephone: " .. _L.TELE_LABELS[mode + 1]))
end

function _L.TEL.ret(x, y, button)
    _L.sendDialogReturn(string.format("dialog_name|telephone\nnum|%d|\nx|%s|\ny|%s|\nbuttonClicked|%s", _L.TEL.NUM, tostring(x), tostring(y), button))
end

function _L.TEL.find()
    local px, py = _L.tilePos()
    if not px then return nil end
    local x0, y0 = math.max(px - 3, 0), math.max(py - 3, 0)
    local ok, tiles = pcall(Client.GetTiles, x0, y0, px + 3 - x0 + 1, py + 3 - y0 + 1)
    if not ok or type(tiles) ~= "table" then return nil end
    local bx, by, best
    for _, t in ipairs(tiles) do
        if type(t) == "table" and t.fg == _L.TEL.ID and tonumber(t.x) and tonumber(t.y) then
            local d = math.max(math.abs(t.x - px), math.abs(t.y - py))
            if d <= 3 and (not best or d < best) then best, bx, by = d, t.x, t.y end
        end
    end
    return bx, by
end

function _L.TEL.autoRunning() return Script.GetTime() < _L.TEL.autoUntil end

_L.COLLECT = { active = false, lastAt = 0, totals = {}, order = {}, graceUntil = 0, QUIET = 1500, WORLD_GRACE = 3000 }
_L.COLLECT.LABELS = { "Black Gem Lock", "Blue Gem Lock", "Diamond Lock", "World Lock" }

function _L.COLLECT.reset() _L.COLLECT.active = false; _L.COLLECT.totals = {}; _L.COLLECT.order = {}; _L.COLLECT.lastAt = 0 end
function _L.COLLECT.enterWorld() _L.COLLECT.reset(); _L.COLLECT.graceUntil = Script.GetTime() + _L.COLLECT.WORLD_GRACE end

function _L.COLLECT.isSystemLine(raw)
    local low = _L.stripColor(raw):lower()
    if low:find("cp:_pl:", 1, true) or low:find("_oid:_ct:", 1, true) then return false end
    if low:match("^%s*<") then return false end
    if low:find("[shift]", 1, true) then return false end
    return true
end

function _L.COLLECT.parse(raw)
    local count, rest = _L.stripColor(raw):match("Collected%s+(%d+)%s+(.+)")
    if not count then return nil end
    rest = rest:gsub("%.?%s*Rarity:.*$", ""):gsub("%.%s*$", "")
    return tonumber(count), rest
end

function _L.COLLECT.lockLabel(item)
    for _, l in ipairs(_L.COLLECT.LABELS) do if item:find(l, 1, true) then return l end end
end

function _L.COLLECT.onConsole(raw)
    if not _L.COLLECT.isSystemLine(raw) then return end
    local count, item = _L.COLLECT.parse(raw)
    if not count then return end
    _L.ledgerAdd("Collected", item, count)
    if _L.S.btk.busy or Script.GetTime() < (_L.S.btk.quietUntil or 0) then return end
    _L.addLog("Inventory", "Collected " .. count .. " " .. item)
    local label = _L.COLLECT.lockLabel(item)
    if not label then return end
    local now = Script.GetTime()
    if now < _L.COLLECT.graceUntil then return end
    if not _L.COLLECT.active then _L.COLLECT.active = true; _L.COLLECT.totals = {}; _L.COLLECT.order = {} end
    if not _L.COLLECT.totals[label] then _L.COLLECT.totals[label] = 0; _L.COLLECT.order[#_L.COLLECT.order + 1] = label end
    _L.COLLECT.totals[label] = _L.COLLECT.totals[label] + count
    _L.COLLECT.lastAt = now
    _L.TEL.autoConvert(label, count)
end

function _L.COLLECT.pump()
    if not _L.COLLECT.active or Script.GetTime() - _L.COLLECT.lastAt < _L.COLLECT.QUIET then return end
    local parts = {}
    for _, label in ipairs(_L.COLLECT.order) do parts[#parts + 1] = _L.COLLECT.totals[label] .. " " .. label end
    _L.COLLECT.reset()
    if #parts > 0 then _L.OUT.send("Collected " .. table.concat(parts, ", ")) end
end

_L.COLOR_NAMES  = { "Default", "White", "Light Grey", "Cyan", "Blue", "Green", "Yellow", "Orange", "Pink", "Red", "Purple" }
_L.COLOR_CODES  = { "`0", "`w", "`7", "`c", "`3", "`2", "`9", "`6", "`p", "`4", "`#" }
_L.EMOJI_NAMES  = { "None", "Random (all growmojis)", "Smile", "Cool", "Heart", "Grin", "Wink", "Party", "Wow" }
_L.EMOJI_CODES  = { "", "", "(smile)", "(cool)", "(heart)", "(grin)", "(wink)", "(party)", "(wow)" }
_L.EMOJI_POOL = {
    "sigh", "mad", "smile", "tongue", "wow", "no", "shy", "wink", "music", "lol", "yes", "love", "megaphone", "heart", "cool", "kiss", "agree", "see-no-evil", "dance", "build", "wl", "grow", "gems", "gtoken", "plead", "vend", "evil", "pizza", "alien", "clap", "turkey", "gift", "cake", "heartarrow", "shamrock", "grin", "ill", "oops", "sleep", "punch", "bheart", "cry", "party", "bunny", "cactus", "peace", "terror", "troll", "halo", "nuke", "pine", "football", "fireworks", "song", "ghost", "eyes", "weary", "moyai",
}
_L.emojiBag, _L.lastEmoji = {}, nil
function _L.nextEmoji()
    if #_L.emojiBag == 0 then
        for i, e in ipairs(_L.EMOJI_POOL) do _L.emojiBag[i] = e end
        for i = #_L.emojiBag, 2, -1 do
            local j = math.random(i)
            _L.emojiBag[i], _L.emojiBag[j] = _L.emojiBag[j], _L.emojiBag[i]
        end
        if #_L.emojiBag > 1 and _L.emojiBag[#_L.emojiBag] == _L.lastEmoji then _L.emojiBag[1], _L.emojiBag[#_L.emojiBag] = _L.emojiBag[#_L.emojiBag], _L.emojiBag[1] end
    end
    _L.lastEmoji = table.remove(_L.emojiBag)
    return _L.lastEmoji
end
_L.SKIN_PRESETS = {
    { "Black", 0, 0, 0 }, { "White", 255, 255, 255 }, { "Red", 255, 0, 0 }, { "Yellow", 255, 255, 0 },
    { "Green", 0, 255, 0 }, { "Blue", 0, 102, 255 }, { "Purple", 153, 25, 230 }, { "Pink", 255, 102, 204 },
}

math.randomseed(os.time())
function _L.setSkin(r, g, b)
    _L.sendDialogReturn(string.format("dialog_name|skinpicker\nred|%d\ngreen|%d\nblue|%d\ntransparency|0", r, g, b))
end

_L.WM_PREFIX = "`4[`cS`6H`eI`2F`3T`4]"
function _L.decorateChat(text)
    if _L.stripColor(text):sub(1, 7):upper() == "[SHIFT]" then return nil end
    local color = _L.cfg.ColorIdx > 1 and _L.COLOR_CODES[_L.cfg.ColorIdx] or "`w"
    local emoji = "(" .. _L.nextEmoji() .. ")"
    local out = _L.WM_PREFIX .. emoji .. "`w: " .. color .. text
    if #out > 120 then out = "[SHIFT]" .. emoji .. ": " .. text end
    if #out > 120 then return nil end
    return out
end

function _L.calculate(expr)
    local s = tostring(expr or ""):gsub("%s+", "")
    if s == "" then return nil, "Empty expression" end
    if s:find("[^%d%+%-%*/%%%.%(%)]") then return nil, "Unsupported character" end
    local pos = 1
    local expression
    local function peek() return s:sub(pos, pos) end
    local function number()
        local n = s:match("^%d*%.?%d+", pos) or s:match("^%d+%.?", pos)
        if not n then error("Number expected at position " .. pos, 0) end
        pos = pos + #n
        return tonumber(n)
    end
    local function factor()
        local c = peek()
        if c == "-" then pos = pos + 1; return -factor() end
        if c == "+" then pos = pos + 1; return factor() end
        if c == "(" then
            pos = pos + 1
            local v = expression()
            if peek() ~= ")" then error("Missing )", 0) end
            pos = pos + 1
            return v
        end
        return number()
    end
    local function term()
        local v = factor()
        while true do
            local c = peek()
            if c == "*" then pos = pos + 1; v = v * factor()
            elseif c == "/" then
                pos = pos + 1
                local d = factor()
                if d == 0 then error("Division by zero", 0) end
                v = v / d
            elseif c == "%" then
                pos = pos + 1
                local d = factor()
                if d == 0 then error("Modulo by zero", 0) end
                v = math.fmod(v, d)
            else return v end
        end
    end
    expression = function()
        local v = term()
        while true do
            local c = peek()
            if c == "+" then pos = pos + 1; v = v + term()
            elseif c == "-" then pos = pos + 1; v = v - term()
            else return v end
        end
    end
    local ok, result = pcall(function()
        local v = expression()
        if pos <= #s then error("Unexpected '" .. peek() .. "'", 0) end
        return v
    end)
    if not ok then return nil, tostring(result) end
    return result, s
end

function _L.runCalc(expr)
    local value, info = _L.calculate(expr)
    if value == nil then
        _L.S.calcResult = "Error: " .. tostring(info)
        return false, _L.S.calcResult
    end
    local shown = (value % 1 == 0 and math.abs(value) < 1e15) and string.format("%.0f", value) or string.format("%.8g", value)
    _L.S.calcResult = info .. " = " .. shown
    table.insert(_L.S.calcHistory, 1, _L.S.calcResult)
    if #_L.S.calcHistory > 6 then table.remove(_L.S.calcHistory) end
    return true, _L.S.calcResult
end

_L.itemCache = nil
function _L.loadItemCache()
    if _L.itemCache then return _L.itemCache end
    local ok, list = pcall(GetItemInfoList)
    if not ok or type(list) ~= "table" then return nil end
    _L.itemCache = {}
    for _, it in ipairs(list) do
        _L.itemCache[#_L.itemCache + 1] = { id = it.id, name = it.name or "", lower = (it.name or ""):lower(),
            rarity = it.rarity, breakhit = it.breakhit, growtime = it.growtime }
    end
    return _L.itemCache
end

function _L.searchItems(query)
    query = _L.trim(query)
    if query == "" then _L.S.itemResults = "Type a name or ID and press Search."; return end
    local cache = _L.loadItemCache()
    if not cache then _L.S.itemResults = "Item definitions are not loaded yet."; return end
    local lines, id = {}, tonumber(query)
    local q = query:lower()
    for _, it in ipairs(cache) do
        if (id and it.id == id) or (not id and it.lower:find(q, 1, true)) then
            lines[#lines + 1] = string.format("%d  %s  (rarity %s, %s hits)", it.id, it.name,
                tostring(it.rarity), tostring(it.breakhit))
            if #lines >= 12 then break end
        end
    end
    _L.S.itemResults = #lines > 0 and table.concat(lines, "\n") or ("No items matched \"" .. query .. "\".")
end

function _L.fishTick(now)
    local f = _L.S.fish
    if not f.enabled then return end
    local me = _L.localPlayer()
    if not me or not me.pos then return end
    if f.state == "idle" then
        if _L.itemCount(_L.cfg.FishBait) <= 0 then
            _L.notify("`4Out of bait (ID " .. _L.cfg.FishBait .. "). Auto Fish stopped.")
            f.enabled = false; return
        end
        f.x = math.floor(me.pos.x / 32) + (_L.cfg.FishDir == 1 and 1 or -1)
        f.y = math.floor(me.pos.y / 32) + 1
        f.bite = false; f.cast = f.cast + 1
        SendPacketRaw(false, { type = 3, value = _L.cfg.FishBait, px = f.x, py = f.y, x = me.pos.x, y = me.pos.y })
        f.state, f.until_ = "waiting", now + 45000
    elseif f.state == "waiting" then
        if f.bite then
            SendPacketRaw(false, { type = 3, value = _L.cfg.FishBait, px = f.x, py = f.y, x = me.pos.x, y = me.pos.y })
            f.caught = f.caught + 1
            f.state, f.until_ = "cooldown", now + 600
        elseif now >= f.until_ then
            f.state = "idle"
        end
    elseif f.state == "cooldown" and now >= f.until_ then
        f.state = "idle"
    end
end

_L.AP = { pending = {}, names = {}, uidStore = {}, UNITS = { wl = 1, dl = 100, bgl = 10000, black = 1000000, bl = 1000000 } }
function _L.AP.key(s) return (_L.trim(_L.stripColor(s)):lower()) end
function _L.AP.now() return Script.GetTime() end
function _L.AP.later(ms, fn) _L.queueJob(ms, fn) end
function _L.AP.popup(netid, button) _L.sendDialogReturn("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|" .. button) end
function _L.AP.uidSet() return _L.AP.uidStore end
function _L.AP.setCfg(k, v) _L.Config.set(k, v) end
function _L.AP.loadUids() _L.AP.uidStore = {}; for id in tostring(_L.cfg.PullBlacklist or ""):gmatch("%d+") do _L.AP.uidStore[tonumber(id)] = true end end
function _L.AP.saveUids() local l = {}; for id in pairs(_L.AP.uidStore) do l[#l + 1] = id end table.sort(l); _L.Config.set("PullBlacklist", table.concat(l, ",")) end
function _L.AP.pull(netid, uid, name)
    if _L.AP.isBlocked(uid, name) then return end
    local t = Script.GetTime()
    if _L.S.pullCooldown[netid] and t - _L.S.pullCooldown[netid] <= 500 then return end
    _L.S.pullCooldown[netid] = t
    _L.AP.popup(netid, "pull")
    local who = _L.cleanName(name or "Player")
    _L.addLog("General", "Auto Pull -> " .. who)
    if _L.cfg.WrenchPullText ~= "" then _L.sendChat(_L.expand(_L.cfg.WrenchPullText, who)) end
end

function _L.AP.parseAmount(text)
    local t = tostring(text or ""):lower():gsub("%s+", "")
    if t == "" or t == "off" or t == "0" then return 0 end
    local num, unit = t:match("^(%d+%.?%d*)(%a*)$")
    if not num then return nil end
    local per = (unit == "") and 100 or _L.AP.UNITS[unit]
    if not per then return nil end
    local wl = math.floor(tonumber(num) * per + 0.5)
    if wl <= 0 or wl > 2000000000 then return nil end
    return wl
end
function _L.AP.fmtMin() return (_L.cfg.PullMinWL or 0) > 0 and _L.BK.fmtValue(_L.cfg.PullMinWL) or "off" end
function _L.AP.isBlocked(uid, name) return (uid and _L.AP.uidSet()[uid]) or _L.AP.names[_L.AP.key(name)] or false end
function _L.AP.count() local n = 0; for _ in pairs(_L.AP.names) do n = n + 1 end for _ in pairs(_L.AP.uidSet()) do n = n + 1 end return n end
function _L.AP.listText()
    local l = {}
    for nm in pairs(_L.AP.names) do l[#l + 1] = nm end
    for id in pairs(_L.AP.uidSet()) do l[#l + 1] = "#" .. id end
    table.sort(l)
    return "Auto Pull blacklist: " .. (#l > 0 and table.concat(l, ", ") or "empty")
end
function _L.AP.loadNames()
    _L.AP.names = {}
    for nm in tostring(_L.cfg.PullBlacklistNames or ""):gmatch("[^;]+") do _L.AP.names[nm] = true end
    if _L.AP.loadUids then _L.AP.loadUids() end
end
function _L.AP.persist()
    local l = {}
    for nm in pairs(_L.AP.names) do l[#l + 1] = nm end
    table.sort(l)
    _L.AP.setCfg("PullBlacklistNames", table.concat(l, ";"))
    _L.AP.saveUids()
end
function _L.AP.edit(action, arg)
    arg = _L.trim(arg)
    if arg == "" or arg:find(";", 1, true) then return false, "Give a player name or a user ID." end
    local uid = arg:match("^%d+$") and tonumber(arg)
    local set, k = _L.AP.names, _L.AP.key(arg)
    if uid then set, k = _L.AP.uidSet(), uid end
    if action == "add" then set[k] = true else set[k] = nil end
    _L.AP.persist()
    return true, (action == "add" and "Auto Pull will skip " or "Auto Pull will pull again: ") .. arg
end
function _L.AP.inventoryWL(d)
    local function num(v) return tonumber((tostring(v or "0"):gsub(",", ""))) or 0 end
    local function amt(id) return num(d:match("|" .. id .. "|([%d,]+)|")) end
    local owner = _L.trim(_L.stripColor(d:match("add_label_with_icon|big|(.-)``'s Inventory") or ""))
    local bank = num(d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)"))
    return owner, amt(11550) * 1000000 + (amt(7188) + bank) * 10000 + amt(1796) * 100 + amt(242)
end
function _L.AP.consider(netid, uid, name)
    if _L.AP.isBlocked(uid, name) then return end
    if (_L.cfg.PullMinWL or 0) <= 0 then return _L.AP.pull(netid, uid, name) end
    local key = _L.AP.key(name)
    if _L.AP.pending[key] then return end
    local p = { netid = netid, uid = uid, name = name }
    _L.AP.pending[key] = p
    _L.AP.popup(netid, "viewinv")
    _L.AP.later(2500, function()
        if _L.AP.pending[key] ~= p then return end
        _L.AP.pending[key] = nil
        if _L.cfg.PullUnknown then _L.AP.pull(p.netid, p.uid, p.name)
        else _L.addLog("General", "Auto Pull skipped " .. _L.cleanName(p.name or "Player") .. " (balance could not be read)") end
    end)
end
function _L.AP.onInventory(d)
    if next(_L.AP.pending) == nil then return false end
    local owner, total = _L.AP.inventoryWL(d)
    local k, p = _L.AP.key(owner), nil
    if _L.AP.pending[k] then p = _L.AP.pending[k]; _L.AP.pending[k] = nil
    elseif not _L.S.smodal then
        local only, n = nil, 0
        for key in pairs(_L.AP.pending) do only = key; n = n + 1 end
        if n == 1 then p = _L.AP.pending[only]; _L.AP.pending[only] = nil end
    end
    if not p then return false end
    if total >= (_L.cfg.PullMinWL or 0) then _L.AP.pull(p.netid, p.uid, p.name)
    else _L.addLog("General", ("Auto Pull skipped %s (%s is below %s)"):format(_L.cleanName(p.name or "Player"), _L.BK.fmtValue(total), _L.BK.fmtValue(_L.cfg.PullMinWL))) end
    return true
end

function _L.handleSpawn(d)
    if d:find("type|local", 1, true) then _L.S.pullSuppressUntil = Script.GetTime() + 3000; _L.COLLECT.enterWorld(); return end
    if not _L.cfg.AutoPull or Script.GetTime() < (_L.S.pullSuppressUntil or 0) then return end
    local netid = tonumber(d:match("netID|(%d+)"))
    local name  = d:match("name|([^\n|]+)")
    local uid   = tonumber(d:match("userID|(%d+)"))
    local tx, ty = d:match("posXY|(%d+)|(%d+)")
    if not netid or not tx then return end
    tx, ty = math.floor(tonumber(tx) / 32), math.floor(tonumber(ty) / 32)
    for i = 1, 5 do
        local sx, sy = _L.cfg["Pull" .. i .. "X"], _L.cfg["Pull" .. i .. "Y"]
        if sx > 0 and sy > 0 and tx == sx and math.abs(ty - sy) <= 1 then
            _L.AP.consider(netid, uid, name)
            return
        end
    end
end

_L.MAGPLANT_FG = 5638
function _L.startMagScan()
    local m = _L.S.mag
    if m.running then _L.notify("`4A Magplant scan is already running."); return end
    local okw, w = pcall(GetWorld)
    if not okw or type(w) ~= "table" or not w.width or w.width <= 0 then _L.notify("`4Not in a world."); return end
    local rows = math.max(1, math.floor(16384 / w.width))
    local found = {}
    for y = 0, w.height - 1, rows do
        local ok, tiles = pcall(Client.GetTiles, 0, y, w.width, rows)
        if ok and type(tiles) == "table" then
            for _, t in ipairs(tiles) do if t.fg == _L.MAGPLANT_FG then found[#found + 1] = { x = t.x, y = t.y } end end
        end
    end
    if #found == 0 then _L.notify("`4No Magplants found in this world."); return end
    m.running, m.queue, m.idx, m.data, m.waitUntil = true, found, 0, {}, 0
    m.progress = "0 / " .. #found
    _L.notify("Scanning " .. #found .. " Magplants...")
end

function _L.magTick(now)
    local m = _L.S.mag
    if not m.running or now < m.waitUntil then return end
    m.idx = m.idx + 1
    if m.idx > #m.queue then
        local list = {}
        for id, e in pairs(m.data) do list[#list + 1] = { id = id, name = e.name, stock = e.stock } end
        table.sort(list, function(a, b) return a.stock > b.stock end)
        local lines = { "Scanned " .. #m.queue .. " Magplants." }
        for _, e in ipairs(list) do
            if #lines >= 14 then lines[#lines + 1] = "..."; break end
            lines[#lines + 1] = string.format("[%s] %s (ID %s)", _L.fmtNum(e.stock), e.name, e.id)
        end
        m.report, m.running = table.concat(lines, "\n"), false
        _L.notify("Magplant scan complete.")
        return
    end
    local t = m.queue[m.idx]
    SendPacketRaw(false, { type = 3, value = 32, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
    m.progress = m.idx .. " / " .. #m.queue
    m.waitUntil = now + (#m.queue > 10 and 450 or 700)
end

function _L.handleMagDialog(d)
    local clean = d:gsub("`.", "")
    local name, id = clean:match("add_label_with_icon|small|([^|]+)|left|(%d+)|")
    local stock = clean:match("Stock: (%d+) items%.")
    if name and id and stock then
        local e = _L.S.mag.data[id] or { name = name, stock = 0 }
        e.stock = e.stock + tonumber(stock)
        _L.S.mag.data[id] = e
    end
    _L.S.mag.waitUntil = 0
end

function _L.setAfk(on)
    if on and _L.S.afkSince == 0 then
        _L.S.afkSince = Script.GetTime()
        if _L.cfg.AfkMessage ~= "" then _L.sendChat(_L.cfg.AfkMessage) end
    elseif not on and _L.S.afkSince ~= 0 then
        _L.S.afkSince = 0
        if _L.cfg.AfkBackMessage ~= "" then _L.sendChat(_L.cfg.AfkBackMessage) end
    end
end

_L.S.adc = { last = 0, flip = false }
function _L.antiDcActive() return _L.cfg.AntiDC or (_L.cfg.AfkAntiDC and _L.S.afkSince ~= 0) end
function _L.antiDcTick(now)
    if not _L.antiDcActive() or now - _L.S.adc.last < _L.cfg.AntiDCInterval * 1000 then return end
    _L.S.adc.last = now
    local me = _L.localPlayer()
    if not (me and me.pos) then return end
    _L.S.adc.flip = not _L.S.adc.flip
    if _L.cfg.AntiDCMode == 2 then
        local px, py = _L.tilePos()
        if not px or not py then return end
        local tx = px + (_L.S.adc.flip and 1 or -1)
        pcall(FlyPath, tx, py, 120)
        _L.queueJob(900, function() pcall(FlyPath, px, py, 120) end)
    else
        SendPacketRaw(false, { type = 0, x = me.pos.x, y = me.pos.y, state = _L.S.adc.flip and 16 or 0 })
    end
end

function _L.remeValue(p) if p == 19 or p == 28 or p == 0 then return 0 end return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1)) end
function _L.qemeValue(p) if p >= 10 then return tonumber(string.sub(tostring(p), -1)) elseif p == 0 then return 1 else return p end end
function _L.lemeValue(p)
    if p == 1 or p == 10 or p == 29 then return 1 elseif p == 0 or p == 19 or p == 28 then return 0 end
    return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1))
end
function _L.cemeValue(p)
    if p == 0 or p == 19 or p == 28 then return 0 elseif p == 1 or p == 10 or p == 29 then return 1
    elseif p == 2 or p == 11 or p == 20 then return 2 elseif p == 3 or p == 12 or p == 21 or p == 30 then return 3 end
    return tonumber(string.sub(tostring(math.floor(p / 10) + (p % 10)), -1))
end
function _L.lewaValue(p)
    local j = p
    if p >= 10 then j = tonumber(string.sub(tostring(p), -1)) end
    if p == 10 or p == 20 or p == 30 then j = 0
    elseif p == 19 or p == 29 or p == 9 then j = 9
    elseif p == 1 or p == 11 or p == 21 or p == 31 or p == 0 then j = 1 end
    return j
end

_L.CASINO_MODES = { "Off", "Reme", "Qeme", "Leme", "Leme S", "Ceme", "Lewa", "All" }

_L.READERS = {
    { id = 1, name = "Reme", fn = function(p)
        local x = _L.remeValue(p)
        if x == 0 then return x, "win", 3 elseif x == 1 then return x, "lose" end
        return x end },
    { id = 3, name = "Leme", fn = function(p)
        local x = _L.lemeValue(p)
        if x == 1 then return x, "win", 3 elseif x == 0 then return x, "win", 4 elseif x == 2 or x == 9 then return x, "lose" end
        return x end },
    { id = 2, name = "Qeme", fn = function(p)
        local x = _L.qemeValue(p)
        if x == 0 then return x, "win", 3 elseif x == 1 or p == 0 then return x, "lose" end
        return x end },
    { id = 6, name = "Lewa", fn = function(p)
        local x, m = _L.lewaValue(p), _L.cfg.CasinoLewaMulti
        if x == 9 then return x, "win", 3 elseif x == 0 then return x, "win", m end
        if (m == 5 and x == 1) or (m == 6 and x <= 2 and x >= 1) or (m == 7 and x >= 1 and x <= 3) then return x, "lose" end
        return x end },
    { id = 5, name = "Ceme", fn = function(p)
        local x = _L.cemeValue(p)
        if x == 0 then return x, "win", 4 elseif x == 1 then return x, "lose" elseif x == 2 then return x, "win", 3
        elseif x == 3 then return x, "host" end
        return x end },
}
_L.READER_LEMES = { id = 4, name = "Leme S", fn = function(p)
    local x = _L.lemeValue(p)
    if p == 0 then return x, "lose" elseif x == 0 then return x, "win", 5 elseif x == 1 then return x, "win", 3
    elseif x == 2 or x == 9 then return x, "lose" end
    return x end }

function _L.readerCell(r, p, long)
    local x, verdict, mult = r.fn(p)
    local label = r.name
    if r.name == "Lewa" and long then label = "Lewa x" .. _L.cfg.CasinoLewaMulti end
    local tail = ""
    if verdict == "win" then tail = " `2WIN x" .. mult
    elseif verdict == "lose" then tail = " `4LOSE"
    elseif verdict == "host" then tail = " `bHOST" end
    if long then return "`9[`c" .. label .. " `w" .. x .. tail .. "`9]" end
    return "`9[`c" .. r.name .. " `w" .. x .. (verdict == "win" and " `2W" or verdict == "lose" and " `4L" or verdict == "host" and " `bH" or "") .. "`9]"
end

function _L.activeReaders()
    local mode, list = _L.cfg.CasinoMode, {}
    if mode == 7 then for _, r in ipairs(_L.READERS) do list[#list + 1] = r end
    elseif mode == 4 then list[1] = _L.READER_LEMES
    else for _, r in ipairs(_L.READERS) do if r.id == mode then list[1] = r end end end
    return list
end

function _L.casinoText(p, real, original)
    local tag = real and "`2[REAL] " or "`4[FAKE] "
    local long = _L.cfg.CasinoLong
    local cells = {}
    for _, r in ipairs(_L.activeReaders()) do cells[#cells + 1] = _L.readerCell(r, p, long) end
    local body = table.concat(cells, long and " `9| " or " ")
    if long then
        local head = original and (original .. " ") or ("`w[`2spin `wgot `b" .. p .. "`w!] ")
        return tag .. head .. "`9>> " .. body
    end
    if _L.cfg.CasinoFormat == 2 then return tag .. "`9(" .. p .. ") " .. body end
    return tag .. body .. " `9(" .. p .. ")"
end

_L.S.casino = { total = 0, real = 0, fake = 0, last = {}, zero = 0, nine = 0 }
function _L.casinoTrack(p, real)
    local c = _L.S.casino
    c.total = c.total + 1
    if real then c.real = c.real + 1 else c.fake = c.fake + 1 end
    table.insert(c.last, 1, p); c.last[11] = nil
    local x = _L.lewaValue(p)
    if x == 0 then c.zero = c.zero + 1 elseif x == 9 then c.nine = c.nine + 1 end
end
function _L.casinoStats()
    local c = _L.S.casino
    return "`9Spins`0: `c" .. c.total .. " `8(real " .. c.real .. " / fake " .. c.fake .. ")  `9Zeros`0: `c" .. c.zero .. "  `9Nines`0: `c" .. c.nine
end
function _L.casinoLast()
    local c = _L.S.casino
    return "`9Last 10`0: `c" .. (#c.last > 0 and table.concat(c.last, ", ") or "none")
end

function _L.annotateSpin(text)
    if _L.cfg.CasinoMode == 0 or not text:find("spun the wheel", 1, true) then return nil end
    if text:find("[REAL]", 1, true) or text:find("[FAKE", 1, true) then return nil end
    local real = not (text:find("<", 1, true) or text:find("[FAKE]", 1, true))
    local n = tonumber(_L.stripColor(text):match("and got (%d+)"))
    if not n then return nil end
    _L.addLog("Casino", (real and "" or "[FAKE] ") .. _L.stripColor(text))
    _L.casinoTrack(n, real)
    local out
    if real then out = _L.casinoText(n, true, text)
    else out = "`4[FAKE TYPER] `w" .. text end
    if _L.cfg.CasinoEcho then pcall(LogToConsole, "`c[Casino] " .. out) end
    return out
end

_L.S.spamIdx, _L.S.spamNextAt = 1, 0
function _L.spamList()
    local list = {}
    for part in (_L.cfg.SpamTexts .. "|"):gmatch("(.-)|") do
        part = _L.trim(part)
        if part ~= "" then list[#list + 1] = part end
    end
    return list
end
function _L.setSpamList(list) _L.Config.set("SpamTexts", table.concat(list, "|")) end
function _L.setSpam(on)
    _L.Config.set("SpamEnabled", on)
    if on and #_L.spamList() == 0 then
        _L.Config.set("SpamEnabled", false)
        _L.notify("`4Add at least one spam message first.")
        return
    end
    _L.S.spamNextAt = 0
    _L.notify("Auto-Spam is now " .. (_L.cfg.SpamEnabled and "`2ON" or "`4OFF"))
end
function _L.spamTick(now)
    if not _L.cfg.SpamEnabled or now < _L.S.spamNextAt then return end
    local list = _L.spamList()
    if #list == 0 then _L.cfg.SpamEnabled = false; return end
    if _L.S.spamIdx > #list then _L.S.spamIdx = 1 end
    _L.sendChat(list[_L.S.spamIdx])
    _L.S.spamIdx = _L.S.spamIdx + 1
    _L.S.spamNextAt = now + _L.cfg.SpamInterval
end

_L.S.sb  = { running = false, count = 0, nextAt = 0, startedAt = 0 }
_L.S.sdb = { running = false, count = 0, nextAt = 0 }
_L.MEGAPHONE_ID = 2480

SHIFTSB = (function()

local TAG        = "#ShiftSB"
local DELAY      = 180
local MAX_LEN    = 100
local WEBHOOK    = ""
local MAX_TRIES  = 30
local RETRY_SEC  = 8
local MAX_QUEUE  = 20

local queue = {}
local running, copySign = false, false
local total, sent, nextAt, lastSentAt = 0, 0, 0, 0
local world, lastMsg = "", ""
local home = nil
local totGems, totBgems, lastWasB = 0, 0, false
local reconnects = 0
local nickPending = false
local baseName = nil

local function say(text, delay)
  local line = "`c[ShiftSB]: `o" .. text
  LogToConsole(line)
  local ok, me = pcall(GetLocal)
  if ok and me and me.netid and me.netid ~= -1 then
    SendVariantList({[0] = "OnTalkBubble", [1] = me.netid, [2] = line}, -1, delay or 0)
  end
end

local function value(id)
  local c = UI.Get(id)
  return c and tostring(c.value or "") or ""
end

local function flag(id)
  local c = UI.Get(id)
  return c ~= nil and (c.value == true or c.value == 1)
end

local function strip(s) return (tostring(s):gsub("`.", "")) end

local function jesc(s)
  s = tostring(s):gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("%c", " ")
  return s
end

local function fmtGems(g)
  if g >= 1000000 then return string.format("%.1fM", g / 1000000)
  elseif g >= 1000 then return string.format("%.1fk", g / 1000) end
  return tostring(g)
end

local function status(t) UI.Set("xsb_status", {text = t}) end

local function firstWord(name)
  local n = strip(name):gsub("Dr%.", ""):gsub("@", ""):gsub(" of Legend", "")
                       :gsub("%[BOOST%]", ""):gsub("%[ELITE%]", "")
  return n:match("%S+") or n
end

local function hookUrl()
  local url = value("xsb_hook"):match("^%s*(.-)%s*$")
  if url:find("^https://discord%.com/api/webhooks/")
     or url:find("^https://discordapp%.com/api/webhooks/") then
    return url
  end
  return nil
end

local function enqueue(item)
  if value("xsb_hook") == "" then return end
  if #queue >= MAX_QUEUE then table.remove(queue, 1) end
  queue[#queue + 1] = item
end

local function post(text) enqueue({text = text}) end

local function postSB()
  local me = GetLocal()
  local gems = lastWasB and totBgems or totGems
  enqueue({
    sb = true,
    player = firstWord(me and me.name or "?"),
    gems = fmtGems(gems) .. (lastWasB and " Bgems" or " Gems"),
    world = world, sent = sent, total = total, msg = lastMsg,
    eta = math.max(0, (total - sent) * DELAY),
  })
end

local function field(name, val, inline)
  return string.format('{"name":"%s","value":"%s","inline":%s}',
    jesc(name), jesc(val), inline and "true" or "false")
end

local function flush()
  if #queue == 0 then return end
  local url = hookUrl()
  local item = table.remove(queue, 1)
  if not url then say("`4That is not a Discord webhook link") return end

  local id = value("xsb_discord"):match("%d+")
  local mention = id and ("<@" .. id .. ">") or ""
  local allowed = id and ('{"users":["' .. id .. '"]}') or '{"parse":[]}'
  local body
  if item.sb then
    local fields = table.concat({
      field("Player", item.player .. (id and ("\n" .. mention) or ""), false),
      field("Total gems", item.gems, true),
      field("World", item.world, true),
      field("Broadcast", item.sent .. " / " .. item.total, true),
      field("Text", strip(item.msg), false),
      field("ETA", (item.eta // 60) .. " min " .. (item.eta % 60) .. " sec", false),
    }, ",")
    body = '{"username":"ShiftProxy SB","allowed_mentions":' .. allowed ..
      ',"embeds":[{"title":"Super Broadcast","color":14177041,"fields":[' .. fields .. ']}]}'
  else
    body = '{"username":"ShiftProxy SB","content":"' .. jesc(strip(item.text)) ..
      '","allowed_mentions":{"parse":[]}}'
  end
  local r = MakeRequest(url, "POST", {["Content-Type"] = "application/json"}, body, 5000)
  if r.error then say("`4Webhook failed (" .. tostring(r.status) .. ")") end
end

local function curWorld()
  local ok, w = pcall(GetWorld)
  if ok and type(w) == "table" and w.name and w.name ~= "" then return w.name end
  return nil
end

local function inTarget()
  local n = curWorld()
  if not n or world == "" or n:upper() ~= world:upper() then return false end
  local ok, me = pcall(GetLocal)
  return ok and me ~= nil and me.netid ~= nil and me.netid ~= -1
end

local function myTile()
  local ok, me = pcall(GetLocal)
  if not ok or not me or not me.pos then return nil end
  return math.floor(me.pos.x / 32), math.floor(me.pos.y / 32)
end

local function atHome()
  local x, y = myTile()
  return x and home and math.abs(x - home.x) <= 1 and math.abs(y - home.y) <= 1
end

local function goBack()
  if not home then return end
  for _ = 1, 6 do
    if not running or atHome() then return end
    pcall(FlyPath, home.x, home.y, 240)
    for _ = 1, 12 do
      Sleep(250)
      if not running or atHome() then return end
    end
  end
end

local function applyNick()
  if not baseName then return end
  local cmd
  if flag("xsb_nickmod") then cmd = "/nick `#@" .. baseName .. "`9[" .. world .. "]"
  elseif flag("xsb_nickmvp") then cmd = "/nick " .. baseName .. "x" .. world end
  if cmd then
    SendPacket(2, "action|input\n|text|" .. cmd)
    Sleep(1600)
  end
end

local function finish(text, warp)
  if not running then return end
  running = false
  local msg = text .. " (" .. sent .. "/" .. total .. ")"
  status(msg)
  say("`2" .. msg)
  post(msg .. " in " .. world .. " | gems " .. fmtGems(totGems) .. ", bgems " .. fmtGems(totBgems))
  local dest = value("xsb_wdone"):match("^%s*(.-)%s*$")
  if warp and dest ~= "" then
    SendPacket(2, "action|input\n|text|/warp " .. dest)
  end
end

local function stop(why, verbose)
  if not running then if verbose then say("`cSB is not running.") end return end
  finish(why or "SB stopped", false)
end

local function build()
  local m = value("xsb_msg"):gsub("[\r\n|]", " ")
  m = m:gsub("#[Ss][Hh][Ii][Ff][Tt][Pp][Rr][Oo][Xx][Yy]", "")
  m = m:match("^%s*(.-)%s*$")
  if m == "" then return nil end
  local room = MAX_LEN - #TAG - 1
  if #m > room then
    m = m:sub(1, room)
    m = m:match("^(.*)%s%S*$") or m
    m = m:gsub("%(%w*$", "")
    m = m:match("^%s*(.-)%s*$")
  end
  return m .. " " .. TAG
end

local function start()
  if running then say("`cSB is already running."); return end
  local n = math.floor(tonumber(value("xsb_amount")) or 0)
  if n <= 0 then status("Amount must be above 0"); say("`4Amount must be above 0"); return end
  if not build() then status("Message is empty"); say("`4SB message is empty. Type one in the menu or the SB window."); return end
  local name = curWorld()
  if not name then status("Join a world first"); say("`4Join a world first."); return end
  world = name
  local x, y = myTile()
  home = x and {x = x, y = y} or nil
  if not baseName then baseName = firstWord(GetLocal().name) end
  total, sent, nextAt, lastSentAt = n, 0, 0, 0
  totGems, totBgems, reconnects = 0, 0, 0
  running = true
  say("`2Super Broadcast started `oin `w" .. world)
  post("SB started in " .. world .. ". Amount: " .. n)
  say("`9Amount: `w" .. n .. " `9Duration: `w" .. ((n - 1) * DELAY // 60) .. " min", 1500)
end

local function reconnect()
  if inTarget() then return true end
  if not flag("xsb_autorec") then stop("Disconnected, SB stopped") return false end
  post("Lost connection to " .. world .. ", reconnecting...")
  for i = 1, MAX_TRIES do
    if not running then return false end
    status(string.format("Reconnecting %d/%d to %s", i, MAX_TRIES, world))
    if not inTarget() then
      SendPacket(3, "action|join_request\nname|" .. world .. "|\ninvitedWorld|0")
      for _ = 1, 32 do
        Sleep(250)
        if inTarget() then break end
      end
    end
    if inTarget() then
      Sleep(1500)
      goBack()
      reconnects = reconnects + 1
      say("`2Reconnected to `w" .. world)
      post("Reconnected to " .. world .. " (#" .. reconnects .. ")")
      nextAt = math.max(nextAt, os.time() + 2)
      nickPending = true
      return true
    end
    for _ = 1, RETRY_SEC * 4 do
      if not running then return false end
      Sleep(250)
      if inTarget() then break end
    end
  end
  stop("Reconnect failed, SB stopped")
  return false
end

local function sendSB()
  if not reconnect() then return end
  lastMsg = build()
  if not lastMsg then stop("Message is empty") return end
  sent = sent + 1
  nextAt = os.time() + DELAY
  lastSentAt = os.time()
  say("`eSending SB `w" .. sent .. "/" .. total)
  LogToConsole("[ShiftSB] sending: /sb " .. lastMsg)
  SendPacket(2, "action|input\n|text|/sb " .. lastMsg)
  say("`9Remaining: `w" .. (total - sent), 1500)
  postSB()
end

local function tick()
  if nickPending then nickPending = false applyNick() end
  if not running then return end

  if not inTarget() then
    if not reconnect() then return end
  end

  if sent >= total then
    if os.time() >= lastSentAt + 10 then finish("All SBs sent", true) end
    return
  end

  local left = math.max(0, nextAt - os.time())
  if left == 0 then
    sendSB()
  else
    local rem = (total - sent) * DELAY
    status(string.format("Sent %d/%d | next %d:%02d | ETA %dm | Gems %s%s",
      sent, total, left // 60, left % 60, rem // 60,
      fmtGems(totGems), totBgems > 0 and (" + " .. fmtGems(totBgems) .. " Bgems") or ""))
  end
end

local function setCopy(on)
  copySign = on
  UI.Set("xsb_copy", {text = on and "Copy Sign: waiting, wrench a sign" or "Copy Sign"})
end

local function build_ui()
UI.Window("xsb_win", {title = "ShiftProxy | Auto SB v2", width = 400, height = 560})
UI.Text("xsb_l1", {parent = "xsb_win", text = "SB message"})
UI.Input("xsb_msg", {parent = "xsb_win", value = ""})
UI.Button("xsb_copy", {parent = "xsb_win", text = "Copy Sign"})
UI.Text("xsb_l2", {parent = "xsb_win", text = "Amount of SBs (1 every 3 min)"})
UI.Input("xsb_amount", {parent = "xsb_win", value = "20"})
UI.Text("xsb_l4", {parent = "xsb_win", text = "World to warp to when done (optional)"})
UI.Input("xsb_wdone", {parent = "xsb_win", value = ""})
UI.Checkbox("xsb_autorec", {parent = "xsb_win", text = "Auto reconnect + walk back", value = true})
UI.Checkbox("xsb_nickmod", {parent = "xsb_win", text = "Auto nick (Mod style)", value = false})
UI.Checkbox("xsb_nickmvp", {parent = "xsb_win", text = "Auto nick (MVP style)", value = false})
UI.Text("xsb_l3", {parent = "xsb_win", text = "Discord webhook (optional)"})
UI.Input("xsb_hook", {parent = "xsb_win", value = WEBHOOK})
UI.Text("xsb_l5", {parent = "xsb_win", text = "Discord ID to ping (optional)"})
UI.Input("xsb_discord", {parent = "xsb_win", value = ""})
UI.Button("xsb_test", {parent = "xsb_win", text = "TEST WEBHOOK"})
UI.Button("xsb_start", {parent = "xsb_win", text = "START"})
UI.Button("xsb_stop", {parent = "xsb_win", text = "STOP"})
UI.Button("xsb_hide", {parent = "xsb_win", text = "HIDE (/sbui to show)"})
UI.Text("xsb_status", {parent = "xsb_win", text = "Idle | " .. TAG .. " is added automatically"})

end
Script.On("OnUI", "shiftsb_ui", function(id, event, val)
  if event == "click" then
    if id == "xsb_start" then start()
    elseif id == "xsb_stop" then stop()
    elseif id == "xsb_test" then post("ShiftProxy webhook works")
    elseif id == "xsb_copy" then setCopy(not copySign)
    elseif id == "xsb_hide" then UI.Set("xsb_win", {visible = false}) end
  elseif event == "change" then
    local on = (val == 1 or val == true)
    if id == "xsb_nickmod" and on then UI.Set("xsb_nickmvp", {value = false}) end
    if id == "xsb_nickmvp" and on then UI.Set("xsb_nickmod", {value = false}) end
    if (id == "xsb_nickmod" or id == "xsb_nickmvp") and on and curWorld() then
      if not baseName then baseName = firstWord(GetLocal().name) end
      if world == "" then world = curWorld() end
      nickPending = true
    end
  end
end)

AddHook("OnVariant", "shiftsb_watch", function(v)
  if copySign and v[0] == "OnDialogRequest" then
    local sign = tostring(v[1]):match("add_text_input|display_text||([^|]*)|")
    if sign then
      UI.Set("xsb_msg", {value = sign})
      setCopy(false)
      say("`2Sign text copied: `w" .. sign)
      return true
    end
  elseif running and v[0] == "OnConsoleMessage" then
    local m = tostring(v[1])
    if m:find("have a pending one", 1, true) and sent > 0 then
      sent = sent - 1
      nextAt = os.time() + 30
      say("`4SB pending, retrying in 30s")
    elseif m:find("annoy with broadcasts again", 1, true) then

      if sent < total and nextAt > os.time() then nextAt = os.time() end
    elseif m:find("sent", 1, true) and m:find("Gems", 1, true) then
      local b = m:match("([%d,]+) Black Gems")
      if b then
        totBgems = totBgems + (tonumber((b:gsub(",", ""))) or 0)
        lastWasB = true
      else
        local g = m:match("([%d,]+) Gems")
        totGems = totGems + (tonumber(((g or "0"):gsub(",", ""))) or 0)
        lastWasB = false
      end
    end
  end
  return false
end)

local function open()
  if not UI.Get("xsb_win") then build_ui() end
  UI.Set("xsb_win", {visible = true})
end
return {
  open = open,
  start = function() open() start() end,
  stop = function(verbose) stop(nil, verbose) end,
  copy = function() open() setCopy(not copySign) end,
  reset = function() sent = 0; say("`2SB counter reset") end,
  begin = function(msg, amount)
    open()
    if msg and msg ~= "" then UI.Set("xsb_msg", {value = msg}) end
    if amount and tonumber(amount) then UI.Set("xsb_amount", {value = tostring(math.floor(tonumber(amount)))}) end
    start()
  end,
  isRunning = function() return running end,
  loop = function() tick() flush() end,
}
end)()

function _L.startSDB(reset)
    local sdb = _L.S.sdb
    if _L.trim(_L.cfg.SDBLine1 .. _L.cfg.SDBLine2 .. _L.cfg.SDBLine3) == "" then _L.notify("`4Enter at least one SDB line first."); return end
    if reset or sdb.count >= _L.cfg.SDBMax then sdb.count = 0 end
    sdb.running, sdb.nextAt = true, 0
    _L.notify(string.format("Super Duper Broadcast `2started`w: %d to send.", _L.cfg.SDBMax - sdb.count))
end
function _L.stopSDB() if _L.S.sdb.running then _L.S.sdb.running = false; _L.notify("Super Duper Broadcast `4stopped") end end
function _L.resetSDB() _L.S.sdb.count = 0 end

function _L.broadcastTick(now)
    local sdb = _L.S.sdb
    if sdb.running and now >= sdb.nextAt then
        if _L.itemCount(_L.MEGAPHONE_ID) <= 0 then
            sdb.running = false
            _L.notify("`4You have no Megaphone. SDB stopped.")
            return
        end
        _L.sendDialogReturn("dialog_name|megaphone\nline|" .. _L.cfg.SDBLine1 .. "\nline2|" .. _L.cfg.SDBLine2 .. "\nline3|" .. _L.cfg.SDBLine3)
        sdb.count = sdb.count + 1
        _L.notify(string.format("SDB sent `2%d`w/`4%d", sdb.count, _L.cfg.SDBMax))
        if sdb.count >= _L.cfg.SDBMax then sdb.running = false; _L.notify("`2Super Duper Broadcast finished."); return end
        local minutes = (_L.cfg.SDBExtraTimer == 0) and 3 or (5 + _L.cfg.SDBExtraTimer)
        sdb.nextAt = now + minutes * 60000 - 6000
    end
end

_L.S.btk = { p1 = 0, p2 = 0, prize = 0, winner = nil, busy = false, seq = nil, seats = {} }
_L.BTK_POS = {
    { "Host Center", "BTKCenter" },
}
_L.BTK_BLACK, _L.BTK_BLUE, _L.BTK_DL, _L.BTK_WL = 11550, 7188, 1796, 242
_L.CHAND_ID = 340

function _L.runSeq(steps, onDone)
    local i = 0
    local epoch = _L.BK.epoch or 0
    local finished = false
    local function finish(stopped)
        if finished then return end
        finished = true
        if onDone then
            local okd, err = pcall(onDone, stopped)
            if not okd then _L.addLog("Errors", "Seq onDone failed: " .. tostring(err)) end
        end
    end
    local function nextStep()
        if finished then return end
        if (_L.BK.epoch or 0) ~= epoch then finish(true); return end
        i = i + 1
        if i > #steps then finish(false); return end
        local ok, wait = pcall(steps[i])
        if not ok then _L.addLog("Errors", "BTK step failed: " .. tostring(wait)); _L.notify("`cA BTK step failed, check the log."); wait = "stop" end
        if wait == "stop" then finish(true); return end
        if type(wait) == "table" and wait.insert then
            for k, st in ipairs(wait.insert) do table.insert(steps, i + k, st) end
            wait = wait.after or 0
        end
        if type(wait) == "table" and wait.untilFn then
            local deadline = Script.GetTime() + (wait.timeout or 6000)
            local function poll()
                if finished then return end
                local okp, done = pcall(wait.untilFn)
                if (_L.BK.epoch or 0) ~= epoch then finish(true); return end
                if (okp and done) or Script.GetTime() >= deadline then
                    if wait.finish then pcall(wait.finish) end
                    _L.queueJob(wait.after or 10, nextStep)
                else _L.queueJob(wait.poll or 20, poll) end
            end
            _L.queueJob(wait.poll or 20, poll)
        else
            _L.queueJob(tonumber(wait) or 40, nextStep)
        end
    end
    _L.queueJob(0, nextStep)
end

function _L.snapTo(x, y, state)
    local me = _L.localPlayer()
    pcall(SetLocalPos, x * 32, y * 32)
    SendPacketRaw(false, { type = 0, netid = me and me.netid or 0, x = x * 32, y = y * 32, px = -1, py = -1, state = state or 0, extrasize = 0 })
end

function _L.goTo(x, y)
    local px, py = _L.tilePos()
    if px == x and py == y then return 0 end
    _L.snapTo(x, y)
    return { untilFn = function() local qx, qy = _L.tilePos(); return qx == x and qy == y end,
        timeout = 1200, after = 40,
        finish = function() local qx, qy = _L.tilePos(); if qx ~= x or qy ~= y then _L.snapTo(x, y) end end }
end

function _L.btkP(prefix) return { x = _L.cfg[prefix .. "X"], y = _L.cfg[prefix .. "Y"] } end
function _L.btkList(key)
    local t = {}
    for x, y in tostring(_L.cfg[key] or ""):gmatch("(%d+),(%d+)") do t[#t + 1] = { x = tonumber(x), y = tonumber(y) } end
    return t
end

function _L.BK.listAdd(key, max, label, x, y)
    local list = _L.btkList(key)
    if #list >= max then _L.notify("`c" .. label .. " already has " .. max .. " tile(s). Clear it first."); return end
    for _, t in ipairs(list) do if t.x == x and t.y == y then _L.notify("`cThat tile is already in " .. label .. "."); return end end
    list[#list + 1] = { x = x, y = y }
    local parts = {}
    for _, t in ipairs(list) do parts[#parts + 1] = t.x .. "," .. t.y end
    _L.Config.set(key, table.concat(parts, ";"))
    _L.BK.saveWorld()
    _L.notify(label .. " tile " .. #list .. "/" .. max .. " set to (" .. x .. ", " .. y .. ")")
end

function _L.BK.listClear(key, label) _L.Config.set(key, ""); _L.BK.saveWorld(); _L.notify(label .. " tiles cleared.") end

function _L.btkAddBreak(side)
    local x, y = _L.tilePosAny()
    if not x then _L.notify("`cYou are not in a world."); return end
    local max = (_L.cfg.BTKChandTiles == 1) and 1 or 3
    _L.BK.listAdd("BTKBreak" .. side .. "List", max, "Break P" .. side, x, y)
end
function _L.btkClearBreak(side) _L.BK.listClear("BTKBreak" .. side .. "List", "Break P" .. side) end
function _L.btkListText(key)
    local parts = {}
    for _, t in ipairs(_L.btkList(key)) do parts[#parts + 1] = "(" .. t.x .. "," .. t.y .. ")" end
    return #parts == 0 and "none" or table.concat(parts, " ")
end

function _L.btkPositions()
    local function tiles(key, legacy)
        local l = _L.btkList(key)
        if #l == 0 and (_L.cfg[legacy .. "X"] or 0) > 0 then l = { { x = _L.cfg[legacy .. "X"], y = _L.cfg[legacy .. "Y"] } } end
        return l
    end
    return {
        b1 = tiles("BTKBet1List", "BTKBet1"),
        b2 = tiles("BTKBet2List", "BTKBet2"),
        p1 = _L.btkList("BTKBreak1List"),
        p2 = _L.btkList("BTKBreak2List"),
        tax = tiles("BTKTaxList", "BTKTax"),
        center = _L.btkP("BTKCenter"),
    }
end

function _L.btkSetHere(label)
    local x, y = _L.tilePosAny()
    if not x then _L.notify("`cYou are not in a world."); return end
    local bs = label:match("^Bet P(%d)$")
    if bs then _L.BK.listAdd("BTKBet" .. bs .. "List", 2, label, x, y); return end
    if label == "Tax Tile" then _L.BK.listAdd("BTKTaxList", 5, label, x, y); return end
    for _, e in ipairs(_L.BTK_POS) do
        if e[1] == label then _L.Config.set(e[2] .. "X", x); _L.Config.set(e[2] .. "Y", y) end
    end
    _L.BK.saveWorld()
    _L.notify(label .. " set to (" .. x .. ", " .. y .. ")")
end

function _L.objectsList() local ok, o = pcall(Client.GetObjects); return ok and type(o) == "table" and o or {} end
function _L.objTile(o) return math.floor(o.pos.x / 32), math.floor(o.pos.y / 32) end

function _L.BK.worldLog(text) _L.addLog("Casino", "[" .. (_L.cfg.BTKMode == 2 and "BJ" or "BTK") .. "] " .. tostring(text)) end
function _L.BK.logEvent(text) _L.addLog("General", "[" .. (_L.cfg.BTKMode == 2 and "BJ" or "BTK") .. "] " .. tostring(text)) end

function _L.breakTiles(i)
    local p = _L.btkPositions()
    local list = (i == 1) and p.p1 or p.p2
    if _L.cfg.BTKMode == 2 or _L.cfg.BTKChandTiles == 1 then
        return list[1] and { list[1] } or {}
    end
    local out = {}
    for k = 1, math.min(#list, 3) do out[k] = list[k] end
    return out
end

function _L.BK.chandMaxPerTile()
    if _L.cfg.BTKMode == 2 then return 3 end
    return (_L.cfg.BTKChandTiles == 1) and 3 or 1
end

_L.S.btk.ch = { active = false, busy = false, tiles = {}, status = "Idle", gen = 0 }
function _L.chandTileEmpty(t)
    local ok, tile = pcall(GetTile, t.x, t.y)
    return ok and type(tile) == "table" and (tile.fg or 0) == 0
end
function _L.BK.confirmChands(tiles, ms)
    return function()
        return { untilFn = function()
            for _, t in ipairs(tiles) do if _L.chandTileEmpty(t) then return false end end
            return true
        end, timeout = ms or 1800, poll = 30, after = 0 }
    end
end
function _L.chandBroken(t)
    local ok, tile = pcall(GetTile, t.x, t.y)
    return ok and type(tile) == "table" and (tile.fg or 0) ~= _L.CHAND_ID
end
function _L.chandStop(msg)
    local ch = _L.S.btk.ch
    ch.active, ch.busy = false, false
    ch.status = msg or "Stopped"
    if msg then _L.notify("Chandeliers: " .. msg) end
end
function _L.chandTick(gen)
    local ch = _L.S.btk.ch
    if not ch.active or gen ~= ch.gen then return end
    local now = Script.GetTime()
    local max = _L.BK.chandMaxPerTile()
    local nextTile, finished = nil, true
    for _, t in ipairs(ch.tiles) do
        if t.placed then
            if not _L.chandTileEmpty(t) then
                t.seen, t.fails = true, 0
            elseif now - t.at > 1800 then
                t.placed = false
                if t.seen then
                    _L.BK.worldLog(string.format("Chandelier broken at (%d,%d) %d/%d", t.x, t.y, t.n, max))
                else
                    t.n = math.max(0, t.n - 1)
                    t.fails = (t.fails or 0) + 1
                    if t.fails >= 3 then
                        _L.chandStop(string.format("could not place at (%d,%d). Check range and backpack chandeliers.", t.x, t.y))
                        return
                    end
                end
            end
        end
        if not t.placed and t.n < max and not nextTile then nextTile = t end
        if t.placed or t.n < max then finished = false end
    end
    if finished then ch.done = true; _L.chandStop("all " .. max .. " placements used on every tile"); return end
    if nextTile and not ch.busy and not _L.S.btk.busy and _L.chandTileEmpty(nextTile) then
        if _L.itemCount(_L.CHAND_ID) <= 0 then _L.chandStop("no chandeliers left in your inventory."); return end
        ch.busy = true
        local t = nextTile
        ch.status = string.format("Placing (%d,%d) %d/%d", t.x, t.y, t.n + 1, max)
        _L.runSeq({
            _L.BK.centerStep(),
            function()
                SendPacketRaw(false, { type = 3, value = _L.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                t.n, t.placed, t.at, t.seen = t.n + 1, true, Script.GetTime(), false
                _L.notify("Chandelier placed " .. t.n .. "/" .. max)
                _L.BK.worldLog(string.format("Chandelier placed at (%d,%d) %d/%d", t.x, t.y, t.n, max))
                return 100
            end,
        }, function() ch.busy = false end)
    end
    _L.queueJob(100, function() _L.chandTick(gen) end)
end
function _L.chandStart()
    local ch = _L.S.btk.ch
    if ch.active then _L.notify("`cChandelier manager is already running."); return end
    ch.tiles = {}
    for side = 1, 2 do
        for _, t in ipairs(_L.breakTiles(side)) do
            local entry = { x = t.x, y = t.y, n = 0, placed = false, at = 0, seen = false, fails = 0 }
            if not _L.chandTileEmpty(entry) then entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), true end
            ch.tiles[#ch.tiles + 1] = entry
        end
    end
    if #ch.tiles == 0 then _L.notify("`cSelect at least one break tile first."); return end
    ch.gen = ch.gen + 1
    local gen = ch.gen
    ch.active, ch.busy, ch.done, ch.status = true, false, false, "Watching " .. #ch.tiles .. " tile(s)"
    _L.notify("Chandelier manager started on " .. #ch.tiles .. " tile(s) (" .. _L.BK.chandMaxPerTile() .. "x each)")
    _L.queueJob(150, function() _L.chandTick(gen) end)
end
function _L.chandText()
    local ch = _L.S.btk.ch
    local max = _L.BK.chandMaxPerTile()
    local parts = {}
    for _, t in ipairs(ch.tiles) do parts[#parts + 1] = string.format("(%d,%d) %d/%d%s", t.x, t.y, t.n, max, t.placed and "" or " broken") end
    return ch.status .. (#parts > 0 and ("\n" .. table.concat(parts, "  ")) or "")
end

_L.BK.PRESETS = {}
_L.BK.KEYS = {
    "BTKCenterX", "BTKCenterY", "BTKSpot1X", "BTKSpot1Y", "BTKSpot2X", "BTKSpot2Y",
    "BTKBet1List", "BTKBet2List", "BTKBreak1List", "BTKBreak2List", "BTKTaxList",
}
_L.S.btkWorlds = {}
_L.S.btk.setup = { active = false, step = 0 }

function _L.BK.worldKey(name)
    name = _L.trim(tostring(name or "")):upper()
    return name ~= "" and name or nil
end
function _L.BK.rawWorld()
    local ok, w = pcall(GetWorld)
    return ok and type(w) == "table" and _L.BK.worldKey(w.name) or nil
end
function _L.BK.currentWorld() return _L.BK.rawWorld() end
function _L.BK.ptsToText(pts)
    local parts = {}
    for _, t in ipairs(pts or {}) do parts[#parts + 1] = tostring(t[1]) .. "," .. tostring(t[2]) end
    return table.concat(parts, ";")
end
function _L.BK.snapshot()
    local snap = {}
    for _, k in ipairs(_L.BK.KEYS) do snap[k] = _L.cfg[k] end
    return snap
end
function _L.BK.restore(snap)
    for _, k in ipairs(_L.BK.KEYS) do _L.Config.set(k, snap and snap[k] or _L.SCHEMA[k][1]) end
end
function _L.BK.saveWorld()
    local key = _L.S.btk.world
    if key then _L.S.btkWorlds[key] = _L.BK.snapshot() end
end
function _L.BK.loadWorld(key)
    _L.S.btk.world = key
    _L.BK.restore(nil)
    if not key then return nil end
    if _L.S.btkWorlds[key] then _L.BK.restore(_L.S.btkWorlds[key]); return "saved" end
    local pre = _L.BK.PRESETS[key]
    if pre then
        if pre.center then _L.Config.set("BTKCenterX", pre.center[1]); _L.Config.set("BTKCenterY", pre.center[2]) end
        _L.Config.set("BTKBet1List", _L.BK.ptsToText(pre.b1)); _L.Config.set("BTKBet2List", _L.BK.ptsToText(pre.b2))
        _L.Config.set("BTKBreak1List", _L.BK.ptsToText(pre.p1)); _L.Config.set("BTKBreak2List", _L.BK.ptsToText(pre.p2))
        _L.Config.set("BTKTaxList", _L.BK.ptsToText(pre.tax))
        for i = 1, 2 do
            local sp = pre["spot" .. i]
            if sp then _L.Config.set("BTKSpot" .. i .. "X", sp[1]); _L.Config.set("BTKSpot" .. i .. "Y", sp[2]) end
        end
        _L.BK.saveWorld()
        return "preset"
    end
    return nil
end
function _L.BK.layoutReady()
    local p = _L.btkPositions()
    return p.center.x > 0 and #p.b1 > 0 and #p.b2 > 0 and #p.p1 > 0 and #p.p2 > 0
end
function _L.BK.onWorld(name)
    local b = _L.S.btk
    _L.BK.epoch = (_L.BK.epoch or 0) + 1
    _L.S.cmdBusy, _L.S.cmdBusyAt = false, nil
    if b.auto.on then _L.BK.autoStop("`cWorld changed, auto host stopped.") end
    if b.ch.active then _L.chandStop() end
    b.ch.busy = false
    if b.setup.active then b.setup.active = false end
    _L.BK.fly(false)
    b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2 = 0, 0, 0, 0, 0, nil, nil, nil
    b.m, b.seats = nil, {}
    if GP then GP.last, GP.announced, GP.changedAt = {}, {}, {} end
    local key = _L.BK.worldKey(name) or _L.BK.currentWorld()
    local how = _L.BK.loadWorld(key)
    if key and _L.S.authorized then
        if how then _L.notify("BTK/BJ layout loaded for " .. key .. (how == "preset" and " (preset)" or ""))
        else _L.addLog("General", "No BTK/BJ layout saved for " .. key .. " yet. Use /btksetup.") end
    end
end

_L.BK.STEPS = {
    { id = "center", text = "stand on your HOST CENTER tile, then punch ANY block" },
    { id = "b1",     text = "punch the P1 BET tiles (max 2)",   key = "BTKBet1List",   max = 2, label = "Bet P1" },
    { id = "b2",     text = "punch the P2 BET tiles (max 2)",   key = "BTKBet2List",   max = 2, label = "Bet P2" },
    { id = "p1",     text = "punch the P1 BREAK tile(s)",       key = "BTKBreak1List", dynamicMax = true, label = "Break P1" },
    { id = "p2",     text = "punch the P2 BREAK tile(s)",       key = "BTKBreak2List", dynamicMax = true, label = "Break P2" },
    { id = "tax",    text = "punch the TAX tiles (max 5)",      key = "BTKTaxList",    max = 5, label = "Tax Tile", optional = true },
    { id = "spot1",  text = "punch P1 PULL SPOT (for Full Auto)", optional = true },
    { id = "spot2",  text = "punch P2 PULL SPOT (for Full Auto)", optional = true },
}
function _L.BK.stepMax(s)
    if s.dynamicMax then return (_L.cfg.BTKChandTiles == 1) and 1 or 3 end
    return s.max or 1
end
function _L.BK.setupText()
    local st = _L.S.btk.setup
    local head = "World: " .. tostring(_L.S.btk.world or "none") .. (_L.BK.layoutReady() and "   layout ready" or "   layout incomplete")
    if not st.active then return head end
    local s = _L.BK.STEPS[st.step]
    local mtxt = s.dynamicMax and (" (max " .. _L.BK.stepMax(s) .. ")") or ""
    return head .. string.format("\nSETUP %d/%d: %s%s%s", st.step, #_L.BK.STEPS, s.text, mtxt, s.optional and " (/btknext to skip)" or "")
end
function _L.BK.setupPrompt()
    local st = _L.S.btk.setup
    local s = _L.BK.STEPS[st.step]
    local mtxt = s.dynamicMax and (" (max " .. _L.BK.stepMax(s) .. ")") or ""
    _L.notify(string.format("Setup %d/%d: %s%s", st.step, #_L.BK.STEPS, s.text, mtxt))
    if s.key then _L.say("`wDone with this step? Type `b/btknext `w(or press Next). Cancel with `b/btkcancel`w.")
    elseif s.optional then _L.say("`wNot needed? Type `b/btknext `wto skip.") end
end
function _L.BK.setupStart()
    local st, b = _L.S.btk.setup, _L.S.btk
    if st.active then _L.notify("`cSetup is already running. Use /btknext or /btkcancel."); return end
    if b.busy or b.auto.on then _L.notify("`cStop the auto host / wait for the running action first."); return end
    local key = _L.BK.currentWorld()
    if not key then _L.notify("`cJoin a world first."); return end
    if b.world ~= key then _L.BK.loadWorld(key) end
    st.active, st.step, st.backup, st.lastX, st.lastY, st.lastAt = true, 1, _L.BK.snapshot(), nil, nil, 0
    _L.BK.restore(nil)
    _L.notify("Guided setup for " .. key .. ". Punches only select tiles, nothing breaks.")
    _L.BK.setupPrompt()
end
function _L.BK.setupFinish()
    local st = _L.S.btk.setup
    st.active = false
    _L.BK.saveWorld()
    _L.notify("Setup done for " .. tostring(_L.S.btk.world) .. (_L.BK.layoutReady() and ". Ready to host." or ". Still incomplete."))
    _L.say("`wCenter: `2(" .. _L.cfg.BTKCenterX .. "," .. _L.cfg.BTKCenterY .. ")  `wPull: `2(" .. _L.cfg.BTKSpot1X .. "," .. _L.cfg.BTKSpot1Y .. ") / (" .. _L.cfg.BTKSpot2X .. "," .. _L.cfg.BTKSpot2Y .. ")")
    _L.say("`wBet P1: `2" .. _L.btkListText("BTKBet1List") .. "  `wBet P2: `2" .. _L.btkListText("BTKBet2List"))
    _L.say("`wBreak P1: `2" .. _L.btkListText("BTKBreak1List") .. "  `wBreak P2: `2" .. _L.btkListText("BTKBreak2List") .. "  `wTax: `2" .. _L.btkListText("BTKTaxList"))
end
function _L.BK.setupAdvance()
    local st = _L.S.btk.setup
    st.step = st.step + 1
    if st.step > #_L.BK.STEPS then _L.BK.setupFinish(); return end
    _L.BK.setupPrompt()
end
function _L.BK.setupNext()
    local st = _L.S.btk.setup
    if not st.active then _L.notify("`cNo setup running. Press Guided setup first."); return end
    local s = _L.BK.STEPS[st.step]
    local have
    if s.id == "center" then have = _L.cfg.BTKCenterX > 0
    elseif s.id == "spot1" then have = _L.cfg.BTKSpot1X > 0
    elseif s.id == "spot2" then have = _L.cfg.BTKSpot2X > 0
    else have = #_L.btkList(s.key) > 0 end
    if not have and not s.optional then _L.notify("`cThis step needs at least one tile: " .. s.text); return end
    _L.BK.setupAdvance()
end
function _L.BK.setupCancel()
    local st = _L.S.btk.setup
    if not st.active then _L.notify("`cNo setup is running."); return end
    st.active = false
    _L.BK.restore(st.backup)
    _L.BK.saveWorld()
    _L.notify("Setup cancelled, old layout restored")
end
function _L.BK.setupPunch(x, y)
    local st = _L.S.btk.setup
    if not st.active then return end
    local s = _L.BK.STEPS[st.step]
    if s.id == "center" then
        local cx, cy = _L.tilePosAny()
        if not cx then _L.notify("`cYou are not in a world."); return end
        _L.Config.set("BTKCenterX", cx); _L.Config.set("BTKCenterY", cy)
        _L.BK.saveWorld()
        _L.notify(string.format("Host center set to (%d, %d)", cx, cy))
        _L.BK.setupAdvance()
    elseif s.id == "spot1" or s.id == "spot2" then
        local idx = s.id == "spot1" and "1" or "2"
        _L.Config.set("BTKSpot" .. idx .. "X", x); _L.Config.set("BTKSpot" .. idx .. "Y", y)
        _L.BK.saveWorld()
        _L.notify(string.format("Pull spot P%s set to (%d, %d)", idx, x, y))
        _L.BK.setupAdvance()
    else
        local max = _L.BK.stepMax(s)
        _L.BK.listAdd(s.key, max, s.label, x, y)
        if #_L.btkList(s.key) >= max then _L.BK.setupAdvance() end
    end
end
function _L.BK.exportWorld()
    local key = _L.S.btk.world
    if not key then _L.notify("`cJoin a world first."); return end
    local function pts(l) local o = {}; for _, t in ipairs(l) do o[#o + 1] = "{" .. t.x .. ", " .. t.y .. "}" end return "{" .. table.concat(o, ", ") .. "}" end
    local line = string.format('["%s"] = { center = {%d, %d}, spot1 = {%d, %d}, spot2 = {%d, %d}, b1 = %s, b2 = %s, p1 = %s, p2 = %s, tax = %s },',
        key, _L.cfg.BTKCenterX, _L.cfg.BTKCenterY, _L.cfg.BTKSpot1X, _L.cfg.BTKSpot1Y, _L.cfg.BTKSpot2X, _L.cfg.BTKSpot2Y,
        pts(_L.btkList("BTKBet1List")), pts(_L.btkList("BTKBet2List")),
        pts(_L.btkList("BTKBreak1List")), pts(_L.btkList("BTKBreak2List")), pts(_L.btkList("BTKTaxList")))
    Log(line)
    _L.say("`wPaste this line into `bBK.PRESETS`w (also in the Logs tab):")
    _L.say("`2" .. line)
end

_L.BK.VAL   = { [242] = 1, [1796] = 100, [7188] = 10000, [11550] = 1000000 }
_L.BK.LOCKS = { 11550, 7188, 1796, 242 }
_L.BK.NAMES = { [11550] = "Black GL", [7188] = "BGL", [1796] = "DL", [242] = "WL" }
_L.BK.UP    = { [7188] = { 11550 }, [1796] = { 7188, 11550 }, [242] = { 1796, 7188, 11550 } }
_L.BK.DOWN  = { [1796] = { 242 }, [7188] = { 1796, 242 }, [11550] = { 7188, 1796, 242 } }
_L.BK.STACK, _L.BK.MAXSTACKS = 250, 20

function _L.BK.fmt(wl)
    local parts = {}
    for _, id in ipairs(_L.BK.LOCKS) do
        local n = math.floor(wl / _L.BK.VAL[id]); wl = wl % _L.BK.VAL[id]
        if n > 0 then parts[#parts + 1] = n .. " " .. _L.BK.NAMES[id] end
    end
    return #parts == 0 and "0 WL" or table.concat(parts, " ")
end
function _L.BK.onTiles(tiles, fn)
    for _, o in ipairs(_L.objectsList()) do
        if o and o.pos then
            local x, y = _L.objTile(o)
            for _, t in ipairs(tiles) do if x == t.x and y == t.y then fn(o); break end end
        end
    end
end
function _L.BK.valueAt(tiles)
    local total = 0
    _L.BK.onTiles(tiles, function(o) if _L.BK.VAL[o.id] then total = total + (tonumber(o.amount) or 0) * _L.BK.VAL[o.id] end end)
    return total
end
function _L.BK.onGemArea(tiles, fn, id)
    for _, o in ipairs(_L.objectsList()) do
        if o and o.id == (id or 112) and o.pos then
            local px, py = o.pos.x, o.pos.y
            for _, t in ipairs(tiles) do
                if px >= t.x * 32 - 32 and px < t.x * 32 + 64 and py >= t.y * 32 - 16 and py < t.y * 32 + 48 then fn(o); break end
            end
        end
    end
end
function _L.BK.gemsAt(tiles)
    local total = 0
    _L.BK.onGemArea(tiles, function(o) total = total + (tonumber(o.amount) or 0) end)
    return total
end
function _L.BK.pickupAt(tiles)
    _L.BK.onTiles(tiles, function(o)
        if _L.BK.VAL[o.id] then SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y }) end
    end)
end
function _L.BK.breakdown(wl)
    local out = {}
    for _, id in ipairs(_L.BK.LOCKS) do
        local n = math.floor(wl / _L.BK.VAL[id]); wl = wl % _L.BK.VAL[id]
        if n > 0 then out[#out + 1] = { id = id, n = n } end
    end
    return out
end
function _L.BK.tileHasSpace(t, wl)
    local stacks, free = 0, {}
    _L.BK.onTiles({ t }, function(o)
        stacks = stacks + 1
        free[o.id] = (free[o.id] or 0) + math.max(0, _L.BK.STACK - (tonumber(o.amount) or 0))
    end)
    for _, e in ipairs(_L.BK.breakdown(wl)) do
        stacks = stacks + math.ceil(math.max(0, e.n - (free[e.id] or 0)) / _L.BK.STACK)
        if stacks > _L.BK.MAXSTACKS then return false end
    end
    return stacks <= _L.BK.MAXSTACKS
end
function _L.BK.pickupGems(tiles)
    _L.BK.onGemArea(tiles, function(o)
        SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
    end)
end
function _L.BK.clearGemsSteps(steps, p)
    for _ = 1, 3 do
        steps[#steps + 1] = function()
            local gl, gr = _L.BK.gemsAt(p.p1), _L.BK.gemsAt(p.p2)
            local chands = {}
            local function add(o) chands[o.oid] = o end
            _L.BK.onGemArea(p.p1, add, _L.CHAND_ID); _L.BK.onGemArea(p.p2, add, _L.CHAND_ID)
            if gl + gr <= 0 and not next(chands) then return 0 end
            for _, o in pairs(chands) do SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y }) end
            _L.BK.worldLog(string.format("Gems collected off break tiles: left %d, right %d", gl, gr))
            _L.BK.pickupGems(p.p1); _L.BK.pickupGems(p.p2)
            return 70
        end
    end
end
function _L.BK.hostPhone()
    local phone, noPhone = _L.BK.phoneInfo()
    if phone then return phone, false end
    if _L.btkPositions().center.x > 0 then return nil, false end
    return nil, noPhone
end
function _L.BK.compressStep(ctx)
    return function()
        for _, id in ipairs({ 242, 1796, 7188 }) do
            local have = _L.itemCount(id)
            if have >= 100 and not ctx.skip[id] then
                local phone, noPhone = _L.BK.hostPhone()
                if not (id == 1796 and noPhone) then
                    _L.BK.compressSend(id, phone)
                    return { untilFn = function() return _L.itemCount(id) < have end, timeout = 1500, poll = 20, after = 5,
                             finish = function() if _L.itemCount(id) >= have then ctx.skip[id] = true end end }
                end
            end
        end
        return 0
    end
end
function _L.BK.fly(on)
    pcall(EditToggle, "Ghost Fly", on and true or (_L.cfg.GhostFly and true or false))
end
function _L.BK.plainName(raw)
    local s = _L.cleanName(raw)
    s = s:gsub("^@+%s*", ""):gsub("%s+[oO][fF]%s+[lL][eE][gG][eE][nN][dD]%s*$", "")
    return _L.trim(s)
end
function _L.BK.sideNames(refs1, refs2)
    local me = _L.localPlayer()
    local best = { { d = 49 }, { d = 49 } }
    local ok, list = pcall(Client.GetPlayers)
    if ok and type(list) == "table" then
        for _, pl in ipairs(list) do
            if type(pl) == "table" and pl.pos and not (me and pl.netid == me.netid) then
                local px, py = math.floor(pl.pos.x / 32), math.floor(pl.pos.y / 32)
                local d = { math.huge, math.huge }
                for s, refs in ipairs({ refs1, refs2 }) do
                    for _, t in ipairs(refs) do
                        local dd = (px - t.x) ^ 2 + (py - t.y) ^ 2
                        if dd < d[s] then d[s] = dd end
                    end
                end
                local s = d[1] <= d[2] and 1 or 2
                if d[s] < best[s].d then best[s] = { d = d[s], p = pl } end
            end
        end
    end
    local function nm(e)
        if not e.p then return "nil" end
        local n = _L.BK.plainName(e.p.name)
        return n ~= "" and n or "nil"
    end
    return nm(best[1]), nm(best[2]), best[1].p and best[1].p.netid, best[2].p and best[2].p.netid
end

function _L.BK.convertSend(src)
    if src == 11550 then _L.sendDialogReturn("dialog_name|info_box\nbuttonClicked|make_bluegl")
    else SendPacketRaw(false, { type = 10, value = src }) end
end
function _L.BK.compressSend(src, phone)
    if src == 242 then SendPacketRaw(false, { type = 10, value = 242 })
    elseif src == 1796 then
        local c = _L.btkPositions().center
        local x, y = c.x, c.y
        if phone then x, y = phone.x, phone.y elseif x <= 0 then x, y = _L.tilePos() end
        _L.sendDialogReturn("dialog_name|telephone\nnum|" .. _L.cfg.BTKPhone .. "|\nx|" .. tostring(x) .. "|\ny|" .. tostring(y) .. "|\nbuttonClicked|bglconvert")
    else _L.sendDialogReturn("dialog_name|info_box\nbuttonClicked|make_bgl") end
end
function _L.BK.convStep(id, n, fast, phone, noPhone, st)
    return function()
        if _L.itemCount(id) >= n or (st and st.failed) then return 0 end
        for _, src in ipairs(_L.BK.UP[id] or {}) do
            local have = _L.itemCount(src)
            if have > 0 then
                _L.BK.convertSend(src)
                return { untilFn = function() return _L.itemCount(src) < have end, timeout = 2500, after = 5, poll = 15,
                         finish = function() if st and _L.itemCount(src) >= have then st.failed = true end end }
            end
        end
        for _, src in ipairs(_L.BK.DOWN[id] or {}) do
            local have = _L.itemCount(src)
            if have >= 100 and not (noPhone and src == 1796) then
                _L.BK.compressSend(src, phone)
                return { untilFn = function() return _L.itemCount(src) < have end, timeout = 2500, after = 5, poll = 15,
                         finish = function() if st and _L.itemCount(src) >= have then st.failed = true end end }
            end
        end
        return 0
    end
end
function _L.BK.dropSteps(steps, id, n, fast)
    if n <= 0 then return end
    if not fast or _L.itemCount(id) < n then
        for _ = 1, fast and 4 or 8 do steps[#steps + 1] = _L.BK.convStep(id, n, fast) end
    end
    local before
    steps[#steps + 1] = function()
        if _L.itemCount(id) < n then _L.notify("`cNot enough " .. _L.BK.NAMES[id] .. " to drop " .. n .. ", even after converting."); return "stop" end
        before = _L.itemCount(id)
        _L.sendDialogReturn("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. n)
        return { untilFn = function() return _L.itemCount(id) < before end, timeout = 2500, after = 0, poll = 12 }
    end
    steps[#steps + 1] = function()
        if _L.itemCount(id) >= before then _L.notify("`cThe " .. _L.BK.NAMES[id] .. " drop did not go through."); return "stop" end
        return 0
    end
end
function _L.BK.valueSteps(steps, wl) for _, e in ipairs(_L.BK.breakdown(wl)) do _L.BK.dropSteps(steps, e.id, e.n) end end
function _L.BK.fmtValue(wl)
    for _, id in ipairs(_L.BK.LOCKS) do
        local v = _L.BK.VAL[id]
        if wl >= v then
            if v == 1 then return wl .. " " .. _L.BK.NAMES[id] end
            if wl % (v // 100) == 0 then
                local s = string.format("%.2f", wl / v):gsub("0+$", ""):gsub("%.$", "")
                return s .. " " .. _L.BK.NAMES[id]
            end
            break
        end
    end
    local parts = {}
    for _, e in ipairs(_L.BK.breakdown(wl)) do parts[#parts + 1] = e.n .. " " .. _L.BK.NAMES[e.id] end
    return #parts > 0 and table.concat(parts, " ") or "0 WL"
end
_L.BK.LOWER = { [11550] = 7188, [7188] = 1796, [1796] = 242 }
function _L.BK.invValue()
    local v = 0
    local ok, inv = pcall(GetInventory)
    if ok and type(inv) == "table" then
        for _, it in ipairs(inv) do
            local val = _L.BK.VAL[it.id]
            if val then v = v + (it.amount or 0) * val end
        end
    end
    return v
end
function _L.BK.phoneInfo()
    local px, py = _L.TEL.find()
    local phone = px and { x = px, y = py } or nil
    return phone, (not phone) and (_L.btkPositions().center.x <= 0)
end
function _L.BK.smartDropSteps(steps, id, n, tally, phone, noPhone)
    if n <= 0 then return end
    local function dropNow(take)
        local before = _L.itemCount(id)
        _L.sendDialogReturn("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. take)
        return { untilFn = function() return _L.itemCount(id) < before end, timeout = 2500, after = 0, poll = 12,
                 finish = function()
                     local gone = before - _L.itemCount(id)
                     if gone <= 0 then _L.notify("`cThe " .. _L.BK.NAMES[id] .. " drop did not go through."); tally.failed = true; return end
                     tally.dropped = tally.dropped + gone * _L.BK.VAL[id]
                     if gone < take then tally.failed = true end
                 end }
    end
    steps[#steps + 1] = function()
        if tally.failed then return "stop" end
        if _L.itemCount(id) >= n then return dropNow(n) end
        local conv, st = {}, {}
        for _ = 1, 4 do conv[#conv + 1] = _L.BK.convStep(id, n, true, phone, noPhone, st) end
        conv[#conv + 1] = function()
            if tally.failed then return "stop" end
            local take, extra = math.min(_L.itemCount(id), n), {}
            if n - take > 0 then
                if _L.BK.LOWER[id] then _L.BK.smartDropSteps(extra, _L.BK.LOWER[id], (n - take) * 100, tally, phone, noPhone)
                else tally.failed = true end
            end
            if take > 0 then table.insert(extra, 1, function() if tally.failed then return "stop" end return dropNow(take) end) end
            return { insert = extra, after = 0 }
        end
        return { insert = conv, after = 0 }
    end
end
function _L.BK.isPlain(n) return n == 100 or n == 200 end
function _L.BK.plan(id, n, total) if _L.BK.isPlain(n) then return { { id = id, n = n } } end return _L.BK.breakdown(total) end
function _L.BK.fmtAsked(id, n, total) return _L.BK.isPlain(n) and (n .. " " .. _L.BK.NAMES[id]) or _L.BK.fmtValue(total) end
function _L.BK.dropCmd(id, n)
    if not _L.BK.VAL[id] then _L.notify("`4Unknown lock ID: " .. tostring(id)); return end
    if _L.S.cmdBusy then
        if _L.S.cmdBusyAt and Script.GetTime() - _L.S.cmdBusyAt > 20000 then
            _L.S.cmdBusy, _L.S.cmdBusyAt = false, nil
        else
            _L.notify("`cA drop is already running.")
            return
        end
    end
    local total = n * _L.BK.VAL[id]
    local have = _L.BK.invValue()
    if have < total then _L.notify("`cNot enough locks: you need " .. _L.BK.fmtAsked(id, n, total) .. " but have " .. _L.BK.fmtValue(have) .. "."); return end
    local tally, steps = { dropped = 0, failed = false }, {}
    local phone, noPhone = _L.BK.phoneInfo()
    for _, e in ipairs(_L.BK.plan(id, n, total)) do _L.BK.smartDropSteps(steps, e.id, e.n, tally, phone, noPhone) end
    _L.S.cmdBusy, _L.S.cmdBusyAt = true, Script.GetTime()
    local ok, err = pcall(_L.runSeq, steps, function()
        _L.S.cmdBusy, _L.S.cmdBusyAt = false, nil
        if tally.dropped > 0 then _L.ledgerAdd("Dropped", "WL value (proxy drops)", tally.dropped); _L.notify("Dropped " .. ((_L.BK.isPlain(n) and tally.dropped == total) and (n .. " " .. _L.BK.NAMES[id]) or _L.BK.fmtValue(tally.dropped))) end
        if tally.failed or tally.dropped < total then _L.notify("`cOnly dropped " .. _L.BK.fmtValue(tally.dropped) .. " of " .. _L.BK.fmtAsked(id, n, total) .. ".") end
    end)
    if not ok then
        _L.S.cmdBusy, _L.S.cmdBusyAt = false, nil
        _L.addLog("Errors", "dropCmd failed: " .. tostring(err))
        _L.notify("`4Drop failed: check the Logs tab.")
    end
end

function _L.BK.run(name, steps, finally)
    local b = _L.S.btk
    if b.busy then _L.notify("`c" .. name .. ": another round action is still running."); return end
    b.busy = true
    local epoch = _L.BK.epoch or 0
    local function go()
        _L.runSeq(steps, function(stopped)
            if finally and (_L.BK.epoch or 0) == epoch then pcall(finally, stopped) end
            b.quietUntil = Script.GetTime() + 800
            b.busy = false
        end)
    end
    local function wait()
        if b.ch.busy or _L.S.cvBusy or _L.TEL.autoRunning() then _L.queueJob(100, wait) else go() end
    end
    wait()
end
function _L.BK.centerStep() return function() local c = _L.btkPositions().center; if c.x > 0 then return _L.goTo(c.x, c.y) end return 0 end end

function _L.BK.take()
    local b, p = _L.S.btk, _L.btkPositions()
    if (b.prize or 0) > 0 then _L.notify("`cA round is already running. Drop the prize first (or /btkreset)."); return end
    if #p.b1 == 0 or #p.b2 == 0 then _L.notify("`cSet the bet tiles for both players first."); return end
    b.m = nil
    local ctx = { skip = {} }
    local function refs(bets, breaks)
        local r = {}
        for _, t in ipairs(bets) do r[#r + 1] = t end
        for _, t in ipairs(breaks) do r[#r + 1] = t end
        return r
    end
    local function readBets()
        ctx.v1, ctx.v2 = _L.BK.valueAt(p.b1), _L.BK.valueAt(p.b2)
        if ctx.v1 <= 0 or ctx.v2 <= 0 then _L.notify("`cWaiting for both bets. P1 " .. _L.BK.fmt(ctx.v1) .. ", P2 " .. _L.BK.fmt(ctx.v2)); return false end
        if ctx.v1 ~= ctx.v2 then _L.notify("`cBets are not equal. P1 " .. _L.BK.fmt(ctx.v1) .. " vs P2 " .. _L.BK.fmt(ctx.v2)); return false end
        return true
    end
    local steps = {
        function()
            if not readBets() then return "stop" end
            b.n1, b.n2, b.id1, b.id2 = _L.BK.sideNames(refs(p.b1, p.p1), refs(p.b2, p.p2))
            return 0
        end,
        _L.BK.centerStep(),
        function()
            if not readBets() then return "stop" end
            ctx.before = _L.BK.invValue()
            return 0
        end,
    }
    local pickLoop
    pickLoop = function(n)
        return function()
            if _L.BK.valueAt(p.b1) + _L.BK.valueAt(p.b2) == 0 or n > 12 then return 0 end
            _L.BK.pickupAt(p.b1); _L.BK.pickupAt(p.b2)
            return { insert = { _L.BK.compressStep(ctx), pickLoop(n + 1) }, after = 80 }
        end
    end
    steps[#steps + 1] = pickLoop(1)
    steps[#steps + 1] = function() return 60 end
    steps[#steps + 1] = function()
        local left = _L.BK.valueAt(p.b1) + _L.BK.valueAt(p.b2)
        if left > 0 then _L.notify("`cCould not pick up everything (" .. _L.BK.fmt(left) .. " left). Move closer and take again."); return "stop" end
        local total = ctx.v1 + ctx.v2
        local got = _L.BK.invValue() - ctx.before
        if got < total then _L.notify("`cOnly " .. _L.BK.fmt(got) .. " of " .. _L.BK.fmt(total) .. " reached your backpack. Check it before dropping.") end
        local tax = math.ceil(total * _L.cfg.BTKTaxPct / 100)
        b.p1, b.p2, b.total, b.tax, b.prize, b.winner = ctx.v1, ctx.v2, total, tax, total - tax, nil
        _L.OUT.sendRaw("`wBET: `2" .. _L.BK.fmt(ctx.v1) .. " `5each  " .. _L.OUT.name(b.n1) .. "`w VS " .. _L.OUT.name(b.n2) .. "`w")
        _L.notify("Prize " .. _L.BK.fmt(b.prize) .. " (" .. _L.cfg.BTKTaxPct .. "% tax " .. _L.BK.fmt(tax) .. ")")
        _L.BK.worldLog(string.format("Bets collected: %s %s, %s %s | pot %s, tax %s, prize %s", tostring(b.n1), _L.BK.fmt(ctx.v1), tostring(b.n2), _L.BK.fmt(ctx.v2), _L.BK.fmt(total), _L.BK.fmt(tax), _L.BK.fmt(b.prize)))
        return 0
    end
    _L.BK.clearGemsSteps(steps, p)
    steps[#steps + 1] = function()
        if _L.cfg.BTKMode == 1 and (#_L.breakTiles(1) + #_L.breakTiles(2)) > 0 and not _L.S.btk.ch.active and not _L.S.btk.auto.on then
            _L.chandStart()
        end
        return 0
    end
    _L.BK.run("Take bets", steps)
end

function _L.BK.outerTile(list, side)
    local best
    for _, t in ipairs(list) do
        if not best or (side < 0 and t.x < best.x) or (side > 0 and t.x > best.x) then best = t end
    end
    return best
end
function _L.BK.faceDrop(tile, z)
    SendPacketRaw(false, { type = 0, x = (tile.x + z) * 32, y = tile.y * 32, px = -1, py = -1, state = (z == 1 and 48 or 32) })
end
function _L.BK.resetRound()
    local b = _L.S.btk
    if b.busy then _L.notify("`cWait for the running action to finish first."); return end
    if b.ch.active then _L.chandStop() end
    b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2 = 0, 0, 0, 0, 0, nil, nil, nil
    b.m = nil
    _L.notify("Round reset")
end

function _L.BK.drop()
    local b, p = _L.S.btk, _L.btkPositions()
    if not b.winner then _L.notify("`cCheck the gems first."); return end
    if (b.prize or 0) <= 0 then _L.notify("`cTake the bets first."); return end
    if #p.b1 == 0 or #p.b2 == 0 then _L.notify("`cSet the bet tiles first."); return end
    local phone, noPhone = _L.BK.hostPhone()
    local winner, prize, tax, p1v, p2v = b.winner, b.prize, b.tax, b.p1, b.p2
    local snap = { p1 = p1v, p2 = p2v, n1 = b.n1, n2 = b.n2, winner = winner }
    local function reset() b.p1, b.p2, b.total, b.tax, b.prize, b.winner, b.n1, b.n2, b.m = 0, 0, 0, 0, 0, nil, nil, nil, nil end
    local steps = { function() _L.BK.fly(true); return 30 end, _L.BK.centerStep() }

    if winner == "Draw" then
        local t1, t2 = { dropped = 0, failed = false }, { dropped = 0, failed = false }
        local l1, l2 = _L.BK.outerTile(p.b1, -1), _L.BK.outerTile(p.b2, 1)
        steps[#steps + 1] = function() _L.notify("Draw. Returning the bets"); _L.BK.faceDrop(l1, -1); return 50 end
        for _, e in ipairs(_L.BK.breakdown(p1v)) do _L.BK.smartDropSteps(steps, e.id, e.n, t1, phone, noPhone) end
        steps[#steps + 1] = function() _L.BK.faceDrop(l2, 1); return 50 end
        for _, e in ipairs(_L.BK.breakdown(p2v)) do _L.BK.smartDropSteps(steps, e.id, e.n, t2, phone, noPhone) end
        _L.BK.clearGemsSteps(steps, p)
        steps[#steps + 1] = _L.BK.centerStep()
        _L.BK.run("Drop", steps, function()
            _L.BK.fly(false)
            local r1, r2 = math.max(0, p1v - t1.dropped), math.max(0, p2v - t2.dropped)
            _L.BK.worldLog(string.format("Bets returned (draw): P1 %s, P2 %s", _L.BK.fmt(t1.dropped), _L.BK.fmt(t2.dropped)))
            if r1 + r2 <= 0 then reset(); _L.notify("Round reset")
            else
                b.p1, b.p2 = r1, r2
                _L.notify("`cNot every bet went back (P1 owed " .. _L.BK.fmt(r1) .. ", P2 owed " .. _L.BK.fmt(r2) .. "). Press drop again.")
            end
        end)
        return
    end

    local side = winner == "Left" and -1 or 1
    local lt = _L.BK.outerTile(winner == "Left" and p.b1 or p.b2, side)
    local tally, paid = { dropped = 0, failed = false }, false
    steps[#steps + 1] = function() _L.BK.faceDrop(lt, side); return 50 end
    for _, e in ipairs(_L.BK.breakdown(prize)) do _L.BK.smartDropSteps(steps, e.id, e.n, tally, phone, noPhone) end
    steps[#steps + 1] = function()
        if tally.dropped < prize then return "stop" end
        paid = true
        local wname = winner == "Left" and snap.n1 or snap.n2
        if not wname or wname == "nil" or wname == "" then wname = winner end
        _L.notify(wname .. " wins. Dropped " .. _L.BK.fmt(prize))
        _L.BK.worldLog(string.format("Prize dropped: %s to %s (%s)", _L.BK.fmt(prize), winner, tostring(winner == "Left" and snap.n1 or snap.n2)))
        reset()
        return 0
    end
    _L.BK.clearGemsSteps(steps, p)
    steps[#steps + 1] = _L.BK.centerStep()

    local taxT = { dropped = 0, failed = false }
    local taxTarget = math.floor(tax * _L.cfg.BTKTaxShare / 100)
    local tiles = {}
    for _, t in ipairs(p.tax) do tiles[#tiles + 1] = t end
    table.sort(tiles, function(a, c) return a.x < c.x end)
    for _ = 1, 2 do
        for _, t in ipairs(tiles) do
            steps[#steps + 1] = function()
                local rem = taxTarget - taxT.dropped
                if rem <= 0 or not _L.BK.tileHasSpace(t, rem) then return 0 end
                return { insert = {
                    function() return _L.goTo(t.x + 1, t.y) end,
                    function()
                        local px, py = _L.tilePos()
                        if px ~= t.x + 1 or py ~= t.y then return 0 end
                        _L.snapTo(t.x + 1, t.y, 48)
                        local drops = {}
                        for _, e in ipairs(_L.BK.breakdown(taxTarget - taxT.dropped)) do
                            _L.BK.smartDropSteps(drops, e.id, e.n, taxT, phone, noPhone)
                        end
                        return { insert = drops, after = 40 }
                    end,
                }, after = 0 }
            end
        end
    end
    steps[#steps + 1] = _L.BK.centerStep()

    _L.BK.run("Drop", steps, function()
        _L.BK.fly(false)
        if not paid then
            local rest = prize - tally.dropped
            if rest > 0 then
                b.prize = rest
                _L.notify("`cOnly " .. _L.BK.fmt(tally.dropped) .. " of " .. _L.BK.fmt(prize) .. " went out. Press drop again for the rest.")
                return
            end
            paid = true; reset()
        end
        if taxT.dropped > 0 then _L.notify("Tax dropped: " .. _L.BK.fmt(taxT.dropped)) end
        _L.BK.worldLog(string.format("Tax dropped: %s of %s", _L.BK.fmt(taxT.dropped), _L.BK.fmt(tax)))
        if tax > 0 and taxTarget > 0 and #tiles == 0 then _L.notify("`cNo tax tiles set, kept tax.") end
        if taxTarget - taxT.dropped > 0 and #tiles > 0 then _L.notify("`cTax tiles had no room for " .. _L.BK.fmt(taxTarget - taxT.dropped) .. ", kept it.") end
        _L.addLog("General", string.format("%s round: %s won %s (tax %s)", _L.cfg.BTKMode == 2 and "BJ" or "BTK", winner, _L.BK.fmt(prize), _L.BK.fmt(tax)))
        _L.notify("Round reset")
    end)
end

_L.S.btk.auto = { on = false, phase = "Idle", nextAt = 0, stable = 0, unequal = 0 }
function _L.seatName(i)
    local seat = _L.S.btk.seats[i]
    return seat and seat.name or ("P" .. i)
end
function _L.playerHere(netid)
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return true end
    for _, pl in ipairs(list) do if pl.netid == netid then return true end end
    return false
end
function _L.pullTo(i, seat)
    local x, y = _L.cfg["BTKSpot" .. i .. "X"], _L.cfg["BTKSpot" .. i .. "Y"]
    _L.BK.run("Pull", {
        function() return _L.goTo(x, y) end,
        function()
            _L.sendDialogReturn("dialog_name|popup\nnetID|" .. seat.netid .. "|\nbuttonClicked|pull")
            return 900
        end,
        _L.BK.centerStep(),
        function()
            _L.notify(seat.name .. " is P" .. i .. ". Drop your bet")
            return 0
        end,
    })
end

_L.BK.STOP_WORDS = { stop = true, stand = true, stay = true, hold = true, pass = true, st = true, s = true }
_L.BK.GO_WORDS = { go = true, hit = true, more = true, ["break"] = true, g = true, h = true }
_L.BK.SINGLE = { st = true, s = true, g = true, h = true }

function _L.BK.cleanChat(message)
    local t = _L.stripColor(message):lower()
    t = t:gsub("%b()", " "):gsub("%b[]", " "):gsub("<[^>]*>", " ")
    t = t:gsub("^[%s:%-]+", ""):gsub("%s+", " ")
    return _L.trim(t)
end

function _L.BK.hasWord(text, word)
    word = tostring(word or ""):lower()
    if word == "" or text == "" then return false end
    local firstAlnum, lastAlnum = word:sub(1, 1):match("%w") ~= nil, word:sub(-1):match("%w") ~= nil
    local init = 1
    while true do
        local s, e = text:find(word, init, true)
        if not s then return false end
        local okBefore = s == 1 or not firstAlnum or not text:sub(s - 1, s - 1):match("[%w]")
        local okAfter = e == #text or not lastAlnum or not text:sub(e + 1, e + 1):match("[%w]")
        if okBefore and okAfter then return true end
        init = s + 1
    end
end

function _L.BK.parseBjChoice(message)
    local tokens = {}
    for w in _L.BK.cleanChat(message):gmatch("[%a']+") do tokens[#tokens + 1] = w end
    for _, w in ipairs(tokens) do
        if #tokens <= 2 or not _L.BK.SINGLE[w] then
            if _L.BK.STOP_WORDS[w] then return "stop" end
            if _L.BK.GO_WORDS[w] then return "go" end
        end
    end
    return nil
end

function _L.BK.seatForSpeaker(netid, asking)
    local b = _L.S.btk
    local seat = b.seats[asking]
    if seat and seat.netid then return seat.netid == netid end
    local ok, pl = pcall(GetPlayer, netid)
    if not ok or type(pl) ~= "table" or not pl.pos then return false end
    local p = _L.btkPositions()
    local px, py = math.floor(pl.pos.x / 32), math.floor(pl.pos.y / 32)
    local function minDist(bets, breaks)
        local d = math.huge
        for _, list in ipairs({ bets, breaks }) do
            for _, t in ipairs(list) do
                local dd = (px - t.x) ^ 2 + (py - t.y) ^ 2
                if dd < d then d = dd end
            end
        end
        return d
    end
    local d1, d2 = minDist(p.b1, p.p1), minDist(p.b2, p.p2)
    local side = (d1 <= d2) and 1 or 2
    if side == asking and math.min(d1, d2) <= 100 then
        b.seats[asking] = { netid = netid, name = _L.BK.plainName(pl.name) }
        return true
    end
    return false
end

function _L.isSeated(netid)
    local b = _L.S.btk
    return (b.seats[1] and b.seats[1].netid == netid) or (b.seats[2] and b.seats[2].netid == netid) or false
end

function _L.BK.processJoins()
    local a, b = _L.S.btk.auto, _L.S.btk
    if not a.joinQ or #a.joinQ == 0 then return end
    if not a.on or not a.pull or a.phase ~= "bets" then a.joinQ = {}; return end
    if b.busy or _L.S.cvBusy or _L.TEL.autoRunning() then return end
    while #a.joinQ > 0 do
        local netid = table.remove(a.joinQ, 1)
        local i = (not b.seats[1] and 1) or (not b.seats[2] and 2)
        if not i then a.joinQ = {}; return end
        if _L.playerHere(netid) and not _L.isSeated(netid) then
            local ok, pl = pcall(GetPlayer, netid)
            local name = ok and type(pl) == "table" and _L.BK.plainName(pl.name) or ("P" .. i)
            if name == "" then name = "P" .. i end
            b.seats[i] = { netid = netid, name = name, at = Script.GetTime() }
            _L.BK.logEvent("Seated P" .. i .. ": " .. name .. " (netid " .. netid .. ")")
            _L.pullTo(i, b.seats[i])
            return
        end
    end
end

function _L.BK.onChat(netid, message)
    local a, b = _L.S.btk.auto, _L.S.btk
    netid = tonumber(netid)
    local me = _L.localPlayer()
    if not netid or (me and netid == me.netid) then return end
    local text = _L.BK.cleanChat(message)
    if text == "" then return end

    if not a.on then
        if _L.cfg.BTKMode == 2 and b.m and b.m.ask and not b.busy and (b.prize or 0) > 0 and not b.winner then
            local choice = _L.BK.parseBjChoice(message)
            if choice and _L.BK.seatForSpeaker(netid, b.m.ask) then
                if choice == "go" then _L.BK.bjGo() else _L.BK.bjStop() end
            end
        end
        return
    end

    if a.pull and a.phase == "bets" and _L.BK.hasWord(text, _L.cfg.BTKJoinWord) then
        if _L.isSeated(netid) then return end
        a.joinQ = a.joinQ or {}
        for _, q in ipairs(a.joinQ) do if q == netid then return end end
        if #a.joinQ >= 6 then return end
        a.joinQ[#a.joinQ + 1] = netid
        _L.BK.processJoins()
        return
    end
    if text == "back" and a.phase == "bets" and not b.busy then
        for i = 1, 2 do
            if b.seats[i] and b.seats[i].netid == netid then _L.BK.refund(i); return end
        end
        return
    end
    if a.phase == "bj" and a.asking and not b.busy then
        local choice = _L.BK.parseBjChoice(message)
        if choice and _L.BK.seatForSpeaker(netid, a.asking) then
            a.answer = choice
            a.nextAt = 0
        end
    end
end

function _L.BK.refund(i)
    local b, p = _L.S.btk, _L.btkPositions()
    local mine, theirs = i == 1 and p.b1 or p.b2, i == 1 and p.b2 or p.b1
    local ctx, tally, owed = { skip = {} }, { dropped = 0, failed = false }, 0
    local function pick(n)
        return function()
            if _L.BK.valueAt(mine) == 0 or n > 12 then return 0 end
            _L.BK.pickupAt(mine)
            return { insert = { _L.BK.compressStep(ctx), pick(n + 1) }, after = 450 }
        end
    end
    _L.BK.run("Refund", {
        function() _L.BK.fly(true); return 150 end,
        _L.BK.centerStep(),
        function()
            owed = _L.BK.valueAt(mine)
            if owed <= 0 or _L.BK.valueAt(theirs) > 0 then return "stop" end
            ctx.before = _L.BK.invValue()
            return 0
        end,
        pick(1),
        function() return 400 end,
        function()
            local got = _L.BK.invValue() - ctx.before
            if _L.BK.valueAt(mine) > 0 or got < owed then
                _L.BK.autoStop("`cRefund could not pick up the whole bet (" .. _L.BK.fmt(owed) .. "). Auto host paused, return it by hand.")
                return "stop"
            end
            local side = i == 1 and -1 or 1
            _L.BK.faceDrop(_L.BK.outerTile(mine, side), side)
            local phone, noPhone = _L.BK.hostPhone()
            local drops = {}
            for _, e in ipairs(_L.BK.breakdown(owed)) do _L.BK.smartDropSteps(drops, e.id, e.n, tally, phone, noPhone) end
            drops[#drops + 1] = function()
                if tally.dropped < owed then return "stop" end
                _L.notify("Returned " .. _L.BK.fmt(owed) .. " to " .. _L.seatName(i))
                b.seats[i] = nil
                return 0
            end
            return { insert = drops, after = 800 }
        end,
        _L.BK.centerStep(),
    }, function()
        _L.BK.fly(false)
        if owed > 0 and tally.dropped > 0 and tally.dropped < owed then
            _L.BK.autoStop("`cOnly " .. _L.BK.fmt(tally.dropped) .. " of " .. _L.BK.fmt(owed) .. " was returned. Pay the rest by hand.")
        elseif tally.failed and tally.dropped == 0 then
            _L.BK.autoStop("`cThe refund drop failed. Return " .. _L.BK.fmt(owed) .. " by hand.")
        end
    end)
end

function _L.BK.autoStart(pull)
    local a, b, p = _L.S.btk.auto, _L.S.btk, _L.btkPositions()
    if not _L.BK.currentWorld() then _L.notify("`cJoin a world first."); return end
    if a.on then _L.notify("`cAuto host is already running."); return end
    if (b.prize or 0) > 0 then _L.notify("`cA round is still open. Finish it with Drop prize or Reset round."); return end
    if p.center.x <= 0 then _L.notify("`cSet the host center tile first."); return end
    if #p.b1 == 0 or #p.b2 == 0 then _L.notify("`cSet the bet tiles for both players first."); return end
    if #p.p1 == 0 or #p.p2 == 0 then _L.notify("`cSet break tiles for both players first."); return end
    if pull and (_L.cfg.BTKSpot1X <= 0 or _L.cfg.BTKSpot2X <= 0) then _L.notify("`cSet the P1/P2 pull spots first (/btkspot1, /btkspot2)."); return end
    a.on, a.phase, a.nextAt, a.stable, a.unequal = true, "start", 0, 0, 0
    a.pull = pull and true or false
    a.hit21At = {}
    a.joinQ = {}
    b.seats, b.winner = {}, nil
    _L.BK.logEvent(a.pull and "Full Auto Host started (pulls players)" or "Auto Host started (no pulling)")
    _L.notify(a.pull and "Full Auto Host started" or "Auto Host started: get players onto the bet tiles yourself")
end

function _L.BK.autoStop(msg)
    local a = _L.S.btk.auto
    if not a.on then return end
    a.on, a.phase, a.waiting, a.btk1, a.asking = false, "Idle", false, nil, nil
    _L.BK.logEvent("Auto host stopped: " .. (msg or "manual stop"))
    _L.notify(msg or "Auto host stopped")
end

function _L.BK.autoLabel(i)
    local a = _L.S.btk.auto
    if a.extra then return _L.seatName(i) .. " (TIE BREAKER)" end
    if _L.cfg.BTKMode ~= 2 then return _L.seatName(i) end
    local r = a.breaks[i] + 1
    return "P" .. i .. " R" .. r .. (r == 3 and " (LAST ROUND)" or "")
end

function _L.BK.later(who)
    local a = _L.S.btk.auto
    a.pending, a.ready, a.nextAt = who, false, Script.GetTime() + 400
end

function _L.startBreak(who)
    local a = _L.S.btk.auto
    a.targets, a.who, a.btk1, a.hit21At = {}, who, nil, {}
    if _L.cfg.BTKMode == 1 and _L.cfg.BTKChandTiles == 1 and not a.extra then
        local list = {}
        for _, i in ipairs(who) do
            local t = _L.breakTiles(i)[1]
            if not t then _L.BK.autoStop("`cMissing break tile for P" .. i .. "."); return end
            list[#list + 1] = { side = i, x = t.x, y = t.y, n = 0, placed = false, at = 0, seen = false, fails = 0 }
        end
        a.btk1 = { tiles = list, max = 3, startedAt = Script.GetTime(), brokeAt = nil, lastGems = -1, gemsStable = 0, announced = false }
        a.ready = false
        local steps = { _L.BK.centerStep() }
        for _, entry in ipairs(list) do
            steps[#steps + 1] = function()
                if not _L.chandTileEmpty(entry) then
                    entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), true
                    return 100
                end
                if _L.itemCount(_L.CHAND_ID) <= 0 then _L.BK.autoStop("`cNo chandeliers left in your inventory. Auto host paused."); return "stop" end
                SendPacketRaw(false, { type = 3, value = _L.CHAND_ID, px = entry.x, py = entry.y, x = entry.x * 32, y = entry.y * 32 })
                entry.n, entry.placed, entry.at, entry.seen = 1, true, Script.GetTime(), false
                _L.BK.worldLog(string.format("Chandelier placed at (%d,%d) 1/3 for %s", entry.x, entry.y, _L.seatName(entry.side)))
                return 100
            end
        end
        steps[#steps + 1] = _L.BK.confirmChands(list, 1800)
        steps[#steps + 1] = function()
            for _, entry in ipairs(list) do
                if _L.chandTileEmpty(entry) then _L.BK.autoStop("`cA chandelier was not seen on its tile. Auto host paused."); return "stop" end
                entry.seen = true
            end
            _L.notify(_L.seatName(1) .. " and " .. _L.seatName(2) .. ": break now (3 chandeliers each)")
            a.btk1.startedAt = Script.GetTime()
            a.ready = true
            return 0
        end
        _L.BK.run("Chandeliers", steps)
        return
    end

    local steps = { _L.BK.centerStep() }
    for _, i in ipairs(who) do
        local tiles = a.extra and (_L.breakTiles(i)[1] and { _L.breakTiles(i)[1] } or {}) or _L.breakTiles(i)
        for _, t in ipairs(tiles) do
            a.targets[#a.targets + 1] = { x = t.x, y = t.y, side = i }
            steps[#steps + 1] = function()
                if not _L.chandTileEmpty(t) then return 100 end
                if _L.itemCount(_L.CHAND_ID) <= 0 then _L.BK.autoStop("`cNo chandeliers left in your inventory. Auto host paused."); return "stop" end
                SendPacketRaw(false, { type = 3, value = _L.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                _L.BK.worldLog(string.format("Chandelier placed at (%d,%d) for %s", t.x, t.y, _L.seatName(i)))
                return 100
            end
        end
    end
    steps[#steps + 1] = _L.BK.confirmChands(a.targets, 1800)
    steps[#steps + 1] = function()
        for _, t in ipairs(a.targets) do
            if _L.chandTileEmpty(t) then _L.BK.autoStop("`cA chandelier was not seen on its tile. Auto host paused, check it."); return "stop" end
        end
        local names = {}
        for _, i in ipairs(who) do names[#names + 1] = _L.BK.autoLabel(i) end
        _L.notify(table.concat(names, " and ") .. ": break now")
        a.placedAt, a.gemsStable, a.lastGems, a.ready, a.brokeAt = Script.GetTime(), 0, -1, true, nil
        return 0
    end
    a.ready = false
    _L.BK.run("Chandeliers", steps)
end

function _L.btk1Step(now)
    local a = _L.S.btk.auto
    local st = a.btk1
    if not st or not a.ready then return false end
    if now - st.startedAt > _L.cfg.BTKAutoTimeout * 1000 then
        _L.BK.autoStop("`cBreak timed out. Auto host paused, finish the round by hand.")
        return false
    end
    local toPlace, allDone = nil, true
    for _, t in ipairs(st.tiles) do
        if t.placed then
            if not _L.chandTileEmpty(t) then
                t.seen, t.fails = true, 0
            elseif now - t.at > 1800 then
                t.placed = false
                if t.seen then
                    _L.BK.worldLog(string.format("Chandelier broken at (%d,%d) %d/%d", t.x, t.y, t.n, st.max))
                else
                    t.n = math.max(0, t.n - 1)
                    t.fails = (t.fails or 0) + 1
                    if t.fails >= 3 then
                        _L.BK.autoStop(string.format("`cCould not place chandelier at (%d,%d). Auto host paused.", t.x, t.y))
                        return false
                    end
                end
            end
        end
        if not t.placed and t.n < st.max and not toPlace then toPlace = t end
        if t.placed or t.n < st.max then allDone = false end
    end
    if toPlace and not _L.S.btk.busy and _L.chandTileEmpty(toPlace) then
        if _L.itemCount(_L.CHAND_ID) <= 0 then
            _L.BK.autoStop("`cNo chandeliers left in your inventory. Auto host paused.")
            return false
        end
        local t = toPlace
        _L.BK.run("Chandeliers", {
            _L.BK.centerStep(),
            function()
                SendPacketRaw(false, { type = 3, value = _L.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
                t.n, t.placed, t.at, t.seen = t.n + 1, true, Script.GetTime(), false
                _L.BK.worldLog(string.format("Chandelier placed at (%d,%d) %d/%d for %s", t.x, t.y, t.n, st.max, _L.seatName(t.side)))
                return 90
            end,
        })
        return false
    end
    if not allDone then st.brokeAt = nil; return false end
    st.brokeAt = st.brokeAt or now
    local gems = _L.BK.gemsAt(_L.breakTiles(1)) + _L.BK.gemsAt(_L.breakTiles(2))
    if gems == st.lastGems then st.gemsStable = st.gemsStable + 1 else st.gemsStable, st.lastGems = 0, gems end
    if st.gemsStable < 3 then return false end
    if gems <= 0 and now - st.brokeAt < 2000 then return false end
    return true
end

function _L.BK.checkInstant21(now, who)
    if _L.cfg.BTKMode ~= 2 then return nil end
    local a = _L.S.btk.auto
    a.hit21At = a.hit21At or {}
    local ready21 = {}
    for _, i in ipairs(who) do
        local tiles = _L.breakTiles(i)
        local broken = (#tiles > 0)
        for _, t in ipairs(tiles) do if not _L.chandBroken(t) then broken = false; break end end
        local g = broken and _L.BK.gemsAt(tiles) or 0
        if broken and g == 21 then
            a.hit21At[i] = a.hit21At[i] or now
            if now - a.hit21At[i] >= 350 then ready21[#ready21 + 1] = i end
        else
            a.hit21At[i] = nil
        end
    end
    if #ready21 == 1 then
        local other = 3 - ready21[1]
        if _L.BK.gemsAt(_L.breakTiles(other)) == 21 then return nil end
        return ready21[1]
    end
    return nil
end

function _L.breakDone(now)
    local a = _L.S.btk.auto
    if a.btk1 then return _L.btk1Step(now) end
    if not a.ready then return false end
    local allGone = true
    for _, t in ipairs(a.targets) do if not _L.chandBroken(t) then allGone = false end end
    if allGone then a.brokeAt = a.brokeAt or now else a.brokeAt = nil end
    for _, t in ipairs(a.targets) do
        if not _L.chandBroken(t) then
            if now - a.placedAt > _L.cfg.BTKAutoTimeout * 1000 then _L.BK.autoStop("`cBreak timed out. Auto host paused, finish the round by hand.") end
            return false
        end
    end
    local gems = _L.BK.gemsAt(_L.breakTiles(1)) + _L.BK.gemsAt(_L.breakTiles(2))
    if gems == a.lastGems then a.gemsStable = a.gemsStable + 1 else a.gemsStable, a.lastGems = 0, gems end
    if a.gemsStable < 3 then return false end
    for _, i in ipairs(a.who) do
        if _L.BK.gemsAt(_L.breakTiles(i)) - (a.score[i] or 0) <= 0 and now - a.brokeAt < 2500 then return false end
    end
    return true
end

function _L.finish(side, reason, tag)
    local a, b = _L.S.btk.auto, _L.S.btk
    b.winner = side
    a.asking, a.extra, a.btk1, a.ready = nil, false, nil, false
    local wi = side == "Left" and 1 or 2
    if reason then
        _L.notify(reason)
    else
        _L.notify(string.format("%s: P1 %d(gems) - P2 %d(gems) => %s wins", _L.cfg.BTKMode == 2 and "BJ" or "BTK",
            a.score[1], a.score[2], _L.seatName(wi)))
    end
    _L.OUT.sendRaw("`2WINNER: " .. _L.OUT.name(_L.seatName(wi)) .. (tag and (" `6" .. tag) or "") .. "`w")
    a.phase = "dropping"
    _L.BK.drop()
end
function _L.win(i, reason, tag) _L.finish(i == 1 and "Left" or "Right", reason, tag) end
function _L.tiebreak()
    local a = _L.S.btk.auto
    a.extra, a.asking, a.btk1 = true, nil, nil
    if _L.cfg.BTKMode == 2 then
        _L.notify("TIE " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems)! Both get 1 extra chandelier (closest to 21 wins)")
    else
        _L.notify("TIE " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems)! Placing 1 extra chandelier each (higher wins)")
    end
    _L.BK.later({ 1, 2 })
end
function _L.closest(s1, s2)
    local over1, over2 = s1 > 21, s2 > 21
    if over1 ~= over2 then return over1 and 2 or 1 end
    local d1, d2 = math.abs(21 - s1), math.abs(21 - s2)
    if d1 == d2 then return nil end
    return d1 < d2 and 1 or 2
end
function _L.tieOrDraw()
    local a = _L.S.btk.auto
    local done = true
    for _, i in ipairs(a.who or { 1, 2 }) do if (a.breaks[i] or 0) < 3 then done = false end end
    if done then _L.tiebreak(); return end
    _L.notify("Draw " .. a.score[1] .. "(gems) - " .. a.score[2] .. "(gems). 1 more chandelier each")
    _L.BK.later(a.who or { 1, 2 })
end
function _L.afterBreak(now)
    local a = _L.S.btk.auto
    local s1, s2 = a.score[1], a.score[2]
    if _L.cfg.BTKMode == 1 then
        if s1 == s2 then _L.tiebreak() else _L.win(s1 > s2 and 1 or 2) end
        return
    end
    if s1 == 21 and s2 ~= 21 then _L.win(1, "BJ 21! " .. _L.seatName(1) .. " AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s2 == 21 and s1 ~= 21 then _L.win(2, "BJ 21! " .. _L.seatName(2) .. " AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s1 == 21 and s2 == 21 then _L.tieOrDraw(); return end

    local both = #a.who == 2
    if a.extra or both then
        if a.extra or s1 > 21 or s2 > 21 then
            local w = _L.closest(s1, s2)
            if w then
                if s1 > 21 and s2 > 21 then
                    _L.win(w, string.format("BJ (Both 21+): P1 %d(gems) - P2 %d(gems) => %s wins (closest to 21)", s1, s2, _L.seatName(w)), "(CLOSEST TO 21)")
                else
                    _L.win(w)
                end
            else
                _L.tieOrDraw()
            end
            return
        end
    else
        local i = a.who[1]
        if a.score[i] > 21 then _L.win(3 - i); return end
    end
    if s1 == s2 then _L.tieOrDraw(); return end
    local lead = s1 > s2 and 1 or 2
    local trail = 3 - lead
    if a.breaks[trail] >= 3 then _L.win(lead); return end
    if (both or a.who[1] == lead) and a.breaks[lead] < 3 then
        a.asking, a.answer, a.reminded = lead, nil, false
        _L.notify("P" .. lead .. " " .. _L.seatName(lead) .. " (" .. a.score[lead] .. "(gems)): say STOP (S) or GO (G) - " .. _L.cfg.BTKStopWait .. "s")
        a.nextAt = now + _L.cfg.BTKStopWait * 1000
    else
        _L.notify(_L.BK.autoLabel(trail) .. " has to break")
        _L.BK.later({ trail })
    end
end

function _L.BK.autoTick(now)
    local a, b = _L.S.btk.auto, _L.S.btk
    if a.on and a.joinQ and #a.joinQ > 0 then _L.BK.processJoins() end
    if not a.on or b.busy or _L.S.cvBusy or _L.TEL.autoRunning() then return end

    if a.phase == "bj" and a.ready and _L.cfg.BTKMode == 2 and not a.asking and not a.pending then
        local w21 = _L.BK.checkInstant21(now, a.who or { 1, 2 })
        if w21 then
            a.ready = false
            a.score = { _L.BK.gemsAt(_L.breakTiles(1)), _L.BK.gemsAt(_L.breakTiles(2)) }
            a.score[w21] = 21
            _L.win(w21, "BJ 21! " .. _L.seatName(w21) .. " AUTO WINS!", "(21 AUTO WIN!)")
            return
        end
    end

    if a.phase == "bj" and a.asking and not a.answer then
        local seat = b.seats[a.asking]
        if seat and seat.netid and not _L.playerHere(seat.netid) then
            a.answer, a.nextAt = "stop", 0
            _L.notify("P" .. a.asking .. " left the world, counted as STOP")
        elseif not a.reminded and a.nextAt - now <= _L.cfg.BTKStopWait * 500 then
            a.reminded = true
            _L.notify("P" .. a.asking .. ": " .. math.max(1, math.floor((a.nextAt - now) / 1000)) .. "s left, say STOP or GO")
        end
    end

    if now < a.nextAt then return end
    a.nextAt = now + ((a.btk1 or (a.phase == "bj" and a.ready)) and 100 or 200)
    local p = _L.btkPositions()
    if a.phase == "start" then
        a.phase, b.seats = "bets", {}
        _L.BK.run("Center", { _L.BK.centerStep() })
        _L.notify(a.pull and ("Type " .. _L.cfg.BTKJoinWord .. " to play " .. (_L.cfg.BTKMode == 2 and "BJ" or "BTK"))
            or ("Get on the bet tiles to play " .. (_L.cfg.BTKMode == 2 and "BJ" or "BTK")))
    elseif a.phase == "bets" then
        local v1, v2 = _L.BK.valueAt(p.b1), _L.BK.valueAt(p.b2)
        if a.pull then
            for i = 1, 2 do
                local seat, v = b.seats[i], i == 1 and v1 or v2
                if seat and v == 0 and (not _L.playerHere(seat.netid) or now - (seat.at or now) > 90000) then
                    _L.BK.logEvent("P" .. i .. " seat freed (" .. seat.name .. ") - left or never bet")
                    b.seats[i] = nil
                    _L.notify("P" .. i .. " is free again. Type " .. _L.cfg.BTKJoinWord)
                end
            end
            if not (b.seats[1] and b.seats[2]) then a.stable = 0; return end
        end
        if v1 > 0 and v1 == v2 then a.stable = a.stable + 1 else a.stable = 0 end
        if v1 > 0 and v2 > 0 and v1 ~= v2 then
            a.unequal = a.unequal + 1
            if a.unequal == 8 then _L.notify("`cBets are not equal. P1 " .. _L.BK.fmt(v1) .. " vs P2 " .. _L.BK.fmt(v2)) end
        else a.unequal = 0 end
        if a.stable >= 3 then
            a.stable = 0
            _L.BK.take(); a.phase = "taken"
        end
    elseif a.phase == "taken" then
        if b.prize <= 0 then a.phase, a.nextAt = "bets", now + 4000; return end
        if not a.pull then
            b.seats = { { netid = b.id1, name = b.n1 ~= "nil" and b.n1 or "P1" }, { netid = b.id2, name = b.n2 ~= "nil" and b.n2 or "P2" } }
        end
        b.n1, b.n2 = _L.seatName(1), _L.seatName(2)
        a.score, a.breaks = { 0, 0 }, { 0, 0 }
        a.asking, a.answer, a.extra, a.pending, a.btk1, a.hit21At = nil, nil, false, nil, nil, {}
        a.phase = "bj"
        _L.startBreak({ 1, 2 })
    elseif a.phase == "bj" then
        if a.pending then
            local who = a.pending
            a.pending = nil
            _L.startBreak(who)
            return
        end
        if a.asking then
            local lead = a.asking
            a.asking = nil
            if a.answer == "go" then
                _L.notify("P" .. lead .. " says GO! 1 more chandelier for both players...")
                _L.BK.later({ 1, 2 })
            else
                _L.notify("P" .. lead .. " STOPS on " .. a.score[lead] .. "(gems). " .. _L.BK.autoLabel(3 - lead) .. " has to break")
                _L.BK.later({ 3 - lead })
            end
            return
        end
        if not _L.breakDone(now) then return end
        a.ready = false
        local wasBtk1 = (a.btk1 ~= nil)
        a.btk1 = nil
        for _, i in ipairs(a.who) do
            local old = a.score[i]
            a.score[i] = _L.BK.gemsAt(_L.breakTiles(i))
            if a.score[i] - old <= 0 then _L.notify("P" .. i .. ": the chandelier broke but no gems came out") end
            a.breaks[i] = a.breaks[i] + (wasBtk1 and 3 or 1)
        end
        if _L.cfg.BTKMode == 2 and not a.extra then
            _L.notify(string.format("P1 R%d: %d(gems) - P2 R%d: %d(gems)", a.breaks[1], a.score[1], a.breaks[2], a.score[2]))
        else
            _L.notify("P1 " .. _L.seatName(1) .. " " .. a.score[1] .. "(gems) - P2 " .. _L.seatName(2) .. " " .. a.score[2] .. "(gems)")
        end
        _L.BK.worldLog(string.format("Gems out: %s %d (break %d) - %s %d (break %d)", _L.seatName(1), a.score[1], a.breaks[1], _L.seatName(2), a.score[2], a.breaks[2]))
        _L.afterBreak(now)
    elseif a.phase == "dropping" then
        if b.prize == 0 and (b.p1 or 0) == 0 then
            a.phase = "start"
        else _L.BK.autoStop("`cThe drop did not finish. Auto host paused, check your backpack.") end
    end
end

function _L.BK.match()
    local b = _L.S.btk
    b.m = b.m or { score = { 0, 0 }, rounds = { 0, 0 }, next = { 1, 2 }, hit21At = {} }
    return b.m
end
function _L.BK.roundLabel(m, i)
    if m.tie then return "P" .. i .. " TIE BREAKER" end
    local r = m.rounds[i] + 1
    return "P" .. i .. " R" .. r .. (r == 3 and " (LAST ROUND)" or "")
end
function _L.BK.place(who)
    local b, m = _L.S.btk, _L.BK.match()
    if b.busy or m.pending then return end
    if b.ch.active then _L.chandStop() end
    if _L.itemCount(_L.CHAND_ID) < #who then _L.notify("`cNot enough chandeliers in your inventory."); return end
    local steps = { _L.BK.centerStep() }
    for _, i in ipairs(who) do
        local t = _L.breakTiles(i)[1]
        if not t then _L.notify("`cSet the break tile for P" .. i .. " first."); return end
        steps[#steps + 1] = function()
            if _L.chandTileEmpty(t) then
                SendPacketRaw(false, { type = 3, value = _L.CHAND_ID, px = t.x, py = t.y, x = t.x * 32, y = t.y * 32 })
            end
            return 120
        end
    end
    local placeTiles = {}
    for _, i in ipairs(who) do placeTiles[#placeTiles + 1] = _L.breakTiles(i)[1] end
    steps[#steps + 1] = _L.BK.confirmChands(placeTiles, 1800)
    steps[#steps + 1] = function()
        local names = {}
        for _, i in ipairs(who) do
            if _L.chandTileEmpty(_L.breakTiles(i)[1]) then
                _L.notify("`cP" .. i .. " chandelier did not place. Press Chandeliers again."); return "stop"
            end
            names[#names + 1] = _L.BK.roundLabel(m, i)
        end
        m.pending, m.next, m.hit21At = who, nil, {}
        _L.notify(table.concat(names, " and ") .. ": break now")
        return 0
    end
    _L.BK.run("Chandeliers", steps)
end
function _L.BK.manualNext()
    local b = _L.S.btk
    if b.auto.on then _L.notify("`cAuto host is running."); return end
    if (b.prize or 0) <= 0 then _L.notify("`cTake the bets first."); return end
    if b.winner then _L.notify("`cWe have a winner, drop the prize."); return end
    local m = _L.BK.match()
    if m.pending then _L.notify("`cCheck the gems for this round first."); return end
    if m.ask then _L.BK.bjGo(); return end
    _L.BK.place(m.next or { 1, 2 })
end
function _L.BK.bjGo()
    local b, a = _L.S.btk, _L.S.btk.auto
    if _L.cfg.BTKMode ~= 2 then _L.notify("`cSwitch to BJ mode first (/btk)."); return end
    if a.on then
        if a.asking then a.answer = "go"; a.nextAt = 0; return end
        _L.notify("`cAuto Host is not currently asking anyone to stop or go."); return
    end
    local m = b.m
    if b.busy then _L.notify("`cWait for the running action to finish."); return end
    if not m or not m.ask then
        if (b.prize or 0) > 0 and not b.winner and m and not m.pending and m.next then
            _L.BK.place(m.next); return
        end
        _L.notify("`cNobody is being asked to stop or go."); return
    end
    local i = m.ask
    m.ask = nil
    _L.notify("P" .. i .. " says GO! 1 more chandelier for both players...")
    _L.BK.place({ 1, 2 })
end
function _L.BK.bjStop()
    local b, a = _L.S.btk, _L.S.btk.auto
    if _L.cfg.BTKMode ~= 2 then _L.notify("`cSwitch to BJ mode first (/btk)."); return end
    if a.on then
        if a.asking then a.answer = "stop"; a.nextAt = 0; return end
        _L.notify("`cAuto Host is not currently asking anyone to stop or go."); return
    end
    local m = b.m
    if b.busy or not m or not m.ask then _L.notify("`cNobody is being asked to stop or go."); return end
    local i = m.ask
    m.ask, m.next = nil, { 3 - i }
    _L.notify("P" .. i .. " STOPS on " .. m.score[i] .. ". " .. _L.BK.roundLabel(m, 3 - i) .. " has to break")
    _L.queueJob(1200, function()
        if _L.S.btk.m == m and not _L.S.btk.auto.on and (b.prize or 0) > 0 and not m.pending and not b.winner and not b.busy then
            _L.BK.place({ 3 - i })
        end
    end)
end
function _L.BK.stand() _L.BK.bjStop() end

function _L.BK.winRound(i, reason, tag)
    local b, m = _L.S.btk, _L.BK.match()
    if b.ch.active then _L.chandStop() end
    b.winner = i == 1 and "Left" or "Right"
    m.next, m.ask, m.pending = nil, nil, nil
    if reason then
        _L.notify(reason .. " Drop the prize")
    else
        _L.notify("P" .. i .. " wins " .. m.score[i] .. "(gems) vs " .. m.score[3 - i] .. "(gems). Drop the prize")
    end
    local nm = i == 1 and b.n1 or b.n2
    _L.OUT.sendRaw("`2WINNER: " .. ((nm and nm ~= "nil") and _L.OUT.name(nm) or ("P" .. i)) .. (tag and (" `6" .. tag) or "") .. "`w")
    _L.BK.worldLog(string.format("Gems counted: P1 %d - P2 %d => P%d wins", m.score[1], m.score[2], i))
end
function _L.BK.tieRound()
    local b, m = _L.S.btk, _L.BK.match()
    m.tie, m.next, m.ask = true, { 1, 2 }, nil
    if _L.cfg.BTKMode == 2 then
        _L.notify("TIE " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems)! Both get 1 extra chandelier (closest to 21 wins)")
    else
        _L.notify("TIE " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems)! Placing 1 extra chandelier each (higher wins)")
    end
    _L.queueJob(700, function()
        if _L.S.btk.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then _L.BK.place({ 1, 2 }) end
    end)
end
function _L.BK.tieOrDraw(who)
    local b, m = _L.S.btk, _L.S.btk.m
    local done = true
    for _, i in ipairs(who) do if (m.rounds[i] or 0) < 3 then done = false end end
    if done then _L.BK.tieRound(); return end
    m.next, m.ask = who, nil
    _L.notify("Draw " .. m.score[1] .. "(gems) - " .. m.score[2] .. "(gems). 1 more chandelier each")
    _L.queueJob(700, function()
        if b.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then _L.BK.place(who) end
    end)
end
function _L.BK.judge(who)
    local m = _L.S.btk.m
    local s1, s2 = m.score[1], m.score[2]
    if _L.cfg.BTKMode == 1 then
        if s1 == s2 then _L.BK.tieRound() else _L.BK.winRound(s1 > s2 and 1 or 2) end
        return
    end
    if s1 == 21 and s2 ~= 21 then _L.BK.winRound(1, "BJ 21! P1 AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s2 == 21 and s1 ~= 21 then _L.BK.winRound(2, "BJ 21! P2 AUTO WINS!", "(21 AUTO WIN!)"); return end
    if s1 == 21 and s2 == 21 then _L.BK.tieOrDraw(who); return end

    if m.tie or s1 > 21 or s2 > 21 then
        local w = _L.closest(s1, s2)
        if w then
            if s1 > 21 and s2 > 21 then
                _L.BK.winRound(w, string.format("BJ (Both 21+): P1 %d(gems) - P2 %d(gems) => P%d wins (closest to 21).", s1, s2, w), "(CLOSEST TO 21)")
            else
                _L.BK.winRound(w)
            end
        else
            _L.BK.tieOrDraw(who)
        end
        return
    end
    local nextWho
    if s1 == s2 then _L.BK.tieOrDraw(who); return
    else
        local lead = s1 > s2 and 1 or 2
        local trail = 3 - lead
        if m.rounds[trail] >= 3 then _L.BK.winRound(lead); return end
        if (#who == 2 or who[1] == lead) and m.rounds[lead] < 3 then
            m.ask, m.next = lead, nil
            _L.notify("P" .. lead .. " (" .. m.score[lead] .. "(gems)): STOP or GO? (Player can type stop/go, or use /bjstop /bjgo)")
            return
        end
        nextWho = { trail }
    end
    m.next = nextWho
    local names = {}
    for _, i in ipairs(nextWho) do names[#names + 1] = _L.BK.roundLabel(m, i) end
    if s1 == s2 and #nextWho == 2 then
        _L.notify("Draw " .. s1 .. "(gems) - " .. s2 .. "(gems). 1 more chandelier each")
        local b = _L.S.btk
        _L.queueJob(700, function()
            if b.m == m and (b.prize or 0) > 0 and not m.pending and not b.winner then _L.BK.place({ 1, 2 }) end
        end)
        return
    end
    _L.notify(table.concat(names, " and ") .. " next")
end

function _L.BK.bj21Tick(now)
    local b = _L.S.btk
    if _L.cfg.BTKMode ~= 2 or b.auto.on or b.busy or (b.prize or 0) <= 0 or b.winner then return end
    if now < (_L.BK.next21Check or 0) then return end
    _L.BK.next21Check = now + 100
    local m = _L.BK.match()
    m.hit21At = m.hit21At or {}
    local who = m.pending or { 1, 2 }
    local ready21 = {}
    for _, i in ipairs(who) do
        local tiles = _L.breakTiles(i)
        local broken = (#tiles > 0)
        for _, t in ipairs(tiles) do if not _L.chandBroken(t) then broken = false; break end end
        local g = broken and _L.BK.gemsAt(tiles) or 0
        if broken and g == 21 then
            m.hit21At[i] = m.hit21At[i] or now
            if now - m.hit21At[i] >= 350 then ready21[#ready21 + 1] = i end
        else
            m.hit21At[i] = nil
        end
    end
    if #ready21 == 1 then
        local w = ready21[1]
        local other = 3 - w
        if _L.BK.gemsAt(_L.breakTiles(other)) == 21 then return end
        m.score = { _L.BK.gemsAt(_L.breakTiles(1)), _L.BK.gemsAt(_L.breakTiles(2)) }
        m.score[w] = 21
        _L.BK.winRound(w, "BJ 21! P" .. w .. " AUTO WINS!", "(21 AUTO WIN!)")
    end
end

function _L.BK.bjStatusText()
    if _L.cfg.BTKMode ~= 2 then return "Mode: BTK (" .. _L.cfg.BTKChandTiles .. " tile" .. (_L.cfg.BTKChandTiles == 1 and " x3" or "s") .. ")" end
    local a, m = _L.S.btk.auto, _L.S.btk.m
    if a.on and a.asking then
        return "BJ ASKING P" .. a.asking .. " (" .. tostring(a.score and a.score[a.asking] or 0) .. "): STOP or GO?"
    elseif m and m.ask then
        return "BJ ASKING P" .. m.ask .. " (" .. tostring(m.score and m.score[m.ask] or 0) .. "): STOP or GO?"
    end
    return "Mode: BJ (Stop & Go, 21 = instant win)"
end

function _L.BK.check()
    local b = _L.S.btk
    if b.auto.on then _L.notify("`cAuto host is running."); return end
    if b.busy then _L.notify("`cWait for the running action to finish first."); return end
    if (b.prize or 0) <= 0 then _L.notify("`cTake the bets first, no round is running."); return end
    if b.winner then _L.notify("`cAlready checked, drop the prize."); return end
    local m = _L.BK.match()
    local bj = _L.cfg.BTKMode == 2
    if not bj and not m.tie and _L.cfg.BTKChandTiles == 1 and b.ch.active and not b.ch.done then
        _L.notify("`cWait, not all 3 chandeliers per player have been placed and broken yet."); return
    end
    local who = m.pending
    if (bj or m.tie) and not who then _L.notify("`cPress Chandeliers first."); return end
    who = who or { 1, 2 }

    local s1 = _L.BK.gemsAt(_L.breakTiles(1))
    local s2 = _L.BK.gemsAt(_L.breakTiles(2))
    if bj then
        local b1, b2 = (#_L.breakTiles(1) > 0), (#_L.breakTiles(2) > 0)
        for _, t in ipairs(_L.breakTiles(1)) do if not _L.chandBroken(t) then b1 = false end end
        for _, t in ipairs(_L.breakTiles(2)) do if not _L.chandBroken(t) then b2 = false end end
        if b1 and s1 == 21 and s2 ~= 21 then m.score = { s1, s2 }; _L.BK.winRound(1, "BJ 21! P1 AUTO WINS!", "(21 AUTO WIN!)"); return end
        if b2 and s2 == 21 and s1 ~= 21 then m.score = { s1, s2 }; _L.BK.winRound(2, "BJ 21! P2 AUTO WINS!", "(21 AUTO WIN!)"); return end
    end

    for _, i in ipairs(who) do
        for _, t in ipairs(_L.breakTiles(i)) do
            if not _L.chandBroken(t) then _L.notify("`cWait, P" .. i .. " has not broken yet."); return end
        end
    end
    local now, zero = Script.GetTime(), false
    for _, i in ipairs(who) do if (i == 1 and s1 or s2) - m.score[i] <= 0 then zero = true end end
    if zero then
        m.zeroAt = m.zeroAt or now
        if now - m.zeroAt < 1500 then
            if not m.zeroQueued then
                m.zeroQueued = true
                _L.notify("Broken. Waiting a moment for gems, will count automatically...")
                _L.queueJob(1600, function() m.zeroQueued = nil; if _L.S.btk.m == m and not _L.S.btk.winner then _L.BK.check() end end)
            end
            return
        end
    end
    m.zeroAt, m.zeroQueued = nil, nil
    if b.ch.active then _L.chandStop() end
    m.score = { s1, s2 }
    if not m.tie then for _, i in ipairs(who) do m.rounds[i] = m.rounds[i] + 1 end end
    m.pending = nil
    if bj and not m.tie then
        _L.notify(string.format("P1 R%d: %d(gems) - P2 R%d: %d(gems)", m.rounds[1], s1, m.rounds[2], s2))
    else
        _L.notify(string.format("P1 %d(gems) - P2 %d(gems)", s1, s2))
    end
    _L.BK.judge(who)
end

function _L.BK.cvStep(st)
    return function()
        if st.stop then return 0 end
        local src
        for _, id in ipairs({ _L.BTK_WL, _L.BTK_DL, _L.BTK_BLUE }) do
            if _L.itemCount(id) >= 100 then src = id; break end
        end
        if not src then st.stop = true; return 0 end
        local phone
        if src == _L.BTK_DL then
            local phoneAt, noPhone = _L.BK.phoneInfo()
            if noPhone then _L.say("`4No telephone nearby to convert DL."); st.stop = true; return 0 end
            phone = phoneAt
        end
        local have = _L.itemCount(src)
        _L.BK.compressSend(src, phone)
        st.did = true
        _L.say("`2Converted 100 " .. _L.BK.NAMES[src] .. " up one step")
        return { untilFn = function() return _L.itemCount(src) < have end, timeout = 2500, after = 150,
                 finish = function() if _L.itemCount(src) >= have then st.stop = true end end }
    end
end
function _L.BK.runCV(silent)
    if _L.S.cvBusy then return end
    local b = _L.S.btk
    if b.busy or _L.S.cmdBusy then
        if not silent then _L.say("`4Wait for the running host action to finish first.") end
        return
    end
    _L.S.cvBusy = true
    local st, steps = { stop = false, did = false }, {}
    for _ = 1, 80 do steps[#steps + 1] = _L.BK.cvStep(st) end
    _L.runSeq(steps, function()
        _L.S.cvBusy = false
        _L.TEL.autoUntil = Script.GetTime() + 1500
        if not silent and not st.did then _L.say("Nothing to convert.") end
    end)
end

GP = { last = {}, changedAt = {}, announced = {}, nextAt = 0, SETTLE = 250 }
function GP.groups()
    local g = {}
    local p1, p2 = _L.breakTiles(1), _L.breakTiles(2)
    if #p1 > 0 then g[#g + 1] = { name = "Left",  tiles = p1 } end
    if #p2 > 0 then g[#g + 1] = { name = "Right", tiles = p2 } end
    return g
end
function GP.pop(name, total)
    local me = _L.localPlayer()
    if me and me.netid then
        pcall(SendVariantList, { [0] = "OnTalkBubble", [1] = me.netid,
            [2] = "`5" .. name .. ": `6" .. total .. " `5gems", [3] = 0, [4] = 1 })
    end
    local extra = ""
    if _L.cfg.BTKMode == 2 then
        if total == 21 then extra = " - 21!" elseif total > 21 then extra = " - over 21" end
    end
    _L.notify(name .. ": " .. total .. "(gems)" .. extra)
end
function GP.tick(now)
    if not _L.cfg.GemPop or not _L.S.authorized or now < GP.nextAt then return end
    GP.nextAt = now + 80
    local groups = GP.groups()
    if #groups == 0 then return end
    for _, g in ipairs(groups) do
        local key = g.name
        local total = _L.BK.gemsAt(g.tiles)
        local prev = GP.last[key] or 0
        if total ~= prev then GP.last[key], GP.changedAt[key] = total, now end
        local shown = GP.announced[key] or 0
        if total == 0 then
            GP.announced[key] = 0
        elseif total < shown then
            GP.announced[key] = total
        elseif total > shown and now - (GP.changedAt[key] or now) >= GP.SETTLE then
            GP.announced[key] = total
            GP.pop(key, total)
        end
    end
end

BUY = { world = "SHOPY", x = 113, y = 145, count = 250, item = _L.CHAND_ID, active = false, gen = 0 }
function BUY.stop(msg)
    BUY.active, BUY.waiting, BUY.gen = false, false, BUY.gen + 1
    if msg then _L.notify(msg) end
end
function BUY.onDialog(d)
    if not BUY.active or not BUY.waiting or type(d) ~= "string" then return false end
    if not (d:find("vending", 1, true) or d:find("DigiVend", 1, true)) then return false end
    BUY.waiting = false
    local lines, seen = { "dialog_name|vending" }, {}
    for k, v in d:gmatch("embed_data|([^|\n]*)|([^\n]*)") do
        lines[#lines + 1] = k .. "|" .. v .. "|"; seen[k] = true
    end
    if not seen.tilex then lines[#lines + 1] = "tilex|" .. BUY.x .. "|" end
    if not seen.tiley then lines[#lines + 1] = "tiley|" .. BUY.y .. "|" end
    if not seen.expectitem then lines[#lines + 1] = "expectitem|" .. BUY.item end
    lines[#lines + 1] = (d:match("add_text_input|([^|\n]*)|") or "buycount") .. "|" .. BUY.count
    for name in d:gmatch("add_button|([^|\n]*)|") do
        local n = name:lower()
        if n:find("buy", 1, true) or n:find("purchase", 1, true) then lines[#lines + 1] = "buttonClicked|" .. name; break end
    end
    local body = table.concat(lines, "\n")
    BUY.state, BUY.at = "verify", Script.GetTime() + 2500
    _L.queueJob(150, function() _L.sendDialogReturn(body) end)
    return true
end
function BUY.tick(gen)
    if gen ~= BUY.gen or not BUY.active then return end
    local now = Script.GetTime()
    local st = BUY.state
    if st == "join" then
        if _L.BK.rawWorld() ~= BUY.world then
            pcall(SendPacket, 3, "action|join_request\nname|" .. BUY.world .. "\ninvitedWorld|0")
        end
        BUY.state, BUY.at, BUY.timeout = "wait_world", now + 1000, now + 25000
    elseif st == "wait_world" then
        if _L.BK.rawWorld() == BUY.world and _L.localPlayer() then BUY.state, BUY.at = "walk", now + 1500
        elseif now > BUY.timeout then return BUY.stop("`4Buy Chandeliers: could not enter " .. BUY.world .. ".") end
    elseif st == "walk" then
        local spots = { { BUY.x, BUY.y + 1 }, { BUY.x - 1, BUY.y }, { BUY.x + 1, BUY.y }, { BUY.x, BUY.y - 1 }, { BUY.x, BUY.y } }
        local W, H = _L.pfWorld()
        local cache = {}
        for _, t in ipairs(spots) do
            if W and PFX.open(t[1], t[2], W, H, cache) then pcall(FlyPath, t[1], t[2], PFX.flySpeed); break end
        end
        BUY.state, BUY.at, BUY.timeout = "wait_walk", now + 500, now + 12000
    elseif st == "wait_walk" then
        local x, y = _L.tilePosAny()
        if (x and math.abs(x - BUY.x) <= 3 and math.abs(y - BUY.y) <= 3) or now > BUY.timeout then
            BUY.state, BUY.at, BUY.tries = "punch", now + 300, 0
        end
    elseif st == "punch" then
        BUY.tries = BUY.tries + 1
        if BUY.tries > 3 then return BUY.stop("`4Buy Chandeliers: DigiVend did not open. Check range/coords.") end
        BUY.waiting = true
        local me = _L.localPlayer()
        local px = me and tonumber(me.pos and me.pos.x) or BUY.x * 32
        local py = me and tonumber(me.pos and me.pos.y) or BUY.y * 32
        pcall(SendPacketRaw, false, { type = 3, value = 18, px = BUY.x, py = BUY.y, x = px, y = py })
        BUY.state, BUY.at = "punch", now + 2500
    elseif st == "verify" then
        local got = _L.itemCount(BUY.item) - BUY.before
        if got > 0 then return BUY.stop("`2Bought `w" .. got .. " `2Chandeliers. Total: `w" .. _L.itemCount(BUY.item) .. "`2.") end
        return BUY.stop("`4Buy Chandeliers: nothing was bought. Check locks/stock.")
    end
    _L.queueJob(math.max(50, (BUY.at or now) - now), function() BUY.tick(gen) end)
end
function BUY.start()
    if BUY.active then return BUY.stop("Buy Chandeliers cancelled.") end
    if _L.S.btk.auto.on or _L.S.btk.busy or _L.S.btk.ch.active then _L.notify("`4Stop the auto host and chandelier manager first."); return end
    BUY.active, BUY.waiting, BUY.state, BUY.at = true, false, "join", 0
    BUY.gen, BUY.before = BUY.gen + 1, _L.itemCount(BUY.item)
    _L.notify("Buying " .. BUY.count .. " Chandeliers in " .. BUY.world .. "...")
    local gen = BUY.gen
    _L.queueJob(0, function() BUY.tick(gen) end)
end

function _L.showXYTick()
    if not _L.S.showXY then return end
    local x, y = _L.tilePosAny()
    if not x then return end
    _L.overlay("XY: (" .. x .. ", " .. y .. ")")
end

function _L.signDialogText(d)
    if not (d:find("end_dialog|sign_edit", 1, true) or d:lower():find("write on this sign", 1, true)) then return nil end
    return d:match("add_text_input|[^|\n]*|[^|\n]*|([^|\n]*)|")
end

function _L.inventoryBalance(d)
    local function num(v) return tonumber((tostring(v or "0"):gsub(",", ""))) or 0 end
    local function amt(id) return num(d:match("|" .. id .. "|([%d,]+)|")) end
    local owner = _L.trim(_L.stripColor(d:match("add_label_with_icon|big|(.-)``'s Inventory") or "Unknown"))
    local bank = num(d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)"))
    local black, blue, dl, wl = amt(11550), amt(7188) + bank, amt(1796), amt(242)
    local bl = black + math.floor(blue / 100) + math.floor(dl / 10000) + math.floor(wl / 1000000)
    local bg = (blue % 100) + math.floor(dl / 100) + math.floor(wl / 10000)
    local dd = (dl % 100) + math.floor(wl / 100)
    local ww = wl % 100
    return string.format("`w%s's Balance: `s%d BlackGL `e%d BGL `c%d DL `9%d WL", owner, bl, bg, dd, ww)
end

function _L.BK.bankSync(d)
    local n = d:match("You have ([%d,]+) BGLs in the Bank") or d:match("Blue Gem Locks in the Bank:%s*`?%$?([%d,]+)")
    if not n then return end
    if d:find("'s Inventory", 1, true) then
        local owner = _L.AP.key(d:match("add_label_with_icon|big|(.-)``'s Inventory") or "")
        local me = _L.localPlayer()
        if not me or owner ~= _L.AP.key(me.name) then return end
    end
    _L.S.bank = tonumber((n:gsub(",", ""))) or _L.S.bank
end
function _L.bglEquiv() return _L.itemCount(7188) + _L.itemCount(11550) * 100 end

_L.TEL.AUTO_RADIUS = 8
function _L.TEL.findAll(radius, limit)
    local px, py = _L.tilePos()
    if not px then return {} end
    local x0, y0 = math.max(px - radius, 0), math.max(py - radius, 0)
    local ok, tiles = pcall(Client.GetTiles, x0, y0, px + radius - x0 + 1, py + radius - y0 + 1)
    if not ok or type(tiles) ~= "table" then return {} end
    local list = {}
    for _, t in ipairs(tiles) do
        if type(t) == "table" and t.fg == _L.TEL.ID and tonumber(t.x) and tonumber(t.y) then
            local d = math.max(math.abs(t.x - px), math.abs(t.y - py))
            if d <= radius then list[#list + 1] = { x = t.x, y = t.y, d = d } end
        end
    end
    table.sort(list, function(a, b) if a.d ~= b.d then return a.d < b.d end if a.x ~= b.x then return a.x < b.x end return a.y < b.y end)
    for i = #list, limit + 1, -1 do list[i] = nil end
    return list
end

function _L.TEL.autoConvert(label, picked)
    if not _L.cfg.AutoCVLocks or _L.TEL.autoRunning() then return end
    local spec
    if label == "World Lock" then spec = { id = _L.lockId(_L.lockByKey("wl")), from = "WL", to = "DL", kind = "raw" }
    elseif label == "Diamond Lock" then spec = { id = _L.lockId(_L.lockByKey("dl")), from = "DL", to = "BGL", kind = "phone" }
    elseif label == "Blue Gem Lock" then spec = { id = _L.lockId(_L.lockByKey("bgl")), from = "BGL", to = "Black GL", kind = "bgl" }
    else return end
    _L.TEL.autoUntil = Script.GetTime() + 15000
    local done = 0
    local cycleSteps
    local function attempt(cands, i)
        return function()
            local before = _L.itemCount(spec.id)
            if before < 100 then return "stop" end
            if spec.kind == "raw" then SendPacketRaw(false, { type = 10, value = 242 })
            elseif spec.kind == "bgl" then _L.sendDialogReturn("dialog_name|info_box\nbuttonClicked|make_bgl")
            else _L.TEL.ret(cands[i].x, cands[i].y, "bglconvert") end
            return { untilFn = function() return _L.itemCount(spec.id) < before end, timeout = 1500, poll = 50, after = 0,
                     finish = function() spec.ok = _L.itemCount(spec.id) < before end }
        end
    end
    local function decide(cands, i, n)
        return function()
            if spec.ok then
                done = done + 1
                if done < 5 and _L.itemCount(spec.id) >= 100 then return { insert = cycleSteps(n + 1), after = 0 } end
                return 0
            end
            if spec.kind == "phone" and i < #cands then return { insert = { attempt(cands, i + 1), decide(cands, i + 1, n) }, after = 0 } end
            _L.notify("`4Auto CV failed: " .. (spec.kind == "phone" and "no Telephone accepted the conversion." or "the server did not convert."))
            return "stop"
        end
    end
    cycleSteps = function(n)
        local cands = spec.kind == "phone" and _L.TEL.findAll(_L.TEL.AUTO_RADIUS, 3) or nil
        if cands and #cands == 0 then
            return { function() _L.notify("`4Auto CV failed: no Telephone within " .. _L.TEL.AUTO_RADIUS .. " tiles to convert DL."); return "stop" end }
        end
        return { attempt(cands, 1), decide(cands, 1, n) }
    end
    local steps = {
        function()
            if _L.itemCount(spec.id) < 100 and _L.itemCount(spec.id) + (picked or 0) >= 100 then
                return { untilFn = function() return _L.itemCount(spec.id) >= 100 end, timeout = 1000, poll = 50, after = 0 }
            end
            return 0
        end,
        function() if _L.itemCount(spec.id) >= 100 then return { insert = cycleSteps(1), after = 0 } end return "stop" end,
    }
    _L.queueJob(250, function()
        _L.runSeq(steps, function()
            _L.TEL.autoUntil = Script.GetTime() + 1000
            if done > 0 then _L.notify(("Auto CV: converted %d %s to %d %s"):format(done * 100, spec.from, done, spec.to)) end
        end)
    end)
end

_L.S.bank = nil
function _L.bankDeposit(a)
    a = _L.trim(tostring(a or "")):lower()
    local have = _L.bglEquiv()
    local all = (a == "" or a == "all")
    local n = all and have or tonumber(a)
    if not n or n ~= math.floor(n) or n <= 0 then
        if all then _L.notify("`4You have no Blue Gem Locks to deposit.") else _L.say("`4Usage: /depo [all|amount]") end
        return
    end
    if n > have then _L.notify("`4You only have " .. have .. " BGL to deposit."); return end
    local before, moved = _L.bglEquiv(), 0
    _L.runSeq({ function()
        _L.sendDialogReturn("dialog_name|bank_deposit\nbgl_count|" .. n)
        return { untilFn = function() return _L.bglEquiv() < before end, timeout = 1500, poll = 50, after = 60,
                 finish = function() moved = before - _L.bglEquiv() end }
    end }, function()
        if moved <= 0 then _L.notify("`cThe bank did not respond."); return end
        if _L.S.bank then _L.S.bank = _L.S.bank + moved end
        _L.notify("Deposited " .. moved .. " BGL")
    end)
end
function _L.bankWithdraw(a)
    a = _L.trim(tostring(a or "")):lower()
    local n
    if a == "" or a == "all" then
        if _L.S.bank == nil then _L.notify("`4Bank balance unknown. Open your bank once so it can sync, or use /with <amount>."); return end
        if _L.S.bank <= 0 then _L.notify("`4Your bank is empty."); return end
        n = _L.S.bank
    else n = tonumber(a) end
    if not n or n ~= math.floor(n) or n <= 0 then _L.say("`4Usage: /with [all|amount]"); return end
    local before, moved = _L.bglEquiv(), 0
    _L.runSeq({ function()
        _L.sendDialogReturn("dialog_name|bank_withdraw\nbgl_count|" .. n)
        return { untilFn = function() return _L.bglEquiv() > before end, timeout = 1500, poll = 50, after = 60,
                 finish = function() moved = _L.bglEquiv() - before end }
    end }, function()
        if moved <= 0 then _L.notify("`cThe bank did not respond. Is that more than the bank holds?"); return end
        if _L.S.bank then _L.S.bank = math.max(0, _L.S.bank - moved) end
        _L.notify("Withdrew " .. moved .. " BGL")
    end)
end
function _L.dropAllLocks()
    local steps, any, dropped = {}, false, 0
    local okInv, inv = pcall(GetInventory)
    for _, it in ipairs(okInv and inv or {}) do
        if (it.id == 242 or it.id == 1796 or it.id == 7188 or it.id == 11550) and (it.amount or 0) > 0 then
            any = true
            local id, n, before = it.id, it.amount, 0
            steps[#steps + 1] = function()
                before = _L.itemCount(id)
                if before <= 0 then return 0 end
                _L.sendDialogReturn("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. math.min(n, before))
                return { untilFn = function() return _L.itemCount(id) < before end, timeout = 1200, after = 40, poll = 50,
                         finish = function() dropped = dropped + math.max(0, before - _L.itemCount(id)) * _L.BK.VAL[id] end }
            end
        end
    end
    if not any then _L.notify("`4No locks in your backpack."); return end
    _L.runSeq(steps, function() if dropped > 0 then _L.ledgerAdd("Dropped", "WL value (proxy drops)", dropped); _L.notify("Dropped " .. _L.BK.fmtValue(dropped)) end end)
end
function _L.fastDialog(d)
    local low = d:lower()
    local kind = (_L.cfg.FastDrop and low:find("drop", 1, true) and "drop")
        or (_L.cfg.FastTrash and low:find("destroy", 1, true) and "trash")
    if not kind or not low:find("you have", 1, true) then return false end
    local id = d:match("add_label_with_icon|big|.-|left|(%d+)") or d:match("embed_data|itemID|(%d+)")
    local n = low:match("you have (%d+)")
    if not (id and n) then return false end
    if kind == "drop" then _L.sendDialogReturn("dialog_name|drop\nitem_drop|" .. id .. "|\nitem_count|" .. n .. "|\ncount|" .. n)
    else _L.sendDialogReturn("dialog_name|trash\nitem_trash|" .. id .. "|\nitem_count|" .. n .. "|\ncount|" .. n) end
    return true
end

function _L.toggleCommand(key, label)
    return function()
        _L.setToggle(key, not _L.cfg[key])
        _L.notify(label .. " is now " .. (_L.cfg[key] and "`2ON" or "`4OFF"))
    end
end

_L.showWindow = nil

function _L.btkCmds(fn, name, desc)
    _L.registerCommand("btk" .. name, "/btk" .. name, desc, fn)
    _L.registerCommand("bj" .. name,  "/bj" .. name,  desc .. " (BJ alias)", fn)
end
_L.btkCmds(function()
    if _L.S.btk.auto.on or _L.S.btk.busy then _L.notify("`cStop the auto host first."); return end
    _L.Config.set("BTKMode", _L.cfg.BTKMode == 1 and 2 or 1)
    _L.S.btk.m = nil
    _L.notify("Enabled " .. (_L.cfg.BTKMode == 2 and "BJ" or "BTK") .. " Mode")
end, "", "Switch game mode (BTK / BJ).")
_L.btkCmds(_L.BK.take,  "bet",   "Take bets and calculate tax.")
_L.btkCmds(_L.BK.check, "gems",  "Check gems and announce the winner.")
_L.btkCmds(_L.BK.drop,  "drop",  "Drop prize and tax, reset the round.")
_L.btkCmds(function() _L.btkAddBreak(1) end, "posbreak1", "Add your tile to Break P1 (1 or 3 tiles).")
_L.btkCmds(function() _L.btkAddBreak(2) end, "posbreak2", "Add your tile to Break P2 (1 or 3 tiles).")
_L.btkCmds(function() _L.btkClearBreak(1) end, "clearbreak1", "Clear the Break P1 tiles.")
_L.btkCmds(function() _L.btkClearBreak(2) end, "clearbreak2", "Clear the Break P2 tiles.")
_L.btkCmds(function() _L.BK.listClear("BTKBet1List", "Bet P1") end, "clearbet1", "Clear the Bet P1 tiles.")
_L.btkCmds(function() _L.BK.listClear("BTKBet2List", "Bet P2") end, "clearbet2", "Clear the Bet P2 tiles.")
_L.btkCmds(function() _L.BK.listClear("BTKTaxList", "Tax") end, "cleartax", "Clear the tax tiles.")
_L.btkCmds(function()
    if _L.cfg.BTKMode == 2 or (_L.S.btk.m and _L.S.btk.m.tie) then _L.BK.manualNext()
    elseif _L.S.btk.ch.active then _L.chandStop("stopped by you.")
    else _L.chandStart() end
end, "chand", "BJ: place for next player. BTK: start/stop backpack chandeliers.")
_L.btkCmds(function() _L.BK.bjGo() end, "go", "BJ: the asked player says GO (breaks again).")
_L.btkCmds(function() _L.BK.bjStop() end, "stop", "BJ: the asked player says STOP (stands).")
_L.btkCmds(function() _L.BK.stand() end, "stand", "BJ: alias for /bjstop (player stops).")
_L.btkCmds(function() _L.BK.setupStart() end, "setup", "Guided setup: punch tiles (saved per world).")
_L.btkCmds(function() _L.BK.setupNext() end, "next", "Next / skip step of guided setup.")
_L.btkCmds(function() _L.BK.setupCancel() end, "cancel", "Cancel guided setup and keep old layout.")
_L.btkCmds(function() _L.BK.exportWorld() end, "export", "Print this world's layout as a BK.PRESETS line.")
_L.btkCmds(function() _L.BK.restore(nil); _L.BK.saveWorld(); _L.notify("Layout of " .. tostring(_L.S.btk.world) .. " cleared") end, "clearworld", "Forget this world's BTK layout.")
_L.btkCmds(function() _L.BK.resetRound() end, "reset", "Forget the current round (nothing is dropped).")
for cmd, label in pairs({ center = "Host Center", posbet1 = "Bet P1", posbet2 = "Bet P2", postax = "Tax Tile" }) do
    _L.btkCmds(function() _L.btkSetHere(label) end, cmd, "Add/set '" .. label .. "' to YOUR current tile.")
end
for i = 1, 2 do
    _L.btkCmds(function()
        local x, y = _L.tilePosAny()
        if not x then _L.notify("`cYou are not in a world."); return end
        _L.Config.set("BTKSpot" .. i .. "X", x); _L.Config.set("BTKSpot" .. i .. "Y", y)
        _L.BK.saveWorld()
        _L.notify("Pull spot P" .. i .. " set to (" .. x .. ", " .. y .. ")")
    end, "spot" .. i, "Set P" .. i .. " pull spot to YOUR tile (Full Auto Host).")
end
_L.btkCmds(function() if _L.S.btk.auto.on then _L.BK.autoStop() else _L.BK.autoStart(false) end end, "auto", "Auto Host (no pulling): takes bets, places chands, drops prize.")
_L.btkCmds(function() if _L.S.btk.auto.on then _L.BK.autoStop() else _L.BK.autoStart(true) end end, "autofull", "Full Auto Host: pulls players who type join word, runs rounds automatically.")
_L.btkCmds(function(a)
    local n = tonumber(a)
    if n == 1 or n == 3 then
        if _L.S.btk.auto.on or _L.S.btk.busy then _L.notify("`cStop auto host before changing tile mode."); return end
        _L.Config.set("BTKChandTiles", n)
        _L.notify("Chandelier tiles set to " .. _L.cfg.BTKChandTiles .. (_L.cfg.BTKChandTiles == 1 and " (BTK places 3x on 1 tile)" or " (BTK places 1x on 3 tiles)"))
    else
        _L.notify("`4Usage: /btktiles 1 or /btktiles 3 (only 1 or 3 allowed). Current: " .. _L.cfg.BTKChandTiles)
    end
end, "tiles", "Set chandelier tile count: 1 (places 3x in BTK) or 3 (places 1x each).")
_L.btkCmds(function(a) local n = tonumber(a); if n and n >= 0 and n <= 50 then _L.Config.set("BTKTaxPct", math.floor(n)); _L.notify("BTK tax set to " .. _L.cfg.BTKTaxPct .. "%") else _L.notify("`4Usage: /btktaxpct 0-50") end end, "taxpct", "Set tax percent taken from the pot (/btktaxpct 5).")
_L.btkCmds(function(a) local n = tonumber(a); if n and n >= 0 and n <= 100 then _L.Config.set("BTKTaxShare", math.floor(n)); _L.notify("BTK tax drop share set to " .. _L.cfg.BTKTaxShare .. "%") else _L.notify("`4Usage: /btktaxshare 0-100") end end, "taxshare", "Set share of tax dropped on tax tiles (/btktaxshare 50).")
_L.btkCmds(function(a) if _L.trim(a) ~= "" then _L.Config.set("BTKJoinWord", _L.trim(a)) end _L.say("Join word: `2" .. _L.cfg.BTKJoinWord) end, "joinword", "Set the word players type to join Full Auto Host.")
_L.btkCmds(function(a) if tonumber(a) then _L.Config.set("BTKStopWait", a) end _L.say("BJ stop/go wait: `2" .. _L.cfg.BTKStopWait .. "s") end, "stopwait", "Set seconds to answer stop/go in BJ.")
_L.btkCmds(function(a) if tonumber(a) then _L.Config.set("BTKAutoTimeout", a) end _L.say("Break timeout: `2" .. _L.cfg.BTKAutoTimeout .. "s") end, "timeout", "Set break timeout in seconds (30-1800).")
_L.btkCmds(function(a) if tonumber(a) then _L.Config.set("BTKPhone", a) end _L.say("Telephone number: `2" .. _L.cfg.BTKPhone) end, "phone", "Set telephone number for DL to BGL conversion.")
_L.btkCmds(function()
    if _L.S.btk.auto.on and _L.S.btk.auto.phase == "bets" then _L.S.btk.seats = {}; _L.notify("Seats cleared")
    else _L.notify("`cSeats can only be cleared while Auto Host is waiting for bets.") end
end, "kick", "Free both seats while waiting for bets.")
_L.registerCommand("btkhelp", "/btkhelp", "Show all BTK / BJ commands.", function()
    local lines = { "add_label_with_icon|big|`4BTK / BJ `wCommands|left|340|", "add_spacer|small|" }
    for _, c in ipairs(_L.commandList) do
        if c.name:find("^btk") then
            lines[#lines + 1] = "add_smalltext|`b" .. c.usage:gsub("|", "/") .. " `w- " .. c.desc:gsub("|", "/") .. "|"
        end
    end
    lines[#lines + 1] = "end_dialog|btkhelp|Close||"
    _L.MENU.display(table.concat(lines, "\n"))
end)
_L.registerCommand("buychand", "/buychand", "Go to SHOPY and buy 250 Chandeliers from (113,145).", function() BUY.start() end)
_L.registerCommand("cv", "/cv", "Convert every lock you have upward now (WL > DL > BGL > Black GL).", function() _L.BK.runCV(false) end)
_L.registerCommand("xy", "/xy", "Toggle live on-screen tile (x, y) readout.", function()
    _L.S.showXY = not _L.S.showXY
    if not _L.S.showXY then _L.overlay("") end
    _L.notify((_L.S.showXY and "Showing" or "Hiding") .. " live XY")
end)
_L.registerCommand("gempop", "/gempop", "Toggle chat/bubble gem pop on BTK break tiles.", function()
    _L.Config.set("GemPop", not _L.cfg.GemPop)
    GP.last, GP.announced, GP.changedAt = {}, {}, {}
    _L.notify((_L.cfg.GemPop and "Enabled" or "Disabled") .. " Gem Pop")
end)
_L.registerCommand("gemtile", "/gemtile", "Toggle on-tile gem count overlay (item ID 112).", function()
    _L.Config.set("GemTileOverlay", not _L.cfg.GemTileOverlay)
    _L.notify((_L.cfg.GemTileOverlay and "Enabled" or "Disabled") .. " On-Tile Gem Numbers")
end)
_L.registerCommand("fastdisp", "/fastdisp", "Toggle click Display Box to take item (no teleport).", function()
    _L.Config.set("FastDisp", not _L.cfg.FastDisp)
    _L.notify((_L.cfg.FastDisp and "Enabled" or "Disabled") .. " Fast Display Box")
end)
_L.registerCommand("autofish", "/autofish", "Toggle Auto Fish.", function()
    _L.S.fish.enabled = not _L.S.fish.enabled; _L.S.fish.state = "idle"
    _L.notify("Auto Fish " .. (_L.S.fish.enabled and "`2started" or "`4stopped"))
end)
_L.registerCommand("blue",  "/blue",  "Convert a Black Gem Lock into Blue Gem Locks.", function() _L.sendDialogReturn("dialog_name|info_box\nbuttonClicked|make_bluegl") end)
_L.registerCommand("black", "/black", "Convert 100 Blue Gem Locks into a Black Gem Lock.", function() _L.sendDialogReturn("dialog_name|info_box\nbuttonClicked|make_bgl") end)
_L.registerCommand("depo",  "/depo [all|amount]", "Deposit Blue Gem Locks into the bank (all = everything).", function(a) _L.bankDeposit(a) end)
_L.registerCommand("with",  "/with [all|amount]", "Withdraw Blue Gem Locks from the bank (all = everything).", function(a) _L.bankWithdraw(a) end)
_L.registerCommand("daw",   "/daw", "Drop all locks in your backpack.", _L.dropAllLocks)
_L.registerCommand("fastdrop",  "/fastdrop",  "Toggle fast drop (no confirmation).",  _L.toggleCommand("FastDrop", "Fast drop"))
_L.registerCommand("fasttrash", "/fasttrash", "Toggle fast trash (no confirmation).", _L.toggleCommand("FastTrash", "Fast trash"))
_L.registerCommand("shift",     "/shift",       "Open the Shift Proxy menu.", function() _L.MENU.page("main") end)
_L.registerCommand("proxy",     "/proxy",       "Open the Shift Proxy menu.", function() _L.MENU.page("main") end)
_L.registerCommand("menu",      "/menu",        "Open the Shift Proxy menu.", function() _L.MENU.page("main") end)
_L.registerCommand("shifthelp", "/shifthelp",   "Show the command list in a menu.", function()
    local lines = { "add_label_with_icon|big|`4Shift Proxy `wCommands|left|32|", "add_spacer|small|" }
    for _, c in ipairs(_L.commandList) do
        if not (c.name:find("^btk") or c.name:find("^bj")) then
            lines[#lines + 1] = "add_smalltext|`b" .. c.usage:gsub("|", "/") .. " `w- " .. c.desc:gsub("|", "/") .. "|"
        end
    end
    lines[#lines + 1] = "end_dialog|shifthelp|Close||"
    _L.MENU.display(table.concat(lines, "\n"))
end)
_L.registerCommand("imgui",     "/imgui",       "Open or close the full panel window.", function() _L.showWindow(not _L.cfg.ShowWindow); _L.notify((_L.cfg.ShowWindow and "Enabled" or "Disabled") .. " Panel Window") end)
_L.registerCommand("modfly",    "/modfly",      "Toggle Ghost Fly (Modfly equivalent).", _L.toggleCommand("GhostFly", "Ghost Fly"))
_L.registerCommand("antipickup","/antipickup",  "Toggle Anti-Pickup.", _L.toggleCommand("AntiPickup", "Anti-Pickup"))
_L.registerCommand("hidespammer","/hidespammer","Toggle the console message filter.", _L.toggleCommand("MessageFilter", "Message filter"))
_L.registerCommand("autopull", "/autopull [on|off]", "Open the Auto Pull menu (or switch Auto Pull on/off).", function(a)
    a = _L.trim(a):lower()
    if a == "on" or a == "off" then _L.AP.setCfg("AutoPull", a == "on"); _L.notify((a == "on" and "Enabled" or "Disabled") .. " Auto Pull")
    else _L.MENU.page("autopull") end
end)
_L.registerCommand("pullmin", "/pullmin <50dl|2bgl|1500wl|off>", "Only auto-pull players holding at least this much.", function(a)
    if _L.trim(a) == "" then _L.say("Auto Pull minimum balance: " .. _L.AP.fmtMin() .. ". Use /pullmin 50dl, 2bgl, 1500wl or off."); return end
    local wl = _L.AP.parseAmount(a)
    if not wl then _L.say("`4Use /pullmin 50dl, /pullmin 2bgl, /pullmin 1500wl or /pullmin off."); return end
    _L.AP.setCfg("PullMinWL", wl)
    _L.notify(wl == 0 and "Auto Pull minimum balance: off" or ("Auto Pull minimum balance: " .. _L.BK.fmtValue(wl)))
end)
_L.registerCommand("pullunknown", "/pullunknown", "Toggle: pull players whose balance cannot be read.", function()
    _L.AP.setCfg("PullUnknown", not _L.cfg.PullUnknown); _L.notify((_L.cfg.PullUnknown and "Enabled" or "Disabled") .. " pulling players whose balance can't be read")
end)
_L.registerCommand("apbladd", "/apbladd <name|uid>", "Never auto-pull this player.", function(a)
    local ok, m = _L.AP.edit("add", a); if ok then _L.notify(m) else _L.say("`4" .. m) end end)
_L.registerCommand("apblremove", "/apblremove <name|uid>", "Auto-pull this player again.", function(a)
    local ok, m = _L.AP.edit("remove", a); if ok then _L.notify(m) else _L.say("`4" .. m) end end)
_L.registerCommand("apbllist", "/apbllist", "Show the Auto Pull blacklist.", function() _L.say(_L.AP.listText()) end)
_L.registerCommand("apblacklist", "/apblacklist add|remove|list <name|uid>", "Manage the Auto Pull blacklist.", function(args)
    local action, rest = _L.trim(args):match("^(%a+)%s*(.*)$")
    if action == "list" then _L.say(_L.AP.listText()); return end
    if action == "add" or action == "remove" then local ok, m = _L.AP.edit(action, rest); if ok then _L.notify(m) else _L.say("`4" .. m) end; return end
    _L.say("`4Usage: /apblacklist add|remove|list <name|uid>") end)
_L.registerCommand("smodal",    "/smodal",      "Wrench a player to see their balance (toggle).", function()
    _L.S.smodal = not _L.S.smodal; _L.notify("Wrench balance viewer: " .. (_L.S.smodal and "`2ON" or "`4OFF")) end)
_L.registerCommand("modal",     "/modal",       "Show your lock and gem totals.", function() _L.overlay(_L.balanceSummary()) end)
_L.registerCommand("showbal",   "/showbal",     "Alias of /modal.", function() _L.overlay(_L.balanceSummary()) end)
_L.registerCommand("calc",      "/calc <expr>", "Calculate: + - * / % and parentheses.", function(args)
    local ok, res = _L.runCalc(args)
    _L.say(ok and ("`0Calc: `2" .. res) or ("`4" .. res)) end)
_L.registerCommand("item",      "/item <name|id>", "Look up an item in the database.", function(args)
    _L.searchItems(args); _L.say(_L.S.itemResults) end)
_L.registerCommand("dw",  "/dw <qty>",  "Drop World Locks.",     function(a) _L.dropLock(_L.lockByKey("wl"), a) end)
_L.registerCommand("dd",  "/dd <qty>",  "Drop Diamond Locks.",   function(a) _L.dropLock(_L.lockByKey("dl"), a) end)
_L.registerCommand("db",  "/db <qty>",  "Drop Blue Gem Locks.",  function(a) _L.dropLock(_L.lockByKey("bgl"), a) end)
_L.registerCommand("dbl", "/dbl <qty>", "Drop Black Gem Locks.", function(a) _L.dropLock(_L.lockByKey("blk"), a) end)
_L.registerCommand("dmode","/dmode",    "Toggle Donate Mode (wrench a Donation Box to set it).", function()
    _L.Config.set("DonateMode", not _L.cfg.DonateMode)
    if not _L.cfg.DonateMode then _L.S.donateX, _L.S.donateY = 0, 0 end
    _L.notify("Donate Mode " .. (_L.cfg.DonateMode and "`2ON" or "`4OFF")) end)
_L.registerCommand("pw",  "/pw <qty>",  "Donate World Locks.",     function(a) _L.donate(_L.lockByKey("wl"), a) end)
_L.registerCommand("pd",  "/pd <qty>",  "Donate Diamond Locks.",   function(a) _L.donate(_L.lockByKey("dl"), a) end)
_L.registerCommand("pb",  "/pb <qty>",  "Donate Blue Gem Locks.",  function(a) _L.donate(_L.lockByKey("bgl"), a) end)
_L.registerCommand("pbl", "/pbl <qty>", "Donate Black Gem Locks.", function(a) _L.donate(_L.lockByKey("blk"), a) end)
_L.registerCommand("pall","/pall",      "Donate all locks.",       _L.donateAll)
_L.registerCommand("takeall","/takeall","Withdraw everything from the Donation Box.", _L.takeAllDonations)
_L.registerCommand("tw",  "/tw <qty>",  "Add World Locks to trade.",     function(a) _L.tradeAdd(_L.lockByKey("wl"), a) end)
_L.registerCommand("td",  "/td <qty>",  "Add Diamond Locks to trade.",   function(a) _L.tradeAdd(_L.lockByKey("dl"), a) end)
_L.registerCommand("tb",  "/tb <qty>",  "Add Blue Gem Locks to trade.",  function(a) _L.tradeAdd(_L.lockByKey("bgl"), a) end)
_L.registerCommand("tbl", "/tbl <qty>", "Add Black Gem Locks to trade.", function(a) _L.tradeAdd(_L.lockByKey("blk"), a) end)
_L.registerCommand("tall","/tall",      "Add all locks to trade.",       _L.tradeAll)
_L.registerCommand("tclear","/tclear",  "Clear locks from the trade window.", _L.tradeClear)
_L.registerCommand("wrp", "/wrp", "Wrench mode: Pull.",  function() _L.Config.set("WrenchMode", _L.cfg.WrenchMode == 1 and 0 or 1); _L.notify((_L.cfg.WrenchMode == 1 and "Enabled " or "Disabled ") .. "Pull Mode") end)
_L.registerCommand("wrk", "/wrk", "Wrench mode: Kick.",  function() _L.Config.set("WrenchMode", _L.cfg.WrenchMode == 2 and 0 or 2); _L.notify((_L.cfg.WrenchMode == 2 and "Enabled " or "Disabled ") .. "Kick Mode") end)
_L.registerCommand("wrb", "/wrb", "Wrench mode: Ban.",   function() _L.Config.set("WrenchMode", _L.cfg.WrenchMode == 3 and 0 or 3); _L.notify((_L.cfg.WrenchMode == 3 and "Enabled " or "Disabled ") .. "Ban Mode") end)
_L.registerCommand("wrt", "/wrt", "Wrench mode: Trade.", function() _L.Config.set("WrenchMode", _L.cfg.WrenchMode == 4 and 0 or 4); _L.notify((_L.cfg.WrenchMode == 4 and "Enabled " or "Disabled ") .. "Trade Mode") end)
_L.registerCommand("bodywrench", "/bodywrench", "Toggle Body Wrench (touch a player's body with the Wrench selected).", function()
    _L.Config.set("BodyWrench", not _L.cfg.BodyWrench); _L.notify((_L.cfg.BodyWrench and "Enabled " or "Disabled ") .. "Body Wrench") end)
_L.registerCommand("bw", "/bw", "Short for /bodywrench.", function()
    _L.Config.set("BodyWrench", not _L.cfg.BodyWrench); _L.notify((_L.cfg.BodyWrench and "Enabled " or "Disabled ") .. "Body Wrench") end)
_L.registerCommand("autocv", "/autocv", "Toggle Auto CV (convert 100 WL/DL/BGL right after collecting them).", function()
    _L.Config.set("AutoCVLocks", not _L.cfg.AutoCVLocks); _L.notify((_L.cfg.AutoCVLocks and "Enabled " or "Disabled ") .. "Auto CV") end)
for _, t in ipairs({ { "buydl", 1 }, { "buybgl", 2 }, { "cvdl", 3 }, { "buychamp", 4 }, { "buychampbg", 5 }, { "buychampbulk", 6 } }) do
    _L.registerCommand(t[1], "/" .. t[1], "Telephone: " .. _L.TELE_LABELS[t[2] + 1] .. " (toggle).", function()
        _L.TEL.set(_L.cfg.TeleMode == t[2] and 0 or t[2]) end)
end
_L.registerCommand("telemenu", "/telemenu", "Open the Telephone menu.", function() _L.MENU.page("telephone") end)
_L.registerCommand("telefind", "/telefind", "Show the nearest Telephone within 3 tiles.", function()
    local x, y = _L.TEL.find()
    if x then _L.notify(string.format("Telephone found at (%d, %d)", x, y)) else _L.notify("`4No Telephone within 3 tiles.") end end)
_L.ZM = { orig = {}, MIN = 0.01, MAX = 10 }
function _L.ZM.cam() local ok, c = pcall(Client.GetCamera); if ok and type(c) == "table" then return tonumber(c.scaleX), tonumber(c.scaleY) end end
function _L.ZM.scaleOf(name)
    local ok, e = pcall(Entities.Get, name)
    if ok and type(e) == "table" and type(e.scale2d) == "table" then return tonumber(e.scale2d.x), tonumber(e.scale2d.y) end
end
function _L.ZM.fmt(v) return v and string.format("%.2f", v) or "?" end
function _L.ZM.restoreAll() for name, o in pairs(_L.ZM.orig) do pcall(Entities.Set, name, "scale2d", o[1], o[2]) end _L.ZM.orig = {} end
_L.registerCommand("zoomprobe", "/zoomprobe [text]", "List GUI entity names (filtered by text) and show the camera scale. Experimental.", function(a)
    if type(Entities) ~= "table" then _L.say("Entities API is not available here."); return end
    local ok, names = pcall(Entities.List)
    if not ok or type(names) ~= "table" then _L.say("Entities.List failed."); return end
    local words = _L.trim(a) ~= "" and { _L.trim(a):lower() } or { "world", "game", "camera", "zoom", "view", "scene", "map", "stage", "layer", "root" }
    local hits = {}
    for _, nm in ipairs(names) do
        local low = tostring(nm):lower()
        for _, w in ipairs(words) do if low:find(w, 1, true) then hits[#hits + 1] = nm; break end end
    end
    local sx, sy = _L.ZM.cam()
    _L.say(("%d entities, %d match. Camera scale now %s x %s."):format(#names, #hits, _L.ZM.fmt(sx), _L.ZM.fmt(sy)))
    for i = 1, math.min(#hits, 25) do _L.say("  " .. tostring(hits[i])) end
    if #hits > 25 then _L.say("  ... " .. (#hits - 25) .. " more: narrow it with /zoomprobe <text>") end
    _L.addLog("Commands", "zoomprobe listed " .. #names .. " entities")
end)
_L.registerCommand("zoomentity", "/zoomentity <name>", "Choose the GUI entity /zoom scales. Experimental.", function(a)
    a = _L.trim(a)
    if a == "" then _L.say("Zoom entity: " .. (_L.cfg.ZoomEntity ~= "" and _L.cfg.ZoomEntity or "(none, run /zoomprobe first)")); return end
    if type(Entities) ~= "table" or not _L.ZM.scaleOf(a) then _L.say("No scalable entity named '" .. a .. "'. Use /zoomprobe to find names."); return end
    _L.Config.set("ZoomEntity", a); _L.say("Zoom entity set to " .. a .. ".")
end)
_L.registerCommand("zoom", "/zoom <0.01-10 | reset>", "Scale the chosen entity and report whether the camera really changed. Experimental.", function(a)
    a = _L.trim(a):lower()
    local name = _L.cfg.ZoomEntity
    if type(Entities) ~= "table" then _L.say("Entities API is not available here."); return end
    if name == "" then _L.say("Pick an entity first: /zoomprobe, then /zoomentity <name>."); return end
    local ox, oy = _L.ZM.scaleOf(name)
    if not ox then _L.say("Entity '" .. name .. "' was not found (the screen may have changed)."); return end
    local sx, sy
    if a == "reset" then
        local o = _L.ZM.orig[name]
        if not o then _L.say("Nothing to reset: " .. name .. " is unchanged."); return end
        sx, sy = o[1], o[2]; _L.ZM.orig[name] = nil
    else
        local s = tonumber(a)
        if not s or s ~= s or s < _L.ZM.MIN or s > _L.ZM.MAX then _L.say(("Use a number from %s to %s, or 'reset'."):format(_L.ZM.MIN, _L.ZM.MAX)); return end
        _L.ZM.orig[name] = _L.ZM.orig[name] or { ox, oy }
        sx, sy = s, s
    end
    local cb = _L.ZM.cam()
    if not Entities.Set(name, "scale2d", sx, sy) then _L.say("The game refused the change."); return end
    _L.queueJob(500, function()
        local ca = _L.ZM.cam()
        local ex = _L.ZM.scaleOf(name)
        _L.say(("%s scale %s -> %s. Camera scale %s -> %s."):format(name, _L.ZM.fmt(ox), _L.ZM.fmt(ex), _L.ZM.fmt(cb), _L.ZM.fmt(ca)))
        if cb and ca and math.abs(ca - cb) < 1e-6 and a ~= "reset" then
            _L.say("The camera scale did NOT change, so this entity does not control zoom. Try another from /zoomprobe.")
        end
    end)
end)
_L.SPD = { mult = 1, orig = nil, base = nil, target = nil, lastTick = 0, MAX = 10000 }
function _L.SPD.state()
    local ok, st = pcall(Client.GetLocalState)
    if ok and type(st) == "table" and tonumber(st.acceleration) then return st end
end
function _L.SPD.apply()
    local st = _L.SPD.state()
    if not st then return false end
    local cur = tonumber(st.acceleration)
    if _L.SPD.target and math.abs(cur - _L.SPD.target) < 1e-6 then cur = _L.SPD.base end
    if not _L.SPD.orig then _L.SPD.orig = cur end
    _L.SPD.base = cur
    _L.SPD.target = (_L.SPD.mult == 1) and cur or math.min(_L.SPD.MAX, cur * _L.SPD.mult)
    local ok, queued = pcall(Client.SetLocalState, { acceleration = _L.SPD.target })
    return ok and queued == true
end
function _L.SPD.tick()
    if _L.SPD.mult == 1 or Script.GetTime() - _L.SPD.lastTick < 1000 then return end
    _L.SPD.lastTick = Script.GetTime()
    local st = _L.SPD.state()
    if st and _L.SPD.target and math.abs(tonumber(st.acceleration) - _L.SPD.target) > 1e-6 then _L.SPD.apply() end
end
function _L.SPD.restore()
    if _L.SPD.orig then pcall(Client.SetLocalState, { acceleration = _L.SPD.orig }) end
    _L.SPD.mult, _L.SPD.target = 1, nil
end
_L.registerCommand("speed", "/speed [1-10|off]", "Move faster (multiplies your acceleration). /speed alone toggles x2.", function(a)
    a = _L.trim(a):lower()
    local m
    if a == "" then m = (_L.SPD.mult > 1) and 1 or 2
    elseif a == "off" or a == "reset" then m = 1
    else m = tonumber(a) end
    if not m or m ~= m or m < 1 or m > 10 then _L.say("`4Use /speed 1 to 10, or /speed off."); return end
    local before = _L.SPD.state()
    if not before then _L.say("`4Cannot read your movement state (no avatar yet)."); return end
    _L.SPD.mult = m
    if not _L.SPD.apply() then _L.say("`4The game did not accept the speed change."); _L.SPD.mult = 1; return end
    _L.queueJob(600, function()
        local st = _L.SPD.state()
        local was, now = tonumber(before.acceleration), st and tonumber(st.acceleration)
        if m == 1 then _L.notify("Speed back to normal")
        elseif now and math.abs(now - _L.SPD.target) < 1e-6 then _L.notify(("Speed x%s (acceleration %s -> %s)"):format(m, was, now))
        else _L.SPD.mult, _L.SPD.target = 1, nil; _L.say("`4The game ignored the speed change (acceleration is still " .. tostring(now) .. "). Speed left at normal.") end
    end)
end)
_L.registerCommand("posautopull", "/posautopull", "Set the first free Auto Pull slot to your tile.", function()
    local x, y = _L.tilePosAny()
    if not x then _L.notify("`4You are not in a world."); return end
    for i = 1, 5 do
        if _L.cfg["Pull" .. i .. "X"] == 0 then
            _L.Config.set("Pull" .. i .. "X", x); _L.Config.set("Pull" .. i .. "Y", y)
            _L.notify(string.format("Auto Pull slot %d set to (%d, %d)", i, x, y)); return
        end
    end
    _L.notify("`4All 5 Auto Pull slots are in use.") end)
_L.registerCommand("clearposautopull", "/clearposautopull", "Clear all Auto Pull slots.", function()
    for i = 1, 5 do _L.Config.set("Pull" .. i .. "X", 0); _L.Config.set("Pull" .. i .. "Y", 0) end
    _L.notify("Auto Pull slots cleared.") end)
_L.registerCommand("skin", "/skin <preset|r g b>", "Change skin color.", function(args)
    local name = _L.trim(args):lower()
    for _, p in ipairs(_L.SKIN_PRESETS) do
        if p[1]:lower() == name then _L.setSkin(p[2], p[3], p[4]); return end
    end
    local r, g, b = args:match("(%d+)%s+(%d+)%s+(%d+)")
    if r then _L.setSkin(math.min(255, tonumber(r)), math.min(255, tonumber(g)), math.min(255, tonumber(b)))
    else _L.say("`4Usage: /skin black|white|red|... or /skin <r> <g> <b>") end end)
_L.registerCommand("casino", "/casino <reme|qeme|leme|lemes|ceme|lewa|all|off>", "Select the casino spin reader mode.", function(a)
    local map = { off = 0, reme = 1, qeme = 2, leme = 3, lemes = 4, ceme = 5, lewa = 6, all = 7 }
    local m = map[_L.trim(a):lower()]
    if m == nil then _L.say("`4Usage: /casino reme|qeme|leme|lemes|ceme|lewa|all|off"); return end
    _L.Config.set("CasinoMode", m); _L.notify(m == 0 and "Disabled Casino Mode" or ("Enabled " .. _L.CASINO_MODES[m + 1] .. " Mode")) end)
for key, mode in pairs({ reme = 1, qeme = 2, leme = 3, lemes = 4, ceme = 5, lewa = 6 }) do
    _L.registerCommand(key, "/" .. key, "Toggle the " .. _L.CASINO_MODES[mode + 1] .. " spin reader.", function()
        _L.Config.set("CasinoMode", _L.cfg.CasinoMode == mode and 0 or mode)
        _L.notify(_L.cfg.CasinoMode == 0 and "Disabled Casino Mode" or ("Enabled " .. _L.CASINO_MODES[_L.cfg.CasinoMode + 1] .. " Mode")) end)
end
_L.LOGS_PAGES = { collected = "logs_col", drops = "logs_drop", recent = "logs_recent", world = "logs_world", worlds = "logs_worlds", system = "logs_sys" }
_L.registerCommand("logs", "/logs [collected|drops|recent|world|worlds|system|clear|console]", "Open the Logs menu: drops and collection ledger, recent events, worlds and system logs.", function(a)
    a = _L.trim(a or ""):lower()
    local mode, arg = a:match("^(%S+)%s*(.*)$")
    mode = mode or ""
    if mode == "drop" or mode == "dropped" then mode = "drops" end
    if mode == "collect" then mode = "collected" end
    if mode == "sys" then mode = "system" end
    if mode == "clear" or mode == "reset" then _L.ledgerReset(); _L.notify("Ledger cleared"); return end
    if mode == "console" then
        local m2, a2 = arg:match("^(%S+)%s*(.*)$")
        for _, line in ipairs(_L.ledgerLines(m2 or "", a2)) do _L.say(line) end
        return
    end
    if mode == "" then _L.MENU.page("logs"); return end
    if _L.LOGS_PAGES[mode] then _L.MENU.page(_L.LOGS_PAGES[mode]); return end
    _L.say("`4Usage: /logs [collected|drops|recent|world|worlds|system|clear|console]") end)
_L.registerCommand("sspin", "/sspin", "Toggle the short spin display (compact line) instead of the long spin.", function()
    _L.Config.set("CasinoLong", not _L.cfg.CasinoLong)
    if _L.cfg.CasinoMode == 0 then _L.Config.set("CasinoMode", 7) end
    _L.notify(_L.cfg.CasinoLong and "Long spin ON" or "Short spin ON (/sspin to go back)") end)
_L.registerCommand("lewam", "/lewam <5|6|7>", "Set the Lewa multiplier (x5, x6 or x7). No argument cycles.", function(a)
    local n = tonumber(_L.trim(a or ""))
    if not n then n = _L.cfg.CasinoLewaMulti >= 7 and 5 or _L.cfg.CasinoLewaMulti + 1 end
    if n < 5 or n > 7 then _L.say("`4Usage: /lewam 5|6|7"); return end
    _L.Config.set("CasinoLewaMulti", n); _L.notify("Lewa multiplier x" .. n) end)
_L.registerCommand("cstats", "/cstats", "Show spin counters and the last 10 spin numbers.", function()
    _L.say(_L.casinoStats()); _L.say(_L.casinoLast()) end)
_L.registerCommand("cclear", "/cclear", "Reset the spin counters and spin log.", function()
    _L.S.casino = { total = 0, real = 0, fake = 0, last = {}, zero = 0, nine = 0 }
    _L.LOGS.Casino = {}; _L.notify("Casino stats cleared") end)
_L.registerCommand("cecho", "/cecho", "Toggle echoing every read spin to the console.", function()
    _L.Config.set("CasinoEcho", not _L.cfg.CasinoEcho); _L.notify(_L.cfg.CasinoEcho and "Casino echo ON" or "Casino echo OFF") end)
_L.registerCommand("slogs", "/slogs", "Show the casino/spin log in the console.", function()
    for i, e in ipairs(_L.LOGS.Casino) do if i > 10 then break end _L.say(e.msg) end end)
_L.registerCommand("spam", "/spam", "Toggle Auto-Spam.", function() _L.setSpam(not _L.cfg.SpamEnabled) end)
_L.registerCommand("chatgap", "/chatgap [ms]", "Show or set the delay between announcements (400-4000 ms). It also slows itself down if the server says Spam detected.", function(a)
    local n = tonumber(_L.trim(a))
    if n then
        n = math.max(_L.OUT.minGap, math.min(_L.OUT.maxGap, math.floor(n)))
        _L.OUT.gap, _L.OUT.baseGap = n, n
    end
    _L.say("Announcement delay: `2" .. _L.OUT.gap .. " ms`w  queued: `2" .. #_L.OUT.q .. "`w  spam warnings: `2" .. _L.OUT.spamHits)
end)
_L.registerCommand("addspam", "/addspam <text>", "Add an Auto-Spam message.", function(a)
    a = _L.trim((a:gsub("|", " ")))
    if a == "" then _L.say("`4Usage: /addspam <text>"); return end
    local l = _L.spamList(); l[#l + 1] = a; _L.setSpamList(l); _L.notify("Spam message #" .. #l .. " added.") end)
_L.registerCommand("removespam", "/removespam", "Remove the last Auto-Spam message.", function()
    local l = _L.spamList(); table.remove(l); _L.setSpamList(l); _L.notify("Last spam message removed.") end)
_L.registerCommand("spamtext", "/spamtext <#> <text>", "Edit an Auto-Spam message.", function(a)
    local n, t = a:match("^(%d+)%s+(.+)$")
    local l = _L.spamList(); n = tonumber(n)
    if not n or not l[n] then _L.say("`4Usage: /spamtext <#> <text>"); return end
    l[n] = _L.trim((t:gsub("|", " "))); _L.setSpamList(l); _L.notify("Spam message #" .. n .. " updated.") end)
_L.registerCommand("sbui", "/sbui", "Open Auto SB.", function() SHIFTSB.open() end)
_L.registerCommand("sbstart", "/sbstart", "Start Super Broadcast.", function() SHIFTSB.start() end)
_L.registerCommand("sbcopy", "/sbcopy", "Toggle copying a wrenched sign into the SB message.", function() SHIFTSB.copy() end)
_L.registerCommand("sbstop", "/sbstop", "Stop Super Broadcast.", function() SHIFTSB.stop(true) end)
_L.registerCommand("sbreset", "/sbreset", "Reset the SB counter.", function() SHIFTSB.reset() end)
_L.registerCommand("sdbstart", "/sdbstart [reset]", "Start Super Duper Broadcast.", function(a) _L.startSDB(_L.trim(a) == "reset") end)
_L.registerCommand("sdbstop", "/sdbstop", "Stop Super Duper Broadcast.", _L.stopSDB)
_L.registerCommand("sdbreset", "/sdbreset", "Reset the SDB counter.", _L.resetSDB)
_L.registerCommand("antidc", "/antidc", "Toggle anti-disconnect (keeps you from idling out).", function()
    _L.Config.set("AntiDC", not _L.cfg.AntiDC); _L.notify("Anti-DC: " .. (_L.cfg.AntiDC and "`2ON" or "`4OFF")) end)
_L.registerCommand("afk", "/afk", "Toggle AFK status.", function() _L.setAfk(_L.S.afkSince == 0) end)
_L.registerCommand("shiftunload", "/shiftunload", "Stop all Shift Proxy features and remove its hooks.", function()
    _L.S.unloaded = true end)

_L.MENU.cur, _L.MENU.query = nil, ""
_L.MENU.BANNER = "interface/large/ShiftProxyBanner.rttex"
_L.MENU.LOGO   = "interface/large/ShiftProxyLogo.rttex"
_L.MENU.assets = { banner = false, logo = false }
_L.MENU.pages = {}
_L.MENU.later = _L.queueJob

function _L.MENU.run(cmd, arg)
    local fn = _L.commands[cmd]
    if not fn then _L.say("`4Unknown command /" .. tostring(cmd) .. ". Type /shifthelp for the list."); return end
    local ok, e = pcall(fn, arg or "")
    if not ok then _L.addLog("Errors", "Menu /" .. cmd .. ": " .. tostring(e)); _L.say("`4/" .. tostring(cmd) .. " failed, see the Logs page.") end
end

do
    local function safe(s) return (tostring(s == nil and "" or s):gsub("[|\r\n]", " ")) end
    local function txt(v) if type(v) == "function" then local ok, r = pcall(v); return ok and r or "?" end return v end
    local function onoff(v) return v and "`2ON" or "`4OFF" end
    local function getPlayers() local ok, l = pcall(Client.GetPlayers); return (ok and type(l) == "table") and #l or 0 end

    local function T(label, get, set) return { kind = "toggle", label = label, get = get, set = set } end
    local function Tc(label, cmd, get) return T(label, get, function() _L.MENU.run(cmd) end) end
    local function Tcfg(label, key) return T(label, function() return _L.cfg[key] end, function(v) _L.Config.set(key, v); _L.say((v and "Enabled " or "Disabled ") .. label) end) end
    local function B(label, fn, icon, close) return { kind = "button", label = label, fn = fn, icon = icon, close = close } end
    local function Bc(label, cmd, icon, amt, close) return B(label, function(f) _L.MENU.run(cmd, amt and (f.amt or "") or "") end, icon, close) end
    local function P(label, id, icon) return { kind = "page", label = label, id = id, icon = icon } end
    local function X(text, small) return { kind = "text", text = text, small = small } end
    local function H(text) return { kind = "header", text = text } end
    local function I(id, label, get, apply, maxlen) return { kind = "input", id = id, label = label, get = get, apply = apply, maxlen = maxlen or 24 } end
    local function Ix(id, label, default, maxlen) return { kind = "input", id = id, label = label, get = function() return txt(default or "") end, maxlen = maxlen or 24 } end
    local function C(label, get, cycle, icon)
        return B(function() return "`w" .. label .. ": `c" .. tostring(get()) end, cycle, icon)
    end
    local function numI(id, label, get, set, lo, hi)
        return I(id, label, get, function(v)
            local n = tonumber(v)
            if n then set(math.max(lo, math.min(hi, math.floor(n)))) else _L.say("`4" .. label .. ": enter a number.") end
        end, 9)
    end
    local function cfgNum(id, label, key) return numI(id, label, function() return _L.cfg[key] end, function(n) _L.Config.set(key, n) end, _L.SCHEMA[key][2] or 0, _L.SCHEMA[key][3] or 2147483647) end
    local function cfgText(id, label, key, maxlen) return I(id, label, function() return _L.cfg[key] end, function(v) _L.Config.set(key, v); _L.say(label .. " saved.") end, maxlen or 60) end

    local function def(id, title, icon, parent, items) _L.MENU.pages[id] = { id = id, title = title, icon = icon, parent = parent, items = items } end

    local function worldLine()
        local ok, w = pcall(GetWorld)
        local name, size = "none", ""
        if ok and type(w) == "table" and w.name and w.name ~= "" then name, size = tostring(w.name), " `8(" .. (w.width or 0) .. "x" .. (w.height or 0) .. ")" end
        local x, y = _L.tilePosAny()
        return "`9World`0: `c" .. safe(name) .. size .. "   `9Tile`0: `c" .. tostring(x or "-") .. "," .. tostring(y or "-") .. "   `9Players`0: `c" .. getPlayers()
    end
    local function activeList()
        local a = {}
        local function add(c, name) if c then a[#a + 1] = name end end
        add(_L.cfg.AutoPull, "Auto Pull"); add(PF, "Tap Path"); add(PFX.job, "Pathfinding")
        add(_L.SPD.mult > 1, "Speed x" .. _L.SPD.mult); add(SHIFTX.zoom, "Mod Zoom")
        add(_L.S.afkSince ~= 0, "AFK"); add(_L.cfg.AntiDC, "Anti-DC"); add(_L.S.fish.enabled, "Auto Fish")
        add(_L.S.btk and _L.S.btk.auto.on, "Auto Host"); add(_L.cfg.SpamEnabled, "Auto Spam")
        add(_L.S.sdb.running, "SDB"); add(SHIFTX.surg.on, "Surgery"); add(_L.S.mag.running, "Mag Scan")
        add(_L.cfg.WrenchMode ~= 0, "Wrench " .. (_L.WRENCH_LABELS[_L.cfg.WrenchMode + 1] or ""))
        add(_L.cfg.CasinoMode ~= 0, "Casino " .. (_L.CASINO_MODES[_L.cfg.CasinoMode + 1] or ""))
        add(_L.cfg.TeleMode ~= 0, "Telephone"); add(_L.cfg.BodyWrench, "Body Wrench"); add(_L.cfg.DonateMode, "Donate Mode")
        add(_L.cfg.FastDrop, "Fast Drop"); add(_L.cfg.FastTrash, "Fast Trash"); add(_L.cfg.GhostFly, "Ghost Fly")
        add(_L.cfg.MessageFilter, "Spam Filter"); add(_L.S.smodal, "Balance Viewer"); add(_L.S.showXY, "XY")
        return a
    end
    _L.MENU.activeList = activeList

    local function quick(label, get, toggle, icon)
        return B(function() return "`w" .. label .. ": " .. onoff(get()) end, toggle, icon)
    end
    local function nav(label, id, icon) return P(label, id, icon) end

    def("main", "Proxy Menu", 5770, nil, function()
        local act = activeList()
        local list = #act > 0 and table.concat(act, ", ") or "nothing"
        if #list > 150 then list = list:sub(1, 147) .. "..." end
        return {
            X(worldLine),
            X(function() return "`9Uptime`0: `c" .. _L.fmtDuration(Script.GetTime() - _L.S.startedAt) .. "   `9Access`0: `2" .. safe(_L.S.authStatus) end),
            X(function() return "`9Wallet`0: `w" .. safe(_L.balanceSummary()) end),
            X("`9Active (" .. #act .. ")`0: `2" .. safe(list), true),
            H("QUICK TOGGLES"),
            quick("Tap Path", function() return PF end, function() _L.MENU.run("pf") end, 18),
            quick("Speed x2", function() return _L.SPD.mult > 1 end, function() _L.MENU.run("speed") end, 7068),
            quick("Auto Pull", function() return _L.cfg.AutoPull end, function() _L.Config.set("AutoPull", not _L.cfg.AutoPull) end, 32),
            quick("AFK", function() return _L.S.afkSince ~= 0 end, function() _L.setAfk(_L.S.afkSince == 0) end, 1436),
            quick("Anti-DC", function() return _L.cfg.AntiDC end, function() _L.Config.set("AntiDC", not _L.cfg.AntiDC) end, 5770),
            quick("Fast Display", function() return _L.cfg.FastDisp end, function() _L.Config.set("FastDisp", not _L.cfg.FastDisp) end, 242),
            quick("Auto Fish", function() return _L.S.fish.enabled end, function() _L.MENU.run("autofish") end, 2480),
            H("MODULES"),
            nav("General", "general", 4758), nav("Movement", "move", 18), nav("Wrench", "wrench", 32),
            nav("Telephone", "telephone", 3898), nav("Auto Pull", "autopull", 1452), nav("Casino", "casino", 758),
            nav("Spam & SB", "spam", 2480), nav("AFK & Anti-DC", "afk", 1436), nav("BTK / BJ Host", "btk", 340),
            nav("Locks & Bank", "locks", 7188), nav("Donate & Trade", "donate", 1796), nav("Automation", "auto", 7068),
            nav("Calc & Items", "tools", 112), nav("Chat & Skin", "chat", 11550),
            nav("Logs", "logs", 6128), nav("Commands", "commands", 6128), nav("Settings", "settings", 5770), nav("About", "about", 242),
            H("SHORTCUTS"),
            B("Stop everything", function() SHIFTX.stopAll() end, 112),
            Bc("Show my balance", "modal", 242),
            Bc("Open ImGui panel", "imgui", 1164),
        }
    end)

    def("general", "General", 4758, "main", function()
        local l = {
            H("MOVEMENT & VIEW"),
            Tc("Faster movement (x2)", "speed", function() return _L.SPD.mult > 1 end),
            Tc("Mod Zoom (re-enter world)", "modzoom", function() return SHIFTX.zoom end),
            Tc("Live XY readout", "xy", function() return _L.S.showXY end),
        }
        for _, t in ipairs(_L.GENERAL) do
            local tt = t
            l[#l + 1] = T(tt.label, function() return _L.cfg[tt.key] end, function(v) _L.setToggle(tt.key, v) end)
        end
        local more = {
            H("DISPLAY BOXES & GEMS"),
            Tcfg("Click a Display Box to take its item", "FastDisp"),
            T("Hop next to far Display Boxes", function() return DSP.hop end, function(v) DSP.hop = v end),
            Tc("Announce gems when you punch a tile", "gemcount", function() return SHIFTX.gemCount end),
            Tcfg("Gem numbers on tiles", "GemTileOverlay"),
            H("DROPS"),
            Tcfg("Fast drop (no confirmation)", "FastDrop"),
            Tcfg("Fast trash (no confirmation)", "FastTrash"),
            H("WALLET"),
            Tc("Wrench a player to see their balance", "smodal", function() return _L.S.smodal end),
            Bc("Show my balance", "modal", 242),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        return l
    end)

    def("move", "Movement", 18, "main", function()
        local l = {
            H("FLYPATH"),
            X(function() return "`9State`0: `c" .. safe(PFX.statusText()) end),
            T("Tap a far tile to travel there", function() return PF end, function(v) if v ~= PF then _L.MENU.run("pf") end end),
            T("Require a double tap", function() return PFX.doubleTap end, function(v) PFX.doubleTap = v end),
            numI("fly", "Fly speed (px/s, 80-1200)", function() return PFX.flySpeed end, function(n) PFX.flySpeed = n end, 80, 1200),
            B("Stop moving", function() PFX.stop(false) end, 18),
            H("GO TO"),
            Ix("gx", "`wX", "", 4), Ix("gy", "`wY", "", 4),
            B("Fly to X, Y", function(f)
                local x, y = tonumber(f.gx), tonumber(f.gy)
                if x and y then PFX.go(x, y, true) else _L.say("`4Enter X and Y first.") end
            end, 18),
            Ix("gp", "`wPlayer name", "", 20),
            B("Fly to player", function(f) PFX.goNamed(f.gp or "") end, 18),
            H("WAYPOINTS (this world)"),
            Ix("wn", "`wName for a new waypoint", "", 16),
            B("Save my tile as waypoint", function(f) local _, m = PFX.wpSet(f.wn or ""); _L.say(m) end, 242),
        }
        local list = PFX.wpList()
        if #list == 0 then l[#l + 1] = X("`8No waypoints saved in this world yet.", true) end
        for _, w in ipairs(list) do
            local ww = w
            l[#l + 1] = B("`wGo: `c" .. ww.name .. " `8(" .. ww.x .. "," .. ww.y .. ")", function() PFX.go(ww.x, ww.y, true) end)
        end
        if #list > 0 then
            l[#l + 1] = Ix("wd", "`wWaypoint to delete", "", 16)
            l[#l + 1] = B("Delete waypoint", function(f) _L.say(PFX.wpDel(f.wd or "") and "Waypoint removed." or "No such waypoint.") end)
        end
        l[#l + 1] = H("SPEED")
        for _, m in ipairs({ 1, 2, 3, 5, 8 }) do
            local mm = m
            l[#l + 1] = Bc(mm == 1 and "Normal speed" or ("Speed x" .. mm), "speed", nil, false)
            l[#l].fn = function() _L.MENU.run("speed", mm == 1 and "off" or tostring(mm)) end
        end
        return l
    end)

    def("wrench", "Wrench", 32, "main", function() return {
        H("WRENCH MODE (pick one)"),
        Tc("Wrench = Pull", "wrp", function() return _L.cfg.WrenchMode == 1 end),
        Tc("Wrench = Kick", "wrk", function() return _L.cfg.WrenchMode == 2 end),
        Tc("Wrench = World Ban", "wrb", function() return _L.cfg.WrenchMode == 3 end),
        Tc("Wrench = Trade", "wrt", function() return _L.cfg.WrenchMode == 4 end),
        X(function() return "`9Trade target`0: `c" .. safe(_L.S.tradeTarget) end),
        H("OPTIONS"),
        Tc("Body Wrench (touch a player)", "bodywrench", function() return _L.cfg.BodyWrench end),
        Tc("Balance viewer", "smodal", function() return _L.S.smodal end),
        H("CHAT LINES (use {GrowID} for the name)"),
        cfgText("wpt", "`wPull line", "WrenchPullText"),
        cfgText("wkt", "`wKick line", "WrenchKickText"),
        cfgText("wbt", "`wBan line", "WrenchBanText"),
    } end)

    def("telephone", "Telephone", 3898, "main", function() return {
        X(function() return "`9Mode`0: `c" .. (_L.TELE_LABELS[_L.cfg.TeleMode + 1] or "Off") end),
        H("AUTO BUY (pick one)"),
        Tc("Buy Diamond Lock", "buydl", function() return _L.cfg.TeleMode == 1 end),
        Tc("Buy Blue Gem Lock", "buybgl", function() return _L.cfg.TeleMode == 2 end),
        Tc("Convert DL to BGL", "cvdl", function() return _L.cfg.TeleMode == 3 end),
        Tc("Buy Champagne", "buychamp", function() return _L.cfg.TeleMode == 4 end),
        Tc("Buy Champagne (Black Gems)", "buychampbg", function() return _L.cfg.TeleMode == 5 end),
        Tc("Buy Champagne (Bulk)", "buychampbulk", function() return _L.cfg.TeleMode == 6 end),
        H("CONVERSION"),
        Tc("Auto CV all locks", "autocv", function() return _L.cfg.AutoCVLocks end),
        Bc("Convert locks now", "cv", 7188),
        Bc("Find nearby Telephone", "telefind", 3898),
    } end)

    def("autopull", "Auto Pull", 1452, "main", function()
        local l = {
            X(function() return "`9Minimum balance`0: `c" .. _L.AP.fmtMin() .. "   `9Blacklisted`0: `c" .. _L.AP.count() end),
            Tcfg("Auto Pull", "AutoPull"),
            Tcfg("Pull if the balance can't be read", "PullUnknown"),
            H("PULL TILES"),
        }
        for i = 1, 5 do
            local x, y = _L.cfg["Pull" .. i .. "X"], _L.cfg["Pull" .. i .. "Y"]
            l[#l + 1] = X("`wSlot " .. i .. "`0: " .. (x > 0 and ("`c(" .. x .. ", " .. y .. ")") or "`8free"), true)
        end
        local more = {
            Bc("Pull tile = where I stand", "posautopull", 1452),
            Bc("Clear all pull tiles", "clearposautopull", 1452),
            H("FILTERS"),
            Ix("amt", "`wValue or name", "", 24),
            Bc("Set minimum balance (50dl, 2bgl, off)", "pullmin", 1796, true),
            Bc("Blacklist: add a name or user ID", "apbladd", 32, true),
            Bc("Blacklist: remove a name or user ID", "apblremove", 32, true),
            Bc("Show the blacklist", "apbllist", 32),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        return l
    end)

    def("casino", "Casino", 758, "main", function()
        local l = {
            X(function() return "`9Reader`0: `c" .. (_L.CASINO_MODES[_L.cfg.CasinoMode + 1] or "Off") .. "   `9Display`0: `c" .. (_L.cfg.CasinoLong and "Long spin" or "Short spin") end),
            X(function() return _L.casinoStats() end, true),
            X(function() return _L.casinoLast() end, true),
            H("DISPLAY"),
            T("Long spin (Reme, Leme, Qeme, Lewa, Ceme)", function() return _L.cfg.CasinoLong end, function(v) _L.Config.set("CasinoLong", v) end),
            C("Short spin layout", function() return _L.cfg.CasinoFormat == 1 and "value then spin" or "spin then value" end, function() _L.Config.set("CasinoFormat", _L.cfg.CasinoFormat % 2 + 1) end),
            Tcfg("Echo spins to console", "CasinoEcho"),
            H("LEWA MULTIPLIER"),
            C("Lewa multiplier", function() return "x" .. _L.cfg.CasinoLewaMulti end, function() _L.MENU.run("lewam") end),
            B("`wLewa x5", function() _L.MENU.run("lewam", "5") end),
            B("`wLewa x6", function() _L.MENU.run("lewam", "6") end),
            B("`wLewa x7", function() _L.MENU.run("lewam", "7") end),
            H("SPIN READER"),
            T("All readers at once (default)", function() return _L.cfg.CasinoMode == 7 end, function(v) _L.Config.set("CasinoMode", v and 7 or 0) end),
            Tc("Only Reme", "reme", function() return _L.cfg.CasinoMode == 1 end),
            Tc("Only Qeme", "qeme", function() return _L.cfg.CasinoMode == 2 end),
            Tc("Only Leme", "leme", function() return _L.cfg.CasinoMode == 3 end),
            Tc("Only Leme S", "lemes", function() return _L.cfg.CasinoMode == 4 end),
            Tc("Only Ceme", "ceme", function() return _L.cfg.CasinoMode == 5 end),
            Tc("Only Lewa", "lewa", function() return _L.cfg.CasinoMode == 6 end),
            B("`wClear stats", function() _L.MENU.run("cclear") end),
            H("LATEST SPINS"),
        }
        for i = 1, 6 do
            local e = _L.LOGS.Casino[i]
            if e then l[#l + 1] = X("`8" .. e.at .. " `w" .. safe(e.msg):sub(1, 70), true) end
        end
        if not _L.LOGS.Casino[1] then l[#l + 1] = X("`8No spins recorded yet.", true) end
        return l
    end)

    def("spam", "Spam & Broadcast", 2480, "main", function()
        local l = {
            H("AUTO-SPAM"),
            T("Auto-Spam", function() return _L.cfg.SpamEnabled end, function(v) _L.setSpam(v) end),
            cfgNum("sin", "Interval (ms, 2000-600000)", "SpamInterval"),
        }
        local msgs = _L.spamList()
        for i, m in ipairs(msgs) do l[#l + 1] = X("`w" .. i .. "`0: `c" .. safe(m), true) end
        if #msgs == 0 then l[#l + 1] = X("`8No spam messages yet.", true) end
        local more = {
            Ix("amt", "`wNew message", "", 100),
            Bc("Add message", "addspam", 2480, true),
            Bc("Remove last message", "removespam", 2480),
            H("SUPER BROADCAST"),
            Ix("sbm", "`wSB message", "", 90),
            Ix("sba", "`wAmount of SBs", "20", 4),
            B("Start SB with the message above", function(f) SHIFTSB.begin(f.sbm or "", f.sba or "20") end, 2480),
            Bc("Open Auto SB panel", "sbui", 2480),
            Bc("Start (uses the panel's message)", "sbstart", 2480), Bc("Stop", "sbstop", 2480), Bc("Reset counter", "sbreset", 2480),
            Bc("Copy a wrenched sign into the message", "sbcopy", 2480),
            H("SUPER DUPER BROADCAST"),
            X(function() return "`9SDB`0: " .. (_L.S.sdb.running and "`2running" or "`4stopped") .. "   `9Sent`0: `c" .. _L.S.sdb.count .. "/" .. _L.cfg.SDBMax end, true),
            Bc("Start", "sdbstart", 2480), Bc("Start (reset count)", "sdbstart", 2480), Bc("Stop", "sdbstop", 2480), Bc("Reset counter", "sdbreset", 2480),
        }
        for _, it in ipairs(more) do l[#l + 1] = it end
        for _, it in ipairs(l) do if it.label == "Start (reset count)" then it.fn = function() _L.MENU.run("sdbstart", "reset") end end end
        return l
    end)

    def("afk", "AFK & Anti-DC", 1436, "main", function() return {
        H("AFK"),
        T("AFK mode", function() return _L.S.afkSince ~= 0 end, function(v) _L.setAfk(v) end),
        cfgText("am", "`wAFK message", "AfkMessage", 100),
        cfgText("ab", "`wBack message", "AfkBackMessage", 100),
        H("ANTI-DISCONNECT"),
        Tcfg("Anti-DC always on", "AntiDC"),
        Tcfg("Anti-DC while AFK", "AfkAntiDC"),
        C("Method", function() return _L.cfg.AntiDCMode == 2 and "walk a step" or "movement packet" end, function() _L.Config.set("AntiDCMode", _L.cfg.AntiDCMode % 2 + 1) end),
        cfgNum("adi", "Interval (seconds, 10-120)", "AntiDCInterval"),
    } end)

    def("btk", "BTK / BJ Host", 340, "main", function() return {
        X(function() return "`9" .. safe(_L.BK.bjStatusText()) .. "   `9Auto`0: " .. (_L.S.btk.auto.on and ("`2" .. safe(_L.S.btk.auto.phase)) or "`4OFF") end),
        H("HOSTING"),
        T("AUTO HOST (no pulling)", function() return _L.S.btk.auto.on and not _L.S.btk.auto.pull end, function() _L.MENU.run("btkauto") end),
        T("FULL AUTO HOST (pulls players)", function() return _L.S.btk.auto.on and _L.S.btk.auto.pull end, function() _L.MENU.run("btkautofull") end),
        Tcfg("Gem numbers on tiles", "GemTileOverlay"),
        Tcfg("Gem pop (chat/bubble)", "GemPop"),
        Bc("Switch BTK / BJ", "btk", 340), Bc("Take bets", "btkbet", 242),
        Bc("Chandeliers / Next", "btkchand", 340), Bc("BJ: GO (break)", "bjgo", 340), Bc("BJ: STOP (stand)", "bjstop", 340),
        Bc("Check gems", "btkgems", 112), Bc("Drop prize & reset", "btkdrop", 11550), Bc("Reset round", "btkreset", 32),
        Bc("Buy 250 Chands (SHOPY)", "buychand", 340),
        H("SETUP"),
        Bc("GUIDED SETUP (punch tiles)", "btksetup", 340), Bc("Setup: next / skip", "btknext", 340), Bc("Setup: cancel", "btkcancel", 340),
        Bc("Set host center", "btkcenter", 340), Bc("Set P1 pull spot", "btkspot1", 32), Bc("Set P2 pull spot", "btkspot2", 32),
        Bc("Add bet tile P1", "btkposbet1", 242), Bc("Add bet tile P2", "btkposbet2", 242),
        Bc("Add break tile P1", "btkposbreak1", 340), Bc("Add break tile P2", "btkposbreak2", 340),
        Bc("Add tax tile", "btkpostax", 1452),
        H("RULES"),
        cfgNum("tax", "Tax percent (0-50)", "BTKTaxPct"),
        cfgNum("tsh", "Tax drop share (0-100)", "BTKTaxShare"),
        cfgText("jw", "`wJoin word", "BTKJoinWord", 20),
        Bc("BTK command list", "btkhelp", 6128, false, true),
    } end)

    def("locks", "Locks & Bank", 7188, "main", function() return {
        X(function() return "`w" .. safe(_L.balanceSummary()) end),
        Tc("Auto CV all locks", "autocv", function() return _L.cfg.AutoCVLocks end),
        Ix("amt", "`wAmount", "", 9),
        H("DROP"),
        Bc("Drop World Locks", "dw", 242, true), Bc("Drop Diamond Locks", "dd", 1796, true),
        Bc("Drop Blue Gem Locks", "db", 7188, true), Bc("Drop Black Gem Locks", "dbl", 11550, true),
        Bc("Drop ALL locks", "daw", 7188),
        H("BANK"),
        Bc("Deposit BGL (amount or all)", "depo", 7188, true), Bc("Withdraw BGL (amount or all)", "with", 7188, true),
        H("CONVERT"),
        Bc("Convert locks now", "cv", 7188),
        Bc("Black GL -> Blue GL", "blue", 7188), Bc("Blue GL -> Black GL", "black", 11550),
    } end)

    def("donate", "Donate & Trade", 1796, "main", function() return {
        H("DONATION BOX"),
        Tc("Donate mode (wrench a box to set it)", "dmode", function() return _L.cfg.DonateMode end),
        X(function() return "`9Box`0: " .. ((_L.S.donateX or 0) > 0 and ("`c(" .. _L.S.donateX .. ", " .. _L.S.donateY .. ")") or "`8not set") end, true),
        Ix("amt", "`wAmount", "", 9),
        Bc("Donate World Locks", "pw", 242, true), Bc("Donate Diamond Locks", "pd", 1796, true),
        Bc("Donate Blue Gem Locks", "pb", 7188, true), Bc("Donate Black Gem Locks", "pbl", 11550, true),
        Bc("Donate ALL locks", "pall", 7188), Bc("Take everything out", "takeall", 7188),
        H("TRADE WINDOW"),
        X(function() return "`9Trade target`0: `c" .. safe(_L.S.tradeTarget) end, true),
        Bc("Add World Locks", "tw", 242, true), Bc("Add Diamond Locks", "td", 1796, true),
        Bc("Add Blue Gem Locks", "tb", 7188, true), Bc("Add Black Gem Locks", "tbl", 11550, true),
        Bc("Add ALL locks", "tall", 7188), Bc("Clear the trade", "tclear", 7188),
    } end)

    def("auto", "Automation", 7068, "main", function() return {
        H("AUTO FISH"),
        T("Auto Fish", function() return _L.S.fish.enabled end, function() _L.MENU.run("autofish") end),
        X(function() return "`9Casts`0: `c" .. _L.S.fish.cast .. "   `9Caught`0: `c" .. _L.S.fish.caught .. "   `9State`0: `c" .. _L.S.fish.state end, true),
        cfgNum("fb", "Bait item ID", "FishBait"),
        C("Cast direction", function() return _L.cfg.FishDir == 1 and "right" or "left" end, function() _L.Config.set("FishDir", _L.cfg.FishDir % 2 + 1) end),
        H("SURGERY"),
        T("Auto surgery (wrench the patient)", function() return SHIFTX.surg.on end, function() _L.MENU.run("surg") end),
        Ix("sn", "`wBatch size", "100", 5),
        B("Start a batch", function(f) _L.MENU.run("surg", tostring(tonumber(f.sn) or 100)) end, 7068),
        X(function() return "`9Done`0: `c" .. SHIFTX.surg.done .. "/" .. SHIFTX.surg.target end, true),
        H("MAGPLANTS"),
        B("Scan every Magplant", function() _L.startMagScan() end, 5638),
        X(function() return _L.S.mag.running and ("`9Scanning`0: `c" .. _L.S.mag.progress) or "`8Idle" end, true),
        X(function() return safe(_L.S.mag.report) end, true),
        H("OTHER"),
        Bc("Buy 250 Chandeliers (SHOPY)", "buychand", 340),
    } end)

    def("tools", "Calculator & Items", 112, "main", function()
        local l = {
            H("CALCULATOR"),
            Ix("calc", "`wExpression (+ - * / % and brackets)", "", 60),
            B("Calculate", function(f) _L.runCalc(f.calc or "") end, 112),
            X(function() return "`9Result`0: `2" .. safe(_L.S.calcResult) end),
        }
        for _, h in ipairs(_L.S.calcHistory) do l[#l + 1] = X("`8" .. safe(h), true) end
        l[#l + 1] = H("ITEM DATABASE")
        l[#l + 1] = Ix("itm", "`wItem name or ID", "", 40)
        l[#l + 1] = B("Search items", function(f) _L.searchItems(f.itm or "") end, 6128)
        for line in tostring(_L.S.itemResults):gmatch("[^\n]+") do l[#l + 1] = X("`w" .. safe(line), true) end
        return l
    end)

    def("chat", "Chat & Skin", 11550, "main", function()
        local l = {
            H("CHAT STYLE (applies to what you type)"),
            C("Text colour", function() return _L.COLOR_NAMES[_L.cfg.ColorIdx] end, function() _L.Config.set("ColorIdx", _L.cfg.ColorIdx % #_L.COLOR_NAMES + 1) end),
            X(function() return "`9Preview`0: " .. safe(_L.decorateChat("hello") or "hello") end, true),
            H("SKIN"),
        }
        for _, p in ipairs(_L.SKIN_PRESETS) do
            local pp = p
            l[#l + 1] = B("`wSkin: `c" .. pp[1], function() _L.setSkin(pp[2], pp[3], pp[4]) end)
        end
        return l
    end)

    local function ledgerItems(mode, arg)
        local l = {}
        for _, line in ipairs(_L.ledgerLines(mode, arg)) do l[#l + 1] = X(safe(line), true) end
        return l
    end
    local function logsPage(id, title, icon, mode, arg)
        def(id, title, icon, "logs", function()
            local l = { X(function() return _L.ledgerSummary() end, true) }
            for _, it in ipairs(ledgerItems(mode, arg)) do l[#l + 1] = it end
            l[#l + 1] = B("Clear ledger", function() _L.MENU.run("logs", "clear") end, 6128)
            return l
        end)
    end
    logsPage("logs_col", "Collected", 242, "collected", "40")
    logsPage("logs_drop", "Dropped", 1796, "drops", "40")
    logsPage("logs_recent", "Recent Events", 6128, "recent", "30")
    logsPage("logs_world", "This World", 1436, "world", "25")
    logsPage("logs_worlds", "Worlds", 1436, "worlds", "25")

    def("logs_sys", "System Logs", 6128, "logs", function()
        local l = {}
        local function add(title, cat, n, color)
            l[#l + 1] = H(title)
            local any = false
            for i = 1, n do
                local e = _L.LOGS[cat][i]
                if e then any = true; l[#l + 1] = X("`8" .. e.at .. " " .. color .. safe(e.msg):sub(1, 80) .. (e.count > 1 and (" `8x" .. e.count) or ""), true) end
            end
            if not any then l[#l + 1] = X("`8Nothing here.", true) end
        end
        add("GENERAL", "General", 8, "`w"); add("COMMANDS", "Commands", 6, "`c"); add("INVENTORY", "Inventory", 8, "`w")
        add("CASINO SPINS", "Casino", 6, "`w"); add("ERRORS", "Errors", 6, "`4")
        l[#l + 1] = B("Clear system logs", function() for k in pairs(_L.LOGS) do _L.LOGS[k] = {} end end, 6128)
        return l
    end)

    def("logs", "Logs", 6128, "main", function()
        local L = _L.LEDGER
        local l = {
            X(function() return _L.ledgerSummary() end),
            X(function()
                local parts = {}
                for _, label in ipairs(_L.COLLECT.LABELS) do
                    local n = 0
                    for item, c in pairs(_L.LEDGER.totals.Collected) do if item:find(label, 1, true) then n = n + c end end
                    if n > 0 then parts[#parts + 1] = n .. " " .. label end
                end
                return #parts > 0 and ("`9Locks collected`0: `c" .. table.concat(parts, ", ")) or "`8No locks collected yet."
            end, true),
            H("DROPS & COLLECTION"),
            P("Collected items", "logs_col", 242),
            P("Dropped items", "logs_drop", 1796),
            P("Recent events", "logs_recent", 6128),
            P("This world", "logs_world", 1436),
            P("All worlds", "logs_worlds", 1436),
            H("OTHER LOGS"),
            P("System logs (general, commands, errors, casino)", "logs_sys", 6128),
            H("MANAGE"),
            B("Clear ledger", function() _L.MENU.run("logs", "clear") end, 6128),
            B("Clear everything", function() for k in pairs(_L.LOGS) do _L.LOGS[k] = {} end; _L.ledgerReset() end, 6128),
            X("`8Typed: /logs collected, drops, recent, world, worlds, system, console", true),
        }
        return l
    end)

    def("commands", "Commands", 6128, "main", function()
        local q = _L.MENU.query:lower()
        local l = {
            X(function() return "`9" .. #_L.commandList .. " commands available" end),
            H("RUN OR SEARCH"),
            I("q", "`wSearch commands", function() return _L.MENU.query end, function(v) _L.MENU.query = v end, 24),
            Ix("run", "`wRun a command (e.g. /path 10 20)", "", 60),
            B("Run it", function(f) local c = _L.trim(f.run or ""); local nm, rest = c:match("^/?(%w+)%s*(.*)$"); if nm then _L.MENU.run(nm:lower(), _L.trim(rest)) else _L.say("`4Type a command first, for example /path 10 20.") end end, 6128),
            Bc("Full command list", "shifthelp", 6128, false, true),
            H(q == "" and "A FEW TO TRY" or ("MATCHING '" .. safe(_L.MENU.query) .. "'")),
        }
        local shown = 0
        for _, c in ipairs(_L.commandList) do
            local hit = q == "" and shown < 10 or (q ~= "" and (c.name:find(q, 1, true) or c.desc:lower():find(q, 1, true)))
            if hit and shown < 25 then
                shown = shown + 1
                l[#l + 1] = X("`b" .. safe(c.usage) .. " `w- " .. safe(c.desc), true)
            end
        end
        if shown == 0 then l[#l + 1] = X("`8Nothing matched.", true) end
        return l
    end)

    def("settings", "Settings", 5770, "main", function() return {
        H("PANEL"),
        T("ImGui panel visible", function() return _L.cfg.ShowWindow end, function() _L.MENU.run("imgui") end),
        T("Show panel on start", function() return _L.cfg.ShowWindow end, function(v) _L.Config.set("ShowWindow", v) end),
        H("FILTERS"),
        Tc("Hide spam messages", "hidespammer", function() return _L.cfg.MessageFilter end),
        cfgText("fk", "`wHide keywords (comma separated)", "FilterKeywords", 120),
        H("SESSION"),
        B("Reset every setting to default", function()
            _L.Config.reset()
            for _, t in ipairs(_L.GENERAL) do if t.apply then pcall(t.apply, false) end end
            _L.say("Settings reset.")
        end, 5770),
        B("Unload Shift Proxy", function() _L.S.unloaded = true end, 5770, true),
        X("`8Settings last for this run only: the CGT API has no file storage.", true),
    } end)

    def("about", "About", 242, "main", function() return {
        X("`4SHIFT `wPROXY `8v" .. _L.SHIFT.version),
        X("`9Edition`0: `c" .. _L.SHIFT.edition),
        X("`9API`0: `c" .. _L.SHIFT.api),
        X(function() return "`9Access`0: `2" .. safe(_L.S.authStatus) end),
        X(function() return "`9Uptime`0: `c" .. _L.fmtDuration(Script.GetTime() - _L.S.startedAt) end),
        X("`9Commands`0: `c" .. #_L.commandList),
        X(function() return "`9Menu banner`0: " .. (_L.MENU.assets.banner and "`2found" or "`8not installed") .. "   `9Logo`0: " .. (_L.MENU.assets.logo and "`2found" or "`8not installed") end),
        B("Re-check banner/logo files", function() _L.MENU.probe(); _L.say("Banner: " .. (_L.MENU.assets.banner and "`2found" or "`8not installed") .. "`w  Logo: " .. (_L.MENU.assets.logo and "`2found" or "`8not installed")) end),
        Bc("Discord", "discord", 242),
        X("`8Privacy: the only network request is the whitelist check.", true),
    } end)

    local function render(id)
        local pg = _L.MENU.pages[id]
        local ok, items = pcall(pg.items)
        if not ok then
            _L.addLog("Errors", "Menu page " .. id .. ": " .. tostring(items))
            items = { X("`4This page failed to load, see Logs.") }
        end
        local lines = { "set_default_color|`o" }
        local function L(s) lines[#lines + 1] = s end
        if id == "main" and _L.MENU.assets.banner then
            L("add_image_button|shift_banner|" .. _L.MENU.BANNER .. "|bannerlayout|||")
        else
            L("add_label_with_icon|big|`4Shift `w" .. pg.title .. "|left|" .. pg.icon .. "|")
        end
        L("add_smalltext|" .. (id == "main" and ("`8v" .. _L.SHIFT.version .. "  -  " .. _L.SHIFT.edition) or ("`8Menu  >  " .. pg.title)) .. "|")
        L("add_spacer|small|")
        local shown, n, inIcons = {}, 0, false
        local function endIcons() if inIcons then L("add_button_with_icon||END_LIST|noflags|0||"); inIcons = false end end
        for _, it in ipairs(items) do
            local k = it.kind
            local isIcon = (k == "button" or k == "page") and it.icon and id == "main"
            if not isIcon then endIcons() end
            if k == "toggle" then
                local okg, v = pcall(it.get)
                if okg and v ~= nil then
                    n = n + 1; it.key = "cb" .. n; shown[#shown + 1] = it
                    L("add_checkbox|" .. it.key .. "|`w" .. safe(txt(it.label)) .. "|" .. (v and "1" or "0") .. "|")
                end
            elseif k == "button" or k == "page" then
                n = n + 1
                it.key = (k == "page") and ("pg_" .. it.id) or ("bt" .. n)
                shown[#shown + 1] = it
                local label = safe(txt(it.label))
                if isIcon then
                    local on = type(it.label) == "function" and label:find("`2ON", 1, true)
                    L("add_button_with_icon|" .. it.key .. "|" .. label .. "|" .. (on and "staticYellowFrame" or "staticBlueFrame") .. "|" .. it.icon .. "||")
                    inIcons = true
                else
                    L("add_button|" .. it.key .. "|" .. (k == "page" and "`w" or "") .. label .. "|noflags|0|0|")
                end
            elseif k == "text" then
                for line in tostring(txt(it.text)):gmatch("[^\n]+") do
                    L((it.small and "add_smalltext|" or "add_textbox|") .. safe(line) .. (it.small and "|" or "|left|"))
                end
            elseif k == "header" then
                L("add_spacer|small|")
                L("add_textbox|`4=== `w" .. safe(it.text) .. " `4===|left|")
            elseif k == "input" then
                it.key = "in_" .. it.id; shown[#shown + 1] = it
                local okg, v = pcall(it.get)
                L("add_text_input|" .. it.key .. "|" .. (it.label:sub(1, 1) == "`" and it.label or ("`w" .. it.label)) .. "|" .. safe(okg and v or "") .. "|" .. it.maxlen .. "|")
            end
        end
        endIcons()
        L("add_spacer|small|")
        if pg.parent then
            L("add_button|pg_" .. pg.parent .. "|`wBack|noflags|0|0|")
            if pg.parent ~= "main" then L("add_button|pg_main|`wHome|noflags|0|0|") end
        end
        L("add_button|rf|`wRefresh|noflags|0|0|")
        L("add_quick_exit|")
        L("end_dialog|shift_" .. id .. "|Close|Apply|")
        _L.MENU.cur = { id = id, items = shown }
        return table.concat(lines, "\n")
    end

    function _L.MENU.display(text, tries)
        tries = tries or 0
        local ok, queued = pcall(Client.ShowDialog, text)
        if ok and queued ~= false then return true end
        if tries < 12 then _L.MENU.later(250, function() _L.MENU.display(text, tries + 1) end) end
        return false
    end

    function _L.MENU.page(id)
        if not _L.MENU.pages[id] then id = "main" end
        local ok, text = pcall(render, id)
        if not ok then _L.addLog("Errors", "Menu render: " .. tostring(text)); _L.say("`4Menu failed to open: " .. tostring(text)); return end
        _L.MENU.display(text)
    end

    local function guarded(label, fn, ...)
        local ok, e = pcall(fn, ...)
        if not ok then _L.addLog("Errors", "Menu '" .. safe(label) .. "': " .. tostring(e)) end
    end

    function _L.MENU.apply(cur, f, btn)
        for _, it in ipairs(cur.items) do
            if it.kind == "toggle" and f[it.key] ~= nil then
                local okg, have = pcall(it.get)
                if okg and (have and true or false) ~= (f[it.key] == "1") then guarded(txt(it.label), it.set, f[it.key] == "1") end
            elseif it.kind == "input" and it.apply and f[it.key] ~= nil then
                local okg, cv = pcall(it.get)
                local v = _L.trim(f[it.key])
                if v ~= _L.trim(tostring(okg and cv or "")) then guarded(it.label, it.apply, v) end
            end
        end
        local target = cur.id
        if btn:sub(1, 3) == "pg_" then
            target = btn:sub(4)
        elseif btn ~= "" and btn ~= "rf" and btn ~= "shift_banner" then
            local fields = setmetatable({}, { __index = function(_, k) return f["in_" .. k] or f[k] end })
            for _, it in ipairs(cur.items) do
                if it.key == btn and it.fn then
                    guarded(txt(it.label), it.fn, fields)
                    if it.close then target = nil end
                    break
                end
            end
        end
        if target and _L.S.unloaded then target = nil end
        if target then _L.MENU.later(250, function() _L.MENU.page(target) end) end
    end

    function _L.MENU.handle(text)
        text = tostring(text)
        local id = text:match("dialog_name|shift_([%w_]+)")
        if not id then return false end
        local f = {}
        for k, v in text:gmatch("([%w_]+)|([^\n|]*)") do f[k] = v end
        local cur = _L.MENU.cur
        if not cur or cur.id ~= id then
            local btn = f.buttonClicked or ""
            local target = btn:sub(1, 3) == "pg_" and btn:sub(4) or id
            if not _L.MENU.pages[target] then target = "main" end
            _L.MENU.later(0, function() _L.MENU.page(target) end)
            return true
        end
        _L.MENU.later(0, function() _L.MENU.apply(cur, f, f.buttonClicked or "") end)
        return true
    end

    function _L.MENU.probe()
        if type(Proton) ~= "table" or not Proton.Image then return end
        for key, path in pairs({ banner = _L.MENU.BANNER, logo = _L.MENU.LOGO }) do
            _L.MENU.assets[key] = false
            pcall(Proton.Remove, "sp_probe_" .. key)
            pcall(Proton.Image, "sp_probe_" .. key, { x = -100, y = -100, width = 8, height = 8, file = path, visible = false })
        end
    end
    function _L.MENU.onProton(id, op, success, err)
        local key = tostring(id):match("^sp_probe_(%a+)$")
        if not key or not tostring(op):find("create", 1, true) then return end
        _L.MENU.assets[key] = (tonumber(success) == 1 or success == true)
        pcall(Proton.Remove, id)
    end
end

_L.registerCommand("shiftassets", "/shiftassets", "Check whether the custom banner/logo .rttex files are installed.", function()
    _L.MENU.probe()
    _L.queueJob(800, function()
        _L.say("Banner (" .. _L.MENU.BANNER .. "): " .. (_L.MENU.assets.banner and "`2found" or "`4missing"))
        _L.say("Logo (" .. _L.MENU.LOGO .. "): " .. (_L.MENU.assets.logo and "`2found" or "`4missing"))
    end)
end)
_L.registerCommand("status", "/status", "Print where you are and which features are running.", function()
    local act = _L.MENU.activeList()
    _L.say(_L.stripColor((function() local ok, w = pcall(GetWorld); return ok and w and w.name or "none" end)()) .. "  tile " .. tostring(select(1, _L.tilePosAny()) or "-") .. "," .. tostring(select(2, _L.tilePosAny()) or "-"))
    _L.say("Running: " .. (#act > 0 and table.concat(act, ", ") or "nothing"))
end)

_L.WR = {
    DEDUPE   = 600,
    ITEM     = 32,
    REACH_SQ = 1280,
    seen     = { packet = {}, body = {} },
}

function _L.WR.seenRecently(source, netid)
    local t = _L.WR.seen[source][netid]
    return t ~= nil and (Script.GetTime() - t) < _L.WR.DEDUPE
end

function _L.WR.handle(netid, source)
    netid = tonumber(netid)
    if not netid then return false end
    local me = _L.localPlayer()
    local myId = me and tonumber(me.netid)
    if myId and netid == myId then return false end
    if _L.S.smodal then
        local function viewInv() _L.sendDialogReturn("dialog_name|popup\nnetID|" .. netid .. "|\nbuttonClicked|viewinv") end
        if _L.cfg.WrenchMode == 0 then viewInv(); _L.WR.seen[source][netid] = Script.GetTime(); return true end
        _L.queueJob(250, viewInv)
    end
    if _L.cfg.WrenchMode ~= 0 and _L.runWrench(netid) then
        _L.WR.seen[source][netid] = Script.GetTime()
        return true
    end
    return false
end

function _L.WR.wanted() return _L.cfg.WrenchMode ~= 0 or _L.S.smodal end

function _L.WR.selected()
    local ok, info = pcall(GetPlayerInfo)
    return ok and type(info) == "table" and type(info.backpack) == "table" and tonumber(info.backpack.selected) == _L.WR.ITEM
end

function _L.WR.target(x, y)
    if not x or not y then return nil end
    local me = _L.localPlayer()
    local myId = me and tonumber(me.netid)
    if not myId then return nil end
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return nil end
    local best, bestD
    for _, p in ipairs(list) do
        local id = type(p) == "table" and tonumber(p.netid) or nil
        local pp = type(p) == "table" and p.pos or nil
        local px, py = type(pp) == "table" and tonumber(pp.x), type(pp) == "table" and tonumber(pp.y)
        if id and px and py and id ~= myId then
            local d = (px - x) ^ 2 + (py - y) ^ 2
            if d <= _L.WR.REACH_SQ and (not bestD or d < bestD) then best, bestD = id, d end
        end
    end
    return best
end

function _L.WR.body(x, y)
    if not _L.cfg.BodyWrench or not _L.WR.wanted() or not _L.WR.selected() then return false end
    local netid = _L.WR.target(x, y)
    if not netid then return false end
    if _L.WR.seenRecently("body", netid) or _L.WR.seenRecently("packet", netid) then return true end
    return _L.WR.handle(netid, "body")
end

_L.WR.types = nil
_L.okT, _L.tTypes = pcall(function() return Input.GetTypes() end)
if _L.okT and type(_L.tTypes) == "table" then _L.WR.types = _L.tTypes end
function _L.WR.onInput(kind, sx, sy)
    if not _L.cfg.BodyWrench or not _L.WR.types or kind ~= _L.WR.types.PointerDown then return end
    sx, sy = tonumber(sx), tonumber(sy)
    if not sx or not sy or sx ~= sx or sy ~= sy or sx == math.huge or sy == math.huge then return end
    local ok, wx, wy = pcall(Client.ScreenToWorld, sx, sy)
    if not ok or not tonumber(wx) or not tonumber(wy) then return end
    _L.WR.body(tonumber(wx), tonumber(wy))
end

function _L.matchCommand(text)
    local name, args = tostring(text or ""):match("^/?(%w+)%s*(.*)$")
    if name then
        local key = name:lower()
        if _L.commands[key] then return key, _L.trim(args) end
    end
    return nil
end

function _L.runCommandLine(text)
    local key, args = _L.matchCommand(text)
    if key then
        local ok, err = pcall(_L.commands[key], args)
        _L.addLog("Commands", "/" .. key .. (ok and "" or (" failed: " .. tostring(err))))
        if not ok then _L.addLog("Errors", tostring(err)) end
        return true
    end
    return false
end

function _L.onSendPacket(kind, packet)
    SHIFTX.wrench(packet)
    if type(packet) ~= "string" then return false end

    local text = packet:match("^action|input\n|text|(.*)$")
    if text then
        _L.S.chatSeen = (_L.S.chatSeen or 0) + 1
        if text:sub(1, 1) == "/" then
            if _L.matchCommand(text) then
                _L.queueJob(0, function() _L.runCommandLine(text) end)
                return true
            end
            return false
        end
        local decorated = _L.decorateChat(text)
        if decorated then
            _L.queueJob(0, function() _L.sendChat(decorated, true) end)
            return true
        end
        return false
    end

    local netid = packet:match("^action|wrench\n|netid|(%d+)")
    if netid then
        if _L.WR.seenRecently("body", tonumber(netid)) then return true end
        if _L.WR.handle(netid, "packet") then return true end
    end

    if packet:find("dialog_name|drop", 1, true) then
        local id, count = packet:match("item_drop|(%d+)"), packet:match("item_count|(%d+)")
        if id and count then
            _L.queueJob(0, function()
                local ok, info = pcall(GetItemInfo, tonumber(id))
                local iname = (ok and info and info.name) or ("Item " .. id)
                _L.addLog("Inventory", "Dropped " .. count .. " " .. iname)
                _L.ledgerAdd("Dropped", iname, count)
            end)
        end
    end
    return false
end

SHIFTX = {
    zoom = false, zoomKey = "mstate", spawnSkip = 0, spawnSkipUntil = 0,
    surgLog = false, disp = nil, gemCount = true,
    DISPLAY = { [1422] = true, [2488] = true, [3794] = true },
    dispCache = {},
}

function SHIFTX.isDisplay(fg)
    fg = tonumber(fg) or 0
    if fg <= 0 then return false end
    if SHIFTX.DISPLAY[fg] then return true end
    local cached = SHIFTX.dispCache[fg]
    if cached ~= nil then return cached end
    local ok, info = pcall(GetItemInfo, fg)
    local isD = (ok and type(info) == "table" and type(info.name) == "string" and info.name:lower():find("display", 1, true) ~= nil)
    SHIFTX.dispCache[fg] = isD
    return isD
end

function SHIFTX.gems(x, y)
    if not SHIFTX.gemCount then return end
    local total = 0
    for _, o in ipairs(_L.objectsList()) do
        if o and o.pos then
            local ox, oy = _L.objTile(o)
            if o.id == 112 and ox == x and oy == y then total = total + (tonumber(o.amount) or 0) end
        end
    end
    if total == 0 then return end
    local key, now = x .. ":" .. y .. ":" .. total, Script.GetTime()
    if SHIFTX.gemKey == key and now - (SHIFTX.gemAt or 0) < 3000 then return end
    SHIFTX.gemKey, SHIFTX.gemAt = key, now
    _L.queueJob(0, function() _L.sendChat("`2" .. total .. " Gems") end)
end

DSP = { hop = false, gen = 0 }

function DSP.moveTo(px, py)
    pcall(SetLocalPos, px, py)
    local me = _L.localPlayer()
    SendPacketRaw(false, { type = 0, netid = me and me.netid or 0, x = px, y = py, px = -1, py = -1, state = 32, extrasize = 0 })
end

function DSP.back(b)
    if b and b.x and b.y then DSP.moveTo(b.x, b.y) end
end

function DSP.wrench(x, y, mode)
    local me = _L.localPlayer()
    if not me or not me.pos then return end
    local ax, ay = me.pos.x, me.pos.y
    if mode == 2 then ax, ay = x * 32, y * 32 end
    SendPacketRaw(false, { type = 3, value = 32, px = x, py = y, x = ax, y = ay, netid = me.netid or 0 })
end

function DSP.neighbour(x, y)
    local okw, w = pcall(GetWorld)
    if not okw or type(w) ~= "table" or not w.width then return nil end
    for _, off in ipairs({ { 0, -1 }, { -1, 0 }, { 1, 0 }, { 0, 1 } }) do
        local nx, ny = x + off[1], y + off[2]
        if nx >= 0 and ny >= 0 and nx < w.width and ny < w.height then
            local ok, t = pcall(GetTile, nx, ny)
            if ok and type(t) == "table" and ((tonumber(t.fg) or 0) == 0 or not t.collidable) then return nx, ny end
        end
    end
end

function SHIFTX.takeLocks(x, y)
    local n = 0
    for _, o in ipairs(_L.objectsList()) do
        if o and o.pos and _L.BK.VAL[o.id] then
            local ox, oy = _L.objTile(o)
            if ox == x and oy == y then
                SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
                n = n + (tonumber(o.amount) or 1)
            end
        end
    end
    return n
end

function SHIFTX.openDisplay(x, y)
    if not _L.cfg.FastDisp then return false end
    if not x or not y or x < 0 or y < 0 then return false end
    local me = _L.localPlayer()
    if not me or not me.pos then return false end
    local ok, t = pcall(GetTile, x, y)
    if not ok or type(t) ~= "table" or not SHIFTX.isDisplay(t.fg) then return false end
    local now = Script.GetTime()
    local d = SHIFTX.disp
    if d and d.x == x and d.y == y and now - d.at < 600 then return true end
    DSP.gen = DSP.gen + 1
    local gen = DSP.gen
    local origin = { x = me.pos.x, y = me.pos.y }
    SHIFTX.disp = { x = x, y = y, at = now, gen = gen }
    local function alive()
        local c = SHIFTX.disp
        return c ~= nil and c.gen == gen
    end
    local function stage(n)
        if not alive() then return end
        SHIFTX.disp.at = Script.GetTime()
        if n == 0 then
            SHIFTX.takeLocks(x, y)
            _L.queueJob(120, function() stage(1) end)
        elseif n == 1 then
            DSP.wrench(x, y, 1)
            _L.queueJob(350, function() stage(2) end)
        elseif n == 2 then
            DSP.wrench(x, y, 2)
            _L.queueJob(450, function() stage(3) end)
        elseif n == 3 and DSP.hop then
            local hx, hy = DSP.neighbour(x, y)
            if not hx then SHIFTX.disp = nil; return end
            SHIFTX.disp.back = origin
            DSP.moveTo(hx * 32, hy * 32)
            _L.queueJob(180, function() if alive() then DSP.wrench(x, y, 1) end end)
            _L.queueJob(700, function() stage(4) end)
        else
            local c = SHIFTX.disp
            if c and c.back then DSP.back(c.back) end
            SHIFTX.disp = nil
            local left = SHIFTX.takeLocks(x, y)
            if left == 0 then _L.addLog("General", "Display box did not answer at " .. x .. "," .. y) end
        end
    end
    _L.queueJob(0, function() stage(0) end)
    return true
end

function SHIFTX.punch(x, y)
    if not x or not y or x < 0 or y < 0 then return false end
    SHIFTX.gems(x, y)
    return SHIFTX.openDisplay(x, y)
end

function SHIFTX.collectDisplayDrop(tx, ty)
    for _, delay in ipairs({ 150, 400, 800 }) do
        _L.queueJob(delay, function()
            SHIFTX.takeLocks(tx, ty)
            for _, o in ipairs(_L.objectsList()) do
                if o and o.pos then
                    local ox, oy = _L.objTile(o)
                    if ox == tx and oy == ty then
                        SendPacketRaw(false, { type = 11, value = o.oid, x = o.pos.x, y = o.pos.y })
                    end
                end
            end
        end)
    end
end

function SHIFTX.dialog(d)
    if SHIFTX.surgLog then
        for line in d:gmatch("[^\n]+") do LogToConsole((line:gsub("`", "'"))) end
    end
    local at = SHIFTX.disp
    if not at or Script.GetTime() - at.at > 3000 then return false end
    local lowAll = _L.stripColor(d):lower()
    local name, cancelBtn, acceptBtn = d:match("end_dialog|([^|\n]+)|([^|\n]*)|([^|\n]*)")
    if not name then name = d:match("end_dialog|([^|\n]+)") end
    if not name then return false end

    local ex = tonumber(d:match("embed_data|tilex|(%d+)") or d:match("embed_data|x|(%d+)"))
    local ey = tonumber(d:match("embed_data|tiley|(%d+)") or d:match("embed_data|y|(%d+)"))
    local sameTile = (ex == at.x and ey == at.y)
    local looksDisp = sameTile
        or name:lower():find("display", 1, true)
        or lowAll:find("display", 1, true)
        or d:find("|1422|", 1, true) or d:find("|2488|", 1, true) or d:find("|3794|", 1, true)
    if not looksDisp then return false end
    SHIFTX.disp = nil
    if at.back then
        local back = at.back
        _L.queueJob(500, function() DSP.back(back) end)
    end

    if d:find("add_item_picker", 1, true)
        or lowAll:find("currently empty", 1, true)
        or lowAll:find("is empty", 1, true)
        or lowAll:find("nothing on display", 1, true)
        or lowAll:find("put something", 1, true)
        or lowAll:find("select an item", 1, true)
        or lowAll:find("what would you like to display", 1, true) then
        return false
    end

    local body = "dialog_name|" .. name .. "\n"
    local hasEmbed = false
    for k, v in d:gmatch("embed_data|([^|\n]+)|([^|\n]*)") do
        body = body .. k .. "|" .. v .. "|\n"
        hasEmbed = true
    end
    if not hasEmbed then
        body = body .. "tilex|" .. at.x .. "|\ntiley|" .. at.y .. "|\n"
    end

    local function isTakeLabel(s)
        s = _L.stripColor(s or ""):lower()
        if s == "" then return false end
        if s:find("cancel") or s:find("close") or s:find("leave") or s:find("back") or s:find("put") or s:find("place") then
            return false
        end
        for _, w in ipairs({ "take", "remove", "retrieve", "pick", "collect", "withdraw", "grab", "get", "drop", "yes", "ok", "confirm" }) do
            if s:find(w, 1, true) then return true end
        end
        return false
    end

    local button
    for id, text in d:gmatch("add_button|([^|\n]+)|([^|\n]*)|") do
        if isTakeLabel(id .. " " .. text) then button = id; break end
    end
    if not button then
        for id, text in d:gmatch("add_button_with_icon|([^|\n]+)|([^|\n]*)|") do
            if isTakeLabel(id .. " " .. text) then button = id; break end
        end
    end

    if button then
        _L.sendDialogReturn(body .. "buttonClicked|" .. button .. "\n")
        SHIFTX.collectDisplayDrop(at.x, at.y)
        return true
    end

    if isTakeLabel(acceptBtn) then
        _L.sendDialogReturn(body)
        SHIFTX.collectDisplayDrop(at.x, at.y)
        return true
    end

    _L.addLog("General", "Display box dialog not auto-collected (" .. name .. "); toggle /surglog to inspect.")
    return false
end

function SHIFTX.spawn(d)
    local now = Script.GetTime()
    if SHIFTX.spawnSkip > 0 and now < SHIFTX.spawnSkipUntil then
        SHIFTX.spawnSkip = SHIFTX.spawnSkip - 1
        return false
    end
    SHIFTX.spawnSkip = 0
    if not SHIFTX.zoom or not d:find("type|local", 1, true) then return false end
    local key = SHIFTX.zoomKey or "mstate"
    local padded = "\n" .. d .. "\n"
    local modPadded, replaced = padded:gsub("\n" .. key .. "|0([|\n])", "\n" .. key .. "|1%1", 1)
    if replaced == 0 then return false end
    local mod = modPadded:sub(2, -2)
    _L.handleSpawn(d)
    SHIFTX.spawnSkip = 1
    SHIFTX.spawnSkipUntil = now + 4000
    _L.queueJob(80, function()
        local ok = pcall(SendVariantList, { [0] = "OnSpawn", [1] = mod }, -1, 0)
        if not ok then
            SHIFTX.spawnSkip = 0
            _L.addLog("Errors", "Mod zoom: could not re-send the spawn")
        end
    end)
    return true
end

_L.registerCommand("dispmove", "/dispmove", "Fast Display Box: allow hopping next to the box if it will not answer from where you stand (default off).", function()
    DSP.hop = not DSP.hop
    _L.notify("Display box hop " .. (DSP.hop and "`2on" or "`4off (stays in place)"))
end)
_L.registerCommand("gemcount", "/gemcount", "Announce the gems on a tile when you punch it.", function()
    SHIFTX.gemCount = not SHIFTX.gemCount
    _L.notify("Gem count " .. (SHIFTX.gemCount and "`2on" or "`4off"))
end)
_L.registerCommand("modzoom", "/modzoom [mstate|smstate]", "Unlimited unzoom (re-enter world after toggling).", function(a)
    a = _L.trim(a):lower()
    if a == "mstate" or a == "smstate" then
        SHIFTX.zoomKey = a
        SHIFTX.zoom = true
        _L.notify("Mod zoom `2on`o (flag: " .. a .. "), re-enter the world")
        return
    end
    SHIFTX.zoom = not SHIFTX.zoom
    _L.notify("Mod zoom " .. (SHIFTX.zoom and "`2on" or "`4off") .. "`o (flag: " .. SHIFTX.zoomKey .. "), re-enter the world")
end)

_L.registerCommand("surglog", "/surglog", "Print dialogs to the console (for building auto surg / display debug).", function()
    SHIFTX.surgLog = not SHIFTX.surgLog
    _L.notify("Dialog log " .. (SHIFTX.surgLog and "`2on" or "`4off"))
end)
_L.registerCommand("discord", "/discord", "Shift Proxy Discord.", function()
    _L.notify("Join SHIFT PROXY: discord.gg/shiftpr")
end)

PF = false
PFX = {
    flySpeed = 240, minTap = 3, doubleTap = false,
    job = nil, status = "idle", tapAt = 0, tapX = -1, tapY = -1,
    wps = {}, hazCache = {},
    HAZARD = { "spike", "lava", "death", "laser", "fire", "magma", "acid" },
}

function _L.pfWorld()
    local ok, w = pcall(GetWorld)
    if ok and type(w) == "table" and (tonumber(w.width) or 0) > 0 then return math.floor(w.width), math.floor(w.height) end
end
PFX.world = _L.pfWorld

function PFX.stop(quiet)
    local j = PFX.job
    PFX.job, PFX.status = nil, "idle"
    if not j then return end
    local cx, cy = _L.tilePos()
    if cx and not quiet then pcall(FlyPath, cx, cy, 80) end
    if not quiet then _L.say("Pathfinding stopped.") end
end

function PFX.busy() return PFX.job ~= nil end

function PFX.hazard(fg)
    local c = PFX.hazCache[fg]
    if c ~= nil then return c end
    local ok, info = pcall(GetItemInfo, fg)
    local name = (ok and type(info) == "table" and type(info.name) == "string") and info.name:lower() or ""
    c = false
    for _, w in ipairs(PFX.HAZARD) do if name:find(w, 1, true) then c = true; break end end
    PFX.hazCache[fg] = c
    return c
end

function PFX.open(x, y, W, H, cache)
    if x < 0 or y < 0 or x >= W or y >= H then return false end
    local key = y * W + x
    local v = cache[key]
    if v == nil then
        v = false
        local ok, t = pcall(GetTile, x, y)
        if ok and type(t) == "table" then
            local fg = tonumber(t.fg) or 0
            if fg == 0 then v = true
            elseif PFX.hazard(fg) then v = false
            elseif not t.collidable then v = true
            else
                local col = tonumber(t.coltype)
                if col == 2 or col == 0 or col == 6 then v = true end
            end
        end
        cache[key] = v
    end
    return v
end

function PFX.resolveGoal(gx, gy, W, H, cache)
    if PFX.open(gx, gy, W, H, cache) then return gx, gy end
    for r = 1, 4 do
        local best, bd
        for oy = -r, r do
            for ox = -r, r do
                if math.max(math.abs(ox), math.abs(oy)) == r and PFX.open(gx + ox, gy + oy, W, H, cache) then
                    local d = ox * ox + oy * oy + (oy > 0 and 1 or 0)
                    if not bd or d < bd then best, bd = { gx + ox, gy + oy }, d end
                end
            end
        end
        if best then return best[1], best[2] end
    end
end

function PFX.fail(j, msg)
    if PFX.job == j then PFX.job, PFX.status = nil, "idle" end
    _L.say("`4Pathfind: " .. tostring(msg))
    return false
end

function PFX.done(j)
    if PFX.job == j then PFX.job, PFX.status = nil, "idle" end
    if j.announce then _L.say("`2Arrived.") end
end

function PFX.issue(j)
    pcall(FlyPath, j.tx, j.ty, math.floor(j.speed))
end

function PFX.go(x, y, announce)
    x, y = math.floor(tonumber(x) or -1), math.floor(tonumber(y) or -1)
    if x < 0 or y < 0 then return false end
    local sx, sy = _L.tilePos()
    local W, H = _L.pfWorld()
    if not sx or not W then
        if announce then _L.say("`4Pathfind: you are not in a world.") end
        return false
    end
    x, y = math.min(x, W - 1), math.min(y, H - 1)
    PFX.stop(true)
    local now = Script.GetTime()
    local j = { gx = x, gy = y, tx = x, ty = y, announce = announce, epoch = _L.BK.epoch or 0,
        startedAt = now, nextAt = 0, tries = 0, replans = 0, lastX = sx, lastY = sy, lastMoveAt = now,
        speed = PFX.flySpeed }
    PFX.job = j
    local gx, gy = PFX.resolveGoal(x, y, W, H, {})
    if not gx then return PFX.fail(j, "the target tile is blocked.") end
    j.tx, j.ty = gx, gy
    if announce then _L.say("Flying to (" .. gx .. ", " .. gy .. ")") end
    if math.max(math.abs(sx - gx), math.abs(sy - gy)) <= 1 then PFX.done(j); return true end
    PFX.status = "flying"
    PFX.issue(j)
    return true
end

function PFX.tick(now)
    local j = PFX.job
    if not j or now < j.nextAt then return end
    j.nextAt = now + 100
    if (_L.BK.epoch or 0) ~= j.epoch then PFX.stop(true); return end
    local cx, cy = _L.tilePos()
    if not cx then PFX.stop(true); return end
    if now - j.startedAt > 60000 then PFX.fail(j, "timed out."); return end
    local moved = math.max(math.abs(cx - j.lastX), math.abs(cy - j.lastY))
    if moved > 0 then j.lastMoveAt = now end
    j.lastX, j.lastY = cx, cy
    local dg = math.max(math.abs(cx - j.tx), math.abs(cy - j.ty))
    if dg <= 1 then PFX.done(j); return end
    if moved >= math.max(6, math.ceil(j.speed * 0.2 / 32) + 3) then
        j.replans = j.replans + 1
        if j.replans > 3 then PFX.fail(j, "the server keeps correcting your position."); return end
        j.speed = math.max(80, j.speed * 0.7)
        j.lastMoveAt = now
        PFX.issue(j)
        return
    end
    PFX.status = "flying, " .. dg .. " tiles left"
    if now - j.lastMoveAt > 1500 then
        if dg <= 3 then PFX.done(j); return end
        j.tries = j.tries + 1
        j.lastMoveAt = now
        if j.tries > 3 then PFX.fail(j, "the way is blocked.") else PFX.issue(j) end
    end
end

function PFX.statusText()
    local j = PFX.job
    if not j then return "idle" end
    return PFX.status .. " -> (" .. j.gx .. ", " .. j.gy .. ")"
end

function PFX.wpKey() return _L.BK.rawWorld() or "?" end
function PFX.wpList()
    local out = {}
    for name, p in pairs(PFX.wps[PFX.wpKey()] or {}) do out[#out + 1] = { name = name, x = p.x, y = p.y } end
    table.sort(out, function(a, b) return a.name < b.name end)
    return out
end
function PFX.wpSet(name, x, y)
    name = _L.trim(name):lower()
    if not name:match("^[%w_%-]+$") or #name > 16 then return false, "Use 1-16 letters, numbers, - or _." end
    if not x then x, y = _L.tilePosAny() end
    if not x then return false, "You are not in a world." end
    local k = PFX.wpKey()
    PFX.wps[k] = PFX.wps[k] or {}
    PFX.wps[k][name] = { x = x, y = y }
    return true, "Waypoint '" .. name .. "' saved at (" .. x .. ", " .. y .. ")."
end
function PFX.wpDel(name)
    local t = PFX.wps[PFX.wpKey()]
    name = _L.trim(name):lower()
    if t and t[name] then t[name] = nil; return true end
    return false
end
function PFX.findPlayer(query)
    query = _L.trim(_L.stripColor(query)):lower()
    if query == "" then return nil end
    local me = _L.localPlayer()
    local myId = me and tonumber(me.netid)
    local ok, list = pcall(Client.GetPlayers)
    if not ok or type(list) ~= "table" then return nil end
    local best
    for _, p in ipairs(list) do
        if type(p) == "table" and p.pos and tonumber(p.netid) ~= myId then
            local nm = _L.cleanName(p.name):lower()
            if nm == query then return p end
            if nm:find(query, 1, true) and not best then best = p end
        end
    end
    return best
end
function PFX.goNamed(name)
    local t = PFX.wps[PFX.wpKey()]
    local w = t and t[_L.trim(name):lower()]
    if w then return PFX.go(w.x, w.y, true) end
    local p = PFX.findPlayer(name)
    if p then return PFX.go(math.floor(p.pos.x / 32), math.floor(p.pos.y / 32), true) end
    _L.say("`4No waypoint or player called '" .. _L.trim(name) .. "' here.")
    return false
end

_L.registerCommand("path", "/path <x> <y | waypoint | player>", "Pathfind to a tile, a saved waypoint or a player.", function(a)
    a = _L.trim(a)
    local x, y = a:match("^(%d+)[%s,]+(%d+)$")
    if x then
        local tx, ty = tonumber(x), tonumber(y)
        _L.queueJob(0, function() PFX.go(tx, ty, true) end)
    elseif a ~= "" then
        _L.queueJob(0, function() PFX.goNamed(a) end)
    else
        _L.say("Use /path <x> <y>, /path <waypoint> or /path <player>.")
    end
end)
_L.registerCommand("goto", "/goto <player>", "Pathfind to a player in this world.", function(a)
    if _L.trim(a) == "" then _L.say("Use /goto <player name>."); return end
    _L.queueJob(0, function() PFX.goNamed(a) end)
end)
_L.registerCommand("wp", "/wp [set <name>|go <name>|del <name>|clear|list]", "Waypoints: save tiles in this world and pathfind back to them.", function(a)
    local cmd, rest = _L.trim(a):match("^(%S*)%s*(.*)$")
    cmd = (cmd or ""):lower()
    if cmd == "set" or cmd == "add" then
        local _, m = PFX.wpSet(rest); _L.say(m)
    elseif cmd == "del" or cmd == "remove" then
        _L.say(PFX.wpDel(rest) and "Waypoint removed." or "No such waypoint.")
    elseif cmd == "clear" then
        PFX.wps[PFX.wpKey()] = {}; _L.say("Waypoints cleared for this world.")
    elseif cmd == "go" then
        _L.queueJob(0, function() PFX.goNamed(rest) end)
    elseif cmd == "" or cmd == "list" then
        local l = PFX.wpList()
        if #l == 0 then _L.say("No waypoints here. Use /wp set <name>.") return end
        for _, w in ipairs(l) do _L.say(w.name .. "  (" .. w.x .. ", " .. w.y .. ")") end
    else
        _L.queueJob(0, function() PFX.goNamed(_L.trim(a)) end)
    end
end)
_L.registerCommand("pf", "/pf", "Toggle tap-to-pathfind (tap any far tile to travel there).", function()
    PF = not PF
    if not PF then PFX.stop(true) end
    _L.say("Tap pathfind " .. (PF and "`2on" or "`4off"))
end)
_L.registerCommand("pfstop", "/pfstop", "Stop active pathfinding.", function() PFX.stop(false) end)
_L.registerCommand("pfspeed", "/pfspeed [80-1200]", "Set the FlyPath speed (px/s).", function(a)
    local n = tonumber(_L.trim(a):match("(%d+)"))
    if not n then
        _L.say(("Fly speed: `2%d `wpx/s"):format(PFX.flySpeed))
        return
    end
    PFX.flySpeed = math.max(80, math.min(1200, n))
    _L.say("Fly speed: " .. PFX.flySpeed .. " px/s")
end)
_L.registerCommand("pfdouble", "/pfdouble", "Toggle: tap-pathfind needs a double tap (avoids accidental trips).", function()
    PFX.doubleTap = not PFX.doubleTap
    _L.say("Double-tap pathfind " .. (PFX.doubleTap and "`2on" or "`4off"))
end)

function SHIFTX.stopAll()
    local n = 0
    local function did(cond, fn) if cond then n = n + 1; pcall(fn) end end
    did(PFX.job ~= nil, function() PFX.stop(false) end)
    did(_L.S.fish.enabled, function() _L.S.fish.enabled = false end)
    did(_L.S.mag.running, function() _L.S.mag.running = false end)
    did(_L.cfg.SpamEnabled, function() _L.Config.set("SpamEnabled", false) end)
    did(_L.S.sdb.running, function() _L.S.sdb.running = false end)
    did(SHIFTX.surg.on, function() SHIFTX.surg.on = false end)
    did(_L.S.cmdBusy, function() _L.BK.epoch = (_L.BK.epoch or 0) + 1; _L.S.cmdBusy, _L.S.cmdBusyAt = false, nil end)
    did(BUY and BUY.active, function() BUY.stop() end)
    did(_L.S.btk and _L.S.btk.auto and _L.S.btk.auto.on, function() _L.BK.autoStop("stopped by Stop All.") end)
    did(_L.S.btk and _L.S.btk.ch and _L.S.btk.ch.active, function() _L.chandStop("stopped by Stop All.") end)
    pcall(SHIFTSB.stop)
    _L.say(n > 0 and ("Stopped " .. n .. " running feature" .. (n == 1 and "" or "s") .. ".") or "Nothing was running.")
end
_L.registerCommand("stopall", "/stopall", "Panic button: stop pathfinding, fishing, spam, broadcasts, surgery, scans and auto host.", function()
    SHIFTX.stopAll()
end)
_L.registerCommand("magscan", "/magscan", "Scan every Magplant in the world and report the stock.", function() _L.startMagScan() end)

function pfTap(kind, sx, sy)
    local types = _L.WR.types
    if not types or kind ~= types.PointerDown then return end
    sx, sy = tonumber(sx), tonumber(sy)
    if not sx or not sy then return end
    local okw, wx, wy = pcall(Client.ScreenToWorld, sx, sy)
    if not okw or not tonumber(wx) or not tonumber(wy) then return end
    local x, y = math.floor(wx / 32), math.floor(wy / 32)
    if _L.cfg.FastDisp and not (_L.S.btk and _L.S.btk.setup and _L.S.btk.setup.active) then
        local okt, t = pcall(GetTile, x, y)
        if okt and type(t) == "table" and SHIFTX.isDisplay(t.fg) then
            SHIFTX.openDisplay(x, y)
            return
        end
    end
    if not PF then return end
    local px, py = _L.tilePosAny()
    if px and math.max(math.abs(x - px), math.abs(y - py)) < PFX.minTap then return end
    if PFX.doubleTap then
        local now = Script.GetTime()
        local again = now - PFX.tapAt < 450 and math.abs(x - PFX.tapX) <= 1 and math.abs(y - PFX.tapY) <= 1
        PFX.tapAt, PFX.tapX, PFX.tapY = now, x, y
        if not again then return end
        PFX.tapAt = 0
    end
    _L.queueJob(0, function() PFX.go(x, y, false) end)
end

SHIFTX.surg = { on = false, done = 0, target = 100, netid = nil, last = 0 }
SHIFTX.RULES = {
    { "fever is `3slowly rising", 4 }, { "fever is `6climbing", 4 }, { "command_7", 7 },
    { "Operation site: `6Unclean", 3 }, { "Operation site: `4Unsanitary", 3 }, { "Status: `4Awake", 2 },
    { "You can't see what you are doing", 0 }, { "becoming hard to see your work", 0 },
    { "losing blood `4very quickly", 6 }, { "losing blood `3slowly", 6 }, { "`6losing blood", 6 },
    { "command_1", 1 },
}
function SHIFTX.operate()
    local u = SHIFTX.surg
    if not u.on or not u.netid then return end
    for _, id in ipairs({ 1258, 1260, 1262, 1264, 1266, 1268, 1270 }) do
        if _L.itemCount(id) < 20 then
            SendPacket(2, "action|buy\nitem|buy_surgkit")
            _L.queueJob(700, SHIFTX.operate)
            u.buys = (u.buys or 0) + 1
            if u.buys > 15 then u.on = false _L.notify("`4Surgery stopped: cannot stock tools") end
            return
        end
    end
    u.buys = 0
    _L.sendDialogReturn("dialog_name|popup\nnetID|" .. u.netid .. "|\nbuttonClicked|surgery\n")
end
function SHIFTX.wrench(text)
    local netid = tostring(text):match("action|wrench\n|netid|(%d+)")
    if SHIFTX.surg.on and netid then
        SHIFTX.surg.netid = tonumber(netid)
        _L.queueJob(500, SHIFTX.operate)
    end
end
function SHIFTX.surgDialog(d)
    local u = SHIFTX.surg
    if not u.on or not d:find("end_dialog|surgery|", 1, true) then return false end
    for _, r in ipairs(SHIFTX.RULES) do
        local n = r[2]
        if d:find(r[1], 1, true) and d:find("command_" .. n, 1, true) then
            _L.queueJob(200, function() _L.sendDialogReturn("dialog_name|surgery\nbuttonClicked|command_" .. n .. "\n") end)
            return true
        end
    end
    return false
end
function SHIFTX.surgBubble(text)
    local u = SHIFTX.surg
    if not u.on or Script.GetTime() - u.last < 2000 then return end
    for _, mark in ipairs({ "Hey,", "The Growtopian Hippocratic", "After a", "The patient" }) do
        if text:find(mark, 1, true) then
            u.last = Script.GetTime()
            u.done = u.done + 1
            _L.notify("`2Surgery " .. u.done .. "/" .. u.target)
            if u.done >= u.target then u.on = false else _L.queueJob(500, SHIFTX.operate) end
            return
        end
    end
end
_L.registerCommand("surg", "/surg [amount]", "Auto surgery: run it, then wrench the patient. Buys surgery kits with gems.", function(a)
    local u = SHIFTX.surg
    local n = tonumber(a)
    u.on = n ~= nil or not u.on
    u.target, u.done, u.netid, u.buys = n or 100, 0, nil, 0
    _L.notify(u.on and ("Auto surg `2on`o (" .. u.target .. "). Wrench the patient. Buys kits with gems.") or "Auto surg `4off")
end)

function _L.onSendPacketRaw(packet)
    if type(packet) == "table" and packet.type == 0 and tonumber(packet.x) and tonumber(packet.y) and (tonumber(packet.x) > 0 or tonumber(packet.y) > 0) then
        _L.S.lastPos = { x = math.floor(packet.x / 32), y = math.floor(packet.y / 32) }
    end
    if type(packet) == "table" and packet.type == 3 and _L.S.btk and _L.S.btk.setup and _L.S.btk.setup.active then
        local x, y = tonumber(packet.px), tonumber(packet.py)
        if x and y and x >= 0 and y >= 0 then
            local st, now = _L.S.btk.setup, Script.GetTime()
            if not (st.lastX == x and st.lastY == y and now - (st.lastAt or 0) < 800) then
                st.lastX, st.lastY, st.lastAt = x, y, now
                _L.queueJob(0, function() _L.BK.setupPunch(x, y) end)
            end
            return true
        end
    end
    if type(packet) == "table" and packet.type == 3 and packet.value == 18 then
        if SHIFTX.punch(tonumber(packet.px), tonumber(packet.py)) then return true end
    end
    if type(packet) == "table" and packet.type == 3 and packet.value == 32 and _L.cfg.FastDisp then
        local px, py = tonumber(packet.px), tonumber(packet.py)
        if px and py and px >= 0 and py >= 0 then
            local okt, t = pcall(GetTile, px, py)
            if okt and type(t) == "table" and SHIFTX.isDisplay(t.fg) then
                local now = Script.GetTime()
                if SHIFTX.disp and SHIFTX.disp.x == px and SHIFTX.disp.y == py and now - SHIFTX.disp.at < 600 then
                    return true
                end
                SHIFTX.disp = { x = px, y = py, at = now }
            end
        end
    end
    if type(packet) == "table" and _L.cfg.AntiPickup and packet.type == 11 then return true end
    return false
end

function _L.onVariant(v)
    if type(v) ~= "table" then return false end
    local event, d = v[0], v[1]
    if (event == "OnConsoleMessage" or event == "OnTextOverlay") and type(d) == "string" then pcall(_L.OUT.onConsole, d) end

    if event == "OnDialogRequest" and type(d) == "string" then
        if BUY.onDialog(d) then return true end
        if SHIFTX.surgDialog(d) or SHIFTX.dialog(d) then return true end
    end
    if event == "OnTalkBubble" and type(v[2]) == "string" then
        SHIFTX.surgBubble(v[2])
        local netid, msg = v[1], v[2]
        _L.queueJob(0, function() _L.BK.onChat(netid, msg) end)
    end
    if event == "OnSpawn" and type(d) == "string" and SHIFTX.spawn(d) then return true end

    if event == "OnConsoleMessage" and type(d) == "string" then
        if _L.filterMatches(d) then return true end
        _L.COLLECT.onConsole(d)
        return false
    end

    if event == "OnTalkBubble" and type(v[2]) == "string" then
        local annotated = _L.annotateSpin(v[2])
        if annotated then
            SendVariantList({ [0] = "OnTalkBubble", [1] = v[1], [2] = annotated, [3] = v[3] or 0 })
            return true
        end
        return false
    end

    if event == "OnSpawn" and type(d) == "string" then _L.handleSpawn(d); return false end
    if event ~= "OnDialogRequest" or type(d) ~= "string" then return false end

    if (_L.cfg.FastDrop or _L.cfg.FastTrash) and _L.fastDialog(d) then return true end

    if d:find("in the Bank", 1, true) then _L.BK.bankSync(d) end
    if d:find("'s Inventory", 1, true) and _L.AP.onInventory(d) then return true end
    if _L.S.smodal and d:find("'s Inventory", 1, true) then
        _L.overlay(_L.inventoryBalance(d))
        return true
    end

    if _L.S.mag.running and (d:find("MAGPLANT", 1, true) or d:find("Item Finder", 1, true)) then
        if d:find("MAGPLANT", 1, true) then _L.handleMagDialog(d) end
        return true
    end

    if _L.TEL.autoRunning() or _L.cfg.TeleMode > 0 or _L.S.btk.busy or _L.S.cvBusy then
        for _, frag in ipairs(_L.TEL.RESULT_DIALOGS) do if d:find(frag, 1, true) then return true end end
    end
    if _L.cfg.TeleMode > 0 and _L.TEL.action() and (d:find("Phone #", 1, true) or d:find("end_dialog|telephone", 1, true)
        or d:find("dialog_name|telephone", 1, true)) then
        local x, y = d:match("embed_data|x|(%d+)"), d:match("embed_data|y|(%d+)")
        if x and y then _L.TEL.ret(x, y, _L.TEL.action()) end
        return true
    end

    if _L.cfg.DonateMode and (d:find("gifts waiting", 1, true) or d:find("How many to put in the box", 1, true)
        or d:find("The box is currently empty", 1, true)) then
        local x, y = d:match("embed_data|x|(%d+)"), d:match("embed_data|y|(%d+)")
        if x and y then
            _L.S.donateX, _L.S.donateY = tonumber(x), tonumber(y)
            _L.notify(string.format("Donation Box set to (%s, %s)", x, y))
        end
        return true
    end
    return false
end

function _L.onTankUpdate(packet)
    if _L.S.fish.enabled and type(packet) == "table" and packet.type == 17 then _L.S.fish.bite = true end
    return false
end

_L.WIN = "shift_win"
_L.SECTIONS = { "Welcome", "Commands", "General", "Wrench", "Donate", "Trade", "Telephone", "Text & Skin",
    "Calculator", "Item DB", "Auto Fish", "Auto Pull", "AFK", "Magplant", "BTK/BJ", "Casino", "Auto Spam", "Broadcast", "World", "Logs", "Settings", "Info" }

_L.ui = { bySection = {}, handlers = {}, seq = 0 }

function _L.ctl(section, kind, props, onEvent)
    _L.ui.seq = _L.ui.seq + 1
    local id = "c" .. _L.ui.seq
    props.parent = _L.WIN
    props.visible = (section == _L.S.section)
    UI.Create(kind, id, props)
    _L.ui.bySection[section] = _L.ui.bySection[section] or {}
    table.insert(_L.ui.bySection[section], id)
    if onEvent then _L.ui.handlers[id] = onEvent end
    return id
end

function _L.label(section, text)  return _L.ctl(section, "text", { text = text }) end
function _L.rule(section)         return _L.ctl(section, "separator", {}) end
function _L.button(section, text, fn, width)
    return _L.ctl(section, "button", { text = text, width = width or 220 }, function(event) if event == "click" then fn() end end)
end
function _L.checkbox(section, text, getter, setter)
    return _L.ctl(section, "checkbox", { text = text, value = getter() }, function(event, value)
        if event == "change" then setter(tonumber(value) == 1 or value == true) end
    end)
end
function _L.combo(section, text, items, getter, setter)
    return _L.ctl(section, "combo", { text = text, items = table.concat(items, "|"), value = getter() },
        function(event, value) if event == "change" then setter(math.floor(tonumber(value) or 1)) end end)
end
function _L.input(section, text, value, setter)
    return _L.ctl(section, "input", { text = text, value = tostring(value) },
        function(event, value2) if event == "change" then setter(tostring(value2 or "")) end end)
end

_L.dynamic = {}
function _L.live(section, fn)
    local id = _L.ctl(section, "text", { text = fn() })
    _L.dynamic[id] = { section = section, fn = fn }
    return id
end

function _L.setSection(name)
    _L.S.section = name
    for sec, ids in pairs(_L.ui.bySection) do
        for _, id in ipairs(ids) do UI.Set(id, { visible = (sec == name) }) end
    end
end

_L.showWindow = function(visible)
    _L.Config.set("ShowWindow", visible)
    UI.Set(_L.WIN, { visible = visible })
end

function _L.logText(category, count)
    local lines = {}
    for i, e in ipairs(_L.LOGS[category]) do
        if i > count then break end
        lines[#lines + 1] = "[" .. e.at .. "] " .. e.msg .. (e.count > 1 and (" (x" .. e.count .. ")") or "")
    end
    return #lines > 0 and table.concat(lines, "\n") or "(empty)"
end

_L.logCategory = "General"

function _L.buildUI()
    UI.Window(_L.WIN, { title = "SHIFT PROXY  |  " .. _L.SHIFT.edition, x = 20, y = 70, width = 520, height = 470 })
    UI.Create("combo", "shift_nav", { parent = _L.WIN, text = "Section", items = table.concat(_L.SECTIONS, "|"), value = 1 })
    UI.Create("separator", "shift_nav_rule", { parent = _L.WIN })

    _L.label("Welcome", "SHIFT PROXY - " .. _L.SHIFT.edition .. "  v" .. _L.SHIFT.version)
    _L.label("Welcome", "A clean, local-only toolkit for Creative Growtopia.")
    _L.rule("Welcome")
    _L.live("Welcome", function() return "Authorization: " .. _L.S.authStatus end)
    _L.label("Welcome", "API: " .. _L.SHIFT.api)
    _L.live("Welcome", function() return "Uptime: " .. _L.fmtDuration(Script.GetTime() - _L.S.startedAt) end)
    _L.rule("Welcome")
    _L.label("Welcome", "Use the Section list above to open General, Wrench, Donate, Trade, Telephone, Text & Skin, Calculator, Item DB, Auto Fish, Auto Pull, AFK, Magplant, World, Logs, Settings and Info.")
    _L.label("Welcome", "Chat: /shift opens the menu, /imgui shows or hides this panel, /shifthelp lists commands.")

    _L.label("Commands", "Run a command here (works even if chat commands are not reaching the script):")
    _L.input("Commands", "Command (e.g. /shifthelp)", "", function(v) _L.S.cmdText = v end)
    _L.button("Commands", "Run", function()
        local t = _L.trim(_L.S.cmdText or "")
        if t == "" then _L.notify("`4Type a command first."); return end
        if not _L.runCommandLine(t) then _L.notify("`4Unknown command: " .. t) end
    end, 120)
    _L.live("Commands", function() return "Chat messages seen by the hook: " .. tostring(_L.S.chatSeen or 0)
        .. ((_L.S.chatSeen or 0) == 0 and "  (0 = the game is not passing chat to scripts; use the box above)" or "") end)
    _L.label("Commands", "Chat commands (type in the chat box):")
    local lines = {}
    for _, c in ipairs(_L.commandList) do
        if not (c.name:find("^btk") or c.name:find("^bj")) then lines[#lines + 1] = c.usage .. "  -  " .. c.desc end
    end
    for i = 1, #lines, 18 do _L.label("Commands", table.concat(lines, "\n", i, math.min(i + 17, #lines))) end

    _L.label("General", "General toggles (documented client features only)")
    _L.rule("General")
    for _, t in ipairs(_L.GENERAL) do
        _L.checkbox("General", t.label, function() return _L.cfg[t.key] end, function(v) _L.setToggle(t.key, v) end)
    end
    _L.input("General", "Filter keywords (comma separated)", _L.cfg.FilterKeywords, function(v) _L.Config.set("FilterKeywords", v) end)
    _L.label("General", "The filter hides console messages containing any keyword (for example: sb, spam).")
    _L.rule("General")
    _L.live("General", _L.balanceSummary)
    _L.checkbox("General", "On-Tile Gem Numbers (ID 112)", function() return _L.cfg.GemTileOverlay end, function(v) _L.Config.set("GemTileOverlay", v) end)
    _L.checkbox("General", "Fast Display Box (click to take)", function() return _L.cfg.FastDisp end, function(v) _L.Config.set("FastDisp", v) end)
    _L.checkbox("General", "Mod Zoom (re-enter world)", function() return SHIFTX.zoom end, function(v) SHIFTX.zoom = v end)

    _L.label("Wrench", "Wrench mode: click a player with the wrench to run the action.")
    _L.combo("Wrench", "Mode", _L.WRENCH_LABELS, function() return _L.cfg.WrenchMode + 1 end, function(i) _L.Config.set("WrenchMode", i - 1) end)
    _L.input("Wrench", "Pull text ({GrowID})", _L.cfg.WrenchPullText, function(v) _L.Config.set("WrenchPullText", v) end)
    _L.input("Wrench", "Kick text ({GrowID})", _L.cfg.WrenchKickText, function(v) _L.Config.set("WrenchKickText", v) end)
    _L.input("Wrench", "Ban text ({GrowID})", _L.cfg.WrenchBanText, function(v) _L.Config.set("WrenchBanText", v) end)
    _L.live("Wrench", function() return "Trade target: " .. _L.S.tradeTarget end)
    _L.checkbox("Wrench", "Body Wrench (touch a player's body)", function() return _L.cfg.BodyWrench end, function(v) _L.Config.set("BodyWrench", v) end)
    _L.label("Wrench", "With the Wrench selected, touching a player counts as a wrench click. Never targets you.")

    _L.label("Donate", "Wrench a Donation Box with Donate Mode on to select it.")
    _L.checkbox("Donate", "Donate Mode", function() return _L.cfg.DonateMode end, function(v)
        _L.Config.set("DonateMode", v); if not v then _L.S.donateX, _L.S.donateY = 0, 0 end end)
    _L.input("Donate", "Amount", _L.cfg.DonateAmount, function(v) _L.Config.set("DonateAmount", v) end)
    for _, l in ipairs(_L.LOCKS) do _L.button("Donate", "Donate " .. l.label, function() _L.donate(l, _L.cfg.DonateAmount) end) end
    _L.button("Donate", "Donate all locks", _L.donateAll)
    _L.button("Donate", "Take everything from box", _L.takeAllDonations)
    _L.live("Donate", function()
        return _L.S.donateX == 0 and "Donation Box: not selected" or string.format("Donation Box: (%d, %d)", _L.S.donateX, _L.S.donateY) end)

    _L.label("Trade", "Add locks to the open trade window.")
    _L.input("Trade", "Amount", _L.cfg.TradeAmount, function(v) _L.Config.set("TradeAmount", v) end)
    for _, l in ipairs(_L.LOCKS) do _L.button("Trade", "Add " .. l.label, function() _L.tradeAdd(l, _L.cfg.TradeAmount) end) end
    _L.button("Trade", "Add all locks", _L.tradeAll)
    _L.button("Trade", "Clear trade locks", _L.tradeClear)

    _L.label("Telephone", "Automatically answer a Telephone dialog.")
    _L.combo("Telephone", "Action", _L.TELE_LABELS, function() return _L.cfg.TeleMode + 1 end, function(i) _L.TEL.set(i - 1) end)
    _L.checkbox("Telephone", "Auto CV all locks (/autocv)", function() return _L.cfg.AutoCVLocks end, function(v) _L.Config.set("AutoCVLocks", v) end)
    _L.label("Telephone", "Converts 100 WL / DL / BGL right after you collect them (DL needs a Telephone within 3 tiles).")
    _L.button("Telephone", "Find nearby Telephone", function() _L.commands.telefind() end)

    _L.label("Text & Skin", "Chat decoration")
    _L.combo("Text & Skin", "Text color", _L.COLOR_NAMES, function() return _L.cfg.ColorIdx end, function(i) _L.Config.set("ColorIdx", i) end)
    _L.rule("Text & Skin")
    _L.label("Text & Skin", "Skin color presets")
    for _, p in ipairs(_L.SKIN_PRESETS) do _L.button("Text & Skin", p[1], function() _L.setSkin(p[2], p[3], p[4]) end, 140) end

    _L.label("Calculator", "Supports + - * / % and parentheses.")
    local calcBox = _L.input("Calculator", "Expression", "", function() end)
    _L.button("Calculator", "Calculate", function()
        local c = UI.Get(calcBox); _L.runCalc(c and c.value or "") end)
    _L.button("Calculator", "Clear history", function() _L.S.calcResult = "Waiting for input..."; _L.S.calcHistory = {} end)
    _L.live("Calculator", function() return "Result: " .. _L.S.calcResult end)
    _L.live("Calculator", function() return #_L.S.calcHistory > 0 and ("History:\n" .. table.concat(_L.S.calcHistory, "\n")) or "History: (empty)" end)

    _L.label("Item DB", "Search by item name or ID.")
    local itemBox = _L.input("Item DB", "Search", "", function() end)
    _L.button("Item DB", "Search", function() local c = UI.Get(itemBox); _L.searchItems(c and c.value or "") end)
    _L.live("Item DB", function() return _L.S.itemResults end)

    _L.label("Auto Fish", "Experimental. Stand beside water with a rod equipped.")
    _L.combo("Auto Fish", "Cast direction", { "Right", "Left" }, function() return _L.cfg.FishDir end, function(i) _L.Config.set("FishDir", i) end)
    _L.input("Auto Fish", "Bait item ID", _L.cfg.FishBait, function(v) _L.Config.set("FishBait", v) end)
    _L.button("Auto Fish", "Start / Stop", function()
        _L.S.fish.enabled = not _L.S.fish.enabled; _L.S.fish.state = "idle"
        _L.notify("Auto Fish " .. (_L.S.fish.enabled and "`2started" or "`4stopped")) end)
    _L.button("Auto Fish", "Reset stats", function() _L.S.fish.cast, _L.S.fish.caught = 0, 0 end)
    _L.live("Auto Fish", function()
        return string.format("Status: %s   Casts: %d   Catches: %d", _L.S.fish.enabled and _L.S.fish.state or "stopped", _L.S.fish.cast, _L.S.fish.caught) end)

    _L.label("Auto Pull", "Pull players who spawn on a saved tile (up to 5 slots).")
    _L.checkbox("Auto Pull", "Auto Pull", function() return _L.cfg.AutoPull end, function(v) _L.Config.set("AutoPull", v) end)
    _L.button("Auto Pull", "Save my tile in the next free slot", function() _L.commands.posautopull("") end)
    _L.button("Auto Pull", "Clear all slots", function() _L.commands.clearposautopull("") end)
    _L.input("Auto Pull", "Minimum balance (50dl, 2bgl, off)", _L.AP.fmtMin(), function(v) _L.AP.ui = _L.AP.ui or {}; _L.AP.ui.min = v end)
    _L.button("Auto Pull", "Set minimum balance", function() _L.commands.pullmin((_L.AP.ui and _L.AP.ui.min) or "") end)
    _L.checkbox("Auto Pull", "Pull if the balance can't be read", function() return _L.cfg.PullUnknown end, function(v) _L.Config.set("PullUnknown", v) end)
    _L.input("Auto Pull", "Blacklist: player name or user ID", "", function(v) _L.AP.ui = _L.AP.ui or {}; _L.AP.ui.name = v end)
    _L.button("Auto Pull", "Add to blacklist", function() _L.commands.apbladd((_L.AP.ui and _L.AP.ui.name) or "") end)
    _L.button("Auto Pull", "Remove from blacklist", function() _L.commands.apblremove((_L.AP.ui and _L.AP.ui.name) or "") end)
    _L.live("Auto Pull", function()
        local rows = {}
        for i = 1, 5 do
            local x, y = _L.cfg["Pull" .. i .. "X"], _L.cfg["Pull" .. i .. "Y"]
            rows[#rows + 1] = string.format("Slot %d: %s", i, x > 0 and string.format("(%d, %d)", x, y) or "empty")
        end
        return table.concat(rows, "\n") end)

    _L.label("AFK", "Sends your own message when you go AFK / come back.")
    _L.input("AFK", "AFK message", _L.cfg.AfkMessage, function(v) _L.Config.set("AfkMessage", v) end)
    _L.input("AFK", "Back message", _L.cfg.AfkBackMessage, function(v) _L.Config.set("AfkBackMessage", v) end)
    _L.button("AFK", "Toggle AFK", function() _L.setAfk(_L.S.afkSince == 0) end)
    _L.checkbox("AFK", "Anti-disconnect while AFK", function() return _L.cfg.AfkAntiDC end, function(v) _L.Config.set("AfkAntiDC", v) end)
    _L.checkbox("AFK", "Anti-disconnect always on (/antidc)", function() return _L.cfg.AntiDC end, function(v) _L.Config.set("AntiDC", v) end)
    _L.combo("AFK", "Anti-DC method", { "Turn in place", "Step side to side" }, function() return _L.cfg.AntiDCMode end, function(i) _L.Config.set("AntiDCMode", i) end)
    _L.combo("AFK", "Anti-DC every", { "10 s", "20 s", "30 s", "45 s", "60 s", "90 s", "120 s" },
        function() local v = { 10, 20, 30, 45, 60, 90, 120 }; for i, n in ipairs(v) do if n >= _L.cfg.AntiDCInterval then return i end end return 3 end,
        function(i) _L.Config.set("AntiDCInterval", ({ 10, 20, 30, 45, 60, 90, 120 })[i]) end)
    _L.live("AFK", function() return (_L.antiDcActive() and "Anti-DC: ON   " or "Anti-DC: off   ") .. (_L.S.afkSince == 0 and "Status: active" or ("Status: AFK for " .. _L.fmtDuration(Script.GetTime() - _L.S.afkSince))) end)

    _L.label("BTK/BJ", "All-World BTK / BJ (Backpack Chandeliers, NO Magplant). Guided Setup saves per world.")
    _L.button("BTK/BJ", "GUIDED SETUP (punch tiles)", function() _L.BK.setupStart() end, 240)
    _L.button("BTK/BJ", "Next / skip", function() _L.BK.setupNext() end, 115)
    _L.button("BTK/BJ", "Cancel setup", function() _L.BK.setupCancel() end, 115)
    _L.button("BTK/BJ", "Export world layout", function() _L.BK.exportWorld() end, 180)
    _L.live("BTK/BJ", function()
        return _L.BK.setupText()
            .. "\nCenter: (" .. _L.cfg.BTKCenterX .. "," .. _L.cfg.BTKCenterY .. ")  Pull P1: (" .. _L.cfg.BTKSpot1X .. "," .. _L.cfg.BTKSpot1Y .. ")  P2: (" .. _L.cfg.BTKSpot2X .. "," .. _L.cfg.BTKSpot2Y .. ")"
            .. "\nBet P1: " .. _L.btkListText("BTKBet1List") .. "   Bet P2: " .. _L.btkListText("BTKBet2List")
            .. "\nBreak P1: " .. _L.btkListText("BTKBreak1List") .. "   Break P2: " .. _L.btkListText("BTKBreak2List")
            .. "\nTax: " .. _L.btkListText("BTKTaxList")
    end)
    _L.rule("BTK/BJ")
    _L.combo("BTK/BJ", "Mode", { "BTK", "BJ (Stop & Go)" }, function() return _L.cfg.BTKMode end, function(i)
        if _L.S.btk.auto.on or _L.S.btk.busy then _L.notify("`cStop auto host before switching mode.")
        else _L.Config.set("BTKMode", i); _L.S.btk.m = nil; _L.notify("Enabled " .. (i == 2 and "BJ" or "BTK") .. " Mode") end
    end)
    _L.combo("BTK/BJ", "Chandelier tiles (1 or 3)", { "1 tile (BTK places 3x)", "3 tiles (BTK places 1x each)" },
        function() return _L.cfg.BTKChandTiles == 1 and 1 or 2 end,
        function(i)
            if _L.S.btk.auto.on or _L.S.btk.busy then _L.notify("`cStop auto host before changing tile count.")
            else _L.Config.set("BTKChandTiles", i == 1 and 1 or 3); _L.notify("Chandelier tiles set to " .. _L.cfg.BTKChandTiles) end
        end)
    _L.combo("BTK/BJ", "Tax percent", { "0%", "1%", "2%", "3%", "4%", "5%", "6%", "7%", "8%", "9%", "10%" },
        function() return math.min(_L.cfg.BTKTaxPct, 10) + 1 end, function(i) _L.Config.set("BTKTaxPct", i - 1) end)
    _L.combo("BTK/BJ", "Tax drop share", { "0%", "25%", "50%", "75%", "100%" },
        function() return math.floor(_L.cfg.BTKTaxShare / 25) + 1 end, function(i) _L.Config.set("BTKTaxShare", (i - 1) * 25) end)
    _L.combo("BTK/BJ", "Break timeout", { "60s", "90s", "120s", "180s", "300s", "600s" },
        function() local v = { 60, 90, 120, 180, 300, 600 }; for i, n in ipairs(v) do if n >= _L.cfg.BTKAutoTimeout then return i end end return 2 end,
        function(i) _L.Config.set("BTKAutoTimeout", ({ 60, 90, 120, 180, 300, 600 })[i]) end)
    _L.input("BTK/BJ", "Join word (Full Auto)", _L.cfg.BTKJoinWord, function(v) if _L.trim(v) ~= "" then _L.Config.set("BTKJoinWord", _L.trim(v)) end end)
    _L.input("BTK/BJ", "BJ stop/go wait (s)", _L.cfg.BTKStopWait, function(v) if tonumber(v) then _L.Config.set("BTKStopWait", v) end end)
    _L.input("BTK/BJ", "Telephone # (DL->BGL)", _L.cfg.BTKPhone, function(v) if tonumber(v) then _L.Config.set("BTKPhone", v) end end)
    _L.checkbox("BTK/BJ", "Gem Pop (chat/bubble)", function() return _L.cfg.GemPop end, function(v) _L.Config.set("GemPop", v); GP.last, GP.announced, GP.changedAt = {}, {}, {} end)
    _L.rule("BTK/BJ")
    _L.button("BTK/BJ", "Start / stop AUTO HOST (no pull)", function() if _L.S.btk.auto.on then _L.BK.autoStop() else _L.BK.autoStart(false) end end, 260)
    _L.button("BTK/BJ", "Start / stop FULL AUTO (pulls)", function() if _L.S.btk.auto.on then _L.BK.autoStop() else _L.BK.autoStart(true) end end, 260)
    _L.button("BTK/BJ", "Free both seats", function() _L.commands.btkkick("") end, 160)
    _L.button("BTK/BJ", "Take bets", function() _L.BK.take() end, 150)
    _L.button("BTK/BJ", "Chandeliers / Next", function() _L.commands.btkchand("") end, 160)
    _L.button("BTK/BJ", "BJ: GO (break)", function() _L.BK.bjGo() end, 150)
    _L.button("BTK/BJ", "BJ: STOP (stand)", function() _L.BK.bjStop() end, 150)
    _L.button("BTK/BJ", "Check gems", function() _L.BK.check() end, 150)
    _L.button("BTK/BJ", "Drop prize & reset", function() _L.BK.drop() end, 160)
    _L.button("BTK/BJ", "Reset round", function() _L.BK.resetRound() end, 150)
    _L.button("BTK/BJ", "Buy 250 Chands (SHOPY)", function() BUY.start() end, 200)
    _L.live("BTK/BJ", function()
        local a, b = _L.S.btk.auto, _L.S.btk
        return string.format("%s\nAuto: %s | Prize: %s | Winner: %s%s\nChands: %s",
            _L.BK.bjStatusText(),
            a.on and ("RUNNING (" .. a.phase .. ")") or "off",
            _L.BK.fmt(b.prize or 0), tostring(b.winner or "-"), b.busy and " (working...)" or "",
            _L.chandText())
    end)

    _L.label("Magplant", "Counts the stock of every Magplant in the current world.")
    _L.button("Magplant", "Scan world", _L.startMagScan)
    _L.button("Magplant", "Stop scan", function() _L.S.mag.running = false end)
    _L.live("Magplant", function() return "Progress: " .. _L.S.mag.progress end)
    _L.live("Magplant", function() return _L.S.mag.report end)

    _L.label("Casino", "Spin reader: labels 'spun the wheel' results and flags typed (fake) spins. Display only.")
    _L.combo("Casino", "Mode", _L.CASINO_MODES, function() return _L.cfg.CasinoMode + 1 end, function(i) _L.Config.set("CasinoMode", i - 1) end)
    _L.checkbox("Casino", "Long spin (all readers in the bubble)", function() return _L.cfg.CasinoLong end, function(v) _L.Config.set("CasinoLong", v) end)
    _L.combo("Casino", "Short spin layout (/sspin)", { "Result (spin)", "(spin) Result" }, function() return _L.cfg.CasinoFormat end, function(i) _L.Config.set("CasinoFormat", i) end)
    _L.checkbox("Casino", "Echo spins to console", function() return _L.cfg.CasinoEcho end, function(v) _L.Config.set("CasinoEcho", v) end)
    _L.live("Casino", function() return _L.stripColor(_L.casinoStats()) .. "\n" .. _L.stripColor(_L.casinoLast()) end)
    _L.combo("Casino", "Lewa multiplier", { "x5", "x6", "x7" }, function() return _L.cfg.CasinoLewaMulti - 4 end, function(i) _L.Config.set("CasinoLewaMulti", i + 4) end)
    _L.live("Casino", function() return "Recent spins:\n" .. _L.logText("Casino", 8) end)
    _L.label("Casino", "Host tools are in the BTK/BJ section.")

    _L.label("Auto Spam", "Sends your own messages in turn. Minimum interval 2 seconds.")
    _L.checkbox("Auto Spam", "Auto-Spam", function() return _L.cfg.SpamEnabled end, function(v) _L.setSpam(v) end)
    _L.input("Auto Spam", "Interval (ms)", _L.cfg.SpamInterval, function(v) _L.Config.set("SpamInterval", v) end)
    local spamBox = _L.input("Auto Spam", "New message", "", function() end)
    _L.button("Auto Spam", "Add message", function()
        local c = UI.Get(spamBox); local t = _L.trim(tostring(c and c.value or ""):gsub("|", " "))
        if t ~= "" then local l = _L.spamList(); l[#l + 1] = t; _L.setSpamList(l) end end)
    _L.button("Auto Spam", "Remove last message", function() local l = _L.spamList(); table.remove(l); _L.setSpamList(l) end)
    _L.button("Auto Spam", "Clear all messages", function() _L.setSpamList({}) end)
    _L.live("Auto Spam", function()
        local l = _L.spamList(); local rows = {}
        for i, t in ipairs(l) do rows[#rows + 1] = i .. ". " .. t end
        return #rows > 0 and table.concat(rows, "\n") or "No messages yet." end)

    _L.label("Broadcast", "Super Broadcast (SB)")
    _L.button("Broadcast", "Open Auto SB", function() SHIFTSB.open() end, 105)
    _L.rule("Broadcast")
    _L.label("Broadcast", "Super Duper Broadcast (SDB, needs a Megaphone)")
    _L.input("Broadcast", "SDB line 1", _L.cfg.SDBLine1, function(v) _L.Config.set("SDBLine1", v) end)
    _L.input("Broadcast", "SDB line 2", _L.cfg.SDBLine2, function(v) _L.Config.set("SDBLine2", v) end)
    _L.input("Broadcast", "SDB line 3", _L.cfg.SDBLine3, function(v) _L.Config.set("SDBLine3", v) end)
    _L.input("Broadcast", "SDB amount", _L.cfg.SDBMax, function(v) _L.Config.set("SDBMax", v) end)
    _L.input("Broadcast", "Extra timer (minutes)", _L.cfg.SDBExtraTimer, function(v) _L.Config.set("SDBExtraTimer", v) end)
    _L.button("Broadcast", "Start SDB", function() _L.startSDB(false) end, 105)
    _L.button("Broadcast", "Stop SDB", _L.stopSDB, 105)
    _L.button("Broadcast", "Reset SDB", _L.resetSDB, 105)
    _L.live("Broadcast", function() return string.format("SDB: %s  %d / %d", _L.S.sdb.running and "running" or "idle", _L.S.sdb.count, _L.cfg.SDBMax) end)

    _L.live("World", function()
        local ok, w = pcall(GetWorld)
        if not ok or type(w) ~= "table" or (w.name or "") == "" then return "Not in a world." end
        local out = { "World: " .. tostring(w.name),
            string.format("Size: %s x %s  (%s tiles, %s objects)", tostring(w.width), tostring(w.height),
                tostring(w.tilecount), tostring(w.objectcount)) }
        local okp, players = pcall(Client.GetPlayers)
        if okp and type(players) == "table" then
            out[#out + 1] = "Players (" .. #players .. "):"
            for i, p in ipairs(players) do
                if i > 12 then out[#out + 1] = "..."; break end
                out[#out + 1] = string.format("  %s  (net %s)", _L.cleanName(p.name), tostring(p.netid))
            end
        end
        local oko, objs = pcall(Client.GetObjects)
        if oko and type(objs) == "table" then out[#out + 1] = "Dropped objects: " .. #objs end
        return table.concat(out, "\n") end)

    _L.live("Logs", function() return _L.stripColor(_L.ledgerSummary()) end)
    _L.live("Logs", function()
        local out = {}
        for _, line in ipairs(_L.ledgerLines("", "")) do if line:sub(1, 2) == "  " then out[#out + 1] = _L.stripColor(line) end end
        return #out > 0 and table.concat(out, "\n") or "No drops or collections yet."
    end)
    _L.combo("Logs", "Category", _L.LOG_ORDER, function() for i, c in ipairs(_L.LOG_ORDER) do if c == _L.logCategory then return i end end return 1 end, function(i) _L.logCategory = _L.LOG_ORDER[i] or "General"; _L.S.logDirty = true end)
    _L.button("Logs", "Clear all logs", function() for k in pairs(_L.LOGS) do _L.LOGS[k] = {} end; _L.ledgerReset(); _L.S.logDirty = true end, 160)
    _L.live("Logs", function() return _L.logText(_L.logCategory, 14) end)

    _L.label("Settings", "Settings are saved to your Discord bot server (auto-saves 5 s after a change). Without it they last for this run only.")
    _L.live("Settings", function() return _L.CLOUD.status end)
    _L.button("Settings", "Save settings now", function() _L.CLOUD.run("save") end, 200)
    _L.button("Settings", "Load saved settings", function() _L.CLOUD.run("load") end, 200)
    _L.checkbox("Settings", "Show panel on start", function() return _L.cfg.ShowWindow end, function(v) _L.Config.set("ShowWindow", v) end)
    _L.button("Settings", "Reset all settings to defaults", function()
        _L.Config.reset()
        for _, t in ipairs(_L.GENERAL) do if t.apply then pcall(t.apply, false) end end
        _L.notify("Settings reset. Reopen the panel to refresh the controls.") end)
    _L.rule("Settings")
    _L.live("Settings", function() return "Authorization: " .. _L.S.authStatus end)
    _L.live("Settings", function() return "Last error: " .. (_L.LOGS.Errors[1] and _L.LOGS.Errors[1].msg or "none") end)

    _L.label("Info", _L.SHIFT.name .. " - " .. _L.SHIFT.edition)
    _L.label("Info", "Version " .. _L.SHIFT.version .. "   |   " .. _L.SHIFT.api)
    _L.live("Info", function() return "Authorization: " .. _L.S.authStatus end)
    _L.rule("Info")
    _L.label("Info", "Feature status:")
    _L.label("Info", table.concat({
        "Supported: commands, general toggles, wrench, donate, trade, telephone, text & skin,",
        "calculator, item database, auto fish (experimental), auto pull, AFK, magplant scan,",
        "world info, logs.",
        "Also available: Auto Surgery (/surg), Magplant scan (/magscan), Stop All (/stopall).",
        "Also supported: casino long spin reader (Reme/Leme/Qeme/Lewa/Ceme, /sspin for short), Auto Spam, SB and SDB, and /logs (drops and collection ledger).",
        "BTK / BJ host tools: available (tiles are set from your current tile).",
        "No CGT equivalent: Anti-Lag particles, Night Vision, Anti-Portal, config file persistence.",
    }, "\n"))
    _L.label("Info", "Privacy: the only network request is the whitelist check. Logs and settings stay local.")
end

function _L.updateLiveText()
    for id, d in pairs(_L.dynamic) do
        if d.section == _L.S.section then
            local ok, text = pcall(d.fn)
            if ok then UI.Set(id, { text = tostring(text) }) end
        end
    end
end

function _L.drawOverlay()
    local okS, screen = pcall(Client.GetScreen)
    if not okS or type(screen) ~= "table" then return end
    local c, d = _L.SHIFT.crimson, _L.SHIFT.darkRed
    Render.Begin()
    Render.Rect({ x = 0, y = 0, x2 = screen.width, y2 = 4, filled = true, r = c.r, g = c.g, b = c.b, a = 255 })
    Render.Rect({ x = 12, y = 12, x2 = 246, y2 = 44, filled = true, r = _L.SHIFT.charcoal.r, g = _L.SHIFT.charcoal.g, b = _L.SHIFT.charcoal.b, a = 215 })
    Render.Rect({ x = 12, y = 12, x2 = 18, y2 = 44, filled = true, r = c.r, g = c.g, b = c.b, a = 255 })
    local tx = 28
    if _L.MENU.assets.logo then
        Render.Image({ x = 22, y = 14, x2 = 42, y2 = 42, file = _L.MENU.LOGO })
        tx = 50
    end
    Render.Text({ x = tx, y = 16, text = "SHIFT", r = c.r, g = c.g, b = c.b, a = 255 })
    local status = _L.S.authorized and "CGT  |  AUTHORIZED" or "CGT  |  LOCKED"
    Render.Text({ x = tx, y = 29, text = status, r = _L.SHIFT.grey.r, g = _L.SHIFT.grey.g, b = _L.SHIFT.grey.b, a = 255 })
    if _L.S.afkSince ~= 0 then
        Render.Rect({ x = 252, y = 12, x2 = 312, y2 = 44, filled = true, r = d.r, g = d.g, b = d.b, a = 230 })
        Render.Text({ x = 262, y = 22, text = "AFK", r = 255, g = 255, b = 255, a = 255 })
    end

    if _L.S.authorized and _L.cfg.GemTileOverlay and Client.WorldToScreen then
        local totals = {}
        for _, o in ipairs(_L.objectsList()) do
            if o and o.id == 112 and o.pos then
                local tx = math.floor(o.pos.x / 32)
                local ty = math.floor(o.pos.y / 32)
                local key = tx * 65536 + ty
                local entry = totals[key]
                if entry then
                    entry.n = entry.n + (tonumber(o.amount) or 0)
                else
                    totals[key] = { x = tx, y = ty, n = tonumber(o.amount) or 0 }
                end
            end
        end
        local drawn = 0
        for _, e in pairs(totals) do
            if e.n > 0 then
                local okW, sx, sy = pcall(Client.WorldToScreen, e.x * 32 + 16, e.y * 32 + 16)
                if okW and sx and sy and sx >= -40 and sx <= screen.width + 40 and sy >= -40 and sy <= screen.height + 40 then
                    local txt = e.n >= 1000 and _L.fmtNum(e.n) or tostring(e.n)
                    local hw = math.max(12, math.floor(#txt * 3.8 + 5))
                    Render.Rect({ x = sx - hw, y = sy - 9, x2 = sx + hw, y2 = sy + 9, filled = true, r = 18, g = 20, b = 26, a = 220 })
                    Render.Rect({ x = sx - hw, y = sy - 9, x2 = sx + hw, y2 = sy + 9, filled = false, thickness = 1, r = 255, g = 215, b = 60, a = 245 })
                    Render.Text({ x = sx - math.floor(#txt * 3.4), y = sy - 6, text = txt, r = 255, g = 238, b = 95, a = 255 })
                    drawn = drawn + 1
                    if drawn >= 150 then break end
                end
            end
        end
    end

    Render.Present()
end

function _L.registerHook(event, name, fn)
    Script.Off(event, name)
    Script.On(event, name, fn)
    _L.S.hooks[#_L.S.hooks + 1] = { event = event, name = name }
end

function _L.onUI(id, event, value)
    if id == "shift_nav" and event == "change" then
        local idx = math.floor(tonumber(value) or 1)
        if _L.SECTIONS[idx] then _L.setSection(_L.SECTIONS[idx]); _L.S.lastRefresh = 0 end
        return
    end
    if id == _L.WIN and event == "close" then _L.Config.set("ShowWindow", false); return end
    if id == "shift_retry" and event == "click" then _L.S.retryAuth = true; return end
    local handler = _L.ui.handlers[id]
    if handler then
        local ok, err = pcall(handler, event, value)
        if not ok then _L.addLog("Errors", "UI " .. id .. ": " .. tostring(err)) end
    end
end

function _L.cleanup()
    if _L.CLOUD and _L.CLOUD.dirty and _L.S.authorized then pcall(_L.CLOUD.push, true, 3000) end
    if _L.S.btk and _L.S.btk.ch then _L.S.btk.ch.active = false end
    if _L.S.btk and _L.S.btk.auto then _L.S.btk.auto.on = false end
    if BUY then BUY.active = false end
    if PFX then PFX.stop(true) end
    _L.COLLECT.reset(); _L.TEL.autoUntil = 0; _L.ZM.restoreAll(); _L.SPD.restore()
    _L.S.fish.enabled, _L.S.mag.running = false, false
    _L.cfg.SpamEnabled, _L.S.sb.running, _L.S.sdb.running = false, false, false
    pcall(SHIFTSB.stop)
    _L.setAfk(false)
    for _, t in ipairs(_L.GENERAL) do if t.apply and _L.cfg[t.key] then pcall(t.apply, false) end end
    for _, h in ipairs(_L.S.hooks) do pcall(Script.Off, h.event, h.name) end
    pcall(Script.Off, "OnUI", "shiftsb_ui")
    pcall(Script.Off, "OnVariant", "shiftsb_watch")
    _L.S.hooks = {}
    pcall(UI.Clear)
    pcall(Render.Clear)
    pcall(Proton.Clear)
    _L.say("`4Shift Proxy unloaded.")
end

_L.CLOUD = {
    dirty = false, dirtyAt = 0, loading = false, busyUntil = 0, uid = nil,
    status = "Cloud settings: not configured (set cloudUrl and cloudSecret at the top of the script)",
    NOSAVE = { ShowWindow = true, SpamEnabled = true, AutoPull = true, DonateMode = true, WrenchMode = true,
               TeleMode = true, GhostFly = true, TilePrediction = true, IndexedSprites = true, FrameCounter = true },
}
do
    local C = _L.CLOUD
    local function enc(v) return (tostring(v):gsub("[^%w%-%._~]", function(c) return string.format("%%%02X", c:byte()) end)) end
    local function dec(v) return (tostring(v):gsub("%%(%x%x)", function(h) return string.char(tonumber(h, 16)) end)) end
    local function split(line) local t = {}; for f in (line .. "|"):gmatch("(.-)|") do t[#t + 1] = f end; return t end

    function C.enabled() return _L.SHIFT.cloudUrl ~= "" and _L.SHIFT.cloudSecret ~= "" end
    function C.userId()
        local ok, me = pcall(GetLocal)
        local uid = ok and type(me) == "table" and tonumber(me.userid or me.userID) or nil
        return (uid and uid > 0) and math.floor(uid) or nil
    end
    function C.base() return (_L.SHIFT.cloudUrl:gsub("/+$", "")) end
    function C.headers() return { Authorization = "Bearer " .. _L.SHIFT.cloudSecret, ["Content-Type"] = "text/plain" } end

    function C.encode()
        local lines, keys = { "v|1" }, {}
        for k in pairs(_L.SCHEMA) do if not C.NOSAVE[k] then keys[#keys + 1] = k end end
        table.sort(keys)
        for _, k in ipairs(keys) do lines[#lines + 1] = "s|" .. k .. "|" .. enc(_L.cfg[k]) end
        local worlds = {}
        for wk in pairs(_L.S.btkWorlds or {}) do worlds[#worlds + 1] = wk end
        table.sort(worlds)
        for _, wk in ipairs(worlds) do
            for _, k in ipairs(_L.BK.KEYS) do
                local v = _L.S.btkWorlds[wk][k]
                if v ~= nil then lines[#lines + 1] = "w|" .. enc(wk) .. "|" .. k .. "|" .. enc(v) end
            end
        end
        return table.concat(lines, "\n")
    end

    function C.touch(key)
        if C.loading or not _L.S or not _L.S.authorized or C.NOSAVE[key] or not _L.SCHEMA[key] then return end
        C.dirty, C.dirtyAt = true, Script.GetTime()
    end

    function C.push(manual, timeoutMs)
        if not C.enabled() then return false, "Cloud settings are not configured." end
        local uid = C.userId()
        if not uid then return false, "Could not read your account ID." end
        pcall(_L.BK.saveWorld)
        local url, body = C.base() .. "/settings/" .. uid, C.encode()
        if manual then
            local ok, r = pcall(MakeRequest, url, "PUT", C.headers(), body, timeoutMs or 8000)
            if not ok or type(r) ~= "table" then C.status = "Cloud save failed: server unreachable"; return false, C.status end
            if r.status == 403 then C.status = "Cloud save refused: no active CGT license for this account"; return false, C.status end
            if r.status == 0 then C.status = "Cloud save failed: no response from server (" .. tostring(r.errorMessage or r.error or "unknown") .. ")"; return false, C.status end
            if r.status ~= 200 and r.status ~= 204 then C.status = "Cloud save failed: HTTP " .. tostring(r.status); return false, C.status end
            C.dirty, C.status = false, "Cloud settings saved " .. _L.clockUTC() .. " UTC"
            return true, C.status
        end
        local secret = _L.SHIFT.cloudSecret
        local queued = RunThread(function()
            local r = MakeRequest(url, "PUT", { Authorization = "Bearer " .. secret, ["Content-Type"] = "text/plain" }, body, 8000)
            if r.status ~= 200 and r.status ~= 204 then Log("Shift cloud auto-save failed: HTTP " .. tostring(r.status) .. " " .. tostring(r.errorMessage)) end
        end, "Shift cloud save")
        if queued then C.busyUntil = Script.GetTime() + 8000; C.dirty = false; C.status = "Cloud settings auto-saved " .. _L.clockUTC() .. " UTC" end
        return queued and true or false, C.status
    end

    function C.pull()
        if not C.enabled() then return false, "Cloud settings are not configured." end
        local uid = C.userId()
        if not uid then return false, "Could not read your account ID." end
        local ok, r = pcall(MakeRequest, C.base() .. "/settings/" .. uid, "GET", C.headers(), "", 8000)
        if not ok or type(r) ~= "table" then C.status = "Cloud load failed: server unreachable"; return false, C.status end
        if r.status == 0 then C.status = "Cloud load failed: no response from server (" .. tostring(r.errorMessage or r.error or "unknown") .. ")"; return false, C.status end
        if r.status == 404 then C.status = "Cloud settings: nothing saved yet for this account"; return true, C.status end
        if r.status == 403 then C.status = "Cloud settings: this account has no active CGT license on the bot"; return false, C.status end
        if r.status == 401 then C.status = "Cloud settings: wrong cloudSecret"; return false, C.status end
        if r.status ~= 200 or type(r.content) ~= "string" then C.status = "Cloud load failed: HTTP " .. tostring(r.status); return false, C.status end
        local validW = {}; for _, k in ipairs(_L.BK.KEYS) do validW[k] = true end
        local n = 0
        C.loading = true
        local okp, err = pcall(function()
            for line in r.content:gmatch("[^\r\n]+") do
                local f = split(line)
                if f[1] == "s" and f[2] and _L.SCHEMA[f[2]] and not C.NOSAVE[f[2]] then
                    _L.Config.set(f[2], dec(f[3] or "")); n = n + 1
                elseif f[1] == "w" and f[2] and f[3] and validW[f[3]] then
                    local wk = dec(f[2])
                    if #wk > 0 and #wk <= 64 then
                        _L.S.btkWorlds[wk] = _L.S.btkWorlds[wk] or {}
                        _L.S.btkWorlds[wk][f[3]] = dec(f[4] or "")
                    end
                end
            end
        end)
        C.loading = false
        if not okp then C.status = "Cloud load failed: " .. tostring(err); return false, C.status end
        pcall(_L.AP.loadNames)
        C.dirty, C.status = false, "Cloud settings loaded (" .. n .. " values) " .. _L.clockUTC() .. " UTC"
        return true, C.status
    end

    function C.run(kind)
        C.status = "Cloud settings: " .. (kind == "save" and "saving..." or "loading...")
        _L.queueJob(0, function()
            local ok, m
            if kind == "save" then ok, m = C.push(true)
            else
                ok, m = C.pull()
                if ok then pcall(_L.BK.onWorld) end
            end
            _L.say((ok and "`2" or "`4") .. tostring(m))
        end)
    end

    function C.tick(now)
        if not C.dirty or C.loading or not C.enabled() or not _L.S.authorized then return end
        if now - C.dirtyAt < 5000 or now < C.busyUntil then return end
        C.push(false)
    end

    function C.startup()
        if not C.enabled() then return end
        local _, msg = C.pull()
        _L.say(msg)
        _L.addLog("General", msg)
    end
end

_L.registerCommand("cloud", "/cloud save|load|status", "Save/load your settings on the Discord bot server.", function(a)
    local sub, rest = _L.trim(a):match("^(%S*)%s*(.-)$")
    sub = (sub or ""):lower()
    if sub == "save" or sub == "load" then _L.CLOUD.run(sub); return end
    _L.say("`2" .. tostring(_L.CLOUD.status))
end)

_L.say("Starting " .. _L.SHIFT.name .. " " .. _L.SHIFT.edition .. " v" .. _L.SHIFT.version .. "...")
_L.registerHook("OnUI", "shift_ui", _L.onUI)

UI.Window("shift_lock", { title = "SHIFT PROXY  |  " .. _L.SHIFT.edition, x = 20, y = 70, width = 380, height = 150 })
UI.Create("text", "shift_lock_status", { parent = "shift_lock", text = "Authorization: " .. _L.S.authStatus })
UI.Create("button", "shift_retry", { parent = "shift_lock", text = "Retry verification", width = 200 })
_L.drawOverlay()

while not _L.S.authorized and not _L.S.unloaded do
    local ok, status = _L.verifyWhitelist()
    _L.S.authStatus = status
    UI.Set("shift_lock_status", { text = "Authorization: " .. status })
    _L.drawOverlay()
    if ok then
        _L.S.authorized = true; _L.SAY.console = false
        _L.COLLECT.enterWorld()
        _L.AP.loadNames()
    else
        _L.say("`4Access not granted: " .. status)
        _L.S.retryAuth = false
        while not _L.S.retryAuth and not _L.S.unloaded do Sleep(250) end
    end
end

if _L.S.unloaded then _L.cleanup(); KillMe(); return end

UI.Remove("shift_lock")
_L.CLOUD.startup()
_L.buildUI()
_L.showWindow(_L.cfg.ShowWindow)
_L.setSection("Welcome")

_L.registerHook("OnSendPacket",            "shift_send", _L.onSendPacket)
_L.registerHook("OnSendPacketRaw",         "shift_raw",  _L.onSendPacketRaw)
_L.registerHook("OnVariant",               "shift_var",  _L.onVariant)
_L.registerHook("OnInput",                 "shift_input", function(kind, sx, sy)
    _L.WR.onInput(kind, sx, sy)
    pfTap(kind, sx, sy)
end)
_L.registerHook("OnWorldChanged",          "shift_world", function(current)
    _L.COLLECT.enterWorld()
    _L.queueJob(0, function() _L.BK.onWorld(current) end)
end)
pcall(_L.BK.onWorld)
_L.registerHook("OnDialogResult",          "shift_dlg",  function(text) pcall(_L.MENU.handle, text) end)
_L.registerHook("OnProtonResult",          "shift_assets", _L.MENU.onProton)
_L.MENU.probe()
_L.registerHook("ProcessTankUpdatePacket", "shift_tank", _L.onTankUpdate)

_L.say("`2Authorized. `wType `b/shift `wfor the menu, `b/shifthelp `wfor all commands, `b/imgui `wfor the classic panel, `b/stopall `wto stop everything.")
_L.OUT.send("Injected Shift Proxy")
_L.addLog("General", "Shift Proxy " .. _L.SHIFT.edition .. " started.")

while not _L.S.unloaded do
    Sleep(25)
    local now = Script.GetTime()
    pcall(_L.tilePos)

    do
        local due, kept, n = {}, 0, #_L.jobs
        for i = 1, n do
            local j = _L.jobs[i]
            if now >= j.at then due[#due + 1] = j else kept = kept + 1; _L.jobs[kept] = j end
        end
        for i = kept + 1, n do _L.jobs[i] = nil end
        for _, job in ipairs(due) do
            local ok, err = pcall(job.fn)
            if not ok then _L.addLog("Errors", "Queued action failed: " .. tostring(err)) end
        end
    end

    local okB, errB = pcall(function() _L.spamTick(now); _L.broadcastTick(now) end)
    if not okB then _L.addLog("Errors", "Spam/Broadcast: " .. tostring(errB)); _L.cfg.SpamEnabled = false; _L.S.sb.running = false; _L.S.sdb.running = false end
    local okS, errS = pcall(SHIFTSB.loop)
    if not okS then _L.addLog("Errors", "Auto SB: " .. tostring(errS)); SHIFTSB.stop() end
    local okF, errF = pcall(_L.fishTick, now)
    if not okF then _L.addLog("Errors", "Auto Fish: " .. tostring(errF)); _L.S.fish.enabled = false end
    pcall(_L.antiDcTick, now)
    pcall(_L.OUT.pump)
    pcall(_L.COLLECT.pump)
    pcall(_L.SPD.tick)
    pcall(_L.BK.autoTick, now)
    pcall(_L.BK.bj21Tick, now)
    pcall(PFX.tick, now)
    pcall(GP.tick, now)
    pcall(_L.CLOUD.tick, now)
    pcall(_L.showXYTick)
    local okM, errM = pcall(_L.magTick, now)
    if not okM then _L.addLog("Errors", "Magplant: " .. tostring(errM)); _L.S.mag.running = false end

    if now - _L.S.lastRefresh > 500 then
        _L.S.lastRefresh = now
        _L.updateLiveText()
        _L.S.logDirty = false
    end
    if now - _L.S.lastRender > 120 then
        _L.S.lastRender = now
        _L.drawOverlay()
    end
end

_L.cleanup()
KillMe()

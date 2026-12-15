RareMonDrop = {}

require("Envir/QuestDiary/config/VarCfg.lua")
local Cfg = require("Envir/QuestDiary/game_config/cfgcsv/RareMonDropCfg.lua")

local TIER_COUNT = 4
local RATE_SCALE = 1000000

local function logPrint(msg)
    if tonumber(Cfg.enableLog) == 1 then
        LOGPrint("[RareMonDrop] " .. tostring(msg))
    end
end

local function getTodayYmd()
    return os.date("%Y%m%d")
end

local function countOnlinePlayers()
    local n = 0
    local list = getplaylist()
    if not list then
        return 0
    end
    for _, _ in pairs(list) do
        n = n + 1
    end
    return n
end

local function countActivePlayers(curtime)
    if type(getCachedActivePlayerCount) == "function" then
        return getCachedActivePlayerCount()
    end
    local n = 0
    local list = getplaylist()
    if not list then
        return 0
    end
    for _, pid in pairs(list) do
        local lastAttackTime = gethumvar(pid, VarCfg.U_lastAttackTime) or 0
        if lastAttackTime + 10 > curtime then
            n = n + 1
        end
    end
    return n
end

local function calcDayCap(online)
    local dc = Cfg.weaponDayCap or {}
    local base = tonumber(dc.base) or 0
    local minCap = tonumber(dc.minCap) or 0
    local maxCap = tonumber(dc.maxCap) or 0
    online = tonumber(online) or 0

    local cap = base
    local step = tonumber(dc.perOnlineStep) or 0
    if step > 0 then
        local addPer = tonumber(dc.perOnlineAdd) or 1
        cap = base + math.floor(online / step) * addPer
    else
        -- 未配置 perOnlineStep 时，走旧逻辑（每 100 在线）
        local per100 = tonumber(dc.per100Online) or 1
        cap = base + math.floor(online / 100) * per100
    end

    if cap < minCap then
        cap = minCap
    end
    if maxCap > 0 and cap > maxCap then
        cap = maxCap
    end
    return cap
end

-- 跨天采样: 不要求金符, 任意玩家击杀任意怪时先调
function RareMonDrop.ensureDailyWeaponCap()
    local ymd = getTodayYmd()
    local oldYmd = gethumvar(0, VarCfg.A_RareWpnDayYmd) or ""
    if oldYmd == ymd then
        return
    end
    local online = countOnlinePlayers()
    local cap = calcDayCap(online)
    sethumvar(0, VarCfg.A_RareWpnDayYmd, ymd)
    sethumvar(0, VarCfg.G_RareWpnDayCnt, 0)
    sethumvar(0, VarCfg.G_RareWpnDayCap, cap)
    logPrint("new day cap online=" .. tostring(online) .. " cap=" .. tostring(cap))
end

local function getTierKillVar(tierId)
    if tierId == 1 then return VarCfg.G_RareWpnKill_1 end
    if tierId == 2 then return VarCfg.G_RareWpnKill_2 end
    if tierId == 3 then return VarCfg.G_RareWpnKill_3 end
    if tierId == 4 then return VarCfg.G_RareWpnKill_4 end
    return nil
end

local function getTierNeedVar(tierId)
    if tierId == 1 then return VarCfg.G_RareWpnNeed_1 end
    if tierId == 2 then return VarCfg.G_RareWpnNeed_2 end
    if tierId == 3 then return VarCfg.G_RareWpnNeed_3 end
    if tierId == 4 then return VarCfg.G_RareWpnNeed_4 end
    return nil
end

local function rollWeaponNeed(curtime)
    local p = Cfg.weaponThreshold or {}
    local randMin = tonumber(p.randMin) or 1000
    local randMax = tonumber(p.randMax) or 2000
    local onlineMul = tonumber(p.onlineMul) or 0.4
    local onlineBase = tonumber(p.onlineBase) or 1
    local active = countActivePlayers(curtime)
    local need = math.floor(math.random(randMin, randMax) * (active * onlineMul + onlineBase))
    if need < 1 then
        need = 1
    end
    return need
end

local function ensureTierNeed(tierId, curtime)
    local needVar = getTierNeedVar(tierId)
    if not needVar then
        return 0
    end
    local need = tonumber(gethumvar(0, needVar)) or 0
    if need <= 0 then
        need = rollWeaponNeed(curtime)
        sethumvar(0, needVar, need)
    end
    return need
end

local function pickPoolItem(pool)
    if type(pool) ~= "table" or #pool == 0 then
        return nil
    end
    local row = RandItemByWeightStrEx(pool, "w")
    if not row then
        return nil
    end
    return row.name
end

local function getWeaponTier(monLv)
    monLv = tonumber(monLv) or 0
    local tiers = Cfg.weaponTiers
    if type(tiers) ~= "table" then
        return nil
    end
    for i = 1, #tiers do
        local t = tiers[i]
        if t then
            local minLv = tonumber(t.minLv) or 0
            local maxLv = tonumber(t.maxLv) or 0
            if monLv >= minLv and monLv <= maxLv then
                return t
            end
        end
    end
    return nil
end

local function isLevelDiffOk(actor, mon)
    local diff = tonumber(Cfg.levelDiff) or 5
    local atkLevel = level(actor)
    local defLevel = level(mon)
    return atkLevel <= defLevel + diff
end

local function tryWeaponDrop(actor, mon, curtime)
    local monLv = level(mon)
    local tier = getWeaponTier(monLv)
    if not tier then
        return false
    end
    if not isLevelDiffOk(actor, mon) then
        return false
    end

    local tierId = tonumber(tier.id) or 0
    if tierId < 1 or tierId > TIER_COUNT then
        return false
    end

    local killVar = getTierKillVar(tierId)
    local needVar = getTierNeedVar(tierId)
    if not killVar or not needVar then
        return false
    end

    local dayCnt = tonumber(gethumvar(0, VarCfg.G_RareWpnDayCnt)) or 0
    local dayCap = tonumber(gethumvar(0, VarCfg.G_RareWpnDayCap)) or 1
    if dayCnt >= dayCap then
        return false
    end

    local kill = tonumber(gethumvar(0, killVar)) or 0
    kill = kill + 1
    sethumvar(0, killVar, kill)

    local need = ensureTierNeed(tierId, curtime)
    if kill < need then
        return false
    end

    if not getJinFu(actor) then
        logPrint("weapon ready but no jinfu tier=" .. tostring(tierId))
        return false
    end

    local itemName = pickPoolItem(tier.pool)
    if not itemName or itemName == "" then
        return false
    end

    addmondrop(mon, itemName .. "#1")
    sethumvar(0, killVar, 0)
    sethumvar(0, VarCfg.G_RareWpnDayCnt, dayCnt + 1)
    logPrint("weapon drop " .. itemName .. " tier=" .. tostring(tierId) .. " killer=" .. tostring(username(actor)))
    return true
end

local function getItemDayCntVar(tierId)
    if tierId == 1 then return VarCfg.U_RareItemDayCnt_1 end
    if tierId == 2 then return VarCfg.U_RareItemDayCnt_2 end
    if tierId == 3 then return VarCfg.U_RareItemDayCnt_3 end
    if tierId == 4 then return VarCfg.U_RareItemDayCnt_4 end
    if tierId == 5 then return VarCfg.U_RareItemDayCnt_5 end
    return nil
end

local function getItemPityVar(tierId)
    if tierId == 1 then return VarCfg.U_RareItemPity_1 end
    if tierId == 2 then return VarCfg.U_RareItemPity_2 end
    if tierId == 3 then return VarCfg.U_RareItemPity_3 end
    if tierId == 4 then return VarCfg.U_RareItemPity_4 end
    if tierId == 5 then return VarCfg.U_RareItemPity_5 end
    return nil
end

local function getItemTier(monLv)
    monLv = tonumber(monLv) or 0
    local tiers = (Cfg.item and Cfg.item.tiers) or nil
    if type(tiers) ~= "table" then
        return nil
    end
    for i = 1, #tiers do
        local t = tiers[i]
        if t then
            local minLv = tonumber(t.minLv) or 0
            local maxLv = tonumber(t.maxLv) or 0
            if monLv >= minLv and monLv <= maxLv then
                return t
            end
        end
    end
    return nil
end

local function ensureItemDaily(actor)
    local ymd = getTodayYmd()
    local oldYmd = tostring(gethumvar(actor, VarCfg.U_RareItemDayYmd) or "")
    if oldYmd == ymd then
        return
    end

    local ic = Cfg.item or {}
    local tiers = ic.tiers or {}
    for i = 1, #tiers do
        local t = tiers[i]
        local tierId = tonumber(t and t.id) or 0
        local pityVar = getItemPityVar(tierId)
        local cntVar = getItemDayCntVar(tierId)
        if pityVar then
            local pity = tonumber(gethumvar(actor, pityVar)) or 0
            if tonumber(t.pityHalfOnNewDay) == 1 then
                pity = math.floor(pity / 2)
            else
                pity = 0
            end
            sethumvar(actor, pityVar, pity)
        end
        if cntVar then
            sethumvar(actor, cntVar, 0)
        end
    end

    sethumvar(actor, VarCfg.U_RareItemDayYmd, ymd)
    sethumvar(actor, VarCfg.U_RareItemDayCnt, 0)
end

local function tryItemDrop(actor, mon)
    local ic = Cfg.item or {}
    local monLv = level(mon)
    local tier = getItemTier(monLv)
    if not tier then
        return false
    end
    if not isLevelDiffOk(actor, mon) then
        return false
    end
    if not getJinFu(actor) then
        return false
    end

    ensureItemDaily(actor)

    local tierId = tonumber(tier.id) or 0
    local cntVar = getItemDayCntVar(tierId)
    local pityVar = getItemPityVar(tierId)
    if not cntVar or not pityVar then
        return false
    end

    -- 全天总上限
    local totalCnt = tonumber(gethumvar(actor, VarCfg.U_RareItemDayCnt)) or 0
    local totalLimit = tonumber(ic.totalDayLimit) or 0
    if totalLimit > 0 and totalCnt >= totalLimit then
        return false
    end

    -- 本档日上限
    local tierCnt = tonumber(gethumvar(actor, cntVar)) or 0
    local tierLimit = tonumber(tier.dayLimit) or 0
    if tierLimit > 0 and tierCnt >= tierLimit then
        return false
    end

    local pity = tonumber(gethumvar(actor, pityVar)) or 0
    local baseRate = tonumber(tier.baseRate) or 0
    local pityStep = tonumber(tier.pityStep) or 0
    local maxMul = tonumber(tier.maxMul) or 3.0
    local mul = 1 + pity * pityStep
    if mul > maxMul then
        mul = maxMul
    end
    local threshold = math.floor(baseRate * mul * RATE_SCALE)
    if threshold < 1 then
        threshold = 1
    end

    local hit = math.random(1, RATE_SCALE) <= threshold
    if not hit then
        sethumvar(actor, pityVar, pity + 1)
        return false
    end

    local itemName = pickPoolItem(ic.pool)
    if not itemName or itemName == "" then
        sethumvar(actor, pityVar, pity + 1)
        return false
    end

    addmondrop(mon, itemName .. "#1")
    sethumvar(actor, pityVar, 0)
    sethumvar(actor, cntVar, tierCnt + 1)
    sethumvar(actor, VarCfg.U_RareItemDayCnt, totalCnt + 1)
    logPrint("item drop " .. itemName .. " tier=" .. tostring(tierId) .. " killer=" .. tostring(username(actor)))
    return true
end

local function onKillMon(actor, mon, mapid, monidx)
    if not actor or not isplayer(actor) or not mon then
        return
    end

    local curtime = math.floor(utcint64now() / 1000)

    -- 关键: 先于金符判断, 任意击杀触发跨天采样
    RareMonDrop.ensureDailyWeaponCap()

    if tryWeaponDrop(actor, mon, curtime) then
        return
    end

    tryItemDrop(actor, mon)
end

GameEvent.add(EventCfg.onKillMon, onKillMon, RareMonDrop)
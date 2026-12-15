-- 经验伤害统计系统数据层：网络消息监听 + 缓存 + 事件发布
local SettingExpHarmUtil = require("FGUILayout/Setting/SettingExpHarmUtil")

-- 与伤害 U81 对齐；暖机不足 COMBAT_WARMUP_SEC 秒不显示 /分
local COMBAT_WARMUP_SEC = 10
local EXP_WINDOW_MAX_SEC = 60
local EXP_SMOOTH_OLD = 0.65
local EXP_SMOOTH_NEW = 0.35

local ExpHarmStatsData = {
    _state = {
        lastAttackTime = 0,     -- 上次攻击时间
        windowStartTime = 0,    -- 窗口开始时间
        totalPlayerDamage = 0,  -- 玩家总伤害
        totalPetDamage = 0,     -- 宠物总伤害
        smoothExpPerMin = 0,    -- 平滑后的战斗经验/分
    },
    _listeners = {},
    _tokenSeed = 0,
}

function ExpHarmStatsData.Get()
    return ExpHarmStatsData
end

function ExpHarmStatsData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function ExpHarmStatsData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function ExpHarmStatsData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

local function FormatUpgradeTimeRichText(totalSeconds)
    totalSeconds = math.ceil(totalSeconds)
    local g = "<font color='#00FF00'>"
    local ge = "</font>"
    if totalSeconds < 60 then
        return "预计" .. g .. totalSeconds .. ge .. "秒升级"
    elseif totalSeconds < 3600 then
        local m = math.floor(totalSeconds / 60)
        local s = totalSeconds % 60
        return "预计" .. g .. m .. ge .. "分" .. g .. s .. ge .. "秒升级"
    else
        local h = math.floor(totalSeconds / 3600)
        local m = math.floor((totalSeconds % 3600) / 60)
        return "预计" .. g .. h .. ge .. "时" .. g .. m .. ge .. "分升级"
    end
end

local function CalcUpgradeTimeStr(totalExpPerMin)
    local maxExp = SL:GetValue("MAXEXP") or 0
    local curExp = SL:GetValue("EXP") or 0
    if maxExp <= 0 then
        return "预计已满级"
    end
    local needExp = maxExp - curExp
    if needExp <= 0 then
        return "预计已满级"
    end
    if (totalExpPerMin or 0) <= 0 then
        return "预计--升级"
    end
    local totalSeconds = needExp / totalExpPerMin * 60
    return FormatUpgradeTimeRichText(totalSeconds)
end

function ExpHarmStatsData:GetStatsData()
    local lastAttackTime = tonumber(SL:GetValue("U", 79)) or 0
    local windowStartTime = tonumber(SL:GetValue("U", 81)) or 0
    local totalPlayerDamage = tonumber(SL:GetValue("U", 82)) or 0
    local totalPetDamage = tonumber(SL:GetValue("U", 83)) or 0

    self._state.lastAttackTime = lastAttackTime
    self._state.windowStartTime = windowStartTime
    self._state.totalPlayerDamage = totalPlayerDamage
    self._state.totalPetDamage = totalPetDamage

    local curTime = os.time()
    local winStart = windowStartTime
    if winStart <= 0 or winStart > curTime then
        winStart = curTime - EXP_WINDOW_MAX_SEC
    end
    local capStart = curTime - EXP_WINDOW_MAX_SEC
    if winStart < capStart then
        winStart = capStart
    end

    local windowSec = curTime - winStart
    if windowSec < 1 then
        windowSec = 1
    end
    if windowSec > EXP_WINDOW_MAX_SEC then
        windowSec = EXP_WINDOW_MAX_SEC
    end

    local totalExp = 0
    local expMinList = righttoppanlData:GetState().expMinList
    for i = 1, #expMinList do
        local row = expMinList[i]
        local t = row.time or 0
        if t >= winStart and t <= curTime then
            totalExp = totalExp + (row.exp or 0)
        end
    end

    local inCombat = (lastAttackTime > 0) and (curTime - lastAttackTime <= 10)
    local expReady = inCombat and (windowSec >= COMBAT_WARMUP_SEC)

    local rawExpPerMin = 0
    if totalExp > 0 then
        rawExpPerMin = math.floor(totalExp * 60 / windowSec + 0.5)
    end

    local smooth = tonumber(self._state.smoothExpPerMin) or 0
    if expReady and rawExpPerMin > 0 then
        if smooth <= 0 then
            smooth = rawExpPerMin
        else
            smooth = math.floor(smooth * EXP_SMOOTH_OLD + rawExpPerMin * EXP_SMOOTH_NEW + 0.5)
        end
        self._state.smoothExpPerMin = smooth
    end

    local times = windowSec
    if times <= 0 then
        times = 1
    end

    local playdps = math.ceil(totalPlayerDamage / times)
    local petdps = math.ceil(totalPetDamage / times)
    local expPerMin = (expReady and smooth > 0) and smooth or 0

    local totals = {
        totalPlayerDmg = playdps,
        totalPetDmg = petdps,
        expReady = expReady,
        expPerMin = expPerMin,
        upgradeTimeStr = CalcUpgradeTimeStr(expPerMin),
    }
    return totals, self._state.lastAttackTime
end

function ExpHarmStatsData:GetState()
    return self._state
end

function ExpHarmStatsData:OpenUI(data)
    self._state.smoothExpPerMin = 0
    if SettingExpHarmUtil.IsHide() then
        return
    end
    FGUI:Open("A_ExpHarm", "ExpHarmStats", {}, FGUI_LAYER.NORMAL, { destroyTime = 1 })
end

return ExpHarmStatsData
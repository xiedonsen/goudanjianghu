RankCatchUpExp = {}

require("Envir/QuestDiary/config/VarCfg.lua")

-- ==================== 经验追赶BUFF（全服里程碑解锁） ====================
RankCatchUpExp.cfg = {
    unlockNeed = 100,   -- 全服每档满100人永久解锁
    enabled = false,     -- false=关闭（不发BUFF、不计数）
    disabledTip = "【等级追赶】追赶机制尚未开启",
    tipSec = 60,        -- 升级时重复提示间隔（秒）；登录不受限
}

-- 档位：unlockLv=全服计数里程碑；maxPlayerLv=受益玩家等级上限
-- 优先级：表内越靠后越高（三档>二档>一档）
local CATCHUP_TIERS = {
    {
        unlockLv = 60,
        maxPlayerLv = 35,
        buffId = 150043,
        attr12 = 15000,
        gVar = VarCfg.G_CatchUp_Lv60Cnt,
        uVar = VarCfg.U_CatchUp_Milestone60,
        name = "35级追赶一档",
    },
    {
        unlockLv = 80,
        maxPlayerLv = 60,
        buffId = 150044,
        attr12 = 10000,
        gVar = VarCfg.G_CatchUp_Lv80Cnt,
        uVar = VarCfg.U_CatchUp_Milestone80,
        name = "60级追赶二档",
    },
    {
        unlockLv = 100,
        maxPlayerLv = 80,
        buffId = 150045,
        attr12 = 5000,
        gVar = VarCfg.G_CatchUp_Lv100Cnt,
        uVar = VarCfg.U_CatchUp_Milestone100,
        name = "80级追赶三档",
    },
}

local ALL_BUFF_IDS = { 150043, 150044, 150045 }

RankCatchUpExp._tipTs = RankCatchUpExp._tipTs or {}

function RankCatchUpExp.isEnabled()
    return RankCatchUpExp.cfg.enabled == true
end

-- 某档是否已解锁（G>=100）
local function isTierUnlocked(tier)
    local cnt = tonumber(gethumvar(0, tier.gVar)) or 0
    return cnt >= (RankCatchUpExp.cfg.unlockNeed or 100)
end

-- 当前已解锁的最高档序号（0=无一档解锁）
local function getHighestUnlockedIdx()
    local idx = 0
    for i = 1, #CATCHUP_TIERS do
        if isTierUnlocked(CATCHUP_TIERS[i]) then
            idx = i
        end
    end
    return idx
end

-- 该玩家应得哪一档（nil=不应持有任何追赶BUFF）
function RankCatchUpExp.getBestTierForPlayer(actor)
    if not actor then
        return nil
    end
    local lv = tonumber(level(actor)) or 0
    local hi = getHighestUnlockedIdx()
    if hi <= 0 then
        return nil
    end
    for i = hi, 1, -1 do
        local tier = CATCHUP_TIERS[i]
        if lv <= tier.maxPlayerLv then
            return tier
        end
    end
    return nil
end

function RankCatchUpExp.clearCatchUpBuffs(actor)
    if not actor then
        return
    end
    for i = 1, #ALL_BUFF_IDS do
        local bid = ALL_BUFF_IDS[i]
        if hasbuff(actor, bid) then
            delbuff(actor, bid)
        end
    end
end

local function hasOnlyCorrectBuff(actor, buffId)
    if not hasbuff(actor, buffId) then
        return false
    end
    for i = 1, #ALL_BUFF_IDS do
        local bid = ALL_BUFF_IDS[i]
        if bid ~= buffId and hasbuff(actor, bid) then
            return false
        end
    end
    return true
end

local function applyTierBuff(actor, tier)
    local buffId = tier.buffId
    local attr12 = tier.attr12
    local lap = 1
    local host = actor
    local attrtable = { [12] = attr12 }
    -- time=0：与 Buff 表 Time="0#0#2" 一致，长期生效
    addbuff(actor, buffId, 0, lap, host, attrtable)
end

-- 同步单个玩家追赶BUFF（登录兜底 / 升级 / 解锁广播）
function RankCatchUpExp.syncCatchUpBuff(actor, showTip)
    if not actor or not checkstate(actor, 2) then
        return
    end

    if not RankCatchUpExp.isEnabled() then
        RankCatchUpExp.clearCatchUpBuffs(actor)
        return
    end

    local tier = RankCatchUpExp.getBestTierForPlayer(actor)
    if not tier then
        RankCatchUpExp.clearCatchUpBuffs(actor)
        return
    end

    if hasOnlyCorrectBuff(actor, tier.buffId) then
        return
    end

    RankCatchUpExp.clearCatchUpBuffs(actor)
    applyTierBuff(actor, tier)

    if showTip then
        RankCatchUpExp.tipCatchUpBuff(actor, tier, true)
    end
end

function RankCatchUpExp.tipCatchUpBuff(actor, tier, force)
    if not actor or not tier then
        return
    end
    local cfg = RankCatchUpExp.cfg
    local uid = tostring(userid(actor) or "")
    local now = os.time()

    if not RankCatchUpExp.isEnabled() then
        local msg = cfg.disabledTip or "【等级追赶】追赶机制尚未开启"
        if not force then
            local last = RankCatchUpExp._tipTs[uid] or 0
            if now - last < (tonumber(cfg.tipSec) or 60) then
                return
            end
        end
        RankCatchUpExp._tipTs[uid] = now
        sendmsg(actor, 6, msg)
        sendmsg(actor, 9, "[color=#eeff00]" .. msg .. "[/color]")
        return
    end

    if not force then
        local last = RankCatchUpExp._tipTs[uid] or 0
        if now - last < (tonumber(cfg.tipSec) or 60) then
            return
        end
    end
    RankCatchUpExp._tipTs[uid] = now

    local lv = tonumber(level(actor)) or 0
    local msg = string.format(
        "【经验追赶】已生效%s（%d级及以下），打怪经验加成已提升",
        tier.name or "", lv
    )
    sendmsg(actor, 6, msg)
    sendmsg(actor, 9, "[color=#eeff00]" .. msg .. "[/color]")
end

-- 里程碑计数；返回 justUnlocked(是否刚满100), newCnt
local function tryCountMilestone(actor, tier)
    local need = RankCatchUpExp.cfg.unlockNeed or 100
    local cnt = tonumber(gethumvar(0, tier.gVar)) or 0
    if cnt >= need then
        return false, cnt
    end

    local marked = tonumber(gethumvar(actor, tier.uVar)) or 0
    if marked >= 1 then
        return false, cnt
    end

    sethumvar(actor, tier.uVar, 1)
    cnt = cnt + 1
    sethumvar(0, tier.gVar, cnt)

    if cnt >= need then
        return true, cnt
    end
    return false, cnt
end

local function broadcastCatchUpUnlock(tier)
    local list = getplaylist()
    if not list then
        return
    end
    for _, pid in pairs(list) do
        if pid and checkstate(pid, 2) then
            RankCatchUpExp.syncCatchUpBuff(pid, false)
        end
    end

    local msg = string.format(
        "【全服公告】%s已解锁，符合条件的低等级玩家获得经验追赶加成",
        tier.name or "经验追赶"
    )
    sendmsg(0, 2, msg)
end

local function onMilestoneLevelUp(actor, cur_level, before_level)
    if not RankCatchUpExp.isEnabled() or not actor then
        return
    end

    cur_level = tonumber(cur_level) or 0
    before_level = tonumber(before_level) or 0
    if cur_level <= before_level then
        return
    end

    for i = 1, #CATCHUP_TIERS do
        local tier = CATCHUP_TIERS[i]
        local milestone = tier.unlockLv
        if before_level < milestone and cur_level >= milestone then
            local justUnlocked, _ = tryCountMilestone(actor, tier)
            if justUnlocked then
                broadcastCatchUpUnlock(tier)
            end
        end
    end

    RankCatchUpExp.syncCatchUpBuff(actor, false)
end

-- 登录兜底：无对应BUFF则补发
GameEvent.add(EventCfg.onLogin, function(actor)
    if not RankCatchUpExp.isEnabled() then
        RankCatchUpExp.tipCatchUpBuff(actor, nil, true)
        return
    end
    RankCatchUpExp.syncCatchUpBuff(actor, false)
    local tier = RankCatchUpExp.getBestTierForPlayer(actor)
    if tier then
        RankCatchUpExp.tipCatchUpBuff(actor, tier, true)
    end
end, RankCatchUpExp)

-- 升级：里程碑计数 + 自身BUFF同步
GameEvent.add(EventCfg.onPlayLevelUp, function(actor, cur_level, before_level)
    onMilestoneLevelUp(actor, cur_level, before_level)
    if RankCatchUpExp.isEnabled() then
        local tier = RankCatchUpExp.getBestTierForPlayer(actor)
        if tier then
            RankCatchUpExp.tipCatchUpBuff(actor, tier, false)
        end
    end
end, RankCatchUpExp)

return RankCatchUpExp
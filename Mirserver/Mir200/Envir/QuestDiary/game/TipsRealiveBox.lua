TipsRealiveBox = {}
local filname = "TipsRealiveBox"
local TipRoleDie = require("Envir/QuestDiary/game_config/cfgcsv/TipRoleDie.lua")
local SpeMapRealive = {
    ['10001'] = '10001',
}

local FREE_DAILY = 10

local function isReviveChecked(actor, page)
    if page < 1 or page > 2 then
        return false
    end
    local cur = gethumvar(actor, VarCfg.U_NeiGua1_SEL) or 0
    local val = math.floor(2 ^ (page - 1))
    return math.floor(cur / val) % 2 == 1
end

local function isExtraFlag(actor, bitIndex)
    local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
    local val = math.floor(2 ^ (bitIndex - 1))
    return math.floor(cur / val) % 2 == 1
end

local REVIVE_FLAG_INIT_BIT = 8   -- bit4: already init defaults
local REVIVE_FLAG_AUTO_FIGHT = 4 -- bit3: revive auto fight

local function initReviveExtraDefaults(actor)
    local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
    if math.floor(cur / REVIVE_FLAG_INIT_BIT) % 2 == 1 then
        return
    end
    cur = cur + REVIVE_FLAG_INIT_BIT
    if math.floor(cur / REVIVE_FLAG_AUTO_FIGHT) % 2 == 0 then
        cur = cur + REVIVE_FLAG_AUTO_FIGHT
    end
    sethumvar(actor, VarCfg.U_Revive_ExtraFlags, cur)
end

local function scheduleTuLingAfterTown(actor)
    if not isExtraFlag(actor, 2) then
        return
    end
    local delay = tonumber(gethumvar(actor, VarCfg.U_Revive_TuLingDelaySec)) or 10
    if delay < 1 then delay = 1 end
    if delay > 120 then delay = 120 end
    local slot = tonumber(gethumvar(actor, VarCfg.U_Revive_TuLingSlot)) or 1
    if slot < 1 then slot = 1 end
    if slot > 30 then slot = 30 end
    addtimerex(actor, 111, delay * 1000, 1, "@ontimer111", "" .. slot)
end

local function scheduleReviveAutoFight(actor)
    if not isExtraFlag(actor, 3) then
        return
    end
    addtimerex(actor, 103, 200, 1, "@ontimer103", "")
end

local function hasWujiBuff(actor)
    return hasbuff(actor, 9046) or hasbuff(actor, 9047) or hasbuff(actor, 9048)
end

local function getDieExpPct(actor, index1)
    if hasWujiBuff(actor) then
        return 1
    end
    local base = TipRoleDie[index1]['exp'] or 1
    if PkPunish and PkPunish.getDieExpPct then
        return PkPunish.getDieExpPct(actor, base)
    end
    return base
end

-- nextCount: 当天第几次复活（1-based）
local function getReviveCost(nextCount)
    if nextCount <= 10 then
        return 0, 0
    elseif nextCount <= 20 then
        return 50000, 1
    elseif nextCount <= 30 then
        return 100000, 1
    elseif nextCount <= 50 then
        return 200000, 1
    else
        return 2, 2
    end
end

local function tryDeduct(actor, moneyType, amount)
    if amount <= 0 then
        return true
    end
    local cur = money(actor, moneyType) or 0
    if cur < amount then
        if moneyType == 2 then
            sendmsg(actor, 9, "元宝不足，无法复活")
        else
            sendmsg(actor, 9, "金币不足，无法复活")
        end
        return false
    end
    changemoney(actor, moneyType, "-", amount)
    return true
end
-- exp loss 0: fallback deduct 10% current lilian (money type 7)
local LILIAN_FALLBACK_PCT = 10
local SHENGSI_FU_ID = 5010

local function deductReviveExpOrLilian(actor, index1)
    -- 背包有生死符：本次复活不扣经验/历练，消耗1张
    if getItemNum(actor, SHENGSI_FU_ID) > 0 then
        delItemNum(actor, SHENGSI_FU_ID, 1)
        sendmsg(actor, 9, "【生死符】已生效：本次复活不扣经验，符已消耗")
        return
    end
    if not TipRoleDie[index1] or not TipRoleDie[index1]['exp'] then
        return
    end
    local curexp = currabil(actor, 3) or 0
    local lossPct = getDieExpPct(actor, index1)
    local lossExp = math.ceil(curexp * lossPct / 100)
    if lossExp > 0 then
        changeexp(actor, "-", lossExp)
        return
    end
    local curLilian = money(actor, 7) or 0
    if curLilian <= 0 then
        return
    end
    local lossLilian = math.floor(curLilian * LILIAN_FALLBACK_PCT / 100)
    if lossLilian > 0 then
        changemoney(actor, 7, "-", lossLilian)
    end
end

-- chuchen ring: skip death panel, no exp/lilian/gold, revive on spot
local function doChuchenRingRevive(actor)
    local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
    realive(actor)
    changeabil(actor, 1, "=", maxhp)
    changeabil(actor, 2, "=", maxmp)
    takew(actor, "出尘戒", 1)
    sendmsg(actor, 9, "【出尘戒】已生效：原地满血复活，戒指已消耗")
    GameEvent.push(EventCfg.onPlayRealive, actor)
end
function TipsRealiveBox.tryopenshow(actor, index1)
    index1 = tonumber(index1)
    if not index1 or not TipRoleDie[index1] then
        return false
    end

    -- ========== 回城满血复活（index=2）：只扣经验，不扣币、不占原地次数 ==========
    if index1 == 2 then
        deductReviveExpOrLilian(actor, 2)
        local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
        local hppct = TipRoleDie[2]['hpmp_arr'][1]
        local mppct = TipRoleDie[2]['hpmp_arr'][2]
        local fuhp = math.floor(maxhp * hppct / 100)
        local fhmp = math.floor(maxmp * mppct / 100)
        realive(actor)
        changeabil(actor, 1, "=", fuhp)
        changeabil(actor, 2, "=", fhmp)
        addtimerex(actor, 101, 100, 1, "@ontimer101", "")
        GameEvent.push(EventCfg.onPlayRealive, actor)
        Message.sendmsgEx(actor, "TipRoleDiePanl", "Updata", {})
        scheduleTuLingAfterTown(actor)
        return true
    end

    -- ========== 原地复活（index=1）：免费次数 + 金币/元宝档位 ==========
    local used = tonumber(gethumvar(actor, VarCfg.U_TeQuan_yifuhuo_count)) or 0
    local nextCount = used + 1
    local cost, moneyType = getReviveCost(nextCount)
    if not tryDeduct(actor, moneyType, cost) then
        return false
    end

    local hppct = TipRoleDie[1]['hpmp_arr'][1]
    local mppct = TipRoleDie[1]['hpmp_arr'][2]
    local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
    local fuhp = math.floor(maxhp * hppct / 100)
    local fhmp = math.floor(maxmp * mppct / 100)
    if hasWujiBuff(actor) then
        fuhp, fhmp = maxhp, maxmp
    end

    deductReviveExpOrLilian(actor, 1)

    realive(actor)
    changeabil(actor, 1, "=", fuhp)
    changeabil(actor, 2, "=", fhmp)

    sethumvar(actor, VarCfg.U_TeQuan_yifuhuo_count, nextCount)
    local remainFree = math.max(0, FREE_DAILY - nextCount)
    if cost > 0 and moneyType == 1 then
        sendmsg(actor, 9, string.format("复活扣除金币%d", cost))
    elseif cost > 0 and moneyType == 2 then
        sendmsg(actor, 9, string.format("复活扣除元宝%d", cost))
    end
    sendmsg(actor, 9, string.format("你已被复活 剩余免费复活次数%d次", remainFree))

    GameEvent.push(EventCfg.onPlayRealive, actor)
    Message.sendmsgEx(actor, "TipRoleDiePanl", "Updata", {})
    scheduleReviveAutoFight(actor)
    return true
end

function TipsRealiveBox.teshu(actor)
    local dailyCount = tonumber(gethumvar(actor, VarCfg.U_Revive_DailyDieCount)) or 0
    local dailyLimit = tonumber(gethumvar(actor, VarCfg.U_Revive_DailyDieLimit)) or 10
    if dailyLimit < 1 then dailyLimit = 10 end
    local forceTown = isExtraFlag(actor, 1) and dailyCount > dailyLimit

    if forceTown then
        if isReviveChecked(actor, 1) and TipsRealiveBox.tryopenshow(actor, 2) then
            return
        end
        return
    end

    if isReviveChecked(actor, 2) and TipsRealiveBox.tryopenshow(actor, 1) then
        return
    end
    if isReviveChecked(actor, 1) and TipsRealiveBox.tryopenshow(actor, 2) then
        return
    end
end

function TipsRealiveBox.openshow(actor, data)
    local index1 = tonumber(data[1])
    if index1 == 4 then
        TipsRealiveBox.teshu(actor)
        return
    end
    TipsRealiveBox.tryopenshow(actor, index1)
end

function TipsRealiveBox.isEquipReakive(actor, data)
    local index = tonumber(data[1])
    local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
    realive(actor)
    changeabil(actor, 1, "=", maxhp)
    changeabil(actor, 2, "=", maxmp)
    if index == 1 then
        takew(actor, "出尘戒", 1)
    else
        local curexp = currabil(actor, 3)
        local lossPct = getDieExpPct(actor, 2)
        changeexp(actor, "-", math.ceil(curexp * lossPct / 100))
        addtimerex(actor, 101, 100, 1, "@ontimer101", "")
    end
    GameEvent.push(EventCfg.onPlayRealive, actor)
end
GameEvent.add(EventCfg.onLoginEnd, function(actor)
    initReviveExtraDefaults(actor)
end, TipsRealiveBox)

GameEvent.add(EventCfg.onResetday, function(actor)
    sethumvar(actor, VarCfg.U_TeQuan_yifuhuo_count, 0)
    sethumvar(actor, VarCfg.U_Revive_DailyDieCount, 0)
end, TipsRealiveBox)

GameEvent.add(EventCfg.onPlayDie, function(actor, target)
    local mapid = targetinfo(actor, "NEWMAP")
    local dieCount = tonumber(gethumvar(actor, VarCfg.U_Revive_DailyDieCount)) or 0
    sethumvar(actor, VarCfg.U_Revive_DailyDieCount, dieCount + 1)
    local warInfo = gethumvar(0, VarCfg.A_FactionWars)
    local slzwarInfo = gethumvar(0, VarCfg.A_KuaFuFactionWars)
    local isSLZWarMap = false
    local isWarMap = false
    if warInfo and warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        if mapid == warInfo.MapID then
            isWarMap = true
        end
    end
    if slzwarInfo and slzwarInfo ~= "" then
        slzwarInfo = json2tbl(slzwarInfo)
        if mapid == slzwarInfo.MapID then
            isSLZWarMap = true
        end
    end
    if SpeMapRealive[mapid] then
        return
    end

    -- chuchen ring first: auto revive, no panel (also when jin fu buff active)
    if checkitemw(actor, "出尘戒") or checkitemw(actor, "41008") then
        doChuchenRingRevive(actor)
        return
    end

    if isWarMap then
        Message.sendmsgEx(actor, "TipWarDiePanl", "Open", {type=1})
    elseif isSLZWarMap then
        Message.sendmsgEx(actor, "TipWarDiePanl", "Open", {type=2})
    else
        Message.sendmsgEx(actor, "TipRoleDiePanl", "Open", {})
    end

end, TipsRealiveBox)

Message.RegisterNetMsg(ssrNetMsgCfg.TipsRealiveBox, TipsRealiveBox)

return TipsRealiveBox
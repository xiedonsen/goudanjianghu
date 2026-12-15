Totalconsumption = {}

-- 邮件发放奖励配置（btnid = 1/2/3，每档终身只能领取一次）
local itemshowcfg = {
    {itemid = 188, itemname = "幸运符(20%)", count = 1, need = 300},   -- 300元挡位
    {itemid = 300, itemname = "水晶符[防具]", count = 1, need = 600}, -- 600元挡位
    {itemid = 60018, itemname = "门派战甲（6级）", count = 1, need = 1000}, -- 1000元挡位
}

-- 领取标记变量名（置1后永久已领，不重置）
local claimKeys = {
    "累充领取1",
    "累充领取2",
    "累充领取3",
}

local function getTotal(actor)
    return tonumber(getint(actor, "累计充值")) or 0
end

local function setTotal(actor, value)
    setint(actor, "累计充值", tonumber(value) or 0)
end

local function isClaimed(actor, btnid)
    return getint(actor, claimKeys[btnid]) == 1
end

local function setClaimed(actor, btnid, flag)
    setint(actor, claimKeys[btnid], flag and 1 or 0)
end

-- 邮件发奖
local function sendRewardMail(actor, cfg, need)
    local uid = userid(actor)
    local rewardstr = tostring(cfg.itemid) .. "#" .. tostring(cfg.count)
    sendmail(uid, 1, "累计充值礼包", "恭喜领取累计充值" .. tostring(need) .. "元礼包：" .. tostring(cfg.itemname), rewardstr, 86400 * 7)
end

function Totalconsumption.btnes(actor, btnid)
    btnid = tonumber(btnid) or 0
    local cfg = itemshowcfg[btnid]
    if not cfg then
        sendmsg(actor, 9, "无效的礼包档位")
        return
    end

    if isClaimed(actor, btnid) then
        sendmsg(actor, 9, "该档位已领取")
        return
    end

    -- 必须按顺序领取：1 -> 2 -> 3
    if btnid > 1 and (not isClaimed(actor, btnid - 1)) then
        local prevNeed = itemshowcfg[btnid - 1] and itemshowcfg[btnid - 1].need or 0
        sendmsg(actor, 9, "请先领取累计充值" .. tostring(prevNeed) .. "元礼包")
        return
    end

    local total = getTotal(actor)
    local need = tonumber(cfg.need) or 0
    if total < need then
        sendmsg(actor, 9, "累计充值不足" .. tostring(need))
        return
    end

    -- 先标记再发奖，降低连点重复领风险
    setClaimed(actor, btnid, true)
    sendRewardMail(actor, cfg, need)
    sendmsg(actor, 9, "领取成功，奖励已发送至邮箱：" .. tostring(cfg.itemname))

    Totalconsumption.sendTotalconsumptionData(actor)
end

function Totalconsumption.onRecharge(actor, money)
    local add = tonumber(money) or 0
    if add <= 0 then
        return
    end
    setTotal(actor, getTotal(actor) + add)
end

function Totalconsumption.sendTotalconsumptionData(actor)
    local sMsgData = {
        msgid = "累计充值",
        itemshowcfg = itemshowcfg,
        totalconsumptionamount = "本次活动充值：" .. tostring(getTotal(actor)),
    }
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(sMsgData))
end

GameEvent.add(EventCfg.onRecharge, function(actor, money, id, moneyID, rechargeType, timestamp)
    Totalconsumption.onRecharge(actor, money)
end, Totalconsumption)

return Totalconsumption
OpenZone = {}
local filname = "OpenZone"

-- GM权限：填你的登录账号；若 gmbox 里以后加了 isQx 会优先走 isQx
function OpenZone.isGm(actor)
    if gmbox and gmbox.isQx then
        return gmbox.isQx(actor)
    end
    local gmzh = {
         ["w7100754"] = 1,
         ["1010177895"] = 1,
         ["1991508269"] = 1,
    }
    local acc = tostring(useraccount(actor) or "")
    return gmzh[acc] == 1
end

-- 开服第1天 openHour:openMin 前新手区限圈
-- masterSwitch=false 完全关闭；GM口令开启时会自动置 true
OpenZone.openZoneCfg = {
    masterSwitch = false,
    enable = true,
    kfDay = 1,
    openHour = 18,
    openMin = 0,
    map = "130122",     -- 银币广场
    centerX = 113,        -- 传送员旁圆心X
    centerY = 97,         -- 传送员旁圆心Y
    radius = 30,          -- 半径50格
    pullTipSec = 15,
    marqueeSec = 120,
    personalTipSec = 60,
    lockCmd = "@秋雨开启新区7100",
    unlockCmd = "@秋雨解除新区7100",
}
OpenZone._openZoneUnlockDone = OpenZone._openZoneUnlockDone or false
OpenZone._openZoneForceUnlock = OpenZone._openZoneForceUnlock or false
OpenZone._openZoneGmForceLock = OpenZone._openZoneGmForceLock or false
OpenZone._openZoneGlobalMarqueeTs = OpenZone._openZoneGlobalMarqueeTs or 0
OpenZone._openZonePersonalTipTs = OpenZone._openZonePersonalTipTs or {}
OpenZone._openZonePullTipTs = OpenZone._openZonePullTipTs or {}

function OpenZone.getOpenZoneOpenTs()
    local cfg = OpenZone.openZoneCfg
    local t = os.date("*t", os.time())
    return os.time({
        year = t.year, month = t.month, day = t.day,
        hour = cfg.openHour or 19, min = cfg.openMin or 0, sec = 0,
    })
end

function OpenZone.getOpenZoneRemainSec()
    return OpenZone.getOpenZoneOpenTs() - os.time()
end

function OpenZone.isOpenZoneWait()
    local cfg = OpenZone.openZoneCfg
    if not cfg then
        return false
    end
    if OpenZone._openZoneForceUnlock then
        return false
    end
    if cfg.masterSwitch == false then
        return false
    end
    if not cfg.enable then
        return false
    end
    if OpenZone._openZoneGmForceLock then
        return true
    end
    if (tonumber(kfday()) or 0) ~= (tonumber(cfg.kfDay) or 1) then
        return false
    end
    return OpenZone.getOpenZoneRemainSec() > 0
end

function OpenZone.fmtOpenZoneRemain(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local m = math.floor(sec / 60)
    local s = sec % 60
    if m > 0 then
        return string.format("%d分%d秒", m, s)
    end
    return string.format("%d秒", s)
end

function OpenZone.onOpenZoneUnlock(reason)
    if OpenZone._openZoneUnlockDone then
        return
    end
    OpenZone._openZoneUnlockDone = true

    local msg
    if reason == "cmd" then
        msg = "【秋雨江湖】管理员已解除开区等待，全区自由行动，祝各位侠士江湖愉快！"
    else
        msg = "【秋雨江湖】正式开区啦！江湖广阔，任君闯荡，祝各位侠士升级愉快！"
    end
    sendmovemsg(0, 1, 255, 255, 150, 1, msg)

    if reason == "time" then
        local cfg = OpenZone.openZoneCfg
        if cfg then
            cfg.masterSwitch = false
            cfg.enable = false
        end
        OpenZone._openZoneForceUnlock = true
    end
end

function OpenZone.forceUnlockOpenZone(actor)
    local cfg = OpenZone.openZoneCfg
    if not cfg then
        return false
    end
    cfg.masterSwitch = false
    cfg.enable = false
    OpenZone._openZoneForceUnlock = true
    OpenZone.onOpenZoneUnlock("cmd")
    OpenZone._openZoneGmForceLock = false
    if actor then
        sendmsg(actor, 6, "已解除开区等待")
        sendmsg(actor, 9, "已解除开区等待，全区可自由行动")
    end
    return true
end

function OpenZone.forceLockOpenZone(actor)
    local cfg = OpenZone.openZoneCfg
    if not cfg then
        return false
    end
    cfg.masterSwitch = true
    cfg.enable = true
    OpenZone._openZoneForceUnlock = false
    OpenZone._openZoneUnlockDone = false
    OpenZone._openZoneGmForceLock = true
    if actor then
        sendmsg(actor, 6, "已开启开区圈禁")
        sendmsg(actor, 9, "已开启开区圈禁，未到正式开区前请留在新手区")
    end
    sendmovemsg(0, 1, 255, 255, 150, 3, "【秋雨江湖】新手等待区限制已开启，请在指定区域内耐心等候正式开区！")
    OpenZone.checkOpenZone(actor)
    return true
end

function OpenZone.tryOpenZoneCmdByChat(actor, sMsg)
    if not actor then
        return
    end
    local cfg = OpenZone.openZoneCfg
    if not cfg then
        return
    end
    local msg = tostring(sMsg or "")
    local lockCmd = tostring(cfg.lockCmd or "@秋雨开启新区7100")
    local unlockCmd = tostring(cfg.unlockCmd or "@秋雨解除新区7100")
    if msg ~= lockCmd and msg ~= unlockCmd then
        return
    end
    if not OpenZone.isGm(actor) then
        sendmsg(actor, 9, "你疯了？联系我吧我们可以做好朋友！")
        return
    end
    if msg == lockCmd then
        OpenZone.forceLockOpenZone(actor)
        return
    end
    if msg == unlockCmd then
        OpenZone.forceUnlockOpenZone(actor)
    end
end

function OpenZone.tickOpenZoneMarquee(actor)
    if not actor or not OpenZone.isOpenZoneWait() then
        return
    end
    if OpenZone._openZoneUnlockDone then
        return
    end
    local cfg = OpenZone.openZoneCfg
    local remain = OpenZone.getOpenZoneRemainSec()
    if remain <= 0 then
        OpenZone.onOpenZoneUnlock("time")
        return
    end
    local remainStr = OpenZone.fmtOpenZoneRemain(remain)
    local now = os.time()

    local marqueeSec = tonumber(cfg.marqueeSec) or 120
    if now - (OpenZone._openZoneGlobalMarqueeTs or 0) >= marqueeSec then
        OpenZone._openZoneGlobalMarqueeTs = now
        local gmsg = string.format(
            "【秋雨江湖】距离正式开区还有%s，请在银币广场耐心等候，18:00开放全区！",
            remainStr
        )
        sendmovemsg(0, 1, 255, 255, 150, 3, gmsg)
    end

    local uid = tostring(userid(actor) or "")
    local personalSec = tonumber(cfg.personalTipSec) or 60
    local lastPersonal = OpenZone._openZonePersonalTipTs[uid] or 0
    if now - lastPersonal >= personalSec then
        OpenZone._openZonePersonalTipTs[uid] = now
        local pmsg = string.format(
            "【开区倒计时】还有%s正式开区，请留在新手等待区内",
            remainStr
        )
        sendmsg(actor, 6, pmsg)
        sendmsg(actor, 9, "[color=#eeff00]" .. pmsg .. "[/color]")
    end
end

function OpenZone.checkOpenZone(actor)
    if not actor then
        return
    end
    if not OpenZone.isOpenZoneWait() then
        local cfg = OpenZone.openZoneCfg
        local onKfDay = cfg and (tonumber(kfday()) or 0) == (tonumber(cfg.kfDay) or 1)
        if onKfDay and OpenZone.getOpenZoneRemainSec() <= 0 and not OpenZone._openZoneUnlockDone then
            OpenZone.onOpenZoneUnlock("time")
        end
        return
    end

    OpenZone.tickOpenZoneMarquee(actor)

    local cfg = OpenZone.openZoneCfg
    local map = tostring(targetinfo(actor, "NEWMAP") or "")
    local x = tonumber(targetinfo(actor, "X")) or 0
    local y = tonumber(targetinfo(actor, "Y")) or 0
    local cx = tonumber(cfg.centerX) or 365
    local cy = tonumber(cfg.centerY) or 494
    local radius = tonumber(cfg.radius) or 30
    local zoneMap = tostring(cfg.map or "101002")

    local inZone = false
    if map == zoneMap then
        local distance = math.floor(math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2))
        if distance <= radius then
            inZone = true
        end
    end

    if not inZone then
        mapmove(actor, zoneMap, cx, cy, 0)
        local uid = tostring(userid(actor) or "")
        local now = os.time()
        local pullSec = tonumber(cfg.pullTipSec) or 15
        local lastPull = OpenZone._openZonePullTipTs[uid] or 0
        if now - lastPull >= pullSec then
            OpenZone._openZonePullTipTs[uid] = now
            local remainStr = OpenZone.fmtOpenZoneRemain(OpenZone.getOpenZoneRemainSec())
            local tip = string.format(
                "正式开区前请留在新手区！还有%s开放",
                remainStr
            )
            sendmsg(actor, 6, tip)
            sendmsg(actor, 9, "[color=#eeff00]" .. tip .. "[/color]")
        end
    end
end

-- 不挂 onWalk（与 QFunction walk 注释一致）；登录、切图、聊天口令
GameEvent.add(EventCfg.goSwitchMap, function(actor, cur_mapid, former_mapid)
    OpenZone.checkOpenZone(actor)
end, OpenZone)

GameEvent.add(EventCfg.onTriggerChat, function(actor, sMsg, chat, target)
    OpenZone.tryOpenZoneCmdByChat(actor, sMsg)
end, OpenZone)
GameEvent.add(EventCfg.onWalk, function(actor)
    OpenZone.checkOpenZone(actor)
end, OpenZone)
GameEvent.add(EventCfg.onLogin, function(actor)
    OpenZone.checkOpenZone(actor)
end, OpenZone)

return OpenZone
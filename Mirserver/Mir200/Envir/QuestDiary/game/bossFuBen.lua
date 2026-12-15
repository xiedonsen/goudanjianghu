bossFuBen = {}
local filname = "bossFuBen"
local Boss_FuBen_data = require("Envir/QuestDiary/game_config/cfgcsv/Boss_FuBen_data.lua")

-- 副本基础配置信息
local FuBen_Info = {
    MapID     = "209",  -- 副本模版地图
    monX      = 31,     -- 怪物刷新点x
    monY      = 32,     -- 怪物刷新点y
    monRange  = 1,      -- 怪物刷新点半径
    playX     = 31,     -- 副本进入点x
    playY     = 32,     -- 副本进入点y
    playRange = 3,      -- 副本进入点半径
    time      = 1800,   -- 副本默认时间
}

local FUBEN_TICKET_ID = 2425  -- 进本消耗：桃木枝，进一次扣1
-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------

-- 获取副本挑战次数（已挑战次数，已购买次数）
local function getFuBenTzData(actor)
    local BossFuBenTzData = gethumvar(actor, VarCfg.T_BossFuBenTzData) or ""
    if BossFuBenTzData ~= "" then
        BossFuBenTzData = json2tbl(BossFuBenTzData)
    else
        BossFuBenTzData = {0, 0}
    end
    return BossFuBenTzData
end

-- 获取进入副本前位置信息
local function getPlayPosPre(actor)
    local PlayerPosition = gethumvar(actor, VarCfg.S_FuBen_Var_PlayerPosition) or ""
    if PlayerPosition ~= "" then
        PlayerPosition = json2tbl(PlayerPosition)
    end
    return PlayerPosition
end

-------------------------------↓↓↓ 网络消息 ↓↓↓---------------------------------------

-- -- 添加副本挑战次数
-- function bossFuBen.addFuBenCount(actor)
--     local name, num = Player.checkItemNumByTable(actor, {{2428, 1}})
--     if name then
--         sendmsg(actor, 9, "" .. name .. "不足")
--         return
--     end
--     Player.takeItemByTable(actor, {{2428, 1}})
--     local BossFuBenTzData = getFuBenTzData(actor)
--     BossFuBenTzData[2] = BossFuBenTzData[2] + 1
--     sethumvar(actor, VarCfg.T_BossFuBenTzData, tbl2json(BossFuBenTzData))
--     sendmsg(actor, 9, "添加副本挑战次数成功！")
--     -- 更新客户端数据
--     Message.sendmsgEx(actor, "BossFuBenPanl", "UpdataData", {param1 = BossFuBenTzData})
-- end

-- 创建副本地图并进入（仅传送成功后再扣桃木枝，失败不扣、不退发道具）
function bossFuBen.CreatFuBenMap(actor, data)
    local index = data[1]
    if not index or not Boss_FuBen_data[index] then
        sendmsg(actor, 9, "副本配置错误")
        return
    end

    local MapId = FuBen_Info.MapID
    local newMapID = MapId .. "1" .. actor
    local curmapid = targetinfo(actor, "NEWMAP")

    -- 已在目标副本中：不扣道具
    if newMapID == curmapid then
        sendmsg(actor, 9, "当前已在副本中")
        return
    end

    -- 只检查，先不扣
    local lackName, lackNum = Player.checkItemNumByTable(actor, {{FUBEN_TICKET_ID, 1}})
    if lackName then
        sendmsg(actor, 9, "" .. lackName .. "不足，无法进入副本")
        return
    end

    local monidx = Boss_FuBen_data[index]['monidx']
    local monname = moninfo(monidx .. "_NAME") or ""
    if monname == "" then
        sendmsg(actor, 9, "怪物配置错误，无法进入副本")
        return
    end

    if checkmirrormap(newMapID) then
        delmirrormap(newMapID)
    end

    if not addmirrormap(MapId, newMapID, monname .. "副本", FuBen_Info.time, "101", 1, 366, 516) then
        sendmsg(actor, 9, "创建失败！重新创建")
        return
    end

    -- 进本前位置（mapmove 前记录，失败可拉回）
    local backMap = targetinfo(actor, "NEWMAP")
    local backX = targetinfo(actor, "X")
    local backY = targetinfo(actor, "Y")

    mongenex(newMapID, FuBen_Info.monX, FuBen_Info.monY, FuBen_Info.monRange, monname, 1, 0, 0, "@bossfuben")
    mapmove(actor, newMapID, FuBen_Info.playX, FuBen_Info.playY, FuBen_Info.playRange)

    -- 确认人已在镜像图里，否则清图退出，不扣道具
    if targetinfo(actor, "NEWMAP") ~= newMapID then
        if checkmirrormap(newMapID) then
            delmirrormap(newMapID)
        end
        sendmsg(actor, 9, "进入副本失败，请重试")
        return
    end

    -- 传送已成功，再扣 1 个桃木枝（扣前再检一次，防连点/背包变化）
    lackName, lackNum = Player.checkItemNumByTable(actor, {{FUBEN_TICKET_ID, 1}})
    if lackName then
        mapmove(actor, backMap, backX, backY, 3)
        if checkmirrormap(newMapID) then
            delmirrormap(newMapID)
        end
        sendmsg(actor, 9, "" .. lackName .. "不足，无法进入副本")
        return
    end
    Player.takeItemByTable(actor, {{FUBEN_TICKET_ID, 1}})

    sethumvar(actor, VarCfg.N_FuBen_State, 1)
    sethumvar(actor, VarCfg.S_FuBen_Var_PlayerPosition, tbl2json({backMap, backX, backY}))
    sethumvar(actor, VarCfg.U_Daily_Activity_5, gethumvar(actor, VarCfg.U_Daily_Activity_5) + 1)

    addtimerex(actor, 103, 200, 1, "@ontimer103", "")
    Message.sendmsgEx(actor, "BossFuBenLeftPanl", "Open", {param1 = FuBen_Info.time, param2 = FuBen_Info.MapID, param3 = index})
end

-- 副本挑战成功
function bossFuBen.FuBenSuccess(actor)
    sethumvar(actor, VarCfg.N_FuBen_State, 2)
    Message.sendmsgEx(actor, "BossFuBenLeftPanl", "TzSuccess", {param1 = 60})
end

-- 离开副本地图，回到进入前位置
function bossFuBen.LeaveFuBenMap(actor)
    local PlayerPosition = getPlayPosPre(actor)
    if PlayerPosition ~= "" then
        mapmove(actor, PlayerPosition[1], PlayerPosition[2], PlayerPosition[3], 3) -- 回城
    end
    local MapId = FuBen_Info.MapID
    local newMapID = MapId .. "1" .. actor
    if checkmirrormap(newMapID) then
        delmirrormap(newMapID) -- 销毁之前创建的副本地图
    end
end

-------------------------------↓↓↓ 事件 ↓↓↓---------------------------------------

-- 双击使用副本挑战券，添加挑战次数
-- GameEvent.add(EventCfg.stdUseItem, function(actor, itemid, itemobj, useNumber, param1, param2)
--     if itemid == 2428 then
--         bossFuBen.addFuBenCount(actor)
--     end
-- end, bossFuBen)

-- 怪物死亡触发，副本挑战成功
GameEvent.add(EventCfg.onKillMon, function(actor, mon, mapid, monidx)
    sethumvar(actor, VarCfg.N_FuBen_State, 2)
    if mapid == FuBen_Info.MapID .. "1" .. actor then
        bossFuBen.FuBenSuccess(actor)
    end
end, bossFuBen)

-- 切换地图事件，离开副本地图时销毁副本
GameEvent.add(EventCfg.goSwitchMap, function(actor, cur_mapid, former_mapid)
    if former_mapid == FuBen_Info.MapID .. "1" .. actor and gethumvar(actor, VarCfg.N_FuBen_State) ~= 2 then
        if checkmirrormap(former_mapid) then
            delmirrormap(former_mapid)
        end
        Message.sendmsgEx(actor, "BossFuBenLeftPanl", "TzFalse")
    end
end, bossFuBen)

-- 退出游戏事件，离开副本地图
GameEvent.add(EventCfg.onExitGame, function(actor)
    bossFuBen.LeaveFuBenMap(actor)
end, bossFuBen)

-- -- 跨天登录触发，重置副本挑战次数
-- GameEvent.add(EventCfg.onResetday, function(actor)
--     local BossFuBenTzData = {0, 0}
--     sethumvar(actor, VarCfg.T_BossFuBenTzData, tbl2json(BossFuBenTzData))
-- end, bossFuBen)

-- 注册网络消息
Message.RegisterNetMsg(ssrNetMsgCfg.bossFuBen, bossFuBen)
return bossFuBen
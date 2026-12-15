npcDialog = {}
local filname = "npcDialog"

function npcDialog.toOpenShop(actor,data)
    if not PkPunish.tryOpenShop(actor) then
        return
    end
    opennpcshop(actor, 0, tonumber(data), 0,"商店")
end

function  npcDialog.gotoNewMap(actor,data)
    local btnID = tonumber(data.btnID)
    local mapMoveData = data.mapMoveData
    local mapData = {}
    for i=1,#mapMoveData do
        if mapMoveData[i][1]==btnID then
            mapData = mapMoveData[i]
            break
        end
    end
    mapmove(actor, mapData[3], mapData[4], mapData[5], mapData[6])
end
--每日19:50开始报名 20:00开启战争 20:20结束刷BOSS 20:30结束 20:32清理地图
function npcDialog.WarNpc(actor,npcid)
    npcid = tonumber(npcid)
    local warInfo = ""
    if npcid == 180 then
        warInfo = gethumvar(0,VarCfg.A_FactionWars)
    end
    if npcid == 110  or npcid == 114 then
        warInfo = gethumvar(0,VarCfg.A_KuaFuFactionWars)
    end
    if warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        Message.sendmsgEx(actor, "npcDialog","update",{["NPCId"] = npcid, step = warInfo.step })
    else
        Message.sendmsgEx(actor, "npcDialog","update",{["NPCId"] = npcid})
    end
end

GameEvent.add(EventCfg.onOpenNpc,function(actor,npcid)
    --180 银币广场传送员 114柳正关关主柳絮 110三邪关关主翅娟
    npcid = tonumber(npcid)
    if not NpcList_cfg[npcid] or not NpcList_cfg[npcid].NpcTalk then
        return
    end
    if npcid== 180 or npcid == 110 or npcid == 114 then
       npcDialog.WarNpc(actor,npcid)
    else
       Message.sendmsgEx(actor, "npcDialog","update",{["NPCId"] = npcid})
    end
end,npcDialog)

Message.RegisterNetMsg(ssrNetMsgCfg.npcDialog, npcDialog)
return npcDialog
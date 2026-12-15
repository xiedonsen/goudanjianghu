slz_factionWar = {}
local filname = "slz_factionWar"
local FactionWarData = require("Envir/QuestDiary/game_config/cfgcsv/FactionWarData.lua")
local zpWarInfo = FactionWarData['mapZone_z'].Value
local fpWarInfo = FactionWarData['mapZone_f'].Value
--弹框直接传到NPC边上
function slz_factionWar.moveToNpc(actor)
    local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营 (0=无阵营 1=正派 2=邪派)
    if playzy == 1 then
        opennpcshowex(actor, zpWarInfo[2], 10, 2)
    end
    if playzy == 2 then
        opennpcshowex(actor, fpWarInfo[2], 10, 2)
    end
end
--初始化势力战
function slz_factionWar.startRegistr()
    --1 报名期间 1 打架期间
    local warInfo = {
        step = 0,
        MapID = "801003",
        redScore = 0,
        resScoreDate = 0,
        redLV = 0,
        blurScore = 0,
        blurScoreDate = 0,
        blurLV = 0,
        serverWarTime = math.floor(utcint64now() / 1000)
    }
    sethumvar(0, VarCfg.A_KuaFuFactionWars, tbl2json(warInfo))
    
end
-- 开始战争 801003
function slz_factionWar.startfactionwar()
    local warInfo = json2tbl(gethumvar(0,VarCfg.A_KuaFuFactionWars))
    warInfo.step = 1
    --势力战时间为30分钟
    warInfo.MapID = "801003"
    local allUserIds = getmaprangeobjectid(zpWarInfo[1], zpWarInfo[3], zpWarInfo[4], zpWarInfo[5], 1)  
    local allUserIds2 = getmaprangeobjectid(fpWarInfo[1], fpWarInfo[3], fpWarInfo[4], fpWarInfo[5], 1) 
    --NPC身边都传进去
    if allUserIds and type(allUserIds) == "table" then
        for i=1,#allUserIds do
            if gethumvar(allUserIds[i], VarCfg.U_ISSLZFactionWarEnter) == 1 then
                if isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 1 then
                    warInfo.redLV = warInfo.redLV + tonumber(level(allUserIds[i]))
                    sethumvar(allUserIds[i], VarCfg.U_SLZ_RedOrBlur, 1)
                elseif isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 2 then
                    warInfo.blurLV = warInfo.blurLV + tonumber(level(allUserIds[i]))
                    sethumvar(allUserIds[i], VarCfg.U_SLZ_RedOrBlur, 2)
                end
                map(allUserIds[i],warInfo.MapID)
            end
        end
    end
    if allUserIds2 and type(allUserIds2) == "table" then
        for i=1,#allUserIds2 do
            if gethumvar(allUserIds2[i], VarCfg.U_ISSLZFactionWarEnter) == 1 then
                if isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 1 then
                    warInfo.redLV = warInfo.redLV + tonumber(level(allUserIds2[i]))
                    sethumvar(allUserIds2[i], VarCfg.U_SLZ_RedOrBlur, 1)
                elseif isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 2 then
                    warInfo.blurLV = warInfo.blurLV + tonumber(level(allUserIds2[i]))
                    sethumvar(allUserIds2[i], VarCfg.U_SLZ_RedOrBlur, 2)
                end
                map(allUserIds2[i],warInfo.MapID)
            end
        end
    end
    sethumvar(0, VarCfg.A_KuaFuFactionWars, tbl2json(warInfo))
end
--势力战结束 20:30
function slz_factionWar.finishPKWar()
    local warInfo = json2tbl(gethumvar(0, VarCfg.A_KuaFuFactionWars))
    if warInfo.redScore > warInfo.blurScore then
        --红胜
        slz_factionWar.todoResult(1)
    elseif warInfo.redScore < warInfo.blurScore then
        --蓝胜
        slz_factionWar.todoResult(2)
    else
        --积分一直，对比获得的时间
        if warInfo.resScoreDate <= warInfo.blurScoreDate then
            --红胜
            slz_factionWar.todoResult(1)
        else
            --蓝胜
            slz_factionWar.todoResult(2)
        end
    end
    sethumvar(0, VarCfg.A_KuaFuFactionWars, "")
end
--结算奖励 1红 2蓝
function slz_factionWar.todoResult(type)
    type = tonumber(type)
    local allUserIds = getmaprangeobjectid("801003", 111, 97, 1000, 9)
    if allUserIds and type(allUserIds) == "table" then
        for i=1,#allUserIds do
            local UserID = tonumber(allUserIds[i])
            local redOrBlur = gethumvar(UserID, VarCfg.U_SLZ_RedOrBlur)
            if type == 1 then
                --红方胜利
                if redOrBlur == 1 then
                    slz_factionWar.giveReward(UserID,1)
                end
                if redOrBlur == 2 then
                    slz_factionWar.giveReward(UserID,2)
                end
            else
                --蓝方胜利
                if redOrBlur == 1 then
                    slz_factionWar.giveReward(UserID,2)
                end
                if redOrBlur == 2 then
                    slz_factionWar.giveReward(UserID,1)
                end
            end
        end 
    end
end
function isSetRedOrBlur(redLV,blurLv)
    if tonumber(redLV) <= tonumber(blurLv) then
        return 1
    else
        return 2
    end
end
function slz_factionWar.giveReward(UserID,type)
    UserID = tonumber(UserID)
    type = tonumber(type)
    local rewardstr = ""
    local rewardList = {}
    if type == 1 then
        --胜利
        for r=1,#FactionWarData['slz_winner'].Value do
            local item = FactionWarData['slz_winner'].Value[r]
            rewardstr = rewardstr.. item[1].."#"..item[2].."&"
        end
        
        sendmail(UserID, 6667, "势力战胜利方奖励", "势力战胜利方奖励", rewardstr)
    else
        --失败
        for r=1,#FactionWarData['slz_loser'].Value do
            local item = FactionWarData['slz_loser'].Value[r]
            rewardstr = rewardstr.. item[1].."#"..item[2].."&"
        end
         sendmail(UserID, 6667, "势力战失败方奖励", "势力战失败方奖励", rewardstr)
    end
    sethumvar(UserID, VarCfg.U_SLZ_RedOrBlur, 0)
    sethumvar(UserID, VarCfg.U_ISSLZFactionWarEnter, 0)
    local postData = {
            Bag = "FactionWar",
            Panel = "FactionWarResultPanel",
            EnterData = {mode = 'slz',type = type}
        }
    Message.sendmsgEx(actor, "UserItemToOpenView","toOpenByData",postData)
    --退出战场
    slz_factionWar.exitMap(UserID)
end
--通知所有人弹框
function slz_factionWar.sendmsgToAllUser()
    local userList = getplaylist()
    -- 返回索引从0开始
    for k, v in pairs(userList) do
        local myLV = level(v) -- 玩家等级
        local RELEVEL = targetinfo(v, "RELEVEL") or 0  --玩家转职等级
        if myLV >= tonumber(FactionWarData['needLevel'].Value) and RELEVEL>=tonumber(FactionWarData['needZs'].Value) then
            Message.sendmsgEx(v, "UserItemToOpenView", "slzfactionWarDialog")
        end
    end
end
--退出战场
function slz_factionWar.exitMap(actor)
    local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营 (0=无阵营 1=正派 2=邪派)
    if playzy == 1 then
        mapmove(actor,zpWarInfo[1],zpWarInfo[3],zpWarInfo[4],zpWarInfo[5])
    end
    if playzy == 2 then
        mapmove(actor,fpWarInfo[1],fpWarInfo[3],fpWarInfo[4],fpWarInfo[5])
    end
end
--清理战场
function slz_factionWar.clearAllMap()
    local allUserIds = getmaprangeobjectid("801003", 111, 97, 1000, 9)
    if allUserIds and type(allUserIds) == "table" then
    for i=1,#allUserIds do
            mapmove(allUserIds[i],"130122",100,104,2)
            sethumvar(allUserIds[i], VarCfg.U_myFactionWarregistr, 0)
            sethumvar(allUserIds[i], VarCfg.U_ISFactionWarEnter, 0)
        end
    end
    sethumvar(0, VarCfg.A_KuaFuFactionWars, "")
end
--0 未开始 1报名 2PK
function situation()
    local A_KuaFuFactionWars = gethumvar(0, VarCfg.A_KuaFuFactionWars)
    if A_KuaFuFactionWars ~= "" then
        A_KuaFuFactionWars = json2tbl(A_KuaFuFactionWars)
        return A_KuaFuFactionWars.step + 1
    else
        return 0
    end
end
--报名
function slz_factionWar.registr(actor,data)
    if not situation() == 1 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    local myLV = level(actor) -- 玩家等级
    local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营 (0=无阵营 1=正派 2=邪派)
    local RELEVEL = targetinfo(actor, "RELEVEL") or 0  --玩家转职等级
    if myLV < tonumber(FactionWarData['needLevel'].Value) then
        return sendmsg(actor,9,"等级不足无法报名")
    end
    if RELEVEL < tonumber(FactionWarData['needZs'].Value) then
        return sendmsg(actor,9,"转职等级不足无法报名")
    end
    if tonumber(data.NpcID) == 114 then
        --正派报名
        if playzy ~= 1 then
            return sendmsg(actor,9,"此处为正派报名，阵营不符")
        end
    end
    if tonumber(data.NpcID) == 110 then
        --反派报名
        if playzy ~= 2 then
            return sendmsg(actor,9,"此处为反派报名，阵营不符")
        end
    end
    local isRegister = gethumvar(actor, VarCfg.U_ISSLZFactionWarEnter)
    if isRegister == 0 then
        sethumvar(actor, VarCfg.U_ISSLZFactionWarEnter, 1)
        sendmsg(actor,9,"报名成功")
    else
        sendmsg(actor,9,"您已报名")
    end
end
--取消报名
function slz_factionWar.canCelRegistr(actor,data)
    if not situation() == 1 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营 (0=无阵营 1=正派 2=邪派)
    if tonumber(data.NpcID) == 114 then
        --正派报名
        if playzy ~= 1 then
            return sendmsg(actor,9,"此处为正派报名，阵营不符")
        end
    end
    if tonumber(data.NpcID) == 110 then
        --反派报名
        if playzy ~= 2 then
            return sendmsg(actor,9,"此处为反派报名，阵营不符")
        end
    end
    local isRegister = gethumvar(actor, VarCfg.U_ISSLZFactionWarEnter)
    if isRegister == 1 then
        sethumvar(actor, VarCfg.U_ISSLZFactionWarEnter, 0)
        sendmsg(actor,9,"取消成功")
    else
        sendmsg(actor,9,"您还未报名")
    end
end
--中途进入
function slz_factionWar.toEnterMap(actor)
    if situation() == 1 or situation() == 0 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    if gethumvar(actor, VarCfg.U_ISSLZFactionWarEnter) == 0 then
        return sendmsg(actor,9,"本次势力战您未报名，无法进入")
    end
    if gethumvar(actor, VarCfg.U_SLZ_RedOrBlur == 0) then
        --未进入，分配红蓝阵营
        local warInfo = json2tbl(gethumvar(0, VarCfg.A_KuaFuFactionWars))
        if isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 1 then
            warInfo.redLV = warInfo.redLV + tonumber(level(actor))
            sethumvar(actor, VarCfg.U_SLZ_RedOrBlur, 1)
        end
        if isSetRedOrBlur(warInfo.redLV,warInfo.blurLV) == 2 then
            warInfo.blurLV = warInfo.blurLV + tonumber(level(actor))
            sethumvar(actor, VarCfg.U_SLZ_RedOrBlur, 2)
        end
    end
    map(actor, "801003")
end
--被击杀玩家 击杀玩家
function slz_factionWar.killPlayer(actor,target)
    local warInfo = gethumvar(0,VarCfg.A_KuaFuFactionWars)
    if warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        if warInfo.step == 2 then
            --1红2蓝
            local myRedOrBlur = gethumvar(actor, VarCfg.U_SLZ_RedOrBlur)
            if myRedOrBlur == 1 then
                warInfo.redScore = warInfo.redScore + tonumber(FactionWarData["killScoreNum"].Value)
                warInfo.resScoreDate = utcint64now()
            end
            if myRedOrBlur == 2 then
                warInfo.blurScore = warInfo.blurScore + tonumber(FactionWarData["killScoreNum"].Value)
                warInfo.blurScoreDate = utcint64now()
            end
            sethumvar(0, VarCfg.A_KuaFuFactionWars, tbl2json(warInfo))
        end
    end
end
--势力战内复活
function slz_factionWar.Realive(actor,data)
    local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
    realive(actor) -- 复活人物
    changeabil(actor, 1, "=", maxhp)
    changeabil(actor, 2, "=", maxmp)
    GameEvent.push(EventCfg.onPlayRealive, actor)
end

GameEvent.add(EventCfg.onPlayDie, function(actor, target)
    local warInfo = gethumvar(0,VarCfg.A_KuaFuFactionWars)
    if warInfo == "" then
    else
        warInfo = json2tbl(warInfo)
        if targetinfo(actor, "NEWMAP") == warInfo.MapID then
            if isplayer(target) then
                --击杀者是玩家
                slz_factionWar.killPlayer(actor,target)
            end
        end
    end
end, slz_factionWar)

--进入战争区 模式只能门派 3
GameEvent.add(EventCfg.goSwitchMap, function(actor, cur_mapid, former_mapid)
    local warInfo = gethumvar(0,VarCfg.A_KuaFuFactionWars)
    if warInfo == "" then
    else
        warInfo = json2tbl(warInfo)
        local isWarMap = false
        if cur_mapid == "801003" then
            isWarMap = true
        end
        if isWarMap then
            --进来按阵营分配敌对关系
            sendattackshowmode(actor, "21")
            sethumattackmode(actor,21, 0)
            local redOrBlur = gethumvar(actor, VarCfg.U_SLZ_RedOrBlur)
            attackmode(actor, 1001, redOrBlur, 1)
        else
            sendattackshowmode(actor, "")
        end
    end
end, slz_factionWar)

Message.RegisterNetMsg(ssrNetMsgCfg.slz_factionWar, slz_factionWar)
return slz_factionWar
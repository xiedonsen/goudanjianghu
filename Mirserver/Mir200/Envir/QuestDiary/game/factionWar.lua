factionWar = {}
local filname = "factionWar"
local FactionWarData = require("Envir/QuestDiary/game_config/cfgcsv/FactionWarData.lua")
--当前门派战情况
function situation()
    local warInfo = gethumvar(0,VarCfg.A_FactionWars)
    if warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        return warInfo.step + 1
    else
        return 0
    end
end

local function getFactionWarGuildName(guild)
    local name = targetinfo(guild, "GUILDNAME")
    if not name or name == "" then
        name = targetinfo(guild, "NAME")
    end
    if not name or name == "" then
        name = getstr(guild, "GUILDNAME")
    end
    if not name or name == "" then
        name = getguildinfo(tostring(guild) .. "_1")
    end
    return name or ""
end

local function buildFactionWarRankList()
    local rankList = {}
    local allGuildObj = getallguildid()
    if allGuildObj and type(allGuildObj) == "table" then
        for _, guild in pairs(allGuildObj) do
            local targetGuildInfo = getstr(guild, 'factionWarInfo')
            if targetGuildInfo ~= "" then
                local info = json2tbl(targetGuildInfo)
                if info and info.isRegister then
                    local guildLv = tonumber(getguildinfo(tostring(guild) .. "_13")) or 0
                    table.insert(rankList, {
                        guildObj = guild,
                        name = getFactionWarGuildName(guild),
                        lv = guildLv,
                        zx = "",
                        score = tonumber(info.allScore) or 0,
                        sortScore = tonumber(info.allScore) or 0,
                        sortDate = tonumber(info.allGetDate) or 0,
                    })
                end
            end
        end
    end
    table.sort(rankList, function(a, b)
        if a.sortScore ~= b.sortScore then
            return a.sortScore > b.sortScore
        end
        return a.sortDate < b.sortDate
    end)
    return rankList
end

local function buildFactionWarRegList(rankList)
    local regList = {}
    for _, info in ipairs(rankList) do
        table.insert(regList, { name = info.name or "" })
    end
    return regList
end

local function buildFactionWarTopLeaders(rankList)
    local topList = {}
    for i = 1, 5 do
        local info = rankList[i]
        if info then
            table.insert(topList, {
                guildName = info.name or "",
                userName = "",
                userId = 0,
            })
        else
            table.insert(topList, {
                guildName = "",
                userName = "",
                userId = 0,
            })
        end
    end
    return topList
end

function factionWar.buildClientPanelData(actor)
    local warInfo = gethumvar(0, VarCfg.A_FactionWars)
    local step = 0
    local inRegistrWindow = 0
    if warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        if warInfo then
            step = (tonumber(warInfo.step) or 0) + 1
            if tonumber(warInfo.step) == 0 then
                inRegistrWindow = 1
            end
        end
    end

    local isRegister = gethumvar(actor, VarCfg.U_myFactionWarregistr) or 0
    local U_ISFactionWarEnter = gethumvar(actor, VarCfg.U_ISFactionWarEnter) or 0
    local myGuildName = targetinfo(actor, "GUILDNAME") or ""
    local rankList = buildFactionWarRankList()
    local regList = buildFactionWarRegList(rankList)

    local btnStatus = 0
    if step == 1 then
        if tonumber(isRegister) == 1 then
            btnStatus = 2
        else
            btnStatus = 1
        end
    elseif step == 2 or step == 3 then
        if tonumber(isRegister) == 1 then
            if tonumber(U_ISFactionWarEnter) == 1 then
                btnStatus = 4
            else
                btnStatus = 3
            end
        else
            btnStatus = 0
        end
    else
        btnStatus = 0
    end

    return {
        fwStep = step,
        fwIsRegister = tonumber(isRegister) == 1 and 1 or 0,
        fwMyGuildName = myGuildName,
        fwRegList = regList,
        fwRankList = rankList,
        fwBtnStatus = btnStatus,
        fwTopLeaders = buildFactionWarTopLeaders(rankList),
        fwInRegistrWindow = inRegistrWindow,
    }
end

--弹框直接传到NPC边上
function factionWar.moveToNpc(actor)
    opennpcshowex(actor, 180, 100, 2)
end
--初始化门派战
function factionWar.startRegistr()
    --0 报名期间 1 第一阶段 2 BOSS阶段
    local warInfo = {
        step = 0,
        MapID = ""..utcint64now(),
        serverWarTime = math.floor(utcint64now() / 1000)
    }
    sethumvar(0, VarCfg.A_FactionWars, tbl2json(warInfo))
    
end
-- 开始战争 银币广场到战争区 130122-> 801002
function factionWar.startfactionwar()
    local warInfo = json2tbl(gethumvar(0,VarCfg.A_FactionWars))
    warInfo.step = 1
    --门派战时间为32分钟 前30分打架打BOSS 最后2分钟给捡东西时间
    warInfo.MapID = "801002"
    local allUserIds = getmaprangeobjectid("130122", 111, 97, 1000, 1)  
    --银币广场的人全部传过去
    if allUserIds and type(allUserIds) == "table" then
        for i=1,#allUserIds do
            if gethumvar(allUserIds[i], VarCfg.U_myFactionWarregistr) == 1 then
                sethumvar(allUserIds[i], VarCfg.U_ISFactionWarEnter, 1)
                map(allUserIds[i],"801002")
            end
        end
    end
    sethumvar(0, VarCfg.A_FactionWars, tbl2json(warInfo))
end
--门派战结束 20:20
function factionWar.finishPKWar()
    local warInfo = json2tbl(gethumvar(0,VarCfg.A_FactionWars))
    --判定胜负
    local result = factionWar.getMapGuild()
    -- result.winnerGuildObj 胜利方门派对象
    -- result.loseGuildObj 失败方门派对象
    factionWar.giveItemByGuildObj(result.winnerGuildObj,1)
    for i=1,#result.loseGuildObj do
        factionWar.giveItemByGuildObj(result.loseGuildObj[i],2)
    end
    warInfo.step = 2
    sethumvar(0, VarCfg.A_FactionWars, tbl2json(warInfo))
    --地图中间刷一只BOSS
    mongenex(warInfo.MapID, 112, 97, 1, moninfo(FactionWarData["BOSS"].Value.."_NAME"),1, -1, 0)
    factionWar.sendmsgToMapUser("BOSS已经刷新在中心，请前往击杀")
end
--通知所有人弹框
function factionWar.sendmsgToAllUser()
    local userList = getplaylist()
    -- 返回索引从0开始
    for k, v in pairs(userList) do
        Message.sendmsgEx(v, "UserItemToOpenView", "factionWarDialog")
    end
end
--给战争地图人发屏幕滚动消息
function factionWar.sendmsgToMapUser(msg,time)
    local warInfo = json2tbl(gethumvar(0,VarCfg.A_FactionWars))
    local allUserIds = getmaprangeobjectid(warInfo.MapID, 111, 97, 1000, 9)
    if allUserIds and type(allUserIds) == "table" then
        for i=1,#allUserIds do
            sendcentermsg(allUserIds[i],255,-1, msg, 5,1,"",0,300)
        end
    end
end
--退出战场
function factionWar.exitMap(actor)
    mapmove(actor,"130122",100,104,2)
end
--清理战场
function factionWar.clearAllMap()
    local allUserIds = getmaprangeobjectid("801002", 111, 97, 1000, 9)
    if allUserIds and type(allUserIds) == "table" then
        for i=1,#allUserIds do
            mapmove(allUserIds[i],"130122",100,104,2)
            sethumvar(allUserIds[i], VarCfg.U_myFactionWarregistr, 0)
            sethumvar(allUserIds[i], VarCfg.U_ISFactionWarEnter, 0)
        end
    end
    sethumvar(0, VarCfg.A_FactionWars, "")
end
--type 1 胜利 2失败 给奖励
function factionWar.giveItemByGuildObj(guildObj,type)
    local guildUserList = getguildmemberlist(tonumber(guildObj))
    if guildUserList then
        for index, UserID in pairs(guildUserList) do
            UserID = tonumber(UserID)
            local isRegister = gethumvar(UserID, VarCfg.U_myFactionWarregistr)
            local U_ISFactionWarEnter = gethumvar(UserID, VarCfg.U_ISFactionWarEnter)
            if isRegister == 1 and U_ISFactionWarEnter == 1 then
            -- if isRegister == 1 then
                --报名并且参加过
                if tonumber(type) == 1 then
                    --胜利
                    local rewardstr = ""
                    for r=1,#FactionWarData['winner'].Value do
                        local item = FactionWarData['winner'].Value[r]
                        rewardstr = rewardstr.. item[1].."#"..item[2].."&"
                    end
                    sendmail(UserID, 6666, "门派战获胜方奖励", "门派战段获胜方奖励", rewardstr)
                else
                    --失败 需要传送出去
                    local rewardstr = ""
                    for r=1,#FactionWarData['loser'].Value do
                        local item = FactionWarData['loser'].Value[r]
                        rewardstr = rewardstr.. item[1].."#"..item[2].."&"
                    end
                    sendmail(UserID, 6666, "门派战参与奖", "门派战参与奖", rewardstr)
                    --在战争区的人需要传送出来
                    if targetinfo(UserID, "NEWMAP") == "801002" then
                         mapmove(UserID,"130122",100,104,2)
                    end
                    sethumvar(UserID, VarCfg.U_myFactionWarregistr, 0)
                    sethumvar(UserID, VarCfg.U_ISFactionWarEnter, 0)
                end
                local postData = {
                        Bag = "FactionWar",
                        Panel = "FactionWarResultPanel",
                        EnterData = {mode = 'mpz',type = type}
                    }
                Message.sendmsgEx(actor, "UserItemToOpenView","toOpenByData",postData)
            end
        end
    end
end
--胜利判断
function factionWar.getMapGuild()
    local allGuildObj = getallguildid()
    local winnerGuildObj = nil
    local winnerScore = -1
    local winnerScoreDate = 0
    local loseGuild = {}
    local loser = nil
    for key, guild in pairs(allGuildObj) do
        local targetGuildInfo = getstr(guild, 'factionWarInfo')
        if targetGuildInfo ~= "" then
            targetGuildInfo = json2tbl(targetGuildInfo)
            if targetGuildInfo.isRegister then
                local targetGuildScore = tonumber(targetGuildInfo.allScore)
                if targetGuildScore > winnerScore then
                    if winnerScore > 0 then
                        table.insert(loseGuild,winnerGuildObj)
                    end
                    winnerGuildObj = guild
                    winnerScore = targetGuildScore
                    winnerScoreDate = tonumber(targetGuildInfo.allGetDate)
                elseif targetGuildScore == winnerScore then
                    if tonumber(targetGuildInfo.allGetDate) < winnerScoreDate then
                        if winnerScoreDate > 0 then
                            table.insert(loseGuild,winnerGuildObj)
                        end
                        winnerGuildObj = guild
                        winnerScore = targetGuildScore
                        winnerScoreDate = tonumber(targetGuildInfo.allGetDate)
                    else
                        table.insert(loseGuild,guild)
                    end
                else
                    table.insert(loseGuild,guild)
                end
             setstr(guild, "factionWarInfo", "")
            end
        end
    end
    local result = {
        ["loseGuildObj"] = loseGuild,
        ["winnerGuildObj"] = winnerGuildObj
    }
    return result
end
--门派战结束 20:30
function factionWar.finishBossWar()
    clearmapmon("801002", "*", "*", "*", "*", 0, 0)
end
--报名
function factionWar.registr(actor)
    if not situation() == 1 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    local guildID = targetinfo(actor,"GUILDID")
    if guildID == "" then
        return sendmsg(actor,9,"请先加入门派")
    end
    local guildObj = guildobj(guildID)
    local isRegister = gethumvar(actor, VarCfg.U_myFactionWarregistr)
    local guildLv = getguildinfo(guildObj.."_13")
    if tonumber(guildLv) < tonumber(FactionWarData.applyGuildLv.Value) then
        return sendmsg(actor,9,"门派等级至少达到3级才能报名")
    end
    local targetGuildInfo = {}
    targetGuildInfo.allScore = 0
    targetGuildInfo.allGetDate = utcint64now()
    targetGuildInfo.isRegister = true
    setstr(guildObj, "factionWarInfo", tbl2json(targetGuildInfo))
    if isRegister == 0 then
        sethumvar(actor, VarCfg.U_myFactionWarregistr, 1)
        sendmsg(actor,9,"报名成功")
    else
        sendmsg(actor,9,"您已报名")
    end
end
--取消报名
function factionWar.canCelRegistr(actor)
    if not situation() == 1 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    local isRegister = gethumvar(actor, VarCfg.U_myFactionWarregistr)
    if isRegister == 1 then
        sethumvar(actor, VarCfg.U_myFactionWarregistr, 0)
        sendmsg(actor,9,"取消成功")
    else
        sendmsg(actor,9,"您还未报名")
    end
end
--中途进入
function factionWar.toEnterMap(actor)
    if situation() == 1 or situation() == 0 then
        return sendmsg(actor,9,"当前非活动时间")
    end
    if gethumvar(actor, VarCfg.U_myFactionWarregistr) == 0 then
        return sendmsg(actor,9,"本次门派战您未报名，无法进入")
    end
    local warInfo = json2tbl(gethumvar(0,VarCfg.A_FactionWars))
    local isCanEnter = false
    --第一阶段只要报名就可以随时进
    if warInfo.step == 1 then
        isCanEnter = true
    end
    --第一阶段不进去，第二阶段就不能进
    local U_ISFactionWarEnter = gethumvar(actor, VarCfg.U_ISFactionWarEnter)
    if warInfo.step == 2 and U_ISFactionWarEnter == 1 then
        isCanEnter = true
    end
    if isCanEnter then
        map(actor, warInfo.MapID)
    else
        sendmsg(actor,9,"当前阶段无法进入")
    end
end
--被击杀玩家 击杀玩家
function factionWar.killPlayer(actor,target)
    local warInfo = gethumvar(0,VarCfg.A_FactionWars)
    if warInfo ~= "" then
        warInfo = json2tbl(warInfo)
        if warInfo.step == 1 then
            --门派数据
            local targetGuildId = targetinfo(target,"GUILDID")
            local targetguildObj = guildobj(targetGuildId)
            local targetGuildInfo = json2tbl(getstr(targetguildObj, 'factionWarInfo'))
            local addScore = tonumber(FactionWarData["killScoreNum"].Value)
            --处理加分
            targetGuildInfo.allScore = targetGuildInfo.allScore  + addScore
            targetGuildInfo.allGetDate = utcint64now()  
            setstr(targetguildObj, "factionWarInfo", tbl2json(targetGuildInfo))
        end
    end
end
--门派战内复活
function factionWar.Realive(actor)
    local maxhp, maxmp = abil(actor, 1), abil(actor, 2)
    if money(actor, 1) < 1000 then
        return sendmsg(actor,9,"银两不足，无法复活")
    end
    delItemNum(actor,1,1000)
    realive(actor) -- 复活人物
    changeabil(actor, 1, "=", maxhp)
    changeabil(actor, 2, "=", maxmp)
    GameEvent.push(EventCfg.onPlayRealive, actor)
end

GameEvent.add(EventCfg.onPlayDie, function(actor, target)
    local warInfo = gethumvar(0,VarCfg.A_FactionWars)
    if warInfo == "" then
    else
        warInfo = json2tbl(warInfo)
        if targetinfo(actor, "NEWMAP") == warInfo.MapID then
            if isplayer(target) then
                --击杀者是玩家
                factionWar.killPlayer(actor,target)
            end
        end
    end
end, factionWar)

--进入战争区 模式只能门派 3
GameEvent.add(EventCfg.goSwitchMap, function(actor, cur_mapid, former_mapid)
    local warInfo = gethumvar(0,VarCfg.A_FactionWars)
    if warInfo == "" then
    else
        warInfo = json2tbl(warInfo)
        -- 自动拾取
        local autoPick = gethumvar(actor,VarCfg.U_AutoPick)
        if autoPick == 1 then
            pickupitems(actor, autoPick, 10, 500,999)
        end
        local isWarMap = false
        if cur_mapid == warInfo.MapID then
            isWarMap = true
        end
        if isWarMap then
            --进来自动关闭
            pickupitems(actor, 0, 10, 500,999)
            sethumvar(actor, VarCfg.U_ISFactionWarEnter, 1)
            sendattackshowmode(actor, "3")
            sethumattackmode(actor,3, 0)
        else
            sendattackshowmode(actor, "")
        end
    end
end, factionWar)

Message.RegisterNetMsg(ssrNetMsgCfg.factionWar, factionWar)
return factionWar

MentorShip = {}
local filname = "MentorShip"
local MasterApprenticeShip = require("Envir/QuestDiary/game_config/cfgcsv/MasterApprenticeShip.lua")
local Master_and_apprentice = require("Envir/QuestDiary/game_config/cfgcsv/Master_and_apprentice.lua")
local mentorShipMon= require("Envir/QuestDiary/game_config/cfgcsv/mentorShipMon.lua")
local needLevel = require("Envir/QuestDiary/game_config/Level.lua")
local StoreData = require("Envir/QuestDiary/game_config/Store.lua")
local SkillUpgrade = require("Envir/QuestDiary/game_config/SkillUpgrade.lua")
function seledata(v,fb)
    if v ~= nil then
        return v
    end
    return fb
end
function getViewTextByIsPC(actor,text)
    local isPC = clientflag(actor) == 1
    local newText = text
    if isPC then
        return "PC"..text
    end
    -- dump(newText)
    return newText
end

function MentorShip.getMasterList(actor,data)
    local getNum = 2
    if data == "*" then
        getNum = 2
    else
        getNum = 300
    end
    local allMasterList = custgetvarbyname(0,"master",getNum)
    local resultList = {}
    if allMasterList then
        for userId,v in pairs(allMasterList)  do
             local user = json2tbl(v)
            if v and tonumber(userId) ~= tonumber(userid(actor)) and (string.find(user.UserName,data) or data == "*") then
                resultList[userId]=user
            end
        end
    end
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,'FindMentorPanel'),"OnRecvMentorList", resultList)
end
--成为师傅
function MentorShip.applyToMaster(actor,data)
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation ~= "" then
        myRelation = json2tbl(myRelation)
        if #myRelation.apprentice == 3 then
            return sendmsg(actor,9,"徒弟已满")
        end 
    end
    local newObj = data
    local userId = userid(actor)
    local masterInfo = {
        UserID = userId,
        UserName = username(userId),
        GuildName = targetinfo(userId,"GUILDNAME"),--行会名字
        AvatarID = targetinfo(userId,"AVATARID"),
        PhotoframeID = targetinfo(userId,"PHOTOFRAMEID"),
        Job = job(userId),
        Level = level(userId),
        Sex = gender(userId),
        MapName = targetinfo(userId,"MAPTITLE"),
        PublishGender = seledata(data.gender,(seledata(gender(userId),"保密"))),
        PublishOnline = data.online,
        PublishMap = data.map, -- 当前城市名字
        bodyId = data.bodyId,
		headId = data.headId,
        weaponId = data.rWeapon,
        wingId = data.wingId,
		faceId = data.faceId,
        goodEvilid =targetinfo(userId,"GOODEVILID")
    }
    defcustvar(0,userId,"master",1)
    sefcustvar(0,userId,"master", tbl2json(masterInfo))
end
--成为徒弟
function MentorShip.applyToApprentice(actor,data)
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation ~= "" then
        myRelation = json2tbl(myRelation)
        if myRelation.myMaster and myRelation.myMaster.UserID then
            return sendmsg(actor,9,"已有师傅")
        end
    end
    local newObj = data
    local userId = userid(actor)
    local masterInfo = {
        UserID = userId,
        UserName = username(userId),
        GuildName = targetinfo(userId,"GUILDNAME"),--行会名字
        AvatarID = targetinfo(userId,"AVATARID"),
        PhotoframeID = targetinfo(userId,"PHOTOFRAMEID"),
        Job = job(userId),
        Level = level(userId),
        Sex = gender(userId),
        MapName = targetinfo(userId,"MAPTITLE"),
        PublishGender = seledata(data.gender,(seledata(gender(userId),"保密"))),
        PublishOnline = data.online,
        PublishMap = data.map, -- 当前城市名字
        bodyId = data.bodyId,
		headId = data.headId,
        weaponId = data.rWeapon,
        wingId = data.wingId,
		faceId = data.faceId,
        goodEvilid =targetinfo(userId,"GOODEVILID")
    }
    defcustvar(0,userId,"quanApparence",1)
    sefcustvar(0,userId,"quanApparence",tbl2json(masterInfo))
end
--申请拜师
function MentorShip.ApplyMentor(actor,data)
    --当前我的师徒关系
    local getMasterAndAppr = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if getMasterAndAppr == "" then
        getMasterAndAppr = {
            myMaster=nil,
            apprentice={}
        }
    else
        getMasterAndAppr = json2tbl(getMasterAndAppr)
    end
    if getMasterAndAppr.myMaster and getMasterAndAppr.myMaster.UserID then
        --有师傅了
        sendmsg(actor,9,"[color=#ff0000]已有师傅，无法申请[/color]")
        return 
    end
    --是否能拜师判断
    local myLv = level(actor)
    local targetData = data
    local targetLv = targetData.Level
    if (targetLv - myLv )< tonumber(MasterApprenticeShip["min_apply"].VALUE) then
         sendmsg(actor,9,"[color=#ff0000]因等级原因无法结成师徒[/color]")
        return 
    end
    if job(actor) ~= targetData.Job then
         sendmsg(actor,9,"[color=#ff0000]因职业原因无法结成师徒[/color]")
         return 
    end
    if  tonumber(targetinfo(actor,"GOODEVILID")) > 0 then
        if targetinfo(actor,"GOODEVILID") ~= targetData.goodEvilid then
            sendmsg(actor,9,"[color=#ff0000]因阵营原因无法结成师徒[/color]")
            return 
        end
    end
    --可以拜师
    --目标的申请拜师列表
    local ApprApplyList = getcustvar("11_"..data.UserID.."_".."t_ApprApplyList")
    if ApprApplyList == "" then
        ApprApplyList = {}
    else
        ApprApplyList = json2tbl(ApprApplyList)
    end
    local isCan = true
    for i=1,#ApprApplyList do
        if tonumber(ApprApplyList[i].UserID) == tonumber(userid(actor)) then
            sendmsg(actor,9,"[color=#ff0000]已向该玩家发送申请[/color]")
            isCan = false 
            break
        end
    end
    if isCan then
        sendmsg(actor,9,"[color=#ff0000]申请已发送[/color]")
        local myInfo = {
            UserID = userid(actor),
            UserName = username(actor),
            GuildName = targetinfo(actor,"GUILDNAME"),--行会名字
            AvatarID = targetinfo(actor,"AVATARID"),
            PhotoframeID = targetinfo(actor,"PHOTOFRAMEID"),
            Job = job(actor),
            Level = level(actor),
            Sex = gender(actor),
            zsLevel = targetinfo(actor, 'RELEVEL'),
            GOODEVILID = targetinfo(actor, "GOODEVILID")
        }
        ApprApplyList[#ApprApplyList+1] = myInfo
        --师傅的徒弟申请列表
        defcustvar(11,data.UserID,'t_ApprApplyList',1)
        sefcustvar(11,data.UserID,'t_ApprApplyList',tbl2json(ApprApplyList))
        local isPC = clientflag(actor) == 1
        if isPC then
            Message.sendmsgEx(data.UserID, "UserItemToOpenView", "addApplyBubblePC")
        else
            Message.sendmsgEx(data.UserID, "UserItemToOpenView", "addApplyBubble")
        end
    end
end
--申请收徒
function MentorShip.ApplyApprentice(actor,data) 
    local getMasterAndAppr = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if getMasterAndAppr == "" then
        getMasterAndAppr = {
            myMaster=nil,
            apprentice={}
        }
    else
        getMasterAndAppr = json2tbl(getMasterAndAppr)
    end
     if #getMasterAndAppr.apprentice >= 3 then
        sendmsg(actor,9,"[color=#ff0000]徒弟已满，无法申请[/color]")
        return 
    end
    --是否能收徒判断
    local myLv = level(actor)
    local targetData = data
    local targetLv = targetData.Level
    if ( myLv - targetLv ) < tonumber(MasterApprenticeShip["min_apply"].VALUE) then
        sendmsg(actor,9,"[color=#ff0000]因等级原因无法结成师徒[/color]")
        return 
    end
     if job(actor) ~= targetData.Job then
         sendmsg(actor,9,"[color=#ff0000]因职业原因无法结成师徒[/color]")
         return 
    end
     if  tonumber(targetData.goodEvilid) > 0 then
        if targetinfo(actor,"GOODEVILID") ~= targetData.goodEvilid then
            sendmsg(actor,9,"[color=#ff0000]因阵营原因无法结成师徒[/color]")
            return 
        end
    end
    --可以收徒
    --目标的申请收徒列表
    local MentorApplyList = getcustvar("11_"..data.UserID.."_".."t_MentorApplyList")
    if MentorApplyList == "" then
        MentorApplyList = {}
    else
        MentorApplyList = json2tbl(MentorApplyList)
    end
    local isCan = true
    for i=1,#MentorApplyList do
        if tonumber(MentorApplyList[i].UserID) == tonumber(userid(actor)) then
            sendmsg(actor,9,"[color=#ff0000]已向该玩家发送申请[/color]")
            isCan = false 
            break
        end
    end
    if isCan then
        sendmsg(actor,9,"[color=#ff0000]申请已发送[/color]")
        local myInfo = {
            UserID = userid(actor),
            UserName = username(actor),
            GuildName = targetinfo(actor,"GUILDNAME"),--行会名字
            AvatarID = targetinfo(actor,"AVATARID"),
            PhotoframeID = targetinfo(actor,"PHOTOFRAMEID"),
            Job = job(actor),
            Level = level(actor),
            Sex = gender(actor),
            zsLevel = targetinfo(actor, 'RELEVEL'),
            GOODEVILID = targetinfo(actor, "GOODEVILID")
        }
        MentorApplyList[#MentorApplyList+1] = myInfo
        --徒弟的师傅申请列表
        defcustvar(11,data.UserID,'t_MentorApplyList',1)
        sefcustvar(11,data.UserID,'t_MentorApplyList',tbl2json(MentorApplyList))
         local isPC = clientflag(actor) == 1
        if isPC then
            Message.sendmsgEx(data.UserID, "UserItemToOpenView", "addApplyBubblePC")
        else
            Message.sendmsgEx(data.UserID, "UserItemToOpenView", "addApplyBubble")
        end
    end
end
function MentorShip.getApprenticeList(actor,data)
    local getNum = 2
    if data == "*" then
        getNum = 2
    else
        getNum = 300
    end
    local allApparenceList = custgetvarbyname(0,"quanApparence",getNum)
    local resultList = {}
    if allApparenceList then
        for userId,v in pairs(allApparenceList) do
            local user = json2tbl(v)
            if v and tonumber(userId) ~= tonumber(userid(actor)) and ( string.find(user.UserName,data) or data == "*") then
                resultList[userId]=user
            end
        end
    end
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,"FindApprenticePanel"),"OnRecvApprenticeList", resultList)
end
function MentorShip.GetApplyList(actor,data)
    --mode 1 申请收徒列表 2 申请拜师列表
    local result = {}
    if tonumber(data) == 1 then
        result = getcustvar("11_"..userid(actor).."_".."t_MentorApplyList")
    end
    if tonumber(data) == 2 then
        result = getcustvar("11_"..userid(actor).."_".."t_ApprApplyList")
    end
    if tonumber(data) == 3 then
        local result1 = getcustvar("11_"..userid(actor).."_".."t_MentorApplyList")
        local result2 = getcustvar("11_"..userid(actor).."_".."t_ApprApplyList")
        if result1 == "" then
            result1 = {}
        else
            result1 = json2tbl(result1)
        end
        if result2 == "" then
            result2 = {}
        else
            result2 = json2tbl(result2)
        end
        ---申请收徒
        for i = 1,#result1 do
            result1[i].todoType = 2
            table.insert(result,result1[i])
        end
        --申请拜师
         for w = 1,#result2 do
            result2[w].todoType = 1
            table.insert(result,result2[w])
        end
    end
    if tonumber(data) == 3 then
        Message.sendmsgEx(actor, getViewTextByIsPC(actor,"MyShipApplyLists"),"setList", result)
    else
        if result == "" then
            result = {}
        else
            result = json2tbl(result)
        end
        Message.sendmsgEx(actor, getViewTextByIsPC(actor,"ShipApplyLists"),"setList", result)
    end
   
end
function MentorShip.doOper(actor,data)
    local mode = data.mode
    local status = data.status
    local targetData = data.targetData
    local myInfo = {
        UserID = userid(actor),
        UserName = username(actor),
        GuildName = targetinfo(actor,"GUILDNAME"),--行会名字
        AvatarID = targetinfo(actor,"AVATARID"),
        PhotoframeID = targetinfo(actor,"PHOTOFRAMEID"),
        Job = job(actor),
        Level = level(actor),
        Sex = gender(actor),
        zsLevel = targetinfo(actor, 'RELEVEL'),
        goodEvilid = targetinfo(actor, "GOODEVILID")
    }
    --我的师徒关系
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    --申请成为我的徒弟的师徒关系
    local targetRelation = getcustvar("11_"..targetData.UserID.."_".."t_MasterAndApprt")
    --全局徒弟列表
    local allApprenticeList = custgetvarbyname(0,"quanApparence",1)
    if myRelation == "" then
        myRelation = {
            myMaster={},
            apprentice={},
            applyRemoveMyAppliction = {},
            applyRemoveMyMaster = nil,
            applyRemoveMyMasterById = nil
        }
    else
        myRelation = json2tbl(myRelation)
    end
    if targetRelation == "" then
        targetRelation = {
            myMaster={},
            apprentice={},
            applyRemoveMyAppliction = {},
            applyRemoveMyMaster = nil,
            applyRemoveMyMasterById = nil
        }
    else
        targetRelation = json2tbl(targetRelation)
    end
    --申请收徒
    if mode == 1 then
        --操作是否成为我的师傅
        if status == 1 then
            if myRelation.myMaster and myRelation.myMaster.UserID then
                sendmsg(actor,9,"[color=#ff0000]已有师傅，无法再拜师[/color]")
                return 
            else
                myRelation.myMaster = targetData
            end
            if #targetRelation.apprentice >= 3 then
                sendmsg(actor,9,"[color=#ff0000]对方徒弟已满[/color]")
                return 
            else
                targetRelation.apprentice[#targetRelation.apprentice + 1] = myInfo
                --移除徒弟列表
                sefcustvar(0,userid(actor),"quanApparence",nil)
            end
             if #targetRelation.apprentice == 3 then
            --徒弟收满了，删掉师徒列表
                sefcustvar(0,targetData.UserID,"master",nil)
            end
        end
         --删掉这条申请记录
        local result =  json2tbl(getcustvar("11_"..userid(actor).."_".."t_MentorApplyList"))
        local which = 0 
        for i=1,#result do
            if result[i].UserID == targetData.UserID then
                which = i
            end
        end
        table.remove(result,which)
        defcustvar(11,userid(actor),'t_MentorApplyList',1)
        sefcustvar(11,userid(actor),'t_MentorApplyList',tbl2json(result))
        --设置自己的师徒关系
        defcustvar(11,userid(actor),'t_MasterAndApprt',1)
        sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
        --设置师傅的师徒关系
        defcustvar(11,targetData.UserID,'t_MasterAndApprt',1)
        sefcustvar(11,targetData.UserID,'t_MasterAndApprt',tbl2json(targetRelation))
        --初始化徒弟任务进度
        MentorShip.setApprenticeTask(userid(actor),userid(actor))
    end
    --申请拜师
    if mode == 2 then
        --操作是否成为我的徒弟
        if status == 1 then
            --通过
            if #myRelation.apprentice == 3 then
                --徒弟已满，无法再收
                sendmsg(actor,9,"[color=#ff0000]徒弟已满，无法再收新徒弟[/color]")
                return 
            else
                myRelation.apprentice[#myRelation.apprentice+1] =  targetData
            end
            if targetRelation.myMaster and targetRelation.myMaster.UserID then
                sendmsg(actor,9,"[color=#ff0000]对方已有师傅[/color]")
                return 
            else
                targetRelation.myMaster = myInfo
                --移除徒弟列表
                sefcustvar(0,targetData.UserID,"quanApparence",nil)
            end
        end
        if #myRelation.apprentice == 3 then
            --徒弟收满了，删掉师徒列表
            sefcustvar(0,targetData.UserID,"master",nil)
        end
        --删掉这条申请记录
        local result =  json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprApplyList"))
        local which = 0 
        for i=1,#result do
             if result[i].UserID == targetData.UserID then
                 which = i
            end
        end
        table.remove(result,which)
        defcustvar(11,userid(actor),'t_ApprApplyList',1)
        sefcustvar(11,userid(actor),'t_ApprApplyList',tbl2json(result))
        --设置自己的师徒关系
        defcustvar(11,userid(actor),'t_MasterAndApprt',1)
        sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
        --设置徒弟的师徒关系
        defcustvar(11,targetData.UserID,'t_MasterAndApprt',1)
        sefcustvar(11,targetData.UserID,'t_MasterAndApprt',tbl2json(targetRelation))

        --初始化徒弟任务进度
        MentorShip.setApprenticeTask(actor,targetData.UserID)
        if data.fromPanel == 'MyShipApplyLists' then
        else
            MentorShip.GetApplyList(actor,2)
        end
    end
    MentorShip.GetMyRelation(actor)
    MentorShip.GetMyRelation(targetData.UserID)
    if data.fromPanel == 'MyShipApplyLists' then
        MentorShip.GetApplyList(actor,3)
    elseif mode == 1 then
        MentorShip.GetApplyList(actor,1)
    elseif mode == 2 then
        MentorShip.GetApplyList(actor,2)
    end
end
--初始化进度
function MentorShip.setApprenticeTask(actor,userId)
    local taskProgressList = {}
    local today = year(actor).."年"..month(actor).."月"..day(actor).."日"
    taskProgressList['bondDate'] = today
    taskProgressList['bondDateTimes'] = math.floor(utcint64now()/1000)
    taskProgressList['skillList']= {}
    taskProgressList['progressLv'] = 5
    taskProgressList['progressPer'] = 0
    defcustvar(11,userId,'t_ApprenticeTaskPro',1)
    sefcustvar(11,userId,'t_ApprenticeTaskPro',tbl2json(taskProgressList))
    sethumvar(userId, VarCfg.U_MentorShop_GXDLV, 5)
    sethumvar(userId, VarCfg.U_MentorShop_GXDJY, 0)
    GameEvent.push(EventCfg.onTaskFinishMentorShip, userId, 5)
    -- MentorShip.GetMyRelation(userId)
end
--获取右边对应的数据
function MentorShip.getApprenticeInfo(actor,data)
    --我的师徒关系
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation == "" then
        myRelation = {
            myMaster=nil,
            apprentice={},
            applyRemoveMyMaster = nil,
            applyRemoveMyMasterById = nil,
            applyRemoveMyAppliction = {}
        }
    else
        myRelation = json2tbl(myRelation)
    end
    if myRelation.myMaster and myRelation.myMaster.UserID == tonumber(data.UserID) then
        --看的是我的师傅
        MentorShip.getApprenticeInfoByUserID(tonumber(data.UserID) ,userid(actor),userid(actor))
    else
        --看的是我的徒弟
        MentorShip.getApprenticeInfoByUserID(userid(actor) ,tonumber(data.UserID),userid(actor))
    end
end

function MentorShip.getApprenticeInfoByUserID(masterID,ApplyApprenticeID,viewUserID)
    local myRelation = getcustvar("11_"..viewUserID.."_".."t_MasterAndApprt")
    if myRelation == "" then
        myRelation = {
            applyRemoveMyMaster = nil,
            applyRemoveMyMasterById = nil,
            applyRemoveMyAppliction = {}
        }
    else
        myRelation = json2tbl(myRelation)
    end
    local newResult = {
        taskProgressList = {},
        applyRemoveMyMaster = nil,
        applyRemoveMyMasterById = nil,
        applyRemoveMyAppliction = {}
    }
    newResult.applyRemoveMyAppliction = myRelation.applyRemoveMyAppliction
    newResult.applyRemoveMyMaster = myRelation.applyRemoveMyMaster
    newResult.applyRemoveMyMasterById = myRelation.applyRemoveMyMasterById
    local taskProgressList =  json2tbl(getcustvar("11_"..ApplyApprenticeID.."_".."t_ApprenticeTaskPro"))
    newResult.taskProgressList = taskProgressList
    if masterID == viewUserID then
        newResult.targetUserID = ApplyApprenticeID
    else
        newResult.targetUserID = masterID
    end
    Message.sendmsgEx(tonumber(viewUserID), getViewTextByIsPC(tonumber(viewUserID),'MentorShipPanel'),"resetData", newResult)
end
--更新数据
function MentorShip.updateData(UserID)
    UserID = tonumber(UserID)
    local myRelation = json2tbl(getcustvar("11_"..UserID.."_".."t_MasterAndApprt"))
    local myInfo = {
        UserID = UserID,
        UserName = username(UserID),
        GuildName = targetinfo(UserID,"GUILDNAME"),--行会名字
        AvatarID = targetinfo(UserID,"AVATARID"),
        PhotoframeID = targetinfo(UserID,"PHOTOFRAMEID"),
        Job = job(UserID),
        Level = level(UserID),
        Sex = gender(UserID),
        zsLevel = targetinfo(UserID, 'RELEVEL'),
        goodEvilid = targetinfo(UserID, "GOODEVILID")
    }
    if myRelation.myMaster and myRelation.myMaster.UserID then
        --更新我师傅那边的数据
        local masterInfo = json2tbl(getcustvar("11_"..myRelation.myMaster.UserID.."_".."t_MasterAndApprt"))
        for i = 1,#masterInfo.apprentice do
            if tonumber(masterInfo.apprentice[i].UserID) == tonumber(UserID) then
                masterInfo.apprentice[i] = myInfo
            end
        end
        sefcustvar(11,myRelation.myMaster.UserID,'t_MasterAndApprt',tbl2json(masterInfo))
    end
    if #myRelation.apprentice > 0 then
        --更新我徒弟那边的数据
        for w=1,#myRelation.apprentice do
            local apprenticeId = myRelation.apprentice[w].UserID
            local apprenticeInfo = json2tbl(getcustvar("11_"..apprenticeId.."_".."t_MasterAndApprt"))
            apprenticeInfo.myMaster = myInfo
            sefcustvar(11,apprenticeId,'t_MasterAndApprt',tbl2json(apprenticeInfo))
        end
    end
    return myInfo
end
--师徒关系
function MentorShip.GetMyRelation(actor)
    local myRelation = ""
    myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation ~= "" then
        myRelation = json2tbl(myRelation)
    else
        myRelation = {
            myMaster=nil,
            apprentice={},
            applyRemoveMyMaster = nil,
            applyRemoveMyMasterById = nil,
            applyRemoveMyAppliction = {}
        }
    end
    local newResult = {
        myUserId = userid(actor),
        myMaster = nil,
        apprentice = {},
        taskProgressList = {},
        applyRemoveMyMaster = nil,
        applyRemoveMyMasterById = nil,
        applyRemoveMyAppliction = {}
    }
    local baseUserId = nil
    if myRelation.myMaster and myRelation.myMaster.UserID then
        myRelation.myMaster.IsOnline = checkstate(myRelation.myMaster.UserID, 2)
        if myRelation.myMaster.IsOnline then
            myRelation.myMaster = MentorShip.updateData(myRelation.myMaster.UserID)
            myRelation.myMaster.IsOnline = true
        end
        newResult.myMaster= myRelation.myMaster
        baseUserId = userid(actor)
    end
    if #myRelation.apprentice > 0 then
        for i = 1, #myRelation.apprentice do
            local apprentice = myRelation.apprentice[i]
            apprentice.IsOnline = checkstate(apprentice.UserID, 2)
             if apprentice.IsOnline then
               apprentice = MentorShip.updateData(apprentice.UserID)
               apprentice.IsOnline = true
            end
            table.insert(newResult.apprentice,apprentice)
        end
        if baseUserId then
        else
            baseUserId = myRelation.apprentice[1].UserID
        end
    end
    --我和徒弟的解除关系数据
    newResult.applyRemoveMyAppliction = myRelation.applyRemoveMyAppliction
    newResult.applyRemoveMyMaster = myRelation.applyRemoveMyMaster
    newResult.applyRemoveMyMasterById = myRelation.applyRemoveMyMasterById
    if baseUserId then
        --更新新增的任务
        local taskProgressList = json2tbl(getcustvar("11_"..baseUserId.."_".."t_ApprenticeTaskPro"))
        local gxdTask = json2tbl(getcustvar("11_"..baseUserId.."_".."t_ApprenticeGxdTask"))
        newResult.taskProgressList = taskProgressList
        newResult.taskProgressList.UserID = baseUserId
        newResult.gxdTask = gxdTask
    end
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,"MentorShipPanel"),"setData", newResult)
end

function MentorShip.getMySkillList(actor)
    local skillList = getallskillid(actor) 
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,"MentorShipTeach"),"setMySkillList", skillList)
end

function MentorShip.addSkillToApplication(actor,skillinfo)
    local UserID = skillinfo.UserId
    local selectIndex = skillinfo.setSkillIndex
    local taskProgressList = json2tbl(getcustvar("11_"..UserID.."_".."t_ApprenticeTaskPro"))
    local oldSkill = {}
    taskProgressList['skillList'][''..selectIndex] = {
        skillId = skillinfo.SkillId,
        level = 1,
    }
    sefcustvar(11,UserID,'t_ApprenticeTaskPro',tbl2json(taskProgressList))
    --加新技能
    addskill(UserID, skillinfo.SkillId, 1)
    local data = {
        UserID = UserID,
    }
    MentorShip.getApprenticeInfo(actor,data)
end
function MentorShip.setApplicationSkill(actor,userId,skillInfo)
    --给徒弟加新技能
    --判断徒弟是否已经自己学习技能
    local isCan = getmagicinfo(actor, tonumber(skillInfo.skillId), 6) == 1 -- 获取角色技能是否已学习
    if isCan then
    else
        addskill(userId, skillInfo.skillId, skillInfo.level)
    end
end

function MentorShip.changeCheckBox(actor,data)
    sethumvar(actor,VarCfg.U_IsShowDialog,data)
end

function MentorShip.applyRemove(actor,data)
    --  data.UserID  目标对象id
    --我的师徒关系
    local myRelation = json2tbl(getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt"))
    local masterUserId = nil
    local applictionUserId = nil
    local targetUserId = nil
    local sendWhich = 'showTimeOut'
    if tonumber(data.type) == 1 then
        --解除我和我师傅的
        applictionUserId = userid(actor)
        masterUserId = myRelation.myMaster.UserID
        targetUserId = myRelation.myMaster.UserID
        -- 目标解除关系列表
         local targetRelation = json2tbl(getcustvar("11_"..targetUserId.."_".."t_MasterAndApprt"))
        --如果已经在倒计时，直接解除
        if myRelation.applyRemoveMyMaster then
            sendWhich = 'refushAll'
            MentorShip.breakShip(masterUserId,applictionUserId)
        else
            myRelation.applyRemoveMyMaster = utcint64now() --记录时间 24小时解除
            myRelation.applyRemoveMyMasterById = userid(actor)
            --师傅那边的徒弟解除情况
            targetRelation.applyRemoveMyAppliction[""..applictionUserId] = {
                date = utcint64now(),
                byUserId = userid(actor)
            }
             if checkstate(targetUserId, 2) then
                Message.sendmsgEx(targetUserId, getViewTextByIsPC(targetUserId,"UserItemToOpenView"), "addBubble")
             else
                --发邮件
                sendmail(targetUserId, 1, "解除师徒通知", "解除师徒通知")
             end
            sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
            sefcustvar(11,targetUserId,'t_MasterAndApprt',tbl2json(targetRelation))
        end
    else
        masterUserId = userid(actor)
        applictionUserId = data.UserID
        targetUserId = data.UserID
        local targetRelation = json2tbl(getcustvar("11_"..targetUserId.."_".."t_MasterAndApprt"))
        --解除我和徒弟的
        if myRelation.applyRemoveMyAppliction[""..targetUserId] then
            sendWhich = 'refushAll'
            MentorShip.breakShip(masterUserId,applictionUserId)
        else
            myRelation.applyRemoveMyAppliction[""..targetUserId] = {
                date = utcint64now(),
                byUserId = userid(actor)
            } 
            --徒弟的师傅解除时间
            targetRelation.applyRemoveMyMaster = utcint64now() --记录时间 24小时解除
            targetRelation.applyRemoveMyMasterById = userid(actor)
             if checkstate(targetUserId, 2) then
                Message.sendmsgEx(targetUserId, getViewTextByIsPC(targetUserId,"UserItemToOpenView"), "addBubble")
             else
                --发邮件
                sendmail(targetUserId, 1, "解除师徒通知", "解除师徒通知")
            end
            sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
            sefcustvar(11,targetUserId,'t_MasterAndApprt',tbl2json(targetRelation))
        end
    end
    -- if  sendWhich == 'showTimeOut' then
    if sendWhich == 'refushAll' then
    else
        MentorShip.getApprenticeInfoByUserID(masterUserId,applictionUserId,masterUserId)
        MentorShip.getApprenticeInfoByUserID(masterUserId,applictionUserId,applictionUserId)
        --1 我的师傅  0 我的徒弟
        MentorShip.todoAddBreak(actor,targetUserId,data.type)
        if data.type == 1 then
            addtimerex(actor, 201, 1000, 86400,"@ontimer201","")
        else
            addtimerex(actor, 200, 1000, 86400,"@ontimer200","")
        end 
    end
    
    -- end
end
function MentorShip.cancelApplyBreak(actor,data)
    --申请人取消了
    local myRelation = json2tbl(getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt"))
    local masterUserId = nil
    local applictionUserId = nil
    local targetUserId = nil
    if data.type == 1 then
        --取消我和我师傅的
        applictionUserId = userid(actor)
        masterUserId = myRelation.myMaster.UserID
        targetUserId = myRelation.myMaster.UserID
        local targetRelation = json2tbl(getcustvar("11_"..masterUserId.."_".."t_MasterAndApprt"))
        myRelation.applyRemoveMyMaster = nil
        myRelation.applyRemoveMyMasterById = nil
        --师傅那边的徒弟解除情况
        targetRelation.applyRemoveMyAppliction[""..applictionUserId] = nil
        sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
        sefcustvar(11,targetUserId,'t_MasterAndApprt',tbl2json(targetRelation))
    else
        --取消我和我的徒弟  徒弟是师傅解除时间 师傅的徒弟解除数组中去一个
        masterUserId = userid(actor)
        applictionUserId = data.UserID
        targetUserId = data.UserID
        local targetRelation = json2tbl(getcustvar("11_"..applictionUserId.."_".."t_MasterAndApprt"))
        myRelation.applyRemoveMyAppliction[""..applictionUserId] = nil
        --徒弟的师傅解除时间
        targetRelation.applyRemoveMyMaster = nil
        targetRelation.applyRemoveMyMasterById = nil
        sefcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(myRelation))
        sefcustvar(11,targetUserId,'t_MasterAndApprt',tbl2json(targetRelation))
    end
    MentorShip.todoDelBreakApply(masterUserId,applictionUserId)
    MentorShip.todoDelBreakApply(applictionUserId,masterUserId)
    MentorShip.getApprenticeInfoByUserID(masterUserId,applictionUserId, userid(actor))
    MentorShip.getApprenticeInfoByUserID(masterUserId, applictionUserId, targetUserId)
end
function MentorShip.clearThisRelationship(actor,data)
    -- {masterUserId = data.masterUserId,applictionUserId = data.applictionUserId}
    local masterInfo = json2tbl(getcustvar("11_"..data.masterUserId.."_".."t_MasterAndApprt"))
    local applictionInfo = json2tbl(getcustvar("11_"..data.applictionUserId.."_".."t_MasterAndApprt"))
    --徒弟的师傅删除
    applictionInfo.myMaster = nil
    --师傅的徒弟删除
    local which = nil
    for i = 1, #masterInfo.apprentice do
        if data.applictionUserId == masterInfo.apprentice[i] then
            table.remove(masterInfo.apprentice,i)
        end
    end
    sefcustvar(11,data.masterUserId,'t_MasterAndApprt',tbl2json(masterInfo))
    sefcustvar(11,data.applictionUserId,'t_MasterAndApprt',tbl2json(applictionInfo))
    MentorShip.GetMyRelation(data.masterUserId)
    MentorShip.GetMyRelation(data.applictionUserId)
end

--定时器解除我和我的徒弟
function g_ontimer200(actor,obj,id)
    --24小时定时解除
    local myRelation = json2tbl(getcustvar("11_"..userid(obj).."_".."t_MasterAndApprt"))
    local isNext = true
    for userId,v in pairs(myRelation.applyRemoveMyAppliction) do
        if v then
           local t = utcint64now() - v.date
           if t >= 86400 * 1000 then
            -- if t >= 60 * 1000 then --本地跑暂定60秒
                isNext = false
                MentorShip.breakShip(tonumber(userid(obj)),tonumber(userId))
           end
        else
            isNext = false
        end
    end
    if not isNext then
        disabletimer(obj, 200)
    end
end

--定时器解除我和我的师傅,只限制在点击按钮使用    todo  解除关系 删除师徒贡献度任务
function g_ontimer201(actor,obj,id)
    --24小时定时解除
    local myRelation = json2tbl(getcustvar("11_"..userid(obj).."_".."t_MasterAndApprt"))
    local masterRelation = json2tbl(getcustvar("11_"..myRelation.myMaster.UserID.."_".."t_MasterAndApprt"))
    local isNext = true
    for userId,v in pairs(masterRelation.applyRemoveMyAppliction) do
        if masterRelation.applyRemoveMyAppliction[""..userid(obj)] then
            local t = utcint64now() - v.date
            if t >= 86400 * 1000 then
            -- if t >= 60 * 1000 then --本地跑暂定60秒
                isNext = false
                MentorShip.breakShip(tonumber(myRelation.myMaster.UserID),userid(obj))
            end
        else
            isNext = false
        end
    end
    if not isNext then
        disabletimer(obj, 201)
    end
end

--师傅id 徒弟id 
function MentorShip.breakShip(masterId,targetId,isSend)
    masterId = tonumber(masterId)
    targetId = tonumber(targetId)
    local myRelation = json2tbl(getcustvar("11_"..masterId.."_".."t_MasterAndApprt"))
    local targetRelation = json2tbl(getcustvar("11_"..targetId.."_".."t_MasterAndApprt"))
    local taskProgressList = json2tbl(getcustvar("11_"..targetId.."_".."t_ApprenticeTaskPro"))
    --解除师徒关系 给徒弟触发后再对变量做删除处理
    GameEvent.push(EventCfg.onRemoveMentorShip, tonumber(targetId))
     --删掉师傅的徒弟 删掉徒弟的进度和技能 删掉徒弟的师傅
    for w=1,#myRelation['apprentice'] do
        if myRelation['apprentice'][w] and tonumber(myRelation['apprentice'][w].UserID) == tonumber(targetId) then
            myRelation.applyRemoveMyAppliction[""..targetId] = nil
            table.remove(myRelation['apprentice'],w) 
            targetRelation.myMaster = nil
            targetRelation.applyRemoveMyMaster = nil
            targetRelation.applyRemoveMyMasterById = nil
            local masterGiveSkill = taskProgressList['skillList'] 
            for key,v in pairs(masterGiveSkill) do
                local ConditionId = SkillUpgrade[v.skillId][v.level].ConditionId
                if not condition(tonumber(targetId), ConditionId) then
                    delskill(tonumber(targetId), v.skillId)
                end
            end 
        end
    end
    sefcustvar(11,tonumber(targetId),'t_ApprenticeTaskPro',nil)
    sefcustvar(11,tonumber(targetId),'t_MasterAndApprt',tbl2json(targetRelation))
    sefcustvar(11,tonumber(masterId),'t_MasterAndApprt',tbl2json(myRelation))
    --通知双方
    MentorShip.GetMyRelation(masterId)
    MentorShip.GetMyRelation(targetId)
    if not isSend then
        MentorShip.todoDelBreakApply(targetId,masterId)
        MentorShip.todoDelBreakApply(masterId,targetId)
    end
end

--徒弟上线，增加师傅给的技能
function MentorShip.addApparenticeSkill(actor)
    local myApparenticeInfo = getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro")
    if myApparenticeInfo then
        myApparenticeInfo = json2tbl(myApparenticeInfo)
        local skillList = myApparenticeInfo['skillList']
        for _,skillinfo in pairs(skillList) do
            local ConditionId = SkillUpgrade[skillinfo.skillId][skillinfo.level].ConditionId
            if condition(actor, ConditionId) then
            else
                if getmagicinfo(actor,skillinfo.skillId,6) == 0  then
                    addskill(actor,skillinfo.skillId,skillinfo.level)
                end
            end
        end
    end
end

--徒弟升级 师傅获得经验
function MentorShip.appareniceLevelUp(actor,lv)
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation ~= "" then
        myRelation=json2tbl(myRelation)
        if myRelation.myMaster and myRelation.myMaster.UserID then
            local masterUserId = myRelation.myMaster.UserID
            local myMasterData = getcustvar("11_"..masterUserId.."_".."t_MyApprenticeLevelUp")
            if myMasterData ~= "" then
                myMasterData = json2tbl(myMasterData)
            else
                myMasterData = {}
            end
            table.insert(myMasterData,lv)
            sefcustvar(11,masterUserId,'t_MyApprenticeLevelUp',tbl2json(myMasterData))
            local taskProgressList = json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro"))
            local masterGiveSkill = taskProgressList['skillList'] 
            for key,v in pairs(masterGiveSkill) do
                local ConditionId = SkillUpgrade[v.skillId][v.level].ConditionId
                if condition(actor, ConditionId) then
                    delskill(actor, v.skillId)
                end
            end
        end
    end  
end

function MentorShip.ChangeGoodevil(actor)
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    local myGoodevil = targetinfo(actor, "GOODEVILID")
    if myRelation == "" then
    else
        myRelation = json2tbl(myRelation)
        if myRelation.myMaster and myRelation.myMaster.UserId then
            local masterUserId = myRelation.myMaster.UserId
            local myMasterEvil = myRelation.myMaster.GOODEVILID
            local masterRelation = json2tbl(getcustvar("11_"..masterUserId.."_".."t_MasterAndApprt"))
            --阵营不一致，清除师徒关系
            if myMasterEvil ~= myGoodevil then
                myRelation.myMaster = nil
                myRelation.applyRemoveMyMaster = nil
                myRelation.applyRemoveMyMasterById =nil
                masterRelation.applyRemoveMyAppliction[""..userid(actor)] = nil
                local which = 0
                for i = 1,#masterRelation.apprentice do
                    if masterRelation.apprentice[i].UserId == userid(actor) then
                        which = i
                    end
                end
                table.remove(masterRelation.apprentice,which)
                sefcustvar(11,masterUserId,'t_MasterAndApprt',1)
                defcustvar(11,masterUserId,'t_MasterAndApprt',tbl2json(masterRelation))
                --徒弟删掉师傅给的技能
                local taskProgressList = json2tbl( getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro"))
                for _,v in pairs(taskProgressList['skillList']) do
                    delskill(actor, v.skillId)
                end
                taskProgressList['skillList'] = {}
                sefcustvar(11,userid(actor),'t_MasterAndApprt',1)
                defcustvar(11,userid(actor),'t_MasterAndApprt',tbl2json(taskProgressList))
            end
        end
    end
end


function MentorShip.getMinAppraLv(userList)
    local minLV = 999
    for i=1,#userList do
        if level(userList[i].UserID) <= minLV then
            minLV =  level(userList[i].UserID)
        end
    end
    return minLV
end


function MentorShip.todoDelBreakApply(myUserID,targetId)
    myUserID = tonumber(myUserID)
    targetId = tonumber(targetId)
    local targetBreakApplyList = getcustvar("11_"..targetId.."_".."T_MyMentorShip_Break")
    if targetBreakApplyList and targetBreakApplyList ~= "" then
         targetBreakApplyList = json2tbl(targetBreakApplyList)
    else
        targetBreakApplyList = {}
    end
    --删除关系
    for i=1,#targetBreakApplyList do
        if tonumber(targetBreakApplyList[i].UserID) == tonumber(myUserID) then
            table.remove(targetBreakApplyList,i)
            break
        end
    end
    sefcustvar(11,targetId,'T_MyMentorShip_Break',tbl2json(targetBreakApplyList))
end
  -- which 1 我的师傅  0 我的徒弟
function MentorShip.todoAddBreak(actor,targetId,which)
    targetId = tonumber(targetId)
    local targetBreakApplyList = getcustvar("11_"..targetId.."_".."T_MyMentorShip_Break")
    if targetBreakApplyList and targetBreakApplyList ~= "" then
         targetBreakApplyList = json2tbl(targetBreakApplyList)
    else
        targetBreakApplyList = {}
    end
    --增加关系
    local myInfo = {
        --0我是师傅 1我是徒弟
        who = tonumber(which),
        UserID = userid(actor),
        UserName = username(actor)
    }
    targetBreakApplyList[#targetBreakApplyList+1] = myInfo
    defcustvar(11,targetId,'T_MyMentorShip_Break',1)
    sefcustvar(11,targetId,'T_MyMentorShip_Break',tbl2json(targetBreakApplyList))
end

function MentorShip.getAllMyBraskApply(actor)
    local myBreakApplyList = json2tbl(getcustvar("11_"..userid(actor).."_".."T_MyMentorShip_Break"))
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,"BreakRlationship"),"initBreakEvent",myBreakApplyList)
end

function MentorShip.notAgreeBreak(actor,targetId)
    local myBreakApplyList = json2tbl(getcustvar("11_"..userid(actor).."_".."T_MyMentorShip_Break"))
    local index = 0
    for i=1,#myBreakApplyList do
        if tonumber(myBreakApplyList[i].UserID) == tonumber(targetId) then
            index = i
        end
    end
    if index > 0 then
        table.remove(myBreakApplyList,index)
    end
    sefcustvar(11,targetId,'T_MyMentorShip_Break',tbl2json(myBreakApplyList))
    Message.sendmsgEx(actor, getViewTextByIsPC(actor,"BreakRlationship"),"initBreakEvent",myBreakApplyList)
end

--mode 2 我的师傅 1 我的徒弟
function MentorShip.agreeBreak(actor,data)
    local targetId = tonumber(data.targetId)
    local mode = tonumber(data.mode)
    disabletimer(actor, 200)
    disabletimer(targetId, 201)
    local masterId = nil
    local appareniceId = nil
    local myRelation = json2tbl(getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt"))
    if mode == 2 then
        masterId = myRelation.myMaster.UserID
        appareniceId = userid(actor)
    else
        masterId = userid(actor)
        appareniceId = targetId
    end
    --解除师徒关系
    MentorShip.todoDelBreakApply(appareniceId,masterId)
    MentorShip.todoDelBreakApply(masterId,appareniceId)

    MentorShip.breakShip(masterId,appareniceId,true)
    -- local myBreakApplyList = json2tbl(getcustvar("11_"..userid(actor).."_".."T_MyMentorShip_Break"))
    -- Message.sendmsgEx(actor, "MentorShipPanel","applyResult")
end

GameEvent.add(EventCfg.onPlayLevelUp, function (actor, lv,oldlv) 
  MentorShip.appareniceLevelUp(actor, oldlv)
end, MentorShip)


--每次登录 是否有师徒解除申请
GameEvent.add(EventCfg.onLogin, function(actor)
    local targetRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if targetRelation == "" then
    else
        targetRelation = json2tbl(targetRelation)
        local isHaveApply = false
        for UserID,v in pairs(targetRelation.applyRemoveMyAppliction) do
            if UserID and v then
                isHaveApply = true
            end
        end
        if isHaveApply then
            --我和我的徒弟有解除申请
            addtimerex(actor, 201, 1000, 86400,"@ontimer201","")
        end
        if targetRelation.applyRemoveMyMasterById and targetRelation.applyRemoveMyMaster then
            --我和师傅的解除申请
            addtimerex(actor, 200, 1000, 86400,"@ontimer200","")
        end 
    end
end, MentorShip)

Message.RegisterNetMsg(ssrNetMsgCfg.MentorShip, MentorShip)
return MentorShip
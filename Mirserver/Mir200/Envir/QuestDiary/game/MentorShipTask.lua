
MentorShipTask = {}
local filname = "MentorShipTask"
local MasterApprenticeShip = require("Envir/QuestDiary/game_config/cfgcsv/MasterApprenticeShip.lua")

--是否有师傅
function MentorShipTask.isHasMasterOrApparenice(actor)
    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation == "" or myRelation == 0 or myRelation == nil then
        return false
    else
        myRelation = json2tbl(myRelation)
         if myRelation.myMaster and myRelation.myMaster.UserID then
            return true
         else
            return false
         end
    end
end

--根据徒弟贡献度等级增加师徒buff
function MentorShipTask.addBuffByGXDLV(actor,lv)
    lv = tonumber(lv)
    --我的师徒关系
    local  myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    --给师傅奖励
     if myRelation ~= "" then
        myRelation = json2tbl(myRelation)
        if myRelation.myMaster then
            local masterUserID = tonumber(myRelation.myMaster.UserID)
            --师傅的师徒关系
            local masterRelation = json2tbl(getcustvar("11_"..masterUserID.."_".."t_MasterAndApprt"))
            local which = 0
            local giveRewardList = {}
            for i=1,#masterRelation.apprentice do
                if tonumber(masterRelation.apprentice[i].UserID) == tonumber(userid(actor)) then
                    which = i
                end
            end
            --大徒弟
            if which == 1 then
                giveRewardList = MasterApprenticeShip["task_reward_first"].VALUE
            end
            --二徒弟
            if which == 2 then
                giveRewardList = MasterApprenticeShip["task_reward_second"].VALUE
            end
            --三徒弟
            if which == 3 then
                giveRewardList = MasterApprenticeShip["task_reward_third"].VALUE
            end
            local buffID = giveRewardList[lv][1]
            addbuff(masterUserID, buffID)
            sethumvar(actor, VarCfg.U_MentorShop_GXDLV, lv)
            --升级贡献度清0
            sethumvar(actor, VarCfg.U_MentorShop_GXDJY, 0)
              --同步到我的师徒进度数据里
            local taskProgressList = json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro"))
            taskProgressList.progressLv = lv
            taskProgressList.progressPer = 0
            sefcustvar(11,userid(actor),'t_ApprenticeTaskPro',tbl2json(taskProgressList))
        end
     end
end
--删除徒弟给师徒的任务buff
function MentorShipTask.delBuffByGXDLV(actor)
    --我的师徒关系
    local  myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
     if myRelation ~= "" then
        myRelation = json2tbl(myRelation)
        if myRelation.myMaster then
            local masterUserID = tonumber(myRelation.myMaster.UserID)
            --师傅的师徒关系
            local masterRelation = json2tbl(getcustvar("11_"..masterUserID.."_".."t_MasterAndApprt"))
            local which = 0
            local lv = gethumvar(actor, VarCfg.U_MentorShop_GXDLV)
            local giveRewardList = {}
            for i=1,#masterRelation.apprentice do
                if tonumber(masterRelation.apprentice[i].UserID) == tonumber(userid(actor)) then
                    which = i
                end
            end
            --大徒弟
            if which == 1 then
                giveRewardList = MasterApprenticeShip["task_reward_first"].VALUE
            end
            --二徒弟
            if which == 2 then
                giveRewardList = MasterApprenticeShip["task_reward_second"].VALUE
            end
            --三徒弟
            if which == 3 then
                giveRewardList = MasterApprenticeShip["task_reward_third"].VALUE
            end
            local buffID = giveRewardList[lv][1]
            delbuff(masterUserID, buffID)
            sethumvar(actor, VarCfg.U_MentorShop_GXDLV, 0)
            sethumvar(actor, VarCfg.U_MentorShop_GXDJY, 0)
            --不需要同步，在师徒解除时候会清除
            --删掉徒弟完成的师徒任务
            local allMentorTaskList = {50001,50002,50003,50004,50005,50006,50007,50008,50009,
            50010,50011,50012,50013,50014,50015,50016,50017,50018,50019}
            local TaskComplete_data = gethumvar(actor,VarCfg.T_TaskComplete_data) or ""   -- 已完成任务id {[已完成任务id]=1,........}
            if TaskComplete_data ~= "" then
                TaskComplete_data = json2tbl(TaskComplete_data)
            else
                TaskComplete_data = {}
            end
            for i=1,#allMentorTaskList do
                 if TaskComplete_data[""..allMentorTaskList[i]] then
                    TaskComplete_data[""..allMentorTaskList[i]] = nil
                 end
            end
            sethumvar(actor, VarCfg.T_TaskComplete_data, tbl2json(TaskComplete_data))
        end
     end
end

function MentorShipTask.addGXDJY(actor,num)
    num = tonumber(num)
    local mygxdjy = gethumvar(actor, VarCfg.U_MentorShop_GXDJY)
    local max = tonumber(MasterApprenticeShip["apparenice_gxd"].VALUE)
    mygxdjy = mygxdjy + num
    --满值1000
    if mygxdjy > max then
        mygxdjy = max
    end
    sethumvar(actor, VarCfg.U_MentorShop_GXDJY, mygxdjy)
    --同步到我的师徒进度数据里
    local taskProgressList = json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro"))
    taskProgressList.progressPer = mygxdjy
    sefcustvar(11,userid(actor),'t_ApprenticeTaskPro',tbl2json(taskProgressList))
end

GameEvent.add(EventCfg.onTaskFinishMentorShip, function (actor,newGXDLV)   -- 完成贡献度等级任务
    if MentorShipTask.isHasMasterOrApparenice(actor) then
        MentorShipTask.addBuffByGXDLV(actor,newGXDLV)
    end
end, MentorShipTask)

GameEvent.add(EventCfg.onKillMon, function (actor, mon, mapid, monidx)  --杀怪触发 贡献度进度增加 +1
    if MentorShipTask.isHasMasterOrApparenice(actor) then
        MentorShipTask.addGXDJY(actor,500)
    end
end, MentorShipTask)

GameEvent.add(EventCfg.onRemoveMentorShip,function(actor)
    if MentorShipTask.isHasMasterOrApparenice(actor) then
        --删掉给师傅的buff
        MentorShipTask.delBuffByGXDLV(actor)
    end
end,MentorShipTask)

GameEvent.add(EventCfg.onFinishTaskForSelf,function(actor)  --完成触发 贡献度进度增加 +5
    if MentorShipTask.isHasMasterOrApparenice(actor) then
        MentorShipTask.addGXDJY(actor,5)
    end
end,MentorShipTask)

return MentorShipTask
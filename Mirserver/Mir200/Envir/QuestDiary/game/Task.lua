--require("Envir/QuestDiary/util.lua")
----------#######任务系统需配置三张表，data目录下Task表，用接口增删任务用
----------#######还需要配置表里的Task（具体任务配置），Language（文本显示配置）
Task = {}
local filname = "Task"
local Task_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/Task.lua")
local Language_cfg = require("Envir/QuestDiary/game_config/cfgcsv/Language")
local SkillUpgrade  =  require("Envir/QuestDiary/game_config/SkillUpgrade.lua")
local SysConstant  =  require("Envir/QuestDiary/game_config/cfgcsv/SysConstant.lua")
local B_PetUpLevel       =  require("Envir/QuestDiary/game_config/cfgcsv/B_PetUpLevel.lua") 
local MasterApprenticeShip = require("Envir/QuestDiary/game_config/cfgcsv/MasterApprenticeShip.lua")
local MonRecommend = require("Envir/QuestDiary/game_config/cfgcsv/MonRecommend.lua")
local LoopTask = require("Envir/QuestDiary/game_config/cfgcsv/LoopTask.lua")
local tasktypelist = {  --任务类型
    "主线","转职","支线","悬赏","跑环"
}
-- 任务状态
local _taskState = {
    -- before = 0, -- 接取前
    ongoing = 1,   -- 进行中
    finish = 2,    -- 完成时(奖励未领取)
}
-- 任务类型
local _taskType = {
    _zhuxian  = 1,                 -- 主线任务
    _Transfer = 2,                 -- 转职任务
    _zhixian  = 3,                 -- 支线任务
    _Reward   = 4,                 -- 悬赏任务
    _LoopTask = 6
}
-- 任务目标类型
local _taskMBType = {
    _killmon = 1,                 -- 击杀指定数量的怪物 
    _GetItem = 2,                 -- 获取道具
    _level = 3,                   -- 达到指定等级
    _GameplayDevelopment = 4,     -- 进行指定次数的某个培养
    _GameplayCompelete   = 5,     -- 通关指定次数的某个玩法
    _CompeleteTask       = 6,     -- 完成某个指定任务
    _SubmitItem          = 8,     -- 提交指定道具
    _NpcShopBuyItemID    = 9,     -- 购买指定数量的道具
    _UseItemByID         = 10,    -- 使用指定数量的道具(道具id)
    _UseTuLLingJiLU      = 11,    -- 使用土灵符记录
    _UseTuLingMove       = 12,    -- 使用土灵符传送
    _OpenStall           = 13,    -- 打开摆摊
    _Recycle             = 14,    -- 回收
    _QuickUse            = 15,    -- 快速使用设置
    _FuZuSkill           = 16,    -- 辅助武功设置
}
-- 任务目标类型  进行指定次数的某个培养  子类型
local _taskMB4data = {
    _studySkill             = 1,     -- 学习固定数量的武功
    _JoinGoodevilid         = 2,     -- 加入任意阵营
    _addFriend              = 3,     -- 添加好友
    _creatTeam              = 4,     -- 创建一支队伍
    _creatGuild             = 5,     -- 创建或加入1个门派
    _UpPet                  = 6,     -- 升级宠物
    _Transfer               = 7,     -- 转职
    _QiangHua               = 8,     -- 强化
    _QiGongDian             = 9,     -- 气功点为0
    _EquipHC                = 10,    -- 装备合成
    _StudySkillID           = 11,    -- 学习指定武功
    _StoreItemInWarehouse   = 12,    -- 存储指定数量的道具
    _QiGongAdd              = 13,    -- 升级气功
}
local _taskMB2Type = 2          -- 任务目标类型 打开界面
-- 任务目标类型  打开某个界面  子类型
local _taskMB2data = {
    _OpenMentorShip = 11,     -- 打开师徒界面
}

local _QiangHuaCount = 1          -- 1为强化次数
local _QiangHuaStdModeLevel = 2   -- 2为强化部位指定等级
local _QiangHuaTypeLevel = 3      -- 3为强化防具指定等级
local Task_Change_Flag = 1        -- 任务改变状态
local Task_Finish_Flag = 1        -- 任务完成状态
local fjpostab = {0,1,5,4,7,6}        -- 防具装备位
local equippostab = {
    [5]=0,[3]=1,[19]=2,[22]=3,[8]=4,[51]=5,[9]=6,[8]=7,[22]=8,[19]=9,[15]=10
}
-- fj armor stdmode list (not weapon 5)
-- 3=衣服等防具，5=武器；任务「强化到N级」武器或防具均可
local fjstdmodetab = {3, 8, 9, 51, 53, 5}
local function isFJStdMode(stdmode)
    for i = 1, #fjstdmodetab do
        if stdmode == fjstdmodetab[i] then
            return true
        end
    end
    return false
end
-- max +qh on body fj slots or bag fj items
local function getFJArmorMaxQHLv(actor, neednum)
    local maxlv = 0
    for i = 1, #fjpostab do
        local equipObj = bodyiteminfo(actor, fjpostab[i] .. "_OBJ")
        if equipObj and equipObj ~= "" then
            local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0)
            if qhlv >= neednum then
                return qhlv
            end
            if qhlv > maxlv then
                maxlv = qhlv
            end
        end
    end
    local baglist = getbagitems(actor) or {}
    for _, makeIndex in pairs(baglist) do
        local equipObj = itemobjbymakeindex(actor, makeIndex)
        if equipObj and equipObj ~= "" then
            local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
            if isFJStdMode(stdmode) then
                local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0)
                if qhlv >= neednum then
                    return qhlv
                end
                if qhlv > maxlv then
                    maxlv = qhlv
                end
            end
        end
    end
    return maxlv
end
-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------
-- 获取当前任务数据
local function getCurTask(actor)
    local TaskProgress_data = gethumvar(actor,VarCfg.T_TaskProgress_data) or "" 
    if TaskProgress_data ~= "" then
        TaskProgress_data = json2tbl(TaskProgress_data)
    else
        TaskProgress_data = {}
        TaskProgress_data["10001"] = {state = _taskState.ongoing,count = 0}
    end
    local finishTaskList = gethumvar(actor,VarCfg.T_TaskComplete_data) or ""   -- 已完成任务id {[已完成任务id]=1,........}
    if finishTaskList ~= "" then
        finishTaskList = json2tbl(finishTaskList)
    else
        finishTaskList = {}
    end
    local isCanLoopTask = false
    local beforLoopTaskID = Task_cfg[60000]["task_pre"]
    if beforLoopTaskID then
        if finishTaskList[""..beforLoopTaskID[1]] and finishTaskList[""..beforLoopTaskID[1]] > 0 then
            isCanLoopTask = true
        end
    else
        isCanLoopTask = true
    end
    if isCanLoopTask and level(actor) >= tonumber(SysConstant["MIN_LoopTask_LV"].Value) and level(actor) <= tonumber(SysConstant["MAX_LoopTask_LV"].Value) and gethumvar(actor,VarCfg.U_LOOP_TASK_TIME) > 0 and gethumvar(actor,VarCfg.U_LOOP_TASK_ID) == 0  then
        TaskProgress_data["60000"] = {state = _taskState.ongoing,count = 0}
    else
        TaskProgress_data["60000"] = nil
    end
    return TaskProgress_data
end

-- 获取已完成任务数据
local function getFinishTask(actor)
    local TaskComplete_data = gethumvar(actor,VarCfg.T_TaskComplete_data) or ""   -- 已完成任务id {[已完成任务id]=1,........}
    if TaskComplete_data ~= "" then
        TaskComplete_data = json2tbl(TaskComplete_data)
    else
        TaskComplete_data = {}
    end

    return TaskComplete_data
end

-- 完成某个指定任务
local function _onCompleteOtherTask(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._CompeleteTask and taskxq then  --完成指定任务
            local TaskComplete_data = getFinishTask(actor)
            local needtaskid = tonumber(Task_cfg[taskid]['task_target_param'])
            if TaskComplete_data[""..needtaskid] then
                TaskProgress_data[k]['count'] = 1
                TaskProgress_data[k]['state'] = _taskState.finish
                taskchange = Task_Change_Flag
                changetaskid = taskid
            end
        end
    end
    -- 远程交付任务 且有后续任务的自动领取奖励
    -- for k,v in pairs(TaskProgress_data) do
    --     local taskid = tonumber(k)
    --     local taskxq = Task.ConditionLv(actor, taskid)
    --     local task_fintype = Task_cfg[taskid] and Task_cfg[taskid]['task_fintype'] or 0
    --     if v['state'] == _taskState.finish and task_fintype == 1 and Task_cfg[taskid]['task_pro'] then  --完成指定任务
    --         Task.getReward(actor, {taskid})
    --     end
    -- end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
    end
end

-- 纯杀怪计数（组队队友共享用，不含杀怪掉物）
local function _applyKillMonTask(actor, monidx)
    if not isplayer(actor) then
        return
    end
    local TaskProgress_data = getCurTask(actor)
    if not TaskProgress_data or next(TaskProgress_data) == nil then
        return
    end
    local taskchange = 0
    local taskfinish = 0
    local changetaskid = 0
    local isLoopTaskFinished = false
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._killmon and taskxq then
            local jl = Task_cfg[taskid]['task_target_param'][3] or 1
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local sum = math.random(1,100)
            local needkillmonidList = Task_cfg[taskid]['task_target_param'][1] or 0
            local isTaskMon = false
            if type(needkillmonidList) == "table" then
                for i=1,#needkillmonidList do
                    if needkillmonidList[i] == monidx then
                        isTaskMon = true
                        break
                    end
                end
            elseif type(needkillmonidList) == "number" then
                isTaskMon = needkillmonidList == monidx
            end
            if isTaskMon and v['count'] < neednum and jl*100 >= sum then
                TaskProgress_data[k]['count'] = TaskProgress_data[k]['count']+1
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] == neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                end
            end
            if Task_cfg[taskid]["task_type"] == _taskType._LoopTask and TaskProgress_data[k]['state'] == _taskState.finish then
                isLoopTaskFinished = true
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor)
        end
        if isLoopTaskFinished then
            Task.updateLoopTask(actor,{changetaskid})
        end
    end
end

-- 同队同图队友共享杀怪任务计数（方案A）
function Task.shareTeamKillMonProgress(killer, monidx)
    local gid = tonumber(targetinfo(killer, "GROUPID")) or 0
    if gid <= 0 then
        return
    end
    if not TeamGroupRule or not TeamGroupRule.getSameMapOnlineMembers then
        return
    end
    local members = TeamGroupRule.getSameMapOnlineMembers(killer)
    for i = 1, #members do
        local pid = members[i]
        if pid ~= killer then
            _applyKillMonTask(pid, monidx)
        end
    end
end

-- 击杀怪物，杀怪收集道具类任务
local function _onKillMon(actor, mon, mapid, monidx)
    if not isplayer(actor) then
        return
    end
    _applyKillMonTask(actor, monidx)
    local TaskProgress_data = getCurTask(actor)
    if not TaskProgress_data or next(TaskProgress_data) == nil then
        return
    end
    local taskchange = 0
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GetItem and taskxq then
            local jl = Task_cfg[taskid]['task_target_param'][4] or 1
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local sum = math.random(1,100)
            local needMonid = Task_cfg[taskid]['task_target_param'][1] or 0
            local needItemID = Task_cfg[taskid]['task_target_param'][2] or 0
            if needMonid == monidx and jl*100 >= sum and v['count'] < neednum then
                local result = giveitem(actor, needItemID.."#1#1855")
                local itemNum = bagitemcount(actor,needItemID)
                TaskProgress_data[k]['count'] = itemNum > neednum and neednum or itemNum
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] == neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor)
        end
    end
end

-- 收集道具类
local function _onGetItem(actor, itemObj, itemid)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GetItem and taskxq then  -- 收集任务  
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local needItemID = Task_cfg[taskid]['task_target_param'][2] or 0
            local itemNum = bagitemcount(actor,needItemID)
            if needItemID == itemid and v['count'] < neednum and v['count'] < itemNum then  --任务未完成 满足条件 进度加一
                TaskProgress_data[k]['count'] = itemNum > neednum and neednum or itemNum
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] == neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                end
            end
        end
    end

    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 商店购买道具
local function _onBuyItem(actor, buyitemid, num)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._NpcShopBuyItemID and taskxq then  -- 收集任务
            local needItemID = Task_cfg[taskid]['task_target_param'][1] or 0
            local neednum = Task_cfg[taskid]['task_target_param'][2] or 1
            if needItemID == buyitemid and v['count'] < neednum then  --任务未完成 满足条件 进度加一
                TaskProgress_data[k]['count'] = (TaskProgress_data[k]['count'] + num) > neednum and neednum or (TaskProgress_data[k]['count'] + num)
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] == neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                end
            elseif needItemID < 0 then
                local buyItemStdmode = -needItemID
                local StdMode = fieldvalue(actor, string.format("%d_%s", buyitemid, "StdMode"))
                if StdMode == buyItemStdmode then
                    TaskProgress_data[k]['count'] = (TaskProgress_data[k]['count'] + num) > neednum and neednum or (TaskProgress_data[k]['count'] + num)
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                    if TaskProgress_data[k]['count'] == neednum then
                        TaskProgress_data[k]['state'] = _taskState.finish
                        taskfinish = Task_Finish_Flag
                    end
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 客户端操作仓库存物品触发
local function _onBagStorage(actor, itemObj, itemId, tab)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  -- 收集任务
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._StoreItemInWarehouse then   --学习指定武功
                local neednum = tonumber(targetTab[2]) or 0
                local itemnum = tonumber(getiteminfo(itemObj, "COUNT")) or 0
                TaskProgress_data[k]['count'] = itemnum
                if itemnum >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                elseif itemnum ~= v['count'] then
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end


-- 升级任务
local function _onLevelUp(actor, cur_level, before_level)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._level and taskxq then  --升级任务  
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            TaskProgress_data[k]['count'] = cur_level
            taskchange = Task_Change_Flag
            changetaskid = taskid
            if TaskProgress_data[k]['count'] >= neednum then
                TaskProgress_data[k]['state'] = _taskState.finish
                taskfinish = Task_Finish_Flag
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
    -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
    Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
end

-- 锻造强化次数  强化部位指定等级
local function _onQiangHua(actor,flag)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --强化功能
            local targetTab = Task_cfg[taskid]['task_target_param'] or {}
            if type(targetTab) == "table" and targetTab[1] == _taskMB4data._QiangHua then
                local qhType = tonumber(targetTab[2])
                local neednum = Task_cfg[taskid]['task_progress'] or 1
                if qhType == _QiangHuaCount and v['count'] < neednum then     --强化指定次数
                    TaskProgress_data[k]['count'] = TaskProgress_data[k]['count']+1
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                    if TaskProgress_data[k]['count'] >= neednum then
                        TaskProgress_data[k]['state'] = _taskState.finish
                    end
                elseif qhType == _QiangHuaStdModeLevel then  --强化部位指定等级
                    local equipObj = bodyiteminfo(actor, equippostab[targetTab[3]]..'_OBJ')
                    if equipObj and equipObj ~= "" then
                        local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0) -- 强化等级
                        if qhlv >= neednum then
                            TaskProgress_data[k]['state'] = _taskState.finish
                            taskchange = Task_Change_Flag
                            taskfinish = Task_Finish_Flag
                            changetaskid = taskid
                        elseif qhlv ~= v['count'] then
                            TaskProgress_data[k]['count'] = qhlv
                            taskchange = Task_Change_Flag
                            changetaskid = taskid
                        end
                    end
                elseif qhType == _QiangHuaTypeLevel then  --强化防具指定等级
                    local maxlv = getFJArmorMaxQHLv(actor, neednum)
                    if maxlv >= neednum then
                        TaskProgress_data[k]['state'] = _taskState.finish
                        taskchange = Task_Change_Flag
                        taskfinish = Task_Finish_Flag
                        changetaskid = taskid
                    elseif maxlv ~= v['count'] then
                        taskchange = Task_Change_Flag
                        changetaskid = taskid
                    end
                    TaskProgress_data[k]['count'] = maxlv
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 锻造 合成装备
local function _onHeCheng(actor,flag)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --强化功能
            local targetTab = Task_cfg[taskid]['task_target_param']
            if type(targetTab) == "table" and targetTab[1] == _taskMB4data._EquipHC then
                local neednum = Task_cfg[taskid]['task_progress'] or 1
                TaskProgress_data[k]['count'] = TaskProgress_data[k]['count'] + 1
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end


-- 切换地图类
local function _onChangeMap(actor, cur_mapid)
    local TaskProgress_data = getCurTask(actor)
    local taskxq = Task.ConditionLv(actor, 102005)
    if tostring(cur_mapid) == "102" and TaskProgress_data['102005'] and taskxq then
        TaskProgress_data['102005']['count'] = 1
        TaskProgress_data['102005']['state'] = _taskState.finish
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data})   -- 更新客户端任务任务进度变量
        _onCompleteOtherTask(actor) -- 有任务有变化是判断
    end
end
-- 创建队伍 加入队伍
local function _onCreatTeam(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._creatTeam then   --创建队伍
                TaskProgress_data[k]['count'] = 1
                TaskProgress_data[k]['state'] = _taskState.finish
                taskchange = Task_Change_Flag
                taskfinish = Task_Finish_Flag
                changetaskid = taskid
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end
-- 创建门派 加入门派
local function _onCreateGuild(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._creatGuild then   --创建队伍
                TaskProgress_data[k]['count'] = 1
                TaskProgress_data[k]['state'] = _taskState.finish
                taskchange = Task_Change_Flag
                taskfinish = Task_Finish_Flag
                changetaskid = taskid
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 加入任意阵营
local function _onJoinGOODEVILID(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._JoinGoodevilid then   --加入任意阵营
                local GOODEVILID = targetinfo(actor, "GOODEVILID")
                if GOODEVILID > 0 then
                    TaskProgress_data[k]['count'] = 1
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 添加好友数
local function _onAddFriend(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._addFriend then   --好友数
                local friendlist  = getallfriendid(actor) or {}
                TaskProgress_data[k]['count'] = #friendlist or 0
                if TaskProgress_data[k]['count'] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                elseif #friendlist ~= v['count'] then
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 气功点变化为0
local function _onChangeQGD(actor, moneyID, lastCount)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local neednum = Task_cfg[taskid]['task_progress'] or 0
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._QiGongDian then   -- 气功点
                local qgdnum  = money(actor, 19) or 0 
                if qgdnum == 0 then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    TaskProgress_data[k]['count'] = 1
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                end
            elseif targetType == _taskMB4data._QiGongAdd then   -- 学习气功 气功点减少
                local qgdnum  = money(actor, 19) or 0 
                if qgdnum < lastCount then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    TaskProgress_data[k]['count'] = 1
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

--- 升级宠物  暂无
local function _onPetLevelinfo(actor,hasPet)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local allLevel = 0
    local changetaskid = 0
    for k,v in pairs(hasPet) do
        allLevel = allLevel + v
    end
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local neednum = Task_cfg[taskid]['task_progress'] or 0
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._UpPet then  
                TaskProgress_data[k]['count'] = allLevel
                if TaskProgress_data[k]['count'] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                elseif allLevel ~= v['count'] then
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 使用道具触发任务
local function _onUseItem(actor, itemid,useNumber)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._UseItemByID and taskxq then  --玩法培养
            local needItemID = Task_cfg[taskid]['task_target_param'][1] or 0
            local neednum = Task_cfg[taskid]['task_target_param'][2] or 0
            if needItemID == itemid and v['count'] < neednum then  --任务未完成 满足条件 进度加一
                TaskProgress_data[k]['count'] = TaskProgress_data[k]['count'] + useNumber
                taskchange = Task_Change_Flag
                changetaskid = taskid
                if TaskProgress_data[k]['count'] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 回收触发任务
local function _onRecycle(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._Recycle and taskxq then  -- 收集任务
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 使用土灵符类型
local function _onUseTuLingFuType(actor, type)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._UseTuLLingJiLU and taskxq and type == 2 then  --玩法培养
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        elseif task_targettype == _taskMBType._UseTuLingMove and taskxq and type == 3 then  --玩法培养
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 摆摊触发
local function _onStallItem(actor, itemid, makeIndex, moneyId, price, num)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._OpenStall and taskxq then  -- 摆摊物品任务
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end




--- 个人BOSS  暂无

-------------------------------↓↓↓ 网络消息 ↓↓↓---------------------------------------
-- 点npc打开面板
function Task.Clicknpc(actor, npcid)
    local isopenpanl = false   -- 是否已打开界面
    local TaskProgress_data = getCurTask(actor)
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local neednpc = Task_cfg[taskid] and Task_cfg[taskid]['task_finnpc'] or 0
        local jindu = Task_cfg[taskid] and Task_cfg[taskid]['task_progress'] or 1
        local curjindu = TaskProgress_data[""..taskid]['count'] or 0
        local state = TaskProgress_data[""..taskid]['state'] or 0
        local task_target_param = Task_cfg[taskid] and Task_cfg[taskid]['task_target_param'] or 0
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if state == _taskState.finish and npcid == neednpc then   --寻路到npc
            Message.sendmsgEx(actor, "taskDeliver","OpenPanl",{param1 = TaskProgress_data,param2 = taskid})
            isopenpanl = true
            break
        elseif npcid == neednpc and task_targettype == 4 and task_target_param == "2" then -- 选择阵营
            Message.sendmsgEx(actor, "taskDeliver","OpenSelectCamp",{param1 = TaskProgress_data,param2 = taskid})
            isopenpanl = true
            break
        end
    end

    -- if not isopenpanl and npcid == 183 then
    --     local marryType = gethumvar(actor, VarCfg.U_MarryPartner) or 0
    --     if gethumvar(actor, VarCfg.U_MarryType) > 0 then
    --         Message.sendmsgEx(actor, "xialvMain", "Open", {})
    --         return
    --     end
    --     sendmsg(actor, 9, "请使用背包中的情侣单戒，输入对方名字向对方求婚")
    --     return
    -- end

    if not isopenpanl then
        GameEvent.push(EventCfg.onOpenNpc,actor,npcid)
    end
end

function Task.toGetTask(actor,data)
    if true then
        return
    end
    local taskID = data.taskID
    local IsPDCondition = data.IsPDCondition or false
    local TaskProgress_data = getCurTask(actor)
    if Task.Condition(actor, taskID,IsPDCondition) then  --判断接取条件
        TaskProgress_data[""..taskID] = {state = _taskState.ongoing,count = 0}
    else
        -- sendmsg(actor,9, "接取任务条件未满足!")
        return
    end
    newpicktask(actor, taskID)
    -- 接取任务更新任务状态
    local taskfinish = 0
    TaskProgress_data,taskfinish = Task.onUpdateTaskByID(actor,TaskProgress_data, taskID)
    if taskfinish == Task_Finish_Flag then
        _onCompleteOtherTask(actor) -- 有任务完成判断
    end

    sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
    -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
    Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskID})
end

--放弃任务
function Task.toCancelTask(actor,data)
    local taskID = tonumber(data.taskID)
    local TaskProgress_data = getCurTask(actor)
    TaskProgress_data[""..taskID] = nil
    newdeletetask(actor, taskID)
    sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
    Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskID})
end


-- 领取奖励 完成任务 
function Task.getReward(actor, data)
    local taskid = tonumber(data[1])
    if not taskid or taskid <= 0 then
        return
    end
    local TaskProgress_data = getCurTask(actor)
    local TaskComplete_data = getFinishTask(actor)
    local taskKey = ""..taskid
    local taskEntry = TaskProgress_data[taskKey]
    if not taskEntry then
        -- 进度里没有这个任务：可能已领过、连点、或客户端数据不同步，刷新面板后结束
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskid})
        return
    end
    local state = taskEntry['state'] or 0
    if state == _taskState.finish then 
        TaskProgress_data[""..taskid] = nil
        newdeletetask(actor, taskid)
        --自动接取任务
        local isautoTakid = 0
        if Task_cfg[taskid]['task_pro'] then
            for i=1,#Task_cfg[taskid]['task_pro'] do
                local newtaskid = Task_cfg[taskid]['task_pro'][i]
                if Task.Condition(actor, newtaskid) and not TaskComplete_data[""..newtaskid] then
                    TaskProgress_data[""..newtaskid] = {state = _taskState.ongoing,count = 0}
                    newpicktask(actor, newtaskid,0)
                    if newtaskid == 10041 then
                        giveitem(actor, "103#1", 1)
                    end
                    isautoTakid = newtaskid
                end
            end
        end
        -- dump(Task_cfg[taskid])
        if Task_cfg[taskid]['task_type'] == _taskType._LoopTask and Task_cfg[taskid]['mentorShip_lasttask'] then
            local todayLoopTaskNum = gethumvar(actor,VarCfg.U_LOOP_TASK_TIME)
            todayLoopTaskNum = todayLoopTaskNum - 1
            sethumvar(actor,VarCfg.U_LOOP_TASK_ID, 0)
            sethumvar(actor,VarCfg.U_LOOP_TASK_TIME,todayLoopTaskNum)
            -- print("今日还有次数:",todayLoopTaskNum)
            --今日还有跑环次数 等级低于最高配置等级
            if  level(actor) <= tonumber(SysConstant["MAX_LoopTask_LV"].Value) then
                if todayLoopTaskNum > 0 and gethumvar(actor,VarCfg.U_LOOP_TASK_ID) == 0 then
                    -- print("再加一次跑环")
                    TaskProgress_data["60000"] = { state = 1,count = 0 }
                    newpicktask(actor, 60000,0)
                    TaskComplete_data["60000"] = nil
                end
            end
        end
        if TaskComplete_data[""..taskid] then
            TaskComplete_data[""..taskid] = TaskComplete_data[""..taskid] + 1
        else
            TaskComplete_data[""..taskid] = 1
        end
        
        sethumvar(actor,VarCfg.T_TaskComplete_data,tbl2json(TaskComplete_data))  --已完成任务id {[已完成任务id]=1,........}
        TaskProgress_data = Task.updateTaskInfo(actor,TaskProgress_data)   --判断接取新任务状态
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskid,param3 = 1})   -- 更新客户端任务任务进度变量
        _onCompleteOtherTask(actor)
        if Task_cfg[taskid] and Task_cfg[taskid]['task_drop'] then
             Player.giveItemByJobTable(actor, Task_cfg[taskid]['task_drop'], 1, 1)
        end

        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GetItem then  -- 收集任务  
            local isdel = Task_cfg[taskid]['task_target_param'][5] or 0
            if isdel == 1 then
                local needItemID = Task_cfg[taskid]['task_target_param'][2] or 0
                local itemNum = bagitemcount(actor,needItemID)
                Player.takeItemByTable(actor, {{needItemID,itemNum}})
            end
        end

        -- 自动接取任务 直接导航
        if isautoTakid > 0 then
            Message.sendmsgEx(actor, "MainMission","UpdateTaskID",{taskID = isautoTakid})   -- 更新客户端任务任务进度变量
            Task.xunlu(actor, {isautoTakid}) 
        end 

        -- 任务完成触发引导
        local GuideID = Task_cfg[taskid]['task_guideID'] or 0
        local GuideType = Task_cfg[taskid]['task_guide_type'] or 0
        if GuideType == 2 and GuideID > 0 and TaskProgress_data[""..isautoTakid]['state'] ~= 2 then
            Message.sendmsgEx(actor, "MainMission","TriggerGuide",{GuideID = GuideID})   -- 更新客户端任务进度变量
        end
        
        --完成宠物转生任务触发
        if Task_cfg[taskid] and Task_cfg[taskid]['task_type'] == 4 then
            GameEvent.push(EventCfg.onTaskFinish, actor, taskid)
        end
        GameEvent.push(EventCfg.onFinishTaskForSelf, actor)
        -- 如果完成的是最后一个转职任务 则自动转职
        if Task_cfg[taskid] and Task_cfg[taskid]['transfer_lasttask'] then
            Message.sendmsgEx(actor, "MainMission","RequestTransfer")
        end
        --师徒贡献度等级任务最后一个
        if Task_cfg[taskid] and Task_cfg[taskid]['mentorShip_lasttask'] then
            GameEvent.push(EventCfg.onTaskFinishMentorShip, actor, Task_cfg[taskid]['mentorShip_lasttask'])
        end
    end
end

--更新跑环
function Task.updateLoopTask(actor,data)
    local taskid = tonumber(data[1])
    local TaskProgress_data = getCurTask(actor)
    local state =  0
    if TaskProgress_data[""..taskid] then
        state = TaskProgress_data[""..taskid]['state']
    end
    if state == _taskState.finish or tonumber(taskid) == 60000 then 
        local newtaskId = nil
        TaskProgress_data[""..taskid] = nil
        newdeletetask(actor, taskid)
        --自动接取任务
        if Task_cfg[taskid]['task_pro'] then
             for i=1,#Task_cfg[taskid]['task_pro'] do
                 newtaskId = Task_cfg[taskid]['task_pro'][i]
                 TaskProgress_data[""..newtaskId] = {state = _taskState.ongoing,count = 0}
                 newpicktask(actor, newtaskId,0)
                 break
             end
         else
             for i=1,#LoopTask do
                 if LoopTask[i].Level_Interval[1] <= level(actor) and level(actor) <= LoopTask[i].Level_Interval[2] then
                     newtaskId = LoopTask[i].Task_List
                 end
             end
             TaskProgress_data[""..newtaskId] = {state = _taskState.ongoing, count = 0}
             newpicktask(actor, newtaskId,0)
        end
        sethumvar(actor,VarCfg.U_LOOP_TASK_ID, newtaskId)
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = newtaskId,param3 = 1})   -- 更
        -- _onCompleteOtherTask(actor)
        if Task_cfg[taskid]['task_drop'] then
             -- Message.sendmsgEx(actor, "gxhdPanel","initData",taskid)   -- 更新客户端任务进度变量
             Player.giveItemByJobTable(actor, Task_cfg[taskid]['task_drop'], 1, 1)
        end
        --直接导航
        -- print("直接导航",newtaskId)
        sethumvar(actor, VarCfg.U_IS_LOOP_TASK, 1)
        Task.xunlu(actor, {newtaskId})
        Message.sendmsgEx(actor, "MainMission","UpdateTaskID",{taskID = newtaskId})   -- 更新客户端任务任务进度变量
        -- Task.guaji(actor)
    end
end

-- g挂机
function Task.guaji(actor)
    local auto = gethumvar(actor,VarCfg.N_task_xunlu_auto) or 0
    if auto == 0 then
        return
    end
    autoplaygame(actor,1)
end

-- 寻路
function Task.xunlu(actor, data)
    local taskid = tonumber(data[1])
    if not Task_cfg[taskid] then
        return
    end
    local playlevel = level(actor)                  --玩家等级
    local needlevel = Task_cfg[taskid]['task_level'] or 0
    if needlevel > playlevel then   
        return
    end
    -- if true then
    --     gotonow(actor, 107, 113,"301",1)
    --     return
    -- end
    sethumvar(actor,VarCfg.U_click_taskID,taskid)  --当前点击
    local TaskProgress_data = getCurTask(actor)
    local jindu = Task_cfg[taskid]['task_progress'] or 1
    local state = TaskProgress_data[""..taskid] and TaskProgress_data[""..taskid]['state'] or 0
    local task_fintype = Task_cfg[taskid]['task_fintype']
    if state == _taskState.finish then   --寻路到npc
        if task_fintype == 2 then  --寻路npc交付任务
            autoplaygame(actor,0)  -- 关闭挂机
            --opennpcshowex(actor, Task_cfg[taskid]['task_finnpc'], 10, 10, 0)
            local postab = Task_cfg[taskid]['task_finpos']
            local range = tonumber(postab[4]) or 2
            -- local x,y = math.random(-range,range),math.random(-range,range)
            -- if x == 0 then x = 1 end
            -- if y == 0 then y = 1 end
            -- gotonow(actor, tonumber(postab[2])+x, tonumber(postab[3])+y,(postab[1]),0)
            Task.xunludaoyigexindeweizhi(actor, tonumber(postab[2]), tonumber(postab[3]), 1, postab[1],taskid)
            sethumvar(actor,VarCfg.N_task_xunlu_auto,0)
        elseif task_fintype == 1 then   --远程交付任务
            Message.sendmsgEx(actor, "taskDeliver","OpenPanl",{param1 = TaskProgress_data,param2 = taskid})
        end
        
    else   --寻路到指定任务点
        autoplaygame(actor,0)  -- 关闭挂机
        local postab = Task_cfg[taskid]['task_pos'] or {}
        local range = tonumber(postab[4]) or 3
        local isAutoTask = tonumber(postab[5]) or 0
        -- local x,y = math.random(-range,range),math.random(-range,range)
        -- if x == 0 then x = 1 end
        -- if y == 0 then y = 1 end
        -- gotonow(actor, tonumber(postab[2])+x, tonumber(postab[3])+y,(postab[1]),0)
        Task.xunludaoyigexindeweizhi(actor, tonumber(postab[2]), tonumber(postab[3]), 1, postab[1],taskid)
        sethumvar(actor,VarCfg.N_task_xunlu_auto,isAutoTask)
    end
end

-- 寻路到一个新的位置
function Task.xunludaoyigexindeweizhi(actor, x, y, range, mapid,taskid)
    Message.sendmsgEx(actor, "righttoppanl","IsBlock",{param1 = x, param2 = y, param3 = range, param4 = mapid,param5 = taskid or 0})
    -- 以下为旧方法  因前后端阻挡点不符 先注释掉
    -- -- print(actor, x, y, range, mapid)
    -- local PlayX, PlayY = targetinfo(actor, "X"), targetinfo(actor, "Y")
    -- local newX,newY = math.random(-range,range)+x,math.random(-range,range)+y
    -- -- print("当前坐标",PlayX,PlayY,x,y,newX,newY,tostring((newX == PlayX and newY == PlayY)),tostring(not checkxycanwalk(tostring(mapid),newX,newY,3)))
    -- local count = 0
    -- while (newX == PlayX and newY == PlayY) or not checkxycanwalk(tostring(mapid),newX,newY,3) do
    --     newX, newY = math.random(-range,range)+x,math.random(-range,range)+y
    --     count = count + 1
    --     -- print("新的坐标",newX,newY,tostring((newX == PlayX and newY == PlayY)),tostring(not checkxycanwalk(tostring(mapid),newX,newY,3)),count)
    --     if count > 10 then
    --         break
    --     end
    -- end
    -- gotonow(actor, newX, newY,tostring(mapid),0)
    
end

-- 新寻路方法  前端获取非阻挡坐标后调用此接口寻路
function Task.newXunLu(actor,data)
    local x,y,mapid = tonumber(data[1]),tonumber(data[2]),tostring(data[3])
    gotonow(actor, x, y,mapid,0)
    -- print("新寻路接口",x,y,mapid)
end
-- 推荐挑战怪物寻路
function Task.MonRecommend(actor, data)
    local auto = gethumvar(actor,VarCfg.N_task_xunlu_State) or 0
    if auto == 1 then
        return
    end
    local taskid = tonumber(data[1])
    if not Task_cfg[taskid] then
        return
    end
    local playlevel = level(actor)                  --玩家等级f
    local needlevel = Task_cfg[taskid]['task_level'] or 0
    if needlevel <= playlevel then   
        return
    end
    autoplaygame(actor,0)  -- 关闭挂机
    local MonIndex,MonIdx= 1,0
    for i=1,#MonRecommend do
        if playlevel >= MonRecommend[i].MinLv and playlevel <= MonRecommend[i].MaxLv then
            MonIndex = i
            MonIdx = MonRecommend[i].monster
            break
        end
    end
    local mapid = tostring(MonRecommend[MonIndex].map)
    local posIndex = math.random(1,#MonRecommend[MonIndex].location)
    local postab = MonRecommend[MonIndex].location[posIndex]
    -- gotonow(actor, tonumber(postab[1]), tonumber(postab[2]),mapid,0,3)
    Task.xunludaoyigexindeweizhi(actor, tonumber(postab[1]), tonumber(postab[2]), 3, mapid)
    sethumvar(actor,VarCfg.N_task_xunlu_State,1)
    sethumvar(actor,VarCfg.N_task_xunlu_auto,1)
end

-- 接取任务条件判断
function Task.Condition(actor, taskid,IsPDCondition)
    local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营
    --local playlevel = level(actor)                  --玩家等级
    local needzy = Task_cfg[taskid] and Task_cfg[taskid]['task_goodevilid'] or 0
    local needlevel = Task_cfg[taskid] and Task_cfg[taskid]['task_level'] or 0
    local needRELEVEL = Task_cfg[taskid] and Task_cfg[taskid]['task_requirements'] or 0
    
    if needzy > 0 and playzy ~= needzy then   --判断阵营
        return false
    end
    local tasktype = Task_cfg[taskid] and Task_cfg[taskid]['task_type'] or 0
    if tasktype == 4 then
        return false  -- 暂时关闭灵兽转职任务
        --[[
        local monsterId = tonumber(abil(actor, 203))
        if monsterId == 0 then
            return false
        end
        local petlv = tonumber(abil(actor, 201))
        if petlv < needlevel then
            return false
        end
        if not B_PetUpLevel[monsterId]["pet_zs"] == needRELEVEL then
            return false
        end
        ]]

    elseif tasktype == 7 then
        --师徒任务
        local myGXDLV = gethumvar(actor, VarCfg.U_MentorShop_GXDLV)
        local myGXDJY = gethumvar(actor, VarCfg.U_MentorShop_GXDJY)
        if myGXDJY< tonumber(MasterApprenticeShip["apparenice_gxd"].VALUE) then
            return false
        end
        if myGXDLV ~= Task_cfg[taskid]['mentor_gxd_lv'] then
            return false
        end
    elseif tasktype == 6 then
        --跑环
        local playlevel = level(actor)                  --玩家等级
         if playlevel < needlevel then
            return false
        else
            return true
        end
    else
        local RELEVEL = targetinfo(actor, "RELEVEL") or 0  --玩家转职等级
        if needRELEVEL > 0 and needRELEVEL ~= RELEVEL then   --判断转职等级
            return false
        end
    end
    local job = job(actor) 
    local needJob = Task_cfg[taskid] and Task_cfg[taskid]['task_transferid'] or 9
    if needJob ~= 9 and job ~= needJob then   --判断职业
        return false
    end
    local playlevel = level(actor)                  --玩家等级
    if needlevel > playlevel and tasktype ~= 1 then  
        return IsPDCondition or false
    end

    -- 已完成任务不可重复接取
    local TaskComplete_data = getFinishTask(actor)
    if TaskComplete_data[""..taskid] then  --任务没做过，接取任务
        return false
    end
    --local kjqTasktab = Task_cfg[taskid]['task_pre'] or {} --需要完成前置任务
    return true
end

-- 任务是否可以进行
function  Task.ConditionLv(actor, taskid)   
    local playlevel = currabil(actor, 0)           --玩家等级
    local needlevel = Task_cfg[taskid] and Task_cfg[taskid]['task_level'] or 0
    if needlevel > playlevel then   
        return false
    end
    return true
end

-- 接取任务  例 登录任务接取  升级接取任务判断  
function Task.GetAlltaskinfo(actor)
	local playzy = targetinfo(actor, "GOODEVILID")  --玩家阵营
    local playlevel = level(actor)                  --玩家等级
    local TaskComplete_data = getFinishTask(actor)
    local TaskProgress_data = getCurTask(actor)
    _onCompleteOtherTask(actor)
    for k,v in pairs(TaskComplete_data) do
        local ywctaskid = tonumber(k)
        local ywctasktype = Task_cfg[ywctaskid] and Task_cfg[ywctaskid]['task_type'] or 0
        if TaskProgress_data[""..ywctaskid] then  
            if ywctasktype == _taskType._Reward or ywctasktype == _taskType._LoopTask then     -- 悬赏任务 可重复做
            else
                TaskProgress_data[""..ywctaskid] = nil   -- 如果任务已完成  则从接取任务中移除
            end
        end
        if Task_cfg[ywctaskid] and Task_cfg[ywctaskid]['task_type'] ~= _taskType._LoopTask then
            local kjqTasktab = Task_cfg[ywctaskid]['task_pro'] or {}
            for i=1,#kjqTasktab do
                if not TaskComplete_data[""..kjqTasktab[i]] and not TaskProgress_data[""..kjqTasktab[i]] and kjqTasktab[i] ~= 60000 then  --任务没做过，接取任务
                    if Task.Condition(actor, kjqTasktab[i]) then  --判断接取条件
                        TaskProgress_data[""..kjqTasktab[i]] = {state = _taskState.ongoing,count = 0}
                    end
                end
            end
        end
    end
    TaskProgress_data = Task.updateTaskInfo(actor,TaskProgress_data)   --判断接取新任务状态
    -- TaskProgress_data = {   --默认接取第一个任务
    --         ["10001"] = {state = _taskState.ongoing,count = 0},
    -- }
    -- TaskProgress_data['60014'] = nil
    -- TaskProgress_data['10023'] = {state = _taskState.ongoing,count = 0}
    -- TaskProgress_data = {['10029'] = {state = _taskState.ongoing,count = 0}}
    -- TaskComplete_data['10008'] = nil
    -- TaskComplete_data['10009'] = nil
    -- sethumvar(actor,VarCfg.T_TaskComplete_data,tbl2json(TaskComplete_data))  -- 当前已接取任务列表
    -- dump(TaskProgress_data)
    sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
    for k,v in pairs(TaskProgress_data) do
        newpicktask(actor, tonumber(k))
    end
    -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})
    Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data})   -- 更新客户端任务任务进度变量
end

-- 更新所有进行中任务进度  task表   task_targettype字段 2 4 5 6 类任务
function Task.updateTaskInfo(actor,TaskProgress_data)
    local taskchange = 0  --任务是否有变化，有的话更新
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._studySkill then   --学习武功数量
                local skillTab = getallskillid(actor)
                local yxxnum = 0
                for i=1,#skillTab do
                    local skillid = tonumber(skillTab[i])
                    if SkillUpgrade[skillid] then
                        local skilltype = SkillUpgrade[skillid][1]['WuGongType'] or 0 --武功类型
                        if skilltype and tonumber(skilltype) == 1 then  -- 职业武功才算
                            yxxnum = yxxnum+1
                        end
                    end
                end
                TaskProgress_data[k]['count'] = yxxnum
                if yxxnum >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._StudySkillID then   --学习指定武功
                local needskillid = tonumber(targetTab[2]) or 0
                local skillTab = getallskillid(actor)
                for i=1,#skillTab do
                    local skillid = tonumber(skillTab[i])
                    if skillid == needskillid then
                        TaskProgress_data[k]['count'] = 1
                        TaskProgress_data[k]['state'] = _taskState.finish
                        taskchange = Task_Change_Flag
                        break
                    end
                end
            elseif targetType == _taskMB4data._JoinGoodevilid then   --加入任意阵营
                local GOODEVILID = targetinfo(actor, "GOODEVILID")
                if GOODEVILID > 0 then
                    TaskProgress_data[k]['count'] = 1
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._addFriend then   --好友数
                local friendlist  = getallfriendid(actor) or {}
                TaskProgress_data[k]['count'] = #friendlist or 0
                if TaskProgress_data[k]['count'] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._creatTeam then   --创建队伍
                local gid = targetinfo(actor, "GROUPID")
	            if gid and gid > 0 then
	            	TaskProgress_data[k]['count'] = 1
                    TaskProgress_data[k]['state'] = _taskState.finish
	            end
            elseif targetType == _taskMB4data._creatGuild then   --创建或加入门派
                local GUILDID = targetinfo(actor, "GUILDID")
                if GUILDID ~= "" then  --判断自己是否为队长
                    TaskProgress_data[k]['count'] = 1
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._UpPet then   --升级宠物   暂留
                local hasPet = json2tbl(gethumvar(actor,VarCfg.T_Pets)) or {}
                local allLevel = 0
                for k,v in pairs(hasPet) do
                    allLevel = allLevel + v
                end
                if allLevel >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._Transfer then   --几转
                local RELEVEL = targetinfo(actor, "RELEVEL")
                TaskProgress_data[k]['count'] = RELEVEL
                if RELEVEL >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            elseif targetType == _taskMB4data._QiangHua then   --强化
                local qhtype = tonumber(targetTab[2])
                if qhtype == _QiangHuaStdModeLevel then  --强化部位指定等级
                    local equipObj = bodyiteminfo(actor, equippostab[targetTab[3]]..'_OBJ')
                    if equipObj and equipObj ~= "" then
                        local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0) -- 强化等级
                        TaskProgress_data[k]['count'] = qhlv
                        if qhlv >= neednum then
                            TaskProgress_data[k]['state'] = _taskState.finish
                        end
                    end
                elseif qhtype == _QiangHuaTypeLevel then  --强化防具指定等级
                    local maxlv = getFJArmorMaxQHLv(actor, neednum)
                    if maxlv >= neednum then
                        TaskProgress_data[k]['state'] = _taskState.finish
                    end
                    TaskProgress_data[k]['count'] = maxlv
                end
            elseif targetType == _taskMB4data._QiGongDian then   -- 气功点
                local qgdnum  = money(actor, 19) or 0 
                if qgdnum == 0 then
                    TaskProgress_data[k]['count'] = 1
                    TaskProgress_data[k]['state'] = _taskState.finish
                end
            
            end
        elseif task_targettype == _taskMBType._level then   -- 人物等级
            local neednum = Task_cfg[taskid]['task_progress'] or 1
           local level  = level(actor) or 0
           if level >= neednum then
               TaskProgress_data[k]['count'] = level
               TaskProgress_data[k]['state'] = _taskState.finish
           elseif level ~= v['count'] then
               TaskProgress_data[k]['count'] = level
           end
        elseif task_targettype == _taskMBType._GameplayCompelete and taskxq then  --通关指定次数的某个玩法   暂时=留
          
        elseif task_targettype == _taskMBType._OpenStall and taskxq then  -- 摆摊物品任务
            if checkstate(actor, 3) then
                TaskProgress_data[k]['state'] = _taskState.finish
            end
        elseif task_targettype == _taskMBType._NpcShopBuyItemID and taskxq then  -- 收集任务
            local needItemID = Task_cfg[taskid]['task_target_param'][1] or 0
            local neednum = Task_cfg[taskid]['task_target_param'][2] or 1
            if needItemID > 0 then  --任务未完成 满足条件 进度加一
                local taskBuyItem = gethumvar(actor,VarCfg.T_TaskBuyItemNum) or ""
                if taskBuyItem == "" then
                    taskBuyItem = {}
                else
                    taskBuyItem = json2tbl(taskBuyItem)
                end
                if taskBuyItem[""..needItemID] then
                    TaskProgress_data[k]['count'] = taskBuyItem[""..needItemID]
                    if taskBuyItem[""..needItemID] >= neednum then
                        TaskProgress_data[k]['state'] = _taskState.finish
                    end
                end
            end
        end
    end
    return TaskProgress_data 
end

-- 更新指定任务进度
function Task.onUpdateTaskByID(actor,TaskProgress_data, taskid)
    local taskfinish = 0  --任务是否有变化，有的话更新
    local taskxq = Task.ConditionLv(actor, taskid)
    local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
    if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
        local targetTab = Task_cfg[taskid]['task_target_param']
        local targetType = 0
        local neednum = Task_cfg[taskid]['task_progress'] or 1
        if type(targetTab) == "string" then
            targetType = tonumber(targetTab)
        elseif type(targetTab) == "table" then
            targetType = targetTab[1]
        end
        if targetType == _taskMB4data._studySkill then   --学习武功数量
            local skillTab = getallskillid(actor)
            local yxxnum = 0
            for i=1,#skillTab do
                local skillid = tonumber(skillTab[i])
                if SkillUpgrade[skillid] then
                    local skilltype = SkillUpgrade[skillid][1]['WuGongType'] or 0 --武功类型
                    if skilltype and tonumber(skilltype) == 1 then  -- 职业武功才算
                        yxxnum = yxxnum+1
                    end
                end
            end
            TaskProgress_data[""..taskid]['count'] = yxxnum
            if yxxnum >= neednum then
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._StudySkillID then   --学习指定武功
            local needskillid = tonumber(targetTab[2]) or 0
            local skillTab = getallskillid(actor)
            for i=1,#skillTab do
                local skillid = tonumber(skillTab[i])
                if skillid == needskillid then
                    TaskProgress_data[""..taskid]['count'] = 1
                    TaskProgress_data[""..taskid]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                    break
                end
            end
        elseif targetType == _taskMB4data._JoinGoodevilid then   --加入任意阵营
            local GOODEVILID = targetinfo(actor, "GOODEVILID")
            if GOODEVILID > 0 then
                TaskProgress_data[""..taskid]['count'] = 1
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._addFriend then   --好友数
            local friendlist  = getallfriendid(actor) or {}
            TaskProgress_data[""..taskid]['count'] = #friendlist or 0
            if TaskProgress_data[""..taskid]['count'] >= neednum then
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._creatTeam then   --创建队伍
            local gid = targetinfo(actor, "GROUPID")
	        if gid and gid > 0 then
	        	TaskProgress_data[""..taskid]['count'] = 1
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
	        end
        elseif targetType == _taskMB4data._creatGuild then   --创建或加入门派
            local GUILDID = targetinfo(actor, "GUILDID")
            if GUILDID ~= "" then  --判断自己是否为队长
                TaskProgress_data[""..taskid]['count'] = 1
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._UpPet then   --升级宠物   暂留
            local hasPet = json2tbl(gethumvar(actor,VarCfg.T_Pets)) or {}
            local allLevel = 0
            for k,v in pairs(hasPet) do
                allLevel = allLevel + v
            end
            if allLevel >= neednum then
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._Transfer then   --几转
            local RELEVEL = targetinfo(actor, "RELEVEL")
            TaskProgress_data[""..taskid]['count'] = RELEVEL
            if RELEVEL >= neednum then
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        elseif targetType == _taskMB4data._QiangHua then   --强化
            local qhtype = tonumber(targetTab[2])
            if qhtype == _QiangHuaStdModeLevel then  --强化部位指定等级
                local equipObj = bodyiteminfo(actor, equippostab[targetTab[3]]..'_OBJ')
                if equipObj and equipObj ~= "" then
                    local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0) -- 强化等级
                    TaskProgress_data[""..taskid]['count'] = qhlv
                    if qhlv >= neednum then
                        TaskProgress_data[""..taskid]['state'] = _taskState.finish
                        taskfinish = 1
                    end
                end
            elseif qhtype == _QiangHuaTypeLevel then  --强化防具指定等级
                local maxlv = getFJArmorMaxQHLv(actor, neednum)
                if maxlv >= neednum then
                    TaskProgress_data[""..taskid]['state'] = _taskState.finish
                    taskfinish = 1
                end
                TaskProgress_data[""..taskid]['count'] = maxlv
            end
        elseif targetType == _taskMB4data._QiGongDian then   -- 气功点
            local qgdnum  = money(actor, 19) or 0 
            if qgdnum == 0 then
                TaskProgress_data[""..taskid]['count'] = 1
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        end
    elseif task_targettype == _taskMBType._level then   -- 人物等级
        local neednum = Task_cfg[taskid]['task_progress'] or 1
        local level  = level(actor) or 0
        if level >= neednum then
            TaskProgress_data[""..taskid]['count'] = 1
            TaskProgress_data[""..taskid]['state'] = _taskState.finish
            taskfinish = 1
        elseif level ~= v['count'] then
            TaskProgress_data[""..taskid]['count'] = level
        end
    elseif task_targettype == _taskMBType._GameplayCompelete and taskxq then  --通关指定次数的某个玩法   暂时=留
    
    elseif task_targettype == _taskMBType._GetItem and taskxq then  -- 收集材料
        local neednum = Task_cfg[taskid]['task_progress'] or 1
        local needItemID = Task_cfg[taskid]['task_target_param'][2]
        local itemNum = bagitemcount(actor,needItemID)
        if TaskProgress_data[""..taskid] and TaskProgress_data[""..taskid]['count'] < neednum and TaskProgress_data[""..taskid]['count'] < itemNum then  --任务未完成 满足条件 进度加一
            TaskProgress_data[""..taskid]['count'] = itemNum > neednum and neednum or itemNum
            if TaskProgress_data[""..taskid]['count'] == neednum then
                TaskProgress_data[""..taskid]['state'] = _taskState.finish
                taskfinish = 1
            end
        end
    elseif task_targettype == _taskMBType._OpenStall and taskxq then  -- 摆摊物品任务
        if checkstate(actor, 3) then
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = 1
        end
    elseif task_targettype == _taskMBType._NpcShopBuyItemID and taskxq then  -- 收集任务
        local needItemID = Task_cfg[taskid]['task_target_param'][1] or 0
        local neednum = Task_cfg[taskid]['task_target_param'][2] or 1
        if needItemID > 0 then  --任务未完成 满足条件 进度加一
            local taskBuyItem = gethumvar(actor,VarCfg.T_TaskBuyItemNum) or ""
            if taskBuyItem == "" then
                taskBuyItem = {}
            else
                taskBuyItem = json2tbl(taskBuyItem)
            end
            if taskBuyItem[""..needItemID] then
                TaskProgress_data[k]['count'] = taskBuyItem[""..needItemID]
                if taskBuyItem[""..needItemID] >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = 1
                end
            end
        end
    end
    return TaskProgress_data,taskfinish
end

-- 目前需客户端传消息 转职任务
function Task.onTransfer(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskfinish = 0  --任务是否完成
    local taskchange = 0  --任务是否有变化，有的话更新
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._Transfer then   --几转
                local RELEVEL = targetinfo(actor, "RELEVEL")
                TaskProgress_data[k]['count'] = RELEVEL
                if RELEVEL >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskfinish = Task_Finish_Flag
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                elseif RELEVEL ~= v['count'] then
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end
-- 学习武功数量
function Task.onStudySkill(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0  --任务是否完成
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0       
        if task_targettype == _taskMBType._GameplayDevelopment and taskxq then  --玩法培养
            local neednum = Task_cfg[taskid]['task_progress'] or 1
            local targetTab = Task_cfg[taskid]['task_target_param']
            local targetType = 0
            if type(targetTab) == "string" then
                targetType = tonumber(targetTab)
            elseif type(targetTab) == "table" then
                targetType = targetTab[1]
            end
            if targetType == _taskMB4data._studySkill then   --学习武功数量
                local skillTab = getallskillid(actor)
                local yxxnum = 0
                for i=1,#skillTab do
                    local skillid = tonumber(skillTab[i])
                    if SkillUpgrade[skillid] then
                        local skilltype = SkillUpgrade[skillid][1]['WuGongType'] or 0 --武功类型
                        if skilltype and tonumber(skilltype) == 1 then  -- 职业武功才算
                            yxxnum = yxxnum+1
                        end
                    end
                end
                TaskProgress_data[k]['count'] = yxxnum
                if yxxnum >= neednum then
                    TaskProgress_data[k]['state'] = _taskState.finish
                    taskchange = Task_Change_Flag
                    taskfinish = Task_Finish_Flag
                    changetaskid = taskid
                elseif yxxnum ~= v['count'] then
                    taskchange = Task_Change_Flag
                    changetaskid = taskid
                end
            elseif targetType == _taskMB4data._StudySkillID then   --学习指定武功
                local needskillid = tonumber(targetTab[2]) or 0
                local skillTab = getallskillid(actor)
                for i=1,#skillTab do
                    local skillid = tonumber(skillTab[i])
                    if skillid == needskillid then
                        TaskProgress_data[k]['count'] = 1
                        TaskProgress_data[k]['state'] = _taskState.finish
                        taskchange = Task_Change_Flag
                        taskfinish = Task_Finish_Flag
                        changetaskid = taskid
                        break
                    end
                end
            end
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 与npc交谈类任务
function Task.onNpc(actor,data)
    local taskid = tonumber(data[1])
    if not Task_cfg[taskid] then
        return
    end
    -- 目标类型为8 收集类 玩家任务 不能直接完成
    if Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] == 8 then
        return
    elseif Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] == 4 and Task_cfg[taskid]['task_target_param'] == 2 then
        return
    end
    if not Task_cfg[taskid]['task_targettype'] and Task_cfg[taskid]['task_type'] <= 4 then
        local TaskProgress_data = getCurTask(actor)
        TaskProgress_data[""..taskid] = {state = _taskState.finish,count = 1}
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    else
        if Task_cfg[taskid]['task_fintype']== 2 then
            local TaskProgress_data = getCurTask(actor)
            TaskProgress_data[""..taskid] = {state = _taskState.finish,count = 1}
            sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
            -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
            Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskid})   -- 更新客户端任务任务进度变量
            if taskfinish == Task_Finish_Flag then
                _onCompleteOtherTask(actor) -- 有任务有变化是判断
            end
        end
    end
end

-- 提交道具类任务
function Task.onSubmitItem(actor,data)
    local taskid = tonumber(data[1])
    local TaskProgress_data = getCurTask(actor)
    local taskxq = Task.ConditionLv(actor, taskid)
    local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
    if task_targettype == _taskMBType._SubmitItem and taskxq then  --道具交付
        local needitemtab = {}
        local submitTab = Task_cfg[taskid]['task_target_param'] or {}
        for i=1,#submitTab do
            if type(submitTab[i]) == "table" then
                local itemid = submitTab[i][1]
                local itemnum = submitTab[i][2]
                table.insert(needitemtab,{itemid,itemnum})
            else
                needitemtab = {submitTab}
                break
            end
        end
        local name, num = Player.checkItemNumByTable(actor, needitemtab)
        if name then
            sendmsg(actor, 9, "" .. name .. "不足")
            return
        end
        Player.takeItemByTable(actor, needitemtab)
        local neednum = Task_cfg[taskid]['task_progress'] or 1
        TaskProgress_data[""..taskid] = {state = _taskState.finish,count = neednum}
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "taskDeliver","OpenPanl",{param1 = TaskProgress_data,param2 = taskid})
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskid})   -- 更新客户端任务任务进度变量
        _onCompleteOtherTask(actor) -- 有任务有变化是判断
    end
end

-- 打开师徒
function Task.onOpenMentorShip(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_turntype = Task_cfg[taskid] and Task_cfg[taskid]['task_turntype'] or 0
        local task_turn_param = Task_cfg[taskid] and Task_cfg[taskid]['task_turn_param'] or 0
        if task_turntype == _taskMB2Type and task_turn_param == _taskMB2data._OpenMentorShip then  -- 摆摊物品任务
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})   -- 更新客户端任务进度变量
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 设置快捷药品位置1
function Task.onSetQuickMedicine1(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._QuickUse and taskxq then  -- 收集任务
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end
end

-- 设置快捷武功位置1
function Task.onSetQuickSkill1(actor)
    local TaskProgress_data = getCurTask(actor)
    local taskchange = 0  --任务是否有变化，有的话更新
    local taskfinish = 0
    local changetaskid = 0
    for k,v in pairs(TaskProgress_data) do
        local taskid = tonumber(k)
        local taskxq = Task.ConditionLv(actor, taskid)
        local task_targettype = Task_cfg[taskid] and Task_cfg[taskid]['task_targettype'] or 0
        if task_targettype == _taskMBType._FuZuSkill and taskxq then  -- 收集任务
            taskchange = Task_Change_Flag
            changetaskid = taskid
            TaskProgress_data[k]['state'] = _taskState.finish
            taskfinish = Task_Finish_Flag
        end
    end
    if taskchange == Task_Change_Flag then
        sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = changetaskid})   -- 更新客户端任务任务进度变量
        if taskfinish == Task_Finish_Flag then
                --跑完，完成直接领取
            _onCompleteOtherTask(actor) -- 有任务有变化是判断
        end
    end

end

-------------------------------↓↓↓ 事件 ↓↓↓---------------------------------------

-----以下为完成任务相关触发
GameEvent.add(EventCfg.onKillMon, function (actor, mon, mapid, monidx)
    _onKillMon(actor, mon, mapid, monidx)
    Task.shareTeamKillMonProgress(actor, monidx)
end, Task)
GameEvent.add(EventCfg.onPlayLevelUp, function (actor, cur_level, before_level)         -- 升级触发
    _onLevelUp(actor, cur_level, before_level)  
    Task.GetAlltaskinfo(actor)    -- 升级后判断是否有可以接取任务
    -- local TaskProgress_data = getCurTask(actor)
    -- Message.sendmsgEx(actor, "MainMission","UpdataTask",{param1 = TaskProgress_data})
end, Task)
GameEvent.add(EventCfg.onQiangHua, function (actor,flag)         -- 强化功能触发  强化次数要求
    _onQiangHua(actor,flag)
end, Task)

--合成
GameEvent.add(EventCfg.onHeCheng, function (actor,flag)         -- 合成功能触发  强化次数要求
    _onHeCheng(actor,flag)
end, Task)

GameEvent.add(EventCfg.goSwitchMap, function (actor, cur_mapid, former_mapid)         -- 切换地图触发
    _onChangeMap(actor, cur_mapid, former_mapid)
end, Task)
GameEvent.add(EventCfg.onGroupCreate, function (actor, roleName)         -- 创建队伍
     _onCreatTeam(actor)
end, Task)
GameEvent.add(EventCfg.onGroupAddMember, function (actor, targetName)         -- 加入队伍
    _onCreatTeam(actor)
end, Task)

GameEvent.add(EventCfg.onCreateguild, function (actor,guildid,guildName)         -- 创建门派成功触发
    _onCreateGuild(actor)
end, Task)

GameEvent.add(EventCfg.onGuildaddmemberafter, function (actor, guildId, guildName)         -- 加入门派触发
    _onCreateGuild(actor)
end, Task)

GameEvent.add(EventCfg.onJoinUpright, function (actor)   -- 加入正派
    _onJoinGOODEVILID(actor)
end, Task)
GameEvent.add(EventCfg.onJoinEvil, function (actor, target, effectid, skillid, skilllv)   -- 加入邪派
    _onJoinGOODEVILID(actor)
end, Task)

GameEvent.add(EventCfg.onJoinEvil, function (actor, target, effectid, skillid, skilllv)   -- 加入邪派
    _onJoinGOODEVILID(actor)
end, Task)

GameEvent.add(EventCfg.onAddFriendSelf, function (actor,param1)   -- 添加好友
    _onAddFriend(actor)
    _onAddFriend(param1)
end, Task)  -- 同意好友成功触发  param1 申请人ID

GameEvent.add(EventCfg.onChangeQGD, function (actor, moneyID, lastCount)   -- 气功点改变
    _onChangeQGD(actor, moneyID, lastCount)
end, Task)

-- 宠物升级事件
GameEvent.add(EventCfg.onPetLevel, function (actor,hasPet)
    _onPetLevelinfo(actor,hasPet)

end, Task)

--点击npc触发
GameEvent.add(EventCfg.onClicknpc, function (actor, npcid)
    Task.Clicknpc(actor, npcid)  
end, Task)

-- 物品进背包触发
GameEvent.add(EventCfg.onAddBag, function (actor, itemObj, itemid)
    _onGetItem(actor, itemObj, itemid)  
end, Task)

-- 商城购买触发
GameEvent.add(EventCfg.buyshopitem, function (actor, itemid,name,price,num)
    _onBuyItem(actor, itemid, num)
end, Task)

-- 客户端操作仓库存物品触发
GameEvent.add(EventCfg.onClientStorageItem, function (actor, itemObj, itemId, tab)
    _onBagStorage(actor, itemObj, itemId, tab)
end, Task)

--登录更新任务
GameEvent.add(EventCfg.onLoginEnd, function (actor)
    -- Task.GetAlltaskinfo(actor)

end, Task)

-- 双击使用时QF触发
GameEvent.add(EventCfg.stdUseItem, function (actor, itemID,itemobj,useNumber,param1,param2)  -- 双击使用时QF触发
    _onUseItem(actor, itemID,useNumber)
end, Task)
-- 使用道具触发
GameEvent.add(EventCfg.onUseItem, function (actor, itemID,useNumber)
    _onUseItem(actor, itemID,useNumber)
end, Task)

-- 回收触发
GameEvent.add(EventCfg.onRecycle, function (actor)
    _onRecycle(actor)
end, Task)

-- 土灵符使用类型触发
GameEvent.add(EventCfg.onUseTuLingFuType, function (actor,type)
    _onUseTuLingFuType(actor,type)
end, Task)

-- 摆摊物品触发
GameEvent.add(EventCfg.StallItem, function (actor, itemid, makeIndex, moneyId, price, num)
    _onStallItem(actor, itemid, makeIndex, moneyId, price, num)
end, Task)


Message.RegisterNetMsg(ssrNetMsgCfg.Task, Task)
return Task




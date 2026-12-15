--任务数据管理器
local TaskPanelData = {}
local Task_cfg = require("game_config/cfgcsv/Task")
local MainMissionData = require("FGUILayout/Main/MainMissionData")
local B_PetUpLevel           =  require("game_config/cfgcsv/B_PetUpLevel")              -- 宠物升级
local MasterApprenticeShip = require("game_config/cfgcsv/MasterApprenticeShip")

-- 数据存储结构
local _data = {
    --当前已结任务列表
    nowTaskList = {},
    --可接任务列表
    canPickTaskList = {},
    playLevel = SL:GetValue("LEVEL"), -- 人物等级
    allFinishTask = {}, -- 已完成任务列表
    _subscribers = {} -- 事件订阅者
}
-- 获取单例实例
function TaskPanelData.Get()
    return TaskPanelData
end
-- 初始化数据管理器
function TaskPanelData:Init()
     --已完成任务
    _data.allFinishTask = SL:GetValue("T", 11) or 0
    if _data.allFinishTask == 0 or _data.allFinishTask == "" then
        _data.allFinishTask = {}
    else
        _data.allFinishTask = SL:JsonDecode(_data.allFinishTask)
    end
    local playlevel = SL:GetValue("LEVEL")
    _data.playLevel = playlevel
    self:updateCanPickTask()
end

-- 更新已完成任务列表
function TaskPanelData:UpdataAllFinishTask()
    _data.allFinishTask = SL:GetValue("T", 11) or 0
    if _data.allFinishTask == 0 or _data.allFinishTask == "" then
        _data.allFinishTask = {}
    else
        _data.allFinishTask = SL:JsonDecode(_data.allFinishTask)
    end
end

function TaskPanelData:updateCanPickTask()
    local playlevel = SL:GetValue("LEVEL")
    local playGoodevilID = SL:GetValue("GOODEVILID")
    local playJob = SL:GetValue("JOB")
    local playRELEVEL = SL:GetValue("RELEVEL") or 0
    local showLevel = playlevel + 9
        --已接取任务
    local myProgress = SL:GetValue("T", 12) or 0
    if myProgress == 0 or myProgress == "" then
        myProgress= {}
    else
        myProgress = SL:JsonDecode(myProgress)
    end 
    TaskPanelData:UpdataAllFinishTask()
    _data.nowTaskList = {}
    _data.canPickTaskList = {}
    for idx,data in pairs(Task_cfg) do
        -- 是否当前任务
        if not myProgress[""..idx] and not _data.allFinishTask[""..idx] then
            local task_goodevilid = data.task_goodevilid
            local task_level = data.task_level or 0
            local task_job = data.task_transferid or 9
            local task_transfer = data.task_requirements or 0
            local task_pre = data.task_pre or {}
            
            --可接任务
            local isCan = true
            if data.task_type == 6 then
                isCan = false
            end
            -- 阵营
            if isCan and task_goodevilid then
                if not (tonumber(playGoodevilID) == tonumber(task_goodevilid)) then
                    isCan = false
                end
            end
            -- 职业
            if isCan and task_job ~= 9 and task_job ~= playJob then
                isCan = false
            end
            --是否宠物转生
            if isCan and data.task_type == 4 then
                isCan = false  -- 暂时关闭灵兽转职
                --[[
                --判断宠物转生等级和宠物等级
                --当前玩家身上203属性 0为未穿戴灵兽召唤符 >0  怪物表ID
                local monsterId = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 203)) or 0
                if monsterId> 0 then
                    local petlv = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 201)) or 0
                    local petzs = tonumber(B_PetUpLevel[monsterId].pet_zs) or 0
                    if petlv>=task_level and petzs == task_transfer then
                    else
                        isCan = false
                    end
                else
                    isCan = false
                end
                ]]
            elseif isCan and data.task_type == 7 then
                --贡献度是否满了，等级是否够了
                local gxdjy = SL:GetValue("U", 103)
                local gxdlv = SL:GetValue("U", 104)
                if gxdjy < tonumber(MasterApprenticeShip["apparenice_gxd"].VALUE) then
                    isCan = false
                end
                if showLevel < task_level then
                    isCan = false
                end
                if data.mentor_gxd_lv ~= gxdlv then
                    isCan = false
                end
            elseif isCan and data.task_type == 6 then
                --跑环全自动
                isCan = false
            elseif isCan then
                --判断玩家的
                -- 等级
                if isCan and showLevel < task_level then
                    isCan = false
                end
                -- 转职等级
                if isCan and task_transfer > 0 and playRELEVEL ~= task_transfer then
                    isCan = false
                end
            end

            -- 前置任务
            if isCan and task_pre then
                for i=1,#task_pre do
                    if not _data.allFinishTask[""..task_pre[i]] then
                        isCan = false
                        break
                    end
                end
            end
            
            if isCan then
                table.insert(_data.canPickTaskList,data)
            end
        elseif not _data.allFinishTask[""..idx] then
            local newData = data
            newData.nowProgress = myProgress[""..idx]
            table.insert(_data.nowTaskList,data)
        end  
    end
end
-- 排序
local function SortMissionData(a, b)
    a.state = a.nowProgress and a.nowProgress.state or 0
    b.state = b.nowProgress and b.nowProgress.state or 0
    -- 已完成 》 未完成  (未完成 按照 满足接取等级 > weight权重 排序)
    local playlevel = SL:GetValue("LEVEL")
    a.needlevel = Task_cfg[a.idx]['task_level'] or 0
    a.LevelState = playlevel >= a.needlevel and 1 or 0
    b.needlevel = Task_cfg[b.idx]['task_level'] or 0
    b.LevelState = playlevel >= b.needlevel and 1 or 0
    

    if a.state == 2 and b.state ~= 2 then
        return true
    elseif a.state ~= 2 and b.state == 2 then
        return false
    elseif a.LevelState == 1 and b.LevelState == 0 then
        return true
    elseif a.LevelState == 0 and b.LevelState == 1 then
        return false
    else
        return a.task_weight < b.task_weight
    end
end
function TaskPanelData:GetData()
    table.sort(_data.nowTaskList, SortMissionData)
    -- table.sort(_data.nowTaskList, function(a, b)
    --     return a.task_weight < b.task_weight
    -- end)
    table.sort(_data.canPickTaskList, SortMissionData)
    -- table.sort(_data.canPickTaskList, function(a, b)
    --     return a.task_weight < b.task_weight
    -- end)
    return {
        nowTaskList = _data.nowTaskList,
        canPickTaskList = _data.canPickTaskList,
        allFinishTask =_data.allFinishTask,
        playLevel = SL:GetValue("LEVEL"),
    }
end

-- 事件系统：订阅事件
function TaskPanelData:Subscribe(event, callback)
    if not _data._subscribers[event] then
        _data._subscribers[event] = {}
    end
    local token = #_data._subscribers[event] + 1
    _data._subscribers[event][token] = callback
    return {event = event, token = token}
end
-- 事件系统：取消订阅
function TaskPanelData:Unsubscribe(subscription)
    if subscription and subscription.event and subscription.token then
        if _data._subscribers[subscription.event] then
            _data._subscribers[subscription.event][subscription.token] = nil
        end
    end
end
-- 事件系统：发布事件
function TaskPanelData:Publish(event, data)
    if _data._subscribers[event] then
        for _, callback in pairs(_data._subscribers[event]) do
            if callback then
                callback(data)
            end
        end
    end
end
--接取任务
function TaskPanelData:toGetTask(data)
     ssrMessage:sendmsgEx("Task", "toGetTask", {taskID = data.idx})
end
--放弃任务
function TaskPanelData:toCancel(data)
    ssrMessage:sendmsgEx("Task", "toCancelTask", {taskID = data.idx})
end

function TaskPanelData:UpdataTaskList(data)
    MainMissionData:UpdateTaskProgress(data)
    
    if data.param3 and data.param3 == 1 then
        SL:ScheduleOnce(function()
            self:UpdataTaskInfo(data)
        end, 0.5)
    else
        self:UpdataTaskInfo(data)
    end
    
end

function TaskPanelData:UpdataTaskInfo(data)
    --已完成任务
    TaskPanelData:UpdataAllFinishTask()
    local myProgress = data.param1 or {}
    _data.nowTaskList = {}
    _data.canPickTaskList = {}
    local playlevel = SL:GetValue("LEVEL")
    _data.playLevel = playlevel
    local playGoodevilID = SL:GetValue("GOODEVILID")
    local playJob = SL:GetValue("JOB")
    local playRELEVEL = SL:GetValue("RELEVEL") or 0
    local showLevel = playlevel + 9
    for idx,data in pairs(Task_cfg) do
        -- 是否当前任务
        if not myProgress[""..idx] and not _data.allFinishTask[""..idx] then
            local task_goodevilid = data.task_goodevilid
            local task_level = data.task_level or 0
            local task_job = data.task_transferid or 9
            local task_transfer = data.task_requirements or 0
            local task_pre = data.task_pre or {}
            --可接任务
            local isCan = true
            if data.task_type == 6 then
                isCan = false
            end
            -- 阵营
            if isCan and task_goodevilid then
                if not (tonumber(playGoodevilID) == tonumber(task_goodevilid)) then
                    isCan = false
                end
            end
            -- 职业
            if isCan and task_job ~= 9 and task_job ~= playJob then
                isCan = false
            end
            if isCan and data.task_type == 4 then
                isCan = false  -- 暂时关闭灵兽转职
                --[[
                --判断宠物转生等级和宠物等级
                --当前玩家身上203属性 0为未穿戴灵兽召唤符 >0  怪物表ID
                local monsterId = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 203)) or 0
                if monsterId> 0 then
                    local petlv = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 201)) or 0
                    local petzs = tonumber(B_PetUpLevel[monsterId].pet_zs) or 0
                    if petlv>=task_level and petzs == task_transfer then
                    else
                        isCan = false
                    end
                else
                    isCan = false
                end
                ]]
            elseif isCan and data.task_type == 7 then
                --贡献度是否满了，等级是否够了
                local gxdjy = SL:GetValue("U", 103)
                if gxdjy < tonumber(MasterApprenticeShip["apparenice_gxd"].VALUE) then
                    isCan = false
                end
                if showLevel < task_level then
                    isCan = false
                end
            elseif isCan then
                -- 等级
                if isCan and showLevel < task_level then
                    isCan = false
                end
                -- 转职等级
                if isCan and task_transfer > 0 and playRELEVEL ~= task_transfer then
                    isCan = false
                end
            end

            -- 前置任务
            if isCan and task_pre then
                for i=1,#task_pre do
                    if not _data.allFinishTask[""..task_pre[i]] then
                        isCan = false
                        break
                    end
                end
            end
            if isCan then
                table.insert(_data.canPickTaskList,data)
            end
        elseif not _data.allFinishTask[""..idx] then
            local newData = data
            newData.nowProgress = myProgress[""..idx]
            table.insert(_data.nowTaskList,data)
        end  
    end
    -- if #_data.nowTaskList < 3 and #_data.canPickTaskList > 0 then
    --     table.sort(_data.canPickTaskList, SortMissionData)
    --     local taskid = _data.canPickTaskList[1] and _data.canPickTaskList[1].idx or 0

    --     ssrMessage:sendmsgEx("Task", "toGetTask", {taskID = taskid,IsPDCondition = true})
    -- end 
    self:Publish("updateTaskList", self:GetData())
end

return TaskPanelData


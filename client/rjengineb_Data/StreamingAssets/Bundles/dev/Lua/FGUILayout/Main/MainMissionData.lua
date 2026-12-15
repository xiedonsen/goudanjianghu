local MainMissionData = {}
local Task_cfg = require("game_config/cfgcsv/Task")

-- 缓存数据
MainMissionData.data = {
    missionDatas = {},
    taskProgressList = {},
    taskProgressPre = {},
    transfer_cur = {},
    transfer_next = {},
    taskID = nil,
    GuideID = nil,
    stopTime = 0,
    taskChange = false,
    taskChangeID = 0,
    subscribers = {},
    IsClickTask = false, -- 是否点击任务  点击任务后的自动寻路结束挂机
    isNotifying = false,  -- 添加防循环标志
    IsXunLuEndGuaJi = false, -- 是否寻路结束挂机
    IsNewLogin = false, -- 是否新登录
    CurXunLuTaskID = nil, -- 当前寻路任务ID
}
-- 排序
local function SortMissionData(a, b)
    a.state = MainMissionData.data.taskProgressList[""..a.taskid] and MainMissionData.data.taskProgressList[""..a.taskid]["state"] or 0
    b.state = MainMissionData.data.taskProgressList[""..b.taskid] and MainMissionData.data.taskProgressList[""..b.taskid]["state"] or 0
    a.weight = Task_cfg[a.taskid] and Task_cfg[a.taskid]['task_weight'] or 0
    b.weight = Task_cfg[b.taskid] and Task_cfg[b.taskid]['task_weight'] or 0
    local playlevel = SL:GetValue("LEVEL")
    a.needlevel = Task_cfg[a.taskid] and Task_cfg[a.taskid]['task_level'] or 0
    a.LevelState = playlevel >= a.needlevel and 1 or 0
    b.needlevel = Task_cfg[b.taskid] and Task_cfg[b.taskid]['task_level'] or 0
    b.LevelState = playlevel >= b.needlevel and 1 or 0
    -- 已完成 》 未完成  (未完成 按照 满足接取等级 > weight权重 排序)

    if a.state == 2 and b.state ~= 2 then
        return true
    elseif a.state ~= 2 and b.state == 2 then
        return false
    elseif a.LevelState == 1 and b.LevelState == 0 then
        return true
    elseif a.LevelState == 0 and b.LevelState == 1 then
        return false
    else
        return a.weight < b.weight
    end
end

-- 排序刷新
function MainMissionData:SortMissionData()
    if self.data.missionDatas and #self.data.missionDatas > 0 then
        table.sort(self.data.missionDatas, SortMissionData)
    end
end


function MainMissionData:GetData()
    return self.data
end
function MainMissionData:SetData(data)
   self.data = data
end


-- 订阅数据更新
function MainMissionData:Subscribe(callback)
    if callback and type(callback) == "function" then
        table.insert(self.data.subscribers, callback)
    end
end

-- 取消订阅
function MainMissionData:Unsubscribe(callback)
    for i, cb in ipairs(self.data.subscribers) do
        if cb == callback then
            table.remove(self.data.subscribers, i)
            break
        end
    end
end

-- 通知所有订阅者
function MainMissionData:NotifySubscribers()
    -- 防循环检查
    if self.data.isNotifying then
        print("MainMissionData:NotifySubscribers - 检测到循环调用，已阻止")
        return
    end
    
    -- 排序
    if self.data.missionDatas and #self.data.missionDatas > 0 then
        table.sort(self.data.missionDatas, SortMissionData)
        for i = 1, #self.data.missionDatas do
            local data = self.data.missionDatas[i]
            self.data.missionDatas[i].task_targettype = Task_cfg[data.taskid]['task_targettype'] or 0
        end
    end
    -- 客户端接取任务时判断是否已完成  -- 特殊任务  设置快捷药品  辅助武功
    for i=1,#self.data.missionDatas do
        local data = self.data.missionDatas[i]
        if data.task_targettype == 15 then
            local saveIdStr = SL:GetLocalString("QuickBar") or ""
            local saveIdStrs = string.split(saveIdStr, "|")
            -- 配置变更时校验移除
            local quickBarIds = {}
            for i = 1, 4 do
                local id = tonumber(saveIdStrs[i]) or nil
                quickBarIds[i] = id
            end
            if quickBarIds[i] and quickBarIds[i] > 0 then
                ssrMessage:sendmsgEx("Task", "onSetQuickMedicine1")
            end
            -- dump(quickBarIds,"快捷栏")
        elseif data.task_targettype == 16 then
            local autoSkillFuzu = SL:GetValue("SETTING_FIGHT_HELP_SKILL") or {} 
            for _, skill in pairs(autoSkillFuzu) do
                if skill and skill > 0 then
                    ssrMessage:sendmsgEx("Task", "onSetQuickSkill1")
                    break
                end
            end
            -- dump(autoSkillFuzu,"挂机辅助武功：")
        end
    end
    -- dump(self.data.missionDatas)
    
    self.data.isNotifying = true
    
    -- 安全检查：避免在UI组件销毁后触发事件
    for i = #self.data.subscribers, 1, -1 do
        local callback = self.data.subscribers[i]
        if callback and type(callback) == "function" then
            -- 使用更安全的参数传递方式
            local success, err = xpcall(function()
                -- 确保传递正确的数据格式
                local notifyData = {
                    missionDatas = self.data.missionDatas,
                    taskProgressList = self.data.taskProgressList,
                    taskID = self.data.taskID,
                    stopTime = self.data.stopTime
                }
                callback(notifyData)
            end, debug.traceback)
            
            if not success then
                -- 如果回调失败，可能是UI组件已销毁，移除该订阅者
                print("MainMissionData:NotifySubscribers callback failed:", err)
                table.remove(self.data.subscribers, i)
            end
        else
            -- 移除无效的回调
            table.remove(self.data.subscribers, i)
        end
    end
    
    self.data.isNotifying = false
end

-- 获取任务数据
function MainMissionData:GetMissionDatas()
    return self.data.missionDatas
end


-- 设置任务数据
function MainMissionData:SetMissionDatas(datas)
    -- 确保datas是有效表格
    if not datas or type(datas) ~= "table" then
        datas = {}
    end

    -- 检查数据是否真的发生了变化
    local hasChanged = false
    if #self.data.missionDatas ~= #datas then
        hasChanged = true
    else
        -- 不仅比较数量和ID，还需要检查任务数据的完整性
        for i, newData in ipairs(datas) do
            local oldData = self.data.missionDatas[i]
            if not oldData or oldData.taskid ~= newData.taskid then
                hasChanged = true
                break
            end
            -- 简单检查：如果有任何字段不同，则认为数据已变化
            -- 更严格的检查可以在这里添加
        end
    end
    self.data.taskChange = hasChanged
    -- 强制更新：即使数据看似相同，也可能存在隐藏的变化
    -- 这可以解决一些因为数据比较不全面导致的刷新问题
    table.clear(self.data.missionDatas)
    for k, data in pairs(datas) do
        table.insert(self.data.missionDatas, data)
    end
    
    -- 始终通知订阅者，确保UI与数据同步
    self:NotifySubscribers()
end



-- 获取任务进度列表
function MainMissionData:GetTaskProgressList()
    return self.data.taskProgressList
end

-- 设置任务进度列表
function MainMissionData:SetTaskProgressList(progressList)
    if not progressList then
        return
    end
    local hasChanged = false
    if not self.data.taskProgressList then
        hasChanged = true
    else
        for k, v in pairs(progressList) do
            local old = self.data.taskProgressList[k]
            if not old or old.count ~= v.count or old.state ~= v.state then
                hasChanged = true
                break
            end
        end
    end
    self.data.taskChange = hasChanged
    self.data.taskProgressList = progressList
    self:NotifySubscribers()
end

function MainMissionData:GettaskChange()
    return self.data.taskChange
end
function MainMissionData:SettaskChange()
    self.data.taskChange = false
end

-- 获取当前任务ID
function MainMissionData:GetTaskID()
    return self.data.taskID
end

-- 设置当前任务ID
function MainMissionData:SetTaskID(taskID)
    self.data.taskID = taskID
    self:NotifySubscribers()
end

-- 获取当前寻路任务ID
function MainMissionData:GetXunLuTaskID()
    return self.data.CurXunLuTaskID
end

-- 设置当前寻路任务ID
function MainMissionData:SetXunLuTaskID(taskID)
    self.data.CurXunLuTaskID = taskID
end

-- 获取当前引导ID
function MainMissionData:GetGuideID()
    return self.data.GuideID
end

-- 设置当前引导ID
function MainMissionData:SetGuideID(GuideID)
    self.data.GuideID = GuideID
end

-- 获取停止时间
function MainMissionData:GetStopTime()
    return self.data.stopTime
end

function MainMissionData:GettaskChangeID()
    return self.data.taskChangeID
end

-- 设置停止时间
function MainMissionData:SetStopTime(stopTime)
    self.data.stopTime = stopTime
    self:NotifySubscribers()
end


-- 更新任务进度
-- 用服务端进度对齐左侧任务列表（解决：进度已到B，界面仍显示A，切号才好）
function MainMissionData:SyncMissionListWithProgress()
    local progress = self.data.taskProgressList
    if not progress or type(progress) ~= "table" then
        return
    end

    local progressIds = {}
    for k, _ in pairs(progress) do
        local tid = tonumber(k)
        if tid and tid > 0 then
            progressIds[tid] = true
        end
    end

    local newList = {}
    local seen = {}

    -- 优先用引擎当前任务列表补全结构
    local engineList = SL:GetValue("MISSION_ALL_DATA")
    if engineList and type(engineList) == "table" then
        for _, item in pairs(engineList) do
            if item and item.taskid then
                local tid = tonumber(item.taskid)
                if tid and progressIds[tid] and not seen[tid] then
                    table.insert(newList, item)
                    seen[tid] = true
                end
            end
        end
    end

    -- 保留原列表里仍在进度中的项（引擎尚未同步时不丢）
    for _, item in ipairs(self.data.missionDatas or {}) do
        if item and item.taskid then
            local tid = tonumber(item.taskid)
            if tid and progressIds[tid] and not seen[tid] then
                table.insert(newList, item)
                seen[tid] = true
            end
        end
    end

    -- 进度里有、列表没有的，补最小结构，保证能按 taskid 读到正确描述
    for tid, _ in pairs(progressIds) do
        if not seen[tid] and Task_cfg[tid] then
            table.insert(newList, { taskid = tid, type = tid })
            seen[tid] = true
        end
    end

    table.clear(self.data.missionDatas)
    for i = 1, #newList do
        table.insert(self.data.missionDatas, newList[i])
    end
end

-- 更新任务进度
function MainMissionData:UpdateTaskProgress(data)
    if not data or not data.param1 then
        return
    end
    self.data.taskChangeID = data.param2 or 0
    local newProgressList = data.param1

    -- 仅用于进度变化特效，不再用来决定是否刷新左侧任务栏
    local hasChanged = false
    if not self.data.taskProgressList then
        hasChanged = true
    else
        for k, v in pairs(newProgressList) do
            local old = self.data.taskProgressList[k]
            if not old or old.count ~= v.count or old.state ~= v.state then
                hasChanged = true
                break
            end
        end
    end
    if self.data.taskChangeID > 0 then
        hasChanged = true
    end
    self.data.taskChange = hasChanged

    -- 服务端推送即视为权威进度：始终覆盖并强制刷新UI
    self.data.taskProgressList = newProgressList
    -- 进度与列表对齐，避免描述停在上一环
    self:SyncMissionListWithProgress()

    local success, err = pcall(function()
        self:NotifySubscribers()
    end)
    if not success then
        print("MainMissionData:UpdateTaskProgress - 通知订阅者失败:", err)
    end
end

-- 设置当前任务ID
function MainMissionData:UpdateTaskID(data)
    self.data.taskID = data.taskID
    self.data.IsClickTask = true
    self:NotifySubscribers()
end

-- 请求转职数据
function MainMissionData:RequestTransfer()
    self.data.transfer_cur = SL:GetMetaValue("TRANSFER_MAINPLAYER_CONFIG")
    self.data.transfer_next = SL:GetMetaValue("TRANSFER_MAINPLAYER_NEXT_CONFIG")
    SL:RequestTransfer()
end

-- 转职数据
function MainMissionData:SetTransferData()
    self.data.transfer_cur = SL:GetMetaValue("TRANSFER_MAINPLAYER_CONFIG")
    self.data.transfer_next = SL:GetMetaValue("TRANSFER_MAINPLAYER_NEXT_CONFIG")
end

-- 添加任务项
function MainMissionData:AddMissionItem(data)
    -- 检查是否已存在相同任务
    local exists = false
    for _, item in ipairs(self.data.missionDatas) do
        if item.taskid == data.taskid then
            exists = true
            break
        end
    end
    
    if not exists then
        table.insert(self.data.missionDatas, data)
        self:NotifySubscribers()
    end
end

-- 移除任务项
-- 移除任务项：优先按 taskid 删除，避免同 type 删错
function MainMissionData:RemoveMissionItem(data)
    if not data then
        return
    end
    local rmvSucc = false
    local targetId = data.taskid
    for k = #self.data.missionDatas, 1, -1 do
        local v = self.data.missionDatas[k]
        if v then
            local hit = false
            if targetId ~= nil and v.taskid == targetId then
                hit = true
            elseif targetId == nil and data.type ~= nil and v.type == data.type then
                hit = true
            end
            if hit then
                table.remove(self.data.missionDatas, k)
                rmvSucc = true
                break
            end
        end
    end
    if rmvSucc then
        self:NotifySubscribers()
    end
end

-- 任务项置顶
function MainMissionData:TopMissionItem(id)
    self:NotifySubscribers()
end

-- 任务项变更
-- 任务项变更：写入引擎下发的新数据，避免仍显示旧 taskid 文案
function MainMissionData:ChangeMissionItem(data)
    if not data then
        self:NotifySubscribers()
        return
    end
    local replaced = false
    for i, v in ipairs(self.data.missionDatas) do
        local sameTask = data.taskid and v.taskid == data.taskid
        local sameType = data.type ~= nil and v.type == data.type
        if sameTask or sameType then
            local oldTaskId = v.taskid
            self.data.missionDatas[i] = data
            if self.data.missionDatas[i].taskid == nil and oldTaskId ~= nil then
                self.data.missionDatas[i].taskid = oldTaskId
            end
            replaced = true
            break
        end
    end
    if not replaced then
        table.insert(self.data.missionDatas, data)
    end
    self:NotifySubscribers()
end

-- 初始化任务进度
function MainMissionData:InitTaskProgress()
    local progressList = SL:GetValue("T", 12) or 0
    if progressList == 0 or progressList == "" then
        self.data.taskProgressList = {}  
    else
        local decodedProgress = SL:JsonDecode(progressList)
        -- 确保解码结果是有效表格
        if decodedProgress and type(decodedProgress) == "table" then
            self.data.taskProgressList = decodedProgress
        else
            self.data.taskProgressList = {}
        end
    end
    
    self.data.transfer_cur = SL:GetMetaValue("TRANSFER_MAINPLAYER_CONFIG")
    self.data.transfer_next = SL:GetMetaValue("TRANSFER_MAINPLAYER_NEXT_CONFIG")
    -- 确保备份数据也是有效表格
    self.data.taskProgressPre = self.data.taskProgressList or {}
    
    -- 通知订阅者，确保进度数据变化时UI能更新
    self:NotifySubscribers()
end

-- 服务端事件触发引导
function MainMissionData:TriggerGuide(data)
    local GuideID = data.GuideID or 0
    SL:ScheduleOnce(function()
        GuideMain:OpenGuide(GuideID)
    end, 0.5)
    
end

function MainMissionData:UpdataTask(data)
    MainMissionData:UpdateTaskProgress(data)
end

return MainMissionData
local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local TaskPanel = class("TaskPanel", BaseFGUILayout)
local TaskPanelData = SL:RequireFile("FGUILayout/Task/TaskPanelData")
local Task_cfg = require("game_config/cfgcsv/Task")
local Language_cfg = require("game_config/cfgcsv/Language")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
function TaskPanel:Create()
    TaskPanelData:Init()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:setOnClickEvent(self._ui.closeBtn, function()  
        FGUI:Close("Task", "TaskPanel")
    end)
    FGUI:SetCloseUIWhenClickOutside(self)
    -- 初始化订阅事件
    self._subscriptions = {}
    self:InitEvent()
     -- 订阅数据管理器事件并且初始化显示数据
    self:subscribeEvents()

end

-- 订阅数据管理器事件
function TaskPanel:subscribeEvents()
    -- 获取数据管理器实例
    self._data = TaskPanelData.Get()
    -- 订阅数据更新事件
    if self._data.Subscribe then
         self._subscriptions.updateTaskList = self._data:Subscribe("updateTaskList", function(state)
            self._viewData = state
            self:changeTaskType(1)
        end)
    end
    -- 初始化显示数据
    self:initDisplayData()
end
-- 清理订阅
function TaskPanel:Destroy()
    if self._subscriptions then
        for _, token in pairs(self._subscriptions) do
            if self._data and self._data.Unsubscribe then
                self._data:Unsubscribe(token)
            end
        end
        self._subscriptions = nil
    end
    self._data = nil
    self._ui = nil
end
function TaskPanel:Enter(data)
    if data.taskid then
        for i=1,#self.showList do
            if self.showList[i].idx == data.taskid then
                self.seleceIntx = i
                self.selectTaskDetail = self.showList[i]
                self:renderTaskDetail()
                break
            end
        end
    end
end

function TaskPanel:InitEvent()
    self.statusContrl = FGUI:getController(self.component,"status")
    self.btn1 = FGUI:getController(self._ui.nowBtn,"isActive")
    self.btn2 = FGUI:getController(self._ui.canPickBtn,"isActive")
    self.isNone = FGUI:getController(self.component,"isNone")
    self.isSelectTask = FGUI:getController(self.component,"isSelectTask")

    FGUI:setOnClickEvent(self._ui.nowBtn, function()
        self:changeTaskType(1)
    end)
    FGUI:setOnClickEvent(self._ui.canPickBtn, function() 
        self:changeTaskType(2)
    end)
    FGUI:setOnClickEvent(self._ui.cancelBtn, function()
        self._data:toCancel(self.selectTaskDetail)
    end)
    FGUI:setOnClickEvent(self._ui.submitBtn, function()
        self:GoToDoTask()
        FGUI:Close("Task", "TaskPanel")
    end)
    FGUI:setOnClickEvent(self._ui.pickBtn, function()
        self._data:toGetTask(self.selectTaskDetail)
    end)
    FGUI:setOnClickEvent(self._ui.gonowBtn, function()
        self:GoToDoTask()
        FGUI:Close("Task", "TaskPanel")
    end)
end

function TaskPanel:changeTaskType(type)
    FGUI:GList_removeChildrenToPool(self._ui.taskList, 0, -1)
    self.selectTaskType = tonumber(type) --当前显示的列表 1=已结任务 2=可接任务
    FGUI:Controller_setSelectedIndex(self.btn1,0)
    FGUI:Controller_setSelectedIndex(self.btn2,0)
    if self.selectTaskType == 1 then
        self.showList = self._viewData.nowTaskList
        FGUI:Controller_setSelectedIndex(self.btn1,1)
        FGUI:GList_setDefaultItem(self._ui.taskList, "ui://gbna73eak6fw3")
    else
        self.showList = self._viewData.canPickTaskList
        FGUI:Controller_setSelectedIndex(self.btn2,1)
        FGUI:GList_setDefaultItem(self._ui.taskList, "ui://gbna73eamnvyt")
    end
    self.selectTaskDetail = self.showList[1] or {}
    self.seleceIntx = 0
    if #self.showList == 0 then
        FGUI:Controller_setSelectedIndex(self.isNone,1)
        FGUI:Controller_setSelectedIndex(self.isSelectTask,0)
    else
        FGUI:Controller_setSelectedIndex(self.isNone,0)
        FGUI:Controller_setSelectedIndex(self.isSelectTask,1)
        self.seleceIntx = 1
    end
    FGUI:GList_itemRenderer(self._ui.taskList, handler(self, self.RenderList))
    FGUI:GList_setNumItems(self._ui.taskList, #self.showList)
    FGUI:Controller_setSelectedIndex(self.statusContrl,tonumber(type)-1)
    
    self:renderTaskDetail()
end

-- 初始化显示数据
function TaskPanel:initDisplayData()
    -- 从数据管理器获取数据
    self._viewData = self._data:GetData()
    self:changeTaskType(1)
end

function TaskPanel:RenderList(idx,item)
    local data = self.showList[idx+1]
    local playLevel = self._viewData.playLevel or 0
    local imgControlle = FGUI:getController(item,"img")  --主线图标
    -- if data.task_type then
    --     FGUI:Controller_setSelectedIndex(imgControlle, data.task_type - 1)
    -- end
    -- title 
    local richTitle = FGUI:GetChild(item, "RichText_title")
    if (data.task_level or 0) > playLevel then
        FGUI:GRichTextField_setText(richTitle, ""..Language_cfg[data.task_name]['Dec'].."<font color='#ff0000'>("..(data.task_level or 0).."级解锁)</font>")
    else
        FGUI:GRichTextField_setText(richTitle, ""..Language_cfg[data.task_name]['Dec'])
    end

    local ywc = FGUI:GetChild(item, "ywc")
    FGUI:setVisible(ywc, false)
    --已接取任务才有
    if self.selectTaskType == 1 then
        local jindu = data.task_progress or 1
        local taskProgressList = data.nowProgress or {}
        local curjindu = 0
        local taskflag = false
        curjindu = taskProgressList["count"] or 0
        taskflag = taskProgressList["state"] == 2
        FGUI:setVisible(ywc, taskflag)
    end
     FGUI:setOnClickEvent(item, function()
        self.seleceIntx = idx +1
        self.selectTaskDetail = data
        self:renderTaskDetail()
    end)
end

function TaskPanel:RefushTaskListActive()
    local  allTask = FGUI:GetChildren(self._ui.taskList)
    for i=1,#allTask do
        local isSelectContro = FGUI:getController(allTask[i],"isSelect")  --是否选中
        if i == self.seleceIntx then
            FGUI:Controller_setSelectedIndex(isSelectContro, 1)
        else
            FGUI:Controller_setSelectedIndex(isSelectContro, 0)
        end
    end
end

function TaskPanel:renderTaskDetail()
    self:RefushTaskListActive()
    self.isFinishTaskContrl = FGUI:getController(self.component,"isFinishTask")
    FGUI:Controller_setSelectedIndex(self.isFinishTaskContrl,0)
    self.tipinfoScro = FGUI:ui_delegate(self._ui.infoScro)
    if self.selectTaskDetail and self.selectTaskDetail.task_name then
        local taskid = self.selectTaskDetail.idx or 0
        local taskName = Language_cfg[self.selectTaskDetail.task_name].Dec
        local taskDesc = ""
        local taskInfo = self._viewData.nowTaskList[self.seleceIntx] or {}
        if Task_cfg[taskid] and (Task_cfg[taskid].task_pro or Task_cfg[taskid].task_pre) then
            local index = 0
            -- 已完成任务
            local lastIndex = 0            -- 之前已完成任务数
            local taskidpre = taskid
            while Task_cfg[taskidpre].task_pre do
                lastIndex = lastIndex + 1
                taskidpre = Task_cfg[taskidpre].task_pre[1] or 0
            end
            local ststeFont = self.selectTaskType == 2 and "<font color='#ff0000'>(未解锁)</font>" or "<font color='#00ff00'>(已完成)</font>"
            local curIndex = lastIndex + 1  -- 当前任务序号
            local taskidpre = taskid
            while Task_cfg[taskidpre].task_pre do
                index = lastIndex
                taskidpre = Task_cfg[taskidpre].task_pre[1] or 0
                local curdesc = "<font color='#cccccc'>" .. index .. "." .. Language_cfg[Task_cfg[taskidpre].task_targetdec].Dec .. "</font>"
                local maxProgress = Task_cfg[taskidpre].task_progress or 1
                taskDesc = curdesc .. "(<font color='#00ff00'>"..maxProgress.."</font>/"..maxProgress..")" .. ststeFont .. "\n" .. taskDesc 
                lastIndex = lastIndex - 1
            end
            -- 当前任务
            local ststeFont = self.selectTaskType == 2 and "<font color='#ff0000'>(未解锁)</font>" or "<font color='#00ff00'>(进行中)</font>"
            taskDesc = taskDesc .. "<font color='#ffffff'>" .. curIndex .. "." .. Language_cfg[Task_cfg[taskid].task_targetdec].Dec .. "</font>" 
            local maxProgress = Task_cfg[taskid].task_progress or 1
            local curProgress = taskInfo["nowProgress"] and taskInfo["nowProgress"].count or 0
            local color = curProgress >= maxProgress and "#00ff00" or "#ff0000"
            taskDesc = taskDesc .. "(<font color='"..color.."'>"..curProgress.."</font>/"..maxProgress..")" .. ststeFont
            
            -- 预览任务
            index = curIndex
            local taskidpro = taskid
            while Task_cfg[taskidpro].task_pro do
                index = index + 1
                taskidpro = Task_cfg[taskidpro].task_pro[1] or 0
                if taskDesc ~= "" then 
                    taskDesc = taskDesc .. "\n"
                end
                taskDesc = taskDesc .. "<font color='#cccccc'>" .. index .. "." .. Language_cfg[Task_cfg[taskidpro].task_targetdec].Dec .. "</font>" 
                local maxProgress = Task_cfg[taskidpro].task_progress or 1
                taskDesc = taskDesc .. "(<font color='#ff0000'>0</font>/"..maxProgress..")<font color='#ff0000'>(未解锁)</font>"
            end
        elseif Task_cfg[taskid] and Task_cfg[taskid].task_targetdec then
            local ststeFont = self.selectTaskType == 2 and "<font color='#ff0000'>(未解锁)</font>" or "<font color='#00ff00'>(进行中)</font>"
            taskDesc = taskDesc .. "<font color='#ffffff'>" .. Language_cfg[Task_cfg[taskid].task_targetdec].Dec .. "</font>" 
            local maxProgress = Task_cfg[taskid].task_progress or 1
            local curProgress = taskInfo["nowProgress"] and taskInfo["nowProgress"].count or 0
            local color = curProgress >= maxProgress and "#00ff00" or "#ff0000"
            taskDesc = taskDesc .. "(<font color='"..color.."'>"..curProgress.."</font>/"..maxProgress..")" .. ststeFont
        end
        FGUI:GRichTextField_setText(self._ui.taskName,taskName)
        -- FGUI:GRichTextField_setText(self._ui.desc,desc)
        FGUI:GRichTextField_setUBBEnabled(self.tipinfoScro['n3'], true)
        FGUI:GRichTextField_setText(self.tipinfoScro['n3'], taskDesc)
        self:renderWardList()
        if self.selectTaskDetail.nowProgress and self.selectTaskDetail.nowProgress.state == 2 then
            FGUI:Controller_setSelectedIndex(self.isFinishTaskContrl,1)
        end
    else
        FGUI:GRichTextField_setText(self._ui.taskName,"")
        -- FGUI:GRichTextField_setText(self._ui.desc,"")
        FGUI:GRichTextField_setText(self.tipinfoScro['n3'], "")
        FGUI:GList_setNumItems(self._ui.rewardList, 0)
    end
end

-- 显示序列任务所有文本
function TaskPanel:renderTaskDesc(taskid)
    
    FGUI:GRichTextField_setText(self._ui.desc,taskDesc)
end


function TaskPanel:renderWardList()
    local list = self.selectTaskDetail.task_drop or {}
    if self.selectTaskDetail.task_reward then
        list = self.selectTaskDetail.task_reward
    end
    local job = SL:GetValue("JOB")                             -- 职业  
    local sex = SL:GetValue("SEX")+1                         -- 性别 
    local playzy = SL:GetValue("GOODEVILID")     -- 阵营 
    self.rewardData = {}
    for _,item in ipairs(list or {}) do
        local needjob,idx,num,needsex,needzy = item[1],item[2],item[3],item[4] or 0,item[5] or 0
       if (needjob == job or needjob == 9) and (needsex == sex or needsex == 0) and (needzy == playzy or needzy == 0) then  --  9任意职业0任意性别
            local obj = {
                ["itemID"] = idx,
                ["num"] = num,
            }
            table.insert(self.rewardData,obj) 
        end
    end
    FGUI:GList_itemRenderer(self._ui.rewardList, handler(self, self.RenderRewardList))
    FGUI:GList_setNumItems(self._ui.rewardList, #self.rewardData)
end

function TaskPanel:RenderRewardList(idx,item)
    local data = self.rewardData[idx + 1]
    if data then
        local itemData = SL:GetValue("ITEM_DATA", data.itemID)
        local extData = {}
        extData.hideTip = false                                    -- 是否隐藏默认的Tip
        extData.itemTipData = itemData                             -- table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false                              -- 单击事件回调
        extData.doubleClickCallback = false                           -- 双击事件回调
        extData.bgVisible = true                                   -- 背景隐藏
        extData.OverLap = data.num
        local itemobj = ItemUtil:ItemShow_Create(itemData, item, extData)
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

function TaskPanel:GoToDoTask()
    MainMissionData:SetTaskID(self.selectTaskDetail.idx)  --设置当前点击任务ID
    taskDeliverData:SetTaskID(self.selectTaskDetail.idx)
    local task_turntype = self.selectTaskDetail.task_turntype or 1
    local task_turn_param = self.selectTaskDetail.task_turn_param or 1
    if task_turn_param == 10 then
        FGUI:Open("Reward", "rewardMain",1,nil,{destroyTime = 1})
    elseif task_turntype == 1 or taskflag then   --寻路到指定地点
        ssrMessage:sendmsgEx("Task", "xunlu",{self.selectTaskDetail.idx})
    elseif task_turntype == 2 then   --打开指定界面
        if task_turn_param == 1 then  --打开武功功界面
            FGUI:Open("Skill", "SkillFramePanel", {page = 1})
        elseif task_turn_param == 2 then  --打开气功界面
            FGUI:Open("Skill", "SkillFramePanel", {page = 2})
        elseif task_turn_param == 3 then  --打开转职界面
            FGUI:Open("Transfer","TransferPanel")
        elseif task_turn_param == 4 then  --打开阵营界面
            FGUI:Open("A_CommonDialog","campPanl")
        elseif task_turn_param == 5 then  --打开强化界面
            FGUI:Open("A_EquipDuanZao", "EquipDuanZao",2,nil,{destroyTime = 1})
        elseif task_turn_param == 6 then  --打开好友界面
            FGUI:Open("Friend", "FriendPanel", FGUIDefine.FriendPage.Recent)
        elseif task_turn_param == 7 then  --打开门派界面
            FGUI:Open("Guild", "GuildJoinList")
        elseif task_turn_param == 8 then  --打开灵兽界面
            FGUI:Open("Mount", "mountMain")
        elseif task_turn_param == 9 then  --打开组队界面
            FGUI:Open("Team", "TeamPanel", 1)
        end
    elseif task_turntype == 3 and not taskflag then   --引导
        -- 引导逻辑
        local GuideID = Task_cfg[self.selectTaskDetail.idx]['task_guideID'] or 0
        local GuideType = Task_cfg[self.selectTaskDetail.idx]['task_guide_type'] or 0
        -- 0直接引导类型  1寻路结束引导
        if GuideID > 0 and GuideType == 0 then
            GuideMain:OpenGuide(GuideID)
        elseif GuideID > 0 and GuideType == 1 then
            MainMissionData:SetGuideID(GuideID)
            ssrMessage:sendmsgEx("Task", "xunlu",{self.selectTaskDetail.idx})
        end
    end
end

return TaskPanel
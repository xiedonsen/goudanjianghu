local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local loopTask = class("loopTask", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local NpcList = require("game_config/NpcList")
local Task_cfg = require("game_config/cfgcsv/Task")
local Language_cfg = require("game_config/cfgcsv/Language")
local taskDeliverData = require("FGUILayout/A_TaskDeliver/taskDeliverData")
function loopTask:Create()
	self._ui = FGUI:ui_delegate(self.component)
    self.fjgxhdlist = {}  --分解恭喜获得弹窗
    local myJob = SL:GetValue("JOB")
    local takId = taskDeliverData:GetTaskID() or 60000
    local tab = Task_cfg[takId]['task_drop'] or {}
    local index = 0
    for k,v in pairs(tab) do
        if myJob == v[1] or v[1] == 9 then
            index = index+1
            self.fjgxhdlist[index] = v
        end
    end

    FGUI:GList_itemRenderer(self._ui.itemlist,handler(self,self.ListShowReward))
    self:Updata()
    FGUI:setOnClickEvent(self._ui.jsdh, function()  --结束对话
        FGUI:Close("NpcDialog", "loopTask")
    end)
    FGUI:setOnClickEvent(self._ui.lqph, function()  --领取跑环
        FGUI:Close("NpcDialog", "loopTask")
        ssrMessage:sendmsgEx("Task", "updateLoopTask",{takId})
    end)
end
function loopTask:Updata()
    local takId = taskDeliverData:GetTaskID() or 60000
    local npcid = Task_cfg[takId]['task_finnpc']
    
    FGUI:GTextField_setText(self._ui['npcname'], NpcList[npcid]['Name'])
    FGUI:GRichTextField_setText(self._ui['title'], Language_cfg[Task_cfg[takId]['task_name']]['Dec'])
    local context = Language_cfg[Task_cfg[takId]['task_findial']]['Dec'] or ""
    if context == "" then
        context = Task_cfg[takId]['task_findial']
    end
    FGUI:GRichTextField_setText(self._ui['content'], context)

    if self._taskModel then
		self:UIModel_Unbind(self._ui.graph_task_npc)
    end
    self._taskModel = self:UIModel_Bind(self._ui.graph_task_npc)
    self._modelIndex = FGUI:UIModel_addLegoModel(self._taskModel, NpcList[npcid]['Appr'], nil, nil,Vector3.one * 1.4)

    FGUI:GList_setNumItems(self._ui.itemlist, #self.fjgxhdlist)
    -- FGUI:GList_refreshVirtualList(self._ui.itemlist)--刷新虚拟列表
end

function loopTask:ListShowReward(idx,item)   --基础材料
    local itemRoot = FGUI:GetChild(item,"itemRoot")
    local itemData = {}
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    if self.fjgxhdlist[idx+1] then
        local itemData = SL:GetValue("ITEM_DATA", self.fjgxhdlist[idx+1][2])
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        extData.OverLap = self.fjgxhdlist[idx+1][3]
        ItemUtil:ItemShow_Create(itemData,itemRoot,extData) 
    end
end
return loopTask
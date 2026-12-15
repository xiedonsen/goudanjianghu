--[[
    任务交付面板UI层
    主要功能：UI渲染、事件处理、界面交互
--]]

local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local SelectCamp = class("SelectCamp", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local taskDeliverData = require("FGUILayout/A_TaskDeliver/taskDeliverData")
local Language_cfg = require("game_config/cfgcsv/Language")
-- 创建UI及事件绑定
function SelectCamp:Create()
    SL:SetValue("BATTLE_AFK_END")  -- 结束挂机
    self._ui = FGUI:ui_delegate(self.component)
    -- FGUI:SetCloseUIWhenClickOutside(self)
    -- 关闭按钮
    FGUI:setOnClickEvent(self._ui.lqbtn, function()
        FGUI:Close("Transfer", "SelectCamp")
    end)
    -- 正派按钮
    FGUI:setOnClickEvent(self._ui.selectZ, function()
        local data = {
            param1 = 12,
            param2 = "转职后将无法修改，是否确认转职正派？"
        }
        self:IsTransfer(data)
    end)
    -- 邪派按钮
    FGUI:setOnClickEvent(self._ui.selectX, function()
        local data = {
            param1 = 13,
            param2 = "转职后将无法修改，是否确认转职邪派？"
        }
        self:IsTransfer(data)
    end)


    self:Updata()
    -- local taskID = taskDeliverData:GetTaskID()
    -- if taskID then
    --     ssrMessage:sendmsgEx("Task", "onNpc", {taskID})
    -- end
end

-- 界面销毁时取消订阅
function SelectCamp:Destroy()

end

function SelectCamp:IsTransfer(data)
    local callBack = function(tag)
        if tag == 1 then        --- 确定
            SL:SendNetMsg(9999, tonumber(data.param1), nil, nil, nil)
            FGUI:Close("Transfer", "SelectCamp")
        end
    end
    local tcdata = {}
    tcdata.title = "提示"
    tcdata.str = data.param2
    tcdata.btnDesc = { "确定" , "取消" }
    tcdata.callback = callBack
    SL:OpenCommonDialog(tcdata)
end

-- 更新NPC、标题、内容、奖励等
function SelectCamp:Updata()
    local taskID = taskDeliverData:GetTaskID()

    if not taskID then return end
    
    local npcInfo = taskDeliverData:GetNpcInfo()
    if npcInfo then
        FGUI:GTextField_setText(self._ui['npcname'], npcInfo['Name'])
    end
    
    FGUI:GRichTextField_setText(self._ui['title'], taskDeliverData:GetTaskTitle())
    local desc = Language_cfg["JoinZhenYingTask_Desc"]['Dec'] or ""
    FGUI:GRichTextField_setText(self._ui['content'], desc)

    -- NPC模型展示
    if self._taskModel then
        self:UIModel_Unbind(self._ui.graph_task_npc)
    end
    if npcInfo then
        self._taskModel = self:UIModel_Bind(self._ui.graph_task_npc)
        self._modelIndex = FGUI:UIModel_addLegoModel(self._taskModel, npcInfo['Appr'], nil, nil, Vector3.one * 1.4)
    end
end




return SelectCamp

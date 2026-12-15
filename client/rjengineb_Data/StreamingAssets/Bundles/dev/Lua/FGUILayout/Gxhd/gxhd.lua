local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local gxhd = class("gxhd", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local Task_cfg = require("game_config/cfgcsv/Task")
function gxhd:Create()
    self._ui = FGUI:ui_delegate(self.component) 
    FGUI:SetCloseUIWhenClickOutside(self)
end
function gxhd:initData(data)
    if type(data) == "table" then
        FGUI:Open("Gxhd", "gxhd",{data = data,type="itemIds"})
    else
        FGUI:Open("Gxhd", "gxhd",{data = data,type="task"})
    end
end
function gxhd:Enter(data)
    local itemObj = {}
    if data.type == 'task' then
        local myJob = SL:GetValue("JOB")
        local tab = Task_cfg[data.data]['task_drop'] or {}
        for k,v in pairs(tab) do
            if myJob == v[1] or v[1] == 9 then
                table.insert(itemObj,v)
            end
        end
    else
       itemObj = data.data
    end
    FGUI:GList_itemRenderer(self._ui.list, function (idx,item)
                local itemRoot = FGUI:GetChild(item,"itemRoot")
                local jia = FGUI:GetChild(item,"n4")
                FGUI:setVisible(jia,false)
                local itemData = {}
                if FGUI:GetChildCount(itemRoot) > 0 then
                    FGUI:RemoveChildAt(itemRoot, 0, true)
                end
            if itemObj[idx+1] then
                local itemData = SL:GetValue("ITEM_DATA", itemObj[idx+1][2])
                local extData = {}
                extData.hideTip = false --是否隐藏默认的Tip
                extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
                extData.clickCallback = false --单击事件回调
                extData.doubleClickCallback = false --双击事件回调
                extData.bgVisible = false --背景隐藏
                extData.OverLap = itemObj[idx+1][3]
                ItemUtil:ItemShow_Create(itemData,itemRoot,extData) 
            end
        end
    )
    FGUI:GList_setNumItems(self._ui.list, #itemObj)
    self:daojishi()
    FGUI:setOnClickEvent(self.component,function()
        FGUI:Close("Gxhd", "gxhd")
    end)
end
--倒计时
function gxhd:daojishi()
    if self.dsqid then
        SL:UnSchedule(self.dsqid)
    end
    self.time = 5
    FGUI:GTextField_setText(self._ui.daojishi, self.time.."秒后自动关闭")
    FGUI:GTextField_setAlign(self._ui.daojishi, 1)
    local function realivedjs()
        self.time = self.time-1
        FGUI:GTextField_setText(self._ui.daojishi, string.format("%s秒后自动关闭", ""..self.time))
        FGUI:GTextField_setAlign(self._ui.daojishi, 1)
        if self.time <= 0 then
            SL:UnSchedule(self.dsqid)
            self.dsqid = false
            FGUI:Close("Gxhd", "gxhd")
        end
    end
    self.dsqid = SL:Schedule(realivedjs,1)
end

return gxhd
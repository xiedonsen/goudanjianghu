local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local XSCommonDialog = class("XSCommonDialog", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local righttoppanlData = SL:RequireFile("FGUILayout/A_Right/righttoppanlData")
function XSCommonDialog:Create()
	self._ui = FGUI:ui_delegate(self.component)
    
    -- FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.btn_cancel, function()     -- 关闭按钮
        FGUI:Close("A_CommonDialog", "XSCommonDialog")
    end)
    FGUI:setOnClickEvent(self._ui.n19, function()     -- 关闭按钮
        FGUI:Close("A_CommonDialog", "XSCommonDialog")
    end)

    -- 判断是否选择了复选框
    self.checkBoxIsSelected = FGUI:getController(self._ui.ischeck, "isSelected")
    FGUI:setOnClickEvent(self._ui.ischeck, function()     -- 关闭按钮
        FGUI:Controller_setSelectedIndex(self.checkBoxIsSelected,self.checkBoxIsSelected.selectedIndex == 1 and 0 or 1)
        if self.checkBoxIsSelected.selectedIndex == 1 and self.eventName == "tuling" then
            righttoppanlData:Get():GetState()._UseTuLIngTip = false
        end
    end)

    -- 道具展示列表渲染
    FGUI:GList_itemRenderer(self._ui.showItemList, handler(self, self.ListItemShow))
    FGUI:GList_setVirtual(self._ui.showItemList)
    
end
function XSCommonDialog:Enter(data)                      -- 界面打开时调用
    self.param1 = data.param1 or ""
    self.param2 = data.param2 or ""
    self.time = data.time or -1
    self.title = data.title or "提示"
    self.font = data.font or ""
    self.check = data.check and true or false
    self.eventName = data.eventName or ""
    self.ItemList = data.ItemList or {}
    self.datas = data.datas or {}
    FGUI:GList_setNumItems(self._ui.showItemList, #self.ItemList or 0)
    FGUI:GList_refreshVirtualList(self._ui.showItemList)--刷新虚拟列表
end
function XSCommonDialog:Refresh(data)                    -- 界面刷新时调用
    self.param1 = data.param1 or ""
    self.param2 = data.param2 or ""
    self.time = data.time or -1
    self.title = data.title or "提示"
    self.font = data.font or ""
    self.ItemList = data.ItemList or {}
    self:Updatecount()
end

-- 道具展示列表渲染
function XSCommonDialog:ListItemShow(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    local reward = self.ItemList[idx + 1]
    if reward then
        local itemData = SL:GetValue("ITEM_DATA", reward[1])
        local extData = {
            hideTip = false,
            itemTipData = itemData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = true,
            OverLap = reward[2]
        }
        ItemUtil:ItemShow_Create(itemData, itemRoot, extData)
    end
end
function XSCommonDialog:Updatecount()
    FGUI:GTextField_setText(self._ui.text_tips, self.title)
    FGUI:GTextField_setText(self._ui.text, self.font)
    FGUI:setOnClickEvent(self._ui.btn_ok, function()     -- 关闭按钮
        if self.param1 ~= "" and self.param2 ~= "" then
            ssrMessage:sendmsgEx(self.param1, self.param2,self.datas)
        end
        FGUI:Close("A_CommonDialog", "XSCommonDialog")
    end)
    if self.time > 0 then
        local function TimeOut()                                   -- 更新副本倒计时显示     
            if self.time > 0 then
                self.time = self.time - 1
                FGUI:GButton_setTitle(self._ui.btn_ok, "同意("..self.time.."s)")
            else
                FGUI:Close("A_CommonDialog", "XSCommonDialog")
            end
        end
        SL:schedule(self._ui.bg, TimeOut, 1)             -- 添加节点定时器
        FGUI:GButton_setTitle(self._ui.btn_ok, "同意("..self.time.."s)")
    else
        FGUI:GButton_setTitle(self._ui.btn_ok, "同意")
    end
    FGUI:setVisible(self._ui.ischeck, self.check)
    FGUI:setVisible(self._ui.tips, self.check)
    
end

function XSCommonDialog:Open(data)
    FGUI:Open("A_CommonDialog", "XSCommonDialog",data,FGUI_LAYER.NORMAL,{destroyTime = 1})
end


return XSCommonDialog
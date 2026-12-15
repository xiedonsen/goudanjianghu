local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local AutoUseBox = class("AutoUseBox")


function AutoUseBox:Create(root, index)
	self._ui = FGUI:ui_delegate(self.component)
    self.root = root
    self.index = index
  
    FGUI:setOnClickEvent(self._ui.Button_add, handler(self, self.OnSelectItem))
    FGUI:setOnTouchEvent(self._ui.Button_add, handler(self, self.OnTouchBegin), nil, handler(self, self.OnTouchEnd))
    FGUI:setOnClickEvent(self._ui.Button_icon, handler(self, self.OnClickItem))
    FGUI:setOnTouchEvent(self._ui.Button_icon, handler(self, self.OnTouchBegin), nil, handler(self, self.OnTouchEnd))

    self.itemId = nil
    self.countStr = nil
    self.countColorStr = nil
    self.cdEndTime = nil
end

function AutoUseBox:Enter()
end

function AutoUseBox:Exit()

    if self.touchTimer then
        SL:UnSchedule(self.touchTimer)
        self.touchTimer = nil
    end
end

function AutoUseBox:Destroy()
    self._ui = nil
end


--------------------------------------------------------------------------------

function AutoUseBox:SetItem(itemId, force)
    if itemId == self.itemId and not force then return end
    self.itemId = itemId
    if itemId then
        self:RegisterEvent()
    else
        self:RemoveEvent()
    end

    if itemId then
        FGUI:setVisible(self._ui.Group_item, true)
        FGUI:setVisible(self._ui.Button_add, false)

        local iconPath = ItemUtil:GetIconResPathByItemID(itemId)
        FGUI:GButton_setIcon(self._ui.Button_icon, iconPath)
        local count = self:GetItemCount(itemId)
        self:UpdateCount(count)
    else
        FGUI:setVisible(self._ui.Group_item, false)
        FGUI:setVisible(self._ui.Button_add, true)
    end
    self:UpdateItemCD()
end

function AutoUseBox:OnSelectItem(eventData)
    if not self.root then return end
    self.root:ShowSelect(self.index)
end

function AutoUseBox:OnClickItem(eventData)
    if not self.root then return end
    self.root:ShowSelect(self.index)
end

function AutoUseBox:OnTouchBegin(eventData)
    if self.touchTimer then
        SL:UnSchedule(self.touchTimer)
        self.touchTimer = nil
    end
    self.touchTimer = SL:ScheduleOnce(function()
        self.touchTimer = nil
        self.root:ShowSelect(self.index)
    end, 0.5)
end

function AutoUseBox:OnTouchEnd(eventData)
    if self.touchTimer then
        SL:UnSchedule(self.touchTimer)
        self.touchTimer = nil
    end
end

function AutoUseBox:GetItemCount(index)
    local itemData = SL:GetValue("ITEM_DATA", index)
    if not itemData then return 0 end
    local count = 0
    local bagData = SL:GetValue("BAG_DATA")
    if itemData.StdMode == 103 then
        for k, data in pairs(bagData) do
            if data.Index == index then
                count = count + (data.Dura or 0)
            end
        end
    else
        for k, data in pairs(bagData) do
            if data.Index == index then
                count = count + (data.OverLap or 1)
            end
        end
    end
    
    return count
end

function AutoUseBox:UpdateItemCD()
    local index = self.itemId
    local progress = self._ui.Progress_mask
    if not index then
        self.cdEndTime = nil
        FGUI:setVisible(progress, false)
        FGUI:stopAllActions(progress)
        return
    end
    local endTime = SL:GetValue("ITEM_CD_ENDTIME", index)
    if not endTime then
        FGUI:setVisible(progress, false)
        FGUI:stopAllActions(progress)
        return
    end
    if self.cdEndTime == endTime then return end
    self.cdEndTime = endTime
    local startTime = SL:GetValue("ITEM_CD_USETIME", index)

    FGUI:stopAllActions(progress)
    local curTime = SL:GetValue("SERVER_TIME")
    if endTime <= curTime then
        FGUI:setVisible(progress, false)
        return
    end
    FGUI:GProgressBar_setValue(progress, 100 * (1 - (curTime - startTime)/(endTime - startTime)))
    FGUI:runAction(progress, FGUI:ActionSequence(
        FGUI:ActionShow(),
        FGUI:ActionProgressTo(endTime - curTime, 0),
        FGUI:ActionHide()
    ))
end

function AutoUseBox:UpdateCount(count)
    if not self.itemId then return end
    count = count or self:GetItemCount(self.itemId)
    local colorStr = count <= 0 and "#FF0000" or "#FFFFFF"
    if self.countColorStr ~= colorStr then
        self.countColorStr = colorStr
        FGUI:GTextField_setColor(self._ui.Text_count, colorStr)
    end
    local countStr = SL:GetSimpleNumber(count, 2)
    if self.countStr ~= countStr then 
        self.countStr = countStr
        FGUI:GTextField_setText(self._ui.Text_count, countStr)
    end
end

-- --------------------------------------------------------------------------------

function AutoUseBox:OnItemAdd(data)
    if not data then return end
    if data.Index ~= self.itemId then return end
    self:UpdateCount()
end

function AutoUseBox:OnItemDel(data)
    if not data then return end
    if data.Index ~= self.itemId then return end
    self:UpdateCount()
end

function AutoUseBox:OnItemUpdate(data)
    if not data then return end
    if data.Index ~= self.itemId then return end
    self:UpdateCount()
end

function AutoUseBox:OnItemCD()
    self:UpdateItemCD()
end


-----------------------------------注册事件--------------------------------------
function AutoUseBox:RegisterEvent()
    if self.initRegisterEvent then return end
    self.initRegisterEvent = true
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_ADD, "AutoUseBox" .. self.index, handler(self, self.OnItemAdd))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "AutoUseBox" .. self.index, handler(self, self.OnItemDel))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_UPDATE, "AutoUseBox" .. self.index, handler(self, self.OnItemUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_CD, "AutoUseBox" .. self.index, handler(self, self.OnItemCD))
end

function AutoUseBox:RemoveEvent()
    if not self.initRegisterEvent then return end
    self.initRegisterEvent = false
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_ADD, "AutoUseBox" .. self.index)
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "AutoUseBox" .. self.index)
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_UPDATE, "AutoUseBox" .. self.index)
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_CD, "AutoUseBox" .. self.index)
end


return AutoUseBox
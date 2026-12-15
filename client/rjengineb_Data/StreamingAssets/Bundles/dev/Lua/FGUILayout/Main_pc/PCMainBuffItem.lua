local PCMainBuffItem = class("PCMainBuffItem")


function PCMainBuffItem:Create(root)
    self._root = root
    self._ui = FGUI:ui_delegate(self.component)

    FGUI:setOnRollOverEvent(self.component, handler(self, self.OnFocusIn))
    FGUI:setOnRollOutEvent(self.component, handler(self, self.OnFocusOut))
end

function PCMainBuffItem:Refresh(buffData)
    if not buffData then return end
    self._data = buffData

    self:InitView()
end


function PCMainBuffItem:Destroy()
    self._root = nil
    self._ui = nil
end

----------------------------------------------------------------------------

function PCMainBuffItem:InitView()
    local iconPath = SL:GetValue("BUFF_ICON_PATH_BY_ID", self._data.id)
    FGUI:GLoader_setUrl(self._ui.icon, iconPath, nil, true)
end

function PCMainBuffItem:OnFocusIn(eventData)
    if not self._data then return end
    self._root:ShowBuffTip(self._data, eventData)
end

function PCMainBuffItem:OnFocusOut(eventData)
    if not self._data then return end
    self._root:HideBuffTip()
end


return PCMainBuffItem
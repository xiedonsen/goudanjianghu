local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local TransferSucFX = class("TransferSucFX", BaseFGUILayout)

function TransferSucFX:Create()
	self._ui = FGUI:ui_delegate(self.component)
    
    FGUI:SetCloseUIWhenClickOutside(self)
    SL:scheduleEx(self.component, function()
        FGUI:Close("Transfer", "TransferSucFX")
    end, 1, 1)

end

function TransferSucFX:Enter(data)
	self:UpdateRoleModel()                      -- 更新中间模型数据
end

function TransferSucFX:UpdateRoleModel()                      -- 更新中间模型数据
    if self._transferModel then
        FGUI:UIModel_clear(self._transferModel)
    end
    self._transferModel = FGUI:UIModel_addFx(self._ui.graph_transfer, 500107, false, nil, nil, {x = 1, y = 1, z = 1})
end

return TransferSucFX
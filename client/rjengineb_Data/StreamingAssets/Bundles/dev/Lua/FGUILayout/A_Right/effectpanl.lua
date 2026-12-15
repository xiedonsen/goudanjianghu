local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local effectpanl = class("effectpanl", BaseFGUILayout)

function effectpanl:Create()
	self._ui = FGUI:ui_delegate(self.component)
    
    FGUI:SetCloseUIWhenClickOutside(self)
    SL:scheduleEx(self.component, function()
        FGUI:Close("A_Right", "effectpanl")
    end, 1, 1)

end

function effectpanl:Enter(data)
    local effectid = data.effectid or 1001008
    local scale = data.scale or 0.005
	self:UpdateRoleModel(effectid, scale)                      -- 更新中间模型数据
end

function effectpanl:UpdateRoleModel(effectid, scale)                      -- 更新中间模型数据
    if self._effect then
        FGUI:UIModel_clear(self._ui.graph_effect)
    end
    self._effect = FGUI:UIModel_addFx(self._ui.graph_effect, effectid, false, nil, nil, {x = scale, y = scale, z = scale})
end

return effectpanl
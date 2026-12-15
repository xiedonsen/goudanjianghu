local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local ModeSetting = class("ModeSetting", BaseFGUILayout)

function ModeSetting:Create()
	self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.Button_close, handler(self, self.Close))
    FGUI:setOnClickEvent(self._ui.Button_ok, handler(self, self.OnSure))
    FGUI:GList_itemRenderer(self._ui.List_mode, handler(self, self.OnListModeRender))
    FGUI:GList_setOnClickItemEvent(self._ui.List_mode, handler(self, self.OnListModeClick))
    FGUI:GButton_setOnChangedCallback(self._ui.Monster_Priority, handler(self, self.OnClickMonsterPriority))
    FGUI:GButton_setOnChangedCallback(self._ui.Player_Priority, handler(self, self.OnClickPlayerPriority))
    FGUI:GButton_setOnChangedCallback(self._ui.Only_Player, handler(self, self.OnClickOnlyPlayer))
    FGUI:GButton_setOnChangedCallback(self._ui.Only_Monster, handler(self, self.OnClickOnlyMonster))
    self._modes = {}

    self:InitModeDatas()
    FGUI:GList_setNumItems(self._ui.List_mode, #self._modes)

    self._findTargetMode = SL:GetValue("SETTING_FIND_TARGET_MODE")
    self:SelectMode()
end

function ModeSetting:SelectMode()
    FGUI:GButton_setSelected(self._ui.Monster_Priority, self._findTargetMode == SLDefine.FIND_TARGET_MODE.PRIORITY_MONSTER)
    FGUI:GButton_setSelected(self._ui.Player_Priority, self._findTargetMode == SLDefine.FIND_TARGET_MODE.PRIORITY_PLAYER)
    FGUI:GButton_setSelected(self._ui.Only_Player, self._findTargetMode == SLDefine.FIND_TARGET_MODE.ONLY_PLAYER)
    FGUI:GButton_setSelected(self._ui.Only_Monster, self._findTargetMode == SLDefine.FIND_TARGET_MODE.ONLY_MONSTER)
end

function ModeSetting:OnClickMonsterPriority()
    self._findTargetMode = SLDefine.FIND_TARGET_MODE.PRIORITY_MONSTER
    self:SelectMode()
end

function ModeSetting:OnClickPlayerPriority()
    if self:IsSelectedPKModePeace() then
        SL:ShowSystemTips(SL:GetValue("I18N_STRING",20000301))
        FGUI:GButton_setSelected(self._ui.Player_Priority, false)
        return
    end
    self._findTargetMode = SLDefine.FIND_TARGET_MODE.PRIORITY_PLAYER
    self:SelectMode()
end

function ModeSetting:OnClickOnlyPlayer()
    if self:IsSelectedPKModePeace() then
        SL:ShowSystemTips(SL:GetValue("I18N_STRING",20000301))
        FGUI:GButton_setSelected(self._ui.Only_Player, false)
        return
    end
    self._findTargetMode = SLDefine.FIND_TARGET_MODE.ONLY_PLAYER
    self:SelectMode()
end

function ModeSetting:OnClickOnlyMonster()
    self._findTargetMode = SLDefine.FIND_TARGET_MODE.ONLY_MONSTER
    self:SelectMode()
end

function ModeSetting:Enter()
    self:InitView()
end

function ModeSetting:Exit()

end

function ModeSetting:Destroy()
    self._ui = nil	
end


--------------------------------------------------------

function ModeSetting:InitModeDatas()
    table.clear(self._modes)
    local config = SL:GetValue("SERVER_PKMODE_LIST") or SL:GetValue("PKMODE_CONFIG")
    if not config then return end
    
    for k, v in pairs(config) do
        table.insert(self._modes, v)
    end
    if #self._modes > 2 then
        table.sort(self._modes, function(a,b)
            if not a.Order or not b.Order then
                return false
            end
            return a.Order < b.Order
        end)
    end
end

function ModeSetting:InitView()
    local mode = SL:GetValue("PKMODE")
    for k, v in pairs(self._modes) do
        if v and v.ID == mode then
            FGUI:GList_setSelectedIndex(self._ui.List_mode, k - 1)
            break
        end
    end
end


function ModeSetting:OnListModeRender(index, item)
    local idx = index + 1
    local data = self._modes[idx]
    if not idx then return end
    local Loader_icon = FGUI:GetChild(item, "Loader_icon")
    local Text_desc = FGUI:GetChild(item, "Text_desc")
    FGUI:GLoader_setUrl(Loader_icon, "ui://Main/main_player_mode" .. data.ID)
    FGUI:GTextField_setText(Text_desc, data.Desc)
end

function ModeSetting:OnSure()
    local index = FGUI:GList_getSelectedIndex(self._ui.List_mode)
    local idx = index + 1
    local mode = self._modes[idx]
    if mode and mode.ID ~= SL:GetValue("PKMODE") then
        SL:RequestChangePKMode(mode.ID)
    end
    SL:SetValue("SETTING_FIND_TARGET_MODE", self._findTargetMode)

    self:Close()
end

-- PK模式列表点击回调
function ModeSetting:OnListModeClick()
    local index = FGUI:GList_getSelectedIndex(self._ui.List_mode)
    local idx = index + 1
    local data = self._modes[idx]
    if data and data.ID == SLDefine.PKMODE.PEACE then
        -- 切换到和平模式时强制改为怪物优先
        self._findTargetMode = SLDefine.FIND_TARGET_MODE.PRIORITY_MONSTER
        self:SelectMode()
    elseif data and data.ID == SLDefine.PKMODE.ALL then
         -- 切换到全体模式时默认选择仅怪物
        self._findTargetMode = SLDefine.FIND_TARGET_MODE.ONLY_MONSTER
        self:SelectMode()
    end
end

-- 获取列表当前选中的PK模式是否为和平模式
function ModeSetting:IsSelectedPKModePeace()
    local index = FGUI:GList_getSelectedIndex(self._ui.List_mode)
    local idx = index + 1
    local data = self._modes[idx]
    return data and data.ID == SLDefine.PKMODE.PEACE
end

return ModeSetting
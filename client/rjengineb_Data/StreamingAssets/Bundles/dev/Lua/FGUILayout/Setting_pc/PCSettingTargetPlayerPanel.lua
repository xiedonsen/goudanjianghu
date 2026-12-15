local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCSettingTargetPlayerPanel = class("PCSettingTargetPlayerPanel", BaseFGUILayout)

function PCSettingTargetPlayerPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)
end

function PCSettingTargetPlayerPanel:OnClose()
    self.super.Close(self)
end

function PCSettingTargetPlayerPanel:Refresh(initData)
    self._settingKey = initData or "SETTING_AUTO_FIGHT_SORT_PLAYERS"
    self._nearPlayerNameList = {}
    local nearPlayer = SL:GetValue("FIND_IN_VIEW_PLAYER_LIST")
    for i,uid in ipairs(nearPlayer) do
        table.insert(self._nearPlayerNameList, SL:GetValue("ACTOR_NAME", uid))
    end

    FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.OnClose))
    FGUI:GList_itemRenderer(self._ui.target_player_list, handler(self, self.OnTargetPlayerItemRenderer))
    FGUI:GList_setNumItems(self._ui.target_player_list, #self._nearPlayerNameList)

    FGUI:setOnClickEvent(self._ui.btn_add,handler(self, self.OnClickAddPlayerNameBtn))
end

function PCSettingTargetPlayerPanel:OnTargetPlayerItemRenderer(idx, item)
    FGUI:GLabel_setTitle(item, self._nearPlayerNameList[idx+1])
    local btn_add = FGUI:GetChild(item, "btn_add")
    if btn_add then
        FGUI:SetIntData(btn_add, idx)
        FGUI:setOnClickEvent(btn_add, handler(self, self.OnClickAdd2LocalBtn))
    end
end

function PCSettingTargetPlayerPanel:OnClickAdd2LocalBtn(context)
    local idx = FGUI:GetIntData(context.sender)
    if not idx then return end

    local add_name = self._nearPlayerNameList[idx + 1]
    local localNames = SL:GetValue(self._settingKey)
    for i,name in ipairs(localNames) do
        if name == add_name then
            return
        end
    end

    table.insert(localNames, add_name)
    SL:SetValue(self._settingKey, localNames)
end

function PCSettingTargetPlayerPanel:OnClickAddPlayerNameBtn(context)
    local input_name = FGUI:GTextInput_getText(self._ui.input_player_name)
    if input_name == nil or input_name == "" or input_name:match("^%s+$") then
        return
    end
    for i,name in ipairs(self._nearPlayerNameList) do
        if input_name == name then
            return
        end
    end

    table.insert(self._nearPlayerNameList, input_name)
    local len = #self._nearPlayerNameList
    FGUI:GList_setNumItems(self._ui.target_player_list, 0)
    FGUI:GList_setNumItems(self._ui.target_player_list, len)
    if len > 0 then
        FGUI:GList_ScrollToView(self._ui.target_player_list, len - 1)
    end
    FGUI:GTextInput_setText(self._ui.input_player_name, '')
end

return PCSettingTargetPlayerPanel
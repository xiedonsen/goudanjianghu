local PCSettingPageBase = requireFGUILayout("Setting_pc/PCSettingPageBase")
local PCSettingAutoFightPanel = class("PCSettingAutoFightPanel", PCSettingPageBase)

local JOB_SKILL                     = 1 --职业武功
local HELP_SKILL                    = 2 --通用武功

local OptionsHandlerBase = class("OptionsHandlerBase")
function OptionsHandlerBase:Init(key, item)
    self.key = key
    self.item = item
end
function OptionsHandlerBase:OnValueChanged(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)
end

local TogHandler = class("TogHandler", OptionsHandlerBase)
function TogHandler:Init(key, item)
    self.super.Init(self, key, item)
    local enable = SL:GetValue(key)
    FGUI:GButton_setSelected(item, enable)
    FGUI:GButton_setOnChangedCallback(item, handler(self, self.OnValueChanged))
end
function TogHandler:OnValueChanged(context)
    self.super.OnValueChanged(self, context)
    local enable = FGUI:GButton_getSelected(context.sender)
    SL:SetValue(self.key, enable)
end

local InputTextHandler = class("InputTextHandler", OptionsHandlerBase)
function InputTextHandler:Init(key, item)
    self.super.Init(self, key, item)
    local value = SL:GetValue(key)
    FGUI:GTextInput_setText(item, tostring(value))
    FGUI:GTextInput_setOnChanged(item, handler(self, self.OnValueChanged))
end
function InputTextHandler:OnValueChanged(context)
    self.super.OnValueChanged(self, context)
    local str = FGUI:GTextInput_getText(context.sender)
    local value = 0
    if str and string.len(str) then
        value = tonumber(str)
    end
    SL:SetValue(self.key, value)
end

local ComboBoxHandler = class("ComboBoxHandler", OptionsHandlerBase)
function ComboBoxHandler:Init(key, item)
    self.super.Init(self, key, item)
    local value = SL:GetValue(key)
    FGUI:GComboBox_setSelectedIndex(item, value)
    FGUI:GComboBox_setOnChangeCallback(item, handler(self, self.OnValueChanged))
end
function ComboBoxHandler:OnValueChanged(context)
    self.super.OnValueChanged(self, context)
    local idx = FGUI:GComboBox_getSelectedIndex(context.sender)
    SL:SetValue(self.key, idx)
end

local SwitchHandler = class("SwitchHandler", OptionsHandlerBase)
function SwitchHandler:Init(key, item)
	self.super.Init(self, key, item)
	local enable = SL:GetValue(key)
	self:ResetSwitch(item, enable)
	FGUI:GButton_setOnChangedCallback(item, handler(self, self.OnValueChanged))
end
function SwitchHandler:OnValueChanged(context)
	self.super.OnValueChanged(self, context)
	local enable = FGUI:GButton_getSelected(context.sender)
	SL:SetValue(self.key, enable)
end
function SwitchHandler:ResetSwitch(widget, enable)
	if FGUI:GButton_getSelected(widget) == enable then
		return
	end
	local transition = FGUI:GetTransition(widget, (enable == true) and "open" or "close")
	local time = FGUI:Transition_getTotalDuration(transition)
	FGUI:Transition_play(transition, nil, nil, nil, time)
	FGUI:GButton_setSelected(widget, enable)
end

local infoTb = {
    ["useForEnemyEn"] = {
        key = "SETTING_ENABLE_ENEMIES_NEARBY",
        func = function()
            return TogHandler.new()
        end
    },
    ["useForEnemyDis"] = {
        key = "SETTING_DISTANCE_ENEMIES_NEARBY",
        func = function()
            return InputTextHandler.new()
        end
    },
    ["useForEnemyNum"] = {
        key = "SETTING_NUM_ENEMIES_NEARBY",
        func = function()
            return InputTextHandler.new()
        end
    },
    ["useForRedNameEn"] = {
        key = "SETTING_ENABLE_HOSTILES_NEARBY",
        func = function()
            return TogHandler.new()
        end
    },
    ["useForRedNameDis"] = {
        key = "SETTING_DISTANCE_HOSTILES_NEARBY",
        func = function()
            return InputTextHandler.new()
        end
    },
    ["useForRedNameNum"] = {
        key = "SETTING_NUM_HOSTILES_NEARBY",
        func = function()
            return InputTextHandler.new()
        end
    },
    ["activeAtkDis"] = {
        key = "SETTING_DISTANCE_ACTIVE_ATK_ENEMIES_NEARBY",
        func = function()
            return InputTextHandler.new()
        end
    },
    ["avoidConflictEn"] = {
        key = "SETTING_AVOID_CONFLICT_TARGET",
        func = function()
            return TogHandler.new()
        end
    },
    ["ignoreDropByPlayerEn"] = {
        key = "SETTING_IGNORE_DROP_BY_PLAYER",
        func = function()
            return TogHandler.new()
        end
    },
    ["ignoreSameFactionEn"] = {
        key = "SETTING_IGNORE_SAME_FACTION",
        func = function()
            return TogHandler.new()
        end
    },
    ["ignoreSameCampEn"] = {
        key = "SETTING_IGNORE_SAME_CAMP",
        func = function()
            return TogHandler.new()
        end
    },
    ["ignoreSameTeamEn"] = {
        key = "SETTING_IGNORE_SAME_TEAM",
        func = function()
            return TogHandler.new()
        end
    },
}

local TargetPlayerType = 
{
    PriorityAttackList = 0,
    NoAttackList = 1,
}

function PCSettingAutoFightPanel:Enter()
    PCSettingAutoFightPanel.super.Enter(self)
    self._packageName = "Setting_pc"
    if not self.component then
        release_log_traceback("ERROR PCSettingAutoFightPanel component is nil. packageName:"..self._packageName)
        return
    end
    self._ui = FGUI:ui_delegate(self.component)
    self:InitData()
    self:InitEvent()
    self:RefreshPanel()

    SL:ComponentAttach(SLDefine.SUIComponentTable.SettingPickUp, self._ui.Node_attach)
    SL:RegisterLUAEvent(LUA_EVENT_SETTING_CAHNGE, "PCSettingAutoFightPanel", handler(self, self.OnSettingChange))
end

function PCSettingAutoFightPanel:Exit()
    SL:ComponentDetach(SLDefine.SUIComponentTable.SettingPickUp)

    PCSettingAutoFightPanel.super.Exit(self)
    SL:UnRegisterLUAEvent(LUA_EVENT_SETTING_CAHNGE, "PCSettingAutoFightPanel")
end

function PCSettingAutoFightPanel.Create()
    return PCSettingAutoFightPanel.new()
end

function PCSettingAutoFightPanel:InitData()
    self._enemies_nearby_id = {}
    self._enemies_nearby_name = {}
    self._enemies_nearby_select = SL:GetValue("SETTING_ITEM_ENEMIES_NEARBY")
    self._enemies_nearby_idx = 0
    local idx = 0
    local args = SL:GetValue("SETTING_FUNC_ARGS", SLDefine.SET_FUNC.ITEM_ENEMIES_NEARBY)
    local strAry = string.split(args, '|')
    for i, v in ipairs(strAry) do
        local id = tonumber(v)
        local name = SL:GetValue("ITEM_NAME", id)
        if name and string.len(name) > 0 then
            table.insert(self._enemies_nearby_id, id)
            table.insert(self._enemies_nearby_name, name)
            if id == self._enemies_nearby_select then
                self._enemies_nearby_idx = idx
            end
			idx = idx + 1
        end
    end

    self._hostiles_nearby_id = {}
    self._hostiles_nearby_name = {}
    self._hostiles_nearby_select = SL:GetValue("SETTING_ITEM_HOSTILES_NEARBY")
    self._hostiles_nearby_idx = 0
    local idx = 0
    local args = SL:GetValue("SETTING_FUNC_ARGS", SLDefine.SET_FUNC.ITEM_HOSTILES_NEARBY)
    local strAry = string.split(args, '|')
    for i, v in ipairs(strAry) do
        local id = tonumber(v)
        local name = SL:GetValue("ITEM_NAME", id)
        if name and string.len(name) > 0 then
            table.insert(self._hostiles_nearby_id, id)
            table.insert(self._hostiles_nearby_name, name)
            if id == self._hostiles_nearby_select then
                self._hostiles_nearby_idx = idx
            end
			idx = idx + 1
        end
    end

    self._targetPlayerType = TargetPlayerType.PriorityAttackList
end

function PCSettingAutoFightPanel:InitEvent()
    for name, info in pairs(infoTb) do
        local item = self._ui[name]
        local handler = info.func()
        handler:Init(info.key, item)
    end

    FGUI:GButton_setOnChangedCallback(self._ui.skillEn, handler(self, self.OnClickskillEn))
    FGUI:GButton_setOnChangedCallback(self._ui.normalEn, handler(self, self.OnClickNormalEn))
    FGUI:GButton_setOnChangedCallback(self._ui.skillAndNormalEn, handler(self, self.OnClickSkillAndNormalEn))

    FGUI:GButton_setOnChangedCallback(self._ui.autoFightModForMap, handler(self, self.OnAutoFightModForMapChanged))
    FGUI:GButton_setOnChangedCallback(self._ui.autoFightModForRang, handler(self, self.OnAutoFightModForRangChanged))

    FGUI:GSlider_setOnChanged(self._ui.autoFightSlider, handler(self, self.OnAutoFightSliderChanged))

    local value = SL:GetValue("SETTING_PROCESS_MOD_ON_UNATTACK")
    local item = self._ui.onUnAttackMod
    FGUI:GComboBox_setSelectedIndex(item, value)
    FGUI:GComboBox_setOnChangeCallback(item, handler(self, self.OnProcessModOnUnattackChanged))

    FGUI:addOnClickEvent(self._ui.unAttackCounterSkill, handler(self, self.OnUnAttackCounterSkillClick))

    local enable = SL:GetValue("SETTING_ENABLE_ACTIVE_ATK_ENEMIES_NEARBY")
    local item = self._ui.activeAtkEn
    FGUI:GButton_setSelected(item, enable)
    FGUI:GButton_setOnChangedCallback(item, handler(self, self.OnActiveAtkEnChanged))
    
    FGUI:GList_setSelectedIndex(self._ui.list_ignore_monster_menu, 0)
    FGUI:GList_itemRenderer(self._ui.list_ignore_monster, handler(self, self.OnIgnoreMonsterItemRender))
    FGUI:GList_setOnClickItemEvent(self._ui.list_ignore_monster, handler(self, self.OnIgnoreMonsterItemChanged))
    FGUI:addOnClickEvent(self._ui.btn_clear_ignore_monster, handler(self, self.OnClickClearIgnoreMonster))
    FGUI:addOnClickEvent(self._ui.btn_add_ignore_monster, handler(self, self.OnClickAddIgnoreMonster))
end

function PCSettingAutoFightPanel:RefreshPanel()
    self:RefreshCounterSkill()
    self:RefreshUnAttackCounterSkillVisible()
    self:RefreshCounterAttackModel()
    
    FGUI:GComboBox_setItems(self._ui.useForEnemyValue, self._enemies_nearby_name)
    FGUI:GComboBox_setSelectedIndex(self._ui.useForEnemyValue, self._enemies_nearby_idx)
    FGUI:GComboBox_setOnChangeCallback(self._ui.useForEnemyValue, handler(self, self.OnForEnemySelectChanged))
    FGUI:GComboBox_setItems(self._ui.useForRedNameValue, self._hostiles_nearby_name)
    FGUI:GComboBox_setSelectedIndex(self._ui.useForRedNameValue, self._hostiles_nearby_idx)
    FGUI:GComboBox_setOnChangeCallback(self._ui.useForRedNameValue, handler(self, self.OnForRedNameSelectChanged))

    FGUI:GList_setSelectedIndex(self._ui.target_player_menu,self._targetPlayerType)
    FGUI:GList_setOnClickItemEvent(self._ui.target_player_menu, handler(self, self.OnSelectTargetPlayerType))
    FGUI:GList_itemRenderer(self._ui.target_player_list, handler(self, self.OnTargetPlayerItemRender))
    FGUI:GList_setOnClickItemEvent(self._ui.target_player_list, handler(self, self.OnSelectTargetPlayerItem))

    FGUI:setOnClickEvent(self._ui.btn_clear_ignore_player, handler(self, self.OnClickClearIgnorePlayerBtn))
    FGUI:setOnClickEvent(self._ui.btn_add_ignore_player, handler(self, self.OnClickAddIgnorePlayerBtn))
    FGUI:setOnClickEvent(self._ui.btn_direction_up, handler(self, self.OnClickDirectionUpBtn))
    FGUI:setOnClickEvent(self._ui.btn_direction_down, handler(self, self.OnClickDirectionDownBtn))
    self:RefreshTargetPlayerList()
    
	local aX,aY = SL:GetValue("MAP_PLAYER_POS")
	FGUI:GTextField_setText(self._ui.autoFightPoint, string.format("（%0.0f,%0.0f） %s", aX, aY, SL:GetValue("MAP_NAME")))
	
	local range = SL:GetValue("SETTING_AUTO_FIGHT_RANGE_PERCENT")
	FGUI:GSlider_setValue(self._ui.autoFightSlider, range)
	local distance = SL:GetValue("SETTING_AUTO_FIGHT_RANGE")
	distance = math.floor(distance)
	FGUI:GTextField_setText(self._ui.autoFightDis, tostring(distance))
	
	local model = SL:GetValue("SETTING_AUTO_FIGHT_RANGE_ENABLE")
	FGUI:GButton_setSelected(self._ui.autoFightModForMap, model == 0)
	FGUI:GButton_setSelected(self._ui.autoFightModForRang, model == 1)

    self:RefreshIgnoreMonster()
end

function PCSettingAutoFightPanel:OnProcessModOnUnattackChanged(context)
    local idx = FGUI:GComboBox_getSelectedIndex(context.sender)
    SL:SetValue("SETTING_PROCESS_MOD_ON_UNATTACK", idx)
    self:RefreshUnAttackCounterSkillVisible()
    if idx == 2 then
        FGUI:GButton_setSelected(self._ui.activeAtkEn, 
        SL:GetValue("SETTING_ENABLE_ACTIVE_ATK_ENEMIES_NEARBY"))
    end
end

function PCSettingAutoFightPanel:OnUnAttackCounterSkillClick(context)
    FGUI:Open(self._packageName, "PCSettingSelectUnAttackCounterSkillPanel")
end

function PCSettingAutoFightPanel:RefreshCounterSkill()
    local skillId = SL:GetValue("SETTING_PROCESS_SKILL_ON_UNATTACK")
    if skillId and skillId > 0 then
        local skillName = SL:GetValue("SKILL_UP_SHOWNAME_BY_ID", skillId)
        FGUI:GButton_setTitle(self._ui.unAttackCounterSkill, skillName or "")
    elseif skillId == 0 then
        FGUI:GButton_setTitle(self._ui.unAttackCounterSkill, GET_STRING(80000257))
    elseif skillId == -1 then
        FGUI:GButton_setTitle(self._ui.unAttackCounterSkill, GET_STRING(80000258))
    end
end

function PCSettingAutoFightPanel:RefreshUnAttackCounterSkillVisible()
    local mod = SL:GetValue("SETTING_PROCESS_MOD_ON_UNATTACK")
    local visible = mod == 1
    FGUI:setVisible(self._ui.unAttackCounterSkill, visible)
    FGUI:setVisible(self._ui.unAttackCounterSkillTitle, visible)
end

function PCSettingAutoFightPanel:RefreshCounterAttackModel()
    local model = SL:GetValue("SETTING_LAUNCH_SKILL_MODEL")
    FGUI:GButton_setSelected(self._ui.skillEn, model == 1)
    FGUI:GButton_setSelected(self._ui.normalEn, model == 2)
    FGUI:GButton_setSelected(self._ui.skillAndNormalEn, model == 3)
end

function PCSettingAutoFightPanel:OnClickskillEn(context)
    SL:SetValue("SETTING_LAUNCH_SKILL_MODEL",1)
    self:RefreshCounterAttackModel()
end

function PCSettingAutoFightPanel:OnClickNormalEn(context)
    SL:SetValue("SETTING_LAUNCH_SKILL_MODEL",2)
    self:RefreshCounterAttackModel()
end

function PCSettingAutoFightPanel:OnClickSkillAndNormalEn(context)
    SL:SetValue("SETTING_LAUNCH_SKILL_MODEL",3)
    self:RefreshCounterAttackModel()
end

function PCSettingAutoFightPanel:OnActiveAtkEnChanged(context)
    local enable = FGUI:GButton_getSelected(context.sender)
    SL:SetValue("SETTING_ENABLE_ACTIVE_ATK_ENEMIES_NEARBY", enable)
    if enable then
        FGUI:GComboBox_setSelectedIndex(self._ui.onUnAttackMod, 
        SL:GetValue("SETTING_PROCESS_MOD_ON_UNATTACK"))
    end
end

function PCSettingAutoFightPanel:OnSelectTargetPlayerType(context)
    local idx = FGUI:GList_getSelectedIndex(self._ui.target_player_menu)
    self._targetPlayerType = idx
    self:RefreshTargetPlayerList()
end

function PCSettingAutoFightPanel:RefreshTargetPlayerList()
    self:RefreshDirectionBtnVisible()
    local key = self:GetTargetPlayerKey()
    self._targetPlayerList = SL:GetValue(key)
    self._selectTargetPlayerIdx = nil
    FGUI:GList_setNumItems(self._ui.target_player_list, 0)
    FGUI:GList_setNumItems(self._ui.target_player_list, #self._targetPlayerList)
end

function PCSettingAutoFightPanel:OnTargetPlayerItemRender(idx, item)
    FGUI:SetIntData(item, idx)
    FGUI:GButton_setTitle(item, self._targetPlayerList[idx + 1])
    local btn_delete = FGUI:GetChild(item, "delete")
    if btn_delete then
       FGUI:SetIntData(btn_delete, idx)
       FGUI:setOnClickEvent(btn_delete, handler(self, self.OnClickRemoveTargetPlayerBtn))
    end
end

function PCSettingAutoFightPanel:OnSelectTargetPlayerItem(context)
    self._selectTargetPlayerIdx = FGUI:GetIntData(context.data)
    self:RefreshDirectionBtnVisible()
end

function PCSettingAutoFightPanel:OnClickRemoveTargetPlayerBtn(context)
    FGUI:EventContext_stopPropagation(context)

    local idx = FGUI:GetIntData(context.sender)
    if not idx then return end
    table.remove(self._targetPlayerList, idx + 1)
    SL:SetValue(self:GetTargetPlayerKey(), self._targetPlayerList)
    self:RefreshTargetPlayerList()
end

function PCSettingAutoFightPanel:OnClickClearIgnorePlayerBtn()
    local key = self:GetTargetPlayerKey()
    self._targetPlayerList = {}
    SL:SetValue(key, self._targetPlayerList)
    self:RefreshTargetPlayerList()
end

local MoveDirection = {
    Up = 1,
    Down = 2,
}

function PCSettingAutoFightPanel:OnClickAddIgnorePlayerBtn()
    FGUI:Open(self._packageName, "PCSettingTargetPlayerPanel", self:GetTargetPlayerKey())
end
function PCSettingAutoFightPanel:OnClickDirectionUpBtn()
    self:_MoveTargetPlayerItem(MoveDirection.Up)
end
function PCSettingAutoFightPanel:OnClickDirectionDownBtn()
    self:_MoveTargetPlayerItem(MoveDirection.Down)
end

function PCSettingAutoFightPanel:_MoveTargetPlayerItem(direction)
    if self._targetPlayerType ~= TargetPlayerType.PriorityAttackList then
        return
    end
    if not self._selectTargetPlayerIdx then
        return
    end
    local idx = self._selectTargetPlayerIdx + 1
    local targetIdx = idx + (direction == MoveDirection.Up and -1 or 1)
    if targetIdx < 1 or targetIdx > #self._targetPlayerList then
        return
    end
    local temp = self._targetPlayerList[idx]
    self._targetPlayerList[idx] = self._targetPlayerList[targetIdx]
    self._targetPlayerList[targetIdx] = temp
    SL:SetValue(self:GetTargetPlayerKey(), self._targetPlayerList)
    self:RefreshTargetPlayerList()
    FGUI:GList_setSelectedIndex(self._ui.target_player_list, targetIdx - 1)
    self._selectTargetPlayerIdx = targetIdx - 1
    self:RefreshDirectionBtnVisible()
end

function PCSettingAutoFightPanel:RefreshDirectionBtnVisible()
    local baseVisible = self._targetPlayerType == TargetPlayerType.PriorityAttackList
        and self._selectTargetPlayerIdx ~= nil
    if not baseVisible then
        FGUI:setEnabled(self._ui.btn_direction_up, false)
        FGUI:setEnabled(self._ui.btn_direction_down, false)
        return
    end
    local len = #self._targetPlayerList
    local isFirst = self._selectTargetPlayerIdx == 0
    local isLast = self._selectTargetPlayerIdx == len - 1
    FGUI:setEnabled(self._ui.btn_direction_up, not isFirst)
    FGUI:setEnabled(self._ui.btn_direction_down, not isLast)
end

function PCSettingAutoFightPanel:GetTargetPlayerKey()
    if self._targetPlayerType == TargetPlayerType.PriorityAttackList then
        return "SETTING_AUTO_FIGHT_SORT_PLAYERS"
    elseif self._targetPlayerType == TargetPlayerType.NoAttackList then
        return "SETTING_AUTO_FIGHT_IGINORE_PLAYERS"
    else
        print("PCSettingAutoFightPanel.GetTargetPlayerKey! error target player type.", self._targetPlayerType)
        return "SETTING_AUTO_FIGHT_SORT_PLAYERS"
    end
end

-- 挂机模式
function PCSettingAutoFightPanel:OnAutoFightModForMapChanged(context)
	local enable = FGUI:GButton_getSelected(context.sender)
	local mod = 0
	if not enable then
		mod = 1
	end
	SL:SetValue("SETTING_AUTO_FIGHT_RANGE_ENABLE", mod)
	FGUI:GButton_setSelected(self._ui.autoFightModForMap, mod == 0)
	FGUI:GButton_setSelected(self._ui.autoFightModForRang, mod == 1)
end
function PCSettingAutoFightPanel:OnAutoFightModForRangChanged(context)
	local enable = FGUI:GButton_getSelected(context.sender)
	local mod = 0
	if enable then
		mod = 1
	end
	SL:SetValue("SETTING_AUTO_FIGHT_RANGE_ENABLE", mod)
	FGUI:GButton_setSelected(self._ui.autoFightModForMap, mod == 0)
	FGUI:GButton_setSelected(self._ui.autoFightModForRang, mod == 1)
end

function PCSettingAutoFightPanel:OnForEnemySelectChanged(context)
    local idx = FGUI:GComboBox_getSelectedIndex(context.sender)
	self._enemies_nearby_idx = idx
	self._enemies_nearby_select = self._enemies_nearby_id[idx+1]
    SL:SetValue("SETTING_ITEM_ENEMIES_NEARBY", self._enemies_nearby_select)
end

function PCSettingAutoFightPanel:OnForRedNameSelectChanged(context)
    local idx = FGUI:GComboBox_getSelectedIndex(context.sender)
	self._hostiles_nearby_idx = idx
	self._hostiles_nearby_select = self._hostiles_nearby_id[idx+1]
    SL:SetValue("SETTING_ITEM_HOSTILES_NEARBY", self._hostiles_nearby_select)
end

function PCSettingAutoFightPanel:OnAutoFightSliderChanged(context)
	local range = FGUI:GSlider_getValue(context.sender)
	SL:SetValue("SETTING_AUTO_FIGHT_RANGE_PERCENT", range)
	local distance = SL:GetValue("SETTING_AUTO_FIGHT_RANGE")
	distance = math.floor(distance)
	FGUI:GTextField_setText(self._ui.autoFightDis, tostring(distance))
end

function PCSettingAutoFightPanel:RefreshIgnoreMonster(toLast)
    self._ignoreMonsterList = SL:GetValue("SETTING_AUTO_FIGHT_MONSTER") or {}
    FGUI:GList_setNumItems(self._ui.list_ignore_monster, 0)
    local len = #self._ignoreMonsterList
    FGUI:GList_setNumItems(self._ui.list_ignore_monster, len)
    if toLast and len > 0 then
        FGUI:GList_ScrollToView(self._ui.list_ignore_monster, len - 1)
    end
end

function PCSettingAutoFightPanel:OnSettingChange(id, value)
    if id == SLDefine.SETTINGID.SETTING_IDX_PROCESS_SKILL_ON_UNATTACK then
        self:RefreshCounterSkill()
    elseif id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_MONSTER then
        self:RefreshIgnoreMonster()
    elseif id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_SORT_PLAYERS or 
        id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_IGINORE_PLAYERS then
        self:RefreshTargetPlayerList()
    end
end

function PCSettingAutoFightPanel:OnIgnoreMonsterItemRender(idx, item)
    local monsterId = self._ignoreMonsterList[idx+1]
	if not monsterId then
        return
    end
    FGUI:SetIntData(item, idx)
    FGUI:GButton_setTitle(item, SL:GetValue("MONSTER_BOSS_NAME", monsterId))
    local btn_delete = FGUI:GetChild(item, "delete")
    if btn_delete then
       FGUI:SetIntData(btn_delete, idx)
       FGUI:setOnClickEvent(btn_delete, handler(self, self.OnClickRemoveIgnoreMonsterBtn))
    end
end

function PCSettingAutoFightPanel:OnIgnoreMonsterItemChanged(context)
end

function PCSettingAutoFightPanel:OnClickRemoveIgnoreMonsterBtn(context)
    FGUI:EventContext_stopPropagation(context)

    local idx = FGUI:GetIntData(context.sender)
    if not idx then return end
    table.remove(self._ignoreMonsterList, idx + 1)
    SL:SetValue("SETTING_AUTO_FIGHT_MONSTER", self._ignoreMonsterList)
    self:RefreshIgnoreMonster()
end

function PCSettingAutoFightPanel:OnClickAddIgnoreMonster(context)
    FGUI:Open(self._packageName, "PCSettingIgnoreMonsterPanel")
end

function PCSettingAutoFightPanel:OnClickClearIgnoreMonster(context)
    table.clear(self._ignoreMonsterList)
    SL:SetValue("SETTING_AUTO_FIGHT_MONSTER", self._ignoreMonsterList)
    self:RefreshIgnoreMonster()
end

return PCSettingAutoFightPanel

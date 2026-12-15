local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCSettingSelectUnAttackCounterSkillPanel = class("PCSettingSelectUnAttackCounterSkillPanel", BaseFGUILayout)

local JOB_SKILL                     = 1 --职业武功
local HELP_SKILL                    = 2 --通用武功

function PCSettingSelectUnAttackCounterSkillPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)
end

function PCSettingSelectUnAttackCounterSkillPanel:Enter()
	self:RegisterEvent()
	self:InitData()
	self:InitEvent()
    self:RefreshPanel()
end

function PCSettingSelectUnAttackCounterSkillPanel:Exit()
	self:RemoveEvent()
end

function PCSettingSelectUnAttackCounterSkillPanel:Destroy()
end

function PCSettingSelectUnAttackCounterSkillPanel:OnClose()
end

function PCSettingSelectUnAttackCounterSkillPanel:RegisterEvent()
    
end

function PCSettingSelectUnAttackCounterSkillPanel:RemoveEvent()
end

function PCSettingSelectUnAttackCounterSkillPanel:InitData()
    local allData = SL:GetValue("SKILL_ALL_DATA")
	allData = HashToSortArray(allData, function(a, b)
        local a_info = SL:GetValue("SKILL_UPGRADE_CONFIG_BY_ID_LEVEL", a.SkillId)
        local b_info = SL:GetValue("SKILL_UPGRADE_CONFIG_BY_ID_LEVEL", b.SkillId)
        if not a_info or not b_info then
            return false
        end
        if not a_info.ID or not b_info.ID then
            return false
        end
        return a_info.ID < b_info.ID
    end)
    self._wgSkills = {}
    self._counterSkillIdx = -1
    local nowSelectSkillId = SL:GetValue("SETTING_PROCESS_SKILL_ON_UNATTACK")
	for _, data in ipairs(allData) do
		if not SL:GetValue("SKILL_CHECK_IS_ATTACK", data.SkillId)
			and SL:GetValue("SKILL_CHECK_IS_WUGONG_TYPE", data.SkillId, JOB_SKILL)then
			table.insert(self._wgSkills, data)
            if data.SkillId == nowSelectSkillId then
                self._counterSkillIdx = #self._wgSkills - 1
            end
		end
	end
end

function PCSettingSelectUnAttackCounterSkillPanel:RefreshPanel()
    FGUI:GList_setNumItems(self._ui.skill_list, #self._wgSkills + 2)
    if self._counterSkillIdx and self._counterSkillIdx > 0 then
        FGUI:GList_setSelectedIndex(self._ui.skill_list, self._counterSkillIdx)
    end
end

function PCSettingSelectUnAttackCounterSkillPanel:InitEvent()
    FGUI:GList_itemRenderer(self._ui.skill_list, handler(self, self.SkillItemRender))
    FGUI:GList_itemProvider(self._ui.skill_list, handler(self, self.SkillItemProvider))
	FGUI:GList_setOnClickItemEvent(self._ui.skill_list, handler(self, self.OnClickSkillItem))
end

function PCSettingSelectUnAttackCounterSkillPanel:SkillItemProvider(idx)
    if idx == 0 then
        return "ui://Setting_pc/item_counter_skill_cancel"
    else
        return "ui://Setting_pc/item_counter_skill"
    end
end

function PCSettingSelectUnAttackCounterSkillPanel:SkillItemRender(idx, item)
    if idx == 0 then
        FGUI:SetIntData(item, idx)
        return
    end
    if idx == 1 then
        FGUI:GButton_setIcon(item, "ui://SkillIconSquare/Skill_109")
        FGUI:GButton_setTitle(item, GET_STRING(80000258))
        FGUI:SetIntData(item, idx)
        return
    end
    FGUI:SetIntData(item, idx)
    local data = self._wgSkills[idx - 1]
    if not data then
        return
    end
    local iconPath = SL:GetValue("SKILL_SQUARE_ICON_PATH_BY_ID", data.SkillId)
    local skillName = SL:GetValue("SKILL_UP_SHOWNAME_BY_ID", data.SkillId)
    FGUI:GButton_setIcon(item, iconPath)
    FGUI:GButton_setTitle(item, skillName)
end

function PCSettingSelectUnAttackCounterSkillPanel:OnClickSkillItem(context)
    local item = context.data
    if not item then
        self:Close()
        return
    end
    local idx = FGUI:GetIntData(item)
    if idx == 0 then
        SL:SetValue("SETTING_PROCESS_SKILL_ON_UNATTACK", 0)
        self:Close()
        return
    end
    if idx == 1 then
        SL:SetValue("SETTING_PROCESS_SKILL_ON_UNATTACK", -1)
        self:Close()
        return
    end
    local data = self._wgSkills[idx-1]
    if not data then
        self:Close()
        return
    end
    SL:SetValue("SETTING_PROCESS_SKILL_ON_UNATTACK", data.SkillId)
    self:Close()
end

return PCSettingSelectUnAttackCounterSkillPanel
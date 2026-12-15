local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCSettingIgnoreMonsterPanel = class("PCSettingIgnoreMonsterPanel", BaseFGUILayout)

function PCSettingIgnoreMonsterPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)
end

function PCSettingIgnoreMonsterPanel:Enter()
	self:RegisterEvent()
	self:InitData()
	self:InitEvent()
    self:RefreshPanel()
end

function PCSettingIgnoreMonsterPanel:Exit()
	self:RemoveEvent()
end

function PCSettingIgnoreMonsterPanel:Destroy()
end

function PCSettingIgnoreMonsterPanel:OnClose()
    self.super.Close(self)
end

function PCSettingIgnoreMonsterPanel:RegisterEvent()
    
end

function PCSettingIgnoreMonsterPanel:RemoveEvent()
end

function PCSettingIgnoreMonsterPanel:InitData()
    -- 关闭按钮
	self.handler_clickCloseBtn				= handler(self, self.OnClose)
    local list = SL:GetValue("MON_GEN_LIST", SL:GetValue("MAP_ID"))
	self._monList = {}
	for _, v in pairs(list) do
        if v.DisplayControl == 1 then
            table.insert(self._monList, v)
		end
	end
	table.sort(self._monList, function(a, b)
		return SL:GetValue("MONSTER_LEVEL", a.MonId) < SL:GetValue("MONSTER_LEVEL", b.MonId)
	end)
    local selectMonster = SL:GetValue("SETTING_AUTO_FIGHT_MONSTER") or {}
    self._selectMonsterList = {}
    self._selectMonsterSet = {}
    for i = 1, #selectMonster, 1 do
        self._selectMonsterList[#self._selectMonsterList + 1] = selectMonster[i]
        self._selectMonsterSet[selectMonster[i]] = true
    end
end

function PCSettingIgnoreMonsterPanel:RefreshPanel()
    FGUI:GList_setNumItems(self._ui.ignore_monster_list, #self._monList)
end

function PCSettingIgnoreMonsterPanel:InitEvent()
    FGUI:setOnClickEvent(self._ui.btn_close, self.handler_clickCloseBtn)
    FGUI:GList_itemRenderer(self._ui.ignore_monster_list, handler(self, self.OnIgnoreMonsterItemRender))
    FGUI:GList_setOnClickItemEvent(self._ui.ignore_monster_list, handler(self, self.OnClickIgnoreMonsterItem))
end

function PCSettingIgnoreMonsterPanel:OnIgnoreMonsterItemRender(idx, item)
    local info = self._monList[idx+1]
    if not info then
        return
    end
    FGUI:SetIntData(item, idx)
    FGUI:GButton_setTitle(item,SL:GetValue("MONSTER_BOSS_NAME", info.MonId))
    FGUI:GButton_setIcon(item,SL:GetValue("MONSTER_ICON",info.MonId), true)
    FGUI:GButton_setSelected(item, self._selectMonsterSet[info.MonId] == true)
end

function PCSettingIgnoreMonsterPanel:OnClickIgnoreMonsterItem(context)
    local item = context.data
    if not item then
        return
    end
    local idx = FGUI:GetIntData(item)
    local info = self._monList[idx+1]
    if not info then
        return
    end
    local selected = FGUI:GButton_getSelected(item)
    if selected then
        if not self._selectMonsterSet[info.MonId] then
            self._selectMonsterSet[info.MonId] = true
            self._selectMonsterList[#self._selectMonsterList + 1] = info.MonId
        end
    else
        if self._selectMonsterSet[info.MonId] then
            self._selectMonsterSet[info.MonId] = nil
            for i = #self._selectMonsterList, 1, -1 do
                if self._selectMonsterList[i] == info.MonId then
                    table.remove(self._selectMonsterList, i)
                    break
                end
            end
        end
    end
    self:RefreshIgnoreMonsterData()
end

function PCSettingIgnoreMonsterPanel:RefreshIgnoreMonsterData()
    SL:SetValue("SETTING_AUTO_FIGHT_MONSTER", self._selectMonsterList)
end

return PCSettingIgnoreMonsterPanel
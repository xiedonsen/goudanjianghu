local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCSkillFramePanel = class("PCSkillFramePanel", BaseFGUILayout)
-- 添加数据层引用
local PCSkillData = SL:RequireFile("FGUILayout/Skill_pc/PCSkillData")
local PAGE_DATA = {
	[1] = {name = "武功", componentName = "PCSkillStudyPanel", obj = nil},
	[2] = {name = "气功", componentName = "PCSkillPracticePanel", obj = nil},
}

function PCSkillFramePanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	FGUIFunction:setWindowDrag(self.component, self._ui.bg)

	self:InitData()
	self:InitEvent()
	self:InitPage()
end

function PCSkillFramePanel:Exit()
	if self._selPage then 
		local lastData = PAGE_DATA[self._selPage]
		if not lastData then  
			return 
		end 

		if lastData.obj then 
			lastData.obj:Exit()
			FGUI:setVisible(lastData.obj.component, false)
			lastData.obj = nil
		end
	end
	FGUIFunction:HideSkillTip()
	self._selPage = nil
end

function PCSkillFramePanel:Close()
	self.super.Close(self)
end

function PCSkillFramePanel:InitData()
	self._selPage = nil
end

function PCSkillFramePanel:InitEvent()
	FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))
end

function PCSkillFramePanel:Enter(data)
	------------交易行截图begin----------
	local page = data.page or 1
	local type = data.type or ""
    local index = global.TradingCaptureDatas and global.TradingCaptureDatas.index
    if index then
        page = index
    end
    ------------交易行截图end----------
	PCSkillData._SkillPanl = self
	-- 更新红点
	PCSkillData:CheckWuGongRed()
	-- 先清除红点
	if PCSkillData._PageRedWGObj ~= 0 then
    	FGUI:RemoveFromParent(PCSkillData._PageRedWGObj, true)
    	PCSkillData._PageRedWGObj = 0
    end
	if PCSkillData._PageRedQGObj ~= 0 then
    	FGUI:RemoveFromParent(PCSkillData._PageRedQGObj, true)
    	PCSkillData._PageRedQGObj = 0
    end
	-- 再添加红点
	local wgobj = FGUI:GetChildAt(self._ui.list_page, 0)
	local qgobj = FGUI:GetChildAt(self._ui.list_page, 1)
	if PCSkillData._isRedZYWG or PCSkillData._isRedTYWG or PCSkillData._isRedQTWG then
		PCSkillData._PageRedWGObj = FGUI:CreateObject(wgobj, "A_Right", "RedPoint",false)
		FGUI:setPosition(PCSkillData._PageRedWGObj, 15, 0)
		FGUI:setScale(PCSkillData._PageRedWGObj, 0.5, 0.5)
	end
	if PCSkillData._isRedQG then
		PCSkillData._PageRedQGObj = FGUI:CreateObject(qgobj, "A_Right", "RedPoint",false)
		FGUI:setPosition(PCSkillData._PageRedQGObj, 15, 0)
		FGUI:setScale(PCSkillData._PageRedQGObj, 0.5, 0.5)
	end

	self:SelectPage(page,type)
end 

function PCSkillFramePanel:InitPage()
	FGUI:GList_itemRenderer(self._ui.list_page, function (idx, item)
		local index = idx + 1
		local data = PAGE_DATA[index]
		if not data then 
			return 
		end 

		local text_normal = FGUI:GetChild(item, "text_normal")
		local text_select = FGUI:GetChild(item, "text_select")
        FGUI:GTextField_setText(text_normal, data.name)
        FGUI:GTextField_setText(text_select, data.name)
    end)
    FGUI:GList_setNumItems(self._ui.list_page, #PAGE_DATA)
	FGUI:GList_addOnClickItemEvent(self._ui.list_page, function(item)
        local index = FGUI:GList_getSelectedIndex(self._ui.list_page) + 1
		self:SelectPage(index)
    end)
end

function PCSkillFramePanel:SelectPage(index,type)
	FGUI:GList_setSelectedIndex(self._ui.list_page, index - 1)
	if self._selPage then 
		local lastData = PAGE_DATA[self._selPage]
		if not lastData then  
			return 
		end 

		if lastData.obj then 
			lastData.obj:Exit()
			FGUI:setVisible(lastData.obj.component, false)
		end
	end
	self._selPage = index

	local pageData = PAGE_DATA[index]
	if not pageData then 
		return 
	end 

	if not pageData.obj then 
		pageData.obj = FGUI:CreateObject(self._ui.Node_Content, "Skill_pc", pageData.componentName, true)
	end

    FGUI:setVisible(pageData.obj.component, true)
    pageData.obj:Enter({type = type})
end

return PCSkillFramePanel
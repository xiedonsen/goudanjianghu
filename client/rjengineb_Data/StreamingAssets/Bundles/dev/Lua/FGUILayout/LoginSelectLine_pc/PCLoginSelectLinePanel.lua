local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCLoginSelectLinePanel = class("PCLoginSelectLinePanel", BaseFGUILayout)

local WORKLOAD_EMPT 	= "empt"
local WORKLOAD_GRAY 	= "gray"
local WORKLOAD_GREEN 	= "green"
local WORKLOAD_YELLOW 	= "yellow"
local WORKLOAD_RED 		= "red"


function PCLoginSelectLinePanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	self:InitData()
	self:InitEvent()
end 

function PCLoginSelectLinePanel:InitData()
	self._handler = handler(self, self.RefServerLine)
	FGUI:setOnClickEvent(self._ui.btn_back, handler(self, self.OnClickBackBtn))
	FGUI:setOnClickEvent(self._ui.btn_enter, handler(self, self.OnClickEnterBtn))
	FGUI:GList_itemRenderer(self._ui.list_line, handler(self, self.LineItemRenderer))
	FGUI:GList_setOnClickItemEvent(self._ui.list_line, handler(self, self.OnClickLineItem))
	FGUI:setOnClickEvent(self._ui.btn_srv_workload, handler(self, self.OnClickRefreshBtn))
end

function PCLoginSelectLinePanel:InitEvent()
	
end

function PCLoginSelectLinePanel:Enter(userdata)
	self:InitSceneCamera()
	self:RegisterEvent()
	self:RefServerLine()
end

function PCLoginSelectLinePanel:RefServerLine()
	self._line_ids = SL:GetValue("ALL_LINE_ID")
	self._selected_id = SL:GetValue("SELECTED_LINE_ID")
	self._selected_index = 1
	for idx, id in ipairs(self._line_ids) do
		if id == self._selected_id then
			self._selected_index = idx
		end
	end
	FGUI:GList_setNumItems(self._ui.list_line, 0)
	FGUI:GList_setNumItems(self._ui.list_line, #self._line_ids)
	FGUI:GList_setSelectedIndex(self._ui.list_line, self._selected_index - 1)
end

function PCLoginSelectLinePanel:InitSceneCamera()
	LoginScene.SetRolePosition(0, 0.07, -9.71)
	LoginScene.SetCamerPosition(0, 0, -9.71)
	SL:InitCreateSceneCamera(false)
end

function PCLoginSelectLinePanel:Exit()

	self:RemoveEvent()
end

function PCLoginSelectLinePanel:OnClose()
	self.super.Close(self)
end

function PCLoginSelectLinePanel:Destroy()
end

function PCLoginSelectLinePanel:RegisterEvent()
	SL:RegisterLUAEvent("LUA_EVENT_SERVER_LINE_DATA_UPDATE", "PCLoginSelectLinePanel", self._handler)
end

function PCLoginSelectLinePanel:RemoveEvent()
	SL:UnRegisterLUAEvent("LUA_EVENT_SERVER_LINE_DATA_UPDATE", "PCLoginSelectLinePanel")
end

-- 刷新line
function PCLoginSelectLinePanel:LineItemRenderer(idx, item)
	FGUI:SetIntData(item, idx)
	local id = self._line_ids[idx +1]
	local name_widget = FGUI:GetChild(item, "name")
	local workload_widget = FGUI:GetChild(item, "list")
	FGUI:GTextField_setText(name_widget, SL:GetValue("LINE_NAME", id) or '')
	
	local cnt = SL:GetValue("LINE_PLAYER_COUNT", id) or 0
	local max_cnt = SL:GetValue("LINE_MAX_PLAYER_COUNT", id) or math.maxinteger
	local isOpen = SL:GetValue("LINE_IS_OPEN", id) or false
	local sign, num = self:GetLineSign(cnt, max_cnt, isOpen)
	for i = 1, 10, 1 do
		local label = FGUI:GetChildAt(workload_widget, i-1)
		if i <= num then
			FGUI:GLabel_setIcon(label, "ui://LoginSelectLine_pc/workload_"..sign)
		else
			FGUI:GLabel_setIcon(label, "ui://LoginSelectLine_pc/workload_"..WORKLOAD_EMPT)
		end
	end
end

function PCLoginSelectLinePanel:GetLineSign(count, max, isOpen)
	if not isOpen then
		return WORKLOAD_GRAY, 10
	end
	local max = max or 100
	if count > max then
		count = max
	elseif count < 10 then
		count = 10
	end
	local p = (count / max) * 10
	local p = math.ceil(p)
	if p <= 5 then
		return WORKLOAD_GREEN, p
	elseif p <= 8 then
		return WORKLOAD_YELLOW, p
	else
		return WORKLOAD_RED, p
	end
end

-- 点击line item 
function PCLoginSelectLinePanel:OnClickLineItem(context)
	local item = context.data
	if not item then return end
	local idx = FGUI:GetIntData(item)
	self._selected_index = idx + 1
	self._selected_id = self._line_ids[self._selected_index]
	if not self._selected_id then
		print("ERROR! PCLoginSelectLinePanel selected line id is nil.")
		return
	end

	-- 维护状态：非白名单用户提示并拦截
	local isOpen = SL:GetValue("LINE_IS_OPEN", self._selected_id)
	if not isOpen and (not SL:GetValue("IS_WHITE_LIST")) then
		SL:ShowSystemTips(GET_STRING(80000801))
		return
	end

	SL:SetValue("SELECTED_LINE_ID", self._selected_id)
	SL:WindowTitleUpdate()
end

function PCLoginSelectLinePanel:OnClickEnterBtn(context)
	-- 维护状态：非白名单用户提示并拦截
	local isOpen = SL:GetValue("LINE_IS_OPEN", self._selected_id)
	if not isOpen and (not SL:GetValue("IS_WHITE_LIST")) then
		SL:ShowSystemTips(GET_STRING(80000801))
		return
	end
	self:Close()
	FGUIFunction:OpenLoginRoleUI()
end

function PCLoginSelectLinePanel:OnClickRefreshBtn(context)
	 SL:RequestServerLineData()
end

-- 点击返回按钮
function PCLoginSelectLinePanel:OnClickBackBtn(context)
	if SL:GetValue("BOX_TRADING_VISITOR") then
		return
	end
	self:Close()
	SL:RestartGame()
end

return PCLoginSelectLinePanel
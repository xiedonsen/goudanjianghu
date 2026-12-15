local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCSimpleBagPanel = class("PCSimpleBagPanel", BaseFGUILayout)


function PCSimpleBagPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	self._data = nil

	-- 先按原设计绑定到子容器
	self._bagPanel = FGUIFunction:BindClass(self._ui.view_bag, "Bag_pc/PCBagPanel")
	if self._bagPanel then
		self._bagPanel:Create()
	end

	-- 兜底：若子容器不是完整背包组件（没有List_Cell），改绑到当前组件，避免右侧空白
	if (not self._bagPanel) or (not self._bagPanel._ui) or (not self._bagPanel._ui.List_Cell) then
		self._bagPanel = FGUIFunction:BindClass(self.component, "Bag_pc/PCBagPanel")
		if self._bagPanel then
			self._bagPanel:Create()
		end
	end

	FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))
	FGUIFunction:setWindowDrag(self.component, self._ui.bg)
end

function PCSimpleBagPanel:Enter(data)
	if not data then
		data = {}
	end

	local enterData = {}
	enterData.itemUse = false

	-- 防止 FGUIDefine 或 BindParentView 为空导致报错
	local bindMap = (FGUIDefine and FGUIDefine.BindParentView) or nil
	if data.componentName == "StallProduct" then
		enterData.bindParentView = bindMap and bindMap.PCStallMain or "PCStallMain"
	elseif data.componentName == "TradeMain" then
		enterData.bindParentView = bindMap and bindMap.PCTradeMain or "PCTradeMain"
	else
		enterData.bindParentView = "PCBagPanel"
	end

	self._bagPanel:Enter(enterData)
	self._data = data
	FGUIFunction:ShowTopCurrency(SL:GetValue("GAME_DATA", "BagMoneyList"))
	GuideMain.GuideSimpleBagPanl = self
end

function PCSimpleBagPanel:Exit()
	self._bagPanel:Exit()
	FGUIFunction:HideTopCurrency()
	GuideMain.GuideSimpleBagPanl = ""
end

function PCSimpleBagPanel:Close()
	self.super.Close(self)
	if self._data then
		if self._data.packageName and self._data.componentName then
			FGUI:Close(self._data.packageName, self._data.componentName )
		end
	end
end

function PCSimpleBagPanel:Destroy()
	if self._bagPanel then
		self._bagPanel:CleanItem()
	end
end

return PCSimpleBagPanel
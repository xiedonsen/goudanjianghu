local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local QuickSellPanel = class("QuickSellPanel", BaseFGUILayout)
local ItemMoney = SL:RequireFile("FGUILayout/Item/ItemMoney")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
SL:RequireFile("FGUILayout/Bag_pc/PCBagCellForHS")

local moneyId = { 1, 9 }
local RES_LIST_SIZE = 24
local FilterText = {}

-- 左侧预售格：不显示回收勾选，仅保留格子锁
local function ApplyPreviewCellChrome(item, showSlotLock)
	local recycleSelect = FGUI:GetChild(item, "RecycleSelect")
	if recycleSelect then
		FGUI:setVisible(recycleSelect, false)
	end
	local selFrame = FGUI:GetChild(item, "n19")
	if selFrame then
		FGUI:setVisible(selFrame, false)
	end
	local selCheck = FGUI:GetChild(item, "n20")
	if selCheck then
		FGUI:setVisible(selCheck, false)
	end
	local lockObj = FGUI:GetChild(item, "Lock")
	if lockObj then
		FGUI:setVisible(lockObj, showSlotLock == true)
	end
end

function QuickSellPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	FGUI:SetCloseUIWhenClickOutside(self)
	self.bagRecycleViewModel = requireFGUILayout("Bag_pc/BagRecycleViewModel")
	self.bagViewModel = requireFGUILayout("Bag_pc/PCBagViewModel")
	self.bagRecycleViewModel:InitRecycleCondition()
	self:InitData()
	self:InitView()
end

function QuickSellPanel:Enter(initData)
	GuideMain.GuideQuickSell = self
	self.fromPanel = initData and initData.fromPanel or nil
	self:RegisterEvent()
	self:InitBagItems()
	self:DivideItem()
	self:UpdateBagPosition(true)
	self:RefreshCurPageBagCell()
	self.bagRecycleViewModel:Bind(self)
	self.bagRecycleViewModel:InitRecycleCondition()
	self.bagRecycleViewModel.moneyResDic = {}
	self.bagRecycleViewModel.SelectMakeIndexToPos = {}
	self.bagRecycleViewModel:Enter()
	self:RefreshCurPageBagCell()
	-- 后面若还有原代码，保持不动
end

function QuickSellPanel:Exit()
	GuideMain.GuideQuickSell = ""
	self:UnRegisterEvent()
	self:CleanItemViewCache()
	self.bagRecycleViewModel:Exit()
	self.bagRecycleViewModel:UnBind(self)
	self:CleanResCache()
	SL:onLUAEvent(LUA_EVENT_BAG_REFRESH_PAGE)
end



function QuickSellPanel:Destroy()
end

function QuickSellPanel:InitData()
	self.selectType = 1
	self._bagCells = {}
	self._bagCellTypeDic = {}
	self._bagCellTypeIndexToViewDic = {}
	self.packageItemViewCache = {}
	self:InitViewData()
end

function QuickSellPanel:InitViewData()
	local configValue = SL:GetValue("GAME_DATA", "BackpackTab")
	local arrayNameTable = string.split(configValue, "|")
	FilterText = arrayNameTable
	self.list_bag = FGUI:GetChild(self._ui.BagPanel, "List_Cell")
	self.List_Filter = FGUI:GetChild(self._ui.BagPanel, "List_Filter")
	FGUI:GList_itemRenderer(self.list_bag, handler(self, self.ListViewBagCellRenderer))
	FGUI:GList_setVirtual(self.list_bag)
	FGUI:GList_itemRenderer(self.List_Filter, handler(self, self.ListViewFilterRenderer))
	FGUI:GList_addOnClickItemEvent(self.List_Filter, function(context)
		local index = FGUI:GetChildIndex(self.List_Filter, context.data) + 1
		self:SelectFilter(index)
	end)
	FGUI:GList_addOnClickItemEvent(self.list_bag, function(context)
		local childIdx = FGUI:GetChildIndex(self.list_bag, context.data)
		local index = FGUI:GList_childIndexToItemIndex(self.list_bag, childIdx)
		self:ClickCellEvent(index)
	end)
	local filterCnt = FGUI:GList_getNumItems(self.List_Filter)
	for i = 1, filterCnt do
		local obj = FGUI:GetChildAt(self.List_Filter, i - 1)
		self:ListViewFilterRenderer(i, obj)
		if i == 1 then
			FGUI:GButton_FireClick(obj, false, true)
		end
	end
	self.cacheBagCell = PCBagCellForHS.new(0, nil, true)
end

function QuickSellPanel:InitView()
	FGUI:setOnClickEvent(self._ui.BtnClose, function()
		self:ClosePanel()
	end)
	FGUI:setOnClickEvent(self._ui.BtnSellOnly, function()
		self:ClickSellOnly()
	end)
	FGUI:setOnClickEvent(self._ui.BtnSellAndStore, function()
		self:ClickSellAndStore()
	end)
	if self._ui.btn_quick_sell_help then
		FGUI:setOnClickEvent(self._ui.btn_quick_sell_help, function()
			local GameIntroPanl = SL:RequireFile("FGUILayout/A_TipRoleDie/GameIntroPanl")
			GameIntroPanl.Open(11)
		end)
	end
	for i = 1, #moneyId do
		local itemCfg = SL:GetValue("ITEM_DATA", moneyId[i])
		if itemCfg and self._ui["MoneyIcon" .. i] then
			ItemMoney.new(self._ui["MoneyIcon" .. i], itemCfg)
		end
		if self._ui["MoneyText" .. i] then
			self.moneyComponents = self.moneyComponents or {}
			self.moneyComponents[i] = { textObj = self._ui["MoneyText" .. i] }
		end
	end
	FGUI:GList_itemRenderer(self._ui.list_resGet, handler(self, self.ResGetItemRender))
end

function QuickSellPanel:RecycleSelectCell(data)
	if (not FGUI:CheckOpen("Bag_pc", "QuickSellPanel")) or (not data) then
		return
	end
	local isSelect = data.isSelect
	local selectList = data.selectList
	for i = 1, #selectList do
		local index = selectList[i].pos
		self._bagCells[index]:SetRecycleSelect(isSelect)
		local res, viewIndex = self:GetCurShowBagCellDataAndViewIndexByPos(index)
		if res and viewIndex and viewIndex > 0 then
			self:UpdateCellViewByViewIdAndBagData(viewIndex, res)
		end
	end
end

function QuickSellPanel:DivideItem()
	self._bagCellTypeDic = {}
	local allDataWithPos = self:GetPosMakeIndexList()
	for k, v in ipairs(allDataWithPos) do
		if k > 0 and v then
			local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", v)
			if itemData then
				self:AddCellDataToTypeDic(k, itemData)
			end
		end
	end
end

function QuickSellPanel:GetItemFilterType(v)
	return ItemUtil:GetItemFilterType(v)
end

function QuickSellPanel:AddCellDataToTypeDic(newPos, itemData, checkEmpty)
	local realType = self:GetItemFilterType(itemData)
	if not self._bagCellTypeDic[realType] then
		self._bagCellTypeDic[realType] = {}
	end
	if not self._bagCellTypeIndexToViewDic[realType] then
		self._bagCellTypeIndexToViewDic[realType] = {}
	end
	local viewIndex = -1
	if checkEmpty then
		for i = 1, #self._bagCellTypeDic[realType] do
			if self._bagCellTypeDic[realType][i] == -1 then
				self._bagCellTypeDic[realType][i] = newPos
				self._bagCellTypeIndexToViewDic[realType][newPos] = i
				viewIndex = i
				break
			end
		end
	end
	if viewIndex == -1 then
		viewIndex = #self._bagCellTypeDic[realType] + 1
		self._bagCellTypeDic[realType][viewIndex] = newPos
		self._bagCellTypeIndexToViewDic[realType][newPos] = viewIndex
	end
	if realType == self.selectType then
		return viewIndex
	else
		return -1
	end
end

function QuickSellPanel:ListViewFilterRenderer(idx, item)
	FGUI:GButton_setTitle(item, FilterText[idx])
end

function QuickSellPanel:GetPosMakeIndexList()
	local bagData = SL:GetValue("BAG_SORT_POS_MAKEINDEX_DATA")
	return bagData
end

function QuickSellPanel:GetCurShowBagCellDataAndViewIndexByPos(pos)
	local index = pos
	local viewIndex = pos
	local res = nil
	if self.selectType == 1 then
		res = self._bagCells[index]
	else
		local bagCellByType = self._bagCellTypeDic[self.selectType]
		local bagViewIndex
		if bagCellByType then
			bagViewIndex = self._bagCellTypeIndexToViewDic[self.selectType][pos]
		end
		if bagViewIndex and bagViewIndex > -1 then
			res = self._bagCells[index]
			viewIndex = bagViewIndex
		end
	end
	return res, viewIndex
end

function QuickSellPanel:GetAllBagData()
	local bagData = SL:GetValue("BAG_DATA")
	return bagData
end

function QuickSellPanel:SelectFilter(index)
	self.selectType = index
	if index > 1 then
		self:DivideItem()
	end
	self:RefreshCurPageBagCell()
	FGUI:GList_scrollToView(self.list_bag, 0, true, true)
end

function QuickSellPanel:RefreshCurPageBagCell()
	local showCnt = self.bagViewModel:CalculateShowCount()
	FGUI:GList_setNumItems(self.list_bag, showCnt)
	FGUI:GList_refreshVirtualList(self.list_bag)
end

function QuickSellPanel:ListViewBagCellRenderer(idx, item)
	self:UpdateCellViewByIndexId(item, idx + 1)
end

function QuickSellPanel:UpdateCellViewByIndexId(itemView, index)
	local bagData = self:GetCurShowBagCellData(index)
	self:UpdateCellView(itemView, bagData)
end

function QuickSellPanel:UpdateCellView(itemView, bagData)
	if not bagData then
		self.cacheBagCell:CopyData(bagData, false)
		bagData = self.cacheBagCell
	end
	local itemData = PCBagCellForHS.UpdateCellView(itemView, bagData)
	if not itemData then
		return
	end
	itemData.isShowCount = true
	local id = FGUI:GetID(itemView)
	local cacheItem = self.packageItemViewCache[id]
	if cacheItem then
		ItemUtil:ItemShow_Release(cacheItem)
	end
	local content = FGUI:GetChild(itemView, "ContentItem")
	local itemContentView = ItemUtil:ItemShow_Create(itemData, content, { disableClick = true })
	self.packageItemViewCache[id] = itemContentView
	local childIdx = FGUI:GetChildIndex(self.list_bag, itemView)
	local index = FGUI:GList_childIndexToItemIndex(self.list_bag, childIdx)
	FGUI:setOnRightClickEvent(itemContentView.component, function(eventData)
		if self.clickDelay then
			return
		end
		self:RightClickEvent(index)
	end)
end

function QuickSellPanel:CleanItemViewCache()
	for k, v in pairs(self.packageItemViewCache) do
		if v then
			ItemUtil:ItemShow_Release(v)
		end
	end
	self.packageItemViewCache = {}
end

function QuickSellPanel:ClickCellEvent(idx)
	local bagData = self:GetCurShowBagCellData(idx + 1)
	if bagData then
		bagData:SetDoubleClickDisable(true)
		bagData:ClickCellEvent()
	end
end

function QuickSellPanel:RightClickEvent(idx)
	local bagData = self:GetCurShowBagCellData(idx + 1)
	if bagData then
		bagData:RightClickCell()
	end
end

function QuickSellPanel:GetCurShowBagCellData(index)
	local bagData = self._bagCells[index]
	if not bagData then
		self.cacheBagCell:CopyData(self.bagViewModel:GetBagCellByIndex(index), false)
		bagData = self.cacheBagCell
	end
	return bagData
end

function QuickSellPanel:InitBagItems()
	self._bagCells = {}
	self._bagCellTypeDic = {}
	self._bagCellTypeIndexToViewDic = {}
	self.packageItemViewCache = {}
	local totalCount = SL:GetValue("BAG_MAX_SIZE")
	local allData = self:GetAllBagData()
	self.itemCnt = 0
	for i, data in pairs(allData) do
		local index = 0
		if data then
			index = SL:GetValue("BAG_POS_MARK_BY_MAKEINDEX", data.MakeIndex) or 0
		end
		if index > 0 then
			self._bagCells[index] = PCBagCellForHS.new(index, data, false)
			self._bagCells[index]:SetDoubleClickDisable(true)
			self.itemCnt = self.itemCnt + 1
		end
	end
	for i = 1, totalCount do
		local cell = self._bagCells[i]
		if not cell then
			self._bagCells[i] = PCBagCellForHS.new(i, nil, false)
			self._bagCells[i]:SetDoubleClickDisable(true)
		end
	end
end

function QuickSellPanel:UpdateBagPosition(enter)
	self.itemCnt = 0
	local allData = self:GetAllBagData()
	for i, data in pairs(allData) do
		local index = 0
		if data then
			index = SL:GetValue("BAG_POS_MARK_BY_MAKEINDEX", data.MakeIndex) or 0
		end
		if index > 0 then
			self.itemCnt = self.itemCnt + 1
			self._bagCells[index]:SetItem(data)
		end
	end
end

function QuickSellPanel:UpdateCellViewByViewIdAndBagData(viewIndex, bagData)
	local targetView = self:GetCurPageBagCellView(viewIndex)
	if targetView then
		PCBagCellForHS.UpdateCellView(targetView, bagData)
	end
end

function QuickSellPanel:GetCurPageBagCellView(viewIdx)
	if viewIdx > 0 then
		local childIdx = FGUI:GList_itemIndexToChildIndex(self.list_bag, viewIdx - 1)
		local childNum = FGUI:GetChildCount(self.list_bag)
		if childIdx >= 0 and childIdx < childNum then
			return FGUI:GetChildAt(self.list_bag, childIdx)
		end
	end
end

function QuickSellPanel:changeBagData()
	self:InitBagItems()
	self:UpdateBagPosition(true)
	self:CleanItemViewCache()
	self:RefreshCurPageBagCell()
end

function QuickSellPanel:ResGetItemRender(idx, item)
	local index = idx + 1
	local id = FGUI:GetID(item)
	local rewardId = self._rewardIds and self._rewardIds[index]
	local rewardCnt = rewardId and self._rewardAmounts and self._rewardAmounts[rewardId]
	local c = FGUI:getController(item, "BagItemType")
	if rewardId and rewardCnt and rewardCnt > 0 then
		FGUI:Controller_setSelectedIndex(c, 1)
		local cacheItem = self._resItemCache[id]
		if cacheItem then
			ItemUtil:ItemShow_Release(cacheItem)
		end
		local itemData = SL:GetValue("ITEM_DATA", rewardId)
		if itemData then
			itemData.isShowCount = true
			local content = FGUI:GetChild(item, "ContentItem")
			self._resItemCache[id] = ItemUtil:ItemShow_Create(itemData, content, {
				disableClick = true,
				OverLap = rewardCnt,
			})
		end
		ApplyPreviewCellChrome(item, false)
	else
		FGUI:Controller_setSelectedIndex(c, 0)
		local cacheItem = self._resItemCache[id]
		if cacheItem then
			ItemUtil:ItemShow_Release(cacheItem)
			self._resItemCache[id] = nil
		end
		ApplyPreviewCellChrome(item, false)
	end
end

function QuickSellPanel:RefreshResGetList()
	local data = self.bagRecycleViewModel:GetMoneyResDic() or {}
	self._rewardIds = {}
	self._rewardAmounts = {}
	for resId, cnt in pairs(data) do
		local num = tonumber(cnt) or 0
		if num > 0 then
			table.insert(self._rewardIds, resId)
			self._rewardAmounts[resId] = num
		end
	end
	table.sort(self._rewardIds, function(a, b)
		return tonumber(a) < tonumber(b)
	end)
	local showCnt = math.max(RES_LIST_SIZE, #self._rewardIds)
	if self._ui.list_resGet then
		FGUI:GList_setNumItems(self._ui.list_resGet, showCnt)
	end
end

function QuickSellPanel:UpdateMoney()
	local data = self.bagRecycleViewModel:GetMoneyResDic()
	if data then
		for i = 1, #moneyId do
			local mNum = data[moneyId[i]] or 0
			local comp = self.moneyComponents and self.moneyComponents[i]
			if comp and comp.textObj then
				local newStr = tostring(mNum)
				if i == 1 then
					local playerData = SL:GetValue("LOGIN_SELECTED_ROLE")
					local jc = SL:GetValue("ACTOR_MAX_ABIL_BY_ID", playerData.UserID, 14)
					if not jc then
						jc = 0
					end
					newStr = mNum .. '<font color="#00ff00">(+' .. math.floor(tonumber(mNum * jc / 10000)) .. ')</font>'
				end
				FGUI:GTextField_setText(comp.textObj, newStr)
			end
			if self._ui["MoneyBg" .. i] then
				FGUI:setVisible(self._ui["MoneyBg" .. i], mNum > 0)
			end
			if self._ui["MoneyIcon" .. i] then
				FGUI:setVisible(self._ui["MoneyIcon" .. i], mNum > 0)
			end
			if self._ui["MoneyText" .. i] then
				FGUI:setVisible(self._ui["MoneyText" .. i], mNum > 0)
			end
		end
	end
	self:RefreshResGetList()
end

function QuickSellPanel:CleanResCache()
	for _, v in pairs(self._resItemCache or {}) do
		if v then
			ItemUtil:ItemShow_Release(v)
		end
	end
	self._resItemCache = {}
end

function QuickSellPanel:ClickSellOnly()
	if not FGUIFunction:SendQuickSellFromViewModel(self.bagRecycleViewModel) then
		SL:ShowSystemTips("背包里没有符合回收设置可出售的道具")
	end
end

function QuickSellPanel:ClickSellAndStore()
	FGUIFunction:DoQuickSellAndStoreFromViewModel(self.bagRecycleViewModel)
end

function QuickSellPanel:ClosePanel()
	self:Close()
end

function QuickSellPanel:RegisterEvent()
	SL:RegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "QuickSellPanel_pc", handler(self, self.RecycleSelectCell))
	SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "QuickSellPanel_pc", handler(self, self.changeBagData))
end

function QuickSellPanel:UnRegisterEvent()
	SL:UnRegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "QuickSellPanel_pc")
	SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "QuickSellPanel_pc")
end

return QuickSellPanel

local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local BagRecyclePanel = class("BagRecyclePanel", BaseFGUILayout)
local ItemMoney = SL:RequireFile("FGUILayout/Item/ItemMoney")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
SL:RequireFile("FGUILayout/Bag_pc/PCBagCellForHS")
local RecycleItemCfg = requireGameConfig("RecycleItemCfg")
local moneyId = {1,9}
local RECYCLE_COLUMNS = {
	{ tab = 1, listKey = "List_Armor" },
	{ tab = 2, listKey = "List_Weapon" },
	{ tab = 3, listKey = "List_Jewelry" },
	{ tab = 4, listKey = "List_Stone" },
}
-- 合成石明细 2 列（长名完整显示）；其它 Tab 仍 3 列
local RECYCLE_DETAIL_COL_NORMAL = 3
local RECYCLE_DETAIL_COL_STONE = 2
local RECYCLE_DETAIL_ITEM_W_NORMAL = 310
local RECYCLE_DETAIL_ITEM_W_STONE = 476
local RECYCLE_DETAIL_ITEM_H = 44
local RECYCLE_DETAIL_TITLE_W_NORMAL = 158
local RECYCLE_DETAIL_TITLE_W_STONE = 380
local RECYCLE_DETAIL_CHECK_X_NORMAL = 208
local RECYCLE_DETAIL_CHECK_X_STONE = 430

local function ApplyRecycleItemRowLayout(item, isStoneWide)
	if not item then
		return
	end
	local rowW = isStoneWide and RECYCLE_DETAIL_ITEM_W_STONE or RECYCLE_DETAIL_ITEM_W_NORMAL
	local titleW = isStoneWide and RECYCLE_DETAIL_TITLE_W_STONE or RECYCLE_DETAIL_TITLE_W_NORMAL
	local checkX = isStoneWide and RECYCLE_DETAIL_CHECK_X_STONE or RECYCLE_DETAIL_CHECK_X_NORMAL
	FGUI:setSize(item, rowW, RECYCLE_DETAIL_ITEM_H)
	local title = FGUI:GetChild(item, "title")
	if title then
		FGUI:setSize(title, titleW, 32)
	end
	local checkGroup = FGUI:GetChild(item, "n6")
	if checkGroup then
		FGUI:setPosition(checkGroup, checkX, 2)
	end
end

local FilterText = {}
function BagRecyclePanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	FGUI:SetCloseUIWhenClickOutside(self)
	self.bagRecycleViewModel = requireFGUILayout("Bag_pc/BagRecycleViewModel")
	self.bagViewModel = requireFGUILayout("Bag_pc/PCBagViewModel")
	self.AutoPick = SL:GetValue("U",6)
	self.AutoSell = SL:GetValue("U",7)
	self.FiliterLv = SL:GetValue("U",8)
	self.bagRecycleViewModel:InitRecycleCondition()
	self:InitData()
	self:InitView()
end

function BagRecyclePanel:Enter(initData)
	self:RegisterEvent()
	GuideMain.GuideBagRecycle = self
	self:RefreshData()
	self.AutoSell = SL:GetValue("U", 7)
	self:SyncAutoSellCheckBoxUI()
	self.bagRecycleViewModel:Enter()
	if initData and initData.openRecycleSetting then
		self:OpenRecycleItemDetail()
	else
		self:ShowLevelDetail(false)
	end
	SL:ComponentAttach(SLDefine.SUIComponentTable.BagRecycle, self._ui.Node_attach)
end

function BagRecyclePanel:RecycleSelectCell(data)
	if not FGUI:CheckOpen("Bag_pc", "BagRecyclePanel") or (not data) then
		return
	end
	local isSelect = data.isSelect
	local selectList = data.selectList
	for i = 1, #selectList do
		local index = selectList[i].pos
		self._bagCells[index]:SetRecycleSelect(isSelect)
		local  res,viewIndex = self:GetCurShowBagCellDataAndViewIndexByPos(index)
		if res and viewIndex and viewIndex > 0 then
			self:UpdateCellViewByViewIdAndBagData(viewIndex,res)
		end
	end

end

function BagRecyclePanel:DivideItem()
	self._bagCellTypeDic = {}
	local allDataWithPos =self:GetPosMakeIndexList()
	for k, v in ipairs(allDataWithPos) do
		if k > 0 and v then
			local itemData =  SL:GetValue("BAG_DATA_BY_MAKEINDEX",v)
			if itemData then
				self:AddCellDataToTypeDic(k,itemData)
			end
		end
	end
end
function BagRecyclePanel:GetItemFilterType(v)
	return ItemUtil:GetItemFilterType(v)
end
function BagRecyclePanel:AddCellDataToTypeDic(newPos,itemData,checkEmpty)
	local realType = self:GetItemFilterType(itemData)
	if not self._bagCellTypeDic[realType] then
		self._bagCellTypeDic[realType] = {}
	end
	if not self._bagCellTypeIndexToViewDic[realType] then
		self._bagCellTypeIndexToViewDic[realType] = {}
	end
	local viewIndex = -1
	if checkEmpty then
		for i = 1,  #self._bagCellTypeDic[realType] do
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

function BagRecyclePanel:ListViewFilterRenderer(idx, item)
	FGUI:GButton_setTitle(item,FilterText[idx])
end

--获取pos和MakeIndex映射的dic
function BagRecyclePanel:GetPosMakeIndexList()
	local bagData = SL:GetValue("BAG_SORT_POS_MAKEINDEX_DATA")
	return bagData
end

function BagRecyclePanel:GetCurShowBagCellDataAndViewIndexByPos(pos)
	local index =  pos
	local viewIndex =  pos
	local res = nil
	if self.selectType == 1 then
		res = self._bagCells[index]
	else
		local bagCellByType = self._bagCellTypeDic[ self.selectType]
		local bagViewIndex

		if bagCellByType then
			bagViewIndex = self._bagCellTypeIndexToViewDic[self.selectType][pos]
		end
		if bagViewIndex and bagViewIndex > -1 then
			res = self._bagCells[index]
			viewIndex = bagViewIndex
		end
	end
	return res,viewIndex
end

function BagRecyclePanel:GetAllBagData()
	local bagData = SL:GetValue("BAG_DATA")
	return bagData
end

function BagRecyclePanel:InitViewData()
	local configValue = SL:GetValue("GAME_DATA", "BackpackTab")
	local arrayNameTable = string.split(configValue, "|")
	FilterText = arrayNameTable
	self.list_bag = FGUI:GetChild(self._ui.BagPanel,"List_Cell")
	self.List_Filter = FGUI:GetChild(self._ui.BagPanel,"List_Filter")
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
		local obj = FGUI:GetChildAt(self.List_Filter,i - 1)
		self:ListViewFilterRenderer(i,obj)
		if i == 1 then
			FGUI:GButton_FireClick(obj,false,true)
		end
	end

	self.cacheBagCell = PCBagCellForHS.new(0,nil,true)
end

function BagRecyclePanel:SelectFilter(index)
	self.selectType = index
	if index > 1 then
		self:DivideItem()
	end
	self:RefreshCurPageBagCell()
	FGUI:GList_scrollToView(self.list_bag,0,true,true)
end

function BagRecyclePanel:RefreshCurPageBagCell()
	local showCnt = self.bagViewModel:CalculateShowCount()
	FGUI:GList_setNumItems(self.list_bag,showCnt)
	FGUI:GList_refreshVirtualList(self.list_bag)
end

function BagRecyclePanel:ListViewBagCellRenderer(idx, item)
	self:UpdateCellViewByIndexId(item,idx + 1)
end

function BagRecyclePanel:UpdateCellViewByIndexId(itemView,index)
	local bagData = self:GetCurShowBagCellData(index)
	self:UpdateCellView(itemView,bagData)
end

function BagRecyclePanel:UpdateCellView(itemView,bagData)
	if not bagData then
		self.cacheBagCell:CopyData(bagData,false)
		bagData = self.cacheBagCell
	end
	local itemData = PCBagCellForHS.UpdateCellView(itemView,bagData)
	if not itemData then
		return
	end
	itemData.isShowCount = true
	local id = FGUI:GetID(itemView)
	local cacheItem = self.packageItemViewCache[id]
	if cacheItem then
		ItemUtil:ItemShow_Release(cacheItem)
	end
	local content = FGUI:GetChild(itemView,"ContentItem")
	local itemContentView =ItemUtil:ItemShow_Create(itemData,content,{disableClick = true})
	self.packageItemViewCache[id] = itemContentView	
	local childIdx = FGUI:GetChildIndex(self.list_bag, itemView)
	local index = FGUI:GList_childIndexToItemIndex(self.list_bag, childIdx)

	FGUI:setOnRightClickEvent(itemContentView.component,function(eventData)
		if self.clickDelay then return end
		self:RightClickEvent(index)
	end)
end

function BagRecyclePanel:CleanItemViewCache()
	for k, v in pairs(self.packageItemViewCache) do
		if v then
			ItemUtil:ItemShow_Release(v)
		end
	end
	self.packageItemViewCache = {}
end

function BagRecyclePanel:ClickCellEvent(idx)
	local bagData = self:GetCurShowBagCellData(idx + 1)
	if bagData then
		bagData:SetDoubleClickDisable(true)
		bagData:ClickCellEvent()
	end
end

function BagRecyclePanel:RightClickEvent(idx)
	local bagData = self:GetCurShowBagCellData(idx + 1)
	if bagData then
		bagData:RightClickCell()
	end
end

function BagRecyclePanel:GetCurShowBagCellData(index)
	local bagData = self._bagCells[index]
	if not bagData then
		self.cacheBagCell:CopyData(self.bagViewModel:GetBagCellByIndex(index),false)
		bagData = self.cacheBagCell
	end
	return bagData
end

function BagRecyclePanel:InitBagItems()
	self._bagCells = {}			--所有的bagcell
	self._bagCellTypeDic = {}	--用于筛选的dic,存放bagcell索引
	self._bagCellTypeIndexToViewDic = {}	--用于筛选的dic,存放bagcell index to viewIndex 的索引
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
			self._bagCells[index] = PCBagCellForHS.new(index,data,false)
			self._bagCells[index]:SetDoubleClickDisable(true)
			self.itemCnt = self.itemCnt + 1
		end
	end
	for i = 1, totalCount do
		local cell = self._bagCells[i]
		if not cell then
			self._bagCells[i] = PCBagCellForHS.new(i,nil,false)
			self._bagCells[i]:SetDoubleClickDisable(true)
		end
	end
end

function BagRecyclePanel:UpdateBagPosition(enter)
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
	-- 兼容两种面板
	if self.viewComponent then
		if self.viewComponent.ResetFilter then
			self.viewComponent:ResetFilter(enter and 1 or self.selectType)
		end

		if self.viewComponent.RefreshPageNum then
			self.viewComponent:RefreshPageNum()
		end
	end
end

function BagRecyclePanel:ResetFilter(index)
	local obj = FGUI:GetChildAt(self.List_Filter,index - 1)
	FGUI:GButton_FireClick(obj,false,true)
end

function BagRecyclePanel:Exit()
	SL:ComponentDetach(SLDefine.SUIComponentTable.BagRecycle)
		GuideMain.GuideBagRecycle = ""

	self:UnRegisterEvent()
	-- self._bagPanel:Exit()
	self.bagRecycleViewModel:Exit()
	self:ShowLevelDetail(false)

	SL:onLUAEvent(LUA_EVENT_BAG_REFRESH_PAGE)
end

function BagRecyclePanel:Destroy()
	self.bagRecycleViewModel:UnBind(self)
end

function BagRecyclePanel:InitView()
	self:InitViewData()
	FGUI:setOnClickEvent(self._ui.BtnClose, function ()
		self:CloseBagUI()
	end)

	FGUI:GList_addOnClickItemEvent(self._ui.List_Tab, function(context)
		local idx = FGUI:GetChildIndex(self._ui.List_Tab, context.data)
		self:ClickTabEvent(idx)
	end)

	FGUI:GList_addOnClickItemEvent(self._ui.List_CheckBox, function(context)
		local idx = FGUI:GetChildIndex(self._ui.List_CheckBox, context.data)
		self:ClickCheckBoxEvent(idx)
	end)

	FGUI:setOnClickEvent(self._ui.CheckBoxTotalLv, function ()
		self:ClickCheckBoxTotalLvEvent()
	end)

	FGUI:setOnClickEvent(self._ui.Btn_LvDetail, function ()
		self:ShowLevelDetail(true)
	end)

	FGUI:setOnClickEvent(self._ui.BtnDetailClose, function ()
		self:ShowLevelDetail(false)
	end)
	if self._ui.btn_recycle_help then
		FGUI:setOnClickEvent(self._ui.btn_recycle_help, function()
			local GameIntroPanl = SL:RequireFile("FGUILayout/A_TipRoleDie/GameIntroPanl")
			GameIntroPanl.Open(11)
		end)
	end
	if self._ui.BtnBackLevel then
		FGUI:setOnClickEvent(self._ui.BtnBackLevel, function ()
			self:BackToRecycleColumnView()
		end)
	end

	FGUI:setOnClickEvent(self._ui.BtnSell, function ()
		self:ClickBtnSellEvent()
	end)

	FGUI:setOnClickEvent(self._ui.AutoSell, function()
		self:ClickAutoSellEvent()
	end)

	local autoPickKeys = { "AutoPick", "AutoPickDetail" }
	for _, key in ipairs(autoPickKeys) do
		local ui = self._ui[key]
		if ui then
			FGUI:setOnClickEvent(ui, function()
				self:ClickAutoPickEvent()
			end)
		end
	end

	FGUI:GList_addOnClickItemEvent(self._ui.List_LvCheckBox, function(context)
		local idx = FGUI:GetChildIndex(self._ui.List_LvCheckBox, context.data)
		if self.recycleViewMode == "item" then
			local item = context.data
			local tX, tY = FGUI:getTouchPosition(context)
			local localX, localY = FGUI:WorldToLocal(item, tX, tY)
			self:HandleRecycleItemRowClick(idx, item, localX)
			return
		else
			self:ClickLvCheckBoxEvent(idx)
		end
	end)

	for _, col in ipairs(RECYCLE_COLUMNS) do
		local listUi = self._ui[col.listKey]
		if listUi then
			local colTab = col.tab
			FGUI:GList_itemRenderer(listUi, function(idx, item)
				self:ListRecycleColumnRenderer(colTab, idx, item)
			end)
			FGUI:GList_addOnClickItemEvent(listUi, function(context)
				local idx = FGUI:GetChildIndex(listUi, context.data)
				self:ClickRecycleColumnEvent(colTab, idx)
			end)
		end
	end

	FGUI:GList_itemRenderer(self._ui.List_CheckBox, handler(self, self.ListCheckBoxRenderer))
	FGUI:GList_itemRenderer(self._ui.List_LvCheckBox, handler(self, self.ListLvCheckBoxRenderer))

	if self._ui.CheckBoxKeepOwnJob then
		local v = SL:GetValue("U", 33)
		if v == nil or v == "" then
			v = 1
		end
		self.KeepOwnJob = v
		local cSelect = FGUI:getController(self._ui.CheckBoxKeepOwnJob, "isSelect")
		FGUI:Controller_setSelectedIndex(cSelect, self.KeepOwnJob == 1 and 1 or 0)
		FGUI:setOnClickEvent(self._ui.CheckBoxKeepOwnJob, function()
			if self.KeepOwnJob == 1 then
				self.KeepOwnJob = 0
			else
				self.KeepOwnJob = 1
			end
			local c = FGUI:getController(self._ui.CheckBoxKeepOwnJob, "isSelect")
			FGUI:Controller_setSelectedIndex(c, self.KeepOwnJob)
			ssrMessage:sendmsgEx("bag", "setKeepOwnJob", { status = self.KeepOwnJob })
		end)
	end

	if self._ui.combox_filter then
		local colorStrs = {}
		local selectLvCheckBoxes = 0
		for i = 1, #self.selectLvCheckBoxes do
			colorStrs[i] = self.selectLvCheckBoxes[i]['cfg']['Name']
			if self.selectLvCheckBoxes[i]['isSelect'] then
				selectLvCheckBoxes = i - 1
			end
		end
		FGUI:GComboBox_setItems(self._ui.combox_filter, colorStrs)
		FGUI:GComboBox_setVisibleItemCount(self._ui.combox_filter, #self.selectLvCheckBoxes)
		FGUI:GComboBox_setSelectedIndex(self._ui.combox_filter, selectLvCheckBoxes)
		FGUI:GComboBox_setOnChangeCallback(self._ui.combox_filter, function(context)
			local idx = FGUI:GComboBox_getSelectedIndex(self._ui.combox_filter)
			self:ClickLvCheckBoxEvent(idx)
		end)
	end

	self.moneyComponents = {}
	for i = 1, #moneyId do
		local itemCfg = SL:GetValue("ITEM_DATA", moneyId[i])
		if itemCfg then
			ItemMoney.new(self._ui["MoneyIcon"..i],itemCfg)
		end
		self.moneyComponents[i] = {textObj =self._ui["MoneyText"..i]}
	end
	self:SyncAutoPickUI()
	self:SyncAutoSellCheckBoxUI()
	local cSelect =  FGUI:getController(self._ui.CheckBoxTotalLv,"isSelect")
	FGUI:Controller_setSelectedIndex(cSelect, self.FiliterLv)
	self.bagRecycleViewModel:RefreshSelectItemsByConditions()
end

function BagRecyclePanel:ListCheckBoxRenderer(idx, item)
	local cModel = self.selectCheckBoxes[idx + 1]
	if cModel then
		FGUI:GButton_setTitle(item, cModel:GetCheckBoxName())
		local cSelect =  FGUI:getController(item,"isSelect")
		FGUI:Controller_setSelectedIndex(cSelect, cModel.isSelect and 1 or 0)

	end
end

local _stoneDisplayNameCache = nil
local function GetStoneDisplayNameFromItemCfg(itemId)
	if not itemId then
		return nil
	end
	if _stoneDisplayNameCache and _stoneDisplayNameCache[itemId] then
		return _stoneDisplayNameCache[itemId]
	end
	if not _stoneDisplayNameCache then
		_stoneDisplayNameCache = {}
	end
	local ok, rawItem = pcall(function()
		return requireGameConfig("Item")
	end)
	if ok and rawItem then
		local row = rawItem[itemId] or rawItem[tostring(itemId)]
		if row and row.Name and row.Name ~= "" then
			local showName = row.ShowName or ""
			if showName == "" or row.Name ~= showName then
				_stoneDisplayNameCache[itemId] = row.Name
				return row.Name
			end
		end
	end
	local ok2, qhTab = pcall(require, "game_config/cfgcsv/EquipQHItemTab")
	if ok2 and qhTab then
		local qh = qhTab[itemId] or qhTab[tostring(itemId)]
		if qh and qh.itemname and qh.itemname ~= "" then
			_stoneDisplayNameCache[itemId] = qh.itemname
			return qh.itemname
		end
	end
	return nil
end
local function GetRecycleStoneDisplayName(itemId, cfg)
	local name = GetStoneDisplayNameFromItemCfg(itemId)
	if name and name ~= "" then
		return name
	end
	if not cfg then
		return ""
	end
	local showName = cfg.ShowName or ""
	local cfgName = cfg.Name or ""
	if showName ~= "" and cfgName ~= "" and cfgName ~= showName then
		return cfgName
	end
	return cfgName ~= "" and cfgName or showName
end

function BagRecyclePanel:ApplyRecycleDetailListLayout(tab)
	local list = self._ui and self._ui.List_LvCheckBox
	if not list then
		return
	end
	if tab == 4 then
		FGUI:GList_setColumnCount(list, RECYCLE_DETAIL_COL_STONE)
		FGUI:GList_setDefaultItemSize(list, RECYCLE_DETAIL_ITEM_W_STONE, RECYCLE_DETAIL_ITEM_H)
	else
		FGUI:GList_setColumnCount(list, RECYCLE_DETAIL_COL_NORMAL)
		FGUI:GList_setDefaultItemSize(list, RECYCLE_DETAIL_ITEM_W_NORMAL, RECYCLE_DETAIL_ITEM_H)
	end
end

function BagRecyclePanel:ListLvCheckBoxRenderer(idx, item)
	if self.recycleViewMode == "item" and self.recycleItemRows then
		local row = self.recycleItemRows[idx + 1]
		if row then
			ApplyRecycleItemRowLayout(item, row.Tab == 4)
			local itemCfg = SL:GetValue("ITEM_DATA", row.ItemID)
			local displayName = row.Name or ""
			if row.Tab == 4 then
				local stoneName = GetRecycleStoneDisplayName(row.ItemID, itemCfg)
				if stoneName ~= "" then
					displayName = stoneName
				end
			end
			FGUI:GButton_setTitle(item, displayName)
			local iconSlot = FGUI:GetChild(item, "ItemIcon")
			if iconSlot then
				FGUI:setVisible(iconSlot, true)
				if itemCfg then
					if not self._recycleIconMap then self._recycleIconMap = {} end
					local iconObj = self._recycleIconMap[idx]
					if not iconObj then
						self._recycleIconMap[idx] = ItemMoney.new(iconSlot, itemCfg)
					else
						iconObj:UpdateItemData(itemCfg)
					end
				end
			end
			local checkGroup = FGUI:GetChild(item, "n6")
			if checkGroup then
				FGUI:setVisible(checkGroup, true)
				if not self._recycleCheckClickBound then
					self._recycleCheckClickBound = {}
				end
				if not self._recycleCheckClickBound[idx] then
					self._recycleCheckClickBound[idx] = true
					if iconSlot then
						FGUI:setOnClickEvent(iconSlot, function(context)
							if context then
								FGUI:EventContext_stopPropagation(context)
							end
							self:ClickRecycleItemPreviewEvent(idx)
						end)
					end
				end
			end
			local keep = self.recycleKeepLocal[tostring(row.ItemID)]
			if keep == nil then
				keep = RecycleItemCfg.GetDefaultKeepForItem(row)
			end
			local cSelect = FGUI:getController(item, "isSelect")
			FGUI:Controller_setSelectedIndex(cSelect, keep == 1 and 1 or 0)
			FGUI:GButton_setChangeStateOnClick(item, false)
		end
		return
	end
	local cModel = self.selectLvCheckBoxes[idx + 1]
	if cModel then
		ApplyRecycleItemRowLayout(item, false)
		FGUI:GButton_setTitle(item, cModel:GetCheckBoxName())
		local cSelect = FGUI:getController(item, "isSelect")
		FGUI:Controller_setSelectedIndex(cSelect, cModel.isSelect and 1 or 0)
	end
end

function BagRecyclePanel:InitData()
	self.selectTab = 1
	self.selectType    = 1         -- 选中的类型
	self._bagCells      = {}        -- 物品节点
	self:InitBagItems()
	self.selectCheckBoxes = {}
	self.bagRecycleViewModel:Bind(self)
	self.selectLvCheckBoxes = self.bagRecycleViewModel:GetLvCheckBoxModel()
end

function BagRecyclePanel:RefreshData()
	self:DivideItem()
	self:UpdateBagPosition(true)
	FGUI:GButton_FireClick(FGUI:GetChildAt(self._ui.List_Tab,0),false,true)
end

function BagRecyclePanel:CloseBagUI()
	self:Close()
end

function BagRecyclePanel:ClickTabEvent(idx)
	self.selectTab = idx
	self.selectCheckBoxes = self.bagRecycleViewModel:GetTabCheckBoxModel(idx)
	FGUI:GList_setNumItems(self._ui.List_CheckBox, #self.selectCheckBoxes)
end

function BagRecyclePanel:ClickCheckBoxEvent(idx)
	local cModel = self.selectCheckBoxes[idx + 1]
	if cModel then
		cModel:Toggle()
		ssrMessage:sendmsgEx("bag", "setCheckBox", { boxName = cModel:GetCheckBoxName(), status = cModel.isSelect and 1 or 0 })
	end
	self:ListCheckBoxRenderer(idx, FGUI:GetChildAt(self._ui.List_CheckBox,idx))
	self.bagRecycleViewModel:RefreshSelectItemsByConditions()
end

function BagRecyclePanel:ClickLvCheckBoxEvent(idx)
	local cModel = self.selectLvCheckBoxes[idx + 1]
	if cModel then
		for i = 1, #self.selectLvCheckBoxes do
			if i == idx + 1 then
				self.selectLvCheckBoxes[i]['isSelect'] = true
			else
				self.selectLvCheckBoxes[i]['isSelect'] = false
			end
		end
		ssrMessage:sendmsgEx("bag", "setCheckLvBox", { boxName = cModel:GetCheckBoxName(), status = 1 })
	end
	self.bagRecycleViewModel:RefreshSelectItemsByConditions()
end


function BagRecyclePanel:ClickCheckBoxTotalLvEvent()
	self.bagRecycleViewModel:ToggleAllLv()
	local cSelect = FGUI:getController(self._ui.CheckBoxTotalLv, "isSelect")
	FGUI:Controller_setSelectedIndex(cSelect, self.bagRecycleViewModel.checkLevel and 1 or 0)
	ssrMessage:sendmsgEx("bag", "setFilterLv", self.bagRecycleViewModel.checkLevel and 1 or 0)
	if self._ui.combox_filter then
		local idx = FGUI:GComboBox_getSelectedIndex(self._ui.combox_filter)
		self:ClickLvCheckBoxEvent(idx)
	end
end



function BagRecyclePanel:ShowLevelDetail(state)
	FGUI:setVisible(self._ui.LvDetail, state)
	if not state then
		self.recycleItemRows = nil
		self.recycleColumnRows = nil
		self.recycleViewMode = nil
		self.recycleDetailTab = nil
		self.recycleDetailBucket = nil
		self.recycleDetailStdMode = nil
		self.recycleDetailStoneGroup = nil
		self.recycleKeepLocal = nil
		self._recycleIconMap = nil
		self._recycleCheckClickBound = nil
	end
end

function BagRecyclePanel:LoadRecycleKeepLocal()
	local map = {}
	local j = SL:GetValue("T", 22)
	if j and j ~= "" and j ~= 0 then
		map = SL:JsonDecode(j) or {}
	end
	if not next(map) then
		map = RecycleItemCfg.BuildDefaultKeepMap()
	end
	return map
end

function BagRecyclePanel:RefreshRecycleDetailHeader()
	self:SyncAutoSellCheckBoxUI()
	self:SyncAutoPickUI()
	if self._ui.CheckBoxKeepOwnJob then
		local v = SL:GetValue("U", 33)
		if v == nil or v == "" then
			v = 1
		end
		self.KeepOwnJob = v
		local cSelect = FGUI:getController(self._ui.CheckBoxKeepOwnJob, "isSelect")
		FGUI:Controller_setSelectedIndex(cSelect, self.KeepOwnJob == 1 and 1 or 0)
	end
end

function BagRecyclePanel:SetRecycleColumnMode(isColumn)
	for _, col in ipairs(RECYCLE_COLUMNS) do
		local listUi = self._ui[col.listKey]
		if listUi then FGUI:setVisible(listUi, isColumn) end
	end
	if self._ui.List_LvCheckBox then
		FGUI:setVisible(self._ui.List_LvCheckBox, not isColumn)
	end
	if self._ui.TipKeepCol then FGUI:setVisible(self._ui.TipKeepCol, false) end
	if self._ui.TipKeepCol2 then FGUI:setVisible(self._ui.TipKeepCol2, not isColumn) end
	-- 顶部防具/武器/首饰/合成石标题仅装饰，无交互，保持隐藏
	local colTitles = { "n44", "n45", "n46", "n47" }
	for _, key in ipairs(colTitles) do
		if self._ui[key] then
			FGUI:setVisible(self._ui[key], false)
		end
	end
	if self._ui.BtnBackLevel then
		FGUI:setVisible(self._ui.BtnBackLevel, not isColumn)
	end
	if self._ui.BtnToggleAllKeep then
		FGUI:setVisible(self._ui.BtnToggleAllKeep, not isColumn and self.recycleViewMode == "item")
	end
	if self._ui.BtnToggleSecondaryKeep then
		FGUI:setVisible(self._ui.BtnToggleSecondaryKeep,
			not isColumn and self.recycleViewMode == "item"
			and RecycleItemCfg.CanUseSecondaryToggle(self.recycleDetailTab, self.recycleDetailStoneGroup))
	end
end

function BagRecyclePanel:RefreshRecycleColumns()
	self.recycleColumnRows = {}
	for _, col in ipairs(RECYCLE_COLUMNS) do
		self.recycleColumnRows[col.tab] = RecycleItemCfg.GetLevelRowsByTab(col.tab)
		local listUi = self._ui[col.listKey]
		if listUi then
			FGUI:GList_setNumItems(listUi, #(self.recycleColumnRows[col.tab] or {}))
		end
	end
end

function BagRecyclePanel:ListRecycleColumnRenderer(colTab, idx, item)
	local rows = self.recycleColumnRows and self.recycleColumnRows[colTab]
	local row = rows and rows[idx + 1]
	if not row then return end
	FGUI:GButton_setTitle(item, row.name .. "  >>")
	local iconSlot = FGUI:GetChild(item, "ItemIcon")
	if iconSlot then FGUI:setVisible(iconSlot, false) end
	local checkGroup = FGUI:GetChild(item, "n6")
	if checkGroup then FGUI:setVisible(checkGroup, false) end
	local cSelect = FGUI:getController(item, "isSelect")
	FGUI:Controller_setSelectedIndex(cSelect, 0)
end

function BagRecyclePanel:BackToRecycleColumnView()
	self.recycleViewMode = "column"
	self.recycleDetailTab = nil
	self.recycleDetailBucket = nil
	self.recycleDetailStdMode = nil
	self.recycleDetailStoneGroup = nil
	self.recycleItemRows = nil
	self._recycleIconMap = nil
	self._recycleCheckClickBound = nil
	self:SetRecycleColumnMode(true)
	self:RefreshRecycleColumns()
	if self._ui.TipRecycleDesc then
		FGUI:GTextField_setText(self._ui.TipRecycleDesc, "勾选进包回收，不勾保留")
	end
end

function BagRecyclePanel:SwitchRecycleItemList(tab, bucketId, bucketName)
	self.recycleViewMode = "item"
	self.recycleDetailTab = tab
	self.recycleDetailBucket = bucketId
	self.recycleDetailStdMode = nil
	self.recycleDetailStoneGroup = nil
	self.recycleItemRows = RecycleItemCfg.GetItemsByTabAndBucket(tab, bucketId)
	self._recycleIconMap = nil
	self._recycleCheckClickBound = nil
	self:SetRecycleColumnMode(false)
	self:ApplyRecycleDetailListLayout(tab)
	if self._ui.TipRecycleDesc then
		FGUI:GTextField_setText(self._ui.TipRecycleDesc, bucketName or "")
	end
	if self._ui.List_LvCheckBox then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:SwitchRecycleItemListByStdMode(tab, stdMode, groupName)
	self.recycleViewMode = "item"
	self.recycleDetailTab = tab
	self.recycleDetailBucket = nil
	self.recycleDetailStdMode = stdMode
	self.recycleDetailStoneGroup = nil
	self.recycleItemRows = RecycleItemCfg.GetItemsByTabAndStdMode(tab, stdMode)
	self._recycleIconMap = nil
	self._recycleCheckClickBound = nil
	self:SetRecycleColumnMode(false)
	self:ApplyRecycleDetailListLayout(tab)
	if self._ui.TipRecycleDesc then
		FGUI:GTextField_setText(self._ui.TipRecycleDesc, groupName or "")
	end
	if self._ui.List_LvCheckBox then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:SwitchRecycleItemListByStoneGroup(tab, stoneGroupId, groupName)
	self.recycleViewMode = "item"
	self.recycleDetailTab = tab
	self.recycleDetailBucket = nil
	self.recycleDetailStdMode = nil
	self.recycleDetailStoneGroup = stoneGroupId
	self.recycleItemRows = RecycleItemCfg.GetItemsByTabAndStoneGroup(tab, stoneGroupId)
	self._recycleIconMap = nil
	self._recycleCheckClickBound = nil
	self:SetRecycleColumnMode(false)
	self:ApplyRecycleDetailListLayout(tab)
	if self._ui.TipRecycleDesc then
		FGUI:GTextField_setText(self._ui.TipRecycleDesc, groupName or "")
	end
	if self._ui.List_LvCheckBox then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:ClickRestoreDefaultKeepEvent()
	self.recycleKeepLocal = RecycleItemCfg.BuildDefaultKeepMap()
	ssrMessage:sendmsgEx("bag", "resetRecycleKeepDefault", {})
	if self.recycleViewMode == "item" and self._ui.List_LvCheckBox and self.recycleItemRows then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:ClickToggleAllKeepEvent()
	if self.recycleViewMode ~= "item" or not self.recycleItemRows then
		return
	end
	local allChecked = true
	for _, row in ipairs(self.recycleItemRows) do
		local key = tostring(row.ItemID)
		local keep = self.recycleKeepLocal[key]
		if keep == nil then
			keep = RecycleItemCfg.GetDefaultKeepForItem(row)
		end
		if keep ~= 1 then
			allChecked = false
			break
		end
	end
	local newKeep = allChecked and 0 or 1
	for _, row in ipairs(self.recycleItemRows) do
		local key = tostring(row.ItemID)
		self.recycleKeepLocal[key] = newKeep
		ssrMessage:sendmsgEx("bag", "setRecycleKeepItem", { itemId = row.ItemID, status = newKeep })
	end
	if self._ui.List_LvCheckBox then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:ClickToggleSecondaryKeepEvent()
	if self.recycleViewMode ~= "item" or not self.recycleItemRows then
		return
	end
	if not RecycleItemCfg.CanUseSecondaryToggle(self.recycleDetailTab, self.recycleDetailStoneGroup) then
		return
	end
	local secondaryRows = RecycleItemCfg.GetSecondaryTierItemsInList(self.recycleItemRows)
	if #secondaryRows == 0 then
		return
	end
	local allChecked = true
	for _, row in ipairs(secondaryRows) do
		local key = tostring(row.ItemID)
		local keep = self.recycleKeepLocal[key]
		if keep == nil then
			keep = RecycleItemCfg.GetDefaultKeepForItem(row)
		end
		if keep ~= 1 then
			allChecked = false
			break
		end
	end
	local newKeep = allChecked and 0 or 1
	for _, row in ipairs(secondaryRows) do
		local key = tostring(row.ItemID)
		self.recycleKeepLocal[key] = newKeep
		ssrMessage:sendmsgEx("bag", "setRecycleKeepItem", { itemId = row.ItemID, status = newKeep })
	end
	if self._ui.List_LvCheckBox then
		FGUI:GList_setNumItems(self._ui.List_LvCheckBox, #self.recycleItemRows)
	end
end

function BagRecyclePanel:OpenRecycleItemDetail()
	self.recycleViewMode = "column"
	self.recycleKeepLocal = self:LoadRecycleKeepLocal()
	self:ShowLevelDetail(true)
	self._recycleIconMap = nil
	self._recycleCheckClickBound = nil
	self:RefreshRecycleDetailHeader()
	self:SetRecycleColumnMode(true)
	self:RefreshRecycleColumns()
	if self._ui.TipRecycleDesc then
		FGUI:GTextField_setText(self._ui.TipRecycleDesc, "勾选进包回收，不勾保留")
	end
	if self._ui.CheckBoxAutoRecycle then
		FGUI:setOnClickEvent(self._ui.CheckBoxAutoRecycle, function()
			self:ClickAutoSellEvent()
		end)
	end
	if self._ui.BtnRestoreDefault then
		FGUI:setOnClickEvent(self._ui.BtnRestoreDefault, function()
			self:ClickRestoreDefaultKeepEvent()
		end)
	end
	if self._ui.BtnToggleAllKeep then
		FGUI:setOnClickEvent(self._ui.BtnToggleAllKeep, function()
			self:ClickToggleAllKeepEvent()
		end)
	end
	if self._ui.BtnToggleSecondaryKeep then
		FGUI:setOnClickEvent(self._ui.BtnToggleSecondaryKeep, function()
			self:ClickToggleSecondaryKeepEvent()
		end)
	end
end

function BagRecyclePanel:ClickRecycleColumnEvent(colTab, idx)
	local rows = self.recycleColumnRows and self.recycleColumnRows[colTab]
	local row = rows and rows[idx + 1]
	if not row then return end
	if row.bucketId then
		self:SwitchRecycleItemList(colTab, row.bucketId, row.name)
	elseif row.stdMode then
		self:SwitchRecycleItemListByStdMode(colTab, row.stdMode, row.name)
	elseif row.stoneGroupId then
		self:SwitchRecycleItemListByStoneGroup(colTab, row.stoneGroupId, row.name)
	end
end

function BagRecyclePanel:HandleRecycleItemRowClick(idx, item, localX)
	local checkGroup = FGUI:GetChild(item, "n6")
	local checkX = 258
	if checkGroup then
		checkX = FGUI:getPositionX(checkGroup) - 4
	end
	if localX >= checkX then
		self:ClickRecycleItemCheckEvent(idx)
	elseif localX >= 42 then
		local titleObj = FGUI:GetChild(item, "title")
		local titleX = titleObj and FGUI:getPositionX(titleObj) or 46
		local titleW = titleObj and FGUI:GTextField_getTextWidth(titleObj) or 0
		local nameRight = titleX + titleW + 8
		if localX <= nameRight then
			self:ClickRecycleItemPreviewEvent(idx)
		end
	end
end

function BagRecyclePanel:ClickRecycleItemPreviewEvent(idx)
	if self.recycleViewMode ~= "item" or not self.recycleItemRows then
		return
	end
	local row = self.recycleItemRows[idx + 1]
	if not row then
		return
	end
	local itemCfg = SL:GetValue("ITEM_DATA", row.ItemID)
	if not itemCfg then
		return
	end
	local tipItemData = {}
	for k, v in pairs(itemCfg) do
		tipItemData[k] = v
	end
	tipItemData.Index = row.ItemID
	tipItemData.ID = row.ItemID
	if row.Tab == 4 then
		local stoneName = GetRecycleStoneDisplayName(row.ItemID, itemCfg)
		if stoneName ~= "" then
			tipItemData.Name = stoneName
		end
	end
	local tipData = {
		itemData = tipItemData,
		hideButtons = true,
		hideCompare = true,
	}
	FGUIFunction:OpenItemTips(tipData)
end

function BagRecyclePanel:ClickRecycleItemCheckEvent(idx)
	if self.recycleViewMode == "item" and self.recycleItemRows then
		local row = self.recycleItemRows[idx + 1]
		if not row then return end
		local key = tostring(row.ItemID)
		local keep = self.recycleKeepLocal[key]
		if keep == nil then
			keep = RecycleItemCfg.GetDefaultKeepForItem(row)
		end
		if keep == 1 then
			self.recycleKeepLocal[key] = 0
		else
			self.recycleKeepLocal[key] = 1
		end
		self:ListLvCheckBoxRenderer(idx, FGUI:GetChildAt(self._ui.List_LvCheckBox, idx))
		ssrMessage:sendmsgEx("bag", "setRecycleKeepItem", { itemId = row.ItemID, status = self.recycleKeepLocal[key] })
	end
end

function BagRecyclePanel:UpdateMoney()
	local data =  self.bagRecycleViewModel:GetMoneyResDic()
	if data then
		for i = 1, #moneyId do
			local mNum = data[moneyId[i]] or 0
			if self.moneyComponents[i].textObj then
				local playerData = SL:GetValue("LOGIN_SELECTED_ROLE")
				local jc = SL:GetValue("ACTOR_MAX_ABIL_BY_ID",playerData.UserID,118)
				if not jc then
					jc = 0
				end
				local newStr = mNum
				if i == 1 then
					newStr = mNum..'<font color="#00ff00">(+'..math.floor(tonumber( mNum * jc / 10000))..')</font>'
				end
				FGUI:GTextField_setText(self.moneyComponents[i].textObj,newStr)
			end
		end
	end
end
function BagRecyclePanel:UpdateCellViewByViewIdAndBagData(viewIndex,bagData)
	local targetView = self:GetCurPageBagCellView(viewIndex)
	if targetView then
		PCBagCellForHS.UpdateCellView(targetView,bagData)
	end
end

function BagRecyclePanel:GetCurPageBagCellView(viewIdx)
	if viewIdx > 0 then
		local childIdx = FGUI:GList_itemIndexToChildIndex(self.list_bag, viewIdx-1)
		local childNum = FGUI:GetChildCount(self.list_bag)
		if childIdx >= 0 and childIdx < childNum then
			return FGUI:GetChildAt(self.list_bag,childIdx)
		end
	end
end

function BagRecyclePanel:ClickBtnSellEvent()
	self.bagRecycleViewModel:RecycleSelectItems()
end
function BagRecyclePanel:ClickAutoSellEvent()
	if self.AutoSell == 0 then
		self.AutoSell = 1
	else
		self.AutoSell = 0
	end
	ssrMessage:sendmsgEx("bag", "setAutoSell", self.AutoSell)
	self:SyncAutoSellCheckBoxUI()
end
function BagRecyclePanel:ClickAutoPickEvent()
	if self.AutoPick == 0 then
		self.AutoPick = 1
	else
		self.AutoPick = 0
	end
	self:SyncAutoPickUI()
	ssrMessage:sendmsgEx("bag", "setAutoPick", self.AutoPick)
end
function BagRecyclePanel:SyncAutoPickUI()
	local keys = { "AutoPick", "AutoPickDetail" }
	for _, key in ipairs(keys) do
		local ui = self._ui[key]
		if ui then
			local c = FGUI:getController(ui, "isSelect")
			FGUI:Controller_setSelectedIndex(c, self.AutoPick)
		end
	end
end
function BagRecyclePanel:SyncAutoSellCheckBoxUI()
	if self._ui.AutoSell then
		local c = FGUI:getController(self._ui.AutoSell, "isSelect")
		FGUI:Controller_setSelectedIndex(c, self.AutoSell == 1 and 1 or 0)
	end
	if self._ui.CheckBoxAutoRecycle then
		local c = FGUI:getController(self._ui.CheckBoxAutoRecycle, "isSelect")
		FGUI:Controller_setSelectedIndex(c, self.AutoSell == 1 and 1 or 0)
	end
end
function BagRecyclePanel:changeBagData()
	self:InitBagItems()
	self:UpdateBagPosition(true)
	self:CleanItemViewCache()
	self:RefreshCurPageBagCell()
end


--------------------------- 注册事件 -----------------------------
function BagRecyclePanel:RegisterEvent()
	SL:RegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "BagRecyclePanel",  handler(self,self.RecycleSelectCell))
	-- SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_UPDATE_LIST, "BagRecyclePanel",handler(self, self.changeBagData))
	SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "BagRecyclePanel",handler(self, self.changeBagData))
end

function BagRecyclePanel:UnRegisterEvent()
	SL:UnRegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "BagRecyclePanel")
	SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_UPDATE_LIST, "BagRecyclePanel")
	SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_DEL, "BagRecyclePanel")
end


return BagRecyclePanel
local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local QuickSellPanel = class("QuickSellPanel", BaseFGUILayout)
local ItemMoney = SL:RequireFile("FGUILayout/Item/ItemMoney")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

local moneyId = { 1, 9 }
local RES_LIST_SIZE = 24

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
	self._bagPanel = FGUIFunction:BindClass(self._ui.BagPanel, "Bag/BagPanel")
	self._bagPanel:Create()
	self.bagRecycleViewModel = requireFGUILayout("Bag/BagRecycleViewModel")
	self._resItemCache = {}
	self.moneyComponents = {}
	self:InitView()
end

function QuickSellPanel:Enter(initData)
	GuideMain.GuideQuickSell = self
	self.fromPanel = initData and initData.fromPanel or nil
	self._bagPanel:Enter({ disableCellDoubleClick = true })
	self.bagRecycleViewModel:Bind(self)
	self.bagRecycleViewModel:InitRecycleCondition()
	self.bagRecycleViewModel.moneyResDic = {}
	self.bagRecycleViewModel.SelectMakeIndexToPos = {}
	self.bagRecycleViewModel:Enter()
	self._bagPanel:RefreshCurPageBagCell()
	self:UpdateMoney()
end

function QuickSellPanel:Exit()
	GuideMain.GuideQuickSell = ""
	self._bagPanel:Exit()
	self.bagRecycleViewModel:Exit()
	self.bagRecycleViewModel:UnBind(self)
	self:CleanResCache()
end

function QuickSellPanel:Destroy()
	self._bagPanel:CleanItem()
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
			self.moneyComponents[i] = { textObj = self._ui["MoneyText" .. i] }
		end
	end
	FGUI:GList_itemRenderer(self._ui.list_resGet, handler(self, self.ResGetItemRender))
end

function QuickSellPanel:ApplyAutoSelect()
	self.bagRecycleViewModel:RefreshSelectItemsByConditions()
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
			local comp = self.moneyComponents[i]
			if comp and comp.textObj then
				local newStr = tostring(mNum)
				if i == 1 then
					local addPct = 0
					local uid = SL:GetValue("USER_ID")
					if uid and SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, 9046) == true then
						addPct = addPct + 20
					end
					if uid and SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, 9047) == true then
						addPct = addPct + 20
					end
					local bonus = math.ceil(mNum * addPct / 100)
					newStr = mNum .. '<font color="#00ff00">(+' .. tostring(bonus) .. ')</font>'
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
	if self.fromPanel == 1 then
		self.super.Close(self)
		FGUI:Open("Bag", "PlayerInfoPanel", 1)
		return
	end
	self:Close()
end

return QuickSellPanel

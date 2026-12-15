local BagRecycleViewModel = class("BagRecycleViewModel")
local BagRecycleConditionModel = requireFGUILayout("Bag/BagRecycleConditionModel")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local RecycleItemCfg = requireGameConfig("RecycleItemCfg")
function BagRecycleViewModel:ctor()
	-- self:InitRecycleCondition()
end

function BagRecycleViewModel:InitRecycleCondition()
	self.lvConditionModels = {}
	self.checkLvConditionGroups = {}
	self.equipConditionModels = {}
	self.checkEquipConditionGroups = {}
	self.otherConditionModels = {}
	self.checkOtherConditionGroups = {}
	local cacheData = self:GetBagRecycleData()
	if not cacheData or #cacheData == 0 then
		if SL:GetValue("U",8) == 1 then
			self.checkLevel = true
		else
			self.checkLevel = false
		end
	else
		self.checkLevel = cacheData["checkLevel"] and cacheData["checkLevel"] == 1
	end

	self.moneyResDic = {}
	local  recycleCfg = requireGameConfig("Recycle")
	local allSellIds = SL:GetValue("T", 19)
	if allSellIds == 0 or allSellIds == "" then
		allSellIds = {}
	else
		allSellIds = SL:JsonDecode(allSellIds)
	end
	if recycleCfg then
		for k, v in ipairs(recycleCfg) do
			v.Default = allSellIds[v.Name] or 0
			local model = {}
			local targetList
			local targetGroups
			if v.Type == 0 then
				model = BagRecycleConditionModel.new(v)
				targetList = self.lvConditionModels
				targetGroups = self.checkLvConditionGroups

			elseif v.Type == 1 then
				model = BagRecycleConditionModel.new(v)
				targetList = self.equipConditionModels
				targetGroups = self.checkEquipConditionGroups

			elseif v.Type == 2 then
				model = BagRecycleConditionModel.new(v)
				targetList = self.otherConditionModels
				targetGroups = self.checkOtherConditionGroups
			end

			if targetList then
				table.insert(targetList,model)
			end

			if targetGroups then
				local groups = targetGroups[v.ConditionType]
				if not groups then
					groups = {}
				end
				table.insert(groups,model)
				targetGroups[v.ConditionType] = groups
			end

			if model then
				if not cacheData or #cacheData == 0 then
					model.isSelect = v.Default == 1
				else
					model.isSelect = cacheData[tostring(v.ID)] and cacheData[tostring(v.ID)] == 1
				end
			end
		end
	end
	self.SelectMakeIndexToPos = {}
end

function BagRecycleViewModel:Bind(viewComponent)
	self.viewComponent = viewComponent
end
function BagRecycleViewModel:UnBind()
	self.viewComponent = nil
end
function BagRecycleViewModel:Enter()
	self:RegisterEvent()
	self:RefreshData()
end

function BagRecycleViewModel:Exit()
	self:SaveBagRecycleData(self:GetJsonData())
	self:UnRegisterEvent()
end


function BagRecycleViewModel:RefreshData()
	self:RefreshSelectItemsByConditions()
end

function BagRecycleViewModel:ToggleAllLv()
	self.checkLevel = not self.checkLevel
end

function BagRecycleViewModel:GetSelectMakeIndexToPos()
	return self.SelectMakeIndexToPos
end

function BagRecycleViewModel:GetTabCheckBoxModel(index)
	if index == 0 then
		return self.equipConditionModels
	else
		return self.otherConditionModels
	end
end

function BagRecycleViewModel:GetLvCheckBoxModel()
	return self.lvConditionModels
end

function BagRecycleViewModel:CheckConditions(itemCfg,conditionGroups,types)
	local existValid = false
	for k, v in pairs(conditionGroups) do
		if v then
			for i = 1, #v do
				local conditionModel = v[i]
				if conditionModel and (types ~= 1 or conditionModel.isSelect)  then
					local valid = conditionModel:CheckItemValid(itemCfg)
					if valid then
						existValid = true
						if not conditionModel.isSelect then
							return false
						end
					end
				end
			end
		end
	end
	for k, v in pairs(conditionGroups) do
		if k == 4 and v and existValid then
			for i = 1, #v do
				local conditionModel = v[i]
				if conditionModel then
					if not conditionModel.isSelect then
						return true
					else
						return not ItemUtil:CheckJob(itemCfg)
					end
				end
			end
		end
	end
	return existValid
end
-- 强化(Id0)/赋予(Id1)/合成(Id2) 过的装备：条件自动勾选时跳过（手动点格子不拦）
function BagRecycleViewModel:IsForgeProtectedEquip(makeIndex)
	local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", makeIndex)
	if not itemData or not itemData.Values then
		return false
	end
	for i = 1, #itemData.Values do
		local row = itemData.Values[i]
		local vid = tonumber(row.Id) or -1
		local vval = tonumber(row.Value) or 0
		if (vid == 0 or vid == 1 or vid == 2) and vval > 0 then
			return true
		end
	end
	return false
end

-- 读取自动回收明细 T22（与 BagRecyclePanel:LoadRecycleKeepLocal 一致）
function BagRecycleViewModel:GetRecycleKeepMap()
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

-- 在 RecycleItemCfg 细项里的道具：必须 T22=1 才允许被条件勾选
function BagRecycleViewModel:IsAllowedByAutoRecycleDetail(itemId)
	itemId = tonumber(itemId)
	if not itemId or not RecycleItemCfg.IsManagedItem(itemId) then
		return true
	end
	local map = self:GetRecycleKeepMap()
	local key = tostring(itemId)
	local keep = map[key]
	if keep == nil then
		local row = RecycleItemCfg.GetItemRow(itemId)
		keep = RecycleItemCfg.GetDefaultKeepForItem(row)
	end
	return tonumber(keep) == 1
end

function BagRecycleViewModel:RefreshSelectItemsByConditions()
	local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC")
	self.SelectMakeIndexToPos = {}
	self.moneyResDic = {}
	for k, v in pairs(bagData) do
		if k > 0 and v then
			local itemCfg =  SL:GetValue("ITEM_DATA", v.Index or v.ID)
			if itemCfg and itemCfg.recycle and itemCfg.recycle ~= "" then
				local finalSelect = false
				if not self:IsForgeProtectedEquip(v.MakeIndex) then
					if RecycleItemCfg.IsManagedItem(itemCfg.ID) then
						-- 回收明细内道具：仅按 T22 是否允许卖
						finalSelect = self:IsAllowedByAutoRecycleDetail(itemCfg.ID)
					else
						local itemSelect = false
						if self.checkLevel then
							itemSelect = self:CheckConditions(itemCfg,self.checkLvConditionGroups,1)
						end

						if itemSelect then
							itemSelect = self:CheckConditions(itemCfg,self.checkEquipConditionGroups,2)
						end

						local otherSelect = self:CheckConditions(itemCfg,self.checkOtherConditionGroups,3)
						finalSelect = itemSelect or otherSelect
					end
				end
				SL:onLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", {isSelect = finalSelect ,selectList= { {MakeIndex = v.MakeIndex,pos = k,ID =v.Index,cnt = v.OverLap or 1}},updateMoney = false } )
			end
		end
	end
	if self.viewComponent then
		self.viewComponent:UpdateMoney()
	end
end

function BagRecycleViewModel:GetJsonData()
	local data = {}
	data["checkLevel"] = self.checkLevel and 1 or 0
	for i, v in ipairs(self.lvConditionModels) do
		if v and v.cfg and v.cfg.ID then
			data[v.cfg.ID] =  v.isSelect and 1 or 0
		end
	end
	for i, v in ipairs(self.equipConditionModels) do
		if v and v.cfg and v.cfg.ID then
			data[v.cfg.ID] =  v.isSelect and 1 or 0
		end
	end
	for i, v in ipairs(self.otherConditionModels) do
		if v and v.cfg and v.cfg.ID then
			data[v.cfg.ID] =  v.isSelect and 1 or 0
		end
	end

	return SL:JsonEncode(data)
end

function BagRecycleViewModel:SaveBagRecycleData(data)
	local flag = SL:GetValue("USER_ID") or "errorName"
	SL:SetLocalString("BagRecycle"..flag, data)
end


function BagRecycleViewModel:GetBagRecycleData()
	local flag = SL:GetValue("USER_ID") or "errorName"
	local j = SL:GetLocalString("BagRecycle"..flag)
	local data = {}

	if j and j ~= "" then
		data = SL:JsonDecode(j)
	end
	return data
end


function BagRecycleViewModel:RecycleSelectCell(data)
	local isSelect = data.isSelect
	local selectList = data.selectList

	for i = 1, #selectList do
		local selectData = selectList[i]
		self:CalculateMoney(isSelect,selectData)
		self.SelectMakeIndexToPos[selectData.MakeIndex] = isSelect and selectList[i] or nil
	end
	if data.updateMoney then
		if self.viewComponent then
			self.viewComponent:UpdateMoney()
		end
	end
end

function BagRecycleViewModel:BagRecycleNewCheckCond(itemCfg,conditionGroups)
	local existValid = false
	for k, v in pairs(conditionGroups) do
		if v then
			for i = 1, #v do
				local conditionModel = v[i]
				if conditionModel then
					existValid = conditionModel:CheckItemValid(itemCfg)
				end
			end
		end
	end
	return existValid
end
function BagRecycleViewModel:RecycleSelectItems()
	local recycItemList = {}
	local cnt = 0
	local Index = 0
	for k, v in pairs(self.SelectMakeIndexToPos) do
		if k and v then
			cnt = cnt +1
			-- 每个批次最多100个
			Index = math.ceil(cnt/100)
			if not recycItemList[Index] then
				recycItemList[Index] = {}
			end
			table.insert(recycItemList[Index],v.MakeIndex)
		end
	end
	BagRecycleViewModelUI.CCUI = self
	for i = 1, #recycItemList do
		ssrMessage:sendmsgEx("bag", "sellAll",recycItemList[i]) 
	end
end
function BagRecycleViewModel:updateView()
	local pendingStore = FGUIFunction._pendingSellAndStore
	self = BagRecycleViewModelUI.CCUI
	if self and not pendingStore then
		self:RefreshSelectItemsByConditions()
		if self.viewComponent then
			self.viewComponent:UpdateMoney()
		end
	end
	FGUIFunction:OnQuickSellFinished()
end

function BagRecycleViewModel:GetMoneyResDic()
	return self.moneyResDic
end
function BagRecycleViewModel:CalculateMoney(isSelect,selectData)
	if selectData then
		local cfg = SL:GetValue("ITEM_DATA", selectData.ID)
		if cfg and cfg.recycle then
			local moneyStr = string.split(cfg.recycle, "|")
			if moneyStr then
				for i = 1, #moneyStr do
					local moneyData = string.split(moneyStr[i], "#")
					if moneyData then

						local moneyId = tonumber(moneyData[1])
						local moneyNum = tonumber(moneyData[2])
						local sum = self.moneyResDic[moneyId] or 0
						local curSelectItemData = self.SelectMakeIndexToPos[selectData.MakeIndex]
						if isSelect then
							if not curSelectItemData then
								sum = sum + moneyNum*selectData.cnt
							end
						else
							if  curSelectItemData then
								sum =  sum - moneyNum*selectData.cnt
							end
						end

						self.moneyResDic[moneyId] = sum
					end
				end
			end
		end
	end
end

function BagRecycleViewModel:BagCellClickEvent(bagItem)
	if FGUI:CheckOpen("Bag", "BagRecyclePanel") or FGUI:CheckOpen("Bag", "QuickSellPanel") then
		bagItem:SetTipEnable(false)
		local itemCfg = SL:GetValue("ITEM_DATA", bagItem._itemData.Index)
		if itemCfg then
			if not itemCfg.recycle or itemCfg.recycle == "" then
				ShowSystemTips(GET_STRING(60003006))
				return
			end
		end

		SL:onLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", {isSelect = not bagItem.recycleSelect ,selectList= { {MakeIndex = bagItem._itemData.MakeIndex,pos = bagItem._index,ID = bagItem._itemData.Index,cnt = bagItem._itemData.OverLap or 1}} ,updateMoney = true} )
	end
end



function BagRecycleViewModel:RegisterEvent()
	SL:RegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "BagRecycleViewModel",  handler(self,self.RecycleSelectCell))
	SL:RegisterLUAEvent(LUA_EVENT_BAG_RECOVERY_UPDATE, "BagRecycleViewModel",  handler(self,self.RefreshSelectItemsByConditions))
	SL:RegisterLUAEvent(LUA_EVENT_BAG_CELL_CLICK, "BagRecycleViewModel",  handler(self,self.BagCellClickEvent))
end


function BagRecycleViewModel:UnRegisterEvent()
	SL:UnRegisterLUAEvent("LUA_EVENT_BAG_RECYCLE_SELECT", "BagRecycleViewModel")
	SL:UnRegisterLUAEvent(LUA_EVENT_BAG_RECOVERY_UPDATE, "BagRecycleViewModel")
	SL:UnRegisterLUAEvent(LUA_EVENT_BAG_CELL_CLICK, "BagRecycleViewModel")
end

return  BagRecycleViewModel.new()
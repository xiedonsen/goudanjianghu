local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCTreasurePanel = class("PCTreasurePanel", BaseFGUILayout)
local PCTreasureStoreItem = SL:RequireFile("FGUILayout/TreasureShop_pc/PCTreasureStoreItem")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local CloakShopRotateUtil = SL:RequireFile("FGUILayout/Common/CloakShopRotateUtil")

-- 新手商店页签：超过等级或转数后整页隐藏（BtLeafType 见 StoreGroup.xls 的 Pages）
local NEWBIE_SHOP_PAGE = 4
local NEWBIE_HIDE_LEVEL = 35
local NEWBIE_HIDE_RELEVEL = 2
local NEWBIE_SHOP_MONEY_ID = 1   -- 新手商店 Costtype=1（银两/金币）
-- 门派商店页 BtLeafType（StoreGroup 百宝阁 Pages 里「门派商店」=66）
local GUILD_SHOP_PAGE = 66
local GUILD_SHOP_MIN_LEVEL = 30   -- 门派商店页签：达到该等级才显示
local GUILD_CONTRIB_MONEY_ID = 20
local DEFAULT_TOP_MONEY_ID = 2

-- 初始化
function PCTreasurePanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:setWindowDrag(self.component, self._ui.bg)

    self:InitData()
    self:GetAllFGuiData()
    self:InitClickEvent()
    self:InitUI()
end

function PCTreasurePanel:InitData()
    self._group = 0                                                         -- 当前StoreGroup中group字段
    self._page = -1                                                         -- 当前页(store表BtLeafType)
    self._cur_cT = 1                                                       -- 当前货币类型      
    self._pageValues = SL:GetValue("NPC_STORE_PAGES_BY_GROUP",self._group)  -- storeGroup表中PagesName
    self._costFilterListData = {}                                           -- 货币list的数据
    self._current_storeData = {}                                            -- 最终显示的商品信息
    self._pageNames = {}
    self._topMoneyItem = nil
end

-- 按等级/转数过滤左侧页签（隐藏新手商店整页）
function PCTreasurePanel:FilterPageList()
    local allPages = SL:GetValue("NPC_STORE_PAGES_BY_GROUP", self._group) or {}
    local nameStr = SL:GetValue("NPC_STORE_PAGENAMES_BY_GROUPID", self._group) or ""
    local allNames = string.split(nameStr, "#")

    local playLevel = SL:GetValue("LEVEL") or 0
    local playRelevel = SL:GetValue("RELEVEL") or 0
    local hideNewbie = false
    if NEWBIE_HIDE_LEVEL > 0 and playLevel >= NEWBIE_HIDE_LEVEL then
        hideNewbie = true
    end
    if NEWBIE_HIDE_RELEVEL > 0 and playRelevel >= NEWBIE_HIDE_RELEVEL then
        hideNewbie = true
    end
    -- 未满等级时不显示门派商店页签
    local hideGuildShop = false
    if GUILD_SHOP_MIN_LEVEL > 0 and playLevel < GUILD_SHOP_MIN_LEVEL then
        hideGuildShop = true
    end

    self._pageValues = {}
    self._pageNames = {}
    for i, pageId in ipairs(allPages) do
        if not (hideNewbie and pageId == NEWBIE_SHOP_PAGE)
            and not (hideGuildShop and pageId == GUILD_SHOP_PAGE) then
            self._pageValues[#self._pageValues + 1] = pageId
            self._pageNames[#self._pageNames + 1] = allNames[i] or ""
        end
    end
end
-- 当前是否门派商店页（BtLeafType 与 StoreGroup 里「门派商店」一致）
function PCTreasurePanel:IsGuildShopPage()
    if not self._pageValues or not self._page or self._page < 1 then
        return false
    end
    return tonumber(self._pageValues[self._page]) == GUILD_SHOP_PAGE
end
-- 当前是否新手商店页（BtLeafType=4，Costtype 为银两）
function PCTreasurePanel:IsNewbieShopPage()
    if not self._pageValues or not self._page or self._page < 1 then
        return false
    end
    return tonumber(self._pageValues[self._page]) == NEWBIE_SHOP_PAGE
end

-- 顶栏应显示的货币 ID
function PCTreasurePanel:GetTopMoneyId()
    if self:IsGuildShopPage() then
        return GUILD_CONTRIB_MONEY_ID
    end
    if self:IsNewbieShopPage() then
        return NEWBIE_SHOP_MONEY_ID
    end
    return DEFAULT_TOP_MONEY_ID
end

-- 读取货币数量
function PCTreasurePanel:GetMoneyCount(moneyId)
    moneyId = tonumber(moneyId) or DEFAULT_TOP_MONEY_ID
    -- 银两、门派贡献走 MONEY，读不到再 ITEM_COUNT
    if moneyId == GUILD_CONTRIB_MONEY_ID or moneyId == NEWBIE_SHOP_MONEY_ID then
        local n = SL:GetValue("MONEY", moneyId)
        if n == nil then
            n = SL:GetValue("ITEM_COUNT", moneyId)
        end
        return tonumber(n) or 0
    end
    return tonumber(SL:GetValue("ITEM_COUNT", moneyId)) or 0
end

-- 刷新顶栏货币图标与数量
function PCTreasurePanel:RefreshTopMoneyDisplay()
    if not self._ui or not self._ui.moneyRoot or not self._ui.moneyNum then
        return
    end
    local moneyId = self:GetTopMoneyId()
    local itemData = SL:GetValue("ITEM_DATA", moneyId)
    if not itemData then
        return
    end
    local count = self:GetMoneyCount(moneyId)
    local moneyName = itemData.Name or ""
    FGUI:GTextField_setText(self._ui.moneyNum, count .. moneyName)
    -- 先释放旧图标，避免切页后元宝/贡献图标重叠
    if self._topMoneyItem then
        ItemUtil:ItemShow_Release(self._topMoneyItem)
        self._topMoneyItem = nil
    end
    local extData = {}
    extData.itemTipData = itemData
    extData.bgVisible = true
    extData.disableClick = true
    self._topMoneyItem = ItemUtil:ItemShow_Create(itemData, self._ui.moneyRoot, extData)
end

-- 获取所有需要用组件和控制器
function PCTreasurePanel:GetAllFGuiData()
    -- 主面板右边页签
    self.costFilterList = self._ui.costFilterList
    self.pageList = self._ui.pageList
    self.storeList = self._ui.storeList
    self.ctrl_isHaveStore = FGUI:getController(self.component,"isHaveStore")
end

function PCTreasurePanel:InitUI()
    -- 商品List
    FGUI:GList_itemRenderer(self.storeList,handler(self,self.StoreListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.storeList, handler(self, self.OnClickStoreItem))

    -- costFilter
    FGUI:GList_itemRenderer(self.costFilterList,handler(self,self.CostFilterItemRender))
    FGUI:GList_addOnClickItemEvent(self.costFilterList, handler(self, self.CostFilterItemClick))

    -- page
    FGUI:GList_itemRenderer(self.pageList,handler(self,self.PageItemRender))
    FGUI:GList_addOnClickItemEvent(self.pageList, handler(self, self.PageItemClick))

    -- 从配置获取显示的按钮信息  刷新4个按钮
    FGUI:GList_setNumItems(self.pageList,table.count(self._pageValues))
    --充值按钮
    FGUI:setOnClickEvent(self._ui.toTopUp, function()
        FGUIFunction:SwitchPanel("Recharge_pc", "RechargePanel", nil, nil, {classPath = "FGUILayout/Recharge/RechargePanel"})
    end)
end

function PCTreasurePanel:PageItemRender(idx,cell)
    local index = idx + 1
    local btn_name = FGUI:GetChild(cell,"btn_name")
    if btn_name and self._pageNames then
        FGUI:GTextField_setText(btn_name, self._pageNames[index] or "")
    end
end

function PCTreasurePanel:CostFilterItemRender(idx,cell)
    local index = idx + 1
    local title = FGUI:GetChild(cell,"title")
    if title then
        FGUI:GTextField_setText(title,SL:GetValue("ITEM_DATA",self._costFilterListData[index]).Name)
    end
end

-- 商品的Item
function PCTreasurePanel:StoreListItemRenderer(idx,item)
    local data = {}
    data = self._current_storeData[idx + 1]
    PCTreasureStoreItem:RefreshItemIcon(item,data)
end

-- 左边页签选中状态
function PCTreasurePanel:CheckSelectedPageItem(listComp,idx)
    if not listComp then
        return
    end

    local count = FGUI:GetChildCount(listComp)
    for index = 0,count - 1 do
        local comp = FGUI:GetChildAt(listComp,index)
        local controller = FGUI:getController(comp,"isSelected")
        controller.selectedIndex = index == idx and 0 or 1
    end
end

-- 左边页签按钮点击
function PCTreasurePanel:PageItemClick(eventData)
    FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)
    local idx = FGUI:GetChildIndex(self.pageList,eventData.data)
    local page = idx + 1
    local leafType = self._pageValues and self._pageValues[page]
    CloakShopRotateUtil.showRotateTipIfDecor(leafType)
    self:RefreshCostListByPage(page)
end

-- 刷新钱币列表
function PCTreasurePanel:RefreshCostListByPage(page)
    self._page = page
    -- 选中货币按钮
    self:CheckSelectedPageItem(self.pageList, page - 1)
    self._costFilterListData = SL:GetValue("NPC_STORE_DATA_BY_GB",self._group
                                                                 ,self._pageValues[self._page])
    FGUI:GList_setNumItems(self.costFilterList,table.count(self._costFilterListData))
    if table.count(self._costFilterListData) > 0 then
        self:RefreshStoreData(self._cur_cT)
    end
    self:RefreshTopMoneyDisplay()
end

-- 货币列表按钮点击
function PCTreasurePanel:CostFilterItemClick(eventData)
    local idx = FGUI:GetChildIndex(self.costFilterList,eventData.data)
    self:RefreshStoreData(idx + 1)
end

-- 刷新商品
function PCTreasurePanel:RefreshStoreData(index)
    self._cur_cT = index
    self:CheckSelectedPageItem(self.costFilterList,index - 1)
    self._current_storeData = SL:GetValue("NPC_STORE_DATA_BY_GBC",self._group ,
                                            self._pageValues[self._page],
                                            self._costFilterListData[self._cur_cT])
    self._current_storeData = self:SortStoreItem(self._current_storeData)
    FGUI:Controller_setSelectedIndex(self.ctrl_isHaveStore,table.nums(self._current_storeData) > 0 and 1 or 0)
    FGUI:GList_setNumItems(self.storeList,table.count(self._current_storeData))
end

-- 商品Item点击
function PCTreasurePanel:OnClickStoreItem(eventData)
    local commonItem = FGUI:GetChild(eventData.data,"commonItem")
    if FGUIFunction:PosIsInRectWidget(commonItem,eventData) then
        return
    end

    local data = {}
    local childIdx = FGUI:GetChildIndex(self.storeList, eventData.data)
	local idx = FGUI:GList_childIndexToItemIndex(self.storeList, childIdx)
    data = self._current_storeData[idx + 1]
    local leftCount = -1
    if data.Limitbuy then
        local count = tonumber(string.split(data.Limitbuy,"#")[2])
        leftCount = count
        if data.BuyCount then
            leftCount = count - data.BuyCount
        end
    end

    --点击购买
    if data.Limitbuy ~= nil and leftCount <= 0 then
        SL:ShowSystemTips(string.format(GET_STRING(30000013)))
        return
    end

    local isMoneyEnough,costType,currentMoney = SL:GetValue("NPC_STORE_GET_ENOUGH_COSTTYPE",data.Costtype,data.Nowprice)
    local costTypeName = SL:GetValue("ITEM_DATA",costType).Name

    if not isMoneyEnough then
        SL:ShowSystemTips(string.format(GET_STRING(30000010),costTypeName))
        return
    end
    
    local minCount = 0
	-- 获取所有货币的总和
	local totalMoney = SL:GetValue("NPC_STORTE_GET_TOTAL_MONEY_BY_COSTTYPE",data.Costtype)
    local maxCount = math.floor(totalMoney/data.Nowprice)
    if data.OnceCount then
        local onceCountArray = string.split(data.OnceCount,"#")
        minCount = tonumber(onceCountArray[1]) or 1
        maxCount = math.min(maxCount,tonumber(onceCountArray[2]))
    end
    
    if leftCount > 0 then
        maxCount = math.min(maxCount,leftCount)
    end

    local _data = {}
    _data.dialogType = 1
    _data.title = GET_STRING(30000002)
    _data.itemData = SL:GetValue("ITEM_DATA", data.Itemid)
    _data.minNum = minCount
    _data.maxNum = maxCount
    _data.singlePrice = data.Nowprice
    _data.costType = data.Costtype
    _data.costName = costTypeName
    _data.isShowCount = true
    _data.OverLap = data.Quantity
    _data.btnNames = {GET_STRING(1000),GET_STRING(30000002)}
    _data.btnClicked = function(isOk,num)
        if isOk == 0 then
            FGUI:Close("Common_pc", "PCCommonItemSplitDialog")
        elseif isOk == 1 then
            if SL:GetValue("BAG_IS_FULL", true) then
                return
            end
			
			local isMoneyEnough,costType,currentMoney,costList = SL:GetValue("NPC_STORE_GET_ENOUGH_COSTTYPE",data.Costtype,num * data.Nowprice)
			TreasureShop.ReqBuyDialog(costList,function()
				SL:RequestStoreBuy(data.ID,num,0)
			end)
            FGUI:Close("Common_pc", "PCCommonItemSplitDialog")
        elseif isOk == 2 then
            FGUI:Close("Common_pc", "PCCommonItemSplitDialog")
        end
    end
    FGUIFunction:OpenCommonItemSplitDialog(_data)
end

-- 排序物品
function PCTreasurePanel:SortStoreItem(list)
    -- 筛选出限购已经卖完的物品
    local storeSoldOut = {}
    local storeOther = {}
    table.sort(list,function(a,b) return a.Index < b.Index end)
    for k,data in pairs(list) do
        if data then
            if data.Limitbuy and data.BuyCount then
                local arr = string.split(data.Limitbuy,"#")
                local limitCount = tonumber(arr[2])
                if limitCount - data.BuyCount == 0 then
                    storeSoldOut[#storeSoldOut + 1] = data
                else
                    storeOther[#storeOther + 1] = data
                end
            else
                storeOther[#storeOther + 1] = data
            end
        end
    end

    table.merge(storeOther, storeSoldOut)
    local leafType = self._pageValues and self._page and self._pageValues[self._page]
    storeOther = CloakShopRotateUtil.filterDecorShop(storeOther, leafType)
    return storeOther
end

-- 获取商店配表
function PCTreasurePanel:RefreshData()
    -- 配置表读取
    self._costFilterListData = {}
    self._current_storeData = {}
    FGUI:GList_setNumItems(self.pageList,table.count(self._pages))
end

function PCTreasurePanel:RefreshStore(group)
    -- 成功
    self:CheckSelectedPageItem(self.pageList,self._page-1)
    self._costFilterListData = SL:GetValue("NPC_STORE_DATA_BY_GB",self._group ,self._pageValues[self._page])
    FGUI:GList_setNumItems(self.costFilterList,table.count(self._costFilterListData))
    if table.count(self._costFilterListData) > 0 then
        self:RefreshStoreData(self._cur_cT)
    end
end

-- 购买成功返回
function PCTreasurePanel:RefreshBuyRep(data)
    if data then
        if data.isSuccess ~= 1 then
            SL:ShowSystemTips(GET_STRING(30000039))
            return
        end
        self:RefreshStoreListView()
    end
end

function PCTreasurePanel:RefreshStoreListView()
    self:RefreshStoreData(self._cur_cT)
end

function PCTreasurePanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "Treasure", handler(self, self.RefreshStoreListView))
    SL:RegisterLUAEvent(LUA_EVENT_NPCSTORE_UPDATE, "Treasure", handler(self, self.RepStoreDataUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_NPCSTORE_BUY, "Treasure", handler(self, self.RefreshBuyRep))
    SL:RegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "TreasurePanel",  handler(self,self.OnCurrencyChange))
end

function PCTreasurePanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_NPCSTORE_UPDATE, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_NPCSTORE_BUY, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "TreasurePanel")
end

-- 面板所有按钮点击事件注册
function PCTreasurePanel:InitClickEvent()
    FGUI:setOnClickEvent(self._ui.btn_close,handler(self,self.OnClose))
end

-- 进入
function PCTreasurePanel:Enter(page)
    self:FilterPageList()
    FGUI:GList_setNumItems(self.pageList, table.count(self._pageValues))

    if not page then
        page = 1
    end
    if page > table.count(self._pageValues) then
        page = 1
    end

    self._page = page
    self:RegisterEvent()
    SL:RequestGroupData(0)
    self:RefreshCostListByPage(self._page)
    SL:ComponentAttach(SLDefine.SUIComponentTable.Treasure, self._ui.Node_attach)
    GuideMain.GuideBaiBaoGe = self
end

-- 服务器返回数据
function PCTreasurePanel:RepStoreDataUpdate()
    if table.count(self._pageValues) >= 1 then
        self:RefreshCostListByPage(self._page)
    end
end

function PCTreasurePanel:Exit()
    if self._topMoneyItem then
        ItemUtil:ItemShow_Release(self._topMoneyItem)
        self._topMoneyItem = nil
    end
    SL:ComponentDetach(SLDefine.SUIComponentTable.Treasure)
    self:RemoveEvent()
    FGUIFunction:HideTopCurrency()
    GuideMain.GuideBaiBaoGe = ""
end

-- 关闭面板
function PCTreasurePanel:OnClose()
    self.super.Close(self)
end

-- 销毁
function PCTreasurePanel:Destroy()
end


function PCTreasurePanel:OnCurrencyChange(moneyID, moneyValue)
    moneyID = tonumber(moneyID)
    if moneyID ~= self:GetTopMoneyId() then
        return
    end
    local itemData = SL:GetValue("ITEM_DATA", moneyID)
    local moneyName = itemData and itemData.Name or ""
    local count = moneyValue
    if count == nil then
        count = self:GetMoneyCount(moneyID)
    end
    FGUI:GTextField_setText(self._ui.moneyNum, count .. moneyName)
end


return PCTreasurePanel
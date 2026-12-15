local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local TreasurePanel = class("TreasurePanel", BaseFGUILayout)
local TreasureStoreItem = SL:RequireFile("FGUILayout/TreasureShop/TreasureStoreItem")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local CloakShopRotateUtil = SL:RequireFile("FGUILayout/Common/CloakShopRotateUtil")

-- 新手商店页签：超过等级或转数后整页隐藏（BtLeafType 见 StoreGroup.xls 的 Pages）
local NEWBIE_SHOP_PAGE = 4
local NEWBIE_HIDE_LEVEL = 35
local NEWBIE_HIDE_RELEVEL = 2
local NEWBIE_SHOP_MONEY_ID = 1   -- 新手商店 Costtype=1（银两/金币）
-- 百宝阁：按道具 Itemid 控制显示（等级不够则隐藏，与 Store.xls CondisId 无关，专给客户端用）
local STORE_ITEM_CONDIS = {
    [380003] = 35,   -- 破甲锥
    [380004] = 60,   -- 透骨钉
    [380005] = 80,   -- 奔雷
    [380006] = 100,  -- 紫电
}
-- 门派商店页 BtLeafType（StoreGroup 百宝阁 Pages 里「门派商店」=66）
local GUILD_SHOP_PAGE = 66
local GUILD_SHOP_MIN_LEVEL = 30   -- 门派商店页签：达到该等级才显示
local GUILD_CONTRIB_MONEY_ID = 20
local DEFAULT_TOP_MONEY_ID = 2
local BIND_MONEY_MAP = { [1] = 4, [2] = 5 }   -- 银两→绑定银两，元宝→绑定元宝
local NORMAL_MONEY_MAP = { [4] = 1, [5] = 2 } -- 绑定→普通（Costtype 第一段可能是绑定币，如 "5#2"）
local PREVIEW_MODEL_SCALE = 0.78   -- 百宝阁预览缩放：Tips默认1.2，改小就往下调（0.7~0.9）
-- 初始化
function TreasurePanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)

    self:InitData()
    self:GetAllFGuiData()
    self:InitClickEvent()
    self:InitUI()
    self:InitPreviewPanel()
end

function TreasurePanel:InitData()
    self._group = 0                                                         -- 当前StoreGroup中group字段
    self._page = -1                                                         -- 当前页(store表BtLeafType)
    self._cur_cT = 1                                                       -- 当前货币类型      
    self._pageValues = SL:GetValue("NPC_STORE_PAGES_BY_GROUP",self._group)  -- storeGroup表中PagesName
    self._costFilterListData = {}                                           -- 货币list的数据
    self._current_storeData = {}                                            -- 最终显示的商品信息
    self._pageNames = {}
    self._topMoneyItem = nil

    self._neededNum = 1                                                     -- 购买数量，默认1
    self._maxNum = 999                                                      -- 最大购买数量
    self._minNum = 1                                                        -- 最小购买数量
    self._selectData = nil                                                  -- 当前选中商品数据
    self._selectedStoreIdx = 0                                              -- 当前选中条目下标（默认第一个）
    self._useBindCoin = false                                               -- 是否使用绑定币购买
end

-- 按等级/转数过滤左侧页签（隐藏新手商店整页）
function TreasurePanel:FilterPageList()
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
function TreasurePanel:IsGuildShopPage()
    if not self._pageValues or not self._page or self._page < 1 then
        return false
    end
    return tonumber(self._pageValues[self._page]) == GUILD_SHOP_PAGE
end
-- 当前是否新手商店页（BtLeafType=4，Costtype 为银两）
function TreasurePanel:IsNewbieShopPage()
    if not self._pageValues or not self._page or self._page < 1 then
        return false
    end
    return tonumber(self._pageValues[self._page]) == NEWBIE_SHOP_PAGE
end

-- 顶栏应显示的货币 ID
function TreasurePanel:GetTopMoneyId()
    if self:IsGuildShopPage() then
        return GUILD_CONTRIB_MONEY_ID
    end
    if self:IsNewbieShopPage() then
        return NEWBIE_SHOP_MONEY_ID
    end
    return DEFAULT_TOP_MONEY_ID
end

-- 读取货币数量
function TreasurePanel:GetMoneyCount(moneyId)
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
function TreasurePanel:RefreshTopMoneyDisplay()
    if not self._ui or not self._ui.moneyRoot or not self._ui.moneyNum then
        return
    end
    local moneyId = self:GetTopMoneyId()
    local itemData = SL:GetValue("ITEM_DATA", moneyId)
    if not itemData then
        return
    end
    local count = self:GetMoneyCount(moneyId)
    FGUI:GTextField_setText(self._ui.moneyNum, tostring(count))
    -- 先释放旧图标，避免切页后元宝/贡献图标重叠
    if self._topMoneyItem then
        ItemUtil:ItemShow_Release(self._topMoneyItem)
        self._topMoneyItem = nil
    end
    local extData = {}
    extData.hideTip = false
    extData.itemTipData = itemData
    extData.clickCallback = false
    extData.doubleClickCallback = false
    extData.bgVisible = false
    self._topMoneyItem = ItemUtil:ItemShow_Create(itemData, self._ui.moneyRoot, extData)
    self:RefreshBindMoneyDisplay()
end

-- 获取所有需要用组件和控制器
function TreasurePanel:GetAllFGuiData()
    -- 主面板右边页签
    self.costFilterList = self._ui.costFilterList
    self.pageList = self._ui.pageList
    self.storeList = self._ui.storeList
    self.ctrl_isHaveStore = FGUI:getController(self.component,"isHaveStore")

    self.commonItem = self._ui.commonItem
    self.item_name = self._ui.item_name
    self.item_price = self._ui.item_price
    self.money_type = self._ui.money_type
    self.item_detail = self._ui.item_detail
    self.needed_num = self._ui.needed_num
    self.total_price = self._ui.total_price
    self._ctrl_checkbox = FGUI:getController(self._ui.checkbox, "isSelected")
end

function TreasurePanel:InitUI()
    -- 商品List
    FGUI:GList_setVirtual(self.storeList)
    FGUI:GList_itemRenderer(self.storeList,handler(self,self.StoreListItemRenderer))
    FGUI:GList_setDefaultItem(self.storeList,"ui://p8mjxubrcym74q")
    FGUI:GList_addOnClickItemEvent(self.storeList, handler(self, self.OnClickStoreItem))

    -- costFilter
    FGUI:GList_itemRenderer(self.costFilterList,handler(self,self.CostFilterItemRender))
    FGUI:GList_setDefaultItem(self.costFilterList,"ui://p8mjxubrseb1v6o")
    FGUI:GList_addOnClickItemEvent(self.costFilterList, handler(self, self.CostFilterItemClick))

    -- page
    FGUI:GList_itemRenderer(self.pageList,handler(self,self.PageItemRender))
    FGUI:GList_setDefaultItem(self.pageList,"ui://p8mjxubrbxaz3q")
    FGUI:GList_addOnClickItemEvent(self.pageList, handler(self, self.PageItemClick))

    -- 从配置获取显示的按钮信息  刷新4个按钮
    FGUI:GList_setNumItems(self.pageList,table.count(self._pageValues))
    --充值按钮
    FGUI:setOnClickEvent(self._ui.toTopUp, function()
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "累计充值"}))
        --FGUI:Open("Recharge","RechargePanel")
    end)
    --打开金符界面按钮
    FGUI:setOnClickEvent(self._ui.btn_payjf, function()
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "金符"}))
    end)

    -- 购买数量按钮
    FGUI:setOnClickEvent(self._ui.add_num, handler(self, self.OnAddNum))
    FGUI:setOnClickEvent(self._ui.sub_num, handler(self, self.OnSubNum))
    FGUI:setOnClickEvent(self._ui.max_num, handler(self, self.OnMaxNum))
    FGUI:setOnClickEvent(self._ui.min_num, handler(self, self.OnMinNum))
    FGUI:setOnClickEvent(self._ui.buy_now, handler(self, self.OnBuyNow))
    FGUI:setOnClickEvent(self._ui.checkbox, handler(self, self.OnCheckboxClick))
    FGUI:Controller_setSelectedIndex(self._ctrl_checkbox, self._useBindCoin and 0 or 1)
end

function TreasurePanel:InitPreviewPanel()
    if self._ui.PreviewModel then
        FGUI:setVisible(self._ui.PreviewModel, false)
    end
end

function TreasurePanel:ClearPreviewModel()
    if not self._ui or not self._ui.PreviewModel then
        return
    end
    local modelRoot = FGUI:GetChild(self._ui.PreviewModel, "model_root")
    if modelRoot then
        FGUI:UIModel_clear(modelRoot)
    end
    FGUI:setVisible(self._ui.PreviewModel, false)
end

function TreasurePanel:RefreshPreviewModel(itemData)
    if not self._ui or not self._ui.PreviewModel then
        return
    end

    local modelRoot = FGUI:GetChild(self._ui.PreviewModel, "model_root")
    if not modelRoot then
        return
    end

    FGUI:UIModel_clear(modelRoot)

    if not itemData then
        FGUI:setVisible(self._ui.PreviewModel, false)
        if self._ui.item_detail then
            FGUI:setVisible(self._ui.item_detail, true)
        end
        return
    end

    local groupId = itemData.TipsGroupId or 7
    local groupCfg = SL:GetValue("ITEMTIPS_GROUP_CONFIG", groupId)
    if not groupCfg or groupCfg.Preview ~= 1 then
        FGUI:setVisible(self._ui.PreviewModel, false)
        if self._ui.item_detail then
            FGUI:setVisible(self._ui.item_detail, true)
        end
        return
    end

    local featureData = SL:GetValue("FEATURE")
    local modelID = itemData.Model
    if not featureData or not modelID then
        FGUI:setVisible(self._ui.PreviewModel, false)
        if self._ui.item_detail then
            FGUI:setVisible(self._ui.item_detail, true)
        end
        return
    end

    local pos = SL:GetValue("EQUIP_POS_BY_STDMODE", itemData.StdMode)
    if not pos then
        FGUI:setVisible(self._ui.PreviewModel, false)
        if self._ui.item_detail then
            FGUI:setVisible(self._ui.item_detail, true)
        end
        return
    end

    local appearPos = SL:GetValue("APPEAR_POS_BY_EQUIP_POS", pos)
    if not appearPos or appearPos == -1 then
        FGUI:setVisible(self._ui.PreviewModel, false)
        if self._ui.item_detail then
            FGUI:setVisible(self._ui.item_detail, true)
        end
        return
    end

    local sex = SL:GetValue("SEX")
    local job = SL:GetValue("JOB")
    local cSex = itemData.Gender or 0
    if sex ~= cSex then
        sex = cSex
    end

    local bodyId, weaponId, helmetId, faceId
    local classConfig = SL:GetValue("ROLE_CLASS_CONFIG", job)
    if classConfig then
        bodyId = classConfig.InitModel[1]
        helmetId = classConfig.InitModel[2]
        weaponId = classConfig.InitModel[3]
        faceId = FGUIFunction:GetFaceIDBySex(sex, classConfig)
    end

    local extData = {}
    extData.sex = sex
    extData.job = job
    extData.bodyId = featureData.clothID or bodyId
    extData.weaponId = featureData.weaponID or weaponId
    extData.faceId = faceId
    extData.wingId = featureData.wingID
    extData.helmetId = featureData.helmetID or helmetId
    extData.leftFxId = featureData.leftFxID
    extData.rightFxId = featureData.rightFxID
    extData.chestFxId = featureData.chestFxID
    extData.headFxId = featureData.headFxID
    extData.wingFxId = featureData.wingFxID
    extData.helmetColor = featureData.helmetColor

    if appearPos == 0 then
        extData.bodyId = modelID
    elseif appearPos == 2 then
        extData.weaponId = modelID
    elseif appearPos == 3 then
        extData.wingId = modelID
    elseif appearPos == 4 then
        extData.helmetId = modelID
    end

    FGUI:UIModel_setObjectEulerAngles(modelRoot, nil, 0, 0, 0)
    FGUI:UIModel_addCharacterModel(
        modelRoot,
        extData,
        Vector3.New(0, 0, 0),
        nil,
        Vector3.New(PREVIEW_MODEL_SCALE, PREVIEW_MODEL_SCALE, PREVIEW_MODEL_SCALE)
    )
    FGUI:UIModel_setModelCallback(modelRoot, function(index)
        FGUI:UIModel_playAnimation(modelRoot, index, SLDefine.MODEL_ANIMATION_NAME.ANIM_IDLE, nil, 0)
    end)

    FGUI:setVisible(self._ui.PreviewModel, true)
    if self._ui.item_detail then
        FGUI:setVisible(self._ui.item_detail, false)
    end
end

function TreasurePanel:OnCheckboxClick()
    self._useBindCoin = not self._useBindCoin
    FGUI:Controller_setSelectedIndex(self._ctrl_checkbox, self._useBindCoin and 0 or 1)
    -- 刷新货币图标（绑定/非绑定切换）
    if self._selectData then
        self:RefreshRightDetail(self._selectData, self._selectedStoreIdx)
    else
        FGUI:GList_refreshVirtualList(self.storeList)
    end
end

function TreasurePanel:PageItemRender(idx,cell)
    local index = idx + 1
    local btn_name = FGUI:GetChild(cell,"btn_name")
    if btn_name and self._pageNames then
        FGUI:GTextField_setText(btn_name, self._pageNames[index] or "")
    end
end

function TreasurePanel:CostFilterItemRender(idx,cell)
    local index = idx + 1
    local title = FGUI:GetChild(cell,"title")
    if title then
        FGUI:GTextField_setText(title,SL:GetValue("ITEM_DATA",self._costFilterListData[index]).Name)
    end
end

-- 商品的Item
function TreasurePanel:StoreListItemRenderer(idx,item)
    local data = {}
    data = self._current_storeData[idx + 1]
    TreasureStoreItem:RefreshItemIcon(item,data,self._useBindCoin)

    -- 右侧列：描述（道具增幅/道具介绍）
    local descrip = FGUI:GetChild(item, "descrip")
    if descrip then
        FGUI:GTextField_setUBBEnabled(descrip, true)
        local itemDate = SL:GetValue("ITEM_DATA", data.Itemid)
        FGUI:GTextField_setText(descrip, self:ExtractDescText(itemDate and itemDate.Desc))
    end

    -- 选中效果
    local ctrl = FGUI:getController(item, "isSelected")
    if ctrl then
        ctrl.selectedIndex = (self._selectedStoreIdx == idx) and 0 or 1
    end
end

-- 左边页签选中状态
function TreasurePanel:CheckSelectedPageItem(listComp,idx)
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
function TreasurePanel:PageItemClick(eventData)
    FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)
    local idx = FGUI:GetChildIndex(self.pageList,eventData.data)
    local page = idx + 1
    local leafType = self._pageValues and self._pageValues[page]
    CloakShopRotateUtil.showRotateTipIfDecor(leafType)
    self:RefreshCostListByPage(page)
end

-- 刷新钱币列表
function TreasurePanel:RefreshCostListByPage(page)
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
function TreasurePanel:CostFilterItemClick(eventData)
    local idx = FGUI:GetChildIndex(self.costFilterList,eventData.data)
    self:RefreshStoreData(idx + 1)
end

-- 刷新商品
function TreasurePanel:RefreshStoreData(index)
    self._cur_cT = index
    self:CheckSelectedPageItem(self.costFilterList,index - 1)
    self._current_storeData = SL:GetValue("NPC_STORE_DATA_BY_GBC",self._group ,
                                            self._pageValues[self._page],
                                            self._costFilterListData[self._cur_cT])
    self._current_storeData = self:SortStoreItem(self._current_storeData)

    FGUI:Controller_setSelectedIndex(self.ctrl_isHaveStore,table.nums(self._current_storeData) > 0 and 1 or 0)
    FGUI:GList_setNumItems(self.storeList,table.count(self._current_storeData))

    -- 保持当前选中商品（按商店ID找回），找不到则回退到第一个
    local prevStoreId = self._selectData and self._selectData.ID
    if self._current_storeData and #self._current_storeData > 0 then
        local selIdx = 0
        if prevStoreId then
            for i, v in ipairs(self._current_storeData) do
                if v and v.ID == prevStoreId then
                    selIdx = i - 1
                    break
                end
            end
        end
        self:RefreshRightDetail(self._current_storeData[selIdx + 1], selIdx)
    else
        self._selectData = nil
        self._selectedStoreIdx = 0
        self:ClearPreviewModel()
    end
end

-- 商品Item点击
function TreasurePanel:OnClickStoreItem(eventData)
    local _data = {}
    _data.hideCompare = true
    _data.hideButtons = true
    _data.buyParam = {}
    _data.buyParam.purchaseType = 0 -- groupID

    local data = {}
    local childIdx = FGUI:GetChildIndex(self.storeList, eventData.data)
	local idx = FGUI:GList_childIndexToItemIndex(self.storeList, childIdx)
    data = self._current_storeData[idx + 1]
    _data.itemData = SL:GetValue("ITEM_DATA", data.Itemid)
    local leftCount = -1
    if data.Limitbuy then
        local count = tonumber(string.split(data.Limitbuy,"#")[2])
        leftCount = count
        _data.buyParam.buyCount = count
        if data.BuyCount then
            leftCount = count - data.BuyCount
            _data.buyParam.curBuyCount = data.BuyCount
        end
    end

    -- 商品ID
    _data.buyParam.storeId = data.ID

    local isMoneyEnough,costType,currentMoney = SL:GetValue("NPC_STORE_GET_ENOUGH_COSTTYPE",data.Costtype,data.Nowprice)
    local costTypeName = SL:GetValue("ITEM_DATA",costType).Name

    _data.buyParam.coinId = data.Costtype
    _data.buyParam.price = data.Nowprice
    local minCount = 0
	
	-- 获取所有货币的总和
	local totalMoney = SL:GetValue("NPC_STORTE_GET_TOTAL_MONEY_BY_COSTTYPE",data.Costtype)
    local maxCount = math.floor(totalMoney/data.Nowprice)
    if data.OnceCount then
        local onceCountArray = string.split(data.OnceCount,"#")
        minCount = tonumber(onceCountArray[1]) or 1
        maxCount = math.min(maxCount,tonumber(onceCountArray[2]))
    end
    -- 最小购买数量
    _data.buyParam.minNum = minCount
    if leftCount > 0 then
        maxCount = math.min(maxCount,leftCount)
    end
    -- 最大购买数量
    _data.buyParam.maxNum = maxCount

    -- FGUIFunction:OpenItemTips(_data)

    self:RefreshRightDetail(data, idx)
end

function TreasurePanel:RefreshRightDetail(data, idx)
    self._selectData = data
    self._selectedStoreIdx = idx or 0
    self._neededNum = self._minNum
    local itemData = SL:GetValue("ITEM_DATA", data.Itemid)
    if not itemData then
        self:ClearPreviewModel()
        return
    end

    -- 图标 / 名称 / 价格 / 详情
    ItemUtil:SetItemIconByItemID(self._ui.commonItem, data.Itemid)
    FGUI:GTextField_setText(self._ui.item_name, itemData.Name or "")
    FGUI:GTextField_setText(self._ui.item_price, tostring(data.Nowprice or 0))
    local detailText = FGUI:GetChild(self._ui.item_detail, "detail_text")
    if detailText then
        FGUI:GRichTextField_setUBBEnabled(detailText, true)
        FGUI:GRichTextField_setText(detailText, itemData.Desc or "")
    end

    -- 货币类型图标与"拥有"数量：按当前支付货币（勾选绑定且商品支持时用绑定币）
    local showId = self:GetShowMoneyId(data)
    local isBind = showId ~= nil and NORMAL_MONEY_MAP[showId] ~= nil
    self:SetMoneyIcon(self._ui.money_type,  showId, isBind)
    self:SetMoneyIcon(self._ui.money_type2, showId, isBind)
    self:SetMoneyIcon(self._ui.money_type3, showId, isBind)
    -- property：跟随当前显示的货币（普通/绑定）显示拥有数量
    FGUI:GTextField_setText(self._ui.property, tostring(self:GetMoneyCount(showId)))

    self:RefreshNeededNumUI()
    self:RefreshPreviewModel(itemData)
    FGUI:GList_refreshVirtualList(self.storeList)
end

-- 归一到普通币ID（Costtype 第一段可能是绑定币，如 "5#2"）
function TreasurePanel:GetNormalMoneyId(moneyId)
    moneyId = tonumber(moneyId)
    if not moneyId then return nil end
    return NORMAL_MONEY_MAP[moneyId] or moneyId
end

-- 当前商品实际用于支付/展示的货币ID（勾选绑定且该商品 Costtype 里包含绑定币时返回绑定币ID）
function TreasurePanel:GetShowMoneyId(data)
    if not data or not data.Costtype then return nil end
    local costArr = string.split(data.Costtype, "#")
    local normalId = self:GetNormalMoneyId(costArr[1])
    if not normalId then return nil end
    if self._useBindCoin then
        local bindId = BIND_MONEY_MAP[normalId]
        if bindId then
            -- 只有该商品的 Costtype 里包含绑定币时才允许用绑定币
            for _, v in ipairs(costArr) do
                if tonumber(v) == bindId then
                    return bindId
                end
            end
        end
    end
    return normalId
end

function TreasurePanel:SetMoneyIcon(iconComp, showId, isBind)
    if not iconComp then return end
    if showId then
        local loader = FGUI:GetChild(iconComp, "Loader_icon")
        if loader then
            FGUI:GLoader_setUrl(loader, SL:GetValue("ITEM_ICON_PATH_BY_ITEM_ID", showId))
        end
        local lock = FGUI:GetChild(iconComp, "Image_lock")
        if lock then
            FGUI:setVisible(lock, isBind == true)   -- 勾选绑定且商品支持绑定币时才显示锁
        end
        FGUI:setVisible(iconComp, true)
    else
        FGUI:setVisible(iconComp, false)   -- Costtype 没有这一段就隐藏
    end
end

-- 提取 [道具增幅] 段，否则 [道具介绍] 段，都没有则返回原文（保留颜色标签）
function TreasurePanel:ExtractDescText(desc)
    desc = desc or ""
    local function pick(title)
        local s = string.find(desc, title, 1, true)
        if not s then return nil end
        -- 标题形如 [color=...][道具xxx][/color]，内容从标题的 [/color] 之后开始
        local after = string.sub(desc, s + #title)
        local ce = string.find(after, "[/color]", 1, true)
        local body = ce and string.sub(after, ce + #"[/color]") or after
        -- 截断到下一个 [道具xxx] 标题之前
        local nextPos = string.find(body, "[道具", 1, true)
        if nextPos then body = string.sub(body, 1, nextPos - 1) end
        body = string.gsub(body, "^%s*", "")
        body = string.gsub(body, "%s*$", "")
        return body
    end
    return pick("[道具增幅]") or pick("[道具介绍]") or desc
end

-- 绑定货币图标+数量
function TreasurePanel:RefreshBindMoneyDisplay(count)
    local bindId = BIND_MONEY_MAP[self:GetTopMoneyId()]
    if not bindId then
        FGUI:setVisible(self._ui.moneyRoot_bind, false)
        FGUI:setVisible(self._ui.moneyNum_bind, false)
        return
    end
    FGUI:setVisible(self._ui.moneyRoot_bind, true)
    FGUI:setVisible(self._ui.moneyNum_bind, true)

    -- 图标（复用 MoneyIcon：Loader_icon + Image_lock，锁常显）
    local loader = FGUI:GetChild(self._ui.moneyRoot_bind, "Loader_icon")
    if loader then
        FGUI:GLoader_setUrl(loader, SL:GetValue("ITEM_ICON_PATH_BY_ITEM_ID", bindId))
    end
    local lock = FGUI:GetChild(self._ui.moneyRoot_bind, "Image_lock")
    if lock then
        FGUI:setVisible(lock, true)
    end

    -- 数量（只显示数字）
    if count == nil then
        count = SL:GetValue("ITEM_COUNT", bindId) or 0
    end
    FGUI:GTextField_setText(self._ui.moneyNum_bind, tostring(count))
end

-- 刷新数量与总价
function TreasurePanel:RefreshNeededNumUI()
    if not self._selectData then return end
    FGUI:GTextField_setText(self._ui.needed_num, tostring(self._neededNum))
    local price = tonumber(self._selectData.Nowprice) or 0
    FGUI:GTextField_setText(self._ui.total_price, tostring(price * self._neededNum))
end

-- 加减/最大/最小
function TreasurePanel:OnAddNum()
    if self._neededNum < self._maxNum then
        self._neededNum = self._neededNum + 1
        self:RefreshNeededNumUI()
    end
end

function TreasurePanel:OnSubNum()
    if self._neededNum > self._minNum then
        self._neededNum = self._neededNum - 1
        self:RefreshNeededNumUI()
    end
end

function TreasurePanel:OnMaxNum()
    self._neededNum = self._maxNum
    self:RefreshNeededNumUI()
end

function TreasurePanel:OnMinNum()
    self._neededNum = self._minNum
    self:RefreshNeededNumUI()
end

-- 立即购买
function TreasurePanel:OnBuyNow()
    local data = self._selectData
    if not data then
        SL:ShowSystemTips("请先选择要购买的商品")
        return
    end
    local num = self._neededNum or 1
    if SL:GetValue("BAG_IS_FULL", true) then
        return
    end

    local totalPrice = num * (tonumber(data.Nowprice) or 0)
    -- 勾选绑定币且商品支持时用绑定币支付，否则用普通币（元宝/银两）
    local payId = self:GetShowMoneyId(data)

    -- 只按当前所选货币的余额校验（勾选用绑定币余额，不勾选用普通币余额）
    local myMoney = self:GetMoneyCount(payId)
    if myMoney < totalPrice then
        local payName = SL:GetValue("ITEM_DATA", payId).Name
        SL:ShowSystemTips(string.format(GET_STRING(30000010), payName))
        return
    end

    -- 从引擎给的可用货币列表中筛出当前所选货币，让引擎按它扣款
    local _, _, _, costList = SL:GetValue("NPC_STORE_GET_ENOUGH_COSTTYPE", data.Costtype, totalPrice)
    local picked = {}
    if type(costList) == "table" then
        for _, v in ipairs(costList) do
            if self:CostListEntryId(v) == payId then
                picked[#picked + 1] = v
            end
        end
    end
    if #picked == 0 then
        picked = { payId }   -- 引擎列表里没有该货币时的兜底
    end

    TreasureShop.ReqBuyDialog(picked, function()
        SL:RequestStoreBuy(data.ID, num, 0)
    end)
end

-- 兼容 costList 条目为数字或表的情况，取出货币ID
function TreasurePanel:CostListEntryId(v)
    if type(v) == "number" then
        return v
    end
    if type(v) == "table" then
        return tonumber(v.id or v.ID or v.moneyId or v.coinId or v.CoinId or v[1])
    end
    return tonumber(v)
end

-- 商城商品是否满足 CondisId 显示条件（未填 CondisId 则始终显示）
function TreasurePanel:IsStoreItemVisible(data)
    if not data then
        return false
    end
    local condId = tonumber(data.CondisId) or STORE_ITEM_CONDIS[tonumber(data.Itemid)]
    if not condId or condId <= 0 then
        return true
    end
    local condStr = SL:GetValue("CONDITION_CONTENT", condId)
    if not condStr or condStr == "" then
        -- 条件表读不到时，用等级兜底（Condition 里 35/60/80/100 就是 >= 该等级）
        local playLevel = SL:GetValue("LEVEL") or 0
        return playLevel >= condId
    end
    if string.find(condStr, "|") then
        local parts = string.split(condStr, "|")
        for _, part in ipairs(parts) do
            if SL:GetValue("CONDITION_BY_STRING", part) then
                return true
            end
        end
        return false
    end
    return SL:GetValue("CONDITION_BY_STRING", condStr) == true
end

-- 排序物品
function TreasurePanel:SortStoreItem(list)
    -- 筛选出限购已经卖完的物品
    local storeSoldOut = {}
    local storeOther = {}
    table.sort(list,function(a,b) return a.Index < b.Index end)
    for k,data in pairs(list) do
        if data and self:IsStoreItemVisible(data) then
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
function TreasurePanel:RefreshData()
    -- 配置表读取
    self._costFilterListData = {}
    self._current_storeData = {}
    FGUI:GList_setNumItems(self.pageList,table.count(self._pages))
end

function TreasurePanel:RefreshStore(group)
    -- 成功
    self:CheckSelectedPageItem(self.pageList,self._page-1)
    self._costFilterListData = SL:GetValue("NPC_STORE_DATA_BY_GB",self._group ,self._pageValues[self._page])
    FGUI:GList_setNumItems(self.costFilterList,table.count(self._costFilterListData))
    if table.count(self._costFilterListData) > 0 then
        self:RefreshStoreData(self._cur_cT)
    end
end

-- 购买成功返回
function TreasurePanel:RefreshBuyRep(data)
    if data then
        if data.isSuccess ~= 1 then
            SL:ShowSystemTips(GET_STRING(30000039))
            return
        end
        
        SL:ShowSystemTips("购买成功")
        self:RefreshTopMoneyDisplay()
        self:RefreshStoreListView()
    end
end

function TreasurePanel:RefreshStoreListView()
    self:RefreshStoreData(self._cur_cT)
end

function TreasurePanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "Treasure", handler(self, self.RefreshStoreListView))
    SL:RegisterLUAEvent(LUA_EVENT_NPCSTORE_UPDATE, "Treasure", handler(self, self.RepStoreDataUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_NPCSTORE_BUY, "Treasure", handler(self, self.RefreshBuyRep))
    SL:RegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "TreasurePanel",  handler(self,self.OnCurrencyChange))
end

function TreasurePanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_NPCSTORE_UPDATE, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_NPCSTORE_BUY, "Treasure")
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "TreasurePanel")
end

-- 面板所有按钮点击事件注册
function TreasurePanel:InitClickEvent()
    FGUI:setOnClickEvent(self._ui.btn_close,handler(self,self.OnClose))
end

-- 进入
function TreasurePanel:Enter(page)
    self:FilterPageList()
    FGUI:GList_setNumItems(self.pageList, table.count(self._pageValues))

    if not page then
        page = 1
    end
    if page > table.count(self._pageValues) then
        page = 1
    end

    self._page = page
    self._selectedStoreIdx = 0
    self._useBindCoin = false
    FGUI:Controller_setSelectedIndex(self._ctrl_checkbox, 1)
    self:RegisterEvent()
    self:RefreshCostListByPage(self._page)
    SL:ComponentAttach(SLDefine.SUIComponentTable.Treasure, self._ui.Node_attach)
    GuideMain.GuideBaiBaoGe = self
end

-- 服务器返回数据
function TreasurePanel:RepStoreDataUpdate()
    if table.count(self._pageValues) >= 1 then
        self:RefreshCostListByPage(self._page)
    end
end

function TreasurePanel:Exit()
    if self._topMoneyItem then
        ItemUtil:ItemShow_Release(self._topMoneyItem)
        self._topMoneyItem = nil
    end
    self:ClearPreviewModel()
    SL:ComponentDetach(SLDefine.SUIComponentTable.Treasure)
    self:RemoveEvent()
    FGUIFunction:HideTopCurrency()
    GuideMain.GuideBaiBaoGe = ""
end

-- 关闭面板
function TreasurePanel:OnClose()
    self.super.Close(self)
end

-- 销毁
function TreasurePanel:Destroy()
end

function TreasurePanel:OnCurrencyChange(moneyID, moneyValue)
    moneyID = tonumber(moneyID)
    local topId = self:GetTopMoneyId()

    -- 顶栏普通货币
    if moneyID == topId then
        local count = moneyValue
        if count == nil then
            count = self:GetMoneyCount(moneyID)
        end
        FGUI:GTextField_setText(self._ui.moneyNum, tostring(count))
    end

    -- 顶栏绑定货币
    local bindId = BIND_MONEY_MAP[topId]
    if bindId and moneyID == bindId then
        self:RefreshBindMoneyDisplay(moneyValue)
    end

    -- 右侧 property（跟随当前显示的货币）
    if self._selectData then
        local showId = self:GetShowMoneyId(self._selectData)
        if showId and moneyID == showId then
            FGUI:GTextField_setText(self._ui.property, tostring(self:GetMoneyCount(showId)))
        end
    end
end


return TreasurePanel
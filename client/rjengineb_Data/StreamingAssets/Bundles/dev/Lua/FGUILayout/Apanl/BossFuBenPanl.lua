local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local BossFuBenPanl = class("BossFuBenPanl", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")

local FUBEN_TICKET_ID = 2425
local Boss_FuBen_data = require("game_config/cfgcsv/Boss_FuBen_data")

local BossFuBenData = SL:RequireFile("FGUILayout/Apanl/BossFuBenData")
-- FGUIFunction 为全局表，RequireFile 返回值是 true，不能 local 接收

local MONLIST_DEFAULT_ITEM = "ui://fgihxfyep6qfb6"
local ITEMLIST_DEFAULT_ITEM = "ui://fgihxfyeger552"

function BossFuBenPanl:Create()
    self._createDone = false
    self._pendingEnter = false
    self._monListVirtualized = false
    self._monListUseManual = false
    self._itemListVirtualized = false
    self._itemListUseManual = false

    self._ui = FGUI:ui_delegate(self.component)
    self._dataSubscriptions = {}
    BossFuBenData:RequestFuBenData()

    -- 不用 SetCloseUIWhenClickOutside：关面板后透明挡板会残留，进本后挡技能/背包

    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Apanl", "BossFuBenPanl")
    end)

    if self._ui.monlist then
        FGUI:GList_itemRenderer(self._ui.monlist, handler(self, self.ListViewMonBossRenderer))
        FGUI:GList_setDefaultItem(self._ui.monlist, MONLIST_DEFAULT_ITEM)
        FGUI:GList_addOnClickItemEvent(self._ui.monlist, function(context)
            local index = FGUI:GetIntData(context.data)
            self.LeftIndex = index
            if self.tzindexlist and self.tzindexlist[index] then
                self:GetItemShow()
                self:UpdateCenterInfo()
                self:UpdateTZCount()
            end
        end)
    end

    if self._ui.itemlist then
        FGUI:GList_itemRenderer(self._ui.itemlist, handler(self, self.ListViewItemRenderer))
        FGUI:GList_setDefaultItem(self._ui.itemlist, ITEMLIST_DEFAULT_ITEM)
    end

    self.tanchuangSelected = FGUI:getController(self.component, "tanchuang")
    self.tanchuangPanl = FGUI:ui_delegate(self._ui.panl_tanchuang)

    FGUI:setOnClickEvent(self.tanchuangPanl.n2, function()
        FGUI:Controller_setSelectedIndex(self.tanchuangSelected, 0)
    end)
    FGUI:setOnClickEvent(self.tanchuangPanl.btn_cancel, function()
        FGUI:Controller_setSelectedIndex(self.tanchuangSelected, 0)
    end)

    FGUI:setOnClickEvent(self._ui.btn_jia, function()
        BossFuBenData:Get():SetBBGSelectItemid(FUBEN_TICKET_ID)
        SL:RequestGroupData(0)
    end)

    self._createDone = true
    if self._pendingEnter then
        self._pendingEnter = false
        self:_DoEnter()
    end
end

function BossFuBenPanl:Enter(data)
    self._dataSubscriptions["update_data"] = BossFuBenData:Get():Subscribe("update_data", handler(self, self.OnUpdateData))
    if not self._createDone or not self._ui or not self._ui.monlist then
        self._pendingEnter = true
        return
    end
    self:_DoEnter()
end

function BossFuBenPanl:Refresh(data)
end

function BossFuBenPanl:Exit()
end

function BossFuBenPanl:Destroy()
    self._createDone = false
    self._pendingEnter = false
    for _, token in pairs(self._dataSubscriptions or {}) do
        BossFuBenData:Get():Unsubscribe(token)
    end
    self._dataSubscriptions = {}
    BossFuBenData:Get():SetBBGSelectItemid(0)
    if self._BossModel then
        self:UIModel_Unbind(self._ui.graph_model_boss)
        self._BossModel = nil
    end
end

function BossFuBenPanl:_DoEnter()
    self.tzindexlist = {}
    self.itemshowlist = {}
    self.LeftIndex = 1
    self:RefreshMonList()
    if #self.tzindexlist > 0 and self._ui and self._ui.monlist then
        local obj = FGUI:GetChildAt(self._ui.monlist, 0)
        if obj then
            FGUI:GButton_FireClick(obj, true, true)
        else
            self:GetItemShow()
            self:UpdateCenterInfo()
        end
    end
    self:UpdateTZCount()
end

function BossFuBenPanl:BuildTzIndexList()
    self.tzindexlist = {}
    local playerLevel = SL:GetValue("LEVEL")
    for i = 1, #Boss_FuBen_data do
        local row = Boss_FuBen_data[i]
        if row and row.needLv then
            local minlv, maxlv = row.needLv[1], row.needLv[2]
            if playerLevel >= minlv and playerLevel <= maxlv then
                table.insert(self.tzindexlist, i)
            end
        end
    end
end

function BossFuBenPanl:RefreshMonListManual(count)
    FGUI:GList_removeChildrenToPool(self._ui.monlist)
    for i = 1, count do
        local item = FGUI:GList_addItemFromPool(self._ui.monlist)
        if item then
            pcall(function()
                self:ListViewMonBossRenderer(i - 1, item)
            end)
        end
    end
end

function BossFuBenPanl:RefreshMonList()
    self:BuildTzIndexList()
    if not self._ui or not self._ui.monlist then
        return
    end

    local count = #self.tzindexlist
    if count <= 0 then
        SL:ShowSystemTips("当前等级没有可挑战的首领")
        return
    end

    if not self._monListUseManual then
        local ok, err = pcall(function()
            if not self._monListVirtualized then
                FGUI:GList_setVirtual(self._ui.monlist)
                self._monListVirtualized = true
            end
            FGUI:GList_setNumItems(self._ui.monlist, count)
            FGUI:GList_refreshVirtualList(self._ui.monlist)
        end)
        if ok then
            return
        end
        SL:PrintEx("[BossFuBenPanl] virtual monlist fail: " .. tostring(err))
        self._monListUseManual = true
    end

    self:RefreshMonListManual(count)
end

function BossFuBenPanl:RefreshItemListManual(count)
    FGUI:GList_removeChildrenToPool(self._ui.itemlist)
    for i = 1, count do
        local item = FGUI:GList_addItemFromPool(self._ui.itemlist)
        if item then
            pcall(function()
                self:ListViewItemRenderer(i - 1, item)
            end)
        end
    end
end

function BossFuBenPanl:GetBossInfo()
    self:RefreshMonList()
end

function BossFuBenPanl:GetItemShow()
    self.itemshowlist = {}
    local playerJOB = SL:GetValue("JOB")
    local index = self.tzindexlist and self.tzindexlist[self.LeftIndex]
    if not index or not Boss_FuBen_data[index] then
        return
    end
    for i = 1, #Boss_FuBen_data[index].showItemJob do
        local needJob, itemid = Boss_FuBen_data[index].showItemJob[i][1], Boss_FuBen_data[index].showItemJob[i][2]
        if needJob == 9 or needJob == playerJOB then
            table.insert(self.itemshowlist, itemid)
        end
    end
    if not self._ui or not self._ui.itemlist then
        return
    end

    local count = #self.itemshowlist
    if not self._itemListUseManual then
        local ok, err = pcall(function()
            if not self._itemListVirtualized then
                FGUI:GList_setVirtual(self._ui.itemlist)
                self._itemListVirtualized = true
            end
            FGUI:GList_setNumItems(self._ui.itemlist, count)
            FGUI:GList_refreshVirtualList(self._ui.itemlist)
        end)
        if ok then
            return
        end
        SL:PrintEx("[BossFuBenPanl] virtual itemlist fail: " .. tostring(err))
        self._itemListUseManual = true
    end

    self:RefreshItemListManual(count)
end

function BossFuBenPanl:ListViewMonBossRenderer(idx, item)
    if not item or not self.tzindexlist or not self.tzindexlist[idx + 1] then
        return
    end
    local index = self.tzindexlist[idx + 1]
    local cfg = Boss_FuBen_data[index]
    if not cfg then
        return
    end

    FGUI:SetIntData(item, idx + 1)
    local head = FGUI:GetChild(item, "head")
    if head then
        local headIcon = FGUI:GetChild(head, "Image_head")
        if headIcon then
            local icon = SL:GetValue("MONSTER_ICON", cfg.monidx) or ""
            if icon ~= "" then
                FGUI:GLoader_setUrl(headIcon, icon, nil, true)
            end
        end
    end

    local congig = SL:GetValue("MONSTER_CONFIG", cfg.monidx) or {}
    local name = FGUI:GetChild(item, "name")
    if name and type(FGUIFunction) == "table" and FGUIFunction.ScrollText_setString then
        FGUIFunction:ScrollText_setString(name, congig.ShowName or cfg.monname or congig.Name or "", 1, 0)
    end
    local level = FGUI:GetChild(item, "level")
    if level then
        local lvText = congig.LevelStr or congig.Level or ""
        FGUI:GTextField_setText(level, tostring(lvText))
    end
end

function BossFuBenPanl:ListViewItemRenderer(idx, item)
    if not item or not self.itemshowlist or not self.itemshowlist[idx + 1] then
        return
    end
    local itemData = SL:GetValue("ITEM_DATA", self.itemshowlist[idx + 1])
    if not itemData then
        return
    end
    FGUI:SetIntData(item, idx + 1)
    local extData = {
        hideTip = false,
        itemTipData = itemData,
        clickCallback = false,
        doubleClickCallback = true,
        bgVisible = true,
    }
    local itemobj = ItemUtil:ItemShow_Create(itemData, item, extData)
    if itemobj and itemobj.hideArrow then
        itemobj:hideArrow()
    end
end

function BossFuBenPanl:UpdateTZCount()
    local index = self.tzindexlist and self.tzindexlist[self.LeftIndex]
    if not index or not Boss_FuBen_data[index] then
        return
    end
    local itemnum = SL:GetValue("ITEMCOUNT", FUBEN_TICKET_ID)
    local itemData = SL:GetValue("ITEM_DATA", FUBEN_TICKET_ID)
    local itemName = itemData and itemData.Name or "桃木枝"
    local str = "进入消耗：<font color='#ff0000'>" .. itemName .. " x1</font><br>"
    str = str .. "背包数量：<font color='#00FF36'>" .. itemnum .. "</font><br>"
    str = str .. "推荐防御力：<font color='#ff0000'>" .. Boss_FuBen_data[index].needfy .. "</font>"
    FGUI:GRichTextField_setText(self._ui.tzinfo, str)
    FGUI:Controller_setSelectedIndex(self.tanchuangSelected, 0)
    FGUI:setOnClickEvent(self._ui.entermap, function()
        local bossIndex = self.tzindexlist and self.tzindexlist[self.LeftIndex]
        if not bossIndex then
            SL:ShowSystemTips("请先在左侧选择挑战首领")
            return
        end
        local curItemNum = SL:GetValue("ITEMCOUNT", FUBEN_TICKET_ID)
        if curItemNum > 0 then
            if type(FGUIFunction) == "table" and FGUIFunction.CloseQuickSellRelatedPanels then
                FGUIFunction:CloseQuickSellRelatedPanels()
            end
            FGUI:Close("Apanl", "BossFuBenPanl")
            BossFuBenData:Get():RequestCreatFuBenMap(bossIndex)
        else
            FGUI:Controller_setSelectedIndex(self.tanchuangSelected, 1)
            FGUI:setOnClickEvent(self.tanchuangPanl.btn_ok, function()
                BossFuBenData:Get():SetBBGSelectItemid(FUBEN_TICKET_ID)
                SL:RequestGroupData(0)
                FGUI:Close("Apanl", "BossFuBenPanl")
            end)
            FGUI:GTextField_setText(self.tanchuangPanl.text, "缺少" .. itemName .. "，是否前往购买？")
        end
    end)
end

function BossFuBenPanl:UpdateCenterInfo()
    local index = self.tzindexlist and self.tzindexlist[self.LeftIndex]
    if not index or not Boss_FuBen_data[index] then
        return
    end
    local congig = SL:GetValue("MONSTER_CONFIG", Boss_FuBen_data[index].monidx) or {}
    FGUI:GTextField_setText(self._ui.bossname, congig.ShowName or Boss_FuBen_data[index].monname or congig.Name or "")
    if self._BossModel then
        self:UIModel_Unbind(self._ui.graph_model_boss)
    end
    self._BossModel = self:UIModel_Bind(self._ui.graph_model_boss)
    self._modelIndex = FGUI:UIModel_addLegoModel(
        self._BossModel,
        congig.Model,
        nil,
        nil,
        Vector3.one * Boss_FuBen_data[index].Model_Scale
    )
end

function BossFuBenPanl:OnUpdateData(data)
    self:UpdateTZCount()
end

return BossFuBenPanl

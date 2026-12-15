local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local JewelryCraftPanel = class("JewelryCraftPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local JewelryCraftPanelController = SL:RequireFile("FGUILayout/Disassemble/JewelryCraftPanelController")

local controller = nil

function JewelryCraftPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "JewelryCraftPanel")
    end)
    if not controller then
        controller = JewelryCraftPanelController.new()
        controller:Init(self)
    end
    controller.view = self
end

function JewelryCraftPanel:Enter(initData)
    initData = initData or {}
    self._viewAlive = true
    self._ui = FGUI:ui_delegate(self.component)
    if controller then
        controller.view = self
    end
    local openTab = tonumber(initData.openTab) or 0
    self.tabModeCtrl = FGUI:getController(self.component, "tabMode")
    self:RefreshRightRefs()
    if self.rightbg and self.rightbg.btn_help then
        FGUI:setOnClickEvent(self.rightbg.btn_help, function()
            local GameIntroPanl = SL:RequireFile("FGUILayout/A_TipRoleDie/GameIntroPanl")
            GameIntroPanl.Open(9)
        end)
    end
    self:InitRightPageTabs()
    FGUI:GList_setSelectedIndex(self._ui.List_Page, openTab)
    FGUI:GList_addOnClickItemEvent(self._ui.List_Page, function()
        local index = FGUI:GList_getSelectedIndex(self._ui.List_Page)
        controller:OnTabClick(index)
    end)
    if self.rightbg and self.rightbg.qhbtn then
        FGUI:setOnClickEvent(self.rightbg.qhbtn, function()
            controller:OnConfirmClick()
        end)
    end
    if self.xzequip_ui and self.xzequip_ui.closeitembtn then
        FGUI:setOnClickEvent(self.xzequip_ui.closeitembtn, function()
            controller:ClearSelectedEquip()
        end)
    end
    if self.jgRightbg then
        if self.jgRightbg.qhbtn then
            FGUI:setOnClickEvent(self.jgRightbg.qhbtn, function()
                controller:OnJgConfirmClick()
            end)
        end
        if self.jgRightbg.btn_clear then
            FGUI:setOnClickEvent(self.jgRightbg.btn_clear, function()
                controller:JgClearAll()
            end)
        end
        if self.jgRightbg.ischeck then
            FGUI:setOnClickEvent(self.jgRightbg.ischeck, function()
                controller:OnJgYuanbaoCheckClick()
            end)
        end
        if self.jgRightbg.chk_reinsert then
            FGUI:setOnClickEvent(self.jgRightbg.chk_reinsert, function()
                controller:OnJgReinsertClick()
            end)
        end
        if self.jgRightbg.chk_protect then
            FGUI:setOnClickEvent(self.jgRightbg.chk_protect, function()
                controller:OnJgProtectClick()
            end)
        end
        self:InitJgPanelUI()
        self:InitJgSlotCloseButtons()
    end
    controller:Enter(openTab)
end

function JewelryCraftPanel:Exit()
    self._viewAlive = false
    if controller and controller.OnPanelExit then
        controller:OnPanelExit()
    end
end

function JewelryCraftPanel:IsViewAlive()
    return self._viewAlive == true
end

function JewelryCraftPanel:RefreshRightRefs()
    if not self._ui then
        return
    end
    if self._ui.panl_hc then
        self.rightbg = FGUI:ui_delegate(self._ui.panl_hc)
        self.xzequip_comp = self.rightbg.xzequip
        self.xzequip_ui = self.xzequip_comp and FGUI:ui_delegate(self.xzequip_comp) or nil
        self.xz_frag_comp = self.rightbg.xz_frag
        self.xz_frag_ui = self.xz_frag_comp and FGUI:ui_delegate(self.xz_frag_comp) or nil
        self.xz_result_comp = self.rightbg.xz_result
        self.xz_result_ui = self.xz_result_comp and FGUI:ui_delegate(self.xz_result_comp) or nil
    end
    if self._ui.panl_jg then
        self.jgRightbg = FGUI:ui_delegate(self._ui.panl_jg)
        self.jg_xzequip_comp = self.jgRightbg.xzequip
        self.jg_xzequip = self.jg_xzequip_comp and FGUI:ui_delegate(self.jg_xzequip_comp) or nil
        self.jg_xzitem1 = self.jgRightbg.xzitem1 and FGUI:ui_delegate(self.jgRightbg.xzitem1) or nil
        self.jg_xzitem2 = self.jgRightbg.xzitem2 and FGUI:ui_delegate(self.jgRightbg.xzitem2) or nil
        self.jg_xzqhitem1 = self.jgRightbg.xzqhitem1 and FGUI:ui_delegate(self.jgRightbg.xzqhitem1) or nil
        self.jg_xzqhitem2 = self.jgRightbg.xzqhitem2 and FGUI:ui_delegate(self.jgRightbg.xzqhitem2) or nil
        self.jg_xzqhitem3 = self.jgRightbg.xzqhitem3 and FGUI:ui_delegate(self.jgRightbg.xzqhitem3) or nil
        if self.jgRightbg.ischeck then
            self.jgCheckCtrl = FGUI:getController(self.jgRightbg.ischeck, "isSelected")
        end
        if self.jgRightbg.chk_reinsert then
            self.jgReinsertCtrl = FGUI:getController(self.jgRightbg.chk_reinsert, "isSelected")
        end
        if self.jgRightbg.chk_protect then
            self.jgProtectCtrl = FGUI:getController(self.jgRightbg.chk_protect, "isSelected")
        end
    end
end

function JewelryCraftPanel:InitJgPanelUI()
    if not self.jgRightbg then
        return
    end
    if self.jgRightbg.qhbtn then
        FGUI:GButton_setTitle(self.jgRightbg.qhbtn, "加 工")
    end
end

function JewelryCraftPanel:JgSetSlotCloseVisible(slotUi, visible)
    if slotUi and slotUi.closeitembtn then
        FGUI:setVisible(slotUi.closeitembtn, visible == true)
    end
end

function JewelryCraftPanel:InitJgSlotCloseButtons()
    if not self.jg_xzequip or not self.jg_xzequip.closeitembtn then
        return
    end
    FGUI:setOnClickEvent(self.jg_xzequip.closeitembtn, function()
        controller:JgClearEquipOnly()
    end)
    if self.jg_xzitem1 and self.jg_xzitem1.closeitembtn then
        FGUI:setOnClickEvent(self.jg_xzitem1.closeitembtn, function()
            controller:JgClearLuckyItem()
        end)
    end
    if self.jg_xzitem2 and self.jg_xzitem2.closeitembtn then
        FGUI:setOnClickEvent(self.jg_xzitem2.closeitembtn, function()
            controller:JgClearProtectItem()
        end)
    end
    local function bindStoneClose(slotUi)
        if slotUi and slotUi.closeitembtn then
            FGUI:setOnClickEvent(slotUi.closeitembtn, function()
                controller:JgClearStoneSlots()
            end)
        end
    end
    bindStoneClose(self.jg_xzqhitem1)
    bindStoneClose(self.jg_xzqhitem2)
    bindStoneClose(self.jg_xzqhitem3)
end

function JewelryCraftPanel:InitRightPageTabs()
    local pages = { "合成", "升级", "加工" }
    if not self._ui or not self._ui.List_Page then
        return
    end
    for i = 1, #pages do
        local obj = FGUI:GetChildAt(self._ui.List_Page, i - 1)
        if obj then
            FGUI:GButton_setTitle(obj, pages[i])
        end
    end
end

function JewelryCraftPanel:InitTypeButtons()
    self.typeBtns = {
        self.rightbg.btn_type1,
        self.rightbg.btn_type2,
        self.rightbg.btn_type3,
    }
    for i = 1, #self.typeBtns do
        local btn = self.typeBtns[i]
        if btn then
            FGUI:setOnClickEvent(btn, function()
                controller:OnTypeClick(i)
            end)
        end
    end
    self:UpdateTypeButtonSelected(1)
end

function JewelryCraftPanel:UpdateTypeButtonSelected(index)
    if not self.typeBtns then
        return
    end
    for i = 1, #self.typeBtns do
        local btn = self.typeBtns[i]
        if btn then
            FGUI:GButton_setSelected(btn, i == index)
        end
    end
end

function JewelryCraftPanel:SwitchTab(index)
    if self.tabModeCtrl then
        FGUI:Controller_setSelectedIndex(self.tabModeCtrl, index)
    end
end

function JewelryCraftPanel:InitBagList()
    if not self._ui or not self._ui.List_bag then
        return
    end
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.BagListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        controller:OnBagItemSelect(FGUI:GetIntData(itemRoot))
    end)
    self:RefreshBagList()
end

function JewelryCraftPanel:BagListItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    local bagData = controller:GetBagData(idx + 1)
    if bagData then
        ItemUtil:ItemShow_Create(bagData, itemRoot, {
            hideTip = true,
            itemTipData = bagData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
    end
end

function JewelryCraftPanel:RefreshBagList()
    if not self:IsViewAlive() or not self.ListBag then
        return
    end
    local n = controller:GetBagCount()
    local numItems = (n <= 49 and 56 or n + 7)
    FGUI:GList_setNumItems(self.ListBag, numItems)
    -- List_bag 非虚拟列表，数量不变时引擎不会重绘，需每次手动刷新格子
    for i = 0, numItems - 1 do
        local item = FGUI:GetChildAt(self.ListBag, i)
        if item then
            self:BagListItemRenderer(i, item)
        end
    end
end

function JewelryCraftPanel:SetEquipSlotVisible(visible)
    if self.rightbg.lbl_equip then
        FGUI:setVisible(self.rightbg.lbl_equip, visible)
    end
    if self.xzequip_comp then
        FGUI:setVisible(self.xzequip_comp, visible)
    end
end

function JewelryCraftPanel:ShowStaticItem(slotComp, slotUi, itemId)
    if not self:IsViewAlive() then
        return
    end
    if not slotUi or not slotUi.itemRoot then
        return
    end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    local itemData = SL:GetValue("ITEM_DATA", itemId)
    if itemData then
        ItemUtil:ItemShow_Create(itemData, slotUi.itemRoot, {
            hideTip = false,
            itemTipData = itemData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
        local c2 = slotComp and FGUI:getController(slotComp, "c2")
        if c2 then
            FGUI:Controller_setSelectedIndex(c2, 1)
        end
        if slotUi.closeitembtn then
            FGUI:setVisible(slotUi.closeitembtn, false)
        end
    end
end

function JewelryCraftPanel:ShowFragPreview(fragId, ownCount, needCount)
    self:ShowStaticItem(self.xz_frag_comp, self.xz_frag_ui, fragId)
    if self.xz_frag_ui and self.xz_frag_ui.num then
        local color = ownCount >= needCount and "#00ff00" or "#ff3300"
        FGUI:GTextField_setText(self.xz_frag_ui.num, ownCount .. "/" .. needCount)
        FGUI:GTextField_setColor(self.xz_frag_ui.num, color)
    end
end

function JewelryCraftPanel:ShowResultPreview(itemId)
    self:ShowStaticItem(self.xz_result_comp, self.xz_result_ui, itemId)
end

function JewelryCraftPanel:ResetSlot(slotComp, slotUi)
    if not slotUi then
        return
    end
    if slotUi.itemRoot and FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    local c2 = slotComp and FGUI:getController(slotComp, "c2")
    if c2 then
        FGUI:Controller_setSelectedIndex(c2, 0)
    end
    if slotUi.closeitembtn then
        FGUI:setVisible(slotUi.closeitembtn, false)
    end
end

function JewelryCraftPanel:ShowSelectedEquip(itemData)
    if not self.xzequip_ui then
        return
    end
    if FGUI:GetChildCount(self.xzequip_ui.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip_ui.itemRoot, 0, true)
    end
    if itemData then
        ItemUtil:ItemShow_Create(itemData, self.xzequip_ui.itemRoot, {
            hideTip = false,
            itemTipData = itemData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
        local c2 = FGUI:getController(self.xzequip_comp, "c2")
        if c2 then
            FGUI:Controller_setSelectedIndex(c2, 1)
        end
        if self.xzequip_ui.closeitembtn then
            FGUI:setVisible(self.xzequip_ui.closeitembtn, true)
        end
    end
end

function JewelryCraftPanel:HideSelectedEquip()
    self:ResetSlot(self.xzequip_comp, self.xzequip_ui)
end

function JewelryCraftPanel:SetCostText(txt)
    if self.rightbg and self.rightbg.txt_cost then
        FGUI:GTextField_setText(self.rightbg.txt_cost, txt)
    end
end

function JewelryCraftPanel:SetConfirmTitle(title)
    if self.rightbg and self.rightbg.qhbtn then
        FGUI:GButton_setTitle(self.rightbg.qhbtn, title)
    end
end

function JewelryCraftPanel:SetPanelTitle(title)
    if self._ui and self._ui.n4 then
        FGUI:GTextField_setText(self._ui.n4, title or "首饰合成")
    end
end

function JewelryCraftPanel:JgShowItemOnRoot(slotUi, itemData, itemId)
    if not slotUi or not slotUi.itemRoot then
        return
    end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    local data = itemData
    if not data and itemId then
        data = SL:GetValue("ITEM_DATA", itemId)
    end
    if not data then
        return
    end
    ItemUtil:ItemShow_Create(data, slotUi.itemRoot, {
        hideTip = false,
        itemTipData = data,
        clickCallback = false,
        doubleClickCallback = false,
        bgVisible = false,
    })
    FGUI:setVisible(slotUi.itemRoot, true)
    self:JgSetSlotCloseVisible(slotUi, true)
end

function JewelryCraftPanel:JgClearSlot(slotUi, hideRoot)
    if not slotUi or not slotUi.itemRoot then
        return
    end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    if slotUi.num then
        FGUI:GTextField_setText(slotUi.num, "")
    end
    if hideRoot ~= false and slotUi.itemRoot then
        FGUI:setVisible(slotUi.itemRoot, false)
    end
    self:JgSetSlotCloseVisible(slotUi, false)
end

function JewelryCraftPanel:JgSetCostVisible(visible, costText)
    if not self.jgRightbg then
        return
    end
    if self.jgRightbg.costfont2 then
        FGUI:setVisible(self.jgRightbg.costfont2, visible)
        if costText then
            FGUI:GTextField_setText(self.jgRightbg.costfont2, costText)
        end
    end
    if self.jgRightbg.costitem1 then
        FGUI:setVisible(self.jgRightbg.costitem1, visible)
        if visible then
            local yl = SL:GetValue("ITEM_DATA", 1)
            if yl then
                ItemUtil:ItemShow_Create(yl, self.jgRightbg.costitem1, {
                    hideTip = false,
                    itemTipData = {},
                    clickCallback = false,
                    doubleClickCallback = false,
                    bgVisible = false,
                })
            end
        end
    end
end

function JewelryCraftPanel:JgSetSuccText(addText, warnText)
    if self.jgRightbg and self.jgRightbg.costfont3 then
        FGUI:GTextField_setText(self.jgRightbg.costfont3, addText or "成功率加成：0%")
    end
    if self.jgRightbg and self.jgRightbg.costfont4 then
        FGUI:GTextField_setText(self.jgRightbg.costfont4, warnText or "")
    end
end

return JewelryCraftPanel

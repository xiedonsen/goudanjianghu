local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local KaiTianPanel = class("KaiTianPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local KaiTianPanelController = SL:RequireFile("FGUILayout/Disassemble/KaiTianPanelController")

local controller = nil
local SLOT_NAMES = { "孔1 100%", "孔2 70%", "孔3 45%", "孔4 45%" }

local function safeSetVisible(obj, visible)
    if not obj then
        return
    end
    pcall(function()
        FGUI:setVisible(obj, visible)
    end)
end

local function safeUiCall(fn)
    if not fn then
        return
    end
    pcall(fn)
end

function KaiTianPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "KaiTianPanel")
    end)
    controller = KaiTianPanelController.new()
    controller:Init(self)
end

function KaiTianPanel:Enter()
    self._viewAlive = true
    self.rightbg = FGUI:ui_delegate(self._ui.panl_kaitian)
    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)
    self.xz_lucky_ui = FGUI:ui_delegate(self.rightbg.xz_lucky)
    self.xz_stone_ui = FGUI:ui_delegate(self.rightbg.xz_stone)
    self.checkBoxIsSelected = FGUI:getController(self.rightbg.ischeck, "isSelected")
    self.slotBtns = {
        self.rightbg.btn_slot1,
        self.rightbg.btn_slot2,
        self.rightbg.btn_slot3,
        self.rightbg.btn_slot4,
    }
    FGUI:setOnClickEvent(self.rightbg.qhbtn, function()
        controller:OnConfirmClick()
    end)
    FGUI:setOnClickEvent(self.xzequip.closeitembtn, function()
        controller:ClearSelection()
    end)
    for i = 1, 4 do
        FGUI:setOnClickEvent(self.slotBtns[i], function()
            controller:OnSlotClick(i - 1)
        end)
        FGUI:GButton_setTitle(self.slotBtns[i], SLOT_NAMES[i])
    end
    local function bindMatSlotClick(slotComp, slotUi, pickFn)
        if slotComp then
            FGUI:setOpaque(slotComp, true)
            FGUI:setOnClickEvent(slotComp, pickFn)
        end
        if slotUi and slotUi.itemRoot then
            FGUI:setOnClickEvent(slotUi.itemRoot, pickFn)
        end
    end
    bindMatSlotClick(self.rightbg.xz_lucky, self.xz_lucky_ui, function()
        controller:BeginPickLucky()
    end)
    bindMatSlotClick(self.rightbg.xz_stone, self.xz_stone_ui, function()
        controller:BeginPickStone()
    end)
    FGUI:setOnClickEvent(self.rightbg.ischeck, function()
        controller:OnYuanbaoCheckClick()
    end)
    controller:Enter()
end

function KaiTianPanel:Exit()
    self._viewAlive = false
    if controller then
        controller:OnPanelExit()
    end
end

function KaiTianPanel:IsViewAlive()
    return self._viewAlive == true
end

function KaiTianPanel:InitBagList()
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.BagListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        controller:OnBagItemSelect(FGUI:GetIntData(itemRoot))
    end)
    self:RefreshBagList()
end

function KaiTianPanel:BagListItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    local data = controller:GetBagData(idx + 1)
    if data then
        local itemobj = ItemUtil:ItemShow_Create(data, itemRoot, {
            hideTip = true,
            itemTipData = data,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
        if itemobj and itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

function KaiTianPanel:RefreshBagList()
    if not self:IsViewAlive() or not self.ListBag then
        return
    end
    local n = controller:GetBagCount()
    safeUiCall(function()
        FGUI:GList_setNumItems(self.ListBag, (n <= 49 and 56 or n + 7))
    end)
end

function KaiTianPanel:RefreshBagListOnly()
    self:RefreshBagList()
end

function KaiTianPanel:ShowItemOnRoot(itemData, root, extOpts)
    if not root then
        return
    end
    safeUiCall(function()
        if FGUI:GetChildCount(root) > 0 then
            FGUI:RemoveChildAt(root, 0, true)
        end
    end)
    if itemData then
        extOpts = extOpts or {}
        local itemobj = ItemUtil:ItemShow_Create(itemData, root, {
            hideTip = extOpts.hideTip ~= false,
            itemTipData = itemData,
            clickCallback = extOpts.clickCallback or false,
            doubleClickCallback = false,
            bgVisible = false,
        })
        if itemobj and itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

function KaiTianPanel:ShowSelectedEquip(itemData)
    self:ShowItemOnRoot(itemData, self.xzequip.itemRoot, { hideTip = false })
    safeSetVisible(self.rightbg and self.rightbg.xzequip, true)
    safeSetVisible(self.xzequip and self.xzequip.closeitembtn, true)
end

function KaiTianPanel:HideSelectedEquip()
    self:ShowItemOnRoot(nil, self.xzequip and self.xzequip.itemRoot)
    safeSetVisible(self.rightbg and self.rightbg.xzequip, false)
    safeSetVisible(self.xzequip and self.xzequip.closeitembtn, false)
end

function KaiTianPanel:ShowLuckyItem(itemData)
    if not self.xz_lucky_ui or not self.xz_lucky_ui.itemRoot then
        return
    end
    self:ShowItemOnRoot(itemData, self.xz_lucky_ui.itemRoot, {
        clickCallback = function()
            controller:BeginPickLucky()
        end,
    })
end

function KaiTianPanel:ShowStoneItem(itemData)
    if not self.xz_stone_ui or not self.xz_stone_ui.itemRoot then
        return
    end
    self:ShowItemOnRoot(itemData, self.xz_stone_ui.itemRoot, {
        clickCallback = function()
            controller:BeginPickStone()
        end,
    })
end

function KaiTianPanel:ClearLuckyItem()
    if not self.xz_lucky_ui or not self.xz_lucky_ui.itemRoot then
        return
    end
    self:ShowItemOnRoot(nil, self.xz_lucky_ui.itemRoot)
end

function KaiTianPanel:ClearStoneItem()
    if not self.xz_stone_ui or not self.xz_stone_ui.itemRoot then
        return
    end
    self:ShowItemOnRoot(nil, self.xz_stone_ui.itemRoot)
end

function KaiTianPanel:RefreshSlotButtons(hcnum, selIdx)
    if not self:IsViewAlive() or not self.slotBtns then
        return
    end
    hcnum = hcnum or 0
    selIdx = selIdx or -1
    for i = 1, 4 do
        local btn = self.slotBtns[i]
        if btn then
            local canUse = i <= hcnum
            local canUseCtrl = FGUI:getController(btn, "canUse")
            if canUseCtrl then
                FGUI:Controller_setSelectedIndex(canUseCtrl, canUse and 1 or 0)
            end
            local selCtrl = FGUI:getController(btn, "isSelected")
            if selCtrl then
                local selected = canUse and (selIdx == i - 1)
                FGUI:Controller_setSelectedIndex(selCtrl, selected and 1 or 0)
            end
        end
    end
end

function KaiTianPanel:RefreshSlotSelect(slotIdx)
    local itemData = controller:GetSelectedEquipData()
    self:RefreshSlotButtons(controller:GetHcNum(itemData), slotIdx)
end

return KaiTianPanel

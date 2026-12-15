local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local FuYuJieChuPanel = class("FuYuJieChuPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local FuYuJieChuPanelController = SL:RequireFile("FGUILayout/Disassemble/FuYuJieChuPanelController")

local controller = nil

local function safeSetVisible(obj, visible)
    if not obj then
        return
    end
    pcall(function()
        FGUI:setVisible(obj, visible)
    end)
end

function FuYuJieChuPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "FuYuJieChuPanel")
    end)
    controller = FuYuJieChuPanelController.new()
    controller:Init(self)
end

function FuYuJieChuPanel:HideExtraWidgets()
    local rb = self.rightbg
    if not rb then
        return
    end
    safeSetVisible(rb.xz_lucky, false)
    safeSetVisible(rb.xz_stone, false)
    safeSetVisible(rb.ischeck, false)
    safeSetVisible(rb.costitem1, false)
    safeSetVisible(rb.costfont1, false)
    safeSetVisible(rb.costfont2, false)
    for i = 1, 4 do
        safeSetVisible(rb["btn_slot" .. i], false)
    end
end

function FuYuJieChuPanel:Enter()
    self._viewAlive = true
    self.rightbg = FGUI:ui_delegate(self._ui.panl_kaitian)
    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)
    self:HideExtraWidgets()
    FGUI:setOnClickEvent(self.rightbg.qhbtn, function()
        controller:OnConfirmClick()
    end)
    FGUI:setOnClickEvent(self.xzequip.closeitembtn, function()
        controller:ClearSelection()
    end)
    controller:Enter()
end

function FuYuJieChuPanel:Exit()
    self._viewAlive = false
    if controller then
        controller:OnPanelExit()
    end
end

function FuYuJieChuPanel:IsViewAlive()
    return self._viewAlive == true
end

function FuYuJieChuPanel:InitBagList()
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.BagListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        controller:OnBagItemSelect(FGUI:GetIntData(itemRoot))
    end)
    self:RefreshBagList()
end

function FuYuJieChuPanel:BagListItemRenderer(idx, item)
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

function FuYuJieChuPanel:RefreshBagList()
    if not self:IsViewAlive() or not self.ListBag then
        return
    end
    local n = controller:GetBagCount()
    pcall(function()
        FGUI:GList_setNumItems(self.ListBag, (n <= 49 and 56 or n + 7))
        FGUI:GList_refreshVirtualList(self.ListBag)
    end)
end

function FuYuJieChuPanel:RefreshBagListOnly()
    self:RefreshBagList()
end

function FuYuJieChuPanel:ShowSelectedEquip(itemData)
    if not self.xzequip or not self.xzequip.itemRoot then
        return
    end
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    if itemData then
        ItemUtil:ItemShow_Create(itemData, self.xzequip.itemRoot, {
            hideTip = false,
            itemTipData = itemData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
    end
    safeSetVisible(self.rightbg.xzequip, true)
    safeSetVisible(self.xzequip.closeitembtn, true)
end

function FuYuJieChuPanel:HideSelectedEquip()
    if self.xzequip and self.xzequip.itemRoot and FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    safeSetVisible(self.rightbg and self.rightbg.xzequip, false)
    safeSetVisible(self.xzequip and self.xzequip.closeitembtn, false)
end

return FuYuJieChuPanel
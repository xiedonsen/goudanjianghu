local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local EquipInheritPanel = class("EquipInheritPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local EquipInheritPanelController = SL:RequireFile("FGUILayout/Disassemble/EquipInheritPanelController")

local controller = nil

function EquipInheritPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "EquipInheritPanel")
    end)
    -- 与首饰一致：controller 只创建一次，避免重复 RegisterNetMsg
    if not controller then
        controller = EquipInheritPanelController.new()
        controller:Init(self)
    end
    controller.view = self
end
function EquipInheritPanel:RefreshSlotRefs()
    if not self._ui or not self._ui.panl_hc then return end
    self.rightbg = FGUI:ui_delegate(self._ui.panl_hc)
    self.srcSlotComp = self.rightbg.xzequip
    self.xzequip_src = self.srcSlotComp and FGUI:ui_delegate(self.srcSlotComp) or nil
    self.dstSlotComp = self.rightbg.xzequip_dst
    self.xzequip_dst = self.dstSlotComp and FGUI:ui_delegate(self.dstSlotComp) or nil
    self:EnsureSlotVisible(self.srcSlotComp, self.xzequip_src)
    self:EnsureSlotVisible(self.dstSlotComp, self.xzequip_dst)
end

function EquipInheritPanel:Enter()
    self._viewAlive = true
    self._bagClickBound = false
    -- 与首饰一致：每次进入都重新绑定界面，避免关开后 ListBag 指向已销毁节点
    self._ui = FGUI:ui_delegate(self.component)
    if controller then
        controller.view = self
    end
    self:RefreshSlotRefs()
    FGUI:setOnClickEvent(self.rightbg.qhbtn, function()
        controller:OnInheritClick()
    end)
    FGUI:GButton_setTitle(self.rightbg.qhbtn, "继承")
    FGUI:setOnClickEvent(self.xzequip_src.closeitembtn, function()
        controller:ClearSrc()
    end)
    if self.xzequip_dst and self.xzequip_dst.closeitembtn then
        FGUI:setOnClickEvent(self.xzequip_dst.closeitembtn, function()
            controller:ClearDst()
        end)
    end
    controller:Enter()
end

function EquipInheritPanel:Exit()
    self._viewAlive = false
    if controller and controller.OnPanelExit then
        controller:OnPanelExit()
    end
end

function EquipInheritPanel:IsViewAlive()
    return self._viewAlive == true
end









function EquipInheritPanel:InitBagList()
    if not self._ui or not self._ui.List_bag then
        return
    end
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.BagListItemRenderer))
    if not self._bagClickBound then
        FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
            local itemRoot = FGUI:GetChild(context.data, "itemRoot")
            if itemRoot then
                controller:OnBagItemSelect(FGUI:GetIntData(itemRoot))
            end
        end)
        self._bagClickBound = true
    end
    self:RefreshBagList()
end



function EquipInheritPanel:BagListItemRenderer(idx, item)
    if not item then
        return
    end
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    if not itemRoot then
        return
    end
    FGUI:SetIntData(itemRoot, idx + 1)
    pcall(function()
        if FGUI:GetChildCount(itemRoot) > 0 then
            FGUI:RemoveChildAt(itemRoot, 0, true)
        end
    end)
    local bagData = controller:GetBagData(idx + 1)
    if not bagData then
        return
    end
    pcall(function()
        ItemUtil:ItemShow_Create(bagData, itemRoot, {
            hideTip = true,
            itemTipData = bagData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = false,
        })
    end)
end




function EquipInheritPanel:RefreshBagList()
    if not self.ListBag then
        return
    end
    if self.IsViewAlive and not self:IsViewAlive() then
        return
    end
    local n = controller:GetBagCount()
    local numItems = (n <= 49 and 56 or n + 7)
    -- 先 0 再设数量：强制重建，走 itemRenderer；不要 for GetChildAt（会踩已销毁 itemRoot）
    FGUI:GList_setNumItems(self.ListBag, 0)
    FGUI:GList_setNumItems(self.ListBag, numItems)
end

function EquipInheritPanel:RefreshAllLists()
    self:RefreshBagList()
end
function EquipInheritPanel:EnsureSlotVisible(slotComp, slotUi)
    if not slotComp then return end
    FGUI:setVisible(slotComp, true)
    if not slotUi then return end
    local c2 = FGUI:getController(slotComp, "c2")
    if c2 then
        FGUI:Controller_setSelectedIndex(c2, 0)
    end
    if slotUi.n3 then
        FGUI:setVisible(slotUi.n3, true)
    end
    if slotUi.n10 then
        FGUI:setVisible(slotUi.n10, true)
    end
end

function EquipInheritPanel:ResetSlotUI(slotComp, slotUi)
    if not slotComp or not slotUi then return end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    local c2 = FGUI:getController(slotComp, "c2")
    if c2 then
        FGUI:Controller_setSelectedIndex(c2, 0)
    end
    if slotUi.closeitembtn then
        FGUI:setVisible(slotUi.closeitembtn, false)
    end
    self:EnsureSlotVisible(slotComp, slotUi)
end

function EquipInheritPanel:ShowItemOnSlot(slotComp, slotUi, itemData)
    if not slotUi then return end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    if itemData then
        local itemobj = ItemUtil:ItemShow_Create(itemData, slotUi.itemRoot, {
            hideTip = false, itemTipData = itemData,
            clickCallback = false, doubleClickCallback = false, bgVisible = false,
        })
        if itemobj and itemobj.hideArrow then
            itemobj:hideArrow()
        end
        local c2 = FGUI:getController(slotComp, "c2")
        if c2 then
            FGUI:Controller_setSelectedIndex(c2, 1)
        end
        if slotUi.closeitembtn then
            FGUI:setVisible(slotUi.closeitembtn, true)
        end
        if slotUi.n3 then
            FGUI:setVisible(slotUi.n3, true)
        end
        if slotComp then
            FGUI:setVisible(slotComp, true)
        end
    end
end

function EquipInheritPanel:ShowSrcEquip(itemData)
    self:ShowItemOnSlot(self.srcSlotComp, self.xzequip_src, itemData)
end

function EquipInheritPanel:HideSrcEquip()
    self:ResetSlotUI(self.srcSlotComp, self.xzequip_src)
end

function EquipInheritPanel:ShowDstEquip(itemData)
    if self.xzequip_dst then
        self:ShowItemOnSlot(self.dstSlotComp, self.xzequip_dst, itemData)
    else
        SL:ShowSystemTips("已选目标武器：" .. (itemData and itemData.Name or ""))
    end
end

function EquipInheritPanel:HideDstEquip()
    self:ResetSlotUI(self.dstSlotComp, self.xzequip_dst)
end

function EquipInheritPanel:SetCostText(txt)
    if self.rightbg and self.rightbg.txt_cost then
        FGUI:GTextField_setText(self.rightbg.txt_cost, txt)
    elseif self.rightbg and self.rightbg.qhbtn then
        FGUI:GButton_setTitle(self.rightbg.qhbtn, txt ~= "" and txt or "继承")
    end
end

return EquipInheritPanel
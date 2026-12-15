local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local DisassemblePanel = class("DisassemblePanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local DisassemblePanelController = SL:RequireFile("FGUILayout/Disassemble/DisassemblePanelController")

-- 控制器实例
local controller = nil

function DisassemblePanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "DisassemblePanel")
    end)
    -- 初始化控制器
    controller = DisassemblePanelController.new()
    controller:Init(self)
    
    -- 初始化左侧页签
    controller:InitLeftPage()
end


function DisassemblePanel:Enter()
    FGUI:GList_setSelectedIndex(self._ui.List_Filter, 0)
    
    -- 初始化右侧UI
    self.rightbg = FGUI:ui_delegate(self._ui.panl_hc)
    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)
    self.itemlistControlle = FGUI:getController(self.component, "itemlist")
    FGUI:Controller_setSelectedIndex(self.itemlistControlle, 0)
    
    -- 左侧页签点击事件
    FGUI:GList_addOnClickItemEvent(self._ui.List_Filter, function(context)
        local index = FGUI:GList_getSelectedIndex(self._ui.List_Filter)
        controller:OnLeftPageClick(index)
    end)
    
    -- 拆解按钮点击事件
    FGUI:setOnClickEvent(self.rightbg['qhbtn'], function()
        controller:OnDisassembleClick()
    end)
    
    -- 关闭选择装备按钮点击事件
    FGUI:setOnClickEvent(self.xzequip.closeitembtn, function()
        controller:ClearSelection()
    end)
    
    -- 进入控制器
    controller:Enter()
end
-----------------------------------------------------------------------
--- InitEquipList: 初始化身上装备列表
-----------------------------------------------------------------------
function DisassemblePanel:InitEquipList()
    self.ListEquip = self._ui.List_equip
    FGUI:GList_itemRenderer(self.ListEquip, handler(self, self.EquipListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.ListEquip, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        local index = FGUI:GetIntData(itemRoot)
        controller:OnEquipSelect(index, true)  -- true表示身上装备
    end)
    self:RefreshEquipList()
end

-----------------------------------------------------------------------
--- InitBagList: 初始化背包装备列表
-----------------------------------------------------------------------
function DisassemblePanel:InitBagList()
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.BagListItemRenderer))
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        local index = FGUI:GetIntData(itemRoot)
        controller:OnEquipSelect(index, false)  -- false表示背包装备
    end)
    self:RefreshBagList()
end

-----------------------------------------------------------------------
--- EquipListItemRenderer: 身上装备列表渲染函数
-----------------------------------------------------------------------
function DisassemblePanel:EquipListItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    
    local equipData = controller:GetEquipData(idx + 1)
    if equipData then
        local extData = {}
        extData.hideTip = true -- 是否隐藏默认的Tip
        extData.itemTipData = equipData
        extData.clickCallback = false -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        local itemobj = ItemUtil:ItemShow_Create(equipData, itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

-----------------------------------------------------------------------
--- BagListItemRenderer: 背包装备列表渲染函数
-----------------------------------------------------------------------
function DisassemblePanel:BagListItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    
    local bagData = controller:GetBagData(idx + 1)
    if bagData then
        local extData = {}
        extData.hideTip = true -- 是否隐藏默认的Tip
        extData.itemTipData = bagData
        extData.clickCallback = false -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        local itemobj = ItemUtil:ItemShow_Create(bagData, itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

-----------------------------------------------------------------------
--- RefreshEquipList: 刷新身上装备列表
-----------------------------------------------------------------------
function DisassemblePanel:RefreshEquipList()
    local equipCount = controller:GetEquipCount()
    FGUI:GList_setNumItems(self.ListEquip, 49)
end

-----------------------------------------------------------------------
--- RefreshBagList: 刷新背包装备列表
-----------------------------------------------------------------------
function DisassemblePanel:RefreshBagList()
    local bagCount = controller:GetBagCount()
    FGUI:GList_setNumItems(self.ListBag, (bagCount <= 49 and 56 or bagCount + 7))
end

-----------------------------------------------------------------------
--- RefreshAllLists: 刷新所有列表
-----------------------------------------------------------------------
function DisassemblePanel:RefreshAllLists()
    self:RefreshEquipList()
    self:RefreshBagList()
end

-----------------------------------------------------------------------
--- ShowSelectedEquip: 显示选中的装备
-----------------------------------------------------------------------
function DisassemblePanel:ShowSelectedEquip(itemData)
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    
    if itemData then
        local extData = {}
        extData.hideTip = false -- 是否隐藏默认的Tip
        extData.itemTipData = itemData
        extData.clickCallback = false -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzequip.itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
        FGUI:setVisible(self.rightbg.xzequip, true)
        FGUI:setVisible(self.xzequip.closeitembtn, true)
    else
        self:HideSelectedEquip()
    end
end

-----------------------------------------------------------------------
--- HideSelectedEquip: 隐藏选中的装备
-----------------------------------------------------------------------
function DisassemblePanel:HideSelectedEquip()
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    FGUI:setVisible(self.rightbg.xzequip, false)
    FGUI:GList_clearSelection(self.ListBag)
    FGUI:GList_clearSelection(self.ListEquip)
end

-----------------------------------------------------------------------
--- SetPageTitleColor: 设置页签标题颜色
-----------------------------------------------------------------------
function DisassemblePanel:SetPageTitleColor(index, color)
    local obj = FGUI:GetChildAt(self._ui.List_Filter, index)
    if obj then
        FGUI:GButton_setTitleColor(obj, color)
    end
end

-----------------------------------------------------------------------
--- SetControllerIndex: 设置控制器索引
-----------------------------------------------------------------------
function DisassemblePanel:SetControllerIndex(index)
    FGUI:Controller_setSelectedIndex(self.itemlistControlle, index)
    self.itemlistControlle.selectedIndex = index
end

return DisassemblePanel
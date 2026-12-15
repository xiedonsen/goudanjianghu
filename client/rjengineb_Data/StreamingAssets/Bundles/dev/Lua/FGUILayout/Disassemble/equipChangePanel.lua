local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local equipChangePanel = class("equipChangePanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local equipChangePanelController = SL:RequireFile("FGUILayout/Disassemble/equipChangePanelController")

function equipChangePanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    -- 创建控制器实例
    self.controller = equipChangePanelController.new()
    self.controller:Init(self)
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("Disassemble", "equipChangePanel")
    end)
end
function equipChangePanel:Enter()
    self.rightbg = FGUI:ui_delegate(self._ui.panl_hc)
    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)
    -- 初始化数据和列表
    self.controller:GetPageData()
    self:InitBagList()
    self:HideSelectedEquip()
    -- 绑定事件
    FGUI:setOnClickEvent(self.rightbg['qhbtn'], function()
        self.controller:OnChangeClick()
    end)
    FGUI:setOnClickEvent(self.xzequip.closeitembtn, function()
        self.controller:ClearSelection()
    end)
end
-- 背包装备列表初始化
function equipChangePanel:InitBagList()
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.ListViewCellsItemRenderer))
    self:RefreshBagList()
    
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        local index = FGUI:GetIntData(itemRoot)
        self.controller:OnEquipSelect(index)
    end)
end
-- 背包装备列表渲染函数
function equipChangePanel:ListViewCellsItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    
    local equipData = self.controller:GetBagData(idx + 1)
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
-- 隐藏选中的装备
function equipChangePanel:HideSelectedEquip()
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    FGUI:setVisible(self.rightbg.xzequip, false)
    FGUI:setVisible(self.xzequip.closeitembtn, false)
end
-- 显示选中的装备
function equipChangePanel:ShowSelectedEquip(itemData)
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    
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
end
-- 刷新背包装备列表
function equipChangePanel:RefreshBagList()
    local bagCount = self.controller:GetBagCount()
    FGUI:GList_setNumItems(self.ListBag, (bagCount <= 49 and 56 or bagCount + 7))
end
function equipChangePanel:toOpen()
    FGUI:Open("Disassemble","equipChangePanel")
end
return equipChangePanel
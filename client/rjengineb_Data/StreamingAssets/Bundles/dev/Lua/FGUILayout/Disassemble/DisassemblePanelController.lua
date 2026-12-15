local DisassemblePanelController = class("DisassemblePanelController")

function DisassemblePanelController:ctor()
    -- 数据存储
    self.view = nil
    -- 左侧页签数据
    self.leftpage = { {"装备", "#ffff00"}, {"背包", "#CCCCCC"} }
    -- 装备位置数据
    self.equippos = { 
        {0,1,4,5,6,7},
    }  -- 不同页签获得的身上装备位置 通过这个获取需要显示的装备
    self.equippos2 = {  -- 不同页签获得的背包装备 通过这个获取需要显示的装备
        {[5]=1,[3]=1,[8]=1,[9]=1,[51]=1}
    }
    self.equippos3 = { [5]=1, [3]=2, [8]=3, [9]=4, [51]=5, [15]=6, [19]=7, [22]=8,[53]=9 }        -- 装备位置对应表内id映射  当前整个系统多个子页签因共用一套装备所以公用这个方法。如果有大的改变可向equippos2自行优化，服务端也要改
    -- 装备列表数据
    self.equipposlist = {}  --身上装备列表
    self.bagequiplist = {}  --背包装备列表
    -- 选中状态
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    self.page1selectindex = 0
    self.page2selectindex = 0
    self.qhequiplv = 0
end
--- Init: 初始化控制器
function DisassemblePanelController:Init(view)
    self.view = view
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.DisassemblePanel, self)
end
--- Enter: 进入面板
function DisassemblePanelController:Enter()
    -- 加载页面数据
    self:GetPageData()
    -- 初始化装备列表
    self.view:InitEquipList()
    -- 初始化背包装备列表
    self.view:InitBagList()
    -- 清理选中状态
    self:ClearSelection()
end
-- 初始化左侧页签
function DisassemblePanelController:InitLeftPage()
    for i = 1, #self.leftpage do
        local obj = FGUI:GetChildAt(self.view._ui.List_Filter, i - 1)
        FGUI:GButton_setTitle(obj, "" .. self.leftpage[i][1])
        FGUI:GButton_setTitleColor(obj, "" .. self.leftpage[i][2])
        FGUI:GButton_setTitleFontSize(obj, 22)
    end
end
-- 获取页面数据
function DisassemblePanelController:GetPageData()
    self.page1selectindex = 0
    self.page2selectindex = 0
    local page = 1
    self.equipposlist = {}
    self.bagequiplist = {}
    
    -- 获取背包数据
    local bagData = SL:GetValue("BAG_DATA")
    local csindex = 0
    for i, data in pairs(bagData) do
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", data, data.ID)
        if isequip then
            local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i)
            local yhcnum, maxhcnum, yjxlv = 0, equipData.SyntheticStone or 0, 0
            if self.equippos2[page][equipData.StdMode] then
                for j = 1, #equipData.Values do
                    if page == 1 and equipData.Values[j]['Id'] == 2 then
                        yhcnum = equipData.Values[j]['Value']
                        break
                    elseif (page == 5 or page == 6) and equipData.Values[j]['Id'] == 3 then
                        yjxlv = equipData.Values[j]['Value']
                        break
                    end
                end
                if (page == 1 and (yhcnum <= maxhcnum or maxhcnum == 0)) then
                    table.insert(self.bagequiplist, equipData)
                end
                csindex = csindex + 1
            end
        end
    end
    
    -- 获取身上装备数据
    for i = 1, #self.equippos[page] do
        local equipData = SL:GetValue("EQUIP_DATA_BY_POS", self.equippos[page][i])
        if equipData then
            local yhcnum, maxhcnum, yjxlv = 0, equipData.SyntheticStone or 0, 0
            if self.equippos2[page][equipData.StdMode] then
                for j = 1, #equipData.Values do
                    if page == 1 and equipData.Values[j]['Id'] == 2 then
                        yhcnum = equipData.Values[j]['Value']
                        break
                    end
                end
                if (page == 1 and (yhcnum <= maxhcnum or maxhcnum == 0)) then
                    table.insert(self.equipposlist, equipData)
                end
            end
        end
    end
end
-- 左侧页签点击事件
function DisassemblePanelController:OnLeftPageClick(index)
    -- 更新页签标题颜色
    for i = 1, #self.leftpage do
        local obj = FGUI:GetChildAt(self.view._ui.List_Filter, i - 1)
        if index == i - 1 then
            FGUI:GButton_setTitleColor(obj, "#ffff00")
        else
            FGUI:GButton_setTitleColor(obj, "#CCCCCC")
        end
    end
    
    -- 设置控制器索引
    self.view:SetControllerIndex(index)
    
    -- 清理选中状态
    self:ClearSelection()
end
--装备选择事件
function DisassemblePanelController:OnEquipSelect(index, isEquip) -- isEquip: true表示身上装备，false表示背包装备
    local equipData
    local selectedIndex
    
    if isEquip then
        equipData = self.equipposlist[index]
        selectedIndex = FGUI:GList_getSelectedIndex(self.view.ListEquip)
        self.page1selectindex = selectedIndex
    else
        equipData = self.bagequiplist[index]
        selectedIndex = FGUI:GList_getSelectedIndex(self.view.ListBag)
        self.page2selectindex = selectedIndex
    end
    
    if equipData then
        self.selectEquipStdMode = equipData.StdMode
        self.qhequipMakeIndex = equipData.MakeIndex
        self:CheckAndShowSelectedEquip()
    else
        if isEquip and self.page1selectindex > 0 then
            FGUI:GList_setSelectedIndex(self.view.ListEquip, self.page1selectindex)
        elseif not isEquip and self.page2selectindex > 0 then
            FGUI:GList_setSelectedIndex(self.view.ListBag, self.page2selectindex)
        else
            if isEquip then
                FGUI:GList_removeSelection(self.view.ListEquip, selectedIndex)
            else
                FGUI:GList_removeSelection(self.view.ListBag, selectedIndex)
            end
        end
    end
end
-- 检查并显示选中的装备
function DisassemblePanelController:CheckAndShowSelectedEquip()
    if self.qhequipMakeIndex ~= 0 then
        local itemData
        if self.view.itemlistControlle.selectedIndex == 0 then
            itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        else
            itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        end
        
        local isCanUser = true
        -- 检查装备是否可拆解
        for i=1,#itemData.Values do
            if tonumber(itemData.Values[i].Id) == 0 then
                SL:ShowSystemTips("已强化的物品不能使用八卦回天符号")
                isCanUser = false
                break
            end
        end
        -- 检查是否有可解除的属性
        if itemData.Inlays and #itemData.Inlays > 0 then
            -- 有可解除的属性
        else
            isCanUser = false
            SL:ShowSystemTips("没有可解除的属性")
        end
        
        if isCanUser then
            -- 显示选中的装备
            self.view:ShowSelectedEquip(itemData)
        else
            -- 清理选中状态
            self:ClearSelection()
        end
    end
end
-- 拆解按钮点击事件
function DisassemblePanelController:OnDisassembleClick()
    if self.qhequipMakeIndex and self.qhequipMakeIndex ~= 0 then
        -- 发送拆解请求到服务端
        ssrMessage:sendmsgEx("UseItemFunc", "disassemble", {makeIndex = self.qhequipMakeIndex})
    else
        SL:ShowSystemTips("请选择一件装备")
    end
end
--清理选中状态
function DisassemblePanelController:ClearSelection()
    -- 重置选中状态
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    
    -- 隐藏选中装备
    self.view:HideSelectedEquip()
    
    -- 清除列表选择
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
    if self.view.ListEquip then
        FGUI:GList_clearSelection(self.view.ListEquip)
    end
end
function DisassemblePanelController:UpdateView(data)
    self:GetPageData()
    -- 重新加载页面数据
    self:ClearSelection()
    -- 刷新所有列表
    self.view:RefreshAllLists()
end
function DisassemblePanelController:GetEquipData(index)
    return self.equipposlist[index]
end
-- 获取背包装备数据
function DisassemblePanelController:GetBagData(index)
    return self.bagequiplist[index]
end
--获取装备数量
function DisassemblePanelController:GetEquipCount()
    return #self.equipposlist
end
-- GetBagCount: 获取背包装备数量
function DisassemblePanelController:GetBagCount()
    return #self.bagequiplist
end

return DisassemblePanelController
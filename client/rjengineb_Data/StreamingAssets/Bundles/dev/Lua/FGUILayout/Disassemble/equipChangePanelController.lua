local equipChangePanelController = class("equipChangePanelController")

function equipChangePanelController:ctor()
    -- 数据存储
    self.view = nil
    -- 装备列表数据
    self.bagequiplist = {}  -- 背包装备列表
    -- 选中状态
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    self.page1selectindex = 0
    self.page2selectindex = 0
    self.qhequiplv = 0
end
-- 初始化控制器
function equipChangePanelController:Init(view)
    self.view = view
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.equipChangePanel, self)
end
-- 获取并处理装备数据
function equipChangePanelController:GetPageData()
    self.page1selectindex = 0
    self.page2selectindex = 0
    local page = 1
    self.bagequiplist = {}
    local bagData = SL:GetValue("BAG_DATA")
    local csindex = 0
    for i, data in pairs(bagData) do
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", data, data.ID)
        if isequip then
            local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i)
            local yhcnum, maxhcnum, yjxlv = 0, equipData.SyntheticStone or 0, 0
            if equipData.StdMode == 3 then
                for j = 1, #equipData.Values do
                    if page == 1 and equipData.Values[j]['Id'] == 2 then
                        yhcnum = equipData.Values[j]['Value']
                        break
                    end
                end
                if (page == 1 and (yhcnum < maxhcnum or maxhcnum == 0)) then
                    table.insert(self.bagequiplist, equipData)
                end
                csindex = csindex + 1
            end
        end
    end
end
-- 装备选择事件处理
function equipChangePanelController:OnEquipSelect(index)
    local selectedIndex = FGUI:GList_getSelectedIndex(self.view.ListBag)
    local equipData = self:GetBagData(index)
    
    if equipData then
        self.selectEquipStdMode = equipData.StdMode
        self.qhequipMakeIndex = equipData.MakeIndex
        self:ShowSelectedEquip()
        self.page2selectindex = selectedIndex
    else
        if self.page2selectindex > 0 then
            FGUI:GList_setSelectedIndex(self.view.ListBag, self.page2selectindex)
        else
            FGUI:GList_removeSelection(self.view.ListBag, selectedIndex)
        end
    end
end
-- 显示选中的装备
function equipChangePanelController:ShowSelectedEquip()
    if self.qhequipMakeIndex ~= 0 then
        local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        
        -- 更新选中装备的等级
        self.qhequiplv = 0
        for i = 1, #itemData.Values do
            if itemData.Values[i]['Id'] == 2 then
                self.qhequiplv = itemData.Values[i]['Value']
                break
            end
        end
        
        -- 显示选中的装备
        self.view:ShowSelectedEquip(itemData)
    end
end
-- 改造按钮点击事件处理
function equipChangePanelController:OnChangeClick()
    if self.qhequipMakeIndex and self.qhequipMakeIndex ~= 0 then
        ssrMessage:sendmsgEx("UseItemFunc", "equipChange", {makeIndex = self.qhequipMakeIndex})
    else
        SL:ShowSystemTips("请选择一件装备")
    end
end
-- 清理选中状态
function equipChangePanelController:ClearSelection()
    -- 重置选中状态
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    
    -- 隐藏选中装备
    self.view:HideSelectedEquip()
    
    -- 清除列表选择
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
end
-- 更新视图
function equipChangePanelController:UpdataView()
    -- 重新加载页面数据
    self:GetPageData()
    -- 检查并更新选中装备
    if self.qhequipMakeIndex ~= 0 then
        self:ShowSelectedEquip()
    end
    -- 刷新列表
    self.view:RefreshBagList()
end
-- 获取指定索引的背包装备数据
function equipChangePanelController:GetBagData(index)
    return self.bagequiplist[index]
end
-- 获取背包装备数量
function equipChangePanelController:GetBagCount()
    return #self.bagequiplist
end

return equipChangePanelController
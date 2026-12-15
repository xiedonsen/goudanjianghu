local FuYuJieChuPanelController = class("FuYuJieChuPanelController")

local FY_JIECHU_STD = { [5] = 1, [3] = 1 }

function FuYuJieChuPanelController:ctor()
    self.view = nil
    self.equippos = { {0, 1, 4, 5, 6, 7} }
    self.bodyequiplist = {}
    self.bagequiplist = {}
    self.bagdisplaylist = {}
    self.qhequipMakeIndex = 0
    self.isbag = 0
end

function FuYuJieChuPanelController:Init(view)
    self.view = view
    self.panelClosed = false
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.FuYuJieChuPanel, self)
end

function FuYuJieChuPanelController:OnPanelExit()
    self.panelClosed = true
end

function FuYuJieChuPanelController:IsPanelAlive()
    if self.panelClosed then
        return false
    end
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return false
    end
    return FGUI:CheckOpen("Disassemble", "FuYuJieChuPanel")
end

function FuYuJieChuPanelController:Enter()
    self.panelClosed = false
    self:GetPageData()
    self.view:InitBagList()
    self:ClearSelection()
    self:RefreshTips()
end

function FuYuJieChuPanelController:GetFyNum(itemData)
    if not itemData or not itemData.Values then
        return 0
    end
    for j = 1, #itemData.Values do
        if tonumber(itemData.Values[j].Id) == 1 then
            return tonumber(itemData.Values[j].Value) or 0
        end
    end
    return 0
end

function FuYuJieChuPanelController:IsAllowedEquip(equipData)
    if not equipData or not FY_JIECHU_STD[equipData.StdMode] then
        return false
    end
    return self:GetFyNum(equipData) > 0
end

function FuYuJieChuPanelController:HasEquipSelected()
    return self.qhequipMakeIndex ~= nil and self.qhequipMakeIndex ~= 0 and self.qhequipMakeIndex ~= ""
end

function FuYuJieChuPanelController:GetSelectedEquipData()
    if not self:HasEquipSelected() then
        return nil
    end
    if self.isbag == 1 then
        return SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    end
    return SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
end

function FuYuJieChuPanelController:RebuildBagDisplayList()
    self.bagdisplaylist = {}
    for i = 1, #self.bodyequiplist do
        table.insert(self.bagdisplaylist, self.bodyequiplist[i])
    end
    for i = 1, #self.bagequiplist do
        table.insert(self.bagdisplaylist, self.bagequiplist[i])
    end
end

function FuYuJieChuPanelController:GetPageData()
    self.bodyequiplist = {}
    self.bagequiplist = {}
    local bagData = SL:GetValue("BAG_DATA")
    for i, data in pairs(bagData) do
        local bagItem = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", bagItem, bagItem.ID)
        if isequip and self:IsAllowedEquip(bagItem) then
            bagItem._fyJieChuIsBag = 1
            table.insert(self.bagequiplist, bagItem)
        end
    end
    for i = 1, #self.equippos[1] do
        local equipData = SL:GetValue("EQUIP_DATA_BY_POS", self.equippos[1][i])
        if equipData and self:IsAllowedEquip(equipData) then
            equipData._fyJieChuIsBag = 0
            table.insert(self.bodyequiplist, equipData)
        end
    end
    self:RebuildBagDisplayList()
end

function FuYuJieChuPanelController:OnBagItemSelect(index)
    local data = self.bagdisplaylist[index]
    if not data then
        return
    end
    if self:IsAllowedEquip(data) then
        self.isbag = data._fyJieChuIsBag or 1
        self.qhequipMakeIndex = data.MakeIndex
        self.view:ShowSelectedEquip(data)
        self:RefreshTips()
        return
    end
    SL:ShowSystemTips("请选择有赋予属性的武器或衣服")
end

function FuYuJieChuPanelController:RefreshTips()
    if not self:IsPanelAlive() then
        return
    end
    local rb = self.view.rightbg
    if rb and rb.costfont3 then
        FGUI:GTextField_setText(rb.costfont3, "成功率：100%")
    end
end

function FuYuJieChuPanelController:OnConfirmClick()
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请选择一件装备")
        return
    end
    ssrMessage:sendmsgEx("EquipDuanZao", "clearFuYuByItem", {
        makeIndex = self.qhequipMakeIndex,
        isbag = self.isbag,
    })
end

function FuYuJieChuPanelController:ClearSelection()
    self.qhequipMakeIndex = 0
    self.isbag = 0
    self.view:HideSelectedEquip()
    self:RefreshTips()
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
end

function FuYuJieChuPanelController:RefreshSelectedEquip()
    if not self:IsPanelAlive() or not self:HasEquipSelected() then
        return
    end
    local fresh = self:GetSelectedEquipData()
    if not fresh or not self:IsAllowedEquip(fresh) then
        self:ClearSelection()
        return
    end
    self.view:ShowSelectedEquip(fresh)
end

function FuYuJieChuPanelController:UpdateView(data)
    if not self:IsPanelAlive() then
        return
    end
    local function doRefresh()
        if not self:IsPanelAlive() then
            return
        end
        -- 等背包同步后再拉数据（与开天符/继承一致）
        self:GetPageData()
        self:ClearSelection()
        self:RefreshTips()
        if self.view.ListBag then
            self.view:RefreshBagListOnly()
        end
    end
    if self.view and self.view.component then
        SL:scheduleEx(self.view.component, function()
            doRefresh()
        end, 0.05, 1)
    else
        doRefresh()
    end
end

function FuYuJieChuPanelController:GetBagData(index)
    return self.bagdisplaylist[index]
end

function FuYuJieChuPanelController:GetBagCount()
    return #self.bagdisplaylist
end

return FuYuJieChuPanelController
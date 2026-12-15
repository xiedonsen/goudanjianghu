local KaiTianPanelController = class("KaiTianPanelController")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local EquipQHItemTab = require("game_config/cfgcsv/EquipQHItemTab")
local EquipHCTab = require("game_config/cfgcsv/EquipHCTab")

local equippos2 = {
    {[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[54]=6},
}

local KAI_TIAN_RATIO = { 100, 70, 45, 45 }
local KAI_TIAN_STD = { [5]=1, [3]=1, [8]=1, [9]=1, [51]=1, [54]=1 }
local KAI_TIAN_GOLD_COST = 100000

function KaiTianPanelController:ctor()
    self.view = nil
    self.equippos = { {0, 1, 4, 5, 6, 7} }
    self.bodyequiplist = {}
    self.bagequiplist = {}
    self.bagmatlist = {}
    self.bagdisplaylist = {}
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    self.isbag = 0
    self.slotIndex = -1
    self.luckyItemId = 0
    self.luckyMakeIndex = 0
    self.stoneItemId = 0
    self.stoneMakeIndex = 0
    -- 0=无 1=待选幸运符 2=待选合成石（仅标记，不刷新左侧列表）
    self.matPickMode = 0
end

function KaiTianPanelController:Init(view)
    self.view = view
    self.panelClosed = false
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.KaiTianPanel, self)
end

function KaiTianPanelController:OnPanelExit()
    self.panelClosed = true
end

function KaiTianPanelController:IsPanelAlive()
    if self.panelClosed then
        return false
    end
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return false
    end
    return FGUI:CheckOpen("Disassemble", "KaiTianPanel")
end

function KaiTianPanelController:Enter()
    self.panelClosed = false
    self:GetPageData()
    self.view:InitBagList()
    self:ClearSelection()
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:GetHcNum(itemData)
    if not itemData or not itemData.Values then
        return 0
    end
    for j = 1, #itemData.Values do
        if tonumber(itemData.Values[j].Id) == 2 then
            return tonumber(itemData.Values[j].Value) or 0
        end
    end
    return 0
end

function KaiTianPanelController:IsAllowedEquip(equipData)
    if not equipData or not KAI_TIAN_STD[equipData.StdMode] then
        return false
    end
    return self:GetHcNum(equipData) > 0
end

function KaiTianPanelController:IsBagMaterial(data)
    if not data or not EquipQHItemTab[data.ID] then
        return false
    end
    local t = EquipQHItemTab[data.ID].itemtype
    return t == 1 or t == 3
end

function KaiTianPanelController:HasEquipSelected()
    return self.qhequipMakeIndex ~= nil and self.qhequipMakeIndex ~= 0 and self.qhequipMakeIndex ~= ""
end

function KaiTianPanelController:HasStoneSelected()
    return self.stoneMakeIndex ~= nil and self.stoneMakeIndex ~= 0 and self.stoneMakeIndex ~= ""
end

function KaiTianPanelController:GetSelectedEquipData()
    if not self:HasEquipSelected() then
        return nil
    end
    if self.isbag == 1 then
        return SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    end
    return SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
end

function KaiTianPanelController:RebuildBagDisplayList()
    self.bagdisplaylist = {}
    for i = 1, #self.bagmatlist do
        table.insert(self.bagdisplaylist, self.bagmatlist[i])
    end
    for i = 1, #self.bodyequiplist do
        table.insert(self.bagdisplaylist, self.bodyequiplist[i])
    end
    for i = 1, #self.bagequiplist do
        table.insert(self.bagdisplaylist, self.bagequiplist[i])
    end
end

function KaiTianPanelController:GetPageData()
    self.bodyequiplist = {}
    self.bagequiplist = {}
    self.bagmatlist = {}
    local bagData = SL:GetValue("BAG_DATA")
    for i, data in pairs(bagData) do
        local bagItem = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", bagItem, bagItem.ID)
        if isequip then
            if self:IsAllowedEquip(bagItem) then
                bagItem._kaiTianIsBag = 1
                table.insert(self.bagequiplist, bagItem)
            end
        elseif EquipQHItemTab[bagItem.ID] then
            local t = EquipQHItemTab[bagItem.ID].itemtype
            if t == 1 or t == 3 then
                table.insert(self.bagmatlist, bagItem)
            end
        end
    end
    for i = 1, #self.equippos[1] do
        local equipData = SL:GetValue("EQUIP_DATA_BY_POS", self.equippos[1][i])
        if equipData and self:IsAllowedEquip(equipData) then
            equipData._kaiTianIsBag = 0
            table.insert(self.bodyequiplist, equipData)
        end
    end
    table.sort(self.bagmatlist, function(a, b)
        return a.ID < b.ID
    end)
    self:RebuildBagDisplayList()
end

function KaiTianPanelController:OnBagItemSelect(index)
    local data = self.bagdisplaylist[index]
    if not data then
        return
    end
    if self:IsAllowedEquip(data) then
        self.isbag = data._kaiTianIsBag or 1
        self.selectEquipStdMode = data.StdMode
        self.qhequipMakeIndex = data.MakeIndex
        self.slotIndex = -1
        self:ClearMatPick()
        self.view:ShowSelectedEquip(data)
        self:RefreshSlotButtons(data)
        self:RefreshSuccAndCost()
        return
    end
    if self:IsBagMaterial(data) then
        local itemType = EquipQHItemTab[data.ID].itemtype
        if self.matPickMode == 2 or (self.matPickMode == 0 and itemType == 3) then
            if itemType == 3 then
                self:TryPutStone(data)
            else
                SL:ShowSystemTips("请选择新合成石")
            end
            return
        end
        if self.matPickMode == 1 or (self.matPickMode == 0 and itemType == 1) then
            if itemType == 1 then
                self:TryPutLucky(data)
            else
                SL:ShowSystemTips("请选择幸运符")
            end
            return
        end
        return
    end
    if self.matPickMode == 1 then
        SL:ShowSystemTips("请选择幸运符")
    elseif self.matPickMode == 2 then
        SL:ShowSystemTips("请选择新合成石")
    else
        SL:ShowSystemTips("该物品不可用于无极开天符")
    end
end

function KaiTianPanelController:CheckLuckyOk(luckyId)
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请先选择装备")
        return false
    end
    if self.slotIndex < 0 then
        SL:ShowSystemTips("请先选择要替换的孔位")
        return false
    end
    if EquipQHItemTab[luckyId].level_arr then
        local minlv = EquipQHItemTab[luckyId].level_arr[1] or 0
        local maxlv = EquipQHItemTab[luckyId].level_arr[2] or 999
        if self.slotIndex < minlv or self.slotIndex > maxlv then
            SL:ShowSystemTips("该道具不满足放入条件")
            return false
        end
    end
    return true
end

function KaiTianPanelController:CheckStoneOk(stoneId)
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请先选择装备")
        return false
    end
    if self.slotIndex < 0 then
        SL:ShowSystemTips("请先选择要替换的孔位")
        return false
    end
    local itemData = self:GetSelectedEquipData()
    if not itemData then
        return false
    end
    if EquipQHItemTab[stoneId].level_arr then
        local minlv = EquipQHItemTab[stoneId].level_arr[1] or 0
        local maxlv = EquipQHItemTab[stoneId].level_arr[2] or 999
        if self.slotIndex < minlv or self.slotIndex > maxlv then
            SL:ShowSystemTips("该道具不满足放入条件")
            return false
        end
    end
    if EquipQHItemTab[stoneId].limitpos then
        local ok = false
        for _, v in ipairs(EquipQHItemTab[stoneId].limitpos) do
            if v == itemData.StdMode then
                ok = true
                break
            end
        end
        if not ok then
            SL:ShowSystemTips("请使用对应装备的合成石")
            return false
        end
    end
    if EquipQHItemTab[stoneId].limitLevel then
        local equipCfg = SL:GetValue("ITEM_DATA", itemData.ID) or {}
        local equipLv = equipCfg.NeedLevel or 1
        local lim = EquipQHItemTab[stoneId].limitLevel
        if equipLv < lim[1] or equipLv > lim[2] then
            SL:ShowSystemTips("请使用对应等级的合成石")
            return false
        end
    end
    return true
end

function KaiTianPanelController:TryPutLucky(data)
    if not data or not EquipQHItemTab[data.ID] or EquipQHItemTab[data.ID].itemtype ~= 1 then
        SL:ShowSystemTips("请选择幸运符")
        return
    end
    if not self:CheckLuckyOk(data.ID) then
        return
    end
    self.luckyItemId = data.ID
    self.luckyMakeIndex = data.MakeIndex
    self.matPickMode = 0
    self.view:ShowLuckyItem(data)
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:TryPutStone(data)
    if not data or not EquipQHItemTab[data.ID] or EquipQHItemTab[data.ID].itemtype ~= 3 then
        SL:ShowSystemTips("请选择新合成石")
        return
    end
    if not self:CheckStoneOk(data.ID) then
        return
    end
    self.stoneItemId = data.ID
    self.stoneMakeIndex = data.MakeIndex
    self.matPickMode = 0
    self.view:ShowStoneItem(data)
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:OnSlotClick(slotIdx)
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请先选择装备")
        return
    end
    local itemData = self:GetSelectedEquipData()
    local hcnum = self:GetHcNum(itemData)
    if slotIdx + 1 > hcnum then
        SL:ShowSystemTips("该孔位尚未镶嵌合成石")
        return
    end
    self.slotIndex = slotIdx
    self.view:RefreshSlotSelect(slotIdx)
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:BeginPickLucky()
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请先选择装备")
        return
    end
    if self.slotIndex < 0 then
        SL:ShowSystemTips("请先选择要替换的孔位")
        return
    end
    self.matPickMode = 1
end

function KaiTianPanelController:BeginPickStone()
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请先选择装备")
        return
    end
    if self.slotIndex < 0 then
        SL:ShowSystemTips("请先选择要替换的孔位")
        return
    end
    self.matPickMode = 2
end

function KaiTianPanelController:ClearLuckyOnly()
    self.luckyItemId = 0
    self.luckyMakeIndex = 0
    if self.matPickMode == 1 then
        self.matPickMode = 0
    end
    self.view:ClearLuckyItem()
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:ClearStoneOnly()
    self.stoneItemId = 0
    self.stoneMakeIndex = 0
    if self.matPickMode == 2 then
        self.matPickMode = 0
    end
    self.view:ClearStoneItem()
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:ClearMatPick()
    self.matPickMode = 0
    self.luckyItemId = 0
    self.luckyMakeIndex = 0
    self.stoneItemId = 0
    self.stoneMakeIndex = 0
    self.view:ClearLuckyItem()
    self.view:ClearStoneItem()
end

function KaiTianPanelController:RefreshSlotButtons(itemData)
    local hcnum = self:GetHcNum(itemData)
    self.view:RefreshSlotButtons(hcnum, self.slotIndex)
end

function KaiTianPanelController:GetPosIndex()
    if not equippos2 or not equippos2[1] then
        return nil
    end
    return equippos2[1][self.selectEquipStdMode]
end

function KaiTianPanelController:OnYuanbaoCheckClick()
    if not self.view or not self.view.checkBoxIsSelected then
        return
    end
    local idx = self.view.checkBoxIsSelected.selectedIndex == 1 and 0 or 1
    FGUI:Controller_setSelectedIndex(self.view.checkBoxIsSelected, idx)
    self:RefreshSuccAndCost()
end

function KaiTianPanelController:RefreshSuccAndCost()
    if not self:IsPanelAlive() then
        return
    end
    local rb = self.view.rightbg
    if not rb then
        return
    end
    local basesuc = 0
    if self.slotIndex >= 0 then
        basesuc = KAI_TIAN_RATIO[self.slotIndex + 1] or 0
    end
    if self.luckyItemId > 0 and EquipQHItemTab[self.luckyItemId] then
        local minlv = EquipQHItemTab[self.luckyItemId].level_arr[1] or 0
        local maxlv = EquipQHItemTab[self.luckyItemId].level_arr[2] or 999
        if self.slotIndex >= minlv and self.slotIndex <= maxlv then
            basesuc = basesuc + (EquipQHItemTab[self.luckyItemId].addsuccess or 0)
        end
    end
    local posIdx = self:GetPosIndex()
    local gxyb, gxcgl = 50, 10
    if posIdx and EquipHCTab[posIdx] and EquipHCTab[posIdx].addsucc_arr then
        gxyb = EquipHCTab[posIdx].addsucc_arr[1] or 50
        gxcgl = EquipHCTab[posIdx].addsucc_arr[2] or 10
    end
    if self.view.checkBoxIsSelected and self.view.checkBoxIsSelected.selectedIndex == 1 then
        basesuc = basesuc + gxcgl
    end
    FGUI:GTextField_setText(rb.costfont3, "成功率：" .. basesuc .. "%")
    FGUI:GTextField_setText(rb.costfont1, gxyb .. "元宝提升" .. gxcgl .. "%")
    local hasEquip = self:HasEquipSelected()
    if hasEquip then
        FGUI:GTextField_setText(rb.costfont2, "消耗金币：" .. KAI_TIAN_GOLD_COST)
        FGUI:setVisible(rb.costfont2, true)
        FGUI:setVisible(rb.costitem1, true)
        FGUI:setVisible(rb.costfont1, true)
        FGUI:setVisible(rb.ischeck, true)
        local ylitemData = SL:GetValue("ITEM_DATA", 1)
        ItemUtil:ItemShow_Create(ylitemData, rb.costitem1, { hideTip = true, bgVisible = false })
    else
        FGUI:setVisible(rb.costfont2, false)
        FGUI:setVisible(rb.costitem1, false)
        FGUI:setVisible(rb.costfont1, false)
        FGUI:setVisible(rb.ischeck, false)
    end
end

function KaiTianPanelController:OnConfirmClick()
    if not self:HasEquipSelected() then
        SL:ShowSystemTips("请选择一件装备")
        return
    end
    if self.slotIndex < 0 then
        SL:ShowSystemTips("请选择要替换的孔位")
        return
    end
    if not self:HasStoneSelected() then
        SL:ShowSystemTips("请选择新合成石")
        return
    end
    local gxybxh = 0
    if self.view.checkBoxIsSelected and self.view.checkBoxIsSelected.selectedIndex == 1 then
        gxybxh = 1
    end
    ssrMessage:sendmsgEx("EquipDuanZao", "replaceHcStoneByKaiTian", {
        makeIndex = self.qhequipMakeIndex,
        slotIndex = self.slotIndex,
        stoneMakeIndex = self.stoneMakeIndex,
        luckyItemId = self.luckyItemId,
        luckyMakeIndex = self.luckyMakeIndex,
        gxybxh = gxybxh,
        isbag = self.isbag,
    })
end

function KaiTianPanelController:ClearSelection()
    self.selectEquipStdMode = 0
    self.qhequipMakeIndex = 0
    self.isbag = 0
    self.slotIndex = -1
    self:ClearMatPick()
    self.view:HideSelectedEquip()
    self.view:RefreshSlotButtons(0, -1)
    self:RefreshSuccAndCost()
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
end

function KaiTianPanelController:RefreshSelectedEquip()
    if not self:IsPanelAlive() or not self:HasEquipSelected() then
        return
    end
    local fresh = self:GetSelectedEquipData()
    if not fresh then
        self:ClearSelection()
        return
    end
    self.view:ShowSelectedEquip(fresh)
    self:RefreshSlotButtons(fresh)
end

function KaiTianPanelController:UpdateView(data)
    if not self:IsPanelAlive() then
        return
    end
    data = data or {}
    self:GetPageData()
    -- 延迟一帧刷新装备，等背包/身上数据同步完（与引擎 updateitemtoclient 对齐）
    if self.view and self.view.component then
        SL:scheduleEx(self.view.component, function()
            if not self:IsPanelAlive() then
                return
            end
            self:RefreshSelectedEquip()
            self:ClearMatPick()
            self:RefreshSuccAndCost()
            if self.view.ListBag then
                self.view:RefreshBagListOnly()
            end
        end, 0.05, 1)
    else
        self:RefreshSelectedEquip()
        self:ClearMatPick()
        self:RefreshSuccAndCost()
        if self.view.ListBag then
            self.view:RefreshBagListOnly()
        end
    end
end

function KaiTianPanelController:GetBagData(index)
    return self.bagdisplaylist[index]
end

function KaiTianPanelController:GetBagCount()
    return #self.bagdisplaylist
end

return KaiTianPanelController

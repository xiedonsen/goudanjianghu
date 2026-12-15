local EquipInheritPanelController = class("EquipInheritPanelController")

local WEAPON_STD = { [5] = true }
local YB_COST = {
    { maxLv = 40, cost = 100 },
    { maxLv = 60, cost = 200 },
    { maxLv = 80, cost = 500 },
    { maxLv = 100, cost = 1000 },
}

function EquipInheritPanelController:ctor()
    self.view = nil
    self.bagequiplist = {}
    self.srcMakeIndex = 0
    self.dstMakeIndex = 0
    self.srcIsBag = 1
    self.dstIsBag = 1
    self.pickSlot = 1
    self.panelClosed = false
end

function EquipInheritPanelController:Init(view)
    self.view = view
    -- 成功回包是 EquipInheritPanel.UpdateView，不必再挂 EquipInherit
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.EquipInheritPanel, self)
end
function EquipInheritPanelController:OnPanelExit()
    self.panelClosed = true
end

function EquipInheritPanelController:IsPanelAlive()
    if self.panelClosed then
        return false
    end
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return false
    end
    return FGUI:CheckOpen("Disassemble", "EquipInheritPanel")
end
function EquipInheritPanelController:GetNeedLv(itemData)
    if not itemData or not itemData.Need then
        return 0
    end
    local t = string.split(itemData.Need, "#")
    return tonumber(t[3]) or 0
end

function EquipInheritPanelController:GetCostByLv(lv)
    for _, row in ipairs(YB_COST) do
        if lv <= row.maxLv then
            return row.cost
        end
    end
    return nil
end

function EquipInheritPanelController:GetValue(itemData, id)
    if not itemData or not itemData.Values then
        return 0
    end
    for i = 1, #itemData.Values do
        if tonumber(itemData.Values[i].Id) == id then
            return tonumber(itemData.Values[i].Value) or 0
        end
    end
    return 0
end

function EquipInheritPanelController:HasInheritData(itemData)
    return self:GetValue(itemData, 0) > 0
        or self:GetValue(itemData, 1) > 0
        or self:GetValue(itemData, 2) > 0
end

function EquipInheritPanelController:IsWeapon(itemData)
    return itemData and WEAPON_STD[itemData.StdMode]
end

function EquipInheritPanelController:Enter()
    self.panelClosed = false
    self:GetPageData()
    self.view:InitBagList()
    self:ClearAll()
end

function EquipInheritPanelController:GetPageData()
    self.bagequiplist = {}
    local bagData = SL:GetValue("BAG_DATA")
    for i, data in pairs(bagData) do
        local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
        if SL:GetValue("BAG_ITEM_IS_EQUIP", equipData, equipData.ID) and self:IsWeapon(equipData) then
            table.insert(self.bagequiplist, equipData)
        end
    end
end

function EquipInheritPanelController:RefreshCost()
    local lv = 0
    if self.srcMakeIndex ~= 0 then
        local d = self:GetSrcData()
        if d then lv = self:GetNeedLv(d) end
    elseif self.dstMakeIndex ~= 0 then
        local d = self:GetDstData()
        if d then lv = self:GetNeedLv(d) end
    end
    local cost = self:GetCostByLv(lv)
    self.view:SetCostText(cost and ("消耗元宝：" .. cost) or "消耗元宝：--")
end

function EquipInheritPanelController:GetSrcData()
    if self.srcMakeIndex == 0 then return nil end
    if self.srcIsBag == 1 then
        return SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.srcMakeIndex)
    end
    return SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.srcMakeIndex)
end

function EquipInheritPanelController:GetDstData()
    if self.dstMakeIndex == 0 then return nil end
    if self.dstIsBag == 1 then
        return SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.dstMakeIndex)
    end
    return SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.dstMakeIndex)
end
function EquipInheritPanelController:GetItemByMake(makeIndex, isBag)
    if not makeIndex or makeIndex == 0 then
        return nil
    end
    if isBag == 1 then
        return SL:GetValue("BAG_DATA_BY_MAKEINDEX", makeIndex)
    end
    return SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", makeIndex)
end

function EquipInheritPanelController:OnBagItemSelect(index)
    local equipData = self.bagequiplist[index]
    if not equipData then return end

    if self.pickSlot == 1 then
        if not self:HasInheritData(equipData) then
            SL:ShowSystemTips("源武器需有强化、合成或赋予属性")
            return
        end
        self.srcMakeIndex = equipData.MakeIndex
        self.srcIsBag = 1
        self.view:ShowSrcEquip(equipData)
        if self.dstMakeIndex ~= 0 then
            local dst = self:GetDstData()
            if dst and self:GetNeedLv(dst) ~= self:GetNeedLv(equipData) then
                SL:ShowSystemTips("目标武器等级与源武器不一致，请重新选择目标")
                self:ClearDst()
            elseif dst and self:GetValue(dst, 0) > self:GetValue(equipData, 0) then
                SL:ShowSystemTips("目标武器强化高于源武器，请重新选择目标")
                self:ClearDst()
            end
        end
        self.pickSlot = 2
    else
        if self.srcMakeIndex ~= 0 then
            local src = self:GetSrcData()
            if src and self:GetNeedLv(src) ~= self:GetNeedLv(equipData) then
                SL:ShowSystemTips("只能继承同等级的武器")
                return
            end
            if tostring(src.MakeIndex) == tostring(equipData.MakeIndex) then
                SL:ShowSystemTips("不能选择同一件武器")
                return
            end
            local srcQh = self:GetValue(src, 0)
            local dstQh = self:GetValue(equipData, 0)
            if dstQh > srcQh then
                SL:ShowSystemTips("目标武器强化高于源武器，请检查是否放反")
                return
            end
        end
        self.dstMakeIndex = equipData.MakeIndex
        self.dstIsBag = 1
        self.view:ShowDstEquip(equipData)
    end
    self:RefreshCost()
end

function EquipInheritPanelController:OnInheritClick()
    if self.srcMakeIndex == 0 or self.dstMakeIndex == 0 then
        SL:ShowSystemTips("请选择源武器和目标武器")
        return
    end
    local src = self:GetSrcData()
    local dst = self:GetDstData()
    if src and dst and self:GetValue(dst, 0) > self:GetValue(src, 0) then
        SL:ShowSystemTips("目标武器强化高于源武器，请检查是否放反")
        return
    end
    local srcName = (src and src.Name) or "源武器"
    local dialogData = {}
    dialogData.title = "温馨提醒"
    dialogData.btnDesc = { "取消", "确定继承" }
    dialogData.str = "继承成功后，源武器【" .. srcName .. "】将被系统收回，无法找回。是否确认继承？"
    dialogData.maskClose = false
    dialogData.callback = function(tag)
        if tag == 2 then
            ssrMessage:sendmsgEx("EquipInherit", "doInherit", {
                srcMakeIndex = self.srcMakeIndex,
                dstMakeIndex = self.dstMakeIndex,
                srcIsBag = self.srcIsBag,
                dstIsBag = self.dstIsBag,
            })
        end
    end
    SL:OpenCommonDialog(dialogData)
end

function EquipInheritPanelController:ClearSrc()
    self.srcMakeIndex = 0
    self.pickSlot = 1
    self.view:HideSrcEquip()
    self:RefreshCost()
end

function EquipInheritPanelController:ClearDst()
    self.dstMakeIndex = 0
    self.pickSlot = 2
    if self.srcMakeIndex == 0 then self.pickSlot = 1 end
    self.view:HideDstEquip()
    self:RefreshCost()
end

function EquipInheritPanelController:ClearAll()
    self:ClearSrc()
    self:ClearDst()
    self.pickSlot = 1
    if self.view.ListBag then FGUI:GList_clearSelection(self.view.ListBag) end

end

function EquipInheritPanelController:UpdateView()
    if not self.view or not self.view.component then
        return
    end
    self.panelClosed = false
    self.view._viewAlive = true

    -- 立刻提示
    SL:ShowSystemTips("装备继承成功，源武器已收回")

    -- 立刻清右侧槽（不动背包列表，避免立刻踩 itemRoot）
    if self.view.RefreshSlotRefs then
        self.view:RefreshSlotRefs()
    end
    self.srcMakeIndex = 0
    self.dstMakeIndex = 0
    self.pickSlot = 1
    if self.view.HideSrcEquip then
        self.view:HideSrcEquip()
    end
    if self.view.HideDstEquip then
        self.view:HideDstEquip()
    end
    self:RefreshCost()

    -- 等背包同步后只刷一次列表（对齐首饰延迟思路，但不连刷三次）
    local view = self.view
    SL:scheduleEx(view.component, function()
        if not view or not view.component or view._viewAlive == false then
            return
        end
        self:GetPageData()
        if view.RefreshBagList then
            view:RefreshBagList()
        end
        if view.ListBag then
            pcall(function()
                FGUI:GList_clearSelection(view.ListBag)
            end)
        end
    end, 0.15, 1)
end



function EquipInheritPanelController:GetBagData(index)
    return self.bagequiplist[index]
end



function EquipInheritPanelController:GetBagCount()
    return #self.bagequiplist
end

return EquipInheritPanelController
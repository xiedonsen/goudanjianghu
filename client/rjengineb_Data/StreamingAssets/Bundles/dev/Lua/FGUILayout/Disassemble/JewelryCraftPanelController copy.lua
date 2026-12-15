local JewelryCraftPanelController = class("JewelryCraftPanelController")

-- 与服务端 JewelryCraft.lua 内配置保持一致
local JEWELRY_HC_CFG = {
    CRAFT_FRAG_NEED = 200,
    Types = {
        [1] = {
            name = "项链",
            frag = 5017,
            craftResult = 330007,
            upgrades = {
                { base = 330007, result = 330010, fragNeed = 200 },
                { base = 330010, result = 330013, fragNeed = 350 },
                { base = 330013, result = 330014, fragNeed = 500 },
            },
        },
        [2] = {
            name = "耳环",
            frag = 5016,
            craftResult = 71006,
            upgrades = {
                { base = 71006, result = 71008, fragNeed = 200 },
                { base = 71008, result = 71009, fragNeed = 350 },
                { base = 71009, result = 71010, fragNeed = 500 },
            },
        },
        [3] = {
            name = "戒指",
            frag = 5018,
            craftResult = 41007,
            upgrades = {
                { base = 41007, result = 41011, fragNeed = 200 },
                { base = 41011, result = 41015, fragNeed = 350 },
                { base = 41015, result = 41017, fragNeed = 500 },
            },
        },
    },
}
local JEWELRY_STD = { [15] = true, [19] = true, [22] = true }
local JEWELRY_STD_LIST = { 15, 19, 22 }
local ACTION_CD_SEC = 1.5    -- 合成/升级/加工按钮点击冷却(秒)
local FRAG_ID_SET = {}
for i = 1, 3 do
    local cfg = JEWELRY_HC_CFG.Types[i]
    if cfg and cfg.frag then
        FRAG_ID_SET[cfg.frag] = i
    end
end

local EquipQHTab = require("game_config/cfgcsv/EquipQHTab")
local EquipQHItemTab = require("game_config/cfgcsv/EquipQHItemTab")
local ItemEquip_cfg = require("game_config/ItemEquip")
local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
local EquipShanSuc = require("game_config/cfgcsv/EquipShanSuc")
local JG_MAT_PAGE = 1
local JEWELRY_QH_POS = { [15] = 7, [19] = 8, [22] = 9 }
local QH_BIND_EQUIP_STONE_ID = 5006

function JewelryCraftPanelController:ctor()
    self.view = nil
    self.tabIndex = 0
    self.typeIndex = 1
    self.bagequiplist = {}
    self.equipMakeIndex = 0
    self.jgEquipMakeIndex = 0
    self.jgIsBag = 1
    self.jgQhLv = 0
    self.jgStdMode = 0
    self.jgEquipId = 0
    self.jgHcNum = 0
    self.jgQhItem1 = 0
    self.jgQhItem2 = 0
    self.jgQhItem3 = 0
    self.jgQhSnap = nil
    self.jgEventTokens = nil
    self.panelClosed = false
    self._actionCdEnd = 0
end

function JewelryCraftPanelController:Init(view)
    self.view = view
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.JewelryCraftPanel, self)
end

function JewelryCraftPanelController:OnPanelExit()
    self:ClearActionCd()
    self.panelClosed = true
    self:ClearJgEvents()
end

function JewelryCraftPanelController:GetPanelTitle(tabIndex)
    tabIndex = tonumber(tabIndex) or 0
    if tabIndex == 0 then
        return "首饰合成"
    end
    if tabIndex == 1 then
        return "首饰升级"
    end
    return "首饰加工"
end

function JewelryCraftPanelController:IsPanelAlive()
    if self.panelClosed then
        return false
    end
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return false
    end
    return FGUI:CheckOpen("Disassemble", "JewelryCraftPanel")
end

-- 操作冷却：防止合成/升级/加工按钮连点（逻辑 + 方形CD动画）
function JewelryCraftPanelController:GetActionCdButton()
    if not self.view then
        return nil
    end
    if self.tabIndex == 2 then
        return self.view.jgRightbg and self.view.jgRightbg.qhbtn
    end
    return self.view.rightbg and self.view.rightbg.qhbtn
end

function JewelryCraftPanelController:IsActionInCd()
    local now = os.time()
    return self._actionCdEnd and now < self._actionCdEnd
end

function JewelryCraftPanelController:ClearActionCd()
    if self._actionCdTimer then
        SL:UnSchedule(self._actionCdTimer)
        self._actionCdTimer = nil
    end
    self._actionCdEnd = nil
    if self._actionCdMask then
        self._actionCdMask:Clean()
        self._actionCdMask = nil
    end
end

function JewelryCraftPanelController:TryStartActionCd()
    if self:IsActionInCd() then
        return false
    end
    self._actionCdEnd = os.time() + ACTION_CD_SEC
    local btn = self:GetActionCdButton()
    if btn then
        if self._actionCdMask then
            self._actionCdMask:Clean()
        end
        self._actionCdMask = SL:CreateCDMask(btn, ACTION_CD_SEC, ACTION_CD_SEC, 1, false, true)
    end
    if self._actionCdTimer then
        SL:UnSchedule(self._actionCdTimer)
    end
    self._actionCdTimer = SL:ScheduleOnce(function()
        self._actionCdTimer = nil
        self._actionCdEnd = nil
        if self._actionCdMask then
            self._actionCdMask:Clean()
            self._actionCdMask = nil
        end
    end, ACTION_CD_SEC)
    return true
end

function JewelryCraftPanelController:RefreshViewRefs()
    if self.view and self.view.RefreshRightRefs then
        self.view:RefreshRightRefs()
    end
end

function JewelryCraftPanelController:GetTypeCfg(index)
    return JEWELRY_HC_CFG.Types and JEWELRY_HC_CFG.Types[index]
end
function JewelryCraftPanelController:GetItemId(itemData)
    if not itemData then
        return nil
    end
    return tonumber(itemData.ID or itemData.Index)
end
function JewelryCraftPanelController:FindUpgradeByBaseId(baseId)
    baseId = tonumber(baseId)
    if not baseId then
        return nil, nil
    end
    for i = 1, 3 do
        local typeCfg = self:GetTypeCfg(i)
        if typeCfg and typeCfg.upgrades then
            for _, up in ipairs(typeCfg.upgrades) do
                if up.base == baseId then
                    return typeCfg, up
                end
            end
        end
    end
    return nil, nil
end

function JewelryCraftPanelController:GetUpgradeBaseIdsForType(typeIndex)
    local ids = {}
    local typeCfg = self:GetTypeCfg(typeIndex)
    if typeCfg and typeCfg.upgrades then
        for _, up in ipairs(typeCfg.upgrades) do
            ids[up.base] = true
        end
    end
    return ids
end

function JewelryCraftPanelController:IsJewelry(itemData)
    return itemData and JEWELRY_STD[itemData.StdMode]
end

function JewelryCraftPanelController:Enter(openTab)
    self.panelClosed = false
    if self.view then
        self:RefreshViewRefs()
    end
    self:ClearJgEvents()
    self:InitJgEvents()
    self.tabIndex = tonumber(openTab) or 0
    self.typeIndex = 1
    self.equipMakeIndex = 0
    self:GetPageData()
    self.view:InitTypeButtons()
    self.view:SwitchTab(self.tabIndex)
    if self.view._ui and self.view._ui.List_Page then
        FGUI:GList_setSelectedIndex(self.view._ui.List_Page, self.tabIndex)
    end
    self.view:SetPanelTitle(self:GetPanelTitle(self.tabIndex))
    if self.tabIndex == 2 then
        self:JgClearAll()
    end
    if self.tabIndex == 2 then
        self:JgRefreshSuccCost()
    else
        self:RefreshRightPanel()
    end
    self.view:InitBagList()
end

function JewelryCraftPanelController:GetWornMakeIndexSet()
    local worn = {}
    for i = 1, #JEWELRY_STD_LIST do
        local std = JEWELRY_STD_LIST[i]
        local pos = SL:GetValue("EQUIP_POS_BY_STDMODE", std)
        if pos then
            local equipData = SL:GetValue("EQUIP_DATA_BY_POS", pos)
            if equipData and equipData.MakeIndex then
                worn[tostring(equipData.MakeIndex)] = true
            end
        end
    end
    return worn
end

function JewelryCraftPanelController:GetPageData()
    self.bagequiplist = {}
    local wornSet = self:GetWornMakeIndexSet()
    local bagData = SL:GetValue("BAG_DATA")
    if self.tabIndex == 2 then
        for i, data in pairs(bagData) do
            local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
            if SL:GetValue("BAG_ITEM_IS_EQUIP", equipData, equipData.ID)
            and self:IsJewelry(equipData)
            and not wornSet[tostring(equipData.MakeIndex)] then
                local posIdx = self:GetJewelryQhPos(equipData.StdMode)
                local maxLv = posIdx and EquipQHTab[posIdx] and EquipQHTab[posIdx].maxLv or 0
                if self:GetQhLvFromItem(equipData) < maxLv then
                    table.insert(self.bagequiplist, equipData)
                end
            elseif self:ItemMatchesJgPage(equipData.ID) then
                table.insert(self.bagequiplist, equipData)
            end
        end
        return
    end
    if self.tabIndex == 0 then
        for i, data in pairs(bagData) do
            local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
            if FRAG_ID_SET[itemData.ID] then
                table.insert(self.bagequiplist, itemData)
            end
        end
        return
    end
    local whitelist = self:GetUpgradeBaseIdsForType(self.typeIndex)
    for i, data in pairs(bagData) do
        local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i) or data
        if SL:GetValue("BAG_ITEM_IS_EQUIP", equipData, equipData.ID)
        and self:IsJewelry(equipData)
        and whitelist[equipData.ID]
        and not wornSet[tostring(equipData.MakeIndex)] then
            table.insert(self.bagequiplist, equipData)
        end
    end
end

function JewelryCraftPanelController:OnTabClick(index)
    self.tabIndex = index
    self.equipMakeIndex = 0
    self.view:SwitchTab(index)
    self.view:SetPanelTitle(self:GetPanelTitle(index))
    self.view:HideSelectedEquip()
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
    if index == 2 then
        self:JgClearAll()
        if self.view.InitJgPanelUI then
            self.view:RefreshRightRefs()
            self.view:InitJgPanelUI()
            self.view:InitJgSlotCloseButtons()
        end
    end
    self:GetPageData()
    self.view:RefreshBagList()
    if index == 2 then
        self:JgRefreshSuccCost()
    else
        self:RefreshRightPanel()
    end
end

function JewelryCraftPanelController:OnTypeClick(index)
    self.typeIndex = index
    if self.view.UpdateTypeButtonSelected then
        self.view:UpdateTypeButtonSelected(index)
    end
    if self.tabIndex == 1 then
        self.equipMakeIndex = 0
        self.view:HideSelectedEquip()
        if self.view.ListBag then
            FGUI:GList_clearSelection(self.view.ListBag)
        end
        self:GetPageData()
        self.view:RefreshBagList()
    end
    self:RefreshRightPanel()
end

function JewelryCraftPanelController:GetSelectedEquipData()
    if self.equipMakeIndex == 0 then
        return nil
    end
    return SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.equipMakeIndex)
end

function JewelryCraftPanelController:OnBagItemSelect(index)
    local itemData = self.bagequiplist[index]
    if not itemData then
        return
    end
    if self.tabIndex == 2 then
        if self:IsJewelry(itemData) and SL:GetValue("BAG_ITEM_IS_EQUIP", itemData, itemData.ID) then
            self:JgSelectEquip(itemData)
        elseif EquipQHItemTab[itemData.ID] then
            self:JgPutMaterial(itemData)
        else
            SL:ShowSystemTips("请选择首饰或加工材料")
        end
        return
    end
    if self.tabIndex == 0 then
        local typeIndex = FRAG_ID_SET[itemData.ID]
        if typeIndex then
            self:OnTypeClick(typeIndex)
        end
        return
    end
    local typeCfg, upEntry = self:FindUpgradeByBaseId(itemData.ID)
    local curTypeCfg = self:GetTypeCfg(self.typeIndex)
    if not typeCfg or not upEntry or not curTypeCfg or typeCfg.frag ~= curTypeCfg.frag then
        SL:ShowSystemTips("请选择当前类型可升级的首饰")
        return
    end
    self.equipMakeIndex = itemData.MakeIndex
    self.view:ShowSelectedEquip(itemData)
    self:RefreshRightPanel()
end

function JewelryCraftPanelController:GetFragCount(fragId)
    if not fragId then
        return 0
    end
    return SL:GetValue("ITEM_COUNT", fragId) or 0
end

function JewelryCraftPanelController:IsHcTab()
    return self.tabIndex == 0 or self.tabIndex == 1
end

function JewelryCraftPanelController:RefreshRightPanel()
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return
    end
    if self.tabIndex == 2 then
        self:JgRefreshSuccCost()
        return
    end
    if self.view.SwitchTab then
        self.view:SwitchTab(self.tabIndex)
    end
    if self.view.RefreshRightRefs then
        self.view:RefreshRightRefs()
    end
    if not self.view.rightbg then
        return
    end
    local typeCfg = self:GetTypeCfg(self.typeIndex)
    if not typeCfg then
        return
    end
    local need, resultId, fragId = JEWELRY_HC_CFG.CRAFT_FRAG_NEED, typeCfg.craftResult, typeCfg.frag
    if self.tabIndex == 1 then
        local sel = self:GetSelectedEquipData()
        if sel then
            local _, upEntry = self:FindUpgradeByBaseId(sel.ID)
            if upEntry then
                need = upEntry.fragNeed
                resultId = upEntry.result
            end
        elseif typeCfg.upgrades and typeCfg.upgrades[1] then
            need = typeCfg.upgrades[1].fragNeed
            resultId = typeCfg.upgrades[1].result
        end
    end
    local fragCount = self:GetFragCount(fragId)
    self.view:ShowFragPreview(fragId, fragCount, need)
    self.view:ShowResultPreview(resultId)
    self.view:SetCostText("消耗：碎片×" .. need .. "（拥有：" .. fragCount .. "）")
    self.view:SetConfirmTitle(self.tabIndex == 0 and "合成" or "升级")
    self.view:SetEquipSlotVisible(self.tabIndex == 1)
    if self.tabIndex == 0 then
        self.view:HideSelectedEquip()
    end
end

function JewelryCraftPanelController:OnConfirmClick()
    if self:IsActionInCd() then return end
    local typeCfg = self:GetTypeCfg(self.typeIndex)
    if not typeCfg then
        return
    end
    if self.tabIndex == 0 then
        local need = JEWELRY_HC_CFG.CRAFT_FRAG_NEED
        if self:GetFragCount(typeCfg.frag) < need then
            SL:ShowSystemTips("碎片数量不足，需要" .. need .. "个")
            return
        end
        if not self:TryStartActionCd() then
            return
        end
        ssrMessage:sendmsgEx("JewelryCraft", "doCraft", { fragId = typeCfg.frag })
    else
        if self.equipMakeIndex == 0 then
            SL:ShowSystemTips("请先从左侧背包选择要升级的首饰")
            return
        end
        local sel = self:GetSelectedEquipData()
        if not sel then
            SL:ShowSystemTips("请先从左侧背包选择要升级的首饰")
            return
        end
        local itemId = self:GetItemId(sel)
        local _, upEntry = self:FindUpgradeByBaseId(itemId)
        if not upEntry then
            local baseId = typeCfg.upgrades and typeCfg.upgrades[1] and typeCfg.upgrades[1].base
            SL:ShowSystemTips("该首饰无法继续升级")
            return
        end
        if self:GetFragCount(typeCfg.frag) < upEntry.fragNeed then
            SL:ShowSystemTips("碎片数量不足，需要" .. upEntry.fragNeed .. "个")
            return
        end
        if not self:TryStartActionCd() then
            return
        end
        ssrMessage:sendmsgEx("JewelryCraft", "doUpgrade", { makeIndex = self.equipMakeIndex })
    end
    
    self:ScheduleHcRefreshFallback()
end

-- 合成/升级发请求后兜底刷新（等服务端背包同步）
function JewelryCraftPanelController:ScheduleHcRefreshFallback()
    if not self.view or not self.view.component then
        return
    end
    SL:scheduleEx(self.view.component, function()
        if self:IsPanelAlive() and self:IsHcTab() then
            self:RefreshPageData()
        end
    end, 0.35, 1)
end


function JewelryCraftPanelController:ClearSelectedEquip()
    self.equipMakeIndex = 0
    self.view:HideSelectedEquip()
    if self.view.ListBag then
        FGUI:GList_clearSelection(self.view.ListBag)
    end
    self:RefreshRightPanel()
end

function JewelryCraftPanelController:RefreshPageData()
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return
    end
    self:RefreshViewRefs()
    self:GetPageData()
    if self.view.RefreshBagList then
        self.view:RefreshBagList()
    end
    if self.tabIndex == 2 then
        self:JgRefreshSuccCost()
    else
        self:RefreshRightPanel()
    end
end

function JewelryCraftPanelController:RefreshHcAfterAction(showTip, tipText)
    if not self.view or not self.view.IsViewAlive or not self.view:IsViewAlive() then
        return
    end
    if not self:IsHcTab() then
        return
    end
    if self.tabIndex == 1 then
        self.equipMakeIndex = 0
        if self.view.HideSelectedEquip then
            self.view:HideSelectedEquip()
        end
        if self.view.ListBag then
            FGUI:GList_clearSelection(self.view.ListBag)
        end
    end
    if self.view.SwitchTab then
        self.view:SwitchTab(self.tabIndex)
    end
    self:RefreshViewRefs()
    self:RefreshPageData()
    if showTip and tipText then
        SL:ShowSystemTips(tipText)
    end
end

function JewelryCraftPanelController:UpdateView()
    if not self:IsPanelAlive() then
        return
    end
    if not self:IsHcTab() then
        return
    end
    local tipText = self.tabIndex == 0 and "首饰合成成功" or "首饰升级成功"
    local function doRefresh(showTip)
        if not self:IsPanelAlive() then
            return
        end
        self:RefreshViewRefs()
        self:RefreshHcAfterAction(showTip, tipText)
    end
    -- 等背包/碎片数量同步后再刷，避免 itemRoot 已销毁或数量仍是旧值
    if self.view and self.view.component then
        SL:scheduleEx(self.view.component, function()
            doRefresh(true)
        end, 0.08, 1)
        SL:scheduleEx(self.view.component, function()
            doRefresh(false)
        end, 0.2, 1)
        SL:scheduleEx(self.view.component, function()
            doRefresh(false)
        end, 0.45, 1)
    else
        doRefresh(true)
    end
end

function JewelryCraftPanelController:GetBagData(index)
    return self.bagequiplist[index]
end

function JewelryCraftPanelController:GetBagCount()
    return #self.bagequiplist
end
function JewelryCraftPanelController:InitJgEvents()
    if self.jgEventTokens then
        return
    end
    self.jgEventTokens = {}
    table.insert(self.jgEventTokens, EquipDuanZaoData:Subscribe("qianghua_success_two", function(data)
        if self.tabIndex ~= 2 or not self:IsPanelAlive() then
            return
        end
        self:JgUpStoneSlot(data.itemID, data.index)
        self:JgRefreshSuccCost()
    end))
    table.insert(self.jgEventTokens, EquipDuanZaoData:Subscribe("qianghua_update", function(data)
        if self.tabIndex ~= 2 or not self:IsPanelAlive() then
            return
        end
        if tonumber(data.param1) == 0 then
            self.jgQhSnap = nil
            self:JgClearAll()
        else
            self:TryAutoReinsertJg(data)
        end
        self:RefreshPageData()
    end))
end

function JewelryCraftPanelController:ClearJgEvents()
    if not self.jgEventTokens then
        return
    end
    for _, token in ipairs(self.jgEventTokens) do
        EquipDuanZaoData:Unsubscribe(token)
    end
    self.jgEventTokens = nil
end

function JewelryCraftPanelController:MatchesShowPage(showPage, page)
    if type(showPage) == "table" then
        for i = 1, #showPage do
            if showPage[i] == page then
                return true
            end
        end
        return false
    end
    return showPage == page
end

function JewelryCraftPanelController:GetJewelryQhPos(stdMode)
    return JEWELRY_QH_POS[stdMode]
end

function JewelryCraftPanelController:GetQhLvFromItem(itemData)
    if not itemData or not itemData.Values then
        return 0
    end
    for i = 1, #itemData.Values do
        if itemData.Values[i].Id == 0 then
            return itemData.Values[i].Value or 0
        end
    end
    return 0
end

function JewelryCraftPanelController:GetHcNumFromItem(itemData)
    if not itemData or not itemData.Values then
        return 0
    end
    for i = 1, #itemData.Values do
        if itemData.Values[i].Id == 2 then
            return itemData.Values[i].Value or 0
        end
    end
    return 0
end

function JewelryCraftPanelController:ItemMatchesJgPage(itemId)
    local tab = EquipQHItemTab[itemId]
    if not tab or not tab.limitpos then
        return false
    end
    local forJewelry = false
    for _, v in pairs(tab.limitpos) do
        if v == 15 or v == 19 or v == 22 then
            forJewelry = true
            break
        end
    end
    if not forJewelry then
        return false
    end
    return self:MatchesShowPage(tab.showPage, JG_MAT_PAGE)
    or self:MatchesShowPage(tab.showPage, 2)
end

function JewelryCraftPanelController:JgClearEquipOnly()
    self.jgEquipMakeIndex = 0
    self.jgIsBag = 1
    self.jgQhLv = 0
    self.jgStdMode = 0
    self.jgEquipId = 0
    self.jgHcNum = 0
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzequip, false)
        self.view:JgSetCostVisible(false)
        if self.view.ListBag then
            FGUI:GList_clearSelection(self.view.ListBag)
        end
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgClearLuckyItem()
    self.jgQhItem1 = 0
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzitem1, false)
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgClearProtectItem()
    self.jgQhItem2 = 0
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzitem2, false)
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgClearStoneSlots()
    self.jgQhItem3 = 0
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzqhitem1, true)
        self.view:JgClearSlot(self.view.jg_xzqhitem2, true)
        self.view:JgClearSlot(self.view.jg_xzqhitem3, true)
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgClearMaterials()
    self.jgQhItem1 = 0
    self.jgQhItem2 = 0
    self.jgQhItem3 = 0
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzitem1, false)
        self.view:JgClearSlot(self.view.jg_xzitem2, false)
        self.view:JgClearSlot(self.view.jg_xzqhitem1, true)
        self.view:JgClearSlot(self.view.jg_xzqhitem2, true)
        self.view:JgClearSlot(self.view.jg_xzqhitem3, true)
    end
end

function JewelryCraftPanelController:JgClearAll()
    self.jgEquipMakeIndex = 0
    self.jgIsBag = 1
    self.jgQhLv = 0
    self.jgStdMode = 0
    self.jgEquipId = 0
    self.jgHcNum = 0
    self.jgQhSnap = nil
    self:JgClearMaterials()
    if self.view then
        self.view:JgClearSlot(self.view.jg_xzequip, false)
        self.view:JgSetCostVisible(false)
        self.view:JgSetSuccText("成功率加成：0%", "")
        if self.view.ListBag then
            FGUI:GList_clearSelection(self.view.ListBag)
        end
    end
end

function JewelryCraftPanelController:FindBagMakeIndexByItemId(itemID)
    itemID = tonumber(itemID) or 0
    if itemID == 0 then
        return nil
    end
    local bagData = SL:GetValue("BAG_DATA")
    if not bagData then
        return nil
    end
    for makeIndex, data in pairs(bagData) do
        if data and tonumber(data.ID) == itemID then
            return makeIndex
        end
    end
    return nil
end

function JewelryCraftPanelController:SaveJgQHSnapshot()
    if self.jgEquipMakeIndex == 0 then
        return
    end
    self.jgQhSnap = {
        makeIndex = self.jgEquipMakeIndex,
        isbag = self.jgIsBag or 1,
        stdMode = self.jgStdMode,
        qhequiplv = self.jgQhLv or 0,
        qhitem1 = self.jgQhItem1 or 0,
        qhitem2 = self.jgQhItem2 or 0,
        qhitem3 = self.jgQhItem3 or 0,
    }
end

function JewelryCraftPanelController:JgReinsertMaterial(itemID)
    itemID = tonumber(itemID) or 0
    if itemID == 0 or not EquipQHItemTab[itemID] then
        return
    end
    local tab = EquipQHItemTab[itemID]
    if tab.itemtype == 1 then
        local itemData = SL:GetValue("ITEM_DATA", itemID)
        if itemData then
            self.jgQhItem1 = itemID
            self.view:JgShowItemOnRoot(self.view.jg_xzitem1, itemData)
        end
    elseif tab.itemtype == 2 then
        local itemData = SL:GetValue("ITEM_DATA", itemID)
        if itemData then
            self.jgQhItem2 = itemID
            self.view:JgShowItemOnRoot(self.view.jg_xzitem2, itemData)
        end
    elseif tab.itemtype == 5 then
        local makeIndex = self:FindBagMakeIndexByItemId(itemID)
        if makeIndex then
            self.jgQhItem3 = itemID
            ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessTwo", {
                MakeIndex = makeIndex,
                itemID = itemID,
            })
        end
    end
end

function JewelryCraftPanelController:TryAutoReinsertJg(data)
    local snap = self.jgQhSnap
    self.jgQhSnap = nil
    if not snap then
        self:JgClearAll()
        return
    end
    if not self.view.jgReinsertCtrl or self.view.jgReinsertCtrl.selectedIndex ~= 1 then
        self:JgClearAll()
        return
    end
    local newLv = tonumber(data.param2) or 0
    local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", snap.makeIndex)
    if not itemData or not itemData.ID then
        self:JgClearAll()
        return
    end
    local posIdx = self:GetJewelryQhPos(snap.stdMode)
    local maxLv = posIdx and EquipQHTab[posIdx] and EquipQHTab[posIdx].maxLv or 0
    if newLv >= maxLv then
        self:JgClearAll()
        return
    end
    self.jgEquipMakeIndex = snap.makeIndex
    self.jgIsBag = snap.isbag
    self.jgStdMode = snap.stdMode
    self.jgEquipId = itemData.ID
    self.jgQhLv = newLv
    self.jgHcNum = self:GetHcNumFromItem(itemData)
    self:JgClearMaterials()
    self.view:JgShowItemOnRoot(self.view.jg_xzequip, itemData)
    self:JgReinsertMaterial(snap.qhitem1)
    self:JgReinsertMaterial(snap.qhitem2)
    self:JgReinsertMaterial(snap.qhitem3)
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:NeedJgProtectConfirm()
    if not self.view.jgProtectCtrl or self.view.jgProtectCtrl.selectedIndex ~= 1 then
        return false
    end
    if self.jgEquipMakeIndex == 0 then
        return false
    end
    if (self.jgQhLv or 0) < 4 then
        return false
    end
    if self.jgQhItem2 and self.jgQhItem2 ~= 0 then
        return false
    end
    return true
end

function JewelryCraftPanelController:NeedJgBindStoneConfirm()
    if self.jgEquipMakeIndex == 0 then
        return false
    end
    if (self.jgQhItem3 or 0) ~= QH_BIND_EQUIP_STONE_ID then
        return false
    end
    return true
end

function JewelryCraftPanelController:SendJgQiangHuaRequest()
    if not self:TryStartActionCd() then
        return
    end
    self:SaveJgQHSnapshot()
    local useYb = self.view.jgCheckCtrl and self.view.jgCheckCtrl.selectedIndex == 1 and 1 or 0
    EquipDuanZaoData:RequestQiangHua({
        self.jgQhItem1 or 0,
        self.jgQhItem2 or 0,
        self.jgQhItem3 or 0,
        self.jgEquipMakeIndex,
        useYb,
        self.jgIsBag,
    })
end

function JewelryCraftPanelController:JgRefreshEquipSlot()
    if self.jgEquipMakeIndex == 0 or not self.view then
        return
    end
    local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.jgEquipMakeIndex)
    if itemData then
        self.view:JgShowItemOnRoot(self.view.jg_xzequip, itemData)
    end
end

function JewelryCraftPanelController:JgSelectEquip(itemData)
    local posIdx = self:GetJewelryQhPos(itemData.StdMode)
    if not posIdx or not EquipQHTab[posIdx] then
        SL:ShowSystemTips("该首饰无法加工")
        return
    end
    local qhlv = self:GetQhLvFromItem(itemData)
    if qhlv >= (EquipQHTab[posIdx].maxLv or 0) then
        SL:ShowSystemTips("该首饰加工等级已满")
        return
    end
    self.jgEquipMakeIndex = itemData.MakeIndex
    self.jgIsBag = 1
    self.jgStdMode = itemData.StdMode
    self.jgEquipId = itemData.ID
    self.jgQhLv = qhlv
    self.jgHcNum = self:GetHcNumFromItem(itemData)
    self:JgClearMaterials()
    self.view:JgShowItemOnRoot(self.view.jg_xzequip, itemData)
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgCheckMaterial(itemId)
    itemId = tonumber(itemId)
    if not self:ItemMatchesJgPage(itemId) then
        return false, "该材料不能用于首饰加工"
    end
    local tab = EquipQHItemTab[itemId]
    if self.jgEquipMakeIndex == 0 then
        return false, "请先选择要加工的首饰"
    end
    local minlv = tab.level_arr and tab.level_arr[1] or 0
    local maxlv = tab.level_arr and tab.level_arr[2] or 999
    if self.jgQhLv < minlv or self.jgQhLv > maxlv then
        return false, "当前加工等级不能使用该材料"
    end
    if tab.limitpos then
        local ok = false
        for _, v in pairs(tab.limitpos) do
            if v == self.jgStdMode then
                ok = true
                break
            end
        end
        if not ok then
            return false, "该材料不适用于当前首饰"
        end
    end
    return true
end

function JewelryCraftPanelController:JgPutMaterial(itemData)
    local ok, msg = self:JgCheckMaterial(itemData.ID)
    if not ok then
        SL:ShowSystemTips(msg)
        return
    end
    local tab = EquipQHItemTab[itemData.ID]
    if tab.itemtype == 1 then
        self.jgQhItem1 = itemData.ID
        self.view:JgShowItemOnRoot(self.view.jg_xzitem1, itemData)
    elseif tab.itemtype == 2 then
        self.jgQhItem2 = itemData.ID
        self.view:JgShowItemOnRoot(self.view.jg_xzitem2, itemData)
    elseif tab.itemtype == 5 then
        self.jgQhItem3 = itemData.ID
        ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessTwo", {
            MakeIndex = itemData.MakeIndex,
            itemID = itemData.ID,
        })
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgUpStoneSlot(itemId, shanType)
    itemId = tonumber(itemId) or 0
    shanType = shanType or 0
    if itemId == 0 or not self.view then
        return
    end
    local itemData = SL:GetValue("ITEM_DATA", itemId)
    if not itemData then
        return
    end
    local posIdx = self:GetJewelryQhPos(self.jgStdMode)
    local xhnum = 1
    if posIdx and EquipQHTab[posIdx] then
        local row = EquipQHTab[posIdx].xhitemList[(self.jgHcNum or 0) + 1]
        xhnum = row and row[3] or 1
    end
    local own = SL:GetValue("ITEM_COUNT", itemId) or 0
    local slots = { self.view.jg_xzqhitem1, self.view.jg_xzqhitem2, self.view.jg_xzqhitem3 }
    local extData = {
        hideTip = false,
        itemTipData = { isEquipQH = false },
        clickCallback = false,
        doubleClickCallback = false,
        bgVisible = false,
    }
    local timeTab = EquipShanSuc[2] and EquipShanSuc[2][shanType] and EquipShanSuc[2][shanType].time
    local time1 = timeTab and (timeTab[1] / 1000) or 0
    local time2 = timeTab and (timeTab[2] / 1000) or 0
    for i = 1, 3 do
        local slotUi = slots[i]
        if not slotUi then
            break
        end
        if i <= xhnum then
            self.view:JgShowItemOnRoot(slotUi, itemData)
            if slotUi.num then
                local enough = own >= i
                if not timeTab or time1 == 0 then
                    FGUI:GTextField_setText(slotUi.num, (enough and "1" or "0") .. "/1")
                    FGUI:GTextField_setColor(slotUi.num, enough and "#00ff00" or "#ff3300")
                else
                    FGUI:setVisible(slotUi.num, false)
                    if slotUi.shan_di then
                        FGUI:setVisible(slotUi.shan_di, true)
                        local delay = (i == 1) and time1 or time2
                        SL:scheduleEx(slotUi.shan_di, function()
                            if not self:IsPanelAlive() or self.tabIndex ~= 2 then
                                return
                            end
                            if not slotUi or not slotUi.shan_di or not slotUi.num then
                                return
                            end
                            FGUI:setVisible(slotUi.shan_di, false)
                            FGUI:setVisible(slotUi.num, true)
                            FGUI:GTextField_setText(slotUi.num, (enough and "1" or "0") .. "/1")
                            FGUI:GTextField_setColor(slotUi.num, enough and "#00ff00" or "#ff3300")
                        end, delay, 1)
                    end
                end
            end
        else
            self.view:JgClearSlot(slotUi)
        end
    end
end

function JewelryCraftPanelController:OnJgReinsertClick()
    if self.view and self.view.jgReinsertCtrl then
        FGUI:Controller_setSelectedIndex(self.view.jgReinsertCtrl, self.view.jgReinsertCtrl.selectedIndex == 1 and 0 or 1)
    end
end

function JewelryCraftPanelController:OnJgProtectClick()
    if self.view and self.view.jgProtectCtrl then
        FGUI:Controller_setSelectedIndex(self.view.jgProtectCtrl, self.view.jgProtectCtrl.selectedIndex == 1 and 0 or 1)
    end
end

function JewelryCraftPanelController:OnJgYuanbaoCheckClick()
    if self.view and self.view.jgCheckCtrl then
        FGUI:Controller_setSelectedIndex(self.view.jgCheckCtrl, self.view.jgCheckCtrl.selectedIndex == 1 and 0 or 1)
    end
    self:JgRefreshSuccCost()
end

function JewelryCraftPanelController:JgRefreshSuccCost()
    if self.tabIndex ~= 2 or not self.view or not self.view.jgRightbg then
        return
    end
    local add = 0
    if EquipQHItemTab[self.jgQhItem1] and EquipQHItemTab[self.jgQhItem1].addsuccess then
        add = add + EquipQHItemTab[self.jgQhItem1].addsuccess
    end
    if EquipQHItemTab[self.jgQhItem2] and EquipQHItemTab[self.jgQhItem2].addsuccess then
        add = add + EquipQHItemTab[self.jgQhItem2].addsuccess
    end
    local gxyb, gxcgl = 0, 0
    local posIdx = self:GetJewelryQhPos(self.jgStdMode)
    if posIdx and EquipQHTab[posIdx] and EquipQHTab[posIdx].addsucc_arr then
        gxyb = EquipQHTab[posIdx].addsucc_arr[1] or 0
        gxcgl = EquipQHTab[posIdx].addsucc_arr[2] or 0
    end
    local useYb = self.view.jgCheckCtrl and self.view.jgCheckCtrl.selectedIndex == 1
    if useYb then
        add = add + gxcgl
    end
    self.view:JgSetSuccText("成功率加成：" .. add .. "%", "")
    if self.view.jgRightbg.costfont1 then
        FGUI:GTextField_setText(self.view.jgRightbg.costfont1, "使用" .. gxyb .. "元宝提升" .. gxcgl .. "%成功率")
    end
    if self.jgEquipMakeIndex == 0 then
        self.view:JgSetCostVisible(false)
        return
    end
    local equipCfg = ItemEquip_cfg[self.jgEquipId]
    local nextCost = equipCfg and equipCfg.EnhancementCost and equipCfg.EnhancementCost[self.jgQhLv + 1]
    if nextCost then
        self.view:JgSetCostVisible(true, "消耗：        " .. nextCost)
    else
        self.view:JgSetCostVisible(false)
    end
end

function JewelryCraftPanelController:OnJgConfirmClick()
    if self:IsActionInCd() then return end
    if self.jgEquipMakeIndex == 0 then
        SL:ShowSystemTips("请先从左侧背包选择要加工的首饰")
        return
    end
    if (self.jgQhItem3 or 0) == 0 then
        SL:ShowSystemTips("请放入强化石")
        return
    end
    
    local function doJgNext()
        if self:NeedJgProtectConfirm() then
            local dialogData = {}
            dialogData.title = "温馨提醒"
            dialogData.btnDesc = { "取消", "确定加工" }
            dialogData.str = "操作速度过快，当前加工等级较高，未放入保护符，失败可能损坏装备，是否继续？"
            dialogData.maskClose = false
            dialogData.callback = function(tag)
                if tag == 2 then
                    self:SendJgQiangHuaRequest()
                end
            end
            SL:OpenCommonDialog(dialogData)
            return
        end
        self:SendJgQiangHuaRequest()
    end
    
    if self:NeedJgBindStoneConfirm() then
        local dialogData = {}
        dialogData.title = "温馨提醒"
        dialogData.btnDesc = { "取消", "确定加工" }
        dialogData.str = "使用绑定强化石加工装备后，装备将变为绑定状态，是否继续？"
        dialogData.maskClose = false
        dialogData.callback = function(tag)
            if tag == 2 then
                doJgNext()
            end
        end
        SL:OpenCommonDialog(dialogData)
        return
    end
    
    doJgNext()
end
return JewelryCraftPanelController

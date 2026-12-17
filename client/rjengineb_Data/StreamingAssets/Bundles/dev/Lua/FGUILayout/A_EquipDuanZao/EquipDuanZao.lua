local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local EquipDuanZao = class("EquipDuanZao", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local EquipQHTab = require("game_config/cfgcsv/EquipQHTab")
local EquipQHItemTab = require("game_config/cfgcsv/EquipQHItemTab")
local EquipFYTab = require("game_config/cfgcsv/EquipFYTab")
local EquipHCTab = require("game_config/cfgcsv/EquipHCTab")
local EquipShanSuc = require("game_config/cfgcsv/EquipShanSuc")

local attrConfigs = SL:GetValue("ATTR_CONFIGS")
local ItemEquip_cfg           =  require("game_config/ItemEquip")
local QH_BIND_EQUIP_STONE_ID = 5006    -- 新手强化石，与服务端 EquipDuanZao.lua 一致
local REQ_LOCK_TIMEOUT_SEC = 3    -- 服务端只提示不回包时，最多锁3秒
local QH_BTN_CD_SEC = 1.5    -- 强化按钮冷却(秒)，与服务端 QH_CD_SEC 一致

--EquipDuanZao.itemobjlist = {}
local leftpage = { {"装备", "#ffff00"}, {"背包", "#CCCCCC"} }
local equippos = { 
    {0,1,4,5,6,7,13}, 
    {0,1,4,5,6,7,12}, 
    {0,1}, 
    {12,13}, 
    {0,1} 
}  -- 不同页签获得的身上装备位置 通过这个获取需要显示的装备
local equippos2 = {  -- 不同页签获得的背包装备 通过这个获取需要显示的装备
    {[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[54]=6},
    {[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[53]=6},
    {[5]=1,[3]=2},
    {[53]=1,[54]=2},
    {[5]=1,[3]=2},
}
local equippos3 = { [5]=1, [3]=2, [8]=3, [9]=4, [51]=5,[53]=6}        -- 装备位置对应表内id映射  当前整个系统多个子页签因共用一套装备所以公用这个方法。如果有大的改变可向equippos2自行优化，服务端也要改
local xyfitemlist = {190,191,192,193,194}  --幸运符列表一直展示
local equipposlist = {  --身上装备列表
}
local bagequiplist = {  --背包装备列表
}
local bagitemlist = {   --背包提升道具
}
local xzequipstate = {}  -- 记录选中状态

-- 装备数据层
local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")

-----------------------------------------------------------------------
--- Create: 创建界面并初始化事件及数据
-----------------------------------------------------------------------
function EquipDuanZao:Create()
    -- 移除 CCUI 全局引用
    SL:RegisterLUAEvent(LUA_EVENT_TAKE_ON_EQUIP_SUCCESS, "EquipDuanZao", handler(self, self.onUpdata))
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)
    -- 关闭按钮点击事件绑定 ---关闭按钮
    FGUI:setOnClickEvent(self._ui.closebtn, function()
        FGUI:Close("A_EquipDuanZao", "EquipDuanZao")
    end)
    FGUI:GList_setSelectedIndex(self._ui.List_Page, 0)
    local obj = FGUI:GetChildAt(self._ui.List_Page, 0)
    FGUI:GButton_setTitleColor(obj, "#ffff00")

    -- 右侧容器类型,页签
    self.pageControlle = FGUI:getController(self.component, "page")

    self.pageControlle.selectedIndex = 0
    FGUI:GList_addOnClickItemEvent(self._ui.List_Page, function(context)
        local index = FGUI:GList_getSelectedIndex(self._ui.List_Page)
        for i = 1, 4 do
            local obj = FGUI:GetChildAt(self._ui.List_Page, i - 1)
            if index == i - 1 then
                FGUI:GButton_setTitleColor(obj, "#ffff00")
            else
                FGUI:GButton_setTitleColor(obj, "#CCCCCC")
            end
        end
        
        FGUI:Controller_setSelectedIndex(self.pageControlle, index)
        self.pageControlle.selectedIndex = index

        FGUI:GList_clearSelection(self.ListBag)
        FGUI:GList_clearSelection(self.ListEquip)

        self:GetPageData()
        self:RefrsList()

        self:clearequip()   -- 清除右侧选中道具装备
        self:InitData()
    end)

    self.tipsbg = FGUI:ui_delegate(self._ui.panl_tip)
    self:GetPageData()
    self:equiplist()
    self:baglist()
    self:InitData()
    
    -- 订阅数据层事件
    self._eventTokens = {}
    self._reqBusy = false
    self._reqUnlockTimer = nil
    
    
    -- 装备更新事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("equip_update", handler(self, self.onUpdata)))

    -- 放入装备随机成功事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("qianghua_success_one", function(data)
        self.selectEquipStdMode = data.equipStdMode
        self.qhequipMakeIndex = data.equipmakeIndex
        self.isbag = data.isbag or 0
        self:GetAddItem(data)
        if self.pageControlle.selectedIndex ~= 3 then
            self:clearitem1()
            self:clearitem2()
            self:clearitem3()
        end
        self:succfont()
    end))
    -- 放入装备材料随机成功事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("qianghua_success_two", function(data)
        self:upitem1num(data.itemID,data.index)
        self:succfont()
    end))
    -- 放入装备当材料事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("qianghua_success_three", function(data)
        self.selectEquipStdMode2 = data.equipStdMode
        self.qhequipMakeIndex2 = data.equipmakeIndex
        self.clIsBag = data.isbag or 0
        self:addequipshowCL(data)
    end))
    
    -- 强化更新事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("qianghua_update", function(data)
        self:UnlockReqLock()
        self:GetPageData()
        self:RefrsList()
        if tonumber(data.param1) == 0 then
            self._qhSnap = nil
            self:clearequip()
        else
            self:TryAutoReinsert(data)
        end
        if self.pageControlle.selectedIndex == 1 then
            self:RefreshQHStoneAndStars()
        end
    end))
    
    -- 赋予更新事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("fuyu_update", function(data)
        self:UnlockReqLock()
        self.qhequiplv = tonumber(data.param2)
        self:GetPageData()
        self:GetAddItem()
        self:RefrsList()
        self:TryAutoReinsertFY(data)
        self:succfont()
    end))
    
    -- 合成更新事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("hecheng_update", function(data)
        self:UnlockReqLock()
        self:GetPageData()
        self:RefrsList()
        self:TryAutoReinsertHC(data)
        self:succfont()
    end))

     -- 合成更新事件
    table.insert(self._eventTokens, EquipDuanZaoData:Subscribe("zhuhe_update", function(data)
        self:UnlockReqLock()
        self:GetPageData()
        self:GetAddItem()
        self:RefrsList()
        self:clearequip()
        self:succfont()
    end))

end

-----------------------------------------------------------------------
--- Enter: 界面打开时调用（参数page可指定打开界面页签）
-----------------------------------------------------------------------
function EquipDuanZao:Enter(page)
    page = tonumber(page) or 1
    local obj = FGUI:GetChildAt(self._ui.List_Page, page - 1)
    FGUI:GButton_FireClick(obj, true, true)
    -- 引导相关的
    GuideMain.GuideQiangHua = self
end
-----------------------------------------------------------------------
--- Exit: 界面关闭时调用（参数page可指定关闭界面页签）
-----------------------------------------------------------------------
function EquipDuanZao:Exit()
    self:ClearQhBtnCd()
    -- 引导相关的
    GuideMain.GuideQiangHua = ""
end

-----------------------------------------------------------------------
-----------------------------------------------------------------------
--- Destroy: 销毁界面时注销事件
-----------------------------------------------------------------------
function EquipDuanZao:Destroy()
    self:ClearQhBtnCd()
    self:UnlockReqLock()
    SL:UnRegisterLUAEvent(LUA_EVENT_TAKE_ON_EQUIP_SUCCESS, "EquipDuanZao")
    -- 取消所有订阅
    if self._eventTokens then
        for _, token in ipairs(self._eventTokens) do
            EquipDuanZaoData:Get():Unsubscribe(token)
        end
        self._eventTokens = nil
    end
    -- 清除数据层缓存
    EquipDuanZaoData._equipList = {}
    EquipDuanZaoData._bagItemList = {}
end

function EquipDuanZao:onUpdata()
    self:GetPageData()
    self:RefrsList()
    self:clearequip()
    self:InitData()
end
-----------------------------------------------------------------------
--- InitData: 初始化右侧功能区数据和事件
-----------------------------------------------------------------------
function EquipDuanZao:InitData()
    -- 根据页签选中初始化右侧面板及相关事件绑定
    if self.pageControlle.selectedIndex == 0 then
        self.rightbg = FGUI:ui_delegate(self._ui.panl_hc)
    elseif self.pageControlle.selectedIndex == 1 then
        self.rightbg = FGUI:ui_delegate(self._ui.panl_qh)
    elseif self.pageControlle.selectedIndex == 2 then
        self.rightbg = FGUI:ui_delegate(self._ui.panl_fy)
    elseif self.pageControlle.selectedIndex == 3 then
        self.rightbg = FGUI:ui_delegate(self._ui.panl_zh)
    end

    -- 判断是否选择了复选框（强化页已移除元宝勾选）
    self.checkBoxIsSelected = nil
    if self.rightbg.ischeck then
        self.checkBoxIsSelected = FGUI:getController(self.rightbg.ischeck, "isSelected")
        FGUI:setOnClickEvent(self.rightbg.ischeck, handler(self, self.checkBoxIsSelectedClicked))
    end
    -- 判断是否打开了tips
    self.tipsControlle = FGUI:getController(self.component, "tips")
    self.tipinfoScro = FGUI:ui_delegate(self.tipsbg.infoScro)
    FGUI:GRichTextField_setText(self.tipinfoScro['n3'], EquipQHTab[self.pageControlle.selectedIndex + 1]['TIPS'])
    FGUI:GRichTextField_setText(self.tipsbg['title'], EquipQHTab[self.pageControlle.selectedIndex + 1]['title'])
    FGUI:Controller_setSelectedIndex(self.tipsControlle,self.tipsControlle.selectedIndex == 0 and 0 or 0)
    -- 点击tips
    FGUI:setOnClickEvent(self._ui.btntips, handler(self, self.btnTipsClicked))
    FGUI:setOnClickEvent(self.tipsbg.closetips, handler(self, self.btnTipsClicked))
    self.chkReinsertCtrl = nil
    self.chkProtectCtrl = nil
    if self.rightbg.chk_reinsert then
        self.chkReinsertCtrl = FGUI:getController(self.rightbg.chk_reinsert, "isSelected")
        FGUI:setOnClickEvent(self.rightbg.chk_reinsert, handler(self, self.chkReinsertClicked))
    end
    if self.rightbg.chk_protect then
        self.chkProtectCtrl = FGUI:getController(self.rightbg.chk_protect, "isSelected")
        FGUI:setOnClickEvent(self.rightbg.chk_protect, handler(self, self.chkProtectClicked))
    end
    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)

    self.xzitem1, self.xzitem2 = nil, nil
    self.xzqhitem1, self.xzqhitem2, self.xzqhitem3, self.xzqhitem4 = nil, nil, nil, nil
    self.costitem1 = nil
    if self.rightbg.xzitem1 then
        self.xzitem1 = FGUI:ui_delegate(self.rightbg.xzitem1)
    end
    if self.rightbg.xzitem2 then
        self.xzitem2 = FGUI:ui_delegate(self.rightbg.xzitem2)
    end
    if self.rightbg.xzqhitem1 then
        self.xzqhitem1 = FGUI:ui_delegate(self.rightbg.xzqhitem1)
    end
    if self.rightbg.xzqhitem2 then
        self.xzqhitem2 = FGUI:ui_delegate(self.rightbg.xzqhitem2)
    end
    if self.rightbg.xzqhitem3 then
        self.xzqhitem3 = FGUI:ui_delegate(self.rightbg.xzqhitem3)
    end
    if self.rightbg.xzqhitem4 then
        self.xzqhitem4 = FGUI:ui_delegate(self.rightbg.xzqhitem4)
    end
    if self.rightbg.costitem1 then
        self.costitem1 = FGUI:ui_delegate(self.rightbg.costitem1)
    end
    self.qhequipMakeIndex = 0
    self.qhitem1, self.qhitem2, self.qhitem3, self.qhitem4 = 0, 0, 0, 0
    self.selectEquipStdMode = 0
    self.selectEquipID = 0
    self.qhequiplv = 0  -- 选中装备对应功能等级
    self.qhitem3Makeid = 0
    self.hcStoneIds = { 0, 0, 0, 0 }
    self.hcStoneMakeIds = { 0, 0, 0, 0 }
    self.hcActiveSlot = 1
    self.additemshowlist = {}

    if self.pageControlle.selectedIndex == 0 then
        self:EnsureHcMultiSlots()
        self:BindHcSlotEvents()
        if self.rightbg.qhbtn then
            FGUI:setVisible(self.rightbg.qhbtn, false)
        end
    elseif self.pageControlle.selectedIndex == 1 then
        self:RefreshQHStoneAndStars()
    end

    FGUI:setOnClickEvent(self.rightbg['qhbtn'], function()
        if self.pageControlle.selectedIndex == 0 then
            -- 合成页改为各孔独立按钮，保留兜底
            if self:IsQhBtnInCd() then return end
            self:SendHeChengRequest(self.hcActiveSlot or 1)
        elseif self.pageControlle.selectedIndex == 2 then
            self:OnFuYuBtnClicked()
        elseif self.pageControlle.selectedIndex == 3 then
            --组合
            if self:IsQhBtnInCd() then return end
            if self.qhequipMakeIndex == 0 or self.qhequipMakeIndex2 == 0 then
                SL:ShowSystemTips("请先放入门甲和满4孔披风！")
                return
            end
            if tonumber(self.selectEquipStdMode) ~= 53 then
                SL:ShowSystemTips("组合主槽只能放门甲！")
                return
            end
            local menJiaData = nil
            if self.isbag == 0 then
                menJiaData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
            else
                menJiaData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
            end
            local menJiaHcnum = 0
            if menJiaData and menJiaData.Values then
                for j = 1, #menJiaData.Values do
                    if menJiaData.Values[j]['Id'] == 2 then
                        menJiaHcnum = menJiaData.Values[j]['Value']
                        break
                    end
                end
            end
            local function doZhuHe()
                self:SendZhuHeRequest()
            end
            if menJiaHcnum >= 4 then
                local dialogData = {}
                dialogData.title = "温馨提醒"
                dialogData.btnDesc = { "取消", "确定组合" }
                dialogData.str = "当前门甲已有热血石属性，组合后将覆盖原有属性，是否继续？"
                dialogData.maskClose = false
                dialogData.callback = function(tag)
                    if tag == 2 then
                        doZhuHe()
                    end
                end
                SL:OpenCommonDialog(dialogData)
            else
                doZhuHe()
            end
        elseif self.pageControlle.selectedIndex == 1 then
            self:OnQiangHuaBtnClicked()
        end
    end)
    FGUI:setOnClickEvent(self.rightbg['btn_clear'], function()
        self:clearequip()
        self:succfont()
    end)
    self:BindSlotCloseButtons()

end

-----------------------------------------------------------------------
--- EnsureHcMultiSlots: 合成页保证 4 石槽 + 4 合成按钮（未发布 FGUI 时运行时补齐）
-----------------------------------------------------------------------
function EquipDuanZao:EnsureHcMultiSlots()
    if not self.rightbg or self.pageControlle.selectedIndex ~= 0 then
        return
    end
    local panel = self._ui and self._ui.panl_hc
    if not panel then
        return
    end
    self._hcExtraSlots = self._hcExtraSlots or {}
    self._hcExtraBtns = self._hcExtraBtns or {}
    local slotPos = {
        { 28, 120 }, { 148, 120 }, { 268, 120 }, { 388, 120 },
    }
    local btnPos = {
        { 22, 205 }, { 142, 205 }, { 262, 205 }, { 382, 205 },
    }
    for i = 1, 4 do
        local slotName = "xzqhitem" .. i
        local slotObj = self.rightbg[slotName] or self._hcExtraSlots[i]
        if not slotObj then
            slotObj = FGUI:CreateObject(panel, "A_EquipDuanZao", "item_select2", false)
            if slotObj then
                pcall(function() slotObj.name = slotName end)
                local c1 = FGUI:getController(slotObj, "c1")
                local c3 = FGUI:getController(slotObj, "c3")
                if c1 then FGUI:Controller_setSelectedIndex(c1, 8) end
                if c3 then FGUI:Controller_setSelectedIndex(c3, 3) end
                self._hcExtraSlots[i] = slotObj
            end
        end
        if slotObj then
            self.rightbg[slotName] = slotObj
            self._hcExtraSlots[i] = slotObj
            FGUI:setPosition(slotObj, slotPos[i][1], slotPos[i][2])
            FGUI:setVisible(slotObj, true)
            self["xzqhitem" .. i] = FGUI:ui_delegate(slotObj)
            local slotUi = self["xzqhitem" .. i]
            if slotUi and slotUi.n10 then
                FGUI:GTextField_setText(slotUi.n10, "合成石" .. i)
            end
        end
        local btnName = "qhbtn" .. i
        local btnObj = self.rightbg[btnName] or self._hcExtraBtns[i]
        if not btnObj then
            btnObj = FGUI:CreateObject(panel, "A_EquipDuanZao", "fangbtn", false)
            if btnObj then
                pcall(function() btnObj.name = btnName end)
                FGUI:setSize(btnObj, 85, 40)
                FGUI:GButton_setTitle(btnObj, "合成")
                self._hcExtraBtns[i] = btnObj
            end
        end
        if btnObj then
            self.rightbg[btnName] = btnObj
            self._hcExtraBtns[i] = btnObj
            FGUI:setPosition(btnObj, btnPos[i][1], btnPos[i][2])
            FGUI:setVisible(btnObj, true)
        end
    end
    if self.rightbg.xzequip then
        FGUI:setPosition(self.rightbg.xzequip, 213, 18)
    end
    if self.rightbg.xzitem1 then
        FGUI:setPosition(self.rightbg.xzitem1, 213, 320)
    end
    if self.rightbg.costfont3 then
        FGUI:setPosition(self.rightbg.costfont3, 137, 260)
    end
    if self.rightbg.costfont4 then
        FGUI:setPosition(self.rightbg.costfont4, 112, 288)
    end
    if self.rightbg.costfont2 then
        FGUI:setPosition(self.rightbg.costfont2, 24, 433)
    end
    if self.rightbg.costitem1 then
        FGUI:setPosition(self.rightbg.costitem1, 80, 443)
    end
    if self.rightbg.ischeck then
        FGUI:setPosition(self.rightbg.ischeck, 279, 430)
    end
    if self.rightbg.costfont1 then
        FGUI:setPosition(self.rightbg.costfont1, 321, 419)
    end
    if self.rightbg.btn_clear then
        FGUI:setPosition(self.rightbg.btn_clear, 170, 510)
    end
    if self.rightbg.qhbtn then
        FGUI:setVisible(self.rightbg.qhbtn, false)
    end
    if self.rightbg.n40 then FGUI:setVisible(self.rightbg.n40, false) end
    if self.rightbg.n41 then FGUI:setVisible(self.rightbg.n41, false) end
end

-----------------------------------------------------------------------
--- BindHcSlotEvents: 合成页槽位选择 + 独立合成按钮
-----------------------------------------------------------------------
function EquipDuanZao:BindHcSlotEvents()
    if self.pageControlle.selectedIndex ~= 0 then
        return
    end
    for i = 1, 4 do
        local slotObj = self.rightbg and self.rightbg["xzqhitem" .. i]
        if slotObj then
            FGUI:setOnClickEvent(slotObj, function()
                self:SetHcActiveSlot(i)
            end)
        end
        local btnObj = self.rightbg and self.rightbg["qhbtn" .. i]
        if btnObj then
            FGUI:setOnClickEvent(btnObj, function()
                if self:IsQhBtnInCd() then return end
                self:SendHeChengRequest(i)
            end)
        end
    end
    self:SetHcActiveSlot(self.hcActiveSlot or 1)
end

function EquipDuanZao:SetHcActiveSlot(slot)
    slot = tonumber(slot) or 1
    if slot < 1 then slot = 1 end
    if slot > 4 then slot = 4 end
    self.hcActiveSlot = slot
    for i = 1, 4 do
        local slotUi = self["xzqhitem" .. i]
        if slotUi and slotUi.shan_di then
            FGUI:setVisible(slotUi.shan_di, i == slot)
        end
    end
end

function EquipDuanZao:GetHcSlotUi(slot)
    return self["xzqhitem" .. (tonumber(slot) or 0)]
end

function EquipDuanZao:ClearHcStoneSlot(slot)
    slot = tonumber(slot) or 0
    if slot < 1 or slot > 4 then return end
    local slotUi = self:GetHcSlotUi(slot)
    if slotUi then
        if slotUi.itemRoot and FGUI:GetChildCount(slotUi.itemRoot) > 0 then
            FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
        end
        if slotUi.num then
            FGUI:GTextField_setText(slotUi.num, "")
        end
        self:setSlotCloseVisible(slotUi, false)
    end
    if self.hcStoneIds then
        self.hcStoneIds[slot] = 0
    end
    if self.hcStoneMakeIds then
        self.hcStoneMakeIds[slot] = 0
    end
    if slot == 1 then
        self.qhitem3 = 0
        self.qhitem3Makeid = 0
    end
end

function EquipDuanZao:ShowHcStoneInSlot(slot, itemID, makeIndex)
    slot = tonumber(slot) or 0
    itemID = tonumber(itemID) or 0
    if slot < 1 or slot > 4 or itemID == 0 then return end
    local slotUi = self:GetHcSlotUi(slot)
    if not slotUi or not slotUi.itemRoot then return end
    if FGUI:GetChildCount(slotUi.itemRoot) > 0 then
        FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
    end
    local itemData = SL:GetValue("ITEM_DATA", itemID)
    if not itemData then return end
    local extData = {}
    extData.hideTip = false
    extData.itemTipData = { isEquipQH = false }
    extData.clickCallback = false
    extData.doubleClickCallback = false
    extData.bgVisible = false
    local itemobj = ItemUtil:ItemShow_Create(itemData, slotUi.itemRoot, extData)
    if itemobj and itemobj.hideArrow then
        itemobj:hideArrow()
    end
    FGUI:setVisible(slotUi.itemRoot, true)
    self:setSlotCloseVisible(slotUi, true)
    self.hcStoneIds = self.hcStoneIds or { 0, 0, 0, 0 }
    self.hcStoneMakeIds = self.hcStoneMakeIds or { 0, 0, 0, 0 }
    self.hcStoneIds[slot] = itemID
    self.hcStoneMakeIds[slot] = makeIndex or 0
    if slot == 1 then
        self.qhitem3 = itemID
        self.qhitem3Makeid = makeIndex or 0
    end
end

-----------------------------------------------------------------------
--- baglist: 背包装备列表初始化
-----------------------------------------------------------------------
function EquipDuanZao:baglist()
    self.ListBag = self._ui.List_bag
    FGUI:GList_itemRenderer(self.ListBag, handler(self, self.ListViewCellsItemRenderer))
    FGUI:GList_setVirtual(self.ListBag)
    FGUI:GList_setNumItems(self.ListBag, (#bagequiplist <= 49 and 56 or #bagequiplist + 7))
    FGUI:GList_addOnClickItemEvent(self.ListBag, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        local index = FGUI:GetIntData(itemRoot)
        local selectedIndex = FGUI:GList_getSelectedIndex(self.ListBag)
        if bagequiplist[index] then
            -- self.selectEquipStdMode = bagequiplist[index].StdMode
            -- self.qhequipMakeIndex = bagequiplist[index].MakeIndex
            -- self:GetAddItem()
            -- self:upitem2num()
            -- self:succfont()
            self.page2selectindex = selectedIndex
        else
            if self.page2selectindex > 0 then
                FGUI:GList_setSelectedIndex(self.ListBag, self.page2selectindex)
            else
                FGUI:GList_removeSelection(self.ListBag, selectedIndex)
            end
        end 
    end)
end

-----------------------------------------------------------------------
--- equiplist: 身上装备列表初始化
-----------------------------------------------------------------------
function EquipDuanZao:equiplist()
    self.ListEquip = self._ui.List_equip
    FGUI:GList_itemRenderer(self.ListEquip, handler(self, self.ListViewCellsEquipRenderer))
    FGUI:GList_setVirtual(self.ListEquip)
    FGUI:GList_setNumItems(self.ListEquip, 18)
    FGUI:GList_addOnClickItemEvent(self.ListEquip, function(context)
        local itemRoot = FGUI:GetChild(context.data, "itemRoot")
        local index = FGUI:GetIntData(itemRoot)
        local selectedIndex = FGUI:GList_getSelectedIndex(self.ListEquip)
        if equipposlist[index] then
            -- self.selectEquipStdMode = equipposlist[index].StdMode
            -- self.qhequipMakeIndex = equipposlist[index].MakeIndex
            -- self:GetAddItem()
            -- self:upitem2num()
            -- self:succfont()
            self.page1selectindex = selectedIndex
        else
            if self.page1selectindex > 0 then
                FGUI:GList_setSelectedIndex(self.ListEquip, self.page1selectindex)
            else
                FGUI:GList_removeSelection(self.ListEquip, selectedIndex)
            end
        end 
    end)
end

-----------------------------------------------------------------------
--- ListViewCellsItemRenderer: 背包装备列表渲染函数
-----------------------------------------------------------------------
function EquipDuanZao:ListViewCellsItemRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    if bagequiplist[idx + 1] then
        local extData = {}
        extData.hideTip = false -- 是否隐藏默认的Tip
        extData.itemTipData = { -- 放入按钮
            isSelectEquip = self.qhequipMakeIndex ~= 0,
            isEquipQH = EquipQHItemTab[bagequiplist[idx + 1].ID] and 1 or 2, 
            MakeIndex  = bagequiplist[idx + 1].MakeIndex,
            StdMode = bagequiplist[idx + 1].StdMode or -1,
            itemID = bagequiplist[idx + 1].ID, -- 道具ID
            isbag = 1, -- 是否背包
            duanZaoPage = (self.pageControlle.selectedIndex == 3) and 4 or 0,
        }

        extData.clickCallback = function ()
            if self.pageControlle.selectedIndex == 3 then
                extData.itemTipData.duanZaoPage = 4
                extData.itemTipData.isSelectEquip = self.qhequipMakeIndex ~= 0
            else
                extData.itemTipData.duanZaoPage = 0
                extData.itemTipData.isEquipForMaterials = nil
                extData.itemTipData.msg = nil
                extData.itemTipData.isSelectEquip = self.qhequipMakeIndex ~= 0
            end
            extData.itemTipData.SelectLv = self.qhequiplv or 0
            extData.itemTipData.SelectStdmode = self.selectEquipStdMode or -1
            extData.itemTipData.SelectEquipID = self.selectEquipID or 0
        end -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        if self.pageControlle.selectedIndex == 3 and bagequiplist[idx + 1].StdMode == 54 then
            extData.itemTipData.isEquipForMaterials = true
            local equipItemData = bagequiplist[idx + 1]
            if equipItemData.hcnum>= 4 then
                --4条以上的合成石属性可以合成
            else
                extData.itemTipData.msg = "合成石属性不满4条，无法组合"
            end
        end

        local itemobj = ItemUtil:ItemShow_Create(bagequiplist[idx + 1], itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

-----------------------------------------------------------------------
--- ListViewCellsEquipRenderer: 身上装备列表渲染函数
-----------------------------------------------------------------------
function EquipDuanZao:ListViewCellsEquipRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    FGUI:SetIntData(itemRoot, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    if equipposlist[idx + 1] then
        local extData = {}
        extData.hideTip = false -- 是否隐藏默认的Tip
        extData.clickCallback = false -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        extData.itemTipData = { -- 放入按钮
            isEquipQH = 1 , 
            MakeIndex  = equipposlist[idx + 1].MakeIndex,
            StdMode = equipposlist[idx + 1].StdMode,
            isbag = 0, -- 是否背包
            SelectEquipID = self.selectEquipID,
            isSelectEquip = self.qhequipMakeIndex ~= 0,
            duanZaoPage = (self.pageControlle.selectedIndex == 3) and 4 or 0,
        }
        if self.pageControlle.selectedIndex == 3 and equipposlist[idx + 1].StdMode == 54 then
            extData.itemTipData.isEquipForMaterials = true
            local equipItemData = equipposlist[idx + 1]
            if equipItemData.hcnum>= 4 then
                --4条以上的合成石属性可以合成
            else
                extData.itemTipData.msg = "合成石属性不满4条，无法组合"
            end
        end

        local itemobj = ItemUtil:ItemShow_Create(equipposlist[idx + 1], itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end



-----------------------------------------------------------------------
--- GetPageData: 获取当前页签数据，重新组织equipposlist、bagequiplist、bagitemlist
-----------------------------------------------------------------------
function EquipDuanZao:GetPageData()
    EquipDuanZaoData._equipList = {}
    EquipDuanZaoData._bagItemList = {}
    self.page1selectindex = 0
    self.page2selectindex = 0
    local page = self.pageControlle.selectedIndex + 1
    equipposlist = {}
    bagequiplist = {}
    bagitemlist = {}
    local bagData = SL:GetValue("BAG_DATA")
    local csindex = 0
    for i, data in pairs(bagData) do
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", data, data.ID)
        if isequip then
            local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i)
            local yhcnum, maxhcnum, qhlv,fylv = 0, equipData.SyntheticStone or 0, 0,0
            -- local maxqhlv = EquipQHItemTab[1].maxQHLv or 0
            if equippos2[page][equipData.StdMode] then
                local maxqhlv = EquipQHTab[equippos2[page][equipData.StdMode]].maxLv or 0
                for j = 1, #equipData.Values do
                    if equipData.Values[j]['Id'] == 2 then
                        yhcnum = equipData.Values[j]['Value']
                    elseif equipData.Values[j]['Id'] == 0 then
                        qhlv = equipData.Values[j]['Value']
                    elseif equipData.Values[j]['Id'] == 1 then
                        fylv = equipData.Values[j]['Value']
                    end
                end
                equipData.hcnum = yhcnum
                equipData.qhlv = qhlv
                equipData.fylv = fylv
                if (page == 1 and (yhcnum < maxhcnum and maxhcnum > 0)) then
                    table.insert(bagequiplist, equipData)
                elseif (page == 2 and qhlv < maxqhlv) then
                    table.insert(bagequiplist, equipData)
                elseif page == 3 then
                    table.insert(bagequiplist, equipData)
                elseif page == 4 then
                    --门甲 披风
                    table.insert(bagitemlist, equipData)
                end
                csindex = csindex + 1
            end
        else
            if EquipQHItemTab[data.ID] then
                local newtab = EquipQHItemTab[data.ID]['showPage']
                if type(newtab) == 'table' then
                    for j = 1, #newtab do
                        if page == newtab[j] then
                            table.insert(bagitemlist, data)
                            break
                        end
                    end
                elseif type(newtab) == 'number' then
                    if page == newtab then
                        table.insert(bagitemlist, data)
                    end
                end
            end
        end
    end
    
    -- for k, v in pairs(EquipQHItemTab) do
    --     local data = SL:GetValue("ITEM_DATA", k)
    --     for i = 1, #v['showPage'] do
    --         if page == v['showPage'][i] then
    --             table.insert(bagitemlist, data)
    --         end
    --     end
    -- end

    table.sort(bagitemlist, function(a, b)
        -- 首先按ID排序，ID小的在前
        if a.ID ~= b.ID then
            return a.ID < b.ID
        end
        
        -- ID相同的情况，先处理ExAbil的特殊情况（页面1）
        if page == 1 and a.ExAbil and b.ExAbil then
            -- 安全获取属性值，避免空值错误
            local abilA = a.ExAbil.abil and a.ExAbil.abil[1] and a.ExAbil.abil[1]['v'] and a.ExAbil.abil[1]['v'][1]
            local abilB = b.ExAbil.abil and b.ExAbil.abil[1] and b.ExAbil.abil[1]['v'] and b.ExAbil.abil[1]['v'][1]
            
            if abilA and abilB then
                -- 先比较第二个值，大的在前
                if abilA[2] ~= abilB[2] then
                    return abilA[2] > abilB[2]
                end
                -- 第二个值相同，比较第三个值，大的在前
                return (abilA[3] or 0) > (abilB[3] or 0)
            end
        end
        -- 默认情况
        return false
    end)   
    table.sort(bagequiplist, function(a, b)
        -- 定义优先级映射：属性名 -> 优先级值
        local priorityMap = {
            hcnum = 1,
            qhlv = 2,
            fylv = 3
        }
        
        -- 获取项目的优先级和对应的属性名
        local function getPriority(item)
            for attr, priority in pairs(priorityMap) do
                if item[attr] and item[attr] > 0 then
                    return priority, attr
                end
            end
            return 999, nil  -- 默认低优先级
        end
        
        local priorityA, attrA = getPriority(a)
        local priorityB, attrB = getPriority(b)
        -- 1. 按优先级排序，优先级低的在后
        if priorityA ~= priorityB then
            return priorityA < priorityB
        end
        
        -- 2. 优先级相同时，按对应属性值排序，大的在前
        if attrA then
            return (a[attrA] or 0) > (b[attrB] or 0)
        end
        
        -- 3. 按ID排序，ID小的在前
        return a.ID < b.ID
    end)   
    for i=#bagitemlist,1,-1 do
        table.insert(bagequiplist,1, bagitemlist[i])
    end
    for i = 1, #equippos[page] do
        local equipData = SL:GetValue("EQUIP_DATA_BY_POS", equippos[page][i])
        if equipData then
            local yhcnum, maxhcnum, qhlv,fylv = 0, equipData.SyntheticStone or 0, 0,0
            if equippos2[page][equipData.StdMode] then
                local maxqhlv = EquipQHTab[equippos2[page][equipData.StdMode]].maxLv or 0
                for j = 1, #equipData.Values do
                    if equipData.Values[j]['Id'] == 2 then
                        yhcnum = equipData.Values[j]['Value']
                    elseif equipData.Values[j]['Id'] == 0 then
                        qhlv = equipData.Values[j]['Value']
                    elseif equipData.Values[j]['Id'] == 1 then
                        fylv = equipData.Values[j]['Value']
                    end
                end
                equipData.hcnum = yhcnum
                equipData.qhlv = qhlv
                equipData.fylv = fylv
                if (page == 1 and (yhcnum < maxhcnum and maxhcnum > 0)) then
                    table.insert(equipposlist, equipData)
                elseif (page == 2 and qhlv < maxqhlv) then
                    table.insert(equipposlist, equipData)
                elseif page == 3 then
                    table.insert(equipposlist, equipData)
                elseif page == 4 then
                    table.insert(equipposlist, equipData)
                end
            end
        end
    end
    EquipDuanZaoData._equipList = equipposlist
    EquipDuanZaoData._bagItemList = bagequiplist
end

-----------------------------------------------------------------------
--- RefrsList: 刷新所有列表
-----------------------------------------------------------------------
function EquipDuanZao:RefrsList()
    FGUI:GList_setNumItems(self.ListBag, (#bagequiplist <= 49 and 56 or #bagequiplist + 7))
    FGUI:GList_refreshVirtualList(self.ListBag)  -- 刷新背包装备列表

    FGUI:GList_setNumItems(self.ListEquip, 49)
    FGUI:GList_refreshVirtualList(self.ListEquip)  -- 刷新身上装备列表
end

-----------------------------------------------------------------------
--- GetAddItem: 获取当前提升道具数据并过滤符合等级的道具
-----------------------------------------------------------------------
function EquipDuanZao:GetAddItem(data)
    -- 更新装备显示
    self:addequipshow(data)
end

-----------------------------------------------------------------------
--- checkBoxIsSelectedClicked: 复选框点击事件
-----------------------------------------------------------------------
function EquipDuanZao:checkBoxIsSelectedClicked()
    if not self.checkBoxIsSelected then return end
    FGUI:Controller_setSelectedIndex(self.checkBoxIsSelected,self.checkBoxIsSelected.selectedIndex == 1 and 0 or 1)
    self:succfont()
end

-----------------------------------------------------------------------
--- btnTipsClicked: 点击tips事件
-----------------------------------------------------------------------
function EquipDuanZao:btnTipsClicked()
    FGUI:Controller_setSelectedIndex(self.tipsControlle,self.tipsControlle.selectedIndex == 1 and 0 or 1)
end

-----------------------------------------------------------------------
--- 槽位右上角 X：显隐与点击
-----------------------------------------------------------------------
function EquipDuanZao:setSlotCloseVisible(slotUi, visible)
    if slotUi and slotUi.closeitembtn then
        FGUI:setVisible(slotUi.closeitembtn, visible == true)
    end
end

function EquipDuanZao:hideAllSlotCloseButtons()
    self:setSlotCloseVisible(self.xzequip, false)
    self:setSlotCloseVisible(self.xzitem1, false)
    self:setSlotCloseVisible(self.xzitem2, false)
    self:setSlotCloseVisible(self.xzqhitem1, false)
    self:setSlotCloseVisible(self.xzqhitem2, false)
    self:setSlotCloseVisible(self.xzqhitem3, false)
    self:setSlotCloseVisible(self.xzqhitem4, false)
end

function EquipDuanZao:BindSlotCloseButtons()
    if self.xzequip and self.xzequip.closeitembtn then
        FGUI:setOnClickEvent(self.xzequip.closeitembtn, function()
            self:clearEquipOnly()
            self:succfont()
        end)
    end
    if self.xzitem1 and self.xzitem1.closeitembtn then
        FGUI:setOnClickEvent(self.xzitem1.closeitembtn, function()
            self:clearitem1()
            self:succfont()
        end)
    end
    if self.xzitem2 and self.xzitem2.closeitembtn then
        FGUI:setOnClickEvent(self.xzitem2.closeitembtn, function()
            self:clearitem2()
            self:succfont()
        end)
    end
    local function bindQhStoneClose(slotUi)
        if slotUi and slotUi.closeitembtn then
            FGUI:setOnClickEvent(slotUi.closeitembtn, function()
                self:clearQhStoneSlots()
                self:succfont()
            end)
        end
    end
    if self.pageControlle.selectedIndex == 0 then
        for i = 1, 4 do
            local slotUi = self["xzqhitem" .. i]
            if slotUi and slotUi.closeitembtn then
                FGUI:setOnClickEvent(slotUi.closeitembtn, function()
                    self:ClearHcStoneSlot(i)
                    self:succfont()
                end)
            end
        end
    else
        if self.xzqhitem1 and self.xzqhitem1.closeitembtn then
            FGUI:setOnClickEvent(self.xzqhitem1.closeitembtn, function()
                if self.pageControlle.selectedIndex == 3 then
                    self:clearZhuHeCloak()
                else
                    self:clearQhStoneSlots()
                end
                self:succfont()
            end)
        end
        bindQhStoneClose(self.xzqhitem2)
        bindQhStoneClose(self.xzqhitem3)
    end
end

function EquipDuanZao:clearZhuHeCloak()
    if self.xzqhitem1 and self.xzqhitem1.itemRoot and FGUI:GetChildCount(self.xzqhitem1.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzqhitem1.itemRoot, 0, true)
    end
    self.qhequipMakeIndex2 = 0
    self.clIsBag = 0
    self:setSlotCloseVisible(self.xzqhitem1, false)
end

function EquipDuanZao:clearEquipOnly()
    if self.xzequip and FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    self.isbag = 0
    self.clIsBag = 0
    self.selectEquipStdMode = 0
    self.selectEquipID = 0
    self.qhequipMakeIndex = 0
    self.qhequiplv = 0
    self.SelectEquipHcNum = 0
    FGUI:GList_clearSelection(self.ListBag)
    FGUI:GList_clearSelection(self.ListEquip)
    self:setSlotCloseVisible(self.xzequip, false)
    if self.pageControlle and self.pageControlle.selectedIndex == 1 then
        self:RefreshQHStoneAndStars()
    end
end

function EquipDuanZao:clearQhStoneSlots()
    if self.pageControlle.selectedIndex == 0 then
        for i = 1, 4 do
            self:ClearHcStoneSlot(i)
        end
    else
        local slots = { self.xzqhitem1, self.xzqhitem2, self.xzqhitem3 }
        for i = 1, #slots do
            local slotUi = slots[i]
            if slotUi then
                if slotUi.itemRoot and FGUI:GetChildCount(slotUi.itemRoot) > 0 then
                    FGUI:RemoveChildAt(slotUi.itemRoot, 0, true)
                end
                if slotUi.num then
                    FGUI:GTextField_setText(slotUi.num, "")
                end
                self:setSlotCloseVisible(slotUi, false)
                if self.selectEquipStdMode == 0 and self.pageControlle.selectedIndex ~= 3 then
                    if slotUi.itemRoot then
                        FGUI:setVisible(slotUi.itemRoot, false)
                    end
                end
            end
        end
        self.qhitem3 = 0
        self.qhitem3Makeid = 0
    end
    if self.rightbg and self.rightbg.costfont4 then
        FGUI:GTextField_setText(self.rightbg.costfont4, "")
    end
end

-----------------------------------------------------------------------
--- clearitem1: 清理幸运符显示框
-----------------------------------------------------------------------
function EquipDuanZao:clearitem1()
    if self.xzitem1 and FGUI:GetChildCount(self.xzitem1.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzitem1.itemRoot, 0, true)
    end
    self.qhitem1 = 0
    self:setSlotCloseVisible(self.xzitem1, false)
end

-----------------------------------------------------------------------
--- clearitem2: 清理提升道具显示框
-----------------------------------------------------------------------
function EquipDuanZao:clearitem2()
    if self.xzitem2 and FGUI:GetChildCount(self.xzitem2.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzitem2.itemRoot, 0, true)
    end
    self.qhitem2 = 0
    self:setSlotCloseVisible(self.xzitem2, false)
end

-----------------------------------------------------------------------
--- clearitem3: 清理其他消耗材料显示框
-----------------------------------------------------------------------
function EquipDuanZao:clearitem3()
    self:clearQhStoneSlots()
    if self.rightbg and self.rightbg.costfont2 then
        FGUI:setVisible(self.rightbg.costfont2, false)
    end
    if self.rightbg and self.rightbg.costitem1 then
        FGUI:setVisible(self.rightbg.costitem1, false)
    end
end

-----------------------------------------------------------------------
--- addequipshow: 选中道具右侧更新显示
-----------------------------------------------------------------------
function EquipDuanZao:addequipshow(data)
    local shanType = data and data.index or 0
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    local itemData = {}
    if self.qhequipMakeIndex ~= 0 then
        if self.isbag == 0 then
            itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        else
            itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        end
        self.selectEquipID = itemData.ID or 0
        self.SelectEquipHcNum = 0
        if itemData and itemData.Values then
            for j = 1, #itemData.Values do
                if itemData.Values[j]['Id'] == 2 then
                    self.SelectEquipHcNum = itemData.Values[j]['Value']
                    break
                end
            end
        end

        local extData = {}
        extData.hideTip = false -- 是否隐藏默认的Tip
        extData.itemTipData = itemData
        extData.clickCallback = false -- 单击事件回调
        extData.doubleClickCallback = false -- 双击事件回调
        extData.bgVisible = false -- 背景隐藏
        extData.itemTipData = { -- 放入按钮
            isEquipQH = false
        }
        self.qhequiplv = 0
        if self.pageControlle.selectedIndex == 0 and itemData then
            for i = 1, #itemData.Values do
                if itemData.Values[i]['Id'] == 2 then
                    self.qhequiplv = itemData.Values[i]['Value']
                    break
                end
            end
        elseif self.pageControlle.selectedIndex == 2 and itemData then
            for i = 1, #itemData.Values do
                if itemData.Values[i]['Id'] == 1 then
                    self.qhequiplv = itemData.Values[i]['Value']
                    break
                end
            end
        elseif itemData then
            for i = 1, #itemData.Values do
                if itemData.Values[i]['Id'] == 0 then
                    self.qhequiplv = itemData.Values[i]['Value']
                    break
                end
            end
        end

        -- 闪白底显示
        if EquipShanSuc[1][shanType] then
            FGUI:setVisible(self.xzequip.shan_di, true)
            local timeTab = EquipShanSuc[1][shanType]['time']
            local times = (math.random(timeTab[1], timeTab[2])/1000)
            SL:scheduleEx(self.xzequip.shan_di, function() 
                FGUI:setVisible(self.xzequip.shan_di, false) 
            end, times, 1)
        end
        local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzequip.itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
        self:setSlotCloseVisible(self.xzequip, true)
        if self.pageControlle.selectedIndex == 1 then
            self:RefreshQHStoneAndStars()
        end
    end
end

-----------------------------------------------------------------------
--- GetQHStoneNeed: 按装备合成孔数取配置强化石 ID / 需求数量
-----------------------------------------------------------------------
function EquipDuanZao:GetQHStoneNeed()
    local page = 2
    local qhIdx = equippos2[page] and equippos2[page][self.selectEquipStdMode]
    if not qhIdx or not EquipQHTab[qhIdx] or not EquipQHTab[qhIdx].xhitemList then
        return 0, 0
    end
    local xhIndex = (self.SelectEquipHcNum or 0) + 1
    local row = EquipQHTab[qhIdx].xhitemList[xhIndex]
    if not row then
        return 0, 0
    end
    return tonumber(row[2]) or 0, tonumber(row[3]) or 0
end

-----------------------------------------------------------------------
--- RefreshQHStoneAndStars: 强化页石数显示 + 星级实心
-----------------------------------------------------------------------
function EquipDuanZao:RefreshQHStoneAndStars()
    if self.pageControlle.selectedIndex ~= 1 or not self.rightbg then
        return
    end
    local stoneId, needNum = self:GetQHStoneNeed()
    local haveNum = 0
    if stoneId > 0 then
        haveNum = tonumber(SL:GetValue("ITEMCOUNT", stoneId)) or 0
    end
    if self.qhequipMakeIndex == 0 then
        haveNum = 0
        needNum = 0
    end
    if self.rightbg.stone_num then
        if needNum <= 0 then
            FGUI:GTextField_setText(self.rightbg.stone_num, "强化石：-/-")
            FGUI:GTextField_setColor(self.rightbg.stone_num, "#FFFFFF")
        else
            FGUI:GTextField_setText(self.rightbg.stone_num, string.format("强化石：%d/%d", haveNum, needNum))
            if haveNum >= needNum then
                FGUI:GTextField_setColor(self.rightbg.stone_num, "#00FF00")
            else
                FGUI:GTextField_setColor(self.rightbg.stone_num, "#FF0000")
            end
        end
    end
    local qhIdx = equippos2[2] and equippos2[2][self.selectEquipStdMode]
    if self.rightbg.yuanbao_needed and qhIdx and EquipQHTab[qhIdx] and EquipQHTab[qhIdx].addsucc_arr then
        local needYb = EquipQHTab[qhIdx].addsucc_arr[1] or 0
        FGUI:GTextField_setText(self.rightbg.yuanbao_needed, "元宝：" .. needYb .. " 元宝")
    elseif self.rightbg.yuanbao_needed then
        FGUI:GTextField_setText(self.rightbg.yuanbao_needed, "元宝：0 元宝")
    end
    self:RefreshQHStars()
end

-----------------------------------------------------------------------
--- RefreshQHStars: 按强化等级点亮 stars（实心绿色）
-----------------------------------------------------------------------
function EquipDuanZao:RefreshQHStars()
    if not self.rightbg or not self.rightbg.stars then
        return
    end
    local starsUi = FGUI:ui_delegate(self.rightbg.stars)
    if not starsUi then
        return
    end
    local lv = 0
    if self.qhequipMakeIndex ~= 0 then
        lv = tonumber(self.qhequiplv) or 0
    end
    local qhIdx = equippos2[2] and equippos2[2][self.selectEquipStdMode]
    local maxLv = 10
    if qhIdx and EquipQHTab[qhIdx] and EquipQHTab[qhIdx].maxLv then
        maxLv = tonumber(EquipQHTab[qhIdx].maxLv) or 10
    end
    if maxLv > 10 then maxLv = 10 end
    for i = 1, 10 do
        local star = starsUi[string.format("star%02d", i)]
        if star then
            FGUI:setVisible(star, i <= maxLv)
            if i <= lv then
                -- 实心绿色
                FGUI:GGraph_setColor(star, "#00FF00")
            else
                -- 空心（透明/暗）
                FGUI:GGraph_setColor(star, "#666666")
            end
        end
    end
end
-----------------------------------------------------------------------
--- addequipshow: 添加装备当材料更新显示
-----------------------------------------------------------------------
function EquipDuanZao:addequipshowCL(data, isbag)
    if not self.xzqhitem1 then return end
    if FGUI:GetChildCount(self.xzqhitem1.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzqhitem1.itemRoot, 0, true)
    end
    if self.qhequipMakeIndex2 == 0 then return end
    local itemData
    if self.clIsBag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex2)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex2)
    end
    if not itemData or not itemData.ID then
        self.qhequipMakeIndex2 = 0
        SL:ShowSystemTips("披风数据读取失败，请重新放入")
        return
    end
    local extData = {}
    extData.hideTip = false
    extData.clickCallback = false
    extData.doubleClickCallback = false
    extData.bgVisible = false
    extData.itemTipData = { isEquipQH = false }
    local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData)
    if itemobj and itemobj.hideArrow then
        itemobj:hideArrow()
    end
    FGUI:setVisible(self.xzqhitem1.itemRoot, true)
    self:setSlotCloseVisible(self.xzqhitem1, true)
    self:succfont()
end
-----------------------------------------------------------------------
--- chkReinsertClicked: 重新放入勾选
-----------------------------------------------------------------------
function EquipDuanZao:chkReinsertClicked()
    FGUI:Controller_setSelectedIndex(self.chkReinsertCtrl, self.chkReinsertCtrl.selectedIndex == 1 and 0 or 1)
end

-----------------------------------------------------------------------
--- chkProtectClicked: 保护确认勾选
-----------------------------------------------------------------------
function EquipDuanZao:chkProtectClicked()
    FGUI:Controller_setSelectedIndex(self.chkProtectCtrl, self.chkProtectCtrl.selectedIndex == 1 and 0 or 1)
end

-----------------------------------------------------------------------
--- UnlockReqLock: 解除请求锁
-----------------------------------------------------------------------
function EquipDuanZao:UnlockReqLock()
    self._reqBusy = false
    if self._reqUnlockTimer then
        SL:UnSchedule(self._reqUnlockTimer)
        self._reqUnlockTimer = nil
    end
end

-----------------------------------------------------------------------
--- TryLockReq: 发请求前加锁，防连点
-----------------------------------------------------------------------
function EquipDuanZao:TryLockReq()
    if self._reqBusy then
        SL:ShowSystemTips("操作进行中，请稍候")
        return false
    end
    self._reqBusy = true
    if self._reqUnlockTimer then
        SL:UnSchedule(self._reqUnlockTimer)
        self._reqUnlockTimer = nil
    end
    self._reqUnlockTimer = SL:ScheduleOnce(function()
        self._reqUnlockTimer = nil
        self._reqBusy = false
    end, REQ_LOCK_TIMEOUT_SEC)
    return true
end

-----------------------------------------------------------------------
--- SendHeChengRequest: 发合成请求（slot 1-4 对应孔位 0-3）
-----------------------------------------------------------------------
function EquipDuanZao:SendHeChengRequest(slot)
    slot = tonumber(slot) or (self.hcActiveSlot or 1)
    if slot < 1 then slot = 1 end
    if slot > 4 then slot = 4 end
    if self.qhequipMakeIndex == 0 then
        SL:ShowSystemTips("请先放入武器/装备！")
        return
    end
    local stoneId = self.hcStoneIds and self.hcStoneIds[slot] or 0
    local stoneMake = self.hcStoneMakeIds and self.hcStoneMakeIds[slot] or 0
    if (not stoneId or stoneId == 0) and slot == 1 then
        stoneId = self.qhitem3 or 0
        stoneMake = self.qhitem3Makeid or 0
    end
    if not stoneId or stoneId == 0 or not stoneMake or stoneMake == 0 or stoneMake == "0" then
        SL:ShowSystemTips("请先在合成石" .. slot .. "放入合成石！")
        return
    end
    if self:IsQhBtnInCd() then return end
    if not self:TryLockReq() then return end
    if not self:TryStartQhBtnCd() then
        self:UnlockReqLock()
        return
    end
    self:SetHcActiveSlot(slot)
    self:SaveHCSnapshot(slot)
    local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
    EquipDuanZaoData:RequestHeCheng({
        self.qhitem1, self.qhitem2, stoneId,
        self.qhequipMakeIndex, stoneMake,
        self.checkBoxIsSelected.selectedIndex, self.isbag,
        slot - 1
    })
end

-----------------------------------------------------------------------
--- SendZhuHeRequest: 发组合请求（含点击锁）
-----------------------------------------------------------------------
function EquipDuanZao:SendZhuHeRequest()
    if self:IsQhBtnInCd() then return end
    if not self:TryLockReq() then return end
    if not self:TryStartQhBtnCd() then
        self:UnlockReqLock()
        return
    end
    local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
    EquipDuanZaoData:RequestZhuHe({
        ["isBag"] = self.clIsBag,
        ["equipMakeIndex"] = self.qhequipMakeIndex,
        ["clMakeIndex"] = self.qhequipMakeIndex2
    })
end

-----------------------------------------------------------------------
--- SaveQHSnapshot: 强化前保存槽位快照
-----------------------------------------------------------------------
function EquipDuanZao:SaveQHSnapshot()
    if self.pageControlle.selectedIndex ~= 1 then return end
    if self.qhequipMakeIndex == 0 then return end
    self._qhSnap = {
        makeIndex = self.qhequipMakeIndex,
        isbag = self.isbag or 0,
        stdMode = self.selectEquipStdMode,
        qhequiplv = self.qhequiplv or 0,
        qhitem1 = self.qhitem1 or 0,
        qhitem2 = self.qhitem2 or 0,
        qhitem3 = self.qhitem3 or 0,
    }
end
-----------------------------------------------------------------------
--- SaveHCSnapshot: 合成前保存槽位快照
-----------------------------------------------------------------------
function EquipDuanZao:SaveHCSnapshot(slot)
    if self.pageControlle.selectedIndex ~= 0 then return end
    if self.qhequipMakeIndex == 0 then return end
    slot = tonumber(slot) or (self.hcActiveSlot or 1)
    self._hcSnap = {
        makeIndex = self.qhequipMakeIndex,
        isbag = self.isbag or 0,
        stdMode = self.selectEquipStdMode,
        slot = slot,
        useYuanbao = self.checkBoxIsSelected and self.checkBoxIsSelected.selectedIndex or 0,
    }
end
-----------------------------------------------------------------------
--- SaveFYSnapshot: 赋予前保存槽位快照
-----------------------------------------------------------------------
function EquipDuanZao:SaveFYSnapshot()
    if self.pageControlle.selectedIndex ~= 2 then return end
    if self.qhequipMakeIndex == 0 then return end
    self._fySnap = {
        makeIndex = self.qhequipMakeIndex,
        isbag = self.isbag or 0,
        stdMode = self.selectEquipStdMode,
        qhequiplv = self.qhequiplv or 0,
        qhitem1 = self.qhitem1 or 0,
        qhitem3 = self.qhitem3 or 0,
        useYuanbao = self.checkBoxIsSelected and self.checkBoxIsSelected.selectedIndex or 0,
    }
end

-----------------------------------------------------------------------
--- ShowHCStoneInSlot: 合成页回填合成石(背包找同款)，默认回填到指定/当前槽
-----------------------------------------------------------------------
function EquipDuanZao:ShowHCStoneInSlot(itemID, slot)
    itemID = tonumber(itemID) or 0
    if itemID == 0 then return end
    if not EquipQHItemTab[itemID] or EquipQHItemTab[itemID].itemtype ~= 3 then return end
    local makeIndex = self:FindBagMakeIndexByItemId(itemID)
    if not makeIndex then return end
    slot = tonumber(slot) or (self.hcActiveSlot or 1)
    self:ShowHcStoneInSlot(slot, itemID, makeIndex)
end

-----------------------------------------------------------------------
--- TryAutoReinsertHC: 合成结果刷新（无「重新放入」：保留装备，清本次石槽+幸运符）
-----------------------------------------------------------------------
function EquipDuanZao:TryAutoReinsertHC(data)
    local snap = self._hcSnap
    self._hcSnap = nil
    if not snap then
        self:clearequip()
        return
    end
    local usedSlot = tonumber(snap.slot) or 1
    if data and data.slotIndex ~= nil then
        usedSlot = tonumber(data.slotIndex) + 1
    end
    local itemData
    if snap.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", snap.makeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", snap.makeIndex)
    end
    if not itemData or not itemData.ID then
        self:clearequip()
        return
    end
    local newHclv = 0
    if itemData.Values then
        for j = 1, #itemData.Values do
            if itemData.Values[j]['Id'] == 2 then
                newHclv = itemData.Values[j]['Value']
                break
            end
        end
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.qhequiplv = newHclv
    self:addequipshow({ index = 0 })
    self:ClearHcStoneSlot(usedSlot)
    self:clearitem1()
    if self.checkBoxIsSelected and snap.useYuanbao == 1 then
        FGUI:Controller_setSelectedIndex(self.checkBoxIsSelected, 1)
    end
    self:SetHcActiveSlot(usedSlot)
    self:succfont()
end

-----------------------------------------------------------------------
--- NeedBindStoneConfirm: 使用新手强化石(5006)时是否弹绑定提示
-----------------------------------------------------------------------
function EquipDuanZao:NeedBindStoneConfirm()
    if self.pageControlle.selectedIndex ~= 1 then return false end
    if self.qhequipMakeIndex == 0 then return false end
    if (self.qhitem3 or 0) ~= QH_BIND_EQUIP_STONE_ID then return false end
    return true
end
-----------------------------------------------------------------------
--- TryAutoReinsertFY: 赋予结果刷新（无重新放入/提升：保留装备，清材料）
-----------------------------------------------------------------------
function EquipDuanZao:TryAutoReinsertFY(data)
    local snap = self._fySnap
    self._fySnap = nil
    if not snap then
        self:clearequip()
        return
    end
    local newFylv = tonumber(data.param2) or 0
    local itemData
    if snap.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", snap.makeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", snap.makeIndex)
    end
    if not itemData or not itemData.ID then
        self:clearequip()
        return
    end
    local fyTabIdx = equippos2[3] and equippos2[3][snap.stdMode]
    if fyTabIdx and EquipFYTab[fyTabIdx] and newFylv >= EquipFYTab[fyTabIdx].maxLv then
        self:clearequip()
        return
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.qhequiplv = newFylv
    self:clearitem1()
    self:clearitem2()
    self:clearitem3()
    self:addequipshow({ index = 0 })
    if self.checkBoxIsSelected and snap.useYuanbao == 1 then
        FGUI:Controller_setSelectedIndex(self.checkBoxIsSelected, 1)
    end
    self:succfont()
end

-----------------------------------------------------------------------
--- NeedProtectConfirm: 高等级无保护符时是否弹窗
-----------------------------------------------------------------------
function EquipDuanZao:NeedProtectConfirm()
    if self.pageControlle.selectedIndex ~= 1 then return false end
    if not self.chkProtectCtrl or self.chkProtectCtrl.selectedIndex ~= 1 then return false end
    if self.qhequipMakeIndex == 0 then return false end
    if (self.qhequiplv or 0) < 4 then return false end
    if self.qhitem2 and self.qhitem2 ~= 0 then return false end
    return true
end
-----------------------------------------------------------------------
--- NeedFuYuProtectConfirm: 有赋予阶段无取玉符时是否弹窗
-----------------------------------------------------------------------
function EquipDuanZao:NeedFuYuProtectConfirm()
    if self.pageControlle.selectedIndex ~= 2 then return false end
    if not self.chkProtectCtrl or self.chkProtectCtrl.selectedIndex ~= 1 then return false end
    if self.qhequipMakeIndex == 0 then return false end
    if (self.qhequiplv or 0) < 1 then return false end
    if self.qhitem2 and self.qhitem2 ~= 0 then return false end
    return true
end

-----------------------------------------------------------------------
--- SendFuYuRequest: 发赋予请求（无提升道具；元宝勾选可选）
-----------------------------------------------------------------------
function EquipDuanZao:SendFuYuRequest()
    if self:IsQhBtnInCd() then return end
    if not self:TryLockReq() then return end
    if not self:TryStartQhBtnCd() then
        self:UnlockReqLock()
        return
    end
    if (self.qhitem3 or 0) == 0 then
        self:UnlockReqLock()
        SL:ShowSystemTips("请放入赋予石！")
        return
    end
    local useYuanbao = 0
    if self.checkBoxIsSelected then
        useYuanbao = self.checkBoxIsSelected.selectedIndex or 0
    end
    self:SaveFYSnapshot()
    local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
    EquipDuanZaoData:RequestFuYu({
        self.qhitem1 or 0, 0, self.qhitem3,
        self.qhequipMakeIndex, useYuanbao,
        self.isbag
    })
end

-----------------------------------------------------------------------
--- OnFuYuBtnClicked: 赋予按钮
-----------------------------------------------------------------------
function EquipDuanZao:OnFuYuBtnClicked()
    if self.qhequipMakeIndex == 0 then
        SL:ShowSystemTips("请先放入武器/装备！")
        return
    end
    if self:IsQhBtnInCd() then return end
    self:SendFuYuRequest()
end
-----------------------------------------------------------------------
--- IsQhBtnInCd: 强化按钮是否在冷却中
-----------------------------------------------------------------------
function EquipDuanZao:IsQhBtnInCd()
    local now = os.time()
    return self._qhBtnCdEnd and now < self._qhBtnCdEnd
end

-----------------------------------------------------------------------
--- ClearQhBtnCd: 清理强化按钮冷却(关面板时)
-----------------------------------------------------------------------
function EquipDuanZao:ClearQhBtnCd()
    if self._qhBtnCdTimer then
        SL:UnSchedule(self._qhBtnCdTimer)
        self._qhBtnCdTimer = nil
    end
    self._qhBtnCdEnd = nil
    if self._qhBtnCdMask then
        self._qhBtnCdMask:Clean()
        self._qhBtnCdMask = nil
    end
end

-----------------------------------------------------------------------
--- TryStartQhBtnCd: 尝试开始强化按钮冷却(原子：判断+写入)
-----------------------------------------------------------------------
function EquipDuanZao:TryStartQhBtnCd()
    if self:IsQhBtnInCd() then
        return false
    end
    self._qhBtnCdEnd = os.time() + QH_BTN_CD_SEC
    local btn = self.rightbg and self.rightbg.qhbtn
    if btn then
        if self._qhBtnCdMask then
            self._qhBtnCdMask:Clean()
        end
        -- kind=1 方形冷却；false=不显示数字
        self._qhBtnCdMask = SL:CreateCDMask(btn, QH_BTN_CD_SEC, QH_BTN_CD_SEC, 1, false, true)
    end
    if self._qhBtnCdTimer then
        SL:UnSchedule(self._qhBtnCdTimer)
    end
    self._qhBtnCdTimer = SL:ScheduleOnce(function()
        self._qhBtnCdTimer = nil
        self._qhBtnCdEnd = nil
        if self._qhBtnCdMask then
            self._qhBtnCdMask:Clean()
            self._qhBtnCdMask = nil
        end
    end, QH_BTN_CD_SEC)
    return true
end

-----------------------------------------------------------------------
--- SendQiangHuaRequest: 发强化请求（强化石按配置自动扣，无需放槽）
-----------------------------------------------------------------------
function EquipDuanZao:SendQiangHuaRequest()
    if not self:TryStartQhBtnCd() then
        return
    end
    local stoneId = self:GetQHStoneNeed()
    self.qhitem3 = stoneId or 0
    local useYuanbao = 0
    if self.checkBoxIsSelected then
        useYuanbao = self.checkBoxIsSelected.selectedIndex or 0
    end
    self:SaveQHSnapshot()
    local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
    EquipDuanZaoData:RequestQiangHua({
        self.qhitem1, self.qhitem2 or 0, self.qhitem3,
        self.qhequipMakeIndex, useYuanbao, self.isbag
    })
end

-----------------------------------------------------------------------
--- OnQiangHuaBtnClicked: 强化按钮（先校验强化石数量）
-----------------------------------------------------------------------
function EquipDuanZao:OnQiangHuaBtnClicked()
    if self.qhequipMakeIndex == 0 then
        SL:ShowSystemTips("请先放入装备！")
        return
    end
    if self:IsQhBtnInCd() then return end

    local stoneId, needNum = self:GetQHStoneNeed()
    local haveNum = 0
    if stoneId > 0 then
        haveNum = tonumber(SL:GetValue("ITEMCOUNT", stoneId)) or 0
    end
    if needNum <= 0 or stoneId <= 0 then
        SL:ShowSystemTips("强化石配置错误！")
        return
    end
    if haveNum < needNum then
        SL:ShowSystemTips("强化石不足")
        return
    end

    local function doQiangHuaNext()
        if self:NeedProtectConfirm() then
            local dialogData = {}
            dialogData.title = "温馨提醒"
            dialogData.btnDesc = { "取消", "确定强化" }
            dialogData.str = "操作速度过快，当前强化等级较高，未放入保护符，失败损坏装备，是否继续？"
            dialogData.maskClose = false
            dialogData.callback = function(tag)
                if tag == 2 then
                    self:SendQiangHuaRequest()
                end
            end
            SL:OpenCommonDialog(dialogData)
            return
        end
        self:SendQiangHuaRequest()
    end

    if self:NeedBindStoneConfirm() then
        local dialogData = {}
        dialogData.title = "温馨提醒"
        dialogData.btnDesc = { "取消", "确定强化" }
        dialogData.str = "使用绑定强化石强化装备后，装备将变为绑定状态，是否继续？"
        dialogData.maskClose = false
        dialogData.callback = function(tag)
            if tag == 2 then
                doQiangHuaNext()
            end
        end
        SL:OpenCommonDialog(dialogData)
        return
    end

    doQiangHuaNext()
end
-----------------------------------------------------------------------
--- FindBagMakeIndexByItemId: 背包里按道具ID找MakeIndex
-----------------------------------------------------------------------
function EquipDuanZao:FindBagMakeIndexByItemId(itemID)
    itemID = tonumber(itemID) or 0
    if itemID == 0 then return nil end
    local bagData = SL:GetValue("BAG_DATA")
    if not bagData then return nil end
    for makeIndex, data in pairs(bagData) do
        if data and tonumber(data.ID) == itemID then
            return makeIndex
        end
    end
    return nil
end

-----------------------------------------------------------------------
--- ReinsertQHMaterial: 按手动放入同款流程回填材料
-----------------------------------------------------------------------
function EquipDuanZao:ReinsertQHMaterial(itemID)
    itemID = tonumber(itemID) or 0
    if itemID == 0 then return end
    if not EquipQHItemTab[itemID] then return end
    local makeIndex = self:FindBagMakeIndexByItemId(itemID)
    if not makeIndex then return end
    ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessTwo", {
        MakeIndex = makeIndex,
        itemID = itemID,
    })
end

-----------------------------------------------------------------------
--- TryAutoReinsert: 强化成功或失败后自动重新放入(装备未损坏时)
-----------------------------------------------------------------------
function EquipDuanZao:TryAutoReinsert(data)
    local snap = self._qhSnap
    self._qhSnap = nil
    if not snap then
        self:clearequip()
        return
    end
    local newLv = tonumber(data.param2) or 0
    local itemData
    if snap.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", snap.makeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", snap.makeIndex)
    end
    if not itemData or not itemData.ID then
        self:clearequip()
        return
    end
    -- 强化页无手动石槽/重新放入：保留装备，刷新石数与星级
    if self.pageControlle.selectedIndex == 1 then
        self.qhequipMakeIndex = snap.makeIndex
        self.isbag = snap.isbag
        self.selectEquipStdMode = snap.stdMode
        self.qhequiplv = newLv
        if itemData.Values then
            for j = 1, #itemData.Values do
                if itemData.Values[j]['Id'] == 2 then
                    self.SelectEquipHcNum = itemData.Values[j]['Value']
                    break
                end
            end
        end
        self:clearitem1()
        self:addequipshow({ index = 0 })
        self:RefreshQHStoneAndStars()
        self:succfont()
        return
    end
    if not self.chkReinsertCtrl or self.chkReinsertCtrl.selectedIndex ~= 1 then
        self:clearequip()
        return
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.qhequiplv = newLv
    self:clearitem1()
    self:clearitem2()
    self:clearitem3()
    self:addequipshow({ index = 0 })
    self:ReinsertQHMaterial(snap.qhitem1)
    self:ReinsertQHMaterial(snap.qhitem2)
    self:ReinsertQHMaterial(snap.qhitem3)
    self:succfont()
end

-----------------------------------------------------------------------
--- clearequip: 清理右侧数据，重置状态
-----------------------------------------------------------------------
function EquipDuanZao:clearequip()
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    self.isbag = 0
    self.clIsBag = 0
    self.selectEquipStdMode = 0
    self.selectEquipID = 0
    self.qhequipMakeIndex = 0
    self.qhequipMakeIndex2 = 0
    self.SelectEquipHcNum = 0
    FGUI:GList_clearSelection(self.ListBag)
    FGUI:GList_clearSelection(self.ListEquip)
    self:clearitem1()
    self:clearitem2()
    self:clearitem3()
    self:hideAllSlotCloseButtons()
    if self.pageControlle and self.pageControlle.selectedIndex == 1 then
        self.qhequiplv = 0
        self:RefreshQHStoneAndStars()
    end
end

-----------------------------------------------------------------------
--- upitem1num: 放入材料更新  self.qhitem1, self.qhitem2, self.qhitem3, 
-- MakeIndex 放入材料是装备
-----------------------------------------------------------------------
function EquipDuanZao:upitem1num(itemid,shanType)
    itemid = itemid or 0
    shanType = shanType or 0
    if EquipQHItemTab[itemid] then
        local itemType = EquipQHItemTab[itemid]['itemtype']
        local itemData = SL:GetValue("ITEM_DATA", itemid)
        local extData = {}
        extData.hideTip = false
        extData.itemTipData = itemData
        extData.clickCallback = false
        extData.doubleClickCallback = false
        extData.bgVisible = false
        extData.itemTipData = { -- 放入按钮
            isEquipQH = false
        }
        if itemType == 1 then   -- 幸运符
            local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzitem1.itemRoot, extData) 
            self.qhitem1 = itemid
            FGUI:setVisible(self.xzitem1.itemRoot, true)
            self:setSlotCloseVisible(self.xzitem1, true)
        elseif itemType == 2 then   -- 提升材料（赋予/强化页已移除提升槽）
            if self.pageControlle.selectedIndex == 2 or not self.xzitem2 then
                SL:ShowSystemTips("当前页无需放入提升道具")
                return
            end
            local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzitem2.itemRoot, extData) 
            self.qhitem2 = itemid
            FGUI:setVisible(self.xzitem2.itemRoot, true)
            self:setSlotCloseVisible(self.xzitem2, true)
        elseif itemType == 3 then   -- 合成石 
            local makeIndex = bagequiplist[self.page2selectindex+1] and bagequiplist[self.page2selectindex+1].MakeIndex or 0
            if self.pageControlle.selectedIndex == 0 then
                local slot = self.hcActiveSlot or 1
                self:ShowHcStoneInSlot(slot, itemid, makeIndex)
                self:SetHcActiveSlot(slot)
            else
                extData.itemTipData = bagequiplist[self.page2selectindex+1]
                local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData)
                self.qhitem3 = itemid
                self.qhitem3Makeid = makeIndex
                FGUI:setVisible(self.xzqhitem1.itemRoot, true)
                self:setSlotCloseVisible(self.xzqhitem1, true)
            end
        elseif itemType == 5 then   -- 强化石 
            if self.pageControlle.selectedIndex == 1 then
                SL:ShowSystemTips("强化石将自动消耗，无需手动放入")
                self:RefreshQHStoneAndStars()
                return
            end
            if not self.xzqhitem1 then return end
            FGUI:setVisible(self.xzqhitem1.itemRoot, true)
            if self.xzqhitem2 then FGUI:setVisible(self.xzqhitem2.itemRoot, true) end
            if self.xzqhitem3 then FGUI:setVisible(self.xzqhitem3.itemRoot, true) end
            self.qhitem3 = itemid
            local timeTab = EquipShanSuc[2][shanType]['time']
            local time1,time2 = (timeTab[1]/1000),(timeTab[2]/1000)
            local xhnum = 1
            if equippos2[2][self.selectEquipStdMode] and EquipQHTab[equippos2[2][self.selectEquipStdMode]] then
                local qhTab = EquipQHTab[equippos2[2][self.selectEquipStdMode]]
                local qhIndex = (self.SelectEquipHcNum or 0) + 1
                local xhRow = qhTab['xhitemList'][qhIndex]
                xhnum = xhRow and xhRow[3] or 1
            end
            local itemNum = SL:GetValue("ITEMCOUNT", itemid) or 0
            local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData)
            -- 闪白底显示
            if EquipShanSuc[2][shanType] then
                FGUI:setVisible(self.xzqhitem1.shan_di, true)
                SL:scheduleEx(self.xzqhitem1.shan_di, function() 
                    FGUI:setVisible(self.xzqhitem1.shan_di, false) 
                    FGUI:setVisible(self.xzqhitem1.num, true) 
                    if itemNum >= 1 then
                        FGUI:GTextField_setText(self.xzqhitem1.num, "1/1")
                        FGUI:GTextField_setColor(self.xzqhitem1.num, "#00ff00")
                    else
                        FGUI:GTextField_setText(self.xzqhitem1.num, "0/1")
                        FGUI:GTextField_setColor(self.xzqhitem1.num, "#FF0000")
                    end
                end, time1, 1)
            end
            for i = 2,3 do
                if xhnum >= i then
                    local itemobj = ItemUtil:ItemShow_Create(itemData, self['xzqhitem'..i].itemRoot, extData)
                    -- 闪白底显示
                    if EquipShanSuc[2][shanType] then
                        FGUI:setVisible(self['xzqhitem'..i].shan_di, true)
                        SL:scheduleEx(self['xzqhitem'..i].shan_di, function() 
                            FGUI:setVisible(self['xzqhitem'..i].shan_di, false) 
                            if itemNum >= i then
                                FGUI:GTextField_setText(self['xzqhitem'..i].num, "1/1")
                                FGUI:GTextField_setColor(self['xzqhitem'..i].num, "#00ff00")
                            else
                                FGUI:GTextField_setText(self['xzqhitem'..i].num, "0/1")
                                FGUI:GTextField_setColor(self['xzqhitem'..i].num, "#FF0000")
                            end
                        end, time2, 1)
                    end
                end
            end
            self:setSlotCloseVisible(self.xzqhitem1, true)
            if xhnum >= 2 then
                self:setSlotCloseVisible(self.xzqhitem2, true)
            end
            if xhnum >= 3 then
                self:setSlotCloseVisible(self.xzqhitem3, true)
            end
            
        elseif itemType == 6 then   -- 赋予石 
            local itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData) 
            self.qhitem3 = itemid
            FGUI:setVisible(self.xzqhitem1.itemRoot, true)
            self:setSlotCloseVisible(self.xzqhitem1, true)
        end
    end
end

-----------------------------------------------------------------------
--- upitem2num: 道具消耗更新（提升材料更新）
-----------------------------------------------------------------------
function EquipDuanZao:upitem2num()
    if self.pageControlle.selectedIndex == 0 or self.pageControlle.selectedIndex == 2 then
        self:clearitem3()
        return
    end
end

-----------------------------------------------------------------------
--- succfont: 成功率更新显示
-----------------------------------------------------------------------
function EquipDuanZao:succfont()
    local basesuc = 0
    local absRate = 0
    local rateSlot = (self.hcActiveSlot or 1) - 1
    local page = self.pageControlle.selectedIndex + 1
    if self.pageControlle.selectedIndex == 0 then
        local hcIdx = equippos2[page] and equippos2[page][self.selectEquipStdMode]
        if hcIdx and EquipHCTab[hcIdx] and EquipHCTab[hcIdx]['EquipHCRatio_arr'] then
            local rateVal = EquipHCTab[hcIdx]['EquipHCRatio_arr'][rateSlot + 1] or 0
            absRate = math.floor(rateVal / 100)
        end
    elseif self.pageControlle.selectedIndex == 2 then
        local fyIdx = equippos2[page] and equippos2[page][self.selectEquipStdMode]
        if fyIdx and EquipFYTab[fyIdx] and EquipFYTab[fyIdx]['sucjl_arr'] then
            local nextLv = (self.qhequiplv or 0) + 1
            absRate = tonumber(EquipFYTab[fyIdx]['sucjl_arr'][nextLv]) or 0
        end
    end
    if EquipQHItemTab[self.qhitem1] then
        local minlv, maxlv = EquipQHItemTab[self.qhitem1]['level_arr'][1] or 0, EquipQHItemTab[self.qhitem1]['level_arr'][2] or 999
        local cmpLv = self.qhequiplv
        if self.pageControlle.selectedIndex == 0 then
            cmpLv = rateSlot
        end
        if cmpLv >= minlv and cmpLv <= maxlv and EquipQHItemTab[self.qhitem1]['addsuccess'] then
            basesuc = basesuc + EquipQHItemTab[self.qhitem1]['addsuccess']
        end
    end
    if EquipQHItemTab[self.qhitem2] then
        local minlv, maxlv = EquipQHItemTab[self.qhitem2]['level_arr'][1] or 0, EquipQHItemTab[self.qhitem2]['level_arr'][2] or 999
        if self.qhequiplv >= minlv and self.qhequiplv <= maxlv and EquipQHItemTab[self.qhitem2]['addsuccess'] then
            basesuc = basesuc + EquipQHItemTab[self.qhitem2]['addsuccess']
        end
    end
    if equippos2[page] and equippos2[page][self.selectEquipStdMode] then
        local gxyb, gxcgl = 0, 0
        if self.pageControlle.selectedIndex == 0 and EquipHCTab[equippos2[page][self.selectEquipStdMode]] and EquipHCTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr']  then
            gxyb = EquipHCTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][1]
            gxcgl = EquipHCTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][2]
        elseif self.pageControlle.selectedIndex == 2 and EquipFYTab[equippos2[page][self.selectEquipStdMode]] and EquipFYTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'] then
            gxyb = EquipFYTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][1]
            gxcgl = EquipFYTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][2]
        elseif self.pageControlle.selectedIndex == 1 and EquipQHTab[equippos2[page][self.selectEquipStdMode]] and EquipQHTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'] then
            gxyb = EquipQHTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][1]
            gxcgl = EquipQHTab[equippos2[page][self.selectEquipStdMode]]['addsucc_arr'][2]
        end
        local useYb = self.checkBoxIsSelected and self.checkBoxIsSelected.selectedIndex == 1
        if useYb and self.pageControlle.selectedIndex ~= 2 then
            basesuc = basesuc + gxcgl
        end
        if self.rightbg.costfont3 then
            if self.pageControlle.selectedIndex == 2 then
                -- 赋予：勾选元宝后成功率直接显示 100%
                local showRate = useYb and 100 or (absRate + basesuc)
                FGUI:GTextField_setText(self.rightbg.costfont3, "成功率：" .. showRate .. "%")
            elseif self.pageControlle.selectedIndex == 0 then
                FGUI:GTextField_setText(self.rightbg.costfont3, "成功率：" .. (absRate + basesuc) .. "%")
            else
                FGUI:GTextField_setText(self.rightbg.costfont3, "成功率加成：" .. basesuc .. "%")
            end
        end
        if self.rightbg.costfont1 then
            if self.pageControlle.selectedIndex == 0 or self.pageControlle.selectedIndex == 2 then
                FGUI:GTextField_setText(self.rightbg.costfont1, "消耗：" .. gxyb .. "元宝\n成功率：+" .. gxcgl .. "%")
            else
                FGUI:GTextField_setText(self.rightbg.costfont1, "使用" .. gxyb .. "元宝提升" .. gxcgl .. "%成功率")
            end
        end
    end
    if self.rightbg.costfont4 then
        FGUI:GTextField_setText(self.rightbg.costfont4, "")
    end
    if self.pageControlle.selectedIndex == 1 then
        self:RefreshQHStoneAndStars()
    end
    -- 更新右侧银两/金币消耗显示
    if self.qhequipMakeIndex == 0 then
        if self.rightbg.costfont2 then FGUI:setVisible(self.rightbg.costfont2, false) end
        if self.rightbg.costitem1 then FGUI:setVisible(self.rightbg.costitem1, false) end
        return
    end
    local itemData
    if self.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    end
    if not itemData or not itemData.ID then
        return
    end
    local extData = {}
    extData.hideTip = false
    extData.itemTipData = itemData
    extData.clickCallback = false
    extData.doubleClickCallback = false
    extData.bgVisible = false
    local equipData = ItemEquip_cfg[itemData.ID]
    local isshow = false
    local ZHUHE_GOLD_COST = 1000000
    local FY_GOLD_COST = 8888
    if self.pageControlle.selectedIndex == 3 then
        if self.qhequipMakeIndex ~= 0 and self.qhequipMakeIndex2 ~= 0 and self.rightbg.costfont2 then
            isshow = true
            FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：        " .. ZHUHE_GOLD_COST)
            if self.rightbg.costitem1 then
                local ylitemData = SL:GetValue("ITEM_DATA", 1)
                extData.itemTipData = {}
                ItemUtil:ItemShow_Create(ylitemData, self.rightbg.costitem1, extData)
            end
        end
    elseif equipData and self.pageControlle.selectedIndex == 0 then
        if equipData.SynthesisCost and self.rightbg.costfont2 then
            isshow = true
            FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：        "..equipData.SynthesisCost)
            if self.rightbg.costitem1 then
                local ylitemData = SL:GetValue("ITEM_DATA", 1)
                extData.itemTipData = {}
                ItemUtil:ItemShow_Create(ylitemData, self.rightbg.costitem1, extData)
            end
        end
    elseif self.pageControlle.selectedIndex == 2 and self.rightbg.costfont2 then
        isshow = true
        FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：    " .. FY_GOLD_COST .. " 金币")
    end
    if self.rightbg.costfont2 then FGUI:setVisible(self.rightbg.costfont2, isshow) end
    if self.rightbg.costitem1 then FGUI:setVisible(self.rightbg.costitem1, isshow and self.pageControlle.selectedIndex ~= 2) end
end

return EquipDuanZao





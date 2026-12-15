--PcEquipDuanZao = {}

local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PcEquipDuanZao = class("PcEquipDuanZao", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local QH_BIND_EQUIP_STONE_ID = 5006    -- 新手强化石，与服务端 EquipDuanZao.lua 一致

local WinH = SL:GetValue("SCREEN_HEIGHT")
local WinW = SL:GetValue("SCREEN_WIDTH")

local equippos2 = {  -- 不同页签获得的背包装备 通过这个获取需要显示的装备
    {[5]=1,[3]=1,[8]=1,[9]=1,[51]=1,[54]=1},
    {[5]=2,[3]=2,[8]=2,[9]=2,[51]=2,[53]=2},
    {[5]=4,[3]=4},
    {[53]=53},
}
-- 装备位置对应表内id映射  当前整个系统多个子页签因共用一套装备所以公用这个方法。如果有大的改变可向equippos2自行优化，服务端也要改
local equippos3 = { [5]=1, [3]=2, [8]=3, [9]=4, [51]=5, [15]=6, [19]=7, [22]=8,[53]=9}        
local EquipQHTab = require("game_config/cfgcsv/EquipQHTab")
local EquipQHItemTab = require("game_config/cfgcsv/EquipQHItemTab")
local EquipFYTab = require("game_config/cfgcsv/EquipFYTab")
local EquipHCTab = require("game_config/cfgcsv/EquipHCTab")
local EquipShanSuc = require("game_config/cfgcsv/EquipShanSuc")
local attrConfigs = SL:GetValue("ATTR_CONFIGS")
local ItemEquip_cfg           =  require("game_config/ItemEquip")
-- 添加数据层引用
local PcEquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZaoPC/PcEquipDuanZaoData"):Get()
-- 创建界面并绑定所有UI事件

function PcEquipDuanZao:Create()
    -- 移除全局变量赋值，改为本地变量
    self.itemobjlist = {}
    self._eventTokens = {}  -- 存储事件订阅token

    -- 获取界面代理
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:setOnDragEvent(self.component)

    -- FGUI:setDragable(self.component, true) -- 设置可拖拽

    -- 设置点击界面外关闭UI
    FGUI:SetCloseUIWhenClickOutside(self)

    -- 关闭按钮事件绑定
    FGUI:setOnClickEvent(self._ui.btn_close, function()  --关闭按钮
        FGUI:Close("A_EquipDuanZaoPC", "PcEquipDuanZao")
    end)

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
        self:InitData()
        self:ClearShow()
    end)

    
    -- 订阅数据层事件
    self:_subscribeDataEvents()
end
-- 进入界面时初始化数据
function PcEquipDuanZao:Enter(page)
    page = tonumber(page) or 1
    local obj = FGUI:GetChildAt(self._ui.List_Page, page - 1)
    FGUI:GButton_FireClick(obj, true, true)

    FGUI:setPositionX(self.component, -150)

    
    GuideMain.GuideQiangHua = self

    
end
-- 关闭界面
function PcEquipDuanZao:Exit()
    GuideMain.GuideQiangHua = ""
    if FGUI:CheckOpen("Bag_pc", "PCEquipBar") then
        FGUI:Close("Bag_pc", "PCEquipBar")
    end
end

-- 界面销毁时清理
function PcEquipDuanZao:Destroy()
    self:_unsubscribeDataEvents()
end

-- 订阅数据层事件
function PcEquipDuanZao:_subscribeDataEvents()
    -- 订阅数据层事件
    self._eventTokens = {}

    -- 放入装备随机成功事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("qianghua_success_one", function(data)
        local itemData = {}
        if self.isbag == 0 then
            itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        else
            itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        end
        self:OnDragDropShow(itemData,1,data.index)
        if self.pageControlle.selectedIndex ~= 3 then
            self:ClearItemShow()
        end
        self:UpdateSilverCost()
    end))
    -- 放入装备材料随机成功事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("qianghua_success_two", function(data)
        local itemID = data.itemID
        if not itemID or not EquipQHItemTab[itemID] then return end
        local itemData = SL:GetValue("ITEM_DATA", itemID)
        if not itemData then return end
        local itemType = EquipQHItemTab[itemID]['itemtype']
        if itemType == 1 then
            self.qhitem1 = itemID
            self:OnDragDropShow(itemData, 2, data.index)
        elseif itemType == 2 then
            self.qhitem2 = itemID
            self:OnDragDropShow(itemData, 3, data.index)
        elseif itemType == 5 then
            self.qhitem3 = itemID
            self:OnDragDropShow(itemData, 5, data.index)
        end
        self:UpdateSilverCost()
    end))
    
    -- 强化更新事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("qianghua_update", function(data)
        if tonumber(data.param1) == 0 then
            self._qhSnap = nil
            self:ClearShow()
        else
            self:TryAutoReinsert(data)
        end
    end))
    
    -- 赋予更新事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("fuyu_update", function(data)
        self.qhequiplv = tonumber(data.param2)
        self:TryAutoReinsertFY(data)
    end))
    
    -- 合成更新事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("hecheng_update", function(data)
        if tonumber(data.param1) == 1 then
            self._hcSnap = nil
            self:ClearShow()
        else
            self:TryAutoReinsertHC()
        end
    end))

    -- 组合更新事件
    table.insert(self._eventTokens, PcEquipDuanZaoData:Subscribe("zhuhe_update", function(data)
        local itemData = {}
        if self.isbag == 0 then
            itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        else
            itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
        end
        self:OnDragDropShow(itemData,1)
        if tonumber(data.param1) == 1 then
            self:ClearShow()
        else
            self:ClearShow()
        end
    end))

end

-- 取消订阅数据层事件
function PcEquipDuanZao:_unsubscribeDataEvents()
    -- 取消所有订阅
    if self._eventTokens then
        for _, token in ipairs(self._eventTokens) do
            PcEquipDuanZaoData:Get():Unsubscribe(token)
        end
        self._eventTokens = nil
    end
end


-----------------------------------------------------------------------
--- InitData: 初始化右侧功能区数据和事件
-----------------------------------------------------------------------
function PcEquipDuanZao:InitData()
    -- 根据页签选中初始化右侧面板及相关事件绑定
    if self.pageControlle.selectedIndex == 0 then
        self.rightbg = FGUI:ui_delegate(self._ui.hcpanl)
    elseif self.pageControlle.selectedIndex == 1 then
        self.rightbg = FGUI:ui_delegate(self._ui.qhpanl)
    elseif self.pageControlle.selectedIndex == 2 then
        self.rightbg = FGUI:ui_delegate(self._ui.fypanl)
    elseif self.pageControlle.selectedIndex == 3 then
        self.rightbg = FGUI:ui_delegate(self._ui.zhpanl)
    end

    self.xzequip = FGUI:ui_delegate(self.rightbg.xzequip)
    FGUI:setOnDropEvent(self.rightbg.xzequip, handler(self, self.OnDragDropeqEquip))
    
    self.xzitem1 = FGUI:ui_delegate(self.rightbg.xzxyf)
    FGUI:setOnDropEvent(self.rightbg.xzxyf, handler(self, self.OnDragDropeqItem,2))

    if self.rightbg.xztsitem then
        self.xzitem2 = FGUI:ui_delegate(self.rightbg.xztsitem)
        FGUI:setOnDropEvent(self.rightbg.xztsitem, handler(self, self.OnDragDropeqItem,3))
    end

    self.xzqhitem1 = FGUI:ui_delegate(self.rightbg.xzqhitem1)
    FGUI:setOnDropEvent(self.rightbg.xzqhitem1, handler(self, self.OnDragDropeqItem,4))
    if self.rightbg.xzqhitem2 then
        self.xzqhitem2 = FGUI:ui_delegate(self.rightbg.xzqhitem2)
        FGUI:setOnDropEvent(self.rightbg.xzqhitem2, handler(self, self.OnDragDropeqItem,5))
    end
    if self.rightbg.xzqhitem3 then
        self.xzqhitem3 = FGUI:ui_delegate(self.rightbg.xzqhitem3)
        FGUI:setOnDropEvent(self.rightbg.xzqhitem3, handler(self, self.OnDragDropeqItem,6))
    end

    self.qhequipMakeIndex = 0
    self.qhitem1, self.qhitem2, self.qhitem3, self.qhitem4 = 0, 0, 0, 0
    self.selectEquipStdMode = 0
    self.selectEquipID = 0
    self.qhequiplv = 0  -- 选中装备对应功能等级
    self.qhitem3Makeid = 0
    self.clIsBag = 0
    self.additemshowlist = {}
    if self.rightbg.chk_reinsert then
        self.chkReinsertCtrl = FGUI:getController(self.rightbg.chk_reinsert, "isSelected")
        FGUI:setOnClickEvent(self.rightbg.chk_reinsert, handler(self, self.chkReinsertClicked))
    end
    if self.rightbg.chk_protect then
        self.chkProtectCtrl = FGUI:getController(self.rightbg.chk_protect, "isSelected")
        FGUI:setOnClickEvent(self.rightbg.chk_protect, handler(self, self.chkProtectClicked))
    end
    FGUI:setOnClickEvent(self.rightbg['startbtn'], function()
        local PcEquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZaoPC/PcEquipDuanZaoData")
        if self.pageControlle.selectedIndex == 0 then           -- 合成
            self:SaveHCSnapshot()
            PcEquipDuanZaoData:RequestHeCheng({
                self.qhitem1, self.qhitem2, self.qhitem3, 
                self.qhequipMakeIndex, self.qhitem3Makeid, 
                0, self.isbag
            })
        elseif self.pageControlle.selectedIndex == 2 then
            self:OnFuYuBtnClicked()
        elseif self.pageControlle.selectedIndex == 3 then
            --组合
            if self.qhequipMakeIndex == 0 or self.qhitem3Makeid == 0 then
                SL:ShowSystemTips("请先放入门甲和满4孔披风！")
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
                PcEquipDuanZaoData:RequestZhuHe({
                    ["isBag"] = self.clIsBag or 0,
                    ["equipMakeIndex"] = self.qhequipMakeIndex,
                    ["clMakeIndex"] = self.qhitem3Makeid
                })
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
    FGUI:setOnClickEvent(self.rightbg['stopBtn'], function()
        self:ClearShow()
    end)


end

function PcEquipDuanZao:OnDelayClickEnd()
    self.delayClick = false
end

-- 装备拖拽事件
function PcEquipDuanZao:OnDragDropeqEquip(eventData)
    self.delayClick = true
    SL:ScheduleOnce(handler(self, self.OnDelayClickEnd, nil, true), 0.1)
    local sender = eventData.sender
    local sourceData = eventData.data
    if not sourceData then return end
    local equipData
    if sourceData.from == 1 then
        equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", sourceData.makeIndex)
    else
        equipData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", sourceData.makeIndex)
    end
    self.selectEquipID = equipData.ID
    if not equipData then return end
    local page = self.pageControlle.selectedIndex + 1
    if equippos2[page][equipData.StdMode] then
        self.selectEquipStdMode = equipData.StdMode
        self.qhequipMakeIndex = equipData.MakeIndex
        self.isbag = sourceData.from == 1 and 1 or 0
        -- self:OnDragDropShow(equipData,1)
    else
        SL:ShowSystemTips("请放入正确强化装备！")
        return
    end
    self.qhequiplv = 0
    if self.pageControlle.selectedIndex == 0 and equipData then
        for i = 1, #equipData.Values do
            if equipData.Values[i]['Id'] == 2 then
                self.qhequiplv = equipData.Values[i]['Value']
                break
            end
        end
    elseif self.pageControlle.selectedIndex == 2 and equipData then
        for i = 1, #equipData.Values do
            if equipData.Values[i]['Id'] == 1 then
                self.qhequiplv = equipData.Values[i]['Value']
                break
            end
        end
    elseif self.pageControlle.selectedIndex == 1 and equipData then
        for i = 1, #equipData.Values do
            if equipData.Values[i]['Id'] == 0 then
                self.qhequiplv = equipData.Values[i]['Value']
                break
            end
        end
    end
    ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessOne",{MakeIndex = self.qhequipMakeIndex , StdMode = self.selectEquipStdMode,isbag = self.isbag})
end

-- 物品拖拽事件
function PcEquipDuanZao:OnDragDropeqItem(type,eventData)
    self.delayClick = true
    SL:ScheduleOnce(handler(self, self.OnDelayClickEnd, nil, true), 0.1)
    local sender = eventData.sender
    local sourceData = eventData.data
    if not sourceData then return end
    local itemData = SL:GetValue("ITEM_DATA", sourceData.itemIndex)
    local flag = self:OnDragDrop(itemData)
    if not itemData then return end
    local page = self.pageControlle.selectedIndex + 1
    if type == 2 and EquipQHItemTab[sourceData.itemIndex] and EquipQHItemTab[sourceData.itemIndex].itemtype == 1 and flag then
        self.qhitem1 = sourceData.itemIndex
        self:OnDragDropShow(itemData,2)
    elseif type == 3 and EquipQHItemTab[sourceData.itemIndex] and EquipQHItemTab[sourceData.itemIndex].itemtype == 2 and flag then
        self.qhitem2 = sourceData.itemIndex
        self:OnDragDropShow(itemData,3)
    elseif page == 1 and type == 4 and EquipQHItemTab[sourceData.itemIndex] and EquipQHItemTab[sourceData.itemIndex].itemtype == 3 and flag then
        self.qhitem3 = sourceData.itemIndex
        self.qhitem3Makeid = sourceData.makeIndex
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", sourceData.makeIndex)
        self:OnDragDropShow(itemData,4)
    elseif (page == 2) and (type >= 4 and type <= 6) and EquipQHItemTab[sourceData.itemIndex] and EquipQHItemTab[sourceData.itemIndex].itemtype == 5 and flag then
        self.qhitem3 = sourceData.itemIndex
        -- self:OnDragDropShow(itemData,5)
        ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessTwo",{MakeIndex = self.qhequipMakeIndex , itemID = itemData.ID})
    elseif page == 3 and type == 4 and EquipQHItemTab[sourceData.itemIndex] and EquipQHItemTab[sourceData.itemIndex].itemtype == 6 and flag then
        self.qhitem3 = sourceData.itemIndex
        self:OnDragDropShow(itemData,6)
    elseif page == 4 and flag then
        if sourceData.from == 1 then
            itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", sourceData.makeIndex)
        else
            itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", sourceData.makeIndex)
        end
        if not itemData then return end
        local hcnum = 0
        for i = 1, #itemData.Values do
            if itemData.Values[i]['Id'] == 2 then
                hcnum = itemData.Values[i]['Value']
                break
            end
        end
        if hcnum < 4 then
            SL:ShowSystemTips("合成石属性不满4条，无法组合")
            return
        end
        self.qhitem3 = sourceData.itemIndex
        self.clIsBag = sourceData.from == 1 and 1 or 0
        self.qhitem3Makeid = sourceData.makeIndex
        self:OnDragDropShow(itemData,4)
    -- else
    --     SL:ShowSystemTips("该道具不满足放入条件！")
    --     return
    end
end


-- 显示装备  type 1选中装备  2幸运符  3提升材料  4合成石 5赋予石  6强化石
function PcEquipDuanZao:OnDragDropShow(itemData,type,shanType)
    local extData = {}
    extData.itemTipData = itemData
    extData.bgVisible = true   -- 背景隐藏
    extData.disableClick = true
    -- extData.itemTipData = {from = ItemFrom.PALYER_EQUIP}
    -- extData.OverLap = itemData.OverLap
    -- extData.disableClick = true
    local itemobj
    if type == 1 then
        if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
            FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
        end
        -- 装备延时显示控制
        -- 闪白底显示
        if shanType and EquipShanSuc[1][shanType] then
            FGUI:setVisible(self.xzequip.shan_di, true)
            local timeTab = EquipShanSuc[1][shanType]['time']
            local times = (math.random(timeTab[1], timeTab[2])/1000)
            SL:scheduleEx(self.xzequip.shan_di, function() 
                FGUI:setVisible(self.xzequip.shan_di, false) 
            end, times, 1)
        end
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzequip.itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
        -- tips
        self.SelectEquipHcNum = 0
        if itemData and itemData.Values then
            for j = 1, #itemData.Values do
                if itemData.Values[j]['Id'] == 2 then
                    self.SelectEquipHcNum = itemData.Values[j]['Value']
                    break
                end
            end
        end

    elseif type == 2 then
        if FGUI:GetChildCount(self.xzitem1.itemRoot) > 0 then
            FGUI:RemoveChildAt(self.xzitem1.itemRoot, 0, true)
        end
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzitem1.itemRoot, extData) 
    elseif type == 3 then
        if FGUI:GetChildCount(self.xzitem2.itemRoot) > 0 then
            FGUI:RemoveChildAt(self.xzitem2.itemRoot, 0, true)
        end
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzitem2.itemRoot, extData) 
    elseif type == 4 then
        if FGUI:GetChildCount(self.xzqhitem1.itemRoot) > 0 then
            FGUI:RemoveChildAt(self.xzqhitem1.itemRoot, 0, true)
        end
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData) 
    elseif type == 5 then
        for i=1,3 do
            if FGUI:GetChildCount(self['xzqhitem'..i].itemRoot) > 0 then
                FGUI:RemoveChildAt(self['xzqhitem'..i].itemRoot, 0, true)
            end
        end
        -- 强化石延时显示控制
        local timeTab = EquipShanSuc[2][shanType]['time']
        local time1,time2 = (timeTab[1]/1000),(timeTab[2]/1000)
        local xhnum = 1
        if equippos3[self.selectEquipStdMode] and EquipQHTab[equippos3[self.selectEquipStdMode]] then
            local qhTab = EquipQHTab[equippos3[self.selectEquipStdMode]]
            local qhIndex = (self.SelectEquipHcNum or 0) + 1
            local xhRow = qhTab['xhitemList'][qhIndex]
            xhnum = xhRow and xhRow[3] or 1
        end
        local itemNum = SL:GetValue("ITEMCOUNT", itemData.ID) or 0
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData)
        -- 闪白底显示
        if shanType and EquipShanSuc[2][shanType] then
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
                itemobj = ItemUtil:ItemShow_Create(itemData, self['xzqhitem'..i].itemRoot, extData)
                -- 闪白底显示
                if shanType and EquipShanSuc[2][shanType] then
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
    elseif type == 6 then
        if FGUI:GetChildCount(self.xzqhitem1.itemRoot) > 0 then
            FGUI:RemoveChildAt(self.xzqhitem1.itemRoot, 0, true)
        end
        itemobj = ItemUtil:ItemShow_Create(itemData, self.xzqhitem1.itemRoot, extData) 
    end
    if itemobj and itemobj.component then
        FGUI:setOnRollOverEvent(itemobj.component,function()
            FGUIFunction:OpenItemTips({itemData = itemData,hideButtons = true})
        end)

        FGUI:setOnRollOutEvent(itemobj.component,function()
            FGUIFunction:CloseItemTips()
        end)
        self:UpdateSilverCost()
    end
end

-- 判断材料是否可以放入
function PcEquipDuanZao:OnDragDrop(data)
    if self.qhequipMakeIndex == 0 then
        SL:ShowSystemTips("请先放入强化装备！")
        return false
    end
    local page = self.pageControlle.selectedIndex + 1
    if page == 4 then
        if data.StdMode ~= 54 then
            SL:ShowSystemTips("只能放入披风")
            return false
        end
    else
        if not EquipQHItemTab[data.ID] then
            return false
        end
        local minLv,maxLv = 0,999
        if EquipQHItemTab[data.ID].level_arr then
            minLv,maxLv = EquipQHItemTab[data.ID].level_arr[1],EquipQHItemTab[data.ID].level_arr[2]
        end
        if (self.qhequiplv < minLv or self.qhequiplv > maxLv) then
            SL:ShowSystemTips("等级不足")
            return false
        end
        if EquipQHItemTab[data.ID].limitpos then
            local isLimit = false
            for i,v in ipairs(EquipQHItemTab[data.ID].limitpos) do
                if v == self.selectEquipStdMode then
                    isLimit = true
                    break
                end
            end
            if not isLimit then
                SL:ShowSystemTips("位置限制")
                return false
            end
        end
        local job = SL:GetValue("JOB") or 0
        if EquipQHItemTab[data.ID].limitJob then
            local isLimit = false
            for i,v in ipairs(EquipQHItemTab[data.ID].limitJob) do
                if v == job then
                    isLimit = true
                    break
                end
            end
            if not isLimit then
                SL:ShowSystemTips("请使用职业的道具！")
                return false
            end
        end
        if EquipQHItemTab[data.ID].limitLevel then
            local EquipQHData = EquipQHItemTab[data.ID].limitLevel
            local isLimit = false
            local limitMinLv,limitMaxLv = EquipQHData[1],EquipQHData[2]
            local equipData = SL:GetValue("ITEM_DATA", self.selectEquipID) or {}
            local equipLv = equipData.NeedLevel or 1
            if equipLv >= limitMinLv and equipLv <= limitMaxLv then
                isLimit = true
            end
            if not isLimit then
                SL:ShowSystemTips("请使用对应等级的合成石道具！")
                return false
            end
        end
    end
    return true
end
-----------------------------------------------------------------------
--- chkReinsertClicked: 重新放入勾选
-----------------------------------------------------------------------
function PcEquipDuanZao:chkReinsertClicked()
    FGUI:Controller_setSelectedIndex(self.chkReinsertCtrl, self.chkReinsertCtrl.selectedIndex == 1 and 0 or 1)
end

-----------------------------------------------------------------------
--- chkProtectClicked: 保护确认勾选
-----------------------------------------------------------------------
function PcEquipDuanZao:chkProtectClicked()
    FGUI:Controller_setSelectedIndex(self.chkProtectCtrl, self.chkProtectCtrl.selectedIndex == 1 and 0 or 1)
end

-----------------------------------------------------------------------
--- SaveQHSnapshot: 强化前保存槽位快照
-----------------------------------------------------------------------
function PcEquipDuanZao:SaveQHSnapshot()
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
function PcEquipDuanZao:SaveHCSnapshot()
    if self.pageControlle.selectedIndex ~= 0 then return end
    if self.qhequipMakeIndex == 0 then return end
    self._hcSnap = {
        makeIndex = self.qhequipMakeIndex,
        isbag = self.isbag or 0,
        stdMode = self.selectEquipStdMode,
        qhequiplv = self.qhequiplv or 0,
        qhitem1 = self.qhitem1 or 0,
        qhitem3 = self.qhitem3 or 0,
    }
end
-----------------------------------------------------------------------
--- SaveFYSnapshot: 赋予前保存槽位快照
-----------------------------------------------------------------------
function PcEquipDuanZao:SaveFYSnapshot()
    if self.pageControlle.selectedIndex ~= 2 then return end
    if self.qhequipMakeIndex == 0 then return end
    self._fySnap = {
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
--- ShowHCStoneInSlot: 合成页回填合成石(背包找同款)
-----------------------------------------------------------------------
function PcEquipDuanZao:ShowHCStoneInSlot(itemID)
    itemID = tonumber(itemID) or 0
    if itemID == 0 then return end
    local makeIndex = self:FindBagMakeIndexByItemId(itemID)
    if not makeIndex then return end
    local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", makeIndex)
    if not itemData then return end
    self.qhitem3 = itemID
    self.qhitem3Makeid = makeIndex
    self:OnDragDropShow(itemData, 4)
end

-----------------------------------------------------------------------
--- TryAutoReinsertHC: 合成成功/失败后自动重新放入
-----------------------------------------------------------------------
function PcEquipDuanZao:TryAutoReinsertHC()
    local snap = self._hcSnap
    self._hcSnap = nil
    if not snap then
        self:ClearShow()
        return
    end
    if not self.chkReinsertCtrl or self.chkReinsertCtrl.selectedIndex ~= 1 then
        self:ClearShow()
        return
    end
    local itemData
    if snap.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", snap.makeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", snap.makeIndex)
    end
    if not itemData or not itemData.ID then
        self:ClearShow()
        return
    end
    local newHclv = snap.qhequiplv
    if itemData.Values then
        for j = 1, #itemData.Values do
            if itemData.Values[j]['Id'] == 2 then
                newHclv = itemData.Values[j]['Value']
                break
            end
        end
    end
    local maxHc = ItemEquip_cfg[itemData.ID] and ItemEquip_cfg[itemData.ID].SyntheticStone or 0
    if newHclv >= maxHc then
        self:ClearShow()
        return
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.selectEquipID = itemData.ID
    self.qhequiplv = newHclv
    self:ClearItemShow()
    self:OnDragDropShow(itemData, 1, 0)
    if snap.qhitem1 and snap.qhitem1 > 0 then
        self:ReinsertQHMaterial(snap.qhitem1)
    end
    if snap.qhitem3 and snap.qhitem3 > 0 then
        self:ShowHCStoneInSlot(snap.qhitem3)
    end
    self:UpdateSilverCost()
end
-----------------------------------------------------------------------
--- TryAutoReinsertFY: 赋予成功/失败后自动重新放入
-----------------------------------------------------------------------
function PcEquipDuanZao:TryAutoReinsertFY(data)
    local snap = self._fySnap
    self._fySnap = nil
    if not snap then
        self:ClearShow()
        return
    end
    if not self.chkReinsertCtrl or self.chkReinsertCtrl.selectedIndex ~= 1 then
        self:ClearShow()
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
        self:ClearShow()
        return
    end
    local fyTabIdx = equippos2[3] and equippos2[3][snap.stdMode]
    if fyTabIdx and EquipFYTab[fyTabIdx] and newFylv >= EquipFYTab[fyTabIdx].maxLv then
        self:ClearShow()
        return
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.selectEquipID = itemData.ID
    self.qhequiplv = newFylv
    self:ClearItemShow()
    self:OnDragDropShow(itemData, 1, 0)
    if snap.qhitem1 and snap.qhitem1 > 0 then
        self:ReinsertQHMaterial(snap.qhitem1)
    end
    if snap.qhitem2 and snap.qhitem2 > 0 then
        self:ReinsertQHMaterial(snap.qhitem2)
    end
    if snap.qhitem3 and snap.qhitem3 > 0 then
        self:ReinsertQHMaterial(snap.qhitem3)
    end
    self:UpdateSilverCost()
end

-----------------------------------------------------------------------
--- NeedBindStoneConfirm: 使用新手强化石(5006)时是否弹绑定提示
-----------------------------------------------------------------------
function PcEquipDuanZao:NeedBindStoneConfirm()
    if self.pageControlle.selectedIndex ~= 1 then return false end
    if self.qhequipMakeIndex == 0 then return false end
    if (self.qhitem3 or 0) ~= QH_BIND_EQUIP_STONE_ID then return false end
    return true
end

-----------------------------------------------------------------------
--- NeedProtectConfirm: 高等级无保护符时是否弹窗
-----------------------------------------------------------------------
function PcEquipDuanZao:NeedProtectConfirm()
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
function PcEquipDuanZao:NeedFuYuProtectConfirm()
    if self.pageControlle.selectedIndex ~= 2 then return false end
    if not self.chkProtectCtrl or self.chkProtectCtrl.selectedIndex ~= 1 then return false end
    if self.qhequipMakeIndex == 0 then return false end
    if (self.qhequiplv or 0) < 1 then return false end
    if self.qhitem2 and self.qhitem2 ~= 0 then return false end
    return true
end

-----------------------------------------------------------------------
--- SendFuYuRequest: 发赋予请求
-----------------------------------------------------------------------
function PcEquipDuanZao:SendFuYuRequest()
    self:SaveFYSnapshot()
    local PcEquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZaoPC/PcEquipDuanZaoData")
    PcEquipDuanZaoData:RequestFuYu({
        self.qhitem1, self.qhitem2, self.qhitem3,
        self.qhequipMakeIndex, 0,
        self.isbag
    })
end

-----------------------------------------------------------------------
--- OnFuYuBtnClicked: 赋予按钮（含保护确认）
-----------------------------------------------------------------------
function PcEquipDuanZao:OnFuYuBtnClicked()
    if self.qhequipMakeIndex == 0 then return end
    if self:NeedFuYuProtectConfirm() then
        local dialogData = {}
        dialogData.title = "温馨提醒"
        dialogData.btnDesc = { "取消", "确定赋予" }
        dialogData.str = "操作速度过快，当前已有赋予阶段，未放入属性保护符，失败将清零赋予属性，是否继续？"
        dialogData.maskClose = false
        dialogData.callback = function(tag)
            if tag == 2 then
                self:SendFuYuRequest()
            end
        end
        SL:OpenCommonDialog(dialogData)
        return
    end
    self:SendFuYuRequest()
end

-----------------------------------------------------------------------
--- SendQiangHuaRequest: 发强化请求
-----------------------------------------------------------------------
function PcEquipDuanZao:SendQiangHuaRequest()
    self:SaveQHSnapshot()
    local PcEquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZaoPC/PcEquipDuanZaoData")
    PcEquipDuanZaoData:RequestQiangHua({
        self.qhitem1, self.qhitem2, self.qhitem3,
        self.qhequipMakeIndex, 0,
        self.isbag
    })
end

-----------------------------------------------------------------------
--- OnQiangHuaBtnClicked: 强化按钮（含保护确认）
-----------------------------------------------------------------------
function PcEquipDuanZao:OnQiangHuaBtnClicked()
    if self.qhequipMakeIndex == 0 then return end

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
function PcEquipDuanZao:FindBagMakeIndexByItemId(itemID)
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
function PcEquipDuanZao:ReinsertQHMaterial(itemID)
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
function PcEquipDuanZao:TryAutoReinsert(data)
    local snap = self._qhSnap
    self._qhSnap = nil
    if not snap then
        self:ClearShow()
        return
    end
    if not self.chkReinsertCtrl or self.chkReinsertCtrl.selectedIndex ~= 1 then
        self:ClearShow()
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
        self:ClearShow()
        return
    end
    self.qhequipMakeIndex = snap.makeIndex
    self.isbag = snap.isbag
    self.selectEquipStdMode = snap.stdMode
    self.selectEquipID = itemData.ID
    self.qhequiplv = newLv
    self:ClearItemShow()
    self:OnDragDropShow(itemData, 1, 0)
    self:ReinsertQHMaterial(snap.qhitem1)
    self:ReinsertQHMaterial(snap.qhitem2)
    self:ReinsertQHMaterial(snap.qhitem3)
    self:UpdateSilverCost()
end

-- 清理显示
function PcEquipDuanZao:ClearShow()
    self.qhequipMakeIndex = 0
    self.selectEquipStdMode = 0
    self.selectEquipID = 0
    self.qhequiplv = 0  -- 选中装备对应功能等级
    if FGUI:GetChildCount(self.xzequip.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzequip.itemRoot, 0, true)
    end
    self:ClearItemShow()
end

-- 清理材料显示
function PcEquipDuanZao:ClearItemShow()
    self.qhitem1, self.qhitem2, self.qhitem3, self.qhitem4 = 0, 0, 0, 0
    self.qhitem3Makeid = 0
    self.clIsBag = 0
    if FGUI:GetChildCount(self.xzitem1.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzitem1.itemRoot, 0, true)
        FGUI:GTextField_setText(self.xzitem1.num, "")
    end
    if self.xzitem2 and FGUI:GetChildCount(self.xzitem2.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzitem2.itemRoot, 0, true)
        FGUI:GTextField_setText(self.xzitem2.num, "")
    end
    if FGUI:GetChildCount(self.xzqhitem1.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzqhitem1.itemRoot, 0, true)
        FGUI:GTextField_setText(self.xzqhitem1.num, "")
    end
    if self.xzqhitem2 and FGUI:GetChildCount(self.xzqhitem2.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzqhitem2.itemRoot, 0, true)
        FGUI:GTextField_setText(self.xzqhitem2.num, "")
    end
    if self.xzqhitem3 and FGUI:GetChildCount(self.xzqhitem3.itemRoot) > 0 then
        FGUI:RemoveChildAt(self.xzqhitem3.itemRoot, 0, true)
        FGUI:GTextField_setText(self.xzqhitem3.num, "")
    end
    FGUI:setVisible(self.rightbg.costfont2, false)
    FGUI:setVisible(self.rightbg.costitem1, false)
end

-- 银两消耗显示
function PcEquipDuanZao:UpdateSilverCost()
    -- 更新右侧银两消耗显示 ItemEquip_cfg
    if self.qhequipMakeIndex == 0 then
        FGUI:setVisible(self.rightbg.costfont2, false)
        FGUI:setVisible(self.rightbg.costitem1, false)
        return
    end
    local itemData
    if self.isbag == 0 then
        itemData = SL:GetValue("EQUIP_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    else
        itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", self.qhequipMakeIndex)
    end
    
    local equipData = ItemEquip_cfg[itemData.ID]
    local isshow = false
    local ZHUHE_GOLD_COST = 1000000
    if self.pageControlle.selectedIndex == 3 then
        if self.qhequipMakeIndex ~= 0 and self.qhitem3Makeid ~= 0 then
            isshow = true
            FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：       " .. ZHUHE_GOLD_COST)
            local ylitemData = SL:GetValue("ITEM_DATA", 1)
            local extData = {}
            extData.hideTip = false
            extData.itemTipData = ylitemData
            extData.bgVisible = true
            extData.disableClick = true
            extData.itemTipData = {}
            local itemobj = ItemUtil:ItemShow_Create(ylitemData, self.rightbg.costitem1, extData)
            if itemobj and itemobj.component then
                FGUI:setOnRollOverEvent(itemobj.component,function()
                    FGUIFunction:OpenItemTips({itemData = ylitemData,hideButtons = true})
                end)
                FGUI:setOnRollOutEvent(itemobj.component,function()
                    FGUIFunction:CloseItemTips()
                end)
            end
        end
    elseif equipData and self.pageControlle.selectedIndex >= 0 and self.pageControlle.selectedIndex <= 1 then
        if self.pageControlle.selectedIndex == 0 and equipData.SynthesisCost then
            isshow = true
            FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：       "..equipData.SynthesisCost)
        elseif self.pageControlle.selectedIndex == 1 and equipData.EnhancementCost[self.qhequiplv + 1] then
            isshow = true
            FGUI:GTextField_setText(self.rightbg.costfont2, "消耗：       "..equipData.EnhancementCost[self.qhequiplv + 1])
        end
        local ylitemData = SL:GetValue("ITEM_DATA", 1)
        local extData = {}
        extData.hideTip = false
        extData.itemTipData = ylitemData
        extData.bgVisible = true
        extData.disableClick = true
        extData.itemTipData = {}
        local itemobj = ItemUtil:ItemShow_Create(ylitemData, self.rightbg.costitem1, extData)
        if itemobj and itemobj.component then
            FGUI:setOnRollOverEvent(itemobj.component,function()
                FGUIFunction:OpenItemTips({itemData = ylitemData,hideButtons = true})
            end)
            FGUI:setOnRollOutEvent(itemobj.component,function()
                FGUIFunction:CloseItemTips()
            end)
        end
    end
    FGUI:setVisible(self.rightbg.costfont2, isshow)
    FGUI:setVisible(self.rightbg.costitem1, isshow)
end

-- 打开界面
-- data.param1 用于初始化 tulingfuUI.TuLingPosTab 数据
-- 数据更新回调
function PcEquipDuanZao:OnDataUpdate(data)
    
end

return PcEquipDuanZao
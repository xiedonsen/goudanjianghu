--ShouChongPanl = {}

local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local ShouChongPanl = class("ShouChongPanl", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local ShouChong_Data = require("game_config/cfgcsv/ShouChong_Data")
local EquipQHTab = require("game_config/cfgcsv/EquipQHTab")
-- 添加数据层引用
local ShouChongPanlData = SL:RequireFile("FGUILayout/A_ShouChong/ShouChongPanlData"):Get()
-- 创建界面并绑定所有UI事件

function ShouChongPanl:Create()

    self._eventTokens = {}  -- 存储事件订阅token

    -- 获取界面代理
    self._ui = FGUI:ui_delegate(self.component)
    
    -- 设置点击界面外关闭UI
    FGUI:SetCloseUIWhenClickOutside(self)
    -- 关闭按钮事件绑定
    FGUI:setOnClickEvent(self._ui.btn_close, function()  --关闭按钮
        FGUI:Close("A_ShouChong", "ShouChongPanl")
    end)

    -- 获取并绑定控制器组件
    self.pageControlle = FGUI:getController(self.component, "page")
    FGUI:GList_itemRenderer(self._ui.list_page, handler(self, self.ListViewPageItemRenderer))
    FGUI:GList_setNumItems(self._ui.list_page, #ShouChong_Data)
    FGUI:GList_addOnClickItemEvent(self._ui.list_page, function(context)
        local index = FGUI:GList_getSelectedIndex(self._ui.list_page)
        for i = 1, #ShouChong_Data do
            local obj = FGUI:GetChildAt(self._ui.list_page, i - 1)
            if index == i - 1 then
                FGUI:GButton_setTitleColor(obj, "#DF2B0E")
            else
                FGUI:GButton_setTitleColor(obj, "#FFFF00")
            end
        end
        self:SwitchPage(index+1)
    end)

    FGUI:GList_itemRenderer(self._ui.list_item, handler(self, self.ListViewShowItemRenderer))
    FGUI:GList_setVirtual(self._ui.list_item)

    
    -- 订阅数据层事件
    self:_subscribeDataEvents()
end

-----------------------------------------------------------------------
--- Enter: 界面打开时调用（参数page可指定打开界面页签）
-----------------------------------------------------------------------
function ShouChongPanl:Enter(page)
    
    page = tonumber(page) or 1

    self._data = ShouChongPanlData:Get():GetState()


    local obj = FGUI:GetChildAt(self._ui.list_page, page - 1)
    FGUI:GButton_FireClick(obj, true, true)

end
-----------------------------------------------------------------------
--- Exit: 界面关闭时调用（参数page可指定关闭界面页签）
-----------------------------------------------------------------------
function ShouChongPanl:Exit()
    
end
-- 界面销毁时清理
function ShouChongPanl:Destroy()
    self:_unsubscribeDataEvents()
end

-- 切换页签
function ShouChongPanl:SwitchPage(page)
    FGUI:Controller_setSelectedIndex(self.pageControlle, page-1)
    local playJob = SL:GetValue("JOB")
    local playSex = SL:GetValue("SEX")+1
    local itemData = ShouChong_Data[page]['itemShow']
    self._data.showItemList = {}
    for i=1,#itemData do
        local needjob,needSex = itemData[i][1],itemData[i][2]
        if (needjob == playJob or needjob == 9) and (needSex == playSex or needSex == 0) then
            table.insert(self._data.showItemList, itemData[i])
        end
    end
    FGUI:GList_refreshVirtualList(self._ui.list_item) --刷新虚拟列表
    FGUI:GList_setNumItems(self._ui.list_item, #self._data.showItemList)
    self:OnDataUpdate()
end

-- 订阅数据层事件
function ShouChongPanl:_subscribeDataEvents()
    -- 数据更新事件
    self._eventTokens.dataUpdate = ShouChongPanlData:Subscribe("data_update", function(data)
        self._data.ShouChongState = data
        self:OnDataUpdate()
    end)
end

-- 取消订阅数据层事件
function ShouChongPanl:_unsubscribeDataEvents()
    for _, token in pairs(self._eventTokens) do
        ShouChongPanlData:Unsubscribe(token)
    end
    self._eventTokens = {}
end

-- 右侧页签列表组件
-- 渲染列表单元格函数
-- 根据索引 idx 渲染列表单元格内容
function ShouChongPanl:ListViewPageItemRenderer(idx, item)
    FGUI:GButton_setTitle(item, ShouChong_Data[idx + 1].price.."元充值")
end

-- 列表渲染单元格函数
-- 根据索引 idx 渲染列表单元格内容
function ShouChongPanl:ListViewShowItemRenderer(idx, item)
    
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    local num = FGUI:GetChild(item, "num")
    if self._data.showItemList[idx + 1] then
        local itemData = SL:GetValue("ITEM_DATA", self._data.showItemList[idx + 1][3])
        local newData = SL:CopyData(itemData)
        local qhindx = 0
        local StdMode = newData.StdMode or 0
        for i=1,#EquipQHTab do
            if EquipQHTab[i]['stdmode'] == StdMode then
                qhindx = i
                break
            end
        end
        local qhlv = self._data.showItemList[idx + 1][5] or 0
        if qhindx > 0 and qhlv > 0 then
            local attridList = EquipQHTab[qhindx]['attridList'][qhlv]
            local attrList = EquipQHTab[qhindx]['attrList'][qhlv]
            -- 赋值显示数据
            newData.ExAbil = {}
            newData.ExAbil.abil = {}
            newData.ExAbil.abil[1] = {
                ["c"] = 0,
                ["i"] = 0,
                ["t"] = "[color=#FF0000][b]强化+"..qhlv.."[/b][/color]",
                ["v"] = {},
            }
            if type(attridList) == "table" then
                for i=1,#attridList do
                    table.insert(newData.ExAbil.abil[1]['v'], {0,attridList[i],attrList[i],0,0,0,1,})
                end
            elseif type(attridList) == "number" then
                table.insert(newData.ExAbil.abil[1]['v'], {0,attridList,attrList,0,0,0,1,})
            end
            newData.Values = newData.Values or {}
            table.insert(newData.Values, {["Id"] = 0,["Value"] = qhlv,})
            table.insert(newData.Values, {["Id"] = 4,["Value"] = qhlv,})
        end
        local hclv = 0
        if #self._data.showItemList[idx + 1] > 5 then
            newData.Inlays = {}
            for i=6,#self._data.showItemList[idx + 1] do
                if self._data.showItemList[idx + 1][i] > 0 then
                    hclv = hclv + 1
                    table.insert(newData.Inlays, {["c"] = 1 , ["id"] = self._data.showItemList[idx + 1][i] , ["v"] = 0 })
                end
            end
        end
        if hclv > 0 then
            newData.Values = newData.Values or {}
            table.insert(newData.Values, {["Id"] = 2,["Value"] = hclv,})
        end
        local IsPC = SL:GetValue("IS_PC_OPER_MODE")
        local extData = {}
        if IsPC then
            extData.itemTipData = itemData
            extData.bgVisible = true   -- 背景隐藏
            extData.disableClick = true
        else
            extData.hideTip = false
            extData.itemTipData = itemData
            extData.clickCallback = false
            extData.doubleClickCallback = false
            extData.bgVisible = true
        end
        local itemobj = ItemUtil:ItemShow_Create(newData, itemRoot, extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
        if IsPC and itemobj and itemobj.component then
            FGUI:setOnRollOverEvent(itemobj.component,function()
                FGUIFunction:OpenItemTips({itemData = newData,hideButtons = true})
            end)

            FGUI:setOnRollOutEvent(itemobj.component,function()
                FGUIFunction:CloseItemTips()
            end)
        end
        FGUI:GTextField_setText(num, "" .. self._data.showItemList[idx + 1][4])
    end
end


-- 打开界面
-- 数据更新回调
function ShouChongPanl:OnDataUpdate()
    local page = self.pageControlle.selectedIndex + 1
    if self._data.ShouChongState[""..page] and self._data.ShouChongState[""..page] >= 2 then
        FGUI:setVisible(self._ui.btn_buy, false)
        FGUI:setVisible(self._ui.ylq, true)
    elseif self._data.ShouChongState[""..page] and self._data.ShouChongState[""..page] == 1 then
        FGUI:setVisible(self._ui.btn_buy, true)
        FGUI:setVisible(self._ui.ylq, false)
        FGUI:GButton_setTitle(self._ui.btn_buy, "可领取")
        FGUI:setOnClickEvent(self._ui.btn_buy, function()  --领取按钮
            ShouChongPanlData:RequestShouChong(page)
        end)
    else
        FGUI:GButton_setTitle(self._ui.btn_buy, "点击充值")
        FGUI:setVisible(self._ui.btn_buy, true)
        FGUI:setVisible(self._ui.ylq, false)
        FGUI:setOnClickEvent(self._ui.btn_buy, function()  --充值按钮
            -- ShouChongPanlData:RequestShouChongState(page)
            if ShouChong_Data[page] then
                SL:RequestPay(-1, 2, ShouChong_Data[page]['price'] or 1, ShouChong_Data[page]['chargeid'])
            end
        end)
    end

    
end

return ShouChongPanl
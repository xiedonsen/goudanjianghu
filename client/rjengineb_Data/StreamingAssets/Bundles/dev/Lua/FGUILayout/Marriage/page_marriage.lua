local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local page_marriage = class("page_marriage", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local Marry_yuanjie = require("game_config/cfgcsv/Marry_yuanjie")      -- 源戒道具
local Store = SL:RequireFile("FGUILayout/Marriage/page_marriageData")  -- 数据模块

function page_marriage:Create()
    return page_marriage.new()
end

function page_marriage:Enter()
    page_marriage.super.Enter(self)
    
    self._ui = FGUI:ui_delegate(self.component)
    self._store = Store.Get()
    
    -- 设置UI实例到数据模块
    self._store:SetCCUI(self)
    
    -- 注册事件
    self:RegisterEvent()
    
    -- 初始化UI
    self:InitUI()
    
    -- 更新界面
    self:UpdatePanl()
end

function page_marriage:Exit()
    self:RemoveEvent()
    page_marriage.super.Exit(self)
end

function page_marriage:Destroy()
    -- 清除UI实例
    self._store:ClearCCUI()
    page_marriage.super.Destroy(self)
end

function page_marriage:RegisterEvent()
    -- 订阅数据模块事件
    self._eventToken = self._store:Subscribe("data_update", function(data)
        self:UpdatePanl()
    end)
end

function page_marriage:RemoveEvent()
    -- 取消事件订阅
    if self._eventToken then
        self._store:Unsubscribe(self._eventToken)
        self._eventToken = nil
    end
end

function page_marriage:InitUI()
    FGUI:SetCloseUIWhenClickOutside(self)

    -- 关闭按钮
    FGUI:setOnClickEvent(self._ui.btn_close, function()  --关闭按钮
        FGUI:Close("Marriage", "page_marriage")
    end)
    
    -- 源戒组件初始化
    self.Item1Panl = FGUI:ui_delegate(self._ui.n16)        -- 源戒1组件
    
    -- 源戒选中控制器   
    self.item1Selected = FGUI:getController(self.Item1Panl.n2,"选中")      
    
    -- 默认选中第一个源戒
    self.SelectItemIndex = self._store:GetSelectItemIndex()
    self:UpdateSelectedState()
    
    -- 源戒点击事件
    
    FGUI:setOnClickEvent(self._ui.n16, function()  --选中源戒2
        self.SelectItemIndex = 1
        self._store:SetSelectItemIndex(1)
        self:UpdateSelectedState()
        self:UpdataShowItem()
    end)


    -- 签订契约按钮
    FGUI:setOnClickEvent(self._ui.btn_marriage, function()  --签订契约
        self._store:SignContract()
    end)
end

function page_marriage:UpdateSelectedState()
    -- 更新源戒选中状态
    FGUI:Controller_setSelectedIndex(self.item2Selected, self.SelectItemIndex == 1 and 1 or 0)
end

-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------

function page_marriage:UpdatePanl()                                -- 更新界面
    local store = self._store
    local keyFriendList = store:GetKeyFriendList()
    -- 更新第一个玩家信息
    local data1 = {
        Job = keyFriendList[store._state.dzactor] and keyFriendList[store._state.dzactor].Job or SL:GetValue("ACTOR_JOB_ID", store._state.dzactor),
        Sex = keyFriendList[store._state.dzactor] and keyFriendList[store._state.dzactor].Sex or SL:GetValue("ACTOR_SEX", store._state.dzactor),
        AvatarID = SL:GetValue("ACTOR_AVATAR", store._state.dzactor) or keyFriendList[store._state.dzactor].AvatarID,
        FrameID = SL:GetValue("ACTOR_AVATAR_FRAME", store._state.dzactor) or keyFriendList[store._state.dzactor].PhotoframeID,
    }
    FGUIFunction:SetCommonPlayerFrame(self._ui.icon_showPlayer1, data1)
    
    -- 更新第二个玩家信息
    local data2 = {
        Job = keyFriendList[store._state.dyactor] and keyFriendList[store._state.dyactor].Job or SL:GetValue("ACTOR_JOB_ID", store._state.dyactor),
        Sex = keyFriendList[store._state.dyactor] and keyFriendList[store._state.dyactor].Sex or SL:GetValue("ACTOR_SEX", store._state.dyactor),
        AvatarID = SL:GetValue("ACTOR_AVATAR", store._state.dyactor) or keyFriendList[store._state.dyactor].AvatarID,
        FrameID = SL:GetValue("ACTOR_AVATAR_FRAME", store._state.dyactor) or keyFriendList[store._state.dyactor].PhotoframeID,
    }
    FGUIFunction:SetCommonPlayerFrame(self._ui.icon_showPlayer2, data2)
    
    -- 更新玩家名称
    FGUI:GTextField_setText(self._ui.textLabel_Player1, SL:GetValue("ACTOR_NAME", store._state.dzactor) or keyFriendList[store._state.dzactor].UserName)
    FGUI:GTextField_setText(self._ui.textLabel_Player2, SL:GetValue("ACTOR_NAME", store._state.dyactor) or keyFriendList[store._state.dyactor].UserName)

    -- 更新源戒信息
    local yuanjieData = Marry_yuanjie[1]
    local panl = self["Item1Panl"]
    FGUI:GTextField_setText(panl.textLabel_itemName, ""..yuanjieData['itemname'])
    FGUI:GTextField_setText(panl.textLabel_itemCost, ""..yuanjieData['price'])
    
    local itemData = SL:GetValue("ITEM_DATA", yuanjieData['itemid'])      
    local extData = {}
    extData.hideTip = false --是否隐藏默认的Tip
    extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
    extData.clickCallback = false --单击事件回调
    extData.doubleClickCallback = false --双击事件回调
    extData.bgVisible = true --背景隐藏
    ItemUtil:ItemShow_Create(itemData, panl.n2, extData) 
    
    -- 更新当前选中的源戒展示
    self:UpdataShowItem()
end

function page_marriage:UpdataShowItem()
    local yuanjieData = Marry_yuanjie[self.SelectItemIndex]
    if yuanjieData then
        local itemData = SL:GetValue("ITEM_DATA", yuanjieData['itemid'])      
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        ItemUtil:ItemShow_Create(itemData, self._ui.icon_, extData) 
    end
end

return page_marriage
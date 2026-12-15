local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local GoldenTalismanPanel = class("GoldenTalismanPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

--- 界面创建时调用
function GoldenTalismanPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:InitUI()
end

--- 界面初始化
function GoldenTalismanPanel:InitUI()
    -- 关闭按钮点击事件
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        FGUI:Close("GoldenTalisman", "GoldenTalismanPanel")
    end)
    
end


--- 界面打开时调用
function GoldenTalismanPanel:Enter(data)
    if not self._ui then return end
    self:DisplayGiftItems(data.itemdata)
    self:SwitchBtnLink(data)
end

--- 界面刷新时调用
function GoldenTalismanPanel:Refresh(data)
    if not self._ui then return end
    self:DisplayGiftItems(data.itemdata)
    self:SwitchBtnLink(data)
end

--- 界面关闭时调用
function GoldenTalismanPanel:Exit()
    
end

--- 控制按钮链接
function GoldenTalismanPanel:SwitchBtnLink(cfg)

    FGUI:GTextField_setText(self._ui.n15, tostring(cfg.rechargeamount))

    FGUI:setOnClickEvent(self._ui.btn_shoubao, function()
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "首爆"}))
    end)

    FGUI:setOnClickEvent(self._ui.btn_hyyq, function()
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "好友邀请"}))
    end)
    
    FGUI:setOnClickEvent(self._ui.btn_recharge, function()
        FGUI:Open("DirectPurchasePayment", "Payment", {directpurchaseamount = tostring(cfg.directpurchaseamount),msgid = "金符"})
    end)
    
    if cfg.state == 0 and cfg.buffstate == 1 then
        FGUI:setOnClickEvent(self._ui.btn_link, function()
            SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode({msgid = cfg.msgid,btnid = 1}))
        end)
        FGUI:GButton_setGrey(self._ui.btn_link, false)
    else
        FGUI:GButton_setGrey(self._ui.btn_link, true)
    end
    
    if cfg.goldstate == 1 then
        FGUI:setOnClickEvent(self._ui.btn_gold, function()
            SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode({msgid = cfg.msgid,btnid = 3}))
        end)
        FGUI:GButton_setGrey(self._ui.btn_gold, false)
    else
        FGUI:GButton_setGrey(self._ui.btn_gold, true)
    end

    if cfg.goldstate2 == 1 then
        FGUI:setVisible(self._ui.btn_gold, false)
    end
end

--- 显示礼包物品
function GoldenTalismanPanel:DisplayGiftItems(cfg)
    for i = 1, #cfg do
        local itemData = SL:GetValue("ITEM_DATA", cfg[i].itemid)
        if itemData and self._ui["itemRoot_" .. i] then
            local extData = {
                hideTip = false,
                itemTipData = itemData,
                clickCallback = false,
                doubleClickCallback = true,
                bgVisible = true,
                OverLap = cfg[i].itemcont
            }
            ItemUtil:ItemShow_Create(itemData, self._ui["itemRoot_" .. i], extData)
        end
    end
end

--- 界面销毁时调用
function GoldenTalismanPanel:Destroy()
    -- 清理资源
end

return GoldenTalismanPanel
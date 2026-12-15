local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local Payment = class("Payment", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

--- 界面创建时调用
function Payment:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:InitUI()
end

--- 界面初始化
function Payment:InitUI()
    -- 关闭按钮点击事件
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode({msgid = "清理订单号"}))
        FGUI:Close("DirectPurchasePayment", "Payment")
    end)
end


--- 界面打开时调用
function Payment:Enter(data)
    if not self._ui then return end
    FGUI:GTextField_setText(self._ui.n3, tostring(data.directpurchaseamount))
    FGUI:SimulateClick(self._ui.btn_zfb, true)
    self:changebtnlink(data) 
end

--- 界面刷新时调用
function Payment:Refresh(data)
    if not self._ui then return end
    FGUI:GTextField_setText(self._ui.n3, tostring(data.directpurchaseamount))
    self:changebtnlink(data)
end

function Payment:changebtnlink_init()
    for i = 1, 3 do
        FGUI:setVisible(self._ui["zf_ok_" .. i], false)
    end
end

function Payment:changebtnlink(data)
    if not self._ui then return end
    
    FGUI:setOnClickEvent(self._ui.btn_zfb, function()
        self:changebtnlink_init()
        FGUI:setVisible(self._ui.zf_ok_1, true)
        self:changebtnlink_payclick(data,1)
    end)
    FGUI:setOnClickEvent(self._ui.btn_hb, function()
        self:changebtnlink_init()
        FGUI:setVisible(self._ui.zf_ok_3, true)
        self:changebtnlink_payclick(data,2)
    end)
    FGUI:setOnClickEvent(self._ui.btn_wx, function()
        self:changebtnlink_init()
        FGUI:setVisible(self._ui.zf_ok_2, true)
        self:changebtnlink_payclick(data,3)
    end)
    
end

function Payment:changebtnlink_payclick(data,type)
    local type = tonumber(type) or 1
    FGUI:setOnClickEvent(self._ui.btn_pay, function()
        SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode({msgid = data.msgid,btnid = 2,type = type}))
    end)
end

--- 界面关闭时调用
function Payment:Exit()
    
end

--- 界面销毁时调用
function Payment:Destroy()
    -- 清理资源
end

return Payment
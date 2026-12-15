local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCGuildCreatePopup = class("PCGuildCreatePopup", BaseFGUILayout)

local CREATE_COST = {
    [1] = {1, 1000000},
    [2] = {2, 10},
}

function PCGuildCreatePopup:FormatCostNum(num)
    if num >= 10000 and num % 10000 == 0 then
        return tostring(math.floor(num / 10000)) .. "万"
    end
    return tostring(num)
end

function PCGuildCreatePopup:RefreshCostText()
    if not self._ui or not self._ui.text_cost_info then
        return
    end
    local goldName = SL:GetValue("ITEM_NAME", CREATE_COST[1][1]) or "金币"
    local yuanbaoName = SL:GetValue("ITEM_NAME", CREATE_COST[2][1]) or "元宝"
    local goldStr = self:FormatCostNum(CREATE_COST[1][2]) .. goldName
    local yuanbaoStr = self:FormatCostNum(CREATE_COST[2][2]) .. yuanbaoName
    FGUI:GTextField_setText(self._ui.text_cost_info, goldStr .. "  /  " .. yuanbaoStr)
end

function PCGuildCreatePopup:BindPayButtons()
    if not self._ui then
        return
    end

    local clearNames = {"btn_create", "btn_cancel", "btn_pay_gold", "btn_pay_yuanbao"}
    for _, name in ipairs(clearNames) do
        local btn = self._ui[name]
        if btn then
            FGUI:setOnClickEvent(btn, function() end)
        end
    end

    local btnGold = self._ui.btn_pay_gold or self._ui.btn_cancel
    local btnYuanbao = self._ui.btn_pay_yuanbao or self._ui.btn_create
    if not btnGold or not btnYuanbao then
        SL:ShowSystemTips("创建门派界面按钮未找到，请发布FGUI")
        return
    end

    FGUI:setOnClickEvent(btnGold, function()
        self:OnClickCreate(1)
    end)
    FGUI:setOnClickEvent(btnYuanbao, function()
        self:OnClickCreate(2)
    end)
    if self._ui.btn_close then
        FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.OnClickClose))
    end
end

function PCGuildCreatePopup:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self._creating = false
    self:BindPayButtons()
end

function PCGuildCreatePopup:Enter()
    self._creating = false
    self:RefreshCostText()
    self:BindPayButtons()
    self:RegisterEvent()
end

function PCGuildCreatePopup:OnClickCreate(payType)
    if self._creating then
        return
    end

    local guildName = FGUI:GTextField_getText(self._ui.input_name) or ""
    guildName = string.gsub(guildName, "^%s+", "")
    guildName = string.gsub(guildName, "%s+$", "")
    if guildName == "" then
        SL:ShowSystemTips("请输入门派名称")
        return
    end

    if not CREATE_COST[payType] then
        return
    end

    self._creating = true
    SL:SendNetMsg(97010, payType, 0, 0, "")
    SL:RequestGuildCreate(guildName)
end

function PCGuildCreatePopup:OnClickClose()
    FGUI:Close("Guild_pc", "PCGuildCreatePopup")
end

function PCGuildCreatePopup:OnGuildCreateSuccess()
    self._creating = false
    FGUI:Close("Guild_pc", "PCGuildCreatePopup")
    FGUI:Close("Guild_pc", "PCGuildJoinList")
    if not FGUI:CheckOpen("Guild_pc", "PCGuildMainPanel") then
        FGUIFunction:OpenGuildMainFrameUI(1)
    end
end

function PCGuildCreatePopup:OnGuildOperateFail()
    self._creating = false
end

function PCGuildCreatePopup:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_CREATE, "PCGuildCreatePopup", handler(self, self.OnGuildCreateSuccess))
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_ERROR_TIPS, "PCGuildCreatePopup", handler(self, self.OnGuildOperateFail))
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_ERROR, "PCGuildCreatePopup", handler(self, self.OnGuildOperateFail))
end

function PCGuildCreatePopup:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_CREATE, "PCGuildCreatePopup")
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_ERROR_TIPS, "PCGuildCreatePopup")
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_ERROR, "PCGuildCreatePopup")
end

function PCGuildCreatePopup:Exit()
    self._creating = false
    self:RemoveEvent()
end

function PCGuildCreatePopup:Destroy()
end

return PCGuildCreatePopup
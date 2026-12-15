local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local GuildCreatePopup = class("GuildCreatePopup", BaseFGUILayout)

local CREATE_COST = {
    [1] = {1, 1000000},
    [2] = {2, 10},
}

function GuildCreatePopup:FormatCostNum(num)
    if num >= 10000 and num % 10000 == 0 then
        return tostring(math.floor(num / 10000)) .. "万"
    end
    return tostring(num)
end

function GuildCreatePopup:RefreshCostText()
    if not self._ui or not self._ui.text_cost_info then
        return
    end
    local goldName = SL:GetValue("ITEM_NAME", CREATE_COST[1][1]) or "金币"
    local yuanbaoName = SL:GetValue("ITEM_NAME", CREATE_COST[2][1]) or "元宝"
    local goldStr = self:FormatCostNum(CREATE_COST[1][2]) .. goldName
    local yuanbaoStr = self:FormatCostNum(CREATE_COST[2][2]) .. yuanbaoName
    FGUI:GTextField_setText(self._ui.text_cost_info, goldStr .. "  /  " .. yuanbaoStr)
end

function GuildCreatePopup:RefreshNoticeText()
    if not self._ui or not self._ui.input_notice then
        return
    end
    local offlineHours = tonumber(SL:GetValue("GAME_DATA", "AutoChangeGuildMasterTime")) or 720
    local offlineDays = math.floor(offlineHours / 24)
    local text = string.format(
        "门主连续离线超过%d天，系统将自动转让门主职位。\n" ..
        "无副门主或副门主离线超72小时，转给24小时内登录且等级最高者。",
        offlineDays
    )
    FGUI:GTextField_setText(self._ui.input_notice, text)
end

-- 清空引擎默认点击，只保留自定义的金币/元宝创建
function GuildCreatePopup:BindPayButtons()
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

function GuildCreatePopup:Create()
    -- 不调用 super.Create，避免引擎再给 btn_create 绑默认「确认创建」导致弹两次
    self._ui = FGUI:ui_delegate(self.component)
    self._creating = false
    self:BindPayButtons()
end

function GuildCreatePopup:Enter()
    self._creating = false
    self:RefreshCostText()
    self:RefreshNoticeText()
    self:BindPayButtons()
    self:RegisterEvent()
end

function GuildCreatePopup:OnClickCreate(payType)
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

function GuildCreatePopup:OnClickClose()
    FGUI:Close("Guild", "GuildCreatePopup")
end

-- 创建门派成功：关掉创建弹窗和申请列表，打开门派主界面
function GuildCreatePopup:OnGuildCreateSuccess()
    self._creating = false
    FGUI:Close("Guild", "GuildCreatePopup")
    FGUI:Close("Guild", "GuildJoinList")
    if not FGUI:CheckOpen("Guild", "GuildMainPanel") then
        FGUIFunction:OpenGuildMainFrameUI(1)
    end
end

-- 创建失败：允许再次点击
function GuildCreatePopup:OnGuildOperateFail()
    self._creating = false
end

function GuildCreatePopup:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_CREATE, "GuildCreatePopup", handler(self, self.OnGuildCreateSuccess))
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_ERROR_TIPS, "GuildCreatePopup", handler(self, self.OnGuildOperateFail))
    SL:RegisterLUAEvent(LUA_EVENT_GUILD_ERROR, "GuildCreatePopup", handler(self, self.OnGuildOperateFail))
end

function GuildCreatePopup:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_CREATE, "GuildCreatePopup")
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_ERROR_TIPS, "GuildCreatePopup")
    SL:UnRegisterLUAEvent(LUA_EVENT_GUILD_ERROR, "GuildCreatePopup")
end

function GuildCreatePopup:Exit()
    self._creating = false
    self:RemoveEvent()
end

function GuildCreatePopup:Destroy()
end

return GuildCreatePopup
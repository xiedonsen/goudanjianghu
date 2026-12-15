local SettingReviveUtil = {}

local function sendReviveCfg(arg1, arg2)
    SL:SendNetMsg(97005, arg1 or 0, arg2 or 0, 0, "")
end

local function readU(key, default)
    local v = tonumber(SL:GetValue("U", key))
    if not v then
        return default
    end
    return v
end

local function isBit(var, bitIndex)
    local val = math.floor(2 ^ (bitIndex - 1))
    return math.floor(var / val) % 2 == 1
end

function SettingReviveUtil.Init(ui)
    if not ui then
        return
    end

    local u112 = readU(112, 0)
    local u116 = readU(116, 0)

    if ui.reviveDelaySec then
        local sec = readU(113, 10)
        if sec <= 0 then sec = 10 end
        FGUI:GTextInput_setText(ui.reviveDelaySec, tostring(sec))
        FGUI:GTextInput_setOnChanged(ui.reviveDelaySec, function(context)
            local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 10
            if n < 1 then n = 1 end
            if n > 120 then n = 120 end
            sendReviveCfg(2, n)
        end)
    end

    if ui.reviveTownEn then
        FGUI:GButton_setSelected(ui.reviveTownEn, isBit(u112, 1))
        FGUI:setOnClickEvent(ui.reviveTownEn, function()
            sendReviveCfg(1, 1)
        end)
    end

    if ui.reviveSpotEn then
        FGUI:GButton_setSelected(ui.reviveSpotEn, isBit(u112, 2))
        FGUI:setOnClickEvent(ui.reviveSpotEn, function()
            sendReviveCfg(1, 2)
        end)
    end

    if ui.reviveHelpBtn then
        FGUI:setOnClickEvent(ui.reviveHelpBtn, function()
            FGUI:Open("A_TipRoleDie", "GameIntroPanl", { tab = 5 }, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
        end)
    end

    if ui.reviveDailyLimitNum then
        local num = readU(114, 10)
        if num <= 0 then num = 10 end
        FGUI:GTextInput_setText(ui.reviveDailyLimitNum, tostring(num))
        FGUI:GTextInput_setOnChanged(ui.reviveDailyLimitNum, function(context)
            local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 10
            if n < 1 then n = 1 end
            if n > 999 then n = 999 end
            sendReviveCfg(3, n)
        end)
    end

    if ui.reviveDailyLimitEn then
        FGUI:GButton_setSelected(ui.reviveDailyLimitEn, isBit(u116, 1))
        FGUI:setOnClickEvent(ui.reviveDailyLimitEn, function()
            sendReviveCfg(4, 0)
        end)
    end

    if ui.reviveTuLingDelay then
        local delay = readU(117, 10)
        if delay <= 0 then delay = 10 end
        FGUI:GTextInput_setText(ui.reviveTuLingDelay, tostring(delay))
        FGUI:GTextInput_setOnChanged(ui.reviveTuLingDelay, function(context)
            local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 10
            if n < 1 then n = 1 end
            if n > 120 then n = 120 end
            sendReviveCfg(6, n)
        end)
    end

    if ui.reviveTuLingSlot then
        local slot = readU(118, 1)
        if slot <= 0 then slot = 1 end
        FGUI:GTextInput_setText(ui.reviveTuLingSlot, tostring(slot))
        FGUI:GTextInput_setOnChanged(ui.reviveTuLingSlot, function(context)
            local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 1
            if n < 1 then n = 1 end
            if n > 30 then n = 30 end
            sendReviveCfg(7, n)
        end)
    end

    if ui.reviveTuLingEn then
        FGUI:GButton_setSelected(ui.reviveTuLingEn, isBit(u116, 2))
        FGUI:setOnClickEvent(ui.reviveTuLingEn, function()
            sendReviveCfg(5, 0)
        end)
    end

    if ui.reviveAutoFightEn then
        FGUI:GButton_setSelected(ui.reviveAutoFightEn, isBit(u116, 3))
        FGUI:setOnClickEvent(ui.reviveAutoFightEn, function()
            sendReviveCfg(8, 0)
        end)
    end
end

function SettingReviveUtil.GetAutoReviveSec()
    local sec = readU(113, 10)
    if sec <= 0 then
        sec = 10
    end
    return sec
end

return SettingReviveUtil
local SettingAutoUseUtil = {}

local JINFU_BUFF = 9046
local NO_JINFU_TIP = "自动用药: 请先使用无极金符！"

local PILL_EN_KEYS = {
    "autoUsePillEn1",
    "autoUsePillEn2",
    "autoUsePillEn3",
    "autoUsePillEn4",
}

local function readU(key, default)
    local v = tonumber(SL:GetValue("U", key))
    if not v then
        return default
    end
    return v
end

local function isBit(val, bitIndex)
    local bitv = math.floor(2 ^ (bitIndex - 1))
    return math.floor(val / bitv) % 2 == 1
end

local function hasJinfu()
    local uid = SL:GetValue("USER_ID")
    if not uid then
        return false
    end
    return SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, JINFU_BUFF) == true
end

local function sendPillMsg(op, val)
    SL:SendNetMsg(97009, op, val or 0, 0, "")
end

local function guardJinfu(revertFn)
    if hasJinfu() then
        return true
    end
    SL:ShowSystemTips(NO_JINFU_TIP)
    if revertFn then
        revertFn()
    end
    return false
end

function SettingAutoUseUtil.Init(ui)
    if not ui then
        return
    end

    if ui.autoUseHelpBtn then
        FGUI:setOnClickEvent(ui.autoUseHelpBtn, function()
            FGUI:Open("A_TipRoleDie", "GameIntroPanl", { tab = 6 }, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
        end)
    end

    local u125 = readU(125, 0)
    local u127 = readU(127, 0)

    if ui.autoUsePillBuyCount then
        local lastCount = readU(126, 0)
        FGUI:GTextInput_setText(ui.autoUsePillBuyCount, tostring(lastCount))
        FGUI:GTextInput_setOnChanged(ui.autoUsePillBuyCount, function(context)
            local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 0
            if n < 0 then n = 0 end
            if n > 999 then n = 999 end
            FGUI:GTextInput_setText(context.sender, tostring(n))
            if not guardJinfu(function()
                FGUI:GTextInput_setText(context.sender, tostring(lastCount))
            end) then
                return
            end
            lastCount = n
            sendPillMsg(1, n)
        end)
    end

    if ui.autoUsePillBuyEn then
        FGUI:GButton_setSelected(ui.autoUsePillBuyEn, isBit(u127, 1))
        FGUI:GButton_setOnChangedCallback(ui.autoUsePillBuyEn, function(context)
            local newSel = FGUI:GButton_getSelected(context.sender)
            if not guardJinfu(function()
                FGUI:GButton_setSelected(context.sender, not newSel)
            end) then
                return
            end
            sendPillMsg(2, 0)
        end)
    end

    for idx = 1, #PILL_EN_KEYS do
        local key = PILL_EN_KEYS[idx]
        local wnd = ui[key]
        if wnd then
            FGUI:GButton_setSelected(wnd, isBit(u125, idx))
            FGUI:GButton_setOnChangedCallback(wnd, function(context)
                local newSel = FGUI:GButton_getSelected(context.sender)
                if not guardJinfu(function()
                    FGUI:GButton_setSelected(context.sender, not newSel)
                end) then
                    return
                end
                sendPillMsg(3, idx)
            end)
        end
    end
end

return SettingAutoUseUtil
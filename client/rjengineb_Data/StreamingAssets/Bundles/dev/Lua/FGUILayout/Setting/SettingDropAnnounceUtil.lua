local SettingDropAnnounceUtil = {}

local function SaveKey()
    return "SettingHideDropAnnounce_" .. tostring(SL:GetValue("USER_ID"))
end

-- 是否为怪物掉落全服播报（引擎 DropHint=1 与 QF DropHint=2 同一套文案）
function SettingDropAnnounceUtil.IsDropAnnounceMsg(msg)
    if not msg or msg == "" then
        return false
    end
    if string.find(msg, "狮子吼", 1, true) then
        return false
    end
    return string.find(msg, "掉落了", 1, true) ~= nil
        and string.find(msg, "击杀了", 1, true) ~= nil
end

function SettingDropAnnounceUtil.IsHide()
    return SL:GetLocalString(SaveKey()) == "1"
end

function SettingDropAnnounceUtil.SetHide(hide)
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
end

function SettingDropAnnounceUtil.ShouldHideDropAnnounce(msg)
    return SettingDropAnnounceUtil.IsHide()
        and SettingDropAnnounceUtil.IsDropAnnounceMsg(msg)
end

function SettingDropAnnounceUtil.InitDisplayToggle(component)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui.tog_hideDropAnnounce then
        return
    end
    local hide = SettingDropAnnounceUtil.IsHide()
    FGUI:GButton_setSelected(ui.tog_hideDropAnnounce, hide)
    FGUI:GButton_setOnChangedCallback(ui.tog_hideDropAnnounce, function(context)
        SettingDropAnnounceUtil.SetHide(FGUI:GButton_getSelected(context.sender))
    end)
end

return SettingDropAnnounceUtil
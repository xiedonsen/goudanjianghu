local SettingJoystickUtil = {}

local function SaveKey()
    return "SettingHideJoystick_" .. tostring(SL:GetValue("USER_ID"))
end

function SettingJoystickUtil.IsHide()
    return SL:GetLocalString(SaveKey()) == "1"
end

function SettingJoystickUtil.SetHide(hide)
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
    SettingJoystickUtil.Apply()
end

function SettingJoystickUtil.Apply()
    if SettingJoystickUtil.IsHide() then
        if FGUI:CheckOpen("Main", "MainJoystick") then
            FGUI:Close("Main", "MainJoystick")
        end
        -- 清掉可能残留的移动输入，避免和键盘走路缠在一起
        SL:SetValue("USER_ABORT_MOVE")
    else
        if not FGUI:CheckOpen("Main", "MainJoystick") then
            FGUI:Open("Main", "MainJoystick", nil, FGUI_LAYER.BG)
        end
    end
end

return SettingJoystickUtil
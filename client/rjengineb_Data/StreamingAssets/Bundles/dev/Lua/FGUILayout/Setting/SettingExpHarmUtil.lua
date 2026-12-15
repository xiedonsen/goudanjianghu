local SettingExpHarmUtil = {}

local function SaveKey()
    return "SettingHideExpHarm_" .. tostring(SL:GetValue("USER_ID"))
end


-- n55 在组件内的默认坐标（与 FGUI 里 n55 的 xy 一致）
local N55_LOCAL_X = 529
local N55_LOCAL_Y = 466

local function PosSaveKey()
    local suffix = SL:GetValue("IS_PC_OPER_MODE") and "_PC" or "_MOB"
    return "ExpHarmStatsPos_" .. tostring(SL:GetValue("USER_ID")) .. suffix
end

function SettingExpHarmUtil.GetDefaultComponentPos()
    if SL:GetValue("IS_PC_OPER_MODE") then
        -- 端游默认：图2 下方中间（与 FGUI 原坐标一致）
        return 0, 0
    end
    -- 手游：保持原样，不偏移
    return 0, 0
end

function SettingExpHarmUtil.GetSavedComponentPos()

    local s = SL:GetLocalString(PosSaveKey())
    if s and s ~= "" then
        local x, y = string.match(s, "([^,]+),([^,]+)")
        x, y = tonumber(x), tonumber(y)
        if x and y then
            return x, y
        end
    end
    return nil, nil
end

function SettingExpHarmUtil.SaveComponentPos(x, y)
    if x and y then
        SL:SetLocalString(PosSaveKey(), tostring(x) .. "," .. tostring(y))
    end
end

-- 打开面板时：恢复整层 component 位置（与 5.28 拖动方式配套）
function SettingExpHarmUtil.ApplyComponentPos(component)
    if not component then
        return
    end
    local x, y = SettingExpHarmUtil.GetSavedComponentPos()
    if not x then
        x, y = SettingExpHarmUtil.GetDefaultComponentPos()
    end
    FGUI:setPosition(component, x, y)
end
function SettingExpHarmUtil.IsHide()
    return SL:GetLocalString(SaveKey()) == "1"
end

function SettingExpHarmUtil.SetHide(hide)
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
    SettingExpHarmUtil.Apply()
end
local function ResetSwitch(widget, hide)
    if not widget then
        return
    end
    local transition = FGUI:GetTransition(widget, hide and "open" or "close")
    if transition then
        local time = FGUI:Transition_getTotalDuration(transition)
        FGUI:Transition_play(transition, nil, nil, nil, time)
    end
    FGUI:GButton_setSelected(widget, hide)
end

-- 挂机设置页绑定「隐藏伤害统计」（手游/端游共用）
function SettingExpHarmUtil.InitAutoFightToggle(component)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui.hideExpHarmEn then
        return
    end
    local hide = SettingExpHarmUtil.IsHide()
    ResetSwitch(ui.hideExpHarmEn, hide)
    FGUI:GButton_setOnChangedCallback(ui.hideExpHarmEn, function(context)
        SettingExpHarmUtil.SetHide(FGUI:GButton_getSelected(context.sender))
    end)
end

function SettingExpHarmUtil.Apply()
    if SettingExpHarmUtil.IsHide() then
        if FGUI:CheckOpen("A_ExpHarm", "ExpHarmStats") then
            FGUI:Close("A_ExpHarm", "ExpHarmStats")
        end
    else
        -- 关→开：立刻恢复面板（和隐藏摇杆同理）
        if not FGUI:CheckOpen("A_ExpHarm", "ExpHarmStats") then
            FGUI:Open("A_ExpHarm", "ExpHarmStats", {}, FGUI_LAYER.NORMAL, {destroyTime = 1})
        end
    end
end

return SettingExpHarmUtil
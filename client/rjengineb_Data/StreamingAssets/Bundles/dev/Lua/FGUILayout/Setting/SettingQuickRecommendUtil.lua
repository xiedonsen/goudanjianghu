local SettingQuickRecommendUtil = {}

local function SaveKey()
    return "SettingHideQuickRecommend_" .. tostring(SL:GetValue("USER_ID"))
end

-- 勾选后：不再弹出「获得更好装备 → 快捷佩戴」提示
function SettingQuickRecommendUtil.IsHide()
    return SL:GetLocalString(SaveKey()) == "1"
end

function SettingQuickRecommendUtil.SetHide(hide)
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
end

-- 显示设置页里绑定勾选框
function SettingQuickRecommendUtil.InitDisplayToggle(component)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui.tog_hideQuickRecommend then
        return
    end
    local hide = SettingQuickRecommendUtil.IsHide()
    FGUI:GButton_setSelected(ui.tog_hideQuickRecommend, hide)
    FGUI:GButton_setOnChangedCallback(ui.tog_hideQuickRecommend, function(context)
        SettingQuickRecommendUtil.SetHide(FGUI:GButton_getSelected(context.sender))
    end)
end

return SettingQuickRecommendUtil
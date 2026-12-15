local SettingTopTargetUtil = {}

local function SaveKey()
    return "SettingHideTopTarget_" .. tostring(SL:GetValue("USER_ID"))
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

function SettingTopTargetUtil.IsHide()
    return SL:GetLocalString(SaveKey()) == "1"
end

function SettingTopTargetUtil.SetHide(hide)
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
    SettingTopTargetUtil.Apply()
end
-- 选中目标时：按开关决定是否弹出顶部血条（手游/端游共用）
function SettingTopTargetUtil.OnTargetChange(data)
    local targetID = data.targetID
    local selectType = data.selectType
    local inView = SL:GetValue("ACTOR_IN_VIEW", targetID)
    if not inView then targetID = nil end
    local isBig
    if targetID then
        if SL:GetValue("ACTOR_IS_PLAYER", targetID) then
            isBig = false
        elseif SL:GetValue("ACTOR_IS_MONSTER", targetID) and not SL:GetValue("ACTOR_IS_DUMMY_EFFECT", targetID) then
            local typeIndex = SL:GetValue("ACTOR_TYPE_INDEX", targetID)
            local cfg = SL:GetValue("MONSTER_CONFIG", typeIndex)
            local hpCount = (cfg and cfg.HpCount) and cfg.HpCount or 0
            isBig = hpCount > 0
        else
            targetID = nil
        end
    end

    if SettingTopTargetUtil.IsHide() then
        FGUI:Close("Main", "MainTarget")
        FGUI:Close("Main", "MainBigTarget")
        return
    end

    if targetID then
        if isBig then
            FGUI:Close("Main", "MainTarget")
            FGUI:Open("Main", "MainBigTarget", nil, FGUI_LAYER.BG)
        else
            FGUI:Close("Main", "MainBigTarget")
            FGUI:Open("Main", "MainTarget", nil, FGUI_LAYER.BG, {destroyTime = -1})
        end
    else
        if selectType == SLDefine.SELECT_TARGET.ACTOR_DIE then
            SL:onLUAEvent(LUA_EVENT_SELECT_TARGET_DIE)
        else
            FGUI:Close("Main", "MainTarget")
            FGUI:Close("Main", "MainBigTarget")
        end
    end
end

-- 根据开关关闭/恢复顶部目标血条
function SettingTopTargetUtil.Apply()
    if SettingTopTargetUtil.IsHide() then
        FGUI:Close("Main", "MainTarget")
        FGUI:Close("Main", "MainBigTarget")
    else
        local targetID = SL:GetValue("SELECT_TARGET_ID")
        if targetID and SL:GetValue("ACTOR_IN_VIEW", targetID) then
            SL:onLUAEvent(LUA_EVENT_TARGET_CAHNGE, {targetID = targetID})
        end
    end
end

-- 显示设置页里绑定开关（enHideTopTarget 下的 tog）
function SettingTopTargetUtil.InitDisplayToggle(component)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui.enHideTopTarget then
        return
    end
    local itemUi = FGUI:ui_delegate(ui.enHideTopTarget)
    local tog = itemUi and itemUi.tog
    if not tog then
        return
    end
    local hide = SettingTopTargetUtil.IsHide()
    ResetSwitch(tog, hide)
    FGUI:GButton_setOnChangedCallback(tog, function(context)
        SettingTopTargetUtil.SetHide(FGUI:GButton_getSelected(context.sender))
    end)
end

return SettingTopTargetUtil
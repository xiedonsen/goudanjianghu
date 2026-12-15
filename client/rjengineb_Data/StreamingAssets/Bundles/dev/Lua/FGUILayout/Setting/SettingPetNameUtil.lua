local SettingPetNameUtil = {}

local KEY_SELF = "SettingHideSelfPetName_"
local KEY_FRND = "SettingHideFrndPetName_"
local KEY_ENEMY = "SettingHideEnemyPetName_"

local function UserSuffix()
    return tostring(SL:GetValue("USER_ID"))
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

local function IsHideByKey(keyPrefix)
    return SL:GetLocalString(keyPrefix .. UserSuffix()) == "1"
end

local function SetHideByKey(keyPrefix, hide)
    SL:SetLocalString(keyPrefix .. UserSuffix(), hide and "1" or "0")
    SettingPetNameUtil.Apply()
end

function SettingPetNameUtil.IsHideSelf()
    return IsHideByKey(KEY_SELF)
end

function SettingPetNameUtil.IsHideFrnd()
    return IsHideByKey(KEY_FRND)
end

function SettingPetNameUtil.IsHideEnemy()
    return IsHideByKey(KEY_ENEMY)
end

function SettingPetNameUtil.SetHideSelf(hide)
    SetHideByKey(KEY_SELF, hide)
end

function SettingPetNameUtil.SetHideFrnd(hide)
    SetHideByKey(KEY_FRND, hide)
end

function SettingPetNameUtil.SetHideEnemy(hide)
    SetHideByKey(KEY_ENEMY, hide)
end

-- 仅宠物头顶名：按主人归属判断自身/友方/敌方
function SettingPetNameUtil.ShouldHidePetName(actorID)
    if not actorID or not SL:GetValue("ACTOR_IS_PET", actorID) then
        return false
    end
    local masterID = SL:GetValue("ACTOR_MASTER_ID", actorID)
    if masterID == 0 then
        return false
    end
    if masterID == SL:GetValue("MAIN_PLAYER_ID") then
        return SettingPetNameUtil.IsHideSelf()
    elseif SL:GetValue("ACTOR_IS_ENEMY", masterID) then
        return SettingPetNameUtil.IsHideEnemy()
    end
    return SettingPetNameUtil.IsHideFrnd()
end

function SettingPetNameUtil.Apply()
    SL:onLUAEvent(LUA_EVENT_SETTING_CAHNGE)
end

local function BindToggle(component, nodeName, isHideFn, setHideFn)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui[nodeName] then
        return
    end
    local itemUi = FGUI:ui_delegate(ui[nodeName])
    local tog = itemUi and itemUi.tog
    if not tog then
        return
    end
    local hide = isHideFn()
    ResetSwitch(tog, hide)
    FGUI:GButton_setOnChangedCallback(tog, function(context)
        setHideFn(FGUI:GButton_getSelected(context.sender))
    end)
end

function SettingPetNameUtil.InitDisplayToggle(component)
    BindToggle(component, "enSelfPetName", SettingPetNameUtil.IsHideSelf, SettingPetNameUtil.SetHideSelf)
    BindToggle(component, "enFrndPetName", SettingPetNameUtil.IsHideFrnd, SettingPetNameUtil.SetHideFrnd)
    BindToggle(component, "enEnemyPetName", SettingPetNameUtil.IsHideEnemy, SettingPetNameUtil.SetHideEnemy)
end

return SettingPetNameUtil

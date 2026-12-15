local SettingMainRightUtil = {}

local function SaveKey()
    return "SettingHideMainRightOper_" .. tostring(SL:GetValue("USER_ID"))
end

function SettingMainRightUtil.IsHide()
    local v = SL:GetLocalString(SaveKey())
    if v == "1" then
        return true
    end
    if v == "0" then
        return false
    end
    if SL:GetLocalString("SettingHideMainRightQuick_" .. tostring(SL:GetValue("USER_ID"))) == "1" then
        return true
    end
    if SL:GetLocalString("SettingHideMainRightSkill_" .. tostring(SL:GetValue("USER_ID"))) == "1" then
        return true
    end
    return false
end

function SettingMainRightUtil.ToggleHide()
    local hide = not SettingMainRightUtil.IsHide()
    SL:SetLocalString(SaveKey(), hide and "1" or "0")
    SettingMainRightUtil.Apply()
end

function SettingMainRightUtil.Apply()
    local hide = SettingMainRightUtil.IsHide()

    local mainRight = GuideMain and GuideMain.GuideRight
    if mainRight and mainRight._ui then
        local ui = mainRight._ui

        FGUI:setVisible(ui.Button_change, true)
        if ui.n152 then
            FGUI:setVisible(ui.n152, true)
        end
        FGUI:setVisible(ui.Button_bag, true)

        if hide then
            FGUI:setVisible(ui.MainQuickUse, false)
            FGUI:setVisible(ui.Group_func, false)
            FGUI:setVisible(ui.Group_skill, false)
        else
            FGUI:setVisible(ui.MainQuickUse, true)
            local showSkill = mainRight._showSkill
            if showSkill == nil then
                showSkill = true
            end
            FGUI:setVisible(ui.Group_skill, showSkill)
            FGUI:setVisible(ui.Group_func, not showSkill)
        end
    end

    -- 收起时小箭头也隐藏；展开时恢复（端游不显示小箭头，手游保留）
    local rightTop = GuideMain and GuideMain.GuideRightTop
    if rightTop and rightTop._ui and rightTop._ui.citybtn then
        if SL:GetValue("IS_PC_OPER_MODE") then
            FGUI:setVisible(rightTop._ui.citybtn, false)
        else
            FGUI:setVisible(rightTop._ui.citybtn, not hide)
            if not hide then
                FGUI:GButton_setSelected(rightTop._ui.citybtn, false)
            end
        end
    end
end

return SettingMainRightUtil
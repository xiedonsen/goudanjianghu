local SkillLevelupPanel = class("SkillLevelupPanel")

function SkillLevelupPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)

    FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))
    FGUI:setOnClickEvent(self._ui.mask, handler(self, self.Close))
    FGUI:setOnClickEvent(self._ui.btn_up, handler(self, self.OnClickLevelup))

    
    FGUI:setOnClickEvent(self._ui.btn_add, handler(self, self.OnClickAdd))
    FGUI:setOnClickEvent(self._ui.btn_minus, handler(self, self.OnClickMinus))
    FGUI:GSlider_setOnChanged(self._ui.bar_level, handler(self, self.OnSlidrLevelupChange))
    FGUI:GSlider_setWholeNumbers(self._ui.bar_level, true)
end

function SkillLevelupPanel:Enter()

end

function SkillLevelupPanel:Exit()

end

function SkillLevelupPanel:Destroy()
    self._ui = nil	
end

function SkillLevelupPanel:Close()
	FGUI:setVisible(self.component, false)
end

function SkillLevelupPanel:Refresh(skillID)
    if not skillID then 
        return 
    end 

    self._qigongID = skillID
    local qigongData = SL:GetValue("SKILL_QIGONG_BY_ID", skillID)
    self._qigongLevel = qigongData.CurLv
    self._qiongShowLevel = 0
    self._qigongMaxLevel = qigongData.Lv

    local levelupMax = self:CheckQiGongLevelupOk(skillID, self._qigongMaxLevel)
    FGUI:GSlider_setMin(self._ui.bar_level, self._qigongLevel)
    FGUI:GSlider_setMax(self._ui.bar_level, levelupMax)
    self:RefreshUI(skillID, self._qigongLevel + 1)
end

function SkillLevelupPanel:RefreshUI(skillID, showLevel)
    if not skillID then 
        return 
    end 

    if not showLevel then 
        return 
    end 

    if self._qiongShowLevel == showLevel then 
        return showLevel
    end 

    -- icon
    local curLevel = self._qigongLevel
    local qigongConfig = SL:GetValue("SKILL_QIGONG_CONFIG_BY_ID_AND_LEVEL", skillID, curLevel)
    local qigongShowConifg = SL:GetValue("SKILL_QIGONG_CONFIG_BY_ID_AND_LEVEL", skillID, showLevel)
    local path = SL:GetValue("SKILL_QIGONG_SQUARE_ICON_BY_ID", qigongConfig.ID)
    FGUI:GLoader_setUrl(self._ui.icon_cur, path, nil, true)  
    FGUI:GLoader_setUrl(self._ui.icon_next, path, nil, true)  

    -- name
    FGUI:GTextField_setText(self._ui.text_cur, qigongConfig.Name)
    FGUI:GTextField_setText(self._ui.text_next, qigongShowConifg.Name)

    -- qigong
    local sp = string.split(qigongConfig.Cost, "#")
    local itemID = tonumber(sp[1]) or 19
    local myCount = SL:GetValue("ITEM_COUNT", itemID)
    FGUI:GTextField_setText(self._ui.text_my, myCount)

    -- left qigong
    local fitLevel, costMap = self:CheckQiGongLevelupOk(skillID, showLevel)
    local costCount = costMap and costMap[itemID] or 0
    local leftCount = (myCount - costCount) > 0 and (myCount - costCount) or 0
    FGUI:GTextField_setText(self._ui.text_left, leftCount)
    FGUI:GTextField_setColor(self._ui.text_left, leftCount > 0 and "#75BCAC" or "#FF0000")

    -- bar 
    FGUI:GSlider_setValue(self._ui.bar_level, fitLevel)

    -- show level
    FGUI:GTextField_setText(self._ui.text_level, fitLevel - self._qigongLevel)

    self._qiongShowLevel = fitLevel
end

function SkillLevelupPanel:OnSlidrLevelupChange(eventData)
    local showLevel = math.floor(FGUI:GSlider_getValue(eventData.sender))
    if showLevel <= self._qigongLevel then 
        showLevel = self._qigongLevel + 1
    end

    self:RefreshUI(self._qigongID, showLevel)
end

function SkillLevelupPanel:OnClickAdd(eventData)
    local showLevel = self._qiongShowLevel + 1
    if showLevel > self._qigongMaxLevel then 
        showLevel = self._qigongMaxLevel
    end 

    self:RefreshUI(self._qigongID, showLevel)
end 

function SkillLevelupPanel:OnClickMinus(eventData)
    local showLevel =self._qiongShowLevel - 1
    if showLevel <= self._qigongLevel then 
        showLevel = self._qigongLevel + 1
    end 

    self:RefreshUI(self._qigongID, showLevel)
end


function SkillLevelupPanel:OnClickLevelup(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)

    local costlevel = self._qiongShowLevel - self._qigongLevel
    if costlevel == 1 then 
        SL:RequestQiGongLevelUp(self._qigongID)
    else 
        SL:RequestQiGongLevelUpBatch(self._qigongID, costlevel)
    end 
    self:Close()
end


-- 检查 气功可升的等级
function SkillLevelupPanel:CheckQiGongLevelupOk(skillID, showLevel)
    local qigongData = SL:GetValue("SKILL_QIGONG_BY_ID", skillID)
    if not qigongData then 
        return 
    end 

    local showLevel = showLevel or qigongData.Lv
    if qigongData.CurLv+1 > showLevel then 
        print("max lv")
        return 
    end 

    local myLevel = SL:GetValue("LEVEL")
    local curLevel = qigongData.CurLv

    local function checkCondition(checkLevel, costMap)
        if checkLevel + 1 > showLevel then
            return checkLevel
        end

        local nextLevel = checkLevel + 1
        local nextData = SL:GetValue("SKILL_QIGONG_CONFIG_BY_ID_AND_LEVEL", skillID, nextLevel)
        if not nextData then
            return checkLevel
        end

        -- 等级要求不满足
        if myLevel < nextData.LevelRequire then
            return checkLevel
        end

        local curData = SL:GetValue("SKILL_QIGONG_CONFIG_BY_ID_AND_LEVEL", skillID, checkLevel)
        if not curData then
            return checkLevel
        end

        local sp = string.split(curData.Cost, "#")
        local itemID = tonumber(sp[1])
        local itemCount = tonumber(sp[2])

        -- 累加消耗后判断持有量是否足够
        costMap[itemID] = (costMap[itemID] or 0) + itemCount
        local myCount = SL:GetValue("ITEM_COUNT", itemID)
        if myCount < costMap[itemID] then
            return checkLevel
        end
        
        return checkCondition(checkLevel + 1, costMap)
    end

    local costMap = {}
    local fitLevel = checkCondition(curLevel, costMap)
    return fitLevel, costMap
end 

return SkillLevelupPanel
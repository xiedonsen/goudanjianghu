local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCLoadingPanel = class("PCLoadingPanel", BaseFGUILayout)
local LOADING_PLAY_GAP_TIME = 5

function PCLoadingPanel:Create()
    self.callback = nil
    self._BGTimer = nil
	self._ui = FGUI:ui_delegate(self.component)

    FGUI:setOnClickEvent(self._ui.btn_left, handler(self, self.OnClickLeft))
    FGUI:setOnClickEvent(self._ui.btn_right, handler(self, self.OnClickRight))
end

function PCLoadingPanel:Enter(data)
    self._data = data

    self:SetBackGround()
    self:RegisterEvent()

    -- 触发loading加载完成事件
    SL:onLUAEvent(LUA_EVENT_LOADING_ONENTER)
end

function PCLoadingPanel:Close()
	self.super.Close(self)
end

function PCLoadingPanel:Exit()
	self:RemoveEvent()

    if self._BGTimer then
        SL:UnSchedule(self._BGTimer)
        self._BGTimer = nil
    end
end

function PCLoadingPanel:Destroy()
    self._ui = nil	
end

function PCLoadingPanel:SetBackGround()
    -- 提示文本
    local sTips = FGUIFunction:GetRadomLoadingTips()
    FGUI:GTextField_setText(self._ui["text_tips"], sTips)

    -- 是否隐藏进度条等
    if self._data and self._data.hideProgress then
        self:HideLoadingPercent()
    else
        self:ShowLoadingPercent()
    end

    self:InitBackground()
end 

function PCLoadingPanel:SetPercent(percent)
    local ui_loadingBar = self._ui["bar_loading"]
    FGUI:GProgressBar_setValue(ui_loadingBar, percent)
end

function PCLoadingPanel:SetLoadingSuccess(callback)
    self._callback = callback
end

function PCLoadingPanel:ShowLoadingPercent()
    FGUI:setVisible(self._ui["bar_loading"], true)
    FGUI:setVisible(self._ui["text_tips"], true)
end

function PCLoadingPanel:HideLoadingPercent()
    FGUI:setVisible(self._ui["bar_loading"], false)
    FGUI:setVisible(self._ui["text_tips"], false)
end

function PCLoadingPanel:InitBackground()
    if not self._ui then return end
    self._bgCtrl = FGUI:getController(self.component, "PlayIndex")
    self._bgCount = self._bgCtrl.pageCount
    local idx = math.random(0, self._bgCount-1)
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
    self:SetBackground()
end

function PCLoadingPanel:UpdateBackground()
    if not self._ui then return end
    if not self._bgCtrl then return end
    FGUI:Controller_setSelectedIndex(self._bgCtrl, self._bgIdx)
    FGUI:GList_setSelectedIndex(self._ui.list_bg, self._bgIdx)
end

function PCLoadingPanel:OnClickLeft()
    if not self._ui then return end
    local idx = self._bgIdx - 1
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function PCLoadingPanel:OnClickRight()
    if not self._ui then return end
    local idx = self._bgIdx + 1
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function PCLoadingPanel:SetBackgroundIdx(idx)
    if idx < 0 then 
        idx = self._bgCount - 1
    end 

    if idx > self._bgCount - 1 then 
        idx = 0
    end
    self._bgIdx = idx
end

function PCLoadingPanel:PlayBackground()
    if not self._ui then return end
    local idx = self._bgIdx + 1
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function PCLoadingPanel:SetBackground()
    if not self._ui then return end

    local dt = SL:GetValue("GAME_DATA", "loadingSceneTime") or LOADING_PLAY_GAP_TIME
    if dt == "undefined" then 
        dt = LOADING_PLAY_GAP_TIME
    end

    if not self._BGTimer then
        self._BGTimer = SL:Schedule(handler(self, self.PlayBackground), dt)
    end
end

function PCLoadingPanel:SetCompleted()
    if not self._ui then return end

    local sequence = FGUI:ActionSequence(
        FGUI:ActionFadeOut(0.75),
        FGUI:ActionCallFunc(handler(self, self.Close)),
        FGUI:ActionRemoveSelf()
    )
   
    local action = FGUI:ActionSequence(sequence)
    FGUI:runAction(self.component, action)
end

-----------------------------------注册事件--------------------------------------
function PCLoadingPanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_LOADING_SET_PERCENT, "PCLoadingPanel", handler(self, self.SetPercent))
    SL:RegisterLUAEvent(LUA_EVENT_LOADING_COMPLETED, "PCLoadingPanel", handler(self, self.SetCompleted))
end

function PCLoadingPanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_LOADING_SET_PERCENT, "PCLoadingPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_LOADING_COMPLETED, "PCLoadingPanel")
end

return PCLoadingPanel
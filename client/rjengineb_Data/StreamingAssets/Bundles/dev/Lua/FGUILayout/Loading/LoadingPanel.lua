local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local LoadingPanel = class("LoadingPanel", BaseFGUILayout)
local LOADING_PLAY_GAP_TIME = 5

function LoadingPanel:Create()
    self.callback = nil
    self._BGTimer = nil
	self._ui = FGUI:ui_delegate(self.component)

    -- FGUI:setOnClickEvent(self._ui.btn_left, handler(self, self.OnClickLeft))
    -- FGUI:setOnClickEvent(self._ui.btn_right, handler(self, self.OnClickRight))
end

function LoadingPanel:Enter(data)
    self._data = data

    self:SetBackGround()
    self:RegisterEvent()

    -- 触发loading加载完成事件
    SL:onLUAEvent(LUA_EVENT_LOADING_ONENTER)
end

function LoadingPanel:Close()
	self.super.Close(self)
end

function LoadingPanel:Exit()
	self:RemoveEvent()

    if self._BGTimer then
        SL:UnSchedule(self._BGTimer)
        self._BGTimer = nil
    end
end

function LoadingPanel:Destroy()
    self._ui = nil	
end

function LoadingPanel:SetBackGround()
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

function LoadingPanel:SetPercent(percent)
    local ui_loadingBar = self._ui["bar_loading"]
    FGUI:GProgressBar_setValue(ui_loadingBar, percent)
end

function LoadingPanel:SetLoadingSuccess(callback)
    self._callback = callback
end

function LoadingPanel:ShowLoadingPercent()
    FGUI:setVisible(self._ui["bar_loading"], true)
    FGUI:setVisible(self._ui["text_tips"], true)
end

function LoadingPanel:HideLoadingPercent()
    FGUI:setVisible(self._ui["bar_loading"], false)
    FGUI:setVisible(self._ui["text_tips"], false)
end

function LoadingPanel:InitBackground()
    if not self._ui then return end
    self._bgCtrl = FGUI:getController(self.component, "PlayIndex")
    -- self._bgCount = self._bgCtrl.pageCount
    -- local idx = math.random(0, self._bgCount-1)
    self:SetBackgroundIdx(idx)
    -- self:UpdateBackground()
    self:SetBackground()
end

function LoadingPanel:UpdateBackground()
    if not self._ui then return end
    if not self._bgCtrl then return end
    FGUI:Controller_setSelectedIndex(self._bgCtrl, self._bgIdx)
    FGUI:GList_setSelectedIndex(self._ui.list_bg, self._bgIdx)
end

function LoadingPanel:OnClickLeft()
    if not self._ui then return end
    local idx = self._bgIdx - 1
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function LoadingPanel:OnClickRight()
    if not self._ui then return end
    local idx = self._bgIdx + 1
    self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function LoadingPanel:SetBackgroundIdx(idx)
    -- if idx < 0 then 
    --     idx = self._bgCount - 1
    -- end 

    -- if idx > self._bgCount - 1 then 
    --     idx = 0
    -- end
    -- self._bgIdx = idx
end

function LoadingPanel:PlayBackground()
    -- if not self._ui then return end
    -- local idx = self._bgIdx + 1
    -- self:SetBackgroundIdx(idx)
    self:UpdateBackground()
end

function LoadingPanel:SetBackground()
    if not self._ui then return end

    local dt = SL:GetValue("GAME_DATA", "loadingSceneTime") or LOADING_PLAY_GAP_TIME
    if dt == "undefined" then 
        dt = LOADING_PLAY_GAP_TIME
    end

    if not self._BGTimer then
        self._BGTimer = SL:Schedule(handler(self, self.PlayBackground), dt)
    end
end

function LoadingPanel:SetCompleted()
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
function LoadingPanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_LOADING_SET_PERCENT, "LoadingPanel", handler(self, self.SetPercent))
    SL:RegisterLUAEvent(LUA_EVENT_LOADING_COMPLETED, "LoadingPanel", handler(self, self.SetCompleted))
end

function LoadingPanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_LOADING_SET_PERCENT, "LoadingPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_LOADING_COMPLETED, "LoadingPanel")
end

return LoadingPanel
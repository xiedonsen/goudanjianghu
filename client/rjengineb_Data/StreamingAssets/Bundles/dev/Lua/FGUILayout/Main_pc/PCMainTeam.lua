local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCMainTeam = class("PCMainTeam", BaseFGUILayout)

function PCMainTeam:Create()
    FGUI:setSortingOrder(self.component, FGUIDefine.MainOrder.PCMainTeam)
    self._team = FGUI:GetChild(self.component, "team")
	self._ui = FGUI:ui_delegate(self._team)

    
    self._show = nil
    self._visible = false

    self._buffStyle = 0 --0:显示在右侧;1:显示在左侧
    
    self._hideTrans = FGUI:GetTransition(self.component, "hide")
    self._hideCompleteHandler = handler(self, self.SetVisible, false)
    
    self._listPackTeam = FGUIFunction:ListPack(self._ui.List_team, "Main_pc/PCMainTeamMember", self)

    FGUI:setOnClickEvent(self._ui.Btn_createTeam, handler(self, self.OnCreateTeam))
    FGUI:setOnClickEvent(self._ui.Btn_joinTeam, handler(self, self.OnJoinTeam))
    FGUI:setOnClickEvent(self._ui.Btn_leaveTeam, handler(self, self.OnLeaveTeam))
    FGUI:setOnClickEvent(self._ui.Btn_teamList, handler(self, self.OnTeamList))

    FGUI:GList_addOnClickItemEvent(self._ui.List_team, handler(self, self.OnListTeamItemClick))
    FGUI:setOnClickEvent(self._ui.Btn_arrow, handler(self, self.Hide, true))

    FGUI:setDragable(self._ui.Loader_title, true)
    FGUI:setOnDragStartEvent(self._ui.Loader_title, handler(self, self.OnDragStart))
    FGUI:setOnDragEndEvent(self._team, handler(self, self.OnDragEnd))

    local x, y = FGUI:getPosition(self._team)
    FGUI:Transition_setKeyValue(self._hideTrans, "move", x, y)

    FGUI:setVisible(self._team, false)
end

function PCMainTeam:Enter()
    PCGameMain.team = self
    self:RegisterEvent()
    self._teamCount = SL:GetValue("TEAM_COUNT")
    if self._teamCount > 0 then
        self:Show(false)
    end
end

function PCMainTeam:Exit()
    self:HideBuffTip()
    self:RemoveEvent()
    PCGameMain.team = nil
end

function PCMainTeam:Destroy()
    self._ui = nil
    self._team = nil
    self._listPackTeam:Destroy()
end

----------------------------------------------------------------------------

function PCMainTeam:Show(tween)
    if self._show then return end
    self._show = true
    self:SetVisible(true)
    FGUI:Transition_stop(self._hideTrans, false, false)
    if tween then
        FGUI:Transition_playReverse(self._hideTrans)
    else
        FGUI:Transition_playReverse(self._hideTrans, nil, 1, 0, 0.5, -1)
    end
end

function PCMainTeam:Hide(tween)
    if not self._show then return end
    self._show = false
    FGUI:Transition_stop(self._hideTrans, false, false)
    if tween then
        FGUI:Transition_play(self._hideTrans, self._hideCompleteHandler)
    else
        FGUI:Transition_play(self._hideTrans, self._hideCompleteHandler, 1, 0, 0.5, -1)
    end
end

function PCMainTeam:SetVisible(v)
    if self._visible == v then return end
    self._visible = v
    FGUI:setVisible(self._team, v)
    if v then
        self:UpdateTeamMember()
    else
        self:HideBuffTip()
    end
end

function PCMainTeam:IsShow()
    return self._show
end

function PCMainTeam:SetBuffStyle(value)
    if self._buffStyle == value then return end
    self._buffStyle = value
    local items = self._listPackTeam:GetUsedItems()
    for id, item in pairs(items) do
        item:SetBuffStyle(value)
    end
end

function PCMainTeam:GetBuffStyle()
    return self._buffStyle
end

function PCMainTeam:OnDragStart(context)
    FGUI:EventContext_preventDefault(context)
    FGUI:startDrag(self._team, FGUI:InputEvent_getTouchId(context))
end

function PCMainTeam:OnDragEnd(context)
    local x, y = FGUI:getPosition(self._team)
    x, y = FGUIFunction:SetSafePosition(self._team, x, y, true)
    local screenW = SL:GetValue("SCREEN_WIDTH")
    local teamW = FGUI:getWidth(self._team)
    local buffMaxW = 125
    self:SetBuffStyle((x + teamW + 2 + buffMaxW) <= screenW and 0 or 1)
    FGUI:Transition_setKeyValue(self._hideTrans, "move", x, y)
end

function PCMainTeam:OnUpdateTeamMember()
    local teamCount = SL:GetValue("TEAM_COUNT")
    local curTeamCount = self._teamCount
    if teamCount == self._teamCount then return end
    self._teamCount = teamCount
    if curTeamCount == 0 and teamCount > 0 then
        --进入队伍弹出队伍列表
        self:Show(true)
    elseif curTeamCount > 0 and teamCount == 0 then
        --退出队伍
        self:Hide(false)
    end
    self:UpdateTeamMember()
end

-------------------------------------------------------------------------------

function PCMainTeam:UpdateTeamMember()
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local memberCount = #memberList
    local haveTeam = memberCount > 0

    local ctl = FGUI:getController(self._team, "state")
    if haveTeam then
        FGUI:Controller_setSelectedIndex(ctl, 0)
    else
        FGUI:Controller_setSelectedIndex(ctl, 1)
    end
    self._listPackTeam:SetDatas(memberList)
    FGUI:GList_resizeToFit(self._ui.List_team)
end

function PCMainTeam:OnCreateTeam()
    local hasTeam = SL:GetValue("TEAM_COUNT") > 0
    if not hasTeam then
        FGUI:Open("Team_pc", "PCTeamCreatePanel")
    end 
end

function PCMainTeam:OnJoinTeam()
    FGUI:Open("Team_pc", "PCTeamNearPanel")
end

function PCMainTeam:OnLeaveTeam()
    SL:RequestLeaveTeam()
end

function PCMainTeam:OnTeamList()
    FGUI:Open("Team_pc", "PCTeamPanel")
end

--点击队伍成员显示操作列表
function PCMainTeam:OnListTeamItemClick(context)
    local item = context.data
    if not item then return end
	local idx = FGUI:GetChildIndex(self._ui.List_team, item)
    if not idx or idx == -1 then return end
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local data = memberList[idx + 1]
    if not data then return end

    local inView = SL:GetValue("ACTOR_IN_VIEW", data.UserID)
    if not inView then 
        local data_ = {
            TipsType  = SL:GetValue("DOCKTYPE_NENUM").Func_Team,
            targetId = data.UserID,
            Level = data.Level,
            Job = data.Job,
            Sex = data.Sex,
            targetName = data.UserName,
            GuildName = data.GuildName or "",
            FrameID = data.PhotoframeID
        }
        FGUIFunction:OpenFuncDockTips(data_)
    else 
        SL:SetValue("SELECT_TARGET_ID", data.UserID)
    end 
end


-----------------------------------BuffTip--------------------------------------

function PCMainTeam:ShowBuffTip(actorId, buffData, eventData)
    if not buffData or not buffData.config then return end
    self._buffTipId = buffData.id
    self._buffTipActorId = actorId
    self._buffTipData = buffData

    local buffTip
    if not self._buffTipUI then
        buffTip = FGUI:CreateObject(self.component, "Main_pc", "BuffTip")
        FGUI:setAnchorPoint(buffTip, 0, 0, true)
        -- FGUI:RemoveFromParent(buffTip, false)
        self._buffTipUI = FGUI:ui_delegate(buffTip)
    else
        buffTip = self._buffTipUI.nativeUI
    end


    FGUI:GTextField_setText(self._buffTipUI.Text_name, buffData.config.Name or "")
    FGUI:GTextField_setText(self._buffTipUI.Text_desc, buffData.config.Tips or "")

    if self._buffTimer then
        SL:UnSchedule(self._buffTimer)
        self._buffTimer = nil
    end
    if buffData.endTime then
        self._buffTimer = SL:Schedule(handler(self, self.UpdateBuffLeftTime), 1)
        self:UpdateBuffLeftTime()
    else
        FGUI:GTextField_setText(self._buffTipUI.Text_desc, "")
    end
    local worldX, worldY = FGUI:getTouchPosition(eventData)
    FGUI:setPosition(buffTip, worldX, worldY)
    SL:onLUAEvent(LUA_EVENT_TOP_TIP_ADD, buffTip, "PCMainTeamBuff")
end

function PCMainTeam:HideBuffTip(actorId, buffId)
    if not self._buffTipId then return end
    if buffId and self._buffTipId ~= buffId then return end
    if actorId and self._buffTipActorId ~= actorId then return end
    self._buffTipId = nil
    self._buffTipActorId = nil
    if self._buffTipUI then
        SL:onLUAEvent(LUA_EVENT_TOP_TIP_REMOVE, self._buffTipUI.nativeUI, "PCMainTeamBuff")
    end
    if self._buffTimer then
        SL:UnSchedule(self._buffTimer)
        self._buffTimer = nil
    end
end

function PCMainTeam:UpdateBuffLeftTime()
    local data = self._buffTipData
    if self._buffTipUI and data and data.endTime then 
        local endTime = data.endTime
        local curTime = SL:GetValue("SERVER_TIME") or 0
        local leftTime = endTime - curTime
        if leftTime >= 0 then
            FGUI:GTextField_setText(self._buffTipUI.Text_time, SL:SecondToHMS(leftTime, true, true))
            return
        end
    end
    self:HideBuffTip()
end


-----------------------------------注册事件--------------------------------------
function PCMainTeam:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "PCMainTeam2", handler(self, self.OnUpdateTeamMember))
end
function PCMainTeam:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "PCMainTeam2")
end

return PCMainTeam
local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainTeam = class("MainTeam", BaseFGUILayout)

function MainTeam:Create()
	self._ui = FGUI:ui_delegate(self.component)

    FGUI:setOnClickEvent(self._ui.Btn_createTeam, handler(self, self.OnCreateTeam))
    FGUI:setOnClickEvent(self._ui.Btn_joinTeam, handler(self, self.OnJoinTeam))
    FGUI:setOnClickEvent(self._ui.Btn_teamInvite, handler(self, self.OnTeamInvite))
    FGUI:setOnClickEvent(self._ui.Btn_teamList, handler(self, self.OnTeamList))

    self._listPackTeam1 = FGUIFunction:ListPack(self._ui.List_team, "Main/MainTeamMember1")
    -- self._listPackTeam2 = FGUIFunction:ListPack(self._ui.List_team2, "Main/MainTeamMember2")
    FGUI:GList_addOnClickItemEvent(self._ui.List_team, handler(self, self.OnListTeamItemClick))
    -- FGUI:GList_addOnClickItemEvent(self._ui.List_team2, handler(self, self.OnListTeamItemClick))
end

function MainTeam:Enter()
	self:RegisterEvent()

    self:UpdateTeamMember()
end

function MainTeam:Exit()
    -- print("MainTeam:Exit》》》》》》》》》》》》》》》》》")
    self._listPackTeam1:Clear()
    -- self._listPackTeam2:Clear()
	self:RemoveEvent()
end

function MainTeam:Destroy()
    if self._ui == nil then
        return
    end
    -- print("MainTeam:Destroy》》》》》》》》》》》》》》》》》",debug.traceback())
    self._listPackTeam1:Destroy()
    -- self._listPackTeam2:Destroy()
    self._ui = nil	
end

----------------------------------------------------------------------------

function MainTeam:UpdateTeamMember()
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local memberCount = #memberList
    local haveTeam = memberCount > 0
    FGUI:setVisible(self._ui.Group_noTeam, not haveTeam)
    FGUI:setVisible(self._ui.Group_haveTeam, haveTeam)
    if memberCount >= 4111 then
        -- FGUI:setVisible(self._ui.List_team2, true)
        FGUI:setVisible(self._ui.List_team, false)
        self._listPackTeam1:Clear()
        -- self._listPackTeam2:SetDatas(memberList)
    else
        -- FGUI:setVisible(self._ui.List_team2, false)
        FGUI:setVisible(self._ui.List_team, true)
        self._listPackTeam1:SetDatas(memberList)
        -- self._listPackTeam2:Clear()
    end
    self:UpdateInviteMember()
end

function MainTeam:UpdateInviteMember()
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local memberCount = #memberList
    local memberCountMax = SL:GetValue("TEAM_MAX_COUNT")
    FGUI:GButton_setTitle(self._ui.Btn_teamInvite, string.format(GET_STRING(40010070), memberCount, memberCountMax))
end

function MainTeam:OnCreateTeam()
    local hasTeam = SL:GetValue("TEAM_COUNT") > 0
    if not hasTeam then
        if SL:GetValue("IS_PC_OPER_MODE") then
            FGUI:Open("Team_pc", "PCTeamCreatePanel")
        else
            FGUI:Open("Team", "TeamCreatePanel")
        end
    end 
end

function MainTeam:OnJoinTeam()
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Open("Team_pc", "PCTeamNearPanel")
    else
        FGUI:Open("Team", "TeamNearPanel")
    end
end

function MainTeam:OnTeamInvite()
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Open("Team_pc", "PCTeamInvitePanel")
    else
        FGUI:Open("Team", "TeamInvitePanel")
    end
end

function MainTeam:OnTeamList()
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Open("Team_pc", "PCTeamPanel")
    else
        FGUI:Open("Team", "TeamPanel")
    end
end

--点击队伍成员显示操作列表
function MainTeam:OnListTeamItemClick(eventData)
    local item = eventData.data
    local list = FGUI:EventContext_getSender(eventData)
    if not item then return end
	local idx = FGUI:GetChildIndex(list, item)
    if not idx or idx == -1 then return end
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local data = memberList[idx + 1]
    if not data then return end
    local lastUser = SL:GetValue("SELECT_GAIN_TARGET_ID")
    if lastUser == data.UserID then return end

    SL:SetValue("SELECT_GAIN_TARGET_ID", data.UserID)
    local inView = SL:GetValue("ACTOR_IN_VIEW", data.UserID)
    if not inView then 
        local targetData = {
            targetId = data.UserID,
            Level = data.Level,
            Job = data.Job,
            Sex = data.Sex,
            targetName = data.UserName,
            GuildName = data.GuildName or "",
            FrameID = data.PhotoframeID
        }
        FGUI:Open("Main", "MainTargetPlayer", targetData, FGUI_LAYER.BG, {destroyTime = -1})
    end 
end


-----------------------------------注册事件--------------------------------------
function MainTeam:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "MainTeam", handler(self, self.UpdateTeamMember))
end

function MainTeam:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "MainTeam")
end


return MainTeam
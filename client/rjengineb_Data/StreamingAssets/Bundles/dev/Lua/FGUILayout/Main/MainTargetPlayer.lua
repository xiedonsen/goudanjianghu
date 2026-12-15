local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainTargetPlayer = class("MainTargetPlayer", BaseFGUILayout)

function MainTargetPlayer:Create()
	self._ui = FGUI:ui_delegate(self.component)
    self._targetData = {}

    FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.OnCancelTarget))
end

function MainTargetPlayer:Enter()
	self:RegisterEvent()
end

function MainTargetPlayer:Refresh(targetData)
    local targetID = SL:GetValue("SELECT_GAIN_TARGET_ID")

    self._targetData.targetId = SL:GetValue("SELECT_GAIN_TARGET_ID")
    self._targetData.AvatarID = SL:GetValue("ACTOR_AVATAR", targetID)
    self._targetData.Job = targetData.Job or SL:GetValue("ACTOR_JOB_ID", targetID)
    self._targetData.Sex =  targetData.Sex or SL:GetValue("ACTOR_SEX", targetID)
    self._targetData.targetName = targetData.targetName or SL:GetValue("ACTOR_NAME", targetID) 
    self._targetData.Level = targetData.Level or SL:GetValue("ACTOR_LEVEL", targetID)  
    self._targetData.GuildName = targetData.GuildName or SL:GetValue("ACTOR_GUILD_NAME",targetID)
    self._targetData.FrameID = targetData.FrameID or SL:GetValue("ACTOR_AVATAR_FRAME",targetID)
    self:SelectTarget()
end

function MainTargetPlayer:Exit()
	self:RemoveEvent()
    self._targetData = {}
end

function MainTargetPlayer:Destroy()
    self._ui = nil	
end

function MainTargetPlayer:OnCancelTarget()
    if not next(self._targetData) then return end
    SL:SetValue("SELECT_GAIN_TARGET_ID", nil)
end

function MainTargetPlayer:SelectTarget()
    self:UpdateTargetHP()
    self:UpdateTargetInfo()
end

function MainTargetPlayer:UpdateTargetHP()
    local targetID = self._targetData.targetId
    local inView = SL:GetValue("ACTOR_IN_VIEW", targetID)
    FGUI:setVisible(self._ui.Player_hp, inView)

    -- 血量刷新
    local curHP = SL:GetValue("ACTOR_HP", targetID)
    local maxHP = SL:GetValue("ACTOR_MAXHP", targetID)
    local percent = math.ceil(curHP / maxHP * 100)

    FGUI:GTextField_setText(self._ui.Text_hp, curHP .. "/" .. maxHP)
    FGUI:GProgressBar_setValue(self._ui.ProgressBar_hp, percent)
end

function MainTargetPlayer:UpdateTargetInfo()
    local targetID = self._targetData.targetId

    -- icon
    local clickCallback = function()
        local isTeamMember = SL:GetValue("TEAM_IS_MEMBER", targetID)
        self._targetData.TipsType = isTeamMember and SL:GetValue("DOCKTYPE_NENUM").Func_Team or SL:GetValue("DOCKTYPE_NENUM").Func_Near_Player
        FGUIFunction:OpenFuncDockTips(self._targetData)
    end

    local icon = FGUI:GetChild(self.component, "PlayerIcon")
    FGUIFunction:SetCommonPlayerFrame(icon, self._targetData, clickCallback)

    -- level
    FGUI:GTextField_setText(self._ui.Text_level, self._targetData.Level or 0)
end

function MainTargetPlayer:OnRefreshActorHP(actorID)
    if not actorID then return end
    if self._targetData.targetId ~= actorID then return end

    self:UpdateTargetHP()
end

-----------------------------------注册事件--------------------------------------
function MainTargetPlayer:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_REFRESH_HP, "MainTargetPlayer", handler(self, self.OnRefreshActorHP))
end

function MainTargetPlayer:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_REFRESH_HP, "MainTargetPlayer")
end


return MainTargetPlayer
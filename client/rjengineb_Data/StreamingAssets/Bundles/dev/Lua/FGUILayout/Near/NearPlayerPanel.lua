local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local NearPlayerPanel = class("NearPlayerPanel", BaseFGUILayout)

local sort_distance = function(a, b) return a.dis < b.dis end
local DISTANCE_REFRESH_TIME = 1

function NearPlayerPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
    local isPC = SL:GetValue("IS_PC_OPER_MODE")
    if isPC then 
	    FGUIFunction:setWindowDrag(self.component, self._ui.bg)
    end 
    self._actorList = {}
    self._actorMap = {}
    self._count = 0
    self._myUID = SL:GetValue("USER_ID")
    self.mainPlayerX, self.mainPlayerY, self.mainPlayerZ = 0, 0, 0
    
    FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))

    FGUI:GList_itemRenderer(self._ui.list_player, handler(self, self.OnListTargetRenderer))
    FGUI:GList_addOnClickItemEvent(self._ui.list_player, handler(self, self.OnClickListTarget))
end

function NearPlayerPanel:Enter()
	self:RegisterEvent()
    self:InitActors()
    self:StartUpdateDistance()
end

function NearPlayerPanel:Exit()
	self:RemoveEvent()
    self:StopUpdateDistance()
end

function NearPlayerPanel:Destroy()
    self._ui = nil	
end

function NearPlayerPanel:InitActors()
    self._count = 0
    table.clear(self._actorList)
    table.clear(self._actorMap)

    local actors, len = SL:GetValue("FIND_IN_VIEW_PLAYER_LIST", true, true)        
    for _, actorId in pairs(actors) do
        self:AddPlayer(actorId)
    end

    self:RefreshList()
end

function NearPlayerPanel:AddPlayer(actorId)
    if not actorId then return false end
    if self._myUID == actorId then return false end

    local data = {
        id = actorId, 
        dis = self:GetActorDistance(actorId),
        name = FGUIFunction:GetServerName(SL:GetValue("ACTOR_NAME", actorId)),
        level = SL:GetValue("ACTOR_LEVEL", actorId),
        job = SL:GetValue("ACTOR_JOB_ID", actorId),
        camp = SL:GetValue("ACTOR_GOODEVILID", actorId),
        guild = SL:GetValue("ACTOR_GUILD_NAME", actorId),
        headData = {
            Job = SL:GetValue("ACTOR_JOB_ID", actorId),
            Sex = SL:GetValue("ACTOR_SEX", actorId),
            AvatarID = SL:GetValue("ACTOR_AVATAR", actorId),
            FrameID = SL:GetValue("ACTOR_AVATAR_FRAME", actorId),
        }
    }

    local count = self._count + 1
    self._count = count
    self._actorList[count] = data
    self._actorMap[actorId] = data
    return true
end

function NearPlayerPanel:RemovePlayer(actorId)
    if not actorId then return false end
    for k, data in pairs(self._actorList) do
        if actorId == data.id then
            table.remove(self._actorList, k)
            self._count = self._count - 1
            self._actorMap[actorId] = nil
            return true
        end
    end
    return false
end

function NearPlayerPanel:OnListTargetRenderer(idx, item)
    local index = idx + 1
    local data = self._actorList[index]
    if not data then return end
    local actorId = data.id
    if not actorId then return end

    -- icon 
    local ui_head = FGUI:GetChild(item, "Head")
    FGUIFunction:SetCommonPlayerFrame(ui_head, data.headData)

    -- job 
    local ui_job = FGUI:GetChild(item, "icon_job")
    local pathJob = FGUIFunction:GetJobUrl(data.job)
    FGUI:GLoader_setUrl(ui_job, pathJob)

    -- name
    local ui_name = FGUI:GetChild(item, "text_name")
    FGUI:GTextField_setText(ui_name, data.name)

    -- level
    local ui_level = FGUI:GetChild(item, "text_level")
    FGUI:GTextField_setText(ui_level, data.level)

    -- camp
    local ui_camp = FGUI:GetChild(item, "text_camp")
    local cmapName = self:GetCampName(data.camp)
    FGUI:GTextField_setText(ui_camp, cmapName)

    -- guild
    local ui_guild = FGUI:GetChild(item, "text_guild")
    FGUI:GTextField_setText(ui_guild, data.guild == "" and GET_STRING(30000040) or data.guild)

    FGUI:SetIntData(item, index)
end

function NearPlayerPanel:OnClickListTarget(context)
    local item = context.data
    if not item then return end
    local index = FGUI:GetIntData(item)
    if not index then return end
    local actorData = self._actorList[index]
    if not actorData then return end
    local actorId = actorData.id
    if not actorId then return end

    local data = {
        targetId = actorId,
        TipsType = SL:GetValue("DOCKTYPE_NENUM").Func_Near_Player,
    }
    FGUIFunction:RequestPlayerDataAndSetTipType(data)
end

function NearPlayerPanel:GetCampName(campid)
	if campid == SLDefine.CAMP_TYPE.NONE then
		return GET_STRING(30000040)
	elseif campid == SLDefine.CAMP_TYPE.GOOD then
		return GET_STRING(10003049)
	elseif campid == SLDefine.CAMP_TYPE.EVIL then
		return GET_STRING(10003050)
	end
end

function NearPlayerPanel:StartUpdateDistance()
    if self._distanceUpdateTimer then return end
    if not self._handlerUpdateActorsDistance then
        self._handlerUpdateActorsDistance = handler(self, self.UpdateActorsDistance)
    end
    self._distanceUpdateTimer = SL:Schedule(self._handlerUpdateActorsDistance, DISTANCE_REFRESH_TIME)
    self:UpdateActorsDistance()
end

function NearPlayerPanel:StopUpdateDistance()
    if not self._distanceUpdateTimer then return end
    SL:UnSchedule(self._distanceUpdateTimer)
    self._distanceUpdateTimer = nil
end

function NearPlayerPanel:GetActorDistance(actorID)
    local x, y, z = SL:GetValue("ACTOR_POSITION", actorID)
    local dis = (self.mainPlayerX - x) ^ 2 + (self.mainPlayerZ - z) ^ 2
    return dis
end

function NearPlayerPanel:UpdateActorsDistance()
    self.mainPlayerX, self.mainPlayerY, self.mainPlayerZ = SL:GetValue("ACTOR_POSITION")
    for _, v in pairs(self._actorList) do
        v.dis = self:GetActorDistance(v.id)
    end

    if self._count > 1 then 
        table.sort(self._actorList, sort_distance)
    end
    self:RefreshList()
end

function NearPlayerPanel:RefreshList()
    FGUI:setVisible(self._ui.text_empty_tip, self._count == 0)
    FGUI:GList_setNumItems(self._ui.list_player, self._count)
end

function NearPlayerPanel:OnActorInOfView(actorId)
    if self._actorMap[actorId] then return end
    if not SL:GetValue("ACTOR_IS_PLAYER", actorId) then return end
    if self:AddPlayer(actorId) then
        self:RefreshList()
    end
end

function NearPlayerPanel:OnActorOutOfView(actorId)
    if not self._actorMap[actorId] then return end
    if not SL:GetValue("ACTOR_IS_PLAYER", actorId) then return end
    if self:RemovePlayer(actorId) then
        self:RefreshList()
    end
end

-----------------------------------注册事件--------------------------------------
function NearPlayerPanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, "NearPlayerPanel", handler(self, self.OnActorInOfView))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, "NearPlayerPanel", handler(self, self.OnActorOutOfView))
end

function NearPlayerPanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, "NearPlayerPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, "NearPlayerPanel")
end

return NearPlayerPanel
local PCMainTeamMember = class("PCMainTeamMember")
local ID = 0
local MAX_BUFF_SHOW = 12
function PCMainTeamMember:ctor()
    ID = ID + 1
    self._ID = ID
end

function PCMainTeamMember:Create(team)
    self._ui = FGUI:ui_delegate(self.component)
    self._team = team
    self._headData = {}
    self._buffItems = {}
    self._buffDatas = {}
    self._buffStyle = 0 --0:显示在右侧;1:显示在左侧

    self._stateCtl = FGUI:getController(self.component, "state")
    self._buffPosCtl = FGUI:getController(self.component, "buffPos")
end

function PCMainTeamMember:Enter()
    self:RegisterEvent()
    local buffStyle = self._team:GetBuffStyle()
    self:SetBuffStyle(buffStyle)
end

function PCMainTeamMember:Refresh(data)
    if self._data == data then return end
    if self._userID and self._team then
        self._team:HideBuffTip(self._userID)
    end
    if not data then return end
    self._data = data
    self._userID = data.UserID
    self._hp = data.HP
    self._maxHp = data.MaxHP
    self._mp = data.MP
    self._maxMp = data.MaxMP
    
    self:InitBuffs()
    self:InitView()
end

function PCMainTeamMember:Exit()
    if self._userID and self._team then
        self._team:HideBuffTip(self._userID)
    end
    self:RemoveEvent()
end

function PCMainTeamMember:Destroy()
    self._ui = nil
    self._team = nil
end

----------------------------------------------------------------------------

function PCMainTeamMember:InitBuffs()
    table.clear(self._buffDatas)
    local buffDatas = SL:GetMetaValue("ACTOR_BUFF_DATA", self._userID)
    for k, v in pairs(buffDatas) do
        if v and v.config then
            local cfg = v.config
            if (not cfg.show) or (CheckBit(cfg.show, 1)) then
                table.insert(self._buffDatas, v)
            end
        end
    end
end

function PCMainTeamMember:InitView()
    if not self._data then return end
    FGUI:GTextField_setText(self._ui.Text_name, FGUIFunction:GetServerName(self._data.UserName or ""))
    FGUI:setVisible(self._ui.Img_leader, self._data.Rank == 1)
    self:UpdateHead()
    self:UpdateState()
    self:UpdateHp()
    self:UpdateMp()
    self:UpdateBuffs()
end

function PCMainTeamMember:UpdateHead()
    if not self._data then return end
	local headData = self._headData
    headData.AvatarID = self._data.AvatarID
    headData.Job = self._data.Job
    headData.Sex = self._data.Sex
    headData.FrameID = self._data.PhotoframeID
    FGUIFunction:SetCommonPlayerFrame(self._ui.header_icon, headData)
end

function PCMainTeamMember:UpdateState()
    if not self._data then return end
    FGUI:GTextField_setText(self._ui.Text_level, self._data.Level)
    if self._data.Line ~= 1 then
        FGUI:setGrey(self.component, true)
        FGUI:Controller_setSelectedIndex(self._stateCtl, 2)
        return
    end
    local curMapId = SL:GetValue("MAP_ORIGIN_ID")
    local mapId = self._data.Map
    local mapStrs = string.split(mapId, "-")
    local mapId = mapStrs[1]
    local route = mapStrs[2]
    local isSameMap = self._data.Map == curMapId
    
    FGUI:setGrey(self.component, false)
    FGUI:Controller_setSelectedIndex(self._stateCtl, isSameMap and 0 or 1)
    if not isSameMap then
        local mapName = SL:GetValue("MAP_NAME", mapId)
        if route then
            mapName = mapName .. string.format(GET_STRING(40041004), route)
        end
        FGUI:GTextField_setText(self._ui.Text_map, mapName)
    end
end

function PCMainTeamMember:UpdateHp()
    if not self._data then return end
    local hpPercent
    if (not self._maxHp) or (self._maxHp <= 0) then
        hpPercent = 100
    else
        hpPercent = 100 * self._hp / self._maxHp
    end
    FGUI:GProgressBar_setValue(self._ui.ProgressBar_hp, hpPercent)
end

function PCMainTeamMember:UpdateMp()
    if not self._data then return end
    local mpPercent
    if (not self._maxMp) or (self._maxMp <= 0) then
        mpPercent = 0
    else
        mpPercent = 100 * self._mp / self._maxMp
    end
    FGUI:GProgressBar_setValue(self._ui.ProgressBar_mp, mpPercent)
end

function PCMainTeamMember:UpdateBuffs(index)
    index = index or 1
    local len = self._buffDatas and #self._buffDatas or 0
    local max = math.min(MAX_BUFF_SHOW, math.max(len, #self._buffItems))
    for i = index, max do
        local item = self._buffItems[i]
        if i > len then
            --移除多余
            if item then
                FGUI:GList_removeChildToPool(self._ui.List_buff, item)
                self._buffItems[i] = nil
            end
        else
            --更新
            if not item then
                item = FGUI:GList_addItemFromPool(self._ui.List_buff)
                FGUI:setOnRollOverEvent(item, handler(self, self.OnBuffFocusIn))
                FGUI:setOnRollOutEvent(item, handler(self, self.OnBuffFocusOut))
                self._buffItems[i] = item
            end
            local buffData = self._buffDatas[i]
            if buffData then
                local iconPath = SL:GetValue("BUFF_ICON_PATH_BY_ID", buffData.id)
                FGUI:GLabel_setIcon(item, iconPath)
            end
        end
    end
end

function PCMainTeamMember:SetBuffStyle(value)
    if self._buffStyle == value then return end
    self._buffStyle = value
    local isRight = self._buffStyle == 0
    FGUI:GList_setStartCorner(self._ui.List_buff, isRight and 0 or 1)
    FGUI:GList_setAlign(self._ui.List_buff, isRight and 0 or 2)
    FGUI:Controller_setSelectedIndex(self._buffPosCtl, isRight and 0 or 1)
    self:UpdateBuffs()
end

function PCMainTeamMember:OnStateChange(data)
    if data.UserID ~= self._userID then return end
    if not self._data then return end
    self._data.Line = data.Line
    self._data.Map = data.Map
    self._data.Level = data.Level
    self:UpdateState()
end

function PCMainTeamMember:OnHPMPChange(data)
    if data.UserID ~= self._userID then return end
    if not self._data then return end
    if self._hp ~= data.HP or self._maxHp ~= data.MaxHP then
        self._hp = data.HP
        self._maxHp = data.MaxHP
        self:UpdateHp()
    end
    if self._mp ~= data.MP or self._maxMp ~= data.MaxMP then
        self._mp = data.MP
        self._maxMp = data.MaxMP
        self:UpdateMp()
    end
end

function PCMainTeamMember:OnChangeScene()
    self:UpdateState()
end

function PCMainTeamMember:OnAvatarChange(actorID, avatar)
    if actorID ~= self._userID then return end
    if not self._data then return end
    if self._data.AvatarID == avatar then return end
    self._data.AvatarID = avatar
    self:UpdateHead()
end

function PCMainTeamMember:OnAvatarFrameChange(actorID, avatarFrame)
    if actorID ~= self._userID then return end
    if not self._data then return end
    if self._data.FrameID == avatarFrame then return end
    self._data.FrameID = avatarFrame
    self:UpdateHead()
end

function PCMainTeamMember:OnCustomDataChange(actorID, data)
    if actorID ~= self._userID then return end
    if not self._data then return end
    self._data.AvatarID = data.AvatarID
    self._data.FrameID = data.PhotoframeID
    self:UpdateHead()
end

function PCMainTeamMember:OnUpdateBuff(buffInfo)
    if not buffInfo then return end
    if buffInfo.actorID ~= self._userID then return end
    if not self._data then return end
    if not self._buffDatas then return end
    if buffInfo.type == 0 then
        -- 移除
        for idx, v in ipairs(self._buffDatas) do
            if v.id == buffInfo.buffID then
                table.remove(self._buffDatas, idx)
                if idx <= MAX_BUFF_SHOW then
                    self:UpdateBuffs(idx)
                end
                if self._team then
                    self._team:HideBuffTip(self._userID, buffInfo.buffID)
                end
                return
            end
        end
    elseif buffInfo.type == 1 then
        -- 增加
        local cfg = SL:GetValue("BUFF_CONFIG_BY_ID", buffInfo.buffID)
        if cfg and ((not cfg.show) or (CheckBit(cfg.show, 1))) then
            local buffData = {
                id = buffInfo.buffID,
            }
            table.insert(self._buffDatas, 1, buffData)
            self:UpdateBuffs(1)
        end
    else
        --更新,暂无相关显示处理
    end
end

function PCMainTeamMember:OnActorInOfView(actorID)
    if actorID ~= self._userID then return end
    if not self._data then return end
    self._buffDatas = SL:GetMetaValue("ACTOR_BUFF_DATA", self._userID)
    self:UpdateBuffs()
end

function PCMainTeamMember:OnActorOutOfView(actorID)
    if actorID ~= self._userID then return end
    if not self._data then return end
    self._buffDatas = nil
    self:UpdateBuffs()
end


-----------------------------------BuffTip--------------------------------------

function PCMainTeamMember:OnBuffFocusIn(eventData)
    if not self._team then return end
    local cell = eventData.sender
    local index = FGUI:GetChildIndex(self._ui.List_buff, cell)
    local idx = index + 1
    local data = self._buffDatas[idx]
    if not data or not data.id then return end
    --
    local buffData = data
    if not data.config then
        buffData = SL:GetValue("ACTOR_BUFF_DATA_BY_ID", self._userID, data.id)
        if not buffData or not buffData.config then return end
    end
    if self._team then
        self._team:ShowBuffTip(self._userID, buffData, eventData)
    end
end

function PCMainTeamMember:OnBuffFocusOut(eventData)
    local cell = eventData.sender
    local index = FGUI:GetChildIndex(self._ui.List_buff, cell)
    local idx = index + 1
    local buffData = self._buffDatas[idx]
    if not buffData then return end
    if self._team then
        self._team:HideBuffTip(self._userID, buffData.id)
    end
end

-----------------------------------注册事件--------------------------------------
function PCMainTeamMember:RegisterEvent()
    if self._isRegister then return end
    self._isRegister = true
    local tag = "PCMainTeamMember_" .. self._ID
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_STATE_UPDATE, tag, handler(self, self.OnStateChange))
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_HPMP_UPDATE, tag, handler(self, self.OnHPMPChange))
    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, tag, handler(self, self.OnChangeScene))
    SL:RegisterLUAEvent(LUA_EVENT_AVATAR_CHANGE, tag, handler(self, self.OnAvatarChange))
    SL:RegisterLUAEvent(LUA_EVENT_AVATARFRAME_CHANGE, tag, handler(self, self.OnAvatarFrameChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_CUSTOMDATA, tag, handler(self, self.OnCustomDataChange))
    SL:RegisterLUAEvent(LUA_EVENT_BUFF_UPDATE, tag, handler(self, self.OnUpdateBuff))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, tag, handler(self, self.OnActorInOfView))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, tag, handler(self, self.OnActorOutOfView))
end

function PCMainTeamMember:RemoveEvent()
    if not self._isRegister then return end
    self._isRegister = false
    local tag = "PCMainTeamMember_" .. self._ID
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_STATE_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_HPMP_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_AVATAR_CHANGE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_AVATARFRAME_CHANGE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_CUSTOMDATA, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_BUFF_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, tag)
end


return PCMainTeamMember
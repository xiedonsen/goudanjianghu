local MainTeamMember2 = class("MainTeamMember2")
local ID = 0
local MAX_BUFF_SHOW = 7
function MainTeamMember2:ctor()
    ID = ID + 1
    self._ID = ID
end

function MainTeamMember2:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self._headData = {}
    self._buffItems = {}
    self._buffDatas = {}
end

function MainTeamMember2:Enter()
    self:RegisterEvent()
end

function MainTeamMember2:Refresh(data)
    if not data then return end
    if self._data == data then return end
    self._data = data
    self._userID = data.UserID
    self._hp = data.HP
    self._maxHp = data.MaxHP
    self:InitBuffs()
    self:InitView()
end

function MainTeamMember2:Exit()
    self:RemoveEvent()
end

function MainTeamMember2:Destroy()
    self._ui = nil	
end

----------------------------------------------------------------------------

function MainTeamMember2:InitBuffs()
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

function MainTeamMember2:InitView()
    if not self._data then return end
    FGUI:GTextField_setText(self._ui.Text_name, FGUIFunction:GetServerName(self._data.UserName or ""))
    FGUI:setVisible(self._ui.Img_leader, self._data.Rank == 1)
    self:UpdateState()
    self:UpdateHp()
    self:UpdateBuffs()
end

function MainTeamMember2:UpdateState()
    if not self._data then return end
    local ctl = FGUI:getController(self.component, "state")
    FGUI:GTextField_setText(self._ui.Text_level, self._data.Level)
    if self._data.Line ~= 1 then
        FGUI:setGrey(self.component, true)
        FGUI:Controller_setSelectedIndex(ctl, 2)
        return
    end
    local curMapId = SL:GetValue("MAP_ORIGIN_ID")
    local mapId = self._data.Map
    local mapStrs = string.split(mapId, "-")
    local mapId = mapStrs[1]
    local route = mapStrs[2]
    local isSameMap = self._data.Map == curMapId
    
    FGUI:setGrey(self.component, false)
    FGUI:Controller_setSelectedIndex(ctl, isSameMap and 0 or 1)
    if not isSameMap then
        local mapName = SL:GetValue("MAP_NAME", mapId)
        if route then
            mapName = mapName .. string.format(GET_STRING(40041004), route)
        end
        FGUI:GTextField_setText(self._ui.Text_map, mapName)
    end
end

function MainTeamMember2:UpdateHp()
    if not self._data then return end
    local hpPercent
    if (not self._maxHp) or (self._maxHp <= 0) then
        hpPercent = 100
    else
        hpPercent = 100 * self._hp / self._maxHp
    end
    FGUI:GProgressBar_setValue(self._ui.ProgressBar_hp, hpPercent)
end

function MainTeamMember2:UpdateBuffs(index)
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


function MainTeamMember2:OnMemberStateChange(data)
    if data.UserID ~= self._userID then return end
    if not self._data then return end
    self._data.Line = data.Line
    self._data.Map = data.Map
    self._data.Level = data.Level
    self:UpdateState()
end

function MainTeamMember2:OnMemberHPMPChange(data)
    if data.UserID ~= self._userID then return end
    if not self._data then return end
    if self._hp ~= data.HP or self._maxHp ~= data.MaxHP then
        self._hp = data.HP
        self._maxHp = data.MaxHP
        self:UpdateHp()
    end
end

function MainTeamMember2:OnChangeScene()
    self:UpdateState()
end

function MainTeamMember2:OnUpdateBuff(buffInfo)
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

function MainTeamMember2:OnActorInOfView(actorID)
    if actorID ~= self._userID then return end
    if not self._data then return end
    self._buffDatas = SL:GetMetaValue("ACTOR_BUFF_DATA", self._userID)
    self:UpdateBuffs()
end

function MainTeamMember2:OnActorOutOfView(actorID)
    if actorID ~= self._userID then return end
    if not self._data then return end
    table.clear(self._buffDatas)
    self:UpdateBuffs()
end

-----------------------------------注册事件--------------------------------------
function MainTeamMember2:RegisterEvent()
    local tag = "MainTeamMember2_" .. self._ID
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_STATE_UPDATE, tag, handler(self, self.OnMemberStateChange))
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_HPMP_UPDATE, tag, handler(self, self.OnMemberHPMPChange))
    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, tag, handler(self, self.OnChangeScene))
    SL:RegisterLUAEvent(LUA_EVENT_BUFF_UPDATE, tag, handler(self, self.OnUpdateBuff))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, tag, handler(self, self.OnActorInOfView))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, tag, handler(self, self.OnActorOutOfView))
end

function MainTeamMember2:RemoveEvent()
    local tag = "MainTeamMember2_" .. self._ID
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_STATE_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_HPMP_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_BUFF_UPDATE, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, tag)
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, tag)
end


return MainTeamMember2
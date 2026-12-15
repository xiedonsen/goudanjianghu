local BaseFGUILayout = requireFGUI("BaseFGUILayout")
-- local MainMiniMapEx = require("FGUILayer/Main/MainMiniMapEx")
local MainMiniMap = class("MainMiniMap", BaseFGUILayout)

local ACTOR_POS_Z_DEFAULT = 0
local ACTOR_POS_Z_MONSTER = 1
local ACTOR_POS_Z_PLAYER_N = 2
local ACTOR_POS_Z_PLAYER_G = 3
local ACTOR_POS_Z_PLAYER_E = 4

function MainMiniMap:Create()
    self._ui = FGUI:ui_delegate(FGUI:GetChild(self.component, "CompMIniMap"))
    self._mapUI = FGUI:ui_delegate(self._ui.Comp_Map)
    -- 强化全服弹窗（与 CompMIniMap 同级，挂在 MainMiniMap 根上）
    self._qhShowPanel = FGUI:GetChild(self.component, "QhShowPanel")
    if self._qhShowPanel then
        self._qhShowUI = FGUI:ui_delegate(self._qhShowPanel)
        FGUI:setVisible(self._qhShowPanel, false)
        if self._qhShowUI.btn_close then
            FGUI:setVisible(self._qhShowUI.btn_close, false)
            FGUI:setOnClickEvent(self._qhShowUI.btn_close, handler(self, self.FinishQhShow))
        end
        -- 狮子吼弹窗：点玩家名/「玩家名:」/头像 查详情（只绑这三个，不绑整页）
local function bindQhShowNameClick(node)
    if not node then
        return
    end
    FGUI:setTouchEnabled(node, true)
    FGUI:setOnClickEvent(node, handler(self, self.OnQhShowPlayerClickFromPanel))
end
bindQhShowNameClick(self._qhShowUI.hit_roleName)
bindQhShowNameClick(self._qhShowUI.n7)
self._qhShowClickData = nil
        self._qhShowQueue = {}
        self._qhShowPlaying = false
        self._qhShowHideTimer = nil
    end
    self._qhShowHomeX = 886
    self._qhShowHomeY = 73
    FGUI:setSortingOrder(self.component, FGUIDefine.MainOrder.Main)
    
    self._tracePoint = FGUIFunction:BindClass(self._mapUI.Node_tracePoint, "TracePoint/TracePointBox")
    self._tracePoint:Create("Main", "MiniMapTracePointItem", handler(self, self.CalcMiniMapPos), 15)
    
    self._actorPoints = {}
    self._actorCounts = {}
    self._actorPosIDs = {}
    
    self._npcPoints = {}
    self._linkPoints = {}
    self._teamPoints = {}
    
    self._limitSizeW, self._limitSizeH = FGUI:getSize(self._ui.Comp_Map)
    self._minimapW, self._minimapH = 0, 0
    self._sizeW = 1
    self._sizeH = 1
    self._offsetX = 0
    self._offsetY = 0
    self._mapAble = true
    self._loadSuccess = false
    
    self._myUid = SL:GetValue("USER_ID")
    
    self._updateActorMap = {}
    
    self:UpdateMiniMapSize()
    
    FGUI:setOnClickEvent(self._ui.Comp_Map, handler(self, self.OnOpenMiniMap))
    FGUI:setOnClickEvent(self._ui.Btn_route, handler(self, self.OnOpenMapRoute))
    FGUI:setOnClickEvent(self._ui.Btn_rank, handler(self, self.OnOpenRank))
    FGUI:setOnClickEvent(self._ui.Btn_setting, handler(self, self.OnOpenSetting))
    FGUI:setOnClickEvent(self._ui.btn_LoginSelect, handler(self, self.OnOpenLoginSelect))

    FGUI:GButton_setTitle(self._ui.btn_LoginSelect, tostring(SL:GetValue("SERVER_NAME")))
    
    FGUIFunction:AdaptNotch(self.component)
end

function MainMiniMap:Enter()
    self:RegisterEvent()
    GuideMain.GuideMiniMap = self
    
    self:UpdateMapData()
    
    self._tracePoint:Enter()
    self:UpdateMiniMap()
    self:UpdateMapState()
    self:UpdateMapName()
    self:UpdatePlayerPos()
    self:UpdateFindPath()
    self:UpdatePlayerRotate()
    self:UpdateMapRoute()
    
    self:InitActorPoints()
    self:UpdateMapPoints()
end

function MainMiniMap:Exit()
    self._tracePoint:Exit()
    self:RemoveEvent()
    GuideMain.GuideMiniMap = ""
    table.clear(self._updateActorMap)
    if self._updateTimer then
        SL:UnSchedule(self._updateTimer)
        self._updateTimer = nil
    end
    if self.scheduleId then
        SL:UnSchedule(self.scheduleId)
        self.scheduleId = nil
    end
    if self._qhShowHideTimer then
        SL:UnSchedule(self._qhShowHideTimer)
        self._qhShowHideTimer = nil
    end
    self._qhShowQueue = {}
    self._qhShowPlaying = false
end

function MainMiniMap:Destroy()
    self._tracePoint:Destroy()
    self._ui = nil
    Pool.Destroy("Main", "MiniMapPoint", false)
end


--------------------------------------------------------

function MainMiniMap:UpdatePointsTimer()
    if self._mapAble then
        if not self._updateTimer then
            self._updateTimer = SL:Schedule(handler(self, self.UpdateActorPoints), 0.1)
        end
    else
        if self._updateTimer then
            SL:UnSchedule(self._updateTimer)
            self._updateTimer = nil
        end
    end
end

function MainMiniMap:UpdateMapData()
    local offset = SL:GetValue("MINIMAP_OFFSET")
    self._offsetX = offset[1]
    self._offsetY = offset[2]
    self._mapAble = SL:GetValue("MINIMAP_ABLE")
    FGUI:setVisible(self._ui.Comp_Map, self._mapAble)
    self:UpdatePointsTimer()
end

function MainMiniMap:UpdateMapState()
    local Text_state = self._ui.Text_state
    local route = SL:GetValue("MAP_ROUTE_IDX") or 1
    if SL:GetValue("MAP_IS_IN_SAFE_AREA") then
        FGUI:GTextField_setText(Text_state, string.format(GET_STRING(40040016), route))
        FGUI:GTextField_setColor(Text_state, "#00ff00")
    else
        FGUI:GTextField_setText(Text_state, string.format(GET_STRING(40040017), route))
        FGUI:GTextField_setColor(Text_state, "#ff0000")
    end
end

function MainMiniMap:UpdateMapName()
    FGUI:GTextField_setText(self._ui.Text_mapName, SL:GetValue("MAP_NAME") or "404")
end

function MainMiniMap:UpdateMapRoute()
    local lines = SL:GetValue("MAP_INFO_ROUTES", SL:GetValue("MAP_ID"))
    
    local ctl = FGUI:getController(self._ui.nativeUI, "showRoute")
    FGUI:Controller_setSelectedIndex(ctl, lines and 0 or 1)
    
    self:UpdateMapState()
end

function MainMiniMap:UpdatePlayerPos()
    local x, y = SL:GetValue("MAP_PLAYER_POS")
    local mapX = math.floor(x)
    local mapY = math.floor(y)
    FGUI:GTextField_setText(self._ui.Text_pos, string.format("%s:%s", mapX, mapY))
    self:UpdateMiniMapPos()
end

function MainMiniMap:UpdateMiniMap(x, y)
    if not self._mapAble then return end
    local path = SL:GetValue("MINIMAP_FILE")
    if self._currentPath == path then
        self:UpdateMiniMapPos(x, y)
        return
    end
    
    self._currentPath = path
    self._loadSuccess = false
    FGUI:GLoader_setUrl(self._mapUI.Loader_map,"")
    FGUI:GLoader_setUrl(self._mapUI.Loader_map, path, function(result)
        if not result then return end
        self._loadSuccess = true
        self:UpdateMiniMapSize()
    end)
end

function MainMiniMap:UpdateMiniMapSize()
    if self._loadSuccess then
        self._minimapW, self._minimapH = FGUI:getSize(self._mapUI.Loader_map)
        local mapCameraSize = SL:GetValue("MINIMAP_CAMERA_SIZE")
        self._sizeW = self._minimapW / self._minimapH * mapCameraSize
        self._sizeH = mapCameraSize
    else
        self._minimapW, self._minimapH = 1000, 1000
        self._sizeW, self._sizeH = 400, 400
    end
    --位置计算变化,重置下所有点的显示位置
    self:UpdateMiniMapPos()
    self:UpdateMapPoints()
    self:ClearActorPoints()
    self:UpdateActorPoints()
    self._tracePoint:UpdateMapPoints()
end


function MainMiniMap:UpdateMiniMapPos(x, y)
    if not self._mapAble then return false end
    local worldX, worldZ
    if x and y then
        worldX = x
        worldZ = y
    else
        worldX, worldZ = SL:GetValue("MAP_PLAYER_POS")
    end
    
    -- calc MiniMap
    local minimapX = -worldX / self._sizeW * self._minimapW
    local minimapY = -worldZ / self._sizeH * self._minimapH
    minimapX = minimapX + self._limitSizeW/2 + self._offsetX / self._sizeW * self._minimapW
    minimapY = -self._minimapH - minimapY + self._limitSizeH/2 - self._offsetY / self._sizeH * self._minimapH
    minimapX = math.max(minimapX, -(self._minimapW - self._limitSizeW))
    minimapX = math.min(minimapX, 0)
    minimapY = math.max(minimapY, -(self._minimapH - self._limitSizeH))
    minimapY = math.min(minimapY, 0)
    FGUI:setPosition(self._mapUI.Group_map, minimapX, minimapY)
    
    -- calc PlayerPos
    local targetX, targetY = self:CalcMainPlayerMiniMapPos(worldX, worldZ)
    FGUI:setPosition(self._mapUI.Image_player, targetX, targetY)
    
    self._tracePoint:UpdateSquareLimitSize()
end

----------------------------------Point-----------------------------------------


function MainMiniMap:InitActorPoints()
    if not self._mapAble then return end
    local playerList, nPlayer = SL:GetValue("FIND_IN_VIEW_PLAYER_LIST")
    for i = 1, nPlayer do
        self:UpdatePlayerPoint(playerList[i])
    end
    local monsterList, nMonster = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST", true, true)
    for i = 1, nMonster do
        self:UpdateMonsterPoint(monsterList[i])
    end
end

function MainMiniMap:UpdatePlayerPoint(actorId)
    if self._myUid == actorId then
        self:UpdatePlayerPos()
        self:UpdateMiniMap()
        return
    end
    if SL:GetValue("TEAM_IS_MEMBER", actorId) then
        self:UpdateTeamMemberPoint(actorId)
        return
    end
    
    local styleIdx = 0
    local z
    local goodEvil = SL:GetValue("ACTOR_GOODEVILID", actorId)
    if goodEvil == SLDefine.GOODEVIL_TYPE.GOOD then
        z = ACTOR_POS_Z_PLAYER_G
        styleIdx = 5
    elseif goodEvil == SLDefine.GOODEVIL_TYPE.EVIL then
        z = ACTOR_POS_Z_PLAYER_E
        styleIdx = 6
    else
        z = ACTOR_POS_Z_PLAYER_N
        styleIdx = 7
    end
    
    local oldPosID = self._actorPosIDs[actorId]
    local newPosID = self:GetActorPointPosID(actorId, z)
    if oldPosID == newPosID then return end--位置未变动
    self:RmvActorPoint(actorId)
    if not self._mapAble then return end
    if newPosID ~= 0 then
        self:AddActorPoint(actorId, styleIdx, newPosID)
    end
end

function MainMiniMap:UpdateMonsterPoint(actorId)
    local config_id = SL:GetValue("ACTOR_TYPE_INDEX", actorId)
    if SL:GetValue("MONSTER_IS_HIDE_POINT", config_id) then return end
    
    local oldPosID = self._actorPosIDs[actorId]
    local newPosID = self:GetActorPointPosID(actorId, ACTOR_POS_Z_MONSTER)
    if oldPosID == newPosID then return end--位置未变动
    self:RmvActorPoint(actorId)
    
    -- 自己的宝宝不显示
    if SL:GetValue("ACTOR_MASTER_ID", actorId) == self._myUid then return end
    if not self._mapAble then return end
    
    if newPosID ~= 0 then
        self:AddActorPoint(actorId, 1, newPosID)
    end
end

function MainMiniMap:UpdateActorPoint(actorId)
    if SL:GetValue("ACTOR_IS_MONSTER", actorId) then
        self:UpdateMonsterPoint(actorId)
    elseif SL:GetValue("ACTOR_IS_PLAYER", actorId) then
        self:UpdatePlayerPoint(actorId)
    end
end

function MainMiniMap:ClearActorPoints()
    table.clear(self._actorCounts)
    table.clear(self._actorPosIDs)
    for posID, actorPoint in pairs(self._actorPoints) do
        Pool.Release("Main", "MiniMapPoint", actorPoint, false)
    end
    table.clear(self._actorPoints)
    for actorId, actorPoint in pairs(self._teamPoints) do
        Pool.Release("Main", "MiniMapPoint", actorPoint, false)
    end
    table.clear(self._teamPoints)
end

function MainMiniMap:AddActorPoint(actorId, styleIdx, posID)
    posID = posID or self:GetActorPointPosID(actorId)
    local actorPoint = self._actorPoints[posID]
    if actorPoint then
        local count = self._actorCounts[posID]
        if not count then
            self._actorCounts[posID] = 1
        else
            self._actorCounts[posID] = count + 1
        end
        self._actorPosIDs[actorId] = posID
    else
        actorPoint = Pool.Get("Main", "MiniMapPoint", self._mapUI.Node_actors)
        self._actorCounts[posID] = 1
        self._actorPosIDs[actorId] = posID
        self._actorPoints[posID] = actorPoint
        self:UpdateActorPointState(actorPoint, styleIdx)
        self:UpdateActorPointPosition(actorId, actorPoint)
    end
end

function MainMiniMap:RmvActorPoint(actorId)
    local posID = self._actorPosIDs[actorId]
    if not posID then return end
    self._actorPosIDs[actorId] = nil
    local count = self._actorCounts[posID]
    if not count then return end
    count = count - 1
    self._actorCounts[posID] = count
    if count > 0 then return end
    self._actorCounts[posID] = nil
    local actorPoint = self._actorPoints[posID]
    if not actorPoint then return end
    FGUI:setPosition(actorPoint, -5000, -5000)
    self._actorPoints[posID] = nil
    Pool.Release("Main", "MiniMapPoint", actorPoint, false)
end

function MainMiniMap:UpdateTeamMemberPoint(actorId)
    local actorPoint = self._teamPoints[actorId]
    if not actorPoint then
        self:AddTeamMemberPoint(actorId)
        return
    end
    self:UpdateActorPointPosition(actorId, actorPoint)
    self:UpdateActorRotate(actorId, actorPoint)
end

function MainMiniMap:AddTeamMemberPoint(actorId)
    local actorPoint = self._teamPoints[actorId]
    if actorPoint then return end
    actorPoint = Pool.Get("Main", "MiniMapPoint", self._mapUI.Node_team)
    self._teamPoints[actorId] = actorPoint
    self:UpdateActorPointState(actorPoint, 4)
    self:UpdateActorPointPosition(actorId, actorPoint)
    self:UpdateActorRotate(actorId, actorPoint)
end

function MainMiniMap:RmvTeamMemberPoint(actorId)
    local actorPoint = self._teamPoints[actorId]
    if not actorPoint then return end
    self._teamPoints[actorId] = nil
    FGUI:setRotation(actorPoint, 0)
    FGUI:setPosition(actorPoint, -5000, -5000)
    Pool.Release("Main", "MiniMapPoint", actorPoint, false)
end

function MainMiniMap:UpdateActorPointState(actorPoint, styleIdx)
    local controller = FGUI:getController(actorPoint, "style")
    FGUI:Controller_setSelectedIndex(controller, styleIdx)
end

function MainMiniMap:UpdateActorPointPosition(actorId, actorPoint)
    local mapX = SL:GetValue("ACTOR_MAP_X", actorId)
    local mapY = SL:GetValue("ACTOR_MAP_Z", actorId)
    local miniMapPosX, miniMapPosY = self:CalcMiniMapPos(mapX, mapY)
    FGUI:setPosition(actorPoint, miniMapPosX, miniMapPosY)
end

function MainMiniMap:GetActorPointPosID(actorId, z)
    local px = SL:GetValue("ACTOR_MAP_X", actorId)
    local py = SL:GetValue("ACTOR_MAP_Z", actorId)
    if px == 0 and py == 0 then return 0 end
    if not z then 
        if SL:GetValue("ACTOR_IS_PLAYER", actorId) then
            local goodEvil = SL:GetValue("ACTOR_GOODEVILID", actorId)
            if goodEvil == SLDefine.GOODEVIL_TYPE.GOOD then
                z = ACTOR_POS_Z_PLAYER_G
            elseif goodEvil == SLDefine.GOODEVIL_TYPE.EVIL then
                z = ACTOR_POS_Z_PLAYER_E
            else
                z = ACTOR_POS_Z_PLAYER_N
            end
        elseif SL:GetValue("ACTOR_IS_MONSTER", actorId) then
            z = ACTOR_POS_Z_MONSTER
        else
            z = ACTOR_POS_Z_DEFAULT
        end
    end
    local posID = z * 10000000000 + py * 65536 + px
    return posID
end

function MainMiniMap:UpdateMapPoints()
    self:ClearPoints(self._npcPoints)
    self:ClearPoints(self._linkPoints)
    
    if not self._mapAble then return end
    
    local mapId = SL:GetValue("MAP_ID")
    if not mapId then return end
    
    --npc
    local list = SL:GetValue("NPC_LIST", mapId)
    local idx = 0
    for k, v in pairs(list) do
        if v and not SL:GetValue("NPC_IS_HIDE_POINT", v.ID) then
            idx = idx + 1
            local x, y = self:CalcMiniMapPos(v.X, v.Y)
            local actorPoint = Pool.Get("Main", "MiniMapPoint", self._mapUI.Node_npc)
            FGUI:setPosition(actorPoint, x, y)
            self:UpdateActorPointState(actorPoint, 3)
            self._npcPoints[idx] = actorPoint
        end
    end
    
    -----------------------------------------------------------------------------
    --link
    local idx = 0
    local createLinkPoint = function(posStr)
        if not posStr then return end
        local posInfo = string.split(posStr, "#")
        if not posInfo then return end
        local x = posInfo[1] and tonumber(posInfo[1]) or nil
        local y = posInfo[2] and tonumber(posInfo[2]) or nil
        if x and y then
            local x, y = self:CalcMiniMapPos(x, y)
            local actorPoint = Pool.Get("Main", "MiniMapPoint", self._mapUI.Node_link)
            FGUI:setPosition(actorPoint, x, y)
            self:UpdateActorPointState(actorPoint, 2)
            self._linkPoints[idx] = actorPoint
        end
    end
    --mapFrom
    local list = SL:GetValue("LINK_POINTS_MAPFROM", mapId)
    for k, v in pairs(list) do
        if v and not SL:GetValue("LINK_IS_HIDE_POINT", v.ID) then
            idx = idx + 1
            local posStr = v.PosiFrom
            createLinkPoint(posStr)
        end
    end
    --mapTo
    local list = SL:GetValue("LINK_POINTS_MAPTO", mapId)
    for k, v in pairs(list) do
        if v and not SL:GetValue("LINK_IS_HIDE_POINT", v.ID) then
            idx = idx + 1
            local posStr = v.PosiTo
            createLinkPoint(posStr)
        end
    end
end

function MainMiniMap:ClearPoints(points)
    local cells = points
    if #cells <= 0 then return end
    for k, cell in pairs(cells) do
        FGUI:setPosition(cell, -5000, -5000)
        Pool.Release("Main", "MiniMapPoint", cell, false)
    end
    table.clear(points)
end

function MainMiniMap:CalcMainPlayerMiniMapPos(x, y)
    local targetX   = self._limitSizeW/2
    local targetY   = self._limitSizeH/2
    local minimapX, minimapY = self:CalcMiniMapPos(x, y)
    
    -- 校正X
    if minimapX < self._limitSizeW/2 then
        targetX = minimapX
    elseif minimapX > self._minimapW - self._limitSizeW/2 then
        targetX = self._limitSizeW - (self._minimapW - minimapX)
    end
    
    -- 校正Y
    if minimapY < self._limitSizeH/2 then
        targetY = minimapY
    elseif minimapY > self._minimapH - self._limitSizeH/2 then
        targetY = self._limitSizeH - (self._minimapH - minimapY)
    end
    return targetX, targetY
end

function MainMiniMap:CalcMiniMapPos(actorX, actorZ)
    local minimapX  = (actorX - self._offsetX) / self._sizeW * self._minimapW
    local minimapY  = self._minimapH - (actorZ - self._offsetY) / self._sizeH * self._minimapH
    return minimapX, minimapY
end

function MainMiniMap:UpdatePlayerRotate(dir)
    FGUI:setRotation(self._mapUI.Image_player, (dir or SL:GetValue("ROTATION")) + 90)
end

function MainMiniMap:UpdateActorRotate(actorId, actorPoint)
    local r = SL:GetValue("ACTOR_DIR", actorId) or 0
    FGUI:setRotation(actorPoint, r + 90)
end

local MAX_UPDATE_ACTOR = 10 --每次最大更新数量
function MainMiniMap:UpdateActorPoints()
    if not self._mapAble then return end
    local map = self._updateActorMap
    for actorId, actorPoint in pairs(self._teamPoints) do
        map[actorId] = true
        self:UpdateTeamMemberPoint(actorId)
    end
    local playerList, nPlayer = SL:GetValue("FIND_IN_VIEW_PLAYER_LIST")
    local monsterList, nMonster = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST", true, true)
    local count = 0
    for i = 1, nPlayer do
        local actorId = playerList[i]
        if not map[actorId] then
            map[actorId] = true
            count = count + 1
            self:UpdatePlayerPoint(actorId)
            if count > MAX_UPDATE_ACTOR then return end
        end
    end
    for i = 1, nMonster do
        local actorId = monsterList[i]
        if not map[actorId] then
            map[actorId] = true
            count = count + 1
            self:UpdateMonsterPoint(actorId)
            if count > MAX_UPDATE_ACTOR then return end
        end
    end
    table.clear(map)
end

----------------------------------------寻路-------------------------------------
function MainMiniMap:UpdateFindPath()
    local size = SL:GetValue("MAP_PATH_SIZE")
    if size >= 1 then
        self:FindPathBegin()
    else
        self:FindPathEnd()
    end
end

function MainMiniMap:FindPathBegin()
    local moveType = SL:GetValue("MAP_CURRENT_MOVE_TYPE")
    if moveType == SLDefine.INPUT_MOVETYPE.INPUT_MOVE_TYPE_AUTOMOVE or 
    moveType == SLDefine.INPUT_MOVETYPE.INPUT_MOVE_TYPE_AFK or
    moveType == SLDefine.INPUT_MOVETYPE.INPUT_MOVE_TYPE_OTHER then
        if self.scheduleId == nil then
            self.scheduleId = SL:Schedule(function()
                self:ShowFindPathLine()
            end, 0.2)
        end
    end
end

function MainMiniMap:ShowFindPathLine()
    local points = SL:GetValue("MAP_PATH_POINTS")
    local size = SL:GetValue("MAP_PATH_SIZE")
    local playerX, playerZ = SL:GetValue("MAP_PLAYER_POS")
    local pathIdx = SL:GetValue("MAP_CURRENT_PATH_INDEX")
    if size >= 1 then
        local t = {}
        local len = 0
        local x = 0
        local y = 0
        for i = size, pathIdx - 1, -1 do
            local p = points[i]
            if p then
                x, y = self:CalcMiniMapPos(p.x, p.z)
                t[len + 1] = x
                t[len + 2] = y
                len = len + 2
            end
        end
        local x, y = self:CalcMiniMapPos(playerX, playerZ)
        t[len + 1] = x
        t[len + 2] = y
        len = len + 2
        FGUI:GComponent_DrawLine(self._mapUI.Node_line, "ui://Main/point_green", 8, t)
        -- end
    end
end

function MainMiniMap:FindPathEnd()
    local size = SL:GetValue("MAP_PATH_SIZE")
    if size <= 0 then
        FGUI:GComponent_ClearLine(self._mapUI.Node_line)
    end
    if self.scheduleId then
        SL:UnSchedule(self.scheduleId)
        self.scheduleId = nil
    end
end

---------------------------------------------------

function MainMiniMap:OnOpenMiniMap()
    FGUI:Open("MiniMap", "MiniMapPanel")
end

function MainMiniMap:OnOpenMapRoute()
    FGUI:Open("MapRoute", "MapRoutePanel")
end

function MainMiniMap:OnOpenRank()
    FGUI:Open("Rank", "RankPanel")
end

function MainMiniMap:OnOpenSetting()
    FGUI:Open("Setting", "SettingPanel")
end

function MainMiniMap:OnOpenLoginSelect()
   -- FGUI:Open("LoginSelectLine", "LoginSelectLinePanel")
end

function MainMiniMap:OnChangeMap(data)
    local x = data and data.x or nil
    local z = data and data.z or nil
    self:UpdateMapData()
    
    self:UpdateMapState()
    self:UpdateMapName()
    self:UpdatePlayerPos()
    self:UpdateMiniMap(x, z)
    self:UpdateFindPath()
    self:UpdateMapRoute()
    
    self:InitActorPoints()
    self:UpdateMapPoints()
end

function MainMiniMap:OnPlayerAction(actorID, act)
    if SL:CheckIsMoveAction(act) then
        self:UpdatePlayerPos()
        self:UpdateMiniMapPos()
    end
end

function MainMiniMap:OnActorInOfView(actorId)
    if SL:GetValue("ACTOR_IS_MONSTER", actorId) then
        self:UpdateMonsterPoint(actorId)
    elseif SL:GetValue("ACTOR_IS_PLAYER", actorId) then
        self:UpdatePlayerPoint(actorId)
    end
end
function MainMiniMap:OnActorOutOfView(actorId)
    if SL:GetValue("ACTOR_IS_MONSTER", actorId) then
        self:RmvActorPoint(actorId)
    elseif SL:GetValue("ACTOR_IS_PLAYER", actorId) then
        if SL:GetValue("TEAM_IS_MEMBER", actorId) then
            self:RmvTeamMemberPoint(actorId)
        end
        self:RmvActorPoint(actorId)
    end
end
function MainMiniMap:OnMonsterDie(actorId)
    self:RmvActorPoint(actorId)
end
function MainMiniMap:OnMonsterRevive(actorId)
    self:UpdateMonsterPoint(actorId)
end

function MainMiniMap:OnTeamMemberUpdate()
    local memberList = SL:GetValue("TEAM_MEMBER_LIST")
    local memberMap = {}
    for k, v in pairs(memberList) do
        if v.UserID ~= self._myUid then
            memberMap[v.UserID] = true
        end
    end
    for userId, point in pairs(self._teamPoints) do
        if not memberMap[userId] then
            self:RmvTeamMemberPoint(userId)
            self:UpdateActorPoint(userId)
        end
    end
    for userId, v in pairs(memberMap) do
        if SL:GetValue("ACTOR_IN_VIEW", userId) then
            self:RmvActorPoint(userId)
            self:AddTeamMemberPoint(userId)
        end
    end
end

local itemList = {
    -- 289	万寿阁地图
    -- 290	无天阁地图
    -- 291	渊竹林地图
    -- 292	竹火林地图
    -- 293	地灵洞地图
    -- 294	血魔洞地图
    -- 413	南明洞地图
    [501002]=289,
    [502002]=289,
    [503002]=289,
    [401002]=290,
    [402002]=290,
    [403002]=290,
    [601002]=291,
    [701002]=292,
    [170122]=293,
    [180122]=293,
    [190122]=293,
    [140122]=294,
    [150122]=294,
    [160122]=294,
    [200102]=413
}

-- 全服/分线弹窗：入队，重复则排队
function MainMiniMap:OnQhShow(data)
    if not data or not self._qhShowPanel or not self._qhShowUI then
        return
    end
    -- 掉落弹窗也走设置里的「隐藏掉落播报」
    if data.msgid == "掉落全服弹窗" then
        local SettingDropAnnounceUtil = require("FGUILayout/Setting/SettingDropAnnounceUtil")
        if SettingDropAnnounceUtil.ShouldHideDropAnnounce(data.RoleEventTxt) then
            return
        end
    end
    self._qhShowQueue = self._qhShowQueue or {}
    table.insert(self._qhShowQueue, data)
    self:TryShowNextQhShow()
end

function MainMiniMap:TryShowNextQhShow()
    if self._qhShowPlaying then
        return
    end
    if not self._qhShowQueue or #self._qhShowQueue == 0 then
        return
    end
    local data = table.remove(self._qhShowQueue, 1)
    self:ShowQhShowNow(data)
end
-- 弹窗挂到 Notice 根节点最上层（压在横幅 Node_system 上面）
function MainMiniMap:LiftQhShowAboveBanner()
    if not self._qhShowPanel then
        return
    end
    local notice = QhShowNoticeBridge and QhShowNoticeBridge.noticePanel
    if not notice or not notice.component then
        return
    end
    if FGUI:GetParent(self._qhShowPanel) == notice.component then
        return
    end
    local hx = self._qhShowHomeX or 886
    local hy = self._qhShowHomeY or 38
    local wx, wy = FGUI:LocalToWorld(self.component, hx, hy)
    FGUI:AddChild(notice.component, self._qhShowPanel)
    FGUI:setPosition(self._qhShowPanel, wx, wy)
    FGUI:setSortingOrder(self._qhShowPanel, 9999)
end

-- 弹窗挂回 MainMiniMap 原位
function MainMiniMap:RestoreQhShowPanelHome()
    if not self._qhShowPanel or not self.component then
        return
    end
    if FGUI:GetParent(self._qhShowPanel) == self.component then
        return
    end
    FGUI:AddChild(self.component, self._qhShowPanel)
    FGUI:setPosition(self._qhShowPanel, self._qhShowHomeX or 886, self._qhShowHomeY or 38)
end
function MainMiniMap:FinishQhShow()
    self:RestoreQhShowPanelHome()
    self._qhShowPlaying = false
    self._qhShowClickData = nil
    -- 避免 30 秒到了又 UnSchedule 同一定时器报错
    local timerId = self._qhShowHideTimer
    self._qhShowHideTimer = nil
    if timerId then
        pcall(function()
            SL:UnSchedule(timerId)
        end)
    end
    local trans = FGUI:GetTransition(self.component, "t0")
    if trans then
        FGUI:Transition_stop(trans)
    end
    if self._qhShowUI and self._qhShowUI.btn_close then
        FGUI:setVisible(self._qhShowUI.btn_close, false)
    end
    if self._qhShowPanel then
        FGUI:setVisible(self._qhShowPanel, false)
    end
    self:TryShowNextQhShow()
end
-- 狮子吼弹窗：Create 里绑定的点击入口
function MainMiniMap:OnQhShowPlayerClickFromPanel()
    if not self._qhShowClickData then
        return
    end
    self:OnQhShowPlayerClick(self._qhShowClickData)
end

-- 狮子吼弹窗：点击玩家名/头像查看详情
function MainMiniMap:OnQhShowPlayerClick(data)
    if not data or not data.userId then
        return
    end
    local userId = tonumber(data.userId)
    if not userId then
        return
    end
    if userId == SL:GetValue("USER_ID") then
        return
    end
    FGUIFunction:RequestPlayerDataAndSetTipType({
        targetId = userId,
        targetName = data.roleName or "",
        TipsType = SL:GetValue("DOCKTYPE_NENUM").Func_Near_Player,
        Level = data.level or 1,
        Job = data.job or 0,
        Sex = data.sex or 0,
        AvatarID = data.avatarId or 0,
        FrameID = data.photoframeId or 0,
    })
end

function MainMiniMap:ShowQhShowNow(data)
    self._qhShowPlaying = true
    local roleName = data.roleName or ""
    local eventTxt = data.RoleEventTxt or ""
    local title = data.panelTitle or "江湖急报"
    local duration = tonumber(data.duration) or 0

    if self._qhShowUI.n6 then
        FGUI:GTextField_setText(self._qhShowUI.n6, title)
    end
    if self._qhShowUI.RoleNameTxt then
        FGUI:GTextField_setText(self._qhShowUI.RoleNameTxt, roleName)
    end
    if self._qhShowUI.RoleEventTxt then
        FGUI:GTextField_setText(self._qhShowUI.RoleEventTxt, eventTxt)
    end

-- 狮子吼、掉落弹窗可点名字/头像查详情；强化播报不记录
local canClickPlayer = data.userId and (duration > 0 or data.msgid == "掉落全服弹窗")
if canClickPlayer then
    self._qhShowClickData = data
else
    self._qhShowClickData = nil
end

    FGUI:setVisible(self._qhShowPanel, true)
    -- 只有狮子吼（30秒）显示关闭按钮；强化播报不显示
    if self._qhShowUI and self._qhShowUI.btn_close then
        FGUI:setVisible(self._qhShowUI.btn_close, duration > 0)
    end
    local trans = FGUI:GetTransition(self.component, "t0")

    if duration > 0 then
        -- 狮子吼：先播 t0 滑入，再挂 Notice，固定 30 秒（关闭仍直接消失）
        self:RestoreQhShowPanelHome()
        if trans then
            FGUI:Transition_stop(trans)
            FGUI:setPosition(self._qhShowPanel, 1346, self._qhShowHomeY or 73)
            FGUI:Transition_play(trans, function()
                self:LiftQhShowAboveBanner()
                self._qhShowHideTimer = SL:ScheduleOnce(function()
                    self._qhShowHideTimer = nil
                    self:FinishQhShow()
                end, duration)
            end, 1, 0, 0, 0.25)
        else
            FGUI:setPosition(self._qhShowPanel, self._qhShowHomeX or 886, self._qhShowHomeY or 38)
            self:LiftQhShowAboveBanner()
            self._qhShowHideTimer = SL:ScheduleOnce(function()
                self._qhShowHideTimer = nil
                self:FinishQhShow()
            end, duration)
        end
    else
        -- 强化播报：仍用原 t0 动画
        if not trans then
            self:FinishQhShow()
            return
        end
        FGUI:Transition_stop(trans)
        FGUI:Transition_play(trans, function()
            self:FinishQhShow()
        end)
    end
end

-- 小地图消失判断
-- function MainMiniMap:isShowMap()
-- 	local mapID = tonumber(SL:GetValue("MAP_ID"))
-- 	if itemList[mapID] and self._ui.mapInner then
-- 		local itemNum = SL:GetValue("ITEMCOUNT", itemList[mapID]) or 0 
-- 		if itemNum == 0 then
-- 			FGUI:setVisible(self._ui.mapInner,false)
-- 		else
-- 			FGUI:setVisible(self._ui.mapInner,true)
-- 		end
--     elseif self._ui.mapInner then
--         FGUI:setVisible(self._ui.mapInner,true)
-- 	end
-- end
function MainMiniMap:isShowMap()
    if self._ui.mapInner then
        FGUI:setVisible(self._ui.mapInner, true)
    end
end
-----------------------------------注册事件--------------------------------------
function MainMiniMap:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_MAP_STATE_CHANGE, "MainMiniMap", handler(self, self.UpdateMapState))
    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainMiniMap", handler(self, self.OnChangeMap))
    SL:RegisterLUAEvent(LUA_EVENT_FIND_PATH_BEGAIN, "MainMiniMap", handler(self, self.FindPathBegin))
    SL:RegisterLUAEvent(LUA_EVENT_FIND_PATH_EMD, "MainMiniMap", handler(self, self.FindPathEnd))
    
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_DIRECTION_CHANGE, "MainMiniMap", handler(self, self.UpdatePlayerRotate))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "MainMiniMap", handler(self, self.UpdatePlayerPos))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "MainMiniMap", handler(self, self.OnPlayerAction))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "MainMiniMap", handler(self, self.OnPlayerAction))
    
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, "MainMiniMap", handler(self, self.OnActorInOfView))
    SL:RegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, "MainMiniMap", handler(self, self.OnActorOutOfView))
    SL:RegisterLUAEvent(LUA_EVENT_MONSTER_DIE, "MainMiniMap", handler(self, self.OnMonsterDie))
    SL:RegisterLUAEvent(LUA_EVENT_MONSTER_REVIVE, "MainMiniMap", handler(self, self.OnMonsterRevive))
    
    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "MainMiniMap", handler(self, self.OnTeamMemberUpdate))
    
    SL:RegisterLUAEvent(LUA_EVENT_SCENE_LOAD_END,"MainMiniMap",handler(self, self.isShowMap))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_INIT,"MainMiniMap", handler(self, self.isShowMap))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_CHANGE_DELAY,"MainMiniMap",handler(self, self.isShowMap))

    SL:RegisterLUAEvent("LUA_EVENT_QH_SHOW", "MainMiniMap", handler(self, self.OnQhShow))
end

function MainMiniMap:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_MAP_STATE_CHANGE, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_FIND_PATH_BEGAIN, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_FIND_PATH_EMD, "MainMiniMap")
    
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_DIRECTION_CHANGE, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "MainMiniMap")
    
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_IN_OF_VIEW, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_ACTOR_OUT_OF_VIEW, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_MONSTER_DIE, "MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_MONSTER_REVIVE, "MainMiniMap")
    
    SL:UnRegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "MainMiniMap")
    
    SL:UnRegisterLUAEvent(LUA_EVENT_SCENE_LOAD_END,"MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_INIT,"MainMiniMap")
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_CHANGE_DELAY,"MainMiniMap")

    SL:UnRegisterLUAEvent("LUA_EVENT_QH_SHOW", "MainMiniMap")
end


return MainMiniMap
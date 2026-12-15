AutoFindTarget = class("AutoFindTarget")

local function squLen(x, y)
    return x * x + y * y
end

function AutoFindTarget.main()
    AutoFindTarget:Init()
end

function AutoFindTarget:Init()
    self._IgnoreMonsters = {}
    self._IgnorePlayers = {}
    self._SortPlayers = {}
    
    SL:RegisterLUAEvent(LUA_EVENT_SETTING_INIT, "AutoFindTarget", handler(self, self.OnSettingInit))
    SL:RegisterLUAEvent(LUA_EVENT_SETTING_CAHNGE, "AutoFindTarget", handler(self, self.OnSettingChange))
end

function AutoFindTarget:OnSettingInit()
    self:ChangeIgnoreMonsters()
    self:ChangeIgnorePlayers()
    self:ChangeSortPlayers()
end

function AutoFindTarget:OnSettingChange(id, value)
    if id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_MONSTER then
        self:ChangeIgnoreMonsters()
    elseif id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_IGINORE_PLAYERS then
        self:ChangeIgnorePlayers()
    elseif id == SLDefine.SETTINGID.SETTING_IDX_AUTO_FIGHT_SORT_PLAYERS then
        self:ChangeSortPlayers()
    end
end
function AutoFindTarget:FindTarget(range, findFriend, isAFK)
    self._targetVec = self._targetVec or {}
    
    local targetID = nil
    self._targetVecCount = 0
    self._range = range
    self._findFriend = findFriend
    self._isAFK = isAFK
    
    local findTargetMode = SL:GetValue("SETTING_FIND_TARGET_MODE")
    if findTargetMode == SLDefine.FIND_TARGET_MODE.PRIORITY_MONSTER then--优先怪物
        self:FindMonster()
        if self._targetVecCount == 0 then
            self:FindPlayer()
            targetID = self:FindSortPlayer()
        end

        if not targetID then 
            targetID = self:FindNearestTarget()
        end
    elseif findTargetMode == SLDefine.FIND_TARGET_MODE.PRIORITY_PLAYER then--优先玩家
        self:FindPlayer()
        targetID = self:FindSortPlayer()

        if self._targetVecCount == 0 then
            self:FindMonster()
        end

        if not targetID then 
            targetID = self:FindNearestTarget()
        end
    elseif findTargetMode == SLDefine.FIND_TARGET_MODE.ONLY_PLAYER then --只找玩家
        self:FindPlayer()
        targetID = self:FindSortPlayer()
        if not targetID then 
            targetID = self:FindNearestTarget()
        end
    elseif findTargetMode == SLDefine.FIND_TARGET_MODE.ONLY_MONSTER then --只找怪物
        self:FindMonster()
        targetID = self:FindNearestTarget()
    end

    if targetID then
        SL:SetValue("SELECT_TARGET_ID", targetID, SLDefine.SELECT_TARGET.SYSTEM)
        SL:SetValue("SELECT_GAIN_TARGET_ID", targetID)
    end
end

function AutoFindTarget:FindNearestTarget()
    if self._targetVecCount == 0 then
        return nil
    end

    local cost = SLDefine.MAX_CONST
    local pX,pZ = SL:GetValue("MAP_PLAYER_POS")
    local nearestTargetID = nil
    local targetID = nil
    local targetX = nil
    local targetZ = nil
    for i = 1, self._targetVecCount do
        targetID = self._targetVec[i]
        targetX = SL:GetValue("ACTOR_POSITION_X", targetID)
        targetZ = SL:GetValue("ACTOR_POSITION_Z", targetID)
        local len = squLen(targetX - pX, targetZ - pZ)
        if len < cost then
            nearestTargetID = targetID
            cost = len
        end
    end

    return nearestTargetID, cost
end

function AutoFindTarget:FindSortPlayer()
    if self._targetVecCount == 0 then
        return
    end

    if not self._SortPlayers or #self._SortPlayers == 0 then 
        return
    end 
    
    local targetID = nil
    for i, name  in ipairs(self._SortPlayers) do 
        for j = 1, self._targetVecCount do
            targetID = self._targetVec[j]
            local targetName = SL:GetValue("ACTOR_NAME", targetID)
            if name == targetName then 
                return targetID
            end 
        end
    end 

    return targetID
end


function AutoFindTarget:FilterTargetByID(targetID)
    if self._findFriend then
        if FGUIFunction:CheckIsFriendByID(targetID) 
            and self:CheckRange(targetID) 
            and SL:GetValue("ACTOR_IS_CAN_SELECT", targetID)
            then
            return true
        end
    else
        if self:CheckAttack(targetID) 
            and self:CheckRange(targetID) 
            and SL:GetValue("ACTOR_IS_CAN_SELECT", targetID)
            then
                return true
        end
    end
    return false
end

function AutoFindTarget:FilterTarget(targetVec)
    if not targetVec then 
        return
    end

    for _, targetID in ipairs(targetVec) do
        if self:FilterTargetByID(targetID) and not self:CheckIgnoreTarget(targetID) then
            self._targetVecCount = self._targetVecCount + 1
            self._targetVec[self._targetVecCount] = targetID
        end
    end
end

function AutoFindTarget:FindPlayer()
    --有要寻找的类型的怪
    local isTargetSet = false
    local targetIndex = SL:GetValue("AUTO_TARGET_INDEX")
    if targetIndex then 
        if type(targetIndex) == "table" then  
            if next(targetIndex) then
                isTargetSet = true
            end
        else 
            isTargetSet = true
        end
    end

    if isTargetSet then 
        return
    end
    
    local playerVec = SL:GetValue("FIND_IN_VIEW_PLAYER_LIST", true)
    self:FilterTarget(playerVec)
end

function AutoFindTarget:FindMonster()
    --有要寻找的类型的怪
    local isTargetSet = false
    local targetIndex = SL:GetValue("AUTO_TARGET_INDEX")
    if targetIndex then 
        if type(targetIndex) == "table" then  
            if next(targetIndex) then
                isTargetSet = true
            end
        else 
            isTargetSet = true
        end
    end
    local monsterVec = nil
    if isTargetSet then 
        -- 筛选所有能自动攻击的怪物
        -- 先找目标类型怪物
        if type(targetIndex) == "number" then
            monsterVec = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST_BY_TYPEINDEX", targetIndex, true, true)
        elseif type(targetIndex) == "table" then
            monsterVec = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST_BY_TYPEINDEX_TABLE", targetIndex, true, true)
        end
        if #monsterVec <= 0  then
            monsterVec = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST")
        end
    else 
        monsterVec = SL:GetValue("FIND_IN_VIEW_MONSTER_LIST")
    end

    self:FilterTarget(monsterVec)
end

function AutoFindTarget:CheckRange(targetID)
    if self._isAFK then 
        if SL:GetValue("SETTING_AUTO_FIGHT_RANGE_ENABLE") == 1 then 
            local targetX = SL:GetValue("ACTOR_POSITION_X", targetID)
            local targetZ = SL:GetValue("ACTOR_POSITION_Z", targetID)
            return SL:GetValue("CHECK_IN_AUTO_ATK_RANGE", targetX, targetZ)
        end 
    end
    
    if self._range then 
        local distance = SL:GetValue("TARGET_DISTANCE_FROM_ME",targetID)
        return distance <= self._range 
    end
    
    return true
end

--检测能否攻击 
function AutoFindTarget:CheckAttack(targetID)
    if not SL:GetValue("TARGET_ATTACK_ENABLE",targetID) then 
        return false
    end
    --不选有主人的
    if SL:GetValue("ACTOR_HAVE_MASTER",targetID) then 
        return false
    end

    if self._isAFK then 
        --不抢怪
        if SL:GetValue("SETTING_AVOID_CONFLICT_TARGET") then
            --归属
            local ownerID = SL:GetValue("ACTOR_OWNER_ID", targetID) 
            -- 不是我的归属 && 不是队友的归属
            if ownerID and not (ownerID == SL:GetValue("MAIN_PLAYER_ID") or SL:GetValue("TEAM_IS_MEMBER", ownerID))  then
                return false
            end
        end
    end
    --
    return true
end

--内挂设置忽略的怪物----------------------
function AutoFindTarget:ChangeIgnoreMonsters()
    table.clear(self._IgnoreMonsters)
    local ignores = SL:GetValue("SETTING_AUTO_FIGHT_MONSTER")
    for i, v in ipairs(ignores) do
        self._IgnoreMonsters[v] = 1
    end
end

--内挂设置忽略的人物---------------------- 
function AutoFindTarget:ChangeIgnorePlayers()
    table.clear(self._IgnorePlayers)
    local ignores = SL:GetValue("SETTING_AUTO_FIGHT_IGINORE_PLAYERS")
    for i, v in ipairs(ignores) do
        self._IgnorePlayers[v] = 1
    end
end

--内挂设置优先攻击的人物---------------------- 
function AutoFindTarget:ChangeSortPlayers()
    table.clear(self._SortPlayers)
    local sorts = SL:GetValue("SETTING_AUTO_FIGHT_SORT_PLAYERS")
    for i, name in ipairs(sorts) do
        self._SortPlayers[i] = name
    end
end

-- 检查 忽略同门派
function AutoFindTarget:CheckIgnoreFaction(targetID)
    local isPlayer = SL:GetValue("ACTOR_IS_PLAYER", targetID)
    if isPlayer then 
        local isSetSameFaction = SL:GetValue("SETTING_IGNORE_SAME_FACTION")
        if isSetSameFaction then 
            if SL:GetValue("TARGET_IS_SAME_FACTION", targetID) then
                return true
            end 
        end 
    end

    return false
end

-- 检查 忽略同阵营
function AutoFindTarget:CheckIgnoreCamp(targetID)
    local isSetSameCamp = SL:GetValue("SETTING_IGNORE_SAME_CAMP")
    if isSetSameCamp then 
        local myCampID = SL:GetValue("GOODEVILID")
        if SL:GetValue("TARGET_IS_SAME_CAMP", targetID, myCampID) then 
            return true
        end 
    end 
end

-- 检查 忽略同队伍
function AutoFindTarget:CheckIgnoreTeam(targetID)
    local isSetSameTeam = SL:GetValue("SETTING_IGNORE_SAME_TEAM")
    if isSetSameTeam then 
        if SL:GetValue("TARGET_IS_SAME_TEAM", targetID) then 
            return true
        end 
    end 
end

-- 检查 忽略目标
function AutoFindTarget:CheckIgnoreTarget(targetID, isCheck)
    if not self._isAFK and not isCheck then 
        return false
    end

    -- 忽略 怪物列表 和 人物列表
    local typeIndex = SL:GetValue("ACTOR_TYPE_INDEX", targetID)
    local name = SL:GetValue("ACTOR_NAME", targetID)
    if (typeIndex and self._IgnoreMonsters[typeIndex]) or (name and self._IgnorePlayers[name]) then 
        return true
    end

    -- 忽略 同门派
    if self:CheckIgnoreFaction(targetID) then 
        return true
    end 

    -- 忽略 同阵营
    if self:CheckIgnoreCamp(targetID) then 
        return true
    end 

    -- 忽略 同队伍
    if self:CheckIgnoreTeam(targetID) then 
        return true
    end 

    return false
end
--------------------------------
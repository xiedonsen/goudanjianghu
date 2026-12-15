-- 数据层：网络消息监听 + 缓存 + 事件发布
local PCSkillData = {
    _state = {
        
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,

    _SkillPanl = 0,        -- 功法界面对象
    _WgPanl = 0,           -- 武功界面对象
    _QgPanl = 0,           -- 气功界面对象

    _isRedZYWG = false,       -- 职业武功界面是否有红点
    _isRedTYWG = false,       -- 通用武功界面是否有红点
    _isRedQTWG = false,       -- 动作武功界面是否有红点
    _isRedQG = false,         -- 气功界面是否有红点

    _PageRedWGObj = 0,        -- 武功界面页签红点对象
    _PageRedQGObj = 0,        -- 气功界面页签红点对象
    _PageRedZYWGObj = 0,       -- 职业武功页签红点对象
    _PageRedTYWGObj = 0,       -- 通用武功页签红点对象
    _PageRedQTWGObj = 0,       -- 动作武功页签红点对象

    _RedObjListZYWG = {},      -- 职业武功界面内红点对象列表
    _RedObjListTYWG = {},      -- 通用武功界面内红点对象列表
    _RedObjListQTWG = {},      -- 动作武功界面内红点对象列表
    _RedObjQG = {},            -- 气功界面内红点对象列表
}

function PCSkillData.Get()
    return PCSkillData
end

-- 简单事件系统
function PCSkillData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function PCSkillData:Unsubscribe(token)
    PCSkillData.GuideSelf = ""
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function PCSkillData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function PCSkillData:GetState()
    return self._state
end
-- 武功红点判断方法
function PCSkillData:CheckWuGongRed()
    self._isRedZYWG = false       -- 职业武功界面是否有红点
    self._isRedTYWG = false       -- 通用武功界面是否有红点
    self._isRedQTWG = false       -- 其他武功界面是否有红点
    self._isRedQG = false         -- 气功界面是否有红点
    -- 判断是否有气功点
    local curQGD = tonumber(SL:GetValue("MONEY", 19)) or 0
    if curQGD > 0 then
        self._isRedQG = true
    end
    -- 判断身上是否有满足修炼条件的武功
    local job = SL:GetValue("JOB")
    local GOODEVILID = SL:GetValue("GOODEVILID")
    
    local wugongList1 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 1, GOODEVILID)    -- 职业武功
    for i=1, #wugongList1 do
        for j=1,#wugongList1[i] do
            local condetionid = wugongList1[i][j].ConditionId or 1
            local Cost = wugongList1[i][j].Cost or ""
            local skillID = wugongList1[i][j].SkillID or 0
            if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                self._isRedZYWG = true
                break
            end
        end
        if self._isRedZYWG then break end
    end
    local wugongList2 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 2, GOODEVILID)    -- 通用武功
    for i=1, #wugongList2 do
        for j=1,#wugongList2[i] do
            local condetionid = wugongList2[i][j].ConditionId or 1
            local Cost = wugongList2[i][j].Cost or ""
            local skillID = wugongList2[i][j].SkillID or 0
            if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                self._isRedTYWG = true
                break
            end
        end
        if self._isRedTYWG then break end
    end
    local wugongList6 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 6, GOODEVILID)
    for i=1, #wugongList6 do
        for j=1,#wugongList6[i] do
            local condetionid = wugongList6[i][j].ConditionId or 1
            local Cost = wugongList6[i][j].Cost or ""
            local skillID = wugongList6[i][j].SkillID or 0
            if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                self._isRedQTWG = true
                break
            end
        end
        if self._isRedQTWG then break end
    end

end
-- 检测消耗是否满足
function PCSkillData:CheckSkillCost(Cost)
    local sp = string.split(Cost, "|")
    for i = 1, #sp do 
        local data = {}
        local sp2 = string.split(sp[i], "#")
        data.id = tonumber(sp2[1])
        data.count = tonumber(sp2[2])
        local myCount = SL:GetValue("ITEM_COUNT", data.id)
        local needCount = data.count  
        if myCount < needCount then 
            return false 
        end 
    end 
    return true
end

return PCSkillData
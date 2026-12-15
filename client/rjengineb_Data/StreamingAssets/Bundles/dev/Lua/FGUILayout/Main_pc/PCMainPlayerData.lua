-- 数据层：网络消息监听 + 缓存 + 事件发布
local PCMainPlayerData = {
    _state = {
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
    _RightRedFunc = {           -- 功能按钮红点  默认false  有值时为红点对象
        WuGongRed = false,      -- 武功红点
    },
    _RightRedFuncSuo = {        -- 红点方法锁 触发时红点方法延时锁时间判断 默认0  有值时为锁时间 期间不会再次触发红点判断方法
        WuGongRed = 0,          -- 武功红点锁时间
    },
}

function PCMainPlayerData.Get()
    return PCMainPlayerData
end

-- 简单事件系统
function PCMainPlayerData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function PCMainPlayerData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function PCMainPlayerData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end



-- 对外请求接口（UI调用）
function PCMainPlayerData:GetState()
    return self._state
end

function PCMainPlayerData:setPetInfo(data)
    -- 通知UI层改变显示状态
    self:_Emit("data_setPetInfo", data)
end

function PCMainPlayerData:petResurrec(data)
    -- 通知UI层改变显示状态
    self:_Emit("data_petResurrec", data)
end

function PCMainPlayerData:showPetPro(data)
    -- 通知UI层改变显示状态
    self:_Emit("data_showPetPro", data)
end

return PCMainPlayerData
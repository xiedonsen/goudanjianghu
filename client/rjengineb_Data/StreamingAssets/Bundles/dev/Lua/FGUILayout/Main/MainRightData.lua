-- 数据层：网络消息监听 + 缓存 + 事件发布
local MainRightData = {
    _state = {
        
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
    _RightRed  = false,         -- 右侧主红点
    _RightRedFunc = {           -- 右侧功能按钮红点  默认false  有值时为红点对象
        WuGongRed = false,      -- 武功红点
    },
    _RightRedFuncSuo = {        -- 红点方法锁 触发时红点方法延时锁时间判断 默认0  有值时为锁时间 期间不会再次触发红点判断方法
        WuGongRed = 0,          -- 武功红点锁时间
    },
}

function MainRightData.Get()
    return MainRightData
end

-- 简单事件系统
function MainRightData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function MainRightData:Unsubscribe(token)
    MainRightData.GuideSelf = ""
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function MainRightData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function MainRightData:GetState()
    return self._state
end

return MainRightData
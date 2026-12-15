-- 土灵符系统数据层：网络消息监听 + 缓存 + 事件发布
local ShouChongPanlData = {
    _state = {
        showItemList = {},           -- 土灵符位置表
        ShouChongState ={},          -- 首充状态
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}

function ShouChongPanlData.Get()
    return ShouChongPanlData
end

-- 简单事件系统
function ShouChongPanlData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function ShouChongPanlData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function ShouChongPanlData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function ShouChongPanlData:RequestShouChong(index)
    ssrMessage:sendmsgEx("ShouChong", "getgift", {index})
end
function ShouChongPanlData:RequestShouChongState(index)
    ssrMessage:sendmsgEx("ShouChong", "setState", {index})
end


function ShouChongPanlData:GetState()
    local ShouChongState = SL:GetValue("T", 43) or 0          -- 首充状态  
    if ShouChongState == 0 or ShouChongState == "" then
        ShouChongState = {}  
    else
        local decodedProgress = SL:JsonDecode(ShouChongState)
        -- 确保解码结果是有效表格
        if decodedProgress and type(decodedProgress) == "table" then
            ShouChongState = decodedProgress
        else
            ShouChongState = {}
        end
    end
    self._state.ShouChongState = ShouChongState
    return self._state
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）

-- 打开界面回调
function ShouChongPanlData:Open(data)
    self._state.ShouChongState = data.param1
    FGUI:Open("A_ShouChong", "ShouChongPanl", {}, FGUI_LAYER.NORMAL , { destroyTime = 1})
end

-- 更新界面数据回调
function ShouChongPanlData:Updata(data)
    self._state.ShouChongState = data.param1
    -- 通知UI层更新数据
    self:_Emit("data_update", self._state.ShouChongState)
end

return ShouChongPanlData
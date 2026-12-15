-- BOSS副本左侧面板数据层：网络消息监听 + 缓存 + 事件发布
-- FGUIFunction 为全局表，RequireFile 返回值是 true，不能 local 接收

-- 进副本前关掉背包/挑战面板，避免透明挡板或背包层挡住操作
local function closeBlockingPanels()
    if type(FGUIFunction) == "table" and FGUIFunction.CloseQuickSellRelatedPanels then
        FGUIFunction:CloseQuickSellRelatedPanels()
    end
    if FGUI:CheckOpen("Apanl", "BossFuBenPanl") then
        FGUI:Close("Apanl", "BossFuBenPanl")
    end
end

local BossFuBenLeftData = {
    _state = {
        StopTime = 0,         -- 副本结束时间
        MapID = 209,          -- 地图ID，默认值
        MonIndex = 1,         -- 怪物索引
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}

function BossFuBenLeftData.Get()
    return BossFuBenLeftData
end

-- 简单事件系统
function BossFuBenLeftData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function BossFuBenLeftData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function BossFuBenLeftData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function BossFuBenLeftData:GetState()
    return self._state
end

-- 设置副本数据
function BossFuBenLeftData:SetFuBenData(stopTime, mapId, monIndex)
    self._state.StopTime = stopTime + os.time()
    self._state.MapID = mapId or 209
    self._state.MonIndex = monIndex or 1
end

-- 网络消息发送接口
function BossFuBenLeftData:RequestLeaveFuBenMap()
    ssrMessage:sendmsgEx("bossFuBen", "LeaveFuBenMap")
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）
function BossFuBenLeftData:Open(data)
    print("BOSS副本左侧面板数据层：打开左侧面板")
    closeBlockingPanels()
    -- 由数据层触发打开
    self:SetFuBenData(data.param1, data.param2, data.param3)
    FGUI:Open("Apanl", "BossFuBenLeftPanl", nil, FGUI_LAYER.NORMAL, { destroyTime = 0.1})
end

-- 挑战成功
function BossFuBenLeftData:TzSuccess(data)
    self._state.StopTime = data.param1 + os.time()
    -- 通知UI层挑战成功
    self:_Emit("challenge_success", data)
end

-- 挑战失败
function BossFuBenLeftData:TzFalse(data)
    -- 通知UI层挑战失败
    self:_Emit("challenge_failed", data)
end

return BossFuBenLeftData
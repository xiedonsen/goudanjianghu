-- BOSS副本系统数据层：网络消息监听 + 缓存 + 事件发布
local BossFuBenData = {
    _state = {
        BBGSelectItemid = nil,     -- 百宝阁选中物品ID
    },
    _listeners = {},
    _tokenSeed = 0,
}

function BossFuBenData.Get()
    return BossFuBenData
end

function BossFuBenData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function BossFuBenData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function BossFuBenData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

function BossFuBenData:RequestFuBenData()
    return self._state
end

function BossFuBenData:GetState()
    return self._state
end

function BossFuBenData:SetBBGSelectItemid(itemid)
    self._state.BBGSelectItemid = itemid
end

function BossFuBenData:RequestCreatFuBenMap(bossIndex)
    ssrMessage:sendmsgEx("bossFuBen", "CreatFuBenMap", { bossIndex or 0 })
end

function BossFuBenData:Open(data)
    FGUI:Open("Apanl", "BossFuBenPanl", {}, FGUI_LAYER.NORMAL, { destroyTime = 1 })
end

function BossFuBenData:UpdataData(data)
    self:_Emit("update_data", data)
end

return BossFuBenData

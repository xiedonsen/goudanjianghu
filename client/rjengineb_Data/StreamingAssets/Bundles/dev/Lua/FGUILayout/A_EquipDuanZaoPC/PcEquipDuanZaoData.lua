-- 装备锻造系统数据层：网络消息监听 + 缓存 + 事件发布
local PcEquipDuanZaoData = {
    _state = {
        -- 可以根据需要添加数据缓存
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}

function PcEquipDuanZaoData.Get()
    return PcEquipDuanZaoData
end

-- 简单事件系统
function PcEquipDuanZaoData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function PcEquipDuanZaoData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function PcEquipDuanZaoData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function PcEquipDuanZaoData:RequestHeCheng(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "hecheng", params)
end

function PcEquipDuanZaoData:RequestFuYu(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "fuyu", params)
end

function PcEquipDuanZaoData:RequestJueXing(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "juexing", params)
end

function PcEquipDuanZaoData:RequestFuHun(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "fuhun", params)
end

function PcEquipDuanZaoData:RequestQiangHua(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "qianghua", params)
end

function PcEquipDuanZaoData:RequestZhuHe(params)
    ssrMessage:sendmsgEx("EquipDuanZao", "zhuhe", params)
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）
-- 放入装备随机成功回调
function PcEquipDuanZaoData:OnGetQHSuccessOne(data)
    self:_Emit("qianghua_success_one", data)
end
function PcEquipDuanZaoData:OnGetQHSuccessTwo(data)
    self:_Emit("qianghua_success_two", data)
end

-- 穿戴装备更新
function PcEquipDuanZaoData:OnEquipUpdate()
    self:_Emit("equip_update")
end

-- 强化更新回调
function PcEquipDuanZaoData:UpdataQH(data)
    self:_Emit("qianghua_update", data)
end

-- 赋予更新回调
function PcEquipDuanZaoData:UpdataFY(data)
    self:_Emit("fuyu_update", data)
end

-- 合成石更新回调
function PcEquipDuanZaoData:UpdataHC(data)
    self:_Emit("hecheng_update", data)
end

--组合更新
function PcEquipDuanZaoData:UpdataZH(data)
    self:_Emit("zhuhe_update", data)
end

-- 播放成功特效
function PcEquipDuanZaoData:PlaySuccessEffect()
    FGUI:Open("A_Right", "effectpanl",{effectid=1001008,scale=0.3})
end

-- 播放失败特效
function PcEquipDuanZaoData:PlayFailEffect()
    FGUI:Open("A_Right", "effectpanl",{effectid=1001009,scale=0.3})
end

return PcEquipDuanZaoData

-- 宠物系统数据层：网络消息监听 + 缓存 + 事件发布
local PetSystemData = {
    _state = {
        PetData = {},            -- 宠物数据
        PetLeftlist = {},        -- 左侧宠物列表
        BodyPetList = {},        -- 已穿戴宠物装备列表
        PetPay_MARK = false,         -- 当前出战宠物
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}

function PetSystemData.Get()
    return PetSystemData
end

-- 简单事件系统
function PetSystemData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function PetSystemData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function PetSystemData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function PetSystemData:RequestPetData()
    ssrMessage:sendmsgEx("PetSystemPay", "getMyPet")
end

-- 请求已穿戴宠物装备列表
function PetSystemData:RequestSendPetEquipList()
    ssrMessage:sendmsgEx("PetSystemPay", "sendPetEquipList")
end
-- 喂养
function PetSystemData:RequestFeedPet(params)
    ssrMessage:sendmsgEx("PetSystemPay", "feedPet", params)
end

-- 休息
function PetSystemData:RequestUnrecallpet(params)
    ssrMessage:sendmsgEx("PetSystemPay", "unrecallpetByWeb")
end
-- 召唤
function PetSystemData:RequestRecallpet(params)
    ssrMessage:sendmsgEx("PetSystemPay", "recallpet", params)
end
-- 穿戴宠物装备
function PetSystemData:RequestTakeOnPetEquip(params)
    ssrMessage:sendmsgEx("PetSystemPay", "takeOnPetEquip", params)
end
-- 脱下宠物装备
function PetSystemData:RequestTakeOffPetEquip(params)
    ssrMessage:sendmsgEx("PetSystemPay", "unTakeEquipPet", params)
end

function PetSystemData:ChangePetNewModel(params)
    ssrMessage:sendmsgEx("PetSystemPay", "ChangePetNewModel", params)
end

function PetSystemData:setAutoRecall(params)
    ssrMessage:sendmsgEx("PetSystemPay", "setAutoRecall", params)
end

function PetSystemData:GetState()
    return self._state
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）
--我的宠物情况
function PetSystemData:updateMyPet(data)
    self._state.PetPay_MARK = data.isShow or false
    self:_Emit("updateMyPet", data)
end

-- 召唤/收回宠物
function PetSystemData:ChangePetState(data)
    self._state.PetPay_MARK = data.isShow or false
    self:_Emit("updateMyPet", data)
end

-- 喂养宠物
function PetSystemData:UpdatafeedPet(data)
    self._state.PetData = data.param1
    self:_Emit("feedPet", data)
end

-- 穿戴宠物装备
function PetSystemData:UpdataTakeEquipPet(data)
    self._state.PetData = data.param1
    self:_Emit("TakeEquipPet", data)
end

-- 脱下宠物装备
function PetSystemData:UpdataUnTakeEquipPet(data)
    self:_Emit("UnTakeEquipPet", data)
end

-- 更新宠物装备数据
function PetSystemData:UpdatePetEquipList(data)
    self._state.BodyPetList = data.param1
    -- 通知UI层更新
    self:_Emit("updatePetEquipList", data)
end
local fxID = 1001001
local _fxEntity = nil
function PetSystemData:PetLevelChange(data)
    -- 播放升级特效
    local fxEntity = _fxEntity
    if not fxEntity then
        -- fxEntity = SL:Fx3D_Create(""..SL:GetValue("USER_ID"), fxID)
        fxEntity = SL:Fx3D_Create(""..data.petUserID, fxID)
        _fxEntity = fxEntity
        SL:Fx3D_AddOnComplete(fxEntity, function()
            SL:Fx3D_Stop(fxEntity)
            SL:Fx3D_SetPosition(fxEntity, -9999, -9999, -9999)
        end)
    end
    SL:Fx3D_SetPosition(fxEntity, 0, 0, 0)
    SL:Fx3D_Stop(fxEntity)
    SL:Fx3D_Play(fxEntity)
    -- 播放升级音效
    SL:PlaySound(1, nil, nil, 1)
end
-- 灵兽召唤符合成满属性：播放 UI 特效
function PetSystemData:PlayFusionPerfectEffect(data)
    -- 1001010 = ef_ui_kapaisaoguang（卡牌扫光，比普通合成成功更醒目）
    -- 若要用普通合成成功特效，改成 effectid = 1001008
    FGUI:Open("A_Right", "effectpanl", { effectid = 1001010, scale = 0.3 }, FGUI_LAYER.TOP, { destroyTime = 0.1 })
    SL:PlaySound(1, nil, nil, 1)
end
return PetSystemData
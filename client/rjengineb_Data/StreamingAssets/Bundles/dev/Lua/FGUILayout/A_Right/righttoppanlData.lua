-- 右上角面板数据层：网络消息监听 + 缓存 + 事件发布
local SettingVolumeUtil = require("FGUILayout/Setting/SettingVolumeUtil")
local righttoppanlData = {
    
    _state = {
        cityitemlist = {},          -- 回城符集合
        xunlutab = {},              -- 自动寻路参数表
        selectPlayerID = 0,         -- 选择的玩家ID
        selectMonsterID = 0,        -- 选择的怪物ID
        expMinList = {},            -- 最近一分钟经验变化
        _nearestNpcId = nil,        -- 最近的NPCID
        _waitCheckNpcTalk = false,  -- 是否等待检测NPC对话
        _IsTaskXunLu = false,       -- 是否是任务寻路
        _UseTuLIngTip = true,       -- 使用传送提示
        _UseItemMakeIndex = "",     -- 背包使用按钮使用道具记录唯一id  物品数量变化或者弹窗变化时重置
    },
    _npcTalkDis = SL:GetValue("GAME_DATA", "NpcTalkBubble") or 3,
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}

-- 回城符列表定义
local cityitemtab = {127, 128, 129, 130, 131, 132, 133, 136}

function righttoppanlData.Get()
    return righttoppanlData
end

-- 简单事件系统
function righttoppanlData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function righttoppanlData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function righttoppanlData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
-- 使用回城符道具
function righttoppanlData:RequestBackCity(param)
    ssrMessage:sendmsgEx("moveItem", "BackCity", param)
end
-- 使用传送符道具
function righttoppanlData:RequestMove(param)
    ssrMessage:sendmsgEx("moveItem", "move", param)
end
-- 使用道具弹窗
function righttoppanlData:RequestUseItem(data)
    ssrMessage:sendmsgEx(data.param1, data.param2, { data.param3, data.param4})
end
-- 使用输入框弹窗
function righttoppanlData:RequestUseItemInput(data)
    ssrMessage:sendmsgEx(data.param1, data.param2, { data.param3, data.param4, data.inputText })
end
-- 更新选择目标
function righttoppanlData:UpdateTargetChange(data)
    --- dump(data,"更新选择目标")
    local changeFlag = false
    if data.lastTargetID and not data.targetID then
        if SL:GetValue("ACTOR_IS_PLAYER",data.lastTargetID) then
            self._state.selectPlayerID = 0
            changeFlag = true
        end 
    elseif data.targetID and not data.lastTargetID then
        if SL:GetValue("ACTOR_IS_PLAYER",data.targetID) then
            self._state.selectPlayerID = data.targetID
            changeFlag = true
        end 
    elseif data.lastTargetID ~= data.targetID then
        if SL:GetValue("ACTOR_IS_PLAYER",data.targetID) then
            self._state.selectPlayerID = data.targetID
            changeFlag = true
        elseif self._state.selectPlayerID ~= 0 then
            self._state.selectPlayerID = 0
            changeFlag = true
        end 
    end 
    if SL:GetValue("ACTOR_IS_MONSTER",data.targetID) then
        self._state.selectMonsterID = data.targetID
    else
        self._state.selectMonsterID = 0
    end 
    if changeFlag then
        ssrMessage:sendmsgEx("IETSystem", "selectTarget", { Target = self._state.selectPlayerID })
    end
end

-- 获取状态
function righttoppanlData:GetState()
    return self._state
end
-- 设置状态
function righttoppanlData:SetState(state)
    self._state = state
end

-- 更新回城符列表数据
function righttoppanlData:getitemnum()
    self._state.cityitemlist = {}
    for i = 1, #cityitemtab do
        local itemid = cityitemtab[i]
        local itemnum = SL:GetValue("ITEMCOUNT", itemid)
        local data = SL:GetValue("ITEM_DATA", itemid)
        if itemnum > 0 then
            table.insert(self._state.cityitemlist, { data, itemnum })
        end
    end
    self:_Emit("city_item_update", self._state.cityitemlist)
    return self._state.cityitemlist
end

-- 自动寻路开始
function righttoppanlData:onXunlunBegin(data)
    if not data then return end
    local mapID = data.mapID
    local x = data.x
    -- 优先取 data.z（任务寻路），否则取 data.y（地图点击）
    local z = data.z or data.y
    if mapID and x and z then
        self._state.xunlutab = { mapID, x, z }
    else
        self._state.xunlutab = {}
    end
    self:_Emit("xunlun_begin", data)
end

-- 自动寻路结束
function righttoppanlData:onXunlunEnd()
    self._state.xunlutab = {}
    self:_Emit("xunlun_end")
end

-- 目标变化
function righttoppanlData:onTargerChange(data)
    self:UpdateTargetChange(data)
    self:_Emit("target_change", data)
end

-- 等级改变
function righttoppanlData:OnRefreshPropertyShow(curlv)
    self:_Emit("level_change", {lv = curlv or SL:GetValue("LEVEL")})
end

-- 使用道具确认处理
function righttoppanlData:useItem(data)
    self:_Emit("use_item", data)
end
-- 使用道具确认处理
function righttoppanlData:useItemInput(data)
    self:_Emit("use_item_input", data)
end
-- 装备复活确认处理
function righttoppanlData:isEquipReakive(data)
    self:_Emit("isEquipReakive", data)
end

-- 判断是否为阻挡点
function righttoppanlData:IsBlock(data)
    local X,Y,range,mapid,taskID = tonumber(data.param1) or 0, tonumber(data.param2) or 0, tonumber(data.param3) or 0,tostring(data.param4) or "",tonumber(data.param5) or 0
    local newX,newY = X,Y
    local sZ = (SL:GetValue("MAP_Y",newX,newY)) 
    local isBlock = SL:GetValue("MAP_IS_BLOCK",newX, sZ, newY)
    local count = 0
    local sX = math.floor(SL:GetValue("ACTOR_MAP_X"))
    local sY = math.floor(SL:GetValue("ACTOR_MAP_Z")) 
    while isBlock or (newX == sX and newY == sY) do
        newX,newY = math.random(-range,range)+X,math.random(-range,range)+Y
        local sZ = (SL:GetValue("MAP_Y",newX,newY))
        isBlock = SL:GetValue("MAP_IS_BLOCK",newX, sZ, newY)
        count = count + 1
        if count > 20 then
            break
        end
    end
    self._state._IsTaskXunLu = true
    ssrMessage:sendmsgEx("Task", "newXunLu", {newX,newY,mapid})
    if taskID > 0 then
        local MainMissionData = require("FGUILayout/Main/MainMissionData")
        MainMissionData:SetXunLuTaskID(taskID)
    end
end

-- 经验改变
function righttoppanlData:OnExpChange(changeExp)
    local curtime = os.time()
    local explist = self._state.expMinList
    local addExpFlag = false
    for i=#explist,1,-1 do
        if explist[i].time == curtime then
            explist[i].exp = explist[i].exp + (changeExp or 0)
            addExpFlag = true
        end
        if (explist[i].time+60) < curtime then
            table.remove(explist, i)
        end
    end
    if not addExpFlag then
        table.insert(explist, {exp = changeExp or 0, time = curtime})
    end
    self._state.expMinList = explist
end

function righttoppanlData:OnPlayerPosChange()
    if self._state._waitCheckNpcTalk then return end
    self._state._waitCheckNpcTalk = true
    SL:ScheduleOnce(function()
        self._state._waitCheckNpcTalk = false
    end, 0.1)
    local npcList = SL:GetValue("FIND_IN_VIEW_NPC_LIST")
    local minActorId = nil
    local minDis = 9999
    for k, actorId in pairs(npcList) do
        local dis = SL:GetValue("TARGET_DISTANCE_FROM_ME", actorId)
        if dis <= self._npcTalkDis and dis < minDis then
            minActorId = actorId
        end
    end
    self:UpdateNpcTalk(minActorId)
end

function righttoppanlData:OnPlayerAction(actorID, act)
    if not SL:CheckIsMoveAction(act) then return end
    self:OnPlayerPosChange()
end

function righttoppanlData:UpdateNpcTalk(actorId)
    if self._state._nearestNpcId == actorId then return end
    local curShow = self._state._nearestNpcId ~= nil
    self._state._nearestNpcId = actorId
    local show = actorId ~= nil
end


-- 注册全局事件
function righttoppanlData:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_AUTO_MOVE_BEGIN, "righttoppanlData", handler(self, self.onXunlunBegin))
    SL:RegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "righttoppanlData", handler(self, self.onXunlunEnd))
    SL:RegisterLUAEvent(LUA_EVENT_TARGET_CAHNGE, "righttoppanlData", handler(self, self.onTargerChange))
    SL:RegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "righttoppanlData", handler(self, self.OnRefreshPropertyShow))
    SL:RegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "righttoppanlData", handler(self, self.OnRefreshPropertyShow))
    SL:RegisterLUAEvent(LUA_EVENT_EXP_CHANGE_VALUE, "righttoppanlData", handler(self, self.OnExpChange))

    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "righttoppanlData", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "righttoppanlData", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "righttoppanlData", handler(self, self.OnPlayerAction))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "righttoppanlData", handler(self, self.OnPlayerAction))
    SL:RegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "SettingVolumeRestore", function()
        SettingVolumeUtil.ApplyAfterLogin(false)
    end)
end

-- 移除全局事件
function righttoppanlData:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_AUTO_MOVE_BEGIN, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_TARGET_CAHNGE, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_EXP_CHANGE_VALUE, "righttoppanlData")

    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "righttoppanlData")
    SL:UnRegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "SettingVolumeRestore")
end
-- 服务端同步：直播按钮显示/隐藏（Message.sendmsgEx -> updateZbmbBtn）
function righttoppanlData:updateZbmbBtn(data)
    local show = false
    if data then
        show = (tonumber(data.show) == 1) or (data.show == true)
    end
    self:_Emit("zbmb_btn_update", { show = show })
end

-- 点击右上角直播按钮：向服务端请求打开面板
function righttoppanlData:RequestOpenZbmbPanel()
    ssrMessage:sendmsgEx("zbshowEvent", "openPanel", {})
end

-- 新号首次登录默认音量；已有设置则不覆盖
function righttoppanlData:devSetVolume(data)
    local isNew = data and (data.isNew == 1 or data.isNew == true)
    SettingVolumeUtil.ApplyAfterLogin(isNew)
end

--【DEV新号首次登录音量20%-上线删上面整个函数】
return righttoppanlData
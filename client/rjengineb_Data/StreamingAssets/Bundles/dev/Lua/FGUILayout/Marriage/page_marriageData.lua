-- 婚姻系统数据层：网络消息监听 + 缓存 + 事件发布
local page_marriageData = {
    _state = {
        dzactor = nil,          -- 对方玩家ID
        dyactor = nil,          -- 自己玩家ID
        dyatargetIdctor = nil,  -- 目标ID
        selectItemIndex = 1,    -- 当前选中的戒指索引
        friendList = {},        -- 好友列表
        keyFriendList = {}      -- 以玩家ID为key的好友列表
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
    CCUI = nil             -- UI界面实例引用
}

function page_marriageData.Get()
    return page_marriageData
end

-- 简单事件系统
function page_marriageData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function page_marriageData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function page_marriageData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 设置UI实例
function page_marriageData:SetCCUI(ui)
    self.CCUI = ui
end

-- 清除UI实例
function page_marriageData:ClearCCUI()
    self.CCUI = nil
end

-- 更新选中的戒指索引
function page_marriageData:SetSelectItemIndex(index)
    self._state.selectItemIndex = index
    self:_Emit("select_item_change", index)
end

-- 获取选中的戒指索引
function page_marriageData:GetSelectItemIndex()
    return self._state.selectItemIndex
end

-- 更新好友列表
function page_marriageData:UpdateFriendList()
    self._state.friendList = SL:GetValue("FRIEND_LIST") or {}
    self._state.keyFriendList = ChangeKeyTable(self._state.friendList) or {}
    self:_Emit("friend_list_update", self._state.keyFriendList)
end

-- 获取好友列表
function page_marriageData:GetKeyFriendList()
    return self._state.keyFriendList
end

-- 对外请求接口（UI调用）
function page_marriageData:SignContract()
    ssrMessage:sendmsgEx("Marry", "SignContract", {
        self._state.dyatargetIdctor, 
        self._state.selectItemIndex, 
        0
    })
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）
function page_marriageData:Open(data)
    self._state.dzactor = data[1]
    self._state.dyactor = data[2]
    self._state.dyatargetIdctor = data[3]
    self:UpdateFriendList()
    
    -- 打开界面
    FGUI:Open("Marriage", "page_marriage", {}, FGUI_LAYER.NORMAL, {destroyTime = 1})
end

function page_marriageData:Updata(data)
    if self.CCUI then
        -- 可以在这里处理服务器推送的更新
        self:_Emit("data_update", data)
    end
end

return page_marriageData

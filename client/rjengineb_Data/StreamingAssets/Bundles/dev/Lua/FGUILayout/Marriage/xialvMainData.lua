-- 侠侣系统数据层：网络消息监听 + 缓存 + 事件发布
local xialvMainData = {
    _state = {
        MarryApplyList = {},        -- 玩家结缘申请列表
        MarryIntimacyList = {},     -- 玩家亲密度等级列表
        MarryApplyInfo = {},        -- 玩家已申请好友信息
        MarryAllInfo = {0, "", 0, 0,1,1},                -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
        OpenApplyPanl = nil         -- 是否直接打开到结缘申请界面
    },
    _listeners = {},       -- { eventName = { [token] = callback } }
    _tokenSeed = 0,
}


function xialvMainData.Get()
    return xialvMainData
end

-- 简单事件系统
function xialvMainData:Subscribe(event, cb)
    if not self._listeners[event] then self._listeners[event] = {} end
    self._tokenSeed = self._tokenSeed + 1
    local token = tostring(self._tokenSeed)
    self._listeners[event][token] = cb
    return token
end

function xialvMainData:Unsubscribe(token)
    for _, bucket in pairs(self._listeners) do
        if bucket[token] then
            bucket[token] = nil
            return true
        end
    end
    return false
end

function xialvMainData:_Emit(event, payload)
    local bucket = self._listeners[event]
    if not bucket then return end
    for _, cb in pairs(bucket) do
        pcall(cb, payload)
    end
end

-- 对外请求接口（UI调用）
function xialvMainData:RequestApplyMarry(params)
    ssrMessage:sendmsgEx("Marry", "ApplyMarry", params)
end

function xialvMainData:RequestReplyDivorceApply(params)
    ssrMessage:sendmsgEx("Marry", "ReplyDivorceApply", params)
end

function xialvMainData:RequestAddMarryExp()
    ssrMessage:sendmsgEx("Marry", "AddMarryExp")
end

function xialvMainData:RequestMarryTeleport()
    ssrMessage:sendmsgEx("Marry", "MarryTeleport")
end

function xialvMainData:RequestApplyDivorce()
    ssrMessage:sendmsgEx("Marry", "ApplyDivorce")
end

function xialvMainData:RequestAddFriendIntimacyExp(params)
    ssrMessage:sendmsgEx("Marry", "AddFriendIntimacyExp", params)
end

function xialvMainData:RequestReplyMarryApply(params)
    ssrMessage:sendmsgEx("Marry", "ReplyMarryApply", params)
end

function xialvMainData:RequestMove()
    ssrMessage:sendmsgEx("Marry", "Move")
end

-- 网络消息回调（由 ssrMessage 注册指向本 data 脚本）
function xialvMainData:Open(data)
    FGUI:Open("Marriage", "xialvMain",{},FGUI_LAYER.NORMAL,{destroyTime = 1})
end

function xialvMainData:ReceiveMarryApply(data)
    -- 发送申请给目标玩家 更新玩家申请列表
    self._state.MarryApplyList = data.MarryApplyList or {}
    local MarryApplyList = GetNewTable(self._state.MarryApplyList)
    table.sort(MarryApplyList, function(a, b)
        if a[2] == b[2] then
            return a[1] < b[1]
        else
            return a[2] > b[2]
        end
    end)
    self._state.MarryApplyList = MarryApplyList
    
    self:_Emit("marry_apply_update", {
        MarryApplyList = self._state.MarryApplyList
    })
    
    -- 显示气泡提示
    local function callback()
        self._state.OpenApplyPanl = 1
        FGUI:Open("Marriage", "xialvMain",{},FGUI_LAYER.NORMAL,{destroyTime = 1})
        SL:DelBubbleTips(202502)
    end
    SL:AddBubbleTips(202502, "ui://zj419n3dbrvzv7v", callback)
end

function xialvMainData:UpLevelData(data)
    -- 情缘等级提升
    self._state.MarryAllInfo = data.MarryAllInfo or ""
    if self._state.MarryAllInfo == 0 or self._state.MarryAllInfo == "" then
        self._state.MarryAllInfo = {0, "", 0, 0,1,1}                -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
    end
    
    self:_Emit("uplevel_data", {
        MarryAllInfo = self._state.MarryAllInfo,
        lastUseTime = data.lastUseTime or 0
    })
end

function xialvMainData:ReceiveDivorceApply(data)
    -- 申请解缘
    self:_Emit("divorce_apply", {
        JieYuanStopTime = data.JieYuanStopTime or 0
    })
end

function xialvMainData:ReceiveDivorceAgree(data)
    -- 同意解缘
    self._state.MarryAllInfo = data.MarryAllInfo or ""
    if self._state.MarryAllInfo == 0 or self._state.MarryAllInfo == "" then
        self._state.MarryAllInfo = {0, "", 0, 0,1,1}                -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
    end
    
    self:_Emit("divorce_agree", {
        JieYuanObj = data.JieYuanObj or 0,
        JieYuanType = data.JieYuanType or 0,
        JieYuanStopTime = data.JieYuanStopTime or 0,
        MarryAllInfo = self._state.MarryAllInfo
    })
end

function xialvMainData:UpdateJieYuanInfo(data)
    -- 结缘成功更新结缘状态
    if data.MarryApplyList then
        self._state.MarryApplyList = data.MarryApplyList or {}
        local MarryApplyList = GetNewTable(self._state.MarryApplyList)
        table.sort(MarryApplyList, function(a, b)
            if a[2] == b[2] then
                return a[1] < b[1]
            else
                return a[2] > b[2]
            end
        end)
        self._state.MarryApplyList = MarryApplyList
    end
    
    self:_Emit("jieyuan_info_update", {
        MarryPartner = data.MarryPartner,
        MarryApplyList = self._state.MarryApplyList
    })
end

function xialvMainData:UpdateFriendList(data)
    -- 更新好友亲密度
    self._state.MarryIntimacyList = data.MarryIntimacyList or {}
    self:_Emit("friend_list_update", {
        MarryIntimacyList = self._state.MarryIntimacyList
    })
end

function xialvMainData:ChuanSongUpDate(data)
    -- 使用传送
    self:_Emit("chuansong_update", {
        lastUseTime = data.lastUseTime or 0
    })
end
function xialvMainData:ReceiveRingMarryApply(data)
    local applicantId = data.ApplicantId or 0
    local applicantName = data.ApplicantName or "某位侠客"
    local tcdata = {}
    tcdata.title = "求婚"
    tcdata.str = applicantName .. "向您求婚\n需双方各有一枚情侣单戒\n是否同意？"
    tcdata.btnDesc = { "同意", "拒绝" }
    tcdata.callback = function(tag)
        local agree = (tag == 1) and 1 or 0
        ssrMessage:sendmsgEx("Marry", "ReplyRingMarry", { applicantId, agree })
    end
    SL:OpenCommonDialog(tcdata)
end

function xialvMainData:CellsJieYuan(data)
    -- 收到解缘消息气泡
    local function callback()
        FGUI:Open("Marriage", "xialvMain",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
        SL:DelBubbleTips(202501)
    end
    SL:AddBubbleTips(202501, "ui://zj419n3dbrvzv7v", callback)
end

-- 获取数据方法
function xialvMainData:InitData()
    local MarryApplyList = SL:GetValue("T", 14) or 0                           -- 当前申请结缘列表
    if MarryApplyList == 0 or MarryApplyList == "" then
        MarryApplyList = {}
    else
        MarryApplyList = SL:JsonDecode(MarryApplyList)
    end
    local MarryApplyList = GetNewTable(MarryApplyList)
    table.sort(MarryApplyList, function(a, b)
        if a[2] == b[2] then
            return a[1] < b[1]
        else
            return a[2] > b[2]
        end
    end)
    self._state.MarryApplyList = MarryApplyList

    local MarryIntimacyList    = SL:GetValue("T", 15) or 0                        -- 玩家亲密度等级列表
    if MarryIntimacyList == 0 or MarryIntimacyList == "" then       
        MarryIntimacyList = {}  
    else
        MarryIntimacyList = SL:JsonDecode(MarryIntimacyList)
    end
    self._state.MarryIntimacyList = MarryIntimacyList
    
    local MarryApplyInfo    = SL:GetValue("T", 16) or 0                           -- 玩家已申请好友信息
    if MarryApplyInfo == 0 or MarryApplyInfo == "" then       
        MarryApplyInfo = {}  
    else
        MarryApplyInfo = SL:JsonDecode(MarryApplyInfo)
    end
    self._state.MarryApplyInfo = MarryApplyInfo

    local MarryAllInfo    = SL:GetValue("T", 20) or 0                              -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
    if MarryAllInfo == 0 or MarryAllInfo == "" then       
        MarryAllInfo = {0,"",0,0}
    else
        MarryAllInfo = SL:JsonDecode(MarryAllInfo)
    end
    self._state.MarryAllInfo = MarryAllInfo

end

function xialvMainData:GetMarryApplyList()
    return self._state.MarryApplyList
end

function xialvMainData:GetMarryIntimacyList()
    return self._state.MarryIntimacyList
end

function xialvMainData:GetMarryApplyInfo()
    return self._state.MarryApplyInfo
end

function xialvMainData:GetMarryAllInfo()
    return self._state.MarryAllInfo
end

function xialvMainData:GetOpenApplyPanl()
    return self._state.OpenApplyPanl
end

function xialvMainData:SetOpenApplyPanl(value)
    self._state.OpenApplyPanl = value
end

return xialvMainData

-- GlobalData.lua
--[[
    GlobalData - 多Mir200分线服共享数据模块
        全局保存型变量 getint/getstr/setint/setstr 每个M2独立，本模块用 serverbackcall 在主从之间同步。

        - 只有一个主服（Master），由 mainserveridx() 标识；其余为从服（Slave）
        - 主服是唯一权威写者：所有写操作最终由主服 setint/setstr 写入。
        - 从服不直接写业务值，只把主服广播下来的值 setint/setstr 写入到本机。
        - 读：主从都直接 getint/getstr 读本机（主服读权威值，从服读本地副本）

    变量类型（define 声明时必须显式给 cfg.type）
        - type="int" → getint/setint（数字）
        - type="str" → getstr/setstr（字符串 / JSON）

    流程：
        从服写   -- [serverbackcall 定向主服, QFID=1]   --> 主服 setint/setstr 写权威值
        主服写完 -- [serverbackcall 本组广播, QFID=2]   --> 所有从服 setint/setstr 写入本地
        从服拉   -- [serverbackcall 定向主服, QFID=3]   --> 主服读值 --[定向回复, QFID=2]--> 仅该从服写入

        serverbackcall 支持4个字符串参数
            serverbackcall(serverID, QFID, userID, s1, s2, s3, s4)
            - serverID：-1=含跨服广播；0=本组广播；>0=定向指定服
            - QFID：回调派发到 g_svrsyscall<QFID>（1=主服收写请求，2=从服收值下发镜像，3=主服收读请求）

    异步顺序问题：
        serverbackcall 异步，主服按"到达顺序"执行，不保证发送过来的顺序。

    边界：
        主服在从服启动前就写好的值，从服若从没收到广播，本地镜像为空 -> 读到默认值，
        直到主服下一次写触发广播。 若有"开服预置"需求，可在从服启动时让主服广播一次全量做初始化同步。

    使用示例：
        查看 GlobalDataCfg 中说明
]]

GlobalData = {}
GlobalData._masterId = mainserveridx()
GlobalData._isMaster = (serveridx() == GlobalData._masterId)

-- _vars 存储变量配置：{ [key] = { type="int"|"str", default } }（key 即引擎变量名）
GlobalData._vars = {}

-- _actions 存储 JSON 数据的操作处理：{ [key] = { [actionName] = handlerFn } }
GlobalData._actions = {}

-- 未设置统一判空：int 未设置返 0，str 未设置返 ""
function GlobalData._isEmpty(val)
    return not val or val == "" or val == 0
end

function GlobalData.define(key, config)
    if config and config.type ~= "int" and config.type ~= "str" then
        print("[GlobalData] define '" .. tostring(key) .. "' type 应为 'int' 或 'str'")
    end
    GlobalData._vars[key] = config
end

function GlobalData.registerAction(key, actionName, handlerFn)
    GlobalData._actions[key] = GlobalData._actions[key] or {}
    GlobalData._actions[key][actionName] = handlerFn
end

function GlobalData._isInt(key)
    local cfg = GlobalData._vars[key]
    return cfg ~= nil and cfg.type == "int"
end

function GlobalData._readVar(key)
    local cfg = GlobalData._vars[key]
    if not cfg then return nil end
    if GlobalData._isInt(key) then
        return tonumber(getint(0, key)) or 0
    end
    return getstr(0, key) or ""
end

function GlobalData._writeVar(key, value)
    local cfg = GlobalData._vars[key]
    if not cfg then return nil end
    if GlobalData._isInt(key) then
        local n = tonumber(value) or 0
        setint(0, key, n)
        return n
    end
    local s = tostring(value)
    setstr(0, key, s)
    return s
end

-- 主从都直接读本机：主服读权威值，从服读本地副本（由广播维护）
function GlobalData.get(key)
    local cfg = GlobalData._vars[key]
    if not cfg then return nil end
    local val = GlobalData._readVar(key)
    if GlobalData._isEmpty(val) then val = cfg.default end
    return val
end

-- 主服写完后广播给所有从服镜像（QFID=2，本组广播）
function GlobalData._pushToSlaves(key, value)
    serverbackcall(0, 2, 0, key, tostring(value), "", "")
end

function GlobalData._masterIncr(key, delta)
    local cfg = GlobalData._vars[key]
    if not cfg then return end
    local cur = GlobalData._readVar(key)
    local newVal = (tonumber(cur) or 0) + delta
    GlobalData._writeVar(key, newVal)
    GlobalData._pushToSlaves(key, newVal)
    return newVal
end

function GlobalData._masterDecr(key, delta, minValue)
    local cfg = GlobalData._vars[key]
    if not cfg then return end
    local cur = GlobalData._readVar(key)
    local newVal = (tonumber(cur) or 0) - delta
    if minValue and newVal < minValue then newVal = minValue end
    GlobalData._writeVar(key, newVal)
    GlobalData._pushToSlaves(key, newVal)
    return newVal
end

function GlobalData._masterSet(key, value)
    local cfg = GlobalData._vars[key]
    if not cfg then return end
    local stored = GlobalData._writeVar(key, value)
    GlobalData._pushToSlaves(key, stored)
end

function GlobalData._masterExecAction(key, action, context)
    local cfg = GlobalData._vars[key]
    if not cfg then return end
    local raw = GlobalData._readVar(key)
    local current = (not GlobalData._isEmpty(raw)) and json2tbl(raw) or (cfg.default or {})
    local handler = GlobalData._actions[key] and GlobalData._actions[key][action]
    if not handler then return end
    local ctxTbl = type(context) == "string" and json2tbl(context) or context
    local newData = handler(current, ctxTbl)
    if not newData then return end
    local jsonStr = tbl2json(newData)
    GlobalData._writeVar(key, jsonStr)
    GlobalData._pushToSlaves(key, jsonStr)
end

function GlobalData.increment(key, delta)
    delta = delta or 1
    if GlobalData._isMaster then
        return GlobalData._masterIncr(key, delta)
    end
    serverbackcall(GlobalData._masterId, 1, 0, "INCR", key, tostring(delta), "")
end

function GlobalData.decrement(key, delta, minValue)
    delta = delta or 1
    if GlobalData._isMaster then
        return GlobalData._masterDecr(key, delta, minValue)
    end
    local minStr = minValue and tostring(minValue) or ""
    serverbackcall(GlobalData._masterId, 1, 0, "DECR", key, tostring(delta), minStr)
end

function GlobalData.set(key, value)
    if GlobalData._isMaster then
        GlobalData._masterSet(key, value)
    else
        serverbackcall(GlobalData._masterId, 1, 0, "SET", key, tostring(value), "")
    end
end

function GlobalData.submitAction(key, action, context)
    if GlobalData._isMaster then
        GlobalData._masterExecAction(key, action, context)
    else
        local ctxStr = type(context) == "table" and tbl2json(context) or tostring(context)
        serverbackcall(GlobalData._masterId, 1, 0, "ACTION", key, action, ctxStr)
    end
end

-- 从服主动向主服拉某 key 的最新值（主服定向回复，只回请求方，不广播放大）
function GlobalData.sync(key)
    if GlobalData._isMaster then return end -- 主服本身权威，无需拉
    if not GlobalData._vars[key] then return end
    -- string4 带源 serverID，供主服定向回复
    serverbackcall(GlobalData._masterId, 3, 0, key, "", "", tostring(serveridx()))
end

-- QFID=1: slave -> master 写请求分发
GlobalData._onWriteRequest = function (obj, op, key, s3, s4)
    if not GlobalData._isMaster then return end
    if op == "INCR" then
        GlobalData._masterIncr(key, tonumber(s3))
    elseif op == "DECR" then
        GlobalData._masterDecr(key, tonumber(s3), tonumber(s4))
    elseif op == "SET" then
        GlobalData._masterSet(key, s3)
    elseif op == "ACTION" then
        GlobalData._masterExecAction(key, s3, s4)
    end
end

-- QFID=2: master -> slave 值下发（广播或定向），从服 setint/setstr 镜像
GlobalData._onPush = function (obj, key, value, s3, s4)
    if GlobalData._isMaster then return end -- 主服是源，跳过
    if GlobalData._vars[key] then
        GlobalData._writeVar(key, value)
    end
end

-- QFID=3: slave -> master 读请求，主服定向回复（只回请求方，复用 QFID=2 镜像通道）
GlobalData._onSyncRequest = function (obj, key, s2, s3, fromServerIdx)
    if not GlobalData._isMaster then return end
    local cfg = GlobalData._vars[key]
    if not cfg then return end
    local val = GlobalData._readVar(key)
    if GlobalData._isEmpty(val) then val = cfg.default end
    local target = tonumber(fromServerIdx)
    if not target then return end
    serverbackcall(target, 2, 0, key, tostring(val), "", "") -- 定向，serverID=请求方
end

_G["g_svrsyscall1"] = function (obj, s1, s2, s3, s4)
    GlobalData._onWriteRequest(obj, s1, s2, s3, s4)
end
_G["g_svrsyscall2"] = function (obj, s1, s2, s3, s4)
    GlobalData._onPush(obj, s1, s2, s3, s4)
end
_G["g_svrsyscall3"] = function (obj, s1, s2, s3, s4)
    GlobalData._onSyncRequest(obj, s1, s2, s3, s4)
end

return GlobalData
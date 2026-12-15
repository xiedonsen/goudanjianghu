hyyqshowent = {}

-- 配置加载
require("Envir/QuestDiary/config/VarCfg.lua")
local jhzpdata = require("Envir/QuestDiary/game_config/cfgcsv/haoyouyaoqing_cfg.lua")

-- ========== 变量索引 ==========
local INVITE_COUNT_VAR      = VarCfg.U_HYYQ_InviteCount       -- U变量：成功邀请总人数（永久）
local INVITED_BY_VAR        = VarCfg.U_HYYQ_InvitedBy         -- U变量：被谁邀请（邀请人唯一ID，0=未填过）
local PERMANENT_REWARD_VAR  = VarCfg.T_HYYQ_PermanentFlag     -- T变量：永久奖励领取记录（字符串存储）
local INVITE_SUFFIX_VAR     = "好友邀请码"      -- T变量：邀请码随机后缀（4位字符串）
local DAILY_REWARD_VAR      = VarCfg.U_HYYQ_FriendInvitation  -- U变量：每日奖励状态（已配每日重置）

-- ========== 工具函数 ==========
local function getInviteCount(actor)
    return tonumber(gethumvar(actor, INVITE_COUNT_VAR)) or 0
end
local function setInviteCount(actor, val)
    sethumvar(actor, INVITE_COUNT_VAR, val)
end

local function getInvitedBy(actor)
    return tonumber(gethumvar(actor, INVITED_BY_VAR)) or 0
end
local function setInvitedBy(actor, val)
    sethumvar(actor, INVITED_BY_VAR, val)
end

-- 永久奖励标记（用字符串存储，如 "1,5,10,"）
local function getPermanentRewards(actor)
    return gethumvar(actor, PERMANENT_REWARD_VAR) or ""
end
local function setPermanentRewards(actor, s)
    sethumvar(actor, PERMANENT_REWARD_VAR, s)
end
local function hasPermanentReward(actor, threshold)
    local s = getPermanentRewards(actor)
    return string.find("," .. s .. ",", "," .. tostring(threshold) .. ",", 1, true) ~= nil
end
local function addPermanentReward(actor, threshold)
    local s = getPermanentRewards(actor)
    if s == "" then
        s = tostring(threshold)
    else
        s = s .. "," .. threshold
    end
    setPermanentRewards(actor, s)
end

-- 每日奖励状态（0:无,1:已领50,2:已领300,3:都领了）
local function getDailyState(actor)
    return tonumber(gethumvar(actor, DAILY_REWARD_VAR)) or 0
end
local function setDailyState(actor, state)
    sethumvar(actor, DAILY_REWARD_VAR, state)
end
local function isDailyRewardClaimed(actor, threshold)
    local state = getDailyState(actor)
    if threshold == 50 then
        return (state == 1 or state == 3)
    elseif threshold == 300 then
        return (state == 2 or state == 3)
    end
    return true
end
local function claimDailyReward(actor, threshold)
    local state = getDailyState(actor)
    if threshold == 50 then
        if state == 0 then
            state = 1
        elseif state == 2 then
            state = 3
        end
    elseif threshold == 300 then
        if state == 0 then
            state = 2
        elseif state == 1 then
            state = 3
        end
    end
    setDailyState(actor, state)
end

-- 通用发放奖励
local function giveReward(actor, rewardItems, desc)
    if not rewardItems then
        sendmsg(actor, 9, desc .. "奖励配置异常。")
        return false
    end
    local parts = {}
    for _, item in ipairs(rewardItems) do
        local str = item.itemname .. "#" .. item.cont
        if item.Bind and item.Bind ~= 0 then
            str = str .. "#" .. item.Bind
        end
        table.insert(parts, str)
    end
    local itemsStr = table.concat(parts, "&")
    giveitem(actor, itemsStr)
    return true
end

-- ========== 邀请码生成（账号ID + 随机4位数字） ==========
-- 获取邀请码后缀（4位字符串）
local function getInviteSuffix(actor)
    return getstr(actor, INVITE_SUFFIX_VAR) or ""
end

-- 生成或获取已有的后缀，确保唯一且永久固定
local function generateInviteSuffix(actor)
    local suffix = getInviteSuffix(actor)
    -- 如果已有合法的4位字符串则直接返回
    if suffix ~= "" and #suffix == 4 then
        return suffix
    end
    -- 生成新后缀并存储（T变量用setstr）
    suffix = string.format("%04d", math.random(0, 9999))
    setstr(actor, INVITE_SUFFIX_VAR, suffix)
   -- print("玩家["..username(actor).."] 新生成邀请码后缀: "..suffix)
    return suffix
end

-- 获取完整邀请码
local function getInviteCode(actor)
    local account = useraccount(actor)
    local suffix = generateInviteSuffix(actor)
    return account .. suffix
end

-- ========== 提交邀请码 ==========
local function submitInviteCode(actor, inputCode)

    if not hasbuff(actor, 9046) then
        sendmsg(actor, 9, "需领取无极金尊符解锁！")
        return
    end
    -- 防止重复填写
    if getInvitedBy(actor) ~= 0 then
        sendmsg(actor, 9, "您已经填写过邀请码，不可重复提交。")
        return
    end
    local code = tostring(inputCode or "")
    if code == "" then
        sendmsg(actor, 9, "请输入邀请码（账号ID+4位数字）。")
        return
    end
    -- 遍历在线玩家，寻找邀请码匹配的邀请人
    local inviterActor
    local players = getplaylist()
    for _, p in ipairs(players) do
        if getInviteCode(p) == code then
            inviterActor = p
            break
        end
    end
    if not inviterActor then
        sendmsg(actor, 9, "邀请码无效或邀请人当前不在线。")
        return
    end
    -- 不能自己邀请自己
    if inviterActor == actor then
        sendmsg(actor, 9, "不能填写自己的邀请码。")
        return
    end
    -- 增加邀请人计数
    local newCount = getInviteCount(inviterActor) + 1
    setInviteCount(inviterActor, newCount)
    -- 记录被邀请关系
    setInvitedBy(actor, userid(inviterActor))
    -- 通知双方
    local myName = username(actor)
    local inviterName = username(inviterActor)
    sendmsg(actor, 9, "您已成功绑定邀请人[" .. inviterName .. "]！")
    sendmsg(inviterActor, 9, "玩家[" .. myName .. "]通过您的邀请码完成了绑定，您当前成功邀请人数：" .. newCount)
    -- 刷新双方UI
    hyyqshowent.sendHyyqpData(actor)
    hyyqshowent.sendHyyqpData(inviterActor)
end

-- ========== 领取永久进度奖励 ==========
local function claimPermanentReward(actor, threshold)
    local count = getInviteCount(actor)
    if count < threshold then
        sendmsg(actor, 9, "邀请人数不足，需要至少邀请" .. threshold .. "人。")
        return
    end
    if hasPermanentReward(actor, threshold) then
        sendmsg(actor, 9, "该档奖励已领取过。")
        return
    end
    local rewardItems = jhzpdata[threshold]
    if giveReward(actor, rewardItems, "邀请" .. threshold .. "人") then
        addPermanentReward(actor, threshold)
        sendmsg(actor, 9, "成功领取邀请" .. threshold .. "人奖励！")
        hyyqshowent.sendHyyqpData(actor)
    end
end

-- ========== 领取每日奖励 ==========
local function claimDailyRewardFunc(actor, threshold)
    local count = getInviteCount(actor)
    if count < threshold then
        sendmsg(actor, 9, "邀请人数不足，需要≥" .. threshold .. "人。")
        return
    end
    if isDailyRewardClaimed(actor, threshold) then
        sendmsg(actor, 9, "今日该档奖励已领取过。")
        return
    end
    local rewardItems = jhzpdata["每日奖励"] and jhzpdata["每日奖励"][threshold]
    if giveReward(actor, rewardItems, "每日邀请" .. threshold .. "人") then
        claimDailyReward(actor, threshold)
        sendmsg(actor, 9, "成功领取每日邀请" .. threshold .. "人奖励！")
        hyyqshowent.sendHyyqpData(actor)
    end
end

-- ========== 登录初始化 ==========
function hyyqshowent.onLogin(actor)
    -- 确保邀请码后缀已生成
    local suffix = generateInviteSuffix(actor)
    --print("登录初始化 - 玩家["..username(actor).."]邀请码后缀: "..suffix)
end

-- ========== 按钮事件入口 ==========
function hyyqshowent.btnent(actor, btnid, Inputtxt)
    local btnid = tonumber(btnid) or 0
    local Inputtxt = tostring(Inputtxt) or ""

    if btnid == 0 then
        submitInviteCode(actor, Inputtxt)        -- 提交邀请码
    elseif btnid >= 1 and btnid <= 6 then
        local thresholds = {[1]=1, [2]=5, [3]=10, [4]=50, [5]=150, [6]=500}
        claimPermanentReward(actor, thresholds[btnid])
    elseif btnid == 7 then
        claimDailyRewardFunc(actor, 50)
    elseif btnid == 8 then
        claimDailyRewardFunc(actor, 300)
    else
        sendmsg(actor, 9, "未知操作。")
    end
end

-- ========== 下发UI数据 ==========
function hyyqshowent.sendHyyqpData(actor)

    local sclevel = 0
    
    if hasbuff(actor, 9046) then
        sclevel = 6
    end

    local data = {
        msgid = "好友邀请",
        config           = jhzpdata,
        inviteCode       = getInviteCode(actor),        -- 完整邀请码（账号ID+后缀）
        inviteCount      = getInviteCount(actor),       --邀请成功人数
        permanentRewards = getPermanentRewards(actor),      --邀请奖励领取记录
        dailyState       = getDailyState(actor),    --每日奖励状态
        sclevel       = sclevel,
    }
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(data))
end

-- ========== 事件注册 ==========
GameEvent.add(EventCfg.onLogin, function(actor)
    hyyqshowent.onLogin(actor)
end, hyyqshowent)

return hyyqshowent
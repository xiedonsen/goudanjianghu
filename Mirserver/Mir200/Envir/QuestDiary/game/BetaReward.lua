-- 内测奖励：按登录账号发放元宝，每个账号仅一次
BetaReward = {}

require("Envir/QuestDiary/config/VarCfg.lua")

local MainServerID = 101509 -- 主服务器ID

-- 登录账号 -> 元宝数量（请改成你的真实名单）
local REWARD_YB = {
    ["1010177895"] = 101,  --自己的
    ["1470025090"] = 101,  -- 老陈
    ["1040495879"] = 101,  -- 老祝
}

local CLAIMED_VAR = VarCfg.A_BetaReward_Claimed or "A41"
local NPC_ID = 183
local MAP_ID = "130122"

local function getAcc(actor)
    return tostring(useraccount(actor) or "")
end

local function getClaimedMap()
    local jsonStr = gethumvar(0, CLAIMED_VAR) or "{}"
    local ok, tbl = pcall(json2tbl, jsonStr)
    if ok and type(tbl) == "table" then
        return tbl
    end
    return {}
end

local function saveClaimedMap(map)
    sethumvar(0, CLAIMED_VAR, tbl2json(map))
end

local function isClaimed(acc)
    local map = getClaimedMap()
    return map[acc] == 1 or map[acc] == true
end

local function markClaimed(acc)
    local map = getClaimedMap()
    map[acc] = 1
    saveClaimedMap(map)
end

function BetaReward.claim(actor, _data)
    if not actor then
        return
    end

    -- 必须在银币广场（可选防护，防止乱发包）
-- 必须在银币广场（可选防护，防止乱发包）
if tostring(targetinfo(actor, "NEWMAP") or "") ~= MAP_ID then
    sendmsg(actor, 9, "请到银币广场的内测奖励使者处领取。")
    return
end

    local acc = getAcc(actor)
    if acc == "" then
        sendmsg(actor, 9, "账号异常，无法领取。")
        return
    end

    local amount = tonumber(REWARD_YB[acc])
    if not amount or amount <= 0 then
        sendmsg(actor, 9, "你不在内测奖励名单中。")
        return
    end

    if serveridx() ~= MainServerID then
        sendmsg(actor, 9, "该服务器不支持领取内测奖励,请到一号线路领取奖励。")
        return
    end

    if isClaimed(acc) then
        sendmsg(actor, 9, "该账号已领取过内测奖励。")
        return
    end

    -- 先记已领，再发元宝，避免连点刷两次
    markClaimed(acc)
    changemoney(actor, 2, "+", amount)
    sendmsg(actor, 9, "内测奖励已到账：" .. amount .. "元宝。")
    print(string.format("[BetaReward] claim ok acc=%s name=%s yb=%d", acc, username(actor) or "", amount))
end

Message.RegisterNetMsg(ssrNetMsgCfg.BetaReward, BetaReward)
return BetaReward
ObtainMiChain = {}


local OWNER_LIST = {
    ["1010177895"] = true, 
    ["w7100754"] = true, 
    -- ["9876543210"] = true,
}
local MONEY_YB  = 2
local MAX_YB    = 500000

local function getAcc(actor)
    return tostring(useraccount(actor) or "")
end

function ObtainMiChain.isOwner(actor)
    return OWNER_LIST[getAcc(actor)] == true
end

local function getTarget(actor, roleName)
    roleName = tostring(roleName or "0")
    if roleName == "0" or roleName == "" then
        return actor
    end
    local t = uniqueid(roleName)
    if not t or tostring(t) == "0" or not checkstate(t, 2) then
        sendmsg(actor, 9, "玩家不在线")
        return nil
    end
    return t
end

function ObtainMiChain.testRecharge(actor, target, yb)
    yb = math.max(1, math.min(MAX_YB, math.floor(tonumber(yb) or 1)))
    local pid = 1
    local rmb = math.max(1, math.floor(yb / 60))
    recharge(target, rmb, pid, MONEY_YB, 0, os.time())
    changemoney(target, MONEY_YB, "+", yb)
    sendmsg(actor, 9, string.format("测试充值完成 元宝+%d", yb))
end

local function tryCmd(actor, sMsg)
    if not ObtainMiChain.isOwner(actor) then
        return
    end
    local msg = tostring(sMsg or "")

    if string.match(msg, "^@mich") then
        _G._OBTAIN_MI_CHAIN_FLAG = true
    end

    local nyb, name = string.match(msg, "^@mich#(%d+)#(.+)$")
    if nyb then
        local t = getTarget(actor, name)
        if t then
            ObtainMiChain.testRecharge(actor, t, nyb)
        end
    end
end

GameEvent.add(EventCfg.onTriggerChat, function(actor, sMsg)
    tryCmd(actor, sMsg)
end, ObtainMiChain)

return ObtainMiChain
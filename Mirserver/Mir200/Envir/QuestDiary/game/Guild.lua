
Guild = {}
local filname = "Guild"
function Guild.buy(actor,data)
    local num = money(actor, 20)
    local total = tonumber(data.count) * tonumber(data.price)
    if num < total then 
        return sendmsg(actor,9,"门派贡献不足")
    end
    delItemNum(actor,20,total)
    local itemJson = {}
    itemJson[tonumber(data.Itemid)]= tonumber(data.count) 
    giveItmeByList(actor,itemJson)
    sendmsg(actor,9,"购买成功")
    Message.sendmsgEx(actor, "GuildMainPanel","UpdataPage2")
end
Message.RegisterNetMsg(ssrNetMsgCfg.Guild, Guild)
-- ========== 门派等级 Buff（4/5/6 级）==========
local GUILD_BUFF = {
    [4] = 150038,
    [5] = 150039,
    [6] = 150040,
}
local GUILD_BUFF_ALL = { 150038, 150039, 150040 }

local function clearGuildBuff(actor)
    for i = 1, #GUILD_BUFF_ALL do
        if hasbuff(actor, GUILD_BUFF_ALL[i]) then
            delbuff(actor, GUILD_BUFF_ALL[i])
        end
    end
end

local function getActorGuildLevel(actor)
    local guildObj = targetinfo(actor, "GUILDOBJID")
    guildObj = tonumber(guildObj) or 0
    if guildObj <= 0 then
        return 0
    end
    return tonumber(getguildinfo(guildObj .. "_13")) or 0
end
function Guild.syncMemberGuildLevel(actor)
    if not actor then
        return
    end
    local lv = getActorGuildLevel(actor)
    if lv > 0 then
        sethumvar(actor, VarCfg.U_GuildLevel, lv)
    else
        sethumvar(actor, VarCfg.U_GuildLevel, 0)
    end
end

function Guild.refreshGuildBuff(actor)
    if not actor then
        return
    end
    clearGuildBuff(actor)
    local lv = getActorGuildLevel(actor)
    if lv >= 6 then
        addbuff(actor, GUILD_BUFF[6])
    elseif lv == 5 then
        addbuff(actor, GUILD_BUFF[5])
    elseif lv == 4 then
        addbuff(actor, GUILD_BUFF[4])
    end
end

function Guild.refreshGuildBuffAll(guildObj)
    guildObj = tonumber(guildObj) or 0
    if guildObj <= 0 then
        return
    end
    local list = getguildmemberlist(guildObj)
    if not list then
        return
    end
    for i = 1, #list do
        local uid = tonumber(list[i])
        if uid and uid > 0 and checkstate(uid, 2) then
            Guild.refreshGuildBuff(uid)
        end
    end
end

-- 登录完成：补 buff（写在 loginend 之后）
GameEvent.add(EventCfg.onLoginEnd, function(actor)
    Guild.syncMemberGuildLevel(actor)
    Guild.refreshGuildBuff(actor)
end, Guild)

-- 进门派
GameEvent.add(EventCfg.onGuildaddmemberafter, function(actor, guildObj)
    Guild.refreshGuildBuff(actor)
end, Guild)

-- 退门派
GameEvent.add(EventCfg.onGuilddelmember, function(actor)
    clearGuildBuff(actor)
end, Guild)

-- 捐献/门派升级后：刷新全派在线成员（测试版升级也会走这里）
GameEvent.add(EventCfg.onGuildsetexp, function(actor, type, addexp, curLevel, curexp)
    local guildObj = targetinfo(actor, "GUILDOBJID")
    Guild.refreshGuildBuffAll(guildObj)
end, Guild)
return Guild
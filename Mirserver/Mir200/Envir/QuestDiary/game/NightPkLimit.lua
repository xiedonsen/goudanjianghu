NightPkLimit = {}

NightPkLimit.cfg = {
    enable = true,
    startHour = 0,
    endHour = 8,
    startMsg = "【秋雨江湖】夜间保护时段已开始(0:00-8:00)，除南明湖、北海冰宫外禁止PK",
    endMsg = "【秋雨江湖】夜间保护时段已结束(8:00)，全区恢复PK",
}

-- 0:00-8:00 禁止玩家PK的地图(黑名单); 未在表内=保持原PK规则
NightPkLimit.banMaps = {
    ["101002"] = true,      -- 泫勃派
    ["201002"] = true,      -- 三邪关
    ["301002"] = true,      -- 柳正关
    ["401002"] = true,      -- 天无阁1层
    ["402002"] = true,      -- 天无阁2层
    ["403002"] = true,      -- 天无阁3层
    ["501002"] = true,      -- 万寿阁1层
    ["502002"] = true,      -- 万寿阁2层
    ["503002"] = true,      -- 万寿阁3层
    ["601002"] = true,      -- 渊竹林
    ["701002"] = true,      -- 竹火林
    ["100102"] = true,      -- 神武门
    ["110102"] = true,      -- 柳善提督府
    ["200102"] = true,      -- 南明洞
    ["140122"] = true,      -- 血魔洞1层
    ["150122"] = true,      -- 血魔洞2层
    ["160122"] = true,      -- 血魔洞3层
    ["170122"] = true,      -- 地灵洞1层
    ["180122"] = true,      -- 地灵洞2层
    ["190122"] = true,      -- 地灵洞3层
    ["210122"] = true,      -- 松月关
    ["220122"] = true,      -- 百武关
}

function NightPkLimit.isBanTime()
    if not NightPkLimit.cfg or NightPkLimit.cfg.enable ~= true then
        return false
    end
    local h = hour(0)
    if h == nil then
        h = tonumber(os.date("%H")) or 0
    end
    local startH = tonumber(NightPkLimit.cfg.startHour) or 0
    local endH = tonumber(NightPkLimit.cfg.endHour) or 8
    return h >= startH and h < endH
end

function NightPkLimit.isBanMap(actor)
    local mapid = tostring(targetinfo(actor, "NEWMAP") or "")
    return NightPkLimit.banMaps[mapid] == true
end

function NightPkLimit.checkPlayerPk(actor, target)
    if not NightPkLimit.isBanTime() then
        return true
    end
    if not isplayer(actor) or not isplayer(target) or actor == target then
        return true
    end
    if not NightPkLimit.isBanMap(actor) then
        return true
    end
    sendmsg(actor, 9, "夜间保护时段(0:00-8:00)，仅南明湖，北海冰宫可以PK")

    return false
end

function NightPkLimit.tickGlobalTimer(nowHour, nowMinute, nowScond)
    if not NightPkLimit.cfg or NightPkLimit.cfg.enable ~= true then
        return
    end
    if nowMinute ~= 0 or nowScond ~= 0 then
        return
    end
    if nowHour == (tonumber(NightPkLimit.cfg.startHour) or 0) then
        sendmovemsg(0, 1, 255, 255, 150, 1, NightPkLimit.cfg.startMsg)
    elseif nowHour == (tonumber(NightPkLimit.cfg.endHour) or 8) then
        sendmovemsg(0, 1, 255, 255, 150, 1, NightPkLimit.cfg.endMsg)
    end
end

return NightPkLimit
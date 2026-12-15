RankReward = {}

require("Envir/QuestDiary/config/VarCfg.lua")
local GlobalData = require("Envir/QuestDiary/util/GlobalData.lua")

-- GlobalData 共享 key（主从互通，见 GlobalDataCfg）
local KEY_SNAP_DONE = "rankRewardSnapDone"
local KEY_MAIL_DONE = "rankRewardMailDone"
local KEY_SNAP_DATE = "rankRewardSnapDate"
local KEY_SNAP_DATA = "rankRewardSnapData"

RankReward.SNAP_HOUR = 23
RankReward.SNAP_MIN = 59
RankReward.MAIL_HOUR = 6
RankReward.MAIL_MIN = 0

-- 四榜道具邮件：第1/2/3名 -> 5011/5012/5013
RankReward.itemRankIds = {1, 2, 3, 4}

RankReward.boardNames = {
    [1] = "等级榜",
    [2] = "武勋榜",
    [3] = "攻击榜",
    [4] = "金币榜",
}

RankReward.snapScopes = {
    {camp = 0, job = 0},
}

RankReward.rewards = {
    _default = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
    [1] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
    [2] = {
        [1] = {{type = "item", itemId = 143, count = 5}},
        [2] = {{type = "item", itemId = 143, count = 2}},
        [3] = {{type = "item", itemId = 143, count = 1}},
    },
    [3] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
    [4] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
}

local function getRewardTable(rankId)
    return RankReward.rewards[rankId] or RankReward.rewards._default
end

local function buildBoardKey(rankId, camp, job)
    return tostring(rankId) .. "#" .. tostring(camp or 0) .. "#" .. tostring(job or 0)
end

local function sortField(rankId, camp, job, rankPos, field)
    local key = buildBoardKey(rankId, camp, job) .. "_" .. tostring(rankPos) .. "_" .. field
    local v = sortinfo(key)
    if v == nil then
        return ""
    end
    return tostring(v)
end

local function sortPlayerName(rankId, camp, job, rankPos)
    local name = sortField(rankId, camp, job, rankPos, "NAME")
    if name == "" or name == "0" then
        name = sortField(rankId, camp, job, rankPos, "USERNAME")
    end
    if name == "" or name == "0" then
        name = sortField(rankId, camp, job, rankPos, "Name")
    end
    return name
end
local SortConfig_rank = require("Envir/QuestDiary/game_config/SortConfig.lua")

local function toSortNum(v)
    return tonumber(v) or 0
end

-- 方案A：定榜直接取引擎排行榜第1/2/3名，不再按VALUE重排
local function collectTop3FromSort(rankId, camp, job)
    local ranks = {}
    local seen = {}
    local pos = 0
    for r = 1, 3 do
        local uid = sortField(rankId, camp, job, r, "USERID")
        if uid ~= "" and uid ~= "0" and not seen[uid] then
            seen[uid] = true
            pos = pos + 1
            table.insert(ranks, {
                pos = pos,
                uid = uid,
                name = sortPlayerName(rankId, camp, job, r),
                value = tostring(toSortNum(sortField(rankId, camp, job, r, "VALUE"))),
            })
        end
    end
    return ranks
end
local function isItemRank(rankId)
    for i = 1, #RankReward.itemRankIds do
        if RankReward.itemRankIds[i] == rankId then
            return true
        end
    end
    return false
end

-- 全局日期统一转字符串，避免数字与字符串比较失败
local function normDate(v)
    return tostring(v or "")
end

-- 读共享字符串（空则 ""）
local function gdGetStr(key)
    local v = GlobalData.get(key)
    if v == nil then
        return ""
    end
    if type(v) == "table" then
        return ""
    end
    return tostring(v)
end

-- 仅最小 UID 的在线玩家执行全服定榜/发奖，避免多人 5 秒定时器并发（仅主服）
local function isGlobalTickRunner(actor)
    if not actor then
        return false
    end
    local myUid = tonumber(userid(actor)) or 0
    if myUid <= 0 then
        return false
    end
    local list = getplaylist()
    if not list then
        return true
    end
    local minUid = nil
    for _, pid in pairs(list) do
        local uid = tonumber(userid(pid)) or 0
        if uid > 0 and (not minUid or uid < minUid) then
            minUid = uid
        end
    end
    if not minUid then
        return true
    end
    return myUid == minUid
end

-- 抢占主服共享标记：未占用返回 true，已被占用返回 false（从服不可写）
local function tryClaimGlobalFlag(key, val)
    val = normDate(val)
    if val == "" then
        return false
    end
    if not GlobalData._isMaster then
        return false
    end
    if normDate(gdGetStr(key)) == val then
        return false
    end
    GlobalData.set(key, val)
    return normDate(gdGetStr(key)) == val
end

-- 主服：旧 A/G 变量迁到 GlobalData（仅空时迁一次）
local function migrateFromLegacyIfNeeded()
    if not GlobalData._isMaster then
        return
    end
    if gdGetStr(KEY_SNAP_DATA) == "" then
        local legacy = gethumvar(0, VarCfg.A_RankReward_SnapData) or ""
        if legacy ~= "" then
            GlobalData.set(KEY_SNAP_DATA, legacy)
        end
    end
    if gdGetStr(KEY_SNAP_DATE) == "" then
        local legacy = gethumvar(0, VarCfg.A_RankReward_SnapDate) or ""
        if legacy ~= "" then
            GlobalData.set(KEY_SNAP_DATE, tostring(legacy))
        end
    end
    if gdGetStr(KEY_SNAP_DONE) == "" then
        local legacy = gethumvar(0, VarCfg.G_RankReward_SnapDone) or ""
        if legacy ~= "" and tostring(legacy) ~= "0" then
            GlobalData.set(KEY_SNAP_DONE, tostring(legacy))
        end
    end
    if gdGetStr(KEY_MAIL_DONE) == "" then
        local legacy = gethumvar(0, VarCfg.G_RankReward_MailDone) or ""
        if legacy ~= "" and tostring(legacy) ~= "0" then
            GlobalData.set(KEY_MAIL_DONE, tostring(legacy))
        end
    end
end

local function buildMailRewardStr(rewardList)
    local rewardstr = ""
    for i = 1, #rewardList do
        local it = rewardList[i]
        if it and it.type == "item" then
            local itemId = tonumber(it.itemId) or 0
            local count = tonumber(it.count) or 1
            if itemId > 0 and count > 0 then
                rewardstr = rewardstr .. itemId .. "#" .. count .. "&"
            end
        end
    end
    return rewardstr
end
-- 定榜/发奖全服播报文案(富文本, 参考掉落416格式, 配色不同)
RankReward.msgSnapTpl = "恭喜[color=#00E5FF][b]【排行榜定榜】[/b][/color] [color=#33a3f2][b]{0}[/b][/color] 已定榜三甲：[color=#FFD700][b]第1名{1}[/b][/color]、[color=#C0C0C0][b]第2名{2}[/b][/color]、[color=#CD853F][b]第3名{3}[/b][/color]"
RankReward.msgMailTpl = "[color=#FFA500][b]【排行奖励】[/b][/color] [color=#33a3f2][b]{0}[/b][/color]：第1名[color=#FFD700][b]{1}[/b][/color]、第2名[color=#C0C0C0][b]{2}[/b][/color]、第3名[color=#CD853F][b]{3}[/b][/color] [color=#98FB98][b]奖励已发至邮箱[/b][/color]"

local function pickTop3Names(board)
    local n1, n2, n3 = "-", "-", "-"
    if board and board.ranks then
        for r = 1, #board.ranks do
            local row = board.ranks[r]
            if row.pos == 1 then n1 = (row.name ~= "" and row.name) or row.uid end
            if row.pos == 2 then n2 = (row.name ~= "" and row.name) or row.uid end
            if row.pos == 3 then n3 = (row.name ~= "" and row.name) or row.uid end
        end
    end
    return n1, n2, n3
end

local function fillRankMsg(tpl, boardName, n1, n2, n3)
    local msg = tpl
    msg = msg:gsub("{0}", boardName or "")
    msg = msg:gsub("{1}", n1 or "-")
    msg = msg:gsub("{2}", n2 or "-")
    msg = msg:gsub("{3}", n3 or "-")
    return msg
end

function RankReward.broadcastRankMsg(actor, msg)
    if not actor or not msg or msg == "" then
        return
    end
    sendnoticemsg(actor, 255, 255, msg, 1)
end

function RankReward.broadcastSnapBoards(actor, boards)
    if not actor or not boards then
        return
    end
    for i = 1, #RankReward.itemRankIds do
        local rankId = RankReward.itemRankIds[i]
        local boardKey = buildBoardKey(rankId, 0, 0)
        local board = boards[boardKey]
        if board then
            local n1, n2, n3 = pickTop3Names(board)
            if n1 ~= "-" or n2 ~= "-" or n3 ~= "-" then
                local boardName = board.boardName or RankReward.boardNames[rankId] or ("榜" .. tostring(rankId))
                RankReward.broadcastRankMsg(actor, fillRankMsg(RankReward.msgSnapTpl, boardName, n1, n2, n3))
            end
        end
    end
end

function RankReward.takeSnapshot(actor)
    -- 定榜只在主服执行，写完 GlobalData 会广播到从服
    if not GlobalData._isMaster then
        return
    end
    local ymd = normDate(os.date("%Y%m%d"))
    if normDate(gdGetStr(KEY_SNAP_DONE)) == ymd then
        return
    end
    -- 先抢占，防止 23:59 多人在线重复定榜
    if not tryClaimGlobalFlag(KEY_SNAP_DONE, ymd) then
        return
    end

    local boards = {}
    for i = 1, #RankReward.itemRankIds do
        local rankId = RankReward.itemRankIds[i]
        for j = 1, #RankReward.snapScopes do
            local camp = RankReward.snapScopes[j].camp or 0
            local job = RankReward.snapScopes[j].job or 0
            local boardKey = buildBoardKey(rankId, camp, job)
            local ranks = collectTop3FromSort(rankId, camp, job)
            boards[boardKey] = {
                rankId = rankId,
                camp = camp,
                job = job,
                boardName = RankReward.boardNames[rankId] or ("榜" .. tostring(rankId)),
                ranks = ranks,
            }
        end
    end

    local snap = {snapDate = ymd, boards = boards}
    GlobalData.set(KEY_SNAP_DATE, ymd)
    GlobalData.set(KEY_SNAP_DATA, tbl2json(snap))
    RankReward.broadcastSnapBoards(actor, boards)
end

function RankReward.sendDailyReward(actor)
    if not actor then
        return
    end
    -- 发奖只在主服执行，避免各线各发一遍
    if not GlobalData._isMaster then
        return
    end
    local snapDate = normDate(gdGetStr(KEY_SNAP_DATE))
    if snapDate == "" then
        return
    end
    -- 先抢占，防止 6 点多人在线并发重复发奖
    if not tryClaimGlobalFlag(KEY_MAIL_DONE, snapDate) then
        return
    end

    local raw = gdGetStr(KEY_SNAP_DATA)
    if raw == "" then
        return
    end
    local snap = json2tbl(raw)
    if not snap or not snap.boards then
        return
    end

    for i = 1, #RankReward.itemRankIds do
        local rankId = RankReward.itemRankIds[i]
        local boardKey = buildBoardKey(rankId, 0, 0)
        local board = snap.boards[boardKey]
        if board and board.ranks then
            local n1, n2, n3 = "-", "-", "-"
            for r = 1, #board.ranks do
                local row = board.ranks[r]
                if row.pos == 1 then n1 = row.name ~= "" and row.name or row.uid end
                if row.pos == 2 then n2 = row.name ~= "" and row.name or row.uid end
                if row.pos == 3 then n3 = row.name ~= "" and row.name or row.uid end
            end
            local boardName = board.boardName or ("榜" .. tostring(rankId))
            RankReward.broadcastRankMsg(actor, fillRankMsg(RankReward.msgMailTpl, boardName, n1, n2, n3))

            local rewardTab = getRewardTable(rankId)
            for r = 1, #board.ranks do
                local row = board.ranks[r]
                local uid = tonumber(row.uid) or 0
                local pos = tonumber(row.pos) or 0
                if uid > 0 and pos >= 1 and pos <= 3 then
                    local items = rewardTab and rewardTab[pos]
                    local rewardstr = buildMailRewardStr(items)
                    if rewardstr ~= "" then
                        sendmail(uid, 1, "排行奖励", "恭喜获得" .. boardName .. "昨日排行第" .. tostring(pos) .. "名奖励", rewardstr, 86400 * 7)
                    end
                end
            end
        end
    end
end

function RankReward.querySnap(actor)
    if not actor then
        return
    end
    -- 从服打开面板前向主服拉一次最新镜像
    if not GlobalData._isMaster then
        GlobalData.sync(KEY_SNAP_DATA)
        GlobalData.sync(KEY_SNAP_DATE)
        GlobalData.sync(KEY_MAIL_DONE)
    end
    local raw = gdGetStr(KEY_SNAP_DATA)
    local boards = {}
    if raw ~= "" then
        local snap = json2tbl(raw)
        if snap and snap.boards then
            boards = snap.boards
        end
    end
    local msgdata = {
        msgid = "RankRewardSnap",
        snapDate = gdGetStr(KEY_SNAP_DATE),
        mailDoneDate = gdGetStr(KEY_MAIL_DONE),
        boards = boards,
    }
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(msgdata))
end

function RankReward.tryDailyTick(actor)
    if not actor then
        return
    end
    -- 定榜/发奖只在主服跑；从服不跑定时写
    if not GlobalData._isMaster then
        return
    end
    local t = os.date("*t")
    -- 5 秒定时器：每分钟只在 0~4 秒窗口执行，避免 6:00 整分钟重复 12 次
    if t.sec > 4 then
        return
    end
    -- 主服内只让一个在线玩家执行
    if not isGlobalTickRunner(actor) then
        return
    end
    if t.hour == RankReward.SNAP_HOUR and t.min == RankReward.SNAP_MIN then
        RankReward.takeSnapshot(actor)
    end
    if t.hour == RankReward.MAIL_HOUR and t.min == RankReward.MAIL_MIN then
        RankReward.sendDailyReward(actor)
    end
end

function RankReward.claim(actor, arg1, arg2, arg3, msgdata)
    if msgdata and msgdata.action == "querySnap" then
        RankReward.querySnap(actor)
        return
    end
    sendmsg(actor, 9, "排行奖励由系统于每日6点邮件发放!")
end
-- 排行邮件领取后自动使用，防止囤货
RankReward.autoUseItemIds = {
    [5011] = true,
    [5012] = true,
    [5013] = true,
}

local Item_cfg_rank = require("Envir/QuestDiary/game_config/Item.lua")

local function parseMailItemId(row)
    if type(row) ~= "table" then
        return 0, 0
    end
    -- 引擎 getmailitem 文档字段: Index / Count / Bind
    local itemId = tonumber(row.itemid or row.ItemId or row.itemId or row.Index or row.index or row.id or row[1]) or 0
    local count = tonumber(row.count or row.Count or row.num or row[2]) or 1
    return itemId, count
end

local function normalizeMailItemList(tab)
    if type(tab) ~= "table" then
        return nil
    end
    if tab.items then
        return tab.items
    end
    if tab.itemlist then
        return tab.itemlist
    end
    -- 单条附件: {"Index":5011,"Count":1,"Bind":0}
    if tab.Index or tab.index or tab.itemId or tab.ItemId or tab.itemid or tab.id then
        return { tab }
    end
    if tab[1] ~= nil then
        return tab
    end
    return nil
end

local function tryAutoUseRankMailItems(actor, itemJson)
    if not actor or not itemJson or itemJson == "" then
        return
    end
    -- 还不行时取消下一行注释，领邮件看黄字 JSON，测完删
    -- sendmsg(actor, 9, "RRmailJson=" .. tostring(itemJson))
    local tab = json2tbl(itemJson)
    if not tab then
        return
    end
    local list = normalizeMailItemList(tab)
    if not list then
        return
    end
    for i = 1, #list do
        local itemId, count = parseMailItemId(list[i])
        if RankReward.autoUseItemIds[itemId] then
            local cfg = Item_cfg_rank[itemId]
            local itemName = cfg and cfg.Name
            if itemName and itemName ~= "" then
                for n = 1, count do
                    eatitem(actor, itemName, 1)
                end
            end
        end
    end
end

require("Envir/QuestDiary/config/EventCfg.lua")
GameEvent.add(EventCfg.onGetMailItem, function(actor, mailid, mailtype, itemJson)
    tryAutoUseRankMailItems(actor, itemJson)
end, RankReward)

-- 模块加载：主服迁旧数据；从服向主服拉镜像
if GlobalData._isMaster then
    migrateFromLegacyIfNeeded()
else
    GlobalData.sync(KEY_SNAP_DATA)
    GlobalData.sync(KEY_SNAP_DATE)
    GlobalData.sync(KEY_SNAP_DONE)
    GlobalData.sync(KEY_MAIL_DONE)
end

return RankReward
qfsbshowent = {}

local VarCfg = require("Envir/QuestDiary/config/VarCfg.lua")
local GlobalData = require("Envir/QuestDiary/util/GlobalData.lua")

local QFSB_RECORD_KEY = "qfsbFirstRecord"

-- 全服首爆装备列表（itemid / 显示名 / 奖励）
local QfsbGearCfg = {
	-- 4武器 200元宝
	{itemid = 51012, gearname = "深渊刀",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 55012, gearname = "青魄剑",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 53012, gearname = "益宣枪",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 57012, gearname = "神臂弓",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 51112, gearname = "龙骨杖",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 52004, gearname = "城碧刀",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 56004, gearname = "血河剑",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 54004, gearname = "玄冥枪",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 58004, gearname = "魔音弓",     reward = {itemid = 2, count = 200, btnid = 1849}},
	{itemid = 51204, gearname = "赤魔杖",     reward = {itemid = 2, count = 200, btnid = 1849}},

	-- 7武器 500元宝
	{itemid = 51015, gearname = "渤海刀",     reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 55015, gearname = "天地剑",     reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 53015, gearname = "磐龙破魔枪", reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 57015, gearname = "九天神弓",   reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 51115, gearname = "圣天神杖",   reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 52007, gearname = "血吟刀",     reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 56007, gearname = "逐日追风剑", reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 54007, gearname = "灭世断魂枪", reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 58007, gearname = "冥魂魔弓",   reward = {itemid = 2, count = 500, btnid = 1849}},
	{itemid = 51207, gearname = "蚀天魔杖",   reward = {itemid = 2, count = 500, btnid = 1849}},

	-- 10武器 800元宝
	{itemid = 51018, gearname = "紫金盘龙刀", reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 55018, gearname = "霸王之剑",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 53018, gearname = "天人神枪",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 57018, gearname = "羿王神弓",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 51118, gearname = "太乙神杖",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 52010, gearname = "金刚破天斩", reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 56010, gearname = "惟尊剑",     reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 54010, gearname = "天魔神枪",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 58010, gearname = "诛神魔弓",   reward = {itemid = 2, count = 800, btnid = 1849}},
	{itemid = 51210, gearname = "无极魔杖",   reward = {itemid = 2, count = 800, btnid = 1849}},

	-- 13武器 1000元宝
	{itemid = 51021, gearname = "屠龙",       reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 55021, gearname = "轩辕",       reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 53021, gearname = "一丈威",     reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 57021, gearname = "腾龙神弓",   reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 51121, gearname = "降魔神杖",   reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 52013, gearname = "戮神",       reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 56013, gearname = "诛仙",       reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 54013, gearname = "五毒透龙枪", reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 58013, gearname = "冥王魔弓",   reward = {itemid = 2, count = 1000, btnid = 1849}},
	{itemid = 51213, gearname = "无天魔杖",   reward = {itemid = 2, count = 1000, btnid = 1849}},
}

local QfsbGearMap = {}
for i = 1, #QfsbGearCfg do
	local row = QfsbGearCfg[i]
	QfsbGearMap[tonumber(row.itemid)] = row
end

-- 解析 GlobalData 读出的首爆 JSON
local function parseFirstRecord(raw)
	if type(raw) == "table" then
		return raw
	end
	if type(raw) ~= "string" or raw == "" then
		return {}
	end
	local tab = json2tbl(raw)
	if type(tab) == "table" then
		return tab
	end
	return {}
end

-- 读取全服首爆记录（主从互通）
local function loadFirstRecord()
	return parseFirstRecord(GlobalData.get(QFSB_RECORD_KEY))
end

-- 主服启动：若 GlobalData 为空，把旧 A37 迁过来一次
local function migrateFromA37IfNeeded()
	if not GlobalData._isMaster then
		return
	end
	local cur = loadFirstRecord()
	if next(cur) ~= nil then
		return
	end
	local legacy = gethumvar(0, VarCfg.A_QfsbFirstRecord) or ""
	if legacy == "" or legacy == "{}" then
		return
	end
	GlobalData.set(QFSB_RECORD_KEY, legacy)
	print("[qfsbshowent] migrate A37 -> qfsbFirstRecord ok")
end

local function buildMailRewardStr(reward)
	if type(reward) ~= "table" then
		return ""
	end
	local itemId = tonumber(reward.itemid) or 0
	local count = tonumber(reward.count) or 0
	if itemId <= 0 or count <= 0 then
		return ""
	end
	return itemId .. "#" .. count
end

-- 尝试登记首爆（主服原子判断；支线走 serverbackcall 到主服）
local function tryFirstDrop(actor, itemid)
	if not actor or not isplayer(actor) then
		return
	end
	itemid = tonumber(itemid) or 0
	local cfg = QfsbGearMap[itemid]
	if not cfg then
		return
	end

	local key = tostring(itemid)
	local record = loadFirstRecord()
	if record[key] and record[key].name and record[key].name ~= "" then
		return
	end

	local roleName = username(actor) or targetinfo(actor, "NAME") or "未知玩家"
	local uid = tonumber(userid(actor)) or 0
	if uid <= 0 then
		return
	end

	local gearName = cfg.gearname or key
	local ctx = {
		itemid = itemid,
		name = roleName,
		uid = uid,
		time = os.time(),
		gearName = gearName,
		rewardStr = buildMailRewardStr(cfg.reward),
	}

	GlobalData.submitAction(QFSB_RECORD_KEY, "tryFirstDrop", ctx)

	-- 主服同步路径：登记成功再给本人飘字（支线异步，靠邮件+全服公告）
	if GlobalData._isMaster then
		local after = loadFirstRecord()
		if after[key] and tonumber(after[key].uid) == uid then
			sendmsg(actor, 9, "恭喜！您是全服第一个爆出【" .. gearName .. "】的玩家，奖励已发至邮件！")
		end
	end
end

local function onMonDropItem(actor, itemobj, monid, x, y, itemid)
	tryFirstDrop(actor, itemid)
end

GameEvent.add(EventCfg.onMonDropItemEX, onMonDropItem, qfsbshowent)

local function buildPanelList()
	local record = loadFirstRecord()
	local list = {}
	for i = 1, #QfsbGearCfg do
		local row = QfsbGearCfg[i]
		local key = tostring(row.itemid)
		local rec = record[key]
		list[i] = {
			itemid = row.itemid,
			gearname = row.gearname,
			reward = row.reward,
			firstName = (rec and rec.name) or "",
			firstUid = (rec and rec.uid) or 0,
			firstTime = (rec and rec.time) or 0,
		}
	end
	return list
end

function qfsbshowent.btnes(actor, btnid)
	btnid = tonumber(btnid) or 0
end

function qfsbshowent.sendLeichongData(actor)
	if not GlobalData._isMaster then
		GlobalData.sync(QFSB_RECORD_KEY)
	end
	local msgdata = {
		msgid = "首爆",
		gearList = buildPanelList(),
	}
	sendmymsg(actor, 21020, 0, 0, 0, tbl2json(msgdata))
end

-- 模块加载：主服迁旧数据；支线向主服拉最新镜像
if GlobalData._isMaster then
	migrateFromA37IfNeeded()
else
	GlobalData.sync(QFSB_RECORD_KEY)
end

return qfsbshowent
kbzlshowent = {}

local VarCfg = require("Envir/QuestDiary/config/VarCfg.lua")

local kbzlcfg = {
	moneyid = 2,  -- 狂暴之力消耗元宝ID
	moneycont = 10,  -- 狂暴之力消耗元宝
	buffid = 150041,  -- 狂暴之力BuffID
	appearSlot = 12,  -- 狂暴之力特效Slot
	appearFx = 500048,  -- 狂暴之力特效ID
	revengeGoldMoneyId = 1,  -- 复仇查询消耗金币ID
	revengeQueryCost = 1000000,  -- 复仇查询消耗金币
	revengeQueryYbMoneyId = 2,  -- 复仇查询消耗元宝ID
	revengeQueryYbCost = 5,  	-- 复仇查询元宝
	revengePowerMoneyId = 2,  -- 复仇之力消耗元宝ID
	revengePowerCost = 50,  -- 复仇之力消耗元宝
	revengePowerDurationSec = 1800,  -- 复仇之力持续时间
	revengeIgnoreDefPct = 30,  -- 无视防御百分比
}


local REVENGE_MAX = 10
local REVENGE_TIMER_ID = 208

local function countTab(t)
	local n = 0
	for _ in pairs(t) do
		n = n + 1
	end
	return n
end

local function loadRevengeList(actor)
	local raw = gethumvar(actor, VarCfg.T_KbzlRevengeList) or ""
	if raw == "" then
		return {}
	end
	local tab = json2tbl(raw)
	if type(tab) ~= "table" then
		return {}
	end
	return tab
end

local function saveRevengeList(actor, tab)
	sethumvar(actor, VarCfg.T_KbzlRevengeList, tbl2json(tab or {}))
end
local function getRevengePowerExpire(actor)
	return tonumber(gethumvar(actor, VarCfg.U_KbzlRevengePowerExpire)) or 0
end

local function setRevengePowerExpire(actor, expire)
	sethumvar(actor, VarCfg.U_KbzlRevengePowerExpire, tonumber(expire) or 0)
end

local function isOnRevengeList(actor, target)
	if not actor or not target or not isplayer(target) then
		return false
	end
	local tuid = tostring(userid(target) or "")
	if tuid == "" then
		return false
	end
	local tab = loadRevengeList(actor)
	if tab[tuid] then
		return true
	end
	for _, entry in pairs(tab) do
		if type(entry) == "table" and tostring(entry.uid or "") == tuid then
			return true
		end
	end
	return false
end

function kbzlshowent.clearRevengePower(actor, tip)
	if not actor then
		return
	end
	setRevengePowerExpire(actor, 0)
	setint(actor, "复仇之力开启", 0)
	setint(actor, "复仇之力到期", 0)
	if tip and tip ~= "" then
		sendmsg(actor, 9, tip)
	end
end

local function isRevengePowerActive(actor)
	if not actor then
		return false
	end
	local expire = getRevengePowerExpire(actor)
	if expire <= 0 then
		return false
	end
	if os.time() >= expire then
		kbzlshowent.clearRevengePower(actor, "复仇之力已结束")
		return false
	end
	return true
end

function kbzlshowent.applyRevengePkHarm(actor, target, result)
	result = tonumber(result) or 0
	if result <= 0 then
		return result
	end
	if not isplayer(actor) or not isplayer(target) then
		return result
	end
	if not isRevengePowerActive(actor) then
		return result
	end
	if not isOnRevengeList(actor, target) then
		return result
	end
	local def = tonumber(scriptabil(target, 52)) or 0
	local pct = tonumber(kbzlcfg.revengeIgnoreDefPct) or 0
	if def > 0 and pct > 0 then
		result = result + math.floor(def * pct / 100)
	end
	return result
end

local function findOnlinePlayerByUid(uid)
	uid = tostring(uid or "")
	if uid == "" then
		return nil
	end
	local list = getplaylist() or {}
	for _, p in ipairs(list) do
		if tostring(userid(p)) == uid then
			return p
		end
	end
	return nil
end

local function snapPosFromActor(entry, p)
	entry.online = 1
	entry.mapid = tostring(targetinfo(p, "NEWMAP") or "")
	entry.x = tonumber(targetinfo(p, "X")) or 0
	entry.y = tonumber(targetinfo(p, "Y")) or 0
	entry.mapname = tostring(targetinfo(p, "MAPTITLE") or "")
	entry.name = username(p) or entry.name or ""
end

function kbzlshowent.refreshRevengeCoords(actor)
	local tab = loadRevengeList(actor)
	for uid, entry in pairs(tab) do
		local p = findOnlinePlayerByUid(uid)
		if p then
			snapPosFromActor(entry, p)
		else
			entry.online = 0
		end
	end
	saveRevengeList(actor, tab)
	return tab
end

function kbzlshowent.buildRevengeListForClient(actor)
	
	local tab = loadRevengeList(actor)
	local arr = {}
	for _, v in pairs(tab) do
		arr[#arr + 1] = v
	end
	table.sort(arr, function(a, b)
		return (a.killTime or 0) > (b.killTime or 0)
	end)
	return arr
end

function kbzlshowent.startRevengeTimer(actor)
	if getint(actor, "狂暴复仇定时器已开") == 1 then
		return
	end
	setint(actor, "狂暴复仇定时器已开", 1)
	addtimerex(actor, REVENGE_TIMER_ID, 3000, -1, "@ontimer208", "")
end

function kbzlshowent.tryAddRevenge(victim, killer)
	if not victim or not killer then
		return
	end
	if not isplayer(killer) or killer == victim then
		return
	end
	if not hasbuff(victim, kbzlcfg.buffid) then
		return
	end
	local uid = tostring(userid(killer))
	local tab = loadRevengeList(victim)
	if not tab[uid] and countTab(tab) >= REVENGE_MAX then
		sendmsg(victim, 9, "复仇名单已满(" .. REVENGE_MAX .. "人)")
		return
	end
	local entry = tab[uid] or {}
	entry.uid = uid
	entry.name = username(killer) or entry.name or ""
	snapPosFromActor(entry, killer)
	entry.killTime = os.time()
	tab[uid] = entry
	saveRevengeList(victim, tab)
	
	sendmsg(victim, 9, "已记入复仇名单：【" .. (entry.name or "") .. "】")
end

function kbzlshowent.tryCompleteRevenge(killer, dead)
	if not killer or not dead then
		return
	end
	if not isplayer(killer) or not isplayer(dead) then
		return
	end
	local uid = tostring(userid(dead))
	local tab = loadRevengeList(killer)
	local entry = tab[uid]
	if not entry then
		return
	end
	local name = entry.name or username(dead) or ""
	tab[uid] = nil
	saveRevengeList(killer, tab)
	sendmsg(killer, 9, "复仇成功！已击败【" .. name .. "】")
	local exp = getRevengePowerExpire(killer)
	if exp > os.time() then
		kbzlshowent.clearRevengePower(killer, "复仇成功，复仇之力已结束")
		kbzlshowent.sendLeichongData(killer)
	end
end


local function setKbzlAppear(actor, on)
	-- if  on then
	-- 	changescriptappear(actor, kbzlcfg.appearSlot, kbzlcfg.appearFx)
	-- else
	-- 	changescriptappear(actor, kbzlcfg.appearSlot, 0)
	-- 	if WuXun_file and WuXun_file.refreshChestAppear then
	-- 		WuXun_file:refreshChestAppear(actor)
	-- 	end
	-- end
	
	if not on then
		if WuXun_file and WuXun_file.refreshChestAppear then
			WuXun_file:refreshChestAppear(actor)
		end
	end
	
end

local function addKbzlBuff(actor)
	addbuff(actor, kbzlcfg.buffid, 0, 1)
	setKbzlAppear(actor, true)
end
function kbzlshowent.btnes(actor, btnid, arg3)
	local btnid = tonumber(btnid) or 0
	
	if btnid == 1 then
		local n = btnid
		local cur = getint(actor, "狂暴位标志切换") or 0
		local val = math.floor(2 ^ (n - 1))
		local checked = math.floor(cur / val) % 2 == 1
		if checked then
			cur = cur - val
		else
			cur = cur + val
		end
		setint(actor, "狂暴位标志切换", cur)
		kbzlshowent.sendLeichongData(actor)
	end
	
	if btnid == 2 then
		local GoldCont = money(actor, kbzlcfg.moneyid)
		if hasbuff(actor, kbzlcfg.buffid) then
			sendmsg(actor, 9, "已有狂暴之力,不能重复开启!")
			return
		end
		
		if GoldCont >= kbzlcfg.moneycont then
			changemoney(actor, kbzlcfg.moneyid, "-", kbzlcfg.moneycont)
			addKbzlBuff(actor)
			sendmsg(actor, 9, "汲取狂暴之力成功，解除所有保护!")
			
			kbzlshowent.sendLeichongData(actor)
		else
			sendmsg(actor, 9, "元宝不足"..kbzlcfg.moneycont)
		end
	end
	
	if btnid == 3 then
		local tab = loadRevengeList(actor)
		if not tab or next(tab) == nil then
			sendmsg(actor, 9, "暂无复仇对象")
			return
		end
		local hasOnline = false
		for uid, _ in pairs(tab) do
			if findOnlinePlayerByUid(uid) then
				hasOnline = true
				break
			end
		end
		if not hasOnline then
			sendmsg(actor, 9, "对方不在线")
			return
		end
		local payMode = tonumber(arg3) or 1
		if payMode == 2 then
			local mid = kbzlcfg.revengeQueryYbMoneyId or 2
			local cost = kbzlcfg.revengeQueryYbCost or 5
			if money(actor, mid) < cost then
				sendmsg(actor, 9, "元宝不足" .. cost)
				return
			end
			changemoney(actor, mid, "-", cost)
		else
			local goldId = kbzlcfg.revengeGoldMoneyId or 1
			local cost = kbzlcfg.revengeQueryCost or 1000000
			if money(actor, goldId) < cost then
				sendmsg(actor, 9, "金币不足" .. cost)
				return
			end
			changemoney(actor, goldId, "-", cost)
		end
		kbzlshowent.refreshRevengeCoords(actor)
		kbzlshowent.sendLeichongData(actor)
		return
	end
	if btnid == 4 then
		local tab = loadRevengeList(actor)
		if not tab or next(tab) == nil then
			sendmsg(actor, 9, "暂无复仇对象，无法开启复仇之力")
			return
		end
		if isRevengePowerActive(actor) then
			sendmsg(actor, 9, "复仇之力已开启")
			return
		end
		local mid = kbzlcfg.revengePowerMoneyId or kbzlcfg.moneyid or 2
		local cost = kbzlcfg.revengePowerCost or 10
		if money(actor, mid) < cost then
			sendmsg(actor, 9, "元宝不足" .. cost)
			return
		end
		changemoney(actor, mid, "-", cost)
		local sec = tonumber(kbzlcfg.revengePowerDurationSec) or 1800
		setRevengePowerExpire(actor, os.time() + sec)
		setint(actor, "复仇之力开启", 1)
		setint(actor, "复仇之力到期", os.time() + sec)
		sendmsg(actor, 9, "复仇之力已开启，30分钟内对复仇对象破防生效")
		kbzlshowent.sendLeichongData(actor)
		return
	end
	if btnid == 5 then
		if not isRevengePowerActive(actor) then
			sendmsg(actor, 9, "当前未开启复仇之力")
			return
		end
		kbzlshowent.clearRevengePower(actor, "已手动关闭复仇之力")
		kbzlshowent.sendLeichongData(actor)
		return
	end
	if btnid == 6 then
		if not hasbuff(actor, kbzlcfg.buffid) then
			sendmsg(actor, 9, "当前未开启狂暴之力")
			return
		end
		delbuff(actor, kbzlcfg.buffid)
		setKbzlAppear(actor, false)
		sendmsg(actor, 9, "已手动关闭狂暴之力")
		kbzlshowent.sendLeichongData(actor)
		return
	end
	if btnid == 7 then
		if kbzlMazeEnt and kbzlMazeEnt.tryEnter then
			local n = tonumber(arg3) or 0
			local payType = n % 10
			local tierId = math.floor(n / 10)
			kbzlMazeEnt.tryEnter(actor, payType, tierId)
		end
		return
	end
end

function kbzlshowent.OnKillRole(actor, target)
	kbzlshowent.tryCompleteRevenge(target, actor)
	kbzlshowent.tryAddRevenge(actor, target)
	local hadRage = hasbuff(actor, kbzlcfg.buffid)
	if hadRage and isplayer(target) then
		delbuff(actor, kbzlcfg.buffid)
		setKbzlAppear(actor, false)
		changemoney(target, kbzlcfg.moneyid, "+", 5)
		sendmsg(target, 9, "您已击杀拥有狂暴之力的玩家,获得5元宝!")
	end
	
	if isplayer(target) then
		local changeval = getint(actor, "狂暴位标志切换") or 0
		if changeval == 1 and hadRage then
			local GoldCont = money(actor, kbzlcfg.moneyid)
			if GoldCont >= kbzlcfg.moneycont then
				changemoney(actor, kbzlcfg.moneyid, "-", kbzlcfg.moneycont)
				addKbzlBuff(actor)
				sendmsg(actor, 9, "自动汲取狂暴之力成功!")
			else
				sendmsg(actor, 9, "自动汲取狂暴之力失败,元宝不足"..kbzlcfg.moneycont)
			end
		end
	end
end

function kbzlshowent.sendLeichongData(actor)
	local vule = 0
	if hasbuff(actor, kbzlcfg.buffid) then
		vule = 1
	end
	
	local rpLeft = 0
	local exp = getRevengePowerExpire(actor)
	if exp > os.time() then
		rpLeft = exp - os.time()
	end
	
	local msgdata = {
		msgid = "对决",
		checkvule = getint(actor, "狂暴位标志切换"),
		hasbuffvule = vule,
		revengeList = kbzlshowent.buildRevengeListForClient(actor),
		hasRevengePower = (rpLeft > 0) and 1 or 0,
		revengePowerLeftSec = rpLeft,
		mazePkKillShow = 0,
		mazePkCost = 10,
		mazeYuanbaoCost = 50,
		mazeDailyLeft = 1,
		mazeMapName = "北海冰宫2层",  -- 狂暴迷宫地图名字
	}
	if kbzlMazeEnt and kbzlMazeEnt.buildClientData then
		local maze = kbzlMazeEnt.buildClientData(actor)
		for k, v in pairs(maze) do
			msgdata[k] = v
		end
	end
	if factionWar and factionWar.buildClientPanelData then
		local fw = factionWar.buildClientPanelData(actor)
		for k, v in pairs(fw) do
			msgdata[k] = v
		end
	end
	sendmymsg(actor, 21020, 0, 0, 0, tbl2json(msgdata))
end

-- 玩家死亡
--target敌方对象
GameEvent.add(EventCfg.onPlayDie, function(actor, target)
	kbzlshowent.OnKillRole(actor, target)
end, kbzlshowent)

GameEvent.add(EventCfg.onLogin, function(actor)
	if hasbuff(actor, kbzlcfg.buffid) then
		setKbzlAppear(actor, true)
	end
	local exp = getRevengePowerExpire(actor)
	if exp > 0 and os.time() >= exp then
		kbzlshowent.clearRevengePower(actor)
	end
end, kbzlshowent)

function g_ontimer208(actor, obj, id)
	local p = obj or actor
	if not p then
		return
	end
	local tab = kbzlshowent.refreshRevengeCoords(p)
	if not tab or next(tab) == nil then
		setint(p, "狂暴复仇定时器已开", 0)
	end
end

return kbzlshowent

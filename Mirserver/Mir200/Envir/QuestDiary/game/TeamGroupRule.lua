TeamGroupRule = TeamGroupRule or {}

-- ============================================================
-- 上半：配置（只改这里）
-- ============================================================
local JOB_GONG  = 1   -- 弓手
local JOB_DAO   = 5   -- 刀客
local JOB_DOCTOR = 4  -- 医生

local MAX_SAME_JOB = 3          -- 刀客/弓手在线同队上限
local DOCTOR_EXP_EXTRA_PCT = 5  -- 医生本人经验再+5%
local DOCTOR_DROP_EXTRA = 2     -- 医生杀怪爆率参数+2
local JINFU_BUFF = 9046         -- 无极金尊符（银尊/赤炼不算）
local BASE_DROP_RATE = 50       -- 无金符时的打怪爆率修改底数（日后只改这一处）
-- 在线同地图人数 -> 经验加成%（先加在总池上，再平分）
local COUNT_EXP_BONUS = {
	[2] = 10,
	[3] = 15,
	[4] = 20,
	[5] = 25,
	[6] = 30,
	[7] = 35,
	[8] = 45,
}

-- ============================================================
-- 下半：函数（一般不用改）
-- ============================================================

local function splitMemberIds(gid)
	gid = tonumber(gid) or 0
	if gid <= 0 then
		return {}
	end
	local memberStr = groupinfo(gid .. "_5")
	if not memberStr or memberStr == "" then
		return {}
	end
	local tab = string.split(memberStr, "#")
	local list = {}
	for i = 1, #tab do
		local pid = tonumber(tab[i])
		if pid and pid > 0 then
			list[#list + 1] = pid
		end
	end
	return list
end

local function isActorOnline(pid)
	pid = tonumber(pid) or 0
	if pid <= 0 then
		return false
	end
	local lv = currabil(pid, 0)
	return lv ~= nil and lv >= 0
end

local function countOnlineJobs(gid)
	local numDao, numGong = 0, 0
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			local j = tonumber(job(pid)) or 0
			if j == JOB_DAO then
				numDao = numDao + 1
			elseif j == JOB_GONG then
				numGong = numGong + 1
			end
		end
	end
	return numDao, numGong
end
local function findMemberInGroupByName(gid, roleName)
	if not roleName or roleName == "" then
		return nil
	end
	for _, pid in ipairs(splitMemberIds(gid)) do
		local storedName = targetinfo(pid, "NAME")
		-- 离线/幽灵成员 NAME 可能为空，禁止对 nil 做 find
		if not storedName or storedName == "" then
			-- continue
		elseif storedName == roleName then
			return pid
		elseif string.find(storedName, roleName, 1, true) then
			return pid
		elseif string.find(roleName, storedName, 1, true) then
			return pid
		end
	end
	return nil
end

local function countOnlineDoctors(gid, skipPid)
	local n = 0
	skipPid = tonumber(skipPid) or 0
	for _, pid in ipairs(splitMemberIds(gid)) do
		if pid ~= skipPid and isActorOnline(pid) and tonumber(job(pid)) == JOB_DOCTOR then
			n = n + 1
		end
	end
	return n
end
function TeamGroupRule.getCountExpBonusPct(memberCount)
	memberCount = tonumber(memberCount) or 0
	if memberCount < 2 then
		return 0
	end
	if memberCount > 8 then
		memberCount = 8
	end
	return COUNT_EXP_BONUS[memberCount] or 0
end
function TeamGroupRule.getOnlineMemberCount(gid)
	gid = tonumber(gid) or 0
	if gid <= 0 then
		return 0
	end
	local n = 0
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			n = n + 1
		end
	end
	return n
end

function TeamGroupRule.buildExpBonusTip(memberCount)
	memberCount = tonumber(memberCount) or 0
	local pct = TeamGroupRule.getCountExpBonusPct(memberCount)
	if memberCount < 2 then
		return string.format(
			"当前队伍%d人，暂无人数经验加成（同图在线至少2人打怪才生效）",
			memberCount
		)
	end
	return string.format(
		"当前队伍%d人，人数经验加成+%d%%",
		memberCount, pct
	)
end

function TeamGroupRule.notifyGroupExpBonus(gid, skipPid)
	gid = tonumber(gid) or 0
	if gid <= 0 then
		return
	end
	local count = TeamGroupRule.getOnlineMemberCount(gid)
	local msg = TeamGroupRule.buildExpBonusTip(count)
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) and pid ~= skipPid then
			sendmsg(pid, 9, msg)
		end
	end
end
function TeamGroupRule.buildDoctorTeamTip()
	return "队伍中有医生：同图在线打怪时，经验+"
		.. tostring(DOCTOR_EXP_EXTRA_PCT)
		.. "%"
end



function TeamGroupRule.notifyDoctorJoinBonus(gid, newMemberPid)
	gid = tonumber(gid) or 0
	newMemberPid = tonumber(newMemberPid) or 0
	if gid <= 0 then
		return
	end
	local onlineCount = TeamGroupRule.getOnlineMemberCount(gid)
	if onlineCount < 2 then
		return
	end
	local doctorCount = countOnlineDoctors(gid, nil)
	if doctorCount < 1 then
		return
	end

	local shouldTip = false
	if newMemberPid > 0 and tonumber(job(newMemberPid)) == JOB_DOCTOR then
		if countOnlineDoctors(gid, newMemberPid) == 0 then
			shouldTip = true
		end
	elseif onlineCount == 2 and countOnlineDoctors(gid, newMemberPid) >= 1 then
		-- 医生是队长、第2人入队（含找不到新队员 id 的情况）
		shouldTip = true
	end
	if not shouldTip then
		return
	end

	local teamMsg = TeamGroupRule.buildDoctorTeamTip()
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			sendmsg(pid, 9, teamMsg)
			if tonumber(job(pid)) == JOB_DOCTOR then
				sendmsg(pid, 9, "医生特殊加成：打怪爆率+2%")
			end
		end
	end
end
-- 同队且在线人数>=2（不限地图，用于医生爆率/医生经验判定）
function TeamGroupRule.isInPartyWithOthers(actor)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return false
	end
	local onlineCount = 0
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			onlineCount = onlineCount + 1
		end
	end
	return onlineCount >= 2
end

-- 击杀者同地图、在线队友（含自己）
function TeamGroupRule.getSameMapOnlineMembers(actor)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return {}
	end
	local mapid = targetinfo(actor, "NEWMAP")
	local out = {}
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) and targetinfo(pid, "NEWMAP") == mapid then
			out[#out + 1] = pid
		end
	end
	return out
end
function TeamGroupRule.hasGoldenTalisman(actor)
	if not actor then
		return false
	end
	return hasbuff(actor, JINFU_BUFF) and true or false
end

function TeamGroupRule.isGoldenTalismanPairOk(actorA, actorB)
	return TeamGroupRule.hasGoldenTalisman(actorA) == TeamGroupRule.hasGoldenTalisman(actorB)
end

function TeamGroupRule.canJoinByGoldenTalisman(gid, newActor)
	gid = tonumber(gid) or 0
	newActor = tonumber(newActor) or 0
	if newActor <= 0 then
		return true
	end
	if gid <= 0 then
		return true
	end
	-- 队伍列表里是 userid，入参 newActor 是在线对象，统一后再跳过自己
	local newUid = tonumber(userid(newActor)) or newActor
	local newHas = TeamGroupRule.hasGoldenTalisman(newActor)
	for _, pid in ipairs(splitMemberIds(gid)) do
		-- 掉线成员占着队伍位时 hasbuff 常读不准，只和当前在线队友比金符
		if pid ~= newActor and pid ~= newUid and isActorOnline(pid) then
			if TeamGroupRule.hasGoldenTalisman(pid) ~= newHas then
				return false
			end
		end
	end
	return true
end

function TeamGroupRule.tipGoldenTalismanBlocked(actor)
	if not actor then
		return
	end
	sendmsg(actor, 9, "金符玩家与非金符玩家无法组队")
end

function TeamGroupRule.wouldExceedJobLimit(gid, newActor)
	gid = tonumber(gid) or 0
	newActor = tonumber(newActor) or 0
	if gid <= 0 or newActor <= 0 then
		return false
	end
	local numDao, numGong = countOnlineJobs(gid)
	local j = tonumber(job(newActor)) or 0
	if j == JOB_DAO and numDao >= MAX_SAME_JOB then
		return true, "dao"
	end
	if j == JOB_GONG and numGong >= MAX_SAME_JOB then
		return true, "gong"
	end
	return false
end

function TeamGroupRule.isJobBlocked(actor)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return false
	end
	local numDao, numGong = countOnlineJobs(gid)
	if numDao > MAX_SAME_JOB then
		return true, "dao"
	end
	if numGong > MAX_SAME_JOB then
		return true, "gong"
	end
	return false
end

function TeamGroupRule.tipJobBlocked(actor, reason)
	if not actor then
		return
	end
	local msg = "队伍中同职业在线人数过多，无法获得经验和掉落！"
	if reason == "dao" then
		msg = "队伍中在线刀客已超过" .. MAX_SAME_JOB .. "人，无法获得经验和掉落！"
	elseif reason == "gong" then
		msg = "队伍中在线弓手已超过" .. MAX_SAME_JOB .. "人，无法获得经验和掉落！"
	end
	sendmsg(actor, 9, msg)
end

function TeamGroupRule.tipJoinBlocked(actor, reason)
	if not actor then
		return
	end
	if reason == "dao" then
		sendmsg(actor, 9, "队伍中在线刀客已满" .. MAX_SAME_JOB .. "人，无法加入！")
	elseif reason == "gong" then
		sendmsg(actor, 9, "队伍中在线弓手已满" .. MAX_SAME_JOB .. "人，无法加入！")
	else
		sendmsg(actor, 9, "队伍职业人数已满，无法加入！")
	end
end

function TeamGroupRule.refreshDropRate(actor)
	if not actor then
		return
	end
	-- 打怪爆率参数 = 底数 + 154属性 + 下方固定加成（唯一入口，勿在 QF 别处写 killmonburstrate）
	local drop = BASE_DROP_RATE
	-- 154：金符 Buff 154#6800 等会自动叠在这里（6800 -> +68）
	local burstrate = abil(actor, 154) or 0
	drop = drop + math.floor(burstrate / 100)
	-- 固定玩法加成（日后新的 +N 只加在本段）
	if tonumber(job(actor)) == JOB_DOCTOR and TeamGroupRule.isInPartyWithOthers(actor) then
		drop = drop + DOCTOR_DROP_EXTRA
	end

	killmonburstrate(actor, drop, 3600 * 24 * 30)
end

function TeamGroupRule.refreshGroupDropRates(gid)
	gid = tonumber(gid) or 0
	if gid <= 0 then
		return
	end
	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			TeamGroupRule.refreshDropRate(pid)
		end
	end
end
-- 强制退队前通知全队在线成员（须在 exitgroup 之前调用）
-- 用带背景的 messagebox（需点确定）+ 飘字留底
-- 强制退队前通知：
-- 被踢的是队长 → 全队弹窗（队会解散）
-- 被踢的不是队长 → 只弹被踢者，其他队员仅文字说明
function TeamGroupRule.notifyMatesBeforeForceLeave(actor, tipMsg)
	if not actor or not tipMsg or tipMsg == "" then
		return
	end
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return
	end
	local skipPid = tonumber(actor) or 0
	local skipUid = tonumber(userid(actor)) or 0
	local masterId = tonumber(groupmasterid(actor)) or 0
	-- 兼容队长 ID 可能是对象 ID 或 userid
	local isLeader = (masterId > 0) and (masterId == skipPid or masterId == skipUid)

	for _, pid in ipairs(splitMemberIds(gid)) do
		if isActorOnline(pid) then
			-- 全队都给文字说明
			sendmsg(pid, 9, tipMsg)
			if isLeader then
				-- 队长被踢：全队弹窗
				messagebox(pid, tipMsg, "", "")
			elseif pid == skipPid or pid == skipUid then
				-- 普通队员被踢：只弹被踢的人
				messagebox(pid, tipMsg, "", "")
			end
		end
	end
end

-- 空壳/幽灵队：有 GROUPID 但成员列表读不到，自动退队
function TeamGroupRule.clearOrphanGroup(actor)
	if not actor then
		return false
	end
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return false
	end
	local memberStr = groupinfo(gid .. "_5")
	if memberStr and memberStr ~= "" then
		return false
	end
	sendmsg(actor, 9, "【系统退队】队伍数据异常，已自动清除，请重新创建队伍")
	exitgroup(actor)
	return true
end

function TeamGroupRule.onLoginCheck(actor)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return
	end
	-- 先清幽灵队，再做职业超限检测
	if TeamGroupRule.clearOrphanGroup(actor) then
		return
	end
	local over, reason = TeamGroupRule.isJobBlocked(actor)
	if over then
		local mateTip = "【系统】队伍职业人数超限，有成员被移出（若其为队长则队伍解散）"
		if reason == "dao" then
			sendmsg(actor, 9, "【系统退队】队伍中刀客超过3人，您已被自动移出队伍")
			mateTip = "【系统】队伍在线刀客超过3人，有成员被移出（若其为队长则队伍解散）"
		elseif reason == "gong" then
			sendmsg(actor, 9, "【系统退队】队伍中弓手超过3人，您已被自动移出队伍")
			mateTip = "【系统】队伍在线弓手超过3人，有成员被移出（若其为队长则队伍解散）"
		else
			sendmsg(actor, 9, "【系统退队】队伍职业人数超限，您已被自动移出队伍")
		end
		-- 必须先通知队友，再 exitgroup（队长退队后名单会没）
		TeamGroupRule.notifyMatesBeforeForceLeave(actor, mateTip)
		exitgroup(actor)
	end
end

-- 先加成经验总池，再平分；历练/银币只平分
function TeamGroupRule.applyTeamGain(actor, exp, liLian, gold)
	exp = tonumber(exp) or 0
	liLian = tonumber(liLian) or 0
	gold = tonumber(gold) or 0

	local blocked, reason = TeamGroupRule.isJobBlocked(actor)
	if blocked then
		TeamGroupRule.tipJobBlocked(actor, reason)
		return 0, 0, 0
	end

	local memberList = TeamGroupRule.getSameMapOnlineMembers(actor)
	local n = #memberList
	if n < 2 then
		-- 组队但同图不足2人：按单人给击杀者（追赶仍走 onChangeExp）
		exp = math.floor(exp + 0.5)
		liLian = math.floor(liLian + 0.5)
		gold = math.floor(gold + 0.5)
		local giveExp = exp
		if giveExp > 0 and Marry and Marry.applyCoupleExpBonus then
			giveExp = Marry.applyCoupleExpBonus(actor, giveExp)
		end

		if giveExp > 0 then changeexp(actor, "+", giveExp) end
		if liLian > 0 then changemoney(actor, 7, "+", liLian) end
		if gold > 0 then changemoney(actor, 1, "+", gold) end
		return exp, liLian, gold
	end

	local bonusPct = TeamGroupRule.getCountExpBonusPct(n)
	-- 追赶基数：进组队人数加成前的整怪经验（方案A）
	local baseExpForCatchUp = exp
	-- 同图有医生：总池经验在人数加成上再+5%（只加一次，全队平分）
	local hasDoctor = false
	for i = 1, n do
		if tonumber(job(memberList[i])) == JOB_DOCTOR then
			hasDoctor = true
			break
		end
	end
	if hasDoctor then
		bonusPct = bonusPct + DOCTOR_EXP_EXTRA_PCT
	end
	if bonusPct > 0 then
		exp = math.floor(exp * (100 + bonusPct) / 100 + 0.5)
	end

	local shareExp = math.floor(exp / n + 0.5)
	local shareLiLian = math.floor(liLian / n + 0.5)
	local shareGold = math.floor(gold / n + 0.5)

	for i = 1, n do
		local playId = memberList[i]
	
		if shareExp > 0 then
			local coupleExp = shareExp
			if Marry and Marry.applyCoupleExpBonus then
				coupleExp = Marry.applyCoupleExpBonus(playId, shareExp)
			end
			changeexp(playId, "+", coupleExp)
		end
		if shareLiLian > 0 then changemoney(playId, 7, "+", shareLiLian) end
		if shareGold > 0 then changemoney(playId, 1, "+", shareGold) end
	end

	-- 击杀者多跳过一次 QF custcalcgain 里 push 的 onChangeExp，避免再按 shareExp 加追赶
	-- if RankCatchUpExp and RankCatchUpExp.markSkipNextCatchUp then
	-- 	RankCatchUpExp.markSkipNextCatchUp(actor)
	-- end
	return shareExp, shareLiLian, shareGold
end
-- team exp bonus tip on join / leave
GameEvent.add(EventCfg.onGroupAddMember, function(actor, targetName)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid > 0 then
		TeamGroupRule.notifyGroupExpBonus(gid)
		local newMember = findMemberInGroupByName(gid, targetName)
		TeamGroupRule.notifyDoctorJoinBonus(gid, newMember or 0)
	end
end, TeamGroupRule)

GameEvent.add(EventCfg.onExitMyGroup, function(actor)
	local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
	if gid <= 0 then
		return
	end
	TeamGroupRule.notifyGroupExpBonus(gid, actor)
end, TeamGroupRule)
return TeamGroupRule
JobPvpDamage = JobPvpDamage or {}

-- ============================================================
-- 上半：职业系数（只改这里）
-- outMul / inMul     = PK 输出 / PK 承伤（打人）
-- pveOutMul / pveInMul = 打怪输出 / 被怪打承伤
-- enable = 1 启用，0 关闭
-- job: 1弓手 2枪客 3刺客 4医生 5刀客 6剑客
-- ============================================================
local cfg = {
	[1] = { job = 1, name = "弓手", outMul = 1.3, inMul = 1.2, pveOutMul = 1.1, pveInMul = 1.1, enable = 1 },
	[2] = { job = 2, name = "枪客", outMul = 1.1, inMul = 0.8, pveOutMul = 1.0, pveInMul = 0.9, enable = 1 },
	[3] = { job = 3, name = "刺客", outMul = 1.0, inMul = 1.0, pveOutMul = 0.7, pveInMul = 1.0, enable = 1 },
	[4] = { job = 4, name = "医生", outMul = 1.3, inMul = 1.0, pveOutMul = 1.2, pveInMul = 1.0, enable = 1 },
	[5] = { job = 5, name = "刀客", outMul = 0.8, inMul = 1.0, pveOutMul = 1.0, pveInMul = 1.0, enable = 1 },
	[6] = { job = 6, name = "剑客", outMul = 1.3, inMul = 1.0, pveOutMul = 1.0, pveInMul = 1.0, enable = 1 },
}

-- ============================================================
-- 刀客群攻打怪额外系数（只改这里）
-- pveAoeMul: 在职业 pveOutMul 之后，再打一次折
-- enableAoeNerf: 1 启用 0 关闭（显示威力不变）
-- ============================================================
local daoKeAoeCfg = {
	enableAoeNerf = 1,
	pveAoeMul = 0.68,
	jobId = 5,
	skillIds = {
		[51006] = true,
		[51009] = true,
		[51012] = true,
		[51015] = true,
		[51018] = true,
		[51021] = true,
		[51032] = true,
		[51034] = true,
		[52003] = true,
		[52006] = true,
		[52009] = true,
		[52012] = true,
		[52015] = true,
		[52018] = true,
		[52026] = true,
		[52028] = true,
		[53028] = true,
	},
}


-- ============================================================
-- 下半：函数（一般不用改）
-- ============================================================

local function getRow(jobId)
	jobId = tonumber(jobId) or 0
	local row = cfg[jobId]
	if not row or tonumber(row.enable) ~= 1 then
		return { outMul = 1.0, inMul = 1.0, pveOutMul = 1.0, pveInMul = 1.0 }
	end
	local outMul = tonumber(row.outMul) or 1.0
	local inMul = tonumber(row.inMul) or 1.0
	local pveOutMul = tonumber(row.pveOutMul) or 1.0
	local pveInMul = tonumber(row.pveInMul) or 1.0
	if outMul < 0 then outMul = 0 end
	if inMul < 0 then inMul = 0 end
	if pveOutMul < 0 then pveOutMul = 0 end
	if pveInMul < 0 then pveInMul = 0 end
	return { outMul = outMul, inMul = inMul, pveOutMul = pveOutMul, pveInMul = pveInMul }
end

local function resolveAttJob(actor)
	if not actor then
		return 0
	end
	if isplayer(actor) then
		return tonumber(job(actor)) or 0
	end
	if tonumber(targetinfo(actor, "RACE")) == 6 then
		local masterId = targetinfo(actor, "MASTERID")
		if masterId and isplayer(masterId) then
			return tonumber(job(masterId)) or 0
		end
	end
	return 0
end

local function resolveTarJob(target)
	if not target then
		return 0
	end
	if isplayer(target) then
		return tonumber(job(target)) or 0
	end
	if tonumber(targetinfo(target, "RACE")) == 6 then
		local masterId = targetinfo(target, "MASTERID")
		if masterId and isplayer(masterId) then
			return tonumber(job(masterId)) or 0
		end
	end
	return 0
end

function JobPvpDamage.apply(actor, target, result)
	result = tonumber(result) or 0
	if result <= 0 then
		return result
	end
	if not isplayer(target) then
		return result
	end
	local attJob = resolveAttJob(actor)
	if attJob <= 0 then
		return result
	end
	local tarJob = tonumber(job(target)) or 0
	if tarJob <= 0 then
		return result
	end
	local attCfg = getRow(attJob)
	local tarCfg = getRow(tarJob)
	result = math.floor(result * attCfg.outMul * tarCfg.inMul + 0.5)
	if result < 0 then
		result = 0
	end
	return result
end

function JobPvpDamage.applyPve(actor, target, result)
	result = tonumber(result) or 0
	if result <= 0 then
		return result
	end
	-- 玩家/宠物打怪：按攻击方职业 pveOutMul
	if ismon(target) then
		local attJob = resolveAttJob(actor)
		if attJob <= 0 then
			return result
		end
		local attCfg = getRow(attJob)
		result = math.floor(result * attCfg.pveOutMul + 0.5)
		if result < 0 then
			result = 0
		end
		return result
	end
	-- 怪打玩家/宠物：按被打方（宠物算主人）职业 pveInMul
	if ismon(actor) then
		local tarJob = resolveTarJob(target)
		if tarJob <= 0 then
			return result
		end
		local tarCfg = getRow(tarJob)
		result = math.floor(result * tarCfg.pveInMul + 0.5)
		if result < 0 then
			result = 0
		end
	end
	return result
end

-- ============================================================
-- 刀客群攻平衡系数
-- ============================================================

function JobPvpDamage.applyDaoKeAoePve(actor, target, result, skillId)
	result = tonumber(result) or 0
	if result <= 0 then
		return result
	end
	if tonumber(daoKeAoeCfg.enableAoeNerf) ~= 1 then
		return result
	end
	if not ismon(target) then
		return result
	end
	local attJob = resolveAttJob(actor)
	if attJob ~= tonumber(daoKeAoeCfg.jobId) then
		return result
	end
	local sid = tonumber(skillId) or 0
	if sid <= 0 or not daoKeAoeCfg.skillIds[sid] then
		return result
	end
	local mul = tonumber(daoKeAoeCfg.pveAoeMul) or 1.0
	if mul < 0 then
		mul = 0
	end
	result = math.floor(result * mul + 0.5)
	if result < 0 then
		result = 0
	end
	return result
end
return JobPvpDamage
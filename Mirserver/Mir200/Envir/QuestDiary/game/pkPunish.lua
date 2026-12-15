PkPunish = {}
local filname = "pkPunish"
local StoreData = require("Envir/QuestDiary/game_config/Store.lua")

-- shane punish tiers (not in xls PKValueData)
-- dieExpPct = death exp loss %
-- shopRatio: 100=normal, 125=+25%, 150=+50%, 200=+100%
local PK_PUNISH_TIERS = {
	{min=300,   max=1000,      dieExpPct=15, shopRatio=125, canShop=true,  canStorage=true},
	{min=1001,   max=5000,     dieExpPct=20, shopRatio=150, canShop=true,  canStorage=false},
	{min=5001,  max=10000,    dieExpPct=25, shopRatio=200, canShop=true,  canStorage=false},
	{min=10001, max=99999999, dieExpPct=30, shopRatio=200, canShop=false, canStorage=false},
}

function PkPunish.getPkPoint(actor)
	return tonumber(targetinfo(actor, "PKPOINT")) or 0
end

function PkPunish.getTier(pkPoint)
	pkPoint = tonumber(pkPoint) or 0
	-- 低于第一档 min(300)：无惩罚（含 PK 1~299）
	if pkPoint < PK_PUNISH_TIERS[1].min then
		return {
			dieExpPct = nil,
			shopRatio = 100,
			canShop = true,
			canStorage = true,
		}
	end
	for i = #PK_PUNISH_TIERS, 1, -1 do
		if pkPoint >= PK_PUNISH_TIERS[i].min then
			return PK_PUNISH_TIERS[i]
		end
	end
	return {
		dieExpPct = nil,
		shopRatio = 100,
		canShop = true,
		canStorage = true,
	}
end

function PkPunish.getDieExpPct(actor, defaultExp)
	defaultExp = tonumber(defaultExp) or 1
	-- yueka fix 1% exp on death: uncomment next 3 lines
	-- if hasbuff(actor, 9046) or hasbuff(actor, 9047) or hasbuff(actor, 9048) then
	-- 	return defaultExp
	-- end
	local pk = PkPunish.getPkPoint(actor)
	if pk <= 0 then
		return defaultExp
	end
	local cfg = PkPunish.getTier(pk)
	if cfg.dieExpPct and cfg.dieExpPct > 0 then
		return cfg.dieExpPct
	end
	return defaultExp
end

function PkPunish.applyShopRatio(actor)
	local cfg = PkPunish.getTier(PkPunish.getPkPoint(actor))
	local ratio = cfg.shopRatio or 100
	for _, row in pairs(StoreData) do
		local sid = tonumber(row.ID)
		if sid and sid > 0 then
			setnpcshopratio(actor, sid, ratio)
		end
	end
end

function PkPunish.tryOpenShop(actor)
	local cfg = PkPunish.getTier(PkPunish.getPkPoint(actor))
	if not cfg.canShop then
		sendmsg(actor, 9, "善恶值过高，无法使用商店")
		return false
	end
	PkPunish.applyShopRatio(actor)
	return true
end

function PkPunish.checkStorage(actor)
	local cfg = PkPunish.getTier(PkPunish.getPkPoint(actor))
	if not cfg.canStorage then
		sendmsg(actor, 9, "善恶值过高，无法使用仓库")
		return false
	end
	return true
end

function PkPunish.checkBuyShop(actor)
	local cfg = PkPunish.getTier(PkPunish.getPkPoint(actor))
	if not cfg.canShop then
		sendmsg(actor, 9, "善恶值过高，无法使用商店")
		return false
	end
	return true
end

return PkPunish
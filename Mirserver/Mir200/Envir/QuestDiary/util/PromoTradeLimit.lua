-- 推广号：禁止玩家间物品/货币流通（摆摊/面对面交易）
-- BLOCK_ACCOUNTS 的 key = 登录账号 useraccount
PromoTradeLimit = {}

local BLOCK_ACCOUNTS = {
	["1684527731"] = true,
	["1042443278"] = true,
	["1785084811"] = true,
	["1955188921"] = true,
	["1254617876"] = true,
	["1799174193"] = true,
	["1266389060"] = true,
	["1191683021"] = true,
	["29218008"] = true,
	["1325982067"] = true,
	["1856839380"] = true,
	["1160209431"] = true,
	["1596922618"] = true,
	["1990022360"] = true,
	["29162694"] = true,
	["11990022360"] = true,
	["1184101729"] = true,
	["1647180609"] = true,
	["1495891412"] = true,
	["1775287054"] = true,
	["1107396004"] = true,
	["1384940842"] = true,
	["1394624819"] = true,
	["1338282805"] = true,
	["1165968511"] = true,
}

local BLOCK_MSG = "请勿做危险动作，禁止与其他玩家交易或摆摊流通"
local PEER_DEAL_MSG = ""

local DEAL_PEER_KEYS = {
	"DEALTARGET",
	"DEALPLAYER",
	"TRADETARGET",
	"DEALOBJ",
	"DEALOBJID",
}

function PromoTradeLimit.getAccountId(actor)
	if not actor then
		return ""
	end
	return tostring(useraccount(actor) or "")
end

function PromoTradeLimit.isBlockAccountById(accountStr)
	if not accountStr or accountStr == "" then
		return false
	end
	return BLOCK_ACCOUNTS[accountStr] == true
end

function PromoTradeLimit.isBlockAccount(actor)
	return PromoTradeLimit.isBlockAccountById(PromoTradeLimit.getAccountId(actor))
end

function PromoTradeLimit.getDealPartner(actor)
	if not actor then
		return nil
	end
	for i = 1, #DEAL_PEER_KEYS do
		local key = DEAL_PEER_KEYS[i]
		local v = targetinfo(actor, key)
		local peer = tonumber(v)
		if peer and peer > 0 and isplayer(peer) then
			return peer
		end
	end
	return nil
end

function PromoTradeLimit.checkStallBuy(actor, seller)
	if PromoTradeLimit.isBlockAccount(actor) then
		return false
	end
	if seller and tonumber(seller) and tonumber(seller) > 0 then
		if PromoTradeLimit.isBlockAccount(seller) then
			return false
		end
	end
	return true
end

function PromoTradeLimit.block(actor, _reasonKey)
	if actor then
		sendmsg(actor, 9, BLOCK_MSG)
	end
	return false
end

function PromoTradeLimit.checkFaceDeal(actor, target)
	if PromoTradeLimit.isBlockAccount(actor) then
		return false
	end
	local peer = target
	if (not peer or peer == 0) and actor then
		peer = PromoTradeLimit.getDealPartner(actor)
	end
	if peer and tonumber(peer) and tonumber(peer) > 0 and isplayer(peer) then
		if PromoTradeLimit.isBlockAccount(peer) then
			return false
		end
	end
	return true
end

function PromoTradeLimit.blockFaceDeal(actor, target)
	if not actor then
		return false
	end
	local peer = target
	if (not peer or peer == 0) then
		peer = PromoTradeLimit.getDealPartner(actor)
	end
	if PromoTradeLimit.isBlockAccount(actor) then
		sendmsg(actor, 9, BLOCK_MSG)
	else
		sendmsg(actor, 9, PEER_DEAL_MSG)
	end
	return false
end

return PromoTradeLimit
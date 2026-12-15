-- 封号名单：key = useraccount 登录账号ID
AccountBan = {}

local BAN_ACCOUNTS = {
	["1684527731"] = true,
	["1042443278"] = true,
	["1785084811"] = true,
	["1955188921"] = true,
	["1254617876"] = true,
	["1799174193"] = true,
	["1776936252"] = true,
	["1064399596"] = true, --摘星
	["1677391815"] = true, --那个叫黎的叼毛  角色慕辞丶
	["1516856019"] = true, 
	["38301847"] = true, --老四丶
	["1931273023"] = true, --Mr丶Chen


}

local BAN_MSG = "您的账号已被封禁，如有疑问请联系客服"

function AccountBan.getAccountId(actor)
	if not actor then
		return ""
	end
	return tostring(useraccount(actor) or "")
end

function AccountBan.isBannedByAccountId(accountStr)
	if not accountStr or accountStr == "" then
		return false
	end
	return BAN_ACCOUNTS[tostring(accountStr)] == true
end

function AccountBan.isBanned(actor)
	return AccountBan.isBannedByAccountId(AccountBan.getAccountId(actor))
end

function AccountBan.checkAndKick(actor)
	if not actor or not AccountBan.isBanned(actor) then
		return false
	end
	sendmsg(actor, 9, BAN_MSG)
	kick(actor)
	return true
end

function AccountBan.banAccount(accountStr)
	accountStr = tostring(accountStr or "")
	if accountStr == "" then
		return false
	end
	BAN_ACCOUNTS[accountStr] = true
	local list = getplaylist() or {}
	for _, p in ipairs(list) do
		if tostring(useraccount(p) or "") == accountStr then
			sendmsg(p, 9, BAN_MSG)
			kick(p)
		end
	end
	return true
end

function AccountBan.unbanAccount(accountStr)
	accountStr = tostring(accountStr or "")
	if accountStr == "" then
		return false
	end
	BAN_ACCOUNTS[accountStr] = nil
	return true
end

return AccountBan
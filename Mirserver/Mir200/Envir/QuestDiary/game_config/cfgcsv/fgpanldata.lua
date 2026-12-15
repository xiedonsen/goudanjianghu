require("Envir/QuestDiary/game/init.lua")

local config = {
	["累计充值"] = function(actor, arg1, arg2, arg3, msgdata)
		local btnid = msgdata.btnid or 0
		if arg1 == 1 then
			Totalconsumption.sendTotalconsumptionData(actor)
		else
			Totalconsumption.btnes(actor,btnid)
		end
	end,
	["好友邀请"] = function(actor, arg1, arg2, arg3, msgdata)
		local sMsg = msgdata.cdk or ""
		if arg1 == 1 then
			hyyqshowent.sendHyyqpData(actor)
		else
			hyyqshowent.btnent(actor, arg3,sMsg)
		end
	end,
	["清理订单号"] = function(actor, arg1, arg2, arg3, msgdata)
		--OrderNumberCleanup.cleanup(actor)
	end,
	["首爆"] = function(actor, arg1, arg2, arg3, msgdata)
		if arg1 == 1 then
			qfsbshowent.sendLeichongData(actor)
		else
			qfsbshowent.btnes(actor,arg2)
		end
	end,
	["对决"] = function(actor, arg1, arg2, arg3, msgdata)
		if arg1 == 1 then
			kbzlshowent.sendLeichongData(actor)
		else
			kbzlshowent.btnes(actor,arg2,arg3)
		end
	end,
	["直播面板"] = function(actor, arg1, arg2, arg3, msgdata)
		local btnid = msgdata.btnid or 0
		-- 空串表示发给自己；不要默认成「自己」当角色名
		local Entertext = msgdata.cdk or ""
		zbshowEvent.btnes(actor,btnid,Entertext)
	end,
	["金符"] = function(actor, arg1, arg2, arg3,msgdata)
		local btnid = msgdata.btnid or 0
		local type = msgdata.type or 0

		
		if arg1 == 1 then
			GoldenTalisman.sendGoldenTalismanData(actor)
		else
			GoldenTalisman.btnes(actor,btnid,type)
		end
	end,
	["RankReward"] = function(actor, arg1, arg2, arg3, msgdata)
		if msgdata and msgdata.action == "querySnap" then
			RankReward.querySnap(actor)
			return
		end
		if arg1 == 0 then
			RankReward.querySnap(actor)
			return
		end
		if arg1 == 1 then
			RankReward.claim(actor, arg1, arg2, arg3, msgdata)
			return
		end
	end,
}
return config

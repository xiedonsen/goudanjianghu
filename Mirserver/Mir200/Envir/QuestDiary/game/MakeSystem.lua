MakeSystem = {}

local MakeItemTab = require("Envir/QuestDiary/game_config/cfgcsv/MakeItemTab.lua")
local EquipQHTab = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")
local equippos2 = {[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[15]=6,[19]=7,[22]=8}

function MakeSystem.openshow(actor,data)
	page = tonumber(data[1]) or 1
	Message.sendmsgEx(actor, "MakeSystem","Open",{})
end

function MakeSystem.equipdazao(actor,data)
	local dzitemid = tonumber(data[1])
	local dzitemnum = tonumber(data[2]) or 0
	local xhspeequipmakeid = tostring(data[3])

	if dzitemid < 1 or not MakeItemTab[dzitemid] then
		sendmsg(actor, 9, "请选择要制造的首饰")
		return
	end
	if dzitemnum < 1 then
		sendmsg(actor, 9, "制造材料不足！")
		return
	end
	local Conditab = MakeItemTab[dzitemid]['conditionld_arr']
	local falg = ConditionPD(actor,Conditab[1],Conditab[2])
	if not falg then
		sendmsg(actor, 9, "不满足制造条件！")
		return
	end
	if xhspeequipmakeid ~= "" and xhspeequipmakeid ~= "0" then
		dzitemnum = 1
	end
	local xhitemtab = MakeItemTab[dzitemid]['xhitemList']
	local spex = MakeItemTab[dzitemid]['spexhitemList']
	if spex then
		if xhspeequipmakeid == "" or xhspeequipmakeid == "0" then
			sendmsg(actor, 9, "请先选择要消耗的低级首饰！")
			return
		end
		linkitembymakeindex(actor, xhspeequipmakeid)
		local srcId = tonumber(linkitem(actor, "INDEX")) or 0
		local srcCount = tonumber(linkitem(actor, "COUNT")) or 0
		local needId = tonumber(spex[1]) or 0
		local needCount = tonumber(spex[2]) or 1
		if srcId ~= needId then
			sendmsg(actor, 9, "所选首饰不匹配！")
			return
		end
		if srcCount < needCount then
			sendmsg(actor, 9, "所选首饰数量不足！")
			return
		end
	end
	for i=1,#xhitemtab do
		local count = getItemNum(actor,xhitemtab[i][1])
		if count < xhitemtab[i][2]*dzitemnum then
			sendmsg(actor, 9, "道具数量不足！")
			return
		end
	end
	for i=1,#xhitemtab do
		delItemNum(actor,xhitemtab[i][1],xhitemtab[i][2]*dzitemnum)
	end
	local listtab = giveitem(actor,""..dzitemid.."#"..dzitemnum)
	local newItemObj = listtab and listtab[1] or 0
	local newItemMakeId = getiteminfo(newItemObj, "MAKEINDEX")
	if not newItemMakeId or newItemMakeId == "" or newItemMakeId == "0" then
		for i=1,#xhitemtab do
			giveitem(actor, ""..xhitemtab[i][1].."#"..(xhitemtab[i][2]*dzitemnum))
		end
		sendmsg(actor, 9, "新首饰生成异常，已退还材料")
		return
	end
	if xhspeequipmakeid ~= "" and xhspeequipmakeid ~= "0" then
		if MakeItemTab[dzitemid]['isjchc'] == 1 then
			MakeSystem.jchcfunc(actor,xhspeequipmakeid,newItemMakeId)
		end
		if MakeItemTab[dzitemid]['isjcqh'] == 1 then
			MakeSystem.jcqhfunc(actor,xhspeequipmakeid,newItemMakeId)
		end
		if MakeItemTab[dzitemid]['isjcfy'] == 1 then
			MakeSystem.jcfyfunc(actor,xhspeequipmakeid,newItemMakeId)
		end
		if MakeItemTab[dzitemid]['isjcjx'] == 1 then
			MakeSystem.jcjxfunc(actor,xhspeequipmakeid,newItemMakeId)
		end
		delitembymakeindex(actor, xhspeequipmakeid)
	end
	Message.sendmsgEx(actor, "MakeSystem","UpdataDuanZao",{['param1']= dzitemnum,['param2']= newItemMakeId})
	GameEvent.push(EventCfg.updateMakeItem, actor, newItemMakeId)
end

function MakeSystem.jchcfunc(actor,xhspeequipmakeid,newItemMakeId)
	linkitembymakeindex(actor, xhspeequipmakeid)
	local curqhlv = linkitem(actor, "INTVALUE2")
	local oldattrtab = {}
	if curqhlv > 0 then
		for i=1,curqhlv do
			local attrid = custitemattinfo(actor, "-1_2_"..(i-1).."_ID")
			local value = custitemattinfo(actor, "-1_2_"..(i-1).."_VALUE")
			oldattrtab[i] = {attrid,value}
		end
		linkitembymakeindex(actor, newItemMakeId)
		changeitemaddvalue(actor, -1, 2, "=", curqhlv)
		changecustomitemtext(actor, -1, 2, "[合成石]")
		for i=1,curqhlv do
			changecustomitemabil(actor, -1, 2, i-1, oldattrtab[i][1], oldattrtab[i][2])
		end
		updateitemtoclient(actor,-1)
	end
end

function MakeSystem.jcqhfunc(actor,xhspeequipmakeid,newItemMakeId)
	linkitembymakeindex(actor, xhspeequipmakeid)
	local curqhlv = tonumber(linkitem(actor, "INTVALUE0")) or 0
	if curqhlv <= 0 then
		local fallbackLv = 0
		for i = 0, 30 do
			local aid = tonumber(custitemattinfo(actor, "-1_0_"..i.."_ID")) or 0
			if aid > 0 then
				fallbackLv = i + 1
			end
		end
		curqhlv = fallbackLv
	end
	if curqhlv <= 0 then
		return
	end
	linkitembymakeindex(actor, newItemMakeId)
	local stdmode = tonumber(linkitem(actor, "STDMODE")) or 0
	local posindex = equippos2[stdmode]
	if not posindex or not EquipQHTab[posindex] then
		return
	end
	local attrIdCfg = EquipQHTab[posindex]['attridList']
	local attrValCfg = EquipQHTab[posindex]['attrList']
	if not attrIdCfg or not attrValCfg then
		return
	end
	local maxLv = #attrIdCfg
	if curqhlv > maxLv then
		curqhlv = maxLv
	end
	changeitemaddvalue(actor, -1, 0, "=", curqhlv)
	changecustomitemtext(actor, -1, 0, "[强化]")
	if type(attrIdCfg[curqhlv]) == "number" then
		changecustomitemabil(actor, -1, 0, 1, attrIdCfg[curqhlv], attrValCfg[curqhlv])
	else
		for i = 1, #attrIdCfg[curqhlv] do
			changecustomitemabil(actor, -1, 0, i, attrIdCfg[curqhlv][i], attrValCfg[curqhlv][i])
		end
	end
	updateitemtoclient(actor, -1)
end

function MakeSystem.jcfyfunc(actor,xhspeequipmakeid,newItemMakeId)
	linkitembymakeindex(actor, xhspeequipmakeid)
	local title = custitemattgroupinfo(actor, "-1_1_TITLE")
	local attrid = custitemattinfo(actor, "-1_1_1_ID")
	local value = custitemattinfo(actor, "-1_1_1_VALUE")
	local curfylv = linkitem(actor, "INTVALUE1")
	if curfylv > 0 then
		linkitembymakeindex(actor, newItemMakeId)
		changecustomitemtext(actor, -1, 1, title)
		changecustomitemabil(actor, -1, 1, 1, attrid, value)
		updateitemtoclient(actor,-1)
	end
end

function MakeSystem.jcjxfunc(actor,xhspeequipmakeid,newItemMakeId)
	return
end

Message.RegisterNetMsg(ssrNetMsgCfg.MakeSystem, MakeSystem)
return MakeSystem
IETSystem = {}
local filname = "IETSystem"

-- 选中目标
function IETSystem.selectTarget(actor, data)
    local target = data.Target or 0
    sethumvar(actor,VarCfg.U_Select_Target,target)
end

function IETSystem.startChuanGong(actor,data)
    local itemID,itemobj = data[1],data[2]
    local jcplayer = gethumvar(actor,VarCfg.U_Select_Target)
    local makeIndex = getiteminfo(itemobj, "MAKEINDEX")

    if tostring(jcplayer) == "0" then 
		sendmsg(actor, 9, "请先选中目标玩家")
		return
	end
	if not checkstate(jcplayer,2) then 
		sendmsg(actor, 9, "玩家不在线")
		return
	end
    if not checkstate(actor,4) or not checkstate(jcplayer,4) then
        sendmsg(actor, 9, "传功需双方都在安全区")
        sendmsg(jcplayer, 9, "传功需双方都在安全区")
        return
    end


    -- 判断玩家是否有门派 组队  师徒
    local GUILDOBJID = targetinfo(actor, "GUILDOBJID")
    if GUILDOBJID and GUILDOBJID > 0 then
        sendmsg(actor, 9, "门派成员不能传功")
        return
    end
    local GROUPID = targetinfo(actor, "GROUPID")
    if GROUPID and GROUPID > 0 then
        sendmsg(actor, 9, "组队成员不能传功")
        return
    end

    local myRelation = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if myRelation ~= "" then
        sendmsg(actor,9,"师徒关系不能传功")
        return
    end
    local getMasterAndAppr = getcustvar("11_"..userid(actor).."_".."t_MasterAndApprt")
    if getMasterAndAppr == "" then
        getMasterAndAppr = {
            myMaster=nil,
            apprentice={}
        }
    else
        getMasterAndAppr = json2tbl(getMasterAndAppr)
    end
    if getMasterAndAppr.myMaster and getMasterAndAppr.myMaster.UserID then
        sendmsg(actor,9,"师徒关系不能传功")
        return
    end
    


    -- 获取玩家当前职业  等级  转职 历练  武勋  善恶
    local curLv,jcplayLv = level(actor),level(jcplayer)
    if curLv <= jcplayLv then
        sendmsg(actor, 9, "等级需高于对方等级")
        return
    end
    local curJob,jcpJob = job(actor),job(jcplayer)
    if curJob ~= jcpJob then
        sendmsg(actor, 9, "职业需相同")
        return
    end

    local flag = delitembymakeindex(actor, makeIndex, 1)
    if not flag then
        sendmsg(actor, 9, "道具不存在，传功失败")
        return
    end

    -- 获取玩家当前 转职 历练  武勋  善恶
    local curZy,curZz = targetinfo(actor, "GOODEVILID") or 0 ,targetinfo(actor, "RELEVEL") or 0
    local curLx,curWx = money(actor, 7),money(actor, 8)
    local curShanE = targetinfo(actor,"PKPOINT")

    -- 清空气功点等级
    local curQGD = curLv-2

    -- 清空双方气功技能
    clearqigong(actor)
    clearqigong(jcplayer)

    -- 初始化传功者以上数据
    changelevel(actor, "=", 1)
    settargetinfo(actor, "GOODEVILID", 0)
    settargetinfo(actor, "RELEVEL",0)
    sethumvar(actor,VarCfg.U_Camp_Type,0)
    setrefdata(actor, 1, 0)
    changemoney(actor, 7, "=", 0)
    -- changemoney(actor, 8, "=", 0)
    changemoney(actor, 19, "=", 0)
    changepkpoint(actor, "=", 0)

    -- 继承传功者以上数据
    changelevel(jcplayer, "=", curLv)
    settargetinfo(jcplayer, "GOODEVILID", curZy)
    settargetinfo(jcplayer, "RELEVEL",curZz)
    sethumvar(jcplayer,VarCfg.U_Camp_Type,curZy)
    setrefdata(jcplayer, 1, curZy)
    changemoney(jcplayer, 7, "=", curLx)
    -- changemoney(jcplayer, 8, "=", curWx)
    changemoney(jcplayer, 19, "=", curQGD)
    changepkpoint(jcplayer, "=", curShanE)
    

    sendmsg(actor, 9, "传功成功")
    sendmsg(jcplayer, 9, "你已被传功")

    
    

end

GameEvent.add(EventCfg.stdUseItem, function (actor, itemID,itemobj,useNumber,param1,param2)  
    if itemID == 211 then
        local jcplayer = gethumvar(actor,VarCfg.U_Select_Target)
        if tostring(jcplayer) == "0" then 
	    	sendmsg(actor, 9, "请先选中目标玩家")
	    	return
	    end
        local jcname = targetinfo(jcplayer, "NAME")
        Message.sendmsgEx(actor, "righttoppanl","useItem",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
            ['param1']= "IETSystem",['param2']= "startChuanGong",['param3']= itemID,['param4']= itemobj,
            ['param5']= "是否确定传功给<font color='#00ff00'>"..jcname.."</font>！！！"}
        ) 
    end
end, IETSystem)
-- 登录时  初始化选中目标为0
GameEvent.add(EventCfg.onLogin, function(actor)
    sethumvar(actor,VarCfg.U_Select_Target,0)
end, IETSystem)

Message.RegisterNetMsg(ssrNetMsgCfg.IETSystem, IETSystem)
return IETSystem
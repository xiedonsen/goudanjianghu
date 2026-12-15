UseItemFunc = {}
local filname = "UseItemFunc"
--衣服转换表
local itemEquipChange = require("Envir/QuestDiary/game_config/cfgcsv/itemEquipChange.lua")
--队伍传送符
function UseItemFunc.toChoseTeammate(actor)
    local GROUPID = targetinfo(actor, "GROUPID")
    local myUserID = tonumber(userid(actor))
    if tonumber(GROUPID) > 0 then
        local canChoseList = {}
        local groupinfo = groupinfo(GROUPID.."_5")
        local userList = string.split(groupinfo,"#")
        for i=1,#userList do
            local UserID = tonumber(userList[i])
            if UserID == myUserID then
            else
                local avatorInfo = {
                    AvatarID = targetinfo(UserID,"AVATARID"),
                    PhotoframeID = targetinfo(UserID,"PHOTOFRAMEID"),
                    Job = job(UserID),
                    Sex = gender(UserID),
                }
                table.insert(canChoseList,{UserID = UserID,name = username(UserID),avatorInfo= avatorInfo })
            end
        end
        if #canChoseList > 0 then
            local itemname = fieldvalue(actor, string.format("%d_%s", 4656, "Name"))
            local postData = {
                Bag = "moveDialog",
                Panel = "moveDialogPanel",
                EnterData = {type=1,list = canChoseList,itemName = itemname}
            }
            Message.sendmsgEx(actor, "UserItemToOpenView","toOpenByData",postData)
        else
            sendmsg(actor,9,"暂无可传送的成员")
        end
    else
        sendmsg(actor,9,"未加入队伍")
    end
end
--行会成员传送符
function UseItemFunc.toChoseGuilder(actor)
    local GUILDOBJID = targetinfo(actor, "GUILDOBJID")
    local myUserID = tonumber(userid(actor))
    if GUILDOBJID and GUILDOBJID > 0 then
        local canChoseList = {}
        local allUserList = getguildmemberlist(GUILDOBJID)
        for i=1,#allUserList do
            local UserID = tonumber(allUserList[i])
            if UserID == myUserID then
            else
                if checkstate(UserID, 2) then
                    local avatorInfo = {
                        AvatarID = targetinfo(UserID,"AVATARID"),
                        PhotoframeID = targetinfo(UserID,"PHOTOFRAMEID"),
                        Job = job(UserID),
                        Sex = gender(UserID),
                    }
                    table.insert(canChoseList,{UserID = UserID,name = username(UserID),avatorInfo= avatorInfo })
                end
            end
        end
        if #canChoseList > 0 then
            local itemname = fieldvalue(actor, string.format("%d_%s", 4657, "Name"))
            local postData = {
                Bag = "moveDialog",
                Panel = "moveDialogPanel",
                EnterData = {type=2,list = canChoseList,itemName = itemname}
            }
            Message.sendmsgEx(actor, "UserItemToOpenView","toOpenByData",postData)
        else
            sendmsg(actor,9,"暂无可传送的成员")
        end
    else
        sendmsg(actor,9,"未加入行会")
    end
end
--直接传送到谁的身边
function UseItemFunc.gotoMap(actor,data)
    local isCanMove = false
    if data.type == 1 then
        --队友
        if bagitemcount(actor, 206) > 0 then
            takeitem(actor, "206#1")
            isCanMove = true
        else
            sendmsg(actor,9,"道具不足")
        end
    else
        --门派成员
        if bagitemcount(actor, 205) > 0 then
            takeitem(actor, "205#1")
            isCanMove = true
        end
    end
    if isCanMove then
        local MapID =  targetinfo(data.UserID, "NEWMAP")
        local X = targetinfo(data.UserID, "X")
        local Y = targetinfo(data.UserID, "Y")
        if MapID and X and Y then
            mapmove(actor, MapID, X, Y, 2)
        else
            sendmsg(actor,9,"玩家刚下线")
        end
    else
        sendmsg(actor,9,"道具不足")
    end
end
--遗忘技能返回历练
function UseItemFunc.toDelSkill(actor,data)
    if bagitemcount(actor,219)>0 then
        local skillID = tonumber(data.skillID)
        local giveInfo = "7#"..data.num
        takeitem(actor, "219#1")
        delskill(actor,skillID)
        giveitem(actor, giveInfo)
    else
        sendmsg(actor,9,"数量不足")
    end
end
--八卦回天符
function UseItemFunc.disassemble(actor,data)
    local equipmakeIndex = data.makeIndex
    if bagitemcount(actor,202) > 0 then
        takeitem(actor, "202#1")
        local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
        local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)  --已镶嵌合成石数量
        if hclv > 0 then
            setinlay(actor,equipObj , hclv-1, "-", 0)
            changeitemaddvalue(actor, equipObj, 2, "=", hclv-1)  --已镶嵌数
        end
        updateitemtoclient(actor,equipObj)  -- 将修改后的属性刷新到客户端
        Message.sendmsgEx(actor, "DisassemblePanel","UpdateView")
    else
        sendmsg(actor,9,"数量不足")
    end
end

--穿针引线 更换衣服性别
function UseItemFunc.equipChange(actor,data)
    local makeIndex = data.makeIndex
    if bagitemcount(actor,176)>0 then
        local oldItemObj = itemobjbymakeindex(actor, makeIndex)
        local itemData = json2tbl(itemjson(oldItemObj))
        if itemEquipChange[itemData.Index] then
            takeitem(actor, "176#1")
            local newIDX = itemEquipChange[itemData.Index].ItemID_new
            changeitemindex(actor, makeIndex, newIDX)
            Message.sendmsgEx(actor, "equipChangePanel","UpdataView")
        else
            sendmsg(actor,9,"此道具无法转换")
        end
    else
        sendmsg(actor,9,"数量不足")
    end
end

-- 换名符
function UseItemFunc.changeName(actor,data)
    local itemid,itemobj,newname = data[1],data[2],data[3]
    if ishavename(actor, newname) then
        sendmsg(actor, 9, "该名字已被使用，请更换其他名字！")
        return
    end
    Message.sendmsgEx(actor, "righttoppanl","useItem",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
    ['param1']= "UseItemFunc",['param2']= "changeNameEr",['param3']= itemid,['param4']= newname,
    ['param5']= "可以使用的名称\n<font color='#00ff00'>["..newname.."]</font>昵称需要变更吗？"}
) 
end
-- 换名符
function UseItemFunc.changeNameEr(actor,data)
    local itemid,newname = data[1],data[2]
    if bagitemcount(actor, itemid) < 1 then
        sendmsg(actor, 9, "道具不足！")
        return
    end
    changename(actor, newname)
end

-- 分线狮子吼
function UseItemFunc.FenXianShiZiHou(actor,data)
    local itemid,itemobj,msg = data[1],data[2],data[3]
    local makeIndex = getiteminfo(itemobj, "MAKEINDEX")
    local flag = delitembymakeindex(actor, makeIndex, 1)
    if not flag then
        sendmsg(actor, 9, "道具不足！")
        return
    end
    local roleName = targetinfo(actor, "NAME")

    local lineId = gethumvar(actor, VarCfg.U_CurMapLine) or 0
    if lineId == 0 then
        lineId = 1
    end
    -- local noticeMsg = "[color=#00ff00]" .. roleName .. " 狮子吼：[/color][color=#ffff00]" .. msg .. "[/color]"
    -- local list = getplaylist() or {}
    -- for _, pid in pairs(list) do
    --     if pid then
    --         local pidLine = gethumvar(pid, VarCfg.U_CurMapLine) or 0
    --         if pidLine == 0 then
    --             pidLine = 1
    --         end
    --         if pidLine == lineId then
    --             sendnoticemsg(pid, 255, 255, noticeMsg, 0)
    --         end
    --     end
    -- end

    
    --狮子吼横幅注释
    --sendmovemsg(actor, 3, 255, -1, 81, 2, "[color=#00ff00]"..roleName.." 狮子吼：[/color][color=#ffff00]"..msg.."[/color]")

    local sMsgData = {
        msgid = "狮子吼弹窗",
        roleName = roleName,
        RoleEventTxt = "[color=#ffff00]" .. msg .. "[/color]",
        panelTitle = "狮子吼",
        duration = 30,
        userId = tostring(userid(actor)),
        shoutMsg = msg,
        job = job(actor) or 0,
        sex = gender(actor) or 0,
        level = level(actor) or 1,
        avatarId = targetinfo(actor, "AVATARID") or 0,
        photoframeId = targetinfo(actor, "PHOTOFRAMEID") or 0,
    }
    local list = getplaylist() or {}
    local jsonStr = tbl2json(sMsgData)
    for _, pid in pairs(list) do
        if pid then
            local pidLine = gethumvar(pid, VarCfg.U_CurMapLine) or 0
            if pidLine == 0 then
                pidLine = 1
            end
            if pidLine == lineId then
                sendmymsg(pid, 21020, 0, 0, 0, jsonStr)
            end
        end
    end
end
-- 全服狮子吼
function UseItemFunc.BenFuShiZiHou(actor,data)
    local itemid,itemobj,msg = data[1],data[2],data[3]
    local makeIndex = getiteminfo(itemobj, "MAKEINDEX")
    local flag = delitembymakeindex(actor, makeIndex, 1)
    if not flag then
        sendmsg(actor, 9, "道具不足！")
        return
    end
    local lineId = gethumvar(actor, VarCfg.U_CurMapLine) -- 设置当前分线
    if lineId == 0 then
        lineId = 1
    end
    local mapname = targetinfo(actor, "MAPTITLE")  --当前地图id
    local roleName = targetinfo(actor, "NAME")
    sendnoticemsg(actor, 255, 255, "[color=#00ff00]"..lineId.."线 ".." "..roleName.." 全服狮子吼：[/color][color=#ffff00]"..msg.."[/color]", 1)
    sendmovemsg(actor, 1, 255, -1, 81, 2, "[color=#00ff00] "..lineId.."线 ".." "..roleName.." 全服狮子吼：[/color][color=#ffff00]"..msg.."[/color]")
end

-- 长白山参重置气功
function UseItemFunc.resetQigong(actor,data)
    local name, num = Player.checkItemNumByTable(actor, {{117,1}})       -- 判断道具数量
    if name then    -- 数量不足
        sendmsg(actor, 9, "" .. name .. "不足！重置气功需要1个" .. name)    
        return false
    end
    local qgd = 0
    local mbqgtab = getallqigong(actor,2) or {}
    for i, v in pairs(mbqgtab) do          -- 获取面板学习消耗的气功点
        qgd = qgd + v
    end
    if qgd > 0 then
        Player.takeItemByTable(actor, {{117,1}})
        local qigongtab = getallqigong(actor) or {}
        for i, v in pairs(qigongtab) do
            updateqigong(actor,i, 0, "=", 0)   -- 面板加气功ID
            updateqigong(actor,i, 0, "=", 1)   -- 脚本加气功ID
        end
        changemoney(actor, 19, "+", qgd)
    end
end

--改变发型
function UseItemFunc.changeColor(actor)
    takeitem(actor, "173#1")
end

-- PK守护符 / PK解除符
local PK_GUARD_BUFF = 150034
local PK_GUARD_SEC = 7200
local PKFU_DAILY_MAX = 5

function UseItemFunc.canUsePkGuard(actor, useNum)
    useNum = tonumber(useNum) or 1
    if useNum < 1 then
        useNum = 1
    end
    local cnt = tonumber(gethumvar(actor, VarCfg.U_PKFU_DailyCount)) or 0
    if cnt + useNum > PKFU_DAILY_MAX then
        sendmsg(actor, 9, "PK守护符每天最多使用" .. PKFU_DAILY_MAX .. "次")
        return false
    end
    return true
end

function UseItemFunc.canUsePkRemove(actor)
    if not hasbuff(actor, PK_GUARD_BUFF) then
        sendmsg(actor, 9, "请先使用PK守护符")
        return false
    end
    return true
end

function UseItemFunc.onUsePkGuard(actor, useNumber)
    useNumber = tonumber(useNumber) or 1
    if useNumber < 1 then
        useNumber = 1
    end
    local cnt = tonumber(gethumvar(actor, VarCfg.U_PKFU_DailyCount)) or 0
    sethumvar(actor, VarCfg.U_PKFU_DailyCount, cnt + useNumber)
    if useNumber > 1 then
        sendmsg(actor, 9, "PK守护符已使用" .. useNumber .. "张，守护时间已延长")
    else
        sendmsg(actor, 9, "PK守护符已使用，守护时间已延长2小时")
    end
end
-- 武皇丹：仅提升今日PK获取武勋上限（不直接加武勋）
local WUHUANG_PILL_SMALL = 5023
local WUHUANG_PILL_LARGE = 5024
local WUHUANG_BONUS_SMALL = 50000
local WUHUANG_BONUS_LARGE = 100000

function UseItemFunc.onUseWuHuangPill(actor, itemid)
    itemid = tonumber(itemid) or 0
    local bonus = 0
    local pillName = ""
    if itemid == WUHUANG_PILL_SMALL then
        bonus = WUHUANG_BONUS_SMALL
        pillName = "武皇丹(小)"
    elseif itemid == WUHUANG_PILL_LARGE then
        bonus = WUHUANG_BONUS_LARGE
        pillName = "武皇丹(大)"
    else
        return
    end
    sethumvar(actor, VarCfg.U_WuHuangDayCapBonus, bonus)
    sendmsg(actor, 9, pillName .. "已生效，今日PK获取武勋上限+" .. bonus)
end
-- 武极丹：仅今日打怪每只额外+1武勋，今日打怪武勋上限+1w/2w（跨天失效，不直接加武勋）
local WUJI_PILL_SMALL = 5026
local WUJI_PILL_LARGE = 5027
local WUJI_CAP_SMALL = 10000
local WUJI_CAP_LARGE = 20000
local WUJI_KILL_BONUS = 1

function UseItemFunc.onUseWuJiPill(actor, itemid)
    itemid = tonumber(itemid) or 0
    local capBonus = 0
    local pillName = ""
    if itemid == WUJI_PILL_SMALL then
        capBonus = WUJI_CAP_SMALL
        pillName = "武极丹(小)"
    elseif itemid == WUJI_PILL_LARGE then
        capBonus = WUJI_CAP_LARGE
        pillName = "武极丹(大)"
    else
        return
    end
    sethumvar(actor, VarCfg.U_WuJiDayCapBonus, capBonus)
    sethumvar(actor, VarCfg.U_WuJiKillBonus, WUJI_KILL_BONUS)
    sendmsg(actor, 9, pillName .. "已生效，今日打怪武勋额外+1武勋，今日打怪武勋上限+" .. capBonus)
end
function UseItemFunc.onUsePkRemove(actor)
    delbuff(actor, PK_GUARD_BUFF)
    sendmsg(actor, 9, "PK守护状态已解除")
end

GameEvent.add(EventCfg.stdUseItem, function(actor, itemid, itemobj, useNumber, param1, param2)

    --炼仙符
    local ispc = clientflag(actor) == 1
    if itemid == 219 then
        local bag = ispc and "Skill_pc" or "Skill"
        local panel = ispc and "PCSkillFramePanel" or "SkillFramePanel"
        local postData = {
            Bag = bag,
            Panel = panel,
            EnterData = {page = 1, type = "toCancel"}
        }
        Message.sendmsgEx(actor, "UserItemToOpenView","toOpenByData",postData)
    elseif itemid == 206 then
        --队友传送
        UseItemFunc.toChoseTeammate(actor)
    elseif itemid == 205 then
        --行会成员传送
        UseItemFunc.toChoseGuilder(actor)
    elseif itemid == 176 then
        --穿针引线
        local postData = {
            Bag = "Disassemble",
            Panel = "equipChangePanel"
        }
        Message.sendmsgEx(actor, "UserItemToOpenView","toOpen",postData)
    elseif itemid == 202 then
        --八卦回天符
        local postData = {
            Bag = "Disassemble",
            Panel = "DisassemblePanel"
        }
        Message.sendmsgEx(actor, "UserItemToOpenView","toOpen",postData)
    elseif itemid == 5005 then
        -- 无极开天符
        local postData = {
            Bag = "Disassemble",
            Panel = "KaiTianPanel"
        }
        Message.sendmsgEx(actor, "UserItemToOpenView", "toOpen", postData)
    elseif itemid == 5020 then
        -- 属性解除符
        local postData = {
            Bag = "Disassemble",
            Panel = "FuYuJieChuPanel"
        }
        Message.sendmsgEx(actor, "UserItemToOpenView", "toOpen", postData)
    elseif itemid == 203 then  -- 武勋回天符
        local WuXun_curExp = gethumvar(actor,VarCfg.U_WuXun_curExp) or 0    -- 当前武勋值
        WuXun_curExp = WuXun_curExp + 100 * useNumber
        sethumvar(actor, VarCfg.U_WuXun_curExp, WuXun_curExp > 0 and 0 or WuXun_curExp)               -- 设置当前武勋值
    elseif itemid == 239 then  -- 重阳丸
        local WuXun_curExp = gethumvar(actor,VarCfg.U_WuXun_curExp) or 0    -- 当前武勋值
        WuXun_curExp = WuXun_curExp + 500 * useNumber
        sethumvar(actor, VarCfg.U_WuXun_curExp, WuXun_curExp > 0 and 0 or WuXun_curExp)               -- 设置当前武勋值
    elseif itemid == 240 then  -- 重阳丸(特)
        sethumvar(actor, VarCfg.U_WuXun_curExp, 0)               -- 设置当前武勋值
    elseif itemid == 241 then  -- 重阳丸(1000)
        local WuXun_curExp = gethumvar(actor,VarCfg.U_WuXun_curExp) or 0    -- 当前武勋值
        WuXun_curExp = WuXun_curExp + 1000 * useNumber
        sethumvar(actor, VarCfg.U_WuXun_curExp, WuXun_curExp > 0 and 0 or WuXun_curExp)               -- 设置当前武勋值
    elseif itemid == 246 then  -- 冲天霸玉丹
        changelevel(actor, "+", useNumber)
    elseif itemid == 248 then  -- 明争暗斗卡
        sethumvar(actor, VarCfg.U_UseMZANState, 1) -- 设置当前明争暗斗状态为开启
    elseif itemid == 173 then  -- 染发
        local postData = {
            Bag = "Appearance",
            Panel = "HelmetColorPanel"
        }
        if ispc then
            postData = {
                Bag = "Appearance_pc",
                Panel = "PCHelmetColorPanel"
            }
        end
        Message.sendmsgEx(actor, "UserItemToOpenView","toOpen",postData)
    elseif itemid == 8888 then  -- 这一道具
        changemoney(actor, 2, "+", 10 * useNumber)
    elseif itemid == 5007 then  -- 京东卡碎片：每个换200不绑元宝
        changemoney(actor, 2, "+", 200 * useNumber)
    elseif itemid == 5014 then -- 10w经验丹
        changeexp(actor, "+", 100000 * useNumber)
    elseif itemid == 5015 then -- 金符抵扣券
        sethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount,67)
        sendmsg(actor, 9, "金符抵扣成功！")
    elseif itemid == 5002 then  -- 悔过丹：善恶值清0
        changepkpoint(actor, "=", 0)
        if PkPunish and PkPunish.applyShopRatio then
            PkPunish.applyShopRatio(actor)
        end
        sendmsg(actor, 9, "善恶值已清零，请不要再作恶了")
    elseif itemid == 5003 then  -- 历练丹
        changemoney(actor, 7, "+", 100000 * useNumber)
    elseif itemid == 5004 then  -- 善恶丹：+1000善恶值
        changepkpoint(actor, "+", 1000 * useNumber)
        if PkPunish and PkPunish.applyShopRatio then
            PkPunish.applyShopRatio(actor)
        end
    elseif itemid == 5008 then
        UseItemFunc.onUsePkGuard(actor, useNumber)
    elseif itemid == 5009 then
        UseItemFunc.onUsePkRemove(actor)
    elseif itemid == 5023 or itemid == 5024 then
        UseItemFunc.onUseWuHuangPill(actor, itemid)
    elseif itemid == 5026 or itemid == 5027 then
        UseItemFunc.onUseWuJiPill(actor, itemid)
    end
end, UseItemFunc)
-- 无极金尊符续时（1天/7天/30天共用9046，时间写入ItemLimit.ini）
local ZUNFU_JIN_INI = "..\\QuestDiary\\inifile\\ItemLimit.ini"
local ZUNFU_JIN_KEY = "无极金尊符"
local ZUNFU_JIN_BUFF = 9046
local ZUNFU_JIN_ADD_SEC = {
    
    [5000] = 86400,    -- 1天（无极金符）
    [5001] = 604800,   -- 7天（无极金符）
    [4999] = 259200,   -- 3天
}

function UseItemFunc.eatJinFuExtend(actor, itemid, itemobj, num)
    local addOne = ZUNFU_JIN_ADD_SEC[itemid]
    if not addOne then
        return false
    end
    num = tonumber(num) or 1
    if num < 1 then
        num = 1
    end
    if bagitemcount(actor, itemid) < num then
        sendmsg(actor, 9, "道具不足")
        return true
    end
    takeitem(actor, tostring(itemid) .. "#" .. num)
    
    local roleId = userid(actor)
    local now = os.time()
    local addSec = addOne * num
    local oldStop = readcacheinifile(ZUNFU_JIN_INI, ZUNFU_JIN_KEY, "" .. roleId)
    local newStop
    if oldStop ~= "" and tonumber(oldStop) and tonumber(oldStop) > now then
        newStop = tonumber(oldStop) + addSec
    else
        newStop = now + addSec
    end
    
    writecacheinifile(ZUNFU_JIN_INI, ZUNFU_JIN_KEY, "" .. roleId, "" .. newStop)
    local remain = newStop - now
    if hasbuff(actor, ZUNFU_JIN_BUFF) then
        setbufftime(actor, ZUNFU_JIN_BUFF, "=", remain)
    else
        addbuff(actor, ZUNFU_JIN_BUFF, remain)
    end
    sendmsg(actor, 9, "无极金尊符时间已延长")
    return true
end

-- buff类丹药：批量使用按数量叠加时长（参考 eatJinFuExtend）
local BUFF_PILL_EXT = {
    [124] = { buffId = 9043, secPer = 3600 },   -- 五色神丹 1小时
    [125] = { buffId = 9067, secPer = 3600 },   -- 小培元丹
    [126] = { buffId = 9068, secPer = 3600 },   -- 大培元丹
    [212] = { buffId = 9022, secPer = 3600 },   -- 武神丹 1小时
    [213] = { buffId = 9049, secPer = 3600 },   -- 武魂丹 1小时
    [214] = { buffId = 9023, secPer = 3600 },   -- 霸王丸 1小时
    [215] = { buffId = 9024, secPer = 3600 },   -- 金刚丸 1小时
    [216] = { buffId = 9050, secPer = 3600 },   -- 碧绿神草 1小时
    [217] = { buffId = 9025, secPer = 3600 },   -- 太极丸 1小时
    [218] = { buffId = 9051, secPer = 3600 },   -- 灵脂仙草 1小时
    [220] = { buffId = 9026, secPer = 3600 },   -- 悟神丹 1小时
    [221] = { buffId = 9052, secPer = 3600 },   -- 战神丹 1小时
    [222] = { buffId = 9053, secPer = 3600 },   -- 大战神丹 1小时
    [223] = { buffId = 9027, secPer = 3600 },   -- 炫彩丹 1小时
    [224] = { buffId = 9028, secPer = 3600 },   -- 大炫彩丹 1小时
    [225] = { buffId = 9054, secPer = 3600 },   -- 超级炫彩丹 1小时
    [226] = { buffId = 9055, secPer = 864000 }, -- 江湖皓月(10天)
    [227] = { buffId = 9056, secPer = 864000 }, -- 浩然正气(10天)
    [228] = { buffId = 9057, secPer = 864000 }, -- 热血丹心(10天)
    [229] = { buffId = 9058, secPer = 864000 }, -- 方天灵盾(10天)
    [230] = { buffId = 9059, secPer = 7200 },   -- 太极神丹 2小时
    [231] = { buffId = 9060, secPer = 7200 },   -- 龙鳞护体丹 2小时
    [232] = { buffId = 9061, secPer = 7200 },   -- 逆天战狂丹 2小时
    [233] = { buffId = 9062, secPer = 7200 },   -- 进宝招财猫 2小时
    [235] = { buffId = 9063, secPer = 36000 },  -- “囧”(10小时)
    [236] = { buffId = 9064, secPer = 7200 },   -- 死亡气息 2小时
    [237] = { buffId = 9029, secPer = 14400 },  -- 福寿金猪丸 4小时
    [238] = { buffId = 9065, secPer = 7200 },   -- 至尊血兽丹 2小时
    [247] = { buffId = 9066, secPer = 3600 },   -- 鄙视你 1小时
    [5019] = { buffId = 150042, secPer = 864000 }, -- 秋雨内测丹 10天
}

function UseItemFunc.eatBuffPillExtend(actor, itemid, itemobj, num)
    --print("buff类道具触发", itemid, itemobj, num)
    local cfg = BUFF_PILL_EXT[itemid]
    if not cfg then
        return false
    end
    num = tonumber(num) or 1
    if num < 1 then
        num = 1
    end
    if bagitemcount(actor, itemid) < num then
        sendmsg(actor, 9, "道具不足")
        return true
    end
    takeitem(actor, tostring(itemid) .. "#" .. num)
    local addSec = cfg.secPer * num
    if hasbuff(actor, cfg.buffId) then
        local remain = tonumber(buffinfo(actor, cfg.buffId .. "_REMAINTIME")) or 0
        setbufftime(actor, cfg.buffId, "=", remain + addSec)
    else
        addbuff(actor, cfg.buffId, addSec)
    end
    return true
end

-- 情侣单戒：输入名字结婚
function UseItemFunc.RingMarry(actor, data)
    Marry.RingMarry(actor, data)
end
GameEvent.add(EventCfg.onResetday, function(actor)
    sethumvar(actor, VarCfg.U_PKFU_DailyCount, 0)
end, UseItemFunc)

Message.RegisterNetMsg(ssrNetMsgCfg.UseItemFunc, UseItemFunc)
return UseItemFunc
--判断成功率:如果成功返回false
--suc_rate:成功率
--ratio:比率
--return:返回true没成功
function FProbabilityHit(suc_rate, ratio)
    ratio = ratio or 100
    local rate = math.random(1, ratio)
    return rate > suc_rate
end


--user发送邮件
function _Usersendmail(userid,title,content,reward)
    local stritem
    --邮件物品
    if reward then
        if type(reward) == "table" then
            local items
            for _,item in ipairs(reward) do
                if type(item) == "table" then
                    items = items or {}
                    if item[3] and item[3] == 1 then item[3] = ConstCfg.binding end
                    table.insert(items, table.concat(item, "#"))
                else
                    stritem = table.concat(reward, "#")
                    break
                end
            end

            if items then stritem = table.concat(items, "&") end
        else
            stritem = reward.."#1"
        end
    end
    sendmail(userid, 1, title, content, stritem, 86400*7)
end

function clone(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local new_table = {}
        lookup_table[object] = new_table
        for index, value in pairs(object) do
            new_table[_copy(index)] = _copy(value)
        end
        return setmetatable(new_table, getmetatable(object))
    end
    return _copy(object)
end

--秒转时分秒  100 = 00:01:40
function ssrSecToHMS(sec)
    sec = sec or 0

    local h,m,s = 0,0,0
    if sec > 3600 then
        h = math.floor(sec/3600)
    end
    sec = sec % 3600
    if sec > 60 then
        m = math.floor(sec/60)
    end
    s = sec % 60

    return string.format("%02d:%02d:%02d", h, m, s)
end

--时间转换
function getTodayTimeStamp(hour,min,sec)
    local cDateCurrectTime = os.date("*t")
    local cDateTodayTime = os.time({year=cDateCurrectTime.year, month=cDateCurrectTime.month, day=cDateCurrectTime.day, hour=hour,min=min,sec=sec})
    return cDateTodayTime
end

--- 根据时分秒获取相对当天的时间戳
-- @param  h    number类型   时
-- @param  m    numebr类型  分
-- @param  s    number类型  秒
-- @param  timeInfo    table类型  时间信息
-- @return    number类型   时间戳
function FGetStampByHMS(h,m,s,timeInfo)
    local timeInfo = timeInfo or os.date("*t",os.time())
    return os.time({year=timeInfo.year,month=timeInfo.month,day=timeInfo.day,hour=h,min=m,sec=s})
end

--- 根据年月日时分秒获取相对当天的时间戳
-- @return    number类型   时间戳
function FGetStampByYMDHMS(year, month, day, hour, min, sec)
    return os.time({year=year,month=month,day=day,hour=hour,min=min,sec=sec}) or 0
end

--- 根据时间戳 获取当天0点时间戳
function FGetZeroStampByStamp(timestamp)
    if timestamp == 0 then
        return 0
    end
    local info = os.date("*t", timestamp)
    return os.time({year=info.year,month=info.month,day=info.day,hour=0,min=0,sec=0}) or 0
end

function StrSplit2(input, delimiter)
    input = tostring(input)
    delimiter = tostring(delimiter)
    if (delimiter=='') then return false end
    local pos,arr = 0, {}
    -- for each divider found
    for st,sp in function() return string.find(input, delimiter, pos, true) end do
        table.insert(arr, string.sub(input, pos, st - 1))
        pos = sp + 1
    end
    table.insert(arr, string.sub(input, pos))
    return arr
end

--------------------仅用于dump打印-------------------
function dumptab(obj)
    local lua = ""
    local t = type(obj)
    if t == "number" then
        lua = lua .. obj
    elseif t == "boolean" then
        lua = lua .. tostring(obj)
    elseif t == "string" then
        lua = lua .. string.format("%q", obj)
    elseif t == "table" then
        lua = lua .. "{\n"
    for k, v in pairs(obj) do
        lua = lua .. "[" .. dumptab(k) .. "]=" .. dumptab(v) .. ",\n"
    end
    local metatable = getmetatable(obj)
        if metatable ~= nil and type(metatable.__index) == "table" then
        for k, v in pairs(metatable.__index) do
            lua = lua .. "[" .. dumptab(k) .. "]=" .. dumptab(v) .. ",\n"
        end
    end
        lua = lua .. "}"
    elseif t == "nil" then
        return nil
    else
        LOGPrint("序列化错误： " .. t .. " type.")
    end
    return lua
end


function dump(...)
    LOGPrint(dumptab(...))
end

-- 随机权重
--[[
    -- 示例
    local t = {11, 22, 33}
    local weights = {50, 100, 50, 200} -- 权重
    local aaa = RandomByWeight(t, weights)
    dump(aaa)
--]]
function RandomByWeight(t, weights)
    local sum = 0
    for i = 1, #weights do
        sum = sum + weights[i]
    end
    local compareWeight = math.random(1, sum)
    local weightIndex = 1
    while sum > 0 do
        sum = sum - weights[weightIndex]
        if sum <= compareWeight then
            return t[weightIndex]
        end
        weightIndex = weightIndex + 1
    end
    return nil
end

-- 随机权重 
--[[
    -- 示例
    local tab = {{a = 11, b = 111}, {a = 22, b = 222}, {a = 33, b = 333}}
    local index = "a"
    local aaa = RandItemByWeightStrEx(tab,index)
    dump(aaa)
--]]
function RandItemByWeightStrEx(tab, index)
    local total = 0
    for i = 1, #tab do
        total = total + tab[i][index]
    end
    local randValue = math.random(1, total)
    local curValue = 0
    for i = 1, #tab do
        if randValue > curValue and randValue <= curValue + tab[i][index] then
            return tab[i]
        end
        curValue = curValue + tab[i][index]
    end
end

-- 随机权重 
function RandItemByWeightStrNum(tab, index, num, indexEx)
    local function _getRand(list, idx, idxEx)
        local total = 0
        for i = 1, #list do
            total = total + list[i][idx] + (list[i][idxEx] or 0)
        end
        local randValue = math.random(1, total)
        local curValue = 0
        for i = 1, #list do
            if randValue > curValue and randValue <= curValue + list[i][idx] + (list[i][idxEx] or 0) then
                return i
            end
            curValue = curValue + list[i][idx] + (list[i][idxEx] or 0)
        end
    end

    local tab = clone(tab)
    local getTab = {}
    for i = 1, num, 1 do
        local idx = _getRand(tab, index, indexEx)
        table.insert(getTab, tab[idx])
        table.remove(tab, idx)
    end
    return getTab
end

-- 拆分字符串
--[[
    -- 示例
    local str = "4#6#5"
    local aaa = conditionSplit(str, "#")
    dump(aaa) -- 返回{4,6,5}
--]]
function conditionSplit(str, reps)
    local resultStrList = {}
    string.gsub(str, '[^' .. reps .. ']+', function(w)
        table.insert(resultStrList, tonumber(w) or w)
    end)
    return resultStrList
end

function JsonToTable(str)
    local tab={}
    if string.find(str,"#") then
        local table1=string.split(str,"|")
        for index, value in ipairs(table1) do
            local table2=string.split(value,"#")
            table.insert(tab,table2)
        end
    else
        local table1=string.split(str,"|")
        tab=table1
    end
    return tab
end


function StrToTable(str,spl1,spl2)
    spl1 = spl1 or "#"
    spl2 = spl2 or "&"
    local tab={}
    if string.find(str,spl1) then
        local table1=string.split(str,spl2)
        for index, value in ipairs(table1) do
            local table2=string.split(value,spl1)
            table.insert(tab,table2)
        end
    else
        tab =string.split(str,spl2)
    end

    for index, value in ipairs(tab) do
        if type(value) == "table" then
            for i = 1, #value, 1 do
                value[i] = tonumber(value[i])
            end
        else
            value = tonumber(value)
        end
    end
    return tab
end

--加经验
function FAddExp(actor, exp, param)
    changeexp(actor, "+", exp)
end

--获取开服时间格式化
function OpenSeverTime(gettime)
    local y_m_d = nil -- 年-月-日
    local h_m_s = nil -- 时:分:秒
    local timestr = os.date("%Y-%m-%d %H:%M:%S", gettime)
    y_m_d = string.split(timestr, " ")[1]
    h_m_s = string.split(timestr, " ")[2]
    return y_m_d, h_m_s
end

--获取开服天数
function OpenSeverDay(gettime)
    local day = 0
    local now = os.time()
    local preTime = gettime
    if now and preTime then
        local now = os.date("*t", now)
        local next = os.date("*t", preTime)
        if now and next then
            local num1 = os.time({ year = now.year, month=now.month, day=now.day })
            local num2 = os.time({ year = next.year, month=next.month, day=next.day })
            if num1 and num2 then
                if num1 < num2 then
                    day = 0
                else
                    day = math.ceil((num1 - num2) / (3600*24))
                end
            end 
        end
    end
    local next = os.date("*t", preTime)
    local next_s = os.time({year = next.year, month=next.month, day=next.day, hour = 0, min = 0, sec = 0})
    if tonumber(next_s) == tonumber(preTime) then
        day = day + 1
    else
        day = day + 1
    end
    return day
end

--- 检查 货币数量是否足够
function g_CheckMoneyNum(actor, moneytype, num)   
    local moneyNum = money(actor, moneytype) or 0
    return moneyNum >= num
end

--- 检查 背包物品数量是否足够
function g_CheckItemNumByIdx(actor, idx, num)
    return checkitem(actor, idx.."#"..num)
end

function g_CheckItemOrMoneyNumByIdx(actor, idx, num)
    if idx <= ConstCfg.maxMoneyIndex then
        return g_CheckMoneyNum(actor, idx, num)
    else
        return g_CheckItemNumByIdx(actor, idx, num)
    end
end


-- 境界等 jjlv  背包 BagBuff1 BagBuff2
function PushSetPlayerCustData(actor, key, vause)
    local str = targetinfo(actor, "CUSTDATA") or ""
    local table = json2tbl(str) or {}
    table[key] = vause
    setplayercustdata(actor, tbl2json(table))
    -- setplayercustjosndata(actor, tostring(key),tostring(vause))
end

--满血满蓝
function PlayerRecovery(actor)
    local maxhp=abil(actor, 1)
    local maxmp=abil(actor, 2)
    changeabil(actor, 1, "=", maxhp)
    changeabil(actor, 2, "=", maxmp)
end
-------------------------活动相关

--检测今天是否开活动，→0/1，下一次活动开启和关闭的的时间戳
function CheckIsEventOpenDay(eventid)
    local isopen=0
    local opentime=0
    local closetime=0

    local time=os.date("*t",os.time())
    local weekday=time.wday
    if weekday==1 then
        weekday=8
    end
    weekday=weekday-1
    local eventopenH=Setting_Event[eventid].opentimetab.h
    local eventopenM=Setting_Event[eventid].opentimetab.m

    local eventcloseH=Setting_Event[eventid].closetimetab.h
    local eventcloseM=Setting_Event[eventid].closetimetab.m
    --如果当天开活动，且当前时间在活动开启前
    if string.find(Setting_Event[eventid].openweek,"2004#"..weekday) then
        isopen=1
        opentime=os.time({year=time.year,month=time.month,day=time.day,hour=eventopenH,min=eventopenM,sec=0})
        closetime=os.time({year=time.year,month=time.month,day=time.day,hour=eventcloseH,min=eventcloseM,sec=0})

        if os.time()>closetime then--当前时间在活动开启后
            local a=os.time({year=time.year,month=time.month,day=time.day})
            while true do
                a=a+86400
                local wday=os.date("*t",a).wday
                if wday==1 then
                    wday=8
                end
                wday=wday-1
                if string.find(Setting_Event[eventid].openweek,"2004#"..wday) then
                    opentime=os.time({year=os.date("*t",a).year,month=os.date("*t",a).month,day=os.date("*t",a).day,hour=eventopenH,min=eventopenM,sec=0})
                    closetime=os.time({year=os.date("*t",a).year,month=os.date("*t",a).month,day=os.date("*t",a).day,hour=eventcloseH,min=eventcloseM,sec=0})
                    break
                end
            end
        end
    else--当天不开活动，检测下一次开活动的日期
        isopen=0
        local a=os.time({year=time.year,month=time.month,day=time.day})
        while true do
            a=a+86400
            local wday=os.date("*t",a).wday
            if wday==1 then
                wday=8
            end
            wday=wday-1
            if string.find(Setting_Event[eventid].openweek,"2004#"..wday) then
                opentime=os.time({year=os.date("*t",a).year,month=os.date("*t",a).month,day=os.date("*t",a).day,hour=eventopenH,min=eventopenM,sec=0})
                closetime=os.time({year=os.date("*t",a).year,month=os.date("*t",a).month,day=os.date("*t",a).day,hour=eventcloseH,min=eventcloseM,sec=0})
                break
            end
        end
    end
    return isopen,opentime,closetime
end


function ssrStrSplit2(str, reps)
    -- ssrPrint(debug.traceback())
	local r = {}
	if str == nil then return nil end
	string.gsub(str, "[^"..reps.."]+", function(w) table.insert(r, tonumber(w) or w ) end)
    return r
end

--repsArr  切割符 {"|","#"}|：第一切割 #：第二切割
-- att = "3#1#4260|3#3#36|3#4#76"
--解析为
-- att = {
--     [1] = {
--         [1] = 3,
--         [2] = 1,
--         [3] = 4260,
--     },
--     [2] = {
--         [1] = 3,
--         [2] = 3,
--         [3] = 36,
--     },
--     [3] = {
--         [1] = 3,
--         [2] = 4,
--         [3] = 76,
--     },
-- },
--切割字符串
function ssrStrSplitByMore(str, repsArr)
    if #repsArr < 1 then
        return tonumber(str) or str
    end
    local repsArrCopy = {}

    for k,v in ipairs(repsArr) do
        repsArrCopy[k] = v
    end
    
    local r = ssrStrSplit2(str,repsArrCopy[1])
    table.remove(repsArrCopy, 1)
    
    for k,v in ipairs(r) do
        r[k] = ssrStrSplitByMore(v,repsArrCopy)
    end
    
    return r
end




--判断两个日期是否在同一周
function isSameWeek(time1, time2)
    -- 将时间转换为table格式
    local t1 = os.date("*t", time1)
    local t2 = os.date("*t", time2)
    -- 计算ISO 8601标准下的第几周
    local function getIsoWeek(t)
        -- 创建一个假的日期，用于计算该年的第一个周四
        local firstThursday = os.time{year=t.year, month=1, day=4}
        local ftDayOfYear = tonumber(os.date("%j", firstThursday))
        local ftWeekDay = tonumber(os.date("%w", firstThursday)) -- 周日是1，周六是7
        -- 调整到周一作为一周的第一天 (ISO 8601)
        if ftWeekDay == 7 then ftWeekDay = 0 end -- 如果是星期六，调整为0
        ftWeekDay = (ftWeekDay + 5) % 7 + 1 -- 转换为从周一（1）开始
        -- 第一个周四所在的那一周是第一周
        local week1 = math.floor((ftDayOfYear - ftWeekDay + 7) / 7) + 1
        -- 获取当前日期的一年中的第几天以及星期几
        local time=os.time(t)
        local dayOfYear = tonumber(os.date("%j", time))
        local weekDay = tonumber(os.date("%w", time)) -- 周日是1，周六是7
        -- 调整到周一作为一周的第一天 (ISO 8601)
        if weekDay == 7 then weekDay = 0 end -- 如果是星期六，调整为0
        weekDay = (weekDay + 5) % 7 + 1 -- 转换为从周一（1）开始
        -- 计算当前日期属于哪一周
        local currentWeek = math.floor((dayOfYear - weekDay + 7) / 7) + week1
        -- 特殊处理：如果是在年的开头或结尾，可能需要检查是否属于上一年或下一年的第一周
        if currentWeek < 1 then
            -- 可能属于上一年的最后一周
            return getIsoWeek(os.date("*t", os.time{year=t.year-1, month=12, day=31}))
        elseif currentWeek > 52 then
            -- 可能属于下一年的第一周
            return getIsoWeek(os.date("*t", os.time{year=t.year+1, month=1, day=1}))
        else
            return currentWeek
        end
    end

    -- 比较两个日期所在的ISO周数是否相同
    return getIsoWeek(t1) == getIsoWeek(t2)
end

local colortab = {"#46E7A8", "#57B7FA", "#F281FF", "#FBA23E", "#E7D25E", "#FF7777", "#F99EB4", "#FFED00", "#FF1493"}
--获取道具颜色名字
function GetItemColorName(actor, itemid)
    local grade = tonumber(fieldvalue(actor, itemid .. "_Grade")) or 0
    local color = colortab[grade]
    local name = fieldvalue(actor, itemid .. "_NAME")
    local nametsr = string.format("<font color='%s'>%s</font>", color, name)
    return nametsr
end


function SendDiyMsg(actor, event_name, info)
    local map = info
    map.servid = serveridx(actor)
    map.server_name = servername(actor)
    local data = {
        event_name = event_name,
        map = map
    }
    senddiymsg(actor,tbl2json(data))
end


function Strsplit(str, char)
    local splitRet = {}
    repeat
        local _Ret = string.gsub(str, "^(.-)%" .. char .. "(.-)$", function(a, b)
            splitRet[#splitRet + 1] = a
            str = b
        end)
        if str == _Ret then
            splitRet[#splitRet + 1] = _Ret
            break
        end
    until (str == "")
    return splitRet
end



function backCity(actor)
    local mapid = targetinfo(actor, "NEWMAP")
    local map = mapid
    if string.find(mapid, "-") then
        local tab = Strsplit(mapid, "-")
        map = tab[1]
    end
    if RespawnPoint_cfg[map] then
        local data = RespawnPoint_cfg[map].Born
        local mapid,x,y,range = tostring(data[1]), math.floor(data[2]), math.floor(data[3]), math.floor(data[4])
        mapmove(actor, mapid, x, y, range)
    else
        mapmove(actor, "101002", 365, 494, 3)
    end
end


function getyb(actor)
    return money(actor, 2)
end
function getbindyb(actor)
    return money(actor, 5)
end
function getallyb(actor)
    return money(actor, 5)+money(actor, 2)
end
function delyb(actor,itemnum)
    changemoney(actor, 2, "-", itemnum)
end
function delbindyb(actor,itemnum)
    local yb = getyb(actor)
	local bdyb = getbindyb(actor)
    if yb+bdyb < itemnum then
        sendmsg(actor, 9, "[b]热血币数量不足[/b]")
        return
    end
	if itemnum <= bdyb then
		changemoney(actor, 5, "-", itemnum)
	else
		changemoney(actor, 5, "-", bdyb)
        changemoney(actor, 2, "-", itemnum-bdyb)
	end
end
-- 无金符绑定经济：普通金币(1)卖出/回收时映射为绑定金币(4)
function mapBindEconomyMoneyId(actor, moneyId)
    local pid = tonumber(moneyId)
    if not pid then
        return moneyId
    end
    if getJinFu(actor) then
        return pid
    end
    if pid == 1 then
        return 4
    end
    if pid == 2 then
        return 5
    end
    return pid
end

function getgold(actor)
    return money(actor, 1)
end
function getbindgold(actor)
    return money(actor, 4)
end
function getallgold(actor)
    return money(actor, 1) + money(actor, 4)
end
function delgold(actor, itemnum)
    changemoney(actor, 1, "-", itemnum)
end
function delbindgold(actor, itemnum)
    local g = getgold(actor)
    local bdg = getbindgold(actor)
    if g + bdg < itemnum then
        sendmsg(actor, 9, "[b]银两数量不足[/b]")
        return false
    end
    if itemnum <= bdg then
        changemoney(actor, 4, "-", itemnum)
    else
        changemoney(actor, 4, "-", bdg)
        changemoney(actor, 1, "-", itemnum - bdg)
    end
    return true
end

function getrxb(actor)
    return money(actor, 9)
end
function getbindrxb(actor)
    return money(actor, 17)
end
function getallrxb(actor)
    return money(actor, 9)+money(actor, 17)
end
function delrxb(actor,itemnum)
    changemoney(actor, 2, "-", itemnum)
end
function delbindrxb(actor,itemnum)
    local rxb = getrxb(actor)
	local bdrxb = getbindrxb(actor)
    if rxb+bdrxb < itemnum then
        sendmsg(actor, 9, "[b]元宝数量不足[/b]")
        return
    end
	if itemnum <= bdrxb then
		changemoney(actor, 17, "-", itemnum)
	else
		changemoney(actor, 17, "-", bdrxb)
        changemoney(actor, 9, "-", itemnum-bdrxb)
	end
end

function getItemNum(actor,itemid)
    local itemname = itemid
    if type(itemid) == "number" then  --货币
        itemname = fieldvalue(actor, string.format("%d_%s", itemid, "Name"))
    end
    if itemname == "绑定金币" then
        return getallgold(actor)
    elseif itemname == "银两" then
        return getgold(actor)
    elseif itemname == "绑定元宝" then
        return getallyb(actor)
    elseif itemname == "元宝" then
        return getyb(actor)
    elseif itemname == "绑定热血币" then
        return getallrxb(actor)
    elseif type(itemid) == "number" and itemid <= 100 then  --货币
        return money(actor, itemid)
    else
        return bagitemcount(actor,itemid)
    end
end
function delItemNum(actor,itemid,itemnum)
    local itemname = itemid
    if type(itemid) == "number" then  --货币
        itemname = fieldvalue(actor, string.format("%d_%s", itemid, "Name"))
    end
    if itemname == "绑定金币" then
        delbindgold(actor, itemnum)
    elseif itemname == "银两" then
        delgold(actor, itemnum)
    elseif itemname == "绑定元宝" then
        delbindyb(actor,itemnum)
    elseif itemname == "元宝" then
        delyb(actor,itemnum)
    elseif itemname == "绑定热血币" then
        delbindrxb(actor,itemnum)
    else
        takeitem(actor,""..itemname.."#"..itemnum.."#0")
    end
end


function ConditionPD(actor,param1,param2)
    if param1 == "等级" then
        local value= level(actor)
        return value >= param2
    elseif param1 == "转职等级" then
        local value=targetinfo(actor, "RELEVEL")
        return value >= param2
    else
        local value = gethumvar(actor,param1) or 0
        return value >= param2
    end
end

--给物品
function giveItemByTable(actor, tab)
    local itemstr = ""
    for idx,num in pairs(tab) do
        if itemstr ~= "" then
            itemstr = itemstr.."&"
        end
        itemstr = itemstr..idx.."#"..num
    end
    giveitem(actor, itemstr)
end

--批量给物品，加经验
function giveItmeByList(actor, tab)
    local itemstr = ""
    local exp = 0
    for idx,num in pairs(tab) do
        if idx == 3 then
            exp = num
        else
            if itemstr ~= "" then
                itemstr = itemstr.."&"
            end
            itemstr = itemstr..idx.."#"..num
        end
    end
    if exp > 0 then
        changeexp(actor, "+", exp)
    end
    giveitem(actor, itemstr)
end

function mapMove(actor,x,y,mapid,breakAutoFight,range)
    breakAutoFight = breakAutoFight or 1
    local range = tonumber(range) or 3
    -- local newX,newY = math.random(-range,range),math.random(-range,range)
    gotonow(actor, x , y , tostring(mapid), breakAutoFight,range)
end

-- 检查是否在同一队伍
function isInSameTeam(actor1, actor2)
    local team1 = targetinfo(actor1, "GROUPID")
    local team2 = targetinfo(actor2, "GROUPID")
    return team1 > 0 and team1 == team2
end

function GetMonthMxDay()
    -- 获取当前日期的年份和月份
    local year = os.date("%Y")
    local month = os.date("%m") + 1
    if month > 12 then
    month = 1
    year = year + 1
    end
    local timestamp = os.time({year = year, month = month, day = 1}) - 86400
    local date = os.date("!*t", timestamp)
    return date.day or 28
end

-- Attribute 字符串属性转表
function Attribute2Table(attribute)
    local attrTable = {}
    if not attribute or attribute == "" then
        return attrTable
    end
    local attrList1 = string.split(attribute, "|")
    for _, attr in ipairs(attrList1) do
        local attrList2 = string.split(attr, "#")
        table.insert(attrTable, {tonumber(attrList2[1]) or 0,tonumber(attrList2[2]) or 0, tonumber(attrList2[3]) or 0})
    end
    return attrTable
end


local Transfer = require("Envir/QuestDiary/game_config/Transfer.lua")
local Recycle = require("Envir/QuestDiary/game_config/Recycle.lua")
local RecycleItemCfg = require("Envir/QuestDiary/game_config/RecycleItemCfg")
local item = require("Envir/QuestDiary/game_config/item.lua")
local ItemEquip = require("Envir/QuestDiary/game_config/ItemEquip.lua")
local _PetEquipPos = {           -- 宠物装备位置
    ["灵兽利爪"]  = 0,    
    ["灵兽护具"]  = 1,    
    ["灵兽系带"]  = 2,    
    ["灵兽兽环"]  = 3,    
}
-- 从装备配置取职业 ClassID（1~6；0=通用）。服务端 ItemEquip 常无 TransferID，用 ConditionId 兜底
local function getItemClassIdByCfg(itemCfg)
    if not itemCfg then
        return 0
    end
    local tid = itemCfg.TransferID
    if tid and Transfer[tid] then
        return Transfer[tid].ClassID or 0
    end
    local cid = itemCfg.ConditionId
    if type(cid) == "number" then
        for _, tr in pairs(Transfer) do
            if tr.ConditionID == cid then
                return tr.ClassID or 0
            end
        end
    elseif type(cid) == "string" and cid ~= "" then
        -- 例如 "[10]&[65000]"，65000 对应 Transfer 里的职业
        for num in string.gmatch(cid, "%[(%d+)%]") do
            local condId = tonumber(num)
            if condId then
                for _, tr in pairs(Transfer) do
                    if tr.ConditionID == condId then
                        return tr.ClassID or 0
                    end
                end
            end
        end
    end
    return 0
end

-- 热血石名称末尾 (弓/枪/医/刀/剑) 与 job 对照
local HOTBLOOD_JOB_SUFFIX = {
    [1] = "弓",
    [2] = "枪",
    [4] = "医",
    [5] = "刀",
    [6] = "剑",
}

local function isOwnJobHotBloodStone(actor, itemCfg, itemid)
    local ok, qhTab = pcall(require, "Envir/QuestDiary/game_config/cfgcsv/EquipQHItemTab.lua")
    if not ok or not qhTab then
        return false
    end
    local qh = qhTab[itemid] or qhTab[tostring(itemid)]
    if not qh or not qh.limitJob then
        return false
    end
    -- 确认是热血石（用配置表 Name / itemname，不用 ShowName）
    local name = ""
    local row = item[itemid] or item[tostring(itemid)]
    if row and row.Name and row.Name ~= "" then
        name = row.Name
    elseif qh.itemname and qh.itemname ~= "" then
        name = qh.itemname
    end
    if name == "" or not string.find(name, "热血石", 1, true) then
        return false
    end
    local myJob = tonumber(job(actor)) or 0
    for _, j in pairs(qh.limitJob) do
        if tonumber(j) == myJob then
            return true
        end
    end
    return false
end

-- 强化/赋予/合成过的装备：不参与自动回收（手动出售 recycleAllItem 不经过此处）
local function resolveItemObject(actor, makeindex)
    if not makeindex then
        return nil
    end
    if type(makeindex) ~= "string" and type(makeindex) ~= "number" then
        return makeindex
    end
    local itemObj = itemobjbymakeindex(actor, makeindex)
    if itemObj then
        return itemObj
    end
    local asNumber = tonumber(makeindex)
    if asNumber then
        itemObj = itemobjbymakeindex(actor, asNumber)
        if itemObj then
            return itemObj
        end
    end
    local asString = tostring(makeindex)
    if asString and asString ~= "" then
        itemObj = itemobjbymakeindex(actor, asString)
        if itemObj then
            return itemObj
        end
    end
    return nil
end

local function isForgeProtectedEquipObj(actor, makeindex)
    local itemObj = resolveItemObject(actor, makeindex)
    if not itemObj then
        --print("AutoRecycleProtect: no itemObj for makeindex", tostring(makeindex))
        return false
    end
    local itemid = tonumber(getiteminfo(itemObj, "INDEX") or 0)
    local qhlv = tonumber(getiteminfo(itemObj, "INTVALUE0") or 0)
    local fylv = tonumber(getiteminfo(itemObj, "INTVALUE1") or 0)
    local hclv = tonumber(getiteminfo(itemObj, "INTVALUE2") or 0)
    local protected = qhlv > 0 or fylv > 0 or hclv > 0
    if protected then
        --print("AutoRecycleProtect: protected item", itemid, tostring(makeindex), "qhlv", qhlv, "fylv", fylv, "hclv", hclv)
    else
        --print("AutoRecycleProtect: not protected", itemid, tostring(makeindex), "qhlv", qhlv, "fylv", fylv, "hclv", hclv)
    end
    return protected
end

local function autoRecycleDebug(itemid, makeindex, msg)
    local makeidx = tostring(makeindex or "")
    --print("AutoRecycleDebug:", itemid, makeidx, msg)
end

-- auto recycle reentry guard
local _autoRecycleRunning = {}

local function getAutoRecycleActorKey(actor)
    return tostring(userid(actor) or actor)
end

-- currency: changemoney; real item(5016/5017/5018): giveitem
local function giveRecycleReward(actor, priceId, num)
    local pid = tonumber(priceId)
    local amount = tonumber(num) or 0
    if not pid or amount <= 0 then
        return
    end
    pid = mapBindEconomyMoneyId(actor, pid)
    local moneyCfg = item[pid]
    if moneyCfg and tonumber(moneyCfg.StdMode) == 0 then
        changemoney(actor, pid, "+", amount)
    else
        giveitem(actor, pid .. "#" .. amount)
    end
    if pid == 1 or pid == 4 then
        MentorShipChangTask(actor, 9, pid, amount)
    end
end

-- OverLap>1: stackable (diamond stone / potion etc.)
local function isStackableItemCfg(itemCfg)
    return (tonumber(itemCfg.OverLap) or 0) > 1
end

local function getStackItemCount(actor, makeindex)
    local itemObj = resolveItemObject(actor, makeindex)
    if not itemObj then
        return 1
    end
    local cnt = tonumber(getiteminfo(itemObj, "COUNT")) or 1
    if cnt < 1 then
        return 1
    end
    return cnt
end

-- 细项回收：是否应自动卖（true=卖，false=保留）
function shouldAutoRecycleByItemCfg(actor, itemid, makeindex, keepMap)
    if gethumvar(actor, VarCfg.U_AutoSell) ~= 1 then
        autoRecycleDebug(itemid, makeindex, "U_AutoSell disabled")
        return false
    end
    if not RecycleItemCfg.IsManagedItem(itemid) then
        autoRecycleDebug(itemid, makeindex, "not managed item")
        return false
    end
    local itemCfg = ItemEquip[itemid] or item[itemid]
    if not itemCfg or not itemCfg.recycle or itemCfg.recycle == "" then
        autoRecycleDebug(itemid, makeindex, "no recycle config")
        return false
    end
    local map = keepMap
    if map == nil then
        local bag = require("Envir/QuestDiary/game/bag")
        map = bag.getRecycleKeepMap(actor)
    end
    local keep = map[tostring(itemid)]
    if keep == nil then
        local row = RecycleItemCfg.GetItemRow(itemid)
        keep = row and RecycleItemCfg.GetDefaultKeepForItem(row) or 1
    end
    -- 1=勾选回收自动卖；0=不回收保留
    if tonumber(keep) ~= 1 then
        autoRecycleDebug(itemid, makeindex, "keep map disabled")
        return false
    end
    -- 保留本职业：本职业装备 + 通用部位 + 本职业热血石 不自动回收
    if gethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB) ~= 0 then
        local classId = getItemClassIdByCfg(itemCfg)
        if classId > 0 and classId == job(actor) then
            autoRecycleDebug(itemid, makeindex, "keep own job item")
            return false
        end
        local stdMode = tonumber(itemCfg.StdMode) or 0
        if stdMode == 8 or stdMode == 9 or stdMode == 51
            or stdMode == 15 or stdMode == 19 or stdMode == 22 then
            autoRecycleDebug(itemid, makeindex, "keep common/stdmode item")
            return false
        end
        if isOwnJobHotBloodStone(actor, itemCfg, itemid) then
            autoRecycleDebug(itemid, makeindex, "keep hot blood stone")
            return false
        end
    end
    if isForgeProtectedEquipObj(actor, makeindex) then
        autoRecycleDebug(itemid, makeindex, "protect by forged/affixed/composed item")
        return false
    end
    autoRecycleDebug(itemid, makeindex, "allowed to auto recycle")
    return true
end

-- delCount: default 1; bag-space auto recycle passes full stack for stackable items
function doAutoRecycleOneItem(actor, itemid, makeindex, delCount)
    delCount = tonumber(delCount) or 1
    if delCount < 1 then
        delCount = 1
    end
    local itemCfg = ItemEquip[itemid] or item[itemid]
    if not itemCfg or not itemCfg.recycle or itemCfg.recycle == "" then
        return
    end
    if isForgeProtectedEquipObj(actor, makeindex) then
        return
    end
    -- addbag 第2参实际是物品对象，不是 MAKEINDEX 数字
    local mi = nil
    if type(makeindex) == "string" or type(makeindex) == "number" then
        mi = tostring(makeindex)
    elseif makeindex then
        mi = getiteminfo(makeindex, "MAKEINDEX")
        if mi then
            mi = tostring(mi)
        end
    end
    local deleted = false
    if mi and mi ~= "" and mi ~= "0" then
        deleted = delitembymakeindex(actor, mi, delCount)
    end
    -- 兜底：按物品名扣（仅 makeindex 删失败时）
    if not deleted and itemCfg.Name and itemCfg.Name ~= "" then
        takeitem(actor, itemCfg.Name .. "#" .. delCount .. "#0")
        deleted = true
    end
    if not deleted then
        autoRecycleDebug(itemid, makeindex, "delete failed")
        return
    end
    autoRecycleDebug(itemid, makeindex, "recycled")
    -- 删成功后再给回收奖励（数量按 delCount 结算）
    local jiacheng = scriptabil(actor, 118)
    local recycleList = string.split(itemCfg.recycle, "|")
    for m = 1, #recycleList do
        local recycle = recycleList[m]
        local priceObj = string.split(recycle, "#")
        local priceId = priceObj[1]
        local unitNum = tonumber(priceObj[2]) or 0
        local num = unitNum * delCount
        if jiacheng and tonumber(priceId) == 1 then
            num = num + math.floor(num * jiacheng / 10000)
        end
        giveRecycleReward(actor, priceId, num)
    end
end

-- 获取自动回收「满多少格触发」阈值
local function getAutoRecycleSlotThreshold(actor)
    local minSlot = 150
    local maxSlot = 178
    local v = tonumber(gethumvar(actor, VarCfg.U_RECYCLE_SLOT_THRESHOLD))
    if v == nil then
        return minSlot
    end
    if v < minSlot then
        v = minSlot
    end
    if v > maxSlot then
        v = maxSlot
    end
    return v
end

-- 物品占用格 >= 阈值时，扫描背包批量自动回收
function tryAutoRecycleByBagSpace(actor)
    if gethumvar(actor, VarCfg.U_AutoSell) ~= 1 then
        return
    end
    local uid = getAutoRecycleActorKey(actor)
    if _autoRecycleRunning[uid] then
        return
    end
    _autoRecycleRunning[uid] = true
    local ok, err = pcall(function()
        local threshold = getAutoRecycleSlotThreshold(actor)
        if threshold <= 0 then
            autoRecycleDebug(0, 0, "threshold<=0, skip batch recycle")
            return
        end
        local usedSlots = tonumber(bagusercount(actor)) or 0
        if usedSlots < threshold then
            autoRecycleDebug(0, 0, "usedSlots<" .. threshold .. ", skip batch recycle")
            return
        end
        local bagMod = require("Envir/QuestDiary/game/bag")
        local keepMap = bagMod.getRecycleKeepMap(actor)
        local bagItems = getbagitems(actor) or {}
        local pending = {}
        for _, makeindex in ipairs(bagItems) do
            local itemObj = resolveItemObject(actor, makeindex)
            if itemObj then
                local itemid = tonumber(getiteminfo(itemObj, "INDEX") or 0)
                if itemid > 0 and shouldAutoRecycleByItemCfg(actor, itemid, makeindex, keepMap) then
                    table.insert(pending, { itemid = itemid, makeindex = makeindex })
                end
            end
        end
        for _, one in ipairs(pending) do
            usedSlots = tonumber(bagusercount(actor)) or 0
            if usedSlots < threshold then
                break
            end
            local oneCfg = ItemEquip[one.itemid] or item[one.itemid]
            local delCount = 1
            -- A: stackable item sell whole stack to free 1 bag slot
            if oneCfg and isStackableItemCfg(oneCfg) then
                delCount = getStackItemCount(actor, one.makeindex)
            end
            doAutoRecycleOneItem(actor, one.itemid, one.makeindex, delCount)
        end
    end)
    _autoRecycleRunning[uid] = nil
    if not ok then
        error(err)
    end
end

function recycleEnterBag(actor,itemid,makeindex)
    local allSellIds = gethumvar(actor,VarCfg.T_AUTO_SELL_IDS)
    if allSellIds == "" or allSellIds == 0 then
        allSellIds = {}
    else
        allSellIds = json2tbl(allSellIds)
    end
    --物品数据
    local itemCfg = {}
    if item[itemid] then
        itemCfg = item[itemid]
    end
    if ItemEquip[itemid] then
        itemCfg = ItemEquip[itemid]
    end
    --品阶
    local a=false
    --是否通过本职业
    local b=false
    --高于等级回收
    local c=false
    --首饰
    local d=false
    --箭矢
    local e=false
    --宠物装备
    local f=false
    --回收配置
    local canNext = false
    -- 宠兽装备回收
    local isPet = false
    if _PetEquipPos[itemCfg.StdName] then
        isPet = true
    end
    --勾选等级回收
    local needLevel = 0 
    if itemCfg.Need then
        local needTab = StrSplit2(itemCfg.Need, "#")
        needLevel = tonumber(needTab[1]) == 1 and tonumber(needTab[3]) or 0
    end
    for _,obj in pairs(Recycle) do
        if allSellIds[obj.Name] == 1 and obj.ConditionType == 1 then
            if needLevel >= obj.Condition[1] and needLevel <= obj.Condition[2] then
                canNext = true
            end
        end
    end
    -- 宠兽装备不判断等级
    if isPet then
        canNext = true
    end
    if not canNext then
        return 
    end
    --品阶
    for _,obj in pairs(Recycle) do
        if allSellIds[obj.Name] == 1 and obj.ConditionType == 2 and not isPet then
            if itemCfg.Grade == obj.Condition then
                a = true
            end
        end
    end
    --是否本职业（TransferID 为空时用 getItemClassIdByCfg 兜底，避免 nil 报错）
    local classId = getItemClassIdByCfg(itemCfg)
    if classId > 0 then
        if classId == job(actor) then
            b = true
        else
            b = false
        end
        if allSellIds["非本职业装备"] == 1 then
            b = true
        end
    else
        b = true
    end
    --高于等级回收
    if allSellIds["高于等级回收"] == 1 then
        c = true
    else
        c = needLevel <= level(actor)
    end
    --首饰
    for _,obj in pairs(Recycle) do
        if obj.Name == "首饰" then
            for k =1 ,#obj.Condition do
                if obj.Condition[k] == itemCfg.StdMode then
                    --拾取的是首饰
                    if allSellIds["首饰"] == 1 then
                        d = true
                    else
                        d = false
                    end
                else
                    d = true
                end
            end
            
        end
        if obj.Name == "箭矢" then
            for p = 1 ,#obj.Condition do
                if obj.Condition[p] == itemCfg.StdMode then
                    if allSellIds["箭矢"] == 1 then
                        e = true
                    else
                        e=false
                    end
                else
                    e = true
                end
            end          
        end
    end
    -- 宠物
    if isPet then
        for _,obj in pairs(Recycle) do
            if allSellIds[obj.Name] == 1 and obj.ConditionType == 6 and isPet then
                for k = 1 ,#obj.Condition do
                    if obj.Condition[k] == itemid then
                        f = true
                    end
                end
            end
        end
    end
        -- 没有品阶勾选项时，跳过品阶检查
        local hasGradeFilter = false
        for _,obj in pairs(Recycle) do
            if allSellIds[obj.Name] == 1 and obj.ConditionType == 2 then
                hasGradeFilter = true
                break
            end
        end
        if not hasGradeFilter then
            a = true
        end
        -- 装备类型：武器/衣服等（ConditionType=3）
        local g = false
        local hasTypeFilter = false
        for _,obj in pairs(Recycle) do
            if obj.ConditionType == 3 and allSellIds[obj.Name] == 1 then
                hasTypeFilter = true
                for k = 1, #obj.Condition do
                    if itemCfg.StdMode == obj.Condition[k] then
                        g = true
                        break
                    end
                end
            end
        end
        if not hasTypeFilter then
            g = true
        end
        -- 不是首饰/箭矢时，d/e 默认通过
        if d == false and e == false then
            d = true
            e = true
        end
        if ((a and b and c and d and e and g) or f) then
            local jiacheng = scriptabil(actor, 118)
            local recycleList = string.split(itemCfg.recycle, "|")
            for m =1,#recycleList do
                local recycle = recycleList[m]
                local priceObj = string.split(recycle, "#")
                local priceId = tonumber(priceObj[1])
                local num = tonumber(priceObj[2]) or 0
                if jiacheng and priceId == 1 then
                    num = num + math.floor(num * jiacheng / 10000)
                end
                priceId = mapBindEconomyMoneyId(actor, priceId)
                giveitem(actor, priceId.."#"..num)
                if priceId == 1 or priceId == 4 then
                    MentorShipChangTask(actor, 9, priceId, num)
                end
            end
        delItemNum(actor,itemid,1) 
    else
        -- print("不回收这件")
    end
end
function recycleAllItem(actor,allItemIds)
    local allSellIds = gethumvar(actor,VarCfg.T_AUTO_SELL_IDS)
    if allSellIds == "" or allSellIds == 0 then
        allSellIds = {}
    else
        allSellIds = json2tbl(allSellIds)
    end
    --物品数据
    local allItemList = getbagitems(actor)
    -- dump(allItemList)
    local giveMoney = {}
    local delItemMakeIndexs = ""
    local processedMakeIndex = {}
    for i=1,#allItemIds do
        local makeIndex = allItemIds[i]
        local makeIndexKey = tostring(makeIndex)
        if makeIndex and not processedMakeIndex[makeIndexKey] then
            processedMakeIndex[makeIndexKey] = true
            -- if isInBag(actor,allItemIds[i].makeIndex) then
            local result = hasitem(actor, makeIndex)
            if result and result == 1 then
                local itemObj = itemobjbymakeindex(actor, makeIndex)
                if not itemObj then
                    --print("AutoRecycleAll skip no itemObj:", makeIndex)
                else
                    local itemid = tonumber(getiteminfo(itemObj, "INDEX")) or 0
                    local itemcount = tonumber(getiteminfo(itemObj, "COUNT")) or 1
                    local itemCfg = {}
                    if Item_cfg[itemid] then
                        itemCfg = Item_cfg[itemid]
                    end
                    if ItemEquip_cfg[itemid] then
                        itemCfg = ItemEquip_cfg[itemid]
                    end
                    if not itemCfg or not itemCfg.recycle or itemCfg.recycle == "" then
                        --print("AutoRecycleAll skip no recycle config:", itemid, makeIndex)
                    elseif isForgeProtectedEquipObj(actor, itemObj) then
                        --print("AutoRecycleAll skip protected item:", itemid, makeIndex)
                    else
                        delItemMakeIndexs = delItemMakeIndexs == "" and makeIndexKey or delItemMakeIndexs..","..makeIndexKey
                        local recycleList = string.split(itemCfg.recycle, "|")
                        for w=1,#recycleList do
                            local recycle = recycleList[w]
                            local priceObj = string.split(recycle, "#")
                            local priceId = priceObj[1]
                            local num = priceObj[2] * itemcount
                            if giveMoney[priceId] then
                                giveMoney[priceId] = giveMoney[priceId] + num
                            else
                                giveMoney[priceId]  = num
                            end
                        end
                    end
                end
            else
                -- print("背包里没有了")
            end
        end
    end
    local giveStr = ""
    local jiacheng = abil(actor, 14) or 0
    for w,e in pairs(giveMoney) do
        local num = e
        local pid = tonumber(w)
        if pid == 1 then
            num = e + math.floor(e * jiacheng/10000)
        end
        pid = mapBindEconomyMoneyId(actor, pid)
        giveStr = giveStr..pid.."#"..num.."&"
        if pid == 1 or pid == 4 then
            MentorShipChangTask(actor, 9, pid, num)
        end
    end
    giveitem(actor, giveStr)
    delitembymakeindex(actor, delItemMakeIndexs)

    GameEvent.push(EventCfg.onRecycle, actor)
end

local Master_and_apprentice = require("Envir/QuestDiary/game_config/cfgcsv/Master_and_apprentice.lua")

function getTaskByType(task_target,task_target_param)
    local Task = {}
    for i=1,#Master_and_apprentice do
        local item = Master_and_apprentice[i]
        if item.task_target == task_target then
            --table 的只有击杀怪物 7  获得道具 4
            if type(item.task_target_param) == 'table' then
                local count = 0
                for w=1,#item.task_target_param do
                    if item.task_target == 4 then
                        --获得道具
                        count = count + 1
                    else
                    --击杀
                        if item.task_target_param[w][1] == tonumber(task_target_param)  or item.task_target_param[w][1] == "*"  then
                            count = count + 1
                        end
                    end
                end
                if count == #item.task_target_param then
                   table.insert(Task,item)
                end
            else
               if tonumber(item.task_target_param) == tonumber(task_target_param) or item.task_target_param == "*" then
                   table.insert(Task,item)
               end
            end
        end
    end
    return Task
end

function MentorShipChangTask(actor,task_target,task_target_param,data)
    local taskList = getTaskByType(task_target,task_target_param)
    for index=1,#taskList do
        local task = taskList[index]
        local ID = task.ID
        if ID then
            local myTaskProBy = {}
            if task.type == 1 then
            else
                if task.type == 2 then
                    myTaskProBy= json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprenticeTaskPro"))
                end
                if task.type == 3 then
                    myTaskProBy = json2tbl(getcustvar("11_"..userid(actor).."_".."t_ApprenticeGxdTask"))
                end
                if not myTaskProBy then
                    return 
                end
                local userID = userid(actor)
                if myTaskProBy[""..ID] then
                    if task.task_target == 1 or task.task_target == 2 or task.task_target == 6 or task.task_target == 8  then
                            --等级 转生 培养  贡献度
                        myTaskProBy[""..ID].num = data > task.task_target_num and task.task_target_num or data
                    end
                    if task.task_target == 4 then
                        --获得道具
                        local count = 0
                        for i=1,#task.task_target_param do
                            for i=1,#task_target_param do
                                --要求品阶
                                if task_target_param[i] == 3 and task.task_target_param[i][1] == 3 then
                                    if  task.task_target_param[i][2] ~= "*" or data.Grade >= tonumber(task.task_target_param[i][2]) then
                                        count = count + 1
                                    end
                                end
                                --装备等级
                                if  task_target_param[i] == 4 and task.task_target_param[i][1] == 4 then
                                    if task.task_target_param[i][2] ~= "*" or  data.NeedLevel >= tonumber(task.task_target_param[i][2]) then
                                        count = count + 1
                                    end
                                end
                                --物品ID
                                if task_target_param[i] == 1 and task.task_target_param[i][1] == 1 then
                                    if task.task_target_param[i][2] == "*" or  data.itemId == tonumber(task.task_target_param[i][2]) then
                                        count = count + 1
                                    end
                                end
                            end
                        end
                        if count == #task_target_param  then
                            local num = data.num
                            myTaskProBy[""..ID].num = (myTaskProBy[""..ID].num + num) >= task.task_target_num and task.task_target_num or(myTaskProBy[""..ID].num + num)
                        end
                    end
                    if task.task_target == 5 then
                            --完成次数
                        myTaskProBy[""..ID].num = myTaskProBy[""..ID].num  >= task.task_target_num and task.task_target_num or (myTaskProBy[""..ID].num + 1)
                    end
                    if task.task_target == 7 then
                            --击杀
                            --任意怪
                        if task.task_target_param[1][1] == "*" then
                            --任意怪物
                            if tonumber(targetinfo(actor,"NEWMAP")) == tonumber(task.task_target_param[1][2]) or task.task_target_param[1][2] == "*" then 
                            --指定地图
                                myTaskProBy[""..ID].num = (myTaskProBy[""..ID].num +1 ) >task.task_target_num and task.task_target_num or (myTaskProBy[""..ID].num +1)
                            end
                        
                        elseif task.task_target_param[1] == data then
                            --指定怪物
                            if tonumber(targetinfo(actor,"NEWMAP")) == tonumber(task.task_target_param[1][2]) or task.task_target_param[1][2] == "*" then 
                                --指定地图
                                myTaskProBy[""..ID].num = (myTaskProBy[""..ID].num +1 ) >task.task_target_num and task.task_target_num or (myTaskProBy[""..ID].num +1)
                            end
                        end
                    end
                    if task.task_target == 9 then
                        --货币
                        myTaskProBy[""..ID].num = (myTaskProBy[""..ID].num + data) > task.task_target_num and task.task_target_num or (myTaskProBy[""..ID].num + data)
                    end
                    --师徒副本
                    if task.task_target == 10 then
                        myTaskProBy[""..ID].num = (myTaskProBy[""..ID].num + 1) > task.task_target_num and task.task_target_num or (myTaskProBy[""..ID].num + 1)
                    end
                    if task.type == 2 then
                        sefcustvar(11,userID,'t_ApprenticeTaskPro',tbl2json(myTaskProBy))
                    end
                    if task.type == 3 then
                        sefcustvar(11,userID,'t_ApprenticeGxdTask',tbl2json(myTaskProBy))
                    end
                end
            end
        end
    end
end

-- 是否拥有无极金尊符（只认 9046，银尊/赤炼不算）
function getJinFu(actor)
    return hasbuff(actor, 9046)
end

-- 发物品：无金尊符则强制绑定（规则号与 5.28 一致）-- 已关闭金符绑定
function giveitemsys(actor, itemRef, num)
    if getJinFu(actor) then
    giveitem(actor, itemRef .. "#" .. num)
    else
        giveitem(actor, itemRef .. "#" .. num .. "#1891")
    end
end


------#####装备标记使用情况
------#####装备标记使用情况
------#####装备标记使用情况

-- 0  装备强化等级 
-- 1  装备赋予等阶
-- 2  装备镶嵌合成石数
-- 3  装备觉醒等阶
-- 4  装备强化等级（显示用 真实强化等级加额外附加等级属性）
------#####装备标记使用情况
------#####装备标记使用情况
------#####装备标记使用情况


------#####属性组使用情况
------#####属性组使用情况
------#####属性组使用情况
-- 999999 gm无敌属性组
-- 1001  显示道具属性

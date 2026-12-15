SL:Print("Hello World, This is GUIUtil!!!")
FGUI:Open("A_Right", "righttoppanl",nil,FGUI_LAYER.BG,{esc = false})

local attrConfigs = SL:GetValue("ATTR_CONFIGS") -- 属性配置(AttScore表)

local function  conditionFuc()
    local curtime = os.time()
end

SL:Schedule(conditionFuc, 3)  --开启一个3秒定时器

-------------------------------↓↓↓ 方法 ↓↓↓---------------------------------------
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

function GetNewTable(t)
    local values = {}
    for k, v in pairs(t) do
        if type(v) == "table" then
            table.insert(v, k)
        end
        table.insert(values, v)
    end
    return values
end

function ChangeKeyTable(t)  
    local values = {}
    for k, v in pairs(t) do
        values[t[k]["UserID"]] = v
    end
    return values
end

function IsPureNumber(str)
    -- 检查是否为空字符串
    if str == "" then
        return false
    end
    -- 匹配整个字符串：从开头到结尾必须全是数字
    if not str:match("^%d+$") then
        return false
    end
    -- 排除前导0（除非数字本身就是0）
    if #str > 1 and str:sub(1, 1) == "0" then
        return false
    end
    return true
end

--------new righttoppanl Msgid-----------------------
local fgtyldata = SL:RequireFile("game_config/cfgcsv/fgpanldata")---配置页面面板--港风

local function networkCBpanlnew(msgID, p1, p2, p3, str)
    local topshowData = SL:JsonDecode(str)
    if topshowData and topshowData.msgid == "RankRewardSnap" then
        SL:onLUAEvent("LUA_EVENT_RANK_REWARD_SNAP", topshowData)
        return
    end

    if topshowData and topshowData.msgid == "强化全服弹窗" then
        SL:onLUAEvent("LUA_EVENT_QH_SHOW", topshowData)
        return
    end
    if topshowData and topshowData.msgid == "掉落全服弹窗" then
        SL:onLUAEvent("LUA_EVENT_QH_SHOW", topshowData)
        return
    end
    
    if topshowData and topshowData.msgid == "狮子吼弹窗" then
        -- 1. 右侧弹窗（缺这行弹窗就不显示）
        SL:onLUAEvent("LUA_EVENT_QH_SHOW", topshowData)
        -- 2. 本服聊天明细 + 底栏
        if topshowData.userId and topshowData.roleName then
            local chatMsg = "[color=#ffff00]狮子吼：[/color][color=#ffff00]" .. (topshowData.shoutMsg or "") .. "[/color]"
            local chatData = {
                Type = 7,
                Msg = chatMsg,
                FColor = 255,
                BColor = 255,
                SendID = tostring(topshowData.userId),
                SendName = topshowData.roleName,
                UserID = tostring(topshowData.userId),
                UserName = topshowData.roleName,
                Job = topshowData.job or 0,
                Sex = topshowData.sex or 0,
                Level = topshowData.level or 1,
                MT = 0,
                AvatarID = topshowData.avatarId or 0,
                PhotoframeID = topshowData.photoframeId or 0,
                param = {},
            }
            local cache = SL:GetValue("CHAT_CACHE", chatData.Type)
            if type(cache) == "table" then
                table.insert(cache, chatData)
            end
            SL:onLUAEvent(LUA_EVENT_CHAT_ADD_MSG, chatData)
            SL:onLUAEvent(LUA_EVENT_CHATFRAME_CHANGE, chatData)
        end
        return
    end

    local cfg = fgtyldata[msgID] and fgtyldata[msgID][topshowData.msgid]
    if not cfg then
        return
    end
    local bag = cfg.bag
    local bagpanel = cfg.msgid

    FGUI:Open(bag, bagpanel, topshowData)
end
SL:RegisterNetMsg(21020, networkCBpanlnew)
----------------------↑↑↑ 方法 ↑↑↑--------------------

function AtteChangeStr(t)
    local tab = {}
    for i=1,#t do
        local name = attrConfigs[t[i][1]]['Name']
        local value = t[i][2] or 0
        if attrConfigs[t[i][1]]['Type'] == 1 then
            value = (value/100).."%"
        end
        table.insert(tab,{name = name,value = value})
    end
    return tab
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

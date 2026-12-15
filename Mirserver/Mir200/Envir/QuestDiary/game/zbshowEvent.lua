zbshowEvent = {}

require("Envir/QuestDiary/config/VarCfg.lua")   -- 加载变量配置

local Livestreamingaccount = {
    "tyys",
    "27827893",
    "1991508269"
}

-- 全局存储变量名（需在 VarCfg.lua 中定义 VarCfg.A_ZB_Reward_Claimed = "Axxx"）
local CLAIMED_VAR = VarCfg.A_ZB_Reward_Claimed or "A40"   -- 若未定义则用默认A34
local ZBMB_CHAT_CMD = "zbmb123"
local ZBMB_BTN_VAR = VarCfg.U_ZB_MB_BTN_SHOW or "U181"

local function logZbshowEvent(fmt, ...)
    print(string.format("[zbshowEvent] " .. fmt, ...))
end

local function getZbmbBtnShow(actor)
    return tonumber(gethumvar(actor, ZBMB_BTN_VAR)) or 0
end

local function setZbmbBtnShow(actor, show)
    sethumvar(actor, ZBMB_BTN_VAR, show)
end

-- 同步 btn_zbmb 显示状态到客户端 righttoppanl
local function syncZbmbBtnToClient(actor, show)
    Message.sendmsgEx(actor, "righttoppanl", "updateZbmbBtn", { show = show })
    logZbshowEvent("syncZbmbBtnToClient player=%s show=%d", username(actor) or "", show)
end

local itemdata = {
    [1] = {
        ["弓手"] = {itemid = 570491, itemname = "神谕弓(限时)", itemcont = 1, bind = 1895},
        ["枪客"] = {itemid = 530491, itemname = "月影枪(限时)", itemcont = 1, bind = 1895},
        ["刺客"] = {itemid = 513491, itemname = "碧水刃(限时)", itemcont = 1, bind = 1895},
        ["医生"] = {itemid = 591491, itemname = "雁离杖(限时)", itemcont = 1, bind = 1895},
        ["刀客"] = {itemid = 510491, itemname = "闪电刀(限时)", itemcont = 1, bind = 1895},
        ["剑客"] = {itemid = 550491, itemname = "血锋剑(限时)", itemcont = 1, bind = 1895},
    },
    [2] = {itemid = 124, itemname = "五色神丹", itemcont = 1, bind = 1891},
    [3] = {itemid = 126, itemname = "大培元丹", itemcont = 1, bind = 1891},
    [4] = {titleid = 420415, titlename = "泫勃扛鼎人"},
    [5] = {titleid = 420416, titlename = "纵横南明湖"},
    [6] = {titleid = 420417, titlename = "南林开山主"},
    [7] = {itemid = 4999, itemname = "无极金尊符(3天)", itemcont = 1, bind = 1895},
}

-- 判断是否为特权账号
function zbshowEvent.IsQs(actor)
    local usid = tostring(useraccount(actor)) or ""
    for _, account in ipairs(Livestreamingaccount) do
        if usid == account then
            return true
        end
    end
    return false
end

-- 获取职业对应的武器名（用于日志，实际奖励用itemid）
local function GetJobWeaponData(actor)
    local jobId = job(actor)
    local jobNames = {
        [1] = "弓手",
        [2] = "枪客",
        [3] = "刺客",
        [4] = "医生",
        [5] = "刀客",
        [6] = "剑客",
    }
    local jobName = jobNames[jobId] or "未知职业"
    return itemdata[1][jobName]   -- 返回该职业武器配置表
end

-- 获取职业对应的武器ID
local function GetJobWeaponID(actor)
    local weaponData = GetJobWeaponData(actor)
    if not weaponData then
        return 0
    end
    return weaponData.itemid
end

-- 读取全局已领取记录（JSON字符串）
local function getClaimedMap()
    local jsonStr = gethumvar(0, CLAIMED_VAR) or "{}"   -- 系统变量填0
    local ok, tbl = pcall(json2tbl, jsonStr)
    if ok and type(tbl) == "table" then
        return tbl
    end
    return {}
end

-- 保存全局已领取记录
local function saveClaimedMap(map)
    local jsonStr = tbl2json(map)
    sethumvar(0, CLAIMED_VAR, jsonStr)
end

-- 检查指定账号的指定奖励是否已领取
local function isClaimed(accountId, btnid)
    local map = getClaimedMap()
    local list = map[accountId]
    if type(list) == "table" then
        for _, v in ipairs(list) do
            if v == btnid then
                return true
            end
        end
    end
    return false
end

-- 标记指定账号的指定奖励已领取
local function markClaimed(accountId, btnid)
    local map = getClaimedMap()
    if not map[accountId] then
        map[accountId] = {}
    end
    table.insert(map[accountId], btnid)
    saveClaimedMap(map)
end

--添加指定称号
local function Addtitles(actor,btnid, targetId,Entertext)
    
    -- 检查特权
    if not zbshowEvent.IsQs(targetId) then
        
        if checktitle(targetId, itemdata[4].titleid) or checktitle(targetId, itemdata[5].titleid) 
        or checktitle(targetId, itemdata[6].titleid) then
            sendmsg(actor, 9, "玩家【"..Entertext.."】,已经获得其中一个称号！")
            return
        end
        
        if btnid >= 4 then
            if not checktitle(targetId, itemdata[btnid].titleid) then
                confertitle(targetId, itemdata[btnid].titleid)   -- 增加称号
                sendmsg(actor, 9, "玩家【"..Entertext.."】,获得称号【"..itemdata[btnid].titlename.."】！")
            else
                sendmsg(actor, 9, "玩家【"..Entertext.."】,已经获得称号【"..itemdata[btnid].titlename.."】！")
            end
        end
        
    else
        if btnid >= 4 then
            if not checktitle(targetId, itemdata[btnid].titleid) then
                confertitle(targetId, itemdata[btnid].titleid)   -- 增加称号
                sendmsg(actor, 9, "玩家【"..Entertext.."】,获得称号【"..itemdata[btnid].titlename.."】！")
            else
                sendmsg(actor, 9, "玩家【"..Entertext.."】,已经获得称号【"..itemdata[btnid].titlename.."】！")
            end
        end
    end
    
end

-- 构造邮件附件字符串（用物品ID）
-- local function makeRewardStr(btnid, actor)
--     if btnid == 1 then
--         local weaponData = GetJobWeaponData(actor)
--         if not weaponData then
--             return nil
--         end
--         return weaponData.itemid .. "#" .. weaponData.itemcont .. "#" .. weaponData.bind
--     end
--     local data = itemdata[btnid]
--     if not data or not data.itemid then
--         return nil
--     end
--     return data.itemid .. "#" .. data.itemcont .. "#" .. data.bind
-- end

-- 构造邮件附件字符串（用物品ID）
-- 按钮7：金符 + 五色神丹 + 大培元丹（多道具用&连接）
local function makeRewardStr(btnid, actor)
    if btnid == 1 then
        local weaponData = GetJobWeaponData(actor)
        if not weaponData then
            return nil
        end
        return weaponData.itemid .. "#" .. weaponData.itemcont .. "#" .. weaponData.bind
    end
    if btnid == 7 then
        local d7 = itemdata[7]
        local d2 = itemdata[2]
        local d3 = itemdata[3]
        if not d7 or not d7.itemid or not d2 or not d2.itemid or not d3 or not d3.itemid then
            return nil
        end
        return d7.itemid .. "#" .. d7.itemcont .. "#" .. d7.bind
        .. "&" .. d2.itemid .. "#" .. d2.itemcont .. "#" .. d2.bind
        .. "&" .. d3.itemid .. "#" .. d3.itemcont .. "#" .. d3.bind
    end
    local data = itemdata[btnid]
    if not data or not data.itemid then
        return nil
    end
    return data.itemid .. "#" .. data.itemcont .. "#" .. data.bind
end


-- 按钮7：赠送无极金符(3天)，被赠送账号仅可领取一次
local function grantBtn7Reward(actor, Entertext)
    Entertext = tostring(Entertext or "")
    
    -- 道具奖励：空名字发给自己；有名字发给目标（并记领取）
    if Entertext == "" then
        local rewardStr = makeRewardStr(7, targetId)
        if not rewardStr then
            sendmsg(actor, 9, "奖励配置错误。")
            return
        end
        
        sendmail(actor, 174, "客服奖励", "你好，欢迎来到秋雨江湖", rewardStr, 36000)
        sendmsg(actor, 9, "主播,奖励已发送至【"..username(actor).."】的邮箱！")
    else
        
        if Entertext == "" then
            sendmsg(actor, 9, "请输入要赠送的玩家名称！")
            return
        end
        local targetId = uniqueid(Entertext)
        if targetId == 0 then
            sendmsg(actor, 9, "玩家不存在。")
            return
        end
        if not checkstate(targetId, 2) then
            sendmsg(actor, 9, "玩家不在线。")
            return
        end
        local targetAccountId = tostring(useraccount(targetId))
        if isClaimed(targetAccountId, 7) then
            sendmsg(actor, 9, "该玩家【" .. Entertext .. "】的账号已经领取奖励了！")
            logZbshowEvent("grantBtn7 denied account=%s target=%s giver=%s", targetAccountId, Entertext, username(actor) or "")
            return
        end
        local rewardStr = makeRewardStr(7, targetId)
        if not rewardStr then
            sendmsg(actor, 9, "奖励配置错误。")
            return
        end
        
        sendmail(targetId, 174, "客服奖励", "你好，欢迎来到秋雨江湖", rewardStr, 36000)
        markClaimed(targetAccountId, 7)
        sendmsg(actor, 9, "直播奖励已发送至玩家【" .. Entertext .. "】的邮箱！")
        logZbshowEvent("grantBtn7 success giver=%s target=%s account=%s reward=%s",
        username(actor) or "", Entertext, targetAccountId, rewardStr)
        
    end
end

-- 按钮事件处理
function zbshowEvent.btnes(actor, btnid, Entertext)
    local btnid = tonumber(btnid) or 0
    local Entertext = tostring(Entertext or "")
    
    -- 检查特权
    if not zbshowEvent.IsQs(actor) then
        sendmsg(actor, 9, "您没有领取权限。")
        return
    end

    if btnid == 10 then
        if Entertext == "" then
            sendmsg(actor, 9, "请输入要赠送的玩家名称！")
            return
        end
        local targetId = uniqueid(Entertext)
        if targetId == 0 then
            sendmsg(actor, 9, "玩家不存在。")
            return
        end
        if not checkstate(targetId, 2) then
            sendmsg(actor, 9, "玩家不在线。")
            return
        end

        sendmsg(actor, 9 ,"发送无极金符(3天)给玩家："..username(targetId))
        sendmail(targetId, 181, "客服奖励", "你好，欢迎来到秋雨江湖", "4999#1#1895", 36000)
        return
    end
    
    if btnid == 7 then
        grantBtn7Reward(actor, Entertext)
        return
    end
    
    -- 称号 4-6：只发称号，不走邮件
    -- if btnid >= 4 and btnid <= 6 then
    --     if Entertext == "" then
    --         Addtitles(actor, btnid, actor, username(actor))
    --     else
    --         local targetId = uniqueid(Entertext)
    --         if targetId == 0 then
    --             sendmsg(actor, 9, "玩家不存在。")
    --             return
    --         end
    --         if not checkstate(targetId, 2) then
    --             sendmsg(actor, 9, "玩家不在线。")
    --             return
    --         end
    --         Addtitles(actor, btnid, targetId, Entertext)
    --     end
    --     return
    -- end
    
    -- 道具奖励：空名字发给自己；有名字发给目标（并记领取）
    if Entertext == "" then
        local rewardStr = makeRewardStr(btnid, actor)
        if not rewardStr then
            sendmsg(actor, 9, "奖励配置错误。")
            return
        end
        
        sendmail(actor, 174, "客服奖励", "你好，欢迎来到秋雨江湖", rewardStr, 36000)
        sendmsg(actor, 9, "奖励已发送至【"..username(actor).."】的邮箱！")
    else
        local targetId = uniqueid(Entertext)
        if targetId == 0 then
            sendmsg(actor, 9, "玩家不存在。")
            return
        end
        if not checkstate(targetId, 2) then
            sendmsg(actor, 9, "玩家不在线。")
            return
        end
        
        local targetAccountId = tostring(useraccount(targetId))
        if isClaimed(targetAccountId, btnid) then
            sendmsg(actor, 9, "该玩家【"..Entertext.."】的账号,已经领取过该奖励了！")
            return
        end
        local rewardStr = makeRewardStr(btnid, targetId)
        if not rewardStr then
            sendmsg(actor, 9, "奖励配置错误。")
            return
        end
        
        if not zbshowEvent.mailcgfis(targetId, btnid, Entertext) then
            sendmsg(actor, 9, "该玩家已经在其它渠道领取过奖励了！")
            return
        end
        
        sendmail(targetId, 174, "客服奖励", "你好，欢迎来到秋雨江湖", rewardStr, 36000)
        sendmsg(actor, 9, "奖励已发送至玩家【" .. Entertext .. "】的邮箱！")
        markClaimed(targetAccountId, btnid)
    end
end

function zbshowEvent.mailcgfis(targetId, btnid, Entertext)
    -- btnid==3：武勋>=50000 或背包/仓库有武勋丹，返回 false（外层会提示拦截）
    if btnid ~= 3 then
        return true
    end
    local goldAmount = tonumber(money(targetId, 8)) or 0
    local itemcont = tonumber(bagitemcount(targetId, "武勋丹")) or 0
    local hasStorage = zbshowEvent.mailcgfis2(targetId, btnid, Entertext)
    print("当前武勋数量: " .. tostring(goldAmount), "背包武勋丹: " .. tostring(itemcont), "仓库有武勋丹: " .. tostring(hasStorage))
    if goldAmount >= 50000 or itemcont >= 1 or hasStorage then
        return false
    end
    return true
end

function zbshowEvent.mailcgfis2(targetId, btnid, Entertext)
    -- 仓库有武勋丹返回 true，没有返回 false
    local storageItems = getstorageitem(targetId)
    if storageItems and type(storageItems) == "table" then
        for _, itemMakeIndex in ipairs(storageItems) do
            linkstorageitem(targetId, itemMakeIndex) --关联物品
            local itemName = tostring(linkitem(targetId, "NAME") or "")
            if itemName == "武勋丹" then
                return true
            end
        end
    end
    return false
end

-- 聊天 zbmb123：切换右上角 btn_zbmb 显示/隐藏（状态永久保存）
function zbshowEvent.toggleZbmbBtn(actor)
    if not zbshowEvent.IsQs(actor) then
        sendmsg(actor, 9, "您没有权限。")
        logZbshowEvent("toggleZbmbBtn denied player=%s", username(actor) or "")
        return
    end
    local newShow = getZbmbBtnShow(actor) == 1 and 0 or 1
    setZbmbBtnShow(actor, newShow)
    syncZbmbBtnToClient(actor, newShow)
    if newShow == 1 then
        sendmsg(actor, 9, "直播面板按钮已显示")
    else
        sendmsg(actor, 9, "直播面板按钮已隐藏")
    end
    logZbshowEvent("toggleZbmbBtn player=%s show=%d var=%s", username(actor) or "", newShow, ZBMB_BTN_VAR)
end

-- 登录后恢复 btn_zbmb 显示状态
function zbshowEvent.onLoginSyncZbmbBtn(actor)
    if not zbshowEvent.IsQs(actor) then
        return
    end
    local show = getZbmbBtnShow(actor)
    syncZbmbBtnToClient(actor, show)
    logZbshowEvent("onLoginSyncZbmbBtn player=%s show=%d", username(actor) or "", show)
end

-- 客户端点击 btn_zbmb 打开直播面板
function zbshowEvent.openPanel(actor, data)
    if not zbshowEvent.IsQs(actor) then
        sendmsg(actor, 9, "您没有领取权限。")
        return
    end
    if getZbmbBtnShow(actor) ~= 1 then
        sendmsg(actor, 9, "直播面板按钮未开启。")
        logZbshowEvent("openPanel blocked player=%s btn hidden", username(actor) or "")
        return
    end
    logZbshowEvent("openPanel player=%s", username(actor) or "")
    zbshowEvent.sendzbData(actor)
end

-- 聊天触发面板
function zbshowEvent.chat(actor, sMsg, chat, target)
    if sMsg == ZBMB_CHAT_CMD then
        zbshowEvent.toggleZbmbBtn(actor)
        return false
    end
    return false
end

-- 向客户端下发直播面板数据（用于UI刷新）
function zbshowEvent.sendzbData(actor)
    local sMsgData = {
        msgid = "直播面板", --请求头
        itemdata = itemdata,
        WeaponID = GetJobWeaponID(actor)
    }
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(sMsgData))
end

GameEvent.add(EventCfg.onLoginEnd, function(actor)
    zbshowEvent.onLoginSyncZbmbBtn(actor)
end, zbshowEvent)

-- 聊天 zbmb123：切换右上角直播按钮显示/隐藏
GameEvent.add(EventCfg.onTriggerChat, function(actor, sMsg, chat, target)
    return zbshowEvent.chat(actor, sMsg, chat, target)
end, zbshowEvent)

Message.RegisterNetMsg(ssrNetMsgCfg.zbshowEvent, zbshowEvent)

return zbshowEvent

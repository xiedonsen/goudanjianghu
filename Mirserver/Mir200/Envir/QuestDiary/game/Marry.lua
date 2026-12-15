-- 为情投意合的异性玩家提供结为夫妻的机会。通过这一系统，玩家们不仅能够探索到更多的游戏玩法，还能在江湖之中增添几分生活的乐趣。
-- 1.结缘 玩家到达80级可以与亲密度5级的好友结缘，异性之间缔结姻缘，同性之间义结金兰。
-- 2.签订契约 结缘申请通过后，需要和心仪的玩家组队前往月老处签订契约。
-- 3.举行典礼（功能暂缓制作）
-- 4.侠侣养成系统（功能暂缓制作）
-- 5.解除侠侣
-- 功能点说明：
-- 1 结缘开启条件：玩家达到80级可以与亲密度5级的好友结缘。
-- 2 向满足要求的好友申请结缘后，对方同意，立即结缘。
-- 3 结缘申请通过后，需要玩家组队前往月老处签订契约，签订契约需要购买缘戒和选择礼服，签订契约后成立即成为侠侣，异性之间缔结姻缘，同性之间义结金兰。
-- 4 成为侠侣即可开放侠侣系统，侠侣之间可以通过培养情缘等级来获得提升，提升材料通过侠侣任务获得。
-- 5 情缘等级、侠侣任务均为独立归属，侠客需独立养成。
-- 6 通过提升情缘等级，可获得属性、专属技能。
-- 6.1 侠侣传送技能：能将自己传送到对方所在的常规野外地图。
-- 6.2 随着情缘等级的提升，侠侣传送技能的冷却时间会阶段性减少。
-- 6.3 侠侣专属增益：与侠侣组队且在同一地区时，获得一定比例经验加成。
-- 6.4 随着情缘等级的提升，侠侣专属增益的加成效果会阶段性提升。
-- 7 侠客申请解缘需要等待24小时，等待期间对方也申请解缘，则解缘立即生效。解除侠侣关系有三天冷却期才能再次结成侠侣。单方面提出解除侠侣关系，如果对方一直未反对或同意，则需要等待7日自动解除。
-- 8 解缘后，侠客通过情缘等级获得的属性、增益、技能都会失效，只有重新结缘才会恢复生效。

Marry = {}

-- VarCfg = VarCfg or {}
-- -- 侠侣关系数据
-- VarCfg.A_MarryRelation = "A_MarryRelation"       -- 全局侠侣关系映射
-- VarCfg.U_MarryPartner = "U_MarryPartner"         -- 玩家侠侣ID
-- VarCfg.U_MarryType = "U_MarryType"               -- 侠侣类型(1:姻缘 2:金兰 3:结义)  0 未签契约
-- VarCfg.U_MarryLevel = "U_MarryLevel"             -- 情缘等级
-- VarCfg.U_DivorceApplyObj = "U_DivorceApplyObj"                 -- 结缘申请人 1申请人
-- VarCfg.U_MarryApplyTime = "U_MarryApplyTime"     -- 结缘申请时间
-- VarCfg.U_DivorceApplyTime = "U_DivorceApplyTime" -- 解缘申请时间
-- VarCfg.U_DivorceCD = "U_DivorceCD"               -- 解缘冷却时间
-- VarCfg.U_MarrySkillCD = "U_MarrySkillCD"         -- 侠侣传送技能CD

-- 侠侣亲密度
-- VarCfg.A_MarryIntimacy = "A_MarryIntimacy"  -- 全局侠侣亲密度映射
-- VarCfg.U_MarryIntimacyLevel = "U_MarryIntimacyLevel" -- 侠侣亲密度等级
-- VarCfg.U_MarryIntimacyExp = "U_MarryIntimacyExp"     -- 侠侣亲密度经验

-- VarCfg.T_MarryApplyList                      = "T14"  -- 当前被申请结缘列表
-- VarCfg.T_MarryIntimacyList                   = "T15"  -- 玩家亲密度列表 {等级，当前亲密度}
-- VarCfg.T_MarryApplyInfo                      = "T16"  -- 玩家已申请好友信息
-- VarCfg.T_MarryAllInfo                        = "T20"  -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}

-- xialv bonus: 仅对单个玩家生效，不会因队伍或情侣人数叠加
local COUPLE_TEAM_EXP_EXTRA_PCT = 10
-- 爆率走buff表
-- local COUPLE_TEAM_DROP_EXTRA = 10
local COUPLE_BUFF_ID = 150027
-- true = 需要伴侣在线；false = 结婚后始终生效
local COUPLE_REQUIRE_PARTNER_ONLINE = true

function Marry.isCoupleTeamBonus(actor)
	if not actor then
		return false
	end
	local marryType = tonumber(gethumvar(actor, VarCfg.U_MarryType)) or 0
	if marryType <= 0 then
		return false
	end
	local partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
	if partnerId <= 0 then
		return false
	end
	if COUPLE_REQUIRE_PARTNER_ONLINE then
		if not checkstate(partnerId, 2) then
			return false
		end
	end
	return true
end

function Marry.applyCoupleExpBonus(actor, exp)
	exp = tonumber(exp) or 0
	if exp <= 0 then
		return 0
	end
	if Marry.isCoupleTeamBonus(actor) then
		return math.floor(exp * (100 + COUPLE_TEAM_EXP_EXTRA_PCT) / 100 + 0.5)
	end
	return exp
end

function Marry.getCoupleDropExtra(actor)
	if Marry.isCoupleTeamBonus(actor) then
		return COUPLE_TEAM_DROP_EXTRA
	end
	return 0
end

local function clearCoupleBuff(actor)
	if not actor then
		return
	end
	if hasbuff(actor, COUPLE_BUFF_ID) then
		delbuff(actor, COUPLE_BUFF_ID)
	end
end

local function refreshCoupleBuff(actor)
	if not actor then
		return
	end
	if Marry.isCoupleTeamBonus(actor) then
		if not hasbuff(actor, COUPLE_BUFF_ID) then
			addbuff(actor, COUPLE_BUFF_ID, 86400, 1)
		end
	else
		clearCoupleBuff(actor)
	end
end

function Marry.refreshCoupleBuff(actor)
	refreshCoupleBuff(actor)
end

local function refreshCoupleDropPair(actor, partnerId)
	refreshCoupleBuff(actor)
	if TeamGroupRule and TeamGroupRule.refreshDropRate then
		TeamGroupRule.refreshDropRate(actor)
	end
	partnerId = tonumber(partnerId) or 0
	if partnerId > 0 and checkstate(partnerId, 2) then
		refreshCoupleBuff(partnerId)
		if TeamGroupRule and TeamGroupRule.refreshDropRate then
			TeamGroupRule.refreshDropRate(partnerId)
		end
	end
end
local COUPLE_REFRESH_TIMER = 53

local function scheduleCoupleRefresh(actor, partnerId)
	actor = tonumber(actor) or 0
	partnerId = tonumber(partnerId) or 0
	if actor <= 0 then
		return
	end
	addtimerex(actor, COUPLE_REFRESH_TIMER, 2000, 1, "@ontimer53", "" .. partnerId)
end

function g_ontimer53(actor, obj, id, param)
	local partnerId = tonumber(param) or 0
	if partnerId <= 0 then
		partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
	end
	refreshCoupleDropPair(actor, partnerId)
end
-- 侠侣系统统一常量表
local MarryConstants = {
    -- 基础常量
    DIVORCE_WAIT_TIME = 86400,        -- 24小时等待时间（秒）
    DIVORCE_CD_TIME = 86400,          -- 1天结婚冷却（秒）
    AUTO_DIVORCE_TIME = 604800,       -- 7天自动解除时间（秒）
    
    -- 等级和经验相关
    MIN_MARRY_LEVEL = 10,             -- 结缘最低等级要求
    MIN_INTIMACY_LEVEL = 4,           -- 结缘最低亲密度等级要求
    INITIAL_MARRY_LEVEL = 0,          -- 初始情缘等级
    INITIAL_INTIMACY_LEVEL = 0,       -- 初始亲密度等级
    INITIAL_EXP = 0,                  -- 初始经验值
    
    -- 侠侣类型
    MARRY_TYPE = {
        MARRIAGE = 1,                 -- 姻缘类型
        BROTHERHOOD = 2,              -- 金兰类型
        JIEYIHOOD = 3,                -- 结义类型
    },
    
    -- 技能相关
    DEFAULT_SKILL_CD = 300,           -- 默认技能冷却时间（秒）
    
    -- 经验获取
    INTIMACY_EXP = {
        KILL_MON = 1,                 -- 击杀怪物获得的亲密度经验
    },
    
    -- 无法传送的地图ID列表
    INVALID_TELEPORT_MAPS = {},
}

-- 侠侣等级配置表
local MarryLevelCfg = {
    [1] = { lv = 1, needexp = 100, attr_bonus = {hp = 500, attack = 50}, skill_cd = 300, exp_bonus = 5 },
    [2] = { lv = 2, needexp = 200, attr_bonus = {hp = 1000, attack = 100}, skill_cd = 240, exp_bonus = 8 },
}

-- 侠侣亲密度等级配置表（独立于好友亲密度系统）
local MarryIntimacyLevelCfg = {
    [1] = { lv = 1, needexp = 50, bonus_rate = 1.0 },
    [2] = { lv = 2, needexp = 100, bonus_rate = 1.1 },
}

-- 侠侣道具配置表
local MarryItemCfg = {
    ring_items = {1001, 1002, 1003}, -- 缘戒道具ID
    dress_items = {2001, 2002, 2003}, -- 礼服道具ID
    exp_items = {
        [3001] = 10,  -- 情缘培养道具ID及对应经验值
        [3002] = 50,
        [3003] = 200,
    },
    intimacy_items = {
        [4001] = 5,   -- 侠侣亲密度道具ID及对应经验值
        [4002] = 25,
        [4003] = 100,
    }
}
local Marry_item_data       =  require("Envir/QuestDiary/game_config/cfgcsv/Marry_item_data.lua")       -- 亲密度道具
local Marry_qmd_data        =  require("Envir/QuestDiary/game_config/cfgcsv/Marry_qmd_data.lua")        -- 好友亲密度等级数据
local Marry_xy_data         =  require("Envir/QuestDiary/game_config/cfgcsv/Marry_xy_data.lua")         -- 侠缘值等级数据
local Marry_yuanjie         =  require("Envir/QuestDiary/game_config/cfgcsv/Marry_yuanjie.lua")         -- 侠侣源戒道具
-- 工具函数：索引转换
local function ChangeTableIndexInt(tbl)
    local newTbl = {}
    for k, v in pairs(tbl) do
        local newKey = (type(k) == "string" and tonumber(k)) or k
        newTbl[newKey or k] = type(v) == "table" and ChangeTableIndexInt(v) or v
    end
    return newTbl
end

local function ChangeTableIndexStr(tbl)
    local newTbl = {}
    for k, v in pairs(tbl) do
        local newKey = type(k) == "number" and tostring(k) or k
        newTbl[newKey] = type(v) == "table" and ChangeTableIndexStr(v) or v
    end
    return newTbl
end

local function GetMarryApplyList(actor)                    -- 当前被申请  结缘列表  好友ID = { 申请时间,好友亲密度等级,申请人名字}
    local MarryApplyList = gethumvar(actor, VarCfg.T_MarryApplyList) or "" 
    if MarryApplyList ~= "" then
        MarryApplyList = json2tbl(MarryApplyList)
    else
        MarryApplyList = {} 
    end
    return MarryApplyList
end
local function GetIntimacyList(actor)                      -- 玩家好友亲密度列表
    local actorIntimacyList = gethumvar(actor,VarCfg.T_MarryIntimacyList) or ""
    if actorIntimacyList ~= "" then
        actorIntimacyList = json2tbl(actorIntimacyList)
    else
        actorIntimacyList = {} 
    end 
    return actorIntimacyList
end
local function GetMarryApplyInfo(actor)                    -- 当前已申请玩家列表
    local MarryApplyInfo = gethumvar(actor, VarCfg.T_MarryApplyInfo) or "" 
    if MarryApplyInfo ~= "" then
        MarryApplyInfo = json2tbl(MarryApplyInfo)
    else
        MarryApplyInfo = {} 
    end
    return MarryApplyInfo
end
local function GetMarryAllInfo(actor)                    -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
    local MarryAllInfo = gethumvar(actor, VarCfg.T_MarryAllInfo) or "" 
    if MarryAllInfo ~= "" then
        MarryAllInfo = json2tbl(MarryAllInfo)
    else
        MarryAllInfo = {0,"",0,0,1,1} 
    end
    return MarryAllInfo
end

-- 增加侠侣亲密度经验
function Marry.AddMarryIntimacyExp(actor, exp)
    local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
    if partnerId <= 0 then
        return
    end
    
    local currentExp = gethumvar(actor, VarCfg.U_MarryIntimacyExp)
    local currentLevel = gethumvar(actor, VarCfg.U_MarryIntimacyLevel)
    if currentLevel <= 0 then
        currentLevel = 1
        sethumvar(actor, VarCfg.U_MarryIntimacyLevel, 1)
    end
    
    local newExp = currentExp + exp
    local levelCfg = MarryIntimacyLevelCfg[currentLevel + 1]
    
    if levelCfg and newExp >= levelCfg.needexp then
        -- 升级
        sethumvar(actor, VarCfg.U_MarryIntimacyLevel, currentLevel + 1)
        sethumvar(actor, VarCfg.U_MarryIntimacyExp, newExp - levelCfg.needexp)
        
        sendmsg(actor, 9, "侠侣亲密度等级提升至" .. (currentLevel + 1) .. "级")
        
        -- 通知侠侣
        if isplayer(partnerId) then
            sendmsg(partnerId, 9, "与" .. targetinfo(actor, "NAME") .. "的侠侣亲密度等级提升至" .. (currentLevel + 1) .. "级")
        end
    else
        sethumvar(actor, VarCfg.U_MarryIntimacyExp, newExp)
    end
end


-- 增加好友亲密度经验
function Marry.AddFriendIntimacyExp(actor, data)  -- itemID为增加好友亲密度经验道具
    local targetId = data[1]
    local itemIndex = data[2]
    local itemNum = data[3]
    local type = data[4]    -- 1 更新侠侣界面 2 更新好友界面
    
    if not Marry_item_data[itemIndex] then
        return
    end
    if not Marry_item_data[itemIndex]['friendexp'] then
        sendmsg(actor, 9, "无效的好友亲密度道具")
        return
    end
    local itemID = Marry_item_data[itemIndex]['itemid']
    local actorIntimacyList = GetIntimacyList(actor)
    if not actorIntimacyList[""..targetId] then
        actorIntimacyList[""..targetId] = {0,0} -- {等级，经验}
    end
    local curLv = actorIntimacyList[""..targetId][1] or 0
    local curExp = actorIntimacyList[""..targetId][2] or 0
    if curLv >= #Marry_qmd_data then
        sendmsg(actor, 9, "当前好友亲密度已满级")
        return
    end
    if itemNum <= 0 then
		sendmsg(actor, 9, "请输入大于0的数")
		return
	end
    local count = getItemNum(actor,itemID)
	if count < itemNum then
		sendmsg(actor, 9, "材料数量不足！")
		return
	end
    delItemNum(actor,itemID,itemNum)
    local addexp = Marry_item_data[itemIndex]['friendexp']*itemNum
    curExp = curExp + addexp
    local NewLv,NewExp = 10,0,0      -- 使用道具后等级  使用道具后经验
    for i=curLv+1,#Marry_qmd_data do
        local needexp = Marry_qmd_data[i]['needexp']
        if curExp < needexp then
            NewLv = i-1
            NewExp = curExp
            break
        else
            curExp = curExp-needexp
        end
    end
    actorIntimacyList[""..targetId] = {NewLv,curExp}
    sethumvar(actor,VarCfg.T_MarryIntimacyList,tbl2json(actorIntimacyList))         -- 更新好友亲密度列表
    if type == 1 then
        -- 更新好友亲密度列表
        Message.sendmsgEx(actor, "xialvMain", "UpdateFriendList", {
            MarryIntimacyList = actorIntimacyList
        })
        if not checkstate(targetId,2) then 
	    	-- sendmsg(actor, 9, "好友不在线")
	    	-- return
        else
            local targetIdIntimacyList = GetIntimacyList(targetId)
            if not targetIdIntimacyList[""..actor] then
                targetIdIntimacyList[""..actor] = {0,0} -- {等级，经验}
            end
            targetIdIntimacyList[""..actor] = {NewLv,curExp}
            sethumvar(targetId,VarCfg.T_MarryIntimacyList,tbl2json(targetIdIntimacyList))   -- 更新好友亲密度列表
            Message.sendmsgEx(targetId, "xialvMain", "UpdateFriendList", {
                MarryIntimacyList = targetIdIntimacyList
            })
        end
    
    elseif type == 2 then 
        -- 更新好友亲密度列表
        Message.sendmsgEx(actor, "FriendPanel", "UpdateFriendList", {
            MarryIntimacyList = actorIntimacyList
        })
        if checkstate(targetId,2) then 
            local targetIdIntimacyList = GetIntimacyList(targetId)
            if not targetIdIntimacyList[""..actor] then
                targetIdIntimacyList[""..actor] = {0,0} -- {等级，经验}
            end
            targetIdIntimacyList[""..actor] = {NewLv,curExp}
            sethumvar(targetId,VarCfg.T_MarryIntimacyList,tbl2json(targetIdIntimacyList))   -- 更新好友亲密度列表
            Message.sendmsgEx(targetId, "FriendPanel", "UpdateFriendList", {
                MarryIntimacyList = targetIdIntimacyList
            })
        end
    
    end
    

end
-- 情侣单戒结婚
local RING_MARRY_ITEM_ID = 234
local RING_MARRY_PENDING_TIME = 120
local RingMarryPending = {}

local function FindOnlinePlayerByName(roleName)
    if not roleName or roleName == "" then
        return nil
    end
    local list = getplaylist() or {}
    for _, pid in pairs(list) do
        if username(pid) == roleName then
            return pid
        end
    end
    return nil
end

local function GetMarryTypeByGender(actor, targetId)
    local actorsex = gender(actor)
    local targetsex = gender(targetId)
    if actorsex ~= targetsex then
        return MarryConstants.MARRY_TYPE.MARRIAGE
    elseif actorsex == 0 then
        return MarryConstants.MARRY_TYPE.JIEYIHOOD
    else
        return MarryConstants.MARRY_TYPE.BROTHERHOOD
    end
end
-- 解缘后再结婚的冷却提示（含剩余时间）
local function BuildMarryCdTip(whoText, actor, currentTime)
    currentTime = tonumber(currentTime) or os.time()
    local cdStart = tonumber(gethumvar(actor, VarCfg.U_DivorceCD)) or 0
    local remain = MarryConstants.DIVORCE_CD_TIME - (currentTime - cdStart)
    if remain < 0 then
        remain = 0
    end
    local hours = math.floor(remain / 3600)
    local mins = math.floor((remain % 3600) / 60)
    if hours <= 0 and mins <= 0 then
        mins = 1
    end
    return whoText .. "处于结婚冷却中（解缘后需等待1天方可再婚），还需"
        .. hours .. "小时" .. mins .. "分钟"
end

local function CheckRingMarryEligibility(actor, currentTime, isSelf)
    local who = isSelf and "您" or "对方"
    if level(actor) < MarryConstants.MIN_MARRY_LEVEL then
        return false, who .. "等级不足" .. MarryConstants.MIN_MARRY_LEVEL .. "级，无法结婚"
    end
    if gethumvar(actor, VarCfg.U_MarryPartner) > 0 or gethumvar(actor, VarCfg.U_MarryType) > 0 then
        return false, who .. "已有侠侣关系"
    end
    if currentTime - (gethumvar(actor, VarCfg.U_DivorceCD) or 0) < MarryConstants.DIVORCE_CD_TIME then
        return false, BuildMarryCdTip(who .. "", actor, currentTime)
    end
    if bagitemcount(actor, RING_MARRY_ITEM_ID) < 1 then
        return false, who .. "背包中没有情侣单戒"
    end
    return true
end

local function TakeCoupleRing(actor)
    local name, _ = Player.checkItemNumByTable(actor, {{RING_MARRY_ITEM_ID, 1}})
    if name then
        return false, name .. "不足"
    end
    Player.takeItemByTable(actor, {{RING_MARRY_ITEM_ID, 1}})
    return true
end

function Marry.FinishRingMarry(actor, targetId, marryType)
    local currentTime = os.time()
    sethumvar(actor, VarCfg.U_MarryPartner, targetId)
    sethumvar(actor, VarCfg.U_MarryType, marryType)
    sethumvar(actor, VarCfg.T_MarryAllInfo, tbl2json({
        currentTime, targetinfo(targetId, "NAME"), 0, 0, job(targetId), gender(targetId)
    }))
    sethumvar(targetId, VarCfg.U_MarryPartner, actor)
    sethumvar(targetId, VarCfg.U_MarryType, marryType)
    sethumvar(targetId, VarCfg.T_MarryAllInfo, tbl2json({
        currentTime, targetinfo(actor, "NAME"), 0, 0, job(actor), gender(actor)
    }))
    refreshCoupleDropPair(actor, targetId)
    Message.sendmsgEx(actor, "xialvMain", "UpdateJieYuanInfo", {
        MarryPartner = targetId,
        MarryApplyList = {}
    })
    Message.sendmsgEx(targetId, "xialvMain", "UpdateJieYuanInfo", {
        MarryPartner = actor
    })
    sendmsg(actor, 9, "恭喜您与" .. targetinfo(targetId, "NAME") .. "结为侠侣！")
    sendmsg(targetId, 9, "恭喜您与" .. targetinfo(actor, "NAME") .. "结为侠侣！")
    return true
end

function Marry.RingMarry(actor, data)
    local itemid, itemobj, partnerName = data[1], data[2], data[3]
    partnerName = partnerName and string.gsub(partnerName, "^%s*(.-)%s*$", "%1") or ""
    if partnerName == "" then
        sendmsg(actor, 9, "请输入对方角色名")
        return
    end
    if partnerName == username(actor) then
        sendmsg(actor, 9, "不能与自己结婚")
        return
    end
    local currentTime = os.time()
    local ok, msg = CheckRingMarryEligibility(actor, currentTime, true)
    if not ok then
        sendmsg(actor, 9, msg)
        return
    end
    local targetId = FindOnlinePlayerByName(partnerName)
    if not targetId then
        sendmsg(actor, 9, "对方不在线或角色名不存在")
        return
    end
    if not checkstate(targetId, 2) then
        sendmsg(actor, 9, "对方不在线")
        return
    end
    ok, msg = CheckRingMarryEligibility(targetId, currentTime, false)
    if not ok then
        sendmsg(actor, 9, msg)
        return
    end
    local pendingKey = "" .. targetId
    local oldPending = RingMarryPending[pendingKey]
    if oldPending and currentTime - oldPending.time <= RING_MARRY_PENDING_TIME then
        sendmsg(actor, 9, "对方已有待处理的求婚，请稍后再试")
        return
    end
    for k, v in pairs(RingMarryPending) do
        if v.fromId == actor and currentTime - v.time <= RING_MARRY_PENDING_TIME then
            sendmsg(actor, 9, "您已有待处理的求婚，请等待对方回应")
            return
        end
    end
    RingMarryPending[pendingKey] = {fromId = actor, time = currentTime}
    Message.sendmsgEx(targetId, "xialvMain", "ReceiveRingMarryApply", {
        ApplicantId = actor,
        ApplicantName = targetinfo(actor, "NAME"),
    })
    sendmsg(actor, 9, "求婚已发送，等待对方确认（双方需各有情侣单戒）")
end

function Marry.ReplyRingMarry(actor, data)
    local applicantId = tonumber(data[1])
    local agree = tonumber(data[2])
    local pendingKey = "" .. actor
    local pending = RingMarryPending[pendingKey]
    if not pending or pending.fromId ~= applicantId then
        sendmsg(actor, 9, "求婚请求已失效")
        return
    end
    RingMarryPending[pendingKey] = nil
    if agree ~= 1 then
        sendmsg(actor, 9, "您已拒绝对方的求婚")
        if checkstate(applicantId, 2) then
            sendmsg(applicantId, 9, targetinfo(actor, "NAME") .. "拒绝了您的求婚")
        end
        return
    end
    local currentTime = os.time()
    if currentTime - pending.time > RING_MARRY_PENDING_TIME then
        sendmsg(actor, 9, "求婚请求已过期")
        if checkstate(applicantId, 2) then
            sendmsg(applicantId, 9, "您的求婚请求已过期")
        end
        return
    end
    if not checkstate(applicantId, 2) then
        sendmsg(actor, 9, "对方已下线，无法结婚")
        return
    end
    local ok, msg = CheckRingMarryEligibility(applicantId, currentTime, false)
    if not ok then
        sendmsg(actor, 9, "对方已不符合结婚条件：" .. msg)
        sendmsg(applicantId, 9, msg)
        return
    end
    ok, msg = CheckRingMarryEligibility(actor, currentTime, true)
    if not ok then
        sendmsg(actor, 9, msg)
        sendmsg(applicantId, 9, "对方不符合结婚条件")
        return
    end
    if not TakeCoupleRing(applicantId) then
        sendmsg(actor, 9, "对方情侣单戒扣除失败，无法结婚")
        sendmsg(applicantId, 9, "情侣单戒扣除失败，无法结婚")
        return
    end
    if not TakeCoupleRing(actor) then
        giveitemsys(applicantId, RING_MARRY_ITEM_ID .. "#1", "结婚退回戒指")
        sendmsg(actor, 9, "您的情侣单戒扣除失败，无法结婚")
        sendmsg(applicantId, 9, "对方情侣单戒扣除失败，结婚取消")
        return
    end
    local marryType = GetMarryTypeByGender(applicantId, actor)
    Marry.FinishRingMarry(applicantId, actor, marryType)
end


-- 获取好友亲密度
function Marry.GetIntimacy(actor, targetId)
    local actorIntimacyList = GetIntimacyList(actor)
    local actorLv = actorIntimacyList[""..targetId] and actorIntimacyList[""..targetId][1] or 0
    return actorLv
end

-- 创建侠侣关系
function Marry.CreateMarryRelation(actor, targetId, marryType)
    if not checkstate(targetId,2) then 
		sendmsg(actor, 9, "好友不在线")
		return
    end
    -- 验证双方都没有侠侣关系
    if gethumvar(actor, VarCfg.U_MarryPartner) > MarryConstants.INITIAL_EXP then
        sendmsg(actor, 9, "您已有侠侣关系")
        return false
    end
    
    if gethumvar(targetId, VarCfg.U_MarryPartner) > MarryConstants.INITIAL_EXP then
        sendmsg(actor, 9, "对方已有侠侣关系")
        return false
    end
    
    -- 验证解缘冷却时间
    local actorDivorceCD = gethumvar(actor, VarCfg.U_DivorceCD)
    local targetDivorceCD = gethumvar(targetId, VarCfg.U_DivorceCD)
    local currentTime = os.time()
    
    if currentTime - actorDivorceCD < MarryConstants.DIVORCE_CD_TIME then
        sendmsg(actor, 9, BuildMarryCdTip("您", actor, currentTime))
        return false
    end
    
    if currentTime - targetDivorceCD < MarryConstants.DIVORCE_CD_TIME then
        sendmsg(actor, 9, BuildMarryCdTip("对方", targetId, currentTime))
        return false
    end
    

    -- 建立侠侣关系
    sethumvar(actor, VarCfg.U_MarryPartner, targetId)
    sethumvar(actor, VarCfg.T_MarryAllInfo, tbl2json({currentTime,targetinfo(tonumber(targetId), "NAME"),0,0,job(targetId),gender(targetId)} ))
    -- sethumvar(actor, VarCfg.U_MarryType, marryType)
    -- sethumvar(actor, VarCfg.U_MarryLevel, MarryConstants.INITIAL_MARRY_LEVEL)
    -- sethumvar(actor, VarCfg.U_MarryExp, MarryConstants.INITIAL_EXP)
    -- sethumvar(actor, VarCfg.U_MarryIntimacyLevel, MarryConstants.INITIAL_INTIMACY_LEVEL)
    -- sethumvar(actor, VarCfg.U_MarryIntimacyExp, MarryConstants.INITIAL_EXP)
    
    sethumvar(targetId, VarCfg.U_MarryPartner, actor)
    sethumvar(targetId, VarCfg.T_MarryAllInfo, tbl2json({currentTime,targetinfo(tonumber(actor), "NAME"),0,0,job(actor),gender(actor)} ))
    -- sethumvar(targetId, VarCfg.U_MarryType, marryType)
    -- sethumvar(targetId, VarCfg.U_MarryLevel, MarryConstants.INITIAL_MARRY_LEVEL)
    -- sethumvar(targetId, VarCfg.U_MarryExp, MarryConstants.INITIAL_EXP)
    -- sethumvar(targetId, VarCfg.U_MarryIntimacyLevel, MarryConstants.INITIAL_INTIMACY_LEVEL)
    -- sethumvar(targetId, VarCfg.U_MarryIntimacyExp, MarryConstants.INITIAL_EXP)
    
    local MarryApplyList = GetMarryApplyList(actor)             -- 当前被申请  结缘列表  --  好友ID = { 申请时间,好友亲密度等级,申请人名字}
    MarryApplyList[""..targetId] = nil
    sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))

    Message.sendmsgEx(actor, "xialvMain", "UpdateJieYuanInfo", {
        MarryPartner = targetId,
        MarryApplyList = MarryApplyList
    })

    Message.sendmsgEx(targetId, "xialvMain", "UpdateJieYuanInfo", {
        MarryPartner = actor
    })
    
    -- 发送成功消息
    -- local marryTypeText = marryType == MarryConstants.MARRY_TYPE.MARRIAGE and "姻缘" or "金兰"
    -- sendmsg(actor, 9, "恭喜您与" .. targetinfo(targetId, "NAME") .. "缔结" .. marryTypeText)
    -- sendmsg(targetId, 9, "恭喜您与" .. targetinfo(actor, "NAME") .. "缔结" .. marryTypeText)

    -- 触发结缘成功事件
    -- GameEvent.push(EventCfg.onMarrySucceed, actor, targetId, marryType)
    
    return true
end

-- 移除侠侣关系
function Marry.RemoveMarryRelation(actor, targetId)
    local MarryAllInfo = GetMarryAllInfo(actor)   
    local targetIdMarryAllInfo = GetMarryAllInfo(targetId)    
    -- 清除侠侣关系数据
    sethumvar(actor, VarCfg.U_MarryPartner, 0)
    sethumvar(actor, VarCfg.U_MarryType, 0)
    sethumvar(actor, VarCfg.U_DivorceApplyTime, 0)
    sethumvar(actor, VarCfg.T_MarryAllInfo, tbl2json({0,"",0,0,1,1}))
    sethumvar(actor, VarCfg.U_DivorceApplyObj, 0)
    sethumvar(actor, VarCfg.U_DivorceCD, os.time())
    

    sethumvar(targetId, VarCfg.U_MarryPartner, 0)
    sethumvar(targetId, VarCfg.U_MarryType, 0)
    sethumvar(targetId, VarCfg.U_DivorceApplyTime, 0)
    sethumvar(targetId, VarCfg.U_DivorceApplyObj, 0)
    sethumvar(targetId, VarCfg.T_MarryAllInfo, tbl2json({0,"",0,0,1,1}))
    sethumvar(targetId, VarCfg.U_DivorceCD, os.time())

    refreshCoupleDropPair(actor, targetId)
    
    -- 更新属性（移除加成）
    Marry.UpdateMarryAttributes(actor,MarryAllInfo[3],0)
    Marry.UpdateMarryAttributes(targetId,targetIdMarryAllInfo[3],0)
    
    local targetName = targetinfo(targetId, "NAME") or MarryAllInfo[2] or "对方"
    local actorName = targetinfo(actor, "NAME") or targetIdMarryAllInfo[2] or "对方"
    
    sendmsg(actor, 9, "您与" .. targetName .. "的侠侣关系已解除")
    if checkstate(targetId, 2) then
        sendmsg(targetId, 9, "您与" .. actorName .. "的侠侣关系已解除")
    end
    
    Message.sendmsgEx(actor, "xialvMain", "ReceiveDivorceAgree", {
        JieYuanObj = 0,
        JieYuanType = 0,
        JieYuanStopTime = 0,
        MarryAllInfo = {0,"",0,0,1,1},
    })
    if checkstate(targetId, 2) then
        Message.sendmsgEx(targetId, "xialvMain", "ReceiveDivorceAgree", {
            JieYuanObj = 0,
            JieYuanType = 0,
            JieYuanStopTime = 0,
            MarryAllInfo = {0,"",0,0,1,1},
        })
    end
    
    -- 触发解缘事件
    -- GameEvent.push(EventCfg.onMarryDivorce, actor, targetId)
end

-- 更新侠侣属性加成(待沟通)
function Marry.UpdateMarryAttributes(actor,lastlv,curlv)
    -- 侠缘等级属性
    if Marry_xy_data[lastlv] then
        Player.updateSomeAddr(actor, Marry_xy_data[lastlv]['attr_bonus'], nil) -- 清除之前等级属性
    end
    if Marry_xy_data[curlv] then
        Player.updateSomeAddr(actor, nil, Marry_xy_data[curlv]['attr_bonus'])  -- 更新当前等级属性
    end

end

-- 验证地图是否可传送函数
function isValidTeleportMap(mapId)
    for _, invalidMapId in ipairs(MarryConstants.INVALID_TELEPORT_MAPS) do
        if mapId == invalidMapId then
            return false
        end
    end
    return true
end


-- 申请结缘（旧流程已停用，请用情侣单戒）
function Marry.ApplyMarry(actor, data)
    sendmsg(actor, 9, "请使用背包中的情侣单戒，输入对方名字结婚")
    if true then return end
    local targetId = data[1]
    local targetName = data[2]

    local actorDivorceCD = gethumvar(actor, VarCfg.U_DivorceCD)
    local currentTime = os.time()
    if currentTime - actorDivorceCD < MarryConstants.DIVORCE_CD_TIME then
        sendmsg(actor, 9, "您还在解缘冷却期内")
        return false
    end

    -- 基础条件验证
    if level(actor) < MarryConstants.MIN_MARRY_LEVEL then
        sendmsg(actor, 9, "等级不足" .. MarryConstants.MIN_MARRY_LEVEL .. "级，无法结缘")
        return
    end
    
    -- 获取好友亲密度
    local intimacy = Marry.GetIntimacy(actor, targetId)
    if intimacy < MarryConstants.MIN_INTIMACY_LEVEL then
        sendmsg(actor, 9, "好友亲密度不足" .. MarryConstants.MIN_INTIMACY_LEVEL .. "级，无法结缘")
        return
    end
    
    -- 玩家已申请列表
    local MarryApplyInfo = GetMarryApplyInfo(actor) 
    if MarryApplyInfo[""..actor] then
        sendmsg(actor, 9, "您已申请侠侣关系")
        return
    end

    -- 已有侣侣关系验证
    if gethumvar(actor, VarCfg.U_MarryPartner) > 0 then
        sendmsg(actor, 9, "您已有侠侣关系")
        return
    end
    
    local curtime = os.time()

    if not checkstate(targetId,2) then 
		-- sendmsg(actor, 9, "好友不在线")
		-- return
        -- 已申请玩家信息列表
        local MarryApplyInfo = GetMarryApplyInfo(actor)
        MarryApplyInfo[""..targetId] = curtime
        sethumvar(actor, VarCfg.T_MarryApplyInfo,tbl2json(MarryApplyInfo))
    else
        if gethumvar(targetId, VarCfg.U_MarryPartner) > 0 then
            sendmsg(actor, 9, "对方已有侠侣关系")
            return
        end
        -- 被申请人记录申请列表
        local DelMarryApplyList = GetMarryApplyList(targetId)
        DelMarryApplyList[""..actor] = {curtime,intimacy,targetinfo(actor, "NAME")}  --{ 申请时间,好友亲密度等级,申请人名字}
        sethumvar(targetId, VarCfg.T_MarryApplyList,tbl2json(DelMarryApplyList))
        -- 发送申请给目标玩家
        Message.sendmsgEx(targetId, "xialvMain", "ReceiveMarryApply", {
            MarryApplyList = DelMarryApplyList
        })
	end
    
    sendmsg(actor, 9, "结缘申请已发送给" .. targetName)
end


-- 处理结缘申请回复
function Marry.ReplyMarryApply(actor, data)
    if true then return end
    local applicantId, agree = data[1],data[2]
    if agree == 0 then
        sendmsg(applicantId, 9, targetinfo(actor, "NAME") .. "拒绝了您的结缘申请")
        sendmsg(actor, 9, "您已拒绝" .. targetinfo(applicantId, "NAME") .. "的结缘申请")
        local MarryApplyList = GetMarryApplyList(actor)             -- 当前被申请  结缘列表  --  好友ID = { 申请时间,好友亲密度等级,申请人名字}
        MarryApplyList[""..applicantId] = nil
        sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))
        return
    end
    
    -- 同意申请，立即建立关系
    if Marry.CreateMarryRelation(actor, applicantId, marryType) then
        -- 结缘成功后需要前往月老处签订契约
        sendmsg(actor, 9, "结缘成功！请与" .. targetinfo(applicantId, "NAME") .. "组队前往月老处签订契约")
        sendmsg(applicantId, 9, "结缘成功！请与" .. targetinfo(actor, "NAME") .. "组队前往月老处签订契约")
    end
end
-- 解缘申请满24小时且未被拒绝：自动解除
local function tryAutoDivorceByTimeout(actor)
    local partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
    if partnerId <= 0 then
        return false
    end
    local applyTime = tonumber(gethumvar(actor, VarCfg.U_DivorceApplyTime)) or 0
    if applyTime <= 0 then
        return false
    end
    if os.time() - applyTime < MarryConstants.DIVORCE_WAIT_TIME then
        return false
    end
    Marry.RemoveMarryRelation(actor, partnerId)
    sendmsg(actor, 9, "解缘申请已超过24小时无人拒绝，侠侣关系已自动解除")
    return true
end

-- 前往签订契约  寻路
function Marry.Move(actor)
    if tryAutoDivorceByTimeout(actor) then
        return
    end
    sendmsg(actor, 9, "请使用情侣单戒结婚")
    if true then return end
    local targetId = gethumvar(actor, VarCfg.U_MarryPartner)
    -- 组队验证
    if not isInSameTeam(actor, targetId) then
        sendmsg(actor, 9, "需要与对方组队才能签订契约")
        return
    end
    gotonow(actor, 389, 536,"101002",1,1)
end

-- 签订契约
function Marry.SignContract(actor, data)
    sendmsg(actor, 9, "请使用情侣单戒结婚")
    if true then return end
    local targetId, ringIndex, dressIndex = data[1],data[2],data[3]
    local ringId,dressId = Marry_yuanjie[ringIndex]['itemid'],0
    -- 验证侠侣关系
    local MarryType = gethumvar(actor, VarCfg.U_MarryType)
    if MarryType > 0 then
        sendmsg(actor, 9, "你已签订契约")
        return
    end
    
    -- 组队验证
    if not isInSameTeam(actor, targetId) then
        sendmsg(actor, 9, "需要与对方组队才能签订契约")
        return
    end
    
    -- 道具验证
    local ybnum = getyb(actor)
    local name, _ = Player.checkItemNumByTable(actor, {{ringId, 1}})
    if name and ybnum < Marry_yuanjie[ringIndex]['price'] then
        sendmsg(actor, 9, "元宝不足")
        return
    end
    
    -- if dressId and dressId > 0 then
    --     local name2, _ = Player.checkItemNumByTable(actor, {{dressId, 1}})
    --     if name2 then
    --         sendmsg(actor, 9, name2 .. "不足")
    --         return
    --     end
    -- end
    
    -- 扣除道具
    local itemsToTake = {{ringId, 1}}
    -- if dressId and dressId > 0 then
    --     table.insert(itemsToTake, {dressId, 1})
    -- end
    if name then
        delyb(actor,Marry_yuanjie[ringIndex]['price'])
    else
        Player.takeItemByTable(actor, itemsToTake)
    end

    local actorsex = gender(actor)
    local targetsex = gender(targetId)
    if actorsex ~= targetsex then  -- 情缘
        MarryType = 1
    elseif actorsex == targetsex and actorsex == 0 then -- 结义
        MarryType = 3
    elseif actorsex == targetsex and actorsex == 1 then -- 金兰
        MarryType = 2
    end
    sethumvar(actor, VarCfg.U_MarryType,MarryType)
    sethumvar(targetId, VarCfg.U_MarryType,MarryType)

    -- 完成契约签订
    sendmsg(actor, 9, "契约签订成功！")
    sendmsg(targetId, 9, "契约签订成功！")
    refreshCoupleDropPair(actor, targetId)

    -- 触发契约签订事件
    -- GameEvent.push(EventCfg.onMarryContract, actor, targetId)
end


-- 情缘等级提升
function Marry.AddMarryExp(actor)
    local MarryAllInfo = GetMarryAllInfo(actor)  -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
    local curLv = MarryAllInfo[3] or 0
    if curLv >= #Marry_xy_data then
        sendmsg(actor, 9, "情缘等级已至当前版本上限")
        return
    end
    local nextLv = MarryAllInfo[3]+1 > #Marry_xy_data and #Marry_xy_data or MarryAllInfo[3]+1
    local xhtab = Marry_xy_data[nextLv]['xhlist']
    local name, num = Player.checkItemNumByTable(actor, {xhtab})
    if name then
        sendmsg(actor, 9, "" .. name .. "不足")
        return
    end
    -- 拿走物品
    Player.takeItemByTable(actor, {xhtab})

    -- 升级
    MarryAllInfo[3] =nextLv
    sethumvar(actor, VarCfg.T_MarryAllInfo, tbl2json(MarryAllInfo))
    -- 更新属性
    Marry.UpdateMarryAttributes(actor,curLv,nextLv)

    local targetId = gethumvar(actor, VarCfg.U_MarryPartner)
    if checkstate(targetId,2) then      -- 侠缘在线 通知侠侣
        local targetIdMarryAllInfo = GetMarryAllInfo(targetId)
        local targetcurLv = targetIdMarryAllInfo[3] or 0
         -- 升级
        targetIdMarryAllInfo[3] =nextLv
        sethumvar(targetId, VarCfg.T_MarryAllInfo, tbl2json(targetIdMarryAllInfo))
        sendmsg(targetId, 9, "情缘等级提升至" .. nextLv .. "级")
        -- 更新属性
        Marry.UpdateMarryAttributes(targetId,targetcurLv,nextLv)
        -- 发送申请给目标玩家
        Message.sendmsgEx(targetId, "xialvMain", "UpLevelData", {
            MarryAllInfo = targetIdMarryAllInfo
        })
    end
    
    sendmsg(actor, 9, "情缘等级提升至" .. nextLv .. "级")
    local lastUseTime = gethumvar(actor, VarCfg.U_MarrySkillCD)
    -- 发送申请给目标玩家
    Message.sendmsgEx(actor, "xialvMain", "UpLevelData", {
        MarryAllInfo = MarryAllInfo,
        lastUseTime = lastUseTime,
    })

end

-- 侠侣传送技能函数
function Marry.MarryTeleport(actor)
    local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
    if partnerId <= MarryConstants.INITIAL_EXP then
        sendmsg(actor, 9, "您还没有侠侣")
        return
    end
    
    -- 检查对方是否在线
    if not isplayer(partnerId) then
        sendmsg(actor, 9, "侠侣不在线")
        return
    end
    
    -- CD检查
    local lastUseTime = gethumvar(actor, VarCfg.U_MarrySkillCD)
    local MarryAllInfo = GetMarryAllInfo(actor)  -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
    local marryLevel = MarryAllInfo[3]

    -- if not Marry_xy_data[marryLevel] or not Marry_xy_data[marryLevel].skill_cd then
    --     sendmsg(actor, 9, "请先激活该技能！")
    --     return
    -- end

    local cdTime = Marry_xy_data[marryLevel] and Marry_xy_data[marryLevel].skill_cd or MarryConstants.DEFAULT_SKILL_CD
    cdTime = 180
    if os.time() - lastUseTime < cdTime then
        local remainTime = cdTime - (os.time() - lastUseTime)
        sendmsg(actor, 9, "技能冷却中，剩余" .. remainTime .. "秒")
        return
    end
    
    -- 目标地图验证
    local targetMapId = targetinfo(partnerId, "NEWMAP")
    if not isValidTeleportMap(targetMapId) then
        sendmsg(actor, 9, "对方不在可传送的地图")
        return
    end
    
    -- 执行传送
    local targetX, targetY = tonumber(targetinfo(partnerId, "x")), tonumber(targetinfo(partnerId, "y"))
    mapmove(actor, targetMapId, targetX, targetY, 5)
    
    sethumvar(actor, VarCfg.U_MarrySkillCD, os.time())
    sendmsg(actor, 9, "成功传送到侠侣身边")

    local lastUseTime = gethumvar(actor, VarCfg.U_MarrySkillCD)
    -- 发送申请给目标玩家
    Message.sendmsgEx(actor, "xialvMain", "ChuanSongUpDate", {
        lastUseTime = lastUseTime,
    })

end

-- 申请解缘
function Marry.ApplyDivorce(actor)
    if tryAutoDivorceByTimeout(actor) then
        return
    end
    local partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
    if partnerId <= 0 then
        sendmsg(actor, 9, "您还没有侠侣")
        return
    end
    
    -- 检查是否已经申请过
    local applyTime = gethumvar(actor, VarCfg.U_DivorceApplyTime)
    if applyTime > 0 then
        sendmsg(actor, 9, "您已经申请过解缘")
        return
    end
    
    -- 记录申请时间
    sethumvar(actor, VarCfg.U_DivorceApplyObj, 1)
    sethumvar(actor, VarCfg.U_DivorceApplyTime, os.time())
    sethumvar(partnerId, VarCfg.U_DivorceApplyTime, os.time())
    -- 通知对方
    Message.sendmsgEx(partnerId, "xialvMain", "ReceiveDivorceApply", {
        applicant = actor,
        JieYuanStopTime = os.time(),
    })
    Message.sendmsgEx(partnerId, "xialvMain", "CellsJieYuan", {})   -- 解缘气泡
    sendmsg(actor, 9, "解缘申请已发送，等待对方回应或24小时后自动生效")
end

-- 处理解缘申请回复
function Marry.ReplyDivorceApply(actor, data)
    local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
    local DivorceApplyObj = gethumvar(actor, VarCfg.U_DivorceApplyObj)
    if DivorceApply == 1 then
        return
    end
    if data[1] == 1 then
        -- 立即解除关系
        Marry.RemoveMarryRelation(actor, partnerId)
    elseif data[1] == 2 then
        -- 拒绝解缘，清除申请时间
        sethumvar(actor, VarCfg.U_DivorceApplyObj, 0)
        sethumvar(actor, VarCfg.U_DivorceApplyTime, 0)
        sethumvar(partnerId, VarCfg.U_DivorceApplyObj, 0)
        sethumvar(partnerId, VarCfg.U_DivorceApplyTime, 0)
        sendmsg(partnerId, 9, targetinfo(actor, "NAME") .. "拒绝了您的解缘申请")
        sendmsg(actor, 9, "您已拒绝" .. targetinfo(partnerId, "NAME") .. "的解缘申请")
        Message.sendmsgEx(actor, "xialvMain", "ReceiveDivorceApply", {
            JieYuanStopTime = 0,
        })
    end
end

-- 组队经验加成
function Marry.MarryTeamExpPct(actor)
    -- local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
    -- if hasbuff(actor, 150001) then
    --     delbuff(actor, 150001)
    -- end
    -- if hasbuff(partnerId, 150001) then
    --     delbuff(partnerId, 150001)
    -- end
    -- if partnerId > 0 and isInSameTeam(actor, partnerId) and targetinfo(actor, "NEWMAP") == targetinfo(partnerId, "NEWMAP") then
    --     local MarryAllInfo = GetMarryAllInfo(actor)
    --     local marryLevel = MarryAllInfo[3] or 0
    --     if Marry_xy_data[marryLevel] and Marry_xy_data[marryLevel]['exp_bonus'] then
    --         local attrtable = {[12] = Marry_xy_data[marryLevel]['exp_bonus']}
    --         addbuff(actor, 150001, 0, 1, actor, attrtable)
    --         addbuff(partnerId, 150001, 0, 1, actor, attrtable)
    --     end
    -- end
end


-- 登录事件  更新玩家之间亲密度   取高等级的那个    更新申请列表   更新侠侣数据
function Marry.UpdateLoginData(actor)
    local IntimacyList = GetIntimacyList(actor)    
    local friendList = getallfriendid(actor) or {}
    for i=1,#friendList do
        local targetId = tonumber(friendList[i])
        local IntimacyLv,IntimacyVal = 0,0
        if IntimacyList[""..targetId] then
            IntimacyLv,IntimacyVal = IntimacyList[""..targetId][1],IntimacyList[""..targetId][2]
        else
            IntimacyList[""..targetId] = {IntimacyLv,IntimacyVal}
        end
        if checkstate(targetId,2) then                              -- 在线时取最高等级更新双方亲密度
            local DefIntimacyList = GetIntimacyList(targetId)       -- 对方好友亲密度列表
            local delIntimacyLv,delIntimacyVal = 0,0
            if DefIntimacyList[""..actor] then
                delIntimacyLv,delIntimacyVal = DefIntimacyList[""..actor][1],DefIntimacyList[""..actor][2]
                if IntimacyLv > delIntimacyLv then                     -- 我的亲密度等级更高时  更新好友数据
                    DefIntimacyList[""..actor][1],DefIntimacyList[""..actor][2] = IntimacyLv,IntimacyVal
                    sethumvar(targetId, VarCfg.T_MarryIntimacyList,tbl2json(DefIntimacyList))
                elseif IntimacyLv < delIntimacyLv then                 -- 好友亲密度等级更高时  更新我的数据
                    IntimacyList[""..targetId][1],IntimacyList[""..targetId][2] = delIntimacyLv,delIntimacyVal
                else
                    if IntimacyVal > delIntimacyVal then               -- 我的亲密度更高时  更新好友数据
                        DefIntimacyList[""..actor][2] = IntimacyVal
                        sethumvar(targetId, VarCfg.T_MarryIntimacyList,tbl2json(DefIntimacyList))
                    elseif IntimacyVal < delIntimacyVal then           -- 我的亲密度更高时  更新好友数据
                        IntimacyList[""..targetId][2] = delIntimacyVal
                    end 
                end
            end
        end
    end
    sethumvar(actor, VarCfg.T_MarryIntimacyList,tbl2json(IntimacyList))

    local MarryApplyList = GetMarryApplyList(actor)             -- 当前被申请  结缘列表  --  好友ID = { 申请时间,好友亲密度等级,申请人名字}
    for i=1,#friendList do
        local targetId,IntimacyLv = tonumber(friendList[i]),0
        if IntimacyList[""..targetId] then
            IntimacyLv = IntimacyList[""..targetId][1]
        end
        if checkstate(targetId,2) then   
            local MarryApplyInfo = GetMarryApplyInfo(targetId)     -- 当前申请信息 
            if IntimacyLv < MarryConstants.MIN_INTIMACY_LEVEL then                                 -- 小于4级亲密度不可申请  移除
                MarryApplyInfo[""..actor] = nil
                if MarryApplyList[""..targetId] then  MarryApplyList[""..targetId] = nil end
                sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))
            else
                if MarryApplyInfo[""..actor] then                  -- 玩家不在线时的好友申请记录
                    if not MarryApplyList[""..targetId] then 
                        MarryApplyList[""..targetId] = {os.time(),4,targetinfo(targetId, "NAME")} 
                        sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))
                    elseif MarryApplyList[""..targetId][2] ~= IntimacyLv then
                        MarryApplyList[""..targetId][2] = IntimacyLv
                        sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))
                    elseif MarryApplyList[""..targetId][3] ~= targetinfo(targetId, "NAME") then
                        MarryApplyList[""..targetId][3] = targetinfo(targetId, "NAME")
                        sethumvar(actor, VarCfg.T_MarryApplyList,tbl2json(MarryApplyList))
                    end
                    MarryApplyInfo[""..actor] = nil
                    sethumvar(targetId, VarCfg.T_MarryApplyInfo,tbl2json(MarryApplyInfo))
                end
            end
        end 

    end

    local MarryAllInfo = GetMarryAllInfo(actor)
    local targetId = gethumvar(actor, VarCfg.U_MarryPartner)
    if checkstate(targetId,2) then                              -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
        local targetIdMarryAllInfo = GetMarryAllInfo(targetId)
        if MarryAllInfo[1] < targetIdMarryAllInfo[1] then
            targetIdMarryAllInfo[1] = MarryAllInfo[1]
        else
            MarryAllInfo[1] = targetIdMarryAllInfo[1]
        end
        if MarryAllInfo[2] ~= targetinfo(targetId, "NAME") then
            MarryAllInfo[2] = targetinfo(targetId, "NAME")
        end
        if targetIdMarryAllInfo[2] ~= targetinfo(actor, "NAME") then
            targetIdMarryAllInfo[2] = targetinfo(actor, "NAME")
        end
        if MarryAllInfo[3] > targetIdMarryAllInfo[3] then
            targetIdMarryAllInfo[3] = MarryAllInfo[3]
        else
            MarryAllInfo[3] = targetIdMarryAllInfo[3]
        end
        if MarryAllInfo[4] > targetIdMarryAllInfo[4] then
            targetIdMarryAllInfo[4] = MarryAllInfo[4]
        else
            MarryAllInfo[4] = targetIdMarryAllInfo[4]
        end
        sethumvar(targetId, VarCfg.T_MarryAllInfo, tbl2json(targetIdMarryAllInfo))
         -- 更新属性
        Marry.UpdateMarryAttributes(targetId,0,targetIdMarryAllInfo[3])
    end
    sethumvar(actor, VarCfg.T_MarryAllInfo, tbl2json(MarryAllInfo))
    -- 更新属性
    Marry.UpdateMarryAttributes(actor,0,MarryAllInfo[3])

    -- 更新解缘时间
    local applyTime = gethumvar(actor, VarCfg.U_DivorceApplyTime)
    if checkstate(targetId,2) then
        local targetIdapplyTime = gethumvar(targetId, VarCfg.U_DivorceApplyTime)
        if applyTime == 0 and targetIdapplyTime > 0 then
            sethumvar(actor, VarCfg.U_DivorceApplyTime, targetIdapplyTime)
            applyTime = targetIdapplyTime
        elseif applyTime > targetIdapplyTime then
            sethumvar(actor, VarCfg.U_DivorceApplyTime, targetIdapplyTime)
            applyTime = targetIdapplyTime
        elseif applyTime < targetIdapplyTime then
            sethumvar(targetId, VarCfg.U_DivorceApplyTime, applyTime)
        end
    end 
    if gethumvar(actor, VarCfg.U_MarryType) > 0 then
        refreshCoupleDropPair(actor, gethumvar(actor, VarCfg.U_MarryPartner))
    end

    local DivorceApplyObj = tonumber(gethumvar(actor, VarCfg.U_DivorceApplyObj)) or 0
    applyTime = tonumber(gethumvar(actor, VarCfg.U_DivorceApplyTime)) or 0
    if tryAutoDivorceByTimeout(actor) then
        return
    end
    if applyTime > 0 and DivorceApplyObj == 0 then
        Message.sendmsgEx(actor, "xialvMain", "CellsJieYuan", {})   -- 解缘气泡
    end
end

-- 事件监听
-- 删除好友时检查侠侣关系
GameEvent.add(EventCfg.onDelFirendSelf, function(actor, deleteactorid)
    local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
    if partnerId == deleteactorid then
        sendmsg(actor, 9, "无法删除侠侣好友")
        return false
    end
end, Marry)

-- 玩家登录时同步侠侣信息
GameEvent.add(EventCfg.onLoginEnd, function(actor)
    Marry.UpdateLoginData(actor)
end, Marry)

GameEvent.add(EventCfg.goSwitchMap, function(actor)
	refreshCoupleDropPair(actor, gethumvar(actor, VarCfg.U_MarryPartner))
end, Marry)
-- 入队：只刷新本人+配偶（不在 TeamGroupRule 全队 refresh 里 addbuff）
GameEvent.add(EventCfg.onGroupAddMember, function(actor, targetName)
	local newMember = FindOnlinePlayerByName(targetName)
	local partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
	local marryType = tonumber(gethumvar(actor, VarCfg.U_MarryType)) or 0
	-- 邀请的是配偶：只延迟刷一次，避免 A/B 各刷一遍
	if newMember and partnerId > 0 and partnerId == newMember and marryType > 0 then
		scheduleCoupleRefresh(actor, partnerId)
		return
	end
	if partnerId > 0 and marryType > 0 then
		scheduleCoupleRefresh(actor, partnerId)
	end
	if newMember then
		local p2 = tonumber(gethumvar(newMember, VarCfg.U_MarryPartner)) or 0
		local mt2 = tonumber(gethumvar(newMember, VarCfg.U_MarryType)) or 0
		if p2 > 0 and mt2 > 0 and p2 ~= partnerId then
			scheduleCoupleRefresh(newMember, p2)
		end
	end
end, Marry)

-- 退队：去掉举案齐眉并刷新爆率
GameEvent.add(EventCfg.onLeaveGroup, function(actor)
	local partnerId = tonumber(gethumvar(actor, VarCfg.U_MarryPartner)) or 0
	if partnerId > 0 and (gethumvar(actor, VarCfg.U_MarryType) or 0) > 0 then
		refreshCoupleDropPair(actor, partnerId)
	end
end, Marry)
-- -- 组队经验加成
-- GameEvent.add(EventCfg.onGroupGetExp, function(actor, exp)
--     local partnerId = gethumvar(actor, VarCfg.U_MarryPartner)
--     if partnerId > 0 and isInSameTeam(actor, partnerId) and mapid(actor) == mapid(partnerId) then
--         local marryLevel = gethumvar(actor, VarCfg.U_MarryLevel)
--         local levelCfg = MarryLevelCfg[marryLevel]
--         if levelCfg and levelCfg.exp_bonus then
--             local bonus = levelCfg.exp_bonus
--             return math.floor(exp * (1 + bonus / 100))
--         end
--     end
--     return exp
-- end, Marry)

-- GameEvent.add(EventCfg.goSwitchMap, function (actor, cur_mapid, former_mapid)         -- 切换地图
--     Marry.MarryTeamExpPct(actor)
-- end, Marry)

-- GameEvent.add(EventCfg.onGroupAddMember, function (actor, targetName)         -- 加入队伍
--     Marry.MarryTeamExpPct(actor)
-- end, Marry)

-- GameEvent.add(EventCfg.onLeaveGroup, function (actor)         -- 离开队伍
--     Marry.MarryTeamExpPct(actor)
-- end, Marry)

-- -- 事件监听更新
-- GameEvent.add(EventCfg.onKillMon, function(attack, mon, mapid, monidx)
--     if isplayer(attack) then
--         local partnerId = gethumvar(attack, VarCfg.U_MarryPartner)
--         if partnerId > MarryConstants.INITIAL_EXP and isInSameTeam(attack, partnerId) and mapid == targetinfo(partnerId, "NEWMAP") then
--             -- 组队击杀怪物增加侠侣亲密度经验
--             Marry.AddMarryIntimacyExp(attack, MarryConstants.INTIMACY_EXP.KILL_MON)
--         end
--     end
-- end, Marry)



-- 注册网络消息
Message.RegisterNetMsg(ssrNetMsgCfg.Marry, Marry)
return Marry
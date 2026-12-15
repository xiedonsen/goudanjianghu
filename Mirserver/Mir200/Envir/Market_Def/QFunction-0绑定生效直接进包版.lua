-- QF入口文件 当m2启动时候就会加载
math.randomseed(tostring(os.time()):reverse():sub(1, 7))
local _,errinfo = pcall(function ()
    
    requireex("Envir/SkillFormula/Frame/init.lua")
    
    require("Envir/3rd/log/Logger.lua")
    require("Envir/Extension/LuaLibrary/string.lua")
    require("Envir/Extension/LuaLibrary/table.lua")
    PromoTradeLimit = require("Envir/QuestDiary/util/PromoTradeLimit.lua")
    AccountBan = require("Envir/QuestDiary/util/AccountBan.lua")
    
    --三方库
    -- json = cjson
    
    --扩展
    require("Envir/Extension/Utilserver/Player.lua")
    --配置
    require("Envir/QuestDiary/config/VarCfg.lua")
    require("Envir/QuestDiary/config/EventCfg.lua")
    require("Envir/QuestDiary/config/ConstCfg.lua")
    require("Envir/QuestDiary/config/ModuleCfg.lua")
    
    --网络
    ssrNetMsgCfg = require("Envir/QuestDiary/net/NetMsgCfg.lua")
    require("Envir/QuestDiary/net/Message.lua")
    
    -- --通用模块
    require("Envir/QuestDiary/util/util.lua")
    require("Envir/QuestDiary/util/GameEvent.lua")
    --全局变量共享互通的代码模块
    require("Envir/QuestDiary/util/GlobalData.lua")
    require("Envir/QuestDiary/util/GlobalDataCfg.lua")
    --require("Envir/QuestDiary/game/Global.lua")
    
    
    -- 全局配置表
    
    --配置
    sys_activity  =  require("Envir/QuestDiary/game_config/cfgcsv/sys_activity.lua")
    ManagePanel  =  require("Envir/QuestDiary/game_config/cfgcsv/ManagePanel.lua")
    LevelUpReward_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/LevelUpReward.lua")
    SysConstant  =  require("Envir/QuestDiary/game_config/cfgcsv/SysConstant.lua")
    LoopTask = require("Envir/QuestDiary/game_config/cfgcsv/LoopTask.lua")
    Task_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/Task.lua")
    AttScore_cfg  =  require("Envir/QuestDiary/game_config/AttScore.lua")
    Monster_cfg =  require("Envir/QuestDiary/game_config/Monster.lua")
    GameData_cfg =  require("Envir/QuestDiary/game_config/GameData.lua")
    guild_level_data    =  require("Envir/QuestDiary/game_config/cfgcsv/guild_level_data.lua")       -- 行会等级数据
    FactionWarData = require("Envir/QuestDiary/game_config/cfgcsv/FactionWarData.lua")
    WarScoreList = require("Envir/QuestDiary/game_config/cfgcsv/WarScoreList.lua")
    Class = require("Envir/QuestDiary/game_config/Class.lua")
    Recycle = require("Envir/QuestDiary/game_config/Recycle.lua")
    Transfer =  require("Envir/QuestDiary/game_config/Transfer.lua")                         --人物转职信息 
    Item_cfg  =  require("Envir/QuestDiary/game_config/Item.lua")
    ItemEquip_cfg  =  require("Envir/QuestDiary/game_config/ItemEquip.lua")
    NpcList_cfg  =  require("Envir/QuestDiary/game_config/NpcList.lua")
    RespawnPoint_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/RespawnPoint.lua")
    ExperienceBonuMap_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/ExperienceBonuMap.lua")
    PKValueData = require("Envir/QuestDiary/game_config/cfgcsv/PKValueData.lua")
    
    fgpanlData = require("Envir/QuestDiary/game_config/cfgcsv/fgpanldata.lua")
    
    ----初始化个人模块
    require("Envir/QuestDiary/game/init.lua")
    
    --通用模块
    --require("Envir/QuestDiary/util.lua")
    --mountMain  =  require("Envir/QuestDiary/game/mountMain.lua")
end)
-- local mountlist = require("Envir/QuestDiary/game/mountMain.lua")
if errinfo then print("初始化QFunction-0.lua", errinfo) end
local Skill_cfg = require("Envir/QuestDiary/game_config/Skill.lua")
PK_MIN_WUXUN = 0
-- 辅助类技能：PK守护/武勋限制均跳过（读 Skill 表，不用手写 ID）
function isNoPkLimitSkill(skillId)
    local sid = tonumber(skillId) or 0
    if sid <= 0 then
        return false
    end
    local sc = Skill_cfg[sid]
    if not sc then
        return false
    end
    -- skillCategory=1：配置表定义的辅助类（轻功、加血、战气等）
    if sc.skillCategory == 1 then
        return true
    end
    -- SkillCamp=0 的自增益子技能（如梯云纵 31025/31027/31029）
    if sc.SkillType == 101 and sc.SkillCamp == 0 then
        return true
    end
    return false
end

function isTeamSafeSkill(skillId)
    return isNoPkLimitSkill(skillId)
end
-- -- 原来的白名单先注释掉改为读取skill的辅助技能
-- function isNoPkLimitSkill(skillId)
--     local sid = tonumber(skillId) or 0
--     local white = {
--         [42029]=true,[42030]=true,[42031]=true,[42032]=true,[42033]=true,
--         [42034]=true,[42035]=true,[42036]=true,[42037]=true,
--         [12029]=true,[12030]=true,[12031]=true,[12032]=true,
--         [12033]=true,[12034]=true,[12035]=true,
--     }
--     return white[sid] == true
-- end

-- function isTeamSafeSkill(skillId)
--     local sid = tonumber(skillId) or 0
--     local white = {
--         [42029]=true,[42030]=true,[42031]=true,[42032]=true,[42033]=true,
--         [42034]=true,[42035]=true,[42036]=true,[42037]=true,
--         [12029]=true,[12030]=true,[12031]=true,[12032]=true,
--         [12033]=true,[12034]=true,[12035]=true,
--     }
--     return white[sid] == true
-- end

function checkPkWuxunLimit(actor, target)
    if not isplayer(actor) or not isplayer(target) then
        return true
    end
    if actor == target then
        return true
    end
    local actorWx = money(actor, 8) or 0
    local targetWx = money(target, 8) or 0
    if actorWx < PK_MIN_WUXUN then
        sendmsg(actor, 9, "你的武勋低于5000，无法对玩家发起攻击")
        return false
    end
    if targetWx < PK_MIN_WUXUN then
        sendmsg(actor, 9, "对方武勋低于5000受保护，无法攻击")
        return false
    end
    return true
end


-- 全服活跃玩家(最近10秒有攻击) 事件计数+定时过期，供 m_die / RareMonDrop
local ACTIVE_PLAYER_WINDOW = 10
local ACTIVE_PLAYER_SYNC_INTERVAL = 10
local _activePlayerExpireByUid = {}
local _activePlayerCount = 0
local _activePlayerLastSync = 0

local function purgeExpiredActivePlayers(curtime)
    for uid, exp in pairs(_activePlayerExpireByUid) do
        if exp <= curtime then
            _activePlayerExpireByUid[uid] = nil
            if _activePlayerCount > 0 then
                _activePlayerCount = _activePlayerCount - 1
            end
        end
    end
end

local function notifyPlayerActive(actor, curtime)
    if not actor or not isplayer(actor) then
        return
    end
    curtime = curtime or math.floor(utcint64now() / 1000)
    local uid = tostring(userid(actor) or actor)
    local oldExp = _activePlayerExpireByUid[uid]
    local newExp = curtime + ACTIVE_PLAYER_WINDOW
    if oldExp and oldExp > curtime then
        _activePlayerExpireByUid[uid] = newExp
        return
    end
    _activePlayerExpireByUid[uid] = newExp
    _activePlayerCount = _activePlayerCount + 1
end

local function removePlayerActive(actor)
    if not actor then
        return
    end
    local uid = tostring(userid(actor) or actor)
    local exp = _activePlayerExpireByUid[uid]
    if not exp then
        return
    end
    _activePlayerExpireByUid[uid] = nil
    local curtime = math.floor(utcint64now() / 1000)
    if exp > curtime and _activePlayerCount > 0 then
        _activePlayerCount = _activePlayerCount - 1
    end
end

local function rebuildActivePlayerCacheFromOnline(curtime)
    _activePlayerExpireByUid = {}
    _activePlayerCount = 0
    local list = getplaylist()
    if list then
        for _, pid in pairs(list) do
            if pid and isplayer(pid) then
                local lastAttackTime = gethumvar(pid, VarCfg.U_lastAttackTime) or 0
                if lastAttackTime + ACTIVE_PLAYER_WINDOW > curtime then
                    local uid = tostring(userid(pid) or pid)
                    _activePlayerExpireByUid[uid] = lastAttackTime + ACTIVE_PLAYER_WINDOW
                    _activePlayerCount = _activePlayerCount + 1
                end
            end
        end
    end
    sethumvar(0, VarCfg.G_ActivePlayerCache, _activePlayerCount)
    sethumvar(0, VarCfg.G_ActivePlayerCacheTime, curtime)
    _activePlayerLastSync = curtime
end

function tickActivePlayerCache()
    local curtime = math.floor(utcint64now() / 1000)
    purgeExpiredActivePlayers(curtime)
    if _activePlayerLastSync <= 0 or (curtime - _activePlayerLastSync) >= ACTIVE_PLAYER_SYNC_INTERVAL then
        sethumvar(0, VarCfg.G_ActivePlayerCache, _activePlayerCount)
        sethumvar(0, VarCfg.G_ActivePlayerCacheTime, curtime)
        _activePlayerLastSync = curtime
    end
end

function refreshActivePlayerCache()
    local curtime = math.floor(utcint64now() / 1000)
    rebuildActivePlayerCacheFromOnline(curtime)
    return _activePlayerCount
end

function getCachedActivePlayerCount()
    local curtime = math.floor(utcint64now() / 1000)
    if _activePlayerLastSync <= 0 then
        rebuildActivePlayerCacheFromOnline(curtime)
    else
        purgeExpiredActivePlayers(curtime)
    end
    return _activePlayerCount
end


---setrefdata 接口  id： 1已用作正邪正邪阵营改变   2已用作红蓝阵营改变

function qfloadbegin()
    -- print("QFunction-0重载前触发")
end
-- 引擎启动
function startup()
    GameEvent.push(EventCfg.onStartUp)
    addtimerex(0, 1, 1000, -1, "@timerex1", "")  -- 活动定时器
end

--登录
function login(actor)
    if AccountBan and AccountBan.checkAndKick(actor) then
        return
    end
    
    -- 获取玩家攻击模式
    local curMode = targetinfo(actor, "ATTACKTYPE")
    -- 设置玩家攻击模式显示  正常只显示这五个
    --sendattackshowmode(actor,'0#1#2#3#4#5')
    -- 如果当前攻击模式大于5，登录重置为0
    if curMode > 5 then
        sethumattackmode(actor,0, 0)
    end
    -- sethumvar(actor,VarCfg.U_REWARD_RESET,0)
    -- 第一次登录
    local isnewhuman = gethumvar(actor, VarCfg.U_player_login)
    if isnewhuman == 0 then
        --默认跑环次数
        sethumvar(actor,VarCfg.U_LOOP_TASK_TIME,LoopTask[1].LoopTask_Num)
        sethumvar(actor,VarCfg.U_AutoPick,1)
    end
    -- 自动拾取
    local autoPick = gethumvar(actor,VarCfg.U_AutoPick)
    if autoPick == 1 then
        pickupitems(actor, autoPick, 10, 500,999)
    end
    
    -- 登录
    GameEvent.push(EventCfg.onLogin, actor)
    -- 登录附加属性
    local loginattrs = {}
    GameEvent.push(EventCfg.onLoginAttr, actor, loginattrs)
    
    Player.updateAddr(actor, loginattrs)
    
    
    -- 当前血量
    recalcabilitys(actor)
    local curhp = gethumvar(actor, VarCfg.U_OffLine_Hp) or 0
    local maxhp = abil(actor, 1)
    if curhp > maxhp or curhp == 0 then
        changeabil(actor, 1 ,"=", maxhp)
    else
        changeabil(actor, 1 ,"=", curhp)
    end
    local curMp = gethumvar(actor, VarCfg.U_OffLine_Mp) or 0
    local maxMp = abil(actor, 2)
    if curMp > maxMp then
        changeabil(actor, 2 ,"=", maxMp)
    else
        changeabil(actor, 2 ,"=", curMp)
    end
    -- 新号上限满血满蓝
    if isnewhuman == 0 then
        changeabil(actor, 2 ,"=", maxhp)
        changeabil(actor, 2 ,"=", maxMp)
        --【DEV测试新号礼包-上线删下面开始】
        --【新号礼包：无极金尊符 + 元宝 + 龙猫碎片】
        giveitem(actor, "124#1#1891")
        sethumvar(actor, VarCfg.U_RECYCLE_SLOT_THRESHOLD, 160) -- 自动回收阈值设置为160格
        changemoney(actor, 1, "+", 50000)
        sendmsg(actor, 9, "欢迎进入秋雨江湖！已赠送五色神丹x1")
        sethumvar(actor, VarCfg.U_player_login, 1)
        Message.sendmsgEx(actor, "righttoppanl", "devSetVolume", {isNew = 1})
        -- setbagcell(actor, "=", GameData_cfg['BackpackGridMax']['value'])
        --【DEV测试新号礼包-上线删上面结束】
    elseif isnewhuman == 1 then
        sethumvar(actor, VarCfg.U_player_login, 2)
    end
    
    
    
    if gethumvar(actor,"U47") > 0 then
        addtimerex(actor, 47, 1000, gethumvar(actor,"U47"),"@ontimer47","")
    end
    if gethumvar(actor,"U48") > 0 then
        addtimerex(actor, 48, 1000, gethumvar(actor,"U48"),"@ontimer48","")
    end
    
    -- 玩家身上5s定时器
    addtimerex(actor, 21, 5000, -1,"@ontimer21","")
    
    -- 登录重置变量
    sethumvar(actor, VarCfg.U_lastAttackTime, 0)
    sethumvar(actor, VarCfg.U_lastMonDieTime, 0)
    removePlayerActive(actor)
    
    -- -- 登录设置任务杀怪爆率倍数
    -- local burstrate = abil(actor, 154)  -- 获取属性ID 154的值
    -- killmonburstrate(actor, 10+math.floor(burstrate/100), 3600*24*30)
    -- -- 打怪爆率见 TeamGroupRule.refreshDropRate（loginend / 154变化 / 组队 统一重算）
    
    -- 判断是否开启跨服
    if kuafuconnected() then   -- 跨服连接中
        sethumvar(actor, VarCfg.U_IsKuaFu_State, 1)
    else
        sethumvar(actor, VarCfg.U_IsKuaFu_State, 0)
    end
    
    -- 获取阵营 转职
    local faction = targetinfo(actor, "GOODEVILID")
    local relevel = targetinfo(actor, "RELEVEL")
    local sex = gender(actor)+1           -- 1男2女
    local job = job(actor)                -- 角色职业 1弓手2剑士3弓箭手4骑士5法师6牧师
    -- 阵营大于0 转职大于0 更新模型
    if relevel > 0 then
        for k,v in pairs(Transfer) do
            if v['ClassID'] == job and v['Type'] == faction and v['TransferLV'] == relevel and v['ModeId'] then
                local body,helmet = v['ModeId'][sex][1],v['ModeId'][sex][2]
                sethumvar(actor,VarCfg.U_Role_RELEVEL_helmet,helmet)
                changeappear(actor, 4, helmet)
                break
            end
        end
    end
    
    -- 获取角色ID（尊符按角色保存）
    local roleId = userid(actor)
    local stoptime1 = readcacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini",  "无极金尊符",""..roleId)
    local stoptime2 = readcacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini",  "天启银尊符",""..roleId)
    local stoptime3 = readcacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini",  "玄武赤炼符",""..roleId)
    local curtime = os.time()
    if stoptime1 ~= "" and tonumber(stoptime1) > curtime then
        if hasbuff(actor, 9046) then
            setbufftime(actor, 9046, "=", stoptime1-curtime)
        else
            addbuff(actor, 9046, stoptime1-curtime)
        end
    else
        if hasbuff(actor, 9046) then
            local sytime = buffinfo(actor, "9046_REMAINTIME")
            if sytime and sytime > 0 then
                writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "无极金尊符", "" .. roleId, "" .. (sytime + os.time()))
            end
        else
            delbuff(actor, 9046)
        end
    end
    if stoptime2 ~= "" and tonumber(stoptime2) > curtime then
        if hasbuff(actor, 9047) then
            setbufftime(actor, 9047, "=", stoptime2-curtime)
        else
            addbuff(actor, 9047, stoptime2-curtime)
        end
    else
        if hasbuff(actor, 9047) then
            local sytime = buffinfo(actor, "9047_REMAINTIME")
            if sytime and sytime > 0 then
                writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "天启银尊符", "" .. roleId, "" .. (sytime + os.time()))
            end
        else
            delbuff(actor, 9047)
        end
    end
    if stoptime3 ~= "" and tonumber(stoptime3) > curtime then
        if hasbuff(actor, 9048) then
            setbufftime(actor, 9048, "=", stoptime3-curtime)
        else
            addbuff(actor, 9048, stoptime3-curtime)
        end
    else
        if hasbuff(actor, 9048) then
            local sytime = buffinfo(actor, "9048_REMAINTIME")
            if sytime and sytime > 0 then
                writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "玄武赤炼符", "" .. roleId, "" .. (sytime + os.time()))
            end
        else
            delbuff(actor, 9048)
        end
    end
    
    -- 全服经验加成
    local current_date = os.date("*t")                -- 当前日期表（年/月/日）
    local curtime = os.time()
    local startTime = os.time({
        year = current_date.year, month = current_date.month, day = current_date.day,
        hour = SysConstant['ExperienceBonu']["Value"][1][1],
        min = 0,
        sec = 0
    })
    local stopTime = os.time({
        year = current_date.year, month = current_date.month, day = current_date.day,
        hour = SysConstant['ExperienceBonu']["Value"][1][2],
        min = 59,
        sec = 59
    }) + 1
    if curtime >= startTime and curtime < stopTime then
        addbuff(actor, SysConstant['ExperienceBonu']["Value"][2])
    else
        delbuff(actor, SysConstant['ExperienceBonu']["Value"][2])
    end
    -- 月内周活动 Buff（经验周真实生效，其余仅图标）
    WeeklyActivity.RefreshPlayerBuff(actor)
end  

---跨天登录触发
function resetday(actor)
    
    -- print("跨天登录触发")
    sethumvar(actor,VarCfg.U_Donate_Num,0)  -- 跨天清除门派每日已捐献次数
    sethumvar(actor, VarCfg.U_myFactionWarregistr, 0) -- 跨天清除
    sethumvar(actor, VarCfg.U_ISFactionWarEnter, 0) -- 跨天清除
    sethumvar(actor, VarCfg.U_ISSLZFactionWarEnter, 0) -- 跨天清除
    sethumvar(actor, VarCfg.U_SLZ_RedOrBlur, 0) -- 跨天清除
    sethumvar(actor, VarCfg.U_DayMaxGetWX, 0)
    sethumvar(actor, VarCfg.U_DayMaxDelWX, 0)
    sethumvar(actor, VarCfg.U_WuHuangDayCapBonus, 0)
    sethumvar(actor, VarCfg.U_MonWuXunDayGot, 0)
    sethumvar(actor, VarCfg.U_WuJiPillExpire, 0)
    sethumvar(actor, VarCfg.U_WuJiDayCapBonus, 0)
    sethumvar(actor, VarCfg.U_WuJiKillBonus, 0)
    GameEvent.push(EventCfg.onResetday,actor)
    
    local finishTaskList = gethumvar(actor,VarCfg.T_TaskComplete_data) or ""   -- 已完成任务id {[已完成任务id]=1,........}
    if finishTaskList ~= "" then
        finishTaskList = json2tbl(finishTaskList)
    else
        finishTaskList = {}
    end
    local isCanLoopTask = false
    local beforLoopTaskID = Task_cfg[60000]["task_pre"] or {}
    if beforLoopTaskID and beforLoopTaskID[1] then
        if finishTaskList[""..beforLoopTaskID[1]] and finishTaskList[""..beforLoopTaskID[1]] > 0 then
            isCanLoopTask = true
        end
    else
        isCanLoopTask = true
    end
    --跑环
    local lv = level(actor)
    local TaskProgress_data = json2tbl(gethumvar(actor,VarCfg.T_TaskProgress_data))
    if lv >= tonumber(SysConstant["MIN_LoopTask_LV"].Value) then
        if gethumvar(actor,VarCfg.U_LOOP_TASK_ID) > 0 then
            local looptaskId = gethumvar(actor,VarCfg.U_LOOP_TASK_ID)
            newdeletetask(actor, looptaskId)
            if TaskProgress_data[""..looptaskId] and TaskProgress_data[""..looptaskId].state == 2 then
                if Task_cfg[looptaskId]['task_drop'] then
                    local str = ""
                    for i=1,#Task_cfg[looptaskId]['task_drop'] do
                        local item = Task_cfg[looptaskId]['task_drop'][i]
                        local name = fieldvalue(actor, string.format("%d_%s", item[2], 'Name'))
                        str = str ..name.."#"..item[3].."#3&"
                    end
                    sendmail(actor, 1, "跑环任务奖励", "跑完任务已完成未领取奖励", str, time)
                end
            end
            TaskProgress_data[""..looptaskId] = nil
        end
        sethumvar(actor,VarCfg.U_LOOP_TASK_ID,0)
        if  lv <= tonumber(SysConstant["MAX_LoopTask_LV"].Value) and isCanLoopTask then
            for i=1,#LoopTask do
                if LoopTask[i].Level_Interval[1] <= lv and lv <= LoopTask[i].Level_Interval[2] then
                    sethumvar(actor,VarCfg.U_LOOP_TASK_TIME,LoopTask[i].LoopTask_Num)
                end
            end
            if not TaskProgress_data["60000"] then
                TaskProgress_data["60000"] = { state = 1,count = 0 }
                newpicktask(actor, 60000,0)
            end
            sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))
            -- Message.sendmsgEx(actor, "taskDeliver","OpenPanl",{param1 = TaskProgress_data,param2 = 60000})   -- 更新客户端任务任务进度变量
            Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data})   -- 更新客户端任务任务进度变量
        end
    end
    -- 跨天刷新周 Buff（换周在线玩家也会更新）
    WeeklyActivity.RefreshPlayerBuff(actor)
end


--所有发送给服务端的网络消息触发
function handlerequest(actor, msgid, arg1, arg2, arg3, sMsg)
    -- print("msgid="..msgid)
    if msgid == ssrNetMsgCfg.sync then
        login(actor)
        return
    end
    
    --港风
    if msgid == 21021 then
        local msgdata = json2tbl(sMsg)
        fgpanlData[msgdata.msgid](actor, arg1, arg2, arg3, msgdata)
    end
    
    -- 阵营
    if msgid == 9999 then  --根据客户端传递消息  2025/8/12
        local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
        local Upright = getplayercntbygoodevilid(1, 1)
        local Evil = getplayercntbygoodevilid(2, 1)
        if tonumber(arg1) == 11 then
            settargetinfo(actor, "GOODEVILID",0)
            GameEvent.push(EventCfg.onClearGoodevolid,actor,camp,0)  --清除阵营
            sethumvar(actor,VarCfg.U_Camp_Type,0)
            setrefdata(actor, 1, 0)
        elseif tonumber(arg1) == 12 then
            settargetinfo(actor, "GOODEVILID",1)
            GameEvent.push(EventCfg.onJoinUpright,actor,camp,1)  --加入正派
            sethumvar(actor,VarCfg.U_Camp_Type,1)
            setrefdata(actor, 1, 1)
        elseif tonumber(arg1) == 13 then
            settargetinfo(actor, "GOODEVILID",2)
            GameEvent.push(EventCfg.onJoinEvil,actor,camp,2)  --加入邪派
            sethumvar(actor,VarCfg.U_Camp_Type,2)
            setrefdata(actor, 1, 2)
        elseif tonumber(arg1) == 14 then
            -- 先获取
            local Upright = gethumvar(0, VarCfg.G_Sys_Upright) or 0
            local Evil = gethumvar(0, VarCfg.G_Sys_evil) or 0
            if Upright > Evil then
                settargetinfo(actor, "GOODEVILID",2)
                GameEvent.push(EventCfg.onJoinEvil,actor,camp,2)  --加入邪派
                sethumvar(actor,VarCfg.U_Camp_Type,2)
                setrefdata(actor, 1, 2)
            elseif Evil >= Upright then
                settargetinfo(actor, "GOODEVILID",1)
                GameEvent.push(EventCfg.onJoinUpright,actor,camp,1)  --加入正派
                sethumvar(actor,VarCfg.U_Camp_Type,1)
                setrefdata(actor, 1, 1)
            end
            if gethumvar(actor,VarCfg.U_Camp_State) == 0 then
                sethumvar(actor,VarCfg.U_Camp_State,1)
                Player.giveItemByTable(actor, SysConstant['Reward_JoinZhenYing']['Value'], 1)  -- 随机阵营奖励
            end
        end
        return
    elseif msgid == 9998 then
        -- 获取阵营 转职
        local faction = targetinfo(actor, "GOODEVILID")
        local relevel = targetinfo(actor, "RELEVEL")
        local sex = gender(actor)+1           -- 1男2女
        local job = job(actor)                -- 角色职业 1弓手2剑士3弓箭手4骑士5法师6牧师
        -- 转职大于0 更新模型
        if relevel > 0 then
            for k,v in pairs(Transfer) do
                if v['ClassID'] == job and v['Type'] == faction and v['TransferLV'] == relevel and v['ModeId'] then
                    local body,helmet = v['ModeId'][sex][1],v['ModeId'][sex][2]
                    -- sethumvar(actor,VarCfg.U_Role_RELEVEL_Body,body)
                    sethumvar(actor,VarCfg.U_Role_RELEVEL_helmet,helmet)
                    -- changeappear(actor, 0, body)
                    changeappear(actor, 4, helmet)
                    break
                end
            end
        end
        return
    end
    -- 创建门派：客户端先上报支付方式 1=金币 2=元宝
    if msgid == 97010 then
        local payType = tonumber(arg1) or 0
        if payType == 1 or payType == 2 then
            sethumvar(actor, VarCfg.U_CreateGuildPayType, payType)
        else
            sethumvar(actor, VarCfg.U_CreateGuildPayType, 0)
        end
        return
    end
    
    if msgid == 97004 then
        local page = tonumber(arg1) or 0
        if page >= 1 and page <= 2 then
            local cur = gethumvar(actor, VarCfg.U_NeiGua1_SEL) or 0
            local val = math.floor(2 ^ (page - 1))
            if math.floor(cur / val) % 2 == 1 then
                cur = cur - val
            else
                cur = cur + val
            end
            sethumvar(actor, VarCfg.U_NeiGua1_SEL, cur)
        end
        return
    end
    if msgid == 97005 then
        local op = tonumber(arg1) or 0
        local val = tonumber(arg2) or 0
        if op == 1 then
            local page = val
            if page >= 1 and page <= 2 then
                local cur = gethumvar(actor, VarCfg.U_NeiGua1_SEL) or 0
                local bitv = math.floor(2 ^ (page - 1))
                if math.floor(cur / bitv) % 2 == 1 then
                    cur = cur - bitv
                else
                    cur = cur + bitv
                end
                sethumvar(actor, VarCfg.U_NeiGua1_SEL, cur)
            end
        elseif op == 2 then
            if val < 1 then val = 1 end
            if val > 120 then val = 120 end
            sethumvar(actor, VarCfg.U_Revive_AutoDelaySec, val)
        elseif op == 3 then
            if val < 1 then val = 1 end
            if val > 999 then val = 999 end
            sethumvar(actor, VarCfg.U_Revive_DailyDieLimit, val)
        elseif op == 4 then
            local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
            if math.floor(cur / 1) % 2 == 1 then
                cur = cur - 1
            else
                cur = cur + 1
            end
            sethumvar(actor, VarCfg.U_Revive_ExtraFlags, cur)
        elseif op == 5 then
            local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
            if math.floor(cur / 2) % 2 == 1 then
                cur = cur - 2
            else
                cur = cur + 2
            end
            sethumvar(actor, VarCfg.U_Revive_ExtraFlags, cur)
        elseif op == 6 then
            if val < 1 then val = 1 end
            if val > 120 then val = 120 end
            sethumvar(actor, VarCfg.U_Revive_TuLingDelaySec, val)
        elseif op == 7 then
            if val < 1 then val = 1 end
            if val > 30 then val = 30 end
            sethumvar(actor, VarCfg.U_Revive_TuLingSlot, val)
        elseif op == 8 then
            local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
            if math.floor(cur / 4) % 2 == 1 then
                cur = cur - 4
            else
                cur = cur + 4
            end
            sethumvar(actor, VarCfg.U_Revive_ExtraFlags, cur)
        end
        return
    end
    -- print(type(sMsg))
    -- dump((sMsg))
    if msgid == 97006 then
        local val = 0
        if (tonumber(arg1) or 0) == 1 then
            val = 1
        end
        sethumvar(actor, VarCfg.U_Team_FriendPass, val)
        return
    end
    if msgid == 97007 then
        if AutoBuyMedicine and AutoBuyMedicine.onSetThreshold then
            AutoBuyMedicine.onSetThreshold(actor, arg1, arg2)
        end
        return
    end
    if msgid == 97008 then
        if AutoBuyMedicine and AutoBuyMedicine.onSetType then
            AutoBuyMedicine.onSetType(actor, arg1, arg2)
        end
        return
    end
    if msgid == 97009 then
        if AutoBuyMedicine and AutoBuyMedicine.onPillMsg then
            AutoBuyMedicine.onPillMsg(actor, arg1, arg2)
        end
        return
    end
    local result, errinfo = pcall(Message.dispatch, actor, msgid, arg1, arg2, arg3, sMsg)
    if not result then
        local msgName = ssrNetMsgCfg[msgid]
        local err = "网络消息派发错误：消息ID=" .. msgid .. "  消息Name=" .. msgName .. "   "
        print(err)
        print(errinfo)
    end
end

-- 获取全服正邪阵营人数触发
function g_playercntforgoodevilid(actor, count, goodEvilid, minLevel)
    -- print("正邪阵营人数：", actor, count, goodEvilid, minLevel)
    if goodEvilid == 1 then
        sethumvar(0, VarCfg.G_Sys_Upright, count)
    elseif goodEvilid == 2 then
        sethumvar(0, VarCfg.G_Sys_evil, count)
    end
end
--机器人脚本每小时触发函数
function runeveryhour(actor)
    GameEvent.push(EventCfg.runEveryHour,actor)
end

function OnSkillCheck(actor, skillid, level)
    -- print("OnSkillCheck1",type(actor),type(skillid),type(level))
    -- print("OnSkillCheck2",actor, skillid, level)
end

function sellitemok(actor, rewardList)
    local addPct = 0
    -- 检测是否有 无极金尊符 出售加成
    if hasbuff(actor,9046) then
        addPct = addPct + 20
    end
    -- 检测是否有 天启银尊符 出售加成
    if hasbuff(actor,9047) then
        addPct = addPct + 20
    end
    -- 无金符：引擎已按 Price 发银两(1)，这里把 1 全部换成绑定金币(4)
    if not getJinFu(actor) then
        for k, v in pairs(rewardList) do
            if tonumber(k) == 1 then
                local base = tonumber(v) or 0
                local bonus = math.ceil(base * addPct / 100)
                if bonus > 0 then
                    changemoney(actor, 1, "+", bonus)
                end
                local sum = base + bonus
                if sum > 0 then
                    changemoney(actor, 1, "-", sum)
                    changemoney(actor, 4, "+", sum)
                end
            end
        end
        return false
    end
    for k,v in pairs(rewardList) do
        changemoney(actor, k, "+", math.ceil(v*addPct/100))
    end
    return false
end
-- ========== 百宝阁：绑定元宝购买 -> 道具规则 1887 ==========
local Store_cfg_bb = require("Envir/QuestDiary/game_config/Store.lua")
local BAOBAOGE_BIND_YB_RULE = 1891
local BAOBAOGE_PAGE = { [1]=1, [2]=1, [3]=1, [4]=1, [65]=1, [66]=1 }
local _bbBindYbLeft = {}    -- 待打 1887 的件数
local _bbBindYbSpent = {}   -- 本次是否扣过绑定元宝(5)
local _bbPendingObjs = {}   -- 待打 1887 的物品对象
local _bbShopTplId = {}     -- prepare 时记下商品模板 id
local _bbShopNum = {}       -- prepare 时记下购买数量
local _bbGiveBindSkip = {}  -- giveitem 再进包时跳过百宝阁打绑

local function bbShopKey(actor)
    return tostring(userid(actor) or actor)
end

local function bbFindStoreRow(param)
    local n = tonumber(param)
    if n and Store_cfg_bb[n] then
        return Store_cfg_bb[n]
    end
    local p = tostring(param or "")
    for _, row in pairs(Store_cfg_bb) do
        if tostring(row.ID) == p then
            return row
        end
        if row.RequestID and tostring(row.RequestID) == p then
            return row
        end
        if tostring(row.Itemid) == p then
            return row
        end
    end
    return nil
end

local function bbCostHasBindYb(costtype)
    local s = tostring(costtype or "")
    if s == "" then
        return false
    end
    for part in string.gmatch(s, "[^#]+") do
        if tonumber(part) == 5 then
            return true
        end
    end
    return false
end

local function bbIsBaobaogeRow(row)
    if not row then
        return false
    end
    return BAOBAOGE_PAGE[tonumber(row.BtLeafType)] == 1
end

local function bbClearBindYbBuy(actor)
    local key = bbShopKey(actor)
    _bbBindYbLeft[key] = nil
    _bbBindYbSpent[key] = nil
    _bbPendingObjs[key] = nil
    _bbShopTplId[key] = nil
    _bbShopNum[key] = nil
end

function prepareBaobaogeBindYbBuy(actor, requestID, count)
    sendmsg(actor, 9, "[D1]prepare id=" .. tostring(requestID))
    bbClearBindYbBuy(actor)
    local row = bbFindStoreRow(requestID)
    if not row or not bbIsBaobaogeRow(row) or not bbCostHasBindYb(row.Costtype) then
        return
    end
    local n = tonumber(count) or 1
    if n < 1 then
        n = 1
    end
    local key = bbShopKey(actor)
    _bbShopTplId[key] = tonumber(row.Itemid) or 0
    _bbShopNum[key] = n
    _bbBindYbLeft[key] = n
end

function markBaobaogeBindYbSpent(actor, spent5)
    local key = bbShopKey(actor)
    _bbBindYbSpent[key] = (_bbBindYbSpent[key] or 0) + (tonumber(spent5) or 0)
end

function commitBaobaogeBindYb1887(actor, shopItemId, shopNum)
    local key = bbShopKey(actor)
    if not (_bbBindYbSpent[key] and _bbBindYbSpent[key] > 0) then
        return
    end
    local rule = BAOBAOGE_BIND_YB_RULE
    local ok = 0
    local list = _bbPendingObjs[key]
    if list and #list > 0 then
        for i = 1, #list do
            local makeindex = list[i]
            if makeindex then
                linkitembymakeindex(actor, makeindex)
                local obj = itemobjbymakeindex(actor, makeindex)
                if obj then
                    setitembindstate(actor, obj, rule)
                    updateitemtoclient(actor, obj)
                    ok = ok + 1
                end
            end
        end
    end
    if ok <= 0 then
        local tplId = tonumber(shopItemId) or tonumber(_bbShopTplId[key]) or 0
        local needNum = tonumber(shopNum) or tonumber(_bbShopNum[key]) or 1
        if tplId > 100 and needNum > 0 then
            local bag = getbagitems(actor) or {}
            for i = #bag, 1, -1 do
                if ok >= needNum then
                    break
                end
                local mi = bag[i]
                linkitembymakeindex(actor, mi)
                local obj = itemobjbymakeindex(actor, mi)
                if obj and tonumber(getiteminfo(obj, "INDEX")) == tplId then
                    setitembindstate(actor, obj, rule)
                    updateitemtoclient(actor, obj)
                    ok = ok + 1
                end
            end
        end
    end
    if ok > 0 then
        sendmsg(actor, 9, "[D11]commit打绑 ok=" .. tostring(ok))
        refreshbag(actor)
        bbClearBindYbBuy(actor)
    end
    -- ok=0 时不清理，留给 addbag(D10) 或下次 commit
end

function queueBaobaogeBindYbPending(actor, onlyid, itemid)
    local key = bbShopKey(actor)
    local left = _bbBindYbLeft[key]
    if not left or left < 1 then
        return
    end
    local iid = tonumber(itemid) or 0
    if iid <= 100 or not onlyid then
        return
    end
    local list = _bbPendingObjs[key]
    if not list then
        list = {}
        _bbPendingObjs[key] = list
    end
    list[#list + 1] = onlyid
    left = left - 1
    if left <= 0 then
        _bbBindYbLeft[key] = nil
    else
        _bbBindYbLeft[key] = left
    end
    -- 只入队，不 commit
end
-- ========== 百宝阁：绑定元宝购买 -> 道具规则 1887 END ==========

local TaskBuyItemList = {
    ["185"] = "幸运符",
    ["311"] = "守护符",
}
--商城购买触发
function buyshopitem(actor, itemid,name,price,num)
    GameEvent.push(EventCfg.buyshopitem,actor,itemid,name,price,num)
    commitBaobaogeBindYb1887(actor, itemid, num)
end
function canbuyshopitem(actor, requestID, price, count)
    sendmsg(actor, 9, "[D0]canbuy id=" .. tostring(requestID) .. " cnt=" .. tostring(count))
    if PkPunish and not PkPunish.checkBuyShop(actor) then
        return false
    end
    -- 百宝阁绑定元宝购买：购买前登记待打绑数量
    prepareBaobaogeBindYbBuy(actor, requestID, count)
    if TaskBuyItemList[requestID] then
        local taskBuyItem = gethumvar(actor,VarCfg.T_TaskBuyItemNum) or ""
        if taskBuyItem == "" then
            taskBuyItem = {}
        else
            taskBuyItem = json2tbl(taskBuyItem)
        end
        taskBuyItem[requestID] = (taskBuyItem[requestID] or 0) + count
        sethumvar(actor,VarCfg.T_TaskBuyItemNum,tbl2json(taskBuyItem))
    end
    return true
end

-- 聊天触发
function triggerchat(actor,sMsg,chat,target,time)
    -- -- 【临时测试·测完删除】聊天设善恶：@pk100 / @pk15000 / @pk0
    -- if type(sMsg) == "string" and string.sub(sMsg, 1, 3) == "@pk112233" then
    --     local value = tonumber(string.match(sMsg, "%d+")) or 0
    --     changepkpoint(actor, "=", value)
    --     sendmsg(actor, 9, "测试PK已设为:" .. tostring(targetinfo(actor, "PKPOINT") or 0))
    --     return false
    -- end
        -- 【临时测试·排行榜奖励·测完整段注释或删除】
        -- if type(sMsg) == "string" and string.sub(sMsg, 1, 3) == "@rr" then
        --     if not RankReward then
        --         sendmsg(actor, 9, "[RR]RankReward未加载,请确认init.lua已require")
        --         return false
        --     end
        --     if sMsg == "@rr" or sMsg == "@rrhelp" then
        --         sendmsg(actor, 9, "[RR]@rr0清数据 @rr1定格 @rr2发奖 @rrq刷新")
        --     elseif sMsg == "@rr0" then
        --         sethumvar(0, VarCfg.A_RankReward_SnapData, "")
        --         sethumvar(0, VarCfg.A_RankReward_SnapDate, "")
        --         sethumvar(0, VarCfg.G_RankReward_SnapDone, 0)
        --         sethumvar(0, VarCfg.G_RankReward_MailDone, 0)
        --         RankReward.querySnap(actor)
        --         sendmsg(actor, 9, "[RR]已清空定格/发奖数据")
        --     elseif sMsg == "@rr1" then
        --         sethumvar(0, VarCfg.G_RankReward_SnapDone, 0)
        --         RankReward.takeSnapshot(actor)
        --         RankReward.querySnap(actor)
        --         sendmsg(actor, 9, "[RR]已定格,请关闭重开排行榜")
        --     elseif sMsg == "@rr2" then
        --         RankReward.sendDailyReward(actor)
        --         RankReward.querySnap(actor)
        --         sendmsg(actor, 9, "[RR]已发奖,请关闭重开排行榜")
        --     elseif sMsg == "@rrq" then
        --         RankReward.querySnap(actor)
        --         sendmsg(actor, 9, "[RR]已推送快照")
        --     else
        --         sendmsg(actor, 9, "[RR]未知指令,发 @rr 看帮助")
        --     end
        --     return false
        -- end
     -- 【临时测试·排行榜奖励·测完整段注释或删除】
    
    -- 掉落概率 1个人杀10000怪    (10000-8000)*2.2=4400   4400/15000=0.29333333333333333  7000*2.2
    -- 掉落概率 10个人杀10000怪    (10000-8000)*4= 8000   8000/15000=0.5333333333333333
    -- 掉落总概率  15000
    -- math.random(1,15000) <= 掉落概率   掉落
    -- if sMsg=='1' then
    --     sendmail(actor, 1, "系统奖励", "你好，这是邮件内容","金疮药（小）#10#3&人参#1#3",6000)
    -- elseif sMsg == '2' then
    --     local aaa = gettitlelist(actor)
    -- elseif sMsg == '21' then
    --     confertitle(actor, 420001)   -- 增加称号
    --     activetitle(actor, 420001)   -- 穿戴称号
    --     confertitle(actor, 420002)   -- 增加称号
    --     activetitle(actor, 420002)   -- 穿戴称号
    --     sethumvar(actor,"U74",1)
    --     settargetinfo(actor, "GOODEVILID",1)
    -- elseif sMsg == '22' then
    --     screffects(actor, 0, 5614,  500107, 300, 300, 1, 0, 1)
    -- elseif sMsg == '3' then
    --     Message.sendmsgEx(actor, "XSCommonDialog","Open",{['param1']= "KuaFuFactionWar",['param2']= "getNearestBirthPoint",['time']= 10,
    --     ['title']="胜利方",['font']="跨服势力战结束，现在可以退出跨服势力战演武场，是否立刻推迟？奖励将在活动结束1分钟后发放！",
    --     ['ItemList'] = {{1307,1},{1308,2},{1309,3}}
    --     })
    -- elseif sMsg == '30' then
    --      sendattackshowmode(actor,'21')
    --      sethumattackmode(actor,21, 0)
    --      attackmode(actor, 1001, 1, 0) -- faction 相同友方  不同敌方
    --      attackmode(actor, 1001, 2, 0) -- faction 相同友方  不同敌方
    -- elseif sMsg == '31' then
    --      sendattackshowmode(actor,'21')
    --      sethumattackmode(actor,21, 0)
    --      attackmode(actor, 1001, 1, 1) -- faction 相同友方  不同敌方
    -- elseif sMsg == '32' then
    --      sendattackshowmode(actor,'21')
    --      sethumattackmode(actor,21, 0)
    --      attackmode(actor, 1001, 2, 1) -- faction 不同友方  相同敌方
    -- elseif sMsg == '4' then
    --    local t =  json2tbl(gethumvar(actor,VarCfg.T_PetPay_Data)) or {}
    --    for k,v in pairs(t) do
    --         print(v.mark,"变量存储宠物mark")
    --    end
    --    local syspetinfo = getpetlist(actor) or {}
    --    for k,v in pairs(syspetinfo) do
    --         print(v,"系统获取宠物mark")
    --    end
    -- elseif sMsg == '5' then
    --     local petMark = addpet(actor, 10015)
    --     recallpet(actor, petMark)
    -- elseif string.find(sMsg, "U") then
    --     local tab = Strsplit(sMsg,"#")
    --     local id = tonumber(string.match(tab[1], "%d+")) or 0
    --     sethumvar(actor,"U"..id,tab[2])
    -- elseif string.find(sMsg, "T") then
    --     local tab = Strsplit(sMsg,"#")
    --     local id = tonumber(string.match(tab[1], "%d+")) or 0
    --     sethumvar(actor,"T"..id,tab[2])
    -- elseif string.find(sMsg, "A") then
    --     local tab = Strsplit(sMsg,"#")
    --     local id = tonumber(string.match(tab[1], "%d+")) or 0
    --     sethumvar(0,"A"..id,tab[2])
    -- elseif string.find(sMsg, "G") then
    --     local tab = Strsplit(sMsg,"#")
    --     local id = tonumber(string.match(tab[1], "%d+")) or 0
    --     sethumvar(0,"G"..id,tab[2])
    -- elseif string.find(sMsg, "强化") then
    --     local lv = tonumber(string.match(sMsg, "%d+")) or 0
    --     -- print("强化等级", lv)
    --     -- changeitemaddvalue(actor, -1, 0, "=", nextlv)
    --     local itemobj = bodyiteminfo(actor, '0_OBJ') or 0
    --     -- print("强化对象", itemobj)
    --     changeitemaddvalue(actor, itemobj, 0, "=", lv)
    --     updateitemtoclient(actor, itemobj)
    --     local qhlv = tonumber(getiteminfo(itemobj, "INTVALUE0"))
    --     -- print("强化等级", qhlv)
    --     EquipDuanZao.showWeaponEffect(actor, itemobj)
    --     -- print('name', type(bodyiteminfo(actor, '0_OBJ')))
    -- elseif string.find(sMsg, "任务") then
    --     local taskID = tonumber(string.match(sMsg, "%d+")) or 0
    --     local TaskProgress_data = {}
    --     TaskProgress_data[""..taskID] = {state = 1,count = 0}
    --     newpicktask(actor, taskID)
    --     -- print("接取任务",taskID)
    --     sethumvar(actor,VarCfg.T_TaskProgress_data,tbl2json(TaskProgress_data))  -- 当前已接取任务列表
    --     Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data,param2 = taskID})
    -- elseif string.find(sMsg, "pk") then
    --     local value = tonumber(string.match(sMsg, "%d+")) or 0
    --     changepkpoint(actor, "=", value)
    -- elseif string.find(sMsg, "披风合成") then
    --     local lv = tonumber(string.match(sMsg, "%d+")) or 0
    --     local itemobj = bodyiteminfo(actor, '13_OBJ') or 0
    --     setinlay(actor, itemobj, 0, "+", 1398, 1, true)
    -- elseif sMsg == '7' then
    --     seticonid(actor, 0, 1)
    -- end 
    
    -- if string.find(sMsg, "武勋1") then
    --     changescriptappear(actor, 12, 500170)  -- 武勋特效 胸部
    -- elseif string.find(sMsg, "武勋2") then
    --     changescriptappear(actor, 13, 500170)  -- 武勋特效 头部
    -- elseif string.find(sMsg, "武勋3") then
    --     changescriptappear(actor, 14, 500170)  -- 武勋特效 翅膀
    -- end
    
    local level=level(actor)
    -- if level< 10 then
    --     sendmsg(actor, 9, "等级达到10级即可发言")
    --     return false
    -- end
    GameEvent.push(EventCfg.onTriggerChat, actor, sMsg, chat, target)
    if sMsg == "zbmb123" then
        return false
    end
    return true
end
-- 无金符：元宝(2)进包转绑定元宝(5)；充值保留在(2) 用此表防二次转换
local _rechargeYbKeep = {}
-- 引擎先于 recharge() 发货时 moneychange 误转绑定的数量（只扣这部分）
local _rechargeYbLateConvert = {}

local RechargeCfg = require("Envir/QuestDiary/game_config/Recharge.lua")

local function sumYbFromGoodsStr(goodsStr)
    local total = 0
    if not goodsStr or goodsStr == "" then
        return total
    end
    for part in string.gmatch(goodsStr, "[^&]+") do
        local mid, cnt = string.match(part, "^(%d+)#(%d+)$")
        if tonumber(mid) == 2 then
            total = total + (tonumber(cnt) or 0)
        end
    end
    return total
end

local function getRechargeKeepYuanbao(actor, id, moneyID, rmbMoney)
    if tonumber(moneyID) ~= 2 then
        return 0
    end
    local total = 0
    local cfg = RechargeCfg[tonumber(id)]
    if cfg then
        total = sumYbFromGoodsStr(cfg.Goods) + sumYbFromGoodsStr(cfg.AddedGoods)
    end
    -- 金符直购：可能不在 Recharge 表，引擎常按 RMB*10 发元宝
    if total <= 0 and getint(actor, "金符订单号") == 1 then
        total = (tonumber(rmbMoney) or 0) * 10
    end
    return total
end

-- 无金符充值：先登记保留额度，再处理已误转绑定的部分
local function prepareRechargeYuanbao(actor, id, moneyID, rmbMoney)
    if getJinFu(actor) then
        return
    end
    local keep = getRechargeKeepYuanbao(actor, id, moneyID, rmbMoney)
    if keep <= 0 then
        return
    end
    local key = tostring(userid(actor) or actor)
    _rechargeYbKeep[key] = (_rechargeYbKeep[key] or 0) + keep
    -- 只恢复 moneychange 在没登记 keep 时误转的那部分，不碰玩家原有绑定元宝
    local late = _rechargeYbLateConvert[key] or 0
    local move = keep
    if move > late then
        move = late
    end
    if move > 0 then
        _rechargeYbLateConvert[key] = late - move
        if _rechargeYbLateConvert[key] <= 0 then
            _rechargeYbLateConvert[key] = nil
        end
        changemoney(actor, 5, "-", move)
        changemoney(actor, 2, "+", move)
    end
end
function markRechargeYbKeep(actor, amount)
    local amt = tonumber(amount) or 0
    if amt <= 0 or not actor then
        return
    end
    if getJinFu(actor) then
        return
    end
    local key = tostring(userid(actor) or actor)
    _rechargeYbKeep[key] = (_rechargeYbKeep[key] or 0) + amt
end

-- 货币改变时触发 玩家对象ID 货币道具表ID 改变前数量
function moneychange(actor, moneyID, lastCount)
    --print("moneyID="..moneyID)
-- 无金符：元宝(2)增加 -> 绑定元宝(5)；充值保留见 _rechargeYbKeep
if moneyID == 2 and actor and isplayer(actor) and not getJinFu(actor) then
    local nowCount = money(actor, 2) or 0
    local gained = nowCount - (tonumber(lastCount) or 0)
    if gained > 0 then
        local key = tostring(userid(actor) or actor)
        local keep = 0
        if _rechargeYbKeep[key] and _rechargeYbKeep[key] > 0 then
            keep = gained
            if keep > _rechargeYbKeep[key] then
                keep = _rechargeYbKeep[key]
            end
            _rechargeYbKeep[key] = _rechargeYbKeep[key] - keep
            if _rechargeYbKeep[key] <= 0 then
                _rechargeYbKeep[key] = nil
            end
        end
        local conv = gained - keep
        if conv > 0 then
            changemoney(actor, 2, "-", conv)
            changemoney(actor, 5, "+", conv)
            _rechargeYbLateConvert[key] = (_rechargeYbLateConvert[key] or 0) + conv
        end
    end
end
-- 百宝阁购买：记录本次是否扣了绑定元宝(5)
if moneyID == 5 and actor and isplayer(actor) then
    local now5 = money(actor, 5) or 0
    local spent5 = (tonumber(lastCount) or 0) - now5
    if spent5 > 0 then
        sendmsg(actor, 9, "[D8]扣绑定元宝5 spent=" .. tostring(spent5))
        markBaobaogeBindYbSpent(actor, spent5)
    end
end
    if moneyID == 19 then -- 气功点
        GameEvent.push(EventCfg.onChangeQGD, actor, moneyID, lastCount)
    elseif moneyID == 8 then -- 武勋点
        GameEvent.push(EventCfg.onChangeWuXun, actor, moneyID, lastCount)
    else
        GameEvent.push(EventCfg.onChangeMoney, actor, moneyID, lastCount)
    end
end
function clicknpc(actor, npcid)
    GameEvent.push(EventCfg.onClicknpc,actor,npcid)
end

local _NoTakePos = {            -- 禁止脱下位
-- [13]  = 1,                  -- 披风
-- [26]  = 1,                  -- 幻武
-- [25]  = 1,                  -- 头饰
}
--人物脱下任意装备触发
function takeoffex(actor, itemObj, pos, itemname, itemid)
    GameEvent.push(EventCfg.onTakeOffEx, actor, itemObj, pos, itemname, itemid)
end
--人物脱下任意装备触发
function takeoffbeforeex(actor, itemObj, pos)
    if _NoTakePos[pos] then
        -- sendmsg(actor, 9, "禁止脱下")
        return false
    end
    GameEvent.push(EventCfg.onTakebeforeex, actor, itemObj, pos)
end
--人物穿装备触发
function takeonex(actor, itemObj, pos, itemname, itemid)
    GameEvent.push(EventCfg.onTakeOnEx, actor, itemObj, pos, itemname, itemid)
end

-- 穿戴任意装备前触发
function takeonbeforeex(actor, itemObj, pos)
    GameEvent.push(EventCfg.onTakeonbeforeex, actor, itemObj, pos)
    if pos == 29 then
        return false
    end
end

-- 丢弃/交易放物品前
function dropitemfrontex(actor, itemObj, itemId)
    if PromoTradeLimit.isBlockAccount(actor) then
        return PromoTradeLimit.block(actor, "trade_put")
    end
    local dealPeer = PromoTradeLimit.getDealPartner(actor)
    if dealPeer and PromoTradeLimit.isBlockAccount(dealPeer) then
        return PromoTradeLimit.block(actor, "peer")
    end
    if not getJinFu(actor) then
        sendmsg(actor, 9, "未使用无极金尊符,无法丢弃或交易!")
        return false
    end
end


-- 是否正在进行摆摊主线（任务10041，进行中才放行）
local function hasStallTutorialQuest(actor)
    local raw = gethumvar(actor, VarCfg.T_TaskProgress_data) or ""
    if raw == "" then
        return false
    end
    local data = json2tbl(raw)
    if not data or not data["10041"] then
        return false
    end
    return tonumber(data["10041"].state) == 1
end

---@return boolean 是否允许摆摊
function canstallitem(actor, itemid, makeIndex, moneyId, price, num)
    if PromoTradeLimit.isBlockAccount(actor) then
        return PromoTradeLimit.block(actor, "stall")
    end
    -- 无金符也可摆摊（绑定经济测试，暂开放）
    -- if not getJinFu(actor) and not hasStallTutorialQuest(actor) then
    --     sendmsg(actor, 9, "未使用无极金尊符,无法摆摊!")
    --     return false
    -- end
    GameEvent.push(EventCfg.StallItem, actor, itemid, makeIndex, moneyId, price, num)
    return true
end

-- 面对面交易前
function dealbefore(actor, target)
    if not PromoTradeLimit.checkFaceDeal(actor, target) then
        return PromoTradeLimit.blockFaceDeal(actor, target)
    end
        -- 无金符也可摆摊（绑定经济测试，暂开放）
    -- if not getJinFu(actor) then
    --     sendmsg(actor, 9, "你未使用无极金尊符,无法交易!")
    --     return false
    -- end
    local peer = target
    if (not peer or peer == 0) and actor then
        peer = PromoTradeLimit.getDealPartner(actor)
    end
    if peer and tonumber(peer) and tonumber(peer) > 0 and isplayer(peer) then
        if not getJinFu(peer) then
            sendmsg(actor, 9, "对方未使用无极金尊符,无法交易!")
            return false
        end
    end
end
-- 摆摊购买前触发
function stallbuybefore(actor, itemId, itemObj, moneyId, price, num)
    if PromoTradeLimit.checkStallBuy(actor, nil) == false then
        return PromoTradeLimit.block(actor, "buy")
    end
    -- if not getJinFu(actor) then
    --     sendmsg(actor, 9, "未使用无极金尊符,无法购买摆摊物品!")
    --     return false
    -- end
end

-- 摆摊购买触发（seller 为摊主）
function stallbuyitem(actor, idx, makeIndex, moneyId, price, num, seller)
    if not PromoTradeLimit.checkStallBuy(actor, seller) then
        return PromoTradeLimit.block(actor, "stall_buy")
    end
end



--物品进背包触发
function addbag(actor, makeindex, itemid, count)
    if (tonumber(itemid) or 0) > 100 then
        sendmsg(actor, 9, "[D10]addbag id=" .. tostring(itemid))
    end
    GameEvent.push(EventCfg.onAddBag, actor, makeindex, itemid)
    tryAutoRecycleByBagSpace(actor)
    local key = bbShopKey(actor)
    -- giveitem 再进包时跳过，避免死循环
    if _bbGiveBindSkip[key] then
        _bbGiveBindSkip[key] = nil
        return
    end
    local spent = _bbBindYbSpent[key] or 0
    if spent <= 0 then
        return
    end
    local iid = tonumber(itemid) or 0
    if iid <= 100 then
        return
    end
    local cnt = tonumber(count) or 1
    if cnt < 1 then
        cnt = 1
    end
    -- 删掉引擎刚给的非绑货，改用 giveitem 发绑定货（本工程验证能出锁）
    if delitembymakeindex(actor, makeindex, cnt) then
        _bbGiveBindSkip[key] = true
        giveitem(actor, tostring(iid) .. "#" .. cnt .. "#" .. BAOBAOGE_BIND_YB_RULE)
        bbClearBindYbBuy(actor)
        sendmsg(actor, 9, "[D11]giveitem打绑 id=" .. tostring(iid))
    else
        sendmsg(actor, 9, "[D16]删物品失败 mi=" .. tostring(makeindex))
    end
end
--物品进背包前触发
function beforeaddbag(actor, itemObj, itemid)
    if (tonumber(itemid) or 0) > 100 then
        sendmsg(actor, 9, "[D7]beforeaddbag id=" .. tostring(itemid))
    end
    local key = bbShopKey(actor)
if (_bbBindYbSpent[key] or 0) > 0 then
    _bbShopTplId[key] = tonumber(itemid) or 0
end
    -- 无金符：非货币类物品进背包一律绑 1891
    if not getJinFu(actor) then
        local iid = tonumber(itemid) or 0
        if iid > 100 and itemObj then
            setitembindstate(actor, itemObj, 1891)
        end
    end
    -- 百宝阁：本次购买实际扣了绑定元宝(5) -> 1887（覆盖上面 1891）
    queueBaobaogeBindYbPending(actor, itemObj, itemid)
    GameEvent.push(EventCfg.onBeforeAddBag, actor, itemObj, itemid)
end

-- 禁止组队地图
local NoGroupMap = {
    ['10001'] = 1,  -- 跨服势力战
}

--创建队伍前触发
-- 创建队伍前触发
function startgroup(actor)
    local curmapid = targetinfo(actor, "NEWMAP")
    if NoGroupMap[curmapid] then
        sendmsg(actor, 9, "该地图禁止组队")
        return false
    end
    -- 空壳队先清；仍有效则提示已在队伍，禁止重复创建
    if TeamGroupRule and TeamGroupRule.clearOrphanGroup then
        TeamGroupRule.clearOrphanGroup(actor)
    end
    local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
    if gid > 0 then
        sendmsg(actor, 9, "您已在队伍中，请先离开队伍再创建")
        return false
    end
    GameEvent.push(EventCfg.onStartGroup, actor)
end

--创建队伍触发
function groupcreate(actor, roleName)
    GameEvent.push(EventCfg.onGroupCreate, actor, roleName)
end

--离开队伍前触发 	
function exitmygroup(actor)
    GameEvent.push(EventCfg.onStartGroup, actor)
end

--创建队伍触发
function groupcreate(actor, roleName)
    GameEvent.push(EventCfg.onGroupCreate, actor, roleName)
end

--离开队伍前触发 	
function exitmygroup(actor)
    sethumvar(actor, VarCfg.U_Team_FriendPass, 0)
    local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
    GameEvent.push(EventCfg.onExitMyGroup, actor)
    if TeamGroupRule then
        TeamGroupRule.refreshDropRate(actor)
        if gid > 0 then
            TeamGroupRule.refreshGroupDropRates(gid)
        end
    end
end

--离开队伍时触发 	
function leavegroup(actor)
    sethumvar(actor, VarCfg.U_Team_FriendPass, 0)
    local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
    GameEvent.push(EventCfg.onLeaveGroup, actor)
    TeamGroupRule.refreshDropRate(actor)
    if gid > 0 then
        TeamGroupRule.refreshGroupDropRates(gid)
    end
end

--踢出队伍前触发  actor 队长玩家对象ID 被踢玩家名字
function groupdelmember(actor, targetName)
    GameEvent.push(EventCfg.onGroupDelMember, actor, targetName)
end
local function isApplicantFriendOfLeader(leader, applicant)
    local friendList = getallfriendid(leader) or {}
    local aid = tonumber(applicant) or applicant
    for i = 1, #friendList do
        if tonumber(friendList[i]) == aid then
            return true
        end
    end
    return false
end

local function isTeamLeaderFriendPass(leader)
    return tonumber(gethumvar(leader, VarCfg.U_Team_FriendPass) or 0) == 1
end
local function getTeamLevelSpread(groupId)
    local gid = tonumber(groupId) or 0
    if gid <= 0 then
        return 0
    end
    local memberStr = groupinfo(gid .. "_5")
    if not memberStr or memberStr == "" then
        return 0
    end
    local tab = string.split(memberStr, "#")
    local minLv, maxLv = 999999, 0
    local onlineCnt = 0
    for i = 1, #tab do
        local uid = tonumber(tab[i])
        if uid and uid > 0 then
            -- 只算在线真实等级；离线/读不到等级绝不按 0 级参与比差
            local lv = currabil(uid, 0)
            if lv ~= nil and lv >= 1 then
                onlineCnt = onlineCnt + 1
                if lv < minLv then minLv = lv end
                if lv > maxLv then maxLv = lv end
            end
        end
    end
    -- 在线有效不足2人：不判超差（避免掉线坑位误踢）
    if onlineCnt < 2 then
        return 0
    end
    if minLv > maxLv then
        return 0
    end
    return maxLv - minLv
end

--邀请组队前触发  target 被邀请玩家对象ID
function invitegroup(actor, target)
    local lvA = currabil(actor, 0) or 0
    local lvB = currabil(target, 0) or 0
    local diff = lvA - lvB
    if diff > 21 or diff < -21 then
        sendmsg(actor, 9, "等级差距超过21级，无法组队")
        return false
    end
    if TeamGroupRule and not TeamGroupRule.isGoldenTalismanPairOk(actor, target) then
        TeamGroupRule.tipGoldenTalismanBlocked(actor)
        return false
    end
    local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
    if gid <= 0 then
        gid = tonumber(targetinfo(target, "GROUPID")) or 0
    end
    if gid > 0 then
        local blocked, reason = TeamGroupRule.wouldExceedJobLimit(gid, target)
        if blocked then
            TeamGroupRule.tipJoinBlocked(actor, reason)
            return false
        end
    end
    GameEvent.push(EventCfg.onInviteGroup, actor, target)
end

--申请加入队伍前触发
function groupuseraddmember(actor, target)
    local lvA = currabil(actor, 0) or 0
    local lvB = currabil(target, 0) or 0
    local diff = lvA - lvB
    if diff > 21 or diff < -21 then
        sendmsg(actor, 9, "等级差距超过21级，无法组队")
        return false
    end
    if TeamGroupRule and not TeamGroupRule.isGoldenTalismanPairOk(actor, target) then
        TeamGroupRule.tipGoldenTalismanBlocked(actor)
        return false
    end
    local gid = tonumber(targetinfo(target, "GROUPID")) or 0
    if gid > 0 then
        local blocked, reason = TeamGroupRule.wouldExceedJobLimit(gid, actor)
        if blocked then
            TeamGroupRule.tipJoinBlocked(actor, reason)
            return false
        end
    end
    if isTeamLeaderFriendPass(target) and isApplicantFriendOfLeader(target, actor) then
        joingroup(actor, target, 1)
        return false
    end
    GameEvent.push(EventCfg.onGroupUserAddMember, actor, target)
end

--加入队伍触发 添加组队成员触发 	targetName 被邀请的玩家名字
function groupaddmember(actor, targetName)
    GameEvent.push(EventCfg.onGroupAddMember, actor, targetName)
    local gid = tonumber(targetinfo(actor, "GROUPID")) or 0
    if gid > 0 then
        TeamGroupRule.refreshGroupDropRates(gid)
    end
end

--组队杀怪触发
function groupkillmon(actor)
    GameEvent.push(EventCfg.onGroupKillMon, actor)
end

-- 穿戴称号触发
function clienttakontitle(actor, titleEquip)
    GameEvent.push(EventCfg.onClientTakeOnTitle, actor, titleEquip)
    --print("穿戴称号",titleEquip)
end
-- 脱下称号触发
function clienttakofftitle(actor, titleEquip)
    GameEvent.push(EventCfg.onClientTakeOffTitle, actor, titleEquip)
    -- print("脱下称号",titleEquip)
    
end

-- 客户端操作仓库存物品触发 
function clientstorageitem(actor, itemObj, itemId, tab)
    if PkPunish and not PkPunish.checkStorage(actor) then
        return false
    end
    GameEvent.push(EventCfg.onClientStorageItem, actor, itemObj, itemId, tab)
end

-- 人物属性改变时触发 attrid变化的属性ID
function abilchange(actor, param)
    -- 保留原有的全局事件推送（如果需要）
    GameEvent.push(EventCfg.onAttrChange, actor, param)
end

-- 气功等级属性改变触发  AttScore表添加
function qigongattr(actor,attrid,curvalue)
    -- print("qigongattr",attrid,curvalue)
    if attrid == 151 then
        -- 151 气功等级属性改变触发
        local qigonglevelAttr = curvalue
        -- print("属性ID 151 的值是: ", qigonglevelAttr)
        local qigongtab = getallqigong(actor, 2)  -- 获取所有气功 面板学习的等级
        for i, v in pairs(qigongtab) do
            if v > 0 then
                updateqigong(actor,i, qigonglevelAttr, "=", 1)  -- 脚本加气功ID
            else
                updateqigong(actor,i, 0, "=", 1)   -- 脚本加气功ID
            end
        end
    end
end
-- -- 爆率属性改变触发  AttScore表添加
-- function burstrateattr(actor,attrid,curvalue)
--     -- print("burstrateattr",attrid,curvalue)
--     if attrid == 154 then
--         -- 154 人物打怪爆率属性改变触发
--         local burstrate = curvalue
--         killmonburstrate(actor, 100+math.floor(burstrate/100), 3600*24*30)
--     end
-- end
-- 爆率统一走TeamGroupRule
function burstrateattr(actor,attrid,curvalue)
    -- 154 变化时走统一重算（上/下金符、buff 变更）
    if attrid == 154 then
        if TeamGroupRule and TeamGroupRule.refreshDropRate then
            TeamGroupRule.refreshDropRate(actor)
        end
    end
end
-- 额外武器强化等级属性改变触发  AttScore表添加
function wuqiqhattr(actor,attrid,curvalue)
    -- print("额外武器强化等级属性改变触发",attrid,curvalue)
    if attrid == 157 then
        GameEvent.push(EventCfg.onExtraWeaponLevelUp, actor,attrid,curvalue)
    end
end
-- 额外防具强化等级属性改变触发  AttScore表添加
function fangjuqhattr(actor,attrid,curvalue)
    -- print("额外防具强化等级属性改变触发",attrid,curvalue)
    if attrid == 158 then
        GameEvent.push(EventCfg.onExtraArmorLevelUp, actor,attrid,curvalue)
    end
end


-- 气功重置后触发
function resetqigong(actor,id,lv)
    updateqigong(actor,id, 0, "=", 1)   -- 脚本加气功ID
end
-- 客户端操作气功修炼成功触发
function clientupqigongsuccess(actor,qiId, maxlv, clientLv, scripLv, equipLv)
    local qigonglevelAttr = abil(actor, 151)  -- 获取属性ID 151的值
    if qigonglevelAttr > 0 then
        updateqigong(actor,qiId, qigonglevelAttr, "=", 1)  -- 脚本加气功ID
    end
end


-- 人物复活前触发                           
function revival(actor)
end

-- 人物死亡触发
function die(actor, target)
    local killname = username(target)
    --local x,y = targetinfo(actor, "X"),targetinfo(actor, "Y")  
    local mapname = targetinfo(actor, "MAPTITLE")  --当前地图id
    --print("killname:",tostring(killname),"mapname:",tostring(mapname))
    -- 击杀者被记成自己时(怪杀误判/最后一击记错)，不发死亡邮件、不走PVP奖惩
    local isSelfKill = false
    if actor == target then
        isSelfKill = true
    else
        local uidA = userid(actor)
        local uidB = userid(target)
        if uidA and uidB and uidA == uidB then
            isSelfKill = true
        end
    end
    if not isSelfKill then
        sendmail(actor, 1, "死亡邮件", "您在【"..mapname.."】被【"..killname.."】击杀。","",36000)
    end
    -- 被其他玩家击杀
    if isplayer(target) and not isSelfKill then
        local deadname = username(actor)
        local pkX = targetinfo(actor, "X") or 0
        local pkY = targetinfo(actor, "Y") or 0
        local pkMsg = "玩家[color=#ffff00]【"..killname.."】[/color]"
        .."在地图[color=#33a3f2]【"..mapname.."】[/color]"
        .."，坐标[color=#33a3f2]【"..pkX..","..pkY.."】[/color]"
        .."击杀了[color=#ff0000]【"..deadname.."】[/color]。"
        sendnoticemsg(target, 255, 255, pkMsg, 1)
        -- 获取当前阵营
        local actCamp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
        local defCamp = targetinfo(target, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
        -- 获取玩家每日最大获取武勋值 最多删除武勋值
        local dayMaxGetWX = gethumvar(target, VarCfg.U_DayMaxGetWX) or 0
        local dayMaxDelWX = gethumvar(actor, VarCfg.U_DayMaxDelWX) or 0
        -- 每日最多获取武勋值 最多删除武勋值
        local whBonus = tonumber(gethumvar(target, VarCfg.U_WuHuangDayCapBonus)) or 0
        local dayMaxAdd = PKValueData[1]['WXDayMaxValue'][1] + whBonus
        local dayMaxDel = PKValueData[1]['WXDayMaxValue'][2]
        
        -- 获取武勋值
        local actWXPOINT = money(actor, 8)    -- 当前武勋值
        local defWXPOINT = money(target, 8)    -- 当前武勋值
        
        -- 击杀玩家增加武勋值  被击杀玩家减少武勋值  
        local addWX,DelWX = 0,0
        if actCamp ~= defCamp then
            addWX = PKValueData[1]['killAddWX'][2]
            DelWX = PKValueData[1]['defKillDelWX'][2]
        else
            addWX = PKValueData[1]['killAddWX'][1]
            DelWX = PKValueData[1]['defKillDelWX'][1]
        end
        if addWX + dayMaxGetWX > dayMaxAdd then
            addWX = dayMaxAdd - dayMaxGetWX
        end
        if DelWX + dayMaxDelWX > dayMaxDel then
            DelWX = dayMaxDel - dayMaxDelWX
        end
        if actWXPOINT - DelWX < 0 then 
            actWXPOINT = 0 
            DelWX = actWXPOINT
        else
            actWXPOINT = actWXPOINT - DelWX
        end
        if addWX > DelWX then
            addWX = DelWX
        end
        defWXPOINT = defWXPOINT + addWX
        sethumvar(target, VarCfg.U_DayMaxGetWX, dayMaxGetWX + addWX)
        sethumvar(actor, VarCfg.U_DayMaxDelWX, dayMaxDelWX + DelWX)
        -- 更新武勋值
        changemoney(actor, 8, "=", actWXPOINT) 
        changemoney(target, 8, "=", defWXPOINT) -- 当前武勋值
        
        -- 击杀玩家增加PK值  被击杀玩家减少PK值
        local addPK,delPK = 0,0,0,0
        -- 获取PK值
        local actPKPOINT = targetinfo(actor, "PKPOINT")
        local defPKPOINT = targetinfo(target, "PKPOINT")
        if actCamp == defCamp then
            addPK = PKValueData[1]['killAddPK'][1]
            delPK = PKValueData[1]['defKillDelPK'][1]
        else
            addPK = PKValueData[1]['killAddPK'][2]
            delPK = PKValueData[1]['defKillDelPK'][2]
        end
        if actPKPOINT == 0 and addPK > 0 then 
            changepkpoint(target, "+", addPK)
        end
        if actPKPOINT > 0 and delPK > 0 then 
            if delPK > actPKPOINT then
                delPK = actPKPOINT
            end
            changepkpoint(actor, "-", delPK)
        end
    end
    -- 死亡重置变量
    sethumvar(actor, VarCfg.U_lastAttackTime, 0)
    sethumvar(actor, VarCfg.U_lastMonDieTime, 0)
    removePlayerActive(actor)
    --sendmymsg(actor, 30001, 0, 0, 0, "" )
    GameEvent.push(EventCfg.onPlayDie, actor, target)
end


--人物死亡装备掉落前触发 支持return命令中止
function checkdropuseitems(actor, pos, itemid)
    GameEvent.push(EventCfg.onCheckDropuseItems, actor, pos, itemid)
end

-- 杀死怪物触发 玩家对象ID 怪物唯一ID
function m_die(mon, attack)
    -- addmondrop(mon,"1010#5|1011#12")
    local attackType = tonumber(targetinfo(attack, "race")) -- 对象类型(0=玩家 1=怪物 2=BB 3=NPC 4=虚拟体)
    local mapid = targetinfo(mon, "NEWMAP")
    
    if not mapid then return end
    
    if attackType == 2 or attackType == 4 then
        -- 主人id
        attack = targetinfo(attack, "MASTERID")
    end
    if not attack then
        -- LOGPrint("no attack")
        return
    end
    -- 获取当前时间戳（秒）
    local curtime = math.floor(utcint64now() / 1000)
    
-- 攻击/防守等级(后面扣PK还要用)；原强化石G12/G13掉落已关掉，改走RareMonDrop
local atkLevel = level(attack)  -- 攻击方等级
local defLevel = level(mon)     -- 防守方等级
-- 等级差满足时：仅保留额外历练(强化石系列掉落已取消)
local levelDiff = SysConstant['EnhancementStoneDrop']['Value'][5]
if atkLevel <= defLevel + levelDiff then
    -- 额外获得一点历练值
    local dropLLZJL = abil(attack, 156)
    if dropLLZJL > math.random(1,10000) then
        changemoney(attack, 7,"+",1)
    end
end
    -- 判断对象是否为玩家
    local isPlayer = isplayer(attack)
    if isPlayer then
        -- 获取玩家变量
        local lastTime = gethumvar(attack, VarCfg.U_lastMonDieTime) or 0  -- 上次怪物死亡时间
        -- print("lastTime:", lastTime, "curtime:", curtime)
        if lastTime + 10 <= curtime then
            Message.sendmsgEx(attack, "ExpHarmStats", "OpenUI")
        end
        sethumvar(attack, VarCfg.U_lastMonDieTime, curtime)  -- 上次怪物死亡时间
        -- 获取PK值
        local index = atkLevel - defLevel >= 0 and atkLevel - defLevel + 1 or 1
        if index <= #PKValueData[1]['killmonDelPK'] then
            local actPKPOINT = targetinfo(attack, "PKPOINT")
            local delPK = PKValueData[1]['killmonDelPK'][index]
            actPKPOINT = actPKPOINT - delPK > 0 and actPKPOINT - delPK or 0
            changepkpoint(attack, "=", actPKPOINT)
        end
    end
    local monidx = tonumber(targetinfo(mon, "ID"))
    -- 银两掉落
    -- if Monster_cfg[monidx] then
    --     if Monster_cfg[monidx].newsGold then
    --         local minyl,maxyl = Monster_cfg[monidx].newsGold[1] or 0, Monster_cfg[monidx].newsGold[2] or 0
    --         local getyl = math.random(minyl,maxyl)
    --         local ObtainDecayYL = SysConstant['ObtainDecayYL']['Value']
    --         for i=#ObtainDecayYL,1,-1 do
    --             local ObtainLv = ObtainDecayYL[i][1]
    --             if (ObtainLv+defLevel) <= atkLevel then
    --                 getyl = math.ceil(getyl * tonumber(ObtainDecayYL[i][2]) / 10000)
    --                 break
    --             end
    --         end
    --         if getyl > 0 then
    --             local ylpct = abil(attack, 14)
    --             if ylpct > 0 then
    --                 getyl = math.ceil(getyl * (1 + ylpct / 10000))
    --             end
    --             changemoney(attack, 1, "+", getyl)
    --         end
    --     end
    -- end
    
    
    GameEvent.push(EventCfg.onKillMon, attack, mon, mapid, monidx)
    
end

-- 玩家捡取任意物品前触发
function pickupitemfrontex(actor, itemid, aaaa)
    -- print("玩家捡取任意物品前触发",actor, itemid, aaaa)
    GameEvent.push(EventCfg.onPickUpItemfrontEX, actor, itemid)
end

-- 玩家捡取任意物品后触发
function pickupitemex(actor, itemobj, itemid)
    GameEvent.push(EventCfg.onPickUpItemEX, actor, itemobj, itemid)
end

-- 怪物掉落任意物品前触发
function mondropitemex(actor, itemobj, monid, x, y, itemid)
    local blocked, reason = TeamGroupRule.isJobBlocked(actor)
    if blocked then
        TeamGroupRule.tipJobBlocked(actor, reason)
        return false
    end
    -- 高等级杀怪不掉落
    local limitLevel = tonumber(SysConstant['DropLimitLevel']['Value'])
    local playerLevel = level(actor)
    local monLevel = level(monid)
    -- print("怪物掉落任意物品前触发:playerLevel:",playerLevel,"monLevel:",monLevel,"limitLevel:",limitLevel,"itemid:",itemid)
    -- 玩家等级大于等于怪物等级+限制等级，不会掉落物品
    if playerLevel >= monLevel + limitLevel then
        return false
    end
    local monOverLimit = tonumber(SysConstant['MonOverPlayerLimitLevel']['Value'])
    if monOverLimit and monLevel - playerLevel >= monOverLimit then
        return false
    end
    -- 无金尊符：不掉地上，直接发1891绑定进背包
    if not getJinFu(actor) then
        if itemid and tonumber(itemid) and tonumber(itemid) > 0 then
        giveitem(actor, tostring(itemid) .. "#1#1891")
        end
        return false
    end
    local itemCfg = Item_cfg[itemid] or ItemEquip_cfg[itemid]
    if itemCfg and tonumber(itemCfg.DropHint) == 2 then
        local roleName = username(actor)
        local monName = targetinfo(monid, "NAME") or ""
        if monName == "" then
            local monidx = tonumber(targetinfo(monid, "ID"))
            if monidx and Monster_cfg[monidx] then
                monName = Monster_cfg[monidx].ShowName or Monster_cfg[monidx].Name or ""
            end
        end
        if monName == "" then
            monName = "未知怪物"
        end
        local mapname = targetinfo(actor, "MAPTITLE") or ""
        local itemName = itemCfg.Name or tostring(itemid)
        local SA416 = require("Envir/QuestDiary/game_config/SystemAnnounce.lua")[416]
        local chatMsg = SA416.DetailStr
        chatMsg = chatMsg:gsub("{0}", roleName)
        chatMsg = chatMsg:gsub("{1}", monName)
        chatMsg = chatMsg:gsub("{2}", mapname)
        chatMsg = chatMsg:gsub("{3}", tostring(itemid))
        chatMsg = chatMsg:gsub("{4}", itemName)
        sendnoticemsg(actor, SA416.FColor, SA416.BColor, chatMsg, 1)
        local RoleEventTxt = "在地图[color=#33a3f2][b]【" .. mapname .. "】[/b][/color]击杀了[color=#ff0000][b]【" .. monName .. "】[/b][/color]，掉落了[color=#FF00FF][b]【" .. itemName .. "】[/b][/color]。"
        local sMsgData = {
            msgid = "掉落全服弹窗",
            roleName = roleName,
            RoleEventTxt = RoleEventTxt,
            panelTitle = "江湖急报",
            userId = tostring(userid(actor)),
            job = job(actor) or 0,
            sex = gender(actor) or 0,
            level = level(actor) or 1,
            avatarId = targetinfo(actor, "AVATARID") or 0,
            photoframeId = targetinfo(actor, "PHOTOFRAMEID") or 0,
        }
        local jsonStr = tbl2json(sMsgData)
        local list = getplaylist() or {}
        for _, pid in pairs(list) do
            if pid then
                sendmymsg(pid, 21020, 0, 0, 0, jsonStr)
            end
        end
    end
    GameEvent.push(EventCfg.onMonDropItemEX, actor, itemobj, monid, x, y, itemid)
    return true
end

---地图切线触发
---@param actor object    玩家对象ID
---@param lineId string    分线
function changemapline(actor, lineId)
    -- sendmsg(actor, 6, "玩家对象ID："..actor)
    -- sendmsg(actor, 6, "分线："..lineId)
    -- sendmsg(actor, 6,"地图切线触发")
    sethumvar(actor, VarCfg.U_CurMapLine, lineId)
end


-- 进入场景地图时触发
function entermap(actor,mapId)
    local former_mapid = gethumvar(actor, VarCfg.S_cur_mapid)
    local cur_mapid = targetinfo(actor, "NEWMAP")
    if cur_mapid ~= former_mapid then          --切换了地图
        sethumvar(actor, VarCfg.S_cur_mapid, cur_mapid)
        GameEvent.push(EventCfg.goSwitchMap, actor, cur_mapid, former_mapid)
        if hasbuff(actor, 150029) then
            delbuff(actor, 150029)
        end
        if ExperienceBonuMap_cfg[""..cur_mapid] then
            local data = ExperienceBonuMap_cfg[""..cur_mapid]['buffattrlist']
            local attrtable = {}
            for i=1,#data do
                attrtable[data[i][1]] = data[i][2]
            end
            addbuff(actor, 150029,0, 1, actor, attrtable)
        end
    else
        GameEvent.push(EventCfg.goEnterMap, actor, cur_mapid)
    end
    if tonumber(mapId) == 130102  then
        if hasbuff(actor, 9046) then
        else
            addtimerex(actor,110,5000,1,"@ontimer110","")
        end
    end
end

function enterroute(actor,pointId)
    -- print("进入连接点",pointId)
    if tonumber(pointId) == 1003  then
        if hasbuff(actor, 9046) then
        else
            sendmsg(actor,9,"开通无极金尊符后可进入")
            return false
        end
    end
end

function g_ontimer110(obj,actor,id)
    mapmove(actor,"101002",303,33,1)
end

function g_ontimer111(obj, actor, id, param)
    local slot = tonumber(param) or 1
    if slot < 1 then
        slot = 1
    end
    if moveItem.usetuling(actor, { slot }) then
        local cur = gethumvar(actor, VarCfg.U_Revive_ExtraFlags) or 0
        if math.floor(cur / 4) % 2 == 1 then
            addtimerex(actor, 103, 200, 1, "@ontimer103", "")
        end
    end
end
-- 离开场景地图时触发
function leavemap(actor)
end

-- 添加任务触发
function picktask(actor, taskid)
    -- print("添加任务触发",actor, taskid)
    GameEvent.push(EventCfg.onAddTask, actor, taskid)
end

-- 点击任务触发
function clicknewtask(actor, taskid)
    GameEvent.push(EventCfg.onTaskClick, actor, taskid)
end

-- 刷新任务触发
function changetask(actor, taskid)
    GameEvent.push(EventCfg.onTaskRe, actor, taskid)
end

-- 完成任务触发
function completetask(actor, taskid)
    GameEvent.push(EventCfg.onTaskFinish, actor, taskid)
end

-- 删除任务触发
function deletetask(actor, taskid)
    GameEvent.push(EventCfg.onTaskDel, actor, taskid)
end

-- 人物获得当前经验触发
function getexp(actor, exp)
    -- local GROUPID = targetinfo(actor, "GROUPID")  -- 0和-1未组队状态            
    -- GameEvent.push(EventCfg.onGroupGetExp, actor, exp)
    -- print("获得经验值："..exp)
    GameEvent.push(EventCfg.onChangeExp, actor, exp)
end
-- 自定义经验触发
function custcalexp(actor,monId,exp)
    -- print("之前经验值："..exp)
end

---人物自定义杀怪奖励计算触发
---说明：在M2开启自定义杀怪奖励计算后 触发
---不会继续走官方的默认经验计算
function custcalcgain(actor, monsterId, monsterIdx, exp, liLian, gold)
    -- 计算 杀怪玩家的 经验加成 历练加成 银两加成
    local DecayData = SysConstant["ObtainDecayYL"]['Value']
    local playLv,monLv = level(actor),level(monsterId)
    local monOverLimit = tonumber(SysConstant['MonOverPlayerLimitLevel']['Value'])
    if monOverLimit and monLv - playLv >= monOverLimit then
        return
    end
    local defLevel = playLv - monLv
    if defLevel > #DecayData then
        -- 超出衰减上限 无经验值,历练值,银两获取
    else
        -- 获取杀怪玩家所在地图
        local mapid = targetinfo(actor, "NEWMAP")
        -- 有经验值,历练值,银两获取
        -- 获取 经验值,历练值,银两加成值
        local expPct,liLianPct,goldPct = 0,0,0
        expPct,liLianPct,goldPct = abil(actor, 12),abil(actor, 13),abil(actor, 14)
        exp = exp + exp*expPct/10000
        liLian = liLian + liLian*liLianPct/10000
        gold = gold + gold*goldPct/10000
        -- 计算经验衰减
        if DecayData[defLevel] then
            exp = (exp * DecayData[defLevel][2] / 10000)
            liLian = liLian * DecayData[defLevel][2] / 10000
            gold = gold * DecayData[defLevel][2] / 10000
        end
        
        -- 内测全服杀怪经验倍率（1=正常，上线务必改回1）
        local GLOBAL_KILL_EXP_RATE = 1
        if GLOBAL_KILL_EXP_RATE > 1 and exp > 0 then
            exp = math.floor(exp * GLOBAL_KILL_EXP_RATE + 0.5)
        end
        
        -- 计算 组队奖励（同地图在线；经验先加成再平分）
        local GROUPID = tonumber(targetinfo(actor, "GROUPID")) or -1
        if GROUPID > 0 then
            exp, liLian, gold = TeamGroupRule.applyTeamGain(actor, exp, liLian, gold)
        else
            exp = math.floor(exp + 0.5)
            liLian = math.floor(liLian + 0.5)
            gold = math.floor(gold + 0.5)
            if exp > 0 then
                local giveExp = exp
                if Marry and Marry.applyCoupleExpBonus then
                    giveExp = Marry.applyCoupleExpBonus(actor, exp)
                end
                changeexp(actor, "+", giveExp)
            end
            if liLian > 0 then
                changemoney(actor, 7, "+", liLian)
            end
            if gold > 0 then
                changemoney(actor, 1, "+", gold)
            end
        end
        GameEvent.push(EventCfg.onChangeExp, actor, exp)
    end
end

-- 客户端请求使用传送符触发 
function minimapcall(actor,mapid,x,y)
    if mapid and mapid ~= "" then
        moveItem.move(actor, {{mapid,x,y}})
    end
end


-- 人物升级触发
function playlevelup(actor)
    -- 之前历史最高等级
    local hisMaxLevel = gethumvar(actor, VarCfg.U_hisMaxLevel) or 0
    
    -- 升级满血满蓝
    changeabil(actor, 1, "=", abil(actor, 1))
    changeabil(actor, 2, "=", abil(actor, 2))
    
    local before_level = gethumvar(actor, VarCfg.N_cur_level) or 0
    local cur_level = currabil(actor, 0)
    sethumvar(actor, VarCfg.N_cur_level, cur_level)
    sethumvar(actor, VarCfg.N_LS_Level, cur_level)
    savehumvar(actor, VarCfg.N_LS_Level)
    if cur_level > before_level and cur_level > hisMaxLevel then
        local job = job(actor)
        for i=hisMaxLevel+1,cur_level do
            if LevelUpReward_cfg[i] and LevelUpReward_cfg[i]['LevelUpReward'] then
                local tab = LevelUpReward_cfg[i]['LevelUpReward'][job]
                giveitem(actor, tab[1].."#"..tab[2])
            end
        end
        sethumvar(actor, VarCfg.U_hisMaxLevel, cur_level)
    end
    GameEvent.push(EventCfg.onPlayLevelUp, actor, cur_level, before_level)
    local GROUPID = tonumber(targetinfo(actor, "GROUPID")) or 0
    if GROUPID > 0 then
        local spread = getTeamLevelSpread(GROUPID)
        if spread > 21 then
            sendmsg(actor, 9, "【系统退队】队伍等级差超21级，您已被自动移出队伍")
            -- 必须先通知队友，再 exitgroup（队长退队后名单会没）
            if TeamGroupRule and TeamGroupRule.notifyMatesBeforeForceLeave then
                TeamGroupRule.notifyMatesBeforeForceLeave(actor, "【系统】队伍等级差超过21级，有成员被移出（若其为队长则队伍解散）")
            end
            exitgroup(actor)
        end
    end
end


function findpathstop(actor)
    -- print("寻路中止")
    sethumvar(actor,VarCfg.N_task_xunlu_auto,0)
    sethumvar(actor,VarCfg.N_task_xunlu_State,0)
    sethumvar(actor, VarCfg.U_IS_LOOP_TASK, 0)
end
function findpathend(actor)
    -- print("寻路结束")
    sethumvar(actor,VarCfg.N_task_xunlu_State,0)
    if gethumvar(actor, VarCfg.U_IS_LOOP_TASK) == 1 then
        autoplaygame(actor,1)
    end
    sethumvar(actor, VarCfg.U_IS_LOOP_TASK, 0)
end

--上马触发
function horseup(actor)
    local setdata = gethumvar(actor, VarCfg.T_Modul_Change) or ""
    local setdata = json2tbl(setdata) or {}
    if setdata[ "MountCheckBox" ] == 0 then
        return false
    end
    --addbuff(actor, 10000 )  --坐骑加速buff  buff表配置
    return true
end

--下马触发
function horsedown(actor)
    --print("下马")
    --if hasbuff(actor, 10000 ) then
    --    delbuff(actor, 10000)
    --end
    sethumvar(actor,VarCfg.U_Mount_Status,0)
    setscriptabilvalue(actor, 9, "=", scriptabil(actor,9)-5000)
    PetSystemPay.recallpet(actor)
end

-- 获得宝宝触发 玩家对象 宝宝唯一ID
function slavebb(actor, bbindex)
end

--宝宝死亡
function b_die(actor, killer)
    GameEvent.push(EventCfg.onFightBBDie , actor)
end

-- 移动触发
function walk(actor)
    GameEvent.push(EventCfg.onWalk, actor)
end

-- 击飞击退前触发 玩家对象ID 目标唯一ID 技能效果ID
function beforepushtaget(actor, target, effectID)
    return true
end


--充值 是用金额区分做封装的，不能有重复金额的订单
--money  充值rmb金额
--id  产品id
--moneyID 货币ID
--type =1真实充值 =0扶持充值
--timestamp 时间戳
function recharge(actor, money, id, moneyID, type, timestamp)
    prepareRechargeYuanbao(actor, id, moneyID, money)
    local name = targetinfo(actor, "NAME")
    LOGPrint("充值触发:", name, money, id, moneyID, type, timestamp)
    --累计充值
    local total_num = gethumvar(actor, VarCfg.U_real_recharge)
    sethumvar(actor, VarCfg.U_real_recharge, total_num + money)
    Message.sendmsgEx(actor, ssrNetMsgCfg.Global, "SyncTotalRecharge", total_num + money)
    
    --每日累计充值
    local daily_num = gethumvar(actor, VarCfg.U_daily_recharge)
    sethumvar(actor, VarCfg.U_daily_recharge, daily_num + money)
    Message.sendmsgEx(actor, ssrNetMsgCfg.Global, "SyncTotalRechargeDaily", daily_num + money)
    --单笔充值
    Message.sendmsgEx(actor, ssrNetMsgCfg.Global, "SyncOnceRecharge", money)
    sethumvar(actor, VarCfg.U_Once_recharge, money)
    GameEvent.push(EventCfg.onRecharge, actor, money, id, moneyID, type, timestamp)
    
    -- 首充
    local ShouChongState = gethumvar(actor,VarCfg.T_ShouChongState) or {}
    if ShouChongState ~= "" then
        ShouChongState = json2tbl(ShouChongState)
    else
        ShouChongState = {}
    end
    if id == 2 and not ShouChongState["1"] then
        ShouChongState["1"] = 1
        sethumvar(actor,VarCfg.T_ShouChongState, tbl2json(ShouChongState))
        Message.sendmsgEx(actor, "ShouChongPanl","Updata",{param1 = ShouChongState})
    elseif id == 3 and not ShouChongState["2"] then
        ShouChongState["2"] = 1
        sethumvar(actor,VarCfg.T_ShouChongState, tbl2json(ShouChongState))
        Message.sendmsgEx(actor, "ShouChongPanl","Updata",{param1 = ShouChongState})
    elseif id == 4 and not ShouChongState["3"] then
        ShouChongState["3"] = 1
        sethumvar(actor,VarCfg.T_ShouChongState, tbl2json(ShouChongState))
        Message.sendmsgEx(actor, "ShouChongPanl","Updata",{param1 = ShouChongState})
    end
    
end



-- 创建门派前触发
---@param actor userdata 玩家对象ID
---@param guildName string 门派名称
---@return boolean 是否允许创建
function checkbuildguild(actor, guildName)
    local GOODEVILID = targetinfo(actor,"GOODEVILID")
    if GOODEVILID == 0 then
        sendmsg(actor, 9, "你还没有选择阵营，不能创建门派")
        return false
    end
    
    local payType = tonumber(gethumvar(actor, VarCfg.U_CreateGuildPayType)) or 0
    local costTab = {
        [1] = {1, 1000000},   -- 金币
        [2] = {2, 10},    -- 元宝
    }
    local cost = costTab[payType]
    if not cost then
        sendmsg(actor, 9, "请先选择创建门派的支付方式")
        return false
    end
    
    local name, num = Player.checkItemNumByTable(actor, {{cost[1], cost[2]}})
    if name then
        sendmsg(actor, 9, "" .. name .. "不足")
        return false
    end
    
    Player.takeItemByTable(actor, {{cost[1], cost[2]}})
    sethumvar(actor, VarCfg.U_CreateGuildPayType, 0)
    
    sethumvar(actor, VarCfg.U_GuildLevel, 1)
    GameEvent.push(EventCfg.onCheckbuildguild, actor, guildName)
    return true
end
---加入门派前触发
---@return boolean 是否允许加入
function guildaddmember(actor, guildObj, guildName)
    local GOODEVILID = targetinfo(actor,"GOODEVILID")
    if GOODEVILID == 0 then
        sendmsg(actor,9, "你还没有选择阵营，不能加入门派")
        return false
    end
    GameEvent.push(EventCfg.onGuildaddmember, actor, guildObj, guildName)
    return true
end
---加入门派触发
function guildaddmemberafter(actor, guildObj, guildName)
    local curLevel = tonumber(getguildinfo(guildObj.."_"..13)) or 1
    if curLevel < 1 then
        curLevel = 1
    end
    sethumvar(actor, VarCfg.U_GuildLevel, curLevel)
    GameEvent.push(EventCfg.onGuildaddmemberafter, actor, guildObj, guildName)
end

---退出门派前触发
---@param actor userdata 玩家ID
---@param guild userdata 门派ID
---@return boolean 是否允许退出
function guilddelmemberbefore(actor, guildObj)
    local GOODEVILID = targetinfo(actor,"GOODEVILID")
    GameEvent.push(EventCfg.onGuilddelmemberbefore, actor, guildObj)
    return true
end
---退出门派触发
function guilddelmember(actor)
    sethumvar(actor, VarCfg.U_GuildLevel, 0)
    GameEvent.push(EventCfg.onGuilddelmember, actor)
end
---编辑门派公告前触发
---@param actor userdata 玩家对象ID
---@return boolean 是否允许编辑
function updateguildnotice(actor)
    GameEvent.push(EventCfg.onUpdateguildnotice, actor)
end
--掌门踢出门派成员前触发
---@param actor  userdata   玩家ID
---@param target userdata 	被踢玩家ID
function guildchiefdelmember(actor, target)
    GameEvent.push(EventCfg.onGuildchiefdelmember, actor,target)
end
--解散门派前触发
---@param actor   userdata 玩家ID
---@param guildid userdata 门派ID
---@return boolean 是否允许创建
function guildclosebefore(actor, guildObj)
    GameEvent.push(EventCfg.onGuildclosebefore, actor,guildObj)
end
--创建门派成功触发
---@param actor      userdata 玩家ID
---@param guildid    userdata 门派ID
---@param guildName userdata 门派名
function createguild(actor, guildObj, guildName)
    local guildPerple = guild_level_data[1]["maxPreple"] or 5
    setguildinfo(guildObj, 3, guildPerple)
    setguildinfo(guildObj, 6, "=", 1, actor)
    sethumvar(actor, VarCfg.U_GuildLevel, 1)
    sethumvar(actor, VarCfg.U_CreateGuildPayType, 0)
    GameEvent.push(EventCfg.onCreateguild, actor,guildObj,guildName)
end
--邀请加入门派前触发
---@param actor      userdata 玩家ID
---@param guildObj   userdata 门派对象
---@param guildName  userdata 门派名
---@param targetId   userdata 被邀请对象id
function inivitguild(actor, guildObj, guildName, targetId)
    GameEvent.push(EventCfg.onInivitguild, actor,guildObj,guildName,targetId)
end
-- 客户端点击门派捐献触发
function guildsetexp(actor, type)
    local allNum = tonumber(SysConstant['DailyNum_SectDonate']["Value"])
    local Donate = gethumvar(actor,VarCfg.U_Donate_Num)
    if Donate >= allNum then
        sendmsg(actor,9,  "今日捐献次数已用完")
        return
    end
    local guildObj = targetinfo(actor, "GUILDOBJID")
    local curexp = getguildinfo(guildObj.."_"..12) or 0
    local curLevel = getguildinfo(guildObj.."_"..13) or 1
    curLevel = tonumber(curLevel) or 1
    local hbid,xhnum,addzj = 0,0,0
    if type == 1 then
        hbid = SysConstant['SectDonate_Currency_Num1']["Value"][1]
        xhnum = SysConstant['SectDonate_Currency_Num1']["Value"][2]
        addzj = SysConstant['SectDonate_Currency_Num1']["Value"][3]
    elseif type == 2 then
        hbid = SysConstant['SectDonate_Currency_Num2']["Value"][1]
        xhnum = SysConstant['SectDonate_Currency_Num2']["Value"][2]
        addzj = SysConstant['SectDonate_Currency_Num2']["Value"][3]
    end
    local name, num = Player.checkItemNumByTable(actor, {{hbid,xhnum}})
    if name then
        sendmsg(actor, 9, "" .. name .. "不足")
        return
    end
    local ispc = clientflag(actor) == 1
    Player.takeItemByTable(actor, {{hbid,xhnum}})
    changemoney(actor, 20, "+", addzj)
    setguildmemberexp(guildObj, actor, '+', addzj)
    curexp = curexp + addzj
    local needexp = guild_level_data[curLevel]["Exp"] or 100
    while curexp >= needexp and curLevel < #guild_level_data do
        curLevel = curLevel + 1
        curexp = curexp - needexp
        needexp = guild_level_data[curLevel]["Exp"] or 100
    end
    local maxPreple = guild_level_data[curLevel]["maxPreple"] or 5
    setguildexp(guildObj, "=", curexp, actor)
    setguildinfo(guildObj, 3, maxPreple)
    setguildinfo(guildObj, 6,"=", curLevel,actor)
    Donate = Donate+1
    sethumvar(actor,VarCfg.U_Donate_Num,Donate)
    -- 同步全门派成员 U25（门甲穿戴条件）
    local list = getguildmemberlist(guildObj)
    if list then
        for i = 1, #list do
            local uid = tonumber(list[i])
            if uid and uid > 0 then
                sethumvar(uid, VarCfg.U_GuildLevel, curLevel)
            end
        end
    end
    if ispc then
        Message.sendmsgEx(actor, "PCGuildMainPanel","UpdataPage1",{ param1 = Donate})
    else
        Message.sendmsgEx(actor, "GuildMainPanel","UpdataPage1",{ param1 = Donate})
    end
    GameEvent.push(EventCfg.onGuildsetexp, actor, type, addexp, curLevel, curexp)
end

-- 人物修改名字触发
function humnamefilter(actor)
    sendmsg(actor, 9, "改名存在非法字符触发")
end
-- 人物修改名字触发
function changenameret(actor,param1)
    if param1 == 0 then
        
    elseif param1 == 3 then
        sendmsg(actor, 9, "改名失败，名字已存在！")
    elseif param1 == 99 then
        sendmsg(actor, 9, "改名成功!")
        takeitem(actor, "207#1", 0)
    else
        sendmsg(actor, 9, "改名失败，名字已存在！！！")
    end
end



--双击使用道具前触发 支持stop终止
function beforeeatitem(actor, itemid, itemobj, num, curdura, maxdura)
    
    --写在event里无法阻止使用道具
    if itemid == 207 then  -- 换名符
        Message.sendmsgEx(actor, "righttoppanl","useItemInput",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
        ['param1']= "UseItemFunc",['param2']= "changeName",['param3']= itemid,['param4']= itemobj,
        ['param5']= "请输入要变更的名称\n最多输入7个字符",['param6']= 7,}
    ) 
    return false
elseif itemid == 234 then  -- 情侣单戒
    Message.sendmsgEx(actor, "righttoppanl","useItemInput",{
        ['param1']= "UseItemFunc",['param2']= "RingMarry",['param3']= itemid,['param4']= itemobj,
        ['param5']= "请输入对方角色名\n对方需在线",['param6']= 7,
    })
    return false
elseif itemid == 199 then  -- 分线狮子吼
    Message.sendmsgEx(actor, "righttoppanl","useItemInput",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
    ['param1']= "UseItemFunc",['param2']= "FenXianShiZiHou",['param3']= itemid,['param4']= itemobj,
    ['param5']= "请输入消息内容\n本分线内玩家可见",['param6']= 40,}
) 
return false
elseif itemid == 200 then  -- 全服狮子吼
    Message.sendmsgEx(actor, "righttoppanl","useItemInput",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
    ['param1']= "UseItemFunc",['param2']= "BenFuShiZiHou",['param3']= itemid,['param4']= itemobj,
    ['param5']= "请输入消息内容\n全服玩家可见",['param6']= 40,}
) 
return false
elseif itemid == 203 or itemid == 239 or itemid == 240 or itemid == 241 then  -- 武勋回天符 重阳丸
    local WuXun_curExp = gethumvar(actor,VarCfg.U_WuXun_curExp) or 0    -- 当前武勋值
    if WuXun_curExp >= 0 then
        sendmsg(actor, 9, "武勋值小于0才可使用！")
        return false
    end
elseif itemid == 246 then  -- 冲天霸玉丹
    local curlevel = level(actor)
    if curlevel >= 150 then
        sendmsg(actor, 9, "等级大于150不可使用！")
        return false
    elseif (curlevel + num) > 150 then
        sendmsg(actor, 9, "超出当前等级使用上限！")
        return false
    end
elseif itemid == 248 then  -- 冲天霸玉丹
    local UseMZANState = gethumvar(actor,VarCfg.U_UseMZANState) or 0
    if UseMZANState == 1 then
        sendmsg(actor, 9, "当前已开启明争暗斗状态！")
        return false
    end
elseif itemid == 117 then  -- 冲天霸玉丹
    Message.sendmsgEx(actor, "righttoppanl","useItem",{     -- param1,param2 服务端方法 param3 使用道具id param4 itemobj
    ['param1']= "UseItemFunc",['param2']= "resetQigong",['param3']= itemid,['param4']= itemobj,
    ['param5']= "是否使用消耗长白山参重置所有气功等级！"}
) 
return false
elseif itemid == 5008 then
    num = tonumber(num) or 1
    if num < 1 then
        num = 1
    end
    local pkCnt = tonumber(gethumvar(actor, VarCfg.U_PKFU_DailyCount)) or 0
    if pkCnt + num > 5 then
        sendmsg(actor, 9, "PK守护符每天最多使用5次")
        return false
    end
elseif itemid == 5023 or itemid == 5024 then
    num = tonumber(num) or 1
    if num > 1 then
        sendmsg(actor, 9, "武皇丹每次只能使用1个")
        return false
    end
    local whBonus = tonumber(gethumvar(actor, VarCfg.U_WuHuangDayCapBonus)) or 0
    if whBonus > 0 then
        sendmsg(actor, 9, "今日已使用过武皇丹，无法再次使用")
        return false
    end
elseif itemid == 5026 or itemid == 5027 then
    num = tonumber(num) or 1
    if num > 1 then
        sendmsg(actor, 9, "武极丹每次只能使用1个")
        return false
    end
    local wujiCap = tonumber(gethumvar(actor, VarCfg.U_WuJiDayCapBonus)) or 0
    if wujiCap > 0 then
        sendmsg(actor, 9, "今日已使用过武极丹，无法再次使用")
        return false
    end
elseif itemid == 5009 then
    if not hasbuff(actor, 150034) then
        sendmsg(actor, 9, "请先使用PK守护符")
        return false
    end
elseif UseItemFunc and UseItemFunc.eatBuffPillExtend(actor, itemid, itemobj, num) then
    return false
elseif UseItemFunc and UseItemFunc.eatJinFuExtend(actor, itemid, itemobj, num) then
    return false
elseif PetSystemPay and PetSystemPay.onBeforeEatPetFood(actor, itemid) then
    return false
elseif PetSystemPay and PetSystemPay.onBeforeEatPetHeal(actor, itemid, itemobj, curdura, maxdura) then
    return false
end

-- print("双击使用道具前触发")
GameEvent.push(EventCfg.beforeUseItem ,actor, itemid, itemobj, num, curdura, maxdura)
end
-- 双击使用时QF触发 支持stop终止
function stdmodefunc(actor, itemid,itemobj,useNumber,param1,param2)
    local sex = gender(actor)+1           -- 1男2女
    --print("双击使用时QF触发", itemid,itemobj,useNumber,param1,param2)
    
    local quickflag = quickItem.useItem(actor, itemid,itemobj,useNumber,param1,param2) 
    if not quickflag then
        return false
    end
    if itemid == 201 then  --土灵符道具
        local TuLingPosTab = gethumvar(actor,VarCfg.T_TuLingPosTab) or ""  
        if TuLingPosTab ~= "" then
            TuLingPosTab = json2tbl(TuLingPosTab)
        else
            TuLingPosTab = {}
        end
        Message.sendmsgEx(actor, "tulingfuPanl","Open",{param1 = TuLingPosTab}) 
        return false
    end
    if itemid == 2425 then  --桃木枝：打开挑战首领面板，不扣道具
        Message.sendmsgEx(actor, "BossFuBenPanl", "Open", {})
        return false
    end
    if itemid == 1319 then
        sethumvar(actor,VarCfg.U_REWARD_MAX_COUNT,gethumvar(actor,VarCfg.U_REWARD_MAX_COUNT) + useNumber)
        rewardMain.todoTask(actor)
    end
    
    GameEvent.push(EventCfg.stdUseItem ,actor, itemid,itemobj,useNumber,param1,param2)
    -- if petsid[itemid] then
    --     --使用灵兽激活道具
    --     mountMain.lsjihuo(actor,itemid)
    -- end
end


-- 开始挂机触发
function startautoplaygame(actor)
    --print("开始挂机触发")
    GameEvent.push(EventCfg.onAutoPlayGame, actor, 1)
end

-- 停止挂机触发
function stopautoplaygame(actor)
    --print("停止挂机触发") 
    GameEvent.push(EventCfg.onAutoPlayGame, actor, 0)
end


--添加好友前触发
function beforeaddfriend(actor, count)
    -- print("添加好友前触发")
end
-- 同意好友成功触发  param1 申请人ID
function addfriendself(actor, param1)
    local friendData = getallfriendid(actor)
    local friendData1 = getallfriendid(param1)
    GameEvent.push(EventCfg.onAddFriendSelf, actor, param1)
end

-- 删除好友成功触发 param1 被删除人ID
function delfirendself(actor, param1)
    GameEvent.push(EventCfg.onDelFirendSelf, actor, param1)
end

--镜像地图到期触发
function g_mirrormapend(actor, mapid)
    GameEvent.push(EventCfg.onMirrorMapEnd, actor, mapid)
end

-- 提取邮件触发
function getmailitem(actor, mailid, mailtype, itemJson)
    GameEvent.push(EventCfg.onGetMailItem, actor, mailid, mailtype, itemJson)
end

-- 技能前触发  自身唯一ID 目标唯一ID 技能ID 技能等级
function onskillbegin(actor, target, skillId, skillLv)
    if isplayer(target) then
        setint(actor, "PVP_MAIN_TARGET_IS_PLAYER", 1)
    else
        setint(actor, "PVP_MAIN_TARGET_IS_PLAYER", 0)
    end
    -- 医生/弓手辅助技能，不受1w武勋限制（与5.28一致）
    if isNoPkLimitSkill(skillId) then
        BattleManager:skillBegin(actor, target, skillId, skillLv)
        return
    end
    if isplayer(actor) and isplayer(target) and actor ~= target then
        if isInSameTeam(actor, target) then
            if isTeamSafeSkill(skillId) then
                BattleManager:skillBegin(actor, target, skillId, skillLv)
                return
            else
                sendmsg(actor, 9, "同队目标禁止PK攻击!")
                return false
            end
        end
    end
    if NightPkLimit and NightPkLimit.checkPlayerPk(actor, target) == false then
        return false
    end
    if checkPkWuxunLimit(actor, target) == false then
        return false
    end
    BattleManager:skillBegin(actor, target, skillId, skillLv)
end


-----------------------------------------定时器-----------------------------------------
-- actor 默认全局触发对象0
-- obj 执行定时器的对象
-- 定时器id
-- 自定义参数
function g_ontimer101(obj,actor,id)
    -- print("延时回城")
    backCity(actor)  --回主城
    -- gohome(actor)  --回主城
    disabletimer(actor, id)
end
function g_ontimer103(obj,actor,id)
    -- print("延时挂机")
    autoplaygame(actor,1)
end
function g_ontimer104(obj,actor,id)  -- 登录延时触发 200ms
    -- DailyActivity.openshow(actor)   -- 打开签到界面  跨天登录
    --等级
    local level = currabil(actor, 0)
    Message.sendmsgEx(actor, "righttoppanl","updateListItem",{lv = level})
end
function g_ontimer105(obj,actor,id)  -- 登录完成后延时触发 200ms
    local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
    setrefdata(actor, 1, camp)                  -- 更新阵营显示图标 
    Task.GetAlltaskinfo(actor) -- 更新任务
end

-- 5s玩家定时器
function g_ontimer21(obj,actor,id)
    -- PKValueData[1]
    local PKPOINT = targetinfo(actor, "PKPOINT")
    if PKPOINT > 0 then
        local PkAutoTime = gethumvar(actor,VarCfg.U_PkAutoTime) or 0
        PkAutoTime = PkAutoTime + 5
        if PkAutoTime >= 60 then
            PkAutoTime = PkAutoTime - 60
            PKPOINT = PKPOINT - PKValueData[1]['autoDelPK']
            PKPOINT = PKPOINT > 0 and PKPOINT or 0
        end
        sethumvar(actor, VarCfg.U_PkAutoTime, PkAutoTime)
        changepkpoint(actor, "=", PKPOINT)
    end
    if AutoBuyMedicine and AutoBuyMedicine.tick then
        AutoBuyMedicine.tick(actor)
    end
    if RankReward and RankReward.tryDailyTick then
        RankReward.tryDailyTick(actor)
    end
end

function g_ontimer47(obj,actor,id)
    local time = gethumvar(actor,VarCfg.U_SLBYCD)
    if time > 1 then
        time = time-1
    else
        disabletimer(actor, 47)
    end
    sethumvar(actor,VarCfg.U_SLBYCD,time)
end
function g_ontimer48(obj,actor,id)
    local time = gethumvar(actor,VarCfg.U_YZWCD)
    if time > 1 then
        time = time-1
    else
        disabletimer(actor, 48)
    end
    sethumvar(actor,VarCfg.U_YZWCD,time)
end

-----------------------------------------全局定时器-----------------------------------------
function g_timerex1(actor,obj,id)  -- 活动开启定时器
    -- print("活动开启定时器",actor,obj,id)
    tickActivePlayerCache()
    local curtime = math.floor(utcint64now() / 1000)  -- 当前时间戳（秒）
    local weekday_num = tonumber(os.date("%w"))       -- 0-6（周日-周六）
    local is_kuafu_server = kuafuconnected()          -- 跨服服务器是否正常连接
    local current_date = os.date("*t")                -- 当前日期表（年/月/日）
    local year, month, day = current_date.year, current_date.month, current_date.day   -- 当前年月日
    local nowHour = hour(0)
    local nowMinute = minute(0)
    local nowScond = second(0)
    -- print(nowHour,nowMinute,nowScond)
    if weekday_num == 3 then
        --门派战时间为32分钟 前30分打架打BOSS 最后2分钟给捡东西时间
        if nowHour == 19 and nowMinute == 50 and nowScond == 0 then
            -- print("开始报名")
            sendmovemsg(0,1,255,-1,100,1,"门派战活动将在十分钟后开启，请前往银币广场报名")
            factionWar.startRegistr()
            --给所有在线的人发弹框
            factionWar.sendmsgToAllUser()
        end
        if nowHour == 19 and nowMinute == 59 and nowScond >= 50 then
            local time = 60 - nowScond
            local msg = "门派战即将在"..time.."秒后开启战争"
            local allUserIds = getmaprangeobjectid("130122", 111, 97, 1000, 9)
            if allUserIds and type(allUserIds) == "table" then
                for i=1,#allUserIds do
                    sendcentermsg(allUserIds[i],255,-1, msg, 5,1,"",0,300)
                end
            end
        end
        if nowHour == 20 and nowMinute == 0 and nowScond == 0 then
            --门派战开始打架
            factionWar.startfactionwar()
        end
        if nowHour == 20 and nowMinute == 20 and nowScond == 0 then
            --门派战结束打架
            factionWar.finishPKWar()
        end
        if nowHour == 20 and nowMinute == 30 and nowScond == 0 then
            --门派战BOSS环节结束
            factionWar.finishBossWar()
        end
        if nowHour == 20 and nowMinute >= 30 and nowMinute < 32 then
            --发送在地图内的屏幕中间通知销毁倒计时
            local time = 120
            if nowMinute == 44 then
                time = 120 - nowScond
            end
            if nowMinute == 45 then
                time = 60 - nowScond
            end
            local msg = "地图将在"..time.."秒后销毁"
            factionWar.sendmsgToMapUser(msg)
        end 
        if nowHour == 20 and nowMinute == 32 and nowScond == 0 then
            --清理地图
            factionWar.clearAllMap()
        end 
    end
    if weekday_num == 4 then
        --势力战 
        if nowHour == 19 and nowMinute == 55 and nowScond == 0 then
            -- print("开始报名")
            sendmovemsg(0,1,255,-1,100,1,"势力战活动将在五分钟后开启")
            slz_factionWar.startRegistr()
            --给所有在线的人发弹框
            slz_factionWar.sendmsgToAllUser()
        end
        if nowHour == 19 and nowMinute == 59 and nowScond >= 50 then
            local time = 60 - nowScond
            local msg = "势力战即将在"..time.."秒后开启战争"
            local allUserIds = getmaprangeobjectid("130122", 111, 97, 1000, 9)
            if allUserIds and type(allUserIds) == "table" then
                for i=1,#allUserIds do
                    sendcentermsg(allUserIds[i],255,-1, msg, 5,1,"",0,300)
                end
            end
        end
        if nowHour == 20 and nowMinute == 0 and nowScond == 0 then
            --势力战开始打架
            slz_factionWar.startfactionwar()
        end
        if nowHour == 20 and nowMinute == 30 and nowScond == 0 then
            --势力战结束打架
            slz_factionWar.finishPKWar()
        end
    end
    if NightPkLimit and NightPkLimit.tickGlobalTimer then
        NightPkLimit.tickGlobalTimer(nowHour, nowMinute, nowScond)
    end
    -- 全服经验加成
    local data = SysConstant['ExperienceBonu']["Value"]
    if nowHour == data[1][1] and nowMinute == 0 and nowScond == 0 then
        -- 开启经验加成
        g_AllExperienceBonu()
    elseif nowHour == (data[1][2]+1) and nowMinute == 0 and nowScond == 0 then
        -- 关闭经验加成
        g_closeAllExperienceBonu()
    end
end

-- 全服经验加成
function g_AllExperienceBonu()
    -- 开启经验加成
    local playlist = getplaylist()
    -- 返回索引从0开始
    for k, v in pairs(playlist) do
        addbuff(v, SysConstant['ExperienceBonu']["Value"][2])
    end
    
end

-- 关闭全服经验加成
function g_closeAllExperienceBonu()
    -- 关闭经验加成
    local playlist = getplaylist()
    -- 返回索引从0开始
    for k, v in pairs(playlist) do
        delbuff(v, SysConstant['ExperienceBonu']["Value"][2])
    end
end

function g_timerex2(actor,obj,id)  -- 跨服势力战 30秒准备倒计时 开启30秒后删除阻挡点  正式开启
    disabletimer(actor, 2)
    KuaFuFactionWar.ClearMaphinder() -- 开启后清除阻挡点
end
function g_timerex3(actor,obj,id)  -- 跨服势力战 每3秒检测更新排行
    KuaFuFactionWar.updateTop100RankData() 
end
function g_timerex4(actor,obj,id)  -- 跨服势力战 延时5秒发奖励
    -- print("延时5秒发奖励")
    KuaFuFactionWar.ActivityEndReward()
end
---新伤害流程
function loginend(actor)
    -- print("loginend")
    BattleManager:initActor(actor)
    --登录完成
    local logindatas = {}
    GameEvent.push(EventCfg.onLoginEnd, actor, logindatas)
    Message.sendmsg(actor, ssrNetMsgCfg.sync, nil, nil, nil, logindatas)  --同步数据
    --等级
    local level = currabil(actor, 0)
    sethumvar(actor, VarCfg.N_cur_level, level)
    
    if TeamGroupRule then
        TeamGroupRule.onLoginCheck(actor)
        TeamGroupRule.refreshDropRate(actor)
    end
    addtimerex(actor, 105, 1200, 1,"@ontimer105","")     -- 延时处理时间
    -- sethumvar(4294967305,"U170",11)
end
-- 尊符下线前写入 ItemLimit.ini，避免切号/顶号时 buffchange 清档
local function saveZunFuOnExit(actor)
    local roleId = userid(actor)
    if not roleId then
        return
    end
    local zunfuList = {
        { buffId = 9046, iniKey = "无极金尊符" },
        { buffId = 9047, iniKey = "天启银尊符" },
        { buffId = 9048, iniKey = "玄武赤炼符" },
    }
    for _, one in ipairs(zunfuList) do
        if hasbuff(actor, one.buffId) then
            local sytime = buffinfo(actor, one.buffId .. "_REMAINTIME")
            if sytime and sytime > 0 then
                writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", one.iniKey, "" .. roleId, "" .. (sytime + os.time()))
            end
        end
    end
end

-- 下线卸载被动数据
function playreconnection(actor)
    saveZunFuOnExit(actor)
    removePlayerActive(actor)
    sethumvar(actor, VarCfg.U_OffLine_Time, os.time())
    sethumvar(actor, VarCfg.U_OffLine_Hp  , currabil(actor, 1))
    sethumvar(actor, VarCfg.U_OffLine_Mp  , currabil(actor, 2))
    GameEvent.push(EventCfg.onExitGame, actor)
    PassiveManager:remove(actor)
end
function playoffline(actor)
    saveZunFuOnExit(actor)
    removePlayerActive(actor)
    sethumvar(actor, VarCfg.U_OffLine_Time, os.time())
    sethumvar(actor, VarCfg.U_OffLine_Hp  , currabil(actor, 1))
    sethumvar(actor, VarCfg.U_OffLine_Mp  , currabil(actor, 2))
    
    GameEvent.push(EventCfg.onExitGame, actor)
    PassiveManager:remove(actor)
end
-- 怪物buff操作触发
function m_buffchange(mon, buffid, groupid, model, target)
    GameEvent.push(EventCfg.onMonBuffChange, mon, buffid, groupid, model, target)
end
function b_buffchange(mon, buffid, groupid, model, target)
    GameEvent.push(EventCfg.onBBBuffChange, mon, buffid, groupid, model, target)
end
function buffchange(actor, buffId, buffType, lis, actorId)
    BattleManager:buffEvent(actor, buffId, buffType, lis, actorId)
    if buffId == 9046 then
        local roleId = userid(actor)
        local sytime = buffinfo(actor, buffId .. "_REMAINTIME")
        if sytime then
            writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "无极金尊符",""..roleId,""..(sytime+os.time()))
        end
    elseif buffId == 9047 then
        local roleId = userid(actor)
        local sytime = buffinfo(actor, buffId .. "_REMAINTIME")
        if sytime then
            writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "天启银尊符",""..roleId,""..(sytime+os.time()))
        end
    elseif buffId == 9048 then
        local roleId = userid(actor)
        local sytime = buffinfo(actor, buffId .. "_REMAINTIME")
        if sytime then
            writecacheinifile("..\\QuestDiary\\inifile\\ItemLimit.ini", "玄武赤炼符",""..roleId,""..(sytime+os.time()))
        end
    end
    GameEvent.push(EventCfg.onBuffChange, actor, buffId, buffType, lis, actorId)
end
-- 特殊扣血buff列表
local speDelHpBuff = {
    [150026] = true,  -- 113属性中毒效果
}
function bufftriggerhpchange(actor, buffId, buffGroup, hp, buffHost)
    --print("玩家buff血量变化",buffId, buffGroup, hp, buffHost)
    if speDelHpBuff[buffId] then           -- 特殊扣血buff列表
        sethitter(actor, buffHost)
        local delhp = tonumber(getbuffcustdata(actor,buffId)) or 0 --每次扣血数
        return -delhp
    end
    local result = BattleManager:buffTrig(actor, buffId, buffGroup, hp, buffHost)
    if result and result >= 0 then
        return result
    end
end
function m_bufftriggerhpchange(mon, buffId, buffGroup, hp, buffHost)
    --print("怪物buff血量变化",buffId, buffGroup, hp, buffHost,type(buffId))
    if speDelHpBuff[buffId] then            -- 特殊扣血buff列表
        sethitter(mon, buffHost)
        local delhp = tonumber(getbuffcustdata(mon,buffId)) or 0 --每次扣血数
        return -delhp
    end
    local result = BattleManager:buffTrig(mon, buffId, buffGroup, hp, buffHost)
    if result and result >= 0 then
        return result
    end
end
-- dao ke AOE skill whitelist: splash to player only when main target is player
local DAOKE_AOE_SKILLS = {
    [51006] = true,
    [51009] = true,
    [51012] = true,
    [51015] = true,
    [51018] = true,
    [51021] = true,
    [51032] = true,
    [51034] = true,
    [52003] = true,
    [52006] = true,
    [52009] = true,
    [52012] = true,
    [52015] = true,
    [52018] = true,
    [52026] = true,
    [52028] = true,
    [53028] = true,
    -- optional stricter list for this project:
    -- [51026] = true, [51028] = true, [51030] = true,
    -- [52020] = true, [52022] = true, [52024] = true,
    -- [53034] = true,
}
local _petHpUiLastSend = {}
local PET_HP_UI_INTERVAL_MS = 500

local function notifyPetHpUi(mastertId, max, nowHp)
    if not mastertId or mastertId == 0 then
        return
    end
    local uid = tostring(mastertId)
    local nowMs = tonumber(utcint64now()) or 0
    local lastSend = _petHpUiLastSend[uid] or 0
    -- 未死亡时节流；血量为 0 立即通知
    if nowHp > 0 and (nowMs - lastSend) < PET_HP_UI_INTERVAL_MS then
        return
    end
    _petHpUiLastSend[uid] = nowMs
    local isPc = clientflag(mastertId) == 1
    local methodName = isPc and "PCMainPlayer" or "MainPlayer"
    Message.sendmsgEx(mastertId, methodName, "showPetPro", {type="red", max=max, now=nowHp})
end

local slbyBuffId = {110035,110036,110037}
-- base 是SkillEffect.xls表 Fumula列 配置的自定义伤害触发函数
function base(actor, target, effectid, skillid, skilllv,race)
    local result = BattleManager:Do(actor, target, effectid, skillid, skilllv,race)
    -- 宠物打玩家：补上 PK 守护(150034)，与人物打人一致
if isplayer(target) and tonumber(targetinfo(actor, "RACE")) == 6 then
    local masterId = targetinfo(actor, "MASTERID")
    if masterId and masterId ~= 0 then
        if hasbuff(masterId, 150034) then
            sendmsg(masterId, 9, "PK守护状态中，无法对玩家造成伤害")
            return 0
        end
        if hasbuff(target, 150034) then
            sendmsg(masterId, 9, "对方处于PK守护状态，无法造成伤害")
            return 0
        end
    end
end
    if isplayer(actor) and isplayer(target) then
        local sid = tonumber(skillid) or 0
        -- 医生/弓手辅助白名单：跳过 PK守护符(150034) 与 武勋1万 限制（与 onskillbegin 一致）
        local skipAssist = isNoPkLimitSkill(sid)
        if not skipAssist and actor ~= target and isInSameTeam(actor, target) and isTeamSafeSkill(sid) then
            skipAssist = true
        end
        if not skipAssist then
            if actor ~= target and NightPkLimit and NightPkLimit.checkPlayerPk(actor, target) == false then
                return 0
            end
            if hasbuff(actor, 150034) then
                sendmsg(actor, 9, "PK守护状态中，无法对玩家造成伤害")
                return 0
            end
            if hasbuff(target, 150034) then
                sendmsg(actor, 9, "对方处于PK守护状态，无法造成伤害")
                return 0
            end
            if actor ~= target then
                local actorWx = money(actor, 8) or 0
                local targetWx = money(target, 8) or 0
                if actorWx < PK_MIN_WUXUN or targetWx < PK_MIN_WUXUN then
                    return 0
                end
            end
        end
        if DAOKE_AOE_SKILLS[sid] then
            local mainTargetIsPlayer = tonumber(getint(actor, "PVP_MAIN_TARGET_IS_PLAYER")) or 0
            if mainTargetIsPlayer ~= 1 then
                return 0
            end
        end
    end
    GameEvent.push(EventCfg.onAttack, actor, target, effectid, skillid, skilllv,race)
    -- if isplayer(target) then
    --     for i=1,#slbyBuffId do
    --         if hasbuff(target,slbyBuffId[i]) then
    --             result = 0
    --         end
    --     end
    -- end
    -- if isplayer(target) then
    --     result = KuaFuFactionWar.PlayDamageSource(actor, target,result)
    -- elseif ismon(target) then
    --     result = KuaFuFactionWar.MonDamageSource(actor, target,result)
    -- end
    
    if targetinfo(target,"RACE") == 6 then
        --是宠物受到伤害
        local oldHp = currabil(target, 1)
        local nowHp = oldHp - result
        local max = abil(target, 1)
        if nowHp < 0 then
            nowHp = 0
        end
        local mastertId = targetinfo(target, "MASTERID")
        notifyPetHpUi(mastertId, max, nowHp)
    end
    if not isplayer(target) then 
        GameEvent.push(EventCfg.onCalculationHurm, actor, target, result)
    end
    
    result = SpeHarmMain(actor,target,result)
    result = JobPvpDamage.applyDaoKeAoePve(actor, target, result, skillid)
    if isplayer(actor) then
        updateExpHarmData(actor, result or 0, 0, 0)
    end
    
    return result
end

function m_base(actor, target, effectid, skillid, skilllv,race)
    local result = BattleManager:Do(actor, target, effectid, skillid, skilllv,race)
    GameEvent.push(EventCfg.onAttack, actor, target, effectid, skillid, skilllv,race)
    
    if isplayer(target) then
        for i=1,#slbyBuffId do
            if hasbuff(target,slbyBuffId[i]) then
                result = 0
            end
        end
    end
    -- if isplayer(target) then
    --     result = KuaFuFactionWar.PlayDamageSource(actor, target,result)
    -- elseif ismon(target) then
    --     result = KuaFuFactionWar.MonDamageSource(actor, target,result)
    -- end
    
    if targetinfo(target,"RACE") == 6 then
        --是宠物受到伤害
        local oldHp = currabil(target, 1)
        local nowHp = oldHp - result
        local max = abil(target, 1)
        if nowHp < 0 then
            nowHp = 0
        end
        local mastertId = targetinfo(target, "MASTERID")
        notifyPetHpUi(mastertId, max, nowHp)
    end
    
    result = SpeHarmMain(actor,target,result)
    result = JobPvpDamage.applyDaoKeAoePve(actor, target, result, skillid)
    return result
end

function b_base(actor, target, effectId, skillId, skillLv,race)
    -- setattackeffid(actor,7)
    local result = BattleManager:Do(actor, target, effectId, skillId, skillLv,race)
    -- 宠物打玩家：补上 PK 守护(150034)，与人物打人一致
if isplayer(target) and tonumber(targetinfo(actor, "RACE")) == 6 then
    local masterId = targetinfo(actor, "MASTERID")
    if masterId and masterId ~= 0 then
        if hasbuff(masterId, 150034) then
            sendmsg(masterId, 9, "PK守护状态中，无法对玩家造成伤害")
            return 0
        end
        if hasbuff(target, 150034) then
            sendmsg(masterId, 9, "对方处于PK守护状态，无法造成伤害")
            return 0
        end
    end
end
    GameEvent.push(EventCfg.onAttack, actor, target, effectId, skillId, skillLv,race)
    if targetinfo(target,"RACE") == 6 then
        --是宠物受到伤害
        local oldHp = currabil(target, 1)
        local nowHp = oldHp - result
        local max = abil(target, 1)
        if nowHp < 0 then
            nowHp = 0
        end
        local mastertId = targetinfo(target, "MASTERID")
        notifyPetHpUi(mastertId, max, nowHp)
    end
    
    if targetinfo(actor,"RACE") == 6 then

        --攻击者是宠物
        -- print("攻击是宠物")
        local mastertId = targetinfo(actor, "MASTERID")
        local petModel = gethumvar(mastertId,VarCfg.U_PETS_NOW_MODEL)
        -- 记录玩家最后一次攻击时间
        if mastertId and mastertId ~= 0 then
            updateExpHarmData(mastertId, 0, result or 0, 0)
        end
    end
    result = SpeHarmMain(actor,target,result)
    result = JobPvpDamage.applyDaoKeAoePve(actor, target, result, skillId)
    return result
end

local _expHarmPending = {}

-- @param player 玩家对象
-- @param playerDamage 当前玩家造成的伤害
-- @param petDamage 当前宠物造成的伤害
function updateExpHarmData(player, playerDamage, petDamage)
    playerDamage = tonumber(playerDamage) or 0
    petDamage = tonumber(petDamage) or 0
    if playerDamage <= 0 and petDamage <= 0 then
        return
    end

    local currentTime = math.floor(utcint64now() / 1000)
    -- 活跃玩家判定仍实时更新(供 G26 缓存用)
    sethumvar(player, VarCfg.U_lastAttackTime, currentTime)
    notifyPlayerActive(player, currentTime)

    local uid = tostring(userid(player) or player)
    local pending = _expHarmPending[uid]
    if not pending then
        pending = { playerDamage = 0, petDamage = 0, lastFlush = 0 }
        _expHarmPending[uid] = pending
    end
    pending.playerDamage = pending.playerDamage + playerDamage
    pending.petDamage = pending.petDamage + petDamage

    -- 每2秒落盘一次，减少 gethumvar/sethumvar 频率
    if currentTime - (pending.lastFlush or 0) < 2 then
        return
    end
    pending.lastFlush = currentTime

    local flushPlayerDamage = pending.playerDamage
    local flushPetDamage = pending.petDamage
    pending.playerDamage = 0
    pending.petDamage = 0

    local windowStartTime = gethumvar(player, VarCfg.U_windowStartTime) or 0
    local totalPlayerDamage = gethumvar(player, VarCfg.U_totalPlayerDamage) or 0
    local totalPetDamage = gethumvar(player, VarCfg.U_totalPetDamage) or 0

    local timeSinceWindowStart = currentTime - windowStartTime
    if timeSinceWindowStart > 60 and windowStartTime ~= 0 then
        local removeTime = timeSinceWindowStart - 60
        local removeRatio = removeTime / timeSinceWindowStart
        totalPlayerDamage = math.floor(totalPlayerDamage * (1 - removeRatio))
        totalPetDamage = math.floor(totalPetDamage * (1 - removeRatio))
        windowStartTime = currentTime - 60
    elseif timeSinceWindowStart > 60 and windowStartTime == 0 then
        windowStartTime = currentTime
        totalPlayerDamage = 0
        totalPetDamage = 0
    end

    totalPlayerDamage = totalPlayerDamage + flushPlayerDamage
    totalPetDamage = totalPetDamage + flushPetDamage

    if windowStartTime == 0 then
        windowStartTime = currentTime
    end

    sethumvar(player, VarCfg.U_windowStartTime, windowStartTime)
    sethumvar(player, VarCfg.U_totalPlayerDamage, totalPlayerDamage)
    sethumvar(player, VarCfg.U_totalPetDamage, totalPetDamage)
end

function qigongupdate(actor,qiId, maxlv, clientLv,scripLv,equipLv)
    QiGongManager:update(actor, qiId, maxlv)
end

---- 部分特殊效果计算
function SpeHarmMain(actor,target,result)
    result = tonumber(result) or 0
    if result <= 0 then
        return result
    end

    -- 目标已消失则直接返回
    if not target then
        return result
    end
    local tarLv = currabil(target, 0)
    if tarLv == nil then
        return result
    end

    -- 只读 113/23，避免 getattrtabex 整表
    local attr113 = tonumber(abil(target, 113)) or 0
    if attr113 > 0 and attr113 >= math.random(1, 10000) then
        local value,time = tonumber(SysConstant['AttScoreBuff_Ratio_113']['Value'][1]) or 0,tonumber(SysConstant['AttScoreBuff_Ratio_113']['Value'][2]) or 0
        addbuff(actor,150026,time,time,target)
        local gj = tonumber(abil(target, 23)) or 0
        local delhp = math.ceil(value/100*gj)
        setbuffcustdata(actor,150026, ""..delhp)
    end

    if isplayer(target) then
        result = JobPvpDamage.apply(actor, target, result)
    end
    result = JobPvpDamage.applyPve(actor, target, result)

    return result
end
-- 跨服相关
function kflogin(actor)
    GameEvent.push(EventCfg.onKuaFuLogin,actor)
    -- print("kuafu========================="..actor)
end


function kfend(actor)
    GameEvent.push(EventCfg.onKuaFuEnd,actor)
    -- print("kuafuend========================="..actor)
end


-- 全局触发回调为 g_kfsyscall
-- 指定玩家触发回调为 kfsyscall
-- 参数1=QFID 回调时拼接在结尾数字，详见下面例子

-- 同步变量
function g_ontimer1201(obj,actor,id,param)
    -- print("ontimer1201========================="..actor)
    local rankStr = gethumvar(actor, VarCfg.T_KuaFu_FactionWar_Rank) or ""
    local modelData = gethumvar(actor, VarCfg.T_KuaFu_FactionWar_PlayData) or ""
    modelData =  modelData ~= "" and json2tbl(modelData) or {}
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank, rankStr)
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayData, tbl2json(modelData))
    sethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp, tonumber(param))
    
    local Play_List = gethumvar(actor, VarCfg.T_KuaFu_Play_List) or ""
    Play_List =  Play_List ~= "" and json2tbl(Play_List) or {}
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayList, tbl2json(Play_List))
    -- sethumvar(actor, VarCfg.T_KuaFu_FactionWar_Rank, "")
    -- sethumvar(actor, VarCfg.T_KuaFu_FactionWar_PlayData, "")
    setrefdata(actor, 2, 3)
end

-- 全局触发
function g_kfsyscall1011(obj, actor, winningCamp)
    -- print("g_kfsyscall=================="..actor)
    addtimerex(actor, 1201, 3000, 1, "@ontimer1201", ""..winningCamp)      -- 更新排名数据  
    
end
-- 提前结束活动
function g_kfsyscall1012(obj, string1, string2)
    -- print("g_kfsyscall1012=================="..obj)
    local A_Activity_State_str = gethumvar(0, VarCfg.A_Activity_State) or ""
    local A_Activity_State = A_Activity_State_str ~= "" and json2tbl(A_Activity_State_str) or {}
    A_Activity_State["3001"] = 0
    sethumvar(0, VarCfg.A_Activity_State, tbl2json(A_Activity_State))
    addtimerex(0, 4, 60000, 1, "@timerex4", "")  -- 活动定时器  执行一次  清除阻挡点
end
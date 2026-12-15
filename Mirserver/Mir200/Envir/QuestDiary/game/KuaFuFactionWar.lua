KuaFuFactionWar = {}
local filname = "KuaFuFactionWar"
local kuafu_factionwar_data      =  require("Envir/QuestDiary/game_config/cfgcsv/kuafu_factionwar_data.lua")    -- 跨服势力战数据
local data = kuafu_factionwar_data[1]  -- 缓存配置数据引用，减少重复索引
local acyivityMap = data.mapid               -- 缓存地图ID，避免重复获取
---- VarCfg.A_KuaFu_FactionWar_Rank      -- 跨服势力战排名数据
---- VarCfg.A_KuaFu_FactionWar_PlayList  -- 跨服势力战报名列表   
---- VarCfg.A_KuaFu_FactionWar_CampData  -- 跨服势力战阵营数据
---- VarCfg.A_KuaFu_FactionWar_PlayData  -- 跨服势力战前五玩家外显数据
---- VarCfg.T_KuaFu_FactionWar_data      -- 跨服势力战个人数据
---- VarCfg.T_Damage_Source              -- 跨服势力战个人伤害来源
---- VarCfg.U_Camp_RedBlue               -- 跨服势力战阵营
---- VarCfg.U_kill_Streak                -- 跨服势力战连杀
---- VarCfg.T_KuaFu_FactionWar_Rank      -- 跨服势力战排名数据
---- VarCfg.T_KuaFu_FactionWar_PlayData  -- 跨服势力战前五玩家外显数据
---- VarCfg.T_KuaFu_Play_List            -- 跨服势力战报名列表
local modelUpLock = true
-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------
-- 获取个人活动数据
local function getPersonalActivityData(actor)
    local dataStr = gethumvar(actor, VarCfg.T_KuaFu_FactionWar_data) or ""
    return dataStr ~= "" and json2tbl(dataStr) or {}
    -- ###个人活动变量数据结构说明
    -- T_KuaFu_FactionWar_data['zhenying']    -- 个人阵营 1红方 2蓝方
    -- T_KuaFu_FactionWar_data['killer']      -- 个人击杀数
    -- T_KuaFu_FactionWar_data['assist']      -- 个人助攻数
    -- T_KuaFu_FactionWar_data['score']       -- 个人积分
    -- T_KuaFu_FactionWar_data['killStreak']  -- 个人最高连斩数
end
-- 获取活动排名数据
local function getActivityRankData()
    local rankStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank) or ""
    return rankStr
    -- ###活动排名变量数据结构说明
    -- 变量格式改为一下字符串拼接方式 减少字符数
    -- zhenying#killer#assist#score#killStreak#actor#name|zhenying#killer#assist#score#killStreak#actor#name
end

-- 清理玩家和怪物
local function onActivityEndClear()
    -- 获取胜利方阵营
    -- 发放奖励
    local WinningSide = data.WinningSide    -- 胜利方
    local LosingSide  = data.LosingSide     -- 失败方
    local winningCamp = gethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp) or 0
    local playlist = getplaylist()
    for i = 0, #playlist do
        local actor = playlist[i]
        if targetinfo(actor, "NEWMAP") == acyivityMap then
            -- gohome(actor)
            local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue)
            if faction == winningCamp then
                Message.sendmsgEx(actor, "XSCommonDialog","Open",{['param1']= "KuaFuFactionWar",['param2']= "getNearestBirthPoint",['time']= 30,
                    ['title']="胜利方",['font']="跨服势力战结束，现在可以退出跨服势力战演武场，是否立刻退出？奖励将在活动结束1分钟后发放！",
                    ['ItemList'] = WinningSide
                })
            else
                Message.sendmsgEx(actor, "XSCommonDialog","Open",{['param1']= "KuaFuFactionWar",['param2']= "getNearestBirthPoint",['time']= 30,
                    ['title']="失败方",['font']="跨服势力战结束，现在可以退出跨服势力战演武场，是否立刻退出？奖励将在活动结束1分钟后发放！",
                    ['ItemList'] = LosingSide
                })
            end
        end
    end
    -- 清除全部怪物
    clearmapmon(acyivityMap, "*", "*", "*", "*", 0, 1)

    
end

-- 活动预告 设置阻挡点 刷新怪物
local function onActivityNotice(activityId)
    -- 打开弹窗
    local playlist = getplaylist()                         -- 获取全服在线玩家列表
    for i = 0, #playlist do
        local actor = playlist[i]
        sethumvar(actor, VarCfg.U_ISBaoMing, 0)          -- 清除报名状态
        local playLv = level(actor) or 0
        local RELEVEL = targetinfo(actor,"RELEVEL") or 0
        if playLv >= data.LimitCondi[1] and RELEVEL >= data.LimitCondi[2] then
            Message.sendmsgEx(actor, "XSCommonDialog","Open",{['param1']= "KuaFuFactionWar",['param2']= "canEnterMap",['time']= 10,['font']= "跨服势力战预备阶段已开启，是否进入备战区？"})
        end
    end
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank, "")      -- 清除上次排名数据
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData, "")  -- 清除上次阵营数据
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayData, "")  -- 清除上次前五玩家外显数据
    sethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp, 0)  
    sethumvar(actor, VarCfg.T_KuaFu_FactionWar_Rank, "")
    sethumvar(actor, VarCfg.T_KuaFu_FactionWar_PlayData, "")
    sethumvar(actor, VarCfg.T_KuaFu_FactionWar_data, "")
    sethumvar(actor, VarCfg.T_KuaFu_Play_List, "")
    -- 跨服服务器执行
    if not iskuafuserver() then
        return
    end
    -- 刷怪
    local monPosTable = kuafu_factionwar_data[1].monPos
    for i = 1 , #monPosTable do
        local pos = monPosTable[i]
        mongenex(acyivityMap, pos[2], pos[3], 0, pos[1], 1, -1, 0, "@activityMon")
    end
    -- 设置阻挡点 双方战场
    local maphinderTab = data.maphinder
    for i = 1, #maphinderTab do
        local h = maphinderTab[i]
        addmaphinder(acyivityMap, 1, h[1], h[2], h[3])
    end
end

-- 活动正式开始  划分战场  清除备战区阻挡点
local function onActivityOpen(activityId)
    -- 跨服服务器执行
    if not iskuafuserver() then
        return
    end
    addtimerex(0, 2, data.daojishi*1000, 1, "@timerex2", "")  -- 活动定时器  执行一次  清除阻挡点
    addtimerex(0, 3, 3000, -1, "@timerex3", "")      -- 活动定时器  每3秒检测一下  更新排名数据  
    modelUpLock = true      -- 重置锁
    local acyivityMapPlayList  = {}                         -- 活动地图玩家列表
    local acyivityPlayNameList = {}                         -- 存储玩家姓名
    local acyivityPlayDataList = {}                         -- 存储玩家其他数据
    local playlist = getplaylist()                         -- 获取全服在线玩家列表
    -- 划分阵营 1红方 2蓝方
    for i = 0, #playlist do
        local actor = playlist[i]
        if targetinfo(actor, "NEWMAP") == tostring(data.mappos[1]) then
            table.insert(acyivityMapPlayList, {
                actor = actor,
                camp  = 0,
                level = level(actor)
            })
        end
    end
    -- 排序 降序
    table.sort(acyivityMapPlayList, function(a, b) return a.level > b.level end)
    
    local monPosTable = kuafu_factionwar_data[1].maphinder
    -- 划分阵营 传送到对应战场出生点 1 红色方 2 蓝色方  地图内玩家按照等级排序划分阵营  奇数位为红色  偶数位为蓝色
    for i = 1, #acyivityMapPlayList do
        local faction = i % 2 == 0 and 2 or 1
        acyivityMapPlayList[i].camp = faction
        local item = acyivityMapPlayList[i]
        item.camp = faction
        sethumvar(item.actor, VarCfg.U_Camp_RedBlue, faction)
        -- setrefdata(item.actor, 2, 0)
        -- setrefdata(item.actor, 2, faction)
        sethumvar(item.actor, VarCfg.U_kill_Streak, 0)                   -- 连战数重置 
        sethumvar(item.actor, VarCfg.T_Damage_Source, "")                -- 伤害来源重置

        -- sendattackshowmode(item.actor,'21')
        -- sethumattackmode(item.actor,21, 0)
        -- attackmode(item.actor, 1001, faction, 1) -- faction 相同友方  不同敌方

        local playerData = getPersonalActivityData(item.actor)
        playerData['zhenying']    = faction
        playerData['killer']      = 0
        playerData['assist']      = 0
        playerData['score']       = 0
        playerData['killStreak']  = 0
        sethumvar(item.actor, VarCfg.T_KuaFu_FactionWar_data, tbl2json(playerData))         -- 个人数据重置

        local pos = monPosTable[faction]
        mapmove(item.actor, acyivityMap, pos[1], pos[2], pos[3])
        
    end
    for i = 0, #playlist do
        local actor = playlist[i]
        sethumvar(actor, VarCfg.T_KuaFu_Play_List, tbl2json(acyivityMapPlayList))
    end
    -- 保存参与活动玩家数据
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayList, tbl2json(acyivityMapPlayList))
    
end

-- 活动结束
local function onActivityEnd(activityId)
    -- 跨服服务器执行
    if not iskuafuserver() then
        addtimerex(0, 4, 60000, 1, "@timerex4", "")  -- 本服执行发送奖励操作  因跨服不能发邮件，所以要延时等所有玩家回本服后再发奖励
        return
    end
    -- 获取地图怪物对象列表
    local monHpList = {}
    local monPosTable = kuafu_factionwar_data[1].monPos
    for i = 1 , #monPosTable do
        local pos = monPosTable[i]
        local monList = getmaprangeobjectid(acyivityMap, pos[2], pos[3], 3, 4)
        if monList and type(monList) == "table" then
            for j = 1, #monList do
                local mon = monList[j]
                -- 获取铜像剩余血量
                local nowAttr = currabil(mon, 1)
                monHpList[i] = nowAttr
            end
        end
    end
    local winningCamp = 1
    if monHpList[1] > monHpList[2] then
        winningCamp = 1
    elseif monHpList[1] < monHpList[2] then
        winningCamp = 2
    elseif monHpList[1] == monHpList[2] then
        -- 获取阵营数据
        local CampData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData) or ""
        CampData = CampData ~= "" and json2tbl(CampData) or {}
        if CampData[1] and CampData[2] then
            local score1 = CampData[1].score or 0
            local score2 = CampData[2].score or 0
            local killStreak1 = CampData[1].killStreak or 0
            local killStreak2 = CampData[2].killStreak or 0
            if score1 > score2 then
                winningCamp = 1
            elseif score1 < score2 then
                winningCamp = 2
            elseif score1 == score2 then
                if killStreak1 > killStreak2 then
                    winningCamp = 1
                elseif killStreak1 < killStreak2 then
                    winningCamp = 2
                end
            end
        end
    end
    sethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp, winningCamp)
    -- onActivityEndReward()
    onActivityEndClear()
    disabletimer(0, 3)      -- 删除排行更新定时器
    
end

-- 活动提前结束
local function onActivityEndEarly()
    local A_Activity_State_str = gethumvar(0, VarCfg.A_Activity_State) or ""
    local A_Activity_State = A_Activity_State_str ~= "" and json2tbl(A_Activity_State_str) or {}
    A_Activity_State["3001"] = 0
    sethumvar(0, VarCfg.A_Activity_State, tbl2json(A_Activity_State))
    sendmovemsg(0,1,255, 255,150,3,sys_activity[1]['stopFont'])
    kfbackcall(1012, 0, "", "")                  -- 通知奔赴·活动结束   
    -- onActivityEndReward()
    local playlist = getplaylist()                         -- 获取全服在线玩家列表
    local curtimr = os.time()
    for i = 0, #playlist do
        local actor = playlist[i]
        if targetinfo(actor, "NEWMAP") == acyivityMap then
            Message.sendmsgEx(actor, "KuaFuFWLeft","Open",{['time1']= curtimr-20,['time2']= curtimr-10,['time3']= curtimr})
        end
    end

    onActivityEndClear()
    disabletimer(0, 3)      -- 删除排行更新定时器
    
end

-------------------------------↓↓↓ 网络消息 ↓↓↓---------------------------------------
-- 客户端打开界面时发送活动排行数据
function KuaFuFactionWar.getRank(actor)
    local rankData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank) or ""
    local modelData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayData) or ""
    modelData =  modelData ~= "" and json2tbl(modelData) or {}

    Message.sendmsgEx(actor, "KuaFuFactionWar","UpdataRank",{['param1']= rankData,['param2']= modelData})
end
function KuaFuFactionWar.UpdataModel(actor, data)
    -- 跨服服务器执行（非跨服直接返回，避免数据同步问题）
    if not iskuafuserver() then
        return
    end

    -- 1. 锁机制：防止并发调用导致数据错乱
    if not modelUpLock then
        return
    end
    modelUpLock = false  -- 加锁
    local finalModelUpLock = true  -- 确保函数结束后解锁（异常场景兜底）

    -- 2. 获取并解析“实际排名数据”（基准数据，确保排名准确性）
    local rankStr = getActivityRankData()
    local rankList = {}  -- 存储实际前5名玩家数据（结构：{rank:1-5, actor, ...}）
    if rankStr and rankStr ~= "" then
        local allRanks = Strsplit(rankStr, "|")
        local maxActualRank = math.min(5, #allRanks)  -- 最多取前5名
        for i = 1, maxActualRank do
            local parts = Strsplit(allRanks[i], "#")
            if #parts >= 7 then
                table.insert(rankList, {
                    rank = i, -- 实际排名（1-5）
                    actor = parts[6],
                    camp = tonumber(parts[1]) or 0,
                    killer = tonumber(parts[2]) or 0,
                    assist = tonumber(parts[3]) or 0,
                    score = tonumber(parts[4]) or 0,
                    killStreak = tonumber(parts[5]) or 0,
                    name = parts[7] or "未知玩家",
                })
            end
        end
    end

    -- 3. 校验玩家是否在“实际前5名”：不在则直接返回
    local actualPlayerData = nil
    for _, player in ipairs(rankList) do
        if player.actor == tostring(actor) then  -- 统一字符串比较
            actualPlayerData = player
            break
        end
    end
    if not actualPlayerData then
        modelUpLock = finalModelUpLock
        return
    end

    -- 4. 解析客户端传递的外观数据
    local appearanceData = {
        bodyId = tonumber(data[2]) or 0,
        helmetId = tonumber(data[3]) or 0,
        weaponId = tonumber(data[4]) or 0,
        faceId = tonumber(data[5]) or 0,
        titleID = tonumber(data[6]) or 0,
        Sex = tonumber(data[7]) or 1,
        Job = tonumber(data[8]) or 1
    }

    -- 5. 加载并清理历史外观数据：只保留1-5名的有效数据
    local modelDataStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayData) or ""
    local modelData = modelDataStr ~= "" and json2tbl(modelDataStr) or {}
    local cleanedModelData = {}

    -- 初始化1-5位空数据，确保数组长度固定
    for i = 1, 5 do
        cleanedModelData[i] = nil  -- 先清空位置
    end

    -- 保留历史数据中仍在当前前5名的玩家
    for _, oldData in ipairs(modelData) do
        local isStillInTop5 = false
        for _, player in ipairs(rankList) do
            if tostring(oldData.actor) == player.actor then
                cleanedModelData[player.rank] = oldData  -- 按当前排名重新定位
                isStillInTop5 = true
                break
            end
        end
        -- 不在前5名的数据直接丢弃
    end

    -- 6. 插入新数据到“实际排名位置”
    local newPlayerData = {
        actor = tostring(actor),          -- 统一字符串格式
        name = actualPlayerData.name,
        camp = actualPlayerData.camp,
        killer = actualPlayerData.killer,
        assist = actualPlayerData.assist,
        score = actualPlayerData.score,
        killStreak = actualPlayerData.killStreak,
        bodyId = appearanceData.bodyId,
        helmetId = appearanceData.helmetId,
        weaponId = appearanceData.weaponId,
        faceId = appearanceData.faceId,
        titleID = appearanceData.titleID,
        Sex = appearanceData.Sex,
        Job = appearanceData.Job
    }
    cleanedModelData[actualPlayerData.rank] = newPlayerData  -- 覆盖对应排名位置

    -- 7. 最终数据过滤：强制只保留1-5位，确保数组长度固定为5
    local finalModelData = {}
    for i = 1, 5 do
        finalModelData[i] = cleanedModelData[i] or {actor = "", name = "未上榜"}  -- 空位置用默认值填充
    end

    -- 8. 数据持久化与同步
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayData, tbl2json(finalModelData))
    local playlist = getplaylist()
    for i = 0, #playlist do
        local onlineActor = playlist[i]
        sethumvar(onlineActor, VarCfg.T_KuaFu_FactionWar_PlayData, tbl2json(finalModelData))
    end

    -- 9. 解锁
    modelUpLock = finalModelUpLock

    -- 打印日志：此时数组长度必为5
end

-- 判断是否可以进入地图
function KuaFuFactionWar.canEnterMap(actor)
    -- 获取地图内玩家数
    local mapPlayNum = getmap(acyivityMap, "*", "*", "*", 1, "*")
    local limitNum = data.LimitPeople or 100
    if mapPlayNum >= limitNum then
        sendmsg(actor, 9, "当前活动地图人数过多，请稍后再试！")
        return
    end
    local playLv = level(actor) or 0
    if playLv < data.LimitCondi[1] then
        sendmsg(actor, 9, "等级不足"..data.LimitCondi[1].."，无法进入！")
        return
    end
    local RELEVEL = targetinfo(actor,"RELEVEL") or 0
    if RELEVEL < data.LimitCondi[2] then
        sendmsg(actor, 9, "转生等级不足"..data.LimitCondi[2].."转，无法进入！")
        return
    end
    local A_Activity_State_str = gethumvar(0, VarCfg.A_Activity_State) or ""
    local A_Activity_State = A_Activity_State_str ~= "" and json2tbl(A_Activity_State_str) or {}
    local ISBaoMing = gethumvar(actor, VarCfg.U_ISBaoMing) or 0
    if A_Activity_State["3001"] ~= 1 and ISBaoMing == 0 then
        sendmsg(actor, 9, "跨服势力战预备阶段才可进入！")
        return 
    end
    -- 进入打开左侧面板
    local activity = sys_activity[1]
    local current_date = os.date("*t")                -- 当前日期表（年/月/日）
    local year, month, day = current_date.year, current_date.month, current_date.day   -- 当前年月日
    local startTime = os.time({
        year = year, month = month, day = day,
        hour = activity.startTime[1],
        min = activity.startTime[2],
        sec = 0
    })
    local stopTime = os.time({
        year = year, month = month, day = day,
        hour = activity.stopTime[1],
        min = activity.stopTime[2],
        sec = 0
    })
    Message.sendmsgEx(actor, "KuaFuFWLeft","Open",{['time1']= startTime,['time2']= startTime+30,['time3']= stopTime})
    exitgroup(actor)  -- 退队
    if A_Activity_State["3001"] == 1  then
        sendattackshowmode(actor,'1')
        sethumattackmode(actor,1, 0)
        -- 传送进备战区
        local pos = data.mappos
        mapmove(actor, pos[1], pos[2], pos[3], pos[4]-1)

        sethumvar(actor, VarCfg.U_ISBaoMing, 1)  -- 标记已报名
    elseif A_Activity_State["3001"] == 2  then
        local playerData = getPersonalActivityData(actor)
        local faction = playerData['zhenying'] or 1
        local monPosTable = kuafu_factionwar_data[1].maphinder
        local pos = monPosTable[faction]
        sethumvar(actor, VarCfg.U_Camp_RedBlue, faction)
        sendattackshowmode(actor,'21')
        sethumattackmode(actor,21, 0)
        mapmove(actor, acyivityMap, pos[1], pos[2], pos[3])

    end
    
end
-- 清除阵营阻挡点
function KuaFuFactionWar.ClearMaphinder()               
    -- 设置阻挡点 双方战场
    local maphinderTab = data.maphinder
    for i = 1, #maphinderTab do
        local h = maphinderTab[i]
        delmaphinder(acyivityMap, 1, h[1], h[2], h[3])
    end
end

-- 玩家受到伤害来源
function KuaFuFactionWar.PlayDamageSource(actor, target,result)
    if acyivityMap ~= targetinfo(target, "NEWMAP") then
        return result
    end
    local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue) or 0
    if faction == 0 then
        result = 0
        return result
    end
    -- 是否使用明争暗斗卡
    local UseMZANState = gethumvar(actor,VarCfg.U_UseMZANState) or 0
    if UseMZANState == 1 then
        attackmode(actor, 1001, (faction == 1 and 2 or 1), 1) -- faction 不同友方  相同敌方
    end

    -- 无法攻击同阵营玩家
    local hiterfaction = gethumvar(target, VarCfg.U_Camp_RedBlue) or 0
    if faction == hiterfaction then
        result = 0
        return result
    end
    local T_Damage_Source = gethumvar(target, VarCfg.T_Damage_Source) or ""
    local T_Damage_Source = T_Damage_Source ~= "" and json2tbl(T_Damage_Source) or {}
    if not T_Damage_Source[actor] then
        T_Damage_Source[actor] = 1
        sethumvar(target, VarCfg.T_Damage_Source, tbl2json(T_Damage_Source))
    end
    return result
end

-- 铜像受到伤害来源
function KuaFuFactionWar.MonDamageSource(actor, target,result)
    if acyivityMap ~= targetinfo(target, "NEWMAP") then
        return result
    end
    local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue)
    if faction == 0 then
        result = 0
        return result
    end
    -- 无法攻击同阵营铜像
    local monIdx = targetinfo(target, "ID")
    if (faction == 1 and monIdx == data.monPos[1][1]) or (faction == 2 and monIdx == data.monPos[2][1]) then
        result = 0
        return result
    end
    local T_Damage_Source = gettempstr(target, VarCfg.T_Damage_Source) or ""
    local T_Damage_Source = T_Damage_Source ~= "" and json2tbl(T_Damage_Source) or {}
    if not T_Damage_Source[actor] then
        T_Damage_Source[actor] = 1
        settempstr(target, VarCfg.T_Damage_Source, tbl2json(T_Damage_Source))
    end
    return result
end

-- 玩家死亡复活
function KuaFuFactionWar.PlayerDie(actor, killer)
    local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue)
    if faction == 0 then
        return
    end
    realive(actor) -- 复活人物
    changeabil(actor, 1, "=", 100)
    changeabil(actor, 2, "=", 100)
    local pos = data.maphinder[faction]
    mapmove(actor, acyivityMap, pos[1], pos[2], pos[3])
end

-- 击杀玩家 加积分
function KuaFuFactionWar.KillPlayer(hiter, killer)
    local faction = gethumvar(killer, VarCfg.U_Camp_RedBlue)
    if faction == 0 then
        return
    end
    -- 清除明争暗斗效果
    sethumvar(actor, VarCfg.U_UseMZANState, 0)
    attackmode(actor, 1001, faction, 1) -- faction 不同友方  相同敌方
    -- 获取阵营数据
    local CampData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData) or ""
    CampData = CampData ~= "" and json2tbl(CampData) or {}
    CampData[faction] = CampData[faction] or {}
    local rules = data.jifenRules[1]  -- 积分规则
    local playerData = getPersonalActivityData(killer)
    -- 击杀玩家基本积分  加击杀数
    playerData.score = (playerData.score or 0) + rules[1]
    playerData.killer = (playerData.killer or 0) + 1            -- 击杀数增加
    CampData[faction].score = (CampData[faction].score or 0) + rules[1]
    CampData[faction].killer = (CampData[faction].killer or 0) + 1            -- 击杀数增加
    -- 连斩额外获得积分
    local killStreak = (gethumvar(killer, VarCfg.U_kill_Streak) or 0) + 1 -- 获取连斩数
    local minStreak = data.lianzhan or 3   -- 最低几连杀算连斩
    if killStreak >= minStreak then        
        playerData.score = playerData.score + rules[2]
        CampData[faction].score = CampData[faction].score + rules[2]
    end
    -- 终结敌方连斩额外积分
    local hiterStreak = gethumvar(hiter, VarCfg.U_kill_Streak) or 0
    if hiterStreak >= minStreak then
        playerData.score = playerData.score + hiterStreak + rules[3]
        CampData[faction].score = CampData[faction].score + hiterStreak + rules[3]
    end
    -- 助攻玩家
    local damageSrc = gethumvar(hiter, VarCfg.T_Damage_Source) or ""
    damageSrc = damageSrc ~= "" and json2tbl(damageSrc) or {}
    for assistActor, _ in pairs(damageSrc) do
        -- 助攻玩家加积分，助攻数  (助攻玩家要在线 在活动地图内 不能是击杀者)
        if tostring(assistActor) ~= tostring(killer) and targetinfo(assistActor, "NEWMAP") == acyivityMap and checkstate(assistActor, 2) then
            local assistData = getPersonalActivityData(assistActor)
            assistData.score = (assistData.score or 0) + data.jifenRules[2]
            assistData.assist = (assistData.assist or 0) + 1
            CampData[faction].score = CampData[faction].score + data.jifenRules[2]
            sethumvar(assistActor, VarCfg.T_KuaFu_FactionWar_data, tbl2json(assistData))
            Message.sendmsgEx(assistActor, "KuaFuFWLeft","UpdataCampData",{['param1']= CampData,['param2']= faction})
        end
    end
    -- 更新最高连斩数
    if killStreak > (playerData.killStreak or 0) then
        playerData.killStreak = killStreak
    end
    sethumvar(killer, VarCfg.U_kill_Streak, killStreak) -- 设置连斩数
    sethumvar(killer, VarCfg.T_KuaFu_FactionWar_data, tbl2json(playerData)) -- 设置个人活动数据
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData, tbl2json(CampData)) -- 设置阵营数据
    sethumvar(hiter, VarCfg.T_Damage_Source, "")                -- 伤害来源重置
    Message.sendmsgEx(killer, "KuaFuFWLeft","UpdataCampData",{['param1']= CampData,['param2']= faction})
end

-- 击杀铜像  加积分  且提前结束活动
function KuaFuFactionWar.KillTongXiang(actor,mon,monidx)
    -- 获取阵营数据
    local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue)
    local CampData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData) or ""
    CampData = CampData ~= "" and json2tbl(CampData) or {}
    CampData[faction] = CampData[faction] or {}
    local playerData = getPersonalActivityData(actor)
    playerData.score = (playerData.score or 0) + data.jifenRules[4]
    CampData[faction].score = (CampData[faction].score or 0) + data.jifenRules[4]
    sethumvar(actor, VarCfg.T_KuaFu_FactionWar_data, tbl2json(playerData))
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData, tbl2json(CampData))
    -- 助攻玩家
    local damageSrc = gettempstr(mon, VarCfg.T_Damage_Source) or ""
    damageSrc = damageSrc ~= "" and json2tbl(damageSrc) or {}
    for assistActor, _ in pairs(damageSrc) do
        -- 助攻玩家加积分，助攻数  (助攻玩家要在线 在活动地图内 不能是击杀者)
        if assistActor ~= actor and targetinfo(assistActor, "NEWMAP") == mapId and checkstate(assistActor, 2) then
            local assistData = getPersonalActivityData(assistActor)
            assistData.score = (assistData.score or 0) + data.jifenRules[3]
            sethumvar(assistActor, VarCfg.T_KuaFu_FactionWar_data, tbl2json(assistData))
        end
    end
    -- VarCfg.G_KuaFu_FactionWar_WinningCamp
    -- 设置获胜方阵营
    sethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp, faction)
    KuaFuFactionWar.updateTop100RankData()
    -- 提前结束活动
    onActivityEndEarly()
end

-- 更新积分前100玩家数据
function KuaFuFactionWar.updateTop100RankData()
    -- 跨服服务器执行
    if not iskuafuserver() then
        return
    end
    
    -- 获取活动参与玩家列表和历史排名数据
    local playListStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayList) or ""
    local playList = playListStr ~= "" and json2tbl(playListStr) or {}
    local oldRankStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank) or ""  -- 老的排名数据 排名用|分割，排名内数据用#分割
    local oldRanks = {}
    if oldRankStr ~= "" then
        for _, itemStr in ipairs(Strsplit(oldRankStr, "|")) do
            local parts = Strsplit(itemStr, "#")
            if #parts >= 6 then
                oldRanks[""..parts[6]] = {  -- 用角色ID作为键
                    camp = tonumber(parts[1]),
                    killer = tonumber(parts[2]),
                    assist = tonumber(parts[3]),
                    score = tonumber(parts[4]),
                    killStreak = tonumber(parts[5]),
                    name = parts[7] or "暂无"
                }
            end
        end
    end
    if #playList == 0 and not next(oldRanks) then
        sethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank, "")
        return
    end
    local targetMap = acyivityMap
    local onlinePlayers = {}
    local offlinePlayers = {}

    -- 分离在线/离线玩家数据
    for _, item in ipairs(playList) do
        local actor = item.actor
        -- 检查玩家在线状态和所在地图
        if actor and checkstate(actor, 2) and targetinfo(actor, "NEWMAP") == targetMap then
            -- 在线玩家取实时数据
            local data = getPersonalActivityData(actor)
            if data and data.score then
                table.insert(onlinePlayers, {
                    actor = actor,
                    name = targetinfo(actor, "NAME"),
                    camp = item.camp,
                    killer = data.killer or 0,
                    assist = data.assist or 0,
                    score = data.score,
                    killStreak = data.killStreak or 0
                })
            end
        else
            -- 离线玩家优先使用历史排名数据
            local oldData = oldRanks[""..actor]
            if oldData then
                table.insert(offlinePlayers, {
                    actor = actor,
                    name = oldData.name,
                    camp = oldData.camp,
                    killer = oldData.killer,
                    assist = oldData.assist,
                    score = oldData.score,
                    killStreak = oldData.killStreak
                })
            end
        end
    end
    -- 合并数据并排序（积分降序，相同积分按击杀数降序）
    local allPlayers = {}
    for _, p in ipairs(onlinePlayers) do table.insert(allPlayers, p) end
    for _, p in ipairs(offlinePlayers) do table.insert(allPlayers, p) end

    table.sort(allPlayers, function(a, b)
        if a.score ~= b.score then
            return a.score > b.score
        else
            return a.killer > b.killer
        end
    end)
    -- 截取前100名并控制字符长度
    local result = {}
    local maxCount = math.min(100, #allPlayers)
    local totalLen = 0

    for i = 1, maxCount do
        local p = allPlayers[i]
        local itemStr = string.format("%d#%d#%d#%d#%d#%s#%s",
            p.camp, p.killer, p.assist, p.score, p.killStreak, p.actor, p.name)
        local itemLen = #itemStr + 1  -- 包含分隔号的长度

        -- 检查是否超过字符限制
        if totalLen + itemLen > 6000 then
            break
        end

        table.insert(result, itemStr)
        totalLen = totalLen + itemLen
    end
    -- 更新排名数据
    local rankStrs = table.concat(result, "|")
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank, rankStrs)
    -- 获取地图内怪物剩余血量
    local CampData = gethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData) or ""
    CampData = CampData ~= "" and json2tbl(CampData) or {}
    local monHpList = {}
    local monPosTable = kuafu_factionwar_data[1].monPos
    for i = 1 , #monPosTable do
        local pos = monPosTable[i]
        local monList = getmaprangeobjectid(acyivityMap, pos[2], pos[3], 3, 4)
        if monList and type(monList) == "table" then
            for j = 1, #monList do
                local mon = monList[j]
                -- 获取铜像剩余血量
                local curHp,maxHp = currabil(mon, 1),abil(mon, 1)
                monHpList[i] = {curHp,maxHp}
                CampData[i] = CampData[i] or {}
                CampData[i].monHp = {curHp,maxHp}
            end
        else
            CampData[i].monHp = {0,0}
        end
    end
    sethumvar(0, VarCfg.A_KuaFu_FactionWar_CampData, tbl2json(CampData))
    -- 发送更新排名数据给地图内玩家
    for _, item in ipairs(playList) do
        local actor = item.actor
        -- 检查玩家在线状态和所在地图
        if actor and checkstate(actor, 2) and targetinfo(actor, "NEWMAP") == targetMap then
            local faction = gethumvar(actor, VarCfg.U_Camp_RedBlue)
            Message.sendmsgEx(actor, "KuaFuFWLeft","UpdataCampData",{['param1']= CampData,['param2']= faction})
            sethumvar(actor, VarCfg.T_KuaFu_FactionWar_Rank, rankStrs)
            KuaFuFactionWar.getRank(actor)
            setrefdata(actor, 2, 0)
            setrefdata(actor, 2, faction)
            sendattackshowmode(actor,'21')
            sethumattackmode(actor,21, 0)
            -- attackmode(actor, 1001, faction, 1) -- faction 相同友方  不同敌方
            -- 是否使用明争暗斗卡
            local UseMZANState = gethumvar(actor,VarCfg.U_UseMZANState) or 0
            if UseMZANState == 1 then
                attackmode(actor, 1001, (faction == 1 and 2 or 1), 1) -- faction 不同友方  相同敌方
            else
                attackmode(actor, 1001, faction, 1) -- faction 相同友方  不同敌方
            end
        end
    end
end

-- 返回最近主城
function KuaFuFactionWar.getNearestBirthPoint(actor)
    gohome(actor)
end


-- 发放活动奖励2
function KuaFuFactionWar.ActivityEndReward()
    -- 获取并解析活动排名数据（使用更安全的解析方式）
    local rankStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_Rank) or ""
    local ranks = {}
    if rankStr ~= "" then
        for _, itemStr in ipairs(Strsplit(rankStr, "|")) do
            local parts = Strsplit(itemStr, "#")
            if #parts >= 7 then
                table.insert(ranks, {
                    rank = #ranks + 1,
                    camp = tonumber(parts[1]),
                    killer = tonumber(parts[2]),
                    assist = tonumber(parts[3]),
                    score = tonumber(parts[4]),
                    killStreak = tonumber(parts[5]),
                    actor = parts[6],
                    name = parts[7]
                })
            end
        end
    end
    -- 根据不同排名档次发送排名奖励
    for i=1,#kuafu_factionwar_data do
        local rankReward = kuafu_factionwar_data[i].rankReward
        local rankRange = kuafu_factionwar_data[i].rankRange
        for j=rankRange[1],rankRange[2] do
            if not ranks[j] then
                break
            end
            _Usersendmail(ranks[j].actor, "跨服势力战排名奖励", "恭喜您在跨服势力战活动中获得第"..ranks[j].rank.."名，获得以下奖励：", rankReward)
        end
    end
    -- 获取胜利方阵营
    local winningCamp = gethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp) or 0
    if winningCamp == 0 then return end
    -- 获取活动参与玩家数据
    local playListStr = gethumvar(0, VarCfg.A_KuaFu_FactionWar_PlayList) or ""
    local playList = playListStr ~= "" and json2tbl(playListStr) or {}
    -- 发放奖励
    local WinningSide = data.WinningSide    -- 胜利方
    local LosingSide  = data.LosingSide     -- 失败方
    for _, item in ipairs(playList) do
        local actor = item.actor
        local camp = item.camp
        if tonumber(camp) == tonumber(winningCamp) then
            _Usersendmail(actor, "跨服势力战胜利奖励", "恭喜您在跨服势力战活动中获得胜利，获得以下奖励：", WinningSide)
        else
            _Usersendmail(actor, "跨服势力战失败奖励", "很遗憾，您在跨服势力战活动中获得失败，获得以下奖励：", LosingSide)
        end
        setrefdata(actor, 2, 4)
        setrefdata(actor, 2, 0)
    end

   

end
-------------------------------↓↓↓ 事件 ↓↓↓---------------------------------------
 -- 活动预告(参数：活动id)
GameEvent.add(EventCfg.onActivityNotice, function(activityId)
    onActivityNotice(activityId)
end, KuaFuFactionWar)
 -- 活动开启(参数：活动id)
GameEvent.add(EventCfg.onActivityOpen, function(activityId)
    onActivityOpen(activityId)
end, KuaFuFactionWar)
 -- 活动关闭(参数：活动id)
GameEvent.add(EventCfg.onActivityClose, function(activityId)
    onActivityEnd(activityId)
end, KuaFuFactionWar)

-- 切换地图 (参数：actor, 当前地图id, 前一个地图id)
GameEvent.add(EventCfg.goSwitchMap, function(actor, cur_mapid, former_mapid)
    if former_mapid == acyivityMap then
        sethumvar(actor, VarCfg.U_Camp_RedBlue, 0)
        -- 本服端调用
        sendattackshowmode(actor,'0#1#2#3#4#5')
        sethumattackmode(actor,0, 0)
        local winningCamp = gethumvar(0, VarCfg.G_KuaFu_FactionWar_WinningCamp) or 0
        kfbackcall(1011, 0, ""..actor, ""..winningCamp)
    elseif cur_mapid == tostring(data.mappos[1]) then
        sendattackshowmode(actor,'1')
        sethumattackmode(actor,1, 0)
    end
end, KuaFuFactionWar)
-- 攻击事件触发
-- GameEvent.add(EventCfg.onAttack, function(actor, target, effectid, skillid, skilllv)
--     if isplayer(target) then
--         KuaFuFactionWar.PlayDamageSource(actor, target)
--     elseif ismon(target) then
--         KuaFuFactionWar.MonDamageSource(actor, target)
--     end
-- end, KuaFuFactionWar)

-- 死亡事件监听
GameEvent.add(EventCfg.onPlayDie, function(actor, target)
    if targetinfo(actor, "NEWMAP") == acyivityMap then
        -- 玩家死亡复活
        KuaFuFactionWar.PlayerDie(actor, target)
        -- 更新积分数据
        KuaFuFactionWar.KillPlayer(actor, target)
        
    end
end, KuaFuFactionWar)

-- 怪物死亡触发，副本挑战成功
GameEvent.add(EventCfg.onKillMon, function(actor, mon, mapid, monidx)
    if mapid == acyivityMap then
        KuaFuFactionWar.KillTongXiang(actor,mon,monidx)
    end
end, KuaFuFactionWar)

-- 跨服登录
GameEvent.add(EventCfg.onKuaFuLogin, function(actor)
    if targetinfo(actor, "NEWMAP") == tostring(data.mappos[1]) then
        sendattackshowmode(actor,'1')
        sethumattackmode(actor,1, 0)
    end
end, KuaFuFactionWar)
-- 跨服退出
GameEvent.add(EventCfg.onKuaFuEnd, function(actor)
    sendattackshowmode(actor,'0#1#2#3#4#5')
    sethumattackmode(actor,0, 0)
    setrefdata(actor, 2, 3)
end, KuaFuFactionWar)

Message.RegisterNetMsg(ssrNetMsgCfg.KuaFuFactionWar, KuaFuFactionWar)
return KuaFuFactionWar




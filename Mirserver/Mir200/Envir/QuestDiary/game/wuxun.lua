wuxun = {}
local filname = "wuxun"
local wuxun_item_data      =  require("Envir/QuestDiary/game_config/cfgcsv/wuxun_item_data.lua")       -- 武勋值道具
local wuxun_data     =  require("Envir/QuestDiary/game_config/cfgcsv/wuxun_data.lua")            -- 武勋等级配置
local wuxun_mon_cfg  = require("Envir/QuestDiary/game_config/cfgcsv/wuxun_mon_cfg.lua")
local SysConstant_cfg = require("Envir/QuestDiary/game_config/cfgcsv/SysConstant.lua")
local wuxun_equip_pos      = { [46] = "武器" , [47] = "衣服", [48] = "护腕", [49] = "戒指"}              -- 武勋装备位置（判断用）  同wuxun_data[1]['WuXun_EquipPos'] 
local wuxun_equip_Stdmode  = { [71] = 46 , [72] = 47, [73] = 48, [74] = 49,}            -- 武勋装备位置stdmode（判断用）  同wuxun_data[1]['WuXun_EquipPos'] 
--- changeitemaddvalueex  武勋装备  锤炼附加属性值  暂用位置 0~4  穿脱装备时更新清除附加属性值
--- changeitemaddvalueex  武勋装备  铸阶附加属性值  暂用位置 5~9  绑定装备
-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------
-- 单称号：只保留当前武勋等级对应称号（当前阵营 showCamp）
local function syncWuXunTitlesByLevel(actor, wuxunLevel, showCamp)
    local keepTitle = 0
    if wuxunLevel >= 2 and wuxun_data[wuxunLevel] and wuxun_data[wuxunLevel]['WuXunEquip'] then
        keepTitle = wuxun_data[wuxunLevel]['WuXunEquip'][showCamp] or 0
    end
    for lv = 2, #wuxun_data do
        if wuxun_data[lv] and wuxun_data[lv]['WuXunEquip'] then
            for c = 1, 2 do
                local te = wuxun_data[lv]['WuXunEquip'][c] or 0
                if te > 0 and te ~= keepTitle and checktitle(actor, te) then
                    deprivetitle(actor, te)
                end
            end
        end
    end
    if keepTitle > 0 and not checktitle(actor, keepTitle) then
        confertitle(actor, keepTitle)
    end
end
-- 按当前武勋等级刷新头顶称号与特效（各入口统一调用）
local function refreshWuXunAppear(actor, wuxunLevel, showCamp, camp)
    local titleEquip = wuxun_data[wuxunLevel] and wuxun_data[wuxunLevel]['WuXunEquip'] and wuxun_data[wuxunLevel]['WuXunEquip'][showCamp] or 0
    if camp > 0 and titleEquip > 0 and wuxun_data[wuxunLevel] then
        if wuxun_data[wuxunLevel]['WuXun_Title'] then
            local titleID = wuxun_data[wuxunLevel]['WuXun_Title'][showCamp] or 0
            if titleID > 0 then
                seticonid(actor, 0, titleID)
            end
        end
        if wuxun_data[wuxunLevel]['WuXunEffect'] then
            local effectid = wuxun_data[wuxunLevel]['WuXunEffect'][camp] or 0
            changescriptappear(actor, 12, effectid)
        end
    else
        seticonid(actor, 0, 0)
        changescriptappear(actor, 12, 0)
    end
end

-- 获取当前使用武勋值道具数据列表
local function addWuXunExp(actor,itemID,itemobj,useNumber,curdura,maxdura)                 -- 使用经验值道具
    local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
    local showCamp = camp
    if camp == 0 then
        -- sendmsg(actor, 9, "请先选择阵营")
        -- return
        showCamp = 2  -- 默认显示邪派称号
    end
    local WuXun_Level  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0             -- 当前武勋等级
    -- 当前特效id 当前称号装备
    local curEffectid,curTitleEquip = 0,0
    -- 逐级检查并获取特效ID
    if wuxun_data[WuXun_Level] then
        local levelData = wuxun_data[WuXun_Level]
        if levelData['WuXunEffect'] and #levelData['WuXunEffect'] > 0 then
            curEffectid = levelData['WuXunEffect'][camp]
        end
        if levelData['WuXunEquip'] and #levelData['WuXunEquip'] > 0 then
            curTitleEquip = levelData['WuXunEquip'][showCamp]
        end
    end

    local titleList = getcurrtitlelist(actor) or {}
    local isEquip = false
    for i=1,#titleList do
        if tonumber(titleList[i]) == curTitleEquip then
            isEquip = true
            break
        end
    end

    if WuXun_Level < 1 then
        WuXun_Level = 1
    end
    local WuXun_curExp = money(actor, 8)    -- 当前武勋值
    local WuXun_NextLv = WuXun_Level
    local playerLv = level(actor)
    local minlv,maxlv = wuxun_item_data[itemID]['levelLimit'][1],wuxun_item_data[itemID]['levelLimit'][2]
    
    if playerLv < minlv then
        sendmsg(actor, 9, "道具最低使用等级为"..minlv.."级")
        return
    end
    if playerLv > maxlv then
        sendmsg(actor, 9, "道具最高使用等级为"..maxlv.."级")
        return
    end
    

    local addWuXunExp = wuxun_item_data[itemID]['addWuXunExp'] or 0
    if addWuXunExp <= 0 then
        return
    end
    WuXun_curExp = WuXun_curExp + addWuXunExp * useNumber -- 增加武勋值
    -- 判断是否升级
    local maxLevel = #wuxun_data
    -- 更新当前武勋等级
    for i= #wuxun_data, 1, -1 do
        if type(wuxun_data[i]['WuXunExp']) == "table"  then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'][1] and WuXun_curExp <= wuxun_data[i]['WuXunExp'][2] then
                WuXun_NextLv = i
                break
            end
        elseif type(wuxun_data[i]['WuXunExp']) == "number" then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'] then
                WuXun_NextLv = i
                break
            end
        end
    end


    Player.takeItemByTable(actor, {{itemID,useNumber}})  -- 扣除道具

    sethumvar(actor,VarCfg.U_WuXun_Level,WuXun_NextLv)        -- 当前武勋等级
    changemoney(actor, 8, "=", WuXun_curExp)                  -- 当前武勋值
    sendmsg(actor, 9, "获得"..addWuXunExp * useNumber.."点武勋值")
    -- 升级成功（不回收旧称号，升过档永久保留）
    if WuXun_NextLv > WuXun_Level then
        sendmsg(actor, 9, "恭喜您武勋升级到"..WuXun_NextLv.."级")
        syncWuXunTitlesByLevel(actor, WuXun_NextLv, showCamp)
        local titleEquip = wuxun_data[WuXun_NextLv]['WuXunEquip'] and wuxun_data[WuXun_NextLv]['WuXunEquip'][showCamp] or 0
        if titleEquip > 0 then
            activetitle(actor, titleEquip)
        end
        refreshWuXunAppear(actor, WuXun_NextLv, showCamp, camp)
    end
      
end

-- 登录更新属性 武勋外观特效
local function WuXun_Login(actor,showEffect)
    local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
    local showCamp = camp
    if camp == 0 then
        -- sendmsg(actor, 9, "请先选择阵营")
        -- return
        showCamp = 2
    end
    local WuXun_Level  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0     -- 当前武勋等级
    local WuXun_curExp = money(actor, 8)    -- 当前武勋值
    -- 当前特效id 当前称号装备
    local curEffectid,curTitleEquip = 0,0
    -- 逐级检查并获取特效ID
    if wuxun_data[WuXun_Level] then
        local levelData = wuxun_data[WuXun_Level]
        if levelData['WuXunEffect'] and #levelData['WuXunEffect'] > 0 then
            curEffectid = levelData['WuXunEffect'][camp]
        end
        if levelData['WuXunEquip'] and #levelData['WuXunEquip'] > 0 then
            curTitleEquip = levelData['WuXunEquip'][showCamp]
        end
    end

    -- 更新当前武勋等级
    for i= #wuxun_data, 1, -1 do
        if type(wuxun_data[i]['WuXunExp']) == "table"  then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'][1] and WuXun_curExp <= wuxun_data[i]['WuXunExp'][2] then
                WuXun_Level = i
                break
            end
        elseif type(wuxun_data[i]['WuXunExp']) == "number" then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'] then
                WuXun_Level = i
                break
            end
        end
    end

    local titleList = getcurrtitlelist(actor) or {}
    local isEquip = false
    for i=1,#titleList do
        if tonumber(titleList[i]) == curTitleEquip then
            isEquip = true
            break
        end
    end

    syncWuXunTitlesByLevel(actor, WuXun_Level, showCamp)
    local titleEquip = wuxun_data[WuXun_Level] and wuxun_data[WuXun_Level]['WuXunEquip'] and wuxun_data[WuXun_Level]['WuXunEquip'][showCamp] or 0
    if titleEquip > 0 then
        activetitle(actor, titleEquip)
    end

    refreshWuXunAppear(actor, WuXun_Level, showCamp, camp)
    sethumvar(actor,VarCfg.U_WuXun_Level,WuXun_Level)        -- 当前武勋等级
    changemoney(actor, 8, "=", WuXun_curExp)                 -- 当前武勋值

end

-- 武勋点改变触发
local function _onChangeWXD(actor,moneyID,lastCount)
    local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
    local showCamp = camp
    if camp == 0 then
        -- sendmsg(actor, 9, "请先选择阵营")
        -- return
        showCamp = 2
    end
    local lastLevel  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0     -- 当前武勋等级
    -- 当前特效id 当前称号装备
    local curEffectid,curTitleEquip = 0,0
    -- 逐级检查并获取特效ID
    if wuxun_data[lastLevel] then
        local levelData = wuxun_data[lastLevel]
        if levelData['WuXunEffect'] and #levelData['WuXunEffect'] > 0 then
            curEffectid = levelData['WuXunEffect'][camp]
        end
        if levelData['WuXunEquip'] and #levelData['WuXunEquip'] > 0 then
            curTitleEquip = levelData['WuXunEquip'][showCamp]
        end
    end
    local titleList = getcurrtitlelist(actor) or {}
    local isEquip = false
    for i=1,#titleList do
        if tonumber(titleList[i]) == curTitleEquip then
            isEquip = true
            break
        end
    end
    

    local WuXun_Level  = lastLevel          -- 当前武勋等级
    local WuXun_curExp = money(actor, 8)    -- 当前武勋值
    -- 更新当前武勋等级
    for i= #wuxun_data, 1, -1 do
        if type(wuxun_data[i]['WuXunExp']) == "table"  then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'][1] and WuXun_curExp <= wuxun_data[i]['WuXunExp'][2] then
                WuXun_Level = i
                break
            end
        elseif type(wuxun_data[i]['WuXunExp']) == "number" then
            if WuXun_curExp >= wuxun_data[i]['WuXunExp'] then
                WuXun_Level = i
                break
            end
        end
    end
    

    local titleEquip = wuxun_data[WuXun_Level] and wuxun_data[WuXun_Level]['WuXunEquip'] and wuxun_data[WuXun_Level]['WuXunEquip'][showCamp] or 0
    syncWuXunTitlesByLevel(actor, WuXun_Level, showCamp)
    if titleEquip > 0 then
        activetitle(actor, titleEquip)
    end

    refreshWuXunAppear(actor, WuXun_Level, showCamp, camp)
    sethumvar(actor,VarCfg.U_WuXun_Level,WuXun_Level)        -- 当前武勋等级
end

-- 玩家击杀触发
local function _onplaydie(actor, kill)
    
    local defWXun_Level = gethumvar(actor,VarCfg.U_WuXun_Level) or 0
    local defWXun_Exp = money(actor, 8)
    local delExp = 0
    local addExp = 0
    if wuxun_data[defWXun_Level] then
        delExp = wuxun_data[defWXun_Level]['KilledDeduct'] or 0
        addExp = wuxun_data[defWXun_Level]['KillObtain'] or 0
    end
    if delExp > 0 and defWXun_Exp >= delExp then
        local actWXun_Exp = money(kill, 8)
        -- 改变双方武勋值 触发武勋值改变事件
        changemoney(kill, 8, "+", addExp)                 -- 当前武勋值
        changemoney(actor, 8, "-", delExp)                 -- 目标武勋值
    end
end

-- 更换阵营修改当前称号与显示
local function _ChangeCamp(actor,lastcamp,curcamp)
    local WuXun_Level  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0
    if not wuxun_data[WuXun_Level] then
        return
    end

    local grantCamp = curcamp
    if grantCamp == 0 then
        grantCamp = 2
    end
    for lv = 2, #wuxun_data do
        if wuxun_data[lv] and wuxun_data[lv]['WuXunEquip'] then
            for c = 1, 2 do
                local te = wuxun_data[lv]['WuXunEquip'][c] or 0
                if te > 0 and checktitle(actor, te) then
                    deprivetitle(actor, te)
                end
            end
        end
    end
    syncWuXunTitlesByLevel(actor, WuXun_Level, grantCamp)
    local titleEquip = wuxun_data[WuXun_Level] and wuxun_data[WuXun_Level]['WuXunEquip'] and wuxun_data[WuXun_Level]['WuXunEquip'][grantCamp] or 0
    if titleEquip > 0 then
        activetitle(actor, titleEquip)
    end
    refreshWuXunAppear(actor, WuXun_Level, grantCamp, curcamp)
end

-------------------------------↓↓↓ 事件 ↓↓↓---------------------------------------
-- 登录更新属性
GameEvent.add(EventCfg.onLoginEnd, function (actor)
    WuXun_Login(actor)
end, wuxun)
-- 跨天登录触发
GameEvent.add(EventCfg.onResetday, function(actor)
    local WuXun_Level  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0     -- 当前武勋等级
    -- 检查并扣除每日武勋值
    if wuxun_data[WuXun_Level] and wuxun_data[WuXun_Level]['DailyDeduct'] then -- 指定等级后每日扣除武勋值
        local delExp = wuxun_data[WuXun_Level]['DailyDeduct'] or 0
        if delExp > 0 then
            changemoney(actor, 8, "-", delExp)                 -- 当前武勋值
        end
    end
end, wuxun)
-- 双击使用时QF触发
GameEvent.add(EventCfg.stdUseItem, function (actor, itemID,itemobj,useNumber,param1,param2)  
    if wuxun_item_data[itemID] then
        addWuXunExp(actor,itemID,itemobj,useNumber,param1,param2)   
    end
end, wuxun)
GameEvent.add(EventCfg.onChangeWuXun, function (actor, moneyID, lastCount)   -- 气功点改变
    _onChangeWXD(actor,moneyID,lastCount)
end, wuxun)

-- 加入正派
GameEvent.add(EventCfg.onJoinUpright, function(actor,lastcamp,curcamp)
    if lastcamp ~= curcamp then
        _ChangeCamp(actor,lastcamp,curcamp)
    end
    WuXun_Login(actor,true)
end, wuxun)
-- 加入邪派
GameEvent.add(EventCfg.onJoinEvil, function(actor,lastcamp,curcamp)
    if lastcamp ~= curcamp then
        _ChangeCamp(actor,lastcamp,curcamp)
    end
    WuXun_Login(actor,true)
end, wuxun)
-- 清除阵营
GameEvent.add(EventCfg.onClearGoodevolid, function(actor,lastcamp,curcamp)
    if lastcamp ~= curcamp then
        _ChangeCamp(actor,lastcamp,curcamp)
    end
    WuXun_Login(actor,true)
end, wuxun)



-- -- 死亡事件监听
-- GameEvent.add(EventCfg.onPlayDie, function(actor, kill)
--     -- 玩家击杀触发
--     if isplayer(kill) then
--         _onplaydie(actor, kill)
--     end
-- end, wuxun)
-- 打怪获得武勋（需金符，指定地图，转职日上限，等级差同 custcalcgain 门槛，满额不给比例打折）
local function _getMonWuXunDailyCap(relevel)
    relevel = tonumber(relevel) or 0
    if relevel < 1 then
        return 0
    end
    local cap = wuxun_mon_cfg.DailyCapByRelevel and wuxun_mon_cfg.DailyCapByRelevel[relevel]
    if cap then
        return cap
    end
    if relevel >= 3 then
        return tonumber(wuxun_mon_cfg.DailyCapDefault) or 3000
    end
    return 0
end

local function _canMonKillGrantWuXun(actor, mon)
    local DecayData = SysConstant_cfg["ObtainDecayYL"] and SysConstant_cfg["ObtainDecayYL"]['Value']
    if not DecayData then
        return false
    end
    local playLv = level(actor)
    local monLv = level(mon)
    local monOverLimit = tonumber(SysConstant_cfg['MonOverPlayerLimitLevel'] and SysConstant_cfg['MonOverPlayerLimitLevel']['Value'])
    if monOverLimit and monLv - playLv >= monOverLimit then
        return false
    end
    local defLevel = playLv - monLv
    if defLevel > #DecayData then
        return false
    end
    if DecayData[defLevel] and DecayData[defLevel][2] == 0 then
        return false
    end
    return true
end
local function _getWuJiPillBonus(actor)
    local capBonus = tonumber(gethumvar(actor, VarCfg.U_WuJiDayCapBonus)) or 0
    if capBonus <= 0 then
        return 0, 0
    end
    local killBonus = tonumber(gethumvar(actor, VarCfg.U_WuJiKillBonus)) or 0
    return capBonus, killBonus
end

local function _onKillMonForWuXun(actor, mon, mapid, monidx)
    if not actor or not isplayer(actor) or not mon then
        return
    end
    if wuxun_mon_cfg.needJinFu ~= false and not getJinFu(actor) then
        return
    end
    mapid = tostring(mapid or "")
    local reward = wuxun_mon_cfg.MapReward and wuxun_mon_cfg.MapReward[mapid]
    reward = tonumber(reward) or 0
    if reward <= 0 then
        return
    end
    local relevel = tonumber(targetinfo(actor, "RELEVEL")) or 0
    local wujiCapBonus, wujiKillBonus = _getWuJiPillBonus(actor)
    local dayCap = _getMonWuXunDailyCap(relevel) + wujiCapBonus
    if dayCap <= 0 then
        return
    end
    if not _canMonKillGrantWuXun(actor, mon) then
        return
    end
    local dayGot = tonumber(gethumvar(actor, VarCfg.U_MonWuXunDayGot)) or 0
    if dayGot >= dayCap then
        return
    end
    local gain = reward + wujiKillBonus
    if dayGot + gain > dayCap then
        gain = dayCap - dayGot
    end
    if gain <= 0 then
        return
    end
    changemoney(actor, 8, "+", gain)
    sethumvar(actor, VarCfg.U_MonWuXunDayGot, dayGot + gain)
end

GameEvent.add(EventCfg.onKillMon, _onKillMonForWuXun, wuxun)

-- 穿戴称号触发
GameEvent.add(EventCfg.onClientTakeOnTitle, function(actor, titleEquip)
    activetitle(actor, titleEquip)  
    -- 称号显示与显示位置需要自己调整
    -- seticonid  设置称号显示
    if ItemEquip_cfg[titleEquip] and ItemEquip_cfg[titleEquip]['Model'] then
        local titleID = ItemEquip_cfg[titleEquip]['Model']  -- 获取称号ID
        seticonid(actor, 0, titleID)  -- 更新称号
        local camp = targetinfo(actor, "GOODEVILID")  --(0=无阵营 1=正派 2=邪派)     -- 获取阵营
        local WuXun_Level  = gethumvar(actor,VarCfg.U_WuXun_Level) or 0     -- 当前武勋等级
        if wuxun_data[WuXun_Level] and wuxun_data[WuXun_Level]['WuXunEffect'] and camp > 0 then
            local effectid = wuxun_data[WuXun_Level]['WuXunEffect'][camp] or 0  
            changescriptappear(actor, 12, effectid)  -- 武勋特效
        end
    end
end, wuxun)

-- 是否武勋称号（配置表 420001 等）
local function isWuXunTitle(titleEquip)
    titleEquip = tonumber(titleEquip) or 0
    if titleEquip <= 0 then return false end
    for lv = 2, #wuxun_data do
        if wuxun_data[lv] and wuxun_data[lv]['WuXunEquip'] then
            for c = 1, 2 do
                if tonumber(wuxun_data[lv]['WuXunEquip'][c]) == titleEquip then
                    return true
                end
            end
        end
    end
    return false
end

-- 脱下称号触发
GameEvent.add(EventCfg.onClientTakeOffTitle, function(actor, titleEquip)
    unactivetitle(actor, titleEquip)
    if isWuXunTitle(titleEquip) then
        seticonid(actor, 0, 0)
        changescriptappear(actor, 12, 0)
    end
end, wuxun)


Message.RegisterNetMsg(ssrNetMsgCfg.wuxun, wuxun)
return wuxun




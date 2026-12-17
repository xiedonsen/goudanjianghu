-- 装备锻造相关功能模块
EquipDuanZao = {}
local filname = "EquipDuanZao"

-- 配置表加载
local EquipQHTab          = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")       -- 装备强化配置
local EquipQHItemTab      = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHItemTab.lua")   -- 装备强化材料配置 提升材料 幸运符  
local EquipFYTab          = require("Envir/QuestDiary/game_config/cfgcsv/EquipFYTab.lua")       -- 装备加工配置
local EquipHCTab          = require("Envir/QuestDiary/game_config/cfgcsv/EquipHCTab.lua")       -- 装备合成配置
local EquipQHEffectShow   = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHEffectShow.lua")-- 装备强化特效展示配置  配置左右手特效
local EquipShanSuc        = require("Envir/QuestDiary/game_config/cfgcsv/EquipShanSuc.lua")     -- 装备闪值配置
local ZHUHE_GOLD_COST = 1000000    -- 组合固定消耗金币
local QH_BIND_EQUIP_STONE_ID = 5006    -- 新手强化石：用此石强化后装备变绑定

-- 获取登录运势增加成功率
local function getLogin_luckyAddSuc(actor, type)
    local Login_lucky = gethumvar(actor, VarCfg.T_Activity_Login_lucky) or ""
    if Login_lucky ~= "" then
        Login_lucky = json2tbl(Login_lucky)
    else
        Login_lucky = {}
    end
    if Login_lucky["type"] == type then
        return Login_lucky["value"] or 0
    else
        return 0
    end
end
-- qianghua material limit (stdmode/itemtype/limitpos/limitJob)
local function checkQHMaterialLimit(actor, itemId, stdmode, needItemtype)
    itemId = tonumber(itemId) or 0
    if itemId == 0 then
        return true
    end
    local tab = EquipQHItemTab[itemId]
    if not tab then
        sendmsg(actor, 9, "材料道具无效")
        return false
    end
    if needItemtype and tab.itemtype ~= needItemtype then
        sendmsg(actor, 9, "材料类型不正确")
        return false
    end
    if tab.limitpos then
        local ok = false
        for _, v in ipairs(tab.limitpos) do
            if v == stdmode then
                ok = true
                break
            end
        end
        if not ok then
            sendmsg(actor, 9, "请使用对应装备的材料道具")
            return false
        end
    end
    if tab.limitJob then
        local jobId = job(actor) or 0
        local ok = false
        for _, v in ipairs(tab.limitJob) do
            if v == jobId then
                ok = true
                break
            end
        end
        if not ok then
            sendmsg(actor, 9, "请使用对应职业的材料道具")
            return false
        end
    end
    return true
end

-- 放入装备 强化随机成功率计算
function EquipDuanZao.getQHSuccessOne(actor,data)
    local equipmakeIndex = data.MakeIndex
    local itemObj = itemobjbymakeindex(actor, equipmakeIndex)
    local stdMode = data.StdMode
    -- 随机到的成功率
    local WeightTab = EquipShanSuc[1][1].Weight
    local index,num  = 1,0
    local sum = math.random(1, 10000)
    for i = 1, #WeightTab do
        num = num + WeightTab[i]
        if sum <= num then
            index = i
            break
        end
    end
    local Success = EquipShanSuc[1][index].Success
    
    -- 是否真提供成功率
    local sumTrue = math.random(1, 10000)
    if sumTrue > EquipShanSuc[1][index].IsTrue[1] then
        Success = 0
    end
    -- 成功概率
    -- if tonumber(stdMode) == 53 then
    --     Success = 100
    -- end
    sethumvar(actor, VarCfg.N_QH_SuccessOne, Success)
    -- 发送消息更新客户端
    if clientflag(actor) == 1 then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "OnGetQHSuccessOne", {SuccessOne = Success,index = index,equipmakeIndex = equipmakeIndex,equipStdMode = stdMode,isbag = data.isbag})
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "OnGetQHSuccessOne", {SuccessOne = Success,index = index,equipmakeIndex = equipmakeIndex,equipStdMode = stdMode,isbag = data.isbag})
    end
end
-- 放入材料 强化随机成功率计算
function EquipDuanZao.getQHSuccessTwo(actor,data)
    local equipmakeIndex = data.MakeIndex
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    local itemID = data.itemID
    -- 随机到的成功率
    local WeightTab = EquipShanSuc[2][1].Weight
    local index,num  = 1,0
    local sum = math.random(1, 10000)
    for i = 1, #WeightTab do
        num = num + WeightTab[i]
        if sum <= num then
            index = i
            break
        end
    end
    
    -- 成功概率
    local Success = EquipShanSuc[2][index].Success
    
    -- 是否真提供成功率
    local sumTrue = math.random(1, 10000)
    if sumTrue > EquipShanSuc[1][index].IsTrue[1] then
        Success = 0
    end
    
    sethumvar(actor, VarCfg.N_QH_SuccessTwo, Success)
    -- 发送消息更新客户端
    if clientflag(actor) == 1 then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "OnGetQHSuccessTwo", {SuccessTwo = Success,index = index,equipmakeIndex = equipmakeIndex,itemID = itemID})
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "OnGetQHSuccessTwo", {SuccessTwo = Success,index = index,equipmakeIndex = equipmakeIndex,itemID = itemID})
    end
    
end

--放入材料 装备当材料 组合 
function EquipDuanZao.getQHSuccessThree(actor,data)
    local equipmakeIndex = data.MakeIndex
    local stdMode = data.StdMode
    -- 发送消息更新客户端
    if clientflag(actor) == 1 then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "OnGetQHSuccessThree", {SuccessThree = Success,index = index,equipmakeIndex = equipmakeIndex,equipStdMode = stdMode,isbag = data.isbag})
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "OnGetQHSuccessThree", {SuccessThree = Success,index = index,equipmakeIndex = equipmakeIndex,equipStdMode = stdMode,isbag = data.isbag})
    end
end

-- 打开锻造界面
function EquipDuanZao.openshow(actor, page)
    page = tonumber(page) or 1
    local isget = gethumvar(actor, "U1") or 0
    Message.sendmsgEx(actor, "EquipDuanZao", "Open", {})
end

--- 强化
-- @param actor 玩家对象
-- @param data 参数表
function EquipDuanZao.qianghua(actor, data)
    local equipmakeIndex = tostring(data[4])
    local xhitemid = tonumber(data[1])   -- 幸运符道具
    local xhitemid2 = tonumber(data[2])  -- 提升类道具
    local xhitemid3 = tonumber(data[3])  
    local gxybxh = tonumber(data[5])
    local isbag = tonumber(data[6])
    if equipmakeIndex == "0" then return end
    linkitembymakeindex(actor, equipmakeIndex)
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local equipID = tonumber(getiteminfo(equipObj, "INDEX") or 0)
    local posindex = 0
    for i=1,#EquipQHTab do
        if stdmode == EquipQHTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipQHTab[posindex] then
        return
    end
    local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0) -- 强化等级
    local attrqhlv = 0                                             -- 额外强化等级属性 额外武器强化等级 额外防具强化等级
    local isWuQi = stdmode == 5
    if isbag == 0 then
        if isWuQi then
            attrqhlv = abil(actor, 157)
        else
            attrqhlv = abil(actor, 158)
        end
    end
    local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)  --已镶嵌合成石数量
    local nextlv = qhlv + 1
    local falselv = qhlv - 1 <= 0 and 0 or qhlv - 1
    
    -- 强化等级上限判断  强化15级以上或者加工装备失败
    -- if qhlv >= 15 or posindex > 5 then
    falselv = -1 -- 装备损坏
    -- end
    if nextlv > EquipQHTab[posindex]['maxLv'] then
        sendmsg(actor, 9, "已达到当前强化等级上限！")
        return
    end
    
    -- 材料消耗：按配置自动识别强化石，无需手动放槽
    local xhIndex = hclv + 1
    local xhitemtab = EquipQHTab[posindex]['xhitemList'] and EquipQHTab[posindex]['xhitemList'][xhIndex]
    if not xhitemtab then
        sendmsg(actor, 9, "强化石配置错误！")
        return
    end
    local stoneNum = xhitemtab[3] or 0
    local stoneId = xhitemtab[2] or 0
    -- 兼容：客户端仍可指定同类型强化石（如新手强化石5006）
    if xhitemid3 and xhitemid3 > 0 then
        if not EquipQHItemTab[xhitemid3] or EquipQHItemTab[xhitemid3].itemtype ~= 5 then
            sendmsg(actor, 9, "强化石不足")
            return
        end
        if not checkQHMaterialLimit(actor, xhitemid3, stdmode, 5) then return end
        stoneId = xhitemid3
    end
    if not stoneId or stoneId == 0 or stoneNum <= 0 then
        sendmsg(actor, 9, "强化石配置错误！")
        return
    end
    
    if not checkQHMaterialLimit(actor, xhitemid, stdmode, 1) then return end
    if not checkQHMaterialLimit(actor, xhitemid2, stdmode, 2) then return end
    
    local name, num = Player.checkItemNumByTable(actor, {{stoneId, stoneNum}})
    if name then
        sendmsg(actor, 9, "强化石不足")
        return
    end
    
    -- 是否新手强化石（强化后绑装备）
    local bindEquipAfterQH = (stoneId == QH_BIND_EQUIP_STONE_ID)
    
    -- 银两消耗 ItemEquip_cfg
    if ItemEquip_cfg[equipID] and ItemEquip_cfg[equipID]['EnhancementCost'] then
        local needYLTab = ItemEquip_cfg[equipID]['EnhancementCost'] or {}
        if needYLTab[nextlv] then
            local name, num = Player.checkItemNumByTable(actor, {{1,needYLTab[nextlv]}})       -- 判断银两数量
            if name then    -- 数量不足
                sendmsg(actor, 9, "" .. name .. "不足")    
                return
            end
        end
    end

    -- 强化操作间隔 1 秒（须在扣元宝/扣强化石等一切消耗之前）
    local QH_CD_SEC = 1
    local now = os.time()
    local cdEnd = gettempint(actor, "强化冷却时间") or 0
    if cdEnd >= now then
        local remain = cdEnd - now
        if remain < 1 then
            remain = 1
        end
        sendmsg(actor, 9, "强化操作过快，请" .. remain .. "秒后再试")
        return
    end
    settempint(actor, "强化冷却时间", now + QH_CD_SEC)
    
    -- 播放音效id 音效index 职业 职业音效index
    local soundID,soundIndex,soundGender,soundGenderIndex = 0,0,gender(actor),0
    
    -- 成功率计算
    local basesuc = EquipQHTab[posindex]['sucjl_arr'][nextlv]
    local SuccessOne = gethumvar(actor, VarCfg.N_QH_SuccessOne) or 0
    local SuccessTwo = gethumvar(actor, VarCfg.N_QH_SuccessTwo) or 0
    local basesuc = basesuc + SuccessOne + SuccessTwo
    local sum = math.random(1, 100)
    if gxybxh == 1 then
        local ybnum = getItemNum(actor, "元宝")
        local needyb = EquipQHTab[posindex]['addsucc_arr'][1]
        if ybnum < needyb then
            sendmsg(actor, 9, "元宝不足！！")
            return
        end
        delItemNum(actor, "元宝", needyb)
        basesuc = basesuc + EquipQHTab[posindex]['addsucc_arr'][2]
    end
    
    -- 是否pc
    local ispc = clientflag(actor) == 1
    -- 材料消耗
    -- 消耗道具（按槽位放入的强化石ID扣，支持143与5006）
    Player.takeItemByTable(actor, {{stoneId, stoneNum}})
    if ItemEquip_cfg[equipID] and ItemEquip_cfg[equipID]['EnhancementCost'] then
        local needYLTab = ItemEquip_cfg[equipID]['EnhancementCost'] or {}
        if needYLTab[nextlv] then
            Player.takeItemByTable(actor, {{1,needYLTab[nextlv]}}) -- 消耗银两
        end
    end
    
    -- 幸运符道具
    if EquipQHItemTab[xhitemid] then
        local minlv, maxlv = EquipQHItemTab[xhitemid]['level_arr'][1], EquipQHItemTab[xhitemid]['level_arr'][2]
        if qhlv >= minlv and qhlv <= maxlv then
            delItemNum(actor, xhitemid, 1)
            if EquipQHItemTab[xhitemid]['addsuccess'] then
                basesuc = basesuc + EquipQHItemTab[xhitemid]['addsuccess']
            end
        end
    end
    
    -- 提升道具
    local useitem2flag = false
    if EquipQHItemTab[xhitemid2] then
        local minlv, maxlv = EquipQHItemTab[xhitemid2]['level_arr'][1], EquipQHItemTab[xhitemid2]['level_arr'][2]
        if qhlv >= minlv and qhlv <= maxlv then
            delItemNum(actor, xhitemid2, 1)
            useitem2flag = true
            if EquipQHItemTab[xhitemid2]['addsuccess'] then
                basesuc = basesuc + EquipQHItemTab[xhitemid2]['addsuccess']
            end
        end
    end
    
    -- 运势加成
    local luckySuc = posindex <= 5 and getLogin_luckyAddSuc(actor, 2) or getLogin_luckyAddSuc(actor, 3)
    basesuc = basesuc + luckySuc
    -- 检测是否有 无极金尊符 升级加成
    local attrSuc = (abil(actor, 153)/100) or 0
    basesuc = basesuc + attrSuc
    
    
    -- 强化结果判定
    if sum > basesuc then
        if useitem2flag then
            falselv = EquipDuanZao.itemTSfalse(actor, xhitemid2, falselv, qhlv)
        end
        -- 播放音效
        soundGenderIndex = soundGender*2+2
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlayFailEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlayFailEffect")
        end
        if falselv == -1 then
            if isbag == 1 then
                delitembymakeindex(actor, equipmakeIndex)
            else
                delbodybymakeindex(actor, equipmakeIndex)
                changescriptappear(actor, 10, 0)
                changescriptappear(actor, 11, 0)
            end
            sendmsg(actor, 9, "强化失败!装备已损坏！")
            if ispc then
                Message.sendmsgEx(actor, "PcEquipDuanZao", "UpdataQH", { param1 = 0, param2 = 0 })
            else
                Message.sendmsgEx(actor, "EquipDuanZao", "UpdataQH", { param1 = 0, param2 = 0 })
            end
            return
        else
            sendmsg(actor, 9, "强化失败!当前装备强化等级：" .. falselv)
            nextlv = falselv        
        end
    else
        if useitem2flag then
            nextlv = EquipDuanZao.itemTSSuc(actor, xhitemid2, nextlv, qhlv)
        end
        if nextlv > EquipQHTab[posindex]['maxLv'] then
            nextlv = EquipQHTab[posindex]['maxLv']
        end
        sendmsg(actor, 9, "强化成功!当前装备强化等级：" .. nextlv)
        
        -- 强化等级大于8级：全服弹窗
        if nextlv >= 6 then
            local roleName = targetinfo(actor, "NAME") or ""
            local equipName = getiteminfo(equipObj, "NAME") or ""
           local RoleEventTxt = "恭喜玩家[color=#FFFF00]" .. roleName .. "[/color]成功将[color=#FFFF00]" .. equipName .. "[/color]强化至[color=#FFFF00]" .. nextlv .. "级[/color]"
            local sMsgData = {
                msgid = "强化全服弹窗",
                roleName = roleName, --玩家名
                RoleEventTxt = RoleEventTxt, --全服弹窗内容
            }
            local jsonStr = tbl2json(sMsgData)
            --sendmymsg(actor, 21020, 0, 0, 0, jsonStr)
            local list = getplaylist() or {}
            for _, pid in pairs(list) do
                if pid then
                    sendmymsg(pid, 21020, 0, 0, 0, jsonStr)
                end
            end
        end
        
        -- 播放音效
        soundGenderIndex = soundGender*2+1
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlaySuccessEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlaySuccessEffect")
        end
    end
    
    local showLevel = nextlv
    local attrTitle = "[color=#FF0000]强化" .. nextlv .."级[/color]"
    if isbag == 0 then
        showLevel = nextlv + attrqhlv
        if attrqhlv > 0 then
            attrTitle = "[color=#FF0000]强化" .. nextlv .."级(+" .. attrqhlv .. ")[/color]"
        end
    end
    -- 修改装备标记值  真实 不带附加等级值
    changeitemaddvalue(actor, equipObj, 0, "=", nextlv)
    -- 修改装备标记值 显示  带附加等级值
    changeitemaddvalue(actor, equipObj, 4, "=", showLevel)
    
    local attrIndex = showLevel > #EquipQHTab[posindex]['attridList'] and #EquipQHTab[posindex]['attridList'] or showLevel
    -- 属性刷新
    if nextlv == 0 then
        clearcustomitemabil(actor, equipObj, 0)
    else
        clearcustomitemabil(actor, equipObj, 0)
        changecustomitemtext(actor, equipObj, 0, attrTitle)
        if type(EquipQHTab[posindex]['attridList'][attrIndex]) == "number" then
            changecustomitemabil(actor, equipObj, 0, 1, EquipQHTab[posindex]['attridList'][attrIndex], EquipQHTab[posindex]['attrList'][attrIndex])
        else
            for i = 1, #EquipQHTab[posindex]['attridList'][attrIndex] do
                changecustomitemabil(actor, equipObj, 0, i, EquipQHTab[posindex]['attridList'][attrIndex][i], EquipQHTab[posindex]['attrList'][attrIndex][i])
            end
        end
    end
    if isbag ~= 1 then 
        EquipDuanZao.showWeaponEffect(actor, equipObj)
    end
    
    -- 更新赋予属性
    local fyposindex = 0
    for i=1,#EquipFYTab do
        if stdmode == EquipFYTab[i]['stdmode'] then
            fyposindex = i
            break
        end
    end
    if EquipFYTab[fyposindex] then
        local limitLv = EquipFYTab[fyposindex]['extraLv'] or 5
        local eqfylv = (showLevel - limitLv) > 0 and (showLevel - limitLv) or 0
        local fylv = tonumber(getiteminfo(equipObj, "INTVALUE1") or 0)
        local attridindex = 0
        local fyaxid = tonumber(custitemattinfo(actor, equipObj.."_1_1_ID")) or 0
        if fyaxid > 0 then
            for j=1,#EquipFYTab[fyposindex]['attrid_arr'] do
                if fyaxid == EquipFYTab[fyposindex]['attrid_arr'][j] then
                    attridindex = j
                    break
                end
            end
            local attrName = EquipFYTab[fyposindex]['attrname'][attridindex]
            EquipDuanZao.fuyuAttr(actor, equipObj,fyposindex,attridindex,attrName, fylv, eqfylv)
        end
    end
    
    -- 新手强化石：强化后装备变绑定
    if bindEquipAfterQH and equipObj then
        setitembindstate(actor, equipObj, ConstCfg.binding)
    end
    
    updateitemtoclient(actor, equipObj)
    
    if ArmorQHSuit and ArmorQHSuit.refresh then
        ArmorQHSuit.refresh(actor)
    end
    
    -- 强化次数事件触发
    if posindex <= 5 then
        GameEvent.push(EventCfg.onQiangHua, actor, sum > basesuc)
    end
    
    if ispc then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "UpdataQH", { param1 = 1, param2 = nextlv })
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "UpdataQH", { param1 = 1, param2 = nextlv })
    end
    
end

-- 赋予属性
function EquipDuanZao.fuyu(actor, data)
    local equipmakeIndex = tostring(data[4])
    local xhitemid = tonumber(data[1])
    local xhitemid2 = tonumber(data[2])
    local xhitemid3 = tonumber(data[3])
    local gxybxh = tonumber(data[5])
    local isbag = tonumber(data[6])
    if equipmakeIndex == "0" then return end
    
    linkitembymakeindex(actor, equipmakeIndex)
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local posindex = 0
    for i=1,#EquipFYTab do
        if stdmode == EquipFYTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipFYTab[posindex] then
        return
    end
    local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE4") or 0)
    local limitLv = EquipFYTab[posindex]['extraLv'] or 5
    local eqfylv = (qhlv - limitLv) > 0 and (qhlv - limitLv) or 0
    local fylv = tonumber(getiteminfo(equipObj, "INTVALUE1") or 0)
    local nextlv = fylv + 1
    local falselv = 0
    
    -- 强化等级上限判断
    if nextlv > EquipFYTab[posindex]['maxLv'] then
        sendmsg(actor, 9, "已达到当前赋予等级上限！")
        return
    end
    
    -- 属性石道具判断
    if not EquipQHItemTab[xhitemid3] then
        sendmsg(actor, 9, "请选择属性石道具！")
        return
    end
    local attridindex = EquipQHItemTab[xhitemid3]['fyattrid']
    local attrName = EquipFYTab[posindex]['attrname'][attridindex]
    local attrid = EquipFYTab[posindex]['attrid_arr'][attridindex]
    local fyaxid = custitemattinfo(actor, equipObj.."_1_1_ID")
    if fyaxid ~= attrid and fyaxid ~= 0 then
        sendmsg(actor, 9, "请选择对应属性石道具！")
        return
    end
    
    -- 播放音效id 音效index 职业 职业音效index
    local soundID,soundIndex,soundGender,soundGenderIndex = 0,0,gender(actor),0
    
    -- 是否pc
    local ispc = clientflag(actor) == 1
    
    -- 成功率计算
    local sum = math.random(1, 100)
    local basesuc = EquipFYTab[posindex]['sucjl_arr'][nextlv]
    -- 勾选元宝：先扣 500 普通元宝；判定前将成功率直接设为 100%
    if gxybxh == 1 then
        local needyb = (EquipFYTab[posindex]['addsucc_arr'] and EquipFYTab[posindex]['addsucc_arr'][1]) or 500
        local ybnum = getItemNum(actor, "元宝")
        if ybnum < needyb then
            sendmsg(actor, 9, "元宝不足！！")
            return
        end
        delItemNum(actor, "元宝", needyb)
    end
    
    -- 幸运符道具
    if EquipQHItemTab[xhitemid] then
        local minlv, maxlv = EquipQHItemTab[xhitemid]['level_arr'][1], EquipQHItemTab[xhitemid]['level_arr'][2]
        if fylv >= minlv and fylv <= maxlv then
            delItemNum(actor, xhitemid, 1)
            if EquipQHItemTab[xhitemid]['addsuccess'] then
                basesuc = basesuc + EquipQHItemTab[xhitemid]['addsuccess']
            end
        end
    end
    
    -- 提升道具
    local useitem2flag = false
    if EquipQHItemTab[xhitemid2] then
        local minlv, maxlv = EquipQHItemTab[xhitemid2]['level_arr'][1], EquipQHItemTab[xhitemid2]['level_arr'][2]
        if fylv >= minlv and fylv <= maxlv then
            delItemNum(actor, xhitemid2, 1)
            useitem2flag = true
            if EquipQHItemTab[xhitemid2]['addsuccess'] then
                basesuc = basesuc + EquipQHItemTab[xhitemid2]['addsuccess']
            end
        end
    end
    
    if falselv < 0 then falselv = 0 end
    delItemNum(actor, xhitemid3, 1)
    
    -- 运势加成
    local luckySuc = getLogin_luckyAddSuc(actor, 4)
    basesuc = basesuc + luckySuc
    -- 检测是否有 无极金尊符 升级加成
    local attrSuc = (abil(actor, 153)/100) or 0
    basesuc = basesuc + attrSuc
    -- 勾选元宝后成功率固定 100%
    if gxybxh == 1 then
        basesuc = 100
    end
    
    -- 赋予结果判定
    if sum > basesuc then
        if useitem2flag then
            falselv = EquipDuanZao.itemTSfalse(actor, xhitemid2, falselv, fylv)
        end
        sendmsg(actor, 9, "赋予属性失败!当前装备"..attrName.."等级：" .. falselv)
        nextlv = falselv
        -- 播放音效
        soundGenderIndex = soundGender*2+2
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlayFailEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlayFailEffect")
        end
    else
        if useitem2flag then
            nextlv = EquipDuanZao.itemTSSuc(actor, xhitemid2, nextlv, fylv)
        end
        -- 属性水晶符跳级后封顶，与强化逻辑一致
        if nextlv > EquipFYTab[posindex]['maxLv'] then
            nextlv = EquipFYTab[posindex]['maxLv']
        end
        sendmsg(actor, 9, "赋予属性成功!当前装备"..attrName.."等级：" .. nextlv)
        -- 播放音效
        soundGenderIndex = soundGender*2+1
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlaySuccessEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlaySuccessEffect")
        end
    end
    
    -- 修改装备标记值
    changeitemaddvalue(actor, equipObj, 1, "=", nextlv)
    EquipDuanZao.fuyuAttr(actor, equipObj,posindex,attridindex,attrName, nextlv, eqfylv)
    
    updateitemtoclient(actor, equipObj)
    
    if ispc then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "UpdataFY", { param1 = 1, param2 = nextlv })
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "UpdataFY", { param1 = 1, param2 = nextlv })
    end
    
end

-- 赋予属性更新
function EquipDuanZao.fuyuAttr(actor, equipObj,posindex,attridindex,attrName, fylv, eqfylv)
    if not EquipFYTab[posindex]['extraLv'] then
        eqfylv = 0
    end
    -- 属性刷新 
    clearcustomitemabil(actor, equipObj, 1)
    local newlv = (fylv + eqfylv) > #EquipFYTab[posindex]['attrList'][attridindex] and #EquipFYTab[posindex]['attrList'][attridindex] or (fylv + eqfylv)
    if fylv > 0 and newlv > 0 then
        if eqfylv > 0 then
            changecustomitemtext(actor, equipObj, 1, "[color=#FF00FF]"..attrName.."：" .. fylv .. "+" .. eqfylv .. "阶段[/color]")
        else
            changecustomitemtext(actor, equipObj, 1, "[color=#FF00FF]"..attrName.."：" .. fylv .. "阶段[/color]")
        end
        local attrid = EquipFYTab[posindex]['attrid_arr'][attridindex]
        local value = EquipFYTab[posindex]['attrList'][attridindex][newlv]
        changecustomitemabil(actor, equipObj, 1, 1, attrid, value)
    end
    
end
-- 合成石与装备等级带：金刚石/寒玉石<80级；混元/冰魄>=80级
local HC_STONE_EQUIP_SPLIT_LV = 80

local function getEquipNeedLevelByItemId(equipItemId)
    local need = ItemEquip_cfg[equipItemId] and ItemEquip_cfg[equipItemId]['Need'] or ""
    local lvdata = Strsplit(need, "#")
    return tonumber(lvdata[3]) or 0
end

local function checkHcStoneEquipLevel(actor, hcsid, equipItemId)
    if not EquipQHItemTab[hcsid] or EquipQHItemTab[hcsid].itemtype ~= 3 then
        return true
    end
    local stoneCfg = Item_cfg[hcsid]
    local qhCfg = EquipQHItemTab[hcsid]
    local showName = stoneCfg and (stoneCfg.ShowName or stoneCfg.Name) or ""
    local fullName = stoneCfg and stoneCfg.Name or ""
    local tabName = qhCfg and qhCfg.itemname or ""
    local nameStr = showName ~= "" and showName or fullName
    if nameStr == "" then
        nameStr = tabName
    end
    -- 热血石不走80级分界
    if string.find(nameStr, "热血石", 1, true) or string.find(tabName, "热血石", 1, true) then
        return true
    end
    local equipLv = getEquipNeedLevelByItemId(equipItemId)
    local isHighStone = false
    local isLowStone = false
    if string.find(nameStr, "混元", 1, true) or string.find(nameStr, "冰魄", 1, true)
    or string.find(fullName, "混元", 1, true) or string.find(fullName, "冰魄", 1, true)
    or string.find(tabName, "混元", 1, true) or string.find(tabName, "冰魄", 1, true) then
        isHighStone = true
    elseif string.find(nameStr, "金刚石", 1, true) or string.find(nameStr, "寒玉石", 1, true)
    or string.find(fullName, "金刚石", 1, true) or string.find(fullName, "寒玉石", 1, true)
    or string.find(tabName, "金刚石", 1, true) or string.find(tabName, "寒玉石", 1, true) then
        isLowStone = true
    end
    if isHighStone then
        if equipLv < HC_STONE_EQUIP_SPLIT_LV then
            sendmsg(actor, 9, "请使用对应等级的合成石道具！")
            return false
        end
    elseif isLowStone then
        if equipLv >= HC_STONE_EQUIP_SPLIT_LV then
            sendmsg(actor, 9, "请使用对应等级的合成石道具！")
            return false
        end
    end
    return true
end

-- 合成（支持指定孔位镶嵌/覆盖替换；未传 slotIndex 时保持旧版顺序填下一空孔）
function EquipDuanZao.hecheng(actor, data)
    local equipmakeIndex = tostring(data[4])
    local xhitemid = tonumber(data[1])
    local xhitemid2 = tonumber(data[2])
    local xhitemid3 = tonumber(data[3]) or 0
    local xhitem3makeIndex = tostring(data[5])
    local gxybxh = tonumber(data[6])
    local slotIndex = data[8] ~= nil and tonumber(data[8]) or nil
    if equipmakeIndex == "0" then
        return
    end
    if xhitem3makeIndex == "0" then
        sendmsg(actor, 9, "请选择合成石道具！")
        return
    end
    local itemObj = itemobjbymakeindex(actor, xhitem3makeIndex)
    local hcsid = tonumber(getiteminfo(itemObj, "INDEX"))
    
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    linkitembymakeindex(actor, equipmakeIndex)
    local itemid = tonumber(getiteminfo(equipObj, "INDEX") or 0)
    if not EquipQHItemTab[hcsid] then
        sendmsg(actor, 9, "请选择合成石道具！")
        return
    end
    if EquipQHItemTab[hcsid].limitLevel then
        local need = ItemEquip_cfg[itemid]['Need'] or ""
        local lvdata = Strsplit(need, "#")
        local equipLv = tonumber(lvdata[3]) or 0
        local EquipQHData = EquipQHItemTab[hcsid].limitLevel
        local limitMinLv,limitMaxLv = EquipQHData[1],EquipQHData[2]
        if equipLv < limitMinLv or equipLv > limitMaxLv then
            sendmsg(actor, 9, "请使用对应等级的合成石道具！")
            return
        end
    end
    if not checkHcStoneEquipLevel(actor, hcsid, itemid) then
        return
    end
    
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local posindex = 0
    for i=1,#EquipHCTab do
        if stdmode == EquipHCTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipHCTab[posindex] then
        return
    end
    local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)  --已镶嵌合成石数量
    local hccnum = ItemEquip_cfg[itemid]['SyntheticStone'] or 0
    local isReplace = false
    local targetSlot = hclv  -- 默认：下一空孔（0-based）
    if slotIndex ~= nil then
        if slotIndex < 0 or slotIndex > 3 or (hccnum > 0 and slotIndex >= hccnum) then
            sendmsg(actor, 9, "请选择正确的合成孔位！")
            return
        end
        if slotIndex < hclv then
            isReplace = true
            targetSlot = slotIndex
        elseif slotIndex == hclv then
            targetSlot = slotIndex
        else
            sendmsg(actor, 9, "请先按顺序合成前面的孔位！")
            return
        end
    end
    local rateIndex = targetSlot + 1
    if not isReplace then
        if rateIndex > hccnum then
            sendmsg(actor, 9, "已达到当前装备合成槽上限！")
            return
        end
    end
    if not EquipQHItemTab[xhitemid3] then
        sendmsg(actor, 9, "请选择合成石道具！")
        return
    end
    -- 银两消耗 ItemEquip_cfg
    if ItemEquip_cfg[itemid] and ItemEquip_cfg[itemid]['SynthesisCost'] then
        local needYL = ItemEquip_cfg[itemid]['SynthesisCost'] or 0
        local name, num = Player.checkItemNumByTable(actor, {{1,needYL}})
        if name then
            sendmsg(actor, 9, "" .. name .. "不足")    
            return
        end
    end
    
    local soundID,soundIndex,soundGender,soundGenderIndex = 0,0,gender(actor),0
    
    local sum = math.random(1,10000)
    local basesuc = EquipHCTab[posindex]['EquipHCRatio_arr'][rateIndex] or 0
    if gxybxh == 1 then
        local ybnum = getItemNum(actor,"元宝")
        local needyb = EquipHCTab[posindex]['addsucc_arr'][1]
        if ybnum < needyb then
            sendmsg(actor, 9, "元宝不足！！")
            return
        end
        delItemNum(actor,"元宝",needyb)
        basesuc = basesuc+EquipHCTab[posindex]['addsucc_arr'][2]
    end
    Player.takeItemByTable(actor, {{hcsid,1}})
    if ItemEquip_cfg[itemid] and ItemEquip_cfg[itemid]['SynthesisCost'] then
        local needYL = ItemEquip_cfg[itemid]['SynthesisCost'] or 0
        Player.takeItemByTable(actor, {{1,needYL}})
    end
    if EquipQHItemTab[xhitemid] then   --幸运符道具（按目标孔位判定）
        local minlv,maxlv = EquipQHItemTab[xhitemid]['level_arr'][1],EquipQHItemTab[xhitemid]['level_arr'][2]
        if targetSlot >= minlv and targetSlot <= maxlv then
            delItemNum(actor,xhitemid,1)
            if EquipQHItemTab[xhitemid]['addsuccess'] then
                basesuc = basesuc+EquipQHItemTab[xhitemid]['addsuccess']*100
            end
        end
    end
    local luckySuc = getLogin_luckyAddSuc(actor,1)
    basesuc = basesuc+luckySuc
    local attrSuc = (abil(actor, 153)/100) or 0
    basesuc = basesuc + attrSuc
    
    GameEvent.push(EventCfg.onHeCheng, actor, sum > basesuc)    
    
    local ispc = clientflag(actor) == 1
    
    if sum > basesuc then
        sendmsg(actor, 9, isReplace and "合成石替换失败！" or "镶嵌合成石失败！")
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao","UpdataHC",{param1=0, slotIndex=targetSlot})
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlayFailEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao","UpdataHC",{param1=0, slotIndex=targetSlot})
            Message.sendmsgEx(actor, "EquipDuanZao", "PlayFailEffect")
        end
        soundGenderIndex = soundGender*2+2
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        return
    else
        sendmsg(actor, 9, isReplace and "合成石替换成功！" or "镶嵌合成石成功！")
        soundGenderIndex = soundGender*2+1
        soundIndex = math.random(1,#EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlaySuccessEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlaySuccessEffect")
        end
    end
    
    if isReplace then
        setinlay(actor, equipObj, targetSlot, "-", 0)
        setinlay(actor, equipObj, targetSlot, "+", hcsid, 1, true)
    else
        setinlay(actor, equipObj, targetSlot, "+", hcsid, 1, true)
        changeitemaddvalue(actor, equipObj, 2, "=", hclv + 1)
    end
    updateitemtoclient(actor,equipObj)
    
    -- param1=0：保留面板并由客户端按槽回填；替换不改变孔数，不再强制清空
    if ispc then
        Message.sendmsgEx(actor, "PcEquipDuanZao","UpdataHC",{param1=0, slotIndex=targetSlot})
    else
        Message.sendmsgEx(actor, "EquipDuanZao","UpdataHC",{param1=0, slotIndex=targetSlot})
    end
end

--组合
function EquipDuanZao.zhuhe(actor,data)
    local eqObj = itemobjbymakeindex(actor, data.equipMakeIndex)
    local obj = itemobjbymakeindex(actor, data.clMakeIndex)
    if obj == 0 or eqObj == 0 then return end
    local name, num = Player.checkItemNumByTable(actor, {{1, ZHUHE_GOLD_COST}})
    if name then
        sendmsg(actor, 9, "" .. name .. "不足")
        return
    end
    -- linkitembymakeindex(actor, clMakeIndex)
    local clhclv = tonumber(itematt(actor, obj.."_2"))
    for i=1,clhclv do
        local bsid = getinlayinfo(actor, obj, (i-1), 1)
        setinlay(actor, eqObj, (i-1), "+", bsid, 1, true)
    end
    changeitemaddvalue(actor, eqObj, 2, "=", clhclv)  --已镶嵌数
    Player.takeItemByTable(actor, {{1, ZHUHE_GOLD_COST}})
    if tonumber(data.isBag) == 1 then
        --在背包
        delitembymakeindex(actor, data.clMakeIndex, 1)
    else
        --在身上
        delbodybymakeindex(actor, data.clMakeIndex, 1)
    end
    updateitemtoclient(actor,eqObj)  -- 将修改后的属性刷新到客户端q
    -- 是否pc
    local ispc = clientflag(actor) == 1
    if ispc then
        Message.sendmsgEx(actor, "PcEquipDuanZao","UpdataZH",{param1=0})
        Message.sendmsgEx(actor, "PcEquipDuanZao", "PlaySuccessEffect")
    else
        Message.sendmsgEx(actor, "EquipDuanZao","UpdataZH",{param1=0})
        Message.sendmsgEx(actor, "EquipDuanZao", "PlaySuccessEffect")
    end
end

-- 提升类道具：成功后效果（有 addlvWeight 按权重，否则均分）
function EquipDuanZao.itemTSSuc(actor, xhitemid2, nextlv, qhlv)
    local cfg = EquipQHItemTab[xhitemid2]
    if not cfg or not cfg.addlvmin then
        return nextlv
    end
    local addminlv = cfg.addlvmin
    local addmaxlv = cfg.addlvmax or addminlv
    local slotCount = addmaxlv - addminlv + 1
    if slotCount < 1 then
        return nextlv
    end
    
    local addLv = nil
    local weights = cfg.addlvWeight
    if type(weights) == "table" and #weights == slotCount then
        local sumW = 0
        for i = 1, slotCount do
            local w = tonumber(weights[i]) or 0
            if w > 0 then
                sumW = sumW + w
            end
        end
        if sumW > 0 then
            local roll = math.random(1, sumW)
            local acc = 0
            for i = 1, slotCount do
                local w = tonumber(weights[i]) or 0
                if w > 0 then
                    acc = acc + w
                    if roll <= acc then
                        addLv = addminlv + i - 1
                        break
                    end
                end
            end
        end
    end
    
    if not addLv then
        addLv = math.random(addminlv, addmaxlv)
    end
    nextlv = qhlv + addLv
    return nextlv
end

-- 提升类道具：失败后效果
function EquipDuanZao.itemTSfalse(actor, xhitemid2, falselv, qhlv)
    if EquipQHItemTab[xhitemid2]['dellv'] then
        if EquipQHItemTab[xhitemid2]['dellv'] > 0 then
            falselv = EquipQHItemTab[xhitemid2]['dellv']
        elseif EquipQHItemTab[xhitemid2]['dellv'] <= 0 then
            falselv = qhlv + EquipQHItemTab[xhitemid2]['dellv']
        end
    end
    if EquipQHItemTab[xhitemid2]['limitlv'] then
        falselv = EquipQHItemTab[xhitemid2]['limitlv']
    end
    return falselv
end

-- 武器强化特效展示
function EquipDuanZao.showWeaponEffect(actor, itemObj)
    local stdmode = tonumber(getiteminfo(itemObj, "STDMODE"))
    if stdmode == 5 then -- 武器才有强化特效
        -- 获取强化等级
        local qhlv = tonumber(getiteminfo(itemObj, "INTVALUE0"))
        local job = job(actor)                              -- 职业   1 弓手 ,2 枪客, 3 刺客,4 医生,5 刀客,6 剑客
        local index = 0    -- 当前强化等级激活特效外观索引
        for i = 1 , #EquipQHEffectShow do
            if qhlv >= EquipQHEffectShow[i]['UpgradeLv'] then
                index = i
            else
                break
            end
        end
        -- 重置特效 10左手 11右手
        changescriptappear(actor, 10, 0)
        changescriptappear(actor, 11, 0)
        -- 检查是否有激活特效
        if EquipQHEffectShow[index] then
            if job == 1 then  -- 弓箭手特效设置 左手
                local effectid = EquipQHEffectShow[index]['Arch_Effect']
                changescriptappear(actor, 11, effectid)
            elseif job == 2 then  -- 枪客特效设置 右手
                local effectid = EquipQHEffectShow[index]['Spear_Effect']
                changescriptappear(actor, 11, effectid)
            elseif job == 3 then  -- 刺客特效设置 双手
                local effectid = EquipQHEffectShow[index]['Assassin_Effect']
                changescriptappear(actor, 10, effectid)
                changescriptappear(actor, 11, effectid)
            elseif job == 4 then  -- 医生特效设置 右手
                local effectid = EquipQHEffectShow[index]['Doctor_Effect']
                changescriptappear(actor, 11, effectid)
            elseif job == 5 then  -- 刀客特效设置 右手
                local effectid = EquipQHEffectShow[index]['Knife_Effect']
                changescriptappear(actor, 11, effectid)
            elseif job == 6 then  -- 剑客特效设置 右手
                local effectid = EquipQHEffectShow[index]['Sword_Effect']
                changescriptappear(actor, 11, effectid)
            end
            
        end
    end
end

-- 额外强化等级属性添加
function EquipDuanZao.addExtraQHAttr(actor, equipObj, extraqhlv)
    local curqhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0) -- 强化等级
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local posindex = 0
    for i=1,#EquipQHTab do
        if stdmode == EquipQHTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipQHTab[posindex] then
        return
    end
    local attrTitle = "[color=#FF0000]强化" .. (curqhlv) .."级[/color]"
    if extraqhlv > 0 then
        attrTitle = "[color=#FF0000]强化" .. (curqhlv) .."级(+" .. extraqhlv .. ")[/color]"
    end
    -- 修改装备标记值 显示  带附加等级值
    changeitemaddvalue(actor, equipObj, 4, "=", curqhlv+extraqhlv)
    local attrIndex = (curqhlv+extraqhlv) > #EquipQHTab[posindex]['attridList'] and #EquipQHTab[posindex]['attridList'] or (curqhlv+extraqhlv)
    if attrIndex <= 0 then
        clearcustomitemabil(actor, equipObj, 0)
    else
        clearcustomitemabil(actor, equipObj, 0)
        changecustomitemtext(actor, equipObj, 0, attrTitle)
        if type(EquipQHTab[posindex]['attridList'][attrIndex]) == "number" then
            changecustomitemabil(actor, equipObj, 0, 1, EquipQHTab[posindex]['attridList'][attrIndex], EquipQHTab[posindex]['attrList'][attrIndex])
        else
            for i = 1, #EquipQHTab[posindex]['attridList'][attrIndex] do
                changecustomitemabil(actor, equipObj, 0, i, EquipQHTab[posindex]['attridList'][attrIndex][i], EquipQHTab[posindex]['attrList'][attrIndex][i])
            end
        end
    end
    -- 更新赋予属性
    local fyposindex = 0
    for i=1,#EquipFYTab do
        if stdmode == EquipFYTab[i]['stdmode'] then
            fyposindex = i
            break
        end
    end
    if EquipFYTab[fyposindex] then
        local limitLv = EquipFYTab[fyposindex]['extraLv'] or 5
        local eqfylv = (curqhlv+extraqhlv - limitLv) > 0 and (curqhlv+extraqhlv - limitLv) or 0
        local fylv = tonumber(getiteminfo(equipObj, "INTVALUE1") or 0)
        local attridindex = 0
        local fyaxid = tonumber(custitemattinfo(actor, equipObj.."_1_1_ID")) or 0
        if fyaxid > 0 then
            for j=1,#EquipFYTab[fyposindex]['attrid_arr'] do
                if fyaxid == EquipFYTab[fyposindex]['attrid_arr'][j] then
                    attridindex = j
                    break
                end
            end
            local attrName = EquipFYTab[fyposindex]['attrname'][attridindex]
            EquipDuanZao.fuyuAttr(actor, equipObj,fyposindex,attridindex,attrName, fylv, eqfylv)
        end
    end
    updateitemtoclient(actor, equipObj)
end


-- 事件注册
-- 装备脱下事件
GameEvent.add(EventCfg.onTakebeforeex, function(actor, itemObj, pos)
    -- 重置特效 10左手 11右手
    if pos == 0 then
        changescriptappear(actor, 10, 0)
        changescriptappear(actor, 11, 0)
        EquipDuanZao.addExtraQHAttr(actor, itemObj,0)
    else
        EquipDuanZao.addExtraQHAttr(actor, itemObj,0)
    end
end, EquipDuanZao)
-- 装备穿戴事件
GameEvent.add(EventCfg.onTakeOnEx, function(actor, itemObj, pos, itemname, itemid)
    EquipDuanZao.showWeaponEffect(actor, itemObj)
    if pos == 0 then
        local extraqhlv = abil(actor, 157)
        EquipDuanZao.addExtraQHAttr(actor, itemObj,extraqhlv)
    else
        local extraqhlv = abil(actor, 158)
        EquipDuanZao.addExtraQHAttr(actor, itemObj,extraqhlv)
    end
end, EquipDuanZao)
-- 登录更新
GameEvent.add(EventCfg.onLoginEnd, function (actor)
    local itemobj = bodyiteminfo(actor, '0_OBJ') or 0
    if itemobj > 0 then
        EquipDuanZao.showWeaponEffect(actor, itemobj)
    end
end, EquipDuanZao)


-- 额外武器强化等级属性改变触发
GameEvent.add(EventCfg.onExtraWeaponLevelUp, function (actor,attrid,curvalue)
    local equipObj = bodyiteminfo(actor, '0_OBJ') or 0
    if equipObj > 0 then
        EquipDuanZao.addExtraQHAttr(actor, equipObj,curvalue)
    end
end, EquipDuanZao)
-- 额外防具强化等级属性改变触发
GameEvent.add(EventCfg.onExtraArmorLevelUp, function (actor,attrid,curvalue)
    local posindex = 0
    for i=1,#EquipQHTab do
        local equipObj = 0
        if type(EquipQHTab[i]['pos']) == "number" then
            if EquipQHTab[i]['pos'] ~= 0 then
                equipObj = bodyiteminfo(actor, EquipQHTab[i]['pos']..'_OBJ') or 0
            end
            if equipObj > 0 then
                EquipDuanZao.addExtraQHAttr(actor, equipObj,curvalue)
            end
        elseif type(EquipQHTab[i]['pos']) == "table" then
            for j=1,#EquipQHTab[i]['pos'] do
                equipObj = bodyiteminfo(actor, EquipQHTab[i]['pos'][j]..'_OBJ') or 0
                if equipObj > 0 then
                    EquipDuanZao.addExtraQHAttr(actor, equipObj,curvalue)
                end
            end
        end
    end
end, EquipDuanZao)

-- 无极开天符

local KAI_TIAN_ITEM_ID = 5005
local KAI_TIAN_RATIO_ARR = { 10000, 7000, 4500, 3000 }
local KAI_TIAN_GOLD_COST = 100000


function EquipDuanZao.replaceHcStoneByKaiTian(actor, data)
    local equipmakeIndex = tostring(data.makeIndex)
    local slotIndex = tonumber(data.slotIndex)
    local stoneMakeIndex = tostring(data.stoneMakeIndex)
    local luckyItemId = tonumber(data.luckyItemId) or 0
    local luckyMakeIndex = tostring(data.luckyMakeIndex or "0")
    local gxybxh = tonumber(data.gxybxh) or 0
    local isbag = tonumber(data.isbag) or 0
    
    if equipmakeIndex == "0" or stoneMakeIndex == "0" then
        return
    end
    if slotIndex == nil or slotIndex < 0 or slotIndex > 3 then
        sendmsg(actor, 9, "请选择要替换的孔位")
        return
    end
    if bagitemcount(actor, KAI_TIAN_ITEM_ID) < 1 then
        sendmsg(actor, 9, "无极开天符不足")
        return
    end
    
    -- 与强化/合成一致：先 link 再取对象（身上+背包都适用）
    linkitembymakeindex(actor, equipmakeIndex)
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    if not equipObj or equipObj == 0 then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local posindex = 0
    for i = 1, #EquipHCTab do
        if stdmode == EquipHCTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipHCTab[posindex] then
        sendmsg(actor, 9, "该装备不可使用无极开天符")
        return
    end
    
    local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)
    if slotIndex + 1 > hclv then
        sendmsg(actor, 9, "该孔位尚未镶嵌合成石")
        return
    end
    
    local oldStone = getinlayinfo(actor, equipObj, slotIndex, 1)
    if not oldStone or oldStone == 0 then
        sendmsg(actor, 9, "该孔位没有可替换的合成石")
        return
    end
    
    local stoneObj = itemobjbymakeindex(actor, stoneMakeIndex)
    if not stoneObj or stoneObj == 0 then
        sendmsg(actor, 9, "请选择合成石道具")
        return
    end
    local hcsid = tonumber(getiteminfo(stoneObj, "INDEX"))
    if not EquipQHItemTab[hcsid] or EquipQHItemTab[hcsid].itemtype ~= 3 then
        sendmsg(actor, 9, "请选择合成石道具")
        return
    end
    
    local itemid = tonumber(getiteminfo(equipObj, "INDEX") or 0)
    if EquipQHItemTab[hcsid].limitLevel then
        local need = ItemEquip_cfg[itemid]['Need'] or ""
        local lvdata = Strsplit(need, "#")
        local equipLv = tonumber(lvdata[3]) or 0
        local lim = EquipQHItemTab[hcsid].limitLevel
        if equipLv < lim[1] or equipLv > lim[2] then
            sendmsg(actor, 9, "请使用对应等级的合成石道具")
            return
        end
    end
    if EquipQHItemTab[hcsid].limitpos then
        local ok = false
        for _, v in ipairs(EquipQHItemTab[hcsid].limitpos) do
            if v == stdmode then ok = true break end
        end
        if not ok then
            sendmsg(actor, 9, "请使用对应装备的合成石")
            return
        end
    end
    if EquipQHItemTab[hcsid].limitJob then
        local job = job(actor) or 0
        local ok = false
        for _, v in ipairs(EquipQHItemTab[hcsid].limitJob) do
            if v == job then ok = true break end
        end
        if not ok then
            sendmsg(actor, 9, "请使用职业的合成石")
            return
        end
    end
    if not checkHcStoneEquipLevel(actor, hcsid, itemid) then
        return
    end
    
    local name, num = Player.checkItemNumByTable(actor, {{1, KAI_TIAN_GOLD_COST}})
    if name then
        sendmsg(actor, 9, "" .. name .. "不足")
        return
    end
    
    -- 播放音效（与合成 hecheng 同一套）
    local soundID, soundIndex, soundGender, soundGenderIndex = 0, 0, gender(actor), 0
    local ispc = clientflag(actor) == 1
    
    -- 1) 先算成功率（幸运符只参与计算，此时尚未扣幸运符）
    local sum = math.random(1, 10000)
    local basesuc = KAI_TIAN_RATIO_ARR[slotIndex + 1] or 0
    local luckyUsed = false
    
    if gxybxh == 1 then
        local needyb = 50
        local ybAdd = 1000
        if EquipHCTab[posindex]['addsucc_arr'] then
            needyb = EquipHCTab[posindex]['addsucc_arr'][1] or 50
            ybAdd = EquipHCTab[posindex]['addsucc_arr'][2] or 1000
        end
        local ybnum = getItemNum(actor, "元宝")
        if ybnum < needyb then
            sendmsg(actor, 9, "元宝不足！！")
            return
        end
        delItemNum(actor, "元宝", needyb)
        basesuc = basesuc + ybAdd
    end
    
    if luckyItemId > 0 and EquipQHItemTab[luckyItemId] then
        local minlv = EquipQHItemTab[luckyItemId]['level_arr'][1]
        local maxlv = EquipQHItemTab[luckyItemId]['level_arr'][2]
        if slotIndex >= minlv and slotIndex <= maxlv then
            luckyUsed = true
            if EquipQHItemTab[luckyItemId]['addsuccess'] then
                basesuc = basesuc + EquipQHItemTab[luckyItemId]['addsuccess'] * 100
            end
        end
    end
    
    basesuc = basesuc + getLogin_luckyAddSuc(actor, 1)
    basesuc = basesuc + ((abil(actor, 153) or 0) / 100)
    
    -- 2) 判定前扣：新石、金币（失败也扣）
    delitembymakeindex(actor, stoneMakeIndex, 1)
    Player.takeItemByTable(actor, {{1, KAI_TIAN_GOLD_COST}})
    
    -- 3) 判定前扣幸运符（失败也扣，与道具说明一致）
    if luckyUsed then
        if luckyMakeIndex ~= "0" and luckyMakeIndex ~= "" then
            delitembymakeindex(actor, luckyMakeIndex, 1)
        else
            delItemNum(actor, luckyItemId, 1)
        end
    end
    
    -- 4) 失败：不扣开天符，不改孔
    if sum > basesuc then
        sendmsg(actor, 9, "合成石替换失败！")
        soundGenderIndex = soundGender * 2 + 2
        soundIndex = math.random(1, #EquipQHTab[1]['sound'][soundGenderIndex])
        soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
        playsound(actor, soundID, 1, 0)
        if ispc then
            Message.sendmsgEx(actor, "PcEquipDuanZao", "PlayFailEffect")
        else
            Message.sendmsgEx(actor, "EquipDuanZao", "PlayFailEffect")
        end
        Message.sendmsgEx(actor, "KaiTianPanel", "UpdateView", { param1 = 0 })
        return
    end
    
    -- 5) 成功：再扣开天符，并替换孔位
    delItemNum(actor, KAI_TIAN_ITEM_ID, 1)
    setinlay(actor, equipObj, slotIndex, "-", 0)
    setinlay(actor, equipObj, slotIndex, "+", hcsid, 1, true)
    updateitemtoclient(actor, equipObj)
    sendmsg(actor, 9, "合成石替换成功！")
    soundGenderIndex = soundGender * 2 + 1
    soundIndex = math.random(1, #EquipQHTab[1]['sound'][soundGenderIndex])
    soundID = EquipQHTab[1]['sound'][soundGenderIndex][soundIndex]
    playsound(actor, soundID, 1, 0)
    if ispc then
        Message.sendmsgEx(actor, "PcEquipDuanZao", "PlaySuccessEffect")
    else
        Message.sendmsgEx(actor, "EquipDuanZao", "PlaySuccessEffect")
    end
    Message.sendmsgEx(actor, "KaiTianPanel", "UpdateView", { param1 = 1 })
end
-- 属性解除符

local FY_JIECHU_ITEM_ID = 5020

function EquipDuanZao.clearFuYuByItem(actor, data)
    local equipmakeIndex = tostring(data.makeIndex or "0")
    local isbag = tonumber(data.isbag) or 0
    
    if equipmakeIndex == "0" then
        return
    end
    if bagitemcount(actor, FY_JIECHU_ITEM_ID) < 1 then
        sendmsg(actor, 9, "属性解除符不足")
        return
    end
    
    linkitembymakeindex(actor, equipmakeIndex)
    local equipObj = itemobjbymakeindex(actor, equipmakeIndex)
    if not equipObj or equipObj == 0 then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    
    local stdmode = tonumber(getiteminfo(equipObj, "STDMODE") or -1)
    local posindex = 0
    for i = 1, #EquipFYTab do
        if stdmode == EquipFYTab[i]['stdmode'] then
            posindex = i
            break
        end
    end
    if not EquipFYTab[posindex] then
        sendmsg(actor, 9, "该装备不可使用属性解除符")
        return
    end
    
    local fylv = tonumber(getiteminfo(equipObj, "INTVALUE1") or 0)
    local fyaxid = tonumber(custitemattinfo(actor, equipObj .. "_1_1_ID")) or 0
    if fylv <= 0 and fyaxid <= 0 then
        sendmsg(actor, 9, "该装备没有可解除的赋予属性")
        return
    end
    
    delItemNum(actor, FY_JIECHU_ITEM_ID, 1)
    changeitemaddvalue(actor, equipObj, 1, "=", 0)
    clearcustomitemabil(actor, equipObj, 1)
    updateitemtoclient(actor, equipObj)
    sendmsg(actor, 9, "赋予属性已解除！")
    
    Message.sendmsgEx(actor, "FuYuJieChuPanel", "UpdateView", { param1 = 1 })
end
Message.RegisterNetMsg(ssrNetMsgCfg.EquipDuanZao, EquipDuanZao)

return EquipDuanZao
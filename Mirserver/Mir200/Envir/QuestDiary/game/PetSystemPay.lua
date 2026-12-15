PetSystemPay = {}
local filname = "PetSystemPay"
local B_Pet_HC       =  require("Envir/QuestDiary/game_config/cfgcsv/B_Pet_HC.lua")          -- 宠物召唤符分解合成
local B_Pet_FusionAttr = require("Envir/QuestDiary/game_config/cfgcsv/B_Pet_FusionAttr.lua") -- 融合随机属性
local B_PetUpLevel       =  require("Envir/QuestDiary/game_config/cfgcsv/B_PetUpLevel.lua")          -- 宠物升级
local B_PetMoodData      =  require("Envir/QuestDiary/game_config/cfgcsv/B_PetMoodData.lua")         -- 宠物饱食度喂养数据
local Task_cfg  =  require("Envir/QuestDiary/game_config/cfgcsv/Task.lua")
local item_cfg  =  require("Envir/QuestDiary/game_config/Item.lua")
local EquipQHTab = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")
local _PetEquipPos = {           -- 宠物装备位置
    ["灵兽环左"]  = 0,    
    ["灵兽防具"]  = 1,    
    ["灵兽环右"]  = 2,    
    ["坐骑装备"]  = 3,    
}
-- 创建宠物
function PetSystemPay.addPetToList(actor)
    local monsterId = tonumber(abil(actor, 203))
    local monsterlv = tonumber(abil(actor, 201))
    local monsterExp = tonumber(abil(actor, 204))
    local mark = addpet(actor, monsterId)
    if not mark then return end
    local newPet = { 
        -- mark宠物标识
        mark = mark
    }
    -- 宠物装备列表
    local allEquipMakeId = getpetitemlist(actor, mark)
    local t = {}
    table.insert(t,newPet)
    sethumvar(actor, VarCfg.T_PetPay_Data, tbl2json(t))
end

function PetSystemPay.getMyPet(actor)
    local PetPay_MARK = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if PetPay_MARK == "" then
    else
        local isPc = clientflag(actor) == 1
        local methodName = isPc and "PetSystemPayPC" or "PetSystemPay"
        Message.sendmsgEx(actor, methodName,"updateMyPet",{isShow = true})
    end 
end

--召唤宠物
function PetSystemPay.recallpet(actor)
    PetSystemPay.unrecallpet(actor)
    if not PetSystemPay.tryAutoFeedForRecall(actor) then
        sendmsg(actor, 9, "自动召唤失败：忠诚度不足，请先喂养")
        return
    end
    local hasPet = json2tbl(gethumvar(actor,VarCfg.T_PetPay_Data)) or {}
    local isPc = clientflag(actor) == 1
    if #hasPet > 0 then
        --每人只有一只激活的宠物
        local petIsDie = tonumber(abil(actor, 205))
        local mark = hasPet[1].mark
        if petIsDie > 0 then
            if not PetSystemPay.tryRevivePetByLoyalty(actor) then
                if not PetSystemPay.tryAutoFeedForRecall(actor) then
                    sendmsg(actor, 9, "当前宠物已死亡，忠诚度为0时请使用还魂符复活")
                    return
                end
                if not PetSystemPay.tryRevivePetByLoyalty(actor) then
                    sendmsg(actor, 9, "当前宠物已死亡，忠诚度为0时请使用还魂符复活")
                    return
                end
            end
        end
        if not PetSystemPay.tryAutoFeedForRecall(actor) then
            sendmsg(actor, 9, "自动召唤失败：忠诚度不足，请先喂养")
            return
        end
        local monsterFood = PetSystemPay.getPetLoyalty(actor)
        if monsterFood == 0 then
            sendmsg(actor, 9, "当前宠物忠诚度为0,请补充后再召唤")
            return
        end
        recallpet(actor, mark)
        sethumvar(actor,VarCfg.T_PetPay_MARK,mark)
        --攻击模式 1-跟随 2-跟随主人攻击，3-自由攻击，4-休息
        setpetrelax(actor, mark, 2)
        --召唤出来就一直执行 添加1分钟定时器  1次扣1点
        local obj = {
            UserID = userid(actor)
        }
        addtimerex(actor, 51, 60*1000, -1,"@ontimer51",tbl2json(obj))
        --设置属性
        PetSystemPay.setPetAttr(actor)
        --设置根据饱食度设置玩家属性
        PetSystemPay.setAttrByFood(actor,1)
        --根据宠物等级给玩家增加经验加成属性 每级0.25%  
        local expNum = level(actor) * 25
        addattlist(actor, VarCfg.Attr_Pet_ExpBonus, "=", "12#"..expNum)

        if isPc then
            Message.sendmsgEx(actor, "PCMainBottom","isShowUpOrDown",{isShow = true})
            Message.sendmsgEx(actor, "PetSystemPayPC","ChangePetState",{isShow = true})
        else
            Message.sendmsgEx(actor, "MainBottom","isShowUpOrDown",{isShow = true})
            Message.sendmsgEx(actor, "PetSystemPay","ChangePetState",{isShow = true})
        end
    end
end
function g_ontimer51(actor,obj,id,param)
    local data = json2tbl(param)
    local monsterFood = tonumber(abil(data.UserID, 202))
    if monsterFood <= 1 then
        --改变灵兽召唤符装备属性，pos为28
        --饱食度为0 收回宠物
        PetSystemPay.unrecallpetByWeb(data.UserID)
        changeitemaddvalueex(data.UserID, 28, 5, 202, "=", 1)
        disabletimer(data.UserID, 51)
    else
        -- 固定每60秒扣1点饱食度（不再跟经验分配挂钩）
changeitemaddvalueex(data.UserID, 28, 5, 202, "-", 1)
        -- --根据分配经验百分比扣饱食度
        -- local num = gethumvar(actor, VarCfg.U_Pet_get_exp)
        -- local result = 1
        -- if num > 50 then
        --     if num > 75 then
        --         result = 3
        --     else
        --         result = 2
        --     end
        -- end
        -- changeitemaddvalueex(data.UserID, 28, 5, 202, "-", result)
    end
    updateitemtoclient(data.UserID,28) -- 将修改后的属性刷新到客户端
end
function g_ontimer52(actor, obj, id, param)
    local data = json2tbl(param)
    local uid = data.UserID
    if not uid then
        return
    end
    PetSystemPay.unrecallpetByWeb(uid)
    PetSystemPay.recallpet(uid)
end
function g_ontimer52_auto(actor, obj, id, param)
    local data = json2tbl(param)
    local uid = data.UserID
    if not uid then
        return
    end
    PetSystemPay.tryAutoRecallpet(uid)
end
--复活宠物
function PetSystemPay.resurre(actor)
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    if mark then
        --复活后召唤宠物
        realivepet(actor, mark)
        recallpet(actor, mark)
        setpetrelax(actor, mark, 2)
        PetSystemPay.setPetAttr(actor,mark)
    end
end
--收回宠物  是否玩家死亡造成的
function PetSystemPay.unrecallpet(actor, playerDie)
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    disabletimer(actor, 51)
    delattlist(actor, VarCfg.Attr_Pet_ExpBonus)
    PetSystemPay.setAttrByFood(actor,2)
    local isPc = clientflag(actor) == 1
    local methodName = isPc and "PCMainPlayer" or "MainPlayer"
    local methodName2 = isPc and "PetSystemPayPC" or "PetSystemPay"
    if mark then
        if playerDie then
            -- 玩家死亡造成的收回
            unrecallpet(actor, mark)
            Message.sendmsgEx(actor, methodName,"setPetInfo",{type="red",max=1,now=1}) 
            Message.sendmsgEx(actor, methodName2,"ChangePetState")
        else
            unrecallpet(actor, mark)
            sethumvar(actor,VarCfg.T_PetPay_MARK, "")
            Message.sendmsgEx(actor, methodName,"setPetInfo",{type="red",max=1,now=1}) 
            Message.sendmsgEx(actor, methodName2,"ChangePetState")
        end
    end
end

function PetSystemPay.ChangePetNewModel(actor,data)
    local monsterId = tonumber(abil(actor, 203))
    if bagitemcount(actor,204) < 1 then
        sendmsg(actor,9,"道具不足")
        return
    end
    takeitem(actor, "204#1")
    local min = tonumber(data.monsterID) - monsterId
    local fh = "+"
    if min < 0 then
        fh = "-"
        min = monsterId - tonumber(data.monsterID)
    end
    --更新装备上的宠物id
    changeitemaddvalueex(actor, 28, 1, 203, fh, min)
    updateitemtoclient(actor,28) -- 将修改后的属性刷新到客户端
    --处理新宠物
    PetSystemPay.changeMonster(actor,data.monsterID)
end

function PetSystemPay.setAutoRecall(actor, data)
    local num = tonumber(data and data.num) or 0
    if num ~= 1 then
        num = 0
    end
    sethumvar(actor, VarCfg.U_Pet_get_exp, num)
    if num == 1 then
        PetSystemPay.tryAutoRecallpet(actor)
    end
end

--骑当前坐骑
function PetSystemPay.upOrDownPet(actor)
    local t = json2tbl(gethumvar(actor,VarCfg.T_PetPay_Data))
    if t[1].isDie then
        sendmsg(actor,9,"宠物已死亡无法骑乘")
        return 
    end
    local mountId = tonumber(abil(actor, 203))
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    local Pet_Lego = B_PetUpLevel[mountId].Pet_Lego
    -- dump(Pet_Lego)
    changeappear(actor,5,Pet_Lego)
    updownhorser(actor)
    local baseSpeed = scriptabil(actor,9)
    if horsestate(actor) == 0 then
        setscriptabilvalue(actor, 9, "=", baseSpeed-5000)
        PetSystemPay.recallpet(actor)
    else
        setscriptabilvalue(actor, 9, "=", baseSpeed+5000) 
        unrecallpet(actor, mark)
    end
    sethumvar(actor,VarCfg.U_Mount_Status,horsestate(actor))
end

--收回宠物  客户端触发
function PetSystemPay.unrecallpetByWeb(actor)
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    disabletimer(actor, 51)
    PetSystemPay.setAttrByFood(actor,2)
    local isPc = clientflag(actor) == 1
    local methodName = isPc and "PCMainPlayer" or "MainPlayer"
    local methodBottom = isPc and "PCMainBottom" or "MainBottom"
    local methodName2 = isPc and "PetSystemPayPC" or "PetSystemPay"
    if mark ~= "" then
        delattlist(actor, VarCfg.Attr_Pet_ExpBonus)
        unrecallpet(actor, mark)
        sethumvar(actor,VarCfg.T_PetPay_MARK, "")
        Message.sendmsgEx(actor, methodName,"setPetInfo",{type="red",max=1,now=1}) 
        Message.sendmsgEx(actor, methodName2,"ChangePetState")
        Message.sendmsgEx(actor, methodBottom,"isShowUpOrDown")
    end
end

-- 灵兽系别继承比例（按 Pet_Icon）：血/防等非攻击用这张表
local PET_INHERIT_RATIO = {
    ["pet_000"] = 70,   -- 龙猫
    ["pet_001"] = 80,   -- 雪翼雕
    ["pet_006"] = 90,   -- 追风豹
    ["pet_007"] = 100,  -- 霸天虎
}
-- 攻击力(属性23)单独比例；其它属性仍走 PET_INHERIT_RATIO
local PET_ATTACK_RATIO = {
    ["pet_000"] = 20,   -- 龙猫：人物攻击 20%
    ["pet_001"] = 30,   -- 雪翼雕：30%
    ["pet_006"] = 40,   -- 追风豹：40%
    ["pet_007"] = 50,   -- 霸天虎：50%
}
local PET_INHERIT_ATTR = {1, 23, 50, 51, 52}

function PetSystemPay.getInheritRatio(monsterId)
    local petData = B_PetUpLevel[tonumber(monsterId)]
    if not petData then
        return 50
    end
    return PET_INHERIT_RATIO[petData.Pet_Icon] or 50
end

function PetSystemPay.getAttackRatio(monsterId)
    local petData = B_PetUpLevel[tonumber(monsterId)]
    if not petData then
        return 50
    end
    return PET_ATTACK_RATIO[petData.Pet_Icon] or PetSystemPay.getInheritRatio(monsterId)
end

function PetSystemPay.syncPetLevelToPlayer(actor)
    local monsterId = tonumber(abil(actor, 203)) or 0
    if monsterId <= 0 then
        return
    end
    local playerLv = level(actor)
    changeitemaddvalueex(actor, 28, 3, 201, "=", playerLv - 1)
    changeitemaddvalueex(actor, 28, 2, 204, "=", 0)
    updateitemtoclient(actor, 28)
end

-- 获取宠物属性（继承人物五项；攻击单独比例）
function PetSystemPay.getPetAttr(actor)
    PetSystemPay.syncPetLevelToPlayer(actor)
    local monsterId = tonumber(abil(actor, 203))
    local petData = B_PetUpLevel[monsterId]
    if not petData then
        return {}, ""
    end
    local ratioOther = PetSystemPay.getInheritRatio(monsterId) / 100
    local ratioAtk = PetSystemPay.getAttackRatio(monsterId) / 100
    local result = {}
    for _, attrId in ipairs(PET_INHERIT_ATTR) do
        local playerVal = tonumber(abil(actor, attrId)) or 0
        local ratio = (attrId == 23) and ratioAtk or ratioOther
        result[attrId] = math.floor(playerVal * ratio)
        if result[attrId] < 1 and playerVal > 0 then
            result[attrId] = 1
        end
    end
    return result, petData.Pet_Icon
end
-- 设置宠物属性
function PetSystemPay.setPetAttr(actor,newHp)
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    local petidx = getpetidx(actor, mark)
    --设置属性
    local allAttr,icon = PetSystemPay.getPetAttr(actor)
    local max = 0
    local now = 0
    for id,value  in pairs(allAttr) do
        setscriptabilvalue(petidx, id, "=", value)
        recalcabilitys(petidx)
        if newHp then
            changeabil(petidx, id, "=", newHp)
        else
            changeabil(petidx, id, "=", value)
        end
        recalcabilitys(petidx)
        if id == 1 then
            max = value
            now = value
        end
    end
    if newHp then
        now = tonumber(newHp)
    end
    local isPc = clientflag(actor) == 1
    local methodName = isPc and "PCMainPlayer" or "MainPlayer"
    Message.sendmsgEx(actor, methodName,"setPetInfo",{type="red", max=max, now=now, icon = icon})
end

--分解灵兽召唤符
function PetSystemPay.fenjie(actor,data)
    if B_Pet_HC[data.itemID] and B_Pet_HC[data.itemID]["Decomposition"] then
        local giveItem = B_Pet_HC[data.itemID]["Decomposition"]
        local result = delitembymakeindex(actor, data.MakeIndex, 1)
        if result then
            giveitem(actor, giveItem)
        end
    end
end

--根绝饱食度设置玩家属性 type 1召唤 2收回
function PetSystemPay.setAttrByFood(actor,type)
    local monsterFood = tonumber(currabil(actor, 202))
    -- 心情属性修改玩家属性，buffid为99999
    local moodIndex = 1
    for i = 1,#B_PetMoodData do
        if B_PetMoodData[i].needmood <= monsterFood then
            moodIndex = i
        else
            break
        end
    end
    local playAttrList = tonumber(B_PetMoodData[moodIndex].playAttrList) or {}
    local buffIdList = {} -- [属性ID] = 属性值
    if #playAttrList > 0 then
        for i=1,#playAttrList do
            local attrID = tonumber(playAttrList[i][1])
            local Value = tonumber(playAttrList[i][2])
            table.insert(buffIdList,{[attrID]=Value})
        end
    end
    if tonumber(type) == 1 then
        addbuff(actor, 99999, "0#0#2", 1, actor, buffIdList)
    else
        delbuff(actor, 99999)
    end
end
-- 判断 itemid 是否是任意灵兽口粮（全局口粮表扫描）
local function _isPetFoodItemId(itemid)
    itemid = tonumber(itemid)
    if not itemid then
        return false
    end
    for _, cfg in pairs(ItemEquip_cfg) do
        local list = cfg and cfg.B_MoodData_ID
        if list then
            for i = 1, #list do
                if tonumber(list[i][1]) == itemid then
                    return true
                end
            end
        end
    end
    return false
end
-- 找当前召唤符可用、且背包有的第一种口粮
function PetSystemPay.findFirstPetFoodItemId(actor)
    local itemObj = bodyiteminfo(actor, "28_OBJ")
    if not itemObj or itemObj <= 0 then
        return nil
    end
    local itemData = json2tbl(itemjson(itemObj))
    local moodList = ItemEquip_cfg[itemData.Index] and ItemEquip_cfg[itemData.Index].B_MoodData_ID
    if not moodList then
        return nil
    end
    for i = 1, #moodList do
        local itemId = tonumber(moodList[i][1])
        if itemId and getItemNum(actor, itemId) > 0 then
            return itemId
        end
    end
    return nil
end
-- 自动召唤开启时：忠诚<=0且背包有口粮则先喂一口；有喂返回true，不需要喂返回true，想喂但没道具返回false
function PetSystemPay.tryAutoFeedForRecall(actor)
    if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) ~= 1 then
        return true
    end
    if PetSystemPay.getPetLoyalty(actor) > 0 then
        return true
    end
    local foodId = PetSystemPay.findFirstPetFoodItemId(actor)
    if not foodId then
        return false
    end
    if not PetSystemPay.tryFeedPetByItemId(actor, foodId, true) then
        return false
    end
    return PetSystemPay.getPetLoyalty(actor) > 0
end
-- 自动召唤（登录/穿符/人物复活调用）
function PetSystemPay.tryAutoRecallpet(actor)
    if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) ~= 1 then
        return
    end
    if tonumber(abil(actor, 203)) <= 0 then
        return
    end
    local hasPet = json2tbl(gethumvar(actor, VarCfg.T_PetPay_Data)) or {}
    if #hasPet == 0 then
        return
    end

    if not PetSystemPay.tryAutoFeedForRecall(actor) then
        sendmsg(actor, 9, "自动召唤失败：忠诚度不足，请先喂养")
        return
    end

    PetSystemPay.recallpet(actor)
end
-- 按口粮道具ID喂食；成功 true，失败 false，非口粮 nil
-- silent=true 时不发提示（挂机自动喂少刷屏）
function PetSystemPay.tryFeedPetByItemId(actor, itemid, silent)
    itemid = tonumber(itemid)
    if not itemid then
        return nil
    end
    if not _isPetFoodItemId(itemid) then
        return nil
    end

    local itemObj = bodyiteminfo(actor, "28_OBJ")
    if not itemObj or itemObj <= 0 then
        if not silent then
            sendmsg(actor, 9, "请先穿戴灵兽召唤符")
        end
        return false
    end

    local itemData = json2tbl(itemjson(itemObj))
    local equipCfg = ItemEquip_cfg[itemData.Index]
    local moodList = equipCfg and equipCfg.B_MoodData_ID
    if not moodList then
        return false
    end

    local addMood = 0
    local ItemID = nil
    for i = 1, #moodList do
        if tonumber(moodList[i][1]) == itemid then
            addMood = tonumber(moodList[i][2]) or 0
            ItemID = tonumber(moodList[i][1])
            break
        end
    end

    if not ItemID or addMood <= 0 then
        if not silent then
            sendmsg(actor, 9, "此道具不能给当前宠物喂食")
        end
        return false
    end

    local monsterFood = PetSystemPay.getPetLoyalty(actor)
    if monsterFood >= 200 then
        return false
    end

    if getItemNum(actor, ItemID) <= 0 then
        return false
    end

    delItemNum(actor, ItemID, 1)
    if not silent then
        sendmsg(actor, 9, "宠物喂养成功")
    end
    changeitemaddvalueex(actor, itemObj, 5, 202, "+", addMood)
    updateitemtoclient(actor, itemObj)

    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if mark ~= "" then
        PetSystemPay.setAttrByFood(actor, 1)
    end
    return true
end


-- beforeeatitem 入口：处理过（成功或拦截）返回 true，非口粮返回 nil
function PetSystemPay.onBeforeEatPetFood(actor, itemid)
    local ret = PetSystemPay.tryFeedPetByItemId(actor, itemid, true)
    if ret == nil then
        return nil
    end
    return true
end

-- beforeeatitem 入口：灵兽回血/回蓝药；处理过返回 true，其它返回 nil
function PetSystemPay.onBeforeEatPetHeal(actor, itemid, itemobj, curdura, maxdura)
    if not Item_cfg[itemid] then
        return nil
    end
    itemid = tonumber(itemid) or 0

    -- 灵兽九转丹(137)单独处理
    if itemid == 137 then
        PetSystemPay.huifu(actor, itemid, itemobj, curdura, maxdura)
        return true
    end

    local subType = Item_cfg[itemid]['SubType']
    if subType ~= 8 and subType ~= 9 then
        return nil
    end

    -- 仅拦截 StdMode=2 且配置了 DuraMax 的灵兽药草/雪参，避免误伤钱票等 StdMode=102 道具
    if Item_cfg[itemid]['StdMode'] ~= 2 then
        return nil
    end
    local duraMax = tonumber(Item_cfg[itemid]['DuraMax']) or 0
    if duraMax <= 0 then
        return nil
    end

    PetSystemPay.huifu(actor, itemid, itemobj, curdura, maxdura)
    return true
end

-- 喂养宠物（灵兽界面按钮仍走这里）
function PetSystemPay.feedPet(actor, data)
    local itemObj = bodyiteminfo(actor, "28_OBJ")
    if not itemObj or itemObj <= 0 then
        sendmsg(actor, 9, "请先穿戴灵兽召唤符")
        return
    end
    local itemData = json2tbl(itemjson(itemObj))
    local moodList = ItemEquip_cfg[itemData.Index] and ItemEquip_cfg[itemData.Index].B_MoodData_ID
    if not moodList or not moodList[data.index] then
        sendmsg(actor, 9, "此道具不能给当前宠物喂食")
        return
    end
    local itemId = tonumber(moodList[data.index][1])
    if PetSystemPay.tryFeedPetByItemId(actor, itemId, false) then
        if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) == 1 then
            PetSystemPay.tryAutoRecallpet(actor)
        end
    end
end

-- 灵兽装备穿戴
function PetSystemPay.takeEquipPet(actor, data)
    local equipMakeIndex = data.MakeIndex or 0    -- 穿戴装备makeid
    -- 道具是否存在
    if equipMakeIndex == "" then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local itemObj = itemobjbymakeindex(actor, equipMakeIndex)
    if not itemObj then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local itemid = tonumber(getiteminfo(itemObj, "INDEX"))
    -- 检查宠物是否存在
    local hasPet = json2tbl(gethumvar(actor, VarCfg.T_PetPay_Data)) or {}
    local petData = hasPet[1]
    local petIndex = 1
    if not petData then
        sendmsg(actor, 9, "宠物不存在")
        return
    end
    local needLevel = 0 -- 装备需求等级
    local itemCfg = ItemEquip_cfg[itemid]
    if itemCfg.Need then
        local needTab = StrSplit2(itemCfg.Need, "#")
        needLevel = tonumber(needTab[1]) == 1 and tonumber(needTab[3]) or 0
    end
    local playerLv = level(actor)
    if needLevel > 0 and playerLv < needLevel then
        sendmsg(actor, 9, "等级不足")
        return
    end
    local petStdName = ItemEquip_cfg[itemid]['StdName'] or nil
    if not petStdName then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    -- 获取当前已穿戴所有宠物装备对象
    local allEquipMakeId = getpetitemlist(actor, petData.mark) or {}
    local stdPos = _PetEquipPos[petStdName] or 0
    local oldEquipMakeId = allEquipMakeId[stdPos+1] or ""
    -- 宠物穿戴装备
    pettakeon(actor, petData.mark, stdPos, equipMakeIndex)
    -- 更新客户端 宠物属性升级面板
    PetSystemPay.sendPetEquipList(actor, { mark = petData.mark })
end


-- 灵兽装备卸下
function PetSystemPay.unTakeEquipPet(actor, data)
    local equipMakeIndex = data.MakeIndex or 0    -- 穿戴装备makeid
    -- 道具是否存在
    if equipMakeIndex == "" then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local itemObj = 0
    -- local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
        -- 检查宠物是否存在
    local hasPet = json2tbl(gethumvar(actor, VarCfg.T_PetPay_Data)) or {}
    local petData = hasPet[1]
    local petIndex = 1
    if not petData then
        sendmsg(actor, 9, "宠物不存在")
        return
    end
    mark = petData.mark
    -- 获取当前已穿戴所有宠物装备
    local allEquipMakeId = getpetitemlist(actor, mark) or {}
    local allEquipobj = getpetitemlistobj(actor, mark) or {}
    for j = 1, #allEquipMakeId do
        if allEquipMakeId[j] == equipMakeIndex then
            itemObj = allEquipobj[j]
            break
        end
    end
    local itemData = json2tbl(itemjson(itemObj))
    local itemid = itemData.Index
    local petStdName = ItemEquip_cfg[itemid]['StdName'] or ""
    if not _PetEquipPos[petStdName] then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local stdPos = _PetEquipPos[petStdName]
   pettakeoff(actor, mark, stdPos)
    -- 更新客户端
    PetSystemPay.sendPetEquipList(actor)
end

-- 下发宠物所有装备数据
function PetSystemPay.sendPetEquipList(actor)
    -- 获取所有已穿戴宠物装备json 下发客户端
    local hasPet = json2tbl(gethumvar(actor, VarCfg.T_PetPay_Data)) or {}
    local equipList = {}
    local mark = hasPet[1].mark
    -- 获取当前已穿戴所有宠物装备
    local allEquipMakeId = getpetitemlist(actor, mark) or {}
    local allEquipobj = getpetitemlistobj(actor, mark) or {}
    for j = 1, #allEquipMakeId do
        if allEquipMakeId[j] ~= "" then
            local itemObj = allEquipobj[j]
            local itemData = json2tbl(itemjson(itemObj))
            itemData.StdName = ItemEquip_cfg[tonumber(itemData.Index)]['StdName']
            equipList[#equipList+1] = itemData
        end
    end
    -- 分段发送宠物装备数据
    local isPc = clientflag(actor) == 1
    local methodName = isPc and "PetSystemPayPC" or "PetSystemPay"
    Message.sendmsgEx(actor, methodName ,"UpdatePetEquipList",{ param1 = equipList })
end

--根据玩家属性203 怪物表ID 设置宠物激活状态
function PetSystemPay.getPetDataByAttr(actor)
    local monsterId = tonumber(abil(actor, 203))
    --删掉宠物
    local t =  gethumvar(actor,VarCfg.T_PetPay_Data)
    if t == "" then
        t={}
    else
        t= json2tbl(t)
    end
    if #t>0 then
        delpet(actor, t[1].mark)
    end
    sethumvar(actor, VarCfg.T_PetPay_Data, "")
    PetSystemPay.unrecallpetByWeb(actor)
    --骑着的就下坐骑
    if horsestate(actor) == 1 then
        local baseSpeed = scriptabil(actor,9)
        updownhorser(actor)
        setscriptabilvalue(actor, 9, "=", baseSpeed-5000)
    end
    if monsterId == 0 then
    else
        --添加宠物
        PetSystemPay.addPetToList(actor)
    end
end

function PetSystemPay.changeMonster(actor,monsterID)
    local hasPet = json2tbl(gethumvar(actor,VarCfg.T_PetPay_Data)) or {}
    local oldMark = hasPet[1].mark
    local mark = addpet(actor, tonumber(monsterID))
    hasPet[1].mark = mark
    sethumvar(actor, VarCfg.T_PetPay_Data, tbl2json(hasPet))
    --装备全部转移到新宠物身上
    -- 获取当前已穿戴所有宠物装备
    local allEquipMakeId = getpetitemlist(actor, oldMark) or {}
        for j = 1, #allEquipMakeId do
            if allEquipMakeId[j] == "" then
            else
                PetSystemPay.unTakeEquipPetByChange(actor, allEquipMakeId[j],oldMark,mark)
            end
        end
    --删掉旧的mark
    unrecallpet(actor, oldMark)
    delpet(actor, oldMark)
    if gethumvar(actor, VarCfg.T_PetPay_MARK) ~= "" then
        PetSystemPay.recallpet(actor)
    end
end

-- 灵兽幻化卸下
function PetSystemPay.unTakeEquipPetByChange(actor, MakeIndex,mark)
    local itemObj = 0
    -- 获取当前已穿戴所有宠物装备
    local allEquipMakeId = getpetitemlist(actor, mark) or {}
    local allEquipobj = getpetitemlistobj(actor, mark) or {}
    for j = 1, #allEquipMakeId do
        if allEquipMakeId[j] == MakeIndex then
            itemObj = allEquipobj[j]
            break
        end
    end
    local itemData = json2tbl(itemjson(itemObj))
    local itemid = itemData.Index
    local petStdName = ItemEquip_cfg[itemid]['StdName'] or ""
    if not _PetEquipPos[petStdName] then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local stdPos = _PetEquipPos[petStdName]
    -- 宠物脱下装备
    pettakeoff(actor, mark, stdPos)
    --给新宠物穿
    PetSystemPay.takeEquipPet(actor, {MakeIndex = MakeIndex})
end

--宠物增加经验
function PetSystemPay.toAddPetExp(actor,EXP)
    local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
    local petUserID = getpetidx(actor, mark)
    --当前宠物ID
    local monsterId = tonumber(abil(actor, 203))
    --当前宠物经验值
    local myExp = tonumber(abil(actor, 204))
    --当前宠物等级
    local myLV = tonumber(abil(actor, 201))
    if monsterId> 0 and EXP > 0 then
        local lvNeedExpList = B_PetUpLevel[monsterId].BasePet_GrowCost
        if myLV ==  #lvNeedExpList then
            --已最大等级
        elseif myLV < #lvNeedExpList then
            local newExp =  myExp + tonumber(EXP)
            local newLV = myLV + 1
            if newExp >= tonumber(lvNeedExpList[newLV]) then
                newExp = newExp - tonumber(lvNeedExpList[newLV])
                --等级初始1级要减掉
                changeitemaddvalueex(actor, 28, 3, 201, "=", newLV - 1)
                --经验从0开始
                changeitemaddvalueex(actor, 28, 2, 204, "=", newExp)
                updateitemtoclient(actor,28) -- 将修改后的属性刷新到客户端
                recalcabilitys(actor)
                --升级后宠物获取最新属性
                PetSystemPay.setPetAttr(actor)
                local isPc = clientflag(actor) == 1
                --播放特效
                local methodName = isPc and "PetSystemPayPC" or "PetSystemPay"
                Message.sendmsgEx(actor, methodName,"PetLevelChange",{ petUserID = petUserID })
            else
                changeitemaddvalueex(actor, 28, 2, 204, "=", newExp)
                updateitemtoclient(actor,28) -- 将修改后的属性刷新到客户端
            end
        end
    end
end
-- 登录
GameEvent.add(EventCfg.onLoginEnd, function (actor)
    local autoOn = tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) == 1
    if autoOn then
        PetSystemPay.tryAutoRecallpet(actor)
    else
        local PetPay_MARK = gethumvar(actor, VarCfg.T_PetPay_MARK)
        if PetPay_MARK ~= "" then
            PetSystemPay.recallpet(actor)
        end
    end
    local PetPay_MARK = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if PetPay_MARK ~= "" then
        local baseSpeed = scriptabil(actor,9)
        local mountId = tonumber(abil(actor, 203))
        local mark = gethumvar(actor,VarCfg.T_PetPay_MARK)
        local Pet_Lego = B_PetUpLevel[mountId].Pet_Lego
        local baseSpeed = scriptabil(actor,9)
        if horsestate(actor) == 0 then
        else
            --原来是骑着的
            setscriptabilvalue(actor, 9, "=", baseSpeed+5000)
            unrecallpet(actor, mark)
            changeappear(actor,5,Pet_Lego)
        end
    end
end, PetSystemPay)
-- 玩家死亡
GameEvent.add(EventCfg.onPlayDie, function(actor, target)
    local PetPay_MARK = gethumvar(actor,VarCfg.T_PetPay_MARK)
    if PetPay_MARK ~= "" then
        PetSystemPay.unrecallpet(actor,true)
    end
end, PetSystemPay)
-- 玩家复活
GameEvent.add(EventCfg.onPlayRealive, function(actor)
    if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) == 1 then
        PetSystemPay.tryAutoRecallpet(actor)
    else
        local PetPay_MARK = gethumvar(actor,VarCfg.T_PetPay_MARK)
        if PetPay_MARK ~= "" then
            PetSystemPay.recallpet(actor)
        end
    end
end, PetSystemPay)
--穿戴宠物召唤符
GameEvent.add(EventCfg.onTakeOnEx, function(actor, itemObj, pos, itemname, itemid)
    if tonumber(pos) == 28 then
        if tonumber(abil(actor, 202)) == -1 then
            --初始化-1 需要设置成200
            changeitemaddvalueex(actor, 28, 5, 202, "=", 201)
            updateitemtoclient(actor,28) -- 将修改后的属性刷新到客户端
        end
        PetSystemPay.getPetDataByAttr(actor)
        PetSystemPay.tryAutoRecallpet(actor)
    end
end, PetSystemPay)

function PetSystemPay.takeOffAllequip(actor)
    local hasPet = json2tbl(gethumvar(actor, VarCfg.T_PetPay_Data)) or {}
    local petData = hasPet[1]
    local petIndex = 1
    if petData then
        -- 获取当前已穿戴所有宠物装备对象
        -- 宠物脱下装备
        -- ["灵兽环左"]  = 0,    
        -- ["灵兽防具"]  = 1,    
        -- ["灵兽环右"]  = 2,    
        -- ["坐骑装备"]  = 3,    
        pettakeoff(actor, petData.mark, 0)
        pettakeoff(actor, petData.mark, 1)
        pettakeoff(actor, petData.mark, 2)
        pettakeoff(actor, petData.mark, 3)
    end
end

function PetSystemPay.toDelAllTask(actor,monsterID)
    -- local monsterID = itematt(actor, itemObj.."_1")
    local petData = B_PetUpLevel[tonumber(monsterID)]
    if petData and petData.zs_level then
        local taskList = petData.zs_level[2]
        local TaskComplete_data = gethumvar(actor,VarCfg.T_TaskComplete_data)
        local TaskProgress_data = gethumvar(actor,VarCfg.T_TaskProgress_data)
        if TaskComplete_data == "" then
            TaskComplete_data = {}
        else
            TaskComplete_data = json2tbl(TaskComplete_data)
        end
        if TaskProgress_data == "" then
            TaskProgress_data = {}
        else
            TaskProgress_data = json2tbl(TaskProgress_data)
        end
        for i=1,#taskList do
            if TaskComplete_data[""..taskList[i]] then
                TaskComplete_data[""..taskList[i]] = nil
            end
             if TaskProgress_data[""..taskList[i]] then
                TaskProgress_data[""..taskList[i]] = nil
                newdeletetask(actor, taskList[i])
            end
        end
        sethumvar(actor, VarCfg.T_TaskComplete_data, tbl2json(TaskComplete_data))
        sethumvar(actor, VarCfg.T_TaskProgress_data, tbl2json(TaskProgress_data))
        Message.sendmsgEx(actor, "TaskPanelData","UpdataTaskList",{param1 = TaskProgress_data})   -- 更新客户端任务
     end
    
end
--脱下宠物召唤符
GameEvent.add(EventCfg.onTakeOffEx, function(actor, itemObj, pos, itemname, itemid)
    if tonumber(pos) == 28 then
        --把宠物的装备全部脱下
        PetSystemPay.takeOffAllequip(actor)
        PetSystemPay.getPetDataByAttr(actor)
    end
end, PetSystemPay)
--脱下宠物召唤符之前
GameEvent.add(EventCfg.onTakebeforeex, function(actor, itemObj, pos)
    if tonumber(pos) == 28 then
        --删掉已结任务里面的所有转生任务
        PetSystemPay.toDelAllTask(actor,tonumber(abil(actor, 203)))
    end
end, PetSystemPay)

--背包里直接穿戴宠物装备
GameEvent.add(EventCfg.onTakeonbeforeex,function(actor, itemObj, pos)
    --是否携带了灵兽召唤符
    if pos == 29 then
        local monsterId = tonumber(abil(actor, 203))
        if monsterId > 0  then
            local data = {
                MakeIndex = getiteminfo(itemObj, "MAKEINDEX")
            }
            --是否满足宠物等级条件
            local petLv = level(actor)
            local itemData = json2tbl(itemjson(itemObj))
            if petLv < ItemEquip_cfg[itemData.Index]['Pet_Needlevel'] then
                sendmsg(actor,9,"灵兽等级不足"..ItemEquip_cfg[itemData.Index]['Pet_Needlevel'].."级")
            else
                PetSystemPay.takeEquipPet(actor, data)
            end
        else
            sendmsg(actor,9,"请携带灵兽召唤符")
        end
    end
end,PetSystemPay)

--人物获得经验，分配给宠物（已关闭：等级跟随人物）
GameEvent.add(EventCfg.onChangeExp, function(actor, exp)
end, PetSystemPay)

-- 宠物死亡复活：扣忠诚度点数 / 还魂符道具ID
local PET_REVIVE_LOYALTY_COST = 20
local PET_REVIVE_FH_ITEM = 335
-- 读召唤符上的忠诚度202（优先currabil）
function PetSystemPay.getPetLoyalty(actor)
    local v = tonumber(currabil(actor, 202))
    if not v then
        v = tonumber(abil(actor, 202)) or 0
    end
    if v < 0 then
        v = 0
    end
    return v
end

-- 人物升级：同步灵兽等级与属性
GameEvent.add(EventCfg.onPlayLevelUp, function(actor, cur_level, before_level)
    local monsterId = tonumber(abil(actor, 203)) or 0
    if monsterId <= 0 then
        return
    end
    PetSystemPay.syncPetLevelToPlayer(actor)
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if mark ~= "" then
        PetSystemPay.setPetAttr(actor)
        delattlist(actor, VarCfg.Attr_Pet_ExpBonus)
        local expNum = level(actor) * 25
        addattlist(actor, VarCfg.Attr_Pet_ExpBonus, "=", "12#"..expNum)
    end
end, PetSystemPay)

-- 人物属性变化：刷新已召唤灵兽五项属性
GameEvent.add(EventCfg.onAttrChange, function(actor, attrId)
    attrId = tonumber(attrId)
    if attrId ~= 1 and attrId ~= 23 and attrId ~= 50 and attrId ~= 51 and attrId ~= 52 then
        return
    end
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if mark == "" then
        return
    end
    PetSystemPay.setPetAttr(actor)
end, PetSystemPay)
-- 宠物已死亡时：用忠诚度复活（最多扣20，不足扣到0）
function PetSystemPay.tryRevivePetByLoyalty(actor)
    local petIsDie = tonumber(abil(actor, 205)) or 0
    if petIsDie <= 0 then
        return true
    end
    if not B_PetUpLevel[tonumber(abil(actor, 203))] then
        return false
    end
    local t = gethumvar(actor, VarCfg.T_PetPay_Data)
    if t == "" then
        return false
    end
    t = json2tbl(t)
    if not t[1] or not t[1].mark then
        return false
    end
    local monsterFood = PetSystemPay.getPetLoyalty(actor)
    if monsterFood <= 0 then
        return false
    end
    local deductCost = monsterFood
    if deductCost > PET_REVIVE_LOYALTY_COST then
        deductCost = PET_REVIVE_LOYALTY_COST
    end
    changeitemaddvalueex(actor, 28, 5, 202, "-", deductCost)
    updateitemtoclient(actor, 28)
    PetSystemPay.doRevivePetCore(actor, t, true)
    sendmsg(actor, 9, "消耗" .. deductCost .. "点忠诚度，宠物已复活")
    return true
end

-- 召唤状态下宠物战死：自动扣忠诚复活，够则再召唤，不够只提示一次
function PetSystemPay.autoReviveOnPetDie(actor)
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if mark == "" then
        return
    end
    -- 开了自动召唤：延迟走统一入口（先喂再复活再召）
    if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) == 1 then
        local obj = {
            UserID = userid(actor)
        }
        addtimerex(actor, 52, 500, 1, "@ontimer52_auto", tbl2json(obj))
        return
    end
    -- 未开自动召唤：保持原逻辑
    if not PetSystemPay.tryRevivePetByLoyalty(actor) then
        sendmsg(actor, 9, "当前宠物已死亡，忠诚度不足请先喂养或使用还魂符")
        return
    end
    if PetSystemPay.getPetLoyalty(actor) <= 0 then
        sendmsg(actor, 9, "当前宠物已死亡，忠诚度不足请先喂养或使用还魂符")
        return
    end
    local obj = {
        UserID = userid(actor)
    }
    addtimerex(actor, 52, 500, 1, "@ontimer52", tbl2json(obj))
end

-- 复活共用：205清零、改回名字、realivepet、已召唤则再召唤
function PetSystemPay.doRevivePetCore(actor, t, skipRecall)
    changeitemaddvalueex(actor, 28, 6, 205, "=", 0)
    local equipId = bodyiteminfo(actor, "28_INDEX")
    local newName = ItemEquip_cfg[tonumber(equipId)].Name
    changeitemname(actor, 28, newName)
    updateitemtoclient(actor, 28)
    recalcabilitys(actor)
    realivepet(actor, t[1].mark)
    -- 刷新主界面宠物血条，避免客户端一直显示“已死亡”
    local allAttr, icon = PetSystemPay.getPetAttr(actor)
    local maxHp = 1
    for id, value in pairs(allAttr) do
        if id == 1 then
            maxHp = value
            break
        end
    end
    local isPc = clientflag(actor) == 1
    local methodName = isPc and "PCMainPlayer" or "MainPlayer"
    Message.sendmsgEx(actor, methodName, "setPetInfo", {type = "red", max = maxHp, now = maxHp, icon = icon})
    if not skipRecall then
        local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
        if mark ~= "" then
            local monsterFood = PetSystemPay.getPetLoyalty(actor)
            if monsterFood > 0 then
                PetSystemPay.recallpet(actor)
            end
        end
    end
end
function PetSystemPay.fhPet(actor, ItemID)
    ItemID = tonumber(ItemID)
    local petIsDie = tonumber(abil(actor, 205))
    local petData = B_PetUpLevel[tonumber(abil(actor, 203))]
    local msg = ""
    local t = gethumvar(actor, VarCfg.T_PetPay_Data)
    if petData then
        t = json2tbl(t)
    else
        msg = "请穿戴灵兽召唤符"
        sendmsg(actor, 9, msg)
        return
    end
    if petIsDie <= 0 then
        sendmsg(actor, 9, "宠物未死亡，无须复活")
        return
    end
    if ItemID ~= PET_REVIVE_FH_ITEM then
        sendmsg(actor, 9, "请使用还魂符(未转职灵兽)复活")
        return
    end
    local monsterFood = tonumber(abil(actor, 202)) or 0
    if monsterFood > 0 then
        sendmsg(actor, 9, "忠诚度未耗尽，请在复活界面消耗忠诚度复活")
        return
    end
    if bagitemcount(actor, PET_REVIVE_FH_ITEM) <= 0 then
        sendmsg(actor, 9, "还魂符不足，无法复活")
        return
    end
    PetSystemPay.doRevivePetCore(actor, t)
    takeitem(actor, PET_REVIVE_FH_ITEM .. "#1")
    sendmsg(actor, 9, "宠物已复活")
end
function PetSystemPay.toDoRecalcabilitys(actor)
    local petIsDie = tonumber(abil(actor, 205))
    local petData = B_PetUpLevel[tonumber(abil(actor, 203))]
    local msg = ""
    local t = gethumvar(actor, VarCfg.T_PetPay_Data)
    if not petData then
        sendmsg(actor, 9, "请穿戴灵兽召唤符")
        return
    end
    t = json2tbl(t)
    if petIsDie <= 0 then
        sendmsg(actor, 9, "宠物未死亡，无须复活")
        return
    end
    local monsterFood = PetSystemPay.getPetLoyalty(actor)
    if monsterFood > 0 then
        -- 最多扣20，不够20就扣到0（例如只剩1就扣1）
        local deductCost = monsterFood
        if deductCost > PET_REVIVE_LOYALTY_COST then
            deductCost = PET_REVIVE_LOYALTY_COST
        end
        changeitemaddvalueex(actor, 28, 5, 202, "-", deductCost)
        updateitemtoclient(actor, 28)
        PetSystemPay.doRevivePetCore(actor, t)
        msg = "消耗" .. deductCost .. "点忠诚度，宠物已复活"
    else
        if bagitemcount(actor, PET_REVIVE_FH_ITEM) <= 0 then
            msg = "还魂符不足，请前往泫勃派NPC小香处购买"
        else
            PetSystemPay.doRevivePetCore(actor, t)
            takeitem(actor, PET_REVIVE_FH_ITEM .. "#1")
            msg = "宠物已复活"
        end
    end
    sendmsg(actor, 9, msg)
end

function PetSystemPay.huifu(actor, itemid, itemobj, curdura, maxdura)
    itemid = tonumber(itemid) or 0
    if not Item_cfg[itemid] then
        return
    end
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    local petidx = getpetidx(actor, mark)
    local itemData = json2tbl(itemjson(itemobj)) or {}
    -- 优先用 beforeeatitem 传入的 curdura，避免 itemjson 与界面不一致
    local nowDura = tonumber(curdura)
    if not nowDura or nowDura <= 0 then
        nowDura = tonumber(itemData["dura"]) or 0
    end
    local itemMakeIndex = getiteminfo(itemobj, "MAKEINDEX")
    local cfgDuraMax = tonumber(Item_cfg[itemid]["DuraMax"]) or tonumber(maxdura) or 0
    if Item_cfg[itemid]["SubType"] == 8 then
        local nowPetHp = tonumber(currabil(petidx, 1)) or 0
        local maxPetHp = tonumber(abil(petidx, 1)) or 0
        if nowPetHp >= maxPetHp then
            return
        end
        if nowDura <= 0 then
            return
        end
        local needHp = maxPetHp - nowPetHp
        -- 本次最多只用当前这一颗的剩余耐久（对齐九转丹：一颗用完再扣1个）
        local useHeal = needHp
        if useHeal > nowDura then
            useHeal = nowDura
        end
        if useHeal <= 0 then
            return
        end
        local remainDura = nowDura - useHeal
        local overlapBefore = tonumber(itemData["OverLap"]) or tonumber(itemData["overlap"]) or 1
        PetSystemPay.setPetAttr(actor, nowPetHp + useHeal)
        if remainDura <= 0 then
            delitembymakeindex(actor, itemMakeIndex, 1)
            -- 堆叠扣 1 颗后引擎未必把下一颗 dura 重置为满值，需手动刷新
            if overlapBefore > 1 and cfgDuraMax > 0 then
                changeiteminfo(actor, itemobj, 1, "=", cfgDuraMax)
                updateitemtoclient(actor, itemobj)
            end
        else
            changeiteminfo(actor, itemobj, 1, "-", useHeal)
            updateitemtoclient(actor, itemobj)
        end
    end

    if Item_cfg[itemid]["SubType"] == 9 then
        --暂无回蓝
        -- local nowPetMp = tonumber(currabil(petidx, 2))
        -- local maxPetMp = tonumber(abil(petidx, 2))
        -- if nowPetMp < maxPetMp then
        --     local min = maxPetMp - nowPetMp
        --     local newDura = nowDura - min
        --     if newDura <=0 then
        --         --没有了，有多少就加多少
        --         local newMp = nowPetMp + nowDura
        --         PetSystemPay.setPetAttr(actor,newMp,2)
        --         delitembymakeindex(actor, itemMakeIndex, 1)
        --     else
        --         dump(newDura)
        --         changeiteminfo(actor, itemobj, 1,"-",min)
        --         PetSystemPay.setPetAttr(actor,maxPetMp,2)
        --     end
        -- end
    end
end
-- 融合随机属性：取该条配置的「满值」
local function _getFusionAttrMaxVal(one)
    if one.values and #one.values > 0 then
        local maxVal = one.values[1]
        for j = 2, #one.values do
            if one.values[j] > maxVal then
                maxVal = one.values[j]
            end
        end
        return maxVal
    end
    return one.max
end

-- 是否全部满属性（390001~390004 合成符，按 B_Pet_FusionAttr 配置判定）
function PetSystemPay.isFusionPerfect(equipId, rolled)
    local eid = tonumber(equipId)
    local pool = B_Pet_FusionAttr[eid]
    if not pool or #pool == 0 then
        return false
    end
    for i, one in ipairs(pool) do
        if rolled[i] ~= _getFusionAttrMaxVal(one) then
            return false
        end
    end
    return true
end
-- 播放与装备强化成功相同的音效（含+10）
local function _playQHSuccessSound(actor)
    local soundGender = gender(actor)
    local soundGenderIndex = soundGender * 2 + 1
    local soundList = EquipQHTab[1] and EquipQHTab[1]["sound"] and EquipQHTab[1]["sound"][soundGenderIndex]
    if soundList and #soundList > 0 then
        local soundID = soundList[math.random(1, #soundList)]
        playsound(actor, soundID, 1, 0)
    end
end

-- 全服喇叭播报 + 满属性特效（通知客户端）
function PetSystemPay.broadcastFusionPerfect(actor, equipId)
    local eid = tonumber(equipId)
    local cfg = B_Pet_HC[eid]
    local petName = (cfg and cfg.name) or "灵兽召唤符"
    local roleName = targetinfo(actor, "NAME") or "某位侠士"
    local msg = "[color=#00ff00]" .. roleName .. "[/color]鸿运当头，合成了满属性[color=#ffff00]" .. petName .. "[/color]！"
    sendnoticemsg(actor, 255, 255, msg, 1)
    sendmovemsg(actor, 1, 255, -1, 81, 2, msg)
    _playQHSuccessSound(actor)
    local isPc = clientflag(actor) == 1
    Message.sendmsgEx(actor, isPc and "PcEquipDuanZao" or "EquipDuanZao", "PlaySuccessEffect", {})
end
-- 融合召唤符：按 B_Pet_FusionAttr 给新进包的符写随机属性
function PetSystemPay.applyFusionAttr(actor, beforeBag, equipId)
    local pool = B_Pet_FusionAttr[tonumber(equipId)]
    if not pool or #pool == 0 then
        return
    end
    local itemObj = nil
    for _, makeIndex in ipairs(getbagitems(actor) or {}) do
        if not beforeBag[tostring(makeIndex)] then
            local obj = itemobjbymakeindex(actor, makeIndex)
            if obj and tonumber(getiteminfo(obj, "INDEX")) == tonumber(equipId) then
                itemObj = obj
                break
            end
        end
    end
    if not itemObj then
        return
    end
    local rolled = {}
    for i, one in ipairs(pool) do
        local val
        if one.values and #one.values > 0 then
            val = one.values[math.random(1, #one.values)]
        else
            val = math.random(one.min, one.max)
        end
        rolled[i] = val
        changeitemaddvalueex(actor, itemObj, one.flag, one.attrId, "=", val)
    end
    updateitemtoclient(actor, itemObj)
    if PetSystemPay.isFusionPerfect(equipId, rolled) then
        PetSystemPay.broadcastFusionPerfect(actor, equipId)
    end
end

function PetSystemPay.givePetEquipAfterFusion(actor, equipId)
    local beforeBag = {}
    for _, mi in ipairs(getbagitems(actor) or {}) do
        beforeBag[tostring(mi)] = true
    end
    giveitem(actor, equipId .. "#1")
    PetSystemPay.applyFusionAttr(actor, beforeBag, equipId)
end
function PetSystemPay.fusionPetByFragment(actor, itemid, useNumber)
    useNumber = tonumber(useNumber) or 1
    if useNumber < 1 then
        useNumber = 1
    end
    for equipId, v in pairs(B_Pet_HC) do
        if v.Synthesis and v.Synthesis[1] == itemid then
            local perFrag = v.Synthesis[2] or 5
            local totalFrag = perFrag * useNumber
            if bagitemcount(actor, itemid) < totalFrag then
                sendmsg(actor, 9, "碎片数量不足,无法合成")
                return
            end
            if v.Synthesis_Money then
                for w = 1, #v.Synthesis_Money do
                    local moneyType = v.Synthesis_Money[w][1]
                    local totalCost = v.Synthesis_Money[w][2] * useNumber
                    local myMoney = money(actor, moneyType) or 0
                    if totalCost >= myMoney then
                        sendmsg(actor, 9, "货币不足,无法合成")
                        return
                    end
                end
            end
            if v.Synthesis_Money then
                for w = 1, #v.Synthesis_Money do
                    changemoney(actor, v.Synthesis_Money[w][1], "-", v.Synthesis_Money[w][2] * useNumber)
                end
            end
            takeitem(actor, itemid .. "#" .. totalFrag)
            for n = 1, useNumber do
                PetSystemPay.givePetEquipAfterFusion(actor, equipId)
            end
            return
        end
    end
end

-- 灵宠经验丹（347）每颗增加的经验，按服里习惯改
local PET_EXP_DAN_VALUE = 500

function PetSystemPay.usePetExpDan(actor, itemid, useNumber)
    useNumber = tonumber(useNumber) or 1
    if useNumber < 1 then
        useNumber = 1
    end
    local monsterId = tonumber(abil(actor, 203)) or 0
    if monsterId <= 0 then
        sendmsg(actor, 9, "请先穿戴灵兽召唤符")
        return
    end

    local petIsDie = tonumber(abil(actor, 205)) or 0
    if petIsDie > 0 then
        sendmsg(actor, 9, "灵兽已死亡，请先复活")
        return
    end
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK)
    if mark == "" then
        sendmsg(actor, 9, "请先召唤灵兽后再使用")
        return
    end
    if bagitemcount(actor, itemid) < useNumber then
        sendmsg(actor, 9, "道具不足")
        return
    end
    local totalExp = PET_EXP_DAN_VALUE * useNumber
    local addLeft = totalExp
    while addLeft > 0 do
        monsterId = tonumber(abil(actor, 203)) or 0
        if monsterId <= 0 then
            break
        end
        local myLV = tonumber(abil(actor, 201)) or 0
        local lvList = B_PetUpLevel[monsterId].BasePet_GrowCost
        if not lvList or myLV >= #lvList then
            sendmsg(actor, 9, "灵兽已达最高等级")
            break
        end
        local myExp = tonumber(abil(actor, 204)) or 0
        local need = tonumber(lvList[myLV + 1]) - myExp
        if need <= 0 then
            need = tonumber(lvList[myLV + 1])
        end
        if not need or need <= 0 then
            break
        end
        local once = addLeft
        if once > need then
            once = need
        end
        PetSystemPay.toAddPetExp(actor, once)
        addLeft = addLeft - once
    end
    if addLeft >= totalExp then
        return
    end
    takeitem(actor, itemid .. "#" .. useNumber)
    sendmsg(actor, 9, "灵兽获得经验 " .. (totalExp - addLeft))
end
GameEvent.add(EventCfg.stdUseItem, function(actor, itemid, itemobj, useNumber, param1, param2)
    if itemid == 335 or itemid == 336 or itemid == 337 or itemid == 338 then
        PetSystemPay.fhPet(actor,itemid)
    end
    if itemid == 352 then
        PetSystemPay.usePetExpDan(actor, itemid, useNumber)
    end
    -- SubType 8/9 宠物回血回蓝已在 beforeeatitem -> onBeforeEatPetHeal 处理，此处不再重复

    for i,v in pairs(B_Pet_HC) do
        if v.Synthesis and v.Synthesis[1] == itemid then
            PetSystemPay.fusionPetByFragment(actor, itemid, useNumber)
            break
        end
    end
end, PetSystemPay)

function PetSystemPay.finishedZS(actor,taskID)
    local monsterId = tonumber(abil(actor, 203))
    local petData = B_PetUpLevel[monsterId]
    if petData and petData.zs_level then
        local taskList = petData.zs_level[2]
        local TaskComplete_data = json2tbl(gethumvar(actor,VarCfg.T_TaskComplete_data)) -- 已完成任务id {[已完成任务id]=1,........}
        local finishtime = 0
        for i=1,#taskList do
            if TaskComplete_data[""..taskList[i]] then
                finishtime = finishtime + 1
            end
        end
        --完成了所有转生任务可以转生
        if finishtime == #taskList then
            local newMonID = petData.zs_level[3]
            local min = tonumber(newMonID) - monsterId
            local fh = "+"
            if min < 0 then
                fh = "-"
                min = monsterId - tonumber(data.monsterID)
            end
            --更新装备上的宠物id
            changeitemaddvalueex(actor, 28, 1, 203, fh, min)
            updateitemtoclient(actor,28) -- 将修改后的属性刷新到客户端
            --处理新宠物
            PetSystemPay.changeMonster(actor,newMonID)
            --删掉所有转生任务，给其他的宠物转生用
            for i=1,#taskList do
                TaskComplete_data[""..taskList[i]]= nil
            end
            sethumvar(actor, VarCfg.T_TaskComplete_data, tbl2json(TaskComplete_data))
        end
    end
end
--完成转生任务（暂时关闭灵兽转职）
--[[
GameEvent.add(EventCfg.onTaskFinish, function(actor, taskID)
    if Task_cfg[taskID]['task_type'] == 4 then
        PetSystemPay.finishedZS(actor,taskID)
    end
end, PetSystemPay)
]]

--宠物死亡
GameEvent.add(EventCfg.onFightBBDie,function(pet) 
    local monId = targetinfo(pet, "ID")
    local mastertId = targetinfo(pet,"MASTERID")
    -- 新版宠物
    local myPetMonsterId = tonumber(abil(mastertId, 203))
    if myPetMonsterId > 0 and monId == myPetMonsterId then
        changeitemaddvalueex(mastertId, 28, 6, 205, "=", 10)
        local equipId = bodyiteminfo(mastertId, "28_INDEX")
        local newName = ItemEquip_cfg[tonumber(equipId)].Name .."(已死亡)"
        changeitemname(mastertId, 28, newName)
        updateitemtoclient(mastertId,28) -- 将修改后的属性刷新到客户端
        local isPc = clientflag(mastertId) == 1
        local methodBottom = isPc and "PCMainBottom" or "MainBottom"
        Message.sendmsgEx(mastertId, methodBottom,"isShowUpOrDown")
        -- 召唤状态下战死：自动扣忠诚复活并再召唤
        PetSystemPay.autoReviveOnPetDie(mastertId)
    end
end,PetSystemPay)
-- 口粮进背包：已开自动召唤且缺忠诚/已死亡时，再试喂+召
GameEvent.add(EventCfg.onAddBag, function(actor, itemObj, itemid)
    if tonumber(gethumvar(actor, VarCfg.U_Pet_get_exp)) ~= 1 then
        return
    end
    if tonumber(abil(actor, 203)) <= 0 then
        return
    end
    if not _isPetFoodItemId(itemid) then
        return
    end
    local loyalty = PetSystemPay.getPetLoyalty(actor)
    local petDead = (tonumber(abil(actor, 205)) or 0) > 0
    local mark = gethumvar(actor, VarCfg.T_PetPay_MARK) or ""
    local notSummoned = (mark == "")
    -- 已在外面、忠诚够、没死：捡口粮不打扰
    if not notSummoned and loyalty > 0 and not petDead then
        return
    end
    PetSystemPay.tryAutoRecallpet(actor)
end, PetSystemPay)

Message.RegisterNetMsg(ssrNetMsgCfg.PetSystemPay, PetSystemPay)
return PetSystemPay




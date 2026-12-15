bag = {}
local filname = "bag"
local Recycle = require("Envir/QuestDiary/game_config/Recycle.lua")
local RecycleItemCfg = require("Envir/QuestDiary/game_config/RecycleItemCfg")
function bag.setAutoPick(actor,data)
    sethumvar(actor,VarCfg.U_AutoPick,data)
    pickupitems(actor, data, 15, 500,999)
end

function bag.setAutoSell(actor,data)
    sethumvar(actor,VarCfg.U_AutoSell,data)
end

function bag.setFilterLv(actor,data)
    local allCheckBox = gethumvar(actor,VarCfg.T_AUTO_SELL_IDS)
    if allCheckBox == "" or allCheckBox == 0 then
        allCheckBox = {}
    else
        allCheckBox = json2tbl(allCheckBox)
    end
    local IsLvCheck = false
    for _,obj in pairs(Recycle) do
        if obj.ConditionType == 1 and allCheckBox[obj.Name] == 1 then
            IsLvCheck = true
            break
        end
    end
    if IsLvCheck == false then
        allCheckBox[Recycle[1].Name] = 1
    end
    sethumvar(actor,VarCfg.T_AUTO_SELL_IDS,tbl2json(allCheckBox))
    sethumvar(actor,VarCfg.U_AutoFilterByLv, data)
end

function bag.sellAll(actor,data)
    recycleAllItem(actor,data)
    Message.sendmsgEx(actor, "BagRecycleViewModel","updateView")
end

function bag.setCheckBox(actor,data)
    local allCheckBox = gethumvar(actor,VarCfg.T_AUTO_SELL_IDS)
    local name = data.boxName
    local status = data.status
    if allCheckBox == "" or allCheckBox == 0 then
        allCheckBox = {}
    else
        allCheckBox = json2tbl(allCheckBox)
    end

    allCheckBox[name] = status
    sethumvar(actor,VarCfg.T_AUTO_SELL_IDS,tbl2json(allCheckBox))
end

function bag.setCheckLvBox(actor,data)
    local allCheckBox = gethumvar(actor,VarCfg.T_AUTO_SELL_IDS)
    local name = data.boxName
    local status = data.status
    if allCheckBox == "" or allCheckBox == 0 then
        allCheckBox = {}
    else
        allCheckBox = json2tbl(allCheckBox)
    end
    for _,obj in pairs(Recycle) do
        if obj.ConditionType == 1 and obj.Name == name then
            allCheckBox[obj.Name] = 1
        elseif obj.ConditionType == 1 then
            allCheckBox[obj.Name] = 0
        end
    end
    sethumvar(actor,VarCfg.T_AUTO_SELL_IDS,tbl2json(allCheckBox))
end


function bag.openWareShop(actor)
    if not PkPunish.tryOpenShop(actor) then
        return
    end
    opennpcshop(actor, 1, 1, 1,"随身商店")
end
function bag.toOpenStorage(actor, data)
    if not PkPunish.checkStorage(actor) then
        return
    end
    Message.sendmsgEx(actor, "npcDialog", "openStorage", data or {})
end
-- 更新模型
local modelequip = {1,13,12}
function bag.UpdataModel(actor,data)
    local index = data.index or 0
    local equipObj = bodyiteminfo(actor, modelequip[index+1]..'_OBJ') or 0
    local equipID = tonumber(getiteminfo(equipObj, "INDEX") or 0)
    local modelID = ItemEquip_cfg[equipID] and ItemEquip_cfg[equipID].Model or 0
    if modelID > 0 then
        changeappear(actor, 0, modelID)
        sethumvar(actor,VarCfg.U_Role_ModelIndex,index)
    else
        changeappear(actor, 0, 0)
        sethumvar(actor,VarCfg.U_Role_ModelIndex,0)
    end
end
function bag.getEquipModel(actor)
    local index = gethumvar(actor,VarCfg.U_Role_ModelIndex) or 0
    local equipObj = bodyiteminfo(actor, modelequip[index+1]..'_OBJ') or 0
    local equipID = tonumber(getiteminfo(equipObj, "INDEX") or 0)
    local modelID = ItemEquip_cfg[equipID] and ItemEquip_cfg[equipID].Model or 0
    -- 阵营大于0 转职大于0 更新模型
    if modelID > 0 then
        changeappear(actor, 0, modelID)
    else
        changeappear(actor, 0, 0)
        sethumvar(actor,VarCfg.U_Role_ModelIndex,0)
    end
end
GameEvent.add(EventCfg.onLogin, function(actor)
    bag.getEquipModel(actor)
    bag.getRecycleKeepMap(actor)
    bag.initKeepOwnJob(actor)
end, bag)

-- 装备脱下事件
GameEvent.add(EventCfg.onTakeOffEx, function(actor, itemObj, pos, itemname, itemid)
    bag.getEquipModel(actor)
end, bag)
-- 装备穿戴事件
GameEvent.add(EventCfg.onTakeOnEx, function(actor, itemObj, pos, itemname, itemid)
    bag.getEquipModel(actor)
end, bag)
-- 保留本职业：1=保留(默认) 0=不保留
function bag.initKeepOwnJob(actor)
    -- U34=1 表示玩家自己点过，不再自动改 U33
    local touched = tonumber(gethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB_SET)) or 0
    if touched == 1 then
        return
    end
    local v = gethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB)
    if v == nil or v == "" or tonumber(v) == 0 then
        sethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB, 1)
    end
end

function bag.getKeepOwnJob(actor)
    local touched = tonumber(gethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB_SET)) or 0
    local v = gethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB)
    if touched ~= 1 and (v == nil or v == "" or tonumber(v) == 0) then
        return 1
    end
    if v == nil or v == "" then
        return 1
    end
    return tonumber(v) or 1
end

function bag.setKeepOwnJob(actor, data)
    local status = tonumber(data.status) or 0
    sethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB, status)
    sethumvar(actor, VarCfg.U_RECYCLE_KEEP_OWN_JOB_SET, 1)
end

-- 回收设置：背包满多少格才触发自动回收（滑动条 Regenerationgear）
function bag.setRecycleSlotThreshold(actor, data)
    local minSlot = 150
    local maxSlot = 178
    local val = tonumber(data.value) or minSlot
    if val < minSlot then
        val = minSlot
    end
    if val > maxSlot then
        val = maxSlot
    end
    sethumvar(actor, VarCfg.U_RECYCLE_SLOT_THRESHOLD, val)
end

function bag.getRecycleKeepMap(actor)
    local j = gethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS)
    local map = {}
    if j and j ~= "" and j ~= 0 then
        map = json2tbl(j) or {}
    end
    if not map or not next(map) then
        map = RecycleItemCfg.BuildDefaultKeepMap()
        sethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS, tbl2json(map))
    end
    return map
end

-- 勾上=1自动回收，取消=0不回收
function bag.setRecycleKeepItem(actor, data)
    local itemId = tostring(data.itemId)
    local status = tonumber(data.status) or 1
    local map = bag.getRecycleKeepMap(actor)
    map[itemId] = status
    sethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS, tbl2json(map))
end

-- 整表保存（点保存按钮时用）
function bag.saveRecycleKeepMap(actor, data)
    local map = data or {}
    sethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS, tbl2json(map))
end

-- 一键反选当前页
function bag.invertRecycleKeepTab(actor, data)
    local tab = tonumber(data.tab) or 1
    local map = bag.getRecycleKeepMap(actor)
    for _, v in ipairs(RecycleItemCfg.GetItemsByTab(tab)) do
        local key = tostring(v.ItemID)
        if map[key] == 1 then
            map[key] = 0
        else
            map[key] = 1
        end
    end
    sethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS, tbl2json(map))
end

-- 恢复细项为配置表默认（含 DEFAULT_KEEP_0_IDS）
function bag.resetRecycleKeepDefault(actor, data)
    local map = RecycleItemCfg.BuildDefaultKeepMap()
    sethumvar(actor, VarCfg.T_RECYCLE_KEEP_IDS, tbl2json(map))
end

Message.RegisterNetMsg(ssrNetMsgCfg.bag, bag)
return bag
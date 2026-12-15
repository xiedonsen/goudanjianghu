AutoBuyMedicine = {}

local JINFU_BUFF = 9046
local TIP_CD_SEC = 30
local MAX_THRESHOLD = 999

local buy_threshold_tab = {
    VarCfg.U_AutoBuy_RedThreshold,
    VarCfg.U_AutoBuy_BlueThreshold,
    VarCfg.U_AutoBuy_RationThreshold,
    VarCfg.U_AutoBuy_PetRedThreshold,
    VarCfg.U_AutoBuy_ArrowThreshold,
}
local buy_type_tab = {
    VarCfg.U_AutoBuy_RedType,
    VarCfg.U_AutoBuy_BlueType,
    VarCfg.U_AutoBuy_RationType,
    VarCfg.U_AutoBuy_PetRedType,
    VarCfg.U_AutoBuy_ArrowType,
}
local Store_cfg = require("Envir/QuestDiary/game_config/Store.lua")
local Item_cfg = require("Envir/QuestDiary/game_config/Item.lua")

-- 右侧一栏五个自动买药（与客户端下拉名称一致）
local auto_buy_cfg = {
    { options = {
        { item = "金疮药(小)", storeId = 231 },
        { item = "金疮药(中)", storeId = 232 },
        { item = "金疮药(大)", storeId = 233 },
        { item = "金疮药(超)", storeId = 237 },
        { item = "精炼九转丹", storeId = 2 },
    }},
    { options = {
        { item = "人参",           storeId = 234 },
        { item = "野山参",         storeId = 235 },
        { item = "雪原参",         storeId = 236 },
        { item = "益元参",         storeId = 238 },
        { item = "精炼千年雪参", storeId = 3 },
    }},
    { options = {
        { item = "小麦",   storeId = 336 },
        { item = "麻雀肉", storeId = 339 },
        { item = "羚羊肉", storeId = 342 },
        { item = "野猪肉", storeId = 345 },
    }},
    { options = {
        { item = "兽灵药小", storeId = 349 },
        { item = "兽灵药中", storeId = 350 },
        { item = "兽灵药大", storeId = 351 },
        { item = "灵兽九转丹",   storeId = 4 },
    }},
    { options = {
        { item = "雕翎箭", storeId = 249 },
        { item = "狼牙箭", storeId = 250 },
        { item = "破甲锥", storeId = 251 },
        { item = "透骨钉", storeId = 252 },
        { item = "奔雷",   storeId = 253 },
        { item = "紫电",   storeId = 254 },
    }},
}

-- 中间栏自动用药丹药配置（后续加药只改此表 + UI 勾选）
-- itemId 用数字，避免中文乱码；label 仅用于提示
local auto_pill_cfg = {
    { label = "五色神丹",       itemId = 124, storeId = 5, buffId = 9043, bit = 1 },
    { label = "大培元丹",       itemId = 126, storeId = 6, buffId = 9068, bit = 2 },
    { label = "进宝招财猫",     itemId = 233, storeId = 7, buffId = 9062, bit = 3 },
    { label = "太极神丹(2小时)", itemId = 230, storeId = 8, buffId = 9059, bit = 4 },
}

local function tip_once(actor, tipVar, msg)
    local last = gethumvar(actor, tipVar) or 0
    local now = os.time()
    if now - last < TIP_CD_SEC then
        return
    end
    sethumvar(actor, tipVar, now)
    sendmsg(actor, 9, msg)
end

local function tip_once_buy(actor, msg)
    tip_once(actor, VarCfg.U_AutoBuy_TipCd, msg)
end

local function tip_once_pill(actor, msg)
    tip_once(actor, VarCfg.U_AutoUse_PillTipCd, msg)
end

-- itemRef 支持物品名称或物品 ID
local function bag_can_add(actor, itemRef)
    local cur = bagitemcount(actor, itemRef) or 0
    if cur > 0 then
        return true
    end
    return (tonumber(bagnilcount(actor)) or 0) >= 1
end

local function get_store_price(storeId)
    local row = Store_cfg[storeId]
    if type(row) ~= "table" then
        return nil
    end
    local ct = tostring(row.Costtype or "")
    local first = ct
    if string.find(ct, "#", 1, true) then
        first = string.split(ct, "#")[1]
    end
    local moneyId = tonumber(first) or 0
    local price = tonumber(row.Nowprice) or 0
    if price < 1 then
        return nil
    end
    if moneyId == 1 then
        return "gold", price
    end
    if moneyId == 2 or moneyId == 5 then
        return "yb", price
    end
    return nil
end

local function pay_and_give(actor, itemRef, need, payMode, unitPrice, tipVar, tipPrefix)
    if not bag_can_add(actor, itemRef) then
        tip_once(actor, tipVar, tipPrefix .. ": 背包已满，无法购买")
        return false
    end
    local cost = need * unitPrice
    if payMode == "gold" then
        if getallgold(actor) < cost then
            tip_once(actor, tipVar, tipPrefix .. ": 金币不足，无法购买")
            return false
        end
        if not delbindgold(actor, cost) then
            return false
        end
    else
        if getallyb(actor) < cost then
            tip_once(actor, tipVar, tipPrefix .. ": 元宝不足，无法购买")
            return false
        end
        delbindyb(actor, cost)
    end
    local giveStr = tostring(itemRef) .. "#" .. need
    if not getJinFu(actor) then
        giveStr = giveStr .. "#1891"
    end
    giveitem(actor, giveStr)
    return true
end

-- ========== 挂机右侧自动买药 ==========

local function buy_consumable_one(actor, idx)
    local threshold = gethumvar(actor, buy_threshold_tab[idx]) or 0
    if threshold < 1 then
        return
    end
    local cfg = auto_buy_cfg[idx]
    if not cfg or not cfg.options then
        return
    end
    local typeIdx = tonumber(gethumvar(actor, buy_type_tab[idx])) or 0
    if typeIdx < 0 then typeIdx = 0 end
    if typeIdx >= #cfg.options then typeIdx = 0 end
    local pick = cfg.options[typeIdx + 1]
    local itemName = pick.item
    local storeId = pick.storeId
    local payMode, unitPrice = get_store_price(storeId)
    if not payMode or not unitPrice then
        return
    end
    local cur = bagitemcount(actor, itemName) or 0
    if cur >= threshold then
        return
    end
    local need = threshold - cur
    if need < 1 then
        return
    end
    pay_and_give(actor, itemName, need, payMode, unitPrice, VarCfg.U_AutoBuy_TipCd, "自动买药")
end

local function tick_buy_consumable(actor)
    for i = 1, 5 do
        buy_consumable_one(actor, i)
    end
end

function AutoBuyMedicine.onSetThreshold(actor, page, count)
    if not hasbuff(actor, JINFU_BUFF) then
        sendmsg(actor, 9, "自动买药: 请先使用无极金尊符！")
        return
    end
    page = tonumber(page) or 0
    count = tonumber(count) or 0
    if count < 0 or count > MAX_THRESHOLD then
        sendmsg(actor, 9, "自动买药: 请输入0~999的数字（0为关闭）")
        return
    end
    if page >= 1 and page <= 5 then
        sethumvar(actor, buy_threshold_tab[page], count)
    end
end

function AutoBuyMedicine.onSetType(actor, page, typeIdx)
    if not hasbuff(actor, JINFU_BUFF) then
        sendmsg(actor, 9, "自动买药: 请先使用无极金尊符！")
        return
    end
    page = tonumber(page) or 0
    typeIdx = tonumber(typeIdx) or 0
    if page >= 1 and page <= 5 then
        local cfg = auto_buy_cfg[page]
        local typeVar = buy_type_tab[page]
        if cfg and cfg.options and typeVar then
            local maxIdx = #cfg.options - 1
            if typeIdx >= 0 and typeIdx <= maxIdx then
                sethumvar(actor, typeVar, typeIdx)
            end
        end
    end
end

-- ========== 自动用药（buff丹） ==========

local function is_bit_on(val, bitIndex)
    local bitv = math.floor(2 ^ (bitIndex - 1))
    return math.floor(val / bitv) % 2 == 1
end

local function toggle_bit_var(actor, varName, bitIndex)
    local cur = gethumvar(actor, varName) or 0
    local bitv = math.floor(2 ^ (bitIndex - 1))
    if math.floor(cur / bitv) % 2 == 1 then
        cur = cur - bitv
    else
        cur = cur + bitv
    end
    sethumvar(actor, varName, cur)
end

local function is_pill_use_enabled(actor, idx)
    local cfg = auto_pill_cfg[idx]
    if not cfg then
        return false
    end
    local flags = gethumvar(actor, VarCfg.U_AutoUse_PillFlags) or 0
    return is_bit_on(flags, cfg.bit)
end

local function is_pill_buy_enabled(actor)
    local flags = gethumvar(actor, VarCfg.U_AutoUse_PillBuyEn) or 0
    return is_bit_on(flags, 1)
end

local function pill_need_use(actor, cfg)
    if not cfg or not cfg.buffId then
        return false
    end
    return not hasbuff(actor, cfg.buffId)
end

local function use_pill_one(actor, idx)
    if not is_pill_use_enabled(actor, idx) then
        return
    end
    local cfg = auto_pill_cfg[idx]
    if not cfg then
        return
    end
    if not pill_need_use(actor, cfg) then
        return
    end
    local cur = bagitemcount(actor, cfg.itemId) or 0
    if cur < 1 then
        return
    end
    local row = Item_cfg[cfg.itemId]
    local itemName = row and row.Name
    if not itemName or itemName == "" then
        return
    end
    eatitem(actor, itemName, 1)
end

local function buy_pill_one(actor, idx)
    if not is_pill_use_enabled(actor, idx) then
        return
    end
    if not is_pill_buy_enabled(actor) then
        return
    end
    local cfg = auto_pill_cfg[idx]
    if not cfg then
        return
    end
    local threshold = gethumvar(actor, VarCfg.U_AutoUse_PillBuyCount) or 0
    if threshold < 1 then
        return
    end
    local payMode, unitPrice = get_store_price(cfg.storeId)
    if not payMode or not unitPrice then
        tip_once_pill(actor, "自动用药: " .. cfg.label .. " 无法从商城购买")
        return
    end
    local cur = bagitemcount(actor, cfg.itemId) or 0
    if cur >= threshold then
        return
    end
    local need = threshold - cur
    if need < 1 then
        return
    end
    pay_and_give(actor, cfg.itemId, need, payMode, unitPrice, VarCfg.U_AutoUse_PillTipCd, "自动用药")
end

local function tick_auto_pill(actor)
    for i = 1, #auto_pill_cfg do
        use_pill_one(actor, i)
    end
    for i = 1, #auto_pill_cfg do
        buy_pill_one(actor, i)
    end
end

function AutoBuyMedicine.onPillMsg(actor, op, val)
    if not hasbuff(actor, JINFU_BUFF) then
        sendmsg(actor, 9, "自动用药: 请先使用无极金尊符！")
        return
    end
    op = tonumber(op) or 0
    val = tonumber(val) or 0
    if op == 1 then
        if val < 0 or val > MAX_THRESHOLD then
            sendmsg(actor, 9, "自动用药: 请输入0~999的数字（0为关闭）")
            return
        end
        sethumvar(actor, VarCfg.U_AutoUse_PillBuyCount, val)
    elseif op == 2 then
        toggle_bit_var(actor, VarCfg.U_AutoUse_PillBuyEn, 1)
    elseif op == 3 then
        if val >= 1 and val <= #auto_pill_cfg then
            local cfg = auto_pill_cfg[val]
            toggle_bit_var(actor, VarCfg.U_AutoUse_PillFlags, cfg.bit)
        end
    end
end

-- ========== 主入口 ==========

function AutoBuyMedicine.tick(actor)
    if not hasbuff(actor, JINFU_BUFF) then
        return
    end
    tick_buy_consumable(actor)
    tick_auto_pill(actor)
end
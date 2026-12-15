-- 灵兽合成/分解确认弹窗（读 B_Pet_HC + Item 表拼文案）
local B_Pet_HC = require("game_config/cfgcsv/B_Pet_HC")
local Item_cfg = require("game_config/Item")

local PetFusionDialogUtil = {}

local function formatMoney(num)
    num = tonumber(num) or 0
    if num >= 100000000 then
        if num % 100000000 == 0 then
            return (num / 100000000) .. "亿"
        end
        return string.format("%.1f亿", num / 100000000)
    end
    if num >= 10000 then
        if num % 10000 == 0 then
            return (num / 10000) .. "万"
        end
        return string.format("%.1f万", num / 10000)
    end
    return tostring(num)
end

local function findFusionByFragment(fragmentId)
    fragmentId = tonumber(fragmentId) or 0
    for equipId, cfg in pairs(B_Pet_HC) do
        if cfg.Synthesis and tonumber(cfg.Synthesis[1]) == fragmentId then
            return equipId, cfg
        end
    end
    return nil, nil
end

local function getItemName(itemId, fallback)
    itemId = tonumber(itemId) or 0
    if Item_cfg[itemId] and Item_cfg[itemId].Name then
        return Item_cfg[itemId].Name
    end
    return fallback or ("道具" .. itemId)
end

local function parseGiveItem(str)
    if not str then return nil, 0 end
    local id, cnt = string.match(tostring(str), "(%d+)#(%d+)")
    return tonumber(id), tonumber(cnt) or 1
end

-- 背包空格子数（用于限制一次最多合几张）
local function getBagEmptySlotCount()
    local openCount = tonumber(SL:GetValue("BAG_OPEN_SIZE")) or 0
    local bagData = SL:GetValue("BAG_DATA") or {}
    local used = 0
    for _, data in pairs(bagData) do
        if data and data.MakeIndex and data.MakeIndex ~= "" then
            used = used + 1
        end
    end
    local empty = openCount - used
    if empty < 0 then
        empty = 0
    end
    return empty
end

-- 最多能合成几次（碎片、金币、背包格取最小）
local function calcMaxFusionTimes(itemData, cfg)
    local needPer = cfg.Synthesis[2] or 5
    local fragCount = tonumber(itemData.OverLap) or 0
    if fragCount < needPer then
        return 0, needPer
    end
    local maxTimes = math.floor(fragCount / needPer)
    if cfg.Synthesis_Money then
        for i = 1, #cfg.Synthesis_Money do
            local moneyType = cfg.Synthesis_Money[i][1]
            local perCost = cfg.Synthesis_Money[i][2] or 0
            if perCost > 0 then
                local myMoney = tonumber(SL:GetValue("MONEY", moneyType)) or 0
                local byMoney = 0
                if myMoney > perCost then
                    byMoney = math.floor((myMoney - 1) / perCost)
                end
                if byMoney < maxTimes then
                    maxTimes = byMoney
                end
            end
        end
    end
    local emptySlot = getBagEmptySlotCount()
    if emptySlot > 0 and emptySlot < maxTimes then
        maxTimes = emptySlot
    end
    if maxTimes < 1 then
        maxTimes = 0
    end
    return maxTimes, needPer
end

local function closeSplitDialog()
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Close("Common_pc", "PCCommonItemSplitDialog")
    else
        FGUI:Close("Common", "CommonItemSplitDialog")
    end
end

local function openBatchFusionDialog(itemData, equipId, cfg, onConfirm)
    local maxTimes = calcMaxFusionTimes(itemData, cfg)
    if maxTimes < 1 then
        SL:ShowSystemTips("碎片或金币不足，无法合成")
        return
    end
    local moneyPer = 0
    local moneyType = 1
    if cfg.Synthesis_Money and cfg.Synthesis_Money[1] then
        moneyType = cfg.Synthesis_Money[1][1] or 1
        moneyPer = cfg.Synthesis_Money[1][2] or 0
    end
    local uiData = {}
    uiData.title = "灵兽合成"
    uiData.itemData = itemData
    uiData.dialogType = 1
    uiData.minNum = 1
    uiData.maxNum = maxTimes
    uiData.btnNames = { "取消", "确定合成" }
    if moneyPer > 0 then
        uiData.costType = moneyType
        uiData.singlePrice = moneyPer
        uiData.Nowprice = moneyPer
        local moneyCfg = SL:GetValue("ITEM_DATA", moneyType)
        uiData.costName = (moneyCfg and moneyCfg.Name) or "金币"
    end
    uiData.btnClicked = function(isOk, num)
        if isOk == 1 and onConfirm then
            if SL:GetValue("BAG_IS_FULL", true) then
                return
            end
            onConfirm(num)
        end
        closeSplitDialog()
    end
    FGUIFunction:OpenCommonItemSplitDialog(uiData)
end

-- 合成前确认；灵兽碎片弹出数量选择
function PetFusionDialogUtil.TryFusionConfirm(itemData, onConfirm)
    if not itemData then return end
    local fragmentId = tonumber(itemData.Index or itemData.ID) or 0
    if fragmentId == 0 then
        if onConfirm then onConfirm(nil) end
        return
    end
    local equipId, cfg = findFusionByFragment(fragmentId)
    if not equipId then
        if onConfirm then onConfirm(nil) end
        return
    end
    openBatchFusionDialog(itemData, equipId, cfg, onConfirm)
end
-- 灵兽碎片：times 为合成数量；其它道具：times 为 nil，走引擎批量使用弹窗
function PetFusionDialogUtil.DoRequestUseItem(itemData, times)
    if not itemData then
        return
    end
    -- 灵兽碎片合成：times 已有，不要再走叠堆使用弹窗
    if times then
        SL:RequestUseItem(itemData, false, nil, times)
        return
    end
    PetFusionDialogUtil.TryStackUseConfirm(itemData, function(useNum)
        if useNum then
            SL:RequestUseItem(itemData, false, nil, useNum)
        else
            SL:RequestUseItem(itemData, false, nil)
        end
    end)
end

function PetFusionDialogUtil.ShowDecomposeConfirm(itemData, onConfirm)
    if not itemData then return end
    local scrollId = itemData.ID or itemData.itemID
    local cfg = B_Pet_HC[scrollId]
    if not cfg or not cfg.Decomposition then
        local dialogData = {}
        dialogData.title = "灵兽分解确认"
        dialogData.btnDesc = { "取消", "确定分解" }
        dialogData.str = "确定要分解该灵兽召唤符吗？此操作不可撤销。"
        dialogData.callback = function(tag)
            if tag == 2 and onConfirm then onConfirm() end
        end
        SL:OpenCommonDialog(dialogData)
        return
    end
    local scrollName = itemData.Name or cfg.name or getItemName(scrollId)
    local giveId, giveCnt = parseGiveItem(cfg.Decomposition)
    local giveName = getItemName(giveId)
    local dialogData = {}
    dialogData.title = "灵兽分解确认"
    dialogData.btnDesc = { "取消", "确定分解" }
    dialogData.str = string.format(
        "确定要分解「%s」吗？\n\n" ..
        "· 当前召唤符及其已随机属性将永久消失\n" ..
        "· 分解后可获得：%s ×%d\n" ..
        "· 若已佩戴请先卸下；灵兽出战中请先收回\n" ..
        "· 端游也可在背包内对召唤符 Ctrl+右键 分解\n\n" ..
        "此操作不可撤销，请谨慎操作。",
        scrollName, giveName, giveCnt
    )
    dialogData.callback = function(tag)
        if tag == 2 and onConfirm then onConfirm() end
    end
    SL:OpenCommonDialog(dialogData)
end
-- 叠堆消耗品：Lua数量框 + 官方RequestUseItem传数量（不用引擎弹窗）
function PetFusionDialogUtil.TryStackUseConfirm(itemData, onDone)
    if not itemData then
        return
    end
    local itemCfg = Item_cfg[itemData.Index or itemData.ID]
    if not itemCfg or tonumber(itemCfg.IsForbitNumUseDlg) ~= 0 then
        if onDone then onDone(nil) end
        return
    end
    if tonumber(itemCfg.StdMode) ~= 2 then
        if onDone then onDone(nil) end
        return
    end
    local maxNum = tonumber(itemData.OverLap) or 1
    if maxNum < 2 then
        if onDone then onDone(1) end
        return
    end
    local uiData = {}
    uiData.title = "请输入使用道具的数量"
    uiData.itemData = itemData
    uiData.dialogType = 1
    uiData.minNum = 1
    uiData.maxNum = maxNum
    uiData.btnNames = { "取消", "确定" }
    uiData.btnClicked = function(isOk, num)
        if isOk == 1 and num and num > 0 then
            if onDone then onDone(num) end
        end
        if SL:GetValue("IS_PC_OPER_MODE") then
            FGUI:Close("Common_pc", "PCCommonItemSplitDialog")
        else
            FGUI:Close("Common", "CommonItemSplitDialog")
        end
    end
    FGUIFunction:OpenCommonItemSplitDialog(uiData)
end
return PetFusionDialogUtil
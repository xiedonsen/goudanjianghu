JewelryCraft = {}

-- 与客户端 JewelryCraftPanelController.lua 内 JEWELRY_HC_CFG 保持一致
local EquipQHTab = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")
local CRAFT_FRAG_NEED = 200
local Types = {
    [1] = {
        name = "项链",
        frag = 5017,
        craftResult = 330007,
        upgrades = {
            { base = 330007, result = 330010, fragNeed = 200 },
            { base = 330010, result = 330013, fragNeed = 350 },
            { base = 330013, result = 330014, fragNeed = 500 },
        },
    },
    [2] = {
        name = "耳环",
        frag = 5016,
        craftResult = 71006,
        upgrades = {
            { base = 71006, result = 71008, fragNeed = 200 },
            { base = 71008, result = 71009, fragNeed = 350 },
            { base = 71009, result = 71010, fragNeed = 500 },
        },
    },
    [3] = {
        name = "戒指",
        frag = 5018,
        craftResult = 41007,
        upgrades = {
            { base = 41007, result = 41011, fragNeed = 200 },
            { base = 41011, result = 41015, fragNeed = 350 },
            { base = 41015, result = 41017, fragNeed = 500 },
        },
    },
}

local function getCraftCfg(fragId)
    for _, v in pairs(Types) do
        if v.frag == fragId then
            return v
        end
    end
    return nil
end

local function getUpgradeEntry(itemId)
    itemId = tonumber(itemId)
    if not itemId then
        return nil, nil
    end
    for _, typeCfg in pairs(Types) do
        if typeCfg.upgrades then
            for _, up in ipairs(typeCfg.upgrades) do
                if up.base == itemId then
                    return typeCfg, up
                end
            end
        end
    end
    return nil, nil
end

local function findNewBagItem(actor, beforeBag, itemId)
    for _, makeIndex in ipairs(getbagitems(actor) or {}) do
        if not beforeBag[tostring(makeIndex)] then
            local obj = itemobjbymakeindex(actor, makeIndex)
            if obj and tonumber(getiteminfo(obj, "INDEX")) == tonumber(itemId) then
                return obj
            end
        end
    end
    return nil
end

local function getQhPosIndex(stdmode)
    for i = 1, #EquipQHTab do
        if stdmode == EquipQHTab[i].stdmode then
            return i
        end
    end
    return 0
end

-- 按强化等级刷新自定义属性（与 EquipInherit.applyQh 背包逻辑一致）
local function applyQhStats(actor, obj, qhlv, showLevel)
    local stdmode = tonumber(getiteminfo(obj, "STDMODE") or -1)
    local posindex = getQhPosIndex(stdmode)
    if posindex <= 0 then
        return
    end
    qhlv = tonumber(qhlv) or 0
    showLevel = tonumber(showLevel) or qhlv
    if showLevel <= 0 then
        showLevel = qhlv
    end
    if qhlv <= 0 then
        changeitemaddvalue(actor, obj, 0, "=", 0)
        changeitemaddvalue(actor, obj, 4, "=", 0)
        clearcustomitemabil(actor, obj, 0)
        return
    end
    local attrTitle = "[color=#FF0000]强化" .. qhlv .. "级[/color]"
    changeitemaddvalue(actor, obj, 0, "=", qhlv)
    changeitemaddvalue(actor, obj, 4, "=", showLevel)
    clearcustomitemabil(actor, obj, 0)
    local attrIndex = showLevel
    if attrIndex > #EquipQHTab[posindex].attridList then
        attrIndex = #EquipQHTab[posindex].attridList
    end
    changecustomitemtext(actor, obj, 0, attrTitle)
    if type(EquipQHTab[posindex].attridList[attrIndex]) == "number" then
        changecustomitemabil(actor, obj, 0, 1, EquipQHTab[posindex].attridList[attrIndex], EquipQHTab[posindex].attrList[attrIndex])
    else
        for i = 1, #EquipQHTab[posindex].attridList[attrIndex] do
            changecustomitemabil(actor, obj, 0, i, EquipQHTab[posindex].attridList[attrIndex][i], EquipQHTab[posindex].attrList[attrIndex][i])
        end
    end
end

local function snapshotExtras(actor, obj)
    local snap = {
        qhlv = tonumber(getiteminfo(obj, "INTVALUE0") or 0),
        fylv = tonumber(getiteminfo(obj, "INTVALUE1") or 0),
        hclv = tonumber(getiteminfo(obj, "INTVALUE2") or 0),
        showlv = tonumber(getiteminfo(obj, "INTVALUE4") or 0),
        inlays = {},
    }
    for i = 1, snap.hclv do
        local stoneId = getinlayinfo(actor, obj, i - 1, 1)
        if stoneId and stoneId > 0 then
            snap.inlays[i] = stoneId
        end
    end
    return snap
end

local function applyExtras(actor, obj, snap)
    if not obj or not snap then
        return
    end
    changeitemaddvalue(actor, obj, 1, "=", snap.fylv or 0)
    changeitemaddvalue(actor, obj, 2, "=", snap.hclv or 0)
    if snap.hclv and snap.hclv > 0 and snap.inlays then
        for i = 1, snap.hclv do
            local stoneId = snap.inlays[i]
            if stoneId and stoneId > 0 then
                setinlay(actor, obj, i - 1, "+", stoneId, 1, true)
            end
        end
    end
    local showLevel = snap.showlv
    if not showLevel or showLevel <= 0 then
        showLevel = snap.qhlv or 0
    end
    applyQhStats(actor, obj, snap.qhlv or 0, showLevel)
    updateitemtoclient(actor, obj)
end

function JewelryCraft.doCraft(actor, data)
    local fragId = tonumber(data.fragId) or 0
    local need = CRAFT_FRAG_NEED
    local cfg = getCraftCfg(fragId)
    if not cfg then
        sendmsg(actor, 9, "无效的首饰类型")
        return
    end
    if bagitemcount(actor, fragId) < need then
        sendmsg(actor, 9, "碎片数量不足，需要" .. need .. "个")
        return
    end
    takeitem(actor, fragId .. "#" .. need)
    giveitem(actor, cfg.craftResult .. "#1")
    sendmsg(actor, 9, "首饰合成成功")
    Message.sendmsgEx(actor, "JewelryCraftPanel", "UpdateView", {})
end

function JewelryCraft.doUpgrade(actor, data)
    local makeIndex = tostring(data.makeIndex or "0")
    if makeIndex == "0" then
        sendmsg(actor, 9, "请选择要升级的首饰")
        return
    end
    local obj = itemobjbymakeindex(actor, makeIndex)
    if not obj then
        sendmsg(actor, 9, "装备不存在")
        return
    end
    local itemId = tonumber(getiteminfo(obj, "INDEX") or 0)
    local typeCfg, upEntry = getUpgradeEntry(itemId)
    if not typeCfg or not upEntry then
        sendmsg(actor, 9, "该首饰无法升级")
        return
    end
    local need = upEntry.fragNeed
    if bagitemcount(actor, typeCfg.frag) < need then
        sendmsg(actor, 9, "碎片数量不足，需要" .. need .. "个")
        return
    end
    local snap = snapshotExtras(actor, obj)
    snap.qhlv = 0
    snap.showlv = 0
    if not delitembymakeindex(actor, makeIndex, 1) then
        sendmsg(actor, 9, "扣除首饰失败")
        return
    end
    takeitem(actor, typeCfg.frag .. "#" .. need)
    local beforeBag = {}
    for _, mi in ipairs(getbagitems(actor) or {}) do
        beforeBag[tostring(mi)] = true
    end
    giveitem(actor, upEntry.result .. "#1")
    local newObj = findNewBagItem(actor, beforeBag, upEntry.result)
    if newObj then
        applyExtras(actor, newObj, snap)
    end
    sendmsg(actor, 9, "首饰升级成功")
    Message.sendmsgEx(actor, "JewelryCraftPanel", "UpdateView", {})
end

Message.RegisterNetMsg(ssrNetMsgCfg.JewelryCraft, JewelryCraft)
return JewelryCraft
EquipInherit = {}

local EquipQHTab = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")
local EquipFYTab = require("Envir/QuestDiary/game_config/cfgcsv/EquipFYTab.lua")

-- 允许传承的装备类型（目前仅武器），以后再扩展 StdMode
EquipInherit.ALLOW_STD = {
    [5] = true,
}

EquipInherit.YB_COST = {
    { maxLv = 40,  cost = 100 },
    { maxLv = 60,  cost = 200 },
    { maxLv = 80,  cost = 500 },
    { maxLv = 100, cost = 1000 },
}

local function getEquipNeedLv(itemId)
    local need = ItemEquip_cfg[itemId] and ItemEquip_cfg[itemId].Need or ""
    local t = Strsplit(need, "#")
    return tonumber(t[3]) or 0
end

function EquipInherit.getCostByEquipLv(equipLv)
    for _, row in ipairs(EquipInherit.YB_COST) do
        if equipLv <= row.maxLv then
            return row.cost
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

local function getFyPosIndex(stdmode)
    for i = 1, #EquipFYTab do
        if stdmode == EquipFYTab[i].stdmode then
            return i
        end
    end
    return 0
end

local function hasInheritData(equipObj)
    local qhlv = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0)
    local fylv = tonumber(getiteminfo(equipObj, "INTVALUE1") or 0)
    local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)
    return qhlv > 0 or fylv > 0 or hclv > 0
end

local function clearHc(actor, equipObj)
    local hclv = tonumber(getiteminfo(equipObj, "INTVALUE2") or 0)
    for i = hclv, 1, -1 do
        setinlay(actor, equipObj, i - 1, "-", 0)
    end
    changeitemaddvalue(actor, equipObj, 2, "=", 0)
end

local function clearQh(actor, equipObj, stdmode, isbag)
    changeitemaddvalue(actor, equipObj, 0, "=", 0)
    changeitemaddvalue(actor, equipObj, 4, "=", 0)
    clearcustomitemabil(actor, equipObj, 0)
    if isbag ~= 1 and stdmode == 5 then
        EquipDuanZao.showWeaponEffect(actor, equipObj)
    end
end

local function clearFy(actor, equipObj)
    changeitemaddvalue(actor, equipObj, 1, "=", 0)
    clearcustomitemabil(actor, equipObj, 1)
end

local function applyQh(actor, equipObj, qhlv, stdmode, isbag)
    local posindex = getQhPosIndex(stdmode)
    if posindex <= 0 or qhlv <= 0 then
        return
    end
    local attrqhlv = 0
    if isbag ~= 1 and stdmode == 5 then
        attrqhlv = abil(actor, 157) or 0
    elseif isbag ~= 1 then
        attrqhlv = abil(actor, 158) or 0
    end
    local showLevel = qhlv
    local attrTitle = "[color=#FF0000]强化" .. qhlv .. "级[/color]"
    if isbag ~= 1 then
        showLevel = qhlv + attrqhlv
        if attrqhlv > 0 then
            attrTitle = "[color=#FF0000]强化" .. qhlv .. "级(+" .. attrqhlv .. ")[/color]"
        end
    end
    changeitemaddvalue(actor, equipObj, 0, "=", qhlv)
    changeitemaddvalue(actor, equipObj, 4, "=", showLevel)
    clearcustomitemabil(actor, equipObj, 0)
    local attrIndex = showLevel > #EquipQHTab[posindex].attridList and #EquipQHTab[posindex].attridList or showLevel
    changecustomitemtext(actor, equipObj, 0, attrTitle)
    if type(EquipQHTab[posindex].attridList[attrIndex]) == "number" then
        changecustomitemabil(actor, equipObj, 0, 1, EquipQHTab[posindex].attridList[attrIndex], EquipQHTab[posindex].attrList[attrIndex])
    else
        for i = 1, #EquipQHTab[posindex].attridList[attrIndex] do
            changecustomitemabil(actor, equipObj, 0, i, EquipQHTab[posindex].attridList[attrIndex][i], EquipQHTab[posindex].attrList[attrIndex][i])
        end
    end
    if isbag ~= 1 and stdmode == 5 then
        EquipDuanZao.showWeaponEffect(actor, equipObj)
    end
end

local function applyHc(actor, equipObj, hclv, srcObj)
    clearHc(actor, equipObj)
    if hclv <= 0 then
        return
    end
    for i = 1, hclv do
        local stoneId = getinlayinfo(actor, srcObj, i - 1, 1)
        if stoneId and stoneId > 0 then
            setinlay(actor, equipObj, i - 1, "+", stoneId, 1, true)
        end
    end
    changeitemaddvalue(actor, equipObj, 2, "=", hclv)
end

local function applyFy(actor, equipObj, fylv, stdmode, isbag, srcObj)
    if fylv <= 0 then
        clearFy(actor, equipObj)
        return
    end
    local fyposindex = getFyPosIndex(stdmode)
    if fyposindex <= 0 then
        return
    end
    local fyaxid = tonumber(custitemattinfo(actor, srcObj .. "_1_1_ID")) or 0
    if fyaxid <= 0 then
        changeitemaddvalue(actor, equipObj, 1, "=", fylv)
        return
    end
    local attridindex = 0
    for j = 1, #EquipFYTab[fyposindex].attrid_arr do
        if fyaxid == EquipFYTab[fyposindex].attrid_arr[j] then
            attridindex = j
            break
        end
    end
    if attridindex <= 0 then
        return
    end
    local showLevel = tonumber(getiteminfo(equipObj, "INTVALUE4") or 0)
    if showLevel <= 0 then
        showLevel = tonumber(getiteminfo(equipObj, "INTVALUE0") or 0)
    end
    local limitLv = EquipFYTab[fyposindex].extraLv or 5
    local eqfylv = (showLevel - limitLv) > 0 and (showLevel - limitLv) or 0
    local attrName = EquipFYTab[fyposindex].attrname[attridindex]
    changeitemaddvalue(actor, equipObj, 1, "=", fylv)
    EquipDuanZao.fuyuAttr(actor, equipObj, fyposindex, attridindex, attrName, fylv, eqfylv)
end

local function clearAllInherit(actor, equipObj, stdmode, isbag)
    clearHc(actor, equipObj)
    clearFy(actor, equipObj)
    clearQh(actor, equipObj, stdmode, isbag)
end

function EquipInherit.doInherit(actor, data)
    local srcMake = tostring(data.srcMakeIndex or "0")
    local dstMake = tostring(data.dstMakeIndex or "0")
    local srcIsBag = tonumber(data.srcIsBag) or 1
    local dstIsBag = tonumber(data.dstIsBag) or 1

    if srcMake == "0" or dstMake == "0" then
        sendmsg(actor, 9, "请选择源武器和目标武器")
        return
    end
    if srcMake == dstMake then
        sendmsg(actor, 9, "源武器与目标武器不能是同一件")
        return
    end

    linkitembymakeindex(actor, srcMake)
    linkitembymakeindex(actor, dstMake)
    local srcObj = itemobjbymakeindex(actor, srcMake)
    local dstObj = itemobjbymakeindex(actor, dstMake)
    if not srcObj or srcObj == 0 or not dstObj or dstObj == 0 then
        sendmsg(actor, 9, "装备不存在")
        return
    end

    local srcStd = tonumber(getiteminfo(srcObj, "STDMODE") or -1)
    local dstStd = tonumber(getiteminfo(dstObj, "STDMODE") or -1)
    if not EquipInherit.ALLOW_STD[srcStd] or not EquipInherit.ALLOW_STD[dstStd] then
        sendmsg(actor, 9, "当前不支持武器继承")
        return
    end

    local srcId = tonumber(getiteminfo(srcObj, "INDEX") or 0)
    local dstId = tonumber(getiteminfo(dstObj, "INDEX") or 0)
    local srcLv = getEquipNeedLv(srcId)
    local dstLv = getEquipNeedLv(dstId)
    if srcLv <= 0 or dstLv <= 0 then
        sendmsg(actor, 9, "装备等级数据异常")
        return
    end
    if srcLv ~= dstLv then
        sendmsg(actor, 9, "只能继承同等级武器")
        return
    end
    if not hasInheritData(srcObj) then
        sendmsg(actor, 9, "源武器没有可继承的强化、合成或赋予属性")
        return
    end
    local srcQh = tonumber(getiteminfo(srcObj, "INTVALUE0") or 0)
    local dstQh = tonumber(getiteminfo(dstObj, "INTVALUE0") or 0)
    if dstQh > srcQh then
        sendmsg(actor, 9, "目标武器强化高于源武器，请检查是否放反")
        return
    end

    local cost = EquipInherit.getCostByEquipLv(srcLv)
    if not cost then
        sendmsg(actor, 9, "该等级武器暂不支持继承")
        return
    end
    if getallyb(actor) < cost then
        sendmsg(actor, 9, "元宝不足，需要" .. cost .. "元宝")
        return
    end
    delbindyb(actor, cost)

    local qhlv = tonumber(getiteminfo(srcObj, "INTVALUE0") or 0)
    local fylv = tonumber(getiteminfo(srcObj, "INTVALUE1") or 0)
    local hclv = tonumber(getiteminfo(srcObj, "INTVALUE2") or 0)

    clearAllInherit(actor, dstObj, dstStd, dstIsBag)
    applyHc(actor, dstObj, hclv, srcObj)
    applyQh(actor, dstObj, qhlv, dstStd, dstIsBag)
    applyFy(actor, dstObj, fylv, dstStd, dstIsBag, srcObj)
    
    -- 属性已写到目标后，再收回源武器（不要先删源，也不要再清源）
    if srcIsBag == 1 then
        delitembymakeindex(actor, srcMake, 1)
    else
        delbodybymakeindex(actor, srcMake, 1)
    end
    
    updateitemtoclient(actor, dstObj)
    sendmsg(actor, 9, "装备继承成功，源武器已收回，消耗" .. cost .. "元宝")
    Message.sendmsgEx(actor, "EquipInheritPanel", "UpdateView")
end

Message.RegisterNetMsg(ssrNetMsgCfg.EquipInherit, EquipInherit)
return EquipInherit
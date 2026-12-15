local TreasureStoreItem = {}
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local BIND_MONEY_MAP = { [1] = 4, [2] = 5 }   -- 银两→绑定银两，元宝→绑定元宝
local NORMAL_MONEY_MAP = { [4] = 1, [5] = 2 } -- 绑定→普通（Costtype 第一段可能是绑定币，如 "5#2"）

-- 读取货币数量（与 TreasurePanel:GetMoneyCount 口径一致：银两/门派贡献先读 MONEY）
local function getMoneyCount(moneyId)
    moneyId = tonumber(moneyId) or 0
    if moneyId == 1 or moneyId == 20 then
        local n = SL:GetValue("MONEY", moneyId)
        if n == nil then
            n = SL:GetValue("ITEM_COUNT", moneyId)
        end
        return tonumber(n) or 0
    end
    return tonumber(SL:GetValue("ITEM_COUNT", moneyId)) or 0
end

local limitBuyKind = {
    [1] = GET_STRING(30000001),     --每日限购
    [2] = GET_STRING(30000012),     --每周限购
    [3] = GET_STRING(30000011),     --永久限购
    [4] = GET_STRING(30000079),     --每月限购
}

function TreasureStoreItem:RefreshItemIcon(item,data,useBindCoin)
    local text_name = FGUI:GetChild(item,"text_name")
    local commonItem = FGUI:GetChild(item,"commonItem")
    local text_xiangou = FGUI:GetChild(item,"text_xiangou")
    local isXianGouController = FGUI:getController(item,"isXianGou")
    local com_cost = FGUI:GetChild(item,"com_money")
    local text_count = FGUI:GetChild(com_cost,"text_count")
    local loader_costIcon = FGUI:GetChild(com_cost,"loader_costIcon")

    isXianGouController.selectedIndex = data.Limitbuy and 0 or 1
    local leftCount = 100000
    if data.Limitbuy then
        local arr = string.split(data.Limitbuy,"#")
        local count = tonumber(arr[2])
        leftCount = count
        if data.BuyCount then
            leftCount = count - data.BuyCount
        end
   
        if leftCount <= 0 then
            FGUI:GTextField_setColor(text_xiangou,"#FF0000")
            FGUI:GTextField_setText(text_xiangou,string.format(limitBuyKind[tonumber(arr[1])],0))
        else
            FGUI:GTextField_setColor(text_xiangou,"#FFF7D1")
            FGUI:GTextField_setText(text_xiangou,string.format(limitBuyKind[tonumber(arr[1])],leftCount))
        end
    end

    -- 货币类型（勾选绑定且商品 Costtype 包含绑定币时换成绑定货币，并显示锁）
    -- 注意：Costtype 第一段可能是绑定币（如 "5#2"），先归一到普通币再判断
    local costArr = string.split(data.Costtype,"#")
    local normalId = NORMAL_MONEY_MAP[tonumber(costArr[1])] or tonumber(costArr[1])
    local showId = normalId
    local isBind = false
    if useBindCoin then
        local bindId = BIND_MONEY_MAP[normalId]
        if bindId then
            for _, v in ipairs(costArr) do
                if tonumber(v) == bindId then
                    showId = bindId
                    isBind = true
                    break
                end
            end
        end
    end

    -- 金额不足时价格标红（按当前支付货币余额判断：勾选绑定后看绑定币余额）
    local myMoney = getMoneyCount(showId)
    if myMoney < (tonumber(data.Nowprice) or 0) then
        FGUI:GTextField_setColor(text_count,"#FF0000")
    else
        FGUI:GTextField_setColor(text_count,"#FFF7D1")
    end

    FGUIFunction:ScrollText_setString(text_name,data.Desc,nil,1)

    FGUI:GTextField_setText(text_count,SL:GetThousandSepString(data.Nowprice))

    local path = ItemUtil:GetIconResPathByItemID(SL:GetValue("ITEM_DATA", showId).ID)
    FGUI:GLoader_setUrl(loader_costIcon, path)
    local lock_costIcon = FGUI:GetChild(com_cost, "Image_lock")
    if lock_costIcon then
        FGUI:setVisible(lock_costIcon, isBind)
    end

    -- 商品ICON
    ItemUtil:RefreshItemUIByData(commonItem,SL:GetValue("ITEM_DATA", data.Itemid))
    ItemUtil:SetItemSubScriptByItemID(commonItem,data.Itemid)
    data.OverLap = data.Quantity
    data.isShowCount = data.Quantity > 1
    ItemUtil:SetItemCountByItemData(commonItem,data)
    ItemUtil:UpdateIsShowLockByItemID(commonItem,data)
end

return TreasureStoreItem
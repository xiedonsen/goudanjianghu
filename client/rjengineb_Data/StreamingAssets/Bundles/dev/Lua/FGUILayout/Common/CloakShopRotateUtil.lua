local CloakShopRotateUtil = {}

-- decor shop BtLeafType (Store.lua)
CloakShopRotateUtil.PAGE_MALE = 3
CloakShopRotateUtil.PAGE_FEMALE = 65
CloakShopRotateUtil.PER_WEEK = 8
CloakShopRotateUtil.WEEK_SEC = 7 * 24 * 3600
-- week anchor: Monday 00:00 (change if needed)
CloakShopRotateUtil.ANCHOR_TIME = os.time({ year = 2026, month = 1, day = 5, hour = 0, min = 0, sec = 0 })

function CloakShopRotateUtil.getWeekIndex()
    local now = os.time()
    local anchor = CloakShopRotateUtil.ANCHOR_TIME
    if now < anchor then
        return 0
    end
    return math.floor((now - anchor) / CloakShopRotateUtil.WEEK_SEC)
end

-- sortedList: already sorted by Index; leafType: current page BtLeafType
function CloakShopRotateUtil.filterDecorShop(sortedList, leafType)
    leafType = tonumber(leafType) or 0
    if leafType ~= CloakShopRotateUtil.PAGE_MALE
        and leafType ~= CloakShopRotateUtil.PAGE_FEMALE then
        return sortedList
    end
    local n = #sortedList
    if n <= CloakShopRotateUtil.PER_WEEK then
        return sortedList
    end
    local batchCount = math.ceil(n / CloakShopRotateUtil.PER_WEEK)
    local batch = CloakShopRotateUtil.getWeekIndex() % batchCount
    local startIdx = batch * CloakShopRotateUtil.PER_WEEK + 1
    local endIdx = math.min(startIdx + CloakShopRotateUtil.PER_WEEK - 1, n)
    local out = {}
    for i = startIdx, endIdx do
        out[#out + 1] = sortedList[i]
    end
    return out
end
function CloakShopRotateUtil.isDecorPage(leafType)
    leafType = tonumber(leafType) or 0
    return leafType == CloakShopRotateUtil.PAGE_MALE
        or leafType == CloakShopRotateUtil.PAGE_FEMALE
end

function CloakShopRotateUtil.showRotateTipIfDecor(leafType)
    if not CloakShopRotateUtil.isDecorPage(leafType) then
        return
    end
    SL:ShowSystemTips("装饰店时装每周轮换，当前展示8款，每周一0点更换下一批")
end

return CloakShopRotateUtil
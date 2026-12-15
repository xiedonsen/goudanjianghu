-- 细粒度回收：防具/武器/首饰/合成石
local RecycleItemCfg = {}
-- 回收明细只管理到100级；101+不进列表、不进T22细项
RecycleItemCfg.MAX_MANAGED_NEED_LEVEL = 100
RecycleItemCfg.STD_WEAPON = 5
RecycleItemCfg.STD_CLOTH = 3

RecycleItemCfg.ARMOR_STD_MODES = {
    [3] = true, [8] = true, [9] = true, [51] = true,
}
RecycleItemCfg.ARMOR_TYPE_GROUPS = {
    { stdMode = 8, name = "护手" },
    { stdMode = 9, name = "鞋子" },
    { stdMode = 51, name = "内甲" },
}

RecycleItemCfg.JEWELRY_STD_MODES = {
    [15] = true, [19] = true, [22] = true,
}
RecycleItemCfg.JEWELRY_TYPE_GROUPS = {
    { stdMode = 19, name = "耳环" },
    { stdMode = 22, name = "戒指" },
    { stdMode = 15, name = "项链" },
}

-- 默认全勾(1=回收)；以下表里的默认不勾(0=保留)
RecycleItemCfg.DEFAULT_KEEP_0_IDS = {
    -- 合成石 / 特殊石
    ["2701"] = true,    -- 热血石(成功率)1
    ["2801"] = true,    -- 热血石(金钱)5
    ["2802"] = true,    -- 热血石(金钱)8
    ["2803"] = true,    -- 热血石(金钱)10
    ["2901"] = true,    -- 热血石(全气功)1
    ["3220"] = true,    -- 金刚石(武功)24
    ["3221"] = true,    -- 金刚石(武功)25
    ["3402"] = true,    -- 金刚石(全气功)2
    ["3507"] = true,    -- 寒玉石(防御)7
    ["3508"] = true,    -- 寒玉石(防御)8
    ["4208"] = true,    -- 混元金刚石(武功)29
    ["4209"] = true,    -- 混元金刚石(武功)30
    ["4504"] = true,    -- 冰魄寒玉石(防御)9
    ["4505"] = true,    -- 冰魄寒玉石(防御)10
    ["4620"] = true,    -- 冰魄寒玉石(武防)78
    ["4621"] = true,    -- 冰魄寒玉石(武防)80
    -- 首饰
    ["41007"] = true,   -- 权智指环
    ["41011"] = true,   -- 元始指环
    ["41015"] = true,   -- 潜能之戒
    ["41017"] = true,   -- 神力之环
    ["71006"] = true,   -- 玄天耳环
    ["71008"] = true,   -- 磐龙耳环
    ["71009"] = true,   -- 青玉珠环
    ["71010"] = true,   -- 金魄珠环
    ["330007"] = true,  -- 金罡护符
    ["330010"] = true,  -- 天神护符
    ["330013"] = true,  -- 至尊灵珠
    ["330014"] = true,  -- 暗之链
    -- 武器（刀）
    ["51012"] = true,   -- 深渊刀
    ["51015"] = true,   -- 渤海刀
    ["51018"] = true,   -- 紫金盘龙刀
    ["51021"] = true,   -- 屠龙
    ["52004"] = true,   -- 城碧刀
    ["52007"] = true,   -- 血吟刀
    ["52010"] = true,   -- 金刚破天斩
    ["52013"] = true,   -- 戮神
    -- 武器（枪）
    ["53012"] = true,   -- 益宣枪
    ["53015"] = true,   -- 磐龙破魔枪
    ["53018"] = true,   -- 天人神枪
    ["53021"] = true,   -- 一丈威
    ["54004"] = true,   -- 玄冥枪
    ["54007"] = true,   -- 灭世断魂枪
    ["54010"] = true,   -- 天魔神枪
    ["54013"] = true,   -- 五毒透龙枪
    -- 武器（剑）
    ["55012"] = true,   -- 青魄剑
    ["55015"] = true,   -- 天地剑
    ["55018"] = true,   -- 霸王之剑
    ["55021"] = true,   -- 轩辕
    ["56004"] = true,   -- 血河剑
    ["56007"] = true,   -- 逐日追风剑
    ["56010"] = true,   -- 惟尊剑
    ["56013"] = true,   -- 诛仙
    -- 武器（弓）
    ["57012"] = true,   -- 神臂弓
    ["57015"] = true,   -- 九天神弓
    ["57018"] = true,   -- 羿王神弓
    ["57021"] = true,   -- 腾龙神弓
    ["58004"] = true,   -- 魔音弓
    ["58007"] = true,   -- 冥魂魔弓
    ["58010"] = true,   -- 诛神魔弓
    ["58013"] = true,   -- 冥王魔弓
    -- 武器（医/杖）
    ["51112"] = true,   -- 龙骨杖
    ["51115"] = true,   -- 圣天神杖
    ["51118"] = true,   -- 太乙神杖
    ["51121"] = true,   -- 降魔神杖
    ["51204"] = true,   -- 赤魔杖
    ["51207"] = true,   -- 蚀天魔杖
    ["51210"] = true,   -- 无极魔杖
    ["51213"] = true,   -- 无天魔杖
    -- 金刚石（补全顶级/次顶级）
    ["3010"] = true,    -- 金刚石(攻击)14
    ["3011"] = true,    -- 金刚石(攻击)15
    ["3110"] = true,    -- 金刚石(追伤)19
    ["3111"] = true,    -- 金刚石(追伤)20
    
        
    -- 寒玉石（补全顶级/次顶级）
    ["3609"] = true,    -- 寒玉石(武防)38
    ["3610"] = true,    -- 寒玉石(武防)40
    ["3730"] = true,    -- 寒玉石(生命)49
    ["3731"] = true,    -- 寒玉石(生命)50
    ["3506"] = true,    -- 寒玉石(防御)6
    
        
    -- 混元金刚石（补全顶级/次顶级）
    ["4008"] = true,    -- 混元金刚石(攻击)19
    ["4009"] = true,    -- 混元金刚石(攻击)20
    ["4110"] = true,    -- 混元金刚石(追伤)29
    ["4111"] = true,    -- 混元金刚石(追伤)30
    ["4305"] = true,    -- 混元金刚石(命中)14
    ["4306"] = true,    -- 混元金刚石(命中)15
    ["4402"] = true,    -- 混元金刚石(全气功)2
    -- 灵兽部分默认不勾选
    ["390001"] = true, --  龙猫
    ["390002"] = true, -- 雪翼雕
    ["390003"] = true, -- 追风豹
    ["390004"] = true, -- 霸天虎
    -- 属性石部分默认不勾选
    ["2013"] = true, -- 属性石（外）
    ["2014"] = true, -- 属性石（内）
    ["2015"] = true, -- 属性石（火）
    ["2016"] = true, -- 属性石（水）
    ["2017"] = true, -- 属性石（风）
    ["2018"] = true, -- 属性石（毒）
    
}
RecycleItemCfg.PET_GROUP_ID = 31
RecycleItemCfg.DEFAULT_KEEP_0_RULES = {
    { stoneGroupId = 31 },
}

local _allItems = nil
local _idMap = nil
local _stoneGroups = nil

local function getItemEquipTable()
    if ItemEquip then return ItemEquip end
    if ItemEquip_cfg then return ItemEquip_cfg end
    local ok, cfg = pcall(require, "Envir/QuestDiary/game_config/ItemEquip")
    if ok and cfg then return cfg end
    ok, cfg = pcall(function() return requireGameConfig("ItemEquip") end)
    if ok and cfg then return cfg end
    return {}
end

local function getItemTable()
    if item then return item end
    if Item_cfg then return Item_cfg end
    local ok, cfg = pcall(require, "Envir/QuestDiary/game_config/Item.lua")
    if ok and cfg then return cfg end
    ok, cfg = pcall(function() return requireGameConfig("Item") end)
    if ok and cfg then return cfg end
    return {}
end
local _rawItemTable = nil
local function getRawItemTable()
    if _rawItemTable then
        return _rawItemTable
    end
    local ok, cfg = pcall(function()
        return requireGameConfig("Item")
    end)
    if ok and cfg then
        _rawItemTable = cfg
        return cfg
    end
    return getItemTable()
end
local function getRecycleTable()
    if Recycle then
        return Recycle
    end
    local ok, cfg = pcall(require, "Envir/QuestDiary/game_config/Recycle.lua")
    if ok and cfg then
        return cfg
    end
    ok, cfg = pcall(function()
        return requireGameConfig("Recycle")
    end)
    if ok and cfg then
        return cfg
    end
    return {}
end

local function isArmorStdMode(stdMode)
    return RecycleItemCfg.ARMOR_STD_MODES[stdMode] == true
end

local function isJewelryStdMode(stdMode)
    return RecycleItemCfg.JEWELRY_STD_MODES[stdMode] == true
end

local function isManagedStdMode(stdMode)
    return isArmorStdMode(stdMode)
        or stdMode == RecycleItemCfg.STD_WEAPON
        or isJewelryStdMode(stdMode)
end

function RecycleItemCfg.GetStoneGroups()
    if _stoneGroups then return _stoneGroups end
    _stoneGroups = {}
    local Recycle = getRecycleTable()
    for _, obj in pairs(Recycle) do
        if obj.Type == 2 and obj.ConditionType == 6 then
            local n = obj.Name or ""
            if n ~= "低级药品" and n ~= "高级药品" then
                table.insert(_stoneGroups, {
                    id = obj.ID,
                    name = n,
                    itemIds = obj.Condition or {},
                })
            end
        end
    end
    table.sort(_stoneGroups, function(a, b) return a.id < b.id end)
    return _stoneGroups
end

function RecycleItemCfg.GetDefaultKeepForItem(row)
    if not row then return 1 end
    if RecycleItemCfg.DEFAULT_KEEP_0_IDS[tostring(row.ItemID)] then
        return 0
    end
    for _, rule in ipairs(RecycleItemCfg.DEFAULT_KEEP_0_RULES or {}) do
        local ok = true
        if rule.tab and row.Tab ~= rule.tab then ok = false end
        if ok and rule.stdMode and row.StdMode ~= rule.stdMode then ok = false end
        if ok and rule.stoneGroupId and tonumber(row.StoneGroupId) ~= tonumber(rule.stoneGroupId) then ok = false end
        if ok and rule.minLv and (row.NeedLevel or 0) < rule.minLv then ok = false end
        if ok and rule.maxLv and (row.NeedLevel or 0) > rule.maxLv then ok = false end
        if ok then return 0 end
    end
    return 1
end

function RecycleItemCfg.BuildCache()
    if _allItems then return _allItems, _idMap end
    _allItems = {}
    _idMap = {}
    local equipCfg = getItemEquipTable()
    for _, cfg in pairs(equipCfg) do
        if cfg and cfg.ID and cfg.recycle and cfg.recycle ~= "" then
            if isManagedStdMode(cfg.StdMode) then
                local needLv = 0
                if cfg.NeedLevel and cfg.NeedLevel > 0 then
                    needLv = cfg.NeedLevel
                elseif type(cfg.Need) == "string" and cfg.Need ~= "" then
                    local parts = string.split(cfg.Need, "#")
                    needLv = tonumber(parts[3]) or 0
                end
                local tab, tabName = 2, "武器"
                if isArmorStdMode(cfg.StdMode) then
                    tab, tabName = 1, "防具"
                elseif isJewelryStdMode(cfg.StdMode) then
                    tab, tabName = 3, "首饰"
                end
                if needLv > RecycleItemCfg.MAX_MANAGED_NEED_LEVEL then
                    -- 超过100级：不进回收明细
                else
                local row = {
                    ItemID = cfg.ID,
                    Name = cfg.Name or "",
                    NeedLevel = needLv,
                    StdMode = cfg.StdMode,
                    Tab = tab,
                    TabName = tabName,
                    nCamp = cfg.nCamp or 0,
                    DefaultKeep = 1,
                }
                row.DefaultKeep = RecycleItemCfg.GetDefaultKeepForItem(row)
                table.insert(_allItems, row)
                _idMap[cfg.ID] = row
                end
            end
        end
    end
    local itemCfg = getRawItemTable()
    
    for _, g in ipairs(RecycleItemCfg.GetStoneGroups()) do
        for _, itemId in ipairs(g.itemIds) do
            local cfg = itemCfg[itemId] or itemCfg[tostring(itemId)]
            if not cfg then
                cfg = equipCfg[itemId] or equipCfg[tostring(itemId)]
            end
            if cfg and cfg.recycle and cfg.recycle ~= "" then
                local row = {
                    ItemID = itemId,
                    Name = cfg.Name or "",
                    NeedLevel = 0,
                    StdMode = cfg.StdMode or 0,
                    Tab = 4,
                    TabName = "合成石",
                    StoneGroupId = tonumber(g.id) or g.id,
                    nCamp = 0,
                    DefaultKeep = 1,
                }
                row.DefaultKeep = RecycleItemCfg.GetDefaultKeepForItem(row)
                table.insert(_allItems, row)
                _idMap[itemId] = row
            end
        end
    end
    table.sort(_allItems, function(a, b)
        if a.Tab ~= b.Tab then return a.Tab < b.Tab end
        return a.ItemID < b.ItemID
    end)
    return _allItems, _idMap
end

function RecycleItemCfg.GetAllItems()
    return RecycleItemCfg.BuildCache()
end

function RecycleItemCfg.GetItemsByTab(tab)
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab then table.insert(list, v) end
    end
    return list
end

function RecycleItemCfg.GetItemRow(itemId)
    RecycleItemCfg.BuildCache()
    return _idMap[itemId]
end

function RecycleItemCfg.IsManagedItem(itemId)
    return RecycleItemCfg.GetItemRow(itemId) ~= nil
end

function RecycleItemCfg.BuildDefaultKeepMap()
    local map = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        map[tostring(v.ItemID)] = RecycleItemCfg.GetDefaultKeepForItem(v)
    end
    return map
end

RecycleItemCfg.LEVEL_BUCKETS = {
    { id = 1, name = "35级装备", minLv = 1, maxLv = 35 },
    { id = 2, name = "60级装备", minLv = 36, maxLv = 60 },
    { id = 3, name = "80级装备", minLv = 61, maxLv = 80 },
    { id = 4, name = "100级装备", minLv = 81, maxLv = 100 },
}

function RecycleItemCfg.GetBucketByNeedLevel(needLevel)
    for _, b in ipairs(RecycleItemCfg.LEVEL_BUCKETS) do
        if needLevel >= b.minLv and needLevel <= b.maxLv then return b end
    end
    return nil
end

function RecycleItemCfg.GetLevelRowsByTab(tab)
    local rows = {}
    if tab == 3 then
        local hasStdMode = {}
        for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
            if v.Tab == 3 then hasStdMode[v.StdMode] = true end
        end
        for _, g in ipairs(RecycleItemCfg.JEWELRY_TYPE_GROUPS) do
            if hasStdMode[g.stdMode] then
                table.insert(rows, { isStdModeGroup = true, stdMode = g.stdMode, name = g.name })
            end
        end
        return rows
    end
    if tab == 4 then
        local hasGroup = {}
        for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
            if v.Tab == 4 and v.StoneGroupId then hasGroup[v.StoneGroupId] = true end
        end
        for _, g in ipairs(RecycleItemCfg.GetStoneGroups()) do
            if hasGroup[g.id] then
                table.insert(rows, { isStoneGroup = true, stoneGroupId = g.id, name = g.name })
            end
        end
        return rows
    end
    local hasItem = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab then
            if tab == 1 then
                if v.StdMode == RecycleItemCfg.STD_CLOTH then
                    local b = RecycleItemCfg.GetBucketByNeedLevel(v.NeedLevel or 0)
                    if b then hasItem[b.id] = true end
                end
            else
                local b = RecycleItemCfg.GetBucketByNeedLevel(v.NeedLevel or 0)
                if b then hasItem[b.id] = true end
            end
        end
    end
    local clothBucketNames = {
        [1] = "35级衣服", [2] = "60级衣服", [3] = "80级衣服", [4] = "100级衣服",
    }
    for _, b in ipairs(RecycleItemCfg.LEVEL_BUCKETS) do
        if hasItem[b.id] then
            table.insert(rows, {
                isLevelGroup = true,
                bucketId = b.id,
                name = (tab == 1) and clothBucketNames[b.id] or b.name,
            })
        end
    end
    if tab == 1 then
        local hasStdMode = {}
        for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
            if v.Tab == 1 and v.StdMode ~= RecycleItemCfg.STD_CLOTH then
                hasStdMode[v.StdMode] = true
            end
        end
        for _, g in ipairs(RecycleItemCfg.ARMOR_TYPE_GROUPS) do
            if hasStdMode[g.stdMode] then
                table.insert(rows, { isStdModeGroup = true, stdMode = g.stdMode, name = g.name })
            end
        end
    end
    return rows
end

function RecycleItemCfg.GetItemsByTabAndBucket(tab, bucketId)
    local bucket = nil
    for _, b in ipairs(RecycleItemCfg.LEVEL_BUCKETS) do
        if b.id == bucketId then bucket = b break end
    end
    if not bucket then return {} end
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab and v.NeedLevel >= bucket.minLv and v.NeedLevel <= bucket.maxLv then
            if tab ~= 1 or v.StdMode == RecycleItemCfg.STD_CLOTH then
                table.insert(list, v)
            end
        end
    end
    return list
end

function RecycleItemCfg.GetItemsByTabAndStdMode(tab, stdMode)
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab and v.StdMode == stdMode then table.insert(list, v) end
    end
    return list
end

function RecycleItemCfg.GetItemsByTabAndStoneGroup(tab, stoneGroupId)
    local gid = tonumber(stoneGroupId)
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab and tonumber(v.StoneGroupId) == gid then
            table.insert(list, v)
        end
    end
    return list
end

return RecycleItemCfg
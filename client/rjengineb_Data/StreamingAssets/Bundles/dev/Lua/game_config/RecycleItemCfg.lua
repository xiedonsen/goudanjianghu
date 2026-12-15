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

-- 默认全勾(1=回收)；以下表里的默认不勾(0=保留)，你以后告诉我往这里加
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

    -- 灵兽召唤符（默认不勾）
    ["390001"] = true,
    ["390002"] = true,
    ["390003"] = true,
    ["390004"] = true,

}
RecycleItemCfg.PET_GROUP_ID = 31
RecycleItemCfg.DEFAULT_KEEP_0_RULES = {
    { stoneGroupId = 31 },
}

-- 职业 ClassID：1弓手 2枪客 3刺客 4医生 5刀客 6剑客
RecycleItemCfg.STDNAME_CLASS_ID = {
    ["刀客"] = 5,
    ["枪客"] = 2,
    ["剑客"] = 6,
    ["弓箭手"] = 1,
    ["医生"] = 4,
    ["刺客"] = 3,
}
-- 装备明细展示顺序：刀 -> 剑 -> 枪 -> 弓 -> 医 -> 刺
RecycleItemCfg.CLASS_SORT_ORDER = { 5, 6, 2, 1, 4, 3 }

local _allItems = nil
local _idMap = nil
local _stoneGroups = nil

local function getItemEquipTable()
    if ItemEquip then return ItemEquip end
    if ItemEquip_cfg then return ItemEquip_cfg end
    -- local ok, cfg = pcall(require, "game_config/ItemEquip")
    -- if ok and cfg then return cfg end
    local ok, cfg = pcall(function() return requireGameConfig("ItemEquip") end)
    if ok and cfg then return cfg end
    return {}
end

local function getItemTable()
    if item then return item end
    if Item_cfg then return Item_cfg end
    -- local ok, cfg = pcall(require, "game_config/Item.lua")
    -- if ok and cfg then return cfg end
    local ok, cfg = pcall(function() return requireGameConfig("Item") end)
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
    -- local ok, cfg = pcall(require, "game_config/Recycle.lua")
    -- if ok and cfg then
    --     return cfg
    -- end
    ok, cfg = pcall(function()
        return requireGameConfig("Recycle")
    end)
    if ok and cfg then
        return cfg
    end
    return {}
end

local _transferClassIdCache = nil
local _classSortKeyMap = nil

function RecycleItemCfg.GetTransferClassId(transferId)
    transferId = tonumber(transferId)
    if not transferId then
        return nil
    end
    if not _transferClassIdCache then
        _transferClassIdCache = {}
        local ok, transferCfg = pcall(function()
            return requireGameConfig("Transfer")
        end)
        if ok and transferCfg then
            for _, row in pairs(transferCfg) do
                if type(row) == "table" and row.ID and row.ClassID then
                    _transferClassIdCache[tonumber(row.ID)] = row.ClassID
                end
            end
        end
    end
    return _transferClassIdCache[transferId]
end

function RecycleItemCfg.ResolveClassId(cfg)
    if not cfg then
        return 0
    end
    local classId = RecycleItemCfg.GetTransferClassId(cfg.TransferID)
    if classId and classId > 0 then
        return classId
    end
    local stdName = cfg.StdName or ""
    return RecycleItemCfg.STDNAME_CLASS_ID[stdName] or 0
end

function RecycleItemCfg.GetClassSortKey(classId)
    if not _classSortKeyMap then
        _classSortKeyMap = {}
        for i, id in ipairs(RecycleItemCfg.CLASS_SORT_ORDER) do
            _classSortKeyMap[id] = i
        end
    end
    return _classSortKeyMap[classId or 0] or 99
end

function RecycleItemCfg.GetGenderSortKey(gender)
    gender = tonumber(gender) or 2
    if gender == 0 then
        return 1
    end
    if gender == 1 then
        return 2
    end
    return 3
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
                    StdName = cfg.StdName or "",
                    ClassID = RecycleItemCfg.ResolveClassId(cfg),
                    Gender = cfg.Gender or 2,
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
    local equipCfg = getItemEquipTable()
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
    { id = 1, name = "35级武器", minLv = 1, maxLv = 35 },
    { id = 2, name = "60级武器", minLv = 36, maxLv = 60 },
    { id = 3, name = "80级武器", minLv = 61, maxLv = 80 },
    { id = 4, name = "100级武器", minLv = 81, maxLv = 100 },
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
            if v.Tab == 4 and v.StoneGroupId then
                hasGroup[tonumber(v.StoneGroupId) or v.StoneGroupId] = true
            end
        end
        for _, g in ipairs(RecycleItemCfg.GetStoneGroups()) do
            local gid = tonumber(g.id) or g.id
            if hasGroup[gid] then
                table.insert(rows, { isStoneGroup = true, stoneGroupId = gid, name = g.name })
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

-- 合成石细项：等级 -> 名称 -> 道具ID
function RecycleItemCfg.CompareStoneDetailItem(a, b)
    local la = a.NeedLevel or 0
    local lb = b.NeedLevel or 0
    if la ~= lb then
        return la < lb
    end
    local na = a.Name or ""
    local nb = b.Name or ""
    if na ~= nb then
        return na < nb
    end
    return (tonumber(a.ItemID) or 0) < (tonumber(b.ItemID) or 0)
end

-- 装备细项(防具/武器/首饰)：职业 -> 等级 -> 正邪 -> 性别 -> 名称 -> 道具ID
function RecycleItemCfg.CompareEquipDetailItem(a, b)
    local ca = RecycleItemCfg.GetClassSortKey(a.ClassID)
    local cb = RecycleItemCfg.GetClassSortKey(b.ClassID)
    if ca ~= cb then
        return ca < cb
    end
    local la = a.NeedLevel or 0
    local lb = b.NeedLevel or 0
    if la ~= lb then
        return la < lb
    end
    local pa = a.nCamp or 0
    local pb = b.nCamp or 0
    if pa ~= pb then
        return pa < pb
    end
    local ga = RecycleItemCfg.GetGenderSortKey(a.Gender)
    local gb = RecycleItemCfg.GetGenderSortKey(b.Gender)
    if ga ~= gb then
        return ga < gb
    end
    local na = a.Name or ""
    local nb = b.Name or ""
    if na ~= nb then
        return na < nb
    end
    return (tonumber(a.ItemID) or 0) < (tonumber(b.ItemID) or 0)
end

function RecycleItemCfg.SortDetailItems(list)
    if not list or #list <= 1 then
        return list
    end
    local tab = list[1] and list[1].Tab
    if tab and tab >= 1 and tab <= 3 then
        table.sort(list, RecycleItemCfg.CompareEquipDetailItem)
    else
        table.sort(list, RecycleItemCfg.CompareStoneDetailItem)
    end
    return list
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
    return RecycleItemCfg.SortDetailItems(list)
end

function RecycleItemCfg.GetItemsByTabAndStdMode(tab, stdMode)
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab and v.StdMode == stdMode then table.insert(list, v) end
    end
    return RecycleItemCfg.SortDetailItems(list)
end

function RecycleItemCfg.GetItemsByTabAndStoneGroup(tab, stoneGroupId)
    local gid = tonumber(stoneGroupId)
    local list = {}
    for _, v in ipairs(RecycleItemCfg.GetAllItems()) do
        if v.Tab == tab and tonumber(v.StoneGroupId) == gid then
            table.insert(list, v)
        end
    end
    return RecycleItemCfg.SortDetailItems(list)
end

-- 细项「不选次级」：武器 + 金刚石/寒玉石/混元金刚石/冰魄寒玉石
RecycleItemCfg.SECONDARY_STONE_GROUP_NAMES = {
    ["金刚石"] = true,
    ["寒玉石"] = true,
    ["混元金刚石"] = true,
    ["冰魄寒玉石"] = true,
}

-- 石头次级：手填 ID 表（本服 Recycle.lua 各属性线「最高档的下一档」）
-- 以后要增删次级，只改这张表即可
RecycleItemCfg.SECONDARY_STONE_ITEM_IDS = {
    -- 金刚石
    ["3010"] = true,    -- 金刚石(攻击)14
    ["3110"] = true,    -- 金刚石(追伤)19
    ["3220"] = true,    -- 金刚石(武功)24
    ["3309"] = true,    -- 金刚石(命中)9
    ["3401"] = true,    -- 金刚石(全气功)1
    -- 寒玉石
    ["3507"] = true,    -- 寒玉石(防御)7
    ["3609"] = true,    -- 寒玉石(武防)38
    ["3730"] = true,    -- 寒玉石(生命)49
    ["3806"] = true,    -- 寒玉石(闪避)9
    ["3930"] = true,    -- 寒玉石(内功)49
    -- 混元金刚石
    ["4008"] = true,    -- 混元金刚石(攻击)19
    ["4110"] = true,    -- 混元金刚石(追伤)29
    ["4208"] = true,    -- 混元金刚石(武功)29
    ["4305"] = true,    -- 混元金刚石(命中)14
    ["4401"] = true,    -- 混元金刚石(全气功)1
    -- 冰魄寒玉石
    ["4504"] = true,    -- 冰魄寒玉石(防御)9
    ["4620"] = true,    -- 冰魄寒玉石(武防)78
    ["4715"] = true,    -- 冰魄寒玉石(生命)49
    ["4805"] = true,    -- 冰魄寒玉石(闪避)14
    ["4915"] = true,    -- 冰魄寒玉石(内功)49
}

local _secondaryWeaponIds = nil
local _secondaryStoneIds = nil

function RecycleItemCfg.ParseStoneAttrTier(name)
    if not name or name == "" then
        return nil, nil
    end
    -- 末尾数字=档位：金刚石(全气功)2 / 金刚石(攻击)10
    local key, num = string.match(name, "^(.-)(%d+)$")
    if key and num then
        return key, tonumber(num)
    end
    return nil, nil
end

function RecycleItemCfg.GetRowStoneName(row)
    if not row then
        return ""
    end
    local name = row.Name or ""
    if name ~= "" and RecycleItemCfg.ParseStoneAttrTier(name) then
        return name
    end
    local cfg = getRawItemTable()[row.ItemID] or getRawItemTable()[tostring(row.ItemID)]
    if cfg and cfg.Name and cfg.Name ~= "" then
        return cfg.Name
    end
    return name
end

function RecycleItemCfg.GetStoneGroupName(stoneGroupId)
    local gid = tonumber(stoneGroupId)
    if not gid then
        return nil
    end
    for _, g in ipairs(RecycleItemCfg.GetStoneGroups()) do
        if tonumber(g.id) == gid then
            return g.name
        end
    end
    return nil
end

function RecycleItemCfg.IsSecondaryStoneGroup(stoneGroupId)
    local name = RecycleItemCfg.GetStoneGroupName(stoneGroupId)
    return name and RecycleItemCfg.SECONDARY_STONE_GROUP_NAMES[name] == true
end

function RecycleItemCfg.FindSecondaryStoneTier(tiers, maxTier)
    if not tiers or not maxTier then
        return nil
    end
    -- 顶级=该属性线最高数值；次级=往下找第一个实际存在的档位（可跳档，如 25->23）
    for t = maxTier - 1, 1, -1 do
        if tiers[t] then
            return t
        end
    end
    return nil
end

-- 从当前细项列表取次级：武器自动推断，石头只认 SECONDARY_STONE_ITEM_IDS
function RecycleItemCfg.GetSecondaryTierItemsInList(rows, detailTab)
    local result = {}
    if not rows or #rows == 0 then
        return result
    end
    local tab = tonumber(detailTab) or (rows[1] and tonumber(rows[1].Tab))
    if tab == 2 then
        local weaponGroups = {}
        for _, row in ipairs(rows) do
            local itemId = tonumber(row.ItemID) or 0
            local groupKey = string.format("%d_%d_%d_%d",
                math.floor(itemId / 100), row.ClassID or 0, row.nCamp or 0, row.NeedLevel or 0)
            weaponGroups[groupKey] = weaponGroups[groupKey] or {}
            table.insert(weaponGroups[groupKey], row)
        end
        for _, list in pairs(weaponGroups) do
            table.sort(list, function(a, b)
                return (tonumber(a.ItemID) or 0) < (tonumber(b.ItemID) or 0)
            end)
            local topRow = nil
            for _, row in ipairs(list) do
                if RecycleItemCfg.DEFAULT_KEEP_0_IDS[tostring(row.ItemID)] then
                    if not topRow or (tonumber(row.ItemID) or 0) > (tonumber(topRow.ItemID) or 0) then
                        topRow = row
                    end
                end
            end
            if topRow then
                for i = #list, 1, -1 do
                    if (tonumber(list[i].ItemID) or 0) < (tonumber(topRow.ItemID) or 0) then
                        table.insert(result, list[i])
                        break
                    end
                end
            end
        end
    elseif tab == 4 then
        for _, row in ipairs(rows) do
            if RecycleItemCfg.SECONDARY_STONE_ITEM_IDS[tostring(row.ItemID)] then
                table.insert(result, row)
            end
        end
    end
    return result
end

function RecycleItemCfg.BuildSecondaryTierCache()
    if _secondaryWeaponIds then
        return
    end
    _secondaryWeaponIds = {}
    _secondaryStoneIds = {}
    RecycleItemCfg.BuildCache()

    local weaponGroups = {}
    for _, row in ipairs(_allItems) do
        if row.Tab == 2 then
            local itemId = tonumber(row.ItemID) or 0
            local groupKey = string.format("%d_%d_%d_%d",
                math.floor(itemId / 100), row.ClassID or 0, row.nCamp or 0, row.NeedLevel or 0)
            weaponGroups[groupKey] = weaponGroups[groupKey] or {}
            table.insert(weaponGroups[groupKey], row)
        end
    end
    for _, list in pairs(weaponGroups) do
        table.sort(list, function(a, b)
            return (tonumber(a.ItemID) or 0) < (tonumber(b.ItemID) or 0)
        end)
        local topRow = nil
        for _, row in ipairs(list) do
            if RecycleItemCfg.DEFAULT_KEEP_0_IDS[tostring(row.ItemID)] then
                if not topRow or (tonumber(row.ItemID) or 0) > (tonumber(topRow.ItemID) or 0) then
                    topRow = row
                end
            end
        end
        if topRow then
            local sec = nil
            for i = #list, 1, -1 do
                if (tonumber(list[i].ItemID) or 0) < (tonumber(topRow.ItemID) or 0) then
                    sec = list[i]
                    break
                end
            end
            if sec then
                _secondaryWeaponIds[tostring(sec.ItemID)] = true
            end
        end
    end

    local stoneAttrMax = {}
    local stoneByKey = {}
    for _, row in ipairs(_allItems) do
        if row.Tab == 4 and row.StoneGroupId and RecycleItemCfg.IsSecondaryStoneGroup(row.StoneGroupId) then
            local stoneName = row.Name or ""
            local key, tier = RecycleItemCfg.ParseStoneAttrTier(stoneName)
            if not key then
                local cfg = getRawItemTable()[row.ItemID] or getRawItemTable()[tostring(row.ItemID)]
                if cfg and cfg.Name then
                    stoneName = cfg.Name
                    key, tier = RecycleItemCfg.ParseStoneAttrTier(stoneName)
                end
            end
            if key and tier then
                local fullKey = tostring(row.StoneGroupId) .. "_" .. key
                if not stoneAttrMax[fullKey] or tier > stoneAttrMax[fullKey] then
                    stoneAttrMax[fullKey] = tier
                end
                stoneByKey[fullKey] = stoneByKey[fullKey] or {}
                stoneByKey[fullKey][tier] = row
            end
        end
    end
    for fullKey, maxTier in pairs(stoneAttrMax) do
        local tiers = stoneByKey[fullKey]
        local secTier = RecycleItemCfg.FindSecondaryStoneTier(tiers, maxTier)
        if secTier and tiers[secTier] then
            _secondaryStoneIds[tostring(tiers[secTier].ItemID)] = true
        end
    end
end

function RecycleItemCfg.IsSecondaryTierItem(row)
    if not row then
        return false
    end
    RecycleItemCfg.BuildSecondaryTierCache()
    local id = tostring(row.ItemID)
    if row.Tab == 2 then
        return _secondaryWeaponIds[id] == true
    end
    if row.Tab == 4 then
        return _secondaryStoneIds[id] == true
    end
    return false
end

function RecycleItemCfg.CanUseSecondaryToggle(detailTab, stoneGroupId)
    if detailTab == 2 then
        return true
    end
    if detailTab == 4 then
        return RecycleItemCfg.IsSecondaryStoneGroup(stoneGroupId)
    end
    return false
end

return RecycleItemCfg
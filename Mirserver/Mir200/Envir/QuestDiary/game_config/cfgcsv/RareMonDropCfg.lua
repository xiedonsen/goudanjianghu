RareMonDropCfg = {}

-- 0=关日志 1=打LOGPrint
RareMonDropCfg.enableLog = 0

-- 玩家等级 <= 怪物等级+levelDiff 才参与计数(与强化石一致)
RareMonDropCfg.levelDiff = 5

-- 【武器】今天全服最多能掉几把（四段武器共用这一个名额）
-- 跨天后第一次有人杀怪时，按当时在线人数算今天上限
-- cap = base + floor(在线 / perOnlineStep) * perOnlineAdd
-- 再与 minCap、maxCap 比较（maxCap=0 表示不封顶）
RareMonDropCfg.weaponDayCap = {
    base = 10,              -- 固定
    perOnlineStep = 20,   -- 每满多少个在线
    perOnlineAdd = 1,      -- 每满一档加几把（一般写 1）
    minCap = 0,            -- 下限：再少也至少几把（0=不保底）
    maxCap = 3,            -- 硬上限：一天绝不超过几把（0=不限制）
    -- 下面两行旧字段可留着不管；写了 perOnlineStep 后不再用 per100Online
    per100Online = 1,
}


RareMonDropCfg.weaponThreshold = {
    randMin = 2000,        -- 随机底子：最少按多少只来算（和 randMax 一起抽）
    randMax = 3000,        -- 随机底子：最多按多少只来算
    onlineMul = 0.5,       -- 活跃人数系数：最近10秒在打怪的人×这个数（不是「每100在线+1」）
    onlineBase = 1,        -- 保底乘数：就算没人打怪，乘数也至少是 0×0.4+1=1，不会乘成0
}

-- 怪物等级分段: 50级归第2段, 避免20与50重复
RareMonDropCfg.weaponTiers = {
    {
        id = 1,
        minLv = 35,
        maxLv = 59,
        pool = {
            { name = "深渊刀", w = 10 },
            { name = "青魄剑", w = 10 },
            { name = "益宣枪", w = 10 },
            { name = "神臂弓", w = 10 },
            { name = "龙骨杖", w = 10 },
            { name = "城碧刀", w = 10 },
            { name = "血河剑", w = 10 },
            { name = "玄冥枪", w = 10 },
            { name = "魔音弓", w = 10 },
            { name = "赤魔杖", w = 10 },
        },
    },
    {
        id = 2,
        minLv = 100,
        maxLv = 129,
        pool = {
            { name = "渤海刀", w = 10 },
            { name = "天地剑", w = 10 },
            { name = "磐龙破魔枪", w = 10 },
            { name = "九天神弓", w = 10 },
            { name = "圣天神杖", w = 10 },
            { name = "血吟刀", w = 10 },
            { name = "逐日追风剑", w = 10 },
            { name = "灭世断魂枪", w = 10 },
            { name = "冥魂魔弓", w = 10 },
            { name = "蚀天魔杖", w = 10 },
        },
    },
    {
        id = 3,
        minLv = 80,
        maxLv = 99,
        pool = {
            { name = "紫金盘龙刀", w = 10 },
            { name = "霸王之剑", w = 10 },
            { name = "天人神枪", w = 10 },
            { name = "羿王神弓", w = 10 },
            { name = "太乙神杖", w = 10 },
            { name = "金刚破天斩", w = 10 },
            { name = "惟尊剑", w = 10 },
            { name = "天魔神枪", w = 10 },
            { name = "诛神魔弓", w = 10 },
            { name = "无极魔杖", w = 10 },
        },
    },
    {
        id = 4,
        minLv = 100,
        maxLv = 121,
        pool = {
            { name = "屠龙", w = 10 },
            { name = "轩辕", w = 10 },
            { name = "一丈威", w = 10 },
            { name = "腾龙神弓", w = 10 },
            { name = "降魔神杖", w = 10 },
            { name = "戮神", w = 10 },
            { name = "诛仙", w = 10 },
            { name = "五毒透龙枪", w = 10 },
            { name = "冥王魔弓", w = 10 },
            { name = "无天魔杖", w = 10 },
        },
    },
}

-- 【道具】分5档(多25-34)；与武器互斥；奖池共用；本档上限+全天总上限双保险
RareMonDropCfg.item = {
    totalDayLimit = 5,       -- 全天总上限(暂定5)；0=不限制总数
    pool = {
        { name = "热血石(成功率)1", w = 15 },
        { name = "热血石(金钱)5", w = 10 },
        { name = "热血石(金钱)8", w = 15 },
        { name = "热血石(金钱)10", w = 10 },
        { name = "热血石(全气功)1", w = 8 },
        { name = "强化石", w = 12000 },
        { name = "武勋丹(小)", w = 2000 },
        { name = "龙猫碎片", w = 1000 },
        { name = "京东卡碎片", w = 5000 },
    },
    -- 下面数字暂定，可单独改每一档
    tiers = {
        {
            id = 1,                  -- 第1档编号
            minLv = 28, maxLv = 34,  -- 怪等级25~34走这档
            baseRate = 0.0002,       -- 基础掉率约1/5000（每次击杀抽一次）
            dayLimit = 10,            -- 本档
            pityStep = 0.03,         -- 每空刀1次，下次概率+3%（相对基础的加成系数）
            maxMul = 2.0,            -- 脸黑最多放大到基础的2倍
            pityHalfOnNewDay = 1,    -- 1=跨天脸黑减半；0=跨天清零
        },
        {
            id = 2,
            minLv = 35, maxLv = 59,  -- 怪等级35~59
            baseRate = 0.0003,       -- 约1/3333
            dayLimit = 10,            -- 本档
            pityStep = 0.04,         -- 空刀加成步进0.04
            maxMul = 2.5,            -- 最多放大到2.5倍
            pityHalfOnNewDay = 1,
        },
        {
            id = 3,
            minLv = 60, maxLv = 79,
            baseRate = 0.0004,       -- 约1/2500
            dayLimit = 20,
            pityStep = 0.05,
            maxMul = 3.0,
            pityHalfOnNewDay = 1,
        },
        {
            id = 4,
            minLv = 80, maxLv = 99,
            baseRate = 0.0005,       -- 约1/2000
            dayLimit = 30,
            pityStep = 0.05,
            maxMul = 3.0,
            pityHalfOnNewDay = 1,
        },
        {
            id = 5,
            minLv = 100, maxLv = 120,
            baseRate = 0.0008,       -- 约1/1250
            dayLimit = 50,            -- 本档最多5；若全天totalDayLimit也是5，实际全天仍最多5
            pityStep = 0.05,
            maxMul = 3.0,
            pityHalfOnNewDay = 1,
        },
    },
}

return RareMonDropCfg
local config = {
    -- 灵兽召唤符(龙猫) 390001
    [390001] = {
        { flag = 7,  attrId = 23, min = 1,  max = 10 },   -- 攻击力 区间
        { flag = 8,  attrId = 52, min = 1,  max = 10 },   -- 防御力 区间
    },
    -- 灵兽召唤符(雪翼雕) 390002
    [390002] = {
        { flag = 7,  attrId = 23, min = 10, max = 15 },
        { flag = 8,  attrId = 52, min = 10, max = 15 },
    },
    -- 灵兽召唤符(追风豹) 390003
    [390003] = {
        { flag = 7,  attrId = 23, values = { 16, 18, 20 } },   -- 攻击力：三选一
        { flag = 8,  attrId = 52, values = { 16, 18, 20 } },   -- 防御力：三选一
        { flag = 9,  attrId = 53, values = { 500, 800, 1000 } }, -- 武功攻击力：三选一
    },
    -- 灵兽召唤符(霸天虎) 390004
    [390004] = {
        { flag = 7,  attrId = 23, values = { 20, 22, 25 } },   -- 攻击力：三选一
        { flag = 8,  attrId = 52, values = { 20, 22, 25 } },   -- 防御力：三选一
        { flag = 9,  attrId = 53, values = { 1500, 2000, 2500 } }, -- 武功攻击力：三选一
        { flag = 10, attrId = 151, values = { 1, 2 } },        -- 全部气功加成：二选一
    },
}
return config
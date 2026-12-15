WeeklyActivity = {}

-- 月内第几周 1~4
WeeklyActivity.BUFF_IDS = {
    [1] = 150030,   -- 强化周（仅展示）
    [2] = 150031,   -- 赋予周（仅展示）
    [3] = 150032,   -- 经验周（Param 真实加经验）
    [4] = 150033,   -- 合成周（仅展示）
}

function WeeklyActivity.GetMonthWeekIndex(t)
    local day = (t or os.date("*t")).day
    if day <= 7 then return 1
    elseif day <= 14 then return 2
    elseif day <= 21 then return 3
    else return 4 end
end

-- 删掉旧的 getSuccessBonus（不动 EquipDuanZao 用不到）

-- 登录/跨天：删掉 4 个周 Buff，只挂本周
function WeeklyActivity.RefreshPlayerBuff(actor)
    for _, buffId in pairs(WeeklyActivity.BUFF_IDS) do
        if hasbuff(actor, buffId) then
            delbuff(actor, buffId)
        end
    end
    local week = WeeklyActivity.GetMonthWeekIndex()
    local buffId = WeeklyActivity.BUFF_IDS[week]
    if buffId then
        -- 10 天足够撑满一周；登录/跨天会再刷
        addbuff(actor, buffId, 864000)
    end
end
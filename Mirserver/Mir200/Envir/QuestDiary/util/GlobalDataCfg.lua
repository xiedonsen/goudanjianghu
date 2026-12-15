-- GlobalDataCfg.lua
--[[
    GlobalDataCfg - 全局共享变量集中声明（业务配置）

    作用：
        把所有跨 M2 共享变量的 define / registerAction 集中管理。
        由入口（QFunction-0.lua）在 require GlobalData 之后 require 本文件。

    约定：
        - type="int"  -> 数字变量（getint/setint）
        - type="str"  -> 字符串 / JSON 变量（getstr/setstr）
        - key          -> 直接作引擎变量名（填啥就是啥，无需单独 varName）
        - JSON 变量的修改逻辑用 registerAction 注册 handler

    业务代码里使用：
        GlobalData.get("rankScore")                 -- 读
        GlobalData.set("rankScore", 100)            -- 直接赋值
        GlobalData.increment("rankScore", 10)       -- 自增（+10）
        GlobalData.decrement("rankScore", 5, 0)     -- 自减（-5，下限 0）
        GlobalData.sync("rankScore")                -- 从服主动向主服拉最新值（定向回复）
        GlobalData.submitAction("ranking", "addScore", { userId = "张三", score = 100 })  -- 复杂数据(JSON)才需要
]]

-- ============ int 变量（数字） ============
GlobalData.define("rankScore", { type = "int", default = 0 })   -- 示例：可删可改

-- 全服首爆记录（JSON: itemid -> {name, uid, time}），主从互通
GlobalData.define("qfsbFirstRecord", { type = "str", default = {} })

-- 首爆登记：主服原子判断，仅第一个有效；发奖/公告也在主服统一处理
GlobalData.registerAction("qfsbFirstRecord", "tryFirstDrop", function(data, ctx)
    if type(data) ~= "table" then
        data = {}
    end
    local itemid = tonumber(ctx.itemid) or 0
    if itemid <= 0 then
        return nil
    end
    local key = tostring(itemid)
    if data[key] and data[key].name and data[key].name ~= "" then
        return nil
    end

    local roleName = tostring(ctx.name or "未知玩家")
    local uid = tonumber(ctx.uid) or 0
    local gearName = tostring(ctx.gearName or key)
    local rewardStr = tostring(ctx.rewardStr or "")

    data[key] = {
        name = roleName,
        uid = uid,
        time = tonumber(ctx.time) or os.time(),
    }

    if rewardStr ~= "" and uid > 0 then
        sendmail(uid, 1, "全服首爆奖励",
            "恭喜您成为全服第一个爆出【" .. gearName .. "】的玩家，奖励已发放！",
            rewardStr, 86400 * 7)
    end

    local msg = "[color=#00ff00]" .. roleName .. "[/color]鸿运当头，全服首爆[color=#ffff00]" .. gearName .. "[/color]！"
    sendnoticemsg(0, 255, 255, msg, 1)
    sendmovemsg(0, 1, 255, -1, 81, 2, msg)

    return data
end)

-- ============ JSON 操作 handler（仅 str/JSON 变量需要） ============
GlobalData.registerAction("ranking", "addScore", function(data, ctx)
    data[ctx.userId] = (data[ctx.userId] or 0) + ctx.score
    return data
end)
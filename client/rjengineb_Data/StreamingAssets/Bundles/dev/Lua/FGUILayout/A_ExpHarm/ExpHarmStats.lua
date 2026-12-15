local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local ExpHarmStats = class("ExpHarmStats", BaseFGUILayout)
local ExpHarmStatsData = SL:RequireFile("FGUILayout/A_ExpHarm/ExpHarmStatsData")
local SettingExpHarmUtil = require("FGUILayout/Setting/SettingExpHarmUtil")
-- 拖动后定时写入本地，避免端游 Destroy 不触发时丢位置
local function SavePosIfChanged(self)
    local x, y = FGUI:getPosition(self.component)
    if self._lastPosX ~= x or self._lastPosY ~= y then
        SettingExpHarmUtil.SaveComponentPos(x, y)
        self._lastPosX, self._lastPosY = x, y
    end
end

local function TimeOut(self)
    FGUI:setVisible(self._ui.n55, true)

    local totals, lastAttackTime = ExpHarmStatsData:Get():GetStatsData()

    if lastAttackTime + 10 < os.time() then
        FGUI:Close("A_ExpHarm", "ExpHarmStats")
    else
        local allHarmDPS = totals.totalPlayerDmg + totals.totalPetDmg
        local expPart
        if totals.expReady and (totals.expPerMin or 0) > 0 then
            expPart = "战斗经验约<font color='#00FF00'>" .. totals.expPerMin .. "</font>/分"
        else
            expPart = "战斗经验<font color='#00FF00'>统计中</font>"
        end
        local statsLine = expPart
            .. " 伤害<font color='#00FF00'>" .. allHarmDPS .. "</font>/秒"
            .. " " .. totals.upgradeTimeStr
        FGUI:GRichTextField_setText(self._ui.statsfont, statsLine)

        local harmStr
        if allHarmDPS > 0 then
            harmStr = "玩家伤害<font color='#00FF00'>" .. totals.totalPlayerDmg .. "</font>/秒"
                .. " 占比" .. string.format("%.2f", totals.totalPlayerDmg / allHarmDPS * 100) .. "%"
            if totals.totalPetDmg > 0 then
                harmStr = harmStr .. "<br>宠物伤害<font color='#00FF00'>" .. totals.totalPetDmg .. "</font>/秒"
                    .. " 占比" .. string.format("%.2f", totals.totalPetDmg / allHarmDPS * 100) .. "%"
            end
        else
            harmStr = "玩家伤害<font color='#00FF00'>0</font>/秒"
        end
        FGUI:GRichTextField_setText(self._ui.Harm, harmStr)
        SavePosIfChanged(self)
    end
end

function ExpHarmStats:Create()
    self._ui = FGUI:ui_delegate(self.component)

    -- 恢复位置 + 5.28 拖动整层（不要拖 n55）
    SettingExpHarmUtil.ApplyComponentPos(self.component)
    self._lastPosX, self._lastPosY = FGUI:getPosition(self.component)
    FGUIFunction:setWindowDrag(self.component)
    
    -- 存储事件订阅token
    self._eventTokens = {}
    
    -- 添加节点定时器
    SL:schedule(self._ui.bg, function() TimeOut(self) end, 3)
    
    FGUI:setOnClickEvent(self._ui.closebg, function()            
        FGUI:setVisible(self._ui.n63, false)
    end)
    
    FGUI:setOnClickEvent(self._ui.btn_sousuo, function()           -- 查看百宝阁
        SL:RequestGroupData(0)
    end)
    
    FGUI:setOnClickEvent(self._ui.btn_xiangqing, function()        -- 查看详情
        if FGUI:getVisible(self._ui.n63) then
            FGUI:setVisible(self._ui.n63, false)
        else
            FGUI:setVisible(self._ui.n63, true)
        end
    end)
    
    self:RegisterEvent()
end

function ExpHarmStats:Destroy()                        -- 界面销毁时调用
        -- 记住玩家上次拖到的位置
        local x, y = FGUI:getPosition(self.component)
        SettingExpHarmUtil.SaveComponentPos(x, y)
    -- 取消所有事件订阅
    for _, token in pairs(self._eventTokens) do
        ExpHarmStatsData:Get():Unsubscribe(token)
    end
    self._eventTokens = nil
    
    self:RemoveEvent()
end

----------------------------------- 注册/注销事件 --------------------------------------
function ExpHarmStats:OnPlayerDie()
    FGUI:Close("A_ExpHarm", "ExpHarmStats")
end

function ExpHarmStats:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_MAIN_PLAYER_DIE, "ExpHarmStats", handler(self, self.OnPlayerDie))
    
    -- 订阅数据层事件（如果需要）
    -- local token = ExpHarmStatsData:Get():Subscribe("some_event", handler(self, self.OnSomeEvent))
    -- table.insert(self._eventTokens, token)
end

function ExpHarmStats:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_MAIN_PLAYER_DIE, "ExpHarmStats")
end


return ExpHarmStats

--LUA_EVENT_MONSTER_DIE
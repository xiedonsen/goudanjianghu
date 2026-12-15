local TipRoleDiePanlData = {}
local TipRoleDie = require("game_config/cfgcsv/TipRoleDie")
local SettingReviveUtil = require("FGUILayout/Setting/SettingReviveUtil")

-- 缓存数据（增加安全初始化）
TipRoleDiePanlData.data = {
    time = SettingReviveUtil.GetAutoReviveSec(),
    cfgData = TipRoleDie or {},
    subscribers = {}
}

-- 订阅数据更新
function TipRoleDiePanlData:Subscribe(callback)
    if callback and type(callback) == "function" then
        table.insert(self.data.subscribers, callback)
    end
end

-- 取消订阅
function TipRoleDiePanlData:Unsubscribe(callback)
    if not self.data or not self.data.subscribers then return end
    
    for i, cb in ipairs(self.data.subscribers) do
        if cb == callback then
            table.remove(self.data.subscribers, i)
            break
        end
    end
end

-- 通知所有订阅者（增加安全检查）
function TipRoleDiePanlData:NotifySubscribers()
    if not self.data then
        return
    end
    
    for _, callback in ipairs(self.data.subscribers) do
        if type(callback) == "function" then
            -- 使用pcall保护回调执行
            local success, err = pcall(callback, self.data)
            if not success then
            end
        end
    end
end

-- 获取配置数据
function TipRoleDiePanlData:GetConfigData()
    return (self.data and self.data.cfgData) or {}
end

-- 获取倒计时
function TipRoleDiePanlData:GetTime()
    return (self.data and self.data.time) or 0
end

-- 设置倒计时
function TipRoleDiePanlData:SetTime(time)
    if not self.data then return end
    self.data.time = time
    self:NotifySubscribers()
end

-- 减少倒计时
function TipRoleDiePanlData:DecreaseTime()
    if not self.data then return 0 end
    
    if self.data.time > 0 then
        self.data.time = self.data.time - 1
        self:NotifySubscribers()
    end
    return self.data.time
end

-- 重置倒计时
function TipRoleDiePanlData:ResetTime()
    if not self.data then return end
    
    self.data.time = SettingReviveUtil.GetAutoReviveSec()
    self:NotifySubscribers()
end

-- 获取按钮文字（包含参数格式化）
function TipRoleDiePanlData:GetBtnFont(index)
    if not self.data.cfgData[index] then return "" end
    
    local btnfont = self.data.cfgData[index]['btnfont']
    if self.data.cfgData[index]['exp'] then
        btnfont = string.format(btnfont, ""..self.data.cfgData[index]['exp'])
    end
    
    return btnfont
end
local FREE_DAILY = 10

local function getReviveCost(nextCount)
    if nextCount <= 10 then
        return 0, 0
    elseif nextCount <= 20 then
        return 50000, 1
    elseif nextCount <= 30 then
        return 100000, 1
    elseif nextCount <= 50 then
        return 200000, 1
    else
        return 2, 2
    end
end

local function hasWujiBuff()
    local uid = SL:GetValue("USER_ID")
    if not uid then
        return false
    end
    return SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, 9046)
        or SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, 9047)
        or SL:GetValue("ACTOR_HAS_ONE_BUFF", uid, 9048)
end

-- 按钮左侧消耗说明（与服务端规则一致）
function TipRoleDiePanlData:GetCostHint(index)
    local cfg = self.data.cfgData[index]
    if not cfg then
        return ""
    end
    local expPct = cfg.exp or 0
    if hasWujiBuff() then
        expPct = 1
    end
    local hint = string.format("扣除经验：%d%%", expPct)
    if index == 1 then
        local used = tonumber(SL:GetValue("U", 102)) or 0
        local cost, moneyType = getReviveCost(used + 1)
        if cost > 0 then
            if moneyType == 1 then
                hint = hint .. string.format("    扣除金币：%d", cost)
            elseif moneyType == 2 then
                hint = hint .. string.format("    扣除元宝：%d", cost)
            end
        else
            hint = hint .. "    本次免费"
        end
    end
    return hint
end
function TipRoleDiePanlData:Open()
    FGUI:Open("A_TipRoleDie", "TipRoleDiePanl", {}, FGUI_LAYER.NORMAL, {destroyTime = 1})
end
function TipRoleDiePanlData:Updata()
    if FGUI:CheckOpen("A_TipRoleDie", "TipRoleDiePanl") then
        FGUI:Close("A_TipRoleDie", "TipRoleDiePanl")
    end
end


return TipRoleDiePanlData
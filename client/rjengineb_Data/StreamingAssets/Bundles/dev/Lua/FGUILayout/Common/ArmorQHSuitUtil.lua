local ArmorQHSuitUtil = {}

-- 5 armor slots: clothes / gloves x2 / shoes / door armor
ArmorQHSuitUtil.ARMOR_POS_LIST = {1, 4, 7, 6, 5}
ArmorQHSuitUtil.ARMOR_STDMODES = {
    [3] = true,
    [8] = true,
    [9] = true,
    [51] = true,
}

local _configCache = nil

local function getConfig()
    if _configCache ~= nil then
        return _configCache
    end
    local ok, cfg = pcall(require, "game_config/cfgcsv/ArmorQHSuit")
    if ok and cfg and next(cfg) then
        _configCache = cfg
        return cfg
    end
    _configCache = false
    return nil
end

function ArmorQHSuitUtil:IsArmorStdMode(stdMode)
    return stdMode and self.ARMOR_STDMODES[stdMode] == true
end

local function getEquipQHLv(equipData)
    if not equipData or not equipData.Values then
        return 0
    end
    for i = 1, #equipData.Values do
        local v = equipData.Values[i]
        if v and v.Id == 0 then
            return tonumber(v.Value) or 0
        end
    end
    return 0
end

function ArmorQHSuitUtil:GetMinArmorQHLv(isLookPlayer)
    local minLv = nil
    for i = 1, #self.ARMOR_POS_LIST do
        local pos = self.ARMOR_POS_LIST[i]
        local equip = nil
        if not isLookPlayer then
            equip = SL:GetValue("EQUIP_DATA_BY_POS", pos)
        else
            equip = SL:GetValue("L.M.EQUIP_DATA", pos)
        end
        if not equip then
            return nil
        end
        local lv = getEquipQHLv(equip)
        if not minLv or lv < minLv then
            minLv = lv
        end
    end
    return minLv
end

function ArmorQHSuitUtil:GetActiveTierCfg(minLv)
    local config = getConfig()
    if not config or not minLv or minLv < 6 then
        return nil
    end
    local best = nil
    for i = 1, #config do
        local row = config[i]
        local tier = tonumber(row.tier) or 0
        if tier > 0 and minLv >= tier and (not best or tier > (tonumber(best.tier) or 0)) then
            best = row
        end
    end
    return best
end

local function parseColorDesc(txtStr, active)
    txtStr = string.gsub(txtStr or "", "<br>", "\n")
    local colorStr = ""
    local showStr = txtStr
    local txtArray = string.split(txtStr, "|")
    if #txtArray > 1 then
        colorStr = txtArray[1] or ""
        showStr = ""
        for j = 2, #txtArray do
            showStr = showStr .. (txtArray[j] or "")
        end
    end
    local colorArry = string.split(colorStr, "/")
    local colorIdx = active and 2 or 1
    if #colorArry <= 1 then
        return active and 250 or 249, showStr
    end
    if colorIdx > #colorArry then
        colorIdx = #colorArry
    end
    return tonumber(colorArry[colorIdx]) or tonumber(colorArry[1]) or 249, showStr
end

function ArmorQHSuitUtil:GetTipDesc(isLookPlayer)
    local config = getConfig()
    if not config then
        return nil
    end
    local minLv = self:GetMinArmorQHLv(isLookPlayer)
    local activeCfg = minLv and self:GetActiveTierCfg(minLv) or nil
    local activeTier = activeCfg and (tonumber(activeCfg.tier) or 0) or 0

    local lines = {}
    for i = 1, #config do
        local row = config[i]
        local tier = tonumber(row.tier) or 0
        if tier > 0 and row.desc and row.desc ~= "" then
            local active = minLv and minLv >= tier and tier == activeTier
            local color, showStr = parseColorDesc(row.desc, active)
            local colorHex = SL:GetValue("COLOR_BY_ID", color)
            table.insert(lines, string.format("[color=%s]%s[/color]", colorHex, showStr))
        end
    end
    if #lines == 0 then
        return nil
    end
    return table.concat(lines, "\n")
end

return ArmorQHSuitUtil

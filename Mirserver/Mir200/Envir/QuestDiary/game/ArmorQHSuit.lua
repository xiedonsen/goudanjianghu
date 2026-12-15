ArmorQHSuit = {}

local ArmorQHSuitTab = require("Envir/QuestDiary/game_config/cfgcsv/ArmorQHSuit.lua")

-- 5件防具位: 衣服1 / 左护手4 / 右护手7 / 鞋子6 / 门甲12/ 内甲5
local ARMOR_POS_LIST = {1, 4, 7, 6, 5}

local function getArmorQHLv(actor, pos)
    local equipObj = bodyiteminfo(actor, pos .. "_OBJ") or 0
    if equipObj <= 0 then
        return nil
    end
    return tonumber(getiteminfo(equipObj, "INTVALUE0") or 0)
end

local function getMinArmorQHLv(actor)
    local minLv = nil
    for i = 1, #ARMOR_POS_LIST do
        local lv = getArmorQHLv(actor, ARMOR_POS_LIST[i])
        if lv == nil then
            return nil
        end
        if not minLv or lv < minLv then
            minLv = lv
        end
    end
    return minLv
end

local function getTierCfg(minLv)
    if not minLv or minLv < 6 then
        return nil
    end
    local best = nil
    for i = 1, #ArmorQHSuitTab do
        local row = ArmorQHSuitTab[i]
        local tier = tonumber(row.tier) or 0
        if tier > 0 and minLv >= tier then
            if not best or tier > (tonumber(best.tier) or 0) then
                best = row
            end
        end
    end
    return best
end

function ArmorQHSuit.refresh(actor)
    delattlist(actor, VarCfg.Attr_ArmorQHSuit)

    local minLv = getMinArmorQHLv(actor)
    local cfg = getTierCfg(minLv)
    local newTier = cfg and (tonumber(cfg.tier) or 0) or 0
    local oldTier = tonumber(gethumvar(actor, VarCfg.N_ArmorQHSuit_Tier)) or 0

    if cfg and cfg.attribute and cfg.attribute ~= "" then
        addattlist(actor, VarCfg.Attr_ArmorQHSuit, "=", cfg.attribute)
        if newTier > oldTier and cfg.prompt and cfg.prompt ~= "" then
            sendmsg(actor, 9, cfg.prompt)
        end
    end

    sethumvar(actor, VarCfg.N_ArmorQHSuit_Tier, newTier)
end

GameEvent.add(EventCfg.onTakeOnEx, function(actor)
    ArmorQHSuit.refresh(actor)
end, ArmorQHSuit)

GameEvent.add(EventCfg.onTakeOffEx, function(actor)
    ArmorQHSuit.refresh(actor)
end, ArmorQHSuit)

GameEvent.add(EventCfg.onLoginEnd, function(actor)
    ArmorQHSuit.refresh(actor)
end, ArmorQHSuit)

GameEvent.add(EventCfg.onExtraArmorLevelUp, function(actor)
    ArmorQHSuit.refresh(actor)
end, ArmorQHSuit)

return ArmorQHSuit
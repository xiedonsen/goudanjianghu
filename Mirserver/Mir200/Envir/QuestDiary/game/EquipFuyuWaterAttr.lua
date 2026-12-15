-- shuxingshi water: weapon 111 / clothes 159
local EventCfg = require("Envir/QuestDiary/config/EventCfg.lua")
local CustomFuncs = require("Envir/SkillFormula/Custom/CustomFuncs.lua")

local RAGE_BUFF_ID = 100
local RAGE_ATTR_ID = 4
local RAGE_BUFF_DUR = 864000

GameEvent.add(EventCfg.onAttack, function(att, tar, effectid, skillid, skilllv, race)
    if not att or not tar or tar == 0 then
        return
    end

    -- weapon water 111: PVP only, clear target rage
    if isplayer(tar) then
        local clearPct = abil(att, 111) or 0
        if clearPct > 0 and math.random(1, 10000) <= clearPct then
            setbuffabil(tar, RAGE_BUFF_ID, RAGE_ATTR_ID, "=", 0)
        end
    end

    -- clothes water 159: worn player extra rage when hit (PVE + PVP)
    if isplayer(tar) then
        local extra159 = abil(tar, 159) or 0
        if extra159 > 0 then
            CustomFuncs.addRageAndCheckFull(tar, extra159, RAGE_BUFF_DUR, 1)
        end
    end
end, "EquipFuyuWaterAttr")
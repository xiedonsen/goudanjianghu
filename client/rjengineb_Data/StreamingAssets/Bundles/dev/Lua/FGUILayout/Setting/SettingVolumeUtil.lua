local SettingVolumeUtil = {}

local KEY_BGM  = "UserVolume_BGM"
local KEY_SND  = "UserVolume_SOUND"
local KEY_FLAG = "UserVolume_Customized"
local DEFAULT  = 30
local DELAY    = 1.5

function SettingVolumeUtil.IsCustomized()
    return SL:GetLocalString(KEY_FLAG) == "1"
end

function SettingVolumeUtil.SaveUserVolume(bgm, snd)
    if bgm ~= nil then
        SL:SetLocalString(KEY_BGM, tostring(bgm))
        SL:SetValue("SETTING_VOLUME_BGM", bgm)
    end
    if snd ~= nil then
        SL:SetLocalString(KEY_SND, tostring(snd))
        SL:SetValue("SETTING_VOLUME_SOUND", snd)
    end
    SL:SetLocalString(KEY_FLAG, "1")
end

function SettingVolumeUtil.ApplyAfterLogin(isNewChar)
    SL:ScheduleOnce(function()
        if SettingVolumeUtil.IsCustomized() then
            local bgm = tonumber(SL:GetLocalString(KEY_BGM))
            local snd = tonumber(SL:GetLocalString(KEY_SND))
            if bgm then SL:SetValue("SETTING_VOLUME_BGM", bgm) end
            if snd then SL:SetValue("SETTING_VOLUME_SOUND", snd) end
            return
        end
        if isNewChar then
            SL:SetValue("SETTING_VOLUME_BGM", DEFAULT)
            SL:SetValue("SETTING_VOLUME_SOUND", DEFAULT)
        end
    end, DELAY)
end

return SettingVolumeUtil
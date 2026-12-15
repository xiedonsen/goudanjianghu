-- PC left team panel (PCGameMain.team / PCMainTeam) list click -> target + optional FuncDock
local SettingTeamListDockUtil = require("FGUILayout/Setting/SettingTeamListDockUtil")

local PCMainTeamDock = {}

local function getListTeam(teamPanel)
    if not teamPanel or not teamPanel.component then
        return nil
    end
    local rootUi = FGUI:ui_delegate(teamPanel.component)
    if not rootUi or not rootUi.team then
        return nil
    end
    local teamUi = FGUI:ui_delegate(rootUi.team)
    if not teamUi then
        return nil
    end
    return teamUi.List_team
end

function PCMainTeamDock.TryHook()
    if not PCGameMain or not PCGameMain.team then
        return false
    end
    local list = getListTeam(PCGameMain.team)
    if not list then
        return false
    end
    SettingTeamListDockUtil.HookListTeam(list)
    return true
end

local function wrapTeamMethod(teamObj, methodName)
    if not teamObj or teamObj._teamDockHookWrapped then
        return
    end
    local orig = teamObj[methodName]
    if type(orig) ~= "function" then
        return
    end
    teamObj[methodName] = function(self, ...)
        local ret = orig(self, ...)
        PCMainTeamDock.TryHook()
        return ret
    end
end

function PCMainTeamDock.Install()
    SL:ScheduleOnce(function()
        PCMainTeamDock.TryHook()
        if PCGameMain and PCGameMain.team then
            local teamObj = PCGameMain.team
            if not teamObj._teamDockHookWrapped then
                teamObj._teamDockHookWrapped = true
                wrapTeamMethod(teamObj, "Show")
                wrapTeamMethod(teamObj, "Enter")
                wrapTeamMethod(teamObj, "Create")
            end
        end
    end, 0.5)

    SL:RegisterLUAEvent(LUA_EVENT_TEAM_MEMBER_UPDATE, "PCMainTeamDock", function()
        PCMainTeamDock.TryHook()
    end)
end

return PCMainTeamDock

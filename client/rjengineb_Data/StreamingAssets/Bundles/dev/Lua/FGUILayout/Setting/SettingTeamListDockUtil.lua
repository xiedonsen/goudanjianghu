local SettingTeamListDockUtil = {}

local function SaveKey()
    return "SettingTeamListDock_" .. tostring(SL:GetValue("USER_ID"))
end

-- 开 = 队伍列表点击弹出队员详情；关 = 只选目标出血条
function SettingTeamListDockUtil.IsEnable()
    local v = SL:GetLocalString(SaveKey())
    if v == nil or v == "" then
        return true
    end
    return v == "1"
end

function SettingTeamListDockUtil.SetEnable(enable)
    SL:SetLocalString(SaveKey(), enable and "1" or "0")
end

function SettingTeamListDockUtil.InitDisplayToggle(component)
    local ui = FGUI:ui_delegate(component)
    if not ui or not ui.tog_teamListDock then
        return
    end
    FGUI:GButton_setSelected(ui.tog_teamListDock, SettingTeamListDockUtil.IsEnable())
    FGUI:GButton_setOnChangedCallback(ui.tog_teamListDock, function(context)
        SettingTeamListDockUtil.SetEnable(FGUI:GButton_getSelected(context.sender))
    end)
end

local _hookedLists = {}

-- List_team click: select target + optional FuncDock detail (mobile MainTeam / PC PCMainTeam)
function SettingTeamListDockUtil.HookListTeam(list_team)
    if not list_team or _hookedLists[list_team] then
        return
    end
    _hookedLists[list_team] = true
    FGUI:GList_addOnClickItemEvent(list_team, function(context)
        local item = context.data
        if not item then
            return
        end

        local idx = nil
        local members = SL:GetValue("TEAM_MEMBER_LIST")
        local memberCount = members and #members or 0

        -- 1. 点击后列表选中项（与排行榜写法一致）
        local selIdx = FGUI:GList_getSelectedIndex(list_team)
        if selIdx ~= nil and selIdx >= 0 and members and members[selIdx + 1] then
            idx = selIdx
        end

        -- 2. 用被点中的 list item 算下标（本端用 GetChildIndex，不是 GList_getChildIndex）
        if idx == nil and item then
            local childIdx = FGUI:GetChildIndex(list_team, item)
            if childIdx ~= nil and childIdx >= 0 then
                local itemIdx = FGUI:GList_childIndexToItemIndex(list_team, childIdx)
                if itemIdx ~= nil and itemIdx >= 0 and members and members[itemIdx + 1] then
                    idx = itemIdx
                elseif members and members[childIdx + 1] then
                    idx = childIdx
                end
            end
        end

        -- 3. 最后才用 IntData，且必须在合法范围内（避免默认 0 永远指向队长）
        if idx == nil then
            local intData = FGUI:GetIntData(item)
            if intData ~= nil and memberCount > 0 then
                if intData >= 0 and intData < memberCount then
                    idx = intData
                elseif intData >= 1 and intData <= memberCount then
                    idx = intData - 1
                end
            end
        end

        local members = SL:GetValue("TEAM_MEMBER_LIST")
        local data = members and members[idx + 1]
        if not data then
            return
        end

        SL:SetValue("SELECT_TARGET_ID", data.UserID)

        if not SettingTeamListDockUtil.IsEnable() then
            return
        end

        FGUIFunction:OpenFuncDockTips({
            TipsType = SL:GetValue("DOCKTYPE_NENUM").Func_Team,
            targetId = data.UserID,
            targetName = data.UserName,
            Level = data.Level,
            Job = data.Job,
            Sex = data.Sex,
            GuildName = data.GuildName or "",
            FrameID = data.PhotoframeID,
            AvatarID = data.AvatarID,
        })
    end)
end

return SettingTeamListDockUtil
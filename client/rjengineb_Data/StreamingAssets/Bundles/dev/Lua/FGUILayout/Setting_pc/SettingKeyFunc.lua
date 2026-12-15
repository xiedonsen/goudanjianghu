local Type = SettingKey.Type

local movdDir = {x = 0, y = 0}

local function UpdateMoveDir()
    local dir = movdDir
	if dir.x ~= 0 or dir.y ~= 0 then
		local angle = math.floor(Mathf.Atan2(-dir.y, dir.x) * Mathf.Rad2Deg)
        SL:SetValue("USER_INPUT_MOVE", angle)
    else
        SL:SetValue("USER_ABORT_MOVE")
    end
end

local SettingKeyFunc = {}
local itemList = {
-- 289	万寿阁地图
-- 290	无天阁地图
-- 291	渊竹林地图
-- 292	竹火林地图
-- 293	地灵洞地图
-- 294	血魔洞地图
-- 413	南明洞地图
	[501002]=289,
	[502002]=289,
	[503002]=289,
	[401002]=290,
	[402002]=290,
	[403002]=290,
	[601002]=291,
	[701002]=292,
	[170122]=293,
	[180122]=293,
	[190122]=293,
	[140122]=294,
	[150122]=294,
	[160122]=294,
	[200102]=413
}
function isShowMap()
	local mapID = tonumber(SL:GetValue("MAP_ID"))
	if itemList[mapID] then
		local itemNum = SL:GetValue("ITEMCOUNT", itemList[mapID]) or 0 
		if itemNum == 0 then
			return false
		else
			return true
		end
	end
end

local function IsPCMode()
    return SL:GetValue("IS_PC_OPER_MODE")
end

SettingKeyFunc.PressFunc = {
    [Type.BAG] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Bag_pc", "PCEquipBar", 1)
        else
            FGUIFunction:SwitchPanel("Bag", "PlayerInfoPanel", 1)
        end
    end,
    [Type.CHAT] = function()
        if IsPCMode() then
            SL:onLUAEvent(LUA_EVENT_CHAT_FOCUS)
        end
    end,
    [Type.EQUIP] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Bag_pc", "newPCPlayerInfoPanel", 1)
        else
            FGUIFunction:SwitchPanel("Bag", "PlayerInfoPanel", 2)
        end
    end,
    [Type.FRIEND] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Friend_pc", "PCFriendPanel", FGUIDefine.FriendPage.Recent)
        else
            FGUIFunction:SwitchPanel("Friend", "FriendPanel", FGUIDefine.FriendPage.Recent)
        end
    end,
    [Type.GUILD] = function()
        if FGUIFunction:IsGuildOpen() then
            FGUIFunction:CloseGuildAutoUI()
        else
            FGUIFunction:OpenGuildAutoUI()
        end
    end,
    [Type.MAP] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("MiniMap_pc", "PCMiniMapPanel")
        else
            FGUIFunction:SwitchPanel("MiniMap", "MiniMapPanel")
        end
    end,
    [Type.MAIL] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Mail_pc", "PCMailPanel")
        else
            FGUIFunction:SwitchPanel("Mail", "MailPanel")
        end
    end,
    [Type.RANK] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Rank_pc", "PCRankPanel")
        else
            FGUIFunction:SwitchPanel("Rank", "RankPanel")
        end
    end,
    [Type.TEAM] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Team_pc", "PCTeamNearPanel", 1)
        else
            if FGUIFunction:CheckTeamAutoIsOpen() then
                FGUIFunction:CloseTeamAutoUI()
            else
                FGUIFunction:OpenTeamAutoUI()
            end
        end
    end,
    [Type.SETTING] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Setting_pc", "PCSettingPanel")
        else
            FGUIFunction:SwitchPanel("Setting", "SettingPanel")
        end
    end,
    [Type.QUICK1] = function() PCGameMain.DoQuickUse(1) end,
    [Type.QUICK2] = function() PCGameMain.DoQuickUse(2) end,
    [Type.QUICK3] = function() PCGameMain.DoQuickUse(3) end,
    [Type.QUICK4] = function() PCGameMain.DoQuickUse(4) end,
    [Type.QUICK5] = function() PCGameMain.DoQuickUse(5) end,
    [Type.QUICK6] = function() PCGameMain.DoQuickUse(6) end,
    [Type.QUICK7] = function() PCGameMain.DoQuickUse(7) end,
    [Type.QUICK8] = function() PCGameMain.DoQuickUse(8) end,
    [Type.QUICK9] = function() PCGameMain.DoQuickUse(9) end,
    [Type.QUICK10] = function() PCGameMain.DoQuickUse(10) end,
    [Type.SPLIT_ITEM] = function()
        SL:Print("物品拆分Press")
    end,
    [Type.MOVE_UP] = function()
        movdDir.y = movdDir.y - 1
        UpdateMoveDir()
    end,
    [Type.MOVE_DOWN] = function()
        movdDir.y = movdDir.y + 1
        UpdateMoveDir()
    end,
    [Type.MOVE_LEFT] = function()
        movdDir.x = movdDir.x - 1
        UpdateMoveDir()
    end,
    [Type.MOVE_RIGHT] = function()
        movdDir.x = movdDir.x + 1
        UpdateMoveDir()
    end,
    [Type.CLOSE_UI] = function()
        local succ = FGUI:CloseTop(FGUI_LAYER.NORMAL)
        if not succ then
            FGUI:Open("Setting_pc", "PCSettingPanel")
        end
    end,
    [Type.AUCTION] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("TreasureShop_pc", "PCTreasurePanel")
        else
            if FGUI:CheckOpen("TreasureShop", "TreasurePanel") then
                FGUI:Close("TreasureShop", "TreasurePanel")
            else
                SL:RequestGroupData(0)
            end
        end
    end,
    [Type.BAG_SMALL] = function()
        FGUI:Open("Bag_pc","PCEquipBar",nil,FGUI_LAYER.NORMAL,{fullScreen = true})
    end,
    [Type.STATUS_SMALL]=function()
        FGUI:Open("Bag_pc","PCBarRootPanel",nil,FGUI_LAYER.NORMAL,{fullScreen = true})
    end,
    [Type.SKILL] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Skill_pc", "PCSkillFramePanel", {page = 1})
        else
            FGUIFunction:SwitchPanel("Skill", "SkillFramePanel", {page = 1})
        end
    end,
    [Type.PET] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("BPetSystemPC", "PetSystemPayPC")
        else
            if FGUI:CheckOpen("BPetSystem", "PetSystemPay") then
                FGUI:Close("BPetSystem", "PetSystemPay")
            else
                FGUI:Open("BPetSystem", "PetSystemPay", {}, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
            end
        end
    end,
    [Type.STALL] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Stall_pc", "PCStallMain")
        else
            FGUIFunction:SwitchPanel("Stall", "StallMain")
        end
    end,
    [Type.EXCHANGE]=function()
        FGUI:Open("ExChange_pc","PCExChangeRootPanel",nil,FGUI_LAYER.NORMAL,{fullScreen = true})
    end,
    [34] = function()
        if IsPCMode() then
            FGUIFunction:SwitchPanel("Bag_pc", "BagRecyclePanel", { openRecycleSetting = true })
        else
            FGUIFunction:SwitchPanel("Bag", "BagRecyclePanel", { openRecycleSetting = true })
        end
    end,
    [35] = function()
        local isAFK = SL:GetValue("BATTLE_IS_AFK")
        if not isAFK then
            SL:SetValue("BATTLE_AFK_BEGIN")
        else
            SL:SetValue("BATTLE_AFK_END")
        end
    end,
}

SettingKeyFunc.ReleaseFunc = {
    [Type.SPLIT_ITEM] = function()
        SL:Print("物品拆分Release")
    end,
    [Type.MOVE_UP] = function()
        movdDir.y = movdDir.y + 1
        UpdateMoveDir()
    end,
    [Type.MOVE_DOWN] = function()
        movdDir.y = movdDir.y - 1
        UpdateMoveDir()
    end,
    [Type.MOVE_LEFT] = function()
        movdDir.x = movdDir.x + 1
        UpdateMoveDir()
    end,
    [Type.MOVE_RIGHT] = function()
        movdDir.x = movdDir.x - 1
        UpdateMoveDir()
    end,
}

return SettingKeyFunc
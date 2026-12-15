
local UserItemToOpenView = {}

--不带参数
function UserItemToOpenView:toOpen(data)
    FGUI:Open(data.Bag,data.Panel)
end
--带参数
function UserItemToOpenView:toOpenByData(data)
    FGUI:Open(data.Bag,data.Panel, data.EnterData)
end

function UserItemToOpenView:toOpenDialog(data)
    local dialogData = {}
    dialogData.title = "队友召集符"
    dialogData.str = data.msg
    dialogData.btnDesc = {"确定","取消"}
    dialogData.callback = function(btn)
        if btn == 1 then
            ssrMessage:sendmsgEx("UseItemFunc", "toMoveTeam", data)
        end
    end
    SL:OpenCommonDialog(dialogData)
end

function UserItemToOpenView:factionWarDialog(data)
    local dialogData = {}
    dialogData.title = "温馨提示"
    dialogData.str = "门派战即将开启，是否前往报名"
    dialogData.btnDesc = {"确定","取消"}
    dialogData.callback = function(btn)
        if btn == 1 then
            ssrMessage:sendmsgEx("factionWar", "moveToNpc")
        end
    end
    SL:OpenCommonDialog(dialogData)
end

function UserItemToOpenView:slzfactionWarDialog(data)
    local dialogData = {}
    dialogData.title = "温馨提示"
    dialogData.str = "势力战即将开启，是否前往报名"
    dialogData.btnDesc = {"确定","取消"}
    dialogData.callback = function(btn)
        if btn == 1 then
            ssrMessage:sendmsgEx("slz_factionWar", "moveToNpc")
        end
    end
    SL:OpenCommonDialog(dialogData)
end

function UserItemToOpenView:TipRoleDieDialog(data)
    local TipRoleDiePanlData = SL:RequireFile("FGUILayout/A_TipRoleDie/TipRoleDiePanlData")
    TipRoleDiePanlData:Open()
end

function UserItemToOpenView:addBubble()
	local function callback()
		FGUI:Open("MentorShip","BreakRlationship")
        SL:DelBubbleTips(203000)
    end
    SL:AddBubbleTips(203000, "ui://zj419n3dbrvzv7v", callback)
end

function UserItemToOpenView:addApplyBubble()
	local romdomNum = math.random(30000,40000)
	local function callback()
        FGUI:Open("MentorShip", "MyShipApplyLists","MentorShipPanel")
        SL:DelBubbleTips(romdomNum)
    end
    SL:AddBubbleTips(romdomNum, "ui://zj419n3dbrvzv7v", callback)
end


function UserItemToOpenView:addBubblePC()
	local function callback()
		FGUI:Open("MentorShip_pc","PCBreakRlationship")
        SL:DelBubbleTips(203000)
    end
    SL:AddBubbleTips(203000, "ui://zj419n3dbrvzv7v", callback)
end
function UserItemToOpenView:addApplyBubblePC()
	local romdomNum = math.random(30000,40000)
	local function callback()
        FGUI:Open("MentorShip_pc", "PCMyShipApplyLists","MentorShipPanel")
        SL:DelBubbleTips(romdomNum)
    end
    SL:AddBubbleTips(romdomNum, "ui://zj419n3dbrvzv7v", callback)
end

return UserItemToOpenView
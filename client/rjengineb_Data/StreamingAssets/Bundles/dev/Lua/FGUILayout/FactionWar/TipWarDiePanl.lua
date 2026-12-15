local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local TipWarDiePanl = class("TipWarDiePanl", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
function TipWarDiePanl:Create()
	self._ui = FGUI:ui_delegate(self.component)
end

function TipWarDiePanl:Enter(data)
    FGUI:setOnClickEvent(self._ui.btnfont1, function()
        if tonumber(data.type) ==1 then
            ssrMessage:sendmsgEx("factionWar", "Realive")
        else
            ssrMessage:sendmsgEx("slz_factionWar", "Realive")
        end
        FGUI:Close("FactionWar", "TipWarDiePanl")   
    end)
end

function TipWarDiePanl:Open(data)
    FGUI:Open("FactionWar", "TipWarDiePanl",{type = data.type},FGUI_LAYER.NORMAL  ,{destroyTime = 1})
end

return TipWarDiePanl
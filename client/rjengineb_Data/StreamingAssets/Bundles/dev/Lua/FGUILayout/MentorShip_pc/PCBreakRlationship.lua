local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PCBreakRlationship = class("PCBreakRlationship", BaseFGUILayout)

function PCBreakRlationship:Create()
	self._ui = FGUI:ui_delegate(self.component)
	FGUI:SetCloseUIWhenClickOutside(self)

	FGUI:setOnClickEvent(self._ui.btn_close, function()
		FGUI:Close("MentorShip_pc", "PCBreakRlationship")
	end)
end
function PCBreakRlationship:Enter()
    self:RegisterEvent()
    ssrMessage:sendmsgEx("MentorShip", "getAllMyBraskApply")
end
function PCBreakRlationship:initBreakEvent(data)
    FGUI:GList_itemRenderer(self._ui.applyList, function(idx,item)
		local itemData = data[idx+1]
		if itemData then
			local name = FGUI:GetChild(item,"name")
			FGUI:GTextField_setText(name,itemData.UserName)
			local notAgree = FGUI:GetChild(item,"notAgree")
			local agree = FGUI:GetChild(item,"agree")
			local whoController = FGUI:getController(item,"who")
			local targetUserId = itemData.UserID
			-- who  1 我的徒弟申请  2 我的师傅申请
			-- whoController 0 我的徒弟 1 我的师傅
			local status = 0
			if tonumber(itemData.who) == 1 then
				status = 1
			end
			FGUI:Controller_setSelectedIndex(whoController, status )
			FGUI:setOnClickEvent(agree, function(index,item)
				FGUI:Close("MentorShip_pc", "PCBreakRlationship")
				ssrMessage:sendmsgEx("MentorShip", "agreeBreak",{targetId = targetUserId,mode = itemData.who})
			end)
			FGUI:setOnClickEvent(notAgree, function(index,item)
				FGUI:Close("MentorShip_pc", "PCBreakRlationship")
				ssrMessage:sendmsgEx("MentorShip", "notAgreeBreak",targetUserId)
			end)
		end
	end)
	FGUI:GList_setNumItems(self._ui.applyList, #data)
end
function PCBreakRlationship:Exit()
    self:RemoveEvent()
end

function PCBreakRlationship:postResuilt(data)
    self[data.method](self,data.eventData)
end

function PCBreakRlationship:RegisterEvent()
	SL:RegisterLUAEvent('PCBreakRlationship', "PCBreakRlationship", handler(self, self.postResuilt))
end

function PCBreakRlationship:RemoveEvent()
	SL:UnRegisterLUAEvent('PCBreakRlationship', "PCBreakRlationship")
end

return PCBreakRlationship
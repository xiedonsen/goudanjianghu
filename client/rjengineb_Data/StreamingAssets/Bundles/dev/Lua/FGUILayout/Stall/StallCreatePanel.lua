local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local StallCreatePanel = class("StallCreatePanel", BaseFGUILayout)
--摆摊创建界面

function StallCreatePanel:Create()
	self.super.Create(self)
	self._ui = FGUI:ui_delegate(self.component)
	FGUIFunction:SetCloseUIWhenClickOutside(self)
	FGUI:setOnClickEvent(self._ui.btn_cancel, handler(self, self.Close))
	FGUI:setOnClickEvent(self._ui.btn_sure, handler(self, self.OnClickSureEvent))
	self._pendingMoveEvent = false
end

function StallCreatePanel:Enter()
	GuideMain.GuideStallCreat = self
    self:RegisterEvent()
	local default_name = string.format(GET_STRING(90010020), SL:GetValue("USER_NAME"))
	FGUI:GTextField_setText(self._ui.textInput_name, default_name)
end

function StallCreatePanel:Exit()
	self:CancelPendingMove()
	self:RemoveEvent()
	FGUI:Close("Stall", "StallMain")
	GuideMain.GuideStallCreat = ""
end

function StallCreatePanel:Close()
	self.super.Close(self)
end

-- 读取离NPC最小摆摊距离
function StallCreatePanel:GetNpcStallMinDist()
	return SL:GetValue("GAME_DATA", "BaiTanNpcRadius") or 5
end

-- 是否离功能NPC太近（玩家摊位NPC不计）
function StallCreatePanel:IsTooCloseToNpc(minDist)
	local viewNpcList = SL:GetValue("FIND_IN_VIEW_NPC_LIST") or {}
	local nearestId = nil
	local nearestDis = minDist
	for _, actorId in ipairs(viewNpcList) do
		if not SL:GetValue("ACTOR_IS_STALL_NPC", actorId) then
			local dis = SL:GetValue("TARGET_DISTANCE_FROM_ME", actorId)
			if dis < minDist then
				if not nearestId or dis < nearestDis then
					nearestId = actorId
					nearestDis = dis
				end
			end
		end
	end
	if nearestId then
		return true, nearestId
	end
	return false
end

-- 计算离NPC足够远的安全坐标
function StallCreatePanel:CalcSafePosAwayFromNpc(npcId, minDist)
	local px = SL:GetValue("X")
	local pz = SL:GetValue("Z")
	local nx = SL:GetValue("ACTOR_MAP_X", npcId)
	local nz = SL:GetValue("ACTOR_MAP_Z", npcId)
	local dx = px - nx
	local dz = pz - nz
	local len = math.sqrt(dx * dx + dz * dz)
	if len < 0.001 then
		dx, dz, len = 1, 0, 1
	end
	local needDist = minDist + 1
	local baseDx = dx / len * needDist
	local baseDz = dz / len * needDist
	local offsets = {
		{baseDx, baseDz},
		{baseDx, baseDz + 2},
		{baseDx, baseDz - 2},
		{baseDx + 2, baseDz},
		{baseDx - 2, baseDz},
		{-baseDz, baseDx},
		{baseDz, -baseDx},
		{baseDx + 2, baseDz + 2},
		{baseDx - 2, baseDz - 2},
	}
	for _, off in ipairs(offsets) do
		local tx = math.floor(nx + off[1] + 0.5)
		local tz = math.floor(nz + off[2] + 0.5)
		local ty = SL:GetValue("MAP_Y", tx, tz)
		if not SL:GetValue("MAP_IS_BLOCK", tx, ty, tz) then
			return tx, ty, tz
		end
	end
	return nil
end

function StallCreatePanel:CancelPendingMove()
	if self._pendingMoveEvent then
		SL:UnRegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "StallCreatePanel_Move")
		self._pendingMoveEvent = false
	end
end

function StallCreatePanel:DoRequestCreateStall()
	local stall_name = FGUI:GTextField_getText(self._ui.textInput_name)
	if not stall_name or string.len(stall_name) == 0 then
		SL:ShowSystemTips(GET_STRING(90010015))
		return
	end
	local pos_x = SL:GetValue("X")
	local pos_y = SL:GetValue("Y")
	local pos_z = SL:GetValue("Z")
	SL:RequestCreateStall(stall_name, pos_x, pos_y, pos_z)
end

-- 距离够远直接摆摊；太近则自动寻路到安全点后再摆摊
function StallCreatePanel:TryCreateStallOrMove()
	local minDist = self:GetNpcStallMinDist()
	local tooClose, npcId = self:IsTooCloseToNpc(minDist)
	if not tooClose then
		self:DoRequestCreateStall()
		return
	end
	local tx, ty, tz = self:CalcSafePosAwayFromNpc(npcId, minDist)
	if not tx then
		SL:ShowSystemTips(GET_STRING(90010027))
		return
	end
	self:CancelPendingMove()
	self._pendingMoveEvent = true
	SL:RegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "StallCreatePanel_Move", function()
		self:CancelPendingMove()
		local stillClose = self:IsTooCloseToNpc(minDist)
		if stillClose then
			SL:ShowSystemTips(GET_STRING(90010027))
			return
		end
		self:DoRequestCreateStall()
	end)
	local mapId = SL:GetValue("MAP_ID")
	SL:SetValue("BATTLE_AUTO_MOVE_BEGIN", mapId, tx, tz, nil, SLDefine.AUTO_MOVE_TO_DEST_FROM.STALL)
end

-- 确定
function StallCreatePanel:OnClickSureEvent()
	local stall_name = FGUI:GTextField_getText(self._ui.textInput_name)
	if not stall_name or string.len(stall_name) == 0 then
		SL:ShowSystemTips(GET_STRING(90010015))
		return
	end
	self:TryCreateStallOrMove()
end

-- 摆摊创建成功
function StallCreatePanel:OnCreateStallSuccess(data)
	self:Close()
	FGUIFunction:OpenStallProductUI(data)
end

function StallCreatePanel:OnCreateStallFail(errorType)
	if errorType == -1 then
        -- 已有店铺
        SL:ShowSystemTips(GET_STRING(90010008))
    elseif errorType == -2 then
        SL:ShowSystemTips(GET_STRING(90010009))
	elseif errorType == -3 then
		self:TryCreateStallOrMove()
	elseif errorType == -4 then
		SL:ShowSystemTips(GET_STRING(90010035))
	end
end


function StallCreatePanel:RegisterEvent()
   	SL:RegisterLUAEvent(LUA_EVENT_STALL_CREATE_SUCCESS, "StallCreatePanel", handler(self, self.OnCreateStallSuccess))
	SL:RegisterLUAEvent(LUA_EVENT_STALL_CREATE_FAIL, "StallCreatePanel", handler(self, self.OnCreateStallFail))
end

function StallCreatePanel:RemoveEvent()
	self:CancelPendingMove()
	SL:UnRegisterLUAEvent(LUA_EVENT_STALL_CREATE_SUCCESS, "StallCreatePanel")
	SL:UnRegisterLUAEvent(LUA_EVENT_STALL_CREATE_FAIL, "StallCreatePanel")
end

return StallCreatePanel
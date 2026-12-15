local PCMentorShipData = {}
PCMentorShipData.__index = PCMentorShipData

local __inst = nil
function PCMentorShipData.Get()
	if not __inst then
		__inst = setmetatable({}, PCMentorShipData)
	end
	return __inst
end

-- 固定协议/操作码
PCMentorShipData.net = {
	REQ = 91020101, -- MA_REQ
	RSP = 91020102, -- MA_RSP
}
PCMentorShipData.rel = {
	REQ = 91029901, -- REL_REQ
	RSP = 91029902, -- REL_RSP
}

PCMentorShipData.op = {
	GET_STATUS = 1,
	GET_TASKS = 2,
	CLAIM = 3,
	GRADUATE = 4,

	PUBLISH = 98,
}

-- 关系操作
PCMentorShipData.rel_op = {
	SNAPSHOT = 1,
	SEARCH = 2,
	APPLY = 3,
	ACCEPT = 4,
	REJECT = 5,
	REMOVE = 6,
}

-- 关系类型
PCMentorShipData.rel_type = {
	MENTOR = 1, -- 师徒
	-- 如需：MARRIAGE=2, ENEMY=3, BLACK=4
}

----------------------------------------------------------------
function PCMentorShipData:NetSend(p1, p2, p3, str)
	SL:SendNetMsg(self.net.REQ, p1 or 0, p2 or 0, p3 or 0, str)
end

function PCMentorShipData:NetSendREL(p1, p2, p3, str)
	SL:SendNetMsg(self.rel.REQ, p1 or 0, p2 or 0, p3 or 0, str)
end

----------------------------------------------------------------
-- 列表/申请
----------------------------------------------------------------
function PCMentorShipData:RequestFindMentorList(opts)
	--师傅列表
	local searchAll = opts or "*"
	ssrMessage:sendmsgEx("MentorShip", "getMasterList",searchAll)
end

function PCMentorShipData:RequestFindApprenticeList(opts)
	--徒弟列表
	local searchAll = opts or "*"
	ssrMessage:sendmsgEx("MentorShip", "getApprenticeList",searchAll)
end

function PCMentorShipData:ApplyMentor(data)
	--申请拜师
	ssrMessage:sendmsgEx("MentorShip", "ApplyMentor",data)
end

function PCMentorShipData:ApplyApprentice(data)
	--申请收徒
	ssrMessage:sendmsgEx("MentorShip", "ApplyApprentice",data)
end

function PCMentorShipData:GetApplyList(mode)
	--申请列表  1 成为我的徒弟是申请列表 2 成为我的师傅的列表
	ssrMessage:sendmsgEx("MentorShip", "GetApplyList",mode)
end
--我的师徒关系
function PCMentorShipData:GetMyRelation()
	ssrMessage:sendmsgEx("MentorShip", "GetMyRelation")
end
--我的所有技能id
function PCMentorShipData:getMySkillList()
	ssrMessage:sendmsgEx("MentorShip", "getMySkillList")
end
-- 师徒玩法
function PCMentorShipData:ReqStatus()
	self:NetSend(self.op.GET_STATUS, 0, 0, nil)
end
function PCMentorShipData:ReqTasks(partnerId)
	self:NetSend(self.op.GET_TASKS, tonumber(partnerId) or 0, 0, nil)
end
function PCMentorShipData:Claim(partnerId, taskId, tier)
	local opt = self:JsonEncode({ tier = tostring(tier or "normal") })
	self:NetSend(self.op.CLAIM, tonumber(partnerId) or 0, tonumber(taskId) or 0, opt)
end
function PCMentorShipData:Graduate(partnerId)
	self:NetSend(self.op.GRADUATE, tonumber(partnerId) or 0, 0, nil)
end

-- 事件派发
function PCMentorShipData:FireFindMentorUpdate(payload)
	SL:onLUAEvent(self.events.FindMentorUpdate, payload)
end
function PCMentorShipData:FireFindApprenticeUpdate(payload)
	SL:onLUAEvent(self.events.findApprenticeUpdate, payload)
end

----------------------------------------------------------------
-- 通用
----------------------------------------------------------------
function PCMentorShipData:ShowTips(msg)
	SL:ShowSystemTips(tostring(msg or ""))
end
function PCMentorShipData:JsonDecode(s)
	return SL:JsonDecode(s)
end
function PCMentorShipData:JsonEncode(t)
	return SL:JsonEncode(t or {})
end

return PCMentorShipData

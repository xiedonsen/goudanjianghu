local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local RankPanel = class("RankPanel", BaseFGUILayout)
local RankRewardCfg = SL:RequireFile("game_config/cfgcsv/RankRewardCfg")
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

local ALL_DATA = {
	[1] = {id = 0, name = "全部"}
}

local CAMP_DATA = {
	[1] = {id = 1, name = "正派", camp = 1},
	[2] = {id = 2, name = "邪派", camp = 2}
}

local JOB_DATA = {
	[1] = {id = 1, name = "刀客", job = 5},
	[2] = {id = 2, name = "剑客", job = 6},
	[3] = {id = 3, name = "枪客", job = 2},
	[4] = {id = 4, name = "弓手", job = 1},
	[5] = {id = 5, name = "医生", job = 4},
}

local RANK_INFO = {
	[1] = {id = 1, name = "玩家名称", key = "Name"},
	[2] = {id = 2, name = "行会名称", key = "GuildName"},
	[3] = {id = 3, name = "排行奖励", key = "RankReward"},
}

local VIEW_INDEX = 4
local LUA_EVENT_RANK_REWARD_SNAP = "LUA_EVENT_RANK_REWARD_SNAP"

local SKIP_CUS_VAR_NAMES = {
	["在线明细"] = true,
	["在线状态"] = true,
}

-- podium layout: graph pivot bottom-center, feet on block top
local STAGE_MODEL_CFG = {
	[1] = { scale = 0.60, posY = -0.18 },
	[2] = { scale = 0.52, posY = -0.14 },
	[3] = { scale = 0.52, posY = -0.14 },
}

local STAGE_IDLE_ANIM = (global.MMO and global.MMO.ANIM_IDLE) or "Idle"

local STAGE_UI_KEYS = {
	"img_rank_curtain",
	"img_rank_podium",
	"graph_model1",
	"graph_model2",
	"graph_model3",
	"text_top1_name",
	"text_top2_name",
	"text_top3_name",
}

local STAGE_LIST_LAYOUT = {
	expanded = {
		topY = 420,
		selfY = 620,
		bg2Y = 415,
		bg2H = 270,
	},
	collapsed = {
		topY = 162,
		selfY = 620,
		bg2Y = 158,
		bg2H = 527,
	},
}

local LIST_PANEL_X = 365
local LIST_PANEL_W = 785
local HEADER_RANK_X = 415
local HEADER_TITLE_X = 470
local HEADER_TITLE_W = 680
local HEADER_H = 50

local STAGE_TOGGLE_TEXT = {
	collapse = "我嫉妒他们",
	expand = "我想做榜一",
}

local STAGE_TOGGLE_POS = {
	x = 185,
	y = 626,
}

local STAGE_COLLAPSE_TAUNT = {
	rank1 = {
		"榜一也收？怕别人仰望你太久？",
		"第一名亲自把颁奖台藏起来，这低调有点奢侈。",
		"你在台上站得好好的，收起来是给榜二榜三留面子？",
	},
	rank23 = {
		"你不是榜一，当然会选择收起啦。",
		"站上领奖台了还要藏，是害羞还是嫌自己不够亮？",
		"第三名也配……哦你在台上，收起来是给后面的人腾视野？",
	},
	other = {
		"你不是榜一，当然会选择收起啦。",
		"榜一在台上站着，你选择一眼扫过去，可以的。",
		"颁奖台留给他们，你只看数据——懂行。",
		"眼不见为净？榜一可还在上面亮着呢。",
	},
	offboard = {
		"连榜都没上，收起倒是挺麻利。",
		"你不在榜上，颁奖台跟你也没关系——收吧收吧。",
		"榜上没你的名字，收起颁奖台比冲榜积极多了。",
	},
}

function RankPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
	self:BindHeaderNodes()
	FGUIFunction:SetCloseUIWhenClickOutside(self)
	self:InitData()
	self:InitEvent()
	FGUI:setOnClickEvent(self._ui.btn_close, function()
		self.super.Close(self)
	end)
end

function RankPanel:Enter()
	self:RegisterEvent()
	self._stageCollapsed = false
	self:ApplyStageLayout(false)
	SL:ComponentAttach(SLDefine.SUIComponentTable.Rank, self._ui.Node_attach)
	self:RequestRankRewardSnap()
end

function RankPanel:Exit()
	SL:ComponentDetach(SLDefine.SUIComponentTable.Rank)
	self:ClearStageModels()
	self._selectCamp = 0
	self._selectJob = 0
	self._selectUserID = nil
	self._index = 0
	self._myRankNum = nil
	self:RemoveEvent()
	self.super.Close(self)
end

function RankPanel:InitData()
	self._rankGroup = SL:GetValue("RANK_GROUP_LIST")
	self._selectGroupID = 1
	self._selectMenuID = 0
	self._selectUserID = nil
	self._rankList = {}
	self._rankConfig = {}
	self._rankTypeList = {}
	self._rankInfo = {}
	self._index = 0
	self._myRankNum = nil
	self._stageModelMap = {}
	self._stageTopUserIds = nil
	self._stageQueryGen = 0
	self._stageQueryQueue = {}
	self._stageQueryCurrent = nil
	self._stageQuerying = false
	self._blockRankRowClick = false
	self._stageCollapsed = false
	self._selectMenuIdx = 1
	self._rankRewardSnap = nil
end

function RankPanel:InitEvent()
	FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Exit))
	if self._ui.btn_help then
		FGUI:setOnClickEvent(self._ui.btn_help, function()
			FGUI:Open("A_TipRoleDie", "GameIntroPanl", { tab = 8 }, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
		end)
	end
	FGUI:setOnClickEvent(self._ui.btn_arrow, handler(self, self.OnClickBtnArrow))
	FGUI:GList_itemRenderer(self._ui.tree_list, handler(self, self.RenderLeftList))
	FGUI:GList_setNumItems(self._ui.tree_list, #self._rankGroup[1])
	self:SelectMenu(1)
	self:SelectType()

	for i = 1, #ALL_DATA do
		table.insert(self._rankTypeList, ALL_DATA[i])
	end
	FGUI:GList_itemRenderer(self._ui.list_type, handler(self, self.ItemRendererType))
	FGUI:GList_addOnClickItemEvent(self._ui.list_type, handler(self, self.OnClickItemType))
	FGUI:GList_setNumItems(self._ui.list_type, #self._rankTypeList)
	FGUI:GList_setSelectedIndex(self._ui.list_type, 0)

	FGUI:GList_itemRenderer(self._ui.list_title, handler(self, self.ItemRendererTitle))
	FGUI:GList_setNumItems(self._ui.list_title, #self._rankInfo)

	FGUI:GList_setVirtual(self._ui.list_rank)
	FGUI:GList_itemRenderer(self._ui.list_rank, handler(self, self.ItemRendererRank))
	FGUI:GList_addOnClickItemEvent(self._ui.list_rank, handler(self, self.OnClickItemRank))
	if self._ui.btn_stage_toggle then
		FGUI:setOnClickEvent(self._ui.btn_stage_toggle, handler(self, self.OnClickStageToggle))
	end
end

function RankPanel:PickRandomTaunt(pool)
	if not pool or #pool == 0 then
		return ""
	end
	return pool[math.random(1, #pool)]
end

function RankPanel:GetStageCollapseTaunt()
	if not self._myRankNum then
		return self:PickRandomTaunt(STAGE_COLLAPSE_TAUNT.offboard)
	end
	if self._myRankNum == 1 then
		return self:PickRandomTaunt(STAGE_COLLAPSE_TAUNT.rank1)
	end
	if self._myRankNum == 2 or self._myRankNum == 3 then
		return self:PickRandomTaunt(STAGE_COLLAPSE_TAUNT.rank23)
	end
	return self:PickRandomTaunt(STAGE_COLLAPSE_TAUNT.other)
end

function RankPanel:SafeSetVisible(node, visible)
	if not node then
		return
	end
	pcall(function()
		FGUI:setVisible(node, visible)
	end)
end

function RankPanel:BindHeaderNodes()
	self._headerBg = self._ui.bg4 or FGUI:GetChild(self.component, "bg4")
	self._headerRankText = self._ui.text_info_rank or FGUI:GetChild(self.component, "text_info_rank")
	self._headerTitleList = self._ui.list_title or FGUI:GetChild(self.component, "list_title")
end

function RankPanel:ApplyHeaderLayout(topY)
	if self._headerBg then
		FGUI:setPosition(self._headerBg, LIST_PANEL_X, topY)
		FGUI:setSize(self._headerBg, LIST_PANEL_W, HEADER_H)
	end
	if self._headerRankText then
		FGUI:setPosition(self._headerRankText, HEADER_RANK_X, topY + 25)
	end
	if self._headerTitleList then
		FGUI:setPosition(self._headerTitleList, HEADER_TITLE_X, topY)
		FGUI:setSize(self._headerTitleList, HEADER_TITLE_W, HEADER_H)
	end
end

function RankPanel:ApplyRankListBlockLayout(topY, selfY)
	local listY = topY + HEADER_H
	local listH = selfY - listY

	self:ApplyHeaderLayout(topY)

	if self._ui.list_rank then
		FGUI:setPosition(self._ui.list_rank, LIST_PANEL_X, listY)
		FGUI:setSize(self._ui.list_rank, LIST_PANEL_W, listH)
	end

	self:RaiseHeaderLayer()
end

function RankPanel:RaiseHeaderLayer()
	if not self.component then
		return
	end
	local childCount = FGUI:GetChildCount(self.component)
	if not childCount or childCount <= 0 then
		return
	end
	local topIndex = childCount - 1
	local nodes = {self._headerBg, self._headerRankText, self._headerTitleList}
	for i = 1, #nodes do
		if nodes[i] then
			pcall(function()
				FGUI:SetChildIndex(self.component, nodes[i], topIndex)
			end)
		end
	end
end

function RankPanel:ResetRankListScroll()
	if not self._ui.list_rank then
		return
	end
	local scrollPane = FGUI:GetScrollPane(self._ui.list_rank)
	if scrollPane then
		FGUI:ScrollPane_scrollTop(scrollPane, false)
	end
	FGUI:GList_scrollToView(self._ui.list_rank, 0, false, true)
	FGUI:GList_refreshVirtualList(self._ui.list_rank)
end

function RankPanel:ApplyStageTogglePosition()
	if not self._ui.btn_stage_toggle then
		return
	end
	FGUI:setPosition(self._ui.btn_stage_toggle, STAGE_TOGGLE_POS.x, STAGE_TOGGLE_POS.y)
end

function RankPanel:SetStageToggleText(text)
	if not self._ui.btn_stage_toggle then
		return
	end
	local textNormal = FGUI:GetChild(self._ui.btn_stage_toggle, "text_n")
	local textSelect = FGUI:GetChild(self._ui.btn_stage_toggle, "text_s")
	if textNormal then
		FGUI:GTextField_setText(textNormal, text)
	end
	if textSelect then
		FGUI:GTextField_setText(textSelect, text)
	end
end

function RankPanel:ApplyStageLayout(collapsed)
	local cfg = collapsed and STAGE_LIST_LAYOUT.collapsed or STAGE_LIST_LAYOUT.expanded

	for i = 1, #STAGE_UI_KEYS do
		self:SafeSetVisible(self._ui[STAGE_UI_KEYS[i]], not collapsed)
	end

	self:ApplyRankListBlockLayout(cfg.topY, cfg.selfY)
	self:ApplyStageTogglePosition()

	if self._ui.panel_self then
		FGUI:setPosition(self._ui.panel_self, LIST_PANEL_X, cfg.selfY)
	end
	if self._ui.btn_arrow and FGUI:getVisible(self._ui.btn_arrow) then
		local listY = cfg.topY + HEADER_H
		FGUI:setPosition(self._ui.btn_arrow, 1115, listY)
		FGUI:setSize(self._ui.btn_arrow, 35, 145)
	end
	if self._ui.bg2 then
		FGUI:setPosition(self._ui.bg2, 360, cfg.bg2Y)
		FGUI:setSize(self._ui.bg2, 795, cfg.bg2H)
	end
	self:SetStageToggleText(collapsed and STAGE_TOGGLE_TEXT.expand or STAGE_TOGGLE_TEXT.collapse)
	self:ResetRankListScroll()

	self._stageCollapsed = collapsed
end

function RankPanel:OnClickStageToggle()
	if self._stageCollapsed then
		self:ApplyStageLayout(false)
		if self._rankList and #self._rankList > 0 then
			if self._stageModelMap and next(self._stageModelMap) then
				self:ResumeStageModelsIdle()
			else
				self:RefreshStageModels()
			end
		end
		return
	end

	local taunt = self:GetStageCollapseTaunt()
	if taunt and taunt ~= "" then
		SL:ShowSystemTips(taunt)
	end
	self:ApplyStageLayout(true)
end

function RankPanel:RequestRankRewardSnap()
	SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode({
		msgid = "RankReward",
		action = "querySnap",
	}))
end

function RankPanel:OnRankRewardSnap(data)
	self._rankRewardSnap = data
	self:RefreshSnapHint()
	self:ShowMyRank()
end

function RankPanel:BuildSnapBoardKey()
	return string.format("%s#%s#%s",
		tostring(self._selectMenuID or 0),
		tostring(self._selectCamp or 0),
		tostring(self._selectJob or 0))
end
-- 当前实时榜名次(仅当前选中的榜+筛选)：1~3 或 0
function RankPanel:GetMyRealtimeRankPos()
	if not self._myRankNum then
		return 0
	end
	if self._myRankNum >= 1 and self._myRankNum <= 3 then
		return self._myRankNum
	end
	return 0
end

-- tentative=暂定(实时)  confirmed=已定榜待发奖  nil=快照未加载
function RankPanel:GetRankRewardPhase()
	local snap = self._rankRewardSnap
	if not snap then
		return nil
	end
	local snapDate = snap.snapDate or ""
	if snapDate == "" then
		return "tentative"
	end
	local mailDoneDate = snap.mailDoneDate or ""
	if mailDoneDate == snapDate then
		return "tentative"
	end
	return "confirmed"
end

-- 查自己在昨日快照中的名次：1~3=榜1~榜3，0=未进前三，nil=快照未加载
function RankPanel:GetMySnapRankPos()
	local snap = self._rankRewardSnap
	if not snap or not snap.boards then
		return nil
	end
	local board = snap.boards[self:BuildSnapBoardKey()]
	if not board or not board.ranks then
		return 0
	end
	local myUid = tostring(SL:GetValue("USER_ID") or "")
	for i = 1, #board.ranks do
		local row = board.ranks[i]
		if row and tostring(row.uid) == myUid then
			return tonumber(row.pos) or i
		end
	end
	return 0
end

-- 道具榜底部：按快照名次出固定文案
function RankPanel:GetMySnapRankHintText()
	local phase = self:GetRankRewardPhase()
	if phase == nil then
		return "定榜加载中..."
	end

	local pos = 0
	if phase == "confirmed" then
		pos = self:GetMySnapRankPos() or 0
		if pos >= 1 and pos <= 3 then
			return "榜" .. tostring(pos)
		end
		return "未进前三"
	end

	pos = self:GetMyRealtimeRankPos()
	if pos >= 1 and pos <= 3 then
		return "暂定榜" .. tostring(pos)
	end
	return "未进前三"
end

function RankPanel:GetCurrentRankBoardName()
	local config = SL:GetValue("RANK_CONFIG_BY_ID", self._selectMenuID)
	return (config and config.Name) or "排行榜"
end

function RankPanel:BuildSnapHintText()
	local snap = self._rankRewardSnap
	if not snap or not snap.boards then
		return "昨日定榜信息加载中..."
	end
	local board = snap.boards[self:BuildSnapBoardKey()]
	if not board or not board.ranks then
		return string.format("昨日%s暂无定榜数据", self:GetCurrentRankBoardName())
	end
	local parts = {}
	for i = 1, 3 do
		local row = board.ranks[i]
		if row and row.name and row.name ~= "" then
			table.insert(parts, string.format("第%d %s", i, row.name))
		end
	end
	if #parts == 0 then
		return "昨日定榜暂无前三记录"
	end
	return string.format("昨日定榜(23:59)：%s | 今日6:00邮件发奖", table.concat(parts, "  "))
end

function RankPanel:RefreshSnapHint()
	local hintNode = self._ui.text_snap_hint or FGUI:GetChild(self.component, "text_snap_hint")
	if not hintNode then
		return
	end
	if not RankRewardCfg.isAutoMailRank(self._selectMenuID) then
		FGUI:setVisible(hintNode, false)
		return
	end
	FGUI:setVisible(hintNode, true)
	FGUI:GTextField_setText(hintNode, self:BuildSnapHintText())
end

function RankPanel:ClearRewardIconRoot(iconRoot)
	if not iconRoot then
		return
	end
	local count = FGUI:GetChildCount(iconRoot)
	if not count or count <= 0 then
		return
	end
	while count > 0 do
		FGUI:RemoveChildAt(iconRoot, 0, true)
		count = FGUI:GetChildCount(iconRoot) or 0
	end
end

function RankPanel:RenderRankRewardPreview(colItem, rankPos)
	local textValue = FGUI:GetChild(colItem, "text_value")
	local btnReward = FGUI:GetChild(colItem, "btn_reward")
	local iconRoot = FGUI:GetChild(colItem, "item_icon_root")
	if btnReward then
		FGUI:setVisible(btnReward, false)
		FGUI:setOnClickEvent(btnReward, nil)
	end
	self:ClearRewardIconRoot(iconRoot)

	if not rankPos or rankPos > 3 then
		if iconRoot then
			FGUI:setVisible(iconRoot, false)
		end
		if textValue then
			FGUI:setVisible(textValue, true)
			FGUI:GTextField_setText(textValue, "-")
		end
		return
	end

	local reward = RankRewardCfg.getFirstReward(self._selectMenuID, rankPos)
	if not reward then
		if iconRoot then
			FGUI:setVisible(iconRoot, false)
		end
		if textValue then
			FGUI:setVisible(textValue, true)
			FGUI:GTextField_setText(textValue, "-")
		end
		return
	end

	if reward.type == "buff" then
		if iconRoot then
			FGUI:setVisible(iconRoot, false)
		end
		if textValue then
			FGUI:setVisible(textValue, true)
			FGUI:GTextField_setText(textValue, RankRewardCfg.getShowText(self._selectMenuID, rankPos))
		end
		return
	end

	if iconRoot and reward.itemId then
		FGUI:setVisible(iconRoot, true)
		if textValue then
			FGUI:setVisible(textValue, false)
		end
		local itemData = SL:GetValue("ITEM_DATA", reward.itemId)
		if itemData then
			ItemUtil:ItemShow_Create(itemData, iconRoot, {
				hideTip = false,
				itemTipData = itemData,
				clickCallback = function(context)
					FGUI:EventContext_stopPropagation(context)
					self._blockRankRowClick = true
				end,
				doubleClickCallback = false,
				bgVisible = true,
				OverLap = reward.count or 1,
			})
		end
		return
	end

	if textValue then
		FGUI:setVisible(textValue, true)
		FGUI:GTextField_setText(textValue, RankRewardCfg.getShowText(self._selectMenuID, rankPos))
	end
end

function RankPanel:RenderMyRankRewardHint(colItem)
	local textValue = FGUI:GetChild(colItem, "text_value")
	local btnReward = FGUI:GetChild(colItem, "btn_reward")
	local iconRoot = FGUI:GetChild(colItem, "item_icon_root")
	self:ClearRewardIconRoot(iconRoot)
	if iconRoot then
		FGUI:setVisible(iconRoot, false)
	end

	local function showTextOnly(txt)
		if btnReward then
			FGUI:setVisible(btnReward, false)
			FGUI:setOnClickEvent(btnReward, nil)
		end
		if textValue then
			FGUI:setVisible(textValue, true)
			FGUI:GTextField_setText(textValue, txt)
		end
	end

	if RankRewardCfg.isAutoMailRank(self._selectMenuID) then
		showTextOnly(self:GetMySnapRankHintText())
		return
	end

	if not self._myRankNum then
		showTextOnly("未上榜")
		return
	end
	if self._myRankNum < 1 or self._myRankNum > 3 then
		showTextOnly("未进前三")
		return
	end
	showTextOnly(RankRewardCfg.getShowText(self._selectMenuID, self._myRankNum) or "-")
end

function RankPanel:ResumeStageModelsIdle()
	if self._stageCollapsed or not self._stageModelMap then
		return
	end
	for _, info in pairs(self._stageModelMap) do
		if info.fguiModel and info.modelIndex then
			FGUI:UIModel_playAnimation(info.fguiModel, info.modelIndex, STAGE_IDLE_ANIM, nil, 0)
		end
	end
end

function RankPanel:GetStageTopUserIds()
	local ids = {}
	for i = 1, 3 do
		local data = self._rankList[i]
		if data and data.UserID then
			ids[i] = tonumber(data.UserID)
		end
	end
	return ids
end

function RankPanel:IsSameStageTopUserIds(newIds)
	if not self._stageTopUserIds or not self._stageModelMap then
		return false
	end
	for i = 1, 3 do
		if (self._stageTopUserIds[i] or 0) ~= (newIds[i] or 0) then
			return false
		end
	end
	if self._stageModelMap and next(self._stageModelMap) then
		return true
	end
	if self._stageQuerying then
		return true
	end
	if self._stageQueryQueue and #self._stageQueryQueue > 0 then
		return true
	end
	return false
end

function RankPanel:ClearStageModels()
	if self._stageModelMap then
		for _, info in pairs(self._stageModelMap) do
			if info.graph then
				self:UIModel_Unbind(info.graph)
			end
		end
	end
	self._stageModelMap = {}
	self._stageTopUserIds = nil
	self._stageQueryQueue = {}
	self._stageQueryCurrent = nil
	self._stageQuerying = false
	self._stageQueryGen = (self._stageQueryGen or 0) + 1
end

function RankPanel:BindStageModel(graph, rank)
	if not graph then
		return
	end
	if self._stageModelMap[rank] and self._stageModelMap[rank].graph then
		self:UIModel_Unbind(self._stageModelMap[rank].graph)
	end

	local lookSex = SL:GetValue("L.M.SEX")
	local lookJob = SL:GetValue("L.M.JOB")
	local faceId = nil
	local classConfig = SL:GetValue("ROLE_CLASS_CONFIG", lookJob)
	if classConfig then
		faceId = FGUIFunction:GetFaceIDBySex(lookSex, classConfig)
	end

	local modelData = SL:GetValue("L.M.PLAYER_MODEL")
	if not modelData then
		return
	end

	local fguiModel = self:UIModel_Bind(graph)
	if not fguiModel then
		return
	end

	local extData = {}
	extData.sex = lookSex
	extData.job = lookJob
	extData.bodyId = modelData.bodyId
	extData.helmetId = modelData.headId
	extData.weaponId = modelData.rWeapon
	extData.wingId = modelData.wingId or 0
	extData.faceId = faceId
	extData.helmetColor = modelData.helmetColor or 0

	local cfg = STAGE_MODEL_CFG[rank] or STAGE_MODEL_CFG[3]
	local scale = cfg.scale
	local modelIndex = FGUI:UIModel_addCharacterModel(
		fguiModel,
		extData,
		Vector3.New(0, cfg.posY, 0),
		nil,
		Vector3.one * scale
	)
	FGUI:UIModel_setObjectEulerAngles(fguiModel, modelIndex, 0, 180, 0)
	self._stageModelMap[rank] = {graph = graph, fguiModel = fguiModel, modelIndex = modelIndex, idleReady = false}
	FGUI:UIModel_setModelCallback(fguiModel, function(midx)
		local info = self._stageModelMap[rank]
		if not info or info.idleReady then
			return
		end
		info.modelIndex = midx
		info.idleReady = true
		FGUI:UIModel_playAnimation(fguiModel, midx, STAGE_IDLE_ANIM, nil, 0)
	end)
end

function RankPanel:QueryNextStageModel()
	if not self._stageQueryQueue or #self._stageQueryQueue == 0 then
		self._stageQuerying = false
		self._stageQueryCurrent = nil
		return
	end

	self._stageQuerying = true
	self._stageQueryCurrent = table.remove(self._stageQueryQueue, 1)
	if self._stageQueryCurrent then
		self._stageQueryCurrent.gen = self._stageQueryGen
	end
	if self._stageQueryCurrent and self._stageQueryCurrent.userId then
		SL:RequestLookPlayer(self._stageQueryCurrent.userId, true, 666)
	else
		self:QueryNextStageModel()
	end
end

function RankPanel:RefreshStageModels()
	local newIds = self:GetStageTopUserIds()
	if self:IsSameStageTopUserIds(newIds) then
		return
	end

	self._stageTopUserIds = newIds
	self:ClearStageModels()
	self._stageTopUserIds = newIds

	local graphList = {
		[1] = self._ui.graph_model1,
		[2] = self._ui.graph_model2,
		[3] = self._ui.graph_model3,
	}

	for i = 1, 3 do
		local data = self._rankList[i]
		local graph = graphList[i]
		if data and graph and data.UserID then
			table.insert(self._stageQueryQueue, {
				rank = i,
				userId = tonumber(data.UserID),
				graph = graph,
			})
		end
	end

	self:QueryNextStageModel()
end

function RankPanel:OnStageLookPlayerInfo()
	if not self._stageQuerying or not self._stageQueryCurrent then
		return
	end
	if self._stageQueryCurrent.gen ~= self._stageQueryGen then
		return
	end

	local current = self._stageQueryCurrent
	self._stageQueryCurrent = nil
	self:BindStageModel(current.graph, current.rank)
	self:QueryNextStageModel()
end

function RankPanel:RefreshTopStage()
	local topNames = {
		[1] = self._ui.text_top1_name,
		[2] = self._ui.text_top2_name,
		[3] = self._ui.text_top3_name,
	}
	for i = 1, 3 do
		local textNode = topNames[i]
		if textNode then
			local data = self._rankList[i]
			FGUI:GTextField_setText(textNode, data and data.Name or "")
		end
	end
end

function RankPanel:RenderLeftList(idx, item)
	local menu = self._rankGroup[1][idx + 1]
	local text_normal = FGUI:GetChild(item, "text_n")
	local text_select = FGUI:GetChild(item, "text_s")
	FGUI:GTextField_setText(text_normal, menu.Name)
	FGUI:GTextField_setText(text_select, menu.Name)
	FGUI:GButton_setSelected(item, (self._selectMenuIdx or 1) == (idx + 1))
	FGUI:setOnClickEvent(item, function()
		self:SelectMenu(idx + 1)
		self:SelectType()
	end)
end

function RankPanel:SelectMenu(selectIdx)
	self._selectUserID = nil
	self._selectMenuIdx = selectIdx
	self._selectMenuID = self._rankGroup[self._selectGroupID][selectIdx].nId
	local childrenBtn = FGUI:GetChildren(self._ui.tree_list)
	for i = 1, #childrenBtn do
		FGUI:GButton_setSelected(childrenBtn[i], selectIdx == i)
	end
end

function RankPanel:SelectType()
	self:RefreshTypeList()
	self:RefreshTextTitleList()
end

function RankPanel:RefreshTypeList()
	FGUI:GList_setNumItems(self._ui.list_type, 0)
	if not self._selectGroupID or not self._selectMenuID then
		return
	end

	self._rankConfig = SL:GetValue("RANK_CONFIG_BY_ID", self._selectMenuID)
	if not self._rankConfig then
		return
	end

	table.clear(self._rankTypeList)
	for i = 1, #ALL_DATA do
		table.insert(self._rankTypeList, ALL_DATA[i])
	end
	if self._rankConfig.Camp == 1 then
		for i = 1, #CAMP_DATA do
			table.insert(self._rankTypeList, CAMP_DATA[i])
		end
	end
	if self._rankConfig.AllJob == 1 then
		for i = 1, #JOB_DATA do
			table.insert(self._rankTypeList, JOB_DATA[i])
		end
	end

	FGUI:GList_setNumItems(self._ui.list_type, #self._rankTypeList)
	FGUI:GList_setSelectedIndex(self._ui.list_type, 0)
	SL:RequestRankListByRankID(self._selectMenuID, 0, 0)
	self:RequestRankRewardSnap()
	self:RefreshSnapHint()
end

function RankPanel:ItemRendererType(idx, item)
	local index = idx + 1
	local data = self._rankTypeList[index]
	if not data then
		return
	end
	local text_normal = FGUI:GetChild(item, "text_normal")
	local text_select = FGUI:GetChild(item, "text_select")
	FGUI:GTextField_setText(text_normal, data.name)
	FGUI:GTextField_setText(text_select, data.name)
end

function RankPanel:OnClickItemType(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)
	local idx = FGUI:GList_getSelectedIndex(self._ui.list_type)
	FGUI:GList_setSelectedIndex(self._ui.list_type, idx)

	local index = idx + 1
	local data = self._rankTypeList[index]
	if not data then
		return
	end

	self._selectCamp = 0
	self._selectJob = 0
	if data.camp then
		self._selectCamp = data.camp
	end
	if data.job then
		self._selectJob = data.job
	end
	SL:RequestRankListByRankID(self._selectMenuID, self._selectCamp, self._selectJob)
	self:RequestRankRewardSnap()
	self:RefreshSnapHint()
end

function RankPanel:RefreshTextTitleList()
	if not self._selectGroupID or not self._selectMenuID then
		return
	end

	local config = SL:GetValue("RANK_CONFIG_BY_ID", self._selectMenuID)
	if not config then
		return
	end

	table.clear(self._rankInfo)
	if config.PlayerName == 1 then
		table.insert(self._rankInfo, RANK_INFO[1])
	end
	if config.ValueName then
		table.insert(self._rankInfo, {id = 2, name = config.ValueName, key = "ValueName"})
	end
	if config.GuildNames == 1 then
		table.insert(self._rankInfo, RANK_INFO[2])
	end
	if RankRewardCfg.hasAnyReward(self._selectMenuID) then
		table.insert(self._rankInfo, RANK_INFO[3])
	end
	if config.AddCusVarName then
		local nameList = string.split(config.AddCusVarName, "#")
		for i = 1, #nameList do
			if not SKIP_CUS_VAR_NAMES[nameList[i]] then
				table.insert(self._rankInfo, {id = i, name = nameList[i], key = "Param" .. i})
			end
		end
	end

	FGUI:GList_setNumItems(self._ui.list_title, #self._rankInfo)
	self._index = 0
	FGUI:setRotation(self._ui.btn_arrow, 0)
	FGUI:stopAllActions(self._ui.btn_arrow)
	if #self._rankInfo > VIEW_INDEX then
		FGUI:setVisible(self._ui.btn_arrow, true)
		FGUI:runAction(self._ui.btn_arrow, FGUI:ActionBlink(1, 3))
	else
		FGUI:setVisible(self._ui.btn_arrow, false)
	end
	self:RefreshSnapHint()
end

function RankPanel:ItemRendererTitle(idx, item)
	local index = idx + 1
	local data = self._rankInfo[index]
	if not data then
		return
	end
	local text_value = FGUI:GetChild(item, "text_value")
	FGUI:GTextField_setText(text_value, data.name)
end

function RankPanel:OnResponseRankData(menuID)
	if self._selectMenuID ~= menuID then
		return
	end

	table.clear(self._rankList)
	self._rankList = SL:GetValue("RANK_DATA_BY_RANK_ID", menuID) or {}
	FGUI:GList_setNumItems(self._ui.list_rank, #self._rankList)
	FGUI:GList_setSelectedIndex(self._ui.list_rank, 0)

	local rankData = self._rankList[1]
	if rankData then
		self._selectUserID = tonumber(rankData.UserID)
	end

	self:RefreshTopStage()
	if not self._stageCollapsed then
		self:RefreshStageModels()
	end
	self:ShowMyRank()
	self:ApplyStageLayout(self._stageCollapsed)
	self:RefreshSnapHint()
end

function RankPanel:ItemRendererRank(idx, item)
	local img_rank = FGUI:GetChild(item, "img_rank")
	local text_rank = FGUI:GetChild(item, "text_rank")
	local list_value = FGUI:GetChild(item, "list_value")
	local rank = idx + 1
	local data = self._rankList[rank]
	if not data then
		return
	end

	if rank <= 3 then
		FGUI:GTextField_setText(text_rank, "")
		FGUI:setVisible(img_rank, true)
		FGUI:GLoader_setUrl(img_rank, string.format("ui://Rank/rank_icon%s", rank))
	else
		FGUI:GTextField_setText(text_rank, rank)
		FGUI:setVisible(img_rank, false)
	end

	FGUI:GList_itemRenderer(list_value, function(colIdx, colItem)
		local index = colIdx + 1
		local colInfo = self._rankInfo[index]
		if not colInfo then
			return
		end
		local key = colInfo.key
		if key == "RankReward" then
			self:RenderRankRewardPreview(colItem, rank)
			return
		end

		local text_value = FGUI:GetChild(colItem, "text_value")
		local btn_reward = FGUI:GetChild(colItem, "btn_reward")
		if btn_reward then
			FGUI:setVisible(btn_reward, false)
		end
		if not text_value then
			return
		end
		FGUI:setVisible(text_value, true)
		if key == "Name" then
			FGUI:GTextField_setText(text_value, data.Name)
		elseif key == "ValueName" then
			FGUI:GTextField_setText(text_value, data.Value)
		elseif key == "GuildName" then
			FGUI:GTextField_setText(text_value, data.GuildName == "" and "-" or data.GuildName)
		elseif key == "Param1" then
			FGUI:GTextField_setText(text_value, data.Param1 == "" and "-" or data.Param1)
		elseif key == "Param2" then
			FGUI:GTextField_setText(text_value, data.Param2 == "" and "-" or data.Param2)
		elseif key == "Param3" then
			FGUI:GTextField_setText(text_value, data.Param3 == "" and "-" or data.Param3)
		end
	end)
	FGUI:GList_setNumItems(list_value, #self._rankInfo)
end

function RankPanel:OnClickItemRank(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)
	if self._blockRankRowClick then
		self._blockRankRowClick = false
		return
	end

	local selectIdx = FGUI:GList_getSelectedIndex(self._ui.list_rank) + 1
	local rankData = self._rankList[selectIdx]
	if not rankData then
		return
	end

	self._selectUserID = tonumber(rankData.UserID)
	local myUID = SL:GetValue("USER_ID")
	if self._selectUserID == myUID then
		return
	end

	FGUIFunction:RequestPlayerDataAndSetTipType({
		targetId = self._selectUserID,
		TipsType = SL:GetValue("DOCKTYPE_NENUM").Func_Player_Rank,
	})
end

function RankPanel:ShowMyRank()
	if not self._ui or not self._ui.text_myRank or not self._ui.list_self then
		return
	end
	local playerUserId = SL:GetValue("USER_ID")
	local myData = nil
	local rankList = SL:GetValue("RANK_DATA_BY_RANK_ID", self._selectMenuID) or {}
	for _, v in ipairs(rankList) do
		if playerUserId == tonumber(v.UserID) then
			myData = v
			break
		end
	end

	self._myRankNum = myData and tonumber(myData.Rank) or nil
	if not myData then
		FGUI:GTextField_setText(self._ui.text_myRank, GET_STRING(60007001))
		self._myRankNum = nil
		-- 道具榜：人虽不在实时榜上，底部仍要显示快照名次(未进前三/榜1~3)
		if RankRewardCfg.isAutoMailRank(self._selectMenuID) and #self._rankInfo > 0 then
			FGUI:GList_itemRenderer(self._ui.list_self, function(idx, item)
				local index = idx + 1
				local colInfo = self._rankInfo[index]
				if not colInfo then
					return
				end
				if colInfo.key == "RankReward" then
					self:RenderMyRankRewardHint(item)
					return
				end
				local text_value = FGUI:GetChild(item, "text_value")
				local btn_reward = FGUI:GetChild(item, "btn_reward")
				if btn_reward then
					FGUI:setVisible(btn_reward, false)
				end
				if text_value then
					FGUI:setVisible(text_value, true)
					FGUI:GTextField_setText(text_value, "-")
				end
			end)
			FGUI:GList_setNumItems(self._ui.list_self, #self._rankInfo)
		else
			FGUI:GList_setNumItems(self._ui.list_self, 0)
		end
		return
	end

	FGUI:GTextField_setText(self._ui.text_myRank, myData.Rank)
	FGUI:GList_itemRenderer(self._ui.list_self, function(idx, item)
		local index = idx + 1
		local colInfo = self._rankInfo[index]
		if not colInfo then
			return
		end
		local key = colInfo.key
		if key == "RankReward" then
			self:RenderMyRankRewardHint(item)
			return
		end

		local text_value = FGUI:GetChild(item, "text_value")
		local btn_reward = FGUI:GetChild(item, "btn_reward")
		if btn_reward then
			FGUI:setVisible(btn_reward, false)
		end
		if not text_value then
			return
		end
		FGUI:setVisible(text_value, true)
		if key == "Name" then
			FGUI:GTextField_setText(text_value, myData.Name)
		elseif key == "ValueName" then
			FGUI:GTextField_setText(text_value, myData.Value)
		elseif key == "GuildName" then
			FGUI:GTextField_setText(text_value, myData.GuildName == "" and "-" or myData.GuildName)
		elseif key == "Param1" then
			FGUI:GTextField_setText(text_value, myData.Param1 == "" and "-" or myData.Param1)
		elseif key == "Param2" then
			FGUI:GTextField_setText(text_value, myData.Param2 == "" and "-" or myData.Param2)
		elseif key == "Param3" then
			FGUI:GTextField_setText(text_value, myData.Param3 == "" and "-" or myData.Param3)
		end
	end)
	FGUI:GList_setNumItems(self._ui.list_self, #self._rankInfo)
end

function RankPanel:OnClickBtnArrow(context)
	local max_index = #self._rankInfo
	if max_index <= VIEW_INDEX then
		return
	end

	local rotation = FGUI:getRotation(context.sender)
	if rotation == 0 then
		self._index = self._index + VIEW_INDEX
		if self._index >= max_index - VIEW_INDEX then
			self._index = max_index - VIEW_INDEX
			FGUI:setRotation(context.sender, 180)
		end
	elseif rotation == 180 then
		self._index = self._index - VIEW_INDEX
		if self._index <= 0 then
			self._index = 0
			FGUI:setRotation(context.sender, 0)
		end
	end

	FGUI:GList_ScrollToView(self._ui.list_title, self._index, true, true)
	local children = FGUI:GetChildren(self._ui.list_rank)
	if children and next(children) then
		for i = 1, #children do
			local list_value = FGUI:GetChild(children[i], "list_value")
			FGUI:GList_ScrollToView(list_value, self._index, true, true)
		end
	end
	local myChildren = FGUI:GetChildren(self._ui.list_self)
	if myChildren and next(myChildren) then
		FGUI:GList_ScrollToView(self._ui.list_self, self._index, true, true)
	end
end

function RankPanel:RegisterEvent()
	SL:RegisterLUAEvent(LUA_EVENT_RANK_DATA_UPDATE, "RankPanel", handler(self, self.OnResponseRankData))
	SL:RegisterLUAEvent(LUA_EVENT_RESPONSE_LOOK_PLAYER_INFO, "RankPanel", handler(self, self.OnStageLookPlayerInfo))
	SL:RegisterLUAEvent(LUA_EVENT_RANK_REWARD_SNAP, "RankPanel", handler(self, self.OnRankRewardSnap))
end

function RankPanel:RemoveEvent()
	SL:UnRegisterLUAEvent(LUA_EVENT_RANK_DATA_UPDATE, "RankPanel")
	SL:UnRegisterLUAEvent(LUA_EVENT_RESPONSE_LOOK_PLAYER_INFO, "RankPanel")
	SL:UnRegisterLUAEvent(LUA_EVENT_RANK_REWARD_SNAP, "RankPanel")
end

return RankPanel

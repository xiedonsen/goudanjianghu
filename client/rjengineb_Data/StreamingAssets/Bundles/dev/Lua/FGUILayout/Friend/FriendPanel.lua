local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local FriendPanel = class("FriendPanel", BaseFGUILayout)

local PAGE_DATA = {
	[1] = {name = "私聊", page = 1, nothing = "暂无聊天对象"},
	[2] = {name = "好友", page = 2, nothing = "暂无好友"},
	[3] = {name = "宿敌", page = 3, nothing = "暂无宿敌"},
	[4] = {name = "黑名单", page = 4, nothing = "暂无黑名单"},
}

local AVATOR_DATA = {}
local xialvMainData = SL:RequireFile("FGUILayout/Marriage/xialvMainData").Get()

function FriendPanel:Create()
	self._ui = FGUI:ui_delegate(self.component)
    FGUIFunction:SetCloseUIWhenClickOutside(self)

	self:InitData()
	self:InitEvent()
    self:InitPage()
end 

function FriendPanel:Enter(pageData)
    self:RegisterEvent()
    SL:RequestRandomFriend()

    local page = FGUIDefine.FriendPage.Recent
    if type(pageData) == "number" then 
        page = pageData
    else 
        page = pageData.page 
        self._privateID = pageData.UserID
        self._targetID = pageData.UserID
        self._targetData = pageData.targetData
    end 
    self:SelectPage(page)

    xialvMainData:InitData()
    self:UpdateMarryBar()
    self._marryTokens = self._marryTokens or {}
    self._marryTokens.jieyuan = xialvMainData:Subscribe("jieyuan_info_update", handler(self, self.UpdateMarryBar))
    self._marryTokens.divorce = xialvMainData:Subscribe("divorce_agree", handler(self, self.UpdateMarryBar))
    self._marryTokens.uplevel = xialvMainData:Subscribe("uplevel_data", handler(self, self.UpdateMarryBar))

    SL:ComponentAttach(SLDefine.SUIComponentTable.Friend, self._ui.Node_attach)
    self:InitMarryBar()
end

function FriendPanel:Exit()
    SL:ComponentDetach(SLDefine.SUIComponentTable.Friend)

    self._targetID = nil
    self._targetData = nil
    self._initFriend = false
    self._initEnmey = false
    self._initBlack = false
    if self._marryTokens then
        for _, token in pairs(self._marryTokens) do
            xialvMainData:Unsubscribe(token)
        end
        self._marryTokens = nil
    end
	self:RemoveEvent()
end

function FriendPanel:Close()
    self.super.Close(self)
end

function FriendPanel:InitData()
    self._selPage = 1
    self._showList = nil
    self._targetID = nil
    self._targetData = nil
    self._messages = nil
    self._privateID = nil
    self.emojiCfgs = SL:GetValue("CHAT_EMOJI")

    self._initFriend = false
    self._initEnmey = false
    self._initBlack = false
end

function FriendPanel:InitEvent()
	FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))
    FGUI:setOnClickEvent(self._ui.btn_add, handler(self, self.OpenAddFriendUI))
    FGUI:setOnClickEvent(self._ui.btn_chat, handler(self, self.OnSendMessage))
    FGUI:setOnClickEvent(self._ui.btn_pos, handler(self, self.OnSendPostion))
    
    -- list friend
	FGUI:GList_itemRenderer(self._ui.list_friend, handler(self, self.OnRendererFriend))
    FGUI:GList_addOnClickItemEvent(self._ui.list_friend, handler(self, self.OnClickItemFriend))
    FGUI:GList_setSelectedIndex(self._ui.list_friend, -1)

    -- list chat 
    FGUI:GList_itemProvider(self._ui.list_chat, handler(self, self.OnProviderChat))
	FGUI:GList_itemRenderer(self._ui.list_chat, handler(self, self.OnRendererChat))
    FGUI:GList_setVirtual(self._ui.list_chat)

    -- list emoj
    local listEmoj = FGUI:GetChild(self._ui.btn_emoj, "list_emoj")
    if listEmoj then 
        FGUI:GList_itemRenderer(listEmoj, handler(self, self.OnRendererEmoj))
        FGUI:GList_addOnClickItemEvent(listEmoj, handler(self, self.OnClickItemEmoj))
        FGUI:GList_setNumItems(listEmoj, #self.emojiCfgs)
    end 
    self:InitMarryBar()
end

function FriendPanel:InitPage()
    FGUI:GList_itemRenderer(self._ui.list_page, handler(self, self.UpdatePageItemRenderer))
    FGUI:GList_addOnClickItemEvent(self._ui.list_page, handler(self, self.OnClickPage))
    FGUI:GList_setNumItems(self._ui.list_page, #PAGE_DATA)
end

function FriendPanel:UpdatePageItemRenderer(idx, item)
    local index = idx + 1
    local data = PAGE_DATA[index]
    if not data then 
        return 
    end 

    local text_normal = FGUI:GetChild(item, "text_normal")
    local text_select = FGUI:GetChild(item, "text_select")
    FGUI:GTextField_setText(text_normal, data.name)
    FGUI:GTextField_setText(text_select, data.name)
end

function FriendPanel:OnClickPage(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)

    local index = FGUI:GList_getSelectedIndex(self._ui.list_page) + 1
    self._targetID = nil
    self._targetData = nil
    self:SelectPage(index)
end

function FriendPanel:SelectPage(index)
	FGUI:GList_setSelectedIndex(self._ui.list_page, index - 1)
    FGUI:GList_setSelectedIndex(self._ui.list_friend, -1)

	self._selPage = index
    if self._selPage == FGUIDefine.FriendPage.Recent then 
        SL:RequestRecentList()
        self:UpdateList()
    elseif self._selPage == FGUIDefine.FriendPage.Friend then 
        if not self._initFriend then 
            SL:RequestFriendList()
            self._initFriend = true
        end
        self:UpdateList()
    elseif self._selPage == FGUIDefine.FriendPage.Enemy then  
        if not self._initEnmey then 
            SL:RequestEnemyList()
            self._initEnmey = true
        end
        self:UpdateList()
    elseif self._selPage == FGUIDefine.FriendPage.Black then  
        if not self._initBlack then 
            SL:RequestBlackList()
            self._initBlack = true
        end
        self:UpdateList()
    end 

    FGUI:setVisible(self._ui.panel_chat, self._selPage == FGUIDefine.FriendPage.Friend or self._selPage == FGUIDefine.FriendPage.Recent)
    FGUI:setVisible(self._ui.panel_history, self._selPage == FGUIDefine.FriendPage.Enemy or self._selPage == FGUIDefine.FriendPage.Black)
    self:SetChatTarget(self._privateID, self._targetData)
    self._privateID = nil
    self:UpdateMarryBar()
end

function FriendPanel:UpdateList()
    local list = nil
    if self._selPage == FGUIDefine.FriendPage.Recent then  
        list = SL:GetValue("FRIEND_RECENT_LIST") 
    elseif self._selPage == FGUIDefine.FriendPage.Friend then 
        list = SL:GetValue("FRIEND_LIST")
    elseif self._selPage == FGUIDefine.FriendPage.Enemy then  
        list = SL:GetValue("FRIEND_ENEMYLIST")
    elseif self._selPage == FGUIDefine.FriendPage.Black then  
        list = SL:GetValue("FRIEND_BLACKLIST")
    end 
    self._showList = list

    self:SetNothingVisible()
    self:UpdatePlayerOnline()
    FGUI:GList_setNumItems(self._ui.list_friend, #self._showList)
    self:UpdateMarryBar()
end

function FriendPanel:SetNothingVisible()
    local count = #self._showList
    FGUI:setVisible(self._ui.panel_nothing, count == 0)
    if count == 0 then 
        local sNothing = PAGE_DATA[self._selPage].nothing
        FGUI:GTextField_setText(self._ui.text_nothing, sNothing)
    end 
end

function FriendPanel:UpdatePlayerOnline()
    local total = #self._showList
    local online = 0
    for _, data in ipairs(self._showList) do 
        if data.Line and data.Line > 0 then 
            online = online + 1
        end 
    end 

    FGUI:GTextField_setText(self._ui.text_online, string.format(GET_STRING(40020020), online, total))
end

-- list friend
function FriendPanel:OnRendererFriend(idx, item)
    if not self._showList or not next(self._showList) then 
        return 
    end

    local index = idx + 1
    local data = self._showList[index]
    if not data then 
        return 
    end

    local myUserId = SL:GetMetaValue("USER_ID")
    if myUserId == data.UserID then 
        return 
    end 

    local ui_name = FGUI:GetChild(item, "text_name")
    FGUI:GTextField_setText(ui_name, FGUIFunction:GetServerName(data.UserName))

    local ui_level = FGUI:GetChild(item, "text_level")
    FGUI:GTextField_setText(ui_level, data.Level)

    local ui_job = FGUI:GetChild(item, "text_job")
    if data.Job and data.Job ~= 0 then
        FGUI:GTextField_setText(ui_job, GET_STRING(3000 + data.Job))
    else
        FGUI:GTextField_setText(ui_job, "")
    end

    local ui_guild = FGUI:GetChild(item, "text_guild")
    if data.GuildName and string.len(data.GuildName) > 0 then 
        FGUI:GTextField_setText(ui_guild, string.format(GET_STRING(40020021), data.GuildName))
    else 
        FGUI:GTextField_setText(ui_guild, GET_STRING(40020022))
    end
    
    local ui_state = FGUI:GetChild(item, "text_state")
    if data.Line then 
        if data.Line == 0 then 
            FGUI:GTextField_setText(ui_state, GET_STRING(40010022))
            FGUI:GTextField_setColor(ui_state, "#CCCCCC")
        elseif data.Line == 1 then
            FGUI:GTextField_setText(ui_state, GET_STRING(40010021))
            FGUI:GTextField_setColor(ui_state, "#76FF6F")
        else 
            local myOnline = SL:GetValue("SELECTED_LINE_ID")
            local showOnline = myOnline == data.Line and GET_STRING(40010021) or GET_STRING(40000011)..data.Line
            FGUI:GTextField_setText(ui_state, showOnline)
            FGUI:GTextField_setColor(ui_state, "#76FF6F")
        end 
    end

    local ui_avator = FGUI:GetChild(item, "avator")
	AVATOR_DATA.AvatarID = data.AvatarID
	AVATOR_DATA.Job = data.Job
	AVATOR_DATA.Sex = data.Sex
	AVATOR_DATA.FrameID = data.PhotoframeID
    FGUIFunction:SetCommonPlayerFrame(ui_avator, AVATOR_DATA)

    local btnInfo = FGUI:GetChild(item, "btn_info")
    FGUI:setOnClickEvent(btnInfo, handler(self, self.OnClickPlayerInfo))

    local btn_delete = FGUI:GetChild(item, "btn_delete")
    FGUI:setVisible(btn_delete, self._selPage == FGUIDefine.FriendPage.Recent)
    FGUI:setOnClickEvent(btn_delete, handler(self, self.OnClickDeleteChat))

    if (self._targetID and self._targetID == data.UserID) or (self._privateID and self._privateID == data.UserID) then 
        FGUI:GList_setSelectedIndex(self._ui.list_friend, idx)
    end 

    FGUI:SetIntData(item, idx)
end

function FriendPanel:OnClickPlayerInfo(context)
    local index = FGUI:GetIntData(context.sender.parent) + 1
    local data = self._showList[index]
    if not data then  
        return
    end

    if self._selPage == 1 then 
        data.TipsType  = SL:GetValue("DOCKTYPE_NENUM").Func_Friend_Recent
    elseif self._selPage == 2 then 
        data.TipsType  = SL:GetValue("DOCKTYPE_NENUM").Func_Friend
    elseif self._selPage == 3 then 
        data.TipsType  = SL:GetValue("DOCKTYPE_NENUM").Func_Archenemy
    elseif self._selPage == 4 then 
        data.TipsType  = SL:GetValue("DOCKTYPE_NENUM").Func_Friend_BlackList
    end 

    data.targetName = data.UserName
    data.targetId = data.UserID
    data.GuildName = data.GuildName or ""
    data.FrameID = data.PhotoframeID
    FGUIFunction:OpenFuncDockTips(data)
end

function FriendPanel:OnClickDeleteChat(context)
    local index = FGUI:GetIntData(context.sender.parent) + 1
    local data = self._showList[index]
    if not data then  
        return
    end

    SL:PrivateChatDelete(data.UserID)
    self:UpdateList()
    self:SetChatTarget(nil)
end

local targetData = {}
function FriendPanel:OnClickItemFriend(context)
	local idx = FGUI:GetChildIndex(self._ui.list_friend, context.data) 
    FGUI:GList_setSelectedIndex(self._ui.list_friend, idx)

    local index = idx + 1
    local data = self._showList[index]
    if not data then  
        return
    end 

    targetData.TargetName = data.UserName
    targetData.TargetLevel = data.Level
    targetData.TargetJob = data.Job
    targetData.TargetSex = data.Sex
    self:SetChatTarget(data.UserID, targetData, data)
end

function FriendPanel:SetChatTarget(targetId, targetData, data)
    if targetId ~= self._targetID then 
        self._targetID = targetId
        self._targetData = targetData
    end

    if self._selPage == FGUIDefine.FriendPage.Friend or self._selPage == FGUIDefine.FriendPage.Recent then 
        self:UpdateChatView()
    else 
        self:UpdateHistoryView(data)
    end
end

-- list chat
function FriendPanel:UpdateChatView()
    if self._targetID then 
        local maxChatCount = FGUI:GList_getNumItems(self._ui.list_chat)
        if maxChatCount > 100 then
            FGUI:GList_removeChildToPoolAt(self._ui.list_chat, 0)
        end
        self._messages = SL:GetValue("CHAT_PRIVATE_DATA", self._targetID)  
        FGUI:GList_setNumItems(self._ui.list_chat, #self._messages)

        local scrollPane = FGUI:GetScrollPane(self._ui.list_chat)
        FGUI:ScrollPane_scrollBottom(scrollPane, false)
    else 
        FGUI:GList_setNumItems(self._ui.list_chat, 0)
    end 
end

function FriendPanel:OnProviderChat(idx)
    if not self._messages or not next(self._messages) then 
        return 
    end

    local index = idx + 1
    local data = self._messages[index]
    if not data then 
        return 
    end

    local isSelf = SL:GetValue("USER_ID") == data.SendID
    if isSelf then
        return "ui://seywlb2rwmgrb"
    else
        return "ui://seywlb2rwmgr8"
    end
end

function FriendPanel:OnRendererChat(idx, item)
    if not self._messages or not next(self._messages) then 
        return 
    end

    local index = idx + 1
    local data = self._messages[index]
    if not data then 
        return 
    end

    local ui_name = FGUI:GetChild(item, "text_name")
    FGUI:GTextField_setText(ui_name, FGUIFunction:GetServerName(data.SendName))

    local ui_avator = FGUI:GetChild(item, "avator")
    local job = SL:GetValue("JOB")
    local sex = SL:GetValue("SEX")
    local isSelf = SL:GetValue("USER_ID") == data.SendID 
    if not isSelf then 
        job = data.Job
        sex = data.Sex
    end 

	AVATOR_DATA.AvatarID = data.AvatarID
	AVATOR_DATA.Job = job
	AVATOR_DATA.Sex = sex
	AVATOR_DATA.FrameID = data.PhotoframeID 
    FGUIFunction:SetCommonPlayerFrame(ui_avator, AVATOR_DATA)

    local ui_frame = FGUI:GetChild(item, "Image_chatFrame")
    local frameURL = FGUIFunction:GetChatFrameUrl(data.ChatBID)
    FGUI:GLoader_setUrl(ui_frame, frameURL, nil, true)

    local rich_msg = FGUI:GetChild(item, "rich_msg")
    if data.MT == SLDefine.CHAT_MSG_TYPE.Position then
		local mapData = data.Msg
        local mapName = mapData.mapName
    	local mapX = mapData.mapX
		local mapY = mapData.mapY
		local route = mapData.route or 1
		local posRGB = SL:GetColorByStyleId(218)
		local msg = string.format("[U][color=%s][url=][%s-%s %s,%s][/url][/color][/U]", posRGB, mapName, route, mapX, mapY)
		FGUI:GRichTextField_setText(rich_msg, msg)
		FGUI:GRichTextField_setOnLinkClickEvent(rich_msg, handler(self, self.OnClickPositionLink))
    else 
        FGUI:GRichTextField_setText(rich_msg, SL:ChatParser_Parse(data.Msg))
    end

    FGUI:SetIntData(item, idx)
end

function FriendPanel:UpdateHistoryView(data)
    if not data then 
        FGUI:GRichTextField_setText(self._ui("scroll_history", "rich_history"), "")
        return 
    end 

    if not self._targetID then 
        return 
    end 

    FGUI:GRichTextField_setText(self._ui("scroll_history", "rich_history"), data.Log)
end

function FriendPanel:OnClickPositionLink(context)
    if not self._targetID then 
        SL:ShowSystemTips(GET_STRING(40000110))
        return
    end

    local isBlack = SL:GetValue("SOCIAL_IS_BLACKLIST", self._targetID)
    if isBlack then 
        SL:ShowSystemTips(GET_STRING(40020003))
        return
    end 
    
    local index = FGUI:GetIntData(context.sender.parent) + 1
    local data = self._messages[index]
    if not data then 
        return 
    end
    
    local mapData = data.Msg
    local mapID = mapData.mapID
    local mapX = mapData.mapX
    local mapY = mapData.mapY
    SL:SetValue("BATTLE_AUTO_MOVE_BEGIN",  mapID, mapX, mapY)
end

-- list emoj
function FriendPanel:OnRendererEmoj(idx, item)
    local index = idx + 1
    local data = self.emojiCfgs[index]
    if not data then 
        return 
    end 

    local imgEmoj = FGUI:GetChild(item, "img_emoj")
    FGUI:GLoader_setUrl(imgEmoj, "ui://public/"..index)
end

function FriendPanel:OnClickItemEmoj(context)
    local listEmoj = FGUI:GetChild(self._ui.btn_emoj, "list_emoj")
    if listEmoj then 
        local idx = FGUI:GetChildIndex(listEmoj, context.data) 
        FGUI:GList_setSelectedIndex(listEmoj, idx)
        local index = idx + 1
        local eData = self.emojiCfgs[index]
        if eData then
            FGUI:GTextInput_replaceSelection(self._ui.input_chat,string.format("[%s]",eData.replace))
        end
    end
end

-- evnet
function FriendPanel:OnSendMessage(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)

    if not self._targetID then 
        SL:ShowSystemTips(GET_STRING(40000110))
        return
    end

    local isBlack = SL:GetValue("SOCIAL_IS_BLACKLIST", self._targetID)
    if isBlack then 
        SL:ShowSystemTips(GET_STRING(40020003))
        return
    end 

    local msg = FGUI:GTextField_getText(self._ui.input_chat)
    if #msg <= 0 then
        SL:ShowSystemTips(GET_STRING(40000103))
        return
    end
    FGUI:GTextField_setText(self._ui.input_chat, "")

    SL:RequestSendChatPriavteMsg(msg, self._targetID, self._targetData)
end

function FriendPanel:OnSendPostion(eventData)
	FGUI:delayTouchEnabled(eventData.sender, FGUIDefine.DelayClickTime)

    SL:RequestSendChatPosMsg(SLDefine.CHAT_CHANNEL.Private, self._targetID, self._targetData)
end

function FriendPanel:OpenAddFriendUI()
    FGUI:Open("Friend", "FriendApplyPanel", FGUIDefine.FriendOpreate.Add)
end

function FriendPanel:OnAddPrivateChatItem()
    self:UpdateChatView()
end

function FriendPanel:OnFriendListUpdate()
    if self._selPage == FGUIDefine.FriendPage.Friend then
        self:UpdateList()
        self:UpdateChatView()
    end
    if self._selPage == FGUIDefine.FriendPage.Friend
        or self._selPage == FGUIDefine.FriendPage.Recent then
        self:UpdateMarryBar()
    end
end

function FriendPanel:OnRecentListUpdate()
    if self._selPage ~= FGUIDefine.FriendPage.Recent then return end
    self:UpdateList()
    self:UpdateMarryBar()
end

function FriendPanel:OnBlackListUpdate()
    if self._selPage ~= FGUIDefine.FriendPage.Black then return end
    self:UpdateList()
end

function FriendPanel:OnEnemyListUpdate()
    if self._selPage ~= FGUIDefine.FriendPage.Enemy then return end
    self:UpdateList()
end

-----------------------------------注册事件--------------------------------------
function FriendPanel:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_CHAT_ADD_PRIVATE_ITEM, "FriendPanel", handler(self, self.OnAddPrivateChatItem))
    SL:RegisterLUAEvent(LUA_EVENT_FRIEND_LIST_UPDATE, "FriendPanel", handler(self, self.OnFriendListUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_RECENT_CHAT_LIST_UPDATE, "FriendPanel", handler(self, self.OnRecentListUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_BLACK_LIST_UPDATE, "FriendPanel", handler(self, self.OnBlackListUpdate))
    SL:RegisterLUAEvent(LUA_EVENT_ENEMY_LIST_UPDATE, "FriendPanel", handler(self, self.OnEnemyListUpdate))

end

function FriendPanel:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_CHAT_ADD_PRIVATE_ITEM, "FriendPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_FRIEND_LIST_UPDATE, "FriendPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_RECENT_CHAT_LIST_UPDATE, "FriendPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_BLACK_LIST_UPDATE, "FriendPanel")
    SL:UnRegisterLUAEvent(LUA_EVENT_ENEMY_LIST_UPDATE, "FriendPanel")
end
function FriendPanel:GetMarryNode(name)
    if not name then
        return nil
    end
    if self._ui and self._ui[name] then
        return self._ui[name]
    end
    if self.component then
        return FGUI:GetChild(self.component, name)
    end
    return nil
end

-- 与好友列表同一规则：Line==0 离线，Line>0 在线
function FriendPanel:IsFriendEntryOnline(data)
    if not data then
        return false
    end
    local line = tonumber(data.Line)
    if not line then
        return false
    end
    return line > 0
end

-- 在好友列表里找配偶（先 UserID，再角色名）
function FriendPanel:FindPartnerFriendEntry(partnerId, partnerName)
    local friendList = SL:GetValue("FRIEND_LIST") or {}
    local pid = tonumber(partnerId) or 0
    local pname = partnerName or ""
    local normPartner = (pname ~= "" and FGUIFunction:GetServerName(pname)) or ""
    for _, v in ipairs(friendList) do
        local vid = tonumber(v.UserID) or 0
        if pid > 0 and vid > 0 and pid == vid then
            return v
        end
        if pname ~= "" and v.UserName then
            local normName = FGUIFunction:GetServerName(v.UserName) or v.UserName
            if v.UserName == pname or normName == normPartner then
                return v
            end
        end
    end
    return nil
end

function FriendPanel:SetMarryAvatar(partnerId, info, isPlaceholder)
    local avator = self:GetMarryNode("avator_marry")
    if not avator then
        return
    end
    FGUI:setVisible(avator, true)
    local data = {
        Job = (info and info[5]) or SL:GetValue("JOB") or 1,
        Sex = (info and info[6]) or SL:GetValue("SEX") or 1,
        AvatarID = 0,
        FrameID = 0,
    }
    if isPlaceholder then
        -- 未婚占位：与主界面头像同源（MainPlayer / PCMainPlayer）
        data.Job = SL:GetValue("JOB") or 1
        data.Sex = SL:GetValue("SEX") or 1
        data.AvatarID = SL:GetValue("AVATAR") or 0
        data.FrameID = SL:GetValue("AVATAR_FRAME_DATA") or 0
    else
        local entry = self:FindPartnerFriendEntry(partnerId, info and info[2] or "")
        if entry then
            data.AvatarID = entry.AvatarID or 0
            data.FrameID = entry.PhotoframeID or 0
            data.Job = entry.Job or data.Job
            data.Sex = entry.Sex or data.Sex
        end
    end
    -- 传本地 data，避免和好友列表共用 AVATOR_DATA 表互相覆盖
    FGUIFunction:SetCommonPlayerFrame(avator, data)
end

function FriendPanel:OpenMarryPanel()
    xialvMainData:InitData()
    local partnerId = SL:GetValue("U", 47) or 0
    local marryType = SL:GetValue("U", 48) or 0
    local info = xialvMainData:GetMarryAllInfo() or {}
    if partnerId <= 0 and marryType <= 0 and (info[2] or "") == "" then
        SL:ShowSystemTips("请使用情侣单戒，输入对方名字结婚")
        return
    end
    FGUI:Open("Marriage", "xialvMain", {}, FGUI_LAYER.NORMAL, { destroyTime = 1 })
end

function FriendPanel:InitMarryBar()
    local openHandler = handler(self, self.OpenMarryPanel)
    local names = {"btn_marry_hit", "marry_bg"}
    for _, name in ipairs(names) do
        local node = self:GetMarryNode(name)
        if node then
            FGUI:setTouchEnabled(node, true)
            FGUI:setOnClickEvent(node, openHandler)
        end
    end
    -- 只关头像 loader 的触摸，避免挡住点击；不关 avator 本体，不影响显示
    local avator = self:GetMarryNode("avator_marry")
    if avator then
        local head = FGUI:GetChild(avator, "Image_head")
        if head then
            FGUI:setTouchEnabled(head, false)
        end
    end
    local hit = self:GetMarryNode("btn_marry_hit")
    if hit and self.component then
        local cnt = FGUI:GetChildCount(self.component)
        if cnt and cnt > 0 then
            FGUI:SetChildIndex(self.component, hit, cnt - 1)
        end
    end
end

function FriendPanel:UpdateMarryBar()
    local panelMarry = self:GetMarryNode("panel_marry")
    local marryBg = self:GetMarryNode("marry_bg")
    if not panelMarry and not marryBg then
        return
    end

    -- 列表原始位置（与 FriendPanel.xml 里 list_friend 一致）
    if not self._marryBarH then
        self._listFriendOrigX = 185
        self._listFriendOrigY = 246
        self._listFriendOrigW = 395
        self._listFriendOrigH = 399
        self._marryBarH = 80
    end

    -- 只在私聊、好友页显示侠侣条
    local showMarry = (self._selPage == FGUIDefine.FriendPage.Recent
        or self._selPage == FGUIDefine.FriendPage.Friend)
    local marryNodeNames = {
        "panel_marry", "marry_bg", "avator_marry",
        "text_marry_label", "text_marry_name", "text_marry_hint",
        "text_marry_state", "img_marry_deco", "btn_marry_hit",
    }
    for _, name in ipairs(marryNodeNames) do
        local node = self:GetMarryNode(name)
        if node then
            FGUI:setVisible(node, showMarry)
        end
    end

    -- 宿敌/黑名单：列表上移补位，避免上面空一截
    local list = self._ui.list_friend
    if list then
        if showMarry then
            FGUI:setPosition(list, self._listFriendOrigX, self._listFriendOrigY)
            FGUI:setSize(list, self._listFriendOrigW, self._listFriendOrigH)
        else
            FGUI:setPosition(list, self._listFriendOrigX, self._listFriendOrigY - self._marryBarH)
            FGUI:setSize(list, self._listFriendOrigW, self._listFriendOrigH + self._marryBarH)
        end
    end

    if not showMarry then
        return
    end

    xialvMainData:InitData()
    local partnerId = SL:GetValue("U", 47) or 0
    local marryType = SL:GetValue("U", 48) or 0
    local info = xialvMainData:GetMarryAllInfo() or {}
    local partnerName = info[2] or ""
    local isMarried = (partnerId > 0 or marryType > 0 or partnerName ~= "")

    local textLabel = self:GetMarryNode("text_marry_label")
    local textName = self:GetMarryNode("text_marry_name")
    local textHint = self:GetMarryNode("text_marry_hint")
    local textState = self:GetMarryNode("text_marry_state")
    local imgDeco = self:GetMarryNode("img_marry_deco")

    if textLabel then
        FGUI:GTextField_setText(textLabel, "侠侣")
    end

    if not isMarried then
        self:SetMarryAvatar(0, info, true)
        if textName then
            FGUI:GTextField_setText(textName, "暂无")
            FGUI:GTextField_setColor(textName, "#CCCCCC")
        end
        if textHint then
            FGUI:GTextField_setText(textHint, "使用情侣单戒结缘")
            FGUI:setVisible(textHint, true)
        end
        if textState then
            FGUI:GTextField_setText(textState, "")
        end
        if imgDeco then
            FGUI:setVisible(imgDeco, true)
        end
        return
    end

    if partnerName == "" then
        partnerName = "未知"
    end
    self:SetMarryAvatar(partnerId, info)
    if textName then
        FGUI:GTextField_setText(textName, partnerName)
        FGUI:GTextField_setColor(textName, "#ff99cc")
    end
    if textHint then
        FGUI:GTextField_setText(textHint, "")
        FGUI:setVisible(textHint, false)
    end
    if imgDeco then
        FGUI:setVisible(imgDeco, true)
    end

    local partnerEntry = self:FindPartnerFriendEntry(partnerId, partnerName)
    local isOnline = self:IsFriendEntryOnline(partnerEntry)
    if textState then
        if isOnline then
            FGUI:GTextField_setText(textState, GET_STRING(40010021))
            FGUI:GTextField_setColor(textState, "#76FF6F")
        else
            FGUI:GTextField_setText(textState, GET_STRING(40010022))
            FGUI:GTextField_setColor(textState, "#CCCCCC")
        end
    end
end

return FriendPanel
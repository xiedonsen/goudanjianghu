local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local moveDialogPanelController = SL:RequireFile("FGUILayout/moveDialog/moveDialogPanelController")
local moveDialogPanel = class("moveDialogPanel", BaseFGUILayout)

function moveDialogPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self.controller = moveDialogPanelController.new(self)
    
    FGUI:setOnClickEvent(self._ui.closeBtn, function()
        FGUI:Close("moveDialog", "moveDialogPanel")
    end)
end

function moveDialogPanel:Enter(data)
    self.controller:SetData(data)
    self:initEvent()
    FGUI:GTextField_setText(self._ui.textName, self.controller:GetItemName())
    self:RefreshList()
end

function moveDialogPanel:initEvent()
    local search = FGUI:GetChild(self._ui.searchView,"search")
	FGUI:setOnClickEvent(search, handler(self, self.todoSearch))
    FGUI:GList_itemRenderer(self._ui.list, handler(self,self.RenderList))
    
    FGUI:setOnClickEvent(self._ui.qd, function()
        self.controller:OnConfirm()
    end)
    
    FGUI:setOnClickEvent(self._ui.qx, function()
        self.controller:OnCancel()
    end)
    local searchText = FGUI:GetChild(self._ui.searchView,"searchText")
    FGUI:GTextInput_setOnChanged(searchText, handler(self,self.todoSearch))
end

function moveDialogPanel:RenderList(idx,item)
    local listData = self.controller:GetListData()
    local data = listData[idx+1]
    
    local name = FGUI:GetChild(item,"name")
    FGUI:GTextField_setText(name,data.name)
    
    local ui_avator = FGUI:GetChild(item, "avator")
    local AVATOR_DATA = {}
	AVATOR_DATA.AvatarID = data.avatorInfo.AvatarID
	AVATOR_DATA.Job = data.avatorInfo.Job
	AVATOR_DATA.Sex = data.avatorInfo.Sex
	AVATOR_DATA.FrameID = data.avatorInfo.PhotoframeID 
    FGUIFunction:SetCommonPlayerFrame(ui_avator, AVATOR_DATA)
    
    FGUI:setOnClickEvent(item, function()
        self.controller:OnItemSelect(idx + 1)
        self:setActiveSelect()
    end)
end

function moveDialogPanel:setActiveSelect()
    local allItem = FGUI:GetChildren(self._ui.list)
    local selectedIndex = self.controller:GetSelectedItem()
    
    for i=1,#allItem do
        local isActive = FGUI:getController(allItem[i],"isSelect")
        if selectedIndex == i then
            FGUI:Controller_setSelectedIndex(isActive,1)
        else
            FGUI:Controller_setSelectedIndex(isActive,0)
        end
    end
end

function moveDialogPanel:todoSearch()
    local searchInput = FGUI:GetChild(self._ui.searchView,"searchText")
	local text = FGUI:GTextInput_getText(searchInput)
    self.controller:DoSearch(text)
    self:RefreshList()
end

function moveDialogPanel:RefreshList()
    local listData = self.controller:GetListData()
    FGUI:GList_setNumItems(self._ui.list, #listData)
end

return moveDialogPanel
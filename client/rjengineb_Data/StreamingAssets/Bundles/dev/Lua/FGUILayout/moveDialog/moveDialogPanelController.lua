local moveDialogPanelController = class("moveDialogPanelController")

function moveDialogPanelController:ctor(view)
    self.view = view
    self:Init()
    ssrMessage:RegisterNetMsg(ssrNetMsgCfg.moveDialogPanel, self)
end

function moveDialogPanelController:Init()
    self.allData = {}
    self.listData = {}
    self.type = 0
    self.selectItem = 0
    self.itemName = ""
end

function moveDialogPanelController:SetData(data)
    self.allData = data.list or {}
    self.listData = data.list or {}
    self.type = data.type or 0
    self.itemName = data.itemName or ""
    self.selectItem = 0
end

function moveDialogPanelController:GetListData()
    return self.listData
end

function moveDialogPanelController:GetItemName()
    return self.itemName
end

function moveDialogPanelController:GetSelectedItem()
    return self.selectItem
end

function moveDialogPanelController:OnItemSelect(index)
    self.selectItem = index
end

function moveDialogPanelController:DoSearch(text)
    self.selectItem = 0
    self.listData = {}
    for i=1,#self.allData do
        if string.find(self.allData[i].name, text) then
            table.insert(self.listData, self.allData[i])
        end
    end
    return self.listData
end

function moveDialogPanelController:OnConfirm()
    if self.selectItem == 0 then
        SL:ShowSystemTips("请选择一位成员")
        return false
    end
    local UserID = self.listData[self.selectItem].UserID
    ssrMessage:sendmsgEx("UseItemFunc", "gotoMap", {UserID = UserID, type = self.type})
    FGUI:Close("moveDialog", "moveDialogPanel")
    FGUI:Close("Bag", "PlayerInfoPanel")
    return true
end

function moveDialogPanelController:OnCancel()
    FGUI:Close("moveDialog", "moveDialogPanel")
end

return moveDialogPanelController
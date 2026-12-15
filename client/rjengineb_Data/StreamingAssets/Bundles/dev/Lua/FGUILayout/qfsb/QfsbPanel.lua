local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local QfsbPanel = class("QfsbPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

local PAGE_SIZE = 5

--- 清空 itemRoot 上旧图标
local function clearItemRoot(root)
    if not root then
        return
    end
    while FGUI:GetChildCount(root) > 0 do
        FGUI:RemoveChildAt(root, 0, true)
    end
end

--- 在 itemRoot 上显示物品/装备
local function showItemOnRoot(itemId, root, count)
    clearItemRoot(root)
    itemId = tonumber(itemId) or 0
    if itemId <= 0 or not root then
        return
    end
    local itemData = SL:GetValue("ITEM_DATA", itemId)
    if not itemData then
        return
    end
    local extData = {
        hideTip = false,
        itemTipData = itemData,
        clickCallback = false,
        doubleClickCallback = true,
        bgVisible = true,
    }
    count = tonumber(count) or 0
    if count > 1 then
        extData.OverLap = count
    end
    ItemUtil:ItemShow_Create(itemData, root, extData)
end

--- 根据 gearList 条数计算总页数
function QfsbPanel:GetPageMax()
    local total = #(self._gearList or {})
    if total <= 0 then
        return 1
    end
    return math.ceil(total / PAGE_SIZE)
end

--- 刷新翻页按钮状态
function QfsbPanel:UpdatePageButtons()
    if not self._ui then
        return
    end
    local pageMax = self:GetPageMax()
    local curPage = self._curPage or 1

    if self._ui.Previouspage then
        FGUI:GButton_setGrey(self._ui.Previouspage, curPage <= 1)
    end
    if self._ui.Nextpage then
        FGUI:GButton_setGrey(self._ui.Nextpage, curPage >= pageMax)
    end
end

--- 界面创建
function QfsbPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self._gearList = {}
    self._curPage = 1
    self:InitUI()
end

--- 初始化按钮
function QfsbPanel:InitUI()
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        FGUI:Close("qfsb", "QfsbPanel")
    end)

    FGUI:setOnClickEvent(self._ui.Previouspage, function()
        if self._curPage > 1 then
            self._curPage = self._curPage - 1
            self:RenderCurrentPage()
        end
    end)

    FGUI:setOnClickEvent(self._ui.Nextpage, function()
        if self._curPage < self:GetPageMax() then
            self._curPage = self._curPage + 1
            self:RenderCurrentPage()
        end
    end)
end

--- 打开面板（21020 下发 data 会进这里）
function QfsbPanel:Enter(data)
    if not self._ui then
        return
    end
    self:ApplyData(data)
end

--- 刷新面板
function QfsbPanel:Refresh(data)
    if not self._ui then
        return
    end
    self:ApplyData(data)
end

--- 解析后端 qfsbshowent.sendLeichongData 下发的数据
function QfsbPanel:ApplyData(data)
    data = data or {}
    self._gearList = data.gearList or {}
    self._curPage = 1
    self:RenderCurrentPage()
end

--- 渲染当前页 5 条
function QfsbPanel:RenderCurrentPage()
    if not self._ui then
        return
    end

    local pageMax = self:GetPageMax()
    if self._curPage > pageMax then
        self._curPage = pageMax
    end
    if self._curPage < 1 then
        self._curPage = 1
    end

    -- 页码文本：当前页/总页数
    FGUI:GTextField_setText(
        self._ui.Numberofpages,
        tostring(self._curPage) .. "/" .. tostring(pageMax)
    )

    local startIdx = (self._curPage - 1) * PAGE_SIZE + 1

    for i = 1, PAGE_SIZE do
        local row = self._gearList[startIdx + i - 1]

        local gearRoot = self._ui["GearShow_" .. i]
        local rewardRoot = self._ui["RewardShow_" .. i]
        local nameField = self._ui["roleName_" .. i]

        if row then
            -- 装备图标（row.itemid）
            showItemOnRoot(row.itemid, gearRoot, 1)

            -- 奖励图标（row.reward.itemid / row.reward.count）
            local reward = row.reward or {}
            showItemOnRoot(reward.itemid, rewardRoot, reward.count)

            -- 首爆玩家名（row.firstName，空则显示暂无玩家）
            local firstName = row.firstName
            if not firstName or firstName == "" then
                firstName = "暂无玩家"
            end
            if nameField then
                FGUI:GTextField_setText(nameField, firstName)
            end
        else
            clearItemRoot(gearRoot)
            clearItemRoot(rewardRoot)
            if nameField then
                FGUI:GTextField_setText(nameField, "暂无玩家")
            end
        end
    end

    self:UpdatePageButtons()
end

--- 关闭
function QfsbPanel:Exit()
end

--- 销毁
function QfsbPanel:Destroy()
    self._gearList = nil
    self._curPage = 1
end

return QfsbPanel
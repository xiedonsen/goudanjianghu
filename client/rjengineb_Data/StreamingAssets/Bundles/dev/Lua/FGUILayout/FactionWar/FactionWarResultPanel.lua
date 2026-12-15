local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local FactionWarResultPanel = class("FactionWarResultPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local FactionWarData =  require("game_config/cfgcsv/FactionWarData")              -- 宠物升级
function FactionWarResultPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
end

function FactionWarLeftPanl:Enter(data)
    local winerorloser = FGUI:getController(self.component,"winerorloser")
    --1胜利 2失败
    local rewardList = {}
    if tonumber(data.type) == 1 then
        FGUI:Controller_setSelectedIndex(winerorloser,0)
        if data.mode == 'slz' then
            rewardList = FactionWarData['slz_winner'].Value
        else
            rewardList = FactionWarData['winner'].Value
        end
        
    else
        FGUI:Controller_setSelectedIndex(winerorloser,1)
        if data.mode == 'slz' then
            rewardList = FactionWarData['slz_loser'].Value
        else
            rewardList = FactionWarData['loser'].Value
        end
    end 
    FGUI:GList_itemRenderer(self._ui.rewardList, function(idx,item)
        local itemObj = rewardList[idx+1]
        local itemData = SL:GetValue("ITEM_DATA", itemObj[1])
        local extData = {}
        extData.hideTip = false                                    -- 是否隐藏默认的Tip
        extData.itemTipData = itemData                             -- table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false                              -- 单击事件回调
        extData.doubleClickCallback = false                           -- 双击事件回调
        extData.bgVisible = true                                   -- 背景隐藏
        extData.OverLap = itemObj[2]
        local itemobj = ItemUtil:ItemShow_Create(itemData, item, extData)
    end)
    FGUI:GList_setNumItems(self._ui.rewardList, #rewardList)
    FGUI:setOnClickEvent(self._ui.modelzzc, function()
        FGUI:Close("FactionWar","FactionWarLeftPanl")
	end)
end

return FactionWarLeftPanl
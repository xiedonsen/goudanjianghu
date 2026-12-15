local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local gxhd_new = class("gxhd_new", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

--- 界面创建时调用
function gxhd_new:Create()
    self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self) --设置点击空白区域关闭界面
end

--- 界面打开时调用
function gxhd_new:Enter(data)
    if not self._ui then return end

    local itemList = data.data or {}
    -- 服务端可能传单条 {itemid, itemcont}，统一转成数组
    if itemList.itemid then
        itemList = {itemList}
    end

    local rowCount = math.max(1, math.ceil(#itemList / 7))
    FGUI:GList_itemRenderer(self._ui.list, function(idx, item)
        local rowObj = FGUI:ui_delegate(item)
        local baseIndex = idx * 7
        for i = 1, 7 do
            local slot = rowObj["itermshow_" .. i]
            if slot then
                if FGUI:GetChildCount(slot) > 0 then
                    FGUI:RemoveChildAt(slot, 0, true)
                end
                local dataItem = itemList[baseIndex + i]
                if dataItem then
                    local itemData = SL:GetValue("ITEM_DATA", dataItem.itemid)
                    if itemData then
                        local extData = {
                            hideTip = false,
                            itemTipData = itemData,
                            clickCallback = false,
                            doubleClickCallback = true,
                            bgVisible = true,
                            OverLap = dataItem.itemcont
                        }
                        ItemUtil:ItemShow_Create(itemData, slot, extData)
                    end
                end
            end
        end
    end)
    FGUI:GList_setNumItems(self._ui.list, rowCount)
end

--- 界面刷新时调用
function gxhd_new:Refresh(data)
    if not self._ui then return end
    
end

--- 界面关闭时调用
function gxhd_new:Exit()
    
end

--- 界面销毁时调用
function gxhd_new:Destroy()
    -- 清理资源
end

return gxhd_new
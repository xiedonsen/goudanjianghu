local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local zbmb = class("zbmb", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")

--- 界面创建时调用
function zbmb:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:InitUI()
end

--- 界面初始化
function zbmb:InitUI()
    -- 关闭按钮点击事件
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        FGUI:Close("zbPanel", "zbmb")
    end)
end


--- 界面打开时调用
function zbmb:Enter(data)
    if not self._ui then return end

    --self:OpenAnimation()
    
    local extData = {
        hideTip = false,
        itemTipData = SL:GetValue("ITEM_DATA", data.WeaponID),
        clickCallback = false,
        doubleClickCallback = true,
        bgVisible = true,
        OverLap = 1
    }
    ItemUtil:ItemShow_Create(SL:GetValue("ITEM_DATA", data.WeaponID), self._ui.zbitemRoot_1, extData)
    
    for i = 2 , 3 do
        local itemData = SL:GetValue("ITEM_DATA", data.itemdata[i].itemid)
        local cont = data.itemdata[i].itemcont
        
        if itemData and self._ui["zbitemRoot_" .. i] then
            local extData = {
                hideTip = false,
                itemTipData = itemData,
                clickCallback = false,
                doubleClickCallback = true,
                bgVisible = true,
                OverLap = cont
            }
            ItemUtil:ItemShow_Create(itemData, self._ui["zbitemRoot_" .. i], extData)
        end
    end
    
    for i = 1 , 7 do
        FGUI:setOnClickEvent(self._ui["zbitemRoot_" .. i], function()
            local cdk = FGUI:GTextInput_getText(self._ui.n4)
            
            btnid = i

            SL:print("点击了物品-======================",btnid)
            
            local msgdata = {
                msgid = "直播面板",
                cdk = cdk,
                btnid = btnid
            }
            
            SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode(msgdata))
        end) 
    end

    FGUI:setOnClickEvent(self._ui.n20, function()
        local cdk = FGUI:GTextInput_getText(self._ui.n4)
        
        local msgdata = {
            msgid = "直播面板",
            cdk = cdk,
            btnid = 10
        }
        
        SL:SendNetMsg(21021, 0, 0, 0, SL:JsonEncode(msgdata))
    end)
    
end

function zbmb:OpenAnimation()
	local trans = FGUI:GetTransition(self.component, ("t0"))
	FGUI:Transition_play(trans)
end

--- 界面刷新时调用
function zbmb:Refresh(data)
    if not self._ui then return end
    
end

--- 界面关闭时调用
function zbmb:Exit()
    
end

--- 界面销毁时调用
function zbmb:Destroy()
    -- 清理资源
end

return zbmb
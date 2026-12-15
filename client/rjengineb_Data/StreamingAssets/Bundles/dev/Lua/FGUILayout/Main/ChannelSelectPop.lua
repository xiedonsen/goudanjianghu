local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local ChannelSelectPop = class("ChannelSelectPop", BaseFGUILayout)

function ChannelSelectPop:Create()
    self._ui = FGUI:ui_delegate(self.component)
    -- 全屏透明遮罩：点长条外任意区域关闭
    FGUI:setSize(self._ui.mask, SL:GetValue("SCREEN_WIDTH") * 2, SL:GetValue("SCREEN_HEIGHT") * 2)
    FGUI:setOnClickEvent(self._ui.mask, handler(self, self.Close))
    FGUI:GList_itemRenderer(self._ui.List_option, handler(self, self.OnRenderOption))
    FGUI:GList_addOnClickItemEvent(self._ui.List_option, handler(self, self.OnClickOption))
end

function ChannelSelectPop:Enter(userdata)
    self._options  = (userdata and userdata.options) or {}
    self._callback = userdata and userdata.callback
    FGUI:GList_setNumItems(self._ui.List_option, #self._options)

    -- 手动计算列表高度（每项 28 高、无间距），比 resizeToFit 可靠
    local ITEM_H = 28
    local listH = ITEM_H * math.max(1, #self._options)
    FGUI:setSize(self._ui.List_option, 70, listH)
    FGUI:setHeight(self.component, listH)

    -- 若传入按钮坐标，则把弹窗贴到按钮上方
    if userdata and userdata.x and userdata.y then
        local w, h = FGUI:getSize(self.component)
        local parent = FGUI:GetParent(self.component)
        local px, py = FGUI:getWorldPosition(parent)
        local lx, ly = userdata.x - px, userdata.y - py
        FGUIFunction:SetSafePosition(self.component, lx - w / 2, ly - h, true)
    end
end

function ChannelSelectPop:OnRenderOption(idx, item)
    local str = self._options[idx + 1]
    FGUI:GButton_setTitle(item, str)
end

function ChannelSelectPop:OnClickOption(context)
    local idx = FGUI:GetChildIndex(self._ui.List_option, context.data) + 1
    if self._callback then self._callback(idx) end
    FGUI:Close("Main", "ChannelSelectPop")
end

function ChannelSelectPop:Destroy()
    self._ui = nil
end

return ChannelSelectPop

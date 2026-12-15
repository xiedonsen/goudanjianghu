local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local GameIntroCfg = require("game_config/cfgcsv/GameIntro")
local GameIntroPanl = class("GameIntroPanl", BaseFGUILayout)

local TAB_COUNT = 11

function GameIntroPanl.Open(tab)
    tab = tonumber(tab) or 5
    FGUI:Open("A_TipRoleDie", "GameIntroPanl", { tab = tab }, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
end

function GameIntroPanl:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self._scrollUi = FGUI:ui_delegate(self._ui.content_scroll)
    FGUIFunction:SetCloseUIWhenClickOutside(self)
    FGUI:GTextField_setText(self._ui.title, "游戏说明")
    FGUI:setOnClickEvent(self._ui.btn_close, handler(self, self.Close))
    for i = 1, TAB_COUNT do
        local btn = self._ui["btn_tab" .. i]
        if btn then
            FGUI:setOnClickEvent(btn, function()
                self:ShowTab(i)
            end)
        end
    end
end

function GameIntroPanl:Enter(userdata)
    local tab = 5
    if userdata and userdata.tab then
        tab = tonumber(userdata.tab) or 5
    end
    self:ShowTab(tab)
end

function GameIntroPanl:ShowTab(index)
    local cfg = GameIntroCfg[index]
    if not cfg then
        return
    end
    for i = 1, TAB_COUNT do
        local btn = self._ui["btn_tab" .. i]
        if btn then
            local ctl = FGUI:getController(btn, "button")
            if ctl then
                FGUI:Controller_setSelectedIndex(ctl, i == index and 1 or 0)
            end
        end
    end
    FGUI:GTextField_setText(self._ui.subtitle, cfg.title or "")
    FGUI:GRichTextField_setText(self._scrollUi.content, cfg.content or "")
    local scrollPane = FGUI:GetScrollPane(self._ui.content_scroll)
    if scrollPane then
        FGUI:ScrollPane_scrollTop(scrollPane, false)
    end
    if cfg.showFooter then
        local used = tonumber(SL:GetValue("U", 102)) or 0
        FGUI:setVisible(self._ui.text_footer, true)
        FGUI:GTextField_setText(self._ui.text_footer, string.format("今日原地复活已用：%d次", used))
    else
        FGUI:setVisible(self._ui.text_footer, false)
    end
end

return GameIntroPanl

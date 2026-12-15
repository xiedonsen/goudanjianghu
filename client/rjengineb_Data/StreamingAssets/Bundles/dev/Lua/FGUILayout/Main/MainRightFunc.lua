local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainRightFunc = class("MainRightFunc", BaseFGUILayout)
local ManageRightBottom = require("game_config/cfgcsv/ManageRightBottom")  -- 右下角按钮管理
local WinH = SL:GetValue("SCREEN_HEIGHT")
local WinW = SL:GetValue("SCREEN_WIDTH")

function MainRightFunc:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:RegisterEvent() -- 注册事件
    SL:scheduleEx(self.component, function()
        self:UpdataRightBtnShow()
    end, 1, 1)
end


function MainRightFunc:Enter()
    SL:ComponentAttach(SLDefine.SUIComponentTable.MainRootButton, self._ui.Node_attach)
    self:UpdataRightBtnShow()
end

function MainRightFunc:Exit()
    SL:ComponentDetach(SLDefine.SUIComponentTable.MainRootButton)
end

function MainRightFunc:Destroy()
    self._ui = nil
    self:RemoveEvent() -- 移除事件
end


function MainRightFunc:UpdataRightBtnShow()
    local index,indexX,indexY = 0,0
    for i = 1, #ManageRightBottom do
        local btnidx = ManageRightBottom[i]['idx']
        local btn = ManageRightBottom[i]
        local conditionID = btn['condition'] or 0
        local isTrue = true
        if conditionID == -1 then -- -1一直不显示
            isTrue = false
        elseif conditionID > 0 and not SL:GetValue("CONDITION", conditionID) then -- 判断条件是否满足
            isTrue = false
        end
        -- if conditionID > 0 then -- 判断条件是否满足
        --     SL:BindConditionVisible(self._ui['' .. btn.btnname], 100003)
        -- end
        FGUI:setVisible(self._ui['' .. btn.btnname], isTrue)
        if isTrue then
            indexX,indexY = 0,0
            index = index + 1
            indexX = indexX + math.ceil(index/4) 
            indexY = indexY + math.floor((index-1)%4)
            FGUI:setPosition(self._ui['' .. btn.btnname],416 - indexX * 78, 0 + indexY * 73)
        end
        FGUI:setOnClickEvent(self._ui['' .. btn.btnname], function()  --- 点击打开首充面板

            if btn.btnname == "Button_role" then            -- 角色面板
                FGUI:Open("Bag","PlayerInfoPanel")
            elseif btn.btnname == "Button_WuGong" then      -- 技能面板
                FGUI:Open("Skill", "SkillFramePanel", {page = 1})
            elseif btn.btnname == "Button_guild" then       -- 公会面板
                FGUIFunction:OpenGuildAutoUI()
            elseif btn.btnname == "Button_ZhuanZhi" then    -- 转职面板
                FGUI:Open("Transfer","TransferPanel")
            elseif btn.btnname == "Button_friend" then       -- 好友面板
                FGUI:Open("Friend", "FriendPanel", FGUIDefine.FriendPage.Recent)
            elseif btn.btnname == "Button_email" then        -- 邮件面板
                FGUI:Open("Mail", "MailPanel")
            elseif btn.btnname == "Button_stall" then        -- 摆摊面板
                FGUI:Open("Stall", "StallMain")
            elseif btn.btnname == "Button_set" then          -- 设置面板
                FGUI:Open("Setting", "SettingPanel")
            elseif btn.btnname == "Button_BBG" then          -- 百宝阁
                SL:RequestGroupData(0)
            elseif btn.btnname == "Button_ZuoQi" then    -- 宠物面板
                -- if SL:GetValue("MAX_ATTR_BY_ID", 203) > 0 then
                FGUI:Open(btn['bag'], btn['msgid'], {}, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
                -- else
                -- SL:ShowSystemTips("请先穿戴灵兽召唤符")
                -- end

            else
                
                if btnidx > 12 then
                    local msgdata = {
                        msgid = btn['panlname'],
                    }
                    SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode(msgdata))
                else
                    FGUI:Open(btn['bag'], btn['msgid'], {}, FGUI_LAYER.NORMAL, { destroyTime = 0.1 })
                end
            end
        end)
    end
end


function MainRightFunc:InitFuncBtnsShow()
    -- if not SL._DEBUG then 
    --     return 
    -- end 
    
    -- local function ShowOrHideVisible()
    --     FGUI:setVisible(self._ui.Button_QiangHua, not FGUI:getVisible(self._ui.Button_QiangHua))
    --     FGUI:setVisible(self._ui.Button_WuGong, not FGUI:getVisible(self._ui.Button_WuGong))
    --     FGUI:setVisible(self._ui.Button_WuXun, not FGUI:getVisible(self._ui.Button_WuXun))
    --     FGUI:setVisible(self._ui.Button_fashion, not FGUI:getVisible(self._ui.Button_fashion))
    --     FGUI:setVisible(self._ui.Button_forge, not FGUI:getVisible(self._ui.Button_forge))
    --     FGUI:setVisible(self._ui.Button_guild, not FGUI:getVisible(self._ui.Button_guild))
    --     FGUI:setVisible(self._ui.Button_ZhuanZhi, not FGUI:getVisible(self._ui.Button_ZhuanZhi))
    --     FGUI:setVisible(self._ui.Button_role, not FGUI:getVisible(self._ui.Button_role))
    --     FGUI:setVisible(self._ui.Button_ZuoQi, not FGUI:getVisible(self._ui.Button_ZuoQi))
    --     FGUI:setVisible(self._ui.Button_XiaLv, not FGUI:getVisible(self._ui.Button_XiaLv))
    
    -- end 
    -- SL:AddKeyboardEvent("KEY_F12", "MainRightFunc", ShowOrHideVisible)
end
-----------------------------------------------------------------------
function MainRightFunc:OnRefreshPropertyShow()
    self:UpdataRightBtnShow()
end

-----------------------------------注册事件--------------------------------------
function MainRightFunc:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "MainRightFunc", handler(self, self.UpdataRightBtnShow))
    SL:RegisterLUAEvent(LUA_EVENT_SERVER_U_VALUE_UPDATE, "MainRightFunc", handler(self, self.UpdataRightBtnShow))
    SL:RegisterLUAEvent(LUA_EVENT_SERVER_T_VALUE_UPDATE, "MainRightFunc", handler(self, self.UpdataRightBtnShow))
    SL:RegisterLUAEvent(LUA_EVENT_LOGIN_GAMESERVER_INFO_SUCCESS, "MainRightFunc", handler(self, self.OnRefreshPropertyShow))
end

function MainRightFunc:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "MainRightFunc")
    SL:UnRegisterLUAEvent(LUA_EVENT_SERVER_U_VALUE_UPDATE, "MainRightFunc")
    SL:UnRegisterLUAEvent(LUA_EVENT_SERVER_T_VALUE_UPDATE, "MainRightFunc")
    SL:UnRegisterLUAEvent(LUA_EVENT_LOGIN_GAMESERVER_INFO_SUCCESS, "MainRightFunc")
end


return MainRightFunc
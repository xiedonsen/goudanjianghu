local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainRight = class("MainRight", BaseFGUILayout)
local SettingMainRightUtil = require("FGUILayout/Setting/SettingMainRightUtil")
-- 添加数据层引用
local MainRightData = SL:RequireFile("FGUILayout/Main/MainRightData")
function MainRight:Create()
    
	self._ui = FGUI:ui_delegate(self.component)
    FGUI:setSortingOrder(self.component, FGUIDefine.MainOrder.Main)
    self._sklll     = FGUIFunction:BindClass(self._ui.Group_skill, "Main/MainSkill")
    self._quickUse  = FGUIFunction:BindClass(self._ui.MainQuickUse, "Main/MainQuickUse")
    self._rightFunc = FGUIFunction:BindClass(self._ui.Group_func, "Main/MainRightFunc")

    self._rightFunc:Create()
    self._sklll:Create()
    self._quickUse:Create()

    FGUI:setOnClickEvent(self._ui.Button_bag, handler(self, self.OnBag))
    FGUI:setOnClickEvent(self._ui.Button_change, handler(self, self.OnSwitch))
    FGUI:setOnClickEvent(self._ui.Button_npcTalk, handler(self, self.OnNpcTalk))

    self._showSkill = true

    self._npcTalkDis = SL:GetValue("GAME_DATA", "NpcTalkBubble") or 3
    self._nearestNpcId = nil
    self._waitCheckNpcTalk = false
    self._waitNpcTalkHandler = handler(self, self.OnResetWaitNpcTalk)
    
    local posX, posY = FGUI:getPosition(self._ui.Button_bag)
    FGUIFunction:SetPickItemFxUIEndPos(posX, posY)
    FGUIFunction:AdaptNotch(self.component)

    -- 右侧红点定时器
    SL:schedule(self.component, handler(self, self.UpdateRedPoint), 1)

end

function MainRight:Enter()
    self._sklll:Enter()
    self._quickUse:Enter()
    self._rightFunc:Enter()
    GuideMain.GuideRight = self
	self:RegisterEvent()
    self:UpdateNpcTalkButton()
    SettingMainRightUtil.Apply()
end

function MainRight:Exit()
    self._sklll:Exit()
    self._quickUse:Exit()
    self._rightFunc:Exit()
    GuideMain.GuideRight = ""
	self:RemoveEvent()
end

function MainRight:Destroy()
    self._sklll:Destroy()
    self._quickUse:Destroy()
    self._rightFunc:Destroy()

    self._ui = nil
end

function MainRight:OnBag()
    FGUI:Open("Bag","PlayerInfoPanel",1)
end



-----------------------------------Switch------------------------------------

function MainRight:OnSwitch()
    if SettingMainRightUtil.IsHide() then
        SettingMainRightUtil.ToggleHide()
        return
    end
    -- 【新增】切换 rotate 控制器，让 Button_change 旋转 90°
    local shwoFunc = not self._showSkill
    self._rotateCtrl = self._rotateCtrl or FGUI:getController(self.component, "rotate")
    if self._rotateCtrl then
        -- 显示技能组(func=false)时旋转0°(page0)，显示功能组(func=true)时旋转90°(page1)
        FGUI:Controller_setSelectedIndex(self._rotateCtrl, shwoFunc and 0 or 1)
    end
    self:SwitchVisible(not self._showSkill)
end

function MainRight:SwitchVisible(showSkill, atOnce)
    -- 右下被小箭头隐藏时，「更多」不做切换
    if SettingMainRightUtil.IsHide() then
        return
    end
    if self._showSkill == showSkill then
        return
    end

    self._showSkill = showSkill

    local trans = FGUI:GetTransition(self.component, "ShowSkill")
    FGUI:Transition_stop(trans, false, false)
    if atOnce then
        if showSkill then
            FGUI:Transition_play(trans, nil, 1, 0, 0.2, 0.2)
        else
            FGUI:Transition_playReverse(trans, nil, 1, 0, 0.2, 0.2)
        end
    else
        if showSkill then
            FGUI:Transition_play(trans, nil)
        else
            FGUI:Transition_playReverse(trans, nil)
        end
    end
end

function MainRight:OnShowFunc(atOnce)
    self:SwitchVisible(false, atOnce)
end

-----------------------------------NpcTalk-------------------------------------

function MainRight:OnNpcTalk()
    if not self._nearestNpcId then return end
    SL:RequestTalkToNPC(self._nearestNpcId)
end

function MainRight:OnResetWaitNpcTalk()
    self._waitCheckNpcTalk = false
end

function MainRight:OnPlayerPosChange()
    if self._waitCheckNpcTalk then return end
    self._waitCheckNpcTalk = true
    SL:ScheduleOnce(self._waitNpcTalkHandler, 0.1)
    local npcList = SL:GetValue("FIND_IN_VIEW_NPC_LIST")
    local minActorId = nil
    local minDis = 9999
    for k, actorId in pairs(npcList) do
        local dis = SL:GetValue("TARGET_DISTANCE_FROM_ME", actorId)
        if dis <= self._npcTalkDis and dis < minDis then
            minActorId = actorId
        end
    end
    self:UpdateNpcTalk(minActorId)
end

function MainRight:OnPlayerAction(actorID, act)
    if not SL:CheckIsMoveAction(act) then return end
    self:OnPlayerPosChange()
end

function MainRight:UpdateNpcTalk(actorId)
    if self._nearestNpcId == actorId then return end
    local curShow = self._nearestNpcId ~= nil
    self._nearestNpcId = actorId
    local show = actorId ~= nil
    if curShow ~= show and not SL:GetValue("ACTOR_IS_STALL_NPC",actorId) then
        self:UpdateNpcTalkButton()
    end
end

function MainRight:UpdateNpcTalkButton()
    FGUI:setVisible(self._ui.Button_npcTalk, self._nearestNpcId ~= nil)
end


-- 背包物品变化
function MainRight:OnBagItemChange(itemid,itemname,itemnum)
    -- print("背包物品变化：", itemid, itemname, itemnum)
    -- self._rightFunc:UpdateRedPoint()
end

-- 货币变化
function MainRight:OnMoneyChange(moneyid, moneyNum)
    -- print("货币变化：", moneyid, moneyNum)
    -- self._rightFunc:UpdateRedPoint()
    local RedFuncSuo = MainRightData.Get()._RightRedFuncSuo
    if moneyid == 1 then            -- 银两变化时
        if RedFuncSuo.WuGongRed == 0 then
            MainRightData.Get()._RightRedFuncSuo.WuGongRed = 3
            SL:ScheduleOnce(function()
                self:CheckWuGongRed()
            end, 3)
        end
    elseif moneyid == 2 then        -- 元宝变化时
        
    elseif moneyid == 7 then        -- 历练值变化
        if RedFuncSuo.WuGongRed == 0 then
            MainRightData.Get()._RightRedFuncSuo.WuGongRed = 3
            SL:ScheduleOnce(function()
                self:CheckWuGongRed()
            end, 3)
        end
    elseif moneyid == 19 then       -- 气功点变化时
        if RedFuncSuo.WuGongRed == 0 then
            MainRightData.Get()._RightRedFuncSuo.WuGongRed = 3
            SL:ScheduleOnce(function()
                self:CheckWuGongRed()
            end, 3)
        end
    end
end

-- 武功红点判断方法
function MainRight:CheckWuGongRed()
    -- print("检查武功红点")
    -- 先清除武功红点
    local WuGongRed = MainRightData.Get()._RightRedFunc.WuGongRed
    if WuGongRed and type(WuGongRed) ~= "boolean" then
        FGUI:RemoveFromParent(WuGongRed, true)
        MainRightData.Get()._RightRedFunc.WuGongRed = false
        -- print("清除武功红点")
    end
    -- 判断是否有红点
    local isRed = false
    -- 先判断是否有气功点
    local curQGD = tonumber(SL:GetValue("MONEY", 19)) or 0
    if curQGD > 0 then
        isRed = true
    end
    -- 没有气功点时再判断身上是否有满足修炼条件的武功
    if not isRed then
        local job = SL:GetValue("JOB")
        local GOODEVILID = SL:GetValue("GOODEVILID")
        
        local wugongList1 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 1, GOODEVILID)    -- 职业武功
        for i=1, #wugongList1 do
            for j=1,#wugongList1[i] do
                local condetionid = wugongList1[i][j].ConditionId or 1
                local Cost = wugongList1[i][j].Cost or ""
                local skillID = wugongList1[i][j].SkillID or 0
                if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                    isRed = true
                    break
                end
            end
            if isRed then break end
        end
        if not isRed then
            local wugongList2 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 2, GOODEVILID)    -- 通用武功
            for i=1, #wugongList2 do
                for j=1,#wugongList2[i] do
                    local condetionid = wugongList2[i][j].ConditionId or 1
                    local Cost = wugongList2[i][j].Cost or ""
                    local skillID = wugongList2[i][j].SkillID or 0
                    if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                        isRed = true
                        break
                    end
                end
                if isRed then break end
            end
        end
        if not isRed then
            local wugongList6 = SL:GetValue("SKILL_WUGONG_TYPE_BY_GOODEVIL", job, 6, GOODEVILID)    -- 其他武功
            for i=1, #wugongList6 do
                for j=1,#wugongList6[i] do
                    local condetionid = wugongList6[i][j].ConditionId or 1
                    local Cost = wugongList6[i][j].Cost or ""
                    local skillID = wugongList6[i][j].SkillID or 0
                    if not SL:GetValue("SKILL_IS_LEARNED", skillID) and SL:GetValue("CONDITION", condetionid) and self:CheckSkillCost(Cost) then
                        isRed = true
                        break
                    end
                end
                if isRed then break end
            end
        end
    end
    -- 红点显示
    if isRed then
        MainRightData.Get()._RightRedFunc.WuGongRed = FGUI:CreateObject(self._rightFunc._ui.Button_WuGong, "A_Right", "RedPoint",false)
        FGUI:setPosition(MainRightData.Get()._RightRedFunc.WuGongRed, 45, 0)
        -- print("显示武功红点",MainRightData.Get()._RightRedFunc.WuGongRed)
    end
    MainRightData.Get()._RightRedFuncSuo.WuGongRed = 0
end

-- 检测消耗是否满足
function MainRight:CheckSkillCost(Cost)
    local sp = string.split(Cost, "|")
    for i = 1, #sp do 
        local data = {}
        local sp2 = string.split(sp[i], "#")
        data.id = tonumber(sp2[1])
        data.count = tonumber(sp2[2])
        local myCount = SL:GetValue("ITEM_COUNT", data.id)
        local needCount = data.count  
        if myCount < needCount then 
            return false 
        end 
    end 
    return true
end

-- 更新右侧红点显示
function MainRight:UpdateRedPoint()
    -- 右侧是否有红点
    local IsRed = false
    local RedData = MainRightData.Get()._RightRedFunc
    for key, value in pairs(RedData) do
        if value and type(value) ~= "boolean" then
            IsRed = true
            break
        end
    end
    -- dump(RedData, "当前右侧功能红点数据：")
    -- 更新红点显示
    if MainRightData.Get()._RightRed and type(MainRightData.Get()._RightRed) ~= "boolean" then
        FGUI:RemoveFromParent(MainRightData.Get()._RightRed, true)
        MainRightData.Get()._RightRed = false
    end
    if IsRed then
        MainRightData.Get()._RightRed = FGUI:CreateObject(self._ui.n152, "A_Right", "RedPoint",false)
        FGUI:setPosition(MainRightData.Get()._RightRed, 45, -45)
    end
end


-----------------------------------注册事件--------------------------------------
function MainRight:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainRight", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "MainRight", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "MainRight", handler(self, self.OnPlayerAction))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "MainRight", handler(self, self.OnPlayerAction))

    SL:RegisterLUAEvent(LUA_EVENT_MAIN_FUNC_SHOW, "MainRight", handler(self, self.OnShowFunc))

    SL:RegisterLUAEvent(LUA_EVENT_BAG_ADD_ITEM_TIPS, "MainRight", handler(self, self.OnBagItemChange))
    SL:RegisterLUAEvent(LUA_EVENT_BAG_DEL_ITEM_TIPS, "MainRight", handler(self, self.OnBagItemChange))
    SL:RegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "MainRight", handler(self, self.OnMoneyChange))
end

function MainRight:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainRight")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_MAPPOS_CHANGE, "MainRight")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_PROCESS, "MainRight")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_COMPLETE, "MainRight")

    SL:UnRegisterLUAEvent(LUA_EVENT_MAIN_FUNC_SHOW, "MainRight")

    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ADD_ITEM_TIPS, "MainRight")
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_DEL_ITEM_TIPS, "MainRight")
    SL:UnRegisterLUAEvent(LUA_EVENT_MONEY_CHANGE, "MainRight")
end

return MainRight
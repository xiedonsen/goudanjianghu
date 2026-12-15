local PCMainBuff = class("PCMainBuff")

function PCMainBuff:Create()
    self.listBuff = self.component

    self._buffDatas = {}

    FGUI:GList_setStartCorner(self.listBuff, 3)
    self._listPackBuff = FGUIFunction:ListPack(self.listBuff, "Main_pc/PCMainBuffItem", self)
end

function PCMainBuff:Enter()
	self:RegisterEvent()

    self:InitBuffs()
end

function PCMainBuff:Exit()
    self._listPackBuff:Clear()
	self:RemoveEvent()
    self:HideBuffTip()
end

function PCMainBuff:Destroy()
    self._listPackBuff:Destroy()
    self.listBuff = nil
    if self.buffTipUI then
        FGUI:RemoveFromParent(self.buffTipUI.nativeUI, true)
        self.buffTipUI = nil
    end
end

----------------------------------------------------------------------------

function PCMainBuff:InitBuffs()
    local buffDatas = SL:GetMetaValue("ACTOR_BUFF_DATA")
    table.clear(self._buffDatas)
    for k, buffData in pairs(buffDatas) do
        if buffData and buffData.config then
            local cfg = buffData.config
            if (not cfg.show) or (CheckBit(cfg.show, 0)) then
                table.insert(self._buffDatas, buffData)
            end
        end
    end
    self._listPackBuff:SetDatas(self._buffDatas)
    FGUI:GList_resizeToFit(self.listBuff)
end

function PCMainBuff:UpdateBuffList(buffInfo)
    if buffInfo.type == 0 then
        -- 移除
        for idx, v in ipairs(self._buffDatas) do
            if v.id == buffInfo.buffID then
                self._listPackBuff:RemoveDataAt(idx)
                FGUI:GList_resizeToFit(self.listBuff)
                self:HideBuffTip(v.id)
                return
            end
        end
    elseif buffInfo.type == 1 then
        -- 增加
        local cfg = SL:GetValue("BUFF_CONFIG_BY_ID", buffInfo.buffID)
        if cfg and ((not cfg.show) or (CheckBit(cfg.show, 0))) then
            local buffData = SL:GetValue("ACTOR_BUFF_DATA_BY_ID", buffInfo.actorID, buffInfo.buffID)
            self._listPackBuff:AddData(buffData, 1)
            FGUI:GList_resizeToFit(self.listBuff)
        end
    else
        --更新
        for idx, buffData in pairs(self._buffDatas) do
            if buffData.id == buffInfo.buffID then
                self._listPackBuff:UpdateDataAt(buffData, idx)
                if self.buffTipData and self.buffTipData.id == buffData.id then
                    self.buffTipData = buffData
                    self:UpdateBuffTip()
                end
                return
            end
        end
    end
end

function PCMainBuff:UpdateBuffLeftTime()
    local data = self.buffTipData
    if data and data.endTime then 
        local endTime = data.endTime
        local curTime = SL:GetValue("SERVER_TIME") or 0
        local leftTime = endTime - curTime
        if leftTime >= 0 then
            FGUI:GTextField_setText(self.buffTipUI.Text_time, SL:SecondToHMS(leftTime, true, true))
            return
        end
    end
    self:HideBuffTip()
end

function PCMainBuff:ShowBuffTip(data, eventData)
    if not data or not data.config then return end
    
    if not self.buffTipUI then
        local buffTip = FGUI:CreateObject(self.component, "Main_pc", "BuffTip")
        FGUI:RemoveFromParent(buffTip, false)
        self.buffTipUI = FGUI:ui_delegate(buffTip)
    end
    local buffTipUI = self.buffTipUI
    local buffTip = buffTipUI.nativeUI
    
    self.buffTipData = data
    self:UpdateBuffTip()
    local x, y = FGUI:getTouchPosition(eventData)
    FGUI:setPosition(buffTip, x - 20, y)
    SL:onLUAEvent(LUA_EVENT_TOP_TIP_ADD, buffTip, "PCMainBuff")
end

function PCMainBuff:UpdateBuffTip()
    if not self.buffTipData then return end
    if not self.buffTipUI then return end
    local buffTipUI = self.buffTipUI
    FGUI:GTextField_setText(buffTipUI.Text_name, self.buffTipData.config.Name or "")
    FGUI:GTextField_setText(buffTipUI.Text_desc, self.buffTipData.config.Tips or "")

    if self.buffTimer then
        SL:UnSchedule(self.buffTimer)
        self.buffTimer = nil
    end
    if self.buffTipData.endTime then
        self.buffTimer = SL:Schedule(handler(self, self.UpdateBuffLeftTime), 1)
        self:UpdateBuffLeftTime()
    else
        FGUI:GTextField_setText(buffTipUI.Text_desc, "")
    end
end

function PCMainBuff:HideBuffTip(id)
    if not self.buffTipData then return end
    if id and id ~= self.buffTipData.id then return end
    self.buffTipData = nil
    if self.buffTipUI then
        SL:onLUAEvent(LUA_EVENT_TOP_TIP_REMOVE, self.buffTipUI.nativeUI, "PCMainBuff")
    end
    if self.buffTimer then
        SL:UnSchedule(self.buffTimer)
        self.buffTimer = nil
    end
end

-----------------------------------注册事件--------------------------------------
function PCMainBuff:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_MAIN_BUFF_UPDATE, "PCMainBuff", handler(self, self.UpdateBuffList))
end

function PCMainBuff:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_MAIN_BUFF_UPDATE, "PCMainBuff")
end


return PCMainBuff
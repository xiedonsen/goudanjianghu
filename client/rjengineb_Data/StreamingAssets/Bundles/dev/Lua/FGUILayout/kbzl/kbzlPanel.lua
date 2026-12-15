local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local kbzlPanel = class("kbzlPanel", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local MODEL_SCALE = 1.2
local KBZL_RAGE_FX = 500034   -- 已激活预览身光，不明显可改 500176
local FW_MODEL_KEYS = { "first", "second", "third", "fourth", "fifth" }
local FW_MODEL_SCALE = 1.0

--- 界面创建时调用
function kbzlPanel:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:InitUI()
end

--- 界面初始化
function kbzlPanel:InitUI()
    self.kbzl_panl = FGUI:ui_delegate(self._ui.kbzl_panl)
    
    -- 关闭按钮点击事件
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        FGUI:Close("kbzl", "kbzlPanel")
    end)
end

--- 清除面板人物模型
function kbzlPanel:ClearRoleModel()
    if self.kbzl_panl and self.kbzl_panl.model_root then
        FGUI:UIModel_clear(self.kbzl_panl.model_root)
    end
    self._modelIndex = nil
end

--- 刷新左侧人物造型
function kbzlPanel:RefreshRoleModel(hasRage)
    if not self.kbzl_panl or not self.kbzl_panl.model_root then
        return
    end
    
    local featureData = SL:GetValue("FEATURE")
    if not featureData then
        return
    end
    
    -- 每次重建，避免 Enter+Refresh 连调时走 else 导致人物不显示
    self:ClearRoleModel()
    
    local sex = SL:GetValue("SEX") or 0
    local job = SL:GetValue("JOB") or 0
    local bodyId, weaponId, helmetId, faceId
    local classConfig = SL:GetValue("ROLE_CLASS_CONFIG", job)
    if classConfig then
        bodyId = classConfig.InitModel[1]
        helmetId = classConfig.InitModel[2]
        weaponId = classConfig.InitModel[3]
        faceId = FGUIFunction:GetFaceIDBySex(sex, classConfig)
    end
    
    local extData = {
        sex = sex,
        job = job,
        bodyId = featureData.clothID or bodyId,
        weaponId = featureData.weaponID or weaponId,
        faceId = featureData.faceID or faceId,
        wingId = featureData.wingID,
        helmetId = featureData.helmetID or helmetId,
        leftFxId = featureData.leftFxID,
        rightFxId = featureData.rightFxID,
        chestFxId = featureData.chestFxID,
        headFxId = featureData.headFxID,
        wingFxId = featureData.wingFxID,
    }
    
    if hasRage == 1 then
        extData.chestFxId = KBZL_RAGE_FX
    end
    
    FGUI:UIModel_setObjectEulerAngles(self.kbzl_panl.model_root, nil, 0, 0, 0)
    FGUI:UIModel_addCharacterModel(
    self.kbzl_panl.model_root, extData, Vector3.New(0, 0, 0), nil,
    Vector3.New(MODEL_SCALE, MODEL_SCALE, MODEL_SCALE)
)
FGUI:UIModel_setModelCallback(self.kbzl_panl.model_root, function(index)
    self._modelIndex = index
    FGUI:UIModel_playAnimation(self.kbzl_panl.model_root, index, global.MMO.ANIM_IDLE, nil, 0)
    if self.kbzl_panl.panel_touch then
        self:SetModelRotate(self.kbzl_panl.panel_touch)
    end
    if self.kbzl_panl.model_root then
        self:SetModelRotate(self.kbzl_panl.model_root)
    end
end)
end
--- 拖动旋转人物（与 ComponentEquipPanel:SetModelRotate 一致）
function kbzlPanel:SetModelRotate(uiTouch)
    local angleX = 0
    local angleY = 0
    local angleZ = 0
    local beginX = 0
    local beginFunc = function(eventData)
        if not self._modelIndex then
            return
        end
        beginX = eventData.inputEvent.x
        angleX, angleY, angleZ = FGUI:UIModel_getObjectEulerAngles(self.kbzl_panl.model_root, self._modelIndex)
        FGUI:EventContext_CaptureTouch(eventData)
    end
    
    local moveFunc = function(eventData)
        if not self._modelIndex then
            return
        end
        local distanceMax = 1000
        local distance = eventData.inputEvent.x - beginX
        local angle = angleY - (distance * 360 / distanceMax)
        FGUI:UIModel_setObjectEulerAngles(self.kbzl_panl.model_root, self._modelIndex, 0, angle, 0)
    end
    
    local endFunc = function()
        angleX = 0
        angleY = 0
        angleZ = 0
        beginX = 0
    end
    
    FGUI:setOnTouchEvent(uiTouch, beginFunc, moveFunc, endFunc)
end

--- 界面打开时调用
function kbzlPanel:Enter(data)
    data = data or {}
    self._panelData = data
    self._fwBtnStatus = tonumber(data.fwBtnStatus) or 0
    local openMpz = tonumber(data.openMpz) == 1
    if self._kbzlUiInited then
        if openMpz then
            FGUI:GList_setSelectedIndex(self._ui.kbzl_list, 2)
            self.kbzlPanelPage = 3
            self:kbzl_mpz_show(data)
        end
        self:Refresh(data)
        return
    end
    self._kbzlUiInited = true
    local listIdx = openMpz and 2 or 0
    FGUI:GList_setSelectedIndex(self._ui.kbzl_list, listIdx)
    self.kbzlPanelPage = openMpz and 3 or 1
    
    FGUI:GList_addOnClickItemEvent(self._ui.kbzl_list, function(context)
        local selectedIndex = FGUI:GList_getSelectedIndex(self._ui.kbzl_list)
        self.kbzlPanelPage = selectedIndex + 1
        self:ChangekbzlPanelPage(self._panelData)
    end)

    if openMpz then
        self:kbzl_mpz_show(data)
    else
        self:kbzl_show(data)
    end
    self:OpenAnimation()
end

function kbzlPanel:ChangekbzlPanelPage(data)
    if self.kbzlPanelPage == 1 then
        self:StopRevengeTimer()
        self:StopMazeTimer()
        self:kbzl_show(data)
    elseif self.kbzlPanelPage == 2 then
        self:StopMazeTimer()
        self:StopFwModels()
        self:kbzlfc_show(data)
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "对决"}))
    elseif self.kbzlPanelPage == 3 then
        self:StopRevengeTimer()
        self:StopMazeTimer()
        self:kbzl_mpz_show(data)
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "对决"}))
    end
end

function kbzlPanel:OnRevengeLinkClick(context)
    local key = context and context.data
    if not key or not self._fcLinkMap then
        return
    end
    local d = self._fcLinkMap[key]
    if not d then
        return
    end
    if d.t == "player" then
        local uid = tonumber(d.uid)
        if not uid then
            return
        end
        if uid == SL:GetValue("USER_ID") then
            return
        end
        FGUIFunction:RequestPlayerDataAndSetTipType({
            targetId = uid,
            TipsType = SL:GetValue("DOCKTYPE_NENUM").Func_Player_Rank,
        })
    elseif d.t == "pos" then
        if not d.mapid or d.x == nil or d.y == nil then
            return
        end
        FGUIFunction:AutoMove(d.mapid, d.x, d.y, 1)
    end
end

function kbzlPanel:InitRevengeRichText()
    if self._fcLinkInited or not self.kbzl_fc_panl or not self.kbzl_fc_panl.fc_content then
        return
    end
    self._fcLinkInited = true
    FGUI:GRichTextField_setUBBEnabled(self.kbzl_fc_panl.fc_content, true)
    FGUI:GRichTextField_addOnLinkClickEvent(self.kbzl_fc_panl.fc_content, function(ctx)
        self:OnRevengeLinkClick(ctx)
    end)
    if self.kbzl_fc_panl.btn_fc_query_pos and not self._fcBtnGoldInited then
        self._fcBtnGoldInited = true
        FGUI:setOnClickEvent(self.kbzl_fc_panl.btn_fc_query_pos, function()
            SL:SendNetMsg(21021, 2, 3, 1, SL:JsonEncode({msgid = "对决"}))
        end)
    end
    if self.kbzl_fc_panl.btn_fc_query_pos_yb and not self._fcBtnYbInited then
        self._fcBtnYbInited = true
        FGUI:setOnClickEvent(self.kbzl_fc_panl.btn_fc_query_pos_yb, function()
            SL:SendNetMsg(21021, 2, 3, 2, SL:JsonEncode({msgid = "对决"}))
        end)
    end
    if self.kbzl_fc_panl.open_fc_revenge and not self._fcOpenInited then
        self._fcOpenInited = true
        FGUI:setOnClickEvent(self.kbzl_fc_panl.open_fc_revenge, function()
            local callBack = function(tag)
                if tag == 1 then
                    SL:SendNetMsg(21021, 2, 4, 0, SL:JsonEncode({msgid = "对决"}))
                end
            end
            local tcdata = {}
            tcdata.title = "提示"
            tcdata.str = "退一步海阔天空，忍一忍越想越气\n少侠请冷静"
            tcdata.btnDesc = { "忍不了", "我怂了" }
            tcdata.callback = callBack
            SL:OpenCommonDialog(tcdata)
        end)
    end
    if self.kbzl_fc_panl.close_fc_revenge and not self._fcCloseInited then
        self._fcCloseInited = true
        FGUI:setOnClickEvent(self.kbzl_fc_panl.close_fc_revenge, function()
            local callBack = function(tag)
                if tag == 1 then
                    SL:SendNetMsg(21021, 2, 5, 0, SL:JsonEncode({msgid = "对决"}))
                end
            end
            local tcdata = {}
            tcdata.title = "提示"
            tcdata.str = "确定手动关闭复仇之力吗？关闭后不会返还元宝。"
            tcdata.btnDesc = { "确定", "取消" }
            tcdata.callback = callBack
            SL:OpenCommonDialog(tcdata)
        end)
    end
end

function kbzlPanel:StopRevengeTimer()
    if self._fcTimer then
        SL:UnSchedule(self._fcTimer)
        self._fcTimer = nil
    end
end
function kbzlPanel:UpdateRevengeCountdownTip()
    if not self.kbzl_fc_panl or not self.kbzl_fc_panl.fc_power_tip then
        return
    end
    local sec = self._fcLeftSec or 0
    if sec <= 0 then
        FGUI:GTextField_setText(self.kbzl_fc_panl.fc_power_tip, "未开启复仇之力，点击下方按钮开启")
        self:StopRevengeTimer()
        return
    end
    FGUI:GTextField_setText(self.kbzl_fc_panl.fc_power_tip,
    string.format("复仇之力进行中 剩余%d秒", sec))
end

function kbzlPanel:StartRevengeCountdown(sec)
    self:StopRevengeTimer()
    sec = tonumber(sec) or 0
    if sec <= 0 then
        self._fcLeftSec = 0
        self:UpdateRevengeCountdownTip()
        return
    end
    self._fcLeftSec = sec
    self:UpdateRevengeCountdownTip()
    self._fcTimer = SL:Schedule(function()
        self._fcLeftSec = (self._fcLeftSec or 0) - 1
        self:UpdateRevengeCountdownTip()
    end, 1)
end
function kbzlPanel:StopMazeTimer()
    if self._mgTimer then
        SL:UnSchedule(self._mgTimer)
        self._mgTimer = nil
    end
end

function kbzlPanel:UpdateMazeCountdownTip()
    if not self.kbzl_mg_panl or not self.kbzl_mg_panl.mg_time_tip then
        return
    end
    local sec = self._mgLeftSec or 0
    if sec <= 0 then
        FGUI:GTextField_setText(self.kbzl_mg_panl.mg_time_tip, "当前未在迷宫中")
        self:StopMazeTimer()
        return
    end
    local timestr = SL:SecondToHMS(sec, true, true) or (tostring(sec) .. "秒")
    local tierName = self._mgActiveTierName or ""
    if tierName == "" then
        tierName = "狂暴迷宫活动"
    end
    FGUI:GTextField_setText(self.kbzl_mg_panl.mg_time_tip,
    string.format("%s进行中 剩余%s", tierName, timestr))
end

function kbzlPanel:StartMazeCountdown(sec)
    self:StopMazeTimer()
    sec = tonumber(sec) or 0
    if sec <= 0 then
        self._mgLeftSec = 0
        self:UpdateMazeCountdownTip()
        return
    end
    self._mgLeftSec = sec
    self:UpdateMazeCountdownTip()
    self._mgTimer = SL:Schedule(function()
        self._mgLeftSec = (self._mgLeftSec or 0) - 1
        self:UpdateMazeCountdownTip()
    end, 1)
end
function kbzlPanel:RefreshRevengePowerBtn(data)
    if not self.kbzl_fc_panl then
        return
    end
    local on = data and data.hasRevengePower == 1
    if self.kbzl_fc_panl.open_fc_revenge then
        FGUI:setVisible(self.kbzl_fc_panl.open_fc_revenge, not on)
    end
    if self.kbzl_fc_panl.close_fc_revenge then
        FGUI:setVisible(self.kbzl_fc_panl.close_fc_revenge, on)
    end
end
function kbzlPanel:RefreshKbzlPowerBtn(data)
    if not self.kbzl_panl then
        return
    end
    local on = data and data.hasbuffvule == 1
    if self.kbzl_panl.open_kbzl then
        FGUI:setVisible(self.kbzl_panl.open_kbzl, not on)
    end
    if self.kbzl_panl.close_kbzl then
        FGUI:setVisible(self.kbzl_panl.close_kbzl, on)
    end
end
function kbzlPanel:RefreshRevengeText(list)
    if not self.kbzl_fc_panl then
        return
    end
    list = list or {}
    if #list == 0 then
        if self.kbzl_fc_panl.fc_empty then
            FGUI:setVisible(self.kbzl_fc_panl.fc_empty, true)
        end
        if self.kbzl_fc_panl.fc_content then
            FGUI:setVisible(self.kbzl_fc_panl.fc_content, false)
            FGUI:GRichTextField_setText(self.kbzl_fc_panl.fc_content, "")
        end
        self._fcLinkMap = {}
        return
    end
    if self.kbzl_fc_panl.fc_empty then
        FGUI:setVisible(self.kbzl_fc_panl.fc_empty, false)
    end
    if self.kbzl_fc_panl.fc_content then
        FGUI:setVisible(self.kbzl_fc_panl.fc_content, true)
    end
    
    self._fcLinkMap = {}
    local lines = {}
    for i, v in ipairs(list) do
        local state = (v.online == 1) and "在线" or "离线"
        local name = v.name or "?"
        local mapname = v.mapname or "未知地图"
        local x = tostring(v.x or 0)
        local y = tostring(v.y or 0)
        local nameKey = "fc_n_" .. i
        local posKey = "fc_p_" .. i
        self._fcLinkMap[nameKey] = { t = "player", uid = v.uid }
        self._fcLinkMap[posKey] = {
            t = "pos",
            mapid = v.mapid,
            x = tonumber(v.x) or 0,
            y = tonumber(v.y) or 0,
            online = v.online,
        }
        local posText = string.format("%s (%s,%s)", mapname, x, y)
        lines[#lines + 1] = string.format(
        '<font size="18">%d.<a href="%s"><font color="#ffff00">【%s】</font></a> %s <a href="%s"><font color="#00ff00">%s</font></a></font>',
        i, nameKey, name, state, posKey, posText
    )
end
FGUI:GRichTextField_setText(self.kbzl_fc_panl.fc_content, table.concat(lines, "<br/>"))
end

function kbzlPanel:kbzlfc_show(data)
    self:StopRevengeTimer()
    self.kbzl_fc_panl = FGUI:ui_delegate(self._ui.kbzl_fc_panl)
    self:InitRevengeRichText()
    self:RefreshRevengeText(data and data.revengeList or {})
    if self.kbzl_fc_panl.fc_n3 then
        if data and data.hasRevengePower == 1 then
            FGUI:GImage_setTexture(self.kbzl_fc_panl.fc_n3, "ui://kbzl/txtshow4")
        else
            FGUI:GImage_setTexture(self.kbzl_fc_panl.fc_n3, "ui://kbzl/txtshow3")
        end
    end
    if data and data.hasRevengePower == 1 then
        self:StartRevengeCountdown(tonumber(data.revengePowerLeftSec) or 0)
    else
        self:StopRevengeTimer()
        if self.kbzl_fc_panl and self.kbzl_fc_panl.fc_power_tip then
            FGUI:GTextField_setText(self.kbzl_fc_panl.fc_power_tip, "未开启复仇之力，点击下方按钮开启")
        end
    end
    
    self:RefreshRevengePowerBtn(data)
end

function kbzlPanel:ShowMazeEnterDialog(tier, payType, tierName, lvText, mapTitle)
    local ybCost = 0
    local stoneCost = 0
    local tiers = self._panelData and self._panelData.mazeTiers
    if type(tiers) == "table" then
        for _, t in ipairs(tiers) do
            if tonumber(t.tier) == tonumber(tier) then
                ybCost = tonumber(t.ybCost) or 0
                stoneCost = tonumber(t.stoneCost) or 0
                break
            end
        end
    end
    local payName = (payType == 1) and "元宝" or "强化石"
    local payCost = (payType == 1) and ybCost or stoneCost
    local winText = (self._panelData and self._panelData.mazeWindowText) or "18:00-19:00"
    local paid = tonumber(self._panelData and self._panelData.mazeWindowPaid) or 0
    local arg3 = tier * 10 + payType
    local callBack = function(tag)
        if tag == 1 then
            SL:SendNetMsg(21021, 2, 7, arg3, SL:JsonEncode({msgid = "对决"}))
        end
    end
    local tcdata = {}
    tcdata.title = "提示"
    if paid == 1 then
        tcdata.str = string.format(
        "进入%s(%s) %s\n须先开启狂暴之力\n今日已开通(%s)，不再扣费",
        tierName, lvText, mapTitle, winText)
    else
        tcdata.str = string.format(
        "开通今日迷宫(%s) %s(%s)\n须先开启狂暴之力\n扣除%d%s，时段内可反复进出",
        winText, tierName, lvText, payCost, payName)
    end
    tcdata.btnDesc = { "确定", "取消" }
    tcdata.callback = callBack
    SL:OpenCommonDialog(tcdata)
end

function kbzlPanel:BindMazeTierBtn(btn, tier, payType, tierName, lvText, mapTitle, flagKey)
    if not btn or self[flagKey] then
        return
    end
    self[flagKey] = true
    FGUI:setOnClickEvent(btn, function()
        self:ShowMazeEnterDialog(tier, payType, tierName, lvText, mapTitle)
    end)
end
function kbzlPanel:GetMazeHelpText(winText)
    winText = winText or "18:00-19:00"
    return table.concat({
        "【开放时间】",
        "每日 " .. winText .. " 开放（以面板顶部显示为准）。",
        "",
        "【进本条件】",
        "1.须先开启「狂暴之力」（进本时检查，在迷宫图内不要求一直开着）。",
        "2.按角色等级选择对应档位迷宫。",
        "",
        "【费用】",
        "每日首次进入扣一次（元宝或强化石，见右侧按钮）：",
        "二转：元宝10 / 强化石1",
        "三转：元宝15 / 强化石2",
        "四转：元宝20 / 强化石5",
        "五转：元宝20 / 强化石5",
        "开通后当日活动时段内可反复进出，不再扣费。",
        "",
        "【玩法流程】",
        "1.进入对应迷宫，清场内小怪。",
        "2.剩余数量到 30/20/10/5/3/2/1 时会提示。",
        "3.小怪清光后 BOSS 降临（全服顶部滚动公告）。",
        "4.击杀 BOSS 后，地图撒 大于200 个「迷宫宝箱」（约 10 分钟消失）。",
        "5.拾取宝箱后使用，随机获得「武勋丹碎片」（1~20 个）。",
        "",
        "【重要说明】",
        "1.每张迷宫图全服共享进度：每天仅一轮 BOSS + 一波宝箱。",
        "2.须从本面板进入，传送进图会被踢回。",
        "3.活动结束或到关闭时间会自动传出；在迷宫内重登也会传出。",
    }, "\n")
end

function kbzlPanel:InitMazeHelp()
    if self._mgHelpInited or not self.kbzl_mg_panl then
        return
    end
    if not self.kbzl_mg_panl.btn_mg_help then
        return
    end
    self._mgHelpInited = true
    self._mgTipsCtrl = FGUI:getController(self._ui.kbzl_mg_panl, "tips")
    if self.kbzl_mg_panl.panl_mg_tip then
        self._mgHelpTip = FGUI:ui_delegate(self.kbzl_mg_panl.panl_mg_tip)
        if self._mgHelpTip and self._mgHelpTip.infoScro then
            self._mgHelpScro = FGUI:ui_delegate(self._mgHelpTip.infoScro)
        end
    end
    local toggleHelp = function()
        if not self._mgTipsCtrl then
            return
        end
        local idx = self._mgTipsCtrl.selectedIndex
        FGUI:Controller_setSelectedIndex(self._mgTipsCtrl, idx == 1 and 0 or 1)
    end
    FGUI:setOnClickEvent(self.kbzl_mg_panl.btn_mg_help, toggleHelp)
    if self._mgHelpTip and self._mgHelpTip.closetips then
        FGUI:setOnClickEvent(self._mgHelpTip.closetips, toggleHelp)
    end
    if self._mgTipsCtrl then
        FGUI:Controller_setSelectedIndex(self._mgTipsCtrl, 0)
    end
end

function kbzlPanel:UpdateMazeHelpText(data)
    if not self._mgHelpScro or not self._mgHelpScro.n3 then
        return
    end
    local winText = (data and data.mazeWindowText) or "00:00-23:59"
    FGUI:GRichTextField_setText(self._mgHelpScro.n3, self:GetMazeHelpText(winText))
end

function kbzlPanel:InitMazeButtons()
    if not self.kbzl_mg_panl then
        return
    end
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t2_pk, 2, 1, "二转迷宫", "35-59级", "二转迷宫", "_mgT2PkInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t2_yb, 2, 2, "二转迷宫", "35-59级", "二转迷宫", "_mgT2YbInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t3_pk, 3, 1, "三转迷宫", "60-79级", "三转迷宫", "_mgT3PkInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t3_yb, 3, 2, "三转迷宫", "60-79级", "三转迷宫", "_mgT3YbInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t4_pk, 4, 1, "四转迷宫", "80-99级", "四转迷宫", "_mgT4PkInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t4_yb, 4, 2, "四转迷宫", "80-99级", "四转迷宫", "_mgT4YbInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t5_pk, 5, 1, "五转迷宫", "100级+", "五转迷宫", "_mgT5PkInited")
    self:BindMazeTierBtn(self.kbzl_mg_panl.btn_mg_t5_yb, 5, 2, "五转迷宫", "100级+", "五转迷宫", "_mgT5YbInited")
    self:InitMazeHelp()
end

function kbzlPanel:kbzl_mg_show(data)
    self.kbzl_mg_panl = FGUI:ui_delegate(self._ui.kbzl_mg_panl)
    self:InitMazeButtons()
    self:UpdateMazeHelpText(data)
    data = data or {}
    self._mgActiveTierName = data.mazeActiveTierName or ""
    
    if self.kbzl_mg_panl.mg_tip then
        local plv = tonumber(data.playerLevel) or 0
        local winText = data.mazeWindowText or "18:00-19:00"
        local windowOpen = tonumber(data.mazeWindowOpen) or 0
        local windowPaid = tonumber(data.mazeWindowPaid) or 0
        local openTip = (windowOpen == 1) and "开放中" or "未开放"
        local paidTip = (windowPaid == 1) and "已开通" or "未开通"
        FGUI:GTextField_setText(self.kbzl_mg_panl.mg_tip,
        string.format("开放:%s(%s)  %s  等级:%d\n进本须狂暴之力(图内不要求)\n开通后时段内可反复进出",
        winText, openTip, paidTip, plv))
    end
    
    local labelMap = {
        [2] = "mg_t2_label",
        [3] = "mg_t3_label",
        [4] = "mg_t4_label",
        [5] = "mg_t5_label",
    }
    local tiers = data.mazeTiers
    if type(tiers) == "table" then
        for _, t in ipairs(tiers) do
            local key = labelMap[tonumber(t.tier)]
            if key and self.kbzl_mg_panl[key] then
                local lvText = t.levelText or ""
                FGUI:GTextField_setText(self.kbzl_mg_panl[key],
                string.format("%s(%s) %s", t.name or "", lvText, t.mapTitle or ""))
            end
        end
    end
    
    local leftSec = tonumber(data.mazeLeftSec) or 0
    if leftSec > 0 or tonumber(data.hasMazeActive) == 1 then
        self:StartMazeCountdown(leftSec)
    else
        self:StopMazeTimer()
        self._mgActiveTierName = ""
        if self.kbzl_mg_panl and self.kbzl_mg_panl.mg_time_tip then
            FGUI:GTextField_setText(self.kbzl_mg_panl.mg_time_tip, "当前未在迷宫中")
        end
    end
end

-- ==================== 门派战（第3页） ====================

function kbzlPanel:StopFwModels()
    if self._fwModelMap then
        for _, info in pairs(self._fwModelMap) do
            if info.graph and self.UIModel_Unbind then
                self:UIModel_Unbind(info.graph)
            end
        end
    end
    self._fwModelMap = {}
end

function kbzlPanel:InitFwUi()
    if self._fwUiInited or not self.kbzl_mpz_panl then
        return
    end
    self._fwUiInited = true
    
    self._fwRightTabsCtrl = FGUI:getController(self._ui.kbzl_mpz_panl, "rightTabs")
    if self._fwRightTabsCtrl then
        FGUI:Controller_setSelectedIndex(self._fwRightTabsCtrl, 0)
    end
    
    FGUI:GList_itemRenderer(self.kbzl_mpz_panl.registrationList, function(idx, item)
        self:FwRegItemRenderer(idx, item)
    end)
    FGUI:GList_itemRenderer(self.kbzl_mpz_panl.pmList, function(idx, item)
        self:FwRankItemRenderer(idx, item)
    end)
    
    if self.kbzl_mpz_panl.btn_ph then
        FGUI:setOnClickEvent(self.kbzl_mpz_panl.btn_ph, function()
            if not self._fwRightTabsCtrl then
                return
            end
            local idx = FGUI:Controller_getSelectedIndex(self._fwRightTabsCtrl)
            local newIdx = (idx == 1) and 0 or 1
            FGUI:Controller_setSelectedIndex(self._fwRightTabsCtrl, newIdx)
            -- 切到排名页时，再刷一次列表（避免隐藏时 setNumItems 不画）
            if newIdx == 1 and self.kbzl_mpz_panl.pmList then
                FGUI:GList_setNumItems(self.kbzl_mpz_panl.pmList, #(self._fwRankList or {}))
            end
        end)
    end
    
    -- 排名页返回：切回门派战主界面（rightTabs = 0）
    if self.kbzl_mpz_panl.btn_back then
        FGUI:setOnClickEvent(self.kbzl_mpz_panl.btn_back, function()
            if not self._fwRightTabsCtrl then
                return
            end
            FGUI:Controller_setSelectedIndex(self._fwRightTabsCtrl, 0)
        end)
    end
    
    if self.kbzl_mpz_panl.registrBtn then
        FGUI:setOnClickEvent(self.kbzl_mpz_panl.registrBtn, function()
            self:OnFwRegistrBtnClick()
        end)
    end
    -- 前五名模型：RequestLookPlayer(openID=667) 回调
    if not self._fwLookInited then
        self._fwLookInited = true
        SL:RegisterLUAEvent(LUA_EVENT_RESPONSE_LOOK_PLAYER_INFO, "kbzlPanelFw", function(msg)
            self:OnFwLookPlayerInfo(msg)
        end)
    end
    
end

function kbzlPanel:FwRegItemRenderer(idx, item)
    local data = self._fwRegList and self._fwRegList[idx + 1]
    local ui = FGUI:ui_delegate(item)
    FGUI:GTextField_setText(ui.name, (data and data.name) or "")
end

function kbzlPanel:FwRankItemRenderer(idx, item)
    local rank = idx + 1
    local data = self._fwRankList and self._fwRankList[rank]
    local ui = FGUI:ui_delegate(item)
    
    local indexCtrl = FGUI:getController(item, "index")
    local statusCtrl = FGUI:getController(item, "status")
    if not data then
        if statusCtrl then
            FGUI:Controller_setSelectedIndex(statusCtrl, 0)
        end
        return
    end
    
    if statusCtrl then
        FGUI:Controller_setSelectedIndex(statusCtrl, 1)
    end
    if indexCtrl then
        if rank <= 3 then
            FGUI:Controller_setSelectedIndex(indexCtrl, rank)
        elseif rank == 4 then
            FGUI:Controller_setSelectedIndex(indexCtrl, 4)
        else
            FGUI:Controller_setSelectedIndex(indexCtrl, 5)
            if ui.index then
                FGUI:GTextField_setText(ui.index, tostring(rank))
            end
        end
    end
    
    FGUI:GTextField_setText(ui.name, data.name or "")
    FGUI:GTextField_setText(ui.lv, tostring(data.lv or 0))
    FGUI:GTextField_setText(ui.zx, data.zx or "")
    FGUI:GTextField_setText(ui.zk, tostring(data.score or 0))
end

function kbzlPanel:RefreshFwTopModels(topList)
    topList = topList or {}
    self:StopFwModels()
    
    for i, key in ipairs(FW_MODEL_KEYS) do
        local slot = self.kbzl_mpz_panl[key]
        if slot then
            local ui = FGUI:ui_delegate(slot)
            local info = topList[i]
            local hasData = info and (info.guildName or "") ~= ""
            if ui.guildName then
                FGUI:GTextField_setText(ui.guildName, hasData and info.guildName or "")
            end
            if ui.userName then
                FGUI:GTextField_setText(ui.userName, hasData and (info.userName or "") or "")
            end
            if ui.isNone then
                FGUI:setVisible(ui.isNone, not hasData)
            end
            -- 后端暂未下发有效 userId 时只显示门派名占位
            if hasData and info.userId and tonumber(info.userId) > 0 and ui.model then
                self:BindFwLeaderModel(i, ui.model, tonumber(info.userId))
            end
        end
    end
end

function kbzlPanel:BindFwLeaderModel(slotIdx, graph, userId)
    if not graph or not userId then
        return
    end
    local fguiModel = self:UIModel_Bind(graph)
    if not fguiModel then
        return
    end
    SL:RequestLookPlayer(userId, true, 667)
    self._fwModelMap[slotIdx] = { graph = graph, fguiModel = fguiModel, userId = userId, ready = false }
end

function kbzlPanel:OnFwLookPlayerInfo(msg)
    if not self._fwModelMap or not msg then
        return
    end
    local userId = tonumber(msg.UserID or msg.userId)
    if not userId then
        return
    end
    for slotIdx, info in pairs(self._fwModelMap) do
        if info.userId == userId and not info.ready then
            local sex = msg.Sex or msg.sex or 0
            local job = msg.Job or msg.job or 0
            local classConfig = SL:GetValue("ROLE_CLASS_CONFIG", job)
            local faceId
            if classConfig then
                faceId = FGUIFunction:GetFaceIDBySex(sex, classConfig)
            end
            local extData = {
                sex = sex,
                job = job,
                bodyId = msg.BodyID or msg.bodyId,
                weaponId = msg.WeaponID or msg.weaponId,
                helmetId = msg.HelmetID or msg.helmetId,
                faceId = faceId,
                wingId = msg.WingID or msg.wingId,
            }
            local modelIndex = FGUI:UIModel_addCharacterModel(
            info.fguiModel, extData, Vector3.New(0, 0, 0), nil,
            Vector3.New(FW_MODEL_SCALE, FW_MODEL_SCALE, FW_MODEL_SCALE)
        )
        info.modelIndex = modelIndex
        info.ready = true
        FGUI:UIModel_setObjectEulerAngles(info.fguiModel, modelIndex, 0, 180, 0)
        FGUI:UIModel_setModelCallback(info.fguiModel, function(midx)
            FGUI:UIModel_playAnimation(info.fguiModel, midx, global.MMO.ANIM_IDLE, nil, 0)
        end)
        break
    end
end
end

function kbzlPanel:RefreshFwRegistrBtn(data)
    if not self.kbzl_mpz_panl or not self.kbzl_mpz_panl.registrBtn then
        return
    end
    local status = tonumber(data and data.fwBtnStatus) or 0
    local btnCtrl = FGUI:getController(self.kbzl_mpz_panl.registrBtn, "btnStatus")
    if btnCtrl then
        FGUI:Controller_setSelectedIndex(btnCtrl, status)
    end
end

-- 操作后主动拉一次对决面板数据（21020）
function kbzlPanel:StopFwRefreshTimer()
    if self._fwRefreshTimer then
        SL:UnSchedule(self._fwRefreshTimer)
        self._fwRefreshTimer = nil
    end
end

function kbzlPanel:RequestFwPanelRefresh(delaySec)
    self:StopFwRefreshTimer()
    if self._panelClosed then
        return
    end
    delaySec = tonumber(delaySec) or 0.3
    self._fwRefreshTimer = SL:Schedule(function()
        self._fwRefreshTimer = nil
        if self._panelClosed then
            return
        end
        SL:SendNetMsg(21021, 1, 0, 0, SL:JsonEncode({msgid = "对决"}))
    end, delaySec)
end


function kbzlPanel:OnFwRegistrBtnClick()
    local status = self._fwBtnStatus or 0
    if status == 0 or status == 3 then
        -- 仅寻路到 NPC，不刷 21020（避免关面板后又弹出来）
        ssrMessage:sendmsgEx("factionWar", "moveToNpc")
        FGUI:Close("kbzl", "kbzlPanel")
        return
    elseif status == 1 then
        ssrMessage:sendmsgEx("factionWar", "registr")
        self:RequestFwPanelRefresh(0.3)
    elseif status == 2 then
        SL:OpenCommonDialog({
            title = "提示",
            str = "确定取消门派战报名吗？",
            btnDesc = { "确定", "取消" },
            callback = function(tag)
                if tag == 1 then
                    ssrMessage:sendmsgEx("factionWar", "canCelRegistr")
                    self:RequestFwPanelRefresh(0.3)
                end
            end,
        })
    elseif status == 4 then
        SL:OpenCommonDialog({
            title = "提示",
            str = "确定进入门派战场吗？",
            btnDesc = { "确定", "取消" },
            callback = function(tag)
                if tag == 1 then
                    ssrMessage:sendmsgEx("factionWar", "toEnterMap")
                    FGUI:Close("kbzl", "kbzlPanel")
                end
            end,
        })
    end
end

function kbzlPanel:RefreshFwPanel(data)
    data = data or {}
    self._panelData = self._panelData or {}
    -- 同步门派战字段，避免按钮文字与点击逻辑不一致
    local fwKeys = {
        "fwStep", "fwIsRegister", "fwMyGuildName", "fwRegList",
        "fwRankList", "fwBtnStatus", "fwTopLeaders", "fwInRegistrWindow",
    }
    for _, k in ipairs(fwKeys) do
        if data[k] ~= nil then
            self._panelData[k] = data[k]
        end
    end
    self._fwBtnStatus = tonumber(self._panelData.fwBtnStatus) or 0
    self._fwRegList = self._panelData.fwRegList or {}
    self._fwRankList = self._panelData.fwRankList or {}
    
    if self.kbzl_mpz_panl.myGuildName then
        local gname = self._panelData.fwMyGuildName or ""
        if gname == "" then
            gname = "未加入门派"
        end
        FGUI:GTextField_setText(self.kbzl_mpz_panl.myGuildName, gname)
    end
    
    if self.kbzl_mpz_panl.registrationList then
        FGUI:GList_setNumItems(self.kbzl_mpz_panl.registrationList, #self._fwRegList)
    end
    if self.kbzl_mpz_panl.pmList then
        local rankCount = #self._fwRankList
        FGUI:GList_setNumItems(self.kbzl_mpz_panl.pmList, rankCount)
        if self._fwRightTabsCtrl
        and FGUI:Controller_getSelectedIndex(self._fwRightTabsCtrl) == 1 then
            FGUI:GList_setNumItems(self.kbzl_mpz_panl.pmList, rankCount)
        end
    end
    
    self:RefreshFwRegistrBtn(self._panelData)
    self:RefreshFwTopModels(self._panelData.fwTopLeaders)
end

function kbzlPanel:kbzl_mpz_show(data)
    self.kbzl_mpz_panl = FGUI:ui_delegate(self._ui.kbzl_mpz_panl)
    self:InitFwUi()
    self:RefreshFwPanel(data)
end

function kbzlPanel:kbzl_show(data)
    self.kbzl_panl =  FGUI:ui_delegate(self._ui.kbzl_panl)
    
    if self.kbzl_panl.open_kbzl and not self._kbOpenInited then
        self._kbOpenInited = true
        FGUI:setOnClickEvent(self.kbzl_panl.open_kbzl, function()
            local callBack = function(tag)
                if tag == 1 then
                    SL:SendNetMsg(21021, 2, 2, 0, SL:JsonEncode({msgid = "对决"}))
                end
            end
            local tcdata = {}
            tcdata.title = "提示"
            tcdata.str = "开启狂暴之力后获得巨额提升，但是将失去所有武勋保护"
            tcdata.btnDesc = { "确定", "取消" }
            tcdata.callback = callBack
            SL:OpenCommonDialog(tcdata)
        end)
    end
    if self.kbzl_panl.close_kbzl and not self._kbCloseInited then
        self._kbCloseInited = true
        FGUI:setOnClickEvent(self.kbzl_panl.close_kbzl, function()
            local callBack = function(tag)
                if tag == 1 then
                    SL:SendNetMsg(21021, 2, 6, 0, SL:JsonEncode({msgid = "对决"}))
                end
            end
            local tcdata = {}
            tcdata.title = "提示"
            tcdata.str = "确定手动关闭狂暴之力吗？关闭后不会返还元宝。"
            tcdata.btnDesc = { "确定", "取消" }
            tcdata.callback = callBack
            SL:OpenCommonDialog(tcdata)
        end)
    end
    
    if self.kbzl_panl.checkbox_kbzl and not self._kbCheckInited then
        self._kbCheckInited = true
        FGUI:setOnClickEvent(self.kbzl_panl.checkbox_kbzl, function()
            SL:SendNetMsg(21021, 2, 1, 0, SL:JsonEncode({msgid = "对决"}))
        end)
    end
    
    data = data or {}
    local n = 1
    local cur = data.checkvule or 0
    local val = math.floor(2 ^ (n - 1))
    local checked = math.floor(cur / val) % 2 == 1
    FGUI:GButton_setSelected(self.kbzl_panl.checkbox_kbzl, checked)
    
    if data.hasbuffvule == 1 then
        -- 设置背景图片
        FGUI:GImage_setTexture(self.kbzl_panl.n5, "ui://kbzl/txtshow4")
    else
        FGUI:GImage_setTexture(self.kbzl_panl.n5, "ui://kbzl/txtshow3")
    end
    self:RefreshRoleModel(data and data.hasbuffvule or 0)
    self._lastHasRage = data and data.hasbuffvule or 0
    self:RefreshKbzlPowerBtn(data)
    self._modelIndex = nil
end

--- 界面刷新时调用
--- 界面刷新时调用
function kbzlPanel:Refresh(data)
    if not self.kbzl_panl and self._ui and self._ui.kbzl_panl then
        self.kbzl_panl = FGUI:ui_delegate(self._ui.kbzl_panl)
    end
    if not self.kbzl_panl then
        return
    end
    
    if data and data.hasbuffvule == 1 and self.kbzlPanelPage == 1 then
        FGUI:GImage_setTexture(self.kbzl_panl.n5, "ui://kbzl/txtshow4")
    else
        FGUI:GImage_setTexture(self.kbzl_panl.n5, "ui://kbzl/txtshow3")
    end
    -- 只有狂暴状态变了才重建人物（避免 Enter+Refresh 连调清掉模型）
    local hasRage = data and data.hasbuffvule or 0
    if self._lastHasRage ~= hasRage then
        self._lastHasRage = hasRage
        self:RefreshRoleModel(hasRage)
    end
    if self.kbzlPanelPage == 1 then
        self:RefreshKbzlPowerBtn(data)
        if self.kbzl_panl and self.kbzl_panl.checkbox_kbzl and data then
            local n = 1
            local cur = data.checkvule or 0
            local val = math.floor(2 ^ (n - 1))
            local checked = math.floor(cur / val) % 2 == 1
            FGUI:GButton_setSelected(self.kbzl_panl.checkbox_kbzl, checked)
        end
    end
    if self.kbzlPanelPage == 2 then
        if not self.kbzl_fc_panl and self._ui and self._ui.kbzl_fc_panl then
            self.kbzl_fc_panl = FGUI:ui_delegate(self._ui.kbzl_fc_panl)
        end
        self:RefreshRevengeText(data and data.revengeList or {})
        if self.kbzl_fc_panl.fc_n3 then
            if data and data.hasRevengePower == 1 then
                FGUI:GImage_setTexture(self.kbzl_fc_panl.fc_n3, "ui://kbzl/txtshow4")
            else
                FGUI:GImage_setTexture(self.kbzl_fc_panl.fc_n3, "ui://kbzl/txtshow3")
            end
        end
        if self.kbzl_fc_panl and self.kbzl_fc_panl.fc_power_tip then
            if data and data.hasRevengePower == 1 then
                local sec = tonumber(data.revengePowerLeftSec) or 0
                self:StartRevengeCountdown(sec)
            else
                self:StopRevengeTimer()
                FGUI:GTextField_setText(self.kbzl_fc_panl.fc_power_tip, "未开启复仇之力，点击下方按钮开启")
            end
        end
        self:RefreshRevengePowerBtn(data)
    end
    if self.kbzlPanelPage == 3 then
        if not self.kbzl_mpz_panl and self._ui and self._ui.kbzl_mpz_panl then
            self.kbzl_mpz_panl = FGUI:ui_delegate(self._ui.kbzl_mpz_panl)
        end
        self:RefreshFwPanel(data)
    end
end

function kbzlPanel:OpenAnimation()
    local trans = FGUI:GetTransition(self.component, ("t1"))
    FGUI:Transition_play(trans)
end


--- 界面关闭时调用
function kbzlPanel:Exit()
    SL:UnRegisterLUAEvent(LUA_EVENT_RESPONSE_LOOK_PLAYER_INFO, "kbzlPanelFw")
    self._fwLookInited = nil
    self:StopRevengeTimer()
    self:StopFwModels()
    self._fcBtnGoldInited = nil
    self._fcBtnYbInited = nil
    self._fcCloseInited = nil
    self._kbOpenInited = nil
    self._kbCloseInited = nil
    self._kbCheckInited = nil
    self._fwUiInited = nil
    self._fwRegList = nil
    self._fwRankList = nil
    self:ClearRoleModel()
end

--- 界面销毁时调用
function kbzlPanel:Destroy()
    -- 清理资源
end



return kbzlPanel
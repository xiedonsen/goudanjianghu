local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local BossFuBenLeftPanl = class("BossFuBenLeftPanl", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local Boss_FuBen_data = require("game_config/cfgcsv/Boss_FuBen_data")

local BossFuBenLeftData = SL:RequireFile("FGUILayout/Apanl/BossFuBenLeftData") -- 引入数据层

local function fubenTimeOut()                                   -- 更新副本倒计时显示     
    local curtime = os.time()                                    
    local state = BossFuBenLeftData:Get():GetState()
    if not state.StopTime then                           -- 初始默认半小时
        state.StopTime = 1800 + curtime
    end
    local sytime = state.StopTime - curtime
    if sytime >= 0 and BossFuBenLeftPanl.Instance and FGUI:getVisible(BossFuBenLeftPanl.Instance.component) then
        local statestr = SL:SecondToHMS(sytime, true, true)
        FGUI:GTextField_setText(BossFuBenLeftPanl.Instance._ui.daojishi1, statestr)
        FGUI:setVisible(BossFuBenLeftPanl.Instance._ui.daojishi1, not BossFuBenLeftPanl.Instance.MidTimeShow)
        FGUI:setVisible(BossFuBenLeftPanl.Instance._ui.daojishi2, BossFuBenLeftPanl.Instance.MidTimeShow)
        FGUI:GTextField_setText(BossFuBenLeftPanl.Instance._ui.daojishi2, "结束倒计时："..sytime.."秒")
        if sytime == 0 then
            BossFuBenLeftData:Get():RequestLeaveFuBenMap()
            FGUI:Close("Apanl", "BossFuBenLeftPanl")
        end
    end
end

function BossFuBenLeftPanl:Create()
    BossFuBenLeftPanl.Instance = self

    self._ui = FGUI:ui_delegate(self.component)
    self._dataSubscriptions = {}

    -- 根节点不拦截空白区域点击，避免挡住技能/背包/摇杆
    if self.component then
        FGUI:setOpaque(self.component, false)
    end

    self.tanchuangSelected = FGUI:getController(self.component,"tanchuang")                     -- 弹窗显示控制器
    self.tanchuangPanl = FGUI:ui_delegate(self._ui.panl_tanchuang)                              -- 弹窗面板组件
    
    FGUI:setOnClickEvent(self._ui.btn_fanhui, function()     -- 关闭按钮
        FGUI:Controller_setSelectedIndex(self.tanchuangSelected, self.tanchuangSelected.selectedIndex == 1 and 1 or 1)
    end)
    
    FGUI:GTextField_setText(self.tanchuangPanl.text, "是否直接退出副本,取消后可点击返回按钮再次退出")
    
    FGUI:setOnClickEvent(self.tanchuangPanl.n2, function()          -- 关闭弹窗
        FGUI:Controller_setSelectedIndex(self.tanchuangSelected, self.tanchuangSelected.selectedIndex == 0 and 0 or 0)
    end)
    
    FGUI:setOnClickEvent(self.tanchuangPanl.btn_cancel, function()  -- 关闭弹窗
        FGUI:Controller_setSelectedIndex(self.tanchuangSelected, self.tanchuangSelected.selectedIndex == 0 and 0 or 0)
    end)
    
    FGUI:setOnClickEvent(self.tanchuangPanl.btn_ok, function()      -- 确定返回
        BossFuBenLeftData:Get():RequestLeaveFuBenMap()
        FGUI:Close("Apanl", "BossFuBenLeftPanl")
    end)
    
    SL:schedule(self._ui.bg, fubenTimeOut, 1)             -- 添加节点定时器
    self.MidTimeShow = false                              -- 中间倒计时默认不显示
    self:UpdateInfo()

    -- 隐藏主界面左侧任务栏
    MainAssistData:ChangeShow(false)
end
function BossFuBenLeftPanl:Enter(data)
    -- 订阅数据层事件
    self._dataSubscriptions["challenge_success"] = BossFuBenLeftData:Get():Subscribe("challenge_success", handler(self, self.OnChallengeSuccess))
    self._dataSubscriptions["challenge_failed"] = BossFuBenLeftData:Get():Subscribe("challenge_failed", handler(self, self.OnChallengeFailed))
    
    -- 从数据层获取并更新信息
    self:UpdateInfo()
end

function BossFuBenLeftPanl:Exit()
    
end

function BossFuBenLeftPanl:Destroy()                        -- 界面销毁时调用
    -- 取消数据订阅
    for _, token in pairs(self._dataSubscriptions) do
        BossFuBenLeftData:Get():Unsubscribe(token)
    end
    self._dataSubscriptions = {}
    
    -- 显示主界面左侧任务栏
    self:LeftMainShow()
    -- 清理单例引用
    if BossFuBenLeftPanl.Instance == self then
        BossFuBenLeftPanl.Instance = nil
    end
end
-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------
function BossFuBenLeftPanl:UpdateInfo()
    local state = BossFuBenLeftData:Get():GetState()
    state.MonIndex = state.MonIndex or 1
    
    FGUI:GTextField_setText(self._ui.title, Boss_FuBen_data[state.MonIndex]['monname'].."副本")
    local str = "击杀任务<br>"
    str = str .. "击杀目标"..Boss_FuBen_data[state.MonIndex]['monname'].."<br>"
    str = str .. "掉落预览"
    FGUI:GRichTextField_setText(self._ui.info, str)
    
    for i=1,3 do
        local itemData = SL:GetValue("ITEM_DATA", Boss_FuBen_data[state.MonIndex]['fubenItemShow'][i])
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = true --双击事件回调
        extData.bgVisible = true --背景隐藏
        local itemobj = ItemUtil:ItemShow_Create(itemData, self._ui['itemshow'..i], extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
end

-- 显示主界面左侧任务栏 
function BossFuBenLeftPanl:LeftMainShow()
    MainAssistData:ChangeShow(true)
end

-------------------------------↓↓↓ 网络消息 ↓↓↓---------------------------------------
-- 挑战成功回调
function BossFuBenLeftPanl:OnChallengeSuccess(data)
    self.MidTimeShow = true                              -- 显示倒计时
    FGUI:Controller_setSelectedIndex(self.tanchuangSelected, self.tanchuangSelected.selectedIndex == 1 and 1 or 1)
end

-- 挑战失败回调
function BossFuBenLeftPanl:OnChallengeFailed(data)
    FGUI:Controller_setSelectedIndex(self.tanchuangSelected, self.tanchuangSelected.selectedIndex == 0 and 0 or 0)
    FGUI:Close("Apanl", "BossFuBenLeftPanl")
end

return BossFuBenLeftPanl
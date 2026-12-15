local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local hyyq_panl = class("hyyq_panl", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local hyyqshowent_cfg        =  require("game_config/cfgcsv/hyyqshowent_cfg")          -- 好友邀请物品展示配置

--- 界面创建时调用
function hyyq_panl:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self:InitUI()
end

--- 界面初始化
function hyyq_panl:InitUI()
    -- 关闭按钮点击事件
    FGUI:setOnClickEvent(self._ui.btn_close, function()
        FGUI:Close("hyyq", "hyyq_panl")
    end)
end


--- 界面打开时调用
function hyyq_panl:Enter(data)
    if not self._ui then return end
    
    self:DisplayGiftItems(data)
    
end

--- 界面刷新时调用
function hyyq_panl:Refresh(data)
    if not self._ui then return end

    self:DisplayGiftItems(data)
end

--- 显示礼包物品
function hyyq_panl:DisplayGiftItems(hyyqData)
    
    local sclevle = tonumber(hyyqData.sclevel) or 0    --首充礼包等级
    
    for i, item in ipairs(hyyqshowent_cfg) do
        local itemid = item.itemid
        local cont   = item.cont
        
        local itemData = SL:GetValue("ITEM_DATA", itemid)
        if itemData and self._ui["hyyq_item" .. i] then
            local extData = {
                hideTip = false,
                itemTipData = itemData,
                clickCallback = false,
                doubleClickCallback = true,
                bgVisible = true,
                OverLap = cont
            }
            ItemUtil:ItemShow_Create(itemData, self._ui["hyyq_item" .. i], extData)
        end
    end
    
    self:hyyqbtnsetVisb(hyyqData)   --设置领取按钮显示
    
    if sclevle >= 6 then
        FGUI:GTextField_setText(self._ui.n130, tostring(hyyqData.inviteCode)) 
    end
    
    FGUI:setOnClickEvent(self._ui.hyyq_btn_yq, function()
        local cdk = FGUI:GTextInput_getText(self._ui.n140)
        if cdk == nil or string.len(cdk) == 0 then
            return
        end
        SL:SendNetMsg(21021, 9, 9, 0, SL:JsonEncode({msgid = "好友邀请",cdk = cdk}))
    end)
    
    FGUI:GTextField_setText(self._ui.n131, tostring(hyyqData.inviteCount))
end

--- 设置领取按钮显示
function hyyq_panl:hyyqbtnsetVisb(hyyqData)
    local inviteCount = tonumber(hyyqData.inviteCount) or 0
    local permanentStr = tostring(hyyqData.permanentRewards or "")
    local dailyState = tonumber(hyyqData.dailyState) or 0
    
    -- 1~6 永久奖励是否已领（按你的 string 格式 ",1,5," 判断）
    local function isPermClaimed(threshold)
        return string.find("," .. permanentStr .. ",", "," .. tostring(threshold) .. ",", 1, true) ~= nil
    end
    
    -- 按钮配置：索引 -> 所需邀请人数
    local btnConfig = {
        [1] = 1,
        [2] = 5,
        [3] = 10,
        [4] = 50,
        [5] = 150,
        [6] = 500,
        [7] = 50,
        [8] = 300,
    }
    
    for i = 1, 8 do
        local btnName = "hyyq_btn_" .. i
        local itembtn = self._ui[btnName]
        local itembtnok = self._ui["hyyq_btn_ok_" .. i]
        if itembtn then
            local required = btnConfig[i]
            local isReach = (inviteCount >= required)
            
            -- 根据是否达到条件设置可见性
            FGUI:setVisible(itembtn, isReach)
            
            if isPermClaimed(required) and i < 7 then
                FGUI:setVisible(itembtnok, true)
            elseif isReach then     -- 如果达到条件，绑定点击事件（否则无需绑定，因为不可见）
                FGUI:setOnClickEvent(itembtn, function()
                    SL:SendNetMsg(21021, 9, 9, i, SL:JsonEncode({msgid = "好友邀请"}))
                end)
            end

            if i == 7 and (dailyState == 1 or dailyState == 3) then
               FGUI:setVisible(itembtnok, true)
            elseif i == 8 and (dailyState == 2 or dailyState == 3) then
                FGUI:setVisible(itembtnok, true)
            end
            
        end
    end
end

--- 界面关闭时调用
function hyyq_panl:Exit()
    
end

--- 界面销毁时调用
function hyyq_panl:Destroy()
    -- 清理资源
end

return hyyq_panl
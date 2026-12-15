local GuideInfo      = require("game_config/cfgcsv/GuideInfo")        -- 引导主ID
local GuideStep      = require("game_config/cfgcsv/GuideStep")        -- 引导步骤ID
-- 其他配置表
local EquipQHItemTab = require("game_config/cfgcsv/EquipQHItemTab")
local EquipQHTab = require("game_config/cfgcsv/EquipQHTab")
local EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
local duanzaoPos = {  -- 锻造功能 不同页签显示的装备 [StdMode] = pos  7强化  8合成
    [7]={[5]={0},[3]={1},[8]={4,7},[9]={6},[51]={5},[54]={13}},
    [8]={[5]={0},[3]={1},[8]={4,7},[9]={6},[51]={5},[53]={12}},
    [13]={[5]={0},[3]={1},[8]={4,7},[9]={6},[51]={5},[53]={12},[54]={13}},
}
local duanzaoPosIndex = {  -- 锻造功能 不同页签显示的装备对应的表格index
    [7]={[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[54]=6},
    [8]={[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[53]=6},
    [13]={[5]=1,[3]=2,[8]=3,[9]=4,[51]=5,[53]=6,[54]=6},
}
-- 引导：读装备强化/合成进度（身上或背包数据结构通用）
local function guideReadQHHC(equipData)
    local yhcnum, zsqhlv = 0, 0
    local maxhcnum = equipData.SyntheticStone or 0
    if equipData.Values then
        for j = 1, #equipData.Values do
            if equipData.Values[j]["Id"] == 2 then
                yhcnum = equipData.Values[j]["Value"]
            elseif equipData.Values[j]["Id"] == 0 then
                zsqhlv = equipData.Values[j]["Value"]
            end
        end
    else
        yhcnum = equipData.hcnum or 0
        zsqhlv = equipData.qhlv or 0
        maxhcnum = equipData.SyntheticStone or maxhcnum
    end
    return yhcnum, maxhcnum, zsqhlv
end

-- 是否「选装备」这一步（强化/合成，含 PC 步骤号）
local function guideIsSelectEquipStep(guideMainID, curStepID)
    if guideMainID == 8 or guideMainID == 13 then
        return curStepID == 1000802 or curStepID == 2000202 or curStepID == 2000201
    end
    if guideMainID == 7 or guideMainID == 13 then
        return curStepID == 1000703 or curStepID == 2000103 or curStepID == 2000102
    end
    return false
end
-- 是否「选强化石」这一步（含端游步骤号）
local function guideIsSelectQHStoneStep(curStepID)
    return curStepID == 1000705 or curStepID == 2000104
end

-- 是否「选合成石」这一步（含端游步骤号）
local function guideIsSelectHCStoneStep(curStepID)
    return curStepID == 1000804 or curStepID == 2000203
end
local function guideMatchSelectEquip(guideMainID, curStepID, qhlv, hcnum, maxhcnum, maxqhlv)
    if (guideMainID == 8 or guideMainID == 13) and (curStepID == 1000802 or curStepID == 2000202 or curStepID == 2000201) then
        return qhlv == 0 and hcnum < maxhcnum and maxhcnum > 0
    end
    if (guideMainID == 7 or guideMainID == 13) and (curStepID == 1000703 or curStepID == 2000103 or curStepID == 2000102) then
        return qhlv < maxqhlv
    end
    return false
end

-- 从锻造界面背包列表找第一件符合条件的装备（武器+防具）
local function guideFindBagEquip(guideMainID, curStepID)
    local baglist = EquipDuanZaoData._bagItemList or {}
    for i = 1, #baglist do
        local ed = baglist[i]
        local stdmode = ed.StdMode or -1
        local posIndex = duanzaoPosIndex[guideMainID]
        if posIndex and posIndex[stdmode] then
            local tabIdx = posIndex[stdmode]
            local maxqhlv = (EquipQHTab and EquipQHTab[tabIdx] and EquipQHTab[tabIdx].maxLv) or 0
            local hcnum, maxhcnum, qhlv = guideReadQHHC(ed)
            if guideMatchSelectEquip(guideMainID, curStepID, qhlv, hcnum, maxhcnum, maxqhlv) then
                return i, stdmode
            end
        end
    end
    return 0, -1
end

-- PC：身上没有时从背包数据找（强化/合成选装备）
local function guideFindPcBagEquip(guideMainID, curStepID)
    local bagData = SL:GetValue("BAG_DATA") or {}
    for _, equipData in pairs(bagData) do
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", equipData, equipData.ID)
        if isequip then
            local stdmode = equipData.StdMode or -1
            local posIndex = duanzaoPosIndex[guideMainID]
            if posIndex and posIndex[stdmode] then
                local tabIdx = posIndex[stdmode]
                local maxqhlv = EquipQHTab[tabIdx] and EquipQHTab[tabIdx].maxLv or 0
                local hcnum, maxhcnum, qhlv = guideReadQHHC(equipData)
                if guideMatchSelectEquip(guideMainID, curStepID, qhlv, hcnum, maxhcnum, maxqhlv) then
                    return stdmode
                end
            end
        end
    end
    return -1
end
local BagSortPos = { -- 引导背包道具的 引导步骤id
    [1001502] = 1,
    [1001508] = 1,
    [1001604] = 1,
    [1001702] = 1,
}

-- 引导主界面初始化
local GuideMain = {
    GuideRight = "",            -- 引导界面右侧对象
    GuideRightTop = "",         -- 引导右上角对象
    GuideAssist = "",           -- 引导任务栏对象
    GuideMiniMap = "",          -- 引导小地图对象

    GuideNpcShop = "",          -- 引导NPC商店对象
    GuideBaiBaoGe = "",         -- 引导百宝阁对象

    GuideEquipTips = "",        -- 引导装备tips对象
    GuideItemTips = "",         -- 引导道具tips对象
    GuideItemTipsBase = "",     -- 引导道具tips详情对象

    GuidePcBag = "",            -- 引导PC背包对象
    GuidePcButtom = "",         -- 引导PC底部对象
    GuideBottom = "",            -- 引导手游底栏对象

    GuideNpc = "",              -- 引导NPC对象
    GuideQiangHua = "",         -- 引导强化界面对象

    GuideWuGong = "",           -- 引导武功对象
    GuideQiGong = "",           -- 引导气功对象
    GuideSkillTips = "",       -- 引导技能tips对象

    GuidePlayerInfo = "",       -- 引导玩家信息对象
    GuideBagPanl = "",          -- 引导背包面板对象
    GuideSimpleBagPanl = "",    -- 引导简单背包面板对象
    GuideStorage = "",          -- 引导仓库对象
    GuideCommonItemSplitDialog = "",            -- 引导通用道具拆分对话框对象
    GuideBagRecycle = "",  -- 引导背包回收面板对象
    GuideQuickSell = "",
    GuideTuLingFu = "",         -- 引导土灵符界面对象

    GuideStallMain = "",      -- 引导摊位主界面对象
    GuideStallCreat = "",     -- 引导摊位创建界面
    GuideStallShelf = "",     -- 引导摊位上架界面

    GuideCommonNumberInput = "",  -- 引导通用数字输入框

    GuideQuickItem = "",         -- 引导快捷栏道具对象
    GuideSetting = "",            -- 引导设置对象
    GuideSetFight = "",           -- 引导设置战斗页面对象


    GuideMovieOBJ = "",        -- 引导动画对象
}
-- GuideMain.GuideSkillTips
-- 打开引导ID  ssrGuideMain
function GuideMain:OpenGuide(GuideID)
    local isPC = SL:GetValue("IS_PC_OPER_MODE")
    if isPC then
        self.Guide_Step_Tab  =  GuideInfo[GuideID]['Guide_Step_PC'] or {}              -- 引导步骤
    else
        self.Guide_Step_Tab  =  GuideInfo[GuideID]['Guide_Step'] or {}              -- 引导步骤
    end
    self.isPC = isPC
    self.Job = SL:GetValue("JOB")
    self.Sex = SL:GetValue("SEX")
    self.Guide_Step_Num  =  #self.Guide_Step_Tab or 0                           -- 引导步骤数量
    if self.Guide_Step_Num == 0 then return end                                 -- 没有引导步骤则返回
    self.GuideMainID    = GuideID or 1                                          -- 引导主ID
    self.CurIndex      = 1                                                      -- 当前引导步骤
    self.CurStepID     = self.Guide_Step_Tab[self.CurIndex] or 0                -- 当前引导步骤ID   
    self.BagItemIndex = 0                                                       -- 引导PCEquipBar背包道具索引  大于0代表要引导
    self.SelectEquipStdmode = -1                                                -- 引导锻造功能选择装备的StdMode                                    
    self:GuideStep(self.CurStepID)
    -- pc强化道具选择特殊处理
    -- if isPC and GuideID == 7 then  -- 强化石
    --     local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") 
    --     for k ,v in pairs(bagData) do
    --         if v and EquipQHItemTab[v.ID] then
    --             local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
    --             if itemtype == 5 then
    --                 self.BagItemIndex = k
    --                 break
    --             end
    --         end
    --     end
    -- elseif isPC and GuideID == 8 then -- 合成石类 非热血石
    --     local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") 
    --     for k ,v in pairs(bagData) do
    --         if v and EquipQHItemTab[v.ID] then
    --             local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
    --             local limitpos = EquipQHItemTab[v.ID]['limitpos'] or 0
    --             if itemtype == 3 and limitpos[1] ~= 54 then
    --                 self.BagItemIndex = k
    --                 break
    --             end
    --         end
    --     end
    -- end
end

-- 引导步骤  GuideMain:OpenGuide(1)
function GuideMain:GuideStep(GuideID)
    self.CurStepID     = GuideID or 0                                           -- 当前引导步骤ID
    self.GuideMainType = GuideStep[self.CurStepID]['GuideMainType'] or 0        -- 主界面控件类型
    self.autotime      = GuideStep[self.CurStepID]['autotime'] or -1            -- 自动执行时间
    self.maskGraph     = GuideStep[self.CurStepID]['Is_Frame'] or 1             -- 框体类型 0 圆形 1 矩形
    self.dir           = GuideStep[self.CurStepID]['ArrowPosition'] or 3        -- 箭头位置 1右2右下3下4左下5左6左上7上8右上
    self.guideDesc     = GuideStep[self.CurStepID]['GuideText'] or ""           -- 引导描述
    self.hideMask      = GuideStep[self.CurStepID]['hideMask'] or 0             -- 是否隐藏遮罩 0显示 1隐藏
    self:OpenGuideMainType(self.CurStepID)                                      -- 展开主界面控件

end

-- 展开主界面控件类型
function GuideMain:OpenGuideMainType(GuideID)
    local IsDealy = false                                                        -- 是否延迟执行  如果有展开右下右上需要延迟执行
    -- 以下为展开主界面控件
    if self.GuideMainType == 1 then
        local selfObj = getVarByPath(GuideStep[self.CurStepID]['class'])
        FGUI:setVisible(selfObj._ui.righttopbg, true)               -- 显示右上角背景 
        FGUI:GButton_setSelected(selfObj._ui.shounabtn, false)      -- 关闭收纳按钮
        IsDealy = true
    elseif self.GuideMainType == 2 then
        local selfObj = getVarByPath(GuideStep[self.CurStepID]['class'])
        if selfObj._showSkill then
            selfObj:OnSwitch()
            IsDealy = true
        end
    end
    
    if IsDealy then
        SL:ScheduleOnce(function()
            self:GuideProcess()
        end, 0.3)
    else
        self:GuideProcess()
    end
end


-- 具体引导过程
function GuideMain:GuideProcess()
    local objmain = getVarByPath(GuideStep[self.CurStepID]['class'])
    -- dump(objmain,GuideStep[self.CurStepID]['class'])
    local componentPath = GuideStep[self.CurStepID]['Component'] or ""
    -- pc端 强化合成特殊处理
    if duanzaoPos[self.GuideMainID] and self.isPC and componentPath == "_ui.pos1" then
        local datapos = duanzaoPos[self.GuideMainID]
        local isNewComponent = false
        for k,v in pairs(datapos) do
            for i=1,#v do
                local equipData = SL:GetValue("EQUIP_DATA_BY_POS", v[i])
                if equipData then
                    local yhcnum,maxhcnum,zsqhlv = 0,equipData.SyntheticStone or 0,0
                    local index = duanzaoPosIndex[self.GuideMainID][k]
                    local maxqhlv = EquipQHTab[index] and EquipQHTab[index].maxLv or 0
                    for j = 1, #equipData.Values do
                        if equipData.Values[j]['Id'] == 2 then
                            yhcnum = equipData.Values[j]['Value']
                        elseif equipData.Values[j]['Id'] == 0 then
                            zsqhlv = equipData.Values[j]['Value']
                        end
                    end
                    if self.GuideMainID == 8 and zsqhlv == 0 and (yhcnum < maxhcnum and maxhcnum > 0) then
                        componentPath = "_ui.pos"..v[i]+1
                        isNewComponent = true
                        self.SelectEquipStdmode = k
                        break
                    elseif self.GuideMainID == 7 and zsqhlv < maxqhlv then
                        componentPath = "_ui.pos"..v[i]+1
                        isNewComponent = true
                        self.SelectEquipStdmode = k
                        break
                    end
                end
            end
            if isNewComponent then
                break
            end
        end
        if not isNewComponent then
            local stdmode = guideFindPcBagEquip(self.GuideMainID, self.CurStepID)
            if stdmode > -1 then
                self.SelectEquipStdmode = stdmode
                if self.CurStepID == 2000102 or self.CurStepID == 2000201 then
                    componentPath = "_ui.list_bag"
                    self.BagItemIndex = 0
                    local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") or {}
                    for k, v in pairs(bagData) do
                        if v and SL:GetValue("BAG_ITEM_IS_EQUIP", v, v.ID) and (v.StdMode or -1) == stdmode then
                            self.BagItemIndex = k
                            break
                        end
                    end
                elseif guideIsSelectEquipStep(self.GuideMainID, self.CurStepID) then
                    componentPath = "rightbg.xzequip"
                end
                isNewComponent = true
            end
        end

        if (self.GuideMainID == 7 or self.GuideMainID == 13) and guideIsSelectQHStoneStep(self.CurStepID) and self.SelectEquipStdmode > -1 then  -- 强化石
            local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") 
            for k ,v in pairs(bagData) do
                if v and EquipQHItemTab[v.ID] then
                    local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
                    if itemtype == 5 then
                        self.BagItemIndex = k
                        break
                    end
                end
            end
        elseif (self.GuideMainID == 8 or self.GuideMainID == 13) and guideIsSelectHCStoneStep(self.CurStepID) and self.SelectEquipStdmode > -1 then -- 合成石类
            local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") 
            for k ,v in pairs(bagData) do
                if v and EquipQHItemTab[v.ID] then
                    local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
                    local limitposTab = EquipQHItemTab[v.ID]['limitpos'] or 0
                    if itemtype == 3 then
                        for j=1,#limitposTab do
                            if limitposTab[j] == self.SelectEquipStdmode then
                                self.BagItemIndex = k
                                break
                            end
                        end
                        if self.BagItemIndex > 0 then
                            break
                        end
                    end
                end
            end
        end
    end
    -- 端游：选强化石/合成石（步骤指向 list_bag）
    if duanzaoPos[self.GuideMainID] and self.isPC and componentPath == "_ui.list_bag" then
        if (self.GuideMainID == 7 or self.GuideMainID == 13) and guideIsSelectQHStoneStep(self.CurStepID) then
            local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") or {}
            for k, v in pairs(bagData) do
                if v and EquipQHItemTab[v.ID] then
                    local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
                    if itemtype == 5 then
                        self.BagItemIndex = k
                        break
                    end
                end
            end
        elseif (self.GuideMainID == 8 or self.GuideMainID == 13) and guideIsSelectHCStoneStep(self.CurStepID) and self.SelectEquipStdmode > -1 then
            local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") or {}
            for k, v in pairs(bagData) do
                if v and EquipQHItemTab[v.ID] then
                    local itemtype = EquipQHItemTab[v.ID]['itemtype'] or 0
                    local limitposTab = EquipQHItemTab[v.ID]['limitpos'] or {}
                    if itemtype == 3 then
                        for j = 1, #limitposTab do
                            if limitposTab[j] == self.SelectEquipStdmode then
                                self.BagItemIndex = k
                                break
                            end
                        end
                        if self.BagItemIndex > 0 then
                            break
                        end
                    end
                end
            end
        end
    end
    local obj = getVarFromObj(objmain, componentPath)
    if objmain and obj and objmain ~= "" then
        if self.isPC and componentPath == "_ui.list_bag" and self.BagItemIndex > 0 and obj then
            local listNum = FGUI:GList_getNumItems(obj)
            if self.BagItemIndex > listNum then
                SL:OnGuideEnd()
                return
            end
            obj = FGUI:GetChildAt(obj, self.BagItemIndex - 1)
            self.BagItemIndex = 0
        end
        local listIndex = tonumber(GuideStep[self.CurStepID]['ListComponent']) or 0
        -- 特殊处理 锻造功能 不同页签显示的装备 选择身上符合条件的装备对应的列表里的idx
        if duanzaoPos[self.GuideMainID] and not self.isPC and self.BagItemIndex == 0 and listIndex == -1 then
            -- 手机端选择装备
            local duanzaodata = EquipDuanZaoData._equipList
            for i=1,#duanzaodata do
                local hcnum = duanzaodata[i].hcnum or 0
                local qhlv  = duanzaodata[i].qhlv or 0
                local maxhcnum = duanzaodata[i].SyntheticStone or 0
                local index = duanzaoPosIndex[self.GuideMainID][duanzaodata[i].StdMode]
                local maxqhlv = EquipQHTab[index] and EquipQHTab[index].maxLv or 0
                if  (self.GuideMainID == 8 or self.GuideMainID == 13) and (self.CurStepID == 1000802) and qhlv == 0 and (hcnum < maxhcnum and maxhcnum > 0) then
                    self.SelectEquipStdmode = duanzaodata[i].StdMode
                    -- print("特殊处理特殊处理i",i,self.GuideMainID,self.CurStepID)
                    obj = FGUI:GetChildAt(obj,i-1)
                    break
                elseif (self.GuideMainID == 7 or self.GuideMainID == 13) and (self.CurStepID == 1000703) and qhlv < maxqhlv then
                    self.SelectEquipStdmode = duanzaodata[i].StdMode
                    obj = FGUI:GetChildAt(obj,i-1)
                    break
                end
            end
            if self.SelectEquipStdmode < 0 and guideIsSelectEquipStep(self.GuideMainID, self.CurStepID) then
                local bagIdx, stdmode = guideFindBagEquip(self.GuideMainID, self.CurStepID)
                if bagIdx > 0 then
                    self.SelectEquipStdmode = stdmode
                    local bagList = getVarFromObj(objmain, "ListBag")
                    if bagList and bagList ~= "" then
                        obj = bagList
                        local listNum = FGUI:GList_getNumItems(obj)
                        if bagIdx <= listNum then
                            obj = FGUI:GetChildAt(obj, bagIdx - 1)
                        elseif obj and FGUI:GList_getNumItems(obj) > 0 then
                            obj = FGUI:GetChildAt(obj, 0)
                        else
                            SL:OnGuideEnd()
                            return
                        end
                    elseif obj and FGUI:GList_getNumItems(obj) > 0 then
                        obj = FGUI:GetChildAt(obj, 0)
                    else
                        SL:OnGuideEnd()
                        return
                    end
                else
                    SL:ShowSystemTips("请先穿戴可强化的装备，或将装备放入锻造背包")
                    if obj and FGUI:GList_getNumItems(obj) > 0 then
                        obj = FGUI:GetChildAt(obj, 0)
                        local duanzaodata = EquipDuanZaoData._equipList or {}
                        if duanzaodata[1] then
                            self.SelectEquipStdmode = duanzaodata[1].StdMode or -1
                        end
                    else
                        SL:OnGuideEnd()
                        return
                    end
                end
            end

            -- 手机端选择材料
            if (self.GuideMainID == 7 or self.GuideMainID == 13) and (self.CurStepID == 1000705) and self.SelectEquipStdmode > -1 then  -- 强化石
                local duanzaobagdata = EquipDuanZaoData._bagItemList
                for i=1,#duanzaobagdata do
                    local itemtype = EquipQHItemTab[duanzaobagdata[i].ID]['itemtype'] or 0
                    if itemtype == 5 then
                        self.BagItemIndex = i
                        break
                    end
                end
            elseif (self.GuideMainID == 8 or self.GuideMainID == 13) and guideIsSelectHCStoneStep(self.CurStepID) and self.SelectEquipStdmode > -1 then -- 合成石类
                local duanzaobagdata = EquipDuanZaoData._bagItemList
                for i=1,#duanzaobagdata do
                    if duanzaobagdata[i] and EquipQHItemTab[duanzaobagdata[i].ID] then
                        local itemtype = EquipQHItemTab[duanzaobagdata[i].ID]['itemtype'] or 0
                        local limitposTab = EquipQHItemTab[duanzaobagdata[i].ID]['limitpos'] or 0
                        if itemtype == 3 then
                            for j=1,#limitposTab do
                                if limitposTab[j] == self.SelectEquipStdmode then
                                    self.BagItemIndex = i
                                    break
                                end
                            end
                            if self.BagItemIndex > 0 then
                                break
                            end
                        end
                    end
                end
            elseif (self.GuideMainID == 8 or self.GuideMainID == 13) and (self.CurStepID == 1000707 or self.CurStepID == 1000806) and self.SelectEquipStdmode > -1  then -- 幸运符
                local duanzaobagdata = EquipDuanZaoData._bagItemList
                for i=1,#duanzaobagdata do
                    local itemId = duanzaobagdata[i].ID or 0
                    if itemId >= 185 and itemId <= 189 then
                        self.BagItemIndex = i
                        break
                    end
                end
            end
            if self.BagItemIndex > 0 then
                local listNum = FGUI:GList_getNumItems(obj)
                if self.BagItemIndex > listNum then
                    SL:OnGuideEnd()
                    return
                end
                obj = FGUI:GetChildAt(obj, self.BagItemIndex - 1)
                self.BagItemIndex = 0
            elseif guideIsSelectEquipStep(self.GuideMainID, self.CurStepID) then
                -- 选装备：obj 已设好，这里不要再 GetChildAt
            elseif listIndex < 0 and (guideIsSelectQHStoneStep(self.CurStepID) or guideIsSelectHCStoneStep(self.CurStepID)) then
                if self.GuideMainID == 7 or self.GuideMainID == 13 then
                    SL:ShowSystemTips("请先在背包准备强化石")
                else
                    SL:ShowSystemTips("请先在背包准备合成石")
                end
            elseif listIndex < 0 and guideIsSelectEquipStep(self.GuideMainID, self.CurStepID) then
                SL:ShowSystemTips("请先穿戴可强化/合成的装备")
                if obj and FGUI:GList_getNumItems(obj) > 0 then
                    obj = FGUI:GetChildAt(obj, 0)
                else
                    SL:OnGuideEnd()
                    return
                end
            elseif listIndex < 0 then
                SL:OnGuideEnd()
                return
            end
        else
            local ListComponent = GuideStep[self.CurStepID]['ListComponent']
            if self.CurStepID == 1000602 then
                local inputobj = getVarFromObj(objmain, "_purchasePanel._ui.input_count")
                FGUI:GTextInput_setText(inputobj,10)
                objmain._purchasePanel._inputNum = 10
                objmain._purchasePanel:UpdatePriceShow()
            elseif self.CurStepID == 1001904 then
                local inputobj = getVarFromObj(objmain, "_purchasePanel._ui.input_count")
                FGUI:GTextInput_setText(inputobj,2)
                objmain._purchasePanel._inputNum = 2
                objmain._purchasePanel:UpdatePriceShow()
            elseif self.CurStepID == 1001101 then
                if self.Job == 5 then
                    ListComponent = 0+self.Sex
                elseif self.Job == 6 then
                    ListComponent = 2+self.Sex 
                elseif self.Job == 2 then
                    ListComponent = 4+self.Sex 
                elseif self.Job == 1 then
                    ListComponent = 6+self.Sex 
                elseif self.Job == 4 then
                    ListComponent = 8+self.Sex 
                end
            end

            if ListComponent then       -- 特殊组件获取 如列表
                if tonumber(ListComponent) < 0 and BagSortPos[self.CurStepID] then
                    self.BagItemIndex = 1
                    local itemid = -tonumber(ListComponent)
                    local bagData = SL:GetValue("BAG_SORT_POS_DATA_DIC") 
                    for k ,v in pairs(bagData) do
                        if v.ID == itemid then
                            self.BagItemIndex = k
                            break
                        end
                    end
                end
                if self.CurStepID == 1000702 then
                    obj = FGUI:GetChildAt(obj,1)
                elseif self.CurStepID == 1001804 then
                    obj = FGUI:GComboBox_getDropdown(obj)
                    obj = FGUI:GetChild(obj,"list")
                    obj = FGUI:GetChildAt(obj,ListComponent)
                else
                    local listNum = FGUI:GList_getNumItems(obj)
                    local curIndex = self.BagItemIndex > 0 and (self.BagItemIndex-1) or tonumber(ListComponent)
                    if curIndex < 0 or curIndex + 1 > listNum then
                        SL:OnGuideEnd()
                        return
                    end
                    -- 虚拟列表：先滚到目标格，再取渲染子节点
                    FGUI:GList_scrollToView(obj, curIndex, false, true)
                    local childIdx = FGUI:GList_itemIndexToChildIndex(obj, curIndex)
                    local childNum = FGUI:GetChildCount(obj)
                    if childIdx < 0 or childIdx >= childNum then
                        SL:OnGuideEnd()
                        return
                    end
                    obj = FGUI:GetChildAt(obj, childIdx)
                    if self.BagItemIndex > 0 then
                        self.BagItemIndex = 0
                    end
                end
            end
        end
        
        if GuideStep[self.CurStepID]['Component2'] then       -- 特殊引导组件获取 如列表中的列表的第几个item
            componentPath = GuideStep[self.CurStepID]['Component2'] or ""
            obj = FGUI:GetChild(obj, componentPath)
            if GuideStep[self.CurStepID]['ListComponent2'] then       -- 特殊组件获取 如列表
                local listNum = FGUI:GList_getNumItems(obj)
                local curIndex = tonumber(GuideStep[self.CurStepID]['ListComponent2'])
                if curIndex + 1 > listNum then
                    SL:OnGuideEnd()
                    return
                end
                obj = FGUI:GetChildAt(obj,curIndex)
            end
        end
        
    else
        SL:OnGuideEnd()
        return
    end
    
    -- 以下为引导相关代码已被注释 测试
    local guideT3 = requireFGUILayout("Guide/GuideTask").new({
        guideWidget = obj,
        dir = self.dir,
        maskGraph = self.maskGraph,
        fireWidgetClick = false,         -- 点击背景是否触发guideWidget的Click事件
        guideDesc =self.guideDesc,
        autoExecute = self.autotime,
        hideMask = self.hideMask == 1,
        -- autoExecuteTick = fun ction()    --自动执行引导任务回调
            
        -- end,        
        clickCB = function()
            local StepTime = GuideStep[self.CurStepID]['StepTime'] or 0.3
            SL:OnGuideEnd()
            if self.Guide_Step_Tab[self.CurIndex + 1] then
                self.CurIndex = self.CurIndex + 1
                if self.CurStepID == 1000702 then
                    --local obj = FGUI:GetChildAt(self._ui.List_equip, 0)
                    FGUI:GButton_FireClick(obj, true, true) -- 触发按钮点击事件       
                end
            else
                return
            end
            SL:ScheduleOnce(function()
                GuideMain:GuideStep(self.Guide_Step_Tab[self.CurIndex])
            end, StepTime)
        end
    })
    FGUIFunction:OpenGuideUI(guideT3)
end
-- 将路径字符串转换为对应的变量
function getVarByPath(path)
    -- 分割路径字符串（按 "." 分割）
    local parts = {}
    for part in string.gmatch(path, "[^%.]+") do
        table.insert(parts, part)
    end
    -- 从全局环境开始逐层查找
    local current = _G      -- _G 是 Lua 中的全局环境表
    local currentMain = _G  -- _G 是 Lua 中的全局环境表
    for _, part in ipairs(parts) do
        current = current[part]
        -- 如果中间某一层不存在，直接返回 nil
        if _ <= 2 then
            currentMain = currentMain[part]
        end
        if current == nil then
            return currentMain, nil, "路径不存在: " .. part
        end
    end
    return currentMain, current
end

-- 从指定对象开始，根据路径字符串访问属性
function getVarFromObj(obj, path)
    -- 分割路径字符串（按 "." 分割）
    local parts = {}
    for part in string.gmatch(path, "[^%.]+") do
        table.insert(parts, part)
    end
    
    -- 从指定对象开始逐层查找
    local current = obj
    for _, part in ipairs(parts) do
        current = current[part]
        -- 如果中间某一层不存在，直接返回 nil
        if current == nil then
            return nil, "路径不存在: " .. part
        end
    end
    
    return current
end


return GuideMain
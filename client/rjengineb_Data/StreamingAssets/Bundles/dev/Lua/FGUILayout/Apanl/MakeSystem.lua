--[[
    MakeSystem.lua
    首饰融合（制造）主逻辑
--]]
local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MakeSystem = class("MakeSystem", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemBase = SL:RequireFile("FGUILayout/Item/ItemBase")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local MakeItemTab = require("game_config/cfgcsv/MakeItemTab")
local MakeItemPage = require("game_config/cfgcsv/MakeItemPage")

-- 玩家性别和职业
local sex = SL:GetValue("SEX") + 1
local playjob = SL:GetValue("JOB")
-- 页面数据缓存
local pagetab = {}
local xzbagequiplist = {}
-- 创建UI及初始化
function MakeSystem:Create()
    -- 初始化玩家性别和职业
    sex = SL:GetValue("SEX") + 1          -- 玩家性别 1男2女
    playjob = SL:GetValue("JOB")              -- 玩家职业 1弓手,2枪客,3刺客,4医生,5刀客,6剑客
    MakeSystemUI.CCUI = self
    self.opendzstate = 0
	self._ui = FGUI:ui_delegate(self.component)
    FGUI:SetCloseUIWhenClickOutside(self)

    self:GetPageInfo()

    FGUI:setOnClickEvent(self._ui.closebtn, function()  --关闭按钮
        FGUI:Close("Apanl", "MakeSystem")
    end)

    self.pageControlle = FGUI:getController(self.component, "page")
    FGUI:Controller_setSelectedIndex(self.pageControlle, 0)
    self.pageControlle.selectedIndex = 0
    if self._ui.List_Page then
        FGUI:setVisible(self._ui.List_Page, false)
    end


    self.tanchuangControlle = FGUI:getController(self.component,"tanchuang")
    self.tanchuangControlle.selectedIndex = 0

    self.gxhdbg = FGUI:ui_delegate(self._ui.panl_gxhd)
    
    FGUI:setOnClickEvent(self.gxhdbg.closepanl, function()  --关闭按钮
        FGUI:Controller_setSelectedIndex(self.tanchuangControlle,0)
        if MakeSystem.dsqid then
            SL:UnSchedule(MakeSystem.dsqid)
            MakeSystem.dsqid = false
        end
    end)

    MakeSystem.self = self  --绑定组件

    self:ChangePage()
end
-- 获取页面信息并构建数据结构
function MakeSystem:GetPageInfo()
    pagetab = {}
    for i=1,#MakeItemPage do
        pagetab[i] = {MakeItemPage[i]['page1'],{},{}}
        for j=1,#MakeItemPage[i]['page2_arr'] do
            pagetab[i][2][j] = MakeItemPage[i]['page2_arr'][j]
            pagetab[i][3][j] = {}
        end
    end
    for k,v in pairs(MakeItemTab) do
        local flag = self:ConditionPD(v['conditionld_arr'][1],v['conditionld_arr'][2])
        if flag then
            local page1,page2 = v['page1'],v['page2']
            --print("page1=",page1,"  page2=",page2)
            local pdflag = true
            if pdflag and v['sex'] and sex ~= v['sex'] then
                pdflag = false
            end
            if pdflag and v['job'] and playjob ~= v['job'] then
                pdflag = false
            end
            if pdflag then
                table.insert(pagetab[page1][3][page2],k)
            end
        end
    end
    -- 子分类内按装备等级 35->60->80->100 排序
    for i=1,#pagetab do
        for j=1,#pagetab[i][3] do
            table.sort(pagetab[i][3][j], function(a, b)
                local la = self:GetItemSortLevel(a)
                local lb = self:GetItemSortLevel(b)
                if la ~= lb then
                    return la < lb
                end
                return a < b
            end)
        end
    end
    --dump(pagetab)
end
-- 条件判断
function MakeSystem:ConditionPD(param1,param2)
    if param1 == "等级" then
        local value=SL:GetValue("LEVEL")
        return value >= param2
    elseif param1 == "转职等级" then
        local value=SL:GetValue("RELEVEL")
        return value >= param2
    else
        local id = tonumber(string.match(param1, "%d+"))
        local value = SL:GetValue("U", id) or 0
        return value >= param2
    end
end
-- 取装备排序等级（ConditionId / Need 字段）
function MakeSystem:GetItemSortLevel(itemid)
    itemid = tonumber(itemid) or 0
    local itemData = SL:GetValue("ITEM_DATA", itemid)
    if not itemData then
        return itemid
    end
    if itemData.ConditionId and itemData.ConditionId > 0 then
        return itemData.ConditionId
    end
    if itemData.Need then
        local needLevel = tonumber(string.match(itemData.Need, "#(%d+)$"))
        if needLevel and needLevel > 0 then
            return needLevel
        end
    end
    return itemid
end
-- 是否货币类（银两/元宝等，数量可能极大）
function MakeSystem:isCurrencyItem(itemid)
    itemid = tonumber(itemid) or 0
    if itemid == 1 or itemid == 2 then
        return true
    end
    local itemData = SL:GetValue("ITEM_DATA", itemid)
    if itemData and itemData.StdMode == 0 then
        return true
    end
    return false
end
-- 材料数量：完整显示
function MakeSystem:formatMaterialNum(num)
    return tostring(tonumber(num) or 0)
end
-- 货币数量：万/亿缩写，避免超长被截断
function MakeSystem:formatCurrencyNum(num)
    num = tonumber(num) or 0
    if num >= 100000000 then
        local yi = num / 100000000
        if num % 100000000 == 0 then
            return string.format("%d亿", yi)
        else
            return string.format("%.1f亿", yi)
        end
    elseif num >= 10000 then
        local wan = num / 10000
        if num % 10000 == 0 then
            return string.format("%d万", wan)
        else
            return string.format("%.1f万", wan)
        end
    end
    return tostring(num)
end
-- 按物品类型选择显示格式
function MakeSystem:formatCostNum(num, itemid)
    if self:isCurrencyItem(itemid) then
        return self:formatCurrencyNum(num)
    end
    return self:formatMaterialNum(num)
end
-- 兼容旧调用
function MakeSystem:formatNum(num)
    return self:formatCurrencyNum(num)
end
-- 页面切换
function MakeSystem:ChangePage()
    -- 方案C：仅保留制造页，不启用分解
    if self.pageControlle then
        FGUI:Controller_setSelectedIndex(self.pageControlle, 0)
        self.pageControlle.selectedIndex = 0
    end
    self:DaZaoPanl()
    if self.page1tipsControlle then
        FGUI:Controller_setSelectedIndex(self.page1tipsControlle,self.page1tipsControlle.selectedIndex == 1 and 0 or 0)  --关闭tips
    end
end

-- 打造页面主逻辑
function MakeSystem:DaZaoPanl()
    self.rightbg = FGUI:ui_delegate(self._ui.panl_dz)
    --选中特殊装备列表
    self.selectspeitem = FGUI:ui_delegate(self.rightbg.selectspeitem)
    self.addpanlobj = self.selectspeitem.additemlist1
    FGUI:GList_itemRenderer(self.addpanlobj,handler(self,self.ListViewCellsEquipRenderer))
    FGUI:GList_setDefaultItem(self.addpanlobj,"ui://fgihxfyes9up6v")
    FGUI:GList_setVirtual(self.addpanlobj)
    FGUI:GList_setNumItems(self.addpanlobj, 50)

    --特殊材料选择
    self.page1selectequip = FGUI:getController(self._ui.panl_dz,"selectequip")
    FGUI:setOnClickEvent(self.rightbg['item6'],function()
        if self.SelectEquipCor == 1 then
            if self.addpanlobj then
                FGUI:GList_refreshVirtualList(self.addpanlobj)--刷新虚拟列表
            end
            FGUI:Controller_setSelectedIndex(self.page1selectequip,self.page1selectequip.selectedIndex == 1 and 0 or 1)
        else
            FGUI:Controller_setSelectedIndex(self.page1selectequip,self.page1selectequip.selectedIndex == 1 and 0 or 0) 
        end
    end)

    -- 主页签
    FGUI:GList_itemRenderer(self.rightbg['List_zhupage'],handler(self,self.ListzhupageRenderer))
    FGUI:GList_setDefaultItem(self.rightbg['List_zhupage'],"ui://fgihxfyes9up6t")
    FGUI:GList_setVirtual(self.rightbg['List_zhupage'])
    FGUI:GList_setNumItems(self.rightbg['List_zhupage'], #pagetab)
    FGUI:GList_setSelectedIndex(self.rightbg['List_zhupage'], 0)
    FGUI:GList_addOnClickItemEvent(self.rightbg['List_zhupage'], function(context)
        local index = FGUI:GList_getSelectedIndex(self.rightbg['List_zhupage'])
        for i=1,#pagetab do
            local obj = FGUI:GetChildAt(self.rightbg['List_zhupage'],i - 1)
            if index == i-1 then
                FGUI:GButton_setTitleColor(obj, "#ffff00")
            else
                FGUI:GButton_setTitleColor(obj, "#ffffff")
            end
        end
        self.page1Controlle = FGUI:getController(self._ui.panl_dz,"pagetype")
        FGUI:Controller_setSelectedIndex(self.page1Controlle,index)
        self.page1Controlle.selectedIndex = index
        FGUI:Controller_setSelectedIndex(self.page1selectequip,self.page1selectequip.selectedIndex == 1 and 0 or 0) 
        local compChild = FGUI:GTreeNode_getCell(self.page1treenode[index+1][1][1])
        FGUI:GButton_FireClick(compChild, true, true)
    end)
    local obj = FGUI:GetChildAt(self.rightbg['List_zhupage'],0)
    FGUI:GButton_setTitleColor(obj, "#ffff00")
    --self:GetAllBagData(56001)
    --dump(xzbagequiplist)
    -- 初始化打造相关变量
    self.page1selectitem = 0
    self.page1dzmaxnum = 0
    self.dzitemid = 0
    self.spedzequipmakeid = 0
    self.newitemmakeid = 0
    self.page1dznum = 0
    -- 构建树形结构
    if self.opendzstate == 0 then
        self.page1treenode = {}
        self.page1tree = {}
        for i=1,#pagetab do
            self.page1tree[i] = {}
            self.page1treenode[i] = {}
            self.rootTreeNode = FGUI:GTree_getRootNode(self.rightbg['List_zipage'..i])
            for j=1,#pagetab[i][2] do
                local parent = FGUI:GTreeNode_Create("ui://fgihxfyefovl6k",#pagetab[i][3][j]>0)
                FGUI:GTreeNode_addChild(self.rootTreeNode,parent)
                local comp = FGUI:GTreeNode_getCell(parent)
                self.page1treenode[i][j] = {}
                self.page1tree[i][j] = parent
                FGUI:getController(comp,"isHasChild").selectedIndex = #pagetab[i][3][j]>0 and 0 or 1
                local text_title = FGUI:GetChild(comp,"name")
                --print("pagetab[i][2][j]="..pagetab[i][2][j])
                FGUI:GTextField_setText(text_title,pagetab[i][2][j])
                --FGUIFunction:ScrollText_setString(text_title, pagetab[i][2][j],1, 0)
                
                FGUI:GTreeNode_setExpanded(parent,true)
                
                -- 子节点
                if #pagetab[i][3][j]>0 then
                    for target = 1,#pagetab[i][3][j] do
                        local child = FGUI:GTreeNode_Create("ui://fgihxfyefovl6o",false)
                        self.page1treenode[i][j][target] = child
                        FGUI:GTreeNode_addChild(parent,child)
                        local compChild = FGUI:GTreeNode_getCell(child)
                        local text_content = FGUI:GetChild(compChild,"name")
                        local itemname = SL:GetValue("ITEM_NAME", pagetab[i][3][j][target])
                        FGUIFunction:ScrollText_setString(text_content, itemname,1, 0)
            
                        self:UpdateItem(compChild, pagetab[i][3][j][target])
                        FGUI:setOnClickEvent(compChild,function()
                            self.dzitemid = pagetab[i][3][j][target]  --要打造道具id
                            self.page1selectitem = 0
                            self:DaZaoUpDate()  --清理选择更新
                        end)
                    end
                end
                -- 控制展开/折叠
                if j > 1 then
                    FGUI:GTreeNode_setExpanded(parent,false)
                    for target = 1,#pagetab[i][3][j] do
                        local child = self.page1treenode[i][j][target]
                        local compChild = FGUI:GTreeNode_getCell(child)
                        local text_content = FGUI:GetChild(compChild,"name")
                        local title = FGUI:GetChild(text_content, "title")
                        FGUI:stopAllActions(title)
                    end
                else
                    FGUI:GTreeNode_setExpanded(parent,false)  --必须折叠过才能选中树子控件单选状态？
                    FGUI:GTreeNode_setExpanded(parent,true)
                end
                FGUI:setOnClickEvent(comp,function()
                    local treetab = self.page1tree[i]
                    for q=1,#treetab do
                        local comp2 = FGUI:GTreeNode_getCell(treetab[q])
                        local isExpanded = FGUI:GTreeNode_getExpanded(parent)
                        if not isExpanded and comp2 == comp then
                            FGUI:GTreeNode_setExpanded(parent,true)
                            for target = 1,#pagetab[i][3][q] do
                                local child = self.page1treenode[i][q][target]
                                local compChild = FGUI:GTreeNode_getCell(child)
                                local text_content = FGUI:GetChild(compChild,"name")
                                local itemname = SL:GetValue("ITEM_NAME", pagetab[i][3][q][target])
                                --print("itemname="..itemname)
                                FGUIFunction:ScrollText_setString(text_content, itemname,1, 0)
                                if target == 1 then
                                    local compChild = FGUI:GTreeNode_getCell(self.page1treenode[i][q][target])
                                    FGUI:GButton_FireClick(compChild, true, true)
                                end
                            end
                        else
                            for target = 1,#pagetab[i][3][q] do
                                local child = self.page1treenode[i][q][target]
                                local compChild = FGUI:GTreeNode_getCell(child)
                                local text_content = FGUI:GetChild(compChild,"name")
                                local title = FGUI:GetChild(text_content, "title")
                                FGUI:stopAllActions(title)
                            end
                            FGUI:GTreeNode_setExpanded(treetab[q],false)
                        end
                    end
                    
                end)
            end
        end
        self.opendzstate = 1
        
    end
    local compChild = FGUI:GTreeNode_getCell(self.page1treenode[1][1][1])
    FGUI:GButton_FireClick(compChild, true, true)
    -- 选择特殊装备弹窗
    self.panl_additem = FGUI:ui_delegate(self.rightbg.selectspeitem)  
    FGUI:setOnClickEvent(self.panl_additem.bg,function()
        FGUI:Controller_setSelectedIndex(self.page1selectequip,self.page1selectequip.selectedIndex == 0 and 0 or 0)
    end)

    -- tips弹窗
    self.tipsbg = FGUI:ui_delegate(self.rightbg.panl_tip)
    self.page1tipsControlle = FGUI:getController(self._ui.panl_dz,"tips")
    self.tipinfoScro = FGUI:ui_delegate(self.tipsbg.infoScro)
    FGUI:GRichTextField_setText(self.tipinfoScro['n3'], MakeItemPage[1]['tips1'])
    --FGUI:GRichTextField_setText(self.tipsbg['n3'], ""..MakeItemPage[1]['tips1'])
    FGUI:GTextField_setText(self.tipsbg['title'], "装备打造")
    -- 点击tips
    FGUI:setOnClickEvent(self.rightbg.btntips,handler(self,self.btnTip1sClicked))
    FGUI:setOnClickEvent(self.tipsbg.closetips,handler(self,self.btnTip1sClicked))

    -- 数量按钮
    FGUI:setOnClickEvent(self.rightbg['btnmax'],function()
        if self.page1dzmaxnum < 1 then
            SL:ShowScreenCenterTip("打造材料不足！", 249, 0, 200, 1, 0.3)
             self.page1dznum = 0
            return
        elseif self.SelectEquipCor == 1 then
            FGUI:GTextField_setText(self.rightbg['srk601'], "数量：1")
            self.page1dznum = 1
        else
            self.page1dznum = self.page1dzmaxnum
            FGUI:GTextField_setText(self.rightbg['srk601'], "数量："..self.page1dzmaxnum)
        end
    end)
    FGUI:setOnClickEvent(self.rightbg['btnmin'],function()
        if self.page1dzmaxnum >= 1 then
            self.page1dznum = 1
            FGUI:GTextField_setText(self.rightbg['srk601'], "数量：1")
        else
            self.page1dznum = 0
            FGUI:GTextField_setText(self.rightbg['srk601'], "数量：0")
        end
    end)
    --输入框文本改变
    FGUI:GTextInput_addOnChanged(self.rightbg['srk601'], function(context)
        print(context.sender.text)
        if not self:isPureNumber(context.sender.text) then
            self.page1dznum = tonumber(string.match(context.sender.text, "%d+")) or 0
        else
            self.page1dznum = tonumber(context.sender.text)
        end
        FGUI:GTextField_setText(self.rightbg['srk601'], "数量："..self.page1dznum)
    end)
    -- 制造道具按钮
    FGUI:setOnClickEvent(self.rightbg['qhbtn'], function()
        local t = os.clock and os.clock() or 0
        if MakeSystem.dazaoLastT and (t - MakeSystem.dazaoLastT) < 1.0 then
            SL:ShowSystemTips("操作过快，请稍候")
            return
        end
        MakeSystem.dazaoLastT = t
        ssrMessage:sendmsgEx("MakeSystem", "equipdazao", { self.dzitemid, self.page1dznum, self.spedzequipmakeid })
    end)

    -- 特殊装备选择事件
    FGUI:GList_addOnClickItemEvent(self.addpanlobj, function(context)

        local itemRoot = FGUI:GetChild(context.data,"itemRoot")
        local index=FGUI:GetIntData(itemRoot)
        local itemRoot6 = FGUI:GetChild(self.rightbg['item6'],"itemRoot")
        local selectedIndex = FGUI:GList_getSelectedIndex(self.addpanlobj)
        if xzbagequiplist[index] then
            self.spedzequipmakeid = xzbagequiplist[index].MakeIndex

            local extData = {}
            extData.hideTip = false --是否隐藏默认的Tip
            extData.itemTipData = xzbagequiplist[index] --table类型，对应ItemTips.ShowTip传入的参数
            extData.clickCallback = false --单击事件回调
            extData.doubleClickCallback = false --双击事件回调
            extData.bgVisible = true --背景隐藏
            --dump(itemData)
            local itemobj = ItemUtil:ItemShow_Create(xzbagequiplist[index],itemRoot6,extData) 
            if itemobj.hideArrow then
                itemobj:hideArrow()
            end
            self.page1selectitem = selectedIndex
        else
            if self.page1selectitem > 0 then
                FGUI:GList_setSelectedIndex(self.addpanlobj, self.page1selectitem)
            else
                FGUI:GList_removeSelection(self.addpanlobj, selectedIndex)
            end
            
        end
        
    end)
    
end

-- 主页签 列表渲染
function MakeSystem:ListzhupageRenderer(idx,item)
    local text_title = FGUI:GetChild(item,"title")
    FGUI:GTextField_setText(text_title,pagetab[idx+1][1])
end
-- 获取背包装备数据
function MakeSystem:GetAllBagData(xzitemid)
    local itemid = 0
    if self.SelectEquipCor == 1 then
        itemid = MakeItemTab[xzitemid]['spexhitemList'][1]
    end
    xzbagequiplist = {}
	local bagData = SL:GetValue("BAG_DATA")
    --itemid = 55004
    --dump(bagData)
    for i, data in pairs(bagData) do
        local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", data, data.Index)
        if isequip then
            local equipData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", i)
            if equipData.ID == itemid then
                table.insert(xzbagequiplist,equipData)
            end  
        end
	end
    --dump(xzbagequiplist)
end
--倒计时
function MakeSystem:daojishi()
    if MakeSystem.dsqid then
        SL:UnSchedule(MakeSystem.dsqid)
    end
    FGUI:Controller_setSelectedIndex(self.tanchuangControlle,1)
    -- print("self.newitemmakeid"..self.newitemmakeid)
    self:UpdatemakeidItem(self.gxhdbg['n4'],self.newitemmakeid)
    -- SL:GetValue(BAG_DATA_BY_MAKEINDEX, makeIndex)
    MakeSystem.time = 3
    FGUI:GTextField_setText(self.gxhdbg['daojishi'], MakeSystem.time.."秒后自动关闭")
    FGUI:GTextField_setAlign(self.gxhdbg['daojishi'], 1)
    local function realivedjs()
        MakeSystem.time = MakeSystem.time-1
        FGUI:GTextField_setText(self.gxhdbg['daojishi'], string.format("%s秒后自动关闭", ""..MakeSystem.time))
        FGUI:GTextField_setAlign(self.gxhdbg['daojishi'], 1)
        if MakeSystem.time == 0 then
            FGUI:Controller_setSelectedIndex(self.tanchuangControlle,0)
            SL:UnSchedule(MakeSystem.dsqid)
            MakeSystem.dsqid = false
            FGUI:GTextField_setText(self.gxhdbg['daojishi'], "3秒后自动关闭")
        end
    end
    MakeSystem.dsqid = SL:Schedule(realivedjs,1)
end

--判断输入框文本
function MakeSystem:isPureNumber(str)
    -- 检查是否为空字符串
    if str == "" then
        return false
    end
    -- 匹配整个字符串：从开头到结尾必须全是数字
    if not str:match("^%d+$") then
        return false
    end
    -- 排除前导0（除非数字本身就是0）
    if #str > 1 and str:sub(1, 1) == "0" then
        return false
    end
    return true
end

--点击tips
function MakeSystem:btnTip1sClicked()
    FGUI:Controller_setSelectedIndex(self.page1tipsControlle,self.page1tipsControlle.selectedIndex == 1 and 0 or 1)
end

--更新右侧道具
function MakeSystem:UpdateItem(item,itemid,neednum,mynum)
    local itemRoot = FGUI:GetChild(item,"itemRoot")
    if neednum then
        local num = FGUI:GetChild(item,"num")
        local myStr = self:formatCostNum(mynum, itemid)
        local needStr = self:formatCostNum(neednum, itemid)
        FGUI:GTextField_setText(num, myStr.."/"..needStr)
        if mynum >= neednum then
            FGUI:GTextField_setColor(num, "#00FF00") -- 设置为绿色
        else
            FGUI:GTextField_setColor(num, "#FF0000") -- 设置为红色
        end
    end
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end

    local itemData = SL:GetValue("ITEM_DATA", itemid)

    local extData = {}
    extData.hideTip = false --是否隐藏默认的Tip
    extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
    extData.clickCallback = false --单击事件回调
    extData.doubleClickCallback = false --双击事件回调
    extData.bgVisible = true --背景隐藏

    local itemobj = ItemUtil:ItemShow_Create(itemData,itemRoot,extData) 
    if itemobj.hideArrow then
        itemobj:hideArrow()
    end
end
-- 清除道具
function MakeSystem:ClearItem(item)
    local itemRoot = FGUI:GetChild(item,"itemRoot")
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    local num = FGUI:GetChild(item,"num")
    FGUI:GTextField_setText(num,"")
end
-- 倒计时弹窗道具更新  makeid
function MakeSystem:UpdatemakeidItem(item,makeid)
    local itemRoot = FGUI:GetChild(item,"itemRoot")
    local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", ""..makeid)  -- 装备读实时数据，显示继承的自定义属性
    local num = FGUI:GetChild(item,"num")
    if self.page1dznum > 1 then
        FGUI:GTextField_setText(num,""..self.page1dznum)
    else
        FGUI:GTextField_setText(num,"")
    end
    local isequip = SL:GetValue("BAG_ITEM_IS_EQUIP", itemData, itemData.ID)
    if not isequip then 
        itemData = SL:GetValue("ITEM_DATA", itemData.ID)
    end
    local extData = {}
    extData.hideTip = false --是否隐藏默认的Tip
    extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
    extData.clickCallback = false --单击事件回调
    extData.doubleClickCallback = false --双击事件回调
    extData.bgVisible = true --背景隐藏
    local itemobj = ItemUtil:ItemShow_Create(itemData,itemRoot,extData) 
    if itemobj.hideArrow then
        itemobj:hideArrow()
    end
end
-- 更新选中道具 打造装备列表渲染
function MakeSystem:ListViewCellsEquipRenderer(idx,item)   --身上装备列表
    local itemRoot = FGUI:GetChild(item,"itemRoot")
    FGUI:SetIntData(itemRoot, idx+1)
    local itemData = {}
    --print("idx:",idx)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    if xzbagequiplist and xzbagequiplist[idx+1] then
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = xzbagequiplist[idx+1] --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        local itemobj = ItemUtil:ItemShow_Create(xzbagequiplist[idx+1],itemRoot,extData) 
        if itemobj.hideArrow then
            itemobj:hideArrow()
        end
    end
    
end


-- 锻造更新
function MakeSystem:DaZaoUpDate() 
    --print("锻造更新 self="..tostring(self))
    self:UpdateItem(self.rightbg['equip'],self.dzitemid)
    local maxdznum = 99999
    for l=1,6 do
        local tab = MakeItemTab[self.dzitemid]['xhitemList']
        if l <= #tab then
            local mynum = SL:GetValue("ITEMCOUNT", tab[l][1])
            self:UpdateItem(self.rightbg['item'..l],tab[l][1],tab[l][2],mynum)
            local Controlle = FGUI:getController(self.rightbg['item'..l],"c2")
            FGUI:Controller_setSelectedIndex(Controlle,0)
            local dznum = math.floor(mynum/tab[l][2])
            if maxdznum > dznum then
                maxdznum = dznum
            end
        else
            self:ClearItem(self.rightbg['item'..l])
            local Controlle = FGUI:getController(self.rightbg['item'..l],"c2")
            FGUI:Controller_setSelectedIndex(Controlle,1)
        end
    end
    self.page1dzmaxnum = maxdznum
    if self.page1dzmaxnum > 0 then
        FGUI:GTextField_setText(self.rightbg['srk601'], "数量：1")
        self.page1dznum = 1
    else
        FGUI:GTextField_setText(self.rightbg['srk601'], "数量：0")
        self.page1dznum = 0
    end
    
    if MakeItemTab[self.dzitemid]['spexhitemList']  then
        self.SelectEquipCor = 1
        local Controlle = FGUI:getController(self.rightbg['item6'],"c2")
        FGUI:Controller_setSelectedIndex(Controlle,0)
        self:GetAllBagData(self.dzitemid)
        --dump(xzbagequiplist)
        if self.addpanlobj then
            FGUI:GList_refreshVirtualList(self.addpanlobj)--刷新虚拟列表
        end
    else
        self.SelectEquipCor = 0
        local Controlle = FGUI:getController(self.rightbg['item6'],"c2")
        FGUI:Controller_setSelectedIndex(Controlle,1)
        self:ClearItem(self.rightbg['item6'])
    end

    local itemRoot = FGUI:GetChild(self.rightbg['item6'],"itemRoot")
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    FGUI:Controller_setSelectedIndex(self.page1selectequip,self.page1selectequip.selectedIndex == 1 and 0 or 0) 
    --self:GetAllBagData(self.dzitemid)
    --FGUI:GList_refreshVirtualList(self.addpanlobj)--刷新虚拟列表
    FGUI:GList_clearSelection(self.addpanlobj)
    self.spedzequipmakeid = 0
end

function MakeSystem:Open(data)
    FGUI:Open("Apanl", "MakeSystem",{},FGUI_LAYER.NORMAL,{destroyTime = 1})
end
function MakeSystem:UpdataDuanZao(data)
    MakeSystemUI.CCUI.page1dznum = tonumber(data.param1)
    MakeSystemUI.CCUI.newitemmakeid = (data.param2)
    MakeSystemUI.CCUI:daojishi()
    MakeSystemUI.CCUI:DaZaoUpDate()
end

return MakeSystem

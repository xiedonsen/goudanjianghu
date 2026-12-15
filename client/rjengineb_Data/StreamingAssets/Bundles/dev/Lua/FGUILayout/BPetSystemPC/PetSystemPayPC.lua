local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local PetSystemPayPC = class("PetSystemPayPC", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local attrConfigs = SL:GetValue("ATTR_CONFIGS") -- 属性配置(AttScore表)

local ItemEquip           =  require("game_config/ItemEquip")
local B_PetUpLevel           =  require("game_config/cfgcsv/B_PetUpLevel")              -- 宠物升级
local B_PetMoodData          =  require("game_config/cfgcsv/B_PetMoodData")             -- 宠物饱食度喂养数据
local _PetEquipPos = {           -- 宠物装备位置
    ["灵兽环左"]  = 0,    
    ["灵兽防具"]  = 1,    
    ["灵兽环右"]  = 2,    
    ["坐骑装备"]  = 3,    
}
local PetSystemDataPC = SL:RequireFile("FGUILayout/BPetSystemPC/PetSystemDataPC") -- 引入数据层
local GameIntroPanl = SL:RequireFile("FGUILayout/A_TipRoleDie/GameIntroPanl")

--能打开比穿戴一件装备
function PetSystemPayPC:Create()
    -- 移除全局引用
    self._ui = FGUI:ui_delegate(self.component)
    self.mainUI = FGUI:ui_delegate(self._ui.MainUI)
    FGUIFunction:setWindowDrag(self.component, self.mainUI.bg)
    FGUI:SetCloseUIWhenClickOutside(self)
    FGUI:setOnClickEvent(self.mainUI.btn_close, function()  --关闭按钮
        FGUI:Close("BPetSystemPC", "PetSystemPayPC")
    end)
    -- 绑定页签点击事件，点击后更新界面数据
    FGUI:GList_addOnClickItemEvent(self.mainUI.List_Page, function(context)
        local selectedIndex = FGUI:GList_getSelectedIndex(self.mainUI.List_Page)
        self.RightPage = selectedIndex + 1
        self:ChangePage()    -- 更新当前界面数据
    end)
end
--- 界面打开时调用，初始化数据
function PetSystemPayPC:Enter()
    self.mainUI = FGUI:ui_delegate(self._ui.MainUI)
    self:RegisterEvent()
    --当前玩家身上203属性 0为未穿戴灵兽召唤符 >0  怪物表ID
    self.monsterId = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 203)) or 0
    --当前穿戴的灵兽等级
    self.lv = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 201)) or 0
    --当前穿戴的灵兽饱食度
    self.food = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 202)) or 0
    --当前穿戴的灵兽经验值
    self.monsterExp = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 204)) or 0
    --设置宠物左侧列表
    self:getLeftList()
    --获取当前可喂食道具列表
    self:getFoodByEquipId()
    PetSystemDataPC:RequestPetData()
    -- 默认打开第一个活动界面
    self.RightPage =  1
    -- 订阅数据层事件
    self._dataSubscriptions = {}
    --宠物装备更新
    self._dataSubscriptions["updatePetEquipList"] = PetSystemDataPC:Get():Subscribe("updatePetEquipList", handler(self, self.UpdatePetEquipList))
    --获取当前召唤宠物mark
    self._dataSubscriptions["updateMyPet"] = PetSystemDataPC:Get():Subscribe("updateMyPet", function(state)
        self.PetPay_MARK = state.isShow or false
        self:UpdateBtnStatePanl()
    end)
    self:initAll()
end
--- 界面关闭时调用
function PetSystemPayPC:Exit()
    -- 取消所有数据订阅
    if self._dataSubscriptions then
        for _, token in pairs(self._dataSubscriptions) do
            PetSystemDataPC:Get():Unsubscribe(token)
        end
        self._dataSubscriptions = nil
    end
    self:RemoveEvent()
end

--- 界面销毁时调用
function PetSystemPayPC:Destroy()
    -- 确保取消所有订阅
    self:Exit()
    -- 清除所有装备对象
    self:ReleaseAllEquipItem()
end

function PetSystemPayPC:initAll()
    --宠物装备位置
    self.equipMentSlots = {}
    --宠物装备位置携带的宠物装备
    self.equipMentObjList = {}
    self.bagPetEquipList = {}
    self.PlayLevel = SL:GetValue("LEVEL") or 1              -- 玩家等级
    -- 初始化界面
    self:InitView()
    self.PetPay_MARK = PetSystemDataPC._state.PetPay_MARK
end
-- 初始化界面
function PetSystemPayPC:InitView()
    -- 设置宠物列表的渲染函数及默认属性
    FGUI:GList_itemRenderer(self.mainUI.petList, handler(self, self.ListPetLeftRenderer))
    FGUI:GList_setNumItems(self.mainUI.petList, #self.PetLeftlist)
    -- 界面控制器
    self.pageControlle = FGUI:getController(self._ui.MainUI, "page")
    -- 属性界面弹窗控制器
    self.attrtcControlle = FGUI:getController(self._ui.MainUI, "attrtc")
    -- 穿戴显示控制器
    self.iswearControlle = FGUI:getController(self._ui.MainUI, "iswear")

    -- 可幻化选择显示控制器
    self.showHHlistControlle = FGUI:getController(self._ui.MainUI, "showHHlist")
    local btn_help = FGUI:GetChild(self._ui.MainUI,"btn_help")
    FGUI:setOnClickEvent(btn_help,handler(self,self.OnClickHelp))

    --能显示的只有激活的，非激活的无法点击
    if self.monsterId > 0 then
        FGUI:Controller_setSelectedIndex(self.iswearControlle, 1)
    end
    -- 喂养弹窗
    -- FGUI:setOnClickEvent(self.mainUI.n12,function()                                        -- 打开喂养弹窗
    --     FGUI:Controller_setSelectedIndex(self.attrtcControlle,1)
    -- end)
    --幻化按钮
    FGUI:setOnClickEvent(self.mainUI.hhbtn,function()                                        -- 打开喂养弹窗
        FGUI:Controller_setSelectedIndex(self.showHHlistControlle,1)
        self.choseNewModel = 1
    end)
    for i = 0,3 do      
        local equip = FGUI:GetChild(self._ui.MainUI,"equip" .. i)   
        self.equipMentSlots[i] = equip
    end
    --显示属性
    self:PetAttrPanl()
    --显示可幻化列表
    if self.PetLeftlist[self.selectLeft].Pet_HH_list then
        FGUI:setVisible(self.mainUI.hhbtn,true)
        self:PetHHlistPanl()
    else
        FGUI:setVisible(self.mainUI.hhbtn,false)
    end
end
------------------------------------------------------------------ 本地方法 ---------------------------------------------------------------------
--- 切换选中活动页签，并更新标题及相关界面内容
function PetSystemPayPC:ChangePage()
    if self.RightPage == 1 then
        self:PetAttrPanl()              -- 宠物属性面板
    elseif self.RightPage == 2 then
        self:PetEquipPanl()              -- 宠物装备面板
    end
end
function PetSystemPayPC:getLeftList()
    self.PetLeftlist = {}
    self.selectLeft = 1 --左侧列表默认选择第一个
    for monsterId,data in pairs(B_PetUpLevel) do
        --所有本体，共6条
        if not data.Is_Hide then
            if data.Pet_Type == 1 then
                local addLeftItem = data
                if self.monsterId > 0 and (B_PetUpLevel[self.monsterId].Pet_BTID and B_PetUpLevel[self.monsterId].Pet_BTID == data.Monster_ID) or self.monsterId == data.Monster_ID then
                    addLeftItem = B_PetUpLevel[self.monsterId]
                    addLeftItem.isHave = 1
                else
                    addLeftItem.isHave = 0
                end   
                table.insert(self.PetLeftlist,addLeftItem)
            end 
        end
    end
    for i=1,#self.PetLeftlist do
        if self.PetLeftlist[i].isHave == 1 then
            self.selectLeft = i
            self:GetBagPetEquipList() -- 得到背包宠物装备列表
            PetSystemDataPC:Get():RequestSendPetEquipList()         -- 请求已穿戴宠物装备列表
            break
        end
    end
end
-- 左侧宠物列表渲染函数
function PetSystemPayPC:ListPetLeftRenderer(idx,item)
    local data = self.PetLeftlist[idx+1]
    -- 宠物激活控制器
    local jihuoControlle = FGUI:getController(item, "jihuo")
    FGUI:Controller_setSelectedIndex(jihuoControlle,data.isHave)
    -- 宠物头像
    local touxiang = FGUI:GetChild(item, "touxiang")
    FGUI:GLoader_setUrl(touxiang, "ui://BPetSystemPC/" .. data.Pet_Icon)
    -- 名字 
    local name = FGUI:GetChild(item, "name")
    FGUI:GTextField_setText(name, data.Pet_Name)
    -- 阶数
    local monsterId = SL:GetValue("MAX_ATTR_BY_ID", 203) 
    local lv = 0
    local jiesu = FGUI:GetChild(item, "jiesu")
    if monsterId == data.Monster_ID then
        lv = self.lv
    end
    FGUI:GTextField_setText(jiesu,lv .. "级")
    FGUI:setOnClickEvent(item, function()
        if data.isHave == 0 then
            SL:ShowSystemTips("请穿戴对应装备后查看")
        end
    end)
end
function PetSystemPayPC:isCanUser(itemID)
    local isCan = false
    local equipList = self.PetLeftlist[self.selectLeft].Pet_EquipLists
    for i=1,#equipList do
        if tonumber(itemID) == tonumber(equipList[i]) then
            isCan = true
            break
        end
    end
    return isCan
end
-- 得到背包宠物装备列表
function PetSystemPayPC:GetBagPetEquipList()
    self.bagPetEquipList = {}
    local bagData = SL:GetValue("BAG_DATA")
    for i, data in pairs(bagData) do
        local itemDate = SL:GetValue("ITEM_DATA", data.ID)
        if itemDate and self:isCanUser(data.ID) and _PetEquipPos[itemDate.StdName] then
            -- 部位(pos 0 灵兽利爪  pos 1 灵兽护具  pos 2 灵兽系带  pos 3 灵兽兽环)
            local values = data.Values
            table.insert(self.bagPetEquipList, { 
                MakeIndex = data.MakeIndex , idx = data.ID , 
                Values = data.Values , ValuesEx = data.ValuesEx , 
                NeedLevel = itemDate.NeedLevel , Grade = itemDate.Grade or 0,
                Pos = _PetEquipPos[itemDate.StdName]
            })
        end
    end
    -- 排序  品质 > 等级 > idx
    table.sort(self.bagPetEquipList, function(a, b)
        if a.Grade ~= b.Grade then
            return a.Grade > b.Grade
        elseif a.NeedLevel ~= b.NeedLevel then
            return a.NeedLevel > b.NeedLevel
        else
            return a.idx > b.idx
        end
    end)  
end
----------------------------- 更新喂养弹窗 -----------------------------
function PetSystemPayPC:getFoodByEquipId()
    local itemData = SL:GetValue("EQUIP_DATA_BY_POS", 28)
    self.foodList = {}
    if itemData and ItemEquip[tonumber(itemData.Index)].B_MoodData_ID then
        self.foodList = ItemEquip[tonumber(itemData.Index)].B_MoodData_ID 
    end
end
function PetSystemPayPC:UpdateFeedPanl()
    self.wyls_panl = FGUI:ui_delegate(self.mainUI.attr_panl)
    local MoodIndex = 1
    for i = #B_PetMoodData,1,-1 do
        if B_PetMoodData[i].needmood <= self.food then
            MoodIndex = i
            break
        end
    end
    -- 属性界面 心情图标 文本
    self.xq_n12 = FGUI:ui_delegate(self.mainUI.n12)
    FGUI:GLoader_setUrl(self.xq_n12.biaoqing, "ui://BPetSystemPC/" .. B_PetMoodData[MoodIndex].icon)
    FGUI:GTextField_setText(self.xq_n12.xqattr, B_PetMoodData[MoodIndex].DESC)
    -- -- 弹窗界面心情图标 文本
    -- FGUI:GLoader_setUrl(self.wyls_panl.biaoqing, "ui://BPetSystemPC/" .. B_PetMoodData[MoodIndex].icon)
    -- FGUI:GTextField_setText(self.wyls_panl.attrfont, B_PetMoodData[MoodIndex].DESC)
    -- FGUI:GTextField_setText(self.wyls_panl.xqfont, B_PetMoodData[MoodIndex].iconfont)
    -- 经验组件
    self.expPro = FGUI:ui_delegate(self.wyls_panl.expPro)  
    -- 经验文字显示
    FGUI:GTextField_setText(self.expPro.n2, self.food.."/200")
    -- 经验条显示
    FGUI:GProgressBar_setValue(self.wyls_panl.expPro, self.food)
    -- 消耗道具列表
    FGUI:GList_itemRenderer(self.wyls_panl.itemlist, handler(self, self.ListWYTCCostItemRenderer))
    FGUI:GList_setNumItems(self.wyls_panl.itemlist,  #self.foodList)
    self.WytclItemSelectIndex = 1 
    FGUI:GList_addOnClickItemEvent(self.wyls_panl.itemlist, function(context)
        local index = FGUI:GetIntData(context.data)
        self.WytclItemSelectIndex = index
    end)
    local obj = FGUI:GetChildAt(self.wyls_panl.itemlist, self.WytclItemSelectIndex - 1)
    FGUI:GButton_FireClick(obj, true, true)   -- 默认点击消耗列表第一个
    FGUI:setOnClickEvent(self.wyls_panl.btn_wyls,function()   
        -- 喂养按钮
        PetSystemDataPC:Get():RequestFeedPet({index = self.WytclItemSelectIndex})
    end)
    -- FGUI:setOnClickEvent(self.wyls_panl.btn_close,function()
    --     FGUI:Controller_setSelectedIndex(self.attrtcControlle,0)
    -- end)
   
end
-- 宠物喂养消耗列表渲染
function PetSystemPayPC:ListWYTCCostItemRenderer(idx,item)
    local data = self.foodList[idx+1]
    FGUI:SetIntData(item, idx + 1)
    if data then
        local itemRoot = FGUI:GetChild(item, "itemRoot")
        local itemData = SL:GetValue("ITEM_DATA", data[1])
        local itemnum = SL:GetValue("ITEMCOUNT", data[1])
        local extData = {
            hideTip = false,
            itemTipData = itemData,
            clickCallback = false,
            doubleClickCallback = false,
            bgVisible = true,
        }
        local numobj = FGUI:GetChild(item, "num")
        FGUI:GTextField_setText(numobj, itemnum)
        FGUI:GTextField_setColor(numobj, itemnum > 0 and "#00FF00" or "#FF0000")
        ItemUtil:ItemShow_Create(itemData, itemRoot, extData)
    end
end

--宠物可幻化列表
function PetSystemPayPC:PetHHlistPanl()
    self.panl_hhlist = FGUI:ui_delegate(self.mainUI.panl_hhlist)
    FGUI:setOnClickEvent(self.panl_hhlist.btn_close,function()
        FGUI:Controller_setSelectedIndex(self.showHHlistControlle,0)
    end)
    self.choseNewModel = 1
    self:RenderViewModel()
    FGUI:setOnClickEvent(self.panl_hhlist.btn_qdhh,function()
        local monsterID = self.PetLeftlist[self.selectLeft].Pet_HH_list[self.choseNewModel]
        PetSystemDataPC:ChangePetNewModel({monsterID = self.choseNewModel})
        FGUI:Controller_setSelectedIndex(self.showHHlistControlle,0)
    end)

    FGUI:setOnClickEvent(self.panl_hhlist.toLeft,function()
        if self.choseNewModel == 1 then
            self.choseNewModel = 2
        else
            self.choseNewModel = 1
        end
        self:RenderViewModel()
    end)
    FGUI:setOnClickEvent(self.panl_hhlist.toRight,function()
        if self.choseNewModel == 1 then
            self.choseNewModel = 2
        else
            self.choseNewModel = 1
        end
        self:RenderViewModel()
    end)
end

function PetSystemPayPC:RenderViewModel()
    local selectPetModelData = B_PetUpLevel[self.PetLeftlist[self.selectLeft].Pet_HH_list[self.choseNewModel]]
    local modelRoot = FGUI:GetChild(self.panl_hhlist.selectHHModel,"modelRoot")
    local monName = FGUI:GetChild(self.panl_hhlist.selectHHModel,"monName")
    FGUI:GTextField_setText(monName,selectPetModelData.Pet_Name)
    FGUI:UIModel_clear(modelRoot)
    self.showHHModelView = FGUI:UIModel_addLegoModel(modelRoot, selectPetModelData.Pet_Lego, {x = 0, y = selectPetModelData.Lego_Offset, z = 0}, nil,Vector3.one * 1)
end

function PetSystemPayPC:OnClickHelp()
    GameIntroPanl.Open(7)
end
-------------------------------------------- 属性页签控件 -----------------------------------------------
-------------------------------------------- 属性页签控件 -----------------------------------------------
-- 宠物属性面板
function PetSystemPayPC:PetAttrPanl()
    -- 获取宠物属性界面组件代理
    self.attr_panl = FGUI:ui_delegate(self.mainUI.attr_panl)
    self:UpdateAttrPanl() -- 更新属性面板
    self:InitAutoRecallToggle()
end

function PetSystemPayPC:InitAutoRecallToggle()
    local autoOn = tonumber(SL:GetValue("U", 42)) == 1
    if self.attr_panl.btn_autoRecall then
        FGUI:GButton_setSelected(self.attr_panl.btn_autoRecall, autoOn)
        FGUI:setOnClickEvent(self.attr_panl.btn_autoRecall, handler(self, self.OnAutoRecallToggleClicked))
    end
    if self.attr_panl.expjdt then
        FGUI:setVisible(self.attr_panl.expjdt, false)
    end
    if self.attr_panl.expNum then
        FGUI:setVisible(self.attr_panl.expNum, false)
    end
end

function PetSystemPayPC:OnAutoRecallToggleClicked(context)
    local selected = FGUI:GButton_getSelected(context.sender)
    PetSystemDataPC:setAutoRecall({num = selected and 1 or 0})
end

function PetSystemPayPC:UpdateAttrPanl()
    local data = self.PetLeftlist[self.selectLeft]
    -- 中间宠物名
    FGUI:GTextField_setText(self.mainUI.petname, data.Pet_Name)
    -- 更新召唤按钮状态
    self:UpdateBtnStatePanl()
    -- 更新宠物模型
    self:UpdateRoleModel()
    -- 更新属性面板当前属性显示
    self:UpdateAttrPanlShow()
     -- 更新喂养弹窗 界面心情展示
     if self.monsterId > 0 then
        self:UpdateFeedPanl()               -- 更新喂养面板
    end
end

----------------------------- 更新属性面板属性列表 -----------------------------

----------------------------- 更新属性面板当前属性显示 -----------------------------
-- 更新召唤按钮状态
function PetSystemPayPC:UpdateBtnStatePanl()
    if self.PetPay_MARK then
        FGUI:GButton_setTitle(self.mainUI.btn_pet,"休 息")
        FGUI:setOnClickEvent(self.mainUI.btn_pet,function() 
            PetSystemDataPC:Get():RequestUnrecallpet()
        end)
    else
        FGUI:GButton_setTitle(self.mainUI.btn_pet,"召 唤")
        FGUI:setOnClickEvent(self.mainUI.btn_pet,function()
            PetSystemDataPC:Get():RequestRecallpet()
        end)
    end
end
function PetSystemPayPC:UpdateAttrPanlShow()
    local data = self.PetLeftlist[self.selectLeft]
    local isActive = FGUI:getController(self.mainUI.attr_panl,"isActive")

    if self.monsterId > 0 then
        FGUI:Controller_setSelectedIndex(isActive, 1)
        self.expPro = FGUI:ui_delegate(self.attr_panl.n33)
        local playerLv = tonumber(SL:GetValue("LEVEL")) or self.lv
        FGUI:GTextField_setText(self.attr_panl.n34, "等级：" .. playerLv .. "级")
        FGUI:GProgressBar_setValue(self.attr_panl.n33, 100)
        if self.expPro and self.expPro.n2 then
            FGUI:GTextField_setText(self.expPro.n2, "跟随人物等级")
        end
    else
        FGUI:Controller_setSelectedIndex(isActive, 0)
    end
    FGUI:GList_itemRenderer(self.attr_panl.attrlist, handler(self, self.ListAttrItemRenderer))
    FGUI:GList_setNumItems(self.attr_panl.attrlist, #data.BasePet_ProType)
end
-- 属性列表渲染
function PetSystemPayPC:ListAttrItemRenderer(idx,item) 
    local data = self.PetLeftlist[self.selectLeft]
    local attrData = data.BasePet_ProType
    if attrData then
        local curlv = self.lv
        local nextlv = curlv < #data.BasePet_GrowCost and curlv+1 or curlv
        local basevalue = data.BasePet_ProNum[idx+1]
        local curLevelValue = data.BasePet_GrowRatio[idx+1] * curlv
        local nextLevelValue = data.BasePet_GrowRatio[idx+1] * nextlv
        local curFont = basevalue + curLevelValue
        local nextFont = basevalue + nextLevelValue
        -- 未激活状态下属性显示
        if data.jiesuo == 0 then
            curFont = 0
            nextFont = basevalue
        end
        local name = attrConfigs[attrData[idx+1]]['Name']..""
        local type = attrConfigs[attrData[idx+1]]['Type'] or 0 -- 0 数值 1 万分比
        if type == 1 then
            curFont = string.format("%.2f", curFont / 100) * 10 / 10 .. "%"
            nextFont = string.format("%.2f", nextFont / 100) * 10 / 10 .. "%"
        end
        local n0 = FGUI:GetChild(item,"n0")
        local n1 = FGUI:GetChild(item,"n1")
        local n4 = FGUI:GetChild(item,"n4")
        FGUI:GTextField_setText(n0, name)
        FGUI:GTextField_setText(n1, nextFont)
        FGUI:GTextField_setText(n4, curFont)
    end
end
----------------------------- 更新宠物装备 -----------------------------

-------------------------------------------- 技能页签控件 -----------------------------------------------
-------------------------------------------- 技能页签控件 -----------------------------------------------
-- 宠物技能面板
function PetSystemPayPC:PetSkillPanl()
    -- 获取宠物属性界面组件代理
    -- self.skill_panl = FGUI:ui_delegate(self.mainUI.skill_panl)
    -- self:UpdateSkillPanl()                     
    -- 技能列表
    -- FGUI:GList_itemRenderer(self.skill_panl.skillList, handler(self, self.ListSkillRenderer))
    -- FGUI:GList_setNumItems(self.skill_panl.skillList, #self.PetLeftlist[self.selectLeft].skillName)
end
----------------------------- 更新技能面板属性列表 -----------------------------
function PetSystemPayPC:UpdateSkillPanl()
end
-- 技能列表渲染函数
function PetSystemPayPC:ListSkillRenderer(idx, item)
end
-------------------------------------------- 装备页签控件 -----------------------------------------------
-------------------------------------------- 装备页签控件 -----------------------------------------------
-- 宠物装备界面
function PetSystemPayPC:PetEquipPanl()
    -- 宠物装备界面
    self.equip_panl = FGUI:ui_delegate(self.mainUI.equip_panl)
    FGUI:GList_itemRenderer(self.equip_panl.equipList, handler(self, self.ListPetEquipShowRenderer))
    FGUI:GList_setNumItems(self.equip_panl.equipList, #self.bagPetEquipList < 28 and 28 or (math.floor((#self.bagPetEquipList-1)/4)+1)*4)
    FGUI:GList_addOnClickItemEvent(self.equip_panl.equipList, function(context)
        local index = FGUI:GetIntData(context.data)
        self.takeOnEquipIndex = index                               -- 右侧点击佩戴装备时装备索引
    end)
    self:UpdatePetEquipPanl() -- 更新属性面板
    -- 整理按钮
    FGUI:setOnClickEvent(self.equip_panl.btn_zl,function()                                
        self:zlEquipList()
    end)
end
----------------------------- 更新装备面板列表 -----------------------------
function PetSystemPayPC:UpdatePetEquipPanl()
    -- 更新当前装备数
    self:UpdateCurrentEquipNum()
end

-- 更新当前装备数
function PetSystemPayPC:UpdateCurrentEquipNum()
    local data = self.PetLeftlist[self.selectLeft]
    local petIndex = data.petIndex
    local petdata = B_PetUpLevel[petIndex]
    local bagmaxsize = SL:GetValue("BAG_OPEN_SIZE")
    local equipNum = 0
    for i = 1, #self.bagPetEquipList do
        if self.bagPetEquipList[i] and self.bagPetEquipList[i].MakeIndex ~= "" then
            equipNum = equipNum + 1
        end
    end
    FGUI:GTextField_setText(self.equip_panl.n54, "当前装备数："..equipNum.."/"..bagmaxsize)
end

-- 穿戴装备更新位置
function PetSystemPayPC:UpdateTakeOnEquipIndex()
    if self.takeOnEquipIndex > 0 then
        local data = self.bagPetEquipList[self.takeOnEquipIndex]
        if data and data.MakeIndex then
            PetSystemDataPC:Get():RequestTakeOnPetEquip({monsterID = self.PetLeftlist[self.attrPanlPetIndex].Monster_ID, makeIndex = data.MakeIndex})
        end
    end
end

--整理宠物装备背包
function PetSystemPayPC:zlEquipList()
    self:GetBagPetEquipList()
    FGUI:GList_setNumItems(self.equip_panl.equipList, #self.bagPetEquipList < 28 and 28 or (math.floor((#self.bagPetEquipList-1)/4)+1)*4)
    -- 更新当前装备数
    self:UpdateCurrentEquipNum()
end


-- 宠物装备界面渲染函数
function PetSystemPayPC:ListPetEquipShowRenderer(idx, item)
    local itemRoot = FGUI:GetChild(item, "itemRoot")
    -- FGUI:SetIntData(item, idx + 1)
    if FGUI:GetChildCount(itemRoot) > 0 then
        FGUI:RemoveChildAt(itemRoot, 0, true)
    end
    local data = self.bagPetEquipList[idx+1]
    if data and data.MakeIndex ~= "" then
        local itemData = SL:GetValue("BAG_DATA_BY_MAKEINDEX", data.MakeIndex)
        local itemNum = SL:GetValue("ITEMCOUNT", data.idx)
        local itemRoot = FGUI:GetChild(item, "itemRoot")
        local extData = {}
        extData.hideTip = false
        extData.itemTipData = itemData
        extData.clickCallback = false
        extData.doubleClickCallback = false
        extData.bgVisible = true
        extData.itemTipData = { -- 宠物类型 2(穿戴，合成，强化按钮显示) 宠物标识 所选装备makeid
            petType = 2 , 
            monsterID  = self.PetLeftlist[self.selectLeft].Monster_ID,
            petEquipMakeIndex = data.MakeIndex
        }  
        local itemobj = ItemUtil:ItemShow_Create(itemData, itemRoot, extData)
    end 
end
-- 更新宠物装备数据
function PetSystemPayPC:UpdatePetEquipList(data)
    self.BodyPetList = data.param1 or {}
    self:RefreshEquipByPos()
    self:zlEquipList()
end
-- 装备刷新
function PetSystemPayPC:RefreshEquipByPos()
    self:ReleaseAllEquipItem() -- 释放所有装备
    for i = 1 , 4 do
        if self.BodyPetList[i] then
            self:UpdatePetEquip(self.BodyPetList[i])
        end
    end
end
-- 清除所有
function PetSystemPayPC:ReleaseAllEquipItem()        
    for k,v in pairs(self.equipMentObjList) do
        if v then
            ItemUtil:ItemShow_Release(v)
        end
    end
    self.equipMentObjList = {}
end
-- 左侧装备刷新
function PetSystemPayPC:UpdatePetEquip(equipData)
    if not equipData then
        return
    end
    local index = _PetEquipPos[equipData.StdName]
    local parent = self.equipMentSlots[index]
    if parent then
        local itemData = SL:GetValue("ITEM_DATA", tonumber( equipData.Index))
        local extData = {}
        extData.hideTip = false
        extData.itemTipData = itemData
        extData.itemTipData = { -- 宠物类型 1 脱下按钮显示 宠物标识 所选装备makeid
            petType = 1 , 
            monsterID  = self.PetLeftlist[self.selectLeft].Monster_ID,
            petEquipMakeIndex = equipData.makeindex,
        }
        extData.clickCallback = false
        extData.doubleClickCallback = false
        -- extData.doubleClickCallback = function()
        --     -- 脱下装备
        --     PetSystemDataPC:Get():RequestTakeOffPetEquip({MakeIndex = equipData.makeindex,monsterID = self.PetLeftlist[self.selectLeft].Monster_ID})
        -- end
        extData.bgVisible = true 
        self.equipMentObjList[index]= ItemUtil:ItemShow_Create(itemData, parent, extData)
        -- 刷新右侧列表 左侧装备展示
        if self.equipMentObjList[index].hideArrow then
            self.equipMentObjList[index]:hideArrow()
        end
    end  
end

-- 描述格式化函数
function PetSystemPayPC:getDesc(Info)
    local params = {}
    local i = 1
    while Info["Param" .. i] do
        table.insert(params, Info["Param" .. i])
        i = i + 1
    end
    return params
end
-------------------------------↓↓↓ 模型界面 ↓↓↓---------------------------------------

function PetSystemPayPC:ClearModel()                           -- 清理中间模型数据 特效
    if self._PetModel then
        self:UIModel_Unbind(self.mainUI.graph_pet)
    end
end
function PetSystemPayPC:UpdateRoleModel()                      -- 更新中间模型数据  特效
    self:ClearModel()
    --模型
	self._PetModel = self:UIModel_Bind(self.mainUI.graph_pet)
    local data = self.PetLeftlist[self.selectLeft]
    self._PetModelIndex = FGUI:UIModel_addLegoModel(self._PetModel, data.Pet_Lego, {x = 0, y = data.Lego_Offset, z = 0}, nil, Vector3.one * data.Model_Scale*0.8)
    FGUI:UIModel_setModelCallback(self._PetModel, function(index)
        FGUI:UIModel_playAnimation(self._PetModel, index, "Stand", nil, 0)
        self:SetModelRotate(self.mainUI.panel_touch)
    end)
end
function PetSystemPayPC:SetModelRotate(uiTouch)                -- 设置模型旋转
    local angleX = 0
    local angleY = 0
    local angleZ = 0
    local beginX = nil
    local beginFunc = function (eventData)
        if not self._PetModel then
            return
        end
        beginX = eventData.inputEvent.x
        angleX, angleY, angleZ = self._PetModel:GetObjectEulerAngles(self._PetModelIndex)
        FGUI:EventContext_CaptureTouch(eventData)
    end
    local moveFunc = function (eventData)
        if not self._PetModel then
            return
        end
        local distanceMax = 1000
        local distence = eventData.inputEvent.x - (beginX or 0)
        local angle = angleY - (distence * 360 / distanceMax)
        self._PetModel:SetObjectEulerAngles(0, angle, 0, self._PetModelIndex)
    end
    local endFunc = function (eventData)
        angleX = 0
        angleY = 0
        angleZ = 0
    end
    FGUI:setOnTouchEvent(uiTouch, beginFunc, moveFunc, endFunc)
end
------------------------------------------------------------------ 网络消息 ---------------------------------------------------------------------
function PetSystemPayPC:Open(data)
    FGUI:Open("BPetSystemPC", "PetSystemPayPC",{},FGUI_LAYER.NORMAL,{destroyTime = 1})
end
-- 喂养宠物 更新
function PetSystemPayPC:UpdatafeedPet(data)
    self.PetData = data.param1
    self.PetLeftlist[self.attrPanlPetIndex].Mood = data.param2
    if self.monsterId > 0 then
        self:UpdateFeedPanl()               -- 更新喂养面板
    end
end

function PetSystemPayPC:toUpdateAll()
    --当前玩家身上203属性 0为未穿戴灵兽召唤符 >0  怪物表ID
    self.monsterId = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 203)) or 0
    --当前穿戴的灵兽等级
    self.lv = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 201)) or 0
    --当前穿戴的灵兽饱食度
    self.food = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 202)) or 0
    --当前穿戴的灵兽经验值
    self.monsterExp = tonumber(SL:GetValue("MAX_ATTR_BY_ID", 204)) or 0
    if self.monsterId > 0 then
        --设置宠物左侧列表
        self:getLeftList()
        --获取当前可喂食道具列表
        self:getFoodByEquipId()
        PetSystemDataPC:RequestPetData()
        self:initAll()
    else
        FGUI:Close("BPetSystemPC", "PetSystemPayPC")
    end
end

function PetSystemPayPC:RegisterEvent()
    --属性初始化完毕
    SL:RegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "PetSystemPayPC", handler(self, self.toUpdateAll))
     --属性变化
    SL:RegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_CHANGE, "PetSystemPayPC", handler(self, self.toUpdateAll))
end

function PetSystemPayPC:RemoveEvent()
     --属性初始化完毕
    SL:UnRegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "PetSystemPayPC")
     --属性变化
    SL:UnRegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_CHANGE, "PetSystemPayPC")
end

return PetSystemPayPC
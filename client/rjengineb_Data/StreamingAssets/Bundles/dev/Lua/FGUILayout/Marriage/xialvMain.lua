local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local xialvMain = class("xialvMain", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local Marry_item_data     =  require("game_config/cfgcsv/Marry_item_data")       -- 亲密度道具
local Marry_qmd_data      =  require("game_config/cfgcsv/Marry_qmd_data")        -- 好友亲密度等级数据
local Marry_xy_data       =  require("game_config/cfgcsv/Marry_xy_data")         -- 侠缘值等级数据
local Language_cfg        = require("game_config/cfgcsv/Language")         -- 语言配置     
local attrConfigs = SL:GetValue("ATTR_CONFIGS") -- 属性配置(AttScore表)
local xialvMainData = SL:RequireFile("FGUILayout/Marriage/xialvMainData").Get()     -- 数据层

-- 事件订阅令牌
local eventTokens = {}


-------------------------------↓↓↓ 默认模块 ↓↓↓---------------------------------------
function xialvMain:Create()

	self._ui = FGUI:ui_delegate(self.component)
    
    FGUI:SetCloseUIWhenClickOutside(self)

    FGUI:setOnClickEvent(self._ui.btn_close, function()                             -- 关闭按钮
        FGUI:Close("Marriage", "xialvMain")
    end)

    FGUI:GList_addOnClickItemEvent(self._ui.list_page, function(context)        
        local index = FGUI:GList_getSelectedIndex(self._ui.list_page)
        self.PageIndex = index+1
        self:ChangePage()     
    end)

end

function xialvMain:Enter(data)                                 -- 界面打开时调用
    
    -- 订阅数据层事件
    self:SubscribeEvents()
    xialvMainData:InitData()                                                        -- 初始化数据
    self.PageIndex = 1                                                              -- 当前页
    self.JieYuanObj       = SL:GetValue("U", 47) or 0                               -- 玩家结缘对象
    -- 心侠缘界面特殊处理
    self.JieYuanType      = SL:GetValue("U", 48) or 0                               -- 当前缔结侠侣关系  0默认未缔结 1情缘 2金兰 3结义
    if self.JieYuanType > 0 or self.JieYuanObj > 0 then
        self.PageIndex = 2
    else
        self.PageIndex = 1
    end
    
    self.DivorceApplyObj  = SL:GetValue("U", 50) or 0                               -- 解缘申请人
    self.JieYuanStopTime  = SL:GetValue("U", 52) or 0                               -- 解缘申请时间
    self.JieYuanCDTime    = SL:GetValue("U", 53) or 0                               -- 解缘冷却时间
    self.SkillCDTime      = SL:GetValue("U", 54) or 0                               -- 情缘传送技能CD
    self.ShowFriendList   = {}                                                      -- 搜索后当前展示好友列表
    self.ShowMarryApplyList = {}                                                    -- 搜索后当前展示申请列表
    self._friendList = SL:GetValue("FRIEND_LIST")                                   -- 好友列表
    self.ShowFriendList = table.copy(self._friendList)  
    self.KeyFriendList  = ChangeKeyTable(self._friendList)                          -- 转换为以玩家id为key的表          
    
    -- 从数据层获取数据
    local _data = xialvMainData.Get()._state
    self.MarryIntimacyList = _data.MarryIntimacyList or {}                      -- 玩家亲密度等级列表
    self.MarryApplyList    = _data.MarryApplyList or {}                         -- 玩家结缘申请列表
    self.MarryApplyInfo    = _data.MarryApplyInfo or {}                         -- 玩家已申请好友信息
    self.MarryAllInfo      = _data.MarryAllInfo or {0, "", 0, 0,1,1}            -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
    self.ShowMarryApplyList = table.copy(self.MarryApplyList)
    self.OpenApplyPanl = xialvMainData:GetOpenApplyPanl()

    if SL:GetValue("IS_PC_OPER_MODE") and self.PageIndex > 1 then
	    local p_w,p_h = FGUI:getSize(self.component)
	    -- PCEquipBar居中放置  
	    local x = math.floor(SL:GetValue("SCREEN_WIDTH")/2  - p_w/2)
	    local y = math.floor(SL:GetValue("SCREEN_HEIGHT")/2 - p_h/2)
	    FGUI:setPosition(self.component,x,y)
    end

    
    self.selectqmditemnum = 1   -- 选中亲密度道具数量
    self.selectActor  = 0       -- 当前选中角色
    self.itemindex = 1          -- 选中第几个亲密度道具

    local obj = FGUI:GetChildAt(self._ui.list_page,self.PageIndex-1)             -- 模拟点击
    FGUI:GButton_FireClick(obj, true, true) 
    -- self:ChangePage()                                                               -- 更新当前界面数据    
end

function xialvMain:Refresh(data)                               -- 界面刷新时调用
    
end

function xialvMain:Exit()                                      -- 界面关闭时调用
    -- 取消事件订阅
    self:UnsubscribeEvents()
end

function xialvMain:Destroy()                                   -- 界面销毁时调用
    xialvMainData:SetOpenApplyPanl(nil)   -- 直接打开到结缘申请界面
end

-- 订阅数据层事件
function xialvMain:SubscribeEvents()
    -- 清除已有订阅
    self:UnsubscribeEvents()
    
    -- 订阅结缘申请更新事件
    eventTokens.marryApplyUpdate = xialvMainData:Subscribe("marry_apply_update", function(data)
        self.MarryApplyList = data.MarryApplyList or {}
        if self.panl_xunyuan then
            self.ShowMarryApplyList = table.copy(data.MarryApplyList)
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)
        end
    end)
    
    -- 订阅等级提升事件
    eventTokens.uplevelData = xialvMainData:Subscribe("uplevel_data", function(data)
        self.MarryAllInfo = data.MarryAllInfo or {0, "", 0, 0,1,1}                -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
        self.SkillCDTime = data.lastUseTime or 0
        self:XLAttrPanl()
    end)
    
    -- 订阅离婚申请事件
    eventTokens.divorceApply = xialvMainData:Subscribe("divorce_apply", function(data)
        self.JieYuanStopTime = data.JieYuanStopTime or 0
        self:XLJieYuanTC()
    end)
    
    -- 订阅离婚同意事件
    eventTokens.divorceAgree = xialvMainData:Subscribe("divorce_agree", function(data)
        self.JieYuanObj = data.JieYuanObj or 0
        self.JieYuanType = data.JieYuanType or 0
        self.JieYuanStopTime = data.JieYuanStopTime or 0
        self.MarryAllInfo = data.MarryAllInfo or {0, "", 0, 0,1,1}                -- 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级,职业，性别}
        self:CreatXiaLvPanl()
    end)
    
    -- 订阅结缘信息更新事件
    eventTokens.jieyuanInfoUpdate = xialvMainData:Subscribe("jieyuan_info_update", function(data)
        self.JieYuanObj = data.MarryPartner or 0
        self.MarryApplyList = data.MarryApplyList or {}
        if self.panl_xunyuan then
            self.ShowMarryApplyList = table.copy(data.MarryApplyList)
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)
        end
        self:UpDateJieYuanStatePanl()
    end)
    
    -- 订阅好友列表更新事件
    eventTokens.friendListUpdate = xialvMainData:Subscribe("friend_list_update", function(data)
        self.MarryIntimacyList = data.MarryIntimacyList or {}
        if self.panl_xunyuan then
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)
        end
        self:QmdPanlUp()
    end)
    
    -- 订阅传送更新事件
    eventTokens.chuansongUpdate = xialvMainData:Subscribe("chuansong_update", function(data)
        self.SkillCDTime = data.lastUseTime or 0
        -- self:XLAttrPanl()

        local timeDis = self.SkillCDTime + 180 - SL:GetValue("SERVER_TIME")
        if timeDis > 0 then
            self.btn_transmission_zj = FGUI:ui_delegate(self.page_xialv.btn_transmission)
            self.cdMask = SL:CreateCDMask(self.btn_transmission_zj.cdmask,timeDis,180,2,false,true)
        end
    end)
end

-- 取消订阅所有事件
function xialvMain:UnsubscribeEvents()
    for _, token in pairs(eventTokens) do
        xialvMainData:Unsubscribe(token)
    end
    eventTokens = {}
end

-------------------------------↓↓↓ 本地方法 ↓↓↓---------------------------------------
function xialvMain:ChangePage()                                -- 切换右侧页签
    if self.PageIndex == 1 then                                -- 第一页  侠侣界面
        self:CreatXiaLvPanl()                                  
    elseif self.PageIndex == 2 then
        self:NewMarryPanl()                                 -- 第二页  新结缘界面
    elseif self.PageIndex == 3 then

    end
end

function xialvMain:CreatXiaLvPanl()                            -- #######侠缘面板页#######
    self.page_xialv = FGUI:ui_delegate(self._ui.page_xialv)                             -- 侠侣组件页
    self.page_xialvSelected = FGUI:getController(self._ui.page_xialv,"xialv")           -- 侠缘面板显示控制器 0未结缘 1为侠缘  2女女为金兰  3男男结义
    FGUI:Controller_setSelectedIndex(self.page_xialvSelected,self.JieYuanType)           -- 跳转当前侠缘页
    self.tipsSelected = FGUI:getController(self.component,"tips")                       -- tips控制器
    if self.JieYuanType == 0 then
        self.back = FGUI:ui_delegate(self.page_xialv.default)                           -- 当前侠缘页组件变量
        self.panl_xunyuan = FGUI:ui_delegate(self._ui.panl_xunyuan)                         -- 寻找缘分组件页
        self.panl_qinmidu = FGUI:ui_delegate(self.panl_xunyuan.panl_qinmidu)        
        self:NoJieYuanPanl()                                                            -- 未结缘界面    
    elseif self.JieYuanType == 1 then
        self.back = FGUI:ui_delegate(self.page_xialv.qinyuan)  
        self.panl_qinmidu = FGUI:ui_delegate(self.page_xialv.qinmufu)
        self:XLAttrPanl()                                                               -- 情缘界面
    elseif self.JieYuanType == 2 then
        self.back = FGUI:ui_delegate(self.page_xialv.jinlan)  
        self.panl_qinmidu = FGUI:ui_delegate(self.page_xialv.qinmufu)
        self:XLAttrPanl()                                                               -- 金兰界面
    elseif self.JieYuanType == 3 then
        self.back = FGUI:ui_delegate(self.page_xialv.jieyi)     
        self.panl_qinmidu = FGUI:ui_delegate(self.page_xialv.qinmufu)
        self:XLAttrPanl()                                                               -- 结义界面
    end
    FGUI:setOnClickEvent(self.back.btn_tips, function()                                 -- 查看tips按钮
        FGUI:Controller_setSelectedIndex(self.tipsSelected,self.tipsSelected.selectedIndex == 1 and 0 or 1)
    end)
    self.page_tips = FGUI:ui_delegate(self._ui.panl_tips)                               -- tips组件页
    FGUI:setOnClickEvent(self.page_tips.bg, function()                                  -- tips关闭按钮
        FGUI:Controller_setSelectedIndex(self.tipsSelected,0)
    end)
    FGUI:setOnClickEvent(self.page_tips.closetips, function()                           -- tips关闭按钮
        FGUI:Controller_setSelectedIndex(self.tipsSelected,0)
    end)
    FGUI:GRichTextField_setText(self.page_tips['n3'], Language_cfg['Description_100001']['Dec'])         -- tips文本内容  暂时写死

    self.jieyuanTips1 = FGUI:ui_delegate(self.page_xialv.jieyuan)
    FGUI:setOnClickEvent(self.jieyuanTips1.btn_close, function()          
        FGUI:setVisible(self.page_xialv.jieyuan,false)
    end)   
    
    
    self.jieyuanTips2 = FGUI:ui_delegate(self.page_xialv.jieyuan2)
    FGUI:setOnClickEvent(self.jieyuanTips2.btn_close, function()          
        FGUI:setVisible(self.page_xialv.jieyuan2,false)
    end)   
    FGUI:setOnClickEvent(self.jieyuanTips2.n28, function()               
        xialvMainData:RequestReplyDivorceApply({2}) 
        FGUI:setVisible(self.page_xialv.jieyuan2,false)  
    end)
    FGUI:setOnClickEvent(self.jieyuanTips2.n27, function()                
        xialvMainData:RequestReplyDivorceApply({1})
        FGUI:setVisible(self.page_xialv.jieyuan2,false)  
    end) 


    FGUI:GList_itemRenderer(self.panl_qinmidu.itemlist,handler(self,self.listQMDItemRenderer))          -- 好友列表
	FGUI:GList_setVirtual(self.panl_qinmidu.itemlist)
    FGUI:GList_setNumItems(self.panl_qinmidu.itemlist, #Marry_item_data)
    FGUI:GList_addOnClickItemEvent(self.panl_qinmidu.itemlist, function(context)
        local itemRoot = FGUI:GetChild(context.data,"itemRoot")
        local index=FGUI:GetIntData(itemRoot)
        self.itemindex = index
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        FGUI:GTextField_setText(self.panl_qinmidu['n28'], "拥有数量："..itemnum)
        FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 1 and 1 or 1)
        self:UpDateTipInfo()  
    end)
    

    self:XLJieYuanTC()
end

function xialvMain:NoJieYuanPanl()                             -- #######未结缘界面
    self.yuanfenSelected = FGUI:getController(self.component,"panl")                    -- 寻找缘分面板显示控制器 0隐藏 1显示
    FGUI:setOnClickEvent(self.panl_xunyuan.bg, function()                               -- 寻找侠缘关闭
        FGUI:Controller_setSelectedIndex(self.yuanfenSelected,self.yuanfenSelected.selectedIndex == 0 and 0 or 0)
    end)
    FGUI:setOnClickEvent(self.panl_xunyuan.btn_close, function()                        -- 寻找侠缘关闭
        FGUI:Controller_setSelectedIndex(self.yuanfenSelected,self.yuanfenSelected.selectedIndex == 0 and 0 or 0)
    end)

    self.zengliSelected = FGUI:getController(self._ui.panl_xunyuan,"panl")              -- 赠礼面板显示控制器 0隐藏 1显示
    
    -- self.selectItemSelected = FGUI:getController(self.panl_xunyuan.panl_qinmidu,"selectItem")   -- 赠送道具确认界面 控制器   
    self.itemtipsSelected = FGUI:getController(self.panl_xunyuan.panl_qinmidu,"itemtips")

    FGUI:setOnClickEvent(self.panl_qinmidu.bg, function()                               -- 寻找侠缘关闭
        -- if self.selectItemSelected.selectedIndex == 1 then
        --     FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 0 and 0 or 0)
        -- else
            FGUI:Controller_setSelectedIndex(self.zengliSelected,self.zengliSelected.selectedIndex == 0 and 0 or 0)
        -- end
    end)
    FGUI:setOnClickEvent(self.panl_qinmidu.btn_close, function()                        -- 赠礼面板关闭
        -- FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 0 and 0 or 0)
        FGUI:Controller_setSelectedIndex(self.zengliSelected,self.zengliSelected.selectedIndex == 0 and 0 or 0)
    end)

    
    --self:QMDFunc() 
    
    FGUI:GList_itemRenderer(self.panl_xunyuan.list_friendList,handler(self,self.listFriendItemRenderer))          -- 好友列表
	FGUI:GList_setVirtual(self.panl_xunyuan.list_friendList)
    FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
    FGUI:GList_addOnClickItemEvent(self.panl_xunyuan.list_friendList, function(context)
        
    end)

    FGUI:GList_itemRenderer(self.panl_xunyuan.list_jieyuanApply,handler(self,self.listJieyuanApplyItemRenderer))  -- 结缘申请列表
	FGUI:GList_setVirtual(self.panl_xunyuan.list_jieyuanApply)
    FGUI:GList_setNumItems(self.panl_xunyuan.list_jieyuanApply, #self.ShowMarryApplyList)
    FGUI:GList_addOnClickItemEvent(self.panl_xunyuan.list_jieyuanApply, function(context)
        
    end)

    self.xyListSelected = FGUI:getController(self._ui.panl_xunyuan,"list_page")         -- 列表显示控制器 0好友 1结缘申请
    FGUI:GList_addOnClickItemEvent(self.panl_xunyuan.list_page, function(context)    
        FGUI:GTextField_setText(self.panl_xunyuan.input_search, "")   
        local index = FGUI:GList_getSelectedIndex(self.panl_xunyuan.list_page)
        FGUI:Controller_setSelectedIndex(self.xyListSelected,self.xyListSelected.selectedIndex == index and index or index)
        if index == 0 then                                                              -- 刷新好友列表
            self.ShowFriendList = table.copy(self._friendList) 
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)            -- 刷新虚拟列表
        elseif index == 1 then                                                          -- 刷新结缘申请
            self.ShowMarryApplyList =  table.copy(self.MarryApplyList)
            FGUI:GList_setNumItems(self.panl_xunyuan.list_jieyuanApply, #self.ShowMarryApplyList)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_jieyuanApply)          -- 刷新虚拟列表
        end
    end)
    FGUI:setOnClickEvent(self.panl_xunyuan.btn_search, function()                       -- 搜索按钮
        local textInput = FGUI:GTextInput_getText(self.panl_xunyuan.input_search) 
        if self.xyListSelected.selectedIndex == 0 then                                  -- 搜索刷新好友列表
            self.ShowFriendList = table.copy(self._friendList)
            if textInput ~= "" then
                for i=#self.ShowFriendList,1, -1 do
                    local name = self.ShowFriendList[i]["UserName"]
                    if not string.find(name,textInput) then
                        table.remove(self.ShowFriendList,i)
                    end
                end
            end
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)            -- 刷新虚拟列表
        elseif self.xyListSelected.selectedIndex == 1 then                              -- 搜索刷新结缘申请
            self.ShowMarryApplyList =  table.copy(self.MarryApplyList)
            if textInput ~= "" then
                for i=#self.ShowMarryApplyList,1, -1 do
                    local name = self.ShowMarryApplyList[i][3]
                    if not string.find(name,textInput) then
                        table.remove(self.ShowMarryApplyList,i)
                    end
                end
            end
            FGUI:GList_setNumItems(self.panl_xunyuan.list_friendList, #self.ShowFriendList or 0)
            FGUI:GList_refreshVirtualList(self.panl_xunyuan.list_friendList)            -- 刷新虚拟列表
        end
    end)

    FGUI:setVisible(self.page_xialv.n11,true)
    FGUI:setVisible(self.page_xialv.n12,true)

    if self.OpenApplyPanl then
        FGUI:Controller_setSelectedIndex(self.yuanfenSelected,self.yuanfenSelected.selectedIndex == 1 and 1 or 1)
        local obj = FGUI:GetChildAt(self.panl_xunyuan.list_page,1)
        FGUI:GButton_FireClick(obj, true, true)                 -- 默认点击结缘列表 
    end

    -- Language_cfg
    -- self.xhyTips = FGUI:getController(self.page_xialv.default,"tips")         -- tips控制器
    -- FGUI:setOnClickEvent(self.back.btn_tips, function()                      
    --     FGUI:Controller_setSelectedIndex(self.xhyTips,self.xhyTips.selectedIndex == 1 and 0 or 1)
    -- end)
    -- self.wjyTipsPanl = FGUI:ui_delegate(self.back.wjyTips)        -- 未结缘提示面板
    -- FGUI:GTextField_setText(self.wjyTipsPanl.title, "说明")
    -- self.tipinfoScro = FGUI:ui_delegate(self.wjyTipsPanl.infoScro)
    -- FGUI:GRichTextField_setText(self.tipinfoScro.n3, Language_cfg['Description_100001']['Dec'])

    self:UpDateJieYuanStatePanl()                                                       -- 更新界面结缘状态界面
end
function xialvMain:listFriendItemRenderer(idx,item)            -- 未结缘界面 好友列表
    if self.ShowFriendList[idx+1] then
        local head = FGUI:GetChild(item,"head")                                                             -- 头像                          
        FGUI:SetIntData(head, idx+1)
        local actorId = self.ShowFriendList[idx+1].UserID
        local data = {
            Job = self.ShowFriendList[idx+1].Job,
            Sex = self.ShowFriendList[idx+1].Sex,
            AvatarID = self.ShowFriendList[idx+1].AvatarID,
            FrameID = self.ShowFriendList[idx+1].PhotoframeID,
        }
        FGUIFunction:SetCommonPlayerFrame(head, data)
        local textLabe_name = FGUI:GetChild(item,"textLabe_name")                                           -- 好友名
        local textLabel_favorabilityNum = FGUI:GetChild(item,"textLabel_favorabilityNum")                   -- 好友亲密度
        FGUI:GTextField_setText(textLabe_name, ""..self.ShowFriendList[idx+1].UserName)
        local qmdStr = "亲密度等级：0级"
        if self.MarryIntimacyList[""..actorId] then
            qmdStr = "亲密度等级："..self.MarryIntimacyList[""..actorId][1].."级"
        end
        FGUI:GTextField_setText(textLabel_favorabilityNum, ""..qmdStr)  
        local btn_jieyuan = FGUI:GetChild(item,"btn_jieyuan")                                               -- 结缘按钮
        local btn_geftItem = FGUI:GetChild(item,"btn_geftItem")                                             -- 赠礼按钮
        FGUI:setOnClickEvent(btn_geftItem, function()                                                       -- 点击赠礼按钮
            self.selectActor = actorId
            local obj = FGUI:GetChildAt(self.panl_qinmidu.itemlist,0)
            FGUI:GButton_FireClick(obj, true, true)                 -- 默认点击列表第一个 
            FGUI:Controller_setSelectedIndex(self.zengliSelected,self.zengliSelected.selectedIndex == 1 and 1 or 1)
            FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 0 and 0 or 0)
            self:QmdPanlUp()                                                                                -- 更新亲密度面板                  
        end)

        FGUI:setOnClickEvent(btn_jieyuan, function()                                        -- 发送结缘申请
            xialvMainData:RequestApplyMarry({actorId,self.ShowFriendList[idx+1].UserName})
        end)
    end
end
function xialvMain:listJieyuanApplyItemRenderer(idx,item)      -- 未结缘界面 结缘申请列表
    if self.ShowMarryApplyList[idx+1] then
        local head = FGUI:GetChild(item,"head")                                                             -- 头像                          
        FGUI:SetIntData(head, idx+1)
        local actorId = tonumber(self.ShowMarryApplyList[idx+1][4])
        local data = {
            Job = self.KeyFriendList[actorId].Job,
            Sex = self.KeyFriendList[actorId].Sex,
            AvatarID = self.KeyFriendList[actorId].AvatarID,
            FrameID = self.KeyFriendList[actorId].PhotoframeID,
        }
        FGUIFunction:SetCommonPlayerFrame(head, data)
        local textLabe_name = FGUI:GetChild(item,"textLabe_name")                                           -- 好友名
        local textLabel_favorabilityNum = FGUI:GetChild(item,"textLabel_favorabilityNum")                   -- 好友亲密度
        FGUI:GTextField_setText(textLabe_name, ""..self.KeyFriendList[actorId].UserName)
        local qmdStr = "亲密度等级：0级"
        if self.MarryIntimacyList[""..actorId] then
            qmdStr = "亲密度等级："..self.MarryIntimacyList[""..actorId][1].."级"
        end
        FGUI:GTextField_setText(textLabel_favorabilityNum, ""..qmdStr)  
        local btn_agree = FGUI:GetChild(item,"btn_agree")                                               -- 同意按钮
        local btn_reject = FGUI:GetChild(item,"btn_reject")                                             -- 拒绝按钮
        FGUI:setOnClickEvent(btn_agree, function()                                        -- 同意按钮
            xialvMainData:RequestReplyMarryApply({actorId,1})
        end)
        FGUI:setOnClickEvent(btn_reject, function()                                        -- 拒绝按钮
            xialvMainData:RequestReplyMarryApply({actorId,0})
        end)
    end
end

function xialvMain:QmdPanlUp()                                 -- 亲密度界面更新
    local curlv,curexp = 0,0
    if self.MarryIntimacyList[""..self.selectActor] then
        curlv = self.MarryIntimacyList[""..self.selectActor][1]
        curexp = self.MarryIntimacyList[""..self.selectActor][2]
    end
    FGUI:GTextField_setText(self.panl_qinmidu.textLabel_showIntimate, curlv.."级")
    local nextlv = curlv+1
    if nextlv > #Marry_qmd_data then nextlv = #Marry_qmd_data end
    --self.progressBarPanl = FGUI:ui_delegate(self.panl_qinmidu.progressBar)         -- 进度条组件
    FGUI:GProgressBar_setValue(self.panl_qinmidu.progressBar, math.ceil(curexp/Marry_qmd_data[nextlv]['needexp']*100))
    FGUI:GTextField_setText(self.panl_qinmidu.textLabel_progressNum, curexp.."/"..Marry_qmd_data[nextlv]['needexp'])
    
    FGUI:setOnClickEvent(self.panl_qinmidu['btn_add'],function()
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        --if self.selectqmditemnum < itemnum then
            self.selectqmditemnum = self.selectqmditemnum+1
            FGUI:GTextField_setText(self.panl_qinmidu['input_itemNum'], ""..self.selectqmditemnum)
        --end
    end)
    FGUI:setOnClickEvent(self.panl_qinmidu['btn_reduce'],function()
        if self.selectqmditemnum > 0 then
            self.selectqmditemnum = self.selectqmditemnum-1
            FGUI:GTextField_setText(self.panl_qinmidu['input_itemNum'], ""..self.selectqmditemnum)
        end
    end)
    -- FGUI:setOnClickEvent(self.panl_qinmidu['btn_num'],function()
    --     self.selectqmditemnum = Marry_item_data[self.itemindex]['btnnum'] or 1
    --     FGUI:GTextField_setText(self.panl_qinmidu['input_itemNum'], ""..self.selectqmditemnum)
    -- end)
    --输入框文本改变
    FGUI:GTextInput_addOnChanged(self.panl_qinmidu['input_itemNum'], function(context)
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        if not IsPureNumber(context.sender.text) then
            self.selectqmditemnum = tonumber(string.match(context.sender.text, "%d+")) or 1
        else
            self.selectqmditemnum = tonumber(context.sender.text)
        end
        if self.selectqmditemnum > itemnum then
            self.selectqmditemnum = itemnum
        end
        FGUI:GTextField_setText(self.panl_qinmidu['input_itemNum'], ""..self.selectqmditemnum)
    end)
    FGUI:setOnClickEvent(self.panl_qinmidu['btn_giftItem'],function()  --制造道具
        xialvMainData:RequestAddFriendIntimacyExp({self.selectActor,self.itemindex,self.selectqmditemnum,1}) --请求增加亲密度
    end)
    local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
    FGUI:GTextField_setText(self.panl_qinmidu['n28'], "拥有数量："..itemnum)
    
end
function xialvMain:listQMDItemRenderer(idx,item)            -- 未结缘界面 好友列表
    if Marry_item_data[idx+1] then
        
        local itemRoot = FGUI:GetChild(item,"itemRoot")
        FGUI:SetIntData(itemRoot, idx+1)
        local itemid = Marry_item_data[idx+1]['itemid']
        local itemData = SL:GetValue("ITEM_DATA", itemid)      
        local itemnum = SL:GetValue("ITEMCOUNT", itemid)
        local extData = {}
        extData.hideTip = true --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        -- self.ZLshow_item = FGUI:ui_delegate(self.panl_qinmidu.show_item1)            -- 展示道具组件
        ItemUtil:ItemShow_Create(itemData,itemRoot,extData) 
        local n26 = FGUI:GetChild(item,"n26")
        FGUI:GTextField_setText(n26, itemData.Name)
    end
end
function xialvMain:UpDateJieYuanStatePanl()                    -- 更新界面结缘状态界面
    self.NoJieYuanFont = FGUI:ui_delegate(self.back.n0)        -- 是否结缘文字组件
    if self.JieYuanObj > 0 then
        FGUI:GTextField_setText(self.NoJieYuanFont.n1, "已结缘")
        FGUI:GTextField_setText(self.back.n6, "前往契约")
        FGUI:setOnClickEvent(self.back.btn_findYuanfen, function()                          -- 寻找缘分
            -- 前往结缘npc
            xialvMainData:RequestMove()
        end)
    else
        FGUI:GTextField_setText(self.NoJieYuanFont.n1, "尚未结缘")
        FGUI:GTextField_setText(self.back.n6, "寻找缘分")
        FGUI:setOnClickEvent(self.back.btn_findYuanfen, function()                          -- 寻找缘分
            FGUI:Controller_setSelectedIndex(self.yuanfenSelected,self.yuanfenSelected.selectedIndex == 1 and 0 or 1)
        end)
    end
end

function xialvMain:XLAttrPanl()                                -- #######情缘界面更新
    -- self.back 
    self.selectActor = self.JieYuanObj
    local nextXYLv = self.MarryAllInfo[3]+1 > #Marry_xy_data and #Marry_xy_data or self.MarryAllInfo[3]+1
    self.XLAttrRight = FGUI:ui_delegate(self.back.n57)                      -- 侠侣右侧属性展示  
    self.XLUpXH = FGUI:ui_delegate(self.back.n58)                           -- 侠侣右侧消耗展示  
    if self.MarryAllInfo[3] > 0 then
        FGUI:setVisible(self.XLAttrRight.textShow_wu,false)
        FGUI:setVisible(self.XLAttrRight.textLabel_1,true)
    elseif self.MarryAllInfo[3] == nextXYLv then
        FGUI:setVisible(self.XLAttrRight.textShow_wu,false)
        FGUI:setVisible(self.XLAttrRight.textLabel_1,true)
        FGUI:setVisible(self.back.n58,false)                                -- 满级隐藏消耗
        FGUI:setVisible(self.back.n12,false)
    else
        FGUI:setVisible(self.XLAttrRight.textShow_wu,true)
    end
    
    if Marry_xy_data[self.MarryAllInfo[3]] then                                  -- 当前侠缘等级属性
        local jhAttrTab = Marry_xy_data[self.MarryAllInfo[3]]['attr_bonus']
        local str = ""
        for i=1,#jhAttrTab do
            local name = attrConfigs[jhAttrTab[i][1]]['Name'].."："
            local value = jhAttrTab[i][2]
            if str ~= "" then
                str = str.."<br>"
            end
            str = str.."<font color='#fff5da'>"..name.."</font><font color='#7dc6b3'>+"..value.."</font>"
        end
        FGUI:GRichTextField_setText(self.XLAttrRight.textLabel_1,str)
    end
    if Marry_xy_data[nextXYLv] then                                         -- 下级侠缘等级属性
        local jhAttrTab = Marry_xy_data[nextXYLv]['attr_bonus']
        local str = ""
        for i=1,#jhAttrTab do
            local name = attrConfigs[jhAttrTab[i][1]]['Name'].."："
            local value = jhAttrTab[i][2]
            if str ~= "" then
                str = str.."<br>"
            end
            str = str.."<font color='#fff5da'>"..name.."</font><font color='#7dc6b3'>+"..value.."</font>"
        end
        FGUI:GRichTextField_setText(self.XLAttrRight.textLabel_2,str)

        local xhTab = Marry_xy_data[nextXYLv]['xhlist']                     -- 更新消耗道具图标
        local itemData = SL:GetValue("ITEM_DATA", xhTab[1])
        local mynum = SL:GetValue("ITEMCOUNT", xhTab[1])
        -- local path = "ui://public/icon_item0"
        -- if itemData.Looks then
        --     if itemData.Looks and itemData.Looks >= 0 then
        --         path = ItemUtil:GetIconResPathByItemID(itemData.ID)
        --     end
        -- end
        -- FGUI:GLoader_setUrl(self.XLUpXH.n3, path)
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        ItemUtil:ItemShow_Create(itemData,self.XLUpXH.n5,extData)

        FGUI:GTextField_setText(self.XLUpXH.n4,mynum.."/"..xhTab[2])        -- 更新消耗数
        if mynum >= xhTab[2] then
            FGUI:GTextField_setColor(self.XLUpXH.n4, "#00FF00") -- 设置为绿色
        else
            FGUI:GTextField_setColor(self.XLUpXH.n4, "#FF0000") -- 设置为红色
        end
    end

    -- self.MarryAllInfo 侠侣信息 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
    FGUI:GTextField_setText(self.back.n42, self.MarryAllInfo[2])
    FGUI:GTextField_setText(self.back.n41, os.date('%Y-%m-%d', self.MarryAllInfo[1]))          -- 结缘时期
    local curlv = self.MarryAllInfo[3] > 0 and math.floor((self.MarryAllInfo[3]-1)/5) or 0 
    local curxing = self.MarryAllInfo[3] > 0 and (self.MarryAllInfo[3]-1)%5+1 or 0 
    FGUI:GTextField_setText(self.back.textLabel_level, curlv.."级")

    self.XLRightSkill1 = FGUI:ui_delegate(self.back.n46)                      -- 侠侣右侧技能解锁1
    self.XLRightSkill2 = FGUI:ui_delegate(self.back.n47)                      -- 侠侣右侧技能解锁2
    self.btn_transmissionPL = FGUI:ui_delegate(self.back.btn_transmission)    -- 传送按钮组件
    if self.MarryAllInfo[3] < tonumber(Marry_xy_data[1]['skill1'][1]) then
        local lv = tonumber(Marry_xy_data[1]['skill1'][1]) > 0 and math.floor((tonumber(Marry_xy_data[1]['skill1'][1])-1)/5) or 0 
        local xing = tonumber(Marry_xy_data[1]['skill1'][1]) > 0 and (tonumber(Marry_xy_data[1]['skill1'][1])-1)%5+1 or 0 
        FGUI:GTextField_setText(self.XLRightSkill1.n7,lv.."级"..xing.."星解锁" )
        local lv = tonumber(Marry_xy_data[1]['skill2'][1]) > 0 and math.floor((tonumber(Marry_xy_data[1]['skill2'][1])-1)/5) or 0 
        local xing = tonumber(Marry_xy_data[1]['skill2'][1]) > 0 and (tonumber(Marry_xy_data[1]['skill2'][1])-1)%5+1 or 0 
        FGUI:GTextField_setText(self.XLRightSkill2.n7,lv.."级"..xing.."星解锁" )
        FGUI:setVisible(self.XLRightSkill1.n10,true)
        FGUI:setVisible(self.XLRightSkill2.n10,true)
    elseif self.MarryAllInfo[3] < tonumber(Marry_xy_data[1]['skill2'][1]) then
        local lv = tonumber(Marry_xy_data[1]['skill2'][1]) > 0 and math.floor((tonumber(Marry_xy_data[1]['skill2'][1])-1)/5) or 0 
        local xing = tonumber(Marry_xy_data[1]['skill2'][1]) > 0 and (tonumber(Marry_xy_data[1]['skill2'][1])-1)%5+1 or 0 
        FGUI:GTextField_setText(self.XLRightSkill2.n7,lv.."级"..xing.."星解锁" )
        FGUI:GTextField_setText(self.XLRightSkill1.n7,"" )
        FGUI:setVisible(self.XLRightSkill1.n10,false)
        FGUI:setVisible(self.XLRightSkill2.n10,true)
    else
        FGUI:GTextField_setText(self.XLRightSkill1.n7,"" )
        FGUI:GTextField_setText(self.XLRightSkill2.n7,"" )
        FGUI:setVisible(self.XLRightSkill1.n10,false)
        FGUI:setVisible(self.XLRightSkill2.n10,false)
        FGUI:setVisible(self.btn_transmissionPL.n1,false)
    end

    local cdTime = Marry_xy_data[self.MarryAllInfo[3]] and Marry_xy_data[self.MarryAllInfo[3]].skill_cd or 300
    local timeDis = self.SkillCDTime + cdTime - SL:GetValue("SERVER_TIME")
    if timeDis > 0 then
        self.cdMask = SL:CreateCDMask(self.back.btn_transmission,timeDis,cdTime,2,false,true)
    end


    self.skilltipsSelected = FGUI:getController(self._ui.page_xialv,"skilltips")                    -- 寻找缘分面板显示控制器 0隐藏 1显示
    self.skilltipsIndex = 1
    FGUI:setOnClickEvent(self.back.n46, function()                     -- 提升等级
        self.skilltipsIndex = 1
        self:UpDateSkillTipFont() 
        FGUI:Controller_setSelectedIndex(self.skilltipsSelected,self.skilltipsSelected.selectedIndex == 1 and 1 or 1)
    end)
    FGUI:setOnClickEvent(self.back.n47, function()                     -- 提升等级
        self.skilltipsIndex = 2
        self:UpDateSkillTipFont() 
        FGUI:Controller_setSelectedIndex(self.skilltipsSelected,self.skilltipsSelected.selectedIndex == 1 and 1 or 1)
    end)
    self.Panl_skilltips = FGUI:ui_delegate(self.page_xialv.skilltips)   
    FGUI:setOnClickEvent(self.Panl_skilltips.bg, function()                     -- 提升等级
        FGUI:Controller_setSelectedIndex(self.skilltipsSelected,self.skilltipsSelected.selectedIndex == 0 and 0 or 0)
    end)

    self.XLCenterStar = FGUI:ui_delegate(self.back.star)                      -- 侠侣中间星星展示
    for i=1,5 do
        if i <= curxing then
            FGUI:setVisible(self.XLCenterStar["xing"..i],true)
        else
            FGUI:setVisible(self.XLCenterStar["xing"..i],false)
        end
    end

    FGUI:setOnClickEvent(self.back.btn_upgrade, function()                     -- 提升等级
        xialvMainData:RequestAddMarryExp()
    end)
    FGUI:setOnClickEvent(self.back.btn_transmission, function()                -- 传送
        xialvMainData:RequestMarryTeleport()
    end)
    FGUI:setOnClickEvent(self.back.btn_releaseYuan, function()                -- 解缘
        FGUI:setVisible(self.page_xialv.jieyuan,true)
    end)

    FGUI:setOnClickEvent(self.back.btn_transmission, function()                -- 传送
        xialvMainData:RequestMarryTeleport()
    end)


    
    -- self.selectItemSelected = FGUI:getController(self.page_xialv.qinmufu,"selectItem")
    self.itemtipsSelected = FGUI:getController(self.page_xialv.qinmufu,"itemtips")
    
    FGUI:setOnClickEvent(self.back.btn_intimacy, function()                -- 传送
        local obj = FGUI:GetChildAt(self.panl_qinmidu.itemlist,0)
        FGUI:GButton_FireClick(obj, true, true)                 -- 默认点击列表第一个 
        FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 0 and 0 or 0)
        FGUI:setVisible(self.page_xialv.qinmufu,true)
    end)

    FGUI:setOnClickEvent(self.panl_qinmidu.bg, function()                               -- 寻找侠缘关闭
        -- if self.selectItemSelected.selectedIndex == 1 then
        --     FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 0 and 0 or 0)
        --     FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 0 and 0 or 0)
        -- else
            FGUI:setVisible(self.page_xialv.qinmufu,false)
        -- end
    end)
    FGUI:setOnClickEvent(self.panl_qinmidu.btn_close, function()                        -- 赠礼面板关闭
        -- FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 0 and 0 or 0)
        -- FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 0 and 0 or 0)
        FGUI:setVisible(self.page_xialv.qinmufu,false)
    end)

    if self._XiaLvModel1 then
        self:UIModel_Unbind(self.page_xialv.graph_fxialv_nan)
    end
    if self._XiaLvModel2 then
        self:UIModel_Unbind(self.page_xialv.graph_fxialv_nv)
    end
    self._XiaLvModel1 = self:UIModel_Bind(self.page_xialv.graph_fxialv_nan)
    self._XiaLvModel2 = self:UIModel_Bind(self.page_xialv.graph_fxialv_nv)

	FGUI:UIModel_setObjectEulerAngles(self._XiaLvModel1, nil, 0, 0, 0)
    FGUI:UIModel_setObjectEulerAngles(self._XiaLvModel2, nil, 0, 0, 0)

    local bodyId = nil
    local weaponId = nil
    local helmetId = nil
	local faceId = nil
    local Job = SL:GetValue("JOB")
    local modelData = SL:GetValue("FEATURE")
    if modelData then 
		local extData = {}
		extData.sex = Sex
		extData.job = Job
		extData.bodyId   = 710197    -- 女 710196
		extData.helmetId = modelData.helmetID == 0 and helmetId or modelData.helmetID
        extData.weaponId = modelData.weaponID == 0 and weaponId or modelData.weaponID
		extData.faceId   = modelData.faceID == 0 and weaponId or modelData.faceID
        if self.JieYuanType == 1 then       -- 情缘界面
            extData.sex = 0
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel1, extData, nil, nil,Vector3.one * 1)
            extData.sex = 1
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel2, extData, nil, nil,Vector3.one * 1)                                                      
        elseif self.JieYuanType == 2 then   -- 金兰界面
            extData.sex = 1
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel1, extData, nil, nil,Vector3.one * 1)
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel2, extData, nil, nil,Vector3.one * 1)                                       
        elseif self.JieYuanType == 3 then   -- 结义界面
            extData.sex = 0
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel1, extData, nil, nil,Vector3.one * 1)
            self._FashionModelIndex = FGUI:UIModel_addCharacterModel(self._XiaLvModel2, extData, nil, nil,Vector3.one * 1)                                                            
        end
    end
 
    FGUI:setVisible(self.page_xialv.n11,false)
    FGUI:setVisible(self.page_xialv.n12,false)

    --self:QMDFunc() 
    self:QmdPanlUp()            
end

function xialvMain:XLJieYuanTC()                               -- #######解缘申请弹窗
    local stopTime = tonumber(self.JieYuanStopTime) or 0
    local applyObj = tonumber(self.DivorceApplyObj) or 0

    -- 对方已向你发起解缘：显示同意/拒绝面板
    if stopTime > 0 and applyObj == 0 then
        FGUI:setVisible(self.page_xialv.jieyuan2, true)
    else
        FGUI:setVisible(self.page_xialv.jieyuan2, false)
    end

    if stopTime > 0 and applyObj == 1 then
        -- 自己已申请解缘：可取消申请
        FGUI:GTextField_setText(self.jieyuanTips1.n4, "您已申请解缘。对方24小时内未拒绝将自动解除。是否取消本次申请？")
        if self.jieyuanTips1.n28 then
            FGUI:GButton_setTitle(self.jieyuanTips1.n28, "关闭")
        end
        if self.jieyuanTips1.n27 then
            FGUI:GButton_setTitle(self.jieyuanTips1.n27, "取消申请")
        end
        FGUI:setOnClickEvent(self.jieyuanTips1.n28, function()
            FGUI:setVisible(self.page_xialv.jieyuan, false)
        end)
        FGUI:setOnClickEvent(self.jieyuanTips1.n27, function()
            xialvMainData:RequestReplyDivorceApply({2})
            FGUI:setVisible(self.page_xialv.jieyuan, false)
        end)
    else
        -- 首次确认解缘
        FGUI:GTextField_setText(self.jieyuanTips1.n4, "解除侠侣缘分？对方24小时内未拒绝自动解除。")
        if self.jieyuanTips1.n28 then
            FGUI:GButton_setTitle(self.jieyuanTips1.n28, "取消")
        end
        if self.jieyuanTips1.n27 then
            FGUI:GButton_setTitle(self.jieyuanTips1.n27, "解除缘分")
        end
        FGUI:setOnClickEvent(self.jieyuanTips1.n28, function()
            FGUI:setVisible(self.page_xialv.jieyuan, false)
        end)
        FGUI:setOnClickEvent(self.jieyuanTips1.n27, function()
            xialvMainData:RequestApplyDivorce()
            FGUI:setVisible(self.page_xialv.jieyuan, false)
        end)
    end
end

function xialvMain:QMDFunc()                               -- #######亲密度面板方法更新  废弃
    self.item1Selected = FGUI:getController(self.panl_qinmidu.show_item1,"选中")         
    self.item2Selected = FGUI:getController(self.panl_qinmidu.show_item2,"选中")  
    
    FGUI:Controller_setSelectedIndex(self.item1Selected,self.item1Selected.selectedIndex == 1 and 1 or 1)   -- 默认选中第一个
   Marry_item_data[self.itemindex]['itemid'] = 2423
    self:UpDateTipInfo()
    FGUI:setOnClickEvent(self.panl_qinmidu.show_item1, function()                       
       Marry_item_data[self.itemindex]['itemid'] = 2423
        self:UpDateTipInfo()
        FGUI:Controller_setSelectedIndex(self.item1Selected,self.item1Selected.selectedIndex == 1 and 1 or 1)
        FGUI:Controller_setSelectedIndex(self.item2Selected,self.item2Selected.selectedIndex == 0 and 0 or 0)
    end)
    FGUI:setOnClickEvent(self.panl_qinmidu.show_item2, function()       
       Marry_item_data[self.itemindex]['itemid'] = 2424    
        self:UpDateTipInfo()             
        FGUI:Controller_setSelectedIndex(self.item1Selected,self.item1Selected.selectedIndex == 0 and 0 or 0)
        FGUI:Controller_setSelectedIndex(self.item2Selected,self.item2Selected.selectedIndex == 1 and 1 or 1)
    end)
    self.page_selectItemnum = FGUI:ui_delegate(self.panl_qinmidu.page_selectItemnum)            -- 赠送道具确认界面
    FGUI:setOnClickEvent(self.panl_qinmidu.btn_giftItem, function()                             -- 打开赠送道具确认界面
        local itemData = SL:GetValue("ITEM_DATA",Marry_item_data[self.itemindex]['itemid'])
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        local extData = {}
        extData.hideTip = false --是否隐藏默认的Tip
        extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
        extData.clickCallback = false --单击事件回调
        extData.doubleClickCallback = false --双击事件回调
        extData.bgVisible = true --背景隐藏
        ItemUtil:ItemShow_Create(itemData,self.page_selectItemnum.show_item,extData)
        local itemfont = FGUI:GetChild(self.page_selectItemnum.show_item,"Text_count")
        FGUI:GTextField_setText(itemfont, itemnum) 
        -- FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 1 and 1 or 1)
        self.selectqmditemnum = 1 -- 选中道具数
        FGUI:GTextField_setText(self.page_selectItemnum['input_itemNum'], ""..self.selectqmditemnum)
    end)
    -- FGUI:setOnClickEvent(self.page_selectItemnum.show_item, function()       
    --     FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 1 and 1 or 1)   
    -- end)

    FGUI:setOnClickEvent(self.page_selectItemnum['btn_add'],function()
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        if self.selectqmditemnum < itemnum then
            self.selectqmditemnum = self.selectqmditemnum+1
            FGUI:GTextField_setText(self.page_selectItemnum['input_itemNum'], ""..self.selectqmditemnum)
        end
    end)
    FGUI:setOnClickEvent(self.page_selectItemnum['btn_reduce'],function()
        if self.selectqmditemnum > 0 then
            self.selectqmditemnum = self.selectqmditemnum-1
            FGUI:GTextField_setText(self.page_selectItemnum['input_itemNum'], ""..self.selectqmditemnum)
        end
    end)
    --输入框文本改变
    FGUI:GTextInput_addOnChanged(self.page_selectItemnum['input_itemNum'], function(context)
        local itemnum = SL:GetValue("ITEMCOUNT",Marry_item_data[self.itemindex]['itemid'])
        if not IsPureNumber(context.sender.text) then
            self.selectqmditemnum = tonumber(string.match(context.sender.text, "%d+")) or 1
        else
            self.selectqmditemnum = tonumber(context.sender.text)
        end
        if self.selectqmditemnum > itemnum then
            self.selectqmditemnum = itemnum
        end
        FGUI:GTextField_setText(self.page_selectItemnum['input_itemNum'], ""..self.selectqmditemnum)
    end)
    FGUI:setOnClickEvent(self.page_selectItemnum['btn_yes'],function()  --制造道具
        xialvMainData:RequestAddFriendIntimacyExp({self.selectActor,self.itemindex,self.selectqmditemnum,1})
        -- FGUI:Controller_setSelectedIndex(self.selectItemSelected,self.selectItemSelected.selectedIndex == 0 and 0 or 0)
    end)
end

function xialvMain:UpDateSkillTipFont()                               -- #######亲密度面板方法更新

    local curStr,nextStr,nextJHStr = "","",""
    local skill1max,skill2max = #Marry_xy_data[1]['skill1'],#Marry_xy_data[1]['skill2']
    if self.skilltipsIndex == 1 then
        local curlv,nextlv = 0,0
        for i=#Marry_xy_data[1]['skill1'],1, -1 do
            if self.MarryAllInfo[3] >= Marry_xy_data[1]['skill1'][i] then
                curlv = i
                break
            end
        end
        nextlv = curlv+1 > skill1max and skill1max or curlv+1
        if curlv == skill1max then
            curStr = "举案齐眉Lv."..skill1max.."：侠侣组队时打怪经验加成提升"..Marry_xy_data[Marry_xy_data[1]['skill1'][skill1max]]['exp_bonus'].."%"
            nextStr = ""
            nextJHStr = "下一星级：已满级"
        elseif curlv == 0 then
            curStr = "未激活"
            nextStr = "举案齐眉Lv.1：侠侣组队时打怪经验加成提升"..Marry_xy_data[Marry_xy_data[1]['skill1'][1]]['exp_bonus'].."%"
            nextJHStr = "下一星级："..Marry_xy_data[1]['skill1'][1].."星激活"
        else
            curStr = "举案齐眉Lv."..curlv.."：侠侣组队时打怪经验加成提升"..Marry_xy_data[Marry_xy_data[1]['skill1'][curlv]]['exp_bonus'].."%"
            nextStr = "举案齐眉Lv."..nextlv.."：侠侣组队时打怪经验加成提升"..Marry_xy_data[Marry_xy_data[1]['skill1'][nextlv]]['exp_bonus'].."%"
            nextJHStr = "下一星级："..Marry_xy_data[1]['skill1'][nextlv].."星升级"
        end
        curStr = "举案齐眉：侠侣同队同图，经验+10%、爆率+20%"
        nextStr = ""
        nextJHStr = ""
    elseif self.skilltipsIndex == 2 then
        local curlv,nextlv = 0,0
        for i=#Marry_xy_data[1]['skill2'],1, -1 do
            if self.MarryAllInfo[3] >= Marry_xy_data[1]['skill2'][i] then
                curlv = i
                break
            end
        end
        nextlv = curlv+1 > skill2max and skill2max or curlv+1
        if curlv == skill1max then
            curStr = "双宿双飞Lv."..skill2max.."：立刻传送到侠侣身边，cd"..Marry_xy_data[Marry_xy_data[1]['skill2'][skill2max]]['skill_cd'].."秒"
            nextStr = ""
            nextJHStr = "下一星级：已满级"
        elseif curlv == 0 then
            curStr = "未激活"
            nextStr = "双宿双飞Lv.1：立刻传送到侠侣身边，cd"..Marry_xy_data[Marry_xy_data[1]['skill2'][1]]['skill_cd'].."秒"
            nextJHStr = "下一星级："..Marry_xy_data[1]['skill2'][1].."星激活"
        else
            curStr = "双宿双飞Lv."..curlv.."：立刻传送到侠侣身边，cd"..Marry_xy_data[Marry_xy_data[1]['skill2'][curlv]]['skill_cd'].."秒"
            nextStr = "双宿双飞Lv."..nextlv.."：立刻传送到侠侣身边，cd"..Marry_xy_data[Marry_xy_data[1]['skill2'][nextlv]]['skill_cd'].."秒"
            nextJHStr = "下一星级："..Marry_xy_data[1]['skill2'][nextlv].."星升级"
        end
        curStr = "双宿双飞：立刻传送到侠侣身边，cd"..Marry_xy_data[Marry_xy_data[1]['skill2'][1]]['skill_cd'].."秒"
        nextStr = ""
        nextJHStr = ""
    end

    FGUI:GTextField_setText(self.Panl_skilltips.n2,""..curStr )
    FGUI:GTextField_setText(self.Panl_skilltips.n3,""..nextJHStr )
    FGUI:GTextField_setText(self.Panl_skilltips.n4,""..nextStr )
end

function xialvMain:UpDateTipInfo()                               -- #######亲密度面板Tips更新
    self.item_tips = FGUI:ui_delegate(self.panl_qinmidu.item_tips)
    --Marry_item_data[self.itemindex]['itemid']
    local itemData = SL:GetValue("ITEM_DATA",Marry_item_data[self.itemindex]['itemid'])
    FGUI:GTextField_setText(self.item_tips.n3, itemData.Name) 
    FGUI:GRichTextField_setText(self.item_tips.n4, itemData.Desc) 
    local extData = {}
    extData.hideTip = true --是否隐藏默认的Tip
    extData.itemTipData = itemData --table类型，对应ItemTips.ShowTip传入的参数
    extData.clickCallback = false --单击事件回调
    extData.doubleClickCallback = false --双击事件回调
    extData.bgVisible = true --背景隐藏
    ItemUtil:ItemShow_Create(itemData,self.item_tips.n2,extData)
    FGUI:setOnClickEvent(self.item_tips.bg, function()                               -- 寻找侠缘关闭
        FGUI:Controller_setSelectedIndex(self.itemtipsSelected,self.itemtipsSelected.selectedIndex == 0 and 0 or 0)
    end)
end

function xialvMain:NewMarryPanl()                               -- #######新结缘界面#######
    self.page_xialv = FGUI:ui_delegate(self._ui.marriageMain_panl)                      -- 新结缘组件页
    FGUI:setOnClickEvent(self.page_xialv.btn_close, function()                             -- 关闭按钮
        FGUI:Close("Marriage", "xialvMain")
    end)
    self.page_xialvSelected = FGUI:getController(self._ui.marriageMain_panl,"tips")     -- 技能信息tips控制器
    FGUI:GTextField_setText(self.page_xialv.n32, "我的情缘："..self.MarryAllInfo[2])
    FGUI:GTextField_setText(self.page_xialv.n30, "结婚纪念日："..os.date('%Y-%m-%d', self.MarryAllInfo[1]))          -- 结缘时期

    local data1 = {
        Job = SL:GetValue("JOB"),
        Sex = SL:GetValue("SEX"),
    }
    FGUIFunction:SetCommonPlayerFrame(self.page_xialv.icon_showPlayer1, data1)
    
    -- 更新第二个玩家信息
    local data2 = {
        Job = self.MarryAllInfo[5],
        Sex = self.MarryAllInfo[6],
    }
    FGUIFunction:SetCommonPlayerFrame(self.page_xialv.icon_showPlayer2, data2)
    
    -- 更新玩家名称
    FGUI:GTextField_setText(self.page_xialv.textLabel_Player1, SL:GetValue("USER_NAME"))
    FGUI:GTextField_setText(self.page_xialv.textLabel_Player2, self.MarryAllInfo[2])

    FGUI:setOnClickEvent(self.page_xialv.btn_releaseYuan, function()                -- 解缘
        FGUI:setVisible(self.page_xialv.jieyuan,true)
    end)
    FGUI:setOnClickEvent(self.page_xialv.btn_transmission, function()                -- 传送
        xialvMainData:RequestMarryTeleport()
    end)

    local timeDis = self.SkillCDTime + 180 - SL:GetValue("SERVER_TIME")
    if timeDis > 0 then
        self.btn_transmission_zj = FGUI:ui_delegate(self.page_xialv.btn_transmission)
        self.cdMask = SL:CreateCDMask(self.btn_transmission_zj.cdmask,timeDis,180,2,false,true)
    end

    self.jieyuanTips1 = FGUI:ui_delegate(self.page_xialv.jieyuan)
    FGUI:setOnClickEvent(self.jieyuanTips1.btn_close, function()          
        FGUI:setVisible(self.page_xialv.jieyuan,false)
    end)   
    
    
    self.jieyuanTips2 = FGUI:ui_delegate(self.page_xialv.jieyuan2)
    FGUI:setOnClickEvent(self.jieyuanTips2.btn_close, function()          
        FGUI:setVisible(self.page_xialv.jieyuan2,false)
    end)   
    FGUI:setOnClickEvent(self.jieyuanTips2.n28, function()               
        xialvMainData:RequestReplyDivorceApply({2}) 
        FGUI:setVisible(self.page_xialv.jieyuan2,false)  
    end)
    FGUI:setOnClickEvent(self.jieyuanTips2.n27, function()                
        xialvMainData:RequestReplyDivorceApply({1})
        FGUI:setVisible(self.page_xialv.jieyuan2,false)  
    end)
    FGUI:GTextField_setText(self.page_xialv.n38, "举案齐眉：侠侣同线路，经验+10%、爆率+10%")
    FGUI:GTextField_setText(self.page_xialv.n39, "双宿双飞：立刻传送到侠侣身边，cd180秒")
    self:XLJieYuanTC()  
end


return xialvMain
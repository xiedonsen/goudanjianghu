local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainMission = class("MainMission", BaseFGUILayout)
local MainMissionData = require("FGUILayout/Main/MainMissionData")
local taskDeliverData = require("FGUILayout/A_TaskDeliver/taskDeliverData")
local Task_cfg = require("game_config/cfgcsv/Task")
local Language_cfg = require("game_config/cfgcsv/Language")
local righttoppanlData = SL:RequireFile("FGUILayout/A_Right/righttoppanlData")
local MonRecommend = require("game_config/cfgcsv/MonRecommend")
function MainMission:Create()
	self._ui = FGUI:ui_delegate(self.component)
    self._topMission = nil
    self._missionDatas = {}
    self._missionMovies = {}
    self._isRefreshing = false  -- 添加防循环标志
    
    FGUI:GList_setVirtual(self._ui.List_mission)
    FGUI:GList_itemRenderer(self._ui.List_mission, handler(self, self.OnItemRendererMission))
    FGUI:GList_addOnClickItemEvent(self._ui.List_mission, handler(self, self.OnListMissionItemClick))
    
    -- 订阅数据更新 - 使用更安全的回调方式
    self._dataCallback = function(data)
        self:OnDataUpdate(data)
    end
    MainMissionData:Subscribe(self._dataCallback)
    
end

function MainMission:Enter()
    self:InitMissions()
    self:RegisterEvent()
    FGUIFunction:RegisterGuideData(FGUIDefine.GuideDataKey.MissionGuideFunc, handler(self, self.GetGuideItem))
    SL:ComponentAttach(SLDefine.SUIComponentTable.MainRootMission, self._ui.Node_attach)
end

function MainMission:Exit()
    SL:ComponentDetach(SLDefine.SUIComponentTable.MainRootMission)
    self:RemoveEvent()
    FGUIFunction:UnRegisterGuideData(FGUIDefine.GuideDataKey.MissionGuideFunc)
    -- 取消订阅数据更新
    if self._dataCallback then
        MainMissionData:Unsubscribe(self._dataCallback)
        self._dataCallback = nil
    end
end

function MainMission:Destroy()
    self._ui = nil
    -- 取消订阅数据更新
    if self._dataCallback then
        MainMissionData:Unsubscribe(self._dataCallback)
        self._dataCallback = nil
    end
end
-- 数据更新回调
function MainMission:OnDataUpdate(data)
    -- 安全检查：确保UI组件存在且数据有效
    if not self._ui or not self.component or not data then
        -- UI组件已销毁或数据无效，取消订阅
        if self._dataCallback then
            MainMissionData:Unsubscribe(self._dataCallback)
            self._dataCallback = nil
        end
        return
    end
    
    -- 确保数据格式正确
    if not data.missionDatas then
        print("MainMission:OnDataUpdate - 数据格式错误，缺少missionDatas字段")
        return
    end
    
    self._missionDatas = data.missionDatas or {}
    self:RefreshUI()
end

-- 刷新UI
function MainMission:RefreshUI()
    -- 避免在数据更新过程中频繁刷新
    if self._isRefreshing then
        return
    end
    self.showCount = 3   -- 默认显示任务数
    self._isRefreshing = true
    for i = #self._missionMovies,1 ,-1 do
        if self._missionMovies[i] then
            FGUI:RemoveFromParent(self._missionMovies[i], true)
            self._missionMovies[i] = nil
        end
    end
    if self._movie then
        FGUI:RemoveFromParent(self._movie, true)
        self._movie = nil
    end
    -- 过滤任务类型为4和7的任务
    -- for i=#self._missionDatas,1,-1 do
    --     local taskid = self._missionDatas[i].taskid
    --     if Task_cfg[taskid] then
    --         local task_type = Task_cfg[taskid]['task_type'] or 1
    --         if task_type == 4 or task_type == 7 then
    --             table.remove(self._missionDatas, i)
    --         end
    --     end
    -- end
    FGUI:GList_setNumItems(self._ui.List_mission, #self._missionDatas > self.showCount and self.showCount or #self._missionDatas)
    FGUI:GList_refreshVirtualList(self._ui.List_mission)  -- 进度变化时强制重绘列表项
    self:UpDateSize()
    self._isRefreshing = false
    MainMissionData.data.IsNewLogin = false
end

----------------------------------------------------------------------------



function MainMission:InitMissions()
    self.isNewPlay = SL:GetValue("U", 2) or 0
    local datas = SL:GetValue("MISSION_ALL_DATA")
    MainMissionData:SetMissionDatas(datas)
    MainMissionData:InitTaskProgress()
end

function MainMission:OnItemRendererMission(index, item)
    if index + 1 > self.showCount then
        FGUI:setVisible(item, false)
        return
    end
    FGUI:setVisible(item, true)
    local data = self._missionDatas[index + 1]
    if not data then return end

    if data.taskid == 10001 and self.isNewPlay == 1 and not MainMissionData.data.IsNewLogin then
        MainMissionData.data.IsNewLogin = true
        SL:ScheduleOnce(function()
            local guideT3 = requireFGUILayout("Guide/GuideTask").new({
                guideWidget = item,
                dir = 1,
                maskGraph = 1,
                fireWidgetClick = false,         -- 点击背景是否触发guideWidget的Click事件
                guideDesc = "前往任务",
                autoExecute = -1,
                hideMask = true,    
                clickCB = function()
                    self.isNewPlay = 2
                    SL:OnGuideEnd()
                end
            })
            FGUIFunction:OpenGuideUI(guideT3)
        end, 1)
    end
    
    FGUI:SetIntData(item, index+1)
    local playlevel = SL:GetValue("LEVEL")
    local needlevel = Task_cfg[data.taskid]['task_level'] or 0
    local imgControlle = FGUI:getController(item,"img")  --主线图标
    
    local task_type = Task_cfg[data.taskid]['task_type'] or 1
    local task_targettype = Task_cfg[data.taskid]['task_targettype'] or 0
    if Task_cfg[data.taskid]['task_type'] then
        FGUI:Controller_setSelectedIndex(imgControlle,task_type-1)
    end
    
    -- title 
    local richTitle = FGUI:GetChild(item, "RichText_title")
    FGUI:GRichTextField_setText(richTitle, ""..Language_cfg[Task_cfg[data.taskid]['task_name']]['Dec'])
    
    -- content
    local richContent = FGUI:GetChild(item, "RichText_content")
    if needlevel > playlevel then  
        -- local MonIndex,MonIdx= 1,0
        -- for i=1,#MonRecommend do
        --     if playlevel >= MonRecommend[i].MinLv and playlevel <= MonRecommend[i].MaxLv then
        --         MonIndex = i
        --         MonIdx = MonRecommend[i].monster
        --         break
        --     end
        -- end
        -- local monData = SL:GetValue("MONSTER_CONFIG", MonIdx) or {}
        -- local monName = monData.Name or ""
        -- if index == 0 and monName ~= "" then   
        --     FGUI:GRichTextField_setText(richContent, "<font color='#FF0000'>接取所需等级："..needlevel.."级</font>".."</br><u><font color='#00ff00'>推荐挑战怪物："..monName.."</font></u>")  
        -- else
            FGUI:GRichTextField_setText(richContent, "<font color='#FF0000'>接取所需等级："..needlevel.."级</font>")  
        -- end
    else
        FGUI:GRichTextField_setText(richContent, Language_cfg[Task_cfg[data.taskid]['task_targetdec']]['Dec'])  
    end
    
    local jindu = Task_cfg[data.taskid]['task_progress'] or 1
    local taskProgressList = MainMissionData:GetTaskProgressList()
    
    local curjindu = 0
    local taskflag = false
    if taskProgressList[""..data.taskid] then
        curjindu = taskProgressList[""..data.taskid]["count"] or 0
        taskflag = taskProgressList[""..data.taskid]["state"] == 2
    end

    local ywc = FGUI:GetChild(item, "ywc")
    -- 避免在设置可见性时触发事件
    local currentVisible = FGUI:getVisible(ywc)
    if currentVisible ~= taskflag then
        FGUI:setVisible(ywc, taskflag)
    end
    
    local richProgress = FGUI:GetChild(item, "RichText_progress")
    if Task_cfg[data.taskid]['task_progress']  then
        local progressVisible = FGUI:getVisible(richProgress)
        if progressVisible ~= true then
            FGUI:setVisible(richProgress, true)
        end
        FGUI:GRichTextField_setText(richProgress, (curjindu > jindu and jindu or curjindu).."/"..jindu )
        local progressFinalVisible = FGUI:getVisible(richProgress)
        if progressFinalVisible ~= (not taskflag) then
            FGUI:setVisible(richProgress, not taskflag)
        end
        
    else
        local progressVisible = FGUI:getVisible(richProgress)
        if progressVisible ~= false then
            FGUI:setVisible(richProgress, false)
        end
    end
    if needlevel > playlevel then
        FGUI:setVisible(richProgress, false)
    end

    local movie_task = FGUI:GetChild(item, "movie_task")
    local movie_task2 = FGUI:GetChild(item, "movie_task2")
    local w,h = FGUI:getSize(item)
    local isPC = SL:GetValue("IS_PC_OPER_MODE")
    local scalex,scaley = 1,1
    if isPC then
        scalex,scaley = 162/224,h/81
    else
        scalex,scaley = 1.1,h/72
    end
    -- Effect
    local selectTaskId = MainMissionData:GetTaskID()
    -- 已完成特效
    if taskflag then
        local movieobj = FGUI:GMovieClip_create(movie_task, 100000006)
        table.insert(self._missionMovies,movieobj)
        FGUI:GMovieClip_setPlaySettings(movieobj, 0, -1, 0)
        FGUI:setAnchorPoint(movieobj,0.5,0.5,true)
        FGUI:setScale(movieobj,scalex,scaley)
        
    elseif MainMissionData:GettaskChange() and (task_targettype == 1 or task_targettype == 2) and curjindu > 0 and data.taskid == MainMissionData:GettaskChangeID() then
        local movieobj = FGUI:GMovieClip_create(movie_task, 100000007)
        table.insert(self._missionMovies,movieobj)
        FGUI:GMovieClip_setTimeScale(movieobj, 0.8)
        FGUI:GMovieClip_setPlaySettings(movieobj, 0, -1, 1)
        FGUI:setAnchorPoint(movieobj,0.5,0.5,true)
        FGUI:setScale(movieobj,scalex,scaley)
    end
    if task_type == 2 then
        if self._movie then
            FGUI:RemoveFromParent(self._movie, true)
            self._movie = nil
        end
        local movieobj = FGUI:GMovieClip_create(movie_task2, 100000008)
        self._movie = movieobj
        FGUI:GMovieClip_setPlaySettings(movieobj, 0, -1, 0)
        FGUI:setAnchorPoint(movieobj,0.5,0.5,true)
        FGUI:setScale(movieobj,scalex,scaley)
    end
    

end

-- 是否附近找怪 types 1 推荐找怪 2 寻怪点
function MainMission:CheckNearMonster(taskid,types)
    -- local BATTLE_IS_AUTO_MOVE = SL:GetValue("BATTLE_IS_AUTO_MOVE")
    -- -- print("是否自动寻路",tostring(BATTLE_IS_AUTO_MOVE))
    -- if BATTLE_IS_AUTO_MOVE then
    --     return false
    -- end
    local curx,cury,curmapid = SL:GetValue("X"),SL:GetValue("Z"),SL:GetValue("MAP_ID")
    local postab = Task_cfg[taskid] and Task_cfg[taskid]['task_pos'] or {}
    local mapid,x,y,range = postab[1],postab[2],postab[3],10
    -- 检查是否在地图坐标10以内
    if tostring(curmapid) == tostring(mapid) then
        local distance = math.sqrt((curx - x)^2 + (cury - y)^2)
        if distance > 10 then
            return true
        end
    end
    

    local task_target_param = Task_cfg[taskid]['task_target_param'] or {}
    if types == 2 and not Task_cfg[taskid]['task_finpos'] and task_target_param and task_target_param[1] then
        local monid = task_target_param[1] or 0
        local monData = SL:GetValue("MONSTER_CONFIG", monid) or {}
        local selectTargetID = SL:GetValue("SELECT_TARGET_ID")
        if selectTargetID then
            local monname = SL:GetValue("ACTOR_NAME", selectTargetID)
            if monname == monData.Name then
                SL:SetValue("BATTLE_AFK_BEGIN") -- 开始自动挂机
                return false
            end
        end
        local monList =  SL:GetValue("FIND_IN_VIEW_MONSTER_LIST",true,true) or {}
        local monX,monY = 0,0
        local monobj,distance = 0,0
        for _,v in pairs(monList) do
            local monname = SL:GetValue("ACTOR_NAME", v)
            if monname == monData.Name then
                monobj = v
                monX,monY = SL:GetValue("ACTOR_MAP_X", v),SL:GetValue("ACTOR_MAP_Z", v)
                distance = math.sqrt((curx - monX)^2 + (cury - monY)^2)
                if distance <= 10 then
                    break
                end
            end
        end
        local mapID = SL:GetValue("MAP_ID")
        -- print("打怪打怪",mapID,monX,monY,monobj,types)
        if monX > 0 and monY > 0 and distance <= 10 then
            SL:SetValue("BATTLE_AFK_BEGIN") -- 开始自动挂机
            SL:SetValue("BATTLE_AUTO_MOVE_BEGIN",  mapID, monX, monY,{type = 0,index = monobj}) --寻路到指定地点
            return false
        end
    elseif types == 1 then
        local playlevel = SL:GetValue("LEVEL")
        local MonIndex,MonIdx= 1,0
        for i=1,#MonRecommend do
            if playlevel >= MonRecommend[i].MinLv and playlevel <= MonRecommend[i].MaxLv then
                MonIndex = i
                MonIdx = MonRecommend[i].monster
                break
            end
        end
        local monData = SL:GetValue("MONSTER_CONFIG", MonIdx) or {}
        local monName = monData.Name or ""
        local selectTargetID = SL:GetValue("SELECT_TARGET_ID")
        if selectTargetID then
            local monname = SL:GetValue("ACTOR_NAME", selectTargetID)
            if monname == monData.Name then
                SL:SetValue("BATTLE_AFK_BEGIN") -- 开始自动挂机
                return false
            end
        end
        local monList =  SL:GetValue("FIND_IN_VIEW_MONSTER_LIST") or {}
        local monX,monY = 0,0
        local monobj,distance = 0,0
        for _,v in pairs(monList) do
            local monname = SL:GetValue("ACTOR_NAME", v)
            if monname == monData.Name then
                monobj = v
                monX,monY = SL:GetValue("ACTOR_MAP_X", v),SL:GetValue("ACTOR_MAP_Z", v)
                distance = math.sqrt((curx - monX)^2 + (cury - monY)^2)
                if distance <= 10 then
                    break
                end
            end
        end
        local mapID = SL:GetValue("MAP_ID")
        -- print("打怪打怪",mapID,monX,monY,monobj,types)
        if monX > 0 and monY > 0 and distance <= 10 then
            SL:SetValue("BATTLE_AFK_BEGIN") -- 开始自动挂机
            SL:SetValue("BATTLE_AUTO_MOVE_BEGIN",  mapID, monX, monY,{type = 0,index = monobj}) --寻路到指定地点
            return false
        end
    end
    return true
end

function MainMission:OnListMissionItemClick(context)
    MainMissionData:SettaskChange()
    -- local index=FGUI:GetIntData(context.data)
    -- local data = self._missionDatas[index]
    -- local taskid = data.taskid or 0
    -- FGUI:Open("Task","TaskPanel",{taskid=taskid})
    local index=FGUI:GetIntData(context.data)
    local data = self._missionDatas[index]
    SL:RequestSubmitMission(data.taskid) --点击任务
    local lastTaskid = MainMissionData:GetTaskID()
    MainMissionData:SetTaskID(data.taskid)  --设置当前点击任务ID
    taskDeliverData:SetTaskID(data.taskid)

    local playlevel = SL:GetValue("LEVEL")
    local needlevel = Task_cfg[data.taskid]['task_level'] or 0
    if playlevel < needlevel then
        -- SL:ShowSystemTips("不满足接取任务条件！")
        -- if index == 1 then
        --     local isxunlu = self:CheckNearMonster(data.taskid,1)
        --     if isxunlu and not SL:GetValue("BATTLE_IS_AUTO_MOVE") then
        --         ssrMessage:sendmsgEx("Task", "MonRecommend",{data.taskid})
        --         MainMissionData.data.IsXunLuEndGuaJi = true
        --     end
        -- else
            SL:ShowSystemTips("不满足接取任务条件！")
            return
        -- end
    end

    MainMissionData.data.IsClickTask = true
    
    local taskProgressList = MainMissionData:GetTaskProgressList()
    local curjindu = taskProgressList[""..data.taskid] and taskProgressList[""..data.taskid]["count"] or 0
    local taskflag = taskProgressList[""..data.taskid] and taskProgressList[""..data.taskid]["state"] == 2

    

    local task_turntype = Task_cfg[data.taskid]['task_turntype'] or 1
    local task_turn_param = Task_cfg[data.taskid]['task_turn_param'] or 1
    if task_turn_param == 10 then
        FGUI:Open("Reward", "rewardMain",1,nil,{destroyTime = 1})
    elseif task_turntype == 1 or taskflag then   --寻路到指定地点
        -- 判断是否是寻怪点 附近如果有怪物则不想服务端发送寻路消息
        local isxunlu = true
        if not taskflag then
            isxunlu = self:CheckNearMonster(data.taskid,2)
        end
        -- print("寻路到指定地点",tostring(isxunlu),lastTaskid,data.taskid)
        if isxunlu and (not SL:GetValue("BATTLE_IS_AUTO_MOVE") or lastTaskid ~= data.taskid or taskflag) then
            print("服务端发送寻路")
            ssrMessage:sendmsgEx("Task", "xunlu",{data.taskid})
        end
    elseif task_turntype == 2 then   --打开指定界面
        if task_turn_param == 1 then  --打开武功功界面
            FGUI:Open("Skill", "SkillFramePanel", {page = 1})
        elseif task_turn_param == 2 then  --打开气功界面
            FGUI:Open("Skill", "SkillFramePanel", {page = 2})
        elseif task_turn_param == 3 then  --打开转职界面
            FGUI:Open("Transfer","TransferPanel")
        elseif task_turn_param == 4 then  --打开阵营界面
            FGUI:Open("A_CommonDialog","campPanl")
        elseif task_turn_param == 5 then  --打开强化界面
            FGUI:Open("A_EquipDuanZao", "EquipDuanZao",2,nil,{destroyTime = 1})
        elseif task_turn_param == 6 then  --打开好友界面
            FGUI:Open("Friend", "FriendPanel", FGUIDefine.FriendPage.Recent)
        elseif task_turn_param == 7 then  --打开门派界面
            FGUI:Open("Guild", "GuildJoinList")
        elseif task_turn_param == 8 then  --打开灵兽界面
            FGUI:Open("Mount", "mountMain")
        elseif task_turn_param == 9 then  --打开组队界面
            FGUI:Open("Team", "TeamPanel", 1)
        elseif task_turn_param == 11 then  --打开师徒界面
            FGUI:Open("MentorShip", "MentorShipPanel")
        end
    elseif task_turntype == 3 and not taskflag and playlevel >= needlevel then   --引导
        -- 引导逻辑
        local GuideID = Task_cfg[data.taskid]['task_guideID'] or 0
        local GuideType = Task_cfg[data.taskid]['task_guide_type'] or 0
        -- 0直接引导类型  1寻路结束引导
        if GuideID > 0 and GuideType == 0 then
            GuideMain:OpenGuide(GuideID)
        elseif GuideID > 0 and GuideType == 1 then
            MainMissionData:SetGuideID(GuideID)
            ssrMessage:sendmsgEx("Task", "xunlu",{data.taskid})
        end
    end
end

function MainMission:onMissionItemAdd(data)
    MainMissionData:AddMissionItem(data)
end

function MainMission:onMissionItemChange(data)
    MainMissionData:ChangeMissionItem(data)
end

function MainMission:onMissionItemRemove(data)
    MainMissionData:RemoveMissionItem(data)
end

function MainMission:onMissionItemTop(id)
    MainMissionData:TopMissionItem(id)
end

function MainMission:UpDateSize()
    local wide,height = FGUI:getSize(self._ui.List_mission)
    local isPC = SL:GetValue("IS_PC_OPER_MODE")
    local NewH = 0
    -- 只按界面上实际显示的格子算高度，不能按全部任务条数（超过 showCount 会越界）
    local showNum = self.showCount or 3
    local dataNum = #(self._missionDatas or {})
    local loopNum = dataNum < showNum and dataNum or showNum
    local childNum = FGUI:GetChildCount(self._ui.List_mission) or 0
    if childNum < loopNum then
        loopNum = childNum
    end
    for i = 1, loopNum do
        local cell = FGUI:GetChildAt(self._ui.List_mission, i - 1)
        if cell then
            local w, h = FGUI:getSize(cell)
            NewH = NewH + h + 3
        end
    end
    if isPC then 
        if NewH > 130 then
            NewH = 130
        end
    else 
        if NewH > 195 then
            NewH = 195
        end
    end
    FGUI:setSize(self._ui.List_mission, wide, NewH)
end

function MainMission:onMissionShow(data)
    if GuideMain and GuideMain.GuideAssist and GuideMain.GuideAssist.ShowMission then
        GuideMain.GuideAssist:ShowMission()
    end
end

function MainMission:UpdateMissionCellData(cell, data)
    -- title
    local richTitle = FGUI:GetChild(cell, "RichText_title")
    FGUI:GRichTextField_setText(richTitle, data.head.content)
    FGUI:GRichTextField_setColor(richTitle, SL:GetValue("COLOR_BY_ID", data.head.color))

    -- content
    local richContent = FGUI:GetChild(cell, "RichText_content")
    FGUI:GRichTextField_setText(richContent, data.body.content)
    FGUI:GRichTextField_setColor(richContent, SL:GetValue("COLOR_BY_ID", data.body.color))
    

    self:UpdateMissionCellOrder(cell, data)
end
--自动寻路开始
function MainMission:onXunlunBegin(data) --table — {mapID = 目标地图ID, x = 目标坐标X, y = 目标坐标Y}

end
--自动寻路结束
function MainMission:onXunlunEnd()
    -- print("自动寻路结束")
    -- local taskID = MainMissionData:GetTaskID()
    local taskID = MainMissionData:GetXunLuTaskID()
    if taskID and Task_cfg[taskID] then
        local curtaskid = taskID
        local curx,cury,curmapid = SL:GetValue("X"),SL:GetValue("Z"),SL:GetValue("MAP_ID")
        local postab = Task_cfg[curtaskid]['task_finpos']
        if postab then
            local mapid,x,y,range = postab[1],postab[2],postab[3],postab[4]
            local taskProgressList = MainMissionData:GetTaskProgressList()
            taskDeliverData:SetTaskID(taskID)
            if tostring(mapid) == tostring(curmapid) and taskProgressList[""..curtaskid] then
                local taskflag = taskProgressList[""..curtaskid]["state"] == 2
                if taskflag or not Task_cfg[curtaskid]['task_targettype'] then
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 then 
                        SL:ScheduleOnce(function()
                            FGUI:Open("A_TaskDeliver", "taskDeliver",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                        end, 0.1)
                    end
                elseif Task_cfg[curtaskid]['task_targettype'] == 4 and tonumber(Task_cfg[curtaskid]['task_target_param']) == 2 then
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 then
                        FGUI:Open("Transfer", "SelectCamp",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                    end
                elseif Task_cfg[curtaskid]['task_targettype'] == 7 then
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 then
                        FGUI:Open("NpcDialog", "loopTask",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                    end
                elseif Task_cfg[curtaskid]['task_targettype'] == 8 then -- 收集类任务，点击npc判断是否完成
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 then
                        ssrMessage:sendmsgEx("Task", "onSubmitItem",{taskID})
                        -- FGUI:Open("A_TaskDeliver", "taskDeliver",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                    end
                end 
                local isRange = false
                local mapid,x,y,range = postab[1],postab[2],postab[3],postab[4]
                local dx = x > curx and x - curx or curx - x
                local dy = y > cury and y - cury or cury - y
                if dx <= 3 and dy <= 3 and tostring(mapid) == tostring(curmapid) then 
                    isRange = true
                end
                if not isRange and Task_cfg[curtaskid]['task_pos'] then
                    local postab2 = Task_cfg[curtaskid]['task_pos'] or {}
                    local mapid,x,y,range = postab2[1],postab2[2],postab2[3],postab2[4]
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 and tostring(mapid) == tostring(curmapid) then
                        isRange = true
                    end
                end
                if Task_cfg[curtaskid] then
                    local GuideID = MainMissionData:GetGuideID() or 0
                    local task_fintype = Task_cfg[curtaskid]['task_fintype'] or 0
                    if GuideID > 0 and Task_cfg[curtaskid]['task_guideID'] and not taskflag and isRange then
                        local delaytime = task_fintype == 1 and 0.3 or 0.7
                        local npcid = Task_cfg[curtaskid]['task_finnpc'] or 0
                        local nearnpcid = 0
                        if npcid > 0 then
                            SL:ScheduleOnce(function()
                                righttoppanlData:OnPlayerPosChange()
                                nearnpcid = righttoppanlData:GetState()._nearestNpcId or 0
                                SL:RequestTalkToNPC(nearnpcid)
                            end, 0.1)
                        end
                        SL:ScheduleOnce(function()
                            GuideMain:OpenGuide(GuideID)
                            MainMissionData:SetGuideID(0)
                        end, delaytime)
                    end
                end
            end
        end
        local postab2 = Task_cfg[curtaskid]['task_pos'] or {}
        local isAutoTask = postab2[5] and postab2[5] == 1
        if MainMissionData.data.IsClickTask and isAutoTask then
            MainMissionData.data.IsClickTask = false
            ssrMessage:sendmsgEx("Task", "guaji",{taskID})
        elseif MainMissionData.data.IsXunLuEndGuaJi then
            MainMissionData.data.IsXunLuEndGuaJi = false
            ssrMessage:sendmsgEx("Task", "guaji",{taskID})
        end
    end
end
--左右晃动动作
function MainMission:HDRun(obj,x,y,time)
    FGUI:runAction(obj, 
            FGUI:ActionRepeatForever(
                FGUI:ActionSequence(
                    FGUI:ActionMoveBy(time, x,y),
                    FGUI:ActionMoveBy(time, -x,-y)
        )))
end
function MainMission:onTransferComplete()  -- 完成转职
    -- local curCfg = MainMissionData.data.transfer_cur
    -- local nextCfg = MainMissionData.data.transfer_next
    -- FGUI:Open("Transfer", "TransferSucceed", { curCfg = curCfg, nextCfg = nextCfg })
    FGUI:Open("Transfer", "TransferSucFX")
    -- 发送转职完成消息
    SL:SendNetMsg(9998,12, nil, nil, nil)
    MainMissionData:SetTransferData()
    ssrMessage:sendmsgEx("Task", "onTransfer")
end
function MainMission:onAddSkill()  -- 新增技能
    ssrMessage:sendmsgEx("Task", "onStudySkill")
end
function MainMission:OnPlayerPosChange()
    local curmapid =SL:GetValue("MAP_ID")
    local taskID = MainMissionData:GetXunLuTaskID()
    if taskID and FGUI:CheckOpen("A_TaskDeliver", "taskDeliver") then
        local curx,cury = SL:GetValue("X"),SL:GetValue("Z")
        local postab = Task_cfg[taskID]['task_finpos']
        local closeflag = true
        local task_fintype = Task_cfg[taskID]['task_fintype'] or 1
        if postab and task_fintype ~= 1 then
            local mapid,x,y,range = postab[1],postab[2],postab[3],postab[4]
            if tostring(mapid) == tostring(curmapid) then  --是否在指定地图内
                if taskflag or not Task_cfg[taskID]['task_targettype'] then         --判断任务是否完成
                    local dx = x > curx and x - curx or curx - x
                    local dy = y > cury and y - cury or cury - y
                    if dx <= 3 and dy <= 3 then
                        closeflag = false
                    end
                end   
            end
        end
        if closeflag and task_fintype ~= 1 then
            FGUI:Close("A_TaskDeliver", "taskDeliver")
        end
    end
    if string.find(curmapid,"2091") then
        FGUI:setVisible(self.component,false)
    else
        FGUI:setVisible(self.component,true)
    end
end


function MainMission:OnPlayerPropertys()
    self:InitMissions()
end
-- 等级变化
function MainMission:OnRefreshPropertyShow()
    -- 排序
    MainMissionData:SortMissionData()
    self:RefreshUI()
end

-- 获取引导对应的item
function MainMission:GetGuideItem(id)
    local index
    for k, v in pairs(self._missionDatas) do
        if tostring(v.type) == tostring(id) then
            index = k
            break
        end
    end
    if not index then return nil end
    index = index - 1
    FGUI:GList_scrollToView(self._ui.List_mission, index, false, false)
    local cellIdx = FGUI:GList_itemIndexToChildIndex(self._ui.List_mission, index)
    local child = FGUI:GetChildAt(self._ui.List_mission, cellIdx)
    return child
end

-- 弹窗打开
function MainMission:OnOpenWindow()
    if self.isNewPlay == 1 then
        self.isNewPlay = 2
        FGUI:Close("Guide", "GuideLayer")
    end
end

-----------------------------------注册事件--------------------------------------
function MainMission:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_TOP, "MainMission", handler(self, self.onMissionItemTop))
    SL:RegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_ADD, "MainMission", handler(self, self.onMissionItemAdd))
    SL:RegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_CHANGE, "MainMission", handler(self, self.onMissionItemChange))
    SL:RegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_REMOVE, "MainMission", handler(self, self.onMissionItemRemove))
    SL:RegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_SHOW, "MainMission", handler(self, self.onMissionShow))
    SL:RegisterLUAEvent(LUA_EVENT_AUTO_MOVE_BEGIN, "MainMission", handler(self, self.onXunlunBegin))
    SL:RegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "MainMission", handler(self, self.onXunlunEnd))
    SL:RegisterLUAEvent(LUA_EVENT_TRANSFER_SUCCEED, "MainMission", handler(self, self.onTransferComplete))
    SL:RegisterLUAEvent(LUA_EVENT_SKILL_ADD, "MainMission", handler(self, self.onAddSkill))
    SL:RegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainMission", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_BEGIN, "MainMission", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_LEAVE_WORLD, "MainMission", handler(self, self.OnPlayerPosChange))
    SL:RegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "MainMission", handler(self, self.OnPlayerPropertys))
    SL:RegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "MainMission", handler(self, self.OnRefreshPropertyShow))     -- 等级变化
    -- SL:ScheduleOnce(function()
    --     SL:RegisterLUAEvent(LUA_EVENT_WINDOW_OPEN, "MainMission", handler(self, self.OnOpenWindow))     -- 弹窗打开
    -- end,3)
    SL:RegisterLUAEvent(LUA_EVENT_WINDOW_OPEN, "MainMission", handler(self, self.OnOpenWindow))     -- 弹窗打开
end

function MainMission:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_TOP, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_ADD, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_CHANGE, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_REMOVE, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_ASSIST_MISSION_SHOW, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_AUTO_MOVE_BEGIN, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_AUTO_MOVE_END, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_TRANSFER_SUCCEED, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_SKILL_ADD, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_CHANGE_SCENE, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_PLAYER_ACTION_BEGIN, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_LEAVE_WORLD, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_ROLE_PROPERTY_INITED, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_LEVEL_CHANGE, "MainMission")
    SL:UnRegisterLUAEvent(LUA_EVENT_WINDOW_OPEN, "MainMission")
end


return MainMission
--[[
    UI模块初始化与网络消息注册
    1. 加载各功能UI模块
    2. 注册对应网络消息处理器
    3. 保持结构清晰，便于维护和扩展
--]]
local IsPC = SL:GetValue("IS_PC_OPER_MODE")

-- 引擎界面相关
MainAssistData        = SL:RequireFile("FGUILayout/Main/MainAssistData")
MainRightData         = SL:RequireFile("FGUILayout/Main/MainRightData")
SkillData             = SL:RequireFile("FGUILayout/Skill/SkillData")             -- 武功界面数据
PCSkillData           = SL:RequireFile("FGUILayout/Skill_pc/PCSkillData")             -- 武功界面数据
GuildMainPanelData    = SL:RequireFile("FGUILayout/Guild/GuildMainPanelData")    -- 公会
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.GuildMainPanel, GuildMainPanelData)
PCGuildMainPanelData = SL:RequireFile("FGUILayout/Guild_pc/PCGuildMainPanelData")    -- 公会
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.PCGuildMainPanel, PCGuildMainPanelData)
MainPlayerData = SL:RequireFile("FGUILayout/Main/MainPlayerData")             -- 主玩家界面
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.MainPlayer, MainPlayerData)

-- PC引擎界面相关
PCMainPlayerData = SL:RequireFile("FGUILayout/Main_pc/PCMainPlayerData")             -- 主玩家界面
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.PCMainPlayer, PCMainPlayerData)

-- 任务相关 引擎界面
MainMissionData                = SL:RequireFile("FGUILayout/Main/MainMissionData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.MainMission, MainMissionData)
-- 任务相关
taskDeliverData                = SL:RequireFile("FGUILayout/A_TaskDeliver/taskDeliverData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.taskDeliver, taskDeliverData)

TaskPanelData                = SL:RequireFile("FGUILayout/Task/TaskPanelData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.TaskPanelData, TaskPanelData)

-- gmbox
-- GMBox                = SL:RequireFile("FGUILayout/A_gm/GMBox")
-- ssrMessage:RegisterNetMsg(ssrNetMsgCfg.gmbox, GMBox)

-- 阵营图标显示
campPanl              = SL:RequireFile("FGUILayout/A_CommonDialog/campPanl")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.campPanl, campPanl)

-- 右上角
righttoppanlData = SL:RequireFile("FGUILayout/A_Right/righttoppanlData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.righttoppanl, righttoppanlData)

-- 角色死亡
TipRoleDiePanlData        = SL:RequireFile("FGUILayout/A_TipRoleDie/TipRoleDiePanlData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.TipRoleDiePanl, TipRoleDiePanlData)
-- 经验统计
ExpHarmStatsData      = SL:RequireFile("FGUILayout/A_ExpHarm/ExpHarmStatsData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.ExpHarmStats, ExpHarmStatsData)


-- 土灵符
tulingfuPanlData = SL:RequireFile("FGUILayout/A_TuLingFu/tulingfuPanlData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.tulingfuPanl, tulingfuPanlData)
-- 装备强化系统
EquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZao/EquipDuanZaoData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.EquipDuanZao, EquipDuanZaoData)
PcEquipDuanZaoData = SL:RequireFile("FGUILayout/A_EquipDuanZaoPC/PcEquipDuanZaoData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.PcEquipDuanZao, PcEquipDuanZaoData)

-- 注册主界面相关网络消息


XSCommonDialogUI    = SL:RequireFile("FGUILayout/A_CommonDialog/XSCommonDialog")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.XSCommonDialog, XSCommonDialogUI)


-- 宠物系统-氪金版
PetSystemData = SL:RequireFile("FGUILayout/BPetSystem/PetSystemData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.PetSystemPay, PetSystemData)
PetSystemDataPC = SL:RequireFile("FGUILayout/BPetSystemPC/PetSystemDataPC")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.PetSystemPayPC, PetSystemDataPC)

npcDialogUI         = SL:RequireFile("FGUILayout/NpcDialog/npcDialog")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.npcDialog, npcDialogUI)

BagRecycleViewModelUI = SL:RequireFile("FGUILayout/Bag/BagRecycleViewModel")   -- 引擎背包界面操作
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.BagRecycleViewModel, BagRecycleViewModelUI)

-- 恭喜获得界面
GxhdUI = SL:RequireFile("FGUILayout/Gxhd/gxhd")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.gxhd, GxhdUI)

--门派战势力战复活面板
TipWarDiePanlUI = SL:RequireFile("FGUILayout/FactionWar/TipWarDiePanl")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.TipWarDiePanl, TipWarDiePanlUI)

UserItemToOpenView = SL:RequireFile("FGUILayout/UserItemToOpen/UserItemToOpenView")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.UserItemToOpenView, UserItemToOpenView)


-- 婚姻相关UI
xialvMainData             = SL:RequireFile("FGUILayout/Marriage/xialvMainData")
page_marriageData      = SL:RequireFile("FGUILayout/Marriage/page_marriageData")
-- 婚姻相关网络消息注册
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.xialvMain, xialvMainData)
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.page_marriage, page_marriageData)

SL:RequireFile("FGUILayout/Transfer/TransferSucFX")
SL:RequireFile("FGUILayout/Transfer/SelectCamp")
-- 特效面板 
SL:RequireFile("FGUILayout/A_Right/effectpanl")


-- 首充
ShouChongPanlData = SL:RequireFile("FGUILayout/A_ShouChong/ShouChongPanlData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.ShouChongPanl, ShouChongPanlData)

-- 首饰融合（制造系统）
MakeSystemUI = SL:RequireFile("FGUILayout/Apanl/MakeSystem")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.MakeSystem, MakeSystemUI)

-- 挑战首领（个人Boss副本）
BossFuBenData = SL:RequireFile("FGUILayout/Apanl/BossFuBenData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.BossFuBenPanl, BossFuBenData)
BossFuBenLeftData = SL:RequireFile("FGUILayout/Apanl/BossFuBenLeftData")
ssrMessage:RegisterNetMsg(ssrNetMsgCfg.BossFuBenLeftPanl, BossFuBenLeftData)

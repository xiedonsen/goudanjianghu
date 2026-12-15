ssrNetMsgCfg, ssrNetMsgCfgEx  = {}, {}

ssrNetMsgCfg.sync             = 100 --同步数据


--ssrNetMsgCfg.gmbox                          = "GMBox"                   -- gm   
ssrNetMsgCfg.righttoppanl                   = "righttoppanl"            -- 右上     
ssrNetMsgCfg.EquipDuanZao                   = "EquipDuanZao"            -- 装备锻造  强化  加工  合成  组合
ssrNetMsgCfg.PcEquipDuanZao                 = "PcEquipDuanZao"            -- 装备锻造  强化  加工  合成  组合
 
ssrNetMsgCfg.TipRoleDiePanl                 = "TipRoleDiePanl"          -- 人物死亡复活面板
ssrNetMsgCfg.tulingfuPanl                   = "tulingfuPanl"            -- 土灵符面板 

ssrNetMsgCfg.taskDeliver                    = "taskDeliver"             -- 任务交付面板 
ssrNetMsgCfg.campPanl                       = "campPanl"                -- 阵营界面  

ssrNetMsgCfg.XSCommonDialog                 = "XSCommonDialog"          -- 通用弹窗

ssrNetMsgCfg.ExpHarmStats                   = "ExpHarmStats"            -- 经验伤害统计
ssrNetMsgCfg.EquipTransferSys               = "EquipTransferSys"        -- 装备转移系统
ssrNetMsgCfg.PetSystemPay                   = "PetSystemPay"            -- 宠物系统-重氪版
ssrNetMsgCfg.PetSystemPayPC                   = "PetSystemPayPC"            -- 宠物系统-重氪版pc

ssrNetMsgCfg.TaskPanelData                    = "TaskPanelData"             -- 任务面板

ssrNetMsgCfg.xialvMain                      = "xialvMain"               -- 侠侣
ssrNetMsgCfg.page_marriage                  = "page_marriage"           -- 侠侣契约界面


--引擎界面
ssrNetMsgCfg.MainMission                    =  "MainMission"            -- 任务面板
ssrNetMsgCfg.GuildMainPanel                 =  "GuildMainPanel"            -- 行会主界面
ssrNetMsgCfg.PCGuildMainPanel               =  "PCGuildMainPanel"            -- pc行会主界面
ssrNetMsgCfg.MainPlayer                     =  "MainPlayer"             --人物主界面
ssrNetMsgCfg.PCMainPlayer                   =  "PCMainPlayer"      --人物主界面
ssrNetMsgCfg.PCMainAssist                   =  "PCMainAssist"      --人物辅助界面

ssrNetMsgCfg.npcDialog                      =  "npcDialog"              --npc对话框  

ssrNetMsgCfg.BagRecycleViewModel            =  "BagRecycleViewModel"        --自动回收  
ssrNetMsgCfg.gxhd                           =  "gxhd"               --恭喜获得  

ssrNetMsgCfg.TipWarDiePanl                  =  "TipWarDiePanl"     --门派战势力战复活


ssrNetMsgCfg.moveDialogPanel                =  "moveDialogPanel" 
ssrNetMsgCfg.DisassemblePanel               =  "DisassemblePanel" 
ssrNetMsgCfg.KaiTianPanel                   =  "KaiTianPanel"
ssrNetMsgCfg.FuYuJieChuPanel                =  "FuYuJieChuPanel"
ssrNetMsgCfg.EquipInheritPanel              =  "EquipInheritPanel"
ssrNetMsgCfg.EquipInherit                   =  "EquipInherit"
ssrNetMsgCfg.JewelryCraftPanel              =  "JewelryCraftPanel"
ssrNetMsgCfg.JewelryCraft                   =  "JewelryCraft"
ssrNetMsgCfg.MakeSystem                     =  "MakeSystem"
ssrNetMsgCfg.BossFuBenPanl                  =  "BossFuBenPanl"           -- 挑战首领界面
ssrNetMsgCfg.BossFuBenLeftPanl              =  "BossFuBenLeftPanl"       -- 挑战首领副本左侧倒计时
ssrNetMsgCfg.equipChangePanel               =  "equipChangePanel"

ssrNetMsgCfg.UserItemToOpenView             =  "UserItemToOpenView" 

ssrNetMsgCfg.ShouChongPanl                  =  "ShouChongPanl"     --首充面板

--自定义消息ID
ssrNetMsgCfg.USER_MESSAGE_ID  = 1000000

local t                       = {}
for msgName, msgID in pairs(ssrNetMsgCfg) do
    t[msgName] = msgID
    t[msgID] = msgName

    ssrNetMsgCfgEx[msgName] = msgID
    if type(msgID) ~= "string" then
        if string.find(msgName, "_") then
            ssrNetMsgCfgEx[msgID] = { msgName:match "([^.]*)_(.*)" }
        else
            ssrNetMsgCfgEx[msgID] = { msgName }
        end
    end
end
ssrNetMsgCfg = t

return ssrNetMsgCfg

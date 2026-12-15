ssrNetMsgCfg, ssrNetMsgCfgEx  = {}, {}

ssrNetMsgCfg.sync             = 100 --同步数据

ssrNetMsgCfg.gmbox                         = "gmbox"                                                -- gm
ssrNetMsgCfg.EquipDuanZao                  = "EquipDuanZao"                                         -- 装备锻造  强化  加工  合成  赋予
ssrNetMsgCfg.TipsRealiveBox                = "TipsRealiveBox"                                       -- 人物死亡复活面板
ssrNetMsgCfg.nuqi                          = "nuqi"                                                 -- 怒气功能
ssrNetMsgCfg.Task                          = "Task"                                                 -- 主线任务功能
ssrNetMsgCfg.moveItem                      = "moveItem"                                             -- 传送道具
ssrNetMsgCfg.xianshiitem                   = "xianshiitem"                                          -- 经验道具
ssrNetMsgCfg.Marry                         = "Marry"                                                -- 婚姻系统
ssrNetMsgCfg.wuxun                         = "wuxun"                                                -- 武勋系统
ssrNetMsgCfg.quickItem                     = "quickItem"                                            -- 快捷道具
ssrNetMsgCfg.KuaFuFactionWar               = "KuaFuFactionWar"                                      -- 跨服势力战
ssrNetMsgCfg.qigong                        = "qigong"                                               -- 气功
ssrNetMsgCfg.EquipTransferSys              = "EquipTransferSys"                                     -- 装备转移系统
ssrNetMsgCfg.EquipInherit                  = "EquipInherit"                                         -- 装备继承
ssrNetMsgCfg.JewelryCraft                  = "JewelryCraft"                                         -- 首饰合成/升级
ssrNetMsgCfg.MakeSystem                    = "MakeSystem"                                           -- 首饰融合（制造系统）
ssrNetMsgCfg.bossFuBen                     = "bossFuBen"                                           -- 挑战首领（个人Boss副本）
ssrNetMsgCfg.PetSystemPay                  = "PetSystemPay"                                         -- 宠物系统-重氪版
ssrNetMsgCfg.PetEquipSys                   = "PetEquipSys"                                          -- 宠物装备系统-重氪版
ssrNetMsgCfg.IETSystem                     = "IETSystem"                                            -- 传功系统

ssrNetMsgCfg.ShouChong                     = "ShouChong"                                            -- 首冲


ssrNetMsgCfg.mountMain                     = "mountMain"                                            -- 坐骑

ssrNetMsgCfg.npcDialog                     = "npcDialog"                                            -- NPC对话框
ssrNetMsgCfg.bag                           = "bag"                                                  -- 背包
ssrNetMsgCfg.MentorShip                    = "MentorShip"                                           -- 师徒

ssrNetMsgCfg.Guild                         = "Guild"                                                 -- 门派
ssrNetMsgCfg.factionWar                    = "factionWar"                                            -- 门派战
ssrNetMsgCfg.slz_factionWar                    = "slz_factionWar"                                            -- 门派战
ssrNetMsgCfg.UseItemFunc                 = "UseItemFunc"                                         -- 使用道具Item

ssrNetMsgCfg.zbshowEvent                 = "zbshowEvent"                                         -- 直播面板
ssrNetMsgCfg.BetaReward                  = "BetaReward"                                          -- 内测奖励

--自定义消息ID
ssrNetMsgCfg.USER_MESSAGE_ID  = 1000000

local t = {}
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

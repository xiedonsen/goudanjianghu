-- 师徒系统相关UI及消息注册
MentorShipPanel = SL:RequireFile("FGUILayout/MentorShip/MentorShipPanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.MentorShipPanel, MentorShipPanel)

FindApprenticePanel = SL:RequireFile("FGUILayout/MentorShip/FindApprenticePanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.FindApprenticePanel, FindApprenticePanel)

FindMentorPanel = SL:RequireFile("FGUILayout/MentorShip/FindMentorPanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.FindMentorPanel, FindMentorPanel)

ShipApplyLists = SL:RequireFile("FGUILayout/MentorShip/ShipApplyLists")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.ShipApplyLists, ShipApplyLists)

MyShipApplyLists = SL:RequireFile("FGUILayout/MentorShip/MyShipApplyLists")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.MyShipApplyLists, MyShipApplyLists)

BreakRlationship = SL:RequireFile("FGUILayout/MentorShip/BreakRlationship")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.BreakRlationship, BreakRlationship)

--pc端师徒
PCMentorShipPanel = SL:RequireFile("FGUILayout/MentorShip_pc/PCMentorShipPanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCMentorShipPanel, PCMentorShipPanel)

PCFindApprenticePanel = SL:RequireFile("FGUILayout/MentorShip_pc/PCFindApprenticePanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCFindApprenticePanel, PCFindApprenticePanel)

PCFindMentorPanel = SL:RequireFile("FGUILayout/MentorShip_pc/PCFindMentorPanel")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCFindMentorPanel, PCFindMentorPanel)

PCShipApplyLists = SL:RequireFile("FGUILayout/MentorShip_pc/PCShipApplyLists")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCShipApplyLists, PCShipApplyLists)

PCMyShipApplyLists = SL:RequireFile("FGUILayout/MentorShip_pc/PCMyShipApplyLists")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCMyShipApplyLists, PCMyShipApplyLists)

PCBreakRlationship = SL:RequireFile("FGUILayout/MentorShip_pc/PCBreakRlationship")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCBreakRlationship, PCBreakRlationship)

MainBottom   = SL:RequireFile("FGUILayout/Main/MainBottom")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.MainBottom, MainBottom)

PCMainBottom  = SL:RequireFile("FGUILayout/Main_pc/PCMainBottom")
ssrMessage:RegisterNetMsg(ssrNewNetMsgCfg.PCMainBottom, PCMainBottom)
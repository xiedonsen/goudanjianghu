local config = { 
	["FreeStorage"] = { 
		k="FreeStorage",
		value=240,
	},
	["MaxStorage"] = { 
		k="MaxStorage",
		value=240,
	},
	["StoragePageCnt"] = { 
		k="StoragePageCnt",
		value=48,
	},
	["IsShareStorage"] = { 
		k="IsShareStorage",
		value=0,
	},
	["FreeShareStorage"] = { 
		k="FreeShareStorage",
	},
	["MaxShareStorage"] = { 
		k="MaxShareStorage",
	},
	["boCustCalcGain"] = { 
		k="boCustCalcGain",
		value=1,
	},
	["KillMonExpMultiple"] = { 
		k="KillMonExpMultiple",
		value=1,
	},
	["HighLevelKillMonFixExp"] = { 
		k="HighLevelKillMonFixExp",
		value=0,
	},
	["HighLevelKillMonFixExpAllMap"] = { 
		k="HighLevelKillMonFixExpAllMap",
	},
	["GetGroupExpRange"] = { 
		k="GetGroupExpRange",
		value=50,
	},
	["LevelUpBatch"] = { 
		k="LevelUpBatch",
		value=5,
	},
	["MaxLevel"] = { 
		k="MaxLevel",
		value=100,
	},
	["KillAnimalExp"] = { 
		k="KillAnimalExp",
		value=1,
	},
	["ChangeExp"] = { 
		k="ChangeExp",
		value=0,
	},
	["ObtainDecay"] = { 
		k="ObtainDecay",
		value="1#1000|2#1000|3#000|4#500|5#300|6#0",
	},
	["ObtainDecayLL"] = { 
		k="ObtainDecayLL",
		value="1#1000|2#1000|3#800|4#500|5#300|6#0",
	},
	["ObtainDecayYL"] = { 
		k="ObtainDecayYL",
		value="1#10000|2#10000|3#10000|4#10000|5#10000|6#10000|7#10000|8#10000|9#10000|10#10000",
	},
	["GroupMembersMax"] = { 
		k="GroupMembersMax",
		value=8,
	},
	["GuildMembersMax"] = { 
		k="GuildMembersMax",
		value=50,
	},
	["StartPermission"] = { 
		k="StartPermission",
		value=10,
	},
	["PersonalTransactions"] = { 
		k="PersonalTransactions",
		value=20,
	},
	["DealGoldTypeId"] = { 
		k="DealGoldTypeId",
		value=1,
	},
	["PerTradingLimit"] = { 
		k="PerTradingLimit",
		value=100000000,
	},
	["NumberPropsMax"] = { 
		k="NumberPropsMax",
		value=9999,
	},
	["TypesPropsMax"] = { 
		k="TypesPropsMax",
		value=99,
	},
	["AuctionCountMax"] = { 
		k="AuctionCountMax",
		value=8,
	},
	["AuctionRecords"] = { 
		k="AuctionRecords",
		value=20,
	},
	["AuctionTimeRange"] = { 
		k="AuctionTimeRange",
		value=30,
	},
	["BBRecallRange"] = { 
		k="BBRecallRange",
		value=15,
	},
	["PetMaxCount"] = { 
		k="PetMaxCount",
		value=15,
	},
	["ServerHomeMapInfo0"] = { 
		k="ServerHomeMapInfo0",
		value="101002#365#522",
	},
	["WalkIntervalTime"] = { 
		k="WalkIntervalTime",
		value=150,
	},
	["EatItemSpeed"] = { 
		k="EatItemSpeed",
		value=200,
	},
	["ClickNpcSpeed"] = { 
		k="ClickNpcSpeed",
		value=100,
	},
	["SellItemsSpeed"] = { 
		k="SellItemsSpeed",
		value=300,
	},
	["OutBlockTime"] = { 
		k="OutBlockTime",
		value=2000,
	},
	["JoinGuildCoolTime"] = { 
		k="JoinGuildCoolTime",
		value=0,
	},
	["BelongTime"] = { 
		k="BelongTime",
		value=10,
	},
	["PathfindingCoordinates"] = { 
		k="PathfindingCoordinates",
		value=1,
	},
	["MiniMapFindRange"] = { 
		k="MiniMapFindRange",
		value=25,
	},
	["WordMsgFColor"] = { 
		k="WordMsgFColor",
		value=255,
	},
	["GuildMsgFColor"] = { 
		k="GuildMsgFColor",
		value=253,
	},
	["GroupMsgFColor"] = { 
		k="GroupMsgFColor",
		value=243,
	},
	["CryMsgFColor"] = { 
		k="CryMsgFColor",
		value=250,
	},
	["HearMsgFColor"] = { 
		k="HearMsgFColor",
		value=255,
	},
	["WhisperMsgFColor"] = { 
		k="WhisperMsgFColor",
		value=255,
	},
	["GreenMsgFColor"] = { 
		k="GreenMsgFColor",
		value=251,
	},
	["QvFuMsgFColor"] = { 
		k="QvFuMsgFColor",
		value=255,
	},
	["QvanFuMsgFColor"] = { 
		k="QvanFuMsgFColor",
		value=255,
	},
	["DealMsgFColor"] = { 
		k="DealMsgFColor",
		value=255,
	},
	["SayMsgMaxLen"] = { 
		k="SayMsgMaxLen",
		value=80,
	},
	["CanShoutMsgLevel"] = { 
		k="CanShoutMsgLevel",
		value=10,
	},
	["HanhuaInterval"] = { 
		k="HanhuaInterval",
		value=2,
	},
	["TeamShoutCD"] = { 
		k="TeamShoutCD",
		value=1,
	},
	["KillByMonstDropUseItem"] = { 
		k="KillByMonstDropUseItem",
		value=0,
	},
	["KillByHumanDropUseItem"] = { 
		k="KillByHumanDropUseItem",
		value=0,
	},
	["DropPlayLevel"] = { 
		k="DropPlayLevel",
		value=100,
	},
	["HumMaxDropCount"] = { 
		k="HumMaxDropCount",
		value=2,
	},
	["DropEquipTriggerTakeOff"] = { 
		k="DropEquipTriggerTakeOff",
		value=0,
	},
	["MakeGhostTime"] = { 
		k="MakeGhostTime",
		value=120,
	},
	["MonOneDropGoldCount"] = { 
		k="MonOneDropGoldCount",
		value=2000,
	},
	["DropGoldToPlayBag"] = { 
		k="DropGoldToPlayBag",
		value=1,
	},
	["ControlDropItem"] = { 
		k="ControlDropItem",
		value=0,
	},
	["InSafeDisableDrop"] = { 
		k="InSafeDisableDrop",
		value=1,
	},
	["CanDropPrice"] = { 
		k="CanDropPrice",
		value=200,
	},
	["PlayDropRange"] = { 
		k="PlayDropRange",
		value=2,
	},
	["ClearDropOnFloorItemTime"] = { 
		k="ClearDropOnFloorItemTime",
		value=180,
	},
	["FloorItemCanPickUpTime"] = { 
		k="FloorItemCanPickUpTime",
		value=180,
	},
	["BagAddSendMail"] = { 
		k="BagAddSendMail",
		value=1,
	},
	["AutoPickRange"] = { 
		k="AutoPickRange",
		value=0,
	},
	["PickupTime"] = { 
		k="PickupTime",
		value=500,
	},
	["AutoPickCnt"] = { 
		k="AutoPickCnt",
		value=20,
	},
	["ItemDropSource"] = { 
		k="ItemDropSource",
		value=0,
	},
	["ItemSplit"] = { 
		k="ItemSplit",
		value=1,
	},
	["guild_create"] = { 
		k="guild_create",
		value="1#1000000|2#10",
	},
	["guild_Rank"] = { 
		k="guild_Rank",
		value="0#门主#1#127&1#副门主#2#15&2#长老#200#3&3#精英#200#1&4#成员#200#0",
	},
	["guild_RankSet"] = { 
		k="guild_RankSet",
		value=1,
	},
	["guild_Close"] = { 
		k="guild_Close",
		value=1,
	},
	["guild_Join"] = { 
		k="guild_Join",
		value=1,
	},
	["GuildAutoJoinLv"] = { 
		k="GuildAutoJoinLv",
		value=35,
	},
	["GuildFilterGoodEvild"] = { 
		k="GuildFilterGoodEvild",
		value=0,
	},
	["iRefreshSortType"] = { 
		k="iRefreshSortType",
		value=1,
	},
	["iSortEveryDayHour"] = { 
		k="iSortEveryDayHour",
		value=0,
	},
	["iSortEveryDayMinute"] = { 
		k="iSortEveryDayMinute",
		value=0,
	},
	["iSortMinute"] = { 
		k="iSortMinute",
		value=1,
	},
	["MaxPaimaiCount"] = { 
		k="MaxPaimaiCount",
		value=8,
	},
	["PaimaiShopCloseTime"] = { 
		k="PaimaiShopCloseTime",
		value=2592000,
	},
	["PaimaiShopCloseTimeNoItem"] = { 
		k="PaimaiShopCloseTimeNoItem",
		value=600,
	},
	["PaimaiMoneyCnt"] = { 
		k="PaimaiMoneyCnt",
		value="2#20000#250",
	},
	["PaimaiDefEffId"] = { 
		k="PaimaiDefEffId",
		value=200019,
	},
	["BaiTanMax"] = { 
		k="BaiTanMax",
		value=10,
	},
	["BaiTanRadius"] = { 
		k="BaiTanRadius",
		value=1,
	},
	["BaiTanNpcRadius"] = { 
		k="BaiTanNpcRadius",
		value=5,
	},
	["BaitanRemoteBuy"] = { 
		k="BaitanRemoteBuy",
		value=1,
	},
	["BaitanCollect"] = { 
		k="BaitanCollect",
		value=50,
	},
	["BaiTanLog"] = { 
		k="BaiTanLog",
		value="%sx%s售出成功，收款%sx%s",
	},
	["IsOpenFashion"] = { 
		k="IsOpenFashion",
		value=1,
	},
	["TeamCap"] = { 
		k="TeamCap",
		value=1,
	},
	["CaptainOffline"] = { 
		k="CaptainOffline",
		value=0,
	},
	["AutoChangeGuildMasterTime"] = { 
		k="AutoChangeGuildMasterTime",
		value=720,
	},
	["HttpPostTime"] = { 
		k="HttpPostTime",
		value=0,
	},
	["ScriptGotoCountLimit"] = { 
		k="ScriptGotoCountLimit",
		value=200,
	},
	["SaveLuaInstance"] = { 
		k="SaveLuaInstance",
		value=0,
	},
	["HumViewRange"] = { 
		k="HumViewRange",
		value=5,
	},
	["NewKfDay"] = { 
		k="NewKfDay",
		value=0,
	},
	["Arrow_equipment"] = { 
		k="Arrow_equipment",
		value=11,
	},
	["attackglobalCD"] = { 
		k="attackglobalCD",
		value=100,
	},
	["IgnorMongenByBlock"] = { 
		k="IgnorMongenByBlock",
		value=1,
	},
	["CanAttackNoCompPalyer"] = { 
		k="CanAttackNoCompPalyer",
		value=1,
	},
	["RJFirendAttackMode"] = { 
		k="RJFirendAttackMode",
		value=1,
	},
	["KuafuGoHomeMap"] = { 
		k="KuafuGoHomeMap",
		value=101,
	},
	["KuafuGoHomeX"] = { 
		k="KuafuGoHomeX",
		value=205,
	},
	["KuafuGoHomeY"] = { 
		k="KuafuGoHomeY",
		value=275,
	},
	["KuafuGoHomeRan"] = { 
		k="KuafuGoHomeRan",
		value=3,
	},
	["showStoreBuyTips"] = { 
		k="showStoreBuyTips",
		value=1,
	},
	["DefaultChat"] = { 
		k="DefaultChat",
		value="欢迎来到麻衣江湖",
	},
	["announce"] = { 
		k="announce",
		value="欢迎加入！",
	},
	["loadingmusic"] = { 
		k="loadingmusic",
		value=302,
	},
	["loadingScene"] = { 
		k="loadingScene",
		value="login_1|1",
	},
	["skillKeyCount"] = { 
		k="skillKeyCount",
		value=8,
	},
	["SFX_FLY_IN"] = { 
		k="SFX_FLY_IN",
		value="9000018#1.5|9000024#1.5|9000020#1.5|9000022#1.5",
	},
	["SFX_FLY_OUT"] = { 
		k="SFX_FLY_OUT",
		value="9000017|9000023|9000019|9000021",
	},
	["MouseMove"] = { 
		k="MouseMove",
		value=1,
	},
	["MouseMove_Mobile"] = { 
		k="MouseMove_Mobile",
		value=1,
	},
	["StorePageName"] = { 
		k="StorePageName",
		value="1#装饰|2#补给|3#强化|4#好友|5#限量",
	},
	["PickItemFx"] = { 
		k="PickItemFx",
		value="402014#0.3#1#0",
	},
	["ReconnectText"] = { 
		k="ReconnectText",
		value="可能出现以下问题:<br></br><font color='#F2A636'> 1.账号重复登录了<br></br> 2.你的网络不稳定，掉线了<br></br> 3.服务器进行维护中 </font>",
	},
	["DelayAutoFight"] = { 
		k="DelayAutoFight",
		value=0.1,
	},
	["ChangeTargetDistance"] = { 
		k="ChangeTargetDistance",
		value=30,
	},
	["BagPosRecord"] = { 
		k="BagPosRecord",
		value=1,
	},
	["DieSoundCD"] = { 
		k="DieSoundCD",
		value=1,
	},
	["SpeakerType"] = { 
		k="SpeakerType",
		value="12|13",
	},
	["BackpackTab"] = { 
		k="BackpackTab",
		value="全部|装备|道具|材料|合成石|其他",
	},
	["BackpackGridMax"] = { 
		k="BackpackGridMax",
		value=180,
	},
	["SectPrecautions"] = { 
		k="SectPrecautions",
		value="门主可以将职位转让给任意在线门派成员。",
	},
	["ForcedPickUp"] = { 
		k="ForcedPickUp",
		value=1,
	},
	["StayTimePickUp"] = { 
		k="StayTimePickUp",
		value=100,
	},
	["EquipmentScheme"] = { 
		k="EquipmentScheme",
		value=3,
	},
	["BagMoneyList"] = { 
		k="BagMoneyList",
		value="1#2#4#5",
	},
	["TreasureMoneyList"] = { 
		k="TreasureMoneyList",
		value="1#2#20",
	},
	["NPCStoreMoneyList"] = { 
		k="NPCStoreMoneyList",
		value="1#2#4#5",
	},
	["NPCStoreMoneySell"] = { 
		k="NPCStoreMoneySell",
		value=1,
	},
	["HUDPlayerNameSize"] = { 
		k="HUDPlayerNameSize",
		value=24,
	},
	["HUDPlayerGuildSize"] = { 
		k="HUDPlayerGuildSize",
		value=25,
	},
	["HUDPlayerGuildColorID"] = { 
		k="HUDPlayerGuildColorID",
		value=251,
	},
	["MainPlayerNameColorID"] = { 
		k="MainPlayerNameColorID",
		value=250,
	},
	["SaveFriendChat"] = { 
		k="SaveFriendChat",
		value=1,
	},
	["QuickBar1"] = { 
		k="QuickBar1",
		value="101|102|103|104|105|120|121|122|123|174|175",
	},
	["QuickBar2"] = { 
		k="QuickBar2",
		value="106|107|108|109|110|111|112|116|118|119",
	},
	["QuickBar3"] = { 
		k="QuickBar3",
		value="137|331|332|333|320|323|326|329|127|128|129|130|131|132|133|134|135|136|205|206|201",
	},
	["QuickBar4"] = { 
		k="QuickBar4",
		value="320|323|326|329|127|128|129|130|131|132|133|134|135|136|205|206|201",
	},
	["ItemQuality"] = { 
		k="ItemQuality",
		value="0#凡品#FCF4CE|1#下品#00FF00|2#中品#0099FF|3#上品#9900CC|4#极品#F49C4C|5#神品#FF0000",
	},
	["bangdingguize"] = { 
		k="bangdingguize",
		value="1#1683",
	},
	["NpcTalkBubble"] = { 
		k="NpcTalkBubble",
		value=4,
	},
	["NpcTalkBubbleSwitch"] = { 
		k="NpcTalkBubbleSwitch",
		value=0,
	},
	["MobileChannelShow"] = { 
		k="MobileChannelShow",
		value="0#7#2#13#9#4#5",
	},
	["CameraRotate"] = { 
		k="CameraRotate",
		value=0.35,
	},
	["UseCountdown"] = { 
		k="UseCountdown",
		value=2,
	},
	["DefaultTeamLevelMin"] = { 
		k="DefaultTeamLevelMin",
		value=1,
	},
	["DefaultTeamLevelMax"] = { 
		k="DefaultTeamLevelMax",
		value=100,
	},
	["ComboPointId"] = { 
		k="ComboPointId",
		value=74,
	},
	["PickMode"] = { 
		k="PickMode",
		value=0,
	},
	["ChatHistoryMax"] = { 
		k="ChatHistoryMax",
		value=20,
	},
	["ChatHistoryChannel"] = { 
		k="ChatHistoryChannel",
		value="7#11#2#13#9#12#10#1",
	},
	["lookPlayerMode"] = { 
		k="lookPlayerMode",
		value=1,
	},
	["CHATCDS"] = { 
		k="CHATCDS",
		value="7_1#11_10#2_1#13_5#9_10#4_1#5_1#10_1#12_1",
	},
	["KuafuPrefix"] = { 
		k="KuafuPrefix",
		value="1#[跨]#01fa01",
	},
	["KuafuPrefix_UI"] = { 
		k="KuafuPrefix_UI",
		value="01fa01#[跨]",
	},
	["MainPlayerSufferClearTime"] = { 
		k="MainPlayerSufferClearTime",
		value=30,
	},
	["QuickUseTipsShow"] = { 
		k="QuickUseTipsShow",
		value=1,
	},
	["PullCameraForward"] = { 
		k="PullCameraForward",
		value=1,
	},
}
return config

local config = { 
	[101] = { 
		[1] = { 
			ID=101,
			SkillID=101,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[102] = { 
		[1] = { 
			ID=102,
			SkillID=102,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[103] = { 
		[1] = { 
			ID=103,
			SkillID=103,
			SkillLevel=1,
			Cost="7#450",
			ConditionId=10,
			SkillCost="0#2#15",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[104] = { 
		[1] = { 
			ID=104,
			SkillID=104,
			SkillLevel=1,
			Cost="7#32000",
			ConditionId=60,
			SkillCost="0#2#30",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[105] = { 
		[1] = { 
			ID=105,
			SkillID=105,
			SkillLevel=1,
			ConditionId=60,
			Param1={t=5},
		},
	},
	[106] = { 
		[1] = { 
			ID=106,
			SkillID=106,
			SkillLevel=1,
			Cost="7#1000000",
			SkillCost="0#2#200",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[107] = { 
		[1] = { 
			ID=107,
			SkillID=107,
			SkillLevel=1,
			Cost="7#0",
			ConditionId=1,
			WuGongType=6,
			Param1={t=7},
		},
	},
	[108] = { 
		[1] = { 
			ID=108,
			SkillID=108,
			SkillLevel=1,
			Cost="7#0",
			ConditionId=1,
			WuGongType=6,
			Param1={t=8},
		},
	},
	[10001] = { 
		[1] = { 
			ID=10001,
			SkillID=10001,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[10002] = { 
		[1] = { 
			ID=10002,
			SkillID=10002,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1, p=10011},
		},
	},
	[11001] = { 
		[1] = { 
			ID=11001,
			SkillID=11001,
			SkillLevel=1,
			Cost="7#160",
			EnemyPoint="1#10",
			ConditionId=10,
			Power=35,
			SkillCost="0#2#5",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11002] = { 
		[1] = { 
			ID=11002,
			SkillID=11002,
			SkillLevel=1,
			Cost="7#1800",
			EnemyPoint="1#10",
			ConditionId=20,
			Power=50,
			SkillCost="0#2#10",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11003] = { 
		[1] = { 
			ID=11003,
			SkillID=11003,
			SkillLevel=1,
			Cost="7#9000",
			EnemyPoint="1#10",
			ConditionId=30,
			Power=65,
			SkillCost="0#2#15",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11004] = { 
		[1] = { 
			ID=11004,
			SkillID=11004,
			SkillLevel=1,
			Cost="7#10000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=95,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11005] = { 
		[1] = { 
			ID=11005,
			SkillID=11005,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=110,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11006] = { 
		[1] = { 
			ID=11006,
			SkillID=11006,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=125,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11007] = { 
		[1] = { 
			ID=11007,
			SkillID=11007,
			SkillLevel=1,
			Cost="7#120000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[11008] = { 
		[1] = { 
			ID=11008,
			SkillID=11008,
			SkillLevel=1,
			Cost="7#130000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=170,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11009] = { 
		[1] = { 
			ID=11009,
			SkillID=11009,
			SkillLevel=1,
			Cost="7#141000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=190,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[11010] = { 
		[1] = { 
			ID=11010,
			SkillID=11010,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=220,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11011] = { 
		[1] = { 
			ID=11011,
			SkillID=11011,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=250,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11012] = { 
		[1] = { 
			ID=11012,
			SkillID=11012,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=280,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11013] = { 
		[1] = { 
			ID=11013,
			SkillID=11013,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=330,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[11014] = { 
		[1] = { 
			ID=11014,
			SkillID=11014,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=360,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11015] = { 
		[1] = { 
			ID=11015,
			SkillID=11015,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=400,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11016] = { 
		[1] = { 
			ID=11016,
			SkillID=11016,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=430,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11017] = { 
		[1] = { 
			ID=11017,
			SkillID=11017,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=460,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[11018] = { 
		[1] = { 
			ID=11018,
			SkillID=11018,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=500,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[11019] = { 
		[1] = { 
			ID=11019,
			SkillID=11019,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=530,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[11020] = { 
		[1] = { 
			ID=11020,
			SkillID=11020,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=560,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[11021] = { 
		[1] = { 
			ID=11021,
			SkillID=11021,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=600,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12001] = { 
		[1] = { 
			ID=12001,
			SkillID=12001,
			SkillLevel=1,
			Cost="7#10000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=95,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12002] = { 
		[1] = { 
			ID=12002,
			SkillID=12002,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=110,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12003] = { 
		[1] = { 
			ID=12003,
			SkillID=12003,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=125,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12004] = { 
		[1] = { 
			ID=12004,
			SkillID=12004,
			SkillLevel=1,
			Cost="7#120000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12005] = { 
		[1] = { 
			ID=12005,
			SkillID=12005,
			SkillLevel=1,
			Cost="7#130000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=170,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12006] = { 
		[1] = { 
			ID=12006,
			SkillID=12006,
			SkillLevel=1,
			Cost="7#141000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=190,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12007] = { 
		[1] = { 
			ID=12007,
			SkillID=12007,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=220,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12008] = { 
		[1] = { 
			ID=12008,
			SkillID=12008,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=250,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12009] = { 
		[1] = { 
			ID=12009,
			SkillID=12009,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=280,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12010] = { 
		[1] = { 
			ID=12010,
			SkillID=12010,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=330,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12011] = { 
		[1] = { 
			ID=12011,
			SkillID=12011,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=360,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12012] = { 
		[1] = { 
			ID=12012,
			SkillID=12012,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=400,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[12013] = { 
		[1] = { 
			ID=12013,
			SkillID=12013,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=430,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12014] = { 
		[1] = { 
			ID=12014,
			SkillID=12014,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=460,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[12015] = { 
		[1] = { 
			ID=12015,
			SkillID=12015,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=500,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[12016] = { 
		[1] = { 
			ID=12016,
			SkillID=12016,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=530,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12017] = { 
		[1] = { 
			ID=12017,
			SkillID=12017,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=560,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[12018] = { 
		[1] = { 
			ID=12018,
			SkillID=12018,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=600,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[12029] = { 
		[1] = { 
			ID=12029,
			SkillID=12029,
			SkillLevel=1,
			Cost="7#5000",
			EnemyPoint="1#10",
			ConditionId=20,
			WuGongType=2,
			Param1={t=5},
		},
	},
	[12030] = { 
		[1] = { 
			ID=12030,
			SkillID=12030,
			SkillLevel=1,
			Cost="7#25000",
			EnemyPoint="1#10",
			ConditionId=55,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[12031] = { 
		[1] = { 
			ID=12031,
			SkillID=12031,
			SkillLevel=1,
			Cost="7#25000",
			EnemyPoint="1#10",
			ConditionId=55,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[12032] = { 
		[1] = { 
			ID=12032,
			SkillID=12032,
			SkillLevel=1,
			Cost="7#18000",
			EnemyPoint="1#10",
			ConditionId=45,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[12033] = { 
		[1] = { 
			ID=12033,
			SkillID=12033,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=60,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[12034] = { 
		[1] = { 
			ID=12034,
			SkillID=12034,
			SkillLevel=1,
			Cost="7#30000",
			EnemyPoint="1#10",
			ConditionId=60,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[12035] = { 
		[1] = { 
			ID=12035,
			SkillID=12035,
			SkillLevel=1,
			Cost="7#150000",
			EnemyPoint="1#10",
			ConditionId=80,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[20001] = { 
		[1] = { 
			ID=20001,
			SkillID=20001,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20002] = { 
		[1] = { 
			ID=20002,
			SkillID=20002,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20003] = { 
		[1] = { 
			ID=20003,
			SkillID=20003,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20004] = { 
		[1] = { 
			ID=20004,
			SkillID=20004,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20005] = { 
		[1] = { 
			ID=20005,
			SkillID=20005,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1, p=10017},
		},
	},
	[20006] = { 
		[1] = { 
			ID=20006,
			SkillID=20006,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20007] = { 
		[1] = { 
			ID=20007,
			SkillID=20007,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[20008] = { 
		[1] = { 
			ID=20008,
			SkillID=20008,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[21001] = { 
		[1] = { 
			ID=21001,
			SkillID=21001,
			SkillLevel=1,
			Cost="7#170",
			EnemyPoint="1#10",
			ConditionId=10,
			Power=40,
			SkillCost="0#2#5",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[21002] = { 
		[1] = { 
			ID=21002,
			SkillID=21002,
			SkillLevel=1,
			Cost="7#1900",
			EnemyPoint="1#10",
			ConditionId=20,
			Power=55,
			SkillCost="0#2#12",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21003] = { 
		[1] = { 
			ID=21003,
			SkillID=21003,
			SkillLevel=1,
			Cost="7#9200",
			EnemyPoint="1#10",
			ConditionId=30,
			Power=75,
			SkillCost="0#2#18",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21004] = { 
		[1] = { 
			ID=21004,
			SkillID=21004,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=100,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21005] = { 
		[1] = { 
			ID=21005,
			SkillID=21005,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=115,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[21006] = { 
		[1] = { 
			ID=21006,
			SkillID=21006,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=135,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21007] = { 
		[1] = { 
			ID=21007,
			SkillID=21007,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21008] = { 
		[1] = { 
			ID=21008,
			SkillID=21008,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21009] = { 
		[1] = { 
			ID=21009,
			SkillID=21009,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21010] = { 
		[1] = { 
			ID=21010,
			SkillID=21010,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=280,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21011] = { 
		[1] = { 
			ID=21011,
			SkillID=21011,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=330,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[21012] = { 
		[1] = { 
			ID=21012,
			SkillID=21012,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=400,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21013] = { 
		[1] = { 
			ID=21013,
			SkillID=21013,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=440,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21014] = { 
		[1] = { 
			ID=21014,
			SkillID=21014,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=470,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21015] = { 
		[1] = { 
			ID=21015,
			SkillID=21015,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=520,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21016] = { 
		[1] = { 
			ID=21016,
			SkillID=21016,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=550,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21017] = { 
		[1] = { 
			ID=21017,
			SkillID=21017,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=580,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21018] = { 
		[1] = { 
			ID=21018,
			SkillID=21018,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=610,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21019] = { 
		[1] = { 
			ID=21019,
			SkillID=21019,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=670,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[21020] = { 
		[1] = { 
			ID=21020,
			SkillID=21020,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=700,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[21021] = { 
		[1] = { 
			ID=21021,
			SkillID=21021,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=730,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22001] = { 
		[1] = { 
			ID=22001,
			SkillID=22001,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=100,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22002] = { 
		[1] = { 
			ID=22002,
			SkillID=22002,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=115,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22003] = { 
		[1] = { 
			ID=22003,
			SkillID=22003,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=135,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22004] = { 
		[1] = { 
			ID=22004,
			SkillID=22004,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22005] = { 
		[1] = { 
			ID=22005,
			SkillID=22005,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22006] = { 
		[1] = { 
			ID=22006,
			SkillID=22006,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22007] = { 
		[1] = { 
			ID=22007,
			SkillID=22007,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=280,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[22008] = { 
		[1] = { 
			ID=22008,
			SkillID=22008,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=330,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22009] = { 
		[1] = { 
			ID=22009,
			SkillID=22009,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=400,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22010] = { 
		[1] = { 
			ID=22010,
			SkillID=22010,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=440,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[22011] = { 
		[1] = { 
			ID=22011,
			SkillID=22011,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=470,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[22012] = { 
		[1] = { 
			ID=22012,
			SkillID=22012,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=520,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[22013] = { 
		[1] = { 
			ID=22013,
			SkillID=22013,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=550,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22014] = { 
		[1] = { 
			ID=22014,
			SkillID=22014,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=580,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22015] = { 
		[1] = { 
			ID=22015,
			SkillID=22015,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=610,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22016] = { 
		[1] = { 
			ID=22016,
			SkillID=22016,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=670,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[22017] = { 
		[1] = { 
			ID=22017,
			SkillID=22017,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=700,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[22018] = { 
		[1] = { 
			ID=22018,
			SkillID=22018,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=730,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[22029] = { 
		[1] = { 
			ID=22029,
			SkillID=22029,
			SkillLevel=1,
			Cost="7#150000",
			EnemyPoint="1#10",
			ConditionId=80,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[40001] = { 
		[1] = { 
			ID=40001,
			SkillID=40001,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[40002] = { 
		[1] = { 
			ID=40002,
			SkillID=40002,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[41001] = { 
		[1] = { 
			ID=41001,
			SkillID=41001,
			SkillLevel=1,
			Cost="7#150",
			EnemyPoint="1#10",
			ConditionId=10,
			Power=50,
			SkillCost="0#2#10",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41002] = { 
		[1] = { 
			ID=41002,
			SkillID=41002,
			SkillLevel=1,
			Cost="7#10000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=80,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41003] = { 
		[1] = { 
			ID=41003,
			SkillID=41003,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=100,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41004] = { 
		[1] = { 
			ID=41004,
			SkillID=41004,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=150,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41005] = { 
		[1] = { 
			ID=41005,
			SkillID=41005,
			SkillLevel=1,
			Cost="7#120000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=180,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41006] = { 
		[1] = { 
			ID=41006,
			SkillID=41006,
			SkillLevel=1,
			Cost="7#130000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=220,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41007] = { 
		[1] = { 
			ID=41007,
			SkillID=41007,
			SkillLevel=1,
			Cost="7#141000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41008] = { 
		[1] = { 
			ID=41008,
			SkillID=41008,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=300,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41009] = { 
		[1] = { 
			ID=41009,
			SkillID=41009,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=370,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41010] = { 
		[1] = { 
			ID=41010,
			SkillID=41010,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=450,
			SkillCost="0#2#100",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41011] = { 
		[1] = { 
			ID=41011,
			SkillID=41011,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=500,
			SkillCost="0#2#115",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41012] = { 
		[1] = { 
			ID=41012,
			SkillID=41012,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=550,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41013] = { 
		[1] = { 
			ID=41013,
			SkillID=41013,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=600,
			SkillCost="0#2#145",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[41014] = { 
		[1] = { 
			ID=41014,
			SkillID=41014,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=615,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41015] = { 
		[1] = { 
			ID=41015,
			SkillID=41015,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=630,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41016] = { 
		[1] = { 
			ID=41016,
			SkillID=41016,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=645,
			SkillCost="0#2#220",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41017] = { 
		[1] = { 
			ID=41017,
			SkillID=41017,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=670,
			SkillCost="0#2#240",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[41018] = { 
		[1] = { 
			ID=41018,
			SkillID=41018,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=680,
			SkillCost="0#2#260",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[41019] = { 
		[1] = { 
			ID=41019,
			SkillID=41019,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=690,
			SkillCost="0#2#280",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42001] = { 
		[1] = { 
			ID=42001,
			SkillID=42001,
			SkillLevel=1,
			Cost="7#10000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=80,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42002] = { 
		[1] = { 
			ID=42002,
			SkillID=42002,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=100,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42003] = { 
		[1] = { 
			ID=42003,
			SkillID=42003,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=150,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42004] = { 
		[1] = { 
			ID=42004,
			SkillID=42004,
			SkillLevel=1,
			Cost="7#120000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=180,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42005] = { 
		[1] = { 
			ID=42005,
			SkillID=42005,
			SkillLevel=1,
			Cost="7#130000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=220,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42006] = { 
		[1] = { 
			ID=42006,
			SkillID=42006,
			SkillLevel=1,
			Cost="7#141000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42007] = { 
		[1] = { 
			ID=42007,
			SkillID=42007,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=300,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42008] = { 
		[1] = { 
			ID=42008,
			SkillID=42008,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=370,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42009] = { 
		[1] = { 
			ID=42009,
			SkillID=42009,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=450,
			SkillCost="0#2#100",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42010] = { 
		[1] = { 
			ID=42010,
			SkillID=42010,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=500,
			SkillCost="0#2#115",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42011] = { 
		[1] = { 
			ID=42011,
			SkillID=42011,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=550,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42012] = { 
		[1] = { 
			ID=42012,
			SkillID=42012,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=600,
			SkillCost="0#2#145",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42013] = { 
		[1] = { 
			ID=42013,
			SkillID=42013,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=615,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42014] = { 
		[1] = { 
			ID=42014,
			SkillID=42014,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=630,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42015] = { 
		[1] = { 
			ID=42015,
			SkillID=42015,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=645,
			SkillCost="0#2#220",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42016] = { 
		[1] = { 
			ID=42016,
			SkillID=42016,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=670,
			SkillCost="0#2#240",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[42017] = { 
		[1] = { 
			ID=42017,
			SkillID=42017,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=680,
			SkillCost="0#2#260",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[42018] = { 
		[1] = { 
			ID=42018,
			SkillID=42018,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=690,
			SkillCost="0#2#280",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[42029] = { 
		[1] = { 
			ID=42029,
			SkillID=42029,
			SkillLevel=1,
			Cost="7#0",
			EnemyPoint="1#10",
			ConditionId=1,
			Power=110,
			SkillCost="0#2#10",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42030] = { 
		[1] = { 
			ID=42030,
			SkillID=42030,
			SkillLevel=1,
			Cost="7#150",
			EnemyPoint="1#10",
			ConditionId=15,
			Power=160,
			SkillCost="0#2#20",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42031] = { 
		[1] = { 
			ID=42031,
			SkillID=42031,
			SkillLevel=1,
			Cost="7#10000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=180,
			SkillCost="0#2#25",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42032] = { 
		[1] = { 
			ID=42032,
			SkillID=42032,
			SkillLevel=1,
			Cost="7#1500",
			EnemyPoint="1#10",
			ConditionId=20,
			SkillCost="0#2#15",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42033] = { 
		[1] = { 
			ID=42033,
			SkillID=42033,
			SkillLevel=1,
			Cost="7#3500",
			EnemyPoint="1#10",
			ConditionId=25,
			SkillCost="0#2#20",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42034] = { 
		[1] = { 
			ID=42034,
			SkillID=42034,
			SkillLevel=1,
			Cost="7#5000",
			EnemyPoint="1#10",
			ConditionId=30,
			SkillCost="0#2#25",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42035] = { 
		[1] = { 
			ID=42035,
			SkillID=42035,
			SkillLevel=1,
			Cost="7#20000",
			EnemyPoint="1#10",
			ConditionId=40,
			SkillCost="0#2#30",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42036] = { 
		[1] = { 
			ID=42036,
			SkillID=42036,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=45,
			SkillCost="0#2#40",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[42037] = { 
		[1] = { 
			ID=42037,
			SkillID=42037,
			SkillLevel=1,
			Cost="7#43000",
			EnemyPoint="1#10",
			ConditionId=55,
			SkillCost="0#2#45",
			WuGongType=2,
			Param1={t=101},
		},
	},
	[50001] = { 
		[1] = { 
			ID=50001,
			SkillID=50001,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[50002] = { 
		[1] = { 
			ID=50002,
			SkillID=50002,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[50003] = { 
		[1] = { 
			ID=50003,
			SkillID=50003,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1, p=10017},
		},
	},
	[50004] = { 
		[1] = { 
			ID=50004,
			SkillID=50004,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[50005] = { 
		[1] = { 
			ID=50005,
			SkillID=50005,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[50006] = { 
		[1] = { 
			ID=50006,
			SkillID=50006,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[50007] = { 
		[1] = { 
			ID=50007,
			SkillID=50007,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[51001] = { 
		[1] = { 
			ID=51001,
			SkillID=51001,
			SkillLevel=1,
			Cost="7#150",
			EnemyPoint="1#10",
			ConditionId=10,
			Power=30,
			SkillCost="0#2#5",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51002] = { 
		[1] = { 
			ID=51002,
			SkillID=51002,
			SkillLevel=1,
			Cost="7#1600",
			EnemyPoint="1#10",
			ConditionId=20,
			Power=45,
			SkillCost="0#2#10",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51003] = { 
		[1] = { 
			ID=51003,
			SkillID=51003,
			SkillLevel=1,
			Cost="7#8800",
			EnemyPoint="1#10",
			ConditionId=30,
			Power=65,
			SkillCost="0#2#15",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51004] = { 
		[1] = { 
			ID=51004,
			SkillID=51004,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=85,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51005] = { 
		[1] = { 
			ID=51005,
			SkillID=51005,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=100,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51006] = { 
		[1] = { 
			ID=51006,
			SkillID=51006,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=110,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, a=1, b=2},
		},
	},
	[51007] = { 
		[1] = { 
			ID=51007,
			SkillID=51007,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51008] = { 
		[1] = { 
			ID=51008,
			SkillID=51008,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51009] = { 
		[1] = { 
			ID=51009,
			SkillID=51009,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=150,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, a=1},
		},
	},
	[51010] = { 
		[1] = { 
			ID=51010,
			SkillID=51010,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=230,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51011] = { 
		[1] = { 
			ID=51011,
			SkillID=51011,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=300,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51012] = { 
		[1] = { 
			ID=51012,
			SkillID=51012,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=290,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, a=1},
		},
	},
	[51013] = { 
		[1] = { 
			ID=51013,
			SkillID=51013,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=430,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[51014] = { 
		[1] = { 
			ID=51014,
			SkillID=51014,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=460,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[51015] = { 
		[1] = { 
			ID=51015,
			SkillID=51015,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=400,
			SkillCost="0#2#105",
			WuGongType=1,
			Param1={t=2, a=1},
		},
	},
	[51016] = { 
		[1] = { 
			ID=51016,
			SkillID=51016,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=540,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[51017] = { 
		[1] = { 
			ID=51017,
			SkillID=51017,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=570,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51018] = { 
		[1] = { 
			ID=51018,
			SkillID=51018,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=450,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, a=1},
		},
	},
	[51019] = { 
		[1] = { 
			ID=51019,
			SkillID=51019,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=600,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[51020] = { 
		[1] = { 
			ID=51020,
			SkillID=51020,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=630,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[51021] = { 
		[1] = { 
			ID=51021,
			SkillID=51021,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=500,
			SkillCost="0#2#220",
			WuGongType=1,
			Param1={t=2, a=1},
		},
	},
	[52001] = { 
		[1] = { 
			ID=52001,
			SkillID=52001,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=85,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52002] = { 
		[1] = { 
			ID=52002,
			SkillID=52002,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=100,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52003] = { 
		[1] = { 
			ID=52003,
			SkillID=52003,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=110,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, a=1, b=3},
		},
	},
	[52004] = { 
		[1] = { 
			ID=52004,
			SkillID=52004,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52005] = { 
		[1] = { 
			ID=52005,
			SkillID=52005,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52006] = { 
		[1] = { 
			ID=52006,
			SkillID=52006,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=150,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, a=1, b=2},
		},
	},
	[52007] = { 
		[1] = { 
			ID=52007,
			SkillID=52007,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=230,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[52008] = { 
		[1] = { 
			ID=52008,
			SkillID=52008,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=300,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[52009] = { 
		[1] = { 
			ID=52009,
			SkillID=52009,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=290,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52010] = { 
		[1] = { 
			ID=52010,
			SkillID=52010,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=430,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[52011] = { 
		[1] = { 
			ID=52011,
			SkillID=52011,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=460,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[52012] = { 
		[1] = { 
			ID=52012,
			SkillID=52012,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=400,
			SkillCost="0#2#105",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52013] = { 
		[1] = { 
			ID=52013,
			SkillID=52013,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=540,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[52014] = { 
		[1] = { 
			ID=52014,
			SkillID=52014,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=570,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52015] = { 
		[1] = { 
			ID=52015,
			SkillID=52015,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=450,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[52016] = { 
		[1] = { 
			ID=52016,
			SkillID=52016,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=600,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[52017] = { 
		[1] = { 
			ID=52017,
			SkillID=52017,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=630,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[52018] = { 
		[1] = { 
			ID=52018,
			SkillID=52018,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=500,
			SkillCost="0#2#220",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[60001] = { 
		[1] = { 
			ID=60001,
			SkillID=60001,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[60002] = { 
		[1] = { 
			ID=60002,
			SkillID=60002,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[60003] = { 
		[1] = { 
			ID=60003,
			SkillID=60003,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[60004] = { 
		[1] = { 
			ID=60004,
			SkillID=60004,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1, p=10017},
		},
	},
	[60005] = { 
		[1] = { 
			ID=60005,
			SkillID=60005,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[60006] = { 
		[1] = { 
			ID=60006,
			SkillID=60006,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[60007] = { 
		[1] = { 
			ID=60007,
			SkillID=60007,
			SkillLevel=1,
			EnemyPoint="1#10",
			ConditionId=1,
			Param1={t=1},
		},
	},
	[61001] = { 
		[1] = { 
			ID=61001,
			SkillID=61001,
			SkillLevel=1,
			Cost="7#160",
			EnemyPoint="1#10",
			ConditionId=10,
			Power=35,
			SkillCost="0#2#5",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61002] = { 
		[1] = { 
			ID=61002,
			SkillID=61002,
			SkillLevel=1,
			Cost="7#1800",
			EnemyPoint="1#10",
			ConditionId=20,
			Power=50,
			SkillCost="0#2#12",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61003] = { 
		[1] = { 
			ID=61003,
			SkillID=61003,
			SkillLevel=1,
			Cost="7#9000",
			EnemyPoint="1#10",
			ConditionId=30,
			Power=70,
			SkillCost="0#2#18",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61004] = { 
		[1] = { 
			ID=61004,
			SkillID=61004,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=90,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61005] = { 
		[1] = { 
			ID=61005,
			SkillID=61005,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=105,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61006] = { 
		[1] = { 
			ID=61006,
			SkillID=61006,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=125,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61007] = { 
		[1] = { 
			ID=61007,
			SkillID=61007,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[61008] = { 
		[1] = { 
			ID=61008,
			SkillID=61008,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61009] = { 
		[1] = { 
			ID=61009,
			SkillID=61009,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61010] = { 
		[1] = { 
			ID=61010,
			SkillID=61010,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=280,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61011] = { 
		[1] = { 
			ID=61011,
			SkillID=61011,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=330,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61012] = { 
		[1] = { 
			ID=61012,
			SkillID=61012,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=400,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61013] = { 
		[1] = { 
			ID=61013,
			SkillID=61013,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=450,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61014] = { 
		[1] = { 
			ID=61014,
			SkillID=61014,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=480,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61015] = { 
		[1] = { 
			ID=61015,
			SkillID=61015,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=530,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61016] = { 
		[1] = { 
			ID=61016,
			SkillID=61016,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=560,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[61017] = { 
		[1] = { 
			ID=61017,
			SkillID=61017,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=590,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61018] = { 
		[1] = { 
			ID=61018,
			SkillID=61018,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=620,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[61019] = { 
		[1] = { 
			ID=61019,
			SkillID=61019,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=660,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[61020] = { 
		[1] = { 
			ID=61020,
			SkillID=61020,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=690,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[61021] = { 
		[1] = { 
			ID=61021,
			SkillID=61021,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=720,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62001] = { 
		[1] = { 
			ID=62001,
			SkillID=62001,
			SkillLevel=1,
			Cost="7#32000",
			EnemyPoint="1#10",
			ConditionId=35,
			Power=90,
			SkillCost="0#2#20",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62002] = { 
		[1] = { 
			ID=62002,
			SkillID=62002,
			SkillLevel=1,
			Cost="7#50000",
			EnemyPoint="1#10",
			ConditionId=45,
			Power=105,
			SkillCost="0#2#25",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62003] = { 
		[1] = { 
			ID=62003,
			SkillID=62003,
			SkillLevel=1,
			Cost="7#115000",
			EnemyPoint="1#10",
			ConditionId=55,
			Power=125,
			SkillCost="0#2#30",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62004] = { 
		[1] = { 
			ID=62004,
			SkillID=62004,
			SkillLevel=1,
			Cost="7#124000",
			EnemyPoint="1#10",
			ConditionId=60,
			Power=150,
			SkillCost="0#2#35",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[62005] = { 
		[1] = { 
			ID=62005,
			SkillID=62005,
			SkillLevel=1,
			Cost="7#132000",
			EnemyPoint="1#10",
			ConditionId=64,
			Power=180,
			SkillCost="0#2#40",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62006] = { 
		[1] = { 
			ID=62006,
			SkillID=62006,
			SkillLevel=1,
			Cost="7#143000",
			EnemyPoint="1#10",
			ConditionId=68,
			Power=250,
			SkillCost="0#2#45",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62007] = { 
		[1] = { 
			ID=62007,
			SkillID=62007,
			SkillLevel=1,
			Cost="7#165000",
			EnemyPoint="1#10",
			ConditionId=71,
			Power=280,
			SkillCost="0#2#50",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62008] = { 
		[1] = { 
			ID=62008,
			SkillID=62008,
			SkillLevel=1,
			Cost="7#200000",
			EnemyPoint="1#10",
			ConditionId=74,
			Power=330,
			SkillCost="0#2#55",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62009] = { 
		[1] = { 
			ID=62009,
			SkillID=62009,
			SkillLevel=1,
			Cost="7#235000",
			EnemyPoint="1#10",
			ConditionId=77,
			Power=400,
			SkillCost="0#2#60",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62010] = { 
		[1] = { 
			ID=62010,
			SkillID=62010,
			SkillLevel=1,
			Cost="7#300000",
			EnemyPoint="1#10",
			ConditionId=80,
			Power=450,
			SkillCost="0#2#70",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[62011] = { 
		[1] = { 
			ID=62011,
			SkillID=62011,
			SkillLevel=1,
			Cost="7#400000",
			EnemyPoint="1#10",
			ConditionId=84,
			Power=480,
			SkillCost="0#2#80",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[62012] = { 
		[1] = { 
			ID=62012,
			SkillID=62012,
			SkillLevel=1,
			Cost="7#500000",
			EnemyPoint="1#10",
			ConditionId=88,
			Power=530,
			SkillCost="0#2#90",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62013] = { 
		[1] = { 
			ID=62013,
			SkillID=62013,
			SkillLevel=1,
			Cost="7#1000000",
			EnemyPoint="1#10",
			ConditionId=91,
			Power=560,
			SkillCost="0#2#120",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62014] = { 
		[1] = { 
			ID=62014,
			SkillID=62014,
			SkillLevel=1,
			Cost="7#1300000",
			EnemyPoint="1#10",
			ConditionId=94,
			Power=590,
			SkillCost="0#2#130",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62015] = { 
		[1] = { 
			ID=62015,
			SkillID=62015,
			SkillLevel=1,
			Cost="7#1600000",
			EnemyPoint="1#10",
			ConditionId=97,
			Power=620,
			SkillCost="0#2#140",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[62016] = { 
		[1] = { 
			ID=62016,
			SkillID=62016,
			SkillLevel=1,
			Cost="7#1900000",
			EnemyPoint="1#10",
			ConditionId=100,
			Power=660,
			SkillCost="0#2#160",
			WuGongType=1,
			Param1={t=2, b=3},
		},
	},
	[62017] = { 
		[1] = { 
			ID=62017,
			SkillID=62017,
			SkillLevel=1,
			Cost="7#2200000",
			EnemyPoint="1#10",
			ConditionId=104,
			Power=690,
			SkillCost="0#2#180",
			WuGongType=1,
			Param1={t=2, b=2},
		},
	},
	[62018] = { 
		[1] = { 
			ID=62018,
			SkillID=62018,
			SkillLevel=1,
			Cost="7#2500000",
			EnemyPoint="1#10",
			ConditionId=108,
			Power=720,
			SkillCost="0#2#200",
			WuGongType=1,
			Param1={t=2},
		},
	},
	[62029] = { 
		[1] = { 
			ID=62029,
			SkillID=62029,
			SkillLevel=1,
			Cost="7#150000",
			EnemyPoint="1#10",
			ConditionId=80,
			WuGongType=2,
			Param1={t=101},
		},
	},
	[120011] = { 
		[1] = { 
			ID=120011,
			SkillID=120011,
			SkillLevel=1,
		},
	},
	[125611] = { 
		[1] = { 
			ID=125611,
			SkillID=125611,
			SkillLevel=1,
		},
	},
	[125612] = { 
		[1] = { 
			ID=125612,
			SkillID=125612,
			SkillLevel=1,
		},
	},
	[1010471] = { 
		[1] = { 
			ID=1010471,
			SkillID=1010471,
			SkillLevel=1,
		},
	},
	[1054331] = { 
		[1] = { 
			ID=1054331,
			SkillID=1054331,
			SkillLevel=1,
		},
	},
	[1054332] = { 
		[1] = { 
			ID=1054332,
			SkillID=1054332,
			SkillLevel=1,
		},
	},
	[1100011] = { 
		[1] = { 
			ID=1100011,
			SkillID=1100011,
			SkillLevel=1,
		},
	},
	[1100021] = { 
		[1] = { 
			ID=1100021,
			SkillID=1100021,
			SkillLevel=1,
		},
	},
	[1100031] = { 
		[1] = { 
			ID=1100031,
			SkillID=1100031,
			SkillLevel=1,
		},
	},
	[1100051] = { 
		[1] = { 
			ID=1100051,
			SkillID=1100051,
			SkillLevel=1,
		},
	},
	[1100071] = { 
		[1] = { 
			ID=1100071,
			SkillID=1100071,
			SkillLevel=1,
		},
	},
	[1100081] = { 
		[1] = { 
			ID=1100081,
			SkillID=1100081,
			SkillLevel=1,
		},
	},
	[1100082] = { 
		[1] = { 
			ID=1100082,
			SkillID=1100082,
			SkillLevel=1,
		},
	},
	[1100091] = { 
		[1] = { 
			ID=1100091,
			SkillID=1100091,
			SkillLevel=1,
		},
	},
	[1100111] = { 
		[1] = { 
			ID=1100111,
			SkillID=1100111,
			SkillLevel=1,
		},
	},
	[1100112] = { 
		[1] = { 
			ID=1100112,
			SkillID=1100112,
			SkillLevel=1,
		},
	},
	[1100131] = { 
		[1] = { 
			ID=1100131,
			SkillID=1100131,
			SkillLevel=1,
		},
	},
	[1100141] = { 
		[1] = { 
			ID=1100141,
			SkillID=1100141,
			SkillLevel=1,
		},
	},
	[1100142] = { 
		[1] = { 
			ID=1100142,
			SkillID=1100142,
			SkillLevel=1,
		},
	},
	[1100151] = { 
		[1] = { 
			ID=1100151,
			SkillID=1100151,
			SkillLevel=1,
		},
	},
	[1100161] = { 
		[1] = { 
			ID=1100161,
			SkillID=1100161,
			SkillLevel=1,
		},
	},
	[1100162] = { 
		[1] = { 
			ID=1100162,
			SkillID=1100162,
			SkillLevel=1,
		},
	},
	[1100181] = { 
		[1] = { 
			ID=1100181,
			SkillID=1100181,
			SkillLevel=1,
		},
	},
	[1103331] = { 
		[1] = { 
			ID=1103331,
			SkillID=1103331,
			SkillLevel=1,
		},
	},
	[1103332] = { 
		[1] = { 
			ID=1103332,
			SkillID=1103332,
			SkillLevel=1,
		},
	},
	[1100471] = { 
		[1] = { 
			ID=1100471,
			SkillID=1100471,
			SkillLevel=1,
		},
	},
	[1100481] = { 
		[1] = { 
			ID=1100481,
			SkillID=1100481,
			SkillLevel=1,
		},
	},
	[1100482] = { 
		[1] = { 
			ID=1100482,
			SkillID=1100482,
			SkillLevel=1,
		},
	},
	[1101291] = { 
		[1] = { 
			ID=1101291,
			SkillID=1101291,
			SkillLevel=1,
		},
	},
	[1101292] = { 
		[1] = { 
			ID=1101292,
			SkillID=1101292,
			SkillLevel=1,
		},
	},
	[1101491] = { 
		[1] = { 
			ID=1101491,
			SkillID=1101491,
			SkillLevel=1,
		},
	},
	[1101492] = { 
		[1] = { 
			ID=1101492,
			SkillID=1101492,
			SkillLevel=1,
		},
	},
	[1101661] = { 
		[1] = { 
			ID=1101661,
			SkillID=1101661,
			SkillLevel=1,
		},
	},
	[1101662] = { 
		[1] = { 
			ID=1101662,
			SkillID=1101662,
			SkillLevel=1,
		},
	},
	[1101891] = { 
		[1] = { 
			ID=1101891,
			SkillID=1101891,
			SkillLevel=1,
		},
	},
	[1102081] = { 
		[1] = { 
			ID=1102081,
			SkillID=1102081,
			SkillLevel=1,
		},
	},
	[1102121] = { 
		[1] = { 
			ID=1102121,
			SkillID=1102121,
			SkillLevel=1,
		},
	},
	[1102122] = { 
		[1] = { 
			ID=1102122,
			SkillID=1102122,
			SkillLevel=1,
		},
	},
	[1102131] = { 
		[1] = { 
			ID=1102131,
			SkillID=1102131,
			SkillLevel=1,
		},
	},
	[1102141] = { 
		[1] = { 
			ID=1102141,
			SkillID=1102141,
			SkillLevel=1,
		},
	},
	[1103661] = { 
		[1] = { 
			ID=1103661,
			SkillID=1103661,
			SkillLevel=1,
		},
	},
	[1103662] = { 
		[1] = { 
			ID=1103662,
			SkillID=1103662,
			SkillLevel=1,
		},
	},
	[1110131] = { 
		[1] = { 
			ID=1110131,
			SkillID=1110131,
			SkillLevel=1,
		},
	},
	[1110211] = { 
		[1] = { 
			ID=1110211,
			SkillID=1110211,
			SkillLevel=1,
		},
	},
	[1110212] = { 
		[1] = { 
			ID=1110212,
			SkillID=1110212,
			SkillLevel=1,
		},
	},
	[1110221] = { 
		[1] = { 
			ID=1110221,
			SkillID=1110221,
			SkillLevel=1,
		},
	},
	[1110222] = { 
		[1] = { 
			ID=1110222,
			SkillID=1110222,
			SkillLevel=1,
		},
	},
	[1110231] = { 
		[1] = { 
			ID=1110231,
			SkillID=1110231,
			SkillLevel=1,
		},
	},
	[1110232] = { 
		[1] = { 
			ID=1110232,
			SkillID=1110232,
			SkillLevel=1,
		},
	},
	[1110451] = { 
		[1] = { 
			ID=1110451,
			SkillID=1110451,
			SkillLevel=1,
		},
	},
	[1110452] = { 
		[1] = { 
			ID=1110452,
			SkillID=1110452,
			SkillLevel=1,
		},
	},
	[1110461] = { 
		[1] = { 
			ID=1110461,
			SkillID=1110461,
			SkillLevel=1,
		},
	},
	[1110462] = { 
		[1] = { 
			ID=1110462,
			SkillID=1110462,
			SkillLevel=1,
		},
	},
	[1110471] = { 
		[1] = { 
			ID=1110471,
			SkillID=1110471,
			SkillLevel=1,
		},
	},
	[1110472] = { 
		[1] = { 
			ID=1110472,
			SkillID=1110472,
			SkillLevel=1,
		},
	},
	[1110481] = { 
		[1] = { 
			ID=1110481,
			SkillID=1110481,
			SkillLevel=1,
		},
	},
	[1110482] = { 
		[1] = { 
			ID=1110482,
			SkillID=1110482,
			SkillLevel=1,
		},
	},
	[1110491] = { 
		[1] = { 
			ID=1110491,
			SkillID=1110491,
			SkillLevel=1,
		},
	},
	[1110492] = { 
		[1] = { 
			ID=1110492,
			SkillID=1110492,
			SkillLevel=1,
		},
	},
	[1110501] = { 
		[1] = { 
			ID=1110501,
			SkillID=1110501,
			SkillLevel=1,
		},
	},
	[1110502] = { 
		[1] = { 
			ID=1110502,
			SkillID=1110502,
			SkillLevel=1,
		},
	},
	[1110511] = { 
		[1] = { 
			ID=1110511,
			SkillID=1110511,
			SkillLevel=1,
		},
	},
	[1110512] = { 
		[1] = { 
			ID=1110512,
			SkillID=1110512,
			SkillLevel=1,
		},
	},
	[1110521] = { 
		[1] = { 
			ID=1110521,
			SkillID=1110521,
			SkillLevel=1,
		},
	},
	[1110522] = { 
		[1] = { 
			ID=1110522,
			SkillID=1110522,
			SkillLevel=1,
		},
	},
	[1151551] = { 
		[1] = { 
			ID=1151551,
			SkillID=1151551,
			SkillLevel=1,
		},
	},
	[1151552] = { 
		[1] = { 
			ID=1151552,
			SkillID=1151552,
			SkillLevel=1,
		},
	},
	[1110531] = { 
		[1] = { 
			ID=1110531,
			SkillID=1110531,
			SkillLevel=1,
		},
	},
	[1110532] = { 
		[1] = { 
			ID=1110532,
			SkillID=1110532,
			SkillLevel=1,
		},
	},
	[1110541] = { 
		[1] = { 
			ID=1110541,
			SkillID=1110541,
			SkillLevel=1,
		},
	},
	[1110542] = { 
		[1] = { 
			ID=1110542,
			SkillID=1110542,
			SkillLevel=1,
		},
	},
	[1110551] = { 
		[1] = { 
			ID=1110551,
			SkillID=1110551,
			SkillLevel=1,
		},
	},
	[1110552] = { 
		[1] = { 
			ID=1110552,
			SkillID=1110552,
			SkillLevel=1,
		},
	},
	[1110561] = { 
		[1] = { 
			ID=1110561,
			SkillID=1110561,
			SkillLevel=1,
		},
	},
	[1110562] = { 
		[1] = { 
			ID=1110562,
			SkillID=1110562,
			SkillLevel=1,
		},
	},
	[1110571] = { 
		[1] = { 
			ID=1110571,
			SkillID=1110571,
			SkillLevel=1,
		},
	},
	[1110572] = { 
		[1] = { 
			ID=1110572,
			SkillID=1110572,
			SkillLevel=1,
		},
	},
	[1110581] = { 
		[1] = { 
			ID=1110581,
			SkillID=1110581,
			SkillLevel=1,
		},
	},
	[1110582] = { 
		[1] = { 
			ID=1110582,
			SkillID=1110582,
			SkillLevel=1,
		},
	},
	[1110591] = { 
		[1] = { 
			ID=1110591,
			SkillID=1110591,
			SkillLevel=1,
		},
	},
	[1110592] = { 
		[1] = { 
			ID=1110592,
			SkillID=1110592,
			SkillLevel=1,
		},
	},
	[1110601] = { 
		[1] = { 
			ID=1110601,
			SkillID=1110601,
			SkillLevel=1,
		},
	},
	[1110602] = { 
		[1] = { 
			ID=1110602,
			SkillID=1110602,
			SkillLevel=1,
		},
	},
	[1110611] = { 
		[1] = { 
			ID=1110611,
			SkillID=1110611,
			SkillLevel=1,
		},
	},
	[1110612] = { 
		[1] = { 
			ID=1110612,
			SkillID=1110612,
			SkillLevel=1,
		},
	},
	[1140041] = { 
		[1] = { 
			ID=1140041,
			SkillID=1140041,
			SkillLevel=1,
		},
	},
	[1140042] = { 
		[1] = { 
			ID=1140042,
			SkillID=1140042,
			SkillLevel=1,
		},
	},
	[1140051] = { 
		[1] = { 
			ID=1140051,
			SkillID=1140051,
			SkillLevel=1,
		},
	},
	[1140052] = { 
		[1] = { 
			ID=1140052,
			SkillID=1140052,
			SkillLevel=1,
		},
	},
	[1140071] = { 
		[1] = { 
			ID=1140071,
			SkillID=1140071,
			SkillLevel=1,
		},
	},
	[1140072] = { 
		[1] = { 
			ID=1140072,
			SkillID=1140072,
			SkillLevel=1,
		},
	},
	[1150011] = { 
		[1] = { 
			ID=1150011,
			SkillID=1150011,
			SkillLevel=1,
		},
	},
	[1150012] = { 
		[1] = { 
			ID=1150012,
			SkillID=1150012,
			SkillLevel=1,
		},
	},
	[1150041] = { 
		[1] = { 
			ID=1150041,
			SkillID=1150041,
			SkillLevel=1,
		},
	},
	[1150042] = { 
		[1] = { 
			ID=1150042,
			SkillID=1150042,
			SkillLevel=1,
		},
	},
	[1150051] = { 
		[1] = { 
			ID=1150051,
			SkillID=1150051,
			SkillLevel=1,
		},
	},
	[1150061] = { 
		[1] = { 
			ID=1150061,
			SkillID=1150061,
			SkillLevel=1,
		},
	},
	[1150062] = { 
		[1] = { 
			ID=1150062,
			SkillID=1150062,
			SkillLevel=1,
		},
	},
	[1150081] = { 
		[1] = { 
			ID=1150081,
			SkillID=1150081,
			SkillLevel=1,
		},
	},
	[1150082] = { 
		[1] = { 
			ID=1150082,
			SkillID=1150082,
			SkillLevel=1,
		},
	},
	[1150091] = { 
		[1] = { 
			ID=1150091,
			SkillID=1150091,
			SkillLevel=1,
		},
	},
	[1150092] = { 
		[1] = { 
			ID=1150092,
			SkillID=1150092,
			SkillLevel=1,
		},
	},
	[1150111] = { 
		[1] = { 
			ID=1150111,
			SkillID=1150111,
			SkillLevel=1,
		},
	},
	[1150112] = { 
		[1] = { 
			ID=1150112,
			SkillID=1150112,
			SkillLevel=1,
		},
	},
	[1150121] = { 
		[1] = { 
			ID=1150121,
			SkillID=1150121,
			SkillLevel=1,
		},
	},
	[1150123] = { 
		[1] = { 
			ID=1150123,
			SkillID=1150123,
			SkillLevel=1,
		},
	},
	[1150131] = { 
		[1] = { 
			ID=1150131,
			SkillID=1150131,
			SkillLevel=1,
		},
	},
	[1150132] = { 
		[1] = { 
			ID=1150132,
			SkillID=1150132,
			SkillLevel=1,
		},
	},
	[1150141] = { 
		[1] = { 
			ID=1150141,
			SkillID=1150141,
			SkillLevel=1,
		},
	},
	[1150142] = { 
		[1] = { 
			ID=1150142,
			SkillID=1150142,
			SkillLevel=1,
		},
	},
	[1150161] = { 
		[1] = { 
			ID=1150161,
			SkillID=1150161,
			SkillLevel=1,
		},
	},
	[1150171] = { 
		[1] = { 
			ID=1150171,
			SkillID=1150171,
			SkillLevel=1,
		},
	},
	[1150172] = { 
		[1] = { 
			ID=1150172,
			SkillID=1150172,
			SkillLevel=1,
		},
	},
	[1150181] = { 
		[1] = { 
			ID=1150181,
			SkillID=1150181,
			SkillLevel=1,
		},
	},
	[1150191] = { 
		[1] = { 
			ID=1150191,
			SkillID=1150191,
			SkillLevel=1,
		},
	},
	[1150201] = { 
		[1] = { 
			ID=1150201,
			SkillID=1150201,
			SkillLevel=1,
		},
	},
	[1150211] = { 
		[1] = { 
			ID=1150211,
			SkillID=1150211,
			SkillLevel=1,
		},
	},
	[1150212] = { 
		[1] = { 
			ID=1150212,
			SkillID=1150212,
			SkillLevel=1,
		},
	},
	[1150221] = { 
		[1] = { 
			ID=1150221,
			SkillID=1150221,
			SkillLevel=1,
		},
	},
	[1150222] = { 
		[1] = { 
			ID=1150222,
			SkillID=1150222,
			SkillLevel=1,
		},
	},
	[1150231] = { 
		[1] = { 
			ID=1150231,
			SkillID=1150231,
			SkillLevel=1,
		},
	},
	[1150241] = { 
		[1] = { 
			ID=1150241,
			SkillID=1150241,
			SkillLevel=1,
		},
	},
	[1150261] = { 
		[1] = { 
			ID=1150261,
			SkillID=1150261,
			SkillLevel=1,
		},
	},
	[1150262] = { 
		[1] = { 
			ID=1150262,
			SkillID=1150262,
			SkillLevel=1,
		},
	},
	[1150271] = { 
		[1] = { 
			ID=1150271,
			SkillID=1150271,
			SkillLevel=1,
		},
	},
	[1150272] = { 
		[1] = { 
			ID=1150272,
			SkillID=1150272,
			SkillLevel=1,
		},
	},
	[1150291] = { 
		[1] = { 
			ID=1150291,
			SkillID=1150291,
			SkillLevel=1,
		},
	},
	[1150292] = { 
		[1] = { 
			ID=1150292,
			SkillID=1150292,
			SkillLevel=1,
		},
	},
	[1150301] = { 
		[1] = { 
			ID=1150301,
			SkillID=1150301,
			SkillLevel=1,
		},
	},
	[1150302] = { 
		[1] = { 
			ID=1150302,
			SkillID=1150302,
			SkillLevel=1,
		},
	},
	[1150311] = { 
		[1] = { 
			ID=1150311,
			SkillID=1150311,
			SkillLevel=1,
		},
	},
	[1150312] = { 
		[1] = { 
			ID=1150312,
			SkillID=1150312,
			SkillLevel=1,
		},
	},
	[1150331] = { 
		[1] = { 
			ID=1150331,
			SkillID=1150331,
			SkillLevel=1,
		},
	},
	[1150341] = { 
		[1] = { 
			ID=1150341,
			SkillID=1150341,
			SkillLevel=1,
		},
	},
	[1150342] = { 
		[1] = { 
			ID=1150342,
			SkillID=1150342,
			SkillLevel=1,
		},
	},
	[1150351] = { 
		[1] = { 
			ID=1150351,
			SkillID=1150351,
			SkillLevel=1,
		},
	},
	[1150411] = { 
		[1] = { 
			ID=1150411,
			SkillID=1150411,
			SkillLevel=1,
		},
	},
	[1150412] = { 
		[1] = { 
			ID=1150412,
			SkillID=1150412,
			SkillLevel=1,
		},
	},
	[1150421] = { 
		[1] = { 
			ID=1150421,
			SkillID=1150421,
			SkillLevel=1,
		},
	},
	[1150422] = { 
		[1] = { 
			ID=1150422,
			SkillID=1150422,
			SkillLevel=1,
		},
	},
	[1150431] = { 
		[1] = { 
			ID=1150431,
			SkillID=1150431,
			SkillLevel=1,
		},
	},
	[1150432] = { 
		[1] = { 
			ID=1150432,
			SkillID=1150432,
			SkillLevel=1,
		},
	},
	[1150441] = { 
		[1] = { 
			ID=1150441,
			SkillID=1150441,
			SkillLevel=1,
		},
	},
	[1150442] = { 
		[1] = { 
			ID=1150442,
			SkillID=1150442,
			SkillLevel=1,
		},
	},
	[1150451] = { 
		[1] = { 
			ID=1150451,
			SkillID=1150451,
			SkillLevel=1,
		},
	},
	[1150452] = { 
		[1] = { 
			ID=1150452,
			SkillID=1150452,
			SkillLevel=1,
		},
	},
	[1150461] = { 
		[1] = { 
			ID=1150461,
			SkillID=1150461,
			SkillLevel=1,
		},
	},
	[1150462] = { 
		[1] = { 
			ID=1150462,
			SkillID=1150462,
			SkillLevel=1,
		},
	},
	[1150471] = { 
		[1] = { 
			ID=1150471,
			SkillID=1150471,
			SkillLevel=1,
		},
	},
	[1150472] = { 
		[1] = { 
			ID=1150472,
			SkillID=1150472,
			SkillLevel=1,
		},
	},
	[1150481] = { 
		[1] = { 
			ID=1150481,
			SkillID=1150481,
			SkillLevel=1,
		},
	},
	[1150482] = { 
		[1] = { 
			ID=1150482,
			SkillID=1150482,
			SkillLevel=1,
		},
	},
	[1150491] = { 
		[1] = { 
			ID=1150491,
			SkillID=1150491,
			SkillLevel=1,
		},
	},
	[1150492] = { 
		[1] = { 
			ID=1150492,
			SkillID=1150492,
			SkillLevel=1,
		},
	},
	[1150511] = { 
		[1] = { 
			ID=1150511,
			SkillID=1150511,
			SkillLevel=1,
		},
	},
	[1150512] = { 
		[1] = { 
			ID=1150512,
			SkillID=1150512,
			SkillLevel=1,
		},
	},
	[1150521] = { 
		[1] = { 
			ID=1150521,
			SkillID=1150521,
			SkillLevel=1,
		},
	},
	[1150522] = { 
		[1] = { 
			ID=1150522,
			SkillID=1150522,
			SkillLevel=1,
		},
	},
	[1150531] = { 
		[1] = { 
			ID=1150531,
			SkillID=1150531,
			SkillLevel=1,
		},
	},
	[1150532] = { 
		[1] = { 
			ID=1150532,
			SkillID=1150532,
			SkillLevel=1,
		},
	},
	[1150541] = { 
		[1] = { 
			ID=1150541,
			SkillID=1150541,
			SkillLevel=1,
		},
	},
	[1150542] = { 
		[1] = { 
			ID=1150542,
			SkillID=1150542,
			SkillLevel=1,
		},
	},
	[1150551] = { 
		[1] = { 
			ID=1150551,
			SkillID=1150551,
			SkillLevel=1,
		},
	},
	[1150561] = { 
		[1] = { 
			ID=1150561,
			SkillID=1150561,
			SkillLevel=1,
		},
	},
	[1150562] = { 
		[1] = { 
			ID=1150562,
			SkillID=1150562,
			SkillLevel=1,
		},
	},
	[1150581] = { 
		[1] = { 
			ID=1150581,
			SkillID=1150581,
			SkillLevel=1,
		},
	},
	[1150582] = { 
		[1] = { 
			ID=1150582,
			SkillID=1150582,
			SkillLevel=1,
		},
	},
	[1150591] = { 
		[1] = { 
			ID=1150591,
			SkillID=1150591,
			SkillLevel=1,
		},
	},
	[1150592] = { 
		[1] = { 
			ID=1150592,
			SkillID=1150592,
			SkillLevel=1,
		},
	},
	[1150611] = { 
		[1] = { 
			ID=1150611,
			SkillID=1150611,
			SkillLevel=1,
		},
	},
	[1150621] = { 
		[1] = { 
			ID=1150621,
			SkillID=1150621,
			SkillLevel=1,
		},
	},
	[1150631] = { 
		[1] = { 
			ID=1150631,
			SkillID=1150631,
			SkillLevel=1,
		},
	},
	[1150641] = { 
		[1] = { 
			ID=1150641,
			SkillID=1150641,
			SkillLevel=1,
		},
	},
	[1150642] = { 
		[1] = { 
			ID=1150642,
			SkillID=1150642,
			SkillLevel=1,
		},
	},
	[1150651] = { 
		[1] = { 
			ID=1150651,
			SkillID=1150651,
			SkillLevel=1,
		},
	},
	[1150652] = { 
		[1] = { 
			ID=1150652,
			SkillID=1150652,
			SkillLevel=1,
		},
	},
	[1150661] = { 
		[1] = { 
			ID=1150661,
			SkillID=1150661,
			SkillLevel=1,
		},
	},
	[1150662] = { 
		[1] = { 
			ID=1150662,
			SkillID=1150662,
			SkillLevel=1,
		},
	},
	[1150671] = { 
		[1] = { 
			ID=1150671,
			SkillID=1150671,
			SkillLevel=1,
		},
	},
	[1150681] = { 
		[1] = { 
			ID=1150681,
			SkillID=1150681,
			SkillLevel=1,
		},
	},
	[1150691] = { 
		[1] = { 
			ID=1150691,
			SkillID=1150691,
			SkillLevel=1,
		},
	},
	[1150692] = { 
		[1] = { 
			ID=1150692,
			SkillID=1150692,
			SkillLevel=1,
		},
	},
	[1150701] = { 
		[1] = { 
			ID=1150701,
			SkillID=1150701,
			SkillLevel=1,
		},
	},
	[1150711] = { 
		[1] = { 
			ID=1150711,
			SkillID=1150711,
			SkillLevel=1,
		},
	},
	[1150712] = { 
		[1] = { 
			ID=1150712,
			SkillID=1150712,
			SkillLevel=1,
		},
	},
	[1150721] = { 
		[1] = { 
			ID=1150721,
			SkillID=1150721,
			SkillLevel=1,
		},
	},
	[1150722] = { 
		[1] = { 
			ID=1150722,
			SkillID=1150722,
			SkillLevel=1,
		},
	},
	[1150731] = { 
		[1] = { 
			ID=1150731,
			SkillID=1150731,
			SkillLevel=1,
		},
	},
	[1150732] = { 
		[1] = { 
			ID=1150732,
			SkillID=1150732,
			SkillLevel=1,
		},
	},
	[1150741] = { 
		[1] = { 
			ID=1150741,
			SkillID=1150741,
			SkillLevel=1,
		},
	},
	[1150742] = { 
		[1] = { 
			ID=1150742,
			SkillID=1150742,
			SkillLevel=1,
		},
	},
	[1150751] = { 
		[1] = { 
			ID=1150751,
			SkillID=1150751,
			SkillLevel=1,
		},
	},
	[1150752] = { 
		[1] = { 
			ID=1150752,
			SkillID=1150752,
			SkillLevel=1,
		},
	},
	[1150761] = { 
		[1] = { 
			ID=1150761,
			SkillID=1150761,
			SkillLevel=1,
		},
	},
	[1150762] = { 
		[1] = { 
			ID=1150762,
			SkillID=1150762,
			SkillLevel=1,
		},
	},
	[1150771] = { 
		[1] = { 
			ID=1150771,
			SkillID=1150771,
			SkillLevel=1,
		},
	},
	[1150772] = { 
		[1] = { 
			ID=1150772,
			SkillID=1150772,
			SkillLevel=1,
		},
	},
	[1150781] = { 
		[1] = { 
			ID=1150781,
			SkillID=1150781,
			SkillLevel=1,
		},
	},
	[1150782] = { 
		[1] = { 
			ID=1150782,
			SkillID=1150782,
			SkillLevel=1,
		},
	},
	[1150791] = { 
		[1] = { 
			ID=1150791,
			SkillID=1150791,
			SkillLevel=1,
		},
	},
	[1150792] = { 
		[1] = { 
			ID=1150792,
			SkillID=1150792,
			SkillLevel=1,
		},
	},
	[1150801] = { 
		[1] = { 
			ID=1150801,
			SkillID=1150801,
			SkillLevel=1,
		},
	},
	[1150802] = { 
		[1] = { 
			ID=1150802,
			SkillID=1150802,
			SkillLevel=1,
		},
	},
	[1150821] = { 
		[1] = { 
			ID=1150821,
			SkillID=1150821,
			SkillLevel=1,
		},
	},
	[1150822] = { 
		[1] = { 
			ID=1150822,
			SkillID=1150822,
			SkillLevel=1,
		},
	},
	[1150831] = { 
		[1] = { 
			ID=1150831,
			SkillID=1150831,
			SkillLevel=1,
		},
	},
	[1150832] = { 
		[1] = { 
			ID=1150832,
			SkillID=1150832,
			SkillLevel=1,
		},
	},
	[1150851] = { 
		[1] = { 
			ID=1150851,
			SkillID=1150851,
			SkillLevel=1,
		},
	},
	[1150861] = { 
		[1] = { 
			ID=1150861,
			SkillID=1150861,
			SkillLevel=1,
		},
	},
	[1150862] = { 
		[1] = { 
			ID=1150862,
			SkillID=1150862,
			SkillLevel=1,
		},
	},
	[1150871] = { 
		[1] = { 
			ID=1150871,
			SkillID=1150871,
			SkillLevel=1,
		},
	},
	[1150881] = { 
		[1] = { 
			ID=1150881,
			SkillID=1150881,
			SkillLevel=1,
		},
	},
	[1150882] = { 
		[1] = { 
			ID=1150882,
			SkillID=1150882,
			SkillLevel=1,
		},
	},
	[1150891] = { 
		[1] = { 
			ID=1150891,
			SkillID=1150891,
			SkillLevel=1,
		},
	},
	[1150892] = { 
		[1] = { 
			ID=1150892,
			SkillID=1150892,
			SkillLevel=1,
		},
	},
	[1151011] = { 
		[1] = { 
			ID=1151011,
			SkillID=1151011,
			SkillLevel=1,
		},
	},
	[1151012] = { 
		[1] = { 
			ID=1151012,
			SkillID=1151012,
			SkillLevel=1,
		},
	},
	[1151021] = { 
		[1] = { 
			ID=1151021,
			SkillID=1151021,
			SkillLevel=1,
		},
	},
	[1151022] = { 
		[1] = { 
			ID=1151022,
			SkillID=1151022,
			SkillLevel=1,
		},
	},
	[1151031] = { 
		[1] = { 
			ID=1151031,
			SkillID=1151031,
			SkillLevel=1,
		},
	},
	[1151032] = { 
		[1] = { 
			ID=1151032,
			SkillID=1151032,
			SkillLevel=1,
		},
	},
	[1151041] = { 
		[1] = { 
			ID=1151041,
			SkillID=1151041,
			SkillLevel=1,
		},
	},
	[1151042] = { 
		[1] = { 
			ID=1151042,
			SkillID=1151042,
			SkillLevel=1,
		},
	},
	[1151051] = { 
		[1] = { 
			ID=1151051,
			SkillID=1151051,
			SkillLevel=1,
		},
	},
	[1151052] = { 
		[1] = { 
			ID=1151052,
			SkillID=1151052,
			SkillLevel=1,
		},
	},
	[1151061] = { 
		[1] = { 
			ID=1151061,
			SkillID=1151061,
			SkillLevel=1,
		},
	},
	[1151062] = { 
		[1] = { 
			ID=1151062,
			SkillID=1151062,
			SkillLevel=1,
		},
	},
	[1151071] = { 
		[1] = { 
			ID=1151071,
			SkillID=1151071,
			SkillLevel=1,
		},
	},
	[1151072] = { 
		[1] = { 
			ID=1151072,
			SkillID=1151072,
			SkillLevel=1,
		},
	},
	[1151081] = { 
		[1] = { 
			ID=1151081,
			SkillID=1151081,
			SkillLevel=1,
		},
	},
	[1151082] = { 
		[1] = { 
			ID=1151082,
			SkillID=1151082,
			SkillLevel=1,
		},
	},
	[1151091] = { 
		[1] = { 
			ID=1151091,
			SkillID=1151091,
			SkillLevel=1,
		},
	},
	[1151092] = { 
		[1] = { 
			ID=1151092,
			SkillID=1151092,
			SkillLevel=1,
		},
	},
	[1151111] = { 
		[1] = { 
			ID=1151111,
			SkillID=1151111,
			SkillLevel=1,
		},
	},
	[1151112] = { 
		[1] = { 
			ID=1151112,
			SkillID=1151112,
			SkillLevel=1,
		},
	},
	[1151121] = { 
		[1] = { 
			ID=1151121,
			SkillID=1151121,
			SkillLevel=1,
		},
	},
	[1151122] = { 
		[1] = { 
			ID=1151122,
			SkillID=1151122,
			SkillLevel=1,
		},
	},
	[1151131] = { 
		[1] = { 
			ID=1151131,
			SkillID=1151131,
			SkillLevel=1,
		},
	},
	[1151132] = { 
		[1] = { 
			ID=1151132,
			SkillID=1151132,
			SkillLevel=1,
		},
	},
	[1151141] = { 
		[1] = { 
			ID=1151141,
			SkillID=1151141,
			SkillLevel=1,
		},
	},
	[1151142] = { 
		[1] = { 
			ID=1151142,
			SkillID=1151142,
			SkillLevel=1,
		},
	},
	[1151151] = { 
		[1] = { 
			ID=1151151,
			SkillID=1151151,
			SkillLevel=1,
		},
	},
	[1151152] = { 
		[1] = { 
			ID=1151152,
			SkillID=1151152,
			SkillLevel=1,
		},
	},
	[1151161] = { 
		[1] = { 
			ID=1151161,
			SkillID=1151161,
			SkillLevel=1,
		},
	},
	[1151162] = { 
		[1] = { 
			ID=1151162,
			SkillID=1151162,
			SkillLevel=1,
		},
	},
	[1151171] = { 
		[1] = { 
			ID=1151171,
			SkillID=1151171,
			SkillLevel=1,
		},
	},
	[1151172] = { 
		[1] = { 
			ID=1151172,
			SkillID=1151172,
			SkillLevel=1,
		},
	},
	[1151181] = { 
		[1] = { 
			ID=1151181,
			SkillID=1151181,
			SkillLevel=1,
		},
	},
	[1151182] = { 
		[1] = { 
			ID=1151182,
			SkillID=1151182,
			SkillLevel=1,
		},
	},
	[1151191] = { 
		[1] = { 
			ID=1151191,
			SkillID=1151191,
			SkillLevel=1,
		},
	},
	[1151192] = { 
		[1] = { 
			ID=1151192,
			SkillID=1151192,
			SkillLevel=1,
		},
	},
	[1151231] = { 
		[1] = { 
			ID=1151231,
			SkillID=1151231,
			SkillLevel=1,
		},
	},
	[1151232] = { 
		[1] = { 
			ID=1151232,
			SkillID=1151232,
			SkillLevel=1,
		},
	},
	[1151241] = { 
		[1] = { 
			ID=1151241,
			SkillID=1151241,
			SkillLevel=1,
		},
	},
	[1151242] = { 
		[1] = { 
			ID=1151242,
			SkillID=1151242,
			SkillLevel=1,
		},
	},
	[1151251] = { 
		[1] = { 
			ID=1151251,
			SkillID=1151251,
			SkillLevel=1,
		},
	},
	[1151252] = { 
		[1] = { 
			ID=1151252,
			SkillID=1151252,
			SkillLevel=1,
		},
	},
	[1151261] = { 
		[1] = { 
			ID=1151261,
			SkillID=1151261,
			SkillLevel=1,
		},
	},
	[1151262] = { 
		[1] = { 
			ID=1151262,
			SkillID=1151262,
			SkillLevel=1,
		},
	},
	[1151271] = { 
		[1] = { 
			ID=1151271,
			SkillID=1151271,
			SkillLevel=1,
		},
	},
	[1151272] = { 
		[1] = { 
			ID=1151272,
			SkillID=1151272,
			SkillLevel=1,
		},
	},
	[1151281] = { 
		[1] = { 
			ID=1151281,
			SkillID=1151281,
			SkillLevel=1,
		},
	},
	[1151282] = { 
		[1] = { 
			ID=1151282,
			SkillID=1151282,
			SkillLevel=1,
		},
	},
	[1151291] = { 
		[1] = { 
			ID=1151291,
			SkillID=1151291,
			SkillLevel=1,
		},
	},
	[1151292] = { 
		[1] = { 
			ID=1151292,
			SkillID=1151292,
			SkillLevel=1,
		},
	},
	[1151301] = { 
		[1] = { 
			ID=1151301,
			SkillID=1151301,
			SkillLevel=1,
		},
	},
	[1151302] = { 
		[1] = { 
			ID=1151302,
			SkillID=1151302,
			SkillLevel=1,
		},
	},
	[1151311] = { 
		[1] = { 
			ID=1151311,
			SkillID=1151311,
			SkillLevel=1,
		},
	},
	[1151312] = { 
		[1] = { 
			ID=1151312,
			SkillID=1151312,
			SkillLevel=1,
		},
	},
	[1151321] = { 
		[1] = { 
			ID=1151321,
			SkillID=1151321,
			SkillLevel=1,
		},
	},
	[1151322] = { 
		[1] = { 
			ID=1151322,
			SkillID=1151322,
			SkillLevel=1,
		},
	},
	[1151331] = { 
		[1] = { 
			ID=1151331,
			SkillID=1151331,
			SkillLevel=1,
		},
	},
	[1151332] = { 
		[1] = { 
			ID=1151332,
			SkillID=1151332,
			SkillLevel=1,
		},
	},
	[1151341] = { 
		[1] = { 
			ID=1151341,
			SkillID=1151341,
			SkillLevel=1,
		},
	},
	[1151342] = { 
		[1] = { 
			ID=1151342,
			SkillID=1151342,
			SkillLevel=1,
		},
	},
	[1151351] = { 
		[1] = { 
			ID=1151351,
			SkillID=1151351,
			SkillLevel=1,
		},
	},
	[1151352] = { 
		[1] = { 
			ID=1151352,
			SkillID=1151352,
			SkillLevel=1,
		},
	},
	[1151461] = { 
		[1] = { 
			ID=1151461,
			SkillID=1151461,
			SkillLevel=1,
		},
	},
	[1151462] = { 
		[1] = { 
			ID=1151462,
			SkillID=1151462,
			SkillLevel=1,
		},
	},
	[1151481] = { 
		[1] = { 
			ID=1151481,
			SkillID=1151481,
			SkillLevel=1,
		},
	},
	[1151482] = { 
		[1] = { 
			ID=1151482,
			SkillID=1151482,
			SkillLevel=1,
		},
	},
	[1151491] = { 
		[1] = { 
			ID=1151491,
			SkillID=1151491,
			SkillLevel=1,
		},
	},
	[1151492] = { 
		[1] = { 
			ID=1151492,
			SkillID=1151492,
			SkillLevel=1,
		},
	},
	[1151501] = { 
		[1] = { 
			ID=1151501,
			SkillID=1151501,
			SkillLevel=1,
		},
	},
	[1151502] = { 
		[1] = { 
			ID=1151502,
			SkillID=1151502,
			SkillLevel=1,
		},
	},
	[1151511] = { 
		[1] = { 
			ID=1151511,
			SkillID=1151511,
			SkillLevel=1,
		},
	},
	[1151521] = { 
		[1] = { 
			ID=1151521,
			SkillID=1151521,
			SkillLevel=1,
		},
	},
	[1151522] = { 
		[1] = { 
			ID=1151522,
			SkillID=1151522,
			SkillLevel=1,
		},
	},
	[1151531] = { 
		[1] = { 
			ID=1151531,
			SkillID=1151531,
			SkillLevel=1,
		},
	},
	[1151532] = { 
		[1] = { 
			ID=1151532,
			SkillID=1151532,
			SkillLevel=1,
		},
	},
	[1151541] = { 
		[1] = { 
			ID=1151541,
			SkillID=1151541,
			SkillLevel=1,
		},
	},
	[1151542] = { 
		[1] = { 
			ID=1151542,
			SkillID=1151542,
			SkillLevel=1,
		},
	},
	[1151561] = { 
		[1] = { 
			ID=1151561,
			SkillID=1151561,
			SkillLevel=1,
		},
	},
	[1151562] = { 
		[1] = { 
			ID=1151562,
			SkillID=1151562,
			SkillLevel=1,
		},
	},
	[1151571] = { 
		[1] = { 
			ID=1151571,
			SkillID=1151571,
			SkillLevel=1,
		},
	},
	[1151572] = { 
		[1] = { 
			ID=1151572,
			SkillID=1151572,
			SkillLevel=1,
		},
	},
	[1151581] = { 
		[1] = { 
			ID=1151581,
			SkillID=1151581,
			SkillLevel=1,
		},
	},
	[1151582] = { 
		[1] = { 
			ID=1151582,
			SkillID=1151582,
			SkillLevel=1,
		},
	},
	[1151591] = { 
		[1] = { 
			ID=1151591,
			SkillID=1151591,
			SkillLevel=1,
		},
	},
	[1151592] = { 
		[1] = { 
			ID=1151592,
			SkillID=1151592,
			SkillLevel=1,
		},
	},
	[1151601] = { 
		[1] = { 
			ID=1151601,
			SkillID=1151601,
			SkillLevel=1,
		},
	},
	[1151602] = { 
		[1] = { 
			ID=1151602,
			SkillID=1151602,
			SkillLevel=1,
		},
	},
	[1151611] = { 
		[1] = { 
			ID=1151611,
			SkillID=1151611,
			SkillLevel=1,
		},
	},
	[1151612] = { 
		[1] = { 
			ID=1151612,
			SkillID=1151612,
			SkillLevel=1,
		},
	},
	[1151621] = { 
		[1] = { 
			ID=1151621,
			SkillID=1151621,
			SkillLevel=1,
		},
	},
	[1151622] = { 
		[1] = { 
			ID=1151622,
			SkillID=1151622,
			SkillLevel=1,
		},
	},
	[1151631] = { 
		[1] = { 
			ID=1151631,
			SkillID=1151631,
			SkillLevel=1,
		},
	},
	[1151632] = { 
		[1] = { 
			ID=1151632,
			SkillID=1151632,
			SkillLevel=1,
		},
	},
	[1151641] = { 
		[1] = { 
			ID=1151641,
			SkillID=1151641,
			SkillLevel=1,
		},
	},
	[1151642] = { 
		[1] = { 
			ID=1151642,
			SkillID=1151642,
			SkillLevel=1,
		},
	},
	[1152311] = { 
		[1] = { 
			ID=1152311,
			SkillID=1152311,
			SkillLevel=1,
		},
	},
	[1152312] = { 
		[1] = { 
			ID=1152312,
			SkillID=1152312,
			SkillLevel=1,
		},
	},
	[1152321] = { 
		[1] = { 
			ID=1152321,
			SkillID=1152321,
			SkillLevel=1,
		},
	},
	[1152322] = { 
		[1] = { 
			ID=1152322,
			SkillID=1152322,
			SkillLevel=1,
		},
	},
	[1152331] = { 
		[1] = { 
			ID=1152331,
			SkillID=1152331,
			SkillLevel=1,
		},
	},
	[1152332] = { 
		[1] = { 
			ID=1152332,
			SkillID=1152332,
			SkillLevel=1,
		},
	},
	[1152341] = { 
		[1] = { 
			ID=1152341,
			SkillID=1152341,
			SkillLevel=1,
		},
	},
	[1152342] = { 
		[1] = { 
			ID=1152342,
			SkillID=1152342,
			SkillLevel=1,
		},
	},
	[1152351] = { 
		[1] = { 
			ID=1152351,
			SkillID=1152351,
			SkillLevel=1,
		},
	},
	[1152352] = { 
		[1] = { 
			ID=1152352,
			SkillID=1152352,
			SkillLevel=1,
		},
	},
	[1152371] = { 
		[1] = { 
			ID=1152371,
			SkillID=1152371,
			SkillLevel=1,
		},
	},
	[1152372] = { 
		[1] = { 
			ID=1152372,
			SkillID=1152372,
			SkillLevel=1,
		},
	},
	[1152381] = { 
		[1] = { 
			ID=1152381,
			SkillID=1152381,
			SkillLevel=1,
		},
	},
	[1152382] = { 
		[1] = { 
			ID=1152382,
			SkillID=1152382,
			SkillLevel=1,
		},
	},
	[1152391] = { 
		[1] = { 
			ID=1152391,
			SkillID=1152391,
			SkillLevel=1,
		},
	},
	[1152392] = { 
		[1] = { 
			ID=1152392,
			SkillID=1152392,
			SkillLevel=1,
		},
	},
	[1152401] = { 
		[1] = { 
			ID=1152401,
			SkillID=1152401,
			SkillLevel=1,
		},
	},
	[1152402] = { 
		[1] = { 
			ID=1152402,
			SkillID=1152402,
			SkillLevel=1,
		},
	},
	[1152411] = { 
		[1] = { 
			ID=1152411,
			SkillID=1152411,
			SkillLevel=1,
		},
	},
	[1152412] = { 
		[1] = { 
			ID=1152412,
			SkillID=1152412,
			SkillLevel=1,
		},
	},
	[1152721] = { 
		[1] = { 
			ID=1152721,
			SkillID=1152721,
			SkillLevel=1,
		},
	},
	[1152722] = { 
		[1] = { 
			ID=1152722,
			SkillID=1152722,
			SkillLevel=1,
		},
	},
	[1152731] = { 
		[1] = { 
			ID=1152731,
			SkillID=1152731,
			SkillLevel=1,
		},
	},
	[1152732] = { 
		[1] = { 
			ID=1152732,
			SkillID=1152732,
			SkillLevel=1,
		},
	},
	[1152741] = { 
		[1] = { 
			ID=1152741,
			SkillID=1152741,
			SkillLevel=1,
		},
	},
	[1152742] = { 
		[1] = { 
			ID=1152742,
			SkillID=1152742,
			SkillLevel=1,
		},
	},
	[1152751] = { 
		[1] = { 
			ID=1152751,
			SkillID=1152751,
			SkillLevel=1,
		},
	},
	[1152752] = { 
		[1] = { 
			ID=1152752,
			SkillID=1152752,
			SkillLevel=1,
		},
	},
	[1152761] = { 
		[1] = { 
			ID=1152761,
			SkillID=1152761,
			SkillLevel=1,
		},
	},
	[1152762] = { 
		[1] = { 
			ID=1152762,
			SkillID=1152762,
			SkillLevel=1,
		},
	},
	[1153721] = { 
		[1] = { 
			ID=1153721,
			SkillID=1153721,
			SkillLevel=1,
		},
	},
	[1153722] = { 
		[1] = { 
			ID=1153722,
			SkillID=1153722,
			SkillLevel=1,
		},
	},
	[1153731] = { 
		[1] = { 
			ID=1153731,
			SkillID=1153731,
			SkillLevel=1,
		},
	},
	[1153732] = { 
		[1] = { 
			ID=1153732,
			SkillID=1153732,
			SkillLevel=1,
		},
	},
	[1153741] = { 
		[1] = { 
			ID=1153741,
			SkillID=1153741,
			SkillLevel=1,
		},
	},
	[1153742] = { 
		[1] = { 
			ID=1153742,
			SkillID=1153742,
			SkillLevel=1,
		},
	},
	[1153751] = { 
		[1] = { 
			ID=1153751,
			SkillID=1153751,
			SkillLevel=1,
		},
	},
	[1153752] = { 
		[1] = { 
			ID=1153752,
			SkillID=1153752,
			SkillLevel=1,
		},
	},
	[1153761] = { 
		[1] = { 
			ID=1153761,
			SkillID=1153761,
			SkillLevel=1,
		},
	},
	[1153762] = { 
		[1] = { 
			ID=1153762,
			SkillID=1153762,
			SkillLevel=1,
		},
	},
	[1153771] = { 
		[1] = { 
			ID=1153771,
			SkillID=1153771,
			SkillLevel=1,
		},
	},
	[1153772] = { 
		[1] = { 
			ID=1153772,
			SkillID=1153772,
			SkillLevel=1,
		},
	},
	[1153781] = { 
		[1] = { 
			ID=1153781,
			SkillID=1153781,
			SkillLevel=1,
		},
	},
	[1153782] = { 
		[1] = { 
			ID=1153782,
			SkillID=1153782,
			SkillLevel=1,
		},
	},
	[1153791] = { 
		[1] = { 
			ID=1153791,
			SkillID=1153791,
			SkillLevel=1,
		},
	},
	[1153792] = { 
		[1] = { 
			ID=1153792,
			SkillID=1153792,
			SkillLevel=1,
		},
	},
	[1153801] = { 
		[1] = { 
			ID=1153801,
			SkillID=1153801,
			SkillLevel=1,
		},
	},
	[1153802] = { 
		[1] = { 
			ID=1153802,
			SkillID=1153802,
			SkillLevel=1,
		},
	},
	[1153811] = { 
		[1] = { 
			ID=1153811,
			SkillID=1153811,
			SkillLevel=1,
		},
	},
	[1153812] = { 
		[1] = { 
			ID=1153812,
			SkillID=1153812,
			SkillLevel=1,
		},
	},
	[1153901] = { 
		[1] = { 
			ID=1153901,
			SkillID=1153901,
			SkillLevel=1,
		},
	},
	[1153902] = { 
		[1] = { 
			ID=1153902,
			SkillID=1153902,
			SkillLevel=1,
		},
	},
	[1153911] = { 
		[1] = { 
			ID=1153911,
			SkillID=1153911,
			SkillLevel=1,
		},
	},
	[1153912] = { 
		[1] = { 
			ID=1153912,
			SkillID=1153912,
			SkillLevel=1,
		},
	},
	[1153921] = { 
		[1] = { 
			ID=1153921,
			SkillID=1153921,
			SkillLevel=1,
		},
	},
	[1153922] = { 
		[1] = { 
			ID=1153922,
			SkillID=1153922,
			SkillLevel=1,
		},
	},
	[1153931] = { 
		[1] = { 
			ID=1153931,
			SkillID=1153931,
			SkillLevel=1,
		},
	},
	[1153932] = { 
		[1] = { 
			ID=1153932,
			SkillID=1153932,
			SkillLevel=1,
		},
	},
	[1153941] = { 
		[1] = { 
			ID=1153941,
			SkillID=1153941,
			SkillLevel=1,
		},
	},
	[1153942] = { 
		[1] = { 
			ID=1153942,
			SkillID=1153942,
			SkillLevel=1,
		},
	},
	[1153951] = { 
		[1] = { 
			ID=1153951,
			SkillID=1153951,
			SkillLevel=1,
		},
	},
	[1153952] = { 
		[1] = { 
			ID=1153952,
			SkillID=1153952,
			SkillLevel=1,
		},
	},
	[1153961] = { 
		[1] = { 
			ID=1153961,
			SkillID=1153961,
			SkillLevel=1,
		},
	},
	[1153962] = { 
		[1] = { 
			ID=1153962,
			SkillID=1153962,
			SkillLevel=1,
		},
	},
	[1153971] = { 
		[1] = { 
			ID=1153971,
			SkillID=1153971,
			SkillLevel=1,
		},
	},
	[1153972] = { 
		[1] = { 
			ID=1153972,
			SkillID=1153972,
			SkillLevel=1,
		},
	},
	[1153981] = { 
		[1] = { 
			ID=1153981,
			SkillID=1153981,
			SkillLevel=1,
		},
	},
	[1153982] = { 
		[1] = { 
			ID=1153982,
			SkillID=1153982,
			SkillLevel=1,
		},
	},
	[1153991] = { 
		[1] = { 
			ID=1153991,
			SkillID=1153991,
			SkillLevel=1,
		},
	},
	[1153992] = { 
		[1] = { 
			ID=1153992,
			SkillID=1153992,
			SkillLevel=1,
		},
	},
	[1154001] = { 
		[1] = { 
			ID=1154001,
			SkillID=1154001,
			SkillLevel=1,
		},
	},
	[1154002] = { 
		[1] = { 
			ID=1154002,
			SkillID=1154002,
			SkillLevel=1,
		},
	},
	[1154011] = { 
		[1] = { 
			ID=1154011,
			SkillID=1154011,
			SkillLevel=1,
		},
	},
	[1154012] = { 
		[1] = { 
			ID=1154012,
			SkillID=1154012,
			SkillLevel=1,
		},
	},
	[1154021] = { 
		[1] = { 
			ID=1154021,
			SkillID=1154021,
			SkillLevel=1,
		},
	},
	[1154022] = { 
		[1] = { 
			ID=1154022,
			SkillID=1154022,
			SkillLevel=1,
		},
	},
	[1154031] = { 
		[1] = { 
			ID=1154031,
			SkillID=1154031,
			SkillLevel=1,
		},
	},
	[1154032] = { 
		[1] = { 
			ID=1154032,
			SkillID=1154032,
			SkillLevel=1,
		},
	},
	[1154291] = { 
		[1] = { 
			ID=1154291,
			SkillID=1154291,
			SkillLevel=1,
		},
	},
	[1154292] = { 
		[1] = { 
			ID=1154292,
			SkillID=1154292,
			SkillLevel=1,
		},
	},
	[1154301] = { 
		[1] = { 
			ID=1154301,
			SkillID=1154301,
			SkillLevel=1,
		},
	},
	[1154302] = { 
		[1] = { 
			ID=1154302,
			SkillID=1154302,
			SkillLevel=1,
		},
	},
	[1154311] = { 
		[1] = { 
			ID=1154311,
			SkillID=1154311,
			SkillLevel=1,
		},
	},
	[1154312] = { 
		[1] = { 
			ID=1154312,
			SkillID=1154312,
			SkillLevel=1,
		},
	},
	[1154321] = { 
		[1] = { 
			ID=1154321,
			SkillID=1154321,
			SkillLevel=1,
		},
	},
	[1154322] = { 
		[1] = { 
			ID=1154322,
			SkillID=1154322,
			SkillLevel=1,
		},
	},
	[1154331] = { 
		[1] = { 
			ID=1154331,
			SkillID=1154331,
			SkillLevel=1,
		},
	},
	[1154332] = { 
		[1] = { 
			ID=1154332,
			SkillID=1154332,
			SkillLevel=1,
		},
	},
	[1154341] = { 
		[1] = { 
			ID=1154341,
			SkillID=1154341,
			SkillLevel=1,
		},
	},
	[1154342] = { 
		[1] = { 
			ID=1154342,
			SkillID=1154342,
			SkillLevel=1,
		},
	},
	[1154351] = { 
		[1] = { 
			ID=1154351,
			SkillID=1154351,
			SkillLevel=1,
		},
	},
	[1154352] = { 
		[1] = { 
			ID=1154352,
			SkillID=1154352,
			SkillLevel=1,
		},
	},
	[1154361] = { 
		[1] = { 
			ID=1154361,
			SkillID=1154361,
			SkillLevel=1,
		},
	},
	[1154362] = { 
		[1] = { 
			ID=1154362,
			SkillID=1154362,
			SkillLevel=1,
		},
	},
	[1154371] = { 
		[1] = { 
			ID=1154371,
			SkillID=1154371,
			SkillLevel=1,
		},
	},
	[1154372] = { 
		[1] = { 
			ID=1154372,
			SkillID=1154372,
			SkillLevel=1,
		},
	},
	[1154381] = { 
		[1] = { 
			ID=1154381,
			SkillID=1154381,
			SkillLevel=1,
		},
	},
	[1154382] = { 
		[1] = { 
			ID=1154382,
			SkillID=1154382,
			SkillLevel=1,
		},
	},
	[1154391] = { 
		[1] = { 
			ID=1154391,
			SkillID=1154391,
			SkillLevel=1,
		},
	},
	[1154392] = { 
		[1] = { 
			ID=1154392,
			SkillID=1154392,
			SkillLevel=1,
		},
	},
	[1154401] = { 
		[1] = { 
			ID=1154401,
			SkillID=1154401,
			SkillLevel=1,
		},
	},
	[1154402] = { 
		[1] = { 
			ID=1154402,
			SkillID=1154402,
			SkillLevel=1,
		},
	},
	[1154411] = { 
		[1] = { 
			ID=1154411,
			SkillID=1154411,
			SkillLevel=1,
		},
	},
	[1154412] = { 
		[1] = { 
			ID=1154412,
			SkillID=1154412,
			SkillLevel=1,
		},
	},
	[1154421] = { 
		[1] = { 
			ID=1154421,
			SkillID=1154421,
			SkillLevel=1,
		},
	},
	[1154422] = { 
		[1] = { 
			ID=1154422,
			SkillID=1154422,
			SkillLevel=1,
		},
	},
	[1154441] = { 
		[1] = { 
			ID=1154441,
			SkillID=1154441,
			SkillLevel=1,
		},
	},
	[1154442] = { 
		[1] = { 
			ID=1154442,
			SkillID=1154442,
			SkillLevel=1,
		},
	},
	[1154451] = { 
		[1] = { 
			ID=1154451,
			SkillID=1154451,
			SkillLevel=1,
		},
	},
	[1154452] = { 
		[1] = { 
			ID=1154452,
			SkillID=1154452,
			SkillLevel=1,
		},
	},
	[1154461] = { 
		[1] = { 
			ID=1154461,
			SkillID=1154461,
			SkillLevel=1,
		},
	},
	[1154462] = { 
		[1] = { 
			ID=1154462,
			SkillID=1154462,
			SkillLevel=1,
		},
	},
	[1154471] = { 
		[1] = { 
			ID=1154471,
			SkillID=1154471,
			SkillLevel=1,
		},
	},
	[1154472] = { 
		[1] = { 
			ID=1154472,
			SkillID=1154472,
			SkillLevel=1,
		},
	},
	[1154481] = { 
		[1] = { 
			ID=1154481,
			SkillID=1154481,
			SkillLevel=1,
		},
	},
	[1154482] = { 
		[1] = { 
			ID=1154482,
			SkillID=1154482,
			SkillLevel=1,
		},
	},
	[1154491] = { 
		[1] = { 
			ID=1154491,
			SkillID=1154491,
			SkillLevel=1,
		},
	},
	[1154492] = { 
		[1] = { 
			ID=1154492,
			SkillID=1154492,
			SkillLevel=1,
		},
	},
	[1155521] = { 
		[1] = { 
			ID=1155521,
			SkillID=1155521,
			SkillLevel=1,
		},
	},
	[1155531] = { 
		[1] = { 
			ID=1155531,
			SkillID=1155531,
			SkillLevel=1,
		},
	},
	[1155532] = { 
		[1] = { 
			ID=1155532,
			SkillID=1155532,
			SkillLevel=1,
		},
	},
	[1155551] = { 
		[1] = { 
			ID=1155551,
			SkillID=1155551,
			SkillLevel=1,
		},
	},
	[1155552] = { 
		[1] = { 
			ID=1155552,
			SkillID=1155552,
			SkillLevel=1,
		},
	},
	[1155561] = { 
		[1] = { 
			ID=1155561,
			SkillID=1155561,
			SkillLevel=1,
		},
	},
	[1155562] = { 
		[1] = { 
			ID=1155562,
			SkillID=1155562,
			SkillLevel=1,
		},
	},
	[1155571] = { 
		[1] = { 
			ID=1155571,
			SkillID=1155571,
			SkillLevel=1,
		},
	},
	[1155572] = { 
		[1] = { 
			ID=1155572,
			SkillID=1155572,
			SkillLevel=1,
		},
	},
	[1155581] = { 
		[1] = { 
			ID=1155581,
			SkillID=1155581,
			SkillLevel=1,
		},
	},
	[1155582] = { 
		[1] = { 
			ID=1155582,
			SkillID=1155582,
			SkillLevel=1,
		},
	},
	[1155591] = { 
		[1] = { 
			ID=1155591,
			SkillID=1155591,
			SkillLevel=1,
		},
	},
	[1155592] = { 
		[1] = { 
			ID=1155592,
			SkillID=1155592,
			SkillLevel=1,
		},
	},
	[1156051] = { 
		[1] = { 
			ID=1156051,
			SkillID=1156051,
			SkillLevel=1,
		},
	},
	[1156052] = { 
		[1] = { 
			ID=1156052,
			SkillID=1156052,
			SkillLevel=1,
		},
	},
	[1156071] = { 
		[1] = { 
			ID=1156071,
			SkillID=1156071,
			SkillLevel=1,
		},
	},
	[1156072] = { 
		[1] = { 
			ID=1156072,
			SkillID=1156072,
			SkillLevel=1,
		},
	},
	[1156111] = { 
		[1] = { 
			ID=1156111,
			SkillID=1156111,
			SkillLevel=1,
		},
	},
	[1156112] = { 
		[1] = { 
			ID=1156112,
			SkillID=1156112,
			SkillLevel=1,
		},
	},
	[1156121] = { 
		[1] = { 
			ID=1156121,
			SkillID=1156121,
			SkillLevel=1,
		},
	},
	[1156122] = { 
		[1] = { 
			ID=1156122,
			SkillID=1156122,
			SkillLevel=1,
		},
	},
	[1156141] = { 
		[1] = { 
			ID=1156141,
			SkillID=1156141,
			SkillLevel=1,
		},
	},
	[1156142] = { 
		[1] = { 
			ID=1156142,
			SkillID=1156142,
			SkillLevel=1,
		},
	},
	[1156151] = { 
		[1] = { 
			ID=1156151,
			SkillID=1156151,
			SkillLevel=1,
		},
	},
	[1156152] = { 
		[1] = { 
			ID=1156152,
			SkillID=1156152,
			SkillLevel=1,
		},
	},
	[1156161] = { 
		[1] = { 
			ID=1156161,
			SkillID=1156161,
			SkillLevel=1,
		},
	},
	[1156162] = { 
		[1] = { 
			ID=1156162,
			SkillID=1156162,
			SkillLevel=1,
		},
	},
	[1156171] = { 
		[1] = { 
			ID=1156171,
			SkillID=1156171,
			SkillLevel=1,
		},
	},
	[1156172] = { 
		[1] = { 
			ID=1156172,
			SkillID=1156172,
			SkillLevel=1,
		},
	},
	[1156181] = { 
		[1] = { 
			ID=1156181,
			SkillID=1156181,
			SkillLevel=1,
		},
	},
	[1156182] = { 
		[1] = { 
			ID=1156182,
			SkillID=1156182,
			SkillLevel=1,
		},
	},
	[1156191] = { 
		[1] = { 
			ID=1156191,
			SkillID=1156191,
			SkillLevel=1,
		},
	},
	[1156192] = { 
		[1] = { 
			ID=1156192,
			SkillID=1156192,
			SkillLevel=1,
		},
	},
	[1156201] = { 
		[1] = { 
			ID=1156201,
			SkillID=1156201,
			SkillLevel=1,
		},
	},
	[1156202] = { 
		[1] = { 
			ID=1156202,
			SkillID=1156202,
			SkillLevel=1,
		},
	},
	[1156211] = { 
		[1] = { 
			ID=1156211,
			SkillID=1156211,
			SkillLevel=1,
		},
	},
	[1156212] = { 
		[1] = { 
			ID=1156212,
			SkillID=1156212,
			SkillLevel=1,
		},
	},
	[1156221] = { 
		[1] = { 
			ID=1156221,
			SkillID=1156221,
			SkillLevel=1,
		},
	},
	[1156222] = { 
		[1] = { 
			ID=1156222,
			SkillID=1156222,
			SkillLevel=1,
		},
	},
	[1156231] = { 
		[1] = { 
			ID=1156231,
			SkillID=1156231,
			SkillLevel=1,
		},
	},
	[1156232] = { 
		[1] = { 
			ID=1156232,
			SkillID=1156232,
			SkillLevel=1,
		},
	},
	[1156241] = { 
		[1] = { 
			ID=1156241,
			SkillID=1156241,
			SkillLevel=1,
		},
	},
	[1156242] = { 
		[1] = { 
			ID=1156242,
			SkillID=1156242,
			SkillLevel=1,
		},
	},
	[1156251] = { 
		[1] = { 
			ID=1156251,
			SkillID=1156251,
			SkillLevel=1,
		},
	},
	[1156252] = { 
		[1] = { 
			ID=1156252,
			SkillID=1156252,
			SkillLevel=1,
		},
	},
	[1157631] = { 
		[1] = { 
			ID=1157631,
			SkillID=1157631,
			SkillLevel=1,
		},
	},
	[1158061] = { 
		[1] = { 
			ID=1158061,
			SkillID=1158061,
			SkillLevel=1,
		},
	},
	[1158062] = { 
		[1] = { 
			ID=1158062,
			SkillID=1158062,
			SkillLevel=1,
		},
	},
	[1158071] = { 
		[1] = { 
			ID=1158071,
			SkillID=1158071,
			SkillLevel=1,
		},
	},
	[1158073] = { 
		[1] = { 
			ID=1158073,
			SkillID=1158073,
			SkillLevel=1,
		},
	},
	[1158081] = { 
		[1] = { 
			ID=1158081,
			SkillID=1158081,
			SkillLevel=1,
		},
	},
	[1158082] = { 
		[1] = { 
			ID=1158082,
			SkillID=1158082,
			SkillLevel=1,
		},
	},
	[1158091] = { 
		[1] = { 
			ID=1158091,
			SkillID=1158091,
			SkillLevel=1,
		},
	},
	[1158092] = { 
		[1] = { 
			ID=1158092,
			SkillID=1158092,
			SkillLevel=1,
		},
	},
	[1158101] = { 
		[1] = { 
			ID=1158101,
			SkillID=1158101,
			SkillLevel=1,
		},
	},
	[1158102] = { 
		[1] = { 
			ID=1158102,
			SkillID=1158102,
			SkillLevel=1,
		},
	},
	[1158111] = { 
		[1] = { 
			ID=1158111,
			SkillID=1158111,
			SkillLevel=1,
		},
	},
	[1158112] = { 
		[1] = { 
			ID=1158112,
			SkillID=1158112,
			SkillLevel=1,
		},
	},
	[1158121] = { 
		[1] = { 
			ID=1158121,
			SkillID=1158121,
			SkillLevel=1,
		},
	},
	[1158122] = { 
		[1] = { 
			ID=1158122,
			SkillID=1158122,
			SkillLevel=1,
		},
	},
	[1158131] = { 
		[1] = { 
			ID=1158131,
			SkillID=1158131,
			SkillLevel=1,
		},
	},
	[1158132] = { 
		[1] = { 
			ID=1158132,
			SkillID=1158132,
			SkillLevel=1,
		},
	},
	[1158141] = { 
		[1] = { 
			ID=1158141,
			SkillID=1158141,
			SkillLevel=1,
		},
	},
	[1158142] = { 
		[1] = { 
			ID=1158142,
			SkillID=1158142,
			SkillLevel=1,
		},
	},
	[1158151] = { 
		[1] = { 
			ID=1158151,
			SkillID=1158151,
			SkillLevel=1,
		},
	},
	[1158152] = { 
		[1] = { 
			ID=1158152,
			SkillID=1158152,
			SkillLevel=1,
		},
	},
	[1158161] = { 
		[1] = { 
			ID=1158161,
			SkillID=1158161,
			SkillLevel=1,
		},
	},
	[1158162] = { 
		[1] = { 
			ID=1158162,
			SkillID=1158162,
			SkillLevel=1,
		},
	},
	[1158171] = { 
		[1] = { 
			ID=1158171,
			SkillID=1158171,
			SkillLevel=1,
		},
	},
	[1158172] = { 
		[1] = { 
			ID=1158172,
			SkillID=1158172,
			SkillLevel=1,
		},
	},
	[1158181] = { 
		[1] = { 
			ID=1158181,
			SkillID=1158181,
			SkillLevel=1,
		},
	},
	[1158182] = { 
		[1] = { 
			ID=1158182,
			SkillID=1158182,
			SkillLevel=1,
		},
	},
	[1158183] = { 
		[1] = { 
			ID=1158183,
			SkillID=1158183,
			SkillLevel=1,
		},
	},
	[1158191] = { 
		[1] = { 
			ID=1158191,
			SkillID=1158191,
			SkillLevel=1,
		},
	},
	[1158192] = { 
		[1] = { 
			ID=1158192,
			SkillID=1158192,
			SkillLevel=1,
		},
	},
	[1158201] = { 
		[1] = { 
			ID=1158201,
			SkillID=1158201,
			SkillLevel=1,
		},
	},
	[1158202] = { 
		[1] = { 
			ID=1158202,
			SkillID=1158202,
			SkillLevel=1,
		},
	},
	[1158211] = { 
		[1] = { 
			ID=1158211,
			SkillID=1158211,
			SkillLevel=1,
		},
	},
	[1164031] = { 
		[1] = { 
			ID=1164031,
			SkillID=1164031,
			SkillLevel=1,
		},
	},
	[1164032] = { 
		[1] = { 
			ID=1164032,
			SkillID=1164032,
			SkillLevel=1,
		},
	},
	[1200031] = { 
		[1] = { 
			ID=1200031,
			SkillID=1200031,
			SkillLevel=1,
		},
	},
	[1200091] = { 
		[1] = { 
			ID=1200091,
			SkillID=1200091,
			SkillLevel=1,
		},
	},
	[1200101] = { 
		[1] = { 
			ID=1200101,
			SkillID=1200101,
			SkillLevel=1,
		},
	},
	[1200121] = { 
		[1] = { 
			ID=1200121,
			SkillID=1200121,
			SkillLevel=1,
		},
	},
	[1200131] = { 
		[1] = { 
			ID=1200131,
			SkillID=1200131,
			SkillLevel=1,
		},
	},
	[1200161] = { 
		[1] = { 
			ID=1200161,
			SkillID=1200161,
			SkillLevel=1,
		},
	},
	[1200162] = { 
		[1] = { 
			ID=1200162,
			SkillID=1200162,
			SkillLevel=1,
		},
	},
	[1203661] = { 
		[1] = { 
			ID=1203661,
			SkillID=1203661,
			SkillLevel=1,
		},
	},
	[1203662] = { 
		[1] = { 
			ID=1203662,
			SkillID=1203662,
			SkillLevel=1,
		},
	},
	[1210511] = { 
		[1] = { 
			ID=1210511,
			SkillID=1210511,
			SkillLevel=1,
		},
	},
	[1210512] = { 
		[1] = { 
			ID=1210512,
			SkillID=1210512,
			SkillLevel=1,
		},
	},
	[1210561] = { 
		[1] = { 
			ID=1210561,
			SkillID=1210561,
			SkillLevel=1,
		},
	},
	[1210562] = { 
		[1] = { 
			ID=1210562,
			SkillID=1210562,
			SkillLevel=1,
		},
	},
	[1210601] = { 
		[1] = { 
			ID=1210601,
			SkillID=1210601,
			SkillLevel=1,
		},
	},
	[1210602] = { 
		[1] = { 
			ID=1210602,
			SkillID=1210602,
			SkillLevel=1,
		},
	},
	[1211061] = { 
		[1] = { 
			ID=1211061,
			SkillID=1211061,
			SkillLevel=1,
		},
	},
	[1211062] = { 
		[1] = { 
			ID=1211062,
			SkillID=1211062,
			SkillLevel=1,
		},
	},
	[1215011] = { 
		[1] = { 
			ID=1215011,
			SkillID=1215011,
			SkillLevel=1,
		},
	},
	[1215012] = { 
		[1] = { 
			ID=1215012,
			SkillID=1215012,
			SkillLevel=1,
		},
	},
	[1240051] = { 
		[1] = { 
			ID=1240051,
			SkillID=1240051,
			SkillLevel=1,
		},
	},
	[1240052] = { 
		[1] = { 
			ID=1240052,
			SkillID=1240052,
			SkillLevel=1,
		},
	},
	[1250051] = { 
		[1] = { 
			ID=1250051,
			SkillID=1250051,
			SkillLevel=1,
		},
	},
	[1250061] = { 
		[1] = { 
			ID=1250061,
			SkillID=1250061,
			SkillLevel=1,
		},
	},
	[1250062] = { 
		[1] = { 
			ID=1250062,
			SkillID=1250062,
			SkillLevel=1,
		},
	},
	[1250141] = { 
		[1] = { 
			ID=1250141,
			SkillID=1250141,
			SkillLevel=1,
		},
	},
	[1250142] = { 
		[1] = { 
			ID=1250142,
			SkillID=1250142,
			SkillLevel=1,
		},
	},
	[1250161] = { 
		[1] = { 
			ID=1250161,
			SkillID=1250161,
			SkillLevel=1,
		},
	},
	[1250171] = { 
		[1] = { 
			ID=1250171,
			SkillID=1250171,
			SkillLevel=1,
		},
	},
	[1250172] = { 
		[1] = { 
			ID=1250172,
			SkillID=1250172,
			SkillLevel=1,
		},
	},
	[1250191] = { 
		[1] = { 
			ID=1250191,
			SkillID=1250191,
			SkillLevel=1,
		},
	},
	[1250201] = { 
		[1] = { 
			ID=1250201,
			SkillID=1250201,
			SkillLevel=1,
		},
	},
	[1250211] = { 
		[1] = { 
			ID=1250211,
			SkillID=1250211,
			SkillLevel=1,
		},
	},
	[1250212] = { 
		[1] = { 
			ID=1250212,
			SkillID=1250212,
			SkillLevel=1,
		},
	},
	[1250241] = { 
		[1] = { 
			ID=1250241,
			SkillID=1250241,
			SkillLevel=1,
		},
	},
	[1250271] = { 
		[1] = { 
			ID=1250271,
			SkillID=1250271,
			SkillLevel=1,
		},
	},
	[1250272] = { 
		[1] = { 
			ID=1250272,
			SkillID=1250272,
			SkillLevel=1,
		},
	},
	[1250301] = { 
		[1] = { 
			ID=1250301,
			SkillID=1250301,
			SkillLevel=1,
		},
	},
	[1250302] = { 
		[1] = { 
			ID=1250302,
			SkillID=1250302,
			SkillLevel=1,
		},
	},
	[1250351] = { 
		[1] = { 
			ID=1250351,
			SkillID=1250351,
			SkillLevel=1,
		},
	},
	[1250721] = { 
		[1] = { 
			ID=1250721,
			SkillID=1250721,
			SkillLevel=1,
		},
	},
	[1250722] = { 
		[1] = { 
			ID=1250722,
			SkillID=1250722,
			SkillLevel=1,
		},
	},
	[1250731] = { 
		[1] = { 
			ID=1250731,
			SkillID=1250731,
			SkillLevel=1,
		},
	},
	[1250732] = { 
		[1] = { 
			ID=1250732,
			SkillID=1250732,
			SkillLevel=1,
		},
	},
	[1250761] = { 
		[1] = { 
			ID=1250761,
			SkillID=1250761,
			SkillLevel=1,
		},
	},
	[1250762] = { 
		[1] = { 
			ID=1250762,
			SkillID=1250762,
			SkillLevel=1,
		},
	},
	[1250771] = { 
		[1] = { 
			ID=1250771,
			SkillID=1250771,
			SkillLevel=1,
		},
	},
	[1250772] = { 
		[1] = { 
			ID=1250772,
			SkillID=1250772,
			SkillLevel=1,
		},
	},
	[1250781] = { 
		[1] = { 
			ID=1250781,
			SkillID=1250781,
			SkillLevel=1,
		},
	},
	[1250782] = { 
		[1] = { 
			ID=1250782,
			SkillID=1250782,
			SkillLevel=1,
		},
	},
	[1250801] = { 
		[1] = { 
			ID=1250801,
			SkillID=1250801,
			SkillLevel=1,
		},
	},
	[1250802] = { 
		[1] = { 
			ID=1250802,
			SkillID=1250802,
			SkillLevel=1,
		},
	},
	[1251231] = { 
		[1] = { 
			ID=1251231,
			SkillID=1251231,
			SkillLevel=1,
		},
	},
	[1251232] = { 
		[1] = { 
			ID=1251232,
			SkillID=1251232,
			SkillLevel=1,
		},
	},
	[1251251] = { 
		[1] = { 
			ID=1251251,
			SkillID=1251251,
			SkillLevel=1,
		},
	},
	[1251252] = { 
		[1] = { 
			ID=1251252,
			SkillID=1251252,
			SkillLevel=1,
		},
	},
	[1251291] = { 
		[1] = { 
			ID=1251291,
			SkillID=1251291,
			SkillLevel=1,
		},
	},
	[1251292] = { 
		[1] = { 
			ID=1251292,
			SkillID=1251292,
			SkillLevel=1,
		},
	},
	[1251301] = { 
		[1] = { 
			ID=1251301,
			SkillID=1251301,
			SkillLevel=1,
		},
	},
	[1251302] = { 
		[1] = { 
			ID=1251302,
			SkillID=1251302,
			SkillLevel=1,
		},
	},
	[1251311] = { 
		[1] = { 
			ID=1251311,
			SkillID=1251311,
			SkillLevel=1,
		},
	},
	[1251312] = { 
		[1] = { 
			ID=1251312,
			SkillID=1251312,
			SkillLevel=1,
		},
	},
	[1251321] = { 
		[1] = { 
			ID=1251321,
			SkillID=1251321,
			SkillLevel=1,
		},
	},
	[1251322] = { 
		[1] = { 
			ID=1251322,
			SkillID=1251322,
			SkillLevel=1,
		},
	},
	[1251331] = { 
		[1] = { 
			ID=1251331,
			SkillID=1251331,
			SkillLevel=1,
		},
	},
	[1251332] = { 
		[1] = { 
			ID=1251332,
			SkillID=1251332,
			SkillLevel=1,
		},
	},
	[1251461] = { 
		[1] = { 
			ID=1251461,
			SkillID=1251461,
			SkillLevel=1,
		},
	},
	[1251462] = { 
		[1] = { 
			ID=1251462,
			SkillID=1251462,
			SkillLevel=1,
		},
	},
	[1252321] = { 
		[1] = { 
			ID=1252321,
			SkillID=1252321,
			SkillLevel=1,
		},
	},
	[1252322] = { 
		[1] = { 
			ID=1252322,
			SkillID=1252322,
			SkillLevel=1,
		},
	},
	[1252331] = { 
		[1] = { 
			ID=1252331,
			SkillID=1252331,
			SkillLevel=1,
		},
	},
	[1252332] = { 
		[1] = { 
			ID=1252332,
			SkillID=1252332,
			SkillLevel=1,
		},
	},
	[1252351] = { 
		[1] = { 
			ID=1252351,
			SkillID=1252351,
			SkillLevel=1,
		},
	},
	[1252352] = { 
		[1] = { 
			ID=1252352,
			SkillID=1252352,
			SkillLevel=1,
		},
	},
	[1252371] = { 
		[1] = { 
			ID=1252371,
			SkillID=1252371,
			SkillLevel=1,
		},
	},
	[1252372] = { 
		[1] = { 
			ID=1252372,
			SkillID=1252372,
			SkillLevel=1,
		},
	},
	[1252381] = { 
		[1] = { 
			ID=1252381,
			SkillID=1252381,
			SkillLevel=1,
		},
	},
	[1252382] = { 
		[1] = { 
			ID=1252382,
			SkillID=1252382,
			SkillLevel=1,
		},
	},
	[1252391] = { 
		[1] = { 
			ID=1252391,
			SkillID=1252391,
			SkillLevel=1,
		},
	},
	[1252392] = { 
		[1] = { 
			ID=1252392,
			SkillID=1252392,
			SkillLevel=1,
		},
	},
	[1252411] = { 
		[1] = { 
			ID=1252411,
			SkillID=1252411,
			SkillLevel=1,
		},
	},
	[1252412] = { 
		[1] = { 
			ID=1252412,
			SkillID=1252412,
			SkillLevel=1,
		},
	},
	[1254001] = { 
		[1] = { 
			ID=1254001,
			SkillID=1254001,
			SkillLevel=1,
		},
	},
	[1254002] = { 
		[1] = { 
			ID=1254002,
			SkillID=1254002,
			SkillLevel=1,
		},
	},
	[1254011] = { 
		[1] = { 
			ID=1254011,
			SkillID=1254011,
			SkillLevel=1,
		},
	},
	[1254012] = { 
		[1] = { 
			ID=1254012,
			SkillID=1254012,
			SkillLevel=1,
		},
	},
	[1254021] = { 
		[1] = { 
			ID=1254021,
			SkillID=1254021,
			SkillLevel=1,
		},
	},
	[1254022] = { 
		[1] = { 
			ID=1254022,
			SkillID=1254022,
			SkillLevel=1,
		},
	},
	[1254301] = { 
		[1] = { 
			ID=1254301,
			SkillID=1254301,
			SkillLevel=1,
		},
	},
	[1254302] = { 
		[1] = { 
			ID=1254302,
			SkillID=1254302,
			SkillLevel=1,
		},
	},
	[1254311] = { 
		[1] = { 
			ID=1254311,
			SkillID=1254311,
			SkillLevel=1,
		},
	},
	[1254312] = { 
		[1] = { 
			ID=1254312,
			SkillID=1254312,
			SkillLevel=1,
		},
	},
	[1254321] = { 
		[1] = { 
			ID=1254321,
			SkillID=1254321,
			SkillLevel=1,
		},
	},
	[1254322] = { 
		[1] = { 
			ID=1254322,
			SkillID=1254322,
			SkillLevel=1,
		},
	},
	[1254331] = { 
		[1] = { 
			ID=1254331,
			SkillID=1254331,
			SkillLevel=1,
		},
	},
	[1254332] = { 
		[1] = { 
			ID=1254332,
			SkillID=1254332,
			SkillLevel=1,
		},
	},
	[1254341] = { 
		[1] = { 
			ID=1254341,
			SkillID=1254341,
			SkillLevel=1,
		},
	},
	[1254342] = { 
		[1] = { 
			ID=1254342,
			SkillID=1254342,
			SkillLevel=1,
		},
	},
	[1254361] = { 
		[1] = { 
			ID=1254361,
			SkillID=1254361,
			SkillLevel=1,
		},
	},
	[1254362] = { 
		[1] = { 
			ID=1254362,
			SkillID=1254362,
			SkillLevel=1,
		},
	},
	[1254371] = { 
		[1] = { 
			ID=1254371,
			SkillID=1254371,
			SkillLevel=1,
		},
	},
	[1254372] = { 
		[1] = { 
			ID=1254372,
			SkillID=1254372,
			SkillLevel=1,
		},
	},
	[1254381] = { 
		[1] = { 
			ID=1254381,
			SkillID=1254381,
			SkillLevel=1,
		},
	},
	[1254401] = { 
		[1] = { 
			ID=1254401,
			SkillID=1254401,
			SkillLevel=1,
		},
	},
	[1254402] = { 
		[1] = { 
			ID=1254402,
			SkillID=1254402,
			SkillLevel=1,
		},
	},
	[1254411] = { 
		[1] = { 
			ID=1254411,
			SkillID=1254411,
			SkillLevel=1,
		},
	},
	[1254412] = { 
		[1] = { 
			ID=1254412,
			SkillID=1254412,
			SkillLevel=1,
		},
	},
	[1254421] = { 
		[1] = { 
			ID=1254421,
			SkillID=1254421,
			SkillLevel=1,
		},
	},
	[1254422] = { 
		[1] = { 
			ID=1254422,
			SkillID=1254422,
			SkillLevel=1,
		},
	},
	[1254431] = { 
		[1] = { 
			ID=1254431,
			SkillID=1254431,
			SkillLevel=1,
		},
	},
	[1254432] = { 
		[1] = { 
			ID=1254432,
			SkillID=1254432,
			SkillLevel=1,
		},
	},
	[1254441] = { 
		[1] = { 
			ID=1254441,
			SkillID=1254441,
			SkillLevel=1,
		},
	},
	[1254442] = { 
		[1] = { 
			ID=1254442,
			SkillID=1254442,
			SkillLevel=1,
		},
	},
	[1254451] = { 
		[1] = { 
			ID=1254451,
			SkillID=1254451,
			SkillLevel=1,
		},
	},
	[1254452] = { 
		[1] = { 
			ID=1254452,
			SkillID=1254452,
			SkillLevel=1,
		},
	},
	[1254461] = { 
		[1] = { 
			ID=1254461,
			SkillID=1254461,
			SkillLevel=1,
		},
	},
	[1254462] = { 
		[1] = { 
			ID=1254462,
			SkillID=1254462,
			SkillLevel=1,
		},
	},
	[1254471] = { 
		[1] = { 
			ID=1254471,
			SkillID=1254471,
			SkillLevel=1,
		},
	},
	[1254472] = { 
		[1] = { 
			ID=1254472,
			SkillID=1254472,
			SkillLevel=1,
		},
	},
	[1254481] = { 
		[1] = { 
			ID=1254481,
			SkillID=1254481,
			SkillLevel=1,
		},
	},
	[1254482] = { 
		[1] = { 
			ID=1254482,
			SkillID=1254482,
			SkillLevel=1,
		},
	},
	[1254491] = { 
		[1] = { 
			ID=1254491,
			SkillID=1254491,
			SkillLevel=1,
		},
	},
	[1254492] = { 
		[1] = { 
			ID=1254492,
			SkillID=1254492,
			SkillLevel=1,
		},
	},
	[1255541] = { 
		[1] = { 
			ID=1255541,
			SkillID=1255541,
			SkillLevel=1,
		},
	},
	[1255542] = { 
		[1] = { 
			ID=1255542,
			SkillID=1255542,
			SkillLevel=1,
		},
	},
	[1255551] = { 
		[1] = { 
			ID=1255551,
			SkillID=1255551,
			SkillLevel=1,
		},
	},
	[1255552] = { 
		[1] = { 
			ID=1255552,
			SkillID=1255552,
			SkillLevel=1,
		},
	},
	[1255561] = { 
		[1] = { 
			ID=1255561,
			SkillID=1255561,
			SkillLevel=1,
		},
	},
	[1255562] = { 
		[1] = { 
			ID=1255562,
			SkillID=1255562,
			SkillLevel=1,
		},
	},
	[1255591] = { 
		[1] = { 
			ID=1255591,
			SkillID=1255591,
			SkillLevel=1,
		},
	},
	[1255592] = { 
		[1] = { 
			ID=1255592,
			SkillID=1255592,
			SkillLevel=1,
		},
	},
	[1256151] = { 
		[1] = { 
			ID=1256151,
			SkillID=1256151,
			SkillLevel=1,
		},
	},
	[1256152] = { 
		[1] = { 
			ID=1256152,
			SkillID=1256152,
			SkillLevel=1,
		},
	},
	[1256191] = { 
		[1] = { 
			ID=1256191,
			SkillID=1256191,
			SkillLevel=1,
		},
	},
	[1256192] = { 
		[1] = { 
			ID=1256192,
			SkillID=1256192,
			SkillLevel=1,
		},
	},
	[1256201] = { 
		[1] = { 
			ID=1256201,
			SkillID=1256201,
			SkillLevel=1,
		},
	},
	[1256202] = { 
		[1] = { 
			ID=1256202,
			SkillID=1256202,
			SkillLevel=1,
		},
	},
	[1256221] = { 
		[1] = { 
			ID=1256221,
			SkillID=1256221,
			SkillLevel=1,
		},
	},
	[1256222] = { 
		[1] = { 
			ID=1256222,
			SkillID=1256222,
			SkillLevel=1,
		},
	},
	[1315431] = { 
		[1] = { 
			ID=1315431,
			SkillID=1315431,
			SkillLevel=1,
		},
	},
	[1315432] = { 
		[1] = { 
			ID=1315432,
			SkillID=1315432,
			SkillLevel=1,
		},
	},
	[1315433] = { 
		[1] = { 
			ID=1315433,
			SkillID=1315433,
			SkillLevel=1,
		},
	},
	[1340051] = { 
		[1] = { 
			ID=1340051,
			SkillID=1340051,
			SkillLevel=1,
		},
	},
	[1340052] = { 
		[1] = { 
			ID=1340052,
			SkillID=1340052,
			SkillLevel=1,
		},
	},
	[1352411] = { 
		[1] = { 
			ID=1352411,
			SkillID=1352411,
			SkillLevel=1,
		},
	},
	[1352412] = { 
		[1] = { 
			ID=1352412,
			SkillID=1352412,
			SkillLevel=1,
		},
	},
	[1352761] = { 
		[1] = { 
			ID=1352761,
			SkillID=1352761,
			SkillLevel=1,
		},
	},
	[1352762] = { 
		[1] = { 
			ID=1352762,
			SkillID=1352762,
			SkillLevel=1,
		},
	},
	[1354021] = { 
		[1] = { 
			ID=1354021,
			SkillID=1354021,
			SkillLevel=1,
		},
	},
	[1354022] = { 
		[1] = { 
			ID=1354022,
			SkillID=1354022,
			SkillLevel=1,
		},
	},
	[1356231] = { 
		[1] = { 
			ID=1356231,
			SkillID=1356231,
			SkillLevel=1,
		},
	},
	[1356232] = { 
		[1] = { 
			ID=1356232,
			SkillID=1356232,
			SkillLevel=1,
		},
	},
	[1415241] = { 
		[1] = { 
			ID=1415241,
			SkillID=1415241,
			SkillLevel=1,
		},
	},
	[1415242] = { 
		[1] = { 
			ID=1415242,
			SkillID=1415242,
			SkillLevel=1,
		},
	},
	[1415431] = { 
		[1] = { 
			ID=1415431,
			SkillID=1415431,
			SkillLevel=1,
		},
	},
	[1415432] = { 
		[1] = { 
			ID=1415432,
			SkillID=1415432,
			SkillLevel=1,
		},
	},
	[1415433] = { 
		[1] = { 
			ID=1415433,
			SkillID=1415433,
			SkillLevel=1,
		},
	},
	[7710011] = { 
		[1] = { 
			ID=7710011,
			SkillID=7710011,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710012] = { 
		[1] = { 
			ID=7710012,
			SkillID=7710012,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710021] = { 
		[1] = { 
			ID=7710021,
			SkillID=7710021,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710022] = { 
		[1] = { 
			ID=7710022,
			SkillID=7710022,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710031] = { 
		[1] = { 
			ID=7710031,
			SkillID=7710031,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710032] = { 
		[1] = { 
			ID=7710032,
			SkillID=7710032,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710041] = { 
		[1] = { 
			ID=7710041,
			SkillID=7710041,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710042] = { 
		[1] = { 
			ID=7710042,
			SkillID=7710042,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710051] = { 
		[1] = { 
			ID=7710051,
			SkillID=7710051,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710052] = { 
		[1] = { 
			ID=7710052,
			SkillID=7710052,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710061] = { 
		[1] = { 
			ID=7710061,
			SkillID=7710061,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710062] = { 
		[1] = { 
			ID=7710062,
			SkillID=7710062,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710071] = { 
		[1] = { 
			ID=7710071,
			SkillID=7710071,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710072] = { 
		[1] = { 
			ID=7710072,
			SkillID=7710072,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710081] = { 
		[1] = { 
			ID=7710081,
			SkillID=7710081,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710082] = { 
		[1] = { 
			ID=7710082,
			SkillID=7710082,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710091] = { 
		[1] = { 
			ID=7710091,
			SkillID=7710091,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710092] = { 
		[1] = { 
			ID=7710092,
			SkillID=7710092,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710101] = { 
		[1] = { 
			ID=7710101,
			SkillID=7710101,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710102] = { 
		[1] = { 
			ID=7710102,
			SkillID=7710102,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710111] = { 
		[1] = { 
			ID=7710111,
			SkillID=7710111,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710112] = { 
		[1] = { 
			ID=7710112,
			SkillID=7710112,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710121] = { 
		[1] = { 
			ID=7710121,
			SkillID=7710121,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710122] = { 
		[1] = { 
			ID=7710122,
			SkillID=7710122,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710131] = { 
		[1] = { 
			ID=7710131,
			SkillID=7710131,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710132] = { 
		[1] = { 
			ID=7710132,
			SkillID=7710132,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710141] = { 
		[1] = { 
			ID=7710141,
			SkillID=7710141,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710142] = { 
		[1] = { 
			ID=7710142,
			SkillID=7710142,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710151] = { 
		[1] = { 
			ID=7710151,
			SkillID=7710151,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710152] = { 
		[1] = { 
			ID=7710152,
			SkillID=7710152,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710161] = { 
		[1] = { 
			ID=7710161,
			SkillID=7710161,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710162] = { 
		[1] = { 
			ID=7710162,
			SkillID=7710162,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710171] = { 
		[1] = { 
			ID=7710171,
			SkillID=7710171,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710172] = { 
		[1] = { 
			ID=7710172,
			SkillID=7710172,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710181] = { 
		[1] = { 
			ID=7710181,
			SkillID=7710181,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710182] = { 
		[1] = { 
			ID=7710182,
			SkillID=7710182,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710191] = { 
		[1] = { 
			ID=7710191,
			SkillID=7710191,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710192] = { 
		[1] = { 
			ID=7710192,
			SkillID=7710192,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710201] = { 
		[1] = { 
			ID=7710201,
			SkillID=7710201,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710202] = { 
		[1] = { 
			ID=7710202,
			SkillID=7710202,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710211] = { 
		[1] = { 
			ID=7710211,
			SkillID=7710211,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710212] = { 
		[1] = { 
			ID=7710212,
			SkillID=7710212,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710221] = { 
		[1] = { 
			ID=7710221,
			SkillID=7710221,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710222] = { 
		[1] = { 
			ID=7710222,
			SkillID=7710222,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710231] = { 
		[1] = { 
			ID=7710231,
			SkillID=7710231,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710232] = { 
		[1] = { 
			ID=7710232,
			SkillID=7710232,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710241] = { 
		[1] = { 
			ID=7710241,
			SkillID=7710241,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710242] = { 
		[1] = { 
			ID=7710242,
			SkillID=7710242,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710251] = { 
		[1] = { 
			ID=7710251,
			SkillID=7710251,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710261] = { 
		[1] = { 
			ID=7710261,
			SkillID=7710261,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710271] = { 
		[1] = { 
			ID=7710271,
			SkillID=7710271,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710281] = { 
		[1] = { 
			ID=7710281,
			SkillID=7710281,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710291] = { 
		[1] = { 
			ID=7710291,
			SkillID=7710291,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710301] = { 
		[1] = { 
			ID=7710301,
			SkillID=7710301,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710311] = { 
		[1] = { 
			ID=7710311,
			SkillID=7710311,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710321] = { 
		[1] = { 
			ID=7710321,
			SkillID=7710321,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710331] = { 
		[1] = { 
			ID=7710331,
			SkillID=7710331,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710341] = { 
		[1] = { 
			ID=7710341,
			SkillID=7710341,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710351] = { 
		[1] = { 
			ID=7710351,
			SkillID=7710351,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710361] = { 
		[1] = { 
			ID=7710361,
			SkillID=7710361,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710371] = { 
		[1] = { 
			ID=7710371,
			SkillID=7710371,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710381] = { 
		[1] = { 
			ID=7710381,
			SkillID=7710381,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710391] = { 
		[1] = { 
			ID=7710391,
			SkillID=7710391,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710401] = { 
		[1] = { 
			ID=7710401,
			SkillID=7710401,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710411] = { 
		[1] = { 
			ID=7710411,
			SkillID=7710411,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710421] = { 
		[1] = { 
			ID=7710421,
			SkillID=7710421,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710431] = { 
		[1] = { 
			ID=7710431,
			SkillID=7710431,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710441] = { 
		[1] = { 
			ID=7710441,
			SkillID=7710441,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710451] = { 
		[1] = { 
			ID=7710451,
			SkillID=7710451,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710461] = { 
		[1] = { 
			ID=7710461,
			SkillID=7710461,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710471] = { 
		[1] = { 
			ID=7710471,
			SkillID=7710471,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710481] = { 
		[1] = { 
			ID=7710481,
			SkillID=7710481,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710491] = { 
		[1] = { 
			ID=7710491,
			SkillID=7710491,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710501] = { 
		[1] = { 
			ID=7710501,
			SkillID=7710501,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710511] = { 
		[1] = { 
			ID=7710511,
			SkillID=7710511,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710521] = { 
		[1] = { 
			ID=7710521,
			SkillID=7710521,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710531] = { 
		[1] = { 
			ID=7710531,
			SkillID=7710531,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710541] = { 
		[1] = { 
			ID=7710541,
			SkillID=7710541,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710551] = { 
		[1] = { 
			ID=7710551,
			SkillID=7710551,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
	[7710561] = { 
		[1] = { 
			ID=7710561,
			SkillID=7710561,
			SkillLevel=1,
			SkillCost="0#2#100",
		},
	},
}
return config

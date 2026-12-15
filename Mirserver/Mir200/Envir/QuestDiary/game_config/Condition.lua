local config = { 
	[1] = { 
		Condition="<$LEVEL> >= 1",
		ConditionShow="1级",
	},
	[3] = { 
		Condition="<$LEVEL> >= 3",
		ConditionShow="3级",
	},
	[5] = { 
		Condition="<$LEVEL> >= 5",
		ConditionShow="5级",
	},
	[10] = { 
		Condition="<$LEVEL> >= 10",
		ConditionShow="10级",
	},
	[15] = { 
		Condition="<$LEVEL> >= 15",
		ConditionShow="15级",
	},
	[20] = { 
		Condition="<$LEVEL> >= 20",
		ConditionShow="20级",
	},
	[25] = { 
		Condition="<$LEVEL> >= 25",
		ConditionShow="25级",
	},
	[30] = { 
		Condition="<$LEVEL> >= 30",
		ConditionShow="30级",
	},
	[35] = { 
		Condition="<$LEVEL> >= 35",
		ConditionShow="35级",
	},
	[40] = { 
		Condition="<$LEVEL> >= 40",
		ConditionShow="40级",
	},
	[45] = { 
		Condition="<$LEVEL> >= 45",
		ConditionShow="45级",
	},
	[50] = { 
		Condition="<$LEVEL> >= 50",
		ConditionShow="50级",
	},
	[55] = { 
		Condition="<$LEVEL> >= 55",
		ConditionShow="55级",
	},
	[60] = { 
		Condition="<$LEVEL> >= 60",
		ConditionShow="60级",
	},
	[64] = { 
		Condition="<$LEVEL> >= 64",
		ConditionShow="64级",
	},
	[65] = { 
		Condition="<$LEVEL> >= 65",
		ConditionShow="65级",
	},
	[68] = { 
		Condition="<$LEVEL> >= 68",
		ConditionShow="68级",
	},
	[70] = { 
		Condition="<$LEVEL> >= 70",
		ConditionShow="70级",
	},
	[71] = { 
		Condition="<$LEVEL> >= 71",
		ConditionShow="71级",
	},
	[74] = { 
		Condition="<$LEVEL> >= 74",
		ConditionShow="74级",
	},
	[75] = { 
		Condition="<$LEVEL> >= 75",
		ConditionShow="75级",
	},
	[77] = { 
		Condition="<$LEVEL> >= 77",
		ConditionShow="77级",
	},
	[80] = { 
		Condition="<$LEVEL> >= 80",
		ConditionShow="80级",
	},
	[84] = { 
		Condition="<$LEVEL> >= 84",
		ConditionShow="84级",
	},
	[85] = { 
		Condition="<$LEVEL> >= 85",
		ConditionShow="85级",
	},
	[88] = { 
		Condition="<$LEVEL> >= 88",
		ConditionShow="88级",
	},
	[90] = { 
		Condition="<$LEVEL> >= 90",
		ConditionShow="90级",
	},
	[91] = { 
		Condition="<$LEVEL> >= 91",
		ConditionShow="91级",
	},
	[94] = { 
		Condition="<$LEVEL> >= 94",
		ConditionShow="94级",
	},
	[95] = { 
		Condition="<$LEVEL> >= 95",
		ConditionShow="95级",
	},
	[97] = { 
		Condition="<$LEVEL> >= 97",
		ConditionShow="97级",
	},
	[100] = { 
		Condition="<$LEVEL> >= 100",
		ConditionShow="100级",
	},
	[104] = { 
		Condition="<$LEVEL> >= 104",
		ConditionShow="104级",
	},
	[105] = { 
		Condition="<$LEVEL> >= 105",
		ConditionShow="105级",
	},
	[108] = { 
		Condition="<$LEVEL> >= 108",
		ConditionShow="108级",
	},
	[110] = { 
		Condition="<$LEVEL> >= 110",
		ConditionShow="110级",
	},
	[115] = { 
		Condition="<$LEVEL> >= 115",
		ConditionShow="115级",
	},
	[120] = { 
		Condition="<$LEVEL> >= 120",
		ConditionShow="120级",
	},
	[125] = { 
		Condition="<$LEVEL> >= 125",
		ConditionShow="125级",
	},
	[130] = { 
		Condition="<$LEVEL> >= 130",
		ConditionShow="130级",
	},
	[135] = { 
		Condition="<$LEVEL> >= 135",
		ConditionShow="135级",
	},
	[140] = { 
		Condition="<$LEVEL> >= 140",
		ConditionShow="140级",
	},
	[145] = { 
		Condition="<$LEVEL> >= 145",
		ConditionShow="145级",
	},
	[150] = { 
		Condition="<$LEVEL> >= 150",
		ConditionShow="150级",
	},
	[160] = { 
		Condition="<$LEVEL> >= 160",
		ConditionShow="160级",
	},
	[10001] = { 
		Condition="<$LEVEL> >= 26 | <$ABIL_1> < 9000",
	},
	[10002] = { 
		Condition="[1] | <$YEAR> == 2025",
	},
	[10003] = { 
		Condition="<$USERNAME> EQU 名字",
	},
	[20001] = { 
		Condition="<T10> == 123",
	},
	[20002] = { 
		Condition="<T10#VIP等级> == 10",
	},
	[30001] = { 
		Condition="<$KFDAY> >= 100",
		CCondition="<OPEN_SERVER_DAY> >= 100",
	},
	[40001] = { 
		Condition="<$LEVEL> >= 10 & <$LEVEL> < 30",
	},
	[40002] = { 
		Condition="<$LEVEL> >= 30",
		ConditionShow="等级大于30级",
	},
	[50001] = { 
		Condition="<$RANDOM_5> == 1",
		ConditionShow="五分之一概率",
	},
	[50002] = { 
		Condition="<$RANDOM_4> == 1",
		ConditionShow="四分之一概率",
	},
	[50003] = { 
		Condition="<$RANDOM_3> == 1",
		ConditionShow="三分之一概率",
	},
	[50004] = { 
		Condition="<$RANDOM_2> == 1",
		ConditionShow="二分之一概率",
	},
	[50005] = { 
		Condition="<$RANDOM_1> == 0",
		ConditionShow="一分之一概率",
	},
	[50006] = { 
		Condition="<$RANDOM_6> == 1",
		ConditionShow="六分之一概率",
	},
	[50007] = { 
		Condition="<$RANDOM_10> == 1",
		ConditionShow="十分之一概率",
	},
	[50008] = { 
		Condition="<$RANDOM_10> <= 3",
		ConditionShow="十分之三概率",
	},
	[50009] = { 
		Condition="<$RANDOM_5> <= 2",
		ConditionShow="五分之二概率",
	},
	[61000] = { 
		Condition="<$JOB> == 1",
	},
	[61001] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[61002] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[61003] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[61004] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[61005] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[61006] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[61007] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[61008] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[61009] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[61010] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[61011] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[61012] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[61013] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[61014] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[61015] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[61016] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[61017] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[61018] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[61019] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[61020] = { 
		Condition="<$JOB> == 1 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 1 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[62000] = { 
		Condition="<$JOB> == 2",
		CCondition="<$JOB> == 2",
	},
	[62001] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[62002] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[62003] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[62004] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[62005] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[62006] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[62007] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[62008] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[62009] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[62010] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[62011] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[62012] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[62013] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[62014] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[62015] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[62016] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[62017] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[62018] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[62019] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[62020] = { 
		Condition="<$JOB> == 2 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 2 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[63000] = { 
		Condition="<$JOB> == 3",
		CCondition="<$JOB> == 3",
	},
	[63001] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[63002] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[63003] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[63004] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[63005] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[63006] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[63007] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[63008] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[63009] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[63010] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[63011] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[63012] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[63013] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[63014] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[63015] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[63016] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[63017] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[63018] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[63019] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[63020] = { 
		Condition="<$JOB> == 3 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 3 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[64000] = { 
		Condition="<$JOB> == 4",
		CCondition="<$JOB> == 4",
	},
	[64001] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[64002] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[64003] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[64004] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[64005] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[64006] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[64007] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[64008] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[64009] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[64010] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[64011] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[64012] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[64013] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[64014] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[64015] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[64016] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[64017] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[64018] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[64019] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[64020] = { 
		Condition="<$JOB> == 4 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 4 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[65000] = { 
		Condition="<$JOB> == 5",
		CCondition="<$JOB> == 5",
	},
	[65001] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[65002] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[65003] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[65004] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[65005] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[65006] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[65007] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[65008] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[65009] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[65010] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[65011] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[65012] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[65013] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[65014] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[65015] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[65016] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[65017] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[65018] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[65019] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[65020] = { 
		Condition="<$JOB> == 5 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 5 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[66000] = { 
		Condition="<$JOB> == 6",
		CCondition="<$JOB> == 6",
	},
	[66001] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 1 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 1 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="1",
	},
	[66002] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 10 & <$TARGETINFO(GOODEVILID)> >= 0 & <$TARGETINFO(RELEVEL)> >= 0",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 10 & <$GOODEVILID> >= 0 & <$RELEVEL> >= 0",
		ConditionShow="10",
	},
	[66003] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 35 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[66004] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 60 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[66005] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 80 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[66006] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 100 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[66007] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 115 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[66008] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 120 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[66009] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 130 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[66010] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 140 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[66011] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 1 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 150 & <$GOODEVILID> >= 1 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[66012] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 35 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 1",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 35 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 1",
		ConditionShow="35",
	},
	[66013] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 60 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 2",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 60 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 2",
		ConditionShow="60",
	},
	[66014] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 80 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 3",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 80 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 3",
		ConditionShow="80",
	},
	[66015] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 100 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 4",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 100 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 4",
		ConditionShow="100",
	},
	[66016] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 115 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 5",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 115 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 5",
		ConditionShow="115",
	},
	[66017] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 120 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 6",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 120 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 6",
		ConditionShow="120",
	},
	[66018] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 130 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 7",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 130 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 7",
		ConditionShow="130",
	},
	[66019] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 140 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 8",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 140 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 8",
		ConditionShow="140",
	},
	[66020] = { 
		Condition="<$JOB> == 6 & <$LEVEL> >= 150 & <$TARGETINFO(GOODEVILID)> >= 2 & <$TARGETINFO(RELEVEL)> >= 9",
		CCondition="<$JOB> == 6 & <$LEVEL> >= 150 & <$GOODEVILID> >= 2 & <$RELEVEL> >= 9",
		ConditionShow="150",
	},
	[67000] = { 
		Condition="<$TARGETINFO(GOODEVILID)> == 0",
		CCondition="<$GOODEVILID> == 0",
	},
	[67001] = { 
		Condition="<$TARGETINFO(GOODEVILID)> == 1",
		CCondition="<$GOODEVILID> == 1",
	},
	[67002] = { 
		Condition="<$TARGETINFO(GOODEVILID)> == 2",
		CCondition="<$GOODEVILID> == 2",
	},
	[67003] = { 
		Condition="<$TARGETINFO(GOODEVILID)> > 0",
		CCondition="<$GOODEVILID> > 0",
	},
	[67004] = { 
		Condition="<$TARGETINFO(GOODEVILID)> == 0 | <$TARGETINFO(GOODEVILID)> == 2",
		CCondition="<$GOODEVILID> == 0 | <$GOODEVILID> == 2",
	},
	[67005] = { 
		Condition="<$STR(U25)> >= 4",
		CCondition="<U25> >= 4",
		ConditionShow="门派4级以上",
	},
	[67006] = { 
		Condition="<$STR(U25)> >= 5",
		CCondition="<U25> >= 5",
		ConditionShow="门派5级以上",
	},
	[67007] = { 
		Condition="<$STR(U25)> >= 6",
		CCondition="<U25> >= 6",
		ConditionShow="门派6级以上",
	},
	[50501] = { 
		Condition="<$RANDOM_500> <= 1",
		ConditionShow="500分之一概率",
	},
	[50801] = { 
		Condition="<$RANDOM_800> <= 1",
		ConditionShow="800分之一概率",
	},
	[51001] = { 
		Condition="<$RANDOM_1000> <= 1",
		ConditionShow="1000分之一概率",
	},
	[52001] = { 
		Condition="<$RANDOM_2000> <= 1",
		ConditionShow="2000分之一概率",
	},
	[53001] = { 
		Condition="<$RANDOM_3000> <= 1",
		ConditionShow="3000分之一概率",
	},
	[54001] = { 
		Condition="<$RANDOM_4000> <= 1",
		ConditionShow="4000分之一概率",
	},
	[55001] = { 
		Condition="<$RANDOM_5000> <= 1",
		ConditionShow="5000分之一概率",
	},
	[56001] = { 
		Condition="<$RANDOM_6000> <= 1",
		ConditionShow="6000分之一概率",
	},
	[57001] = { 
		Condition="<$RANDOM_7000> <= 1",
		ConditionShow="7000分之一概率",
	},
	[50101] = { 
		Condition="<$RANDOM_100> <= 1",
		ConditionShow="100分之一概率",
	},
	[50201] = { 
		Condition="<$RANDOM_200> <= 1",
		ConditionShow="200分之一概率",
	},
	[50301] = { 
		Condition="<$RANDOM_300> <= 1",
		ConditionShow="300分之一概率",
	},
	[50401] = { 
		Condition="<$RANDOM_400> <= 1",
		ConditionShow="400分之一概率",
	},
	[50051] = { 
		Condition="<$RANDOM_50> <= 1",
		ConditionShow="50分之一概率",
	},
	[50011] = { 
		Condition="<$RANDOM_10> <= 1",
		ConditionShow="10分之一概率",
	},
	[50021] = { 
		Condition="<$RANDOM_20> <= 1",
		ConditionShow="20分之一概率",
	},
}
return config

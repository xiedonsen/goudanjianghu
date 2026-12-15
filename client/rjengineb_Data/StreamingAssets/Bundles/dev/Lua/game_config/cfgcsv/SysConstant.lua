local config = { 
	["MIN_Apprentice_ZS"] = { 
		ID="MIN_Apprentice_ZS",
		Value="60",
		Dec="最低人物等级可收徒",
	},
	["MIN_Apprentice_LV"] = { 
		ID="MIN_Apprentice_LV",
		Value="2",
		Dec="最低转职等级可收徒",
	},
	["MIN_Master_ZS"] = { 
		ID="MIN_Master_ZS",
		Value="10",
		Dec="最低人物等级可拜师",
	},
	["MIN_Master_LV"] = { 
		ID="MIN_Master_LV",
		Value="1",
		Dec="最低转职等级可拜师",
	},
	["Reward_JoinZhenYing"] = { 
		ID="Reward_JoinZhenYing",
		Value = {
			[1] = 1,
			[2] = 10000,
		},
	},
	["DailyNum_SectDonate"] = { 
		ID="DailyNum_SectDonate",
		Value="10",
	},
	["SectDonate_Currency_Num1"] = { 
		ID="SectDonate_Currency_Num1",
		Value = {
			[1] = 1,
			[2] = 1000000,
			[3] = 500,
		},
	},
	["SectDonate_Currency_Num2"] = { 
		ID="SectDonate_Currency_Num2",
		Value = {
			[1] = 2,
			[2] = 10,
			[3] = 1000,
		},
	},
	["Recommend_Qigong"] = { 
		ID="Recommend_Qigong",
		Value="1",
		Dec="推荐气功功能   0关闭1开启",
	},
	["AttScoreBuff_Ratio_113"] = { 
		ID="AttScoreBuff_Ratio_113",
		Value = {
			[1] = 5,
			[2] = 5,
		},
	},
	["EnhancementStoneDrop"] = { 
		ID="EnhancementStoneDrop",
		Value = {
			[1] = 1500,
			[2] = 3000,
			[3] = 0.4,
			[4] = 1,
			[5] = 5,
		},
		Dec="强化石掉落参数",
	},
	["DropLimitLevel"] = { 
		ID="DropLimitLevel",
		Value="5",
		Dec="人物高于怪物多少级无掉落",
	},
	["MonOverPlayerLimitLevel"] = { 
		ID="MonOverPlayerLimitLevel",
		Value="21",
		Dec="怪物高于人物多少级无经验无掉落",
	},
	["ExperienceBonu"] = { 
		ID="ExperienceBonu",
		Value = {
			[1] = {
				[1] = 7,
				[2] = 9,
			},
			[2] = 150028,
		},
		Dec="固定时间段全服玩家加指定buff",
	},
	["MIN_LoopTask_LV"] = { 
		ID="MIN_LoopTask_LV",
		Value="20",
		Dec="最低跑环等级",
	},
	["ObtainDecayYL"] = { 
		ID="ObtainDecayYL",
		Value = {
			[1] = {
				[1] = 1,
				[2] = 9000,
			},
			[2] = {
				[1] = 2,
				[2] = 8000,
			},
			[3] = {
				[1] = 3,
				[2] = 6000,
			},
			[4] = {
				[1] = 4,
				[2] = 4000,
			},
			[5] = {
				[1] = 5,
				[2] = 3000,
			},
			[6] = {
				[1] = 6,
				[2] = 0,
			},
		},
		Dec="银两衰减比例(在怪物表配置是否衰减)",
	},
	["MAX_LoopTask_LV"] = { 
		ID="MAX_LoopTask_LV",
		Value="104",
		Dec="最高跑环等级",
	},
}
return config

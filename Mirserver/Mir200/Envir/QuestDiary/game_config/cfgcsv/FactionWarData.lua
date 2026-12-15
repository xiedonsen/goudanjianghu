local config = { 
	["winner"] = { 
		ID="winner",
		Value = {
			[1] = {
				[1] = 20,
				[2] = 10000,
			},
			[2] = {
				[1] = 425,
				[2] = 2,
			},
		},
		Dec="第一阶段胜利方",
	},
	["loser"] = { 
		ID="loser",
		Value = {
			[1] = {
				[1] = 20,
				[2] = 5000,
			},
			[2] = {
				[1] = 425,
				[2] = 1,
			},
		},
		Dec="第一阶段失败方",
	},
	["killScoreNum"] = { 
		ID="killScoreNum",
		Value="10",
		Dec="击杀玩家固定积分",
	},
	["applyGuildLv"] = { 
		ID="applyGuildLv",
		Value="3",
		Dec="报名门派最低等级",
	},
	["BOSS"] = { 
		ID="BOSS",
		Value="20109",
		Dec="最后获胜方在地图中间刷的BOSS",
	},
	["needLevel"] = { 
		ID="needLevel",
		Value="1",
		Dec="势力战报名等级",
	},
	["needZs"] = { 
		ID="needZs",
		Value="1",
		Dec="势力战转职等级",
	},
	["mapZone_z"] = { 
		ID="mapZone_z",
		Value = {
			[1] = 301002,
			[2] = 114,
			[3] = 73,
			[4] = 308,
			[5] = 20,
		},
		Dec="正派势力战报名参数",
	},
	["mapZone_f"] = { 
		ID="mapZone_f",
		Value = {
			[1] = 201002,
			[2] = 110,
			[3] = 540,
			[4] = 364,
			[5] = 20,
		},
		Dec="反派势力战报名参数",
	},
	["slz_winner"] = { 
		ID="slz_winner",
		Value = {
			[1] = {
				[1] = 1,
				[2] = 1,
			},
			[2] = {
				[1] = 2,
				[2] = 2,
			},
		},
		Dec="势力战胜利方",
	},
	["slz_loser"] = { 
		ID="slz_loser",
		Value = {
			[1] = {
				[1] = 1,
				[2] = 1,
			},
			[2] = {
				[1] = 2,
				[2] = 2,
			},
		},
		Dec="势力战失败方",
	},
}
return config

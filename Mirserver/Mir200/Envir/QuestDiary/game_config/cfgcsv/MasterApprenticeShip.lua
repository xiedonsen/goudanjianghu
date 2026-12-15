local config = { 
	["min_apply_master_lv"] = { 
		ID="min_apply_master_lv",
		VALUE=10,
		Dec="最低申请拜师等级",
	},
	["min_apply_master_zs"] = { 
		ID="min_apply_master_zs",
		VALUE=2,
		Dec="最低申请拜师转职",
	},
	["min_apply_apparenice_lv"] = { 
		ID="min_apply_apparenice_lv",
		VALUE=20,
		Dec="最低申请收徒等级",
	},
	["min_apply_apparenice_zs"] = { 
		ID="min_apply_apparenice_zs",
		VALUE=3,
		Dec="最低申请收徒转职",
	},
	["min_apply"] = { 
		ID="min_apply",
		VALUE=20,
		Dec="最低相差等级可申请拜师或者收徒",
	},
	["max_apparenice_num"] = { 
		ID="max_apparenice_num",
		VALUE=3,
		Dec="最多徒弟数量",
	},
	["max_show_master"] = { 
		ID="max_show_master",
		VALUE=3,
		Dec="寻找师傅列表显示最多数量",
	},
	["max_show_apparenice"] = { 
		ID="max_show_apparenice",
		VALUE=3,
		Dec="寻找徒弟列表显示最多数量",
	},
	["task_reward_first"] = { 
		ID="task_reward_first",
		VALUE = {
			[1] = {
				[1] = 1059,
			},
			[2] = {
				[1] = 1058,
			},
			[3] = {
				[1] = 1057,
			},
			[4] = {
				[1] = 1056,
			},
			[5] = {
				[1] = 1055,
			},
		},
		Dec="大徒弟的任务奖励",
	},
	["task_reward_second"] = { 
		ID="task_reward_second",
		VALUE = {
			[1] = {
				[1] = 1064,
			},
			[2] = {
				[1] = 1063,
			},
			[3] = {
				[1] = 1062,
			},
			[4] = {
				[1] = 1061,
			},
			[5] = {
				[1] = 1060,
			},
		},
		Dec="二徒弟的任务奖励",
	},
	["task_reward_third"] = { 
		ID="task_reward_third",
		VALUE = {
			[1] = {
				[1] = 1069,
			},
			[2] = {
				[1] = 1068,
			},
			[3] = {
				[1] = 1067,
			},
			[4] = {
				[1] = 1066,
			},
			[5] = {
				[1] = 1065,
			},
		},
		Dec="三徒弟的任务奖励",
	},
	["apparenice_gxd"] = { 
		ID="apparenice_gxd",
		VALUE=1000,
		Dec="贡献度多少满，满了以后可以接任务",
	},
	["mentorDesc"] = { 
		ID="mentorDesc",
		VALUE="拜师规则：\n1.徒弟二转后方可拜师。\n2.师傅三转以上方可收徒。\n3.师徒之间等级差需15级才可以结成师徒关系，只在最初结成师徒关系时适用。\n4.作为师傅可以接收的徒弟上限为3名。\n5.作为徒弟只可以选择1名师傅。\n6.不同职业间不可结成师徒关系。\n7.师傅只可传授相差1转的武功给徒弟适用。\n8.师傅可传授徒弟3个武功，贡献度5级传授1个,贡献度3级传授2个，贡献度1级传授3个，贡献度满后可通过做师徒任务提升贡献度等级。",
		Dec="拜师规则，支持ubb格式",
	},
	["onLineList"] = { 
		ID="onLineList",
		VALUE = {
			[1] = "全天",
			[2] = "白天",
			[3] = "夜间",
		},
		Dec="师徒发布时候在线时间选项",
	},
	["mapList"] = { 
		ID="mapList",
		VALUE = {
			[1] = "保密",
			[2] = "长安城",
			[3] = "建邺城",
		},
		Dec="师徒发布时候所在地区选项",
	},
	["gexingList"] = { 
		ID="gexingList",
		VALUE = {
			[1] = "江湖新人",
			[2] = "彻夜不眠",
			[3] = "阳光少年",
		},
		Dec="师徒发布时候个性签名选项",
	},
}
return config

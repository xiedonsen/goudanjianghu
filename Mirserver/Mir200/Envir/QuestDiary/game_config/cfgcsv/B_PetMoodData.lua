local config = { 
	[1] = { 
		ID=1,
		needmood=0,
		icon="Royalty1",
		iconfont="很讨厌你",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = -1000,
			},
		},
		DESC="总经验-10%",
	},
	[2] = { 
		ID=2,
		needmood=30,
		icon="Royalty2",
		iconfont="伤心",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = -600,
			},
		},
		DESC="总经验-6%",
	},
	[3] = { 
		ID=3,
		needmood=60,
		icon="Royalty3",
		iconfont="难过",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = -300,
			},
		},
		DESC="总经验-3%",
	},
	[4] = { 
		ID=4,
		needmood=90,
		icon="Royalty4",
		iconfont="无聊",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = 0,
			},
		},
		DESC="总经验+0%",
	},
	[5] = { 
		ID=5,
		needmood=120,
		icon="Royalty5",
		iconfont="平淡",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = 100,
			},
		},
		DESC="总经验+1%",
	},
	[6] = { 
		ID=6,
		needmood=140,
		icon="Royalty6",
		iconfont="开心",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = 300,
			},
		},
		DESC="总经验+3%",
	},
	[7] = { 
		ID=7,
		needmood=170,
		icon="Royalty7",
		iconfont="非常开心",
		playAttrList = {
			[1] = {
				[1] = 12,
				[2] = 500,
			},
		},
		DESC="经验+5%",
	},
}
return config

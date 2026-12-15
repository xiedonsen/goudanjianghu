local config = { 
	[1] = { 
		idx=1,
		btnfont="原地复活（丢失%s%%经验！）",
		exp=10,
		hpmp_arr = {
			[1] = 100,
			[2] = 100,
		},
		title="复活方式",
		realive=30,
		realivefont="%s秒后自动复活",
	},
	[2] = { 
		idx=2,
		btnfont="回城满血复活（丢失%s%%经验！）",
		exp=5,
		hpmp_arr = {
			[1] = 100,
			[2] = 100,
		},
	},
}
return config

local config = { 
	[1] = { 
		[1] = { 
			idx=1,
			level=1,
			Success=2,
			IsTrue = {
				[1] = 3000,
				[2] = 7000,
			},
			time = {
				[1] = 30,
				[2] = 60,
			},
			Weight = {
				[1] = 5000,
				[2] = 3000,
				[3] = 2000,
			},
		},
		[2] = { 
			idx=1,
			level=2,
			Success=4,
			IsTrue = {
				[1] = 3000,
				[2] = 7000,
			},
			time = {
				[1] = 100,
				[2] = 200,
			},
		},
		[3] = { 
			idx=1,
			level=3,
			Success=5,
			IsTrue = {
				[1] = 3000,
				[2] = 7000,
			},
			time = {
				[1] = 200,
				[2] = 300,
			},
		},
	},
	[2] = { 
		[1] = { 
			idx=2,
			level=1,
			Success=6,
			IsTrue = {
				[1] = 3000,
				[2] = 7000,
			},
			time = {
				[1] = 200,
				[2] = 200,
			},
			Weight = {
				[1] = 6000,
				[2] = 4000,
			},
		},
		[2] = { 
			idx=2,
			level=2,
			Success=6,
			IsTrue = {
				[1] = 3000,
				[2] = 7000,
			},
			time = {
				[1] = 200,
				[2] = 300,
			},
		},
	},
}
return config

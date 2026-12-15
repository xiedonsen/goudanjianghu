local config = {
	-- 成功邀请1人
	[1] = {
		{itemid=143, itemname="强化石", cont=1, Bind=0},
		{itemid=124, itemname="五色神丹", cont=1, Bind=1891},
		{itemid=126, itemname="大培元丹", cont=1, Bind=1891},
	},
	-- 成功邀请5人
	[5] = {
		{itemid=227, itemname="浩然正气(10天)", cont=1, Bind=1891},
		{itemid=342, itemname="白银宝盒", cont=10, Bind=1891},
		{itemid=416, itemname="龙猫碎片", cont=1, Bind=1891},
	},
	-- 成功邀请10人
	[10] = {
		{itemid=3221, itemname="金刚石(武功)25", cont=1, Bind=1891},
		{itemid=3508, itemname="寒玉石(防御)8", cont=1, Bind=1891},
		{itemid=416, itemname="龙猫碎片", cont=1, Bind=1891},
	},
	-- 成功邀请50人
	[50] = {
		{itemid=5022, itemname="热血钱票(小)", cont=2, Bind=1891},
		{itemid=2901, itemname="热血石(全气功)1", cont=1, Bind=1891},
		{itemid=416, itemname="龙猫碎片", cont=3, Bind=1891},
	},
	-- 成功邀请150人
	[150] = {
		{itemid=303, itemname="水晶符[武器]", cont=5, Bind=1891},
		{itemid=301, itemname="取玉符[防具]", cont=5, Bind=1891},
		{itemid=189, itemname="幸运符(25%)", cont=10, Bind=1891},
	},
	-- 成功邀请500人
	[500] = {
		{itemid=221, itemname="战神丹", cont=500, Bind=1891},
		{itemid=123, itemname="精炼九转丹", cont=50, Bind=1891},
		{itemid=118, itemname="精炼千年雪参", cont=50, Bind=1891},
	},
	["每日奖励"] = {
		-- 累计邀请50人 每日可领
		[50] = {
			{itemid=124, itemname="五色神丹", cont=5, Bind=1891},
			{itemid=126, itemname="大培元丹", cont=5, Bind=1891},
			{itemid=143, itemname="强化石", cont=1, Bind=1891},
		},
		-- 累计邀请300人 每日可领
		[300] = {
			{itemid=233, itemname="进宝招财猫", cont=5, Bind=1891},
			{itemid=230, itemname="太极神丹(2小时)", cont=5, Bind=1891},
			{itemid=232, itemname="逆天战狂丹", cont=5, Bind=1891},
		},
	},
}
return config
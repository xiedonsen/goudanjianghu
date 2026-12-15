-- rankId = SortConfig nId
-- type: item / buff
local RankRewardCfg = {}

RankRewardCfg.rewards = {
	_default = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
	},
    [1] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
	[2] = {
		[1] = {{type = "item", itemId = 143, count = 5}},
		[2] = {{type = "item", itemId = 143, count = 2}},
		[3] = {{type = "item", itemId = 143, count = 1}},
	},
    [3] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
    [4] = {
        [1] = {{type = "item", itemId = 421, count = 1}},
        [2] = {{type = "item", itemId = 425, count = 2}},
        [3] = {{type = "item", itemId = 425, count = 1}},
    },
}

local BuffCfg = SL:RequireFile("game_config/Buff")

local function formatItemList(itemList)
	if not itemList or #itemList == 0 then
		return "-"
	end
	local parts = {}
	for i = 1, #itemList do
		local it = itemList[i]
		if it.type == "buff" then
			local cfg = BuffCfg and BuffCfg[it.buffId]
			local name = (cfg and cfg.Name) or ("Buff" .. tostring(it.buffId))
			table.insert(parts, name)
		else
			local itemData = SL:GetValue("ITEM_DATA", it.itemId)
			local itemName = (itemData and itemData.Name) or ("道具" .. tostring(it.itemId))
			table.insert(parts, string.format("%sx%d", itemName, it.count or 1))
		end
	end
	return table.concat(parts, " ")
end

function RankRewardCfg.getRewardTable(rankId)
	return RankRewardCfg.rewards[rankId] or RankRewardCfg.rewards._default
end

function RankRewardCfg.getRankRewards(rankId, rankPos)
	local tab = RankRewardCfg.getRewardTable(rankId)
	if not tab then
		return nil
	end
	return tab[rankPos]
end

function RankRewardCfg.hasAnyReward(rankId)
	local tab = RankRewardCfg.getRewardTable(rankId)
	if not tab then
		return false
	end
	return tab[1] ~= nil or tab[2] ~= nil or tab[3] ~= nil
end

function RankRewardCfg.isAutoMailRank(rankId)
	local tab = RankRewardCfg.getRewardTable(rankId)
	if not tab or not tab[1] or not tab[1][1] then
		return false
	end
	return tab[1][1].type == "item"
end

function RankRewardCfg.getShowText(rankId, rankPos)
	if not rankPos or rankPos > 3 then
		return "-"
	end
	local items = RankRewardCfg.getRankRewards(rankId, rankPos)
	if not items then
		return "-"
	end
	return formatItemList(items)
end

function RankRewardCfg.getFirstReward(rankId, rankPos)
	local list = RankRewardCfg.getRankRewards(rankId, rankPos)
	if not list or not list[1] then
		return nil
	end
	return list[1]
end

function RankRewardCfg.getRuleText(rankId)
	local tab = RankRewardCfg.getRewardTable(rankId)
	if not tab then
		return "暂无排行奖励"
	end
	local parts = {}
	for i = 1, 3 do
		if tab[i] then
			table.insert(parts, string.format("第%d名:%s", i, formatItemList(tab[i])))
		end
	end
	if #parts == 0 then
		return "暂无排行奖励"
	end
	return table.concat(parts, "  ")
end

return RankRewardCfg

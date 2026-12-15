--require("Envir/QuestDiary/util.lua")
ShouChong = {}
local filname = "ShouChong"
local EquipQHTab          = require("Envir/QuestDiary/game_config/cfgcsv/EquipQHTab.lua")       -- 装备强化配置
local ShouChong_Data          = require("Envir/QuestDiary/game_config/cfgcsv/ShouChong_Data.lua")       -- 装备强化配置
function ShouChong.openshow(actor,data)
	page = tonumber(data[1]) or 1

	local ShouChongState = gethumvar(actor,VarCfg.T_ShouChongState) or {}
    if ShouChongState ~= "" then
        ShouChongState = json2tbl(ShouChongState)
    else
        ShouChongState = {}
    end
	Message.sendmsgEx(actor, "ShouChongPanl","Open",{isGet = isGet})

end

-- function ShouChong.setState(actor,data)
--     local index = tostring(data[1]) or "1"
-- 	--判断是否购买
-- 	local ShouChongState = gethumvar(actor,VarCfg.T_ShouChongState) or {}
--     if ShouChongState ~= "" then
--         ShouChongState = json2tbl(ShouChongState)
--     else
--         ShouChongState = {}
--     end
--     local isGet = ShouChongState[index] or 0
-- 	if isGet >= 2 then
-- 		sendmsg(actor, 9, "已领取")
-- 		return
-- 	end
-- 	ShouChongState[index] = 1
-- 	sethumvar(actor, VarCfg.T_ShouChongState, tbl2json(ShouChongState))
--     Message.sendmsgEx(actor, "ShouChongPanl","Updata",{param1 = ShouChongState})
-- end

function ShouChong.getgift(actor,data)
    
    local index = tostring(data[1]) or "1"
	--判断是否购买
	local ShouChongState = gethumvar(actor,VarCfg.T_ShouChongState) or {}
    if ShouChongState ~= "" then
        ShouChongState = json2tbl(ShouChongState)
    else
        ShouChongState = {}
    end
    local isGet = ShouChongState[index] or 0
	if isGet >= 2 then
		sendmsg(actor, 9, "已领取")
		return
	end
	if isGet == 0 then
		sendmsg(actor, 9, "未购买首充礼包")
		return
	end
    -- 获取并显示玩家背包空格子数量
    local emptySlots = bagnilcount(actor) or 0
    if emptySlots < 5 then
        sendmsg(actor, 9, "背包空间不足")
        return
    end

	ShouChongState[index] = 2
	sethumvar(actor, VarCfg.T_ShouChongState, tbl2json(ShouChongState))

    local playJob = job(actor)                              -- 职业  
    local playSex = gender(actor)+1                         -- 性别 
    local rewardList = {}
    if ShouChong_Data[tonumber(index)] then
        local itemData = ShouChong_Data[tonumber(index)]['itemShow']
        for i=1,#itemData do
            local needjob,needSex,itemID,itemNum,QhLv = itemData[i][1],itemData[i][2],itemData[i][3],itemData[i][4],itemData[i][5]
            if (needjob == playJob or needjob == 9) and (needSex == playSex or needSex == 0) then
                table.insert(rewardList,itemData[i])
                local result = giveitem(actor, itemID.."#"..itemNum.."#3")
                -- print("获取道具",itemID,itemNum,QhLv)
                -- 赋值强化属性
                if result and QhLv > 0 then
                    local itemObj = result[1]
                    -- setstr(itemObj, "Bill_SCItem", ""..QhLv)
                    -- print("设置自定义变量",itemID,QhLv)
                    local stdmode = tonumber(getiteminfo(itemObj, "STDMODE") or -1)
                    local qhindx = 0
                    for j=1,#EquipQHTab do
                        if EquipQHTab[j]['stdmode'] == stdmode then
                            qhindx = j
                            break
                        end
                    end
                    --print("强化等级",itemObj,itemID,stdmode,QhLv,qhindx)
                    -- 修改装备标记值
                    changeitemaddvalue(actor, itemObj, 0, "=", QhLv)     
                    -- 属性刷新
                    changecustomitemtext(actor, itemObj, 0, "[color=#FF0000][b]强化+" .. QhLv .."[/b][/color]")
                    if type(EquipQHTab[qhindx]['attridList'][QhLv]) == "number" then
                        changecustomitemabil(actor, itemObj, 0, 1, EquipQHTab[qhindx]['attridList'][QhLv], EquipQHTab[qhindx]['attrList'][QhLv])
                    else
                        for i = 1, #EquipQHTab[qhindx]['attridList'][QhLv] do
                            changecustomitemabil(actor, itemObj, 0, i, EquipQHTab[qhindx]['attridList'][QhLv][i], EquipQHTab[qhindx]['attrList'][QhLv][i])
                        end
                    end
                    updateitemtoclient(actor, itemObj)
                end
                -- 赋值合成属性
                local hclv = 0
                if result and #itemData[i] >= 6 then
                    local itemObj = result[1]
                    for j=6,#itemData[i] do
                        if itemData[i][j] > 0 then
                            setinlay(actor, itemObj, hclv, "+", itemData[i][j], 1, true)
                            hclv = hclv + 1
                        end
                    end
                    changeitemaddvalue(actor, itemObj, 2, "=", hclv)  --已镶嵌数
                    updateitemtoclient(actor, itemObj)
                end
                
            end
        end
    end

	Message.sendmsgEx(actor, "ShouChongPanl","Updata",{param1 = ShouChongState})
end

Message.RegisterNetMsg(ssrNetMsgCfg.ShouChong, ShouChong)
return ShouChong




ItemTips = {}
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemFrom = SL:GetValue("ITEMFROMUI_ENUM")
local EquipQHItemTab           = require("game_config/cfgcsv/EquipQHItemTab")
local righttoppanlData = SL:RequireFile("FGUILayout/A_Right/righttoppanlData")
local PetFusionDialogUtil = SL:RequireFile("FGUILayout/BPetSystem/PetFusionDialogUtil")
local HIDE_TIP_EVENT = "HIDE_TIP_EVENT"
function ItemTips.Init()
    FGUI:StageEvent_AddListener(HIDE_TIP_EVENT,function() ItemTips.CloseItemTips()  end,2)
end
ItemTips.Init()
--[[
	data.from           --从哪个界面打开Tip,用于逻辑判断SL:GetValue("ITEMFROMUI_ENUM")
	data.itemData		--物品数据
    data.hideCompare    --如果是装备，判断否隐藏装备比较
]]
function ItemTips.ShowTip(data)
    if not data then
        return
    end
    local itemData  = data.itemData
    local from = data.from

    local groupId = itemData.TipsGroupId or 7
    local groupCfg = SL:GetValue("ITEMTIPS_GROUP_CONFIG", groupId)
    if groupCfg and groupCfg.TipsType and groupCfg.TipsType == 2 then
        ItemTips.ShowEquipTip(data)
    else
        ItemTips.ShowItemTip(data)
    end

end

function ItemTips.ShowItemTip(data)
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Open("Common_pc", "CommonItemTip", data, nil, {classPath = "FGUILayout/Common/CommonItemTip"})
    else
        FGUI:Open("Common", "CommonItemTip", data)
    end
end

function ItemTips.ShowEquipTip(data)
    if SL:GetValue("IS_PC_OPER_MODE") then
        FGUI:Open("Common_pc", "CommonEquipTip", data, nil, {classPath = "FGUILayout/Common/CommonEquipTip"})
    else
        FGUI:Open("Common", "CommonEquipTip", data)
    end
end

function ItemTips.CloseItemTips()
    FGUI:Close(SL:GetValue("IS_PC_OPER_MODE") and "Common_pc" or "Common", "CommonEquipTip")
    FGUI:Close(SL:GetValue("IS_PC_OPER_MODE") and "Common_pc" or  "Common", "CommonItemTip")
end



local BtnCfg = {
    [1] = {
        btnName     = "使用",
        func = function (data)
            local stata = righttoppanlData:GetState()
            stata._UseItemMakeIndex = data.MakeIndex
            righttoppanlData:SetState(stata)
            PetFusionDialogUtil.TryFusionConfirm(data, function(times)
                PetFusionDialogUtil.DoRequestUseItem(data, times)
            end)
        end
    },
    [2] = {
        btnName     = "佩戴",
        func = function (data)
            SL:RequestUseItem(data)
        end
    },
    [3] = {
        btnName     = "拆分",
        color       = "#93683b",
        func = function (data)
            local uiData = {
                itemData = data,
                maxNum = data.OverLap,
                dialogType = 1,
                btnNames = {"取消","确定"}
            }
            uiData.btnClicked = function(isOK,num)
                if isOK == 1 then
                    if num > 0 then

                        SL:RequestSplitItem(data, num)
                    end
                    FGUI:Close("Common", "CommonItemSplitDialog")
                elseif isOK == 2 then
                    FGUI:Close("Common", "CommonItemSplitDialog")
                end

             end
            FGUIFunction:OpenItemSplitPop(uiData)
        end
    },
    [4] = {
        btnName     = "放入", -- 仓库
        func        = function(data)
            FGUIFunction:RequestSaveItemToNpcStorageInCurPage(data)
        end
    },
    [5] = {
        btnName     = "取出", -- 仓库
        func        = function(data)
            SL:RequestPutOutStorageData(data)
        end
    },
    [6] = {
        btnName     = "丢弃",
        func        = function(itemData)
            FGUIFunction:DropItem(itemData)
        end
    },
    [7] = {
        btnName     = "卸下",
        color       = "#93683b",
        func = function(data)
            SL:TakeOffPlayerEquip(data)
        end
    },
    [9] = {
        btnName     = "取出", --面对面交易
        func        = function (data)
            local isMyLock = SL:GetValue("TRADE_MY_STATUS") == 1
            local isTargetLock = SL:GetValue("TRADE_TARGET_STATUS") == 1
            if isMyLock or isTargetLock then
               SL:ShowSystemTips(GET_STRING(90180031))
               return
            end
            SL:RemoveItemFromTrade(data.MakeIndex)
        end
    },
    [10] = {
        btnName     = "放入", --附加仓库
        func        = function (itemData)
            if SL:GetValue("STORAGE_EX_IS_FULL") then
			    SL:ShowSystemTips(GET_STRING(60010006))
			    return
		    end
            if itemData.OverLap > 1 then
            	-- 弹出数量输入
            	local data = {}
            	data.title = GET_STRING(90010006)
            	data.maxNum = itemData.OverLap
            	data.callback_yes = function (input)
            		local num = tonumber(input)
            		if num and num > 0 then
            			SL:RequestAddItemToStorageEx(itemData.MakeIndex, num)
            		end          
            	end
            	FGUIFunction:OpenCommonNumberInputPanel(data)
            else
            	-- 放入附加仓库
            	SL:RequestAddItemToStorageEx(itemData.MakeIndex, 1)
            end
        end
    },
    [11] = {
        btnName     = "取出", --附加仓库
        func        = function (slotInfo)
            if not slotInfo then return end
            if slotInfo.OverLap > 1 then
            	-- 弹出数量输入
            	local data = {}
            	data.title = GET_STRING(90010006)
            	data.maxNum = slotInfo.OverLap
            	data.callback_yes = function (input)
            		local num = tonumber(input)
            		if num and num > 0 then
            			SL:RequestRemoveItemFromStorageEx(slotInfo.Index, num, slotInfo.Params[1], slotInfo.Params[2])	
            		end          
            	end
            	FGUIFunction:OpenCommonNumberInputPanel(data)
            else
            	SL:RequestRemoveItemFromStorageEx(slotInfo.Index, 1, slotInfo.Params[1], slotInfo.Params[2])	
            end
        end
    },
    [12] = {
        btnName     = "上架", -- 摆摊上架
        func        = function (bagItem)
            SL:onLUAEvent(LUA_EVENT_STALL_OPEN_SHELF, bagItem)
        end
    },
    [13] = {
        btnName     = "外观对比",   -- 单独外观对比按钮
        func        = function(dataList)
            FGUI:Open("Common", "EquipComparePreviewTips", dataList)
        end,
    },
    [14] = {
        btnName     = "去上架",  -- 交易所上架
        func        = function(data)
            if not SL:GetValue("IS_PC_OPER_MODE") then
                FGUI:Open("ExChange", "ExChangeLaunchDialog", data)
            end
        end,
    },
    [-1] = {
        btnName  = "",
        func = function (data)
        end
    },
    [22] = {
        btnName  = "获取",
        func = function (data)
        end
    },
    [23] = {  -- 宠物装备脱下
        btnName  = "脱下",
        func = function (data)
            ssrMessage:sendmsgEx("PetSystemPay", "unTakeEquipPet",{MakeIndex = data.petEquipMakeIndex , mark = data.petMark})
        end
    },
    [24] = {  -- 宠物装备佩戴
        btnName  = "佩戴",
        func = function (data)
            ssrMessage:sendmsgEx("PetSystemPay", "takeEquipPet",{MakeIndex = data.petEquipMakeIndex , mark = data.petMark})
        end
    },
    [26] = {  -- 装备强化放入按钮
        btnName  = "放入",
        func = function (data)
            if data.duanZaoPage == 4 and data.msg then
                SL:ShowSystemTips(data.msg)
                return
            end
            if data.duanZaoPage == 4 and tonumber(data.StdMode) ~= 53 then
                SL:ShowSystemTips("组合主槽只能放入门甲！")
                return
            end
            ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessOne",{MakeIndex = data.MakeIndex , StdMode = data.StdMode,isbag = data.isbag})
        end
    },
    [27] = {  -- 装备强化材料放入按钮
        btnName  = "放入",
        func = function (data)
            if not data.isSelectEquip then
                SL:ShowSystemTips("请先放入强化装备！")
                return
            end
            if not EquipQHItemTab[data.itemID] then
                return
            end
            local minLv,maxLv = 0,999
            if EquipQHItemTab[data.itemID].level_arr then
                minLv,maxLv = EquipQHItemTab[data.itemID].level_arr[1],EquipQHItemTab[data.itemID].level_arr[2]
            end
            if data.SelectLv < minLv or data.SelectLv > maxLv then
                SL:ShowSystemTips("该道具不满足放入条件！")
                return
            end
            if EquipQHItemTab[data.itemID].limitpos then
                local isLimit = false
                for i,v in ipairs(EquipQHItemTab[data.itemID].limitpos) do
                    if v == data.SelectStdmode then
                        isLimit = true
                        break
                    end
                end
                if not isLimit then
                    SL:ShowSystemTips("请使用对应装备的道具！")
                    return
                end
            end
            local job = SL:GetValue("JOB") or 0
            if EquipQHItemTab[data.itemID].limitJob then
                local isLimit = false
                for i,v in ipairs(EquipQHItemTab[data.itemID].limitJob) do
                    if v == job then
                        isLimit = true
                        break
                    end
                end
                if not isLimit then
                    SL:ShowSystemTips("请使用职业的道具！")
                    return
                end
            end
            if EquipQHItemTab[data.itemID].limitLevel then
                local EquipQHData = EquipQHItemTab[data.itemID].limitLevel
                local isLimit = false
                local limitMinLv,limitMaxLv = EquipQHData[1],EquipQHData[2]
                local equipData = SL:GetValue("ITEM_DATA", data.SelectEquipID) or {}
                local equipLv = equipData.NeedLevel or 1
                if equipLv >= limitMinLv and equipLv <= limitMaxLv then
                    isLimit = true
                end
                if not isLimit then
                    SL:ShowSystemTips("请使用对应等级的合成石道具！")
                    return
                end
            end
            ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessTwo",{MakeIndex = data.MakeIndex , itemID = data.itemID})
        end
    },
    [28] = {  -- 装备强化放入按钮装备当材料使用
        btnName  = "放入",
        func = function (data)
            if data.duanZaoPage ~= 4 then
                return
            end
            if data.msg then
                SL:ShowSystemTips(data.msg)
                return 
            end
            if data.isEquipForMaterials and not data.isSelectEquip then
                SL:ShowSystemTips("请先放入门甲！")
                return
            end
            ssrMessage:sendmsgEx("EquipDuanZao", "getQHSuccessThree",{MakeIndex = data.MakeIndex , StdMode = data.StdMode,isbag = data.isbag})
        end
    },
    [29] = {  -- 分解
        btnName  = "分解",
        func = function (data)
            PetFusionDialogUtil.ShowDecomposeConfirm(data, function()
                ssrMessage:sendmsgEx("PetSystemPay", "fenjie", {
                    MakeIndex = data.MakeIndex,
                    StdMode = data.StdMode,
                    itemID = data.ID,
                })
            end)
        end
    },
}

function ItemTips.GetBtnCfg(btnType)
     return BtnCfg[btnType] or BtnCfg[-1]
end

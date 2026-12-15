local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local npcDialog = class("npcDialog", BaseFGUILayout)
local ItemUtil = SL:RequireFile("FGUILayout/Item/ItemUtil")
local ItemShow = SL:RequireFile("FGUILayout/Item/ItemShow")
local NpcList = require("game_config/NpcList")
local Language_cfg = require("game_config/cfgcsv/Language")
function npcDialog:Create()
    self._ui = FGUI:ui_delegate(self.component)
    self.btnList =  FGUI:ui_delegate(self._ui.btnlist)
    self.btnList2 =  FGUI:ui_delegate(self._ui.btnlist2)
    self.btnindexs = {}
    FGUI:SetCloseUIWhenClickOutside(self)
end
function npcDialog:Enter(initData)
    GuideMain.GuideNpc = self
    local IsPC = SL:GetValue("IS_PC_OPER_MODE")
    local npcid = initData.NPCId
    if self._taskModel then
        FGUI:UIModel_Unbind(self._taskModel)
    end
    self._taskModel = FGUI:UIModel_Bind(self._ui.graph_role)
    self._modelIndex = FGUI:UIModel_addLegoModel(self._taskModel, NpcList[npcid]['Appr'], nil, nil,Vector3.one * 1.4)
    FGUI:GTextField_setText(self._ui['npcname'], NpcList[npcid]['Name'])
    local LanguageIndex = NpcList[npcid]['NpcTalk']
    local context = Language_cfg[LanguageIndex]['Dec'] or ""
    FGUI:GRichTextField_setText(self._ui['content'], context)
    self.btnindexs = NpcList[npcid]['Function_Button']
    local shopid = NpcList[npcid]['Npc_Store']
    local Npc_map_Move = NpcList[npcid]["Npc_map_Move"]
    if initData.step then
        --0报名取消  1 2 进入战场
        if initData.step == 0 then
            self.btnindexs = {99,98,6,4}
        else
            self.btnindexs = {97,6,4}
        end
    end
    if #self.btnindexs > 4 then
        FGUI:GList_itemRenderer(self._ui.btnlist2,
            function (idx,item)
                local itemTitle = FGUI:GetChild(item,"title")
                local openBag = ""
                local openFun = ""
                if self.btnindexs[idx+1] == 1 then
                    FGUI:GRichTextField_setText(itemTitle, "强化")
                    if IsPC then
                        openBag = "A_EquipDuanZaoPC"
                        openFun = "PcEquipDuanZao"
                    else
                        openBag = "A_EquipDuanZao"
                        openFun = "EquipDuanZao"
                    end 
                end
                if self.btnindexs[idx+1] == 3 then
                    FGUI:GRichTextField_setText(itemTitle, "仓库")
                    if IsPC then
                        openBag = "Bag_pc"
                        openFun = "PCStoragePanel"
                    else
                        openBag = "Bag"
                        openFun = "StoragePanel"
                    end
                end
                if self.btnindexs[idx+1] == 4 then
                    FGUI:GRichTextField_setText(itemTitle, "结束对话")
                end
                if self.btnindexs[idx+1] == 12 then
                    FGUI:GRichTextField_setText(itemTitle, "首饰合成")
                    openBag = "Apanl"
                    openFun = "MakeSystem"
                end
                if self.btnindexs[idx+1] == 13 then
                    FGUI:GRichTextField_setText(itemTitle, "首饰升级")
                    openBag = "Apanl"
                    openFun = "MakeSystem"
                end
                if self.btnindexs[idx+1] == 14 then
                    FGUI:GRichTextField_setText(itemTitle, "首饰加工")
                    openBag = "Disassemble"
                    openFun = "JewelryCraftPanel"
                end
                if self.btnindexs[idx+1] == 5 then
                    FGUI:GRichTextField_setText(itemTitle, "打开商店")
                end
                if self.btnindexs[idx+1] >= 6 and self.btnindexs[idx+1] <= 10 then
                    local mapName = ""
                    for i=1,#Npc_map_Move do
                        if Npc_map_Move[i][1] == self.btnindexs[idx+1] then
                            mapName = Npc_map_Move[i][2]
                        end
                    end
                    FGUI:GRichTextField_setText(itemTitle, "传送"..mapName)
                end
                if self.btnindexs[idx+1] == 99 then
                    FGUI:GRichTextField_setText(itemTitle, "报名")
                end
                if self.btnindexs[idx+1] == 98 then
                    FGUI:GRichTextField_setText(itemTitle, "取消报名")
                end
                if self.btnindexs[idx+1] == 97 then
                    FGUI:GRichTextField_setText(itemTitle, "进入战场")
                end
                if self.btnindexs[idx+1] == 96 or self.btnindexs[idx+1] == 95 then
                    FGUI:GRichTextField_setText(itemTitle, "退出战场")
                end
                if self.btnindexs[idx+1] == 90 then
                    FGUI:GRichTextField_setText(itemTitle, "领取内测奖励")
                end
                FGUI:setOnClickEvent(item, function()
                    if self.btnindexs[idx+1] == 3 then
                        ssrMessage:sendmsgEx("bag", "toOpenStorage", { isPC = IsPC })
                    elseif self.btnindexs[idx+1] == 5 then
                        ssrMessage:sendmsgEx("npcDialog", "toOpenShop", shopid)
                    elseif self.btnindexs[idx+1] >= 6 and self.btnindexs[idx+1] <= 10 then
                        ssrMessage:sendmsgEx("npcDialog", "gotoNewMap", {btnID = self.btnindexs[idx+1], mapMoveData = Npc_map_Move })
                    elseif self.btnindexs[idx+1] == 4 then
                    elseif self.btnindexs[idx+1] == 90 then
                        ssrMessage:sendmsgEx("BetaReward", "claim", {})
                    elseif self.btnindexs[idx+1] == 99 then
                        if npcid == 180 then
                            ssrMessage:sendmsgEx("factionWar", "registr")
                        end
                        if npcid == 114 then
                            ssrMessage:sendmsgEx("slz_factionWar", "registr",{NpcID = npcid })
                        end
                        if npcid == 110 then
                            ssrMessage:sendmsgEx("slz_factionWar", "registr",{NpcID = npcid })
                        end
                    elseif self.btnindexs[idx+1] == 98 then
                        if npcid == 180 then
                            ssrMessage:sendmsgEx("factionWar", "canCelRegistr")
                        end
                        if npcid == 114 then
                            ssrMessage:sendmsgEx("slz_factionWar", "canCelRegistr",{NpcID = npcid })
                        end
                        if npcid == 110 then
                            ssrMessage:sendmsgEx("slz_factionWar", "canCelRegistr",{NpcID = npcid })
                        end
                    elseif self.btnindexs[idx+1] == 97 then
                        ssrMessage:sendmsgEx("factionWar", "toEnterMap")
                    elseif self.btnindexs[idx+1] == 96 then
                        ssrMessage:sendmsgEx("factionWar", "exitMap")
                    elseif self.btnindexs[idx+1] == 95 then
                        ssrMessage:sendmsgEx("slz_factionWar", "exitMap")
                    else
                        local openArgs = {}
                        if self.btnindexs[idx+1] == 14 then
                            openArgs = { openTab = 2 }
                        end
                        FGUI:Open(openBag, openFun, openArgs, FGUI_LAYER.NORMAL, {destroyTime = 1})
                        if IsPC and self.btnindexs[idx+1] == 1 then
                            FGUI:Open("Bag_pc", "PCEquipBar",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                        end
                    end
                    FGUI:Close("NpcDialog","npcDialog")
                end)
            end)
        FGUI:GList_setNumItems(self._ui.btnlist2, #self.btnindexs)
        FGUI:setVisible(self._ui.btnlist2,true) 
        FGUI:setVisible(self._ui.btnlist,false) 
    else
        if #self.btnindexs == 1 and self.btnindexs[1] == 5 and shopid then
            ssrMessage:sendmsgEx("npcDialog", "toOpenShop", shopid)
            FGUI:Close("NpcDialog","npcDialog")
        else
            FGUI:GList_itemRenderer(self._ui.btnlist,
                function (idx,item)
                    local itemTitle = FGUI:GetChild(item,"title")
                    local openBag = ""
                    local openFun = ""
                    if self.btnindexs[idx+1] == 11 then
                        FGUI:GRichTextField_setText(itemTitle, "合成")
                        if IsPC then
                            openBag = "A_EquipDuanZaoPC"
                            openFun = "PcEquipDuanZao"
                        else
                            openBag = "A_EquipDuanZao"
                            openFun = "EquipDuanZao"
                        end
                    end
                    if self.btnindexs[idx+1] == 1 then
                        FGUI:GRichTextField_setText(itemTitle, "强化")
                        if IsPC then
                            openBag = "A_EquipDuanZaoPC"
                            openFun = "PcEquipDuanZao"
                        else
                            openBag = "A_EquipDuanZao"
                            openFun = "EquipDuanZao"
                        end
                    end
                    if self.btnindexs[idx+1] == 2 then
                        FGUI:GRichTextField_setText(itemTitle, "装备继承")
                        openBag = "Disassemble"
                        openFun = "EquipInheritPanel"
                    end
                    if self.btnindexs[idx+1] == 12 then
                        FGUI:GRichTextField_setText(itemTitle, "首饰合成")
                        openBag = "Apanl"
                        openFun = "MakeSystem"
                    end
                    if self.btnindexs[idx+1] == 13 then
                        FGUI:GRichTextField_setText(itemTitle, "首饰升级")
                        openBag = "Apanl"
                        openFun = "MakeSystem"
                    end
                    if self.btnindexs[idx+1] == 14 then
                        FGUI:GRichTextField_setText(itemTitle, "首饰加工")
                        openBag = "Disassemble"
                        openFun = "JewelryCraftPanel"
                    end
                    if self.btnindexs[idx+1] == 3 then
                        FGUI:GRichTextField_setText(itemTitle, "仓库")
                        if IsPC then
                            openBag = "Bag_pc"
                            openFun = "PCStoragePanel"
                        else
                            openBag = "Bag"
                            openFun = "StoragePanel"
                        end
                    end
                    if self.btnindexs[idx+1] == 4 then
                        FGUI:GRichTextField_setText(itemTitle, "结束对话")
                    end
                    if self.btnindexs[idx+1] == 5 then
                        FGUI:GRichTextField_setText(itemTitle, "打开商店")
                    end
                    if self.btnindexs[idx+1] >= 6 and self.btnindexs[idx+1] <= 10 then
                        local mapName = ""
                        for i=1,#Npc_map_Move do
                            if Npc_map_Move[i][1] == self.btnindexs[idx+1] then
                                mapName = Npc_map_Move[i][2]
                            end
                        end
                        FGUI:GRichTextField_setText(itemTitle, "传送"..mapName)
                    end
                    if self.btnindexs[idx+1] == 99 then
                        FGUI:GRichTextField_setText(itemTitle, "报名")
                    end
                    if self.btnindexs[idx+1] == 98 then
                        FGUI:GRichTextField_setText(itemTitle, "取消报名")
                    end
                    if self.btnindexs[idx+1] == 97 then
                        FGUI:GRichTextField_setText(itemTitle, "进入战场")
                    end
                    if self.btnindexs[idx+1] == 96 or self.btnindexs[idx+1] == 95 then
                        FGUI:GRichTextField_setText(itemTitle, "退出战场")
                    end
                    if self.btnindexs[idx+1] == 90 then
                        FGUI:GRichTextField_setText(itemTitle, "领取内测奖励")
                    end
                    FGUI:setOnClickEvent(item, function()
                        if self.btnindexs[idx+1] == 3 then
                        ssrMessage:sendmsgEx("bag", "toOpenStorage", { isPC = IsPC })
                    elseif self.btnindexs[idx+1] == 5 then
                            ssrMessage:sendmsgEx("npcDialog", "toOpenShop", shopid)
                        elseif self.btnindexs[idx+1] >= 6 and self.btnindexs[idx+1] <= 10 then
                            --传送
                            ssrMessage:sendmsgEx("npcDialog", "gotoNewMap", {btnID = self.btnindexs[idx+1], mapMoveData = Npc_map_Move })
                        elseif self.btnindexs[idx+1] == 4 then
                        elseif self.btnindexs[idx+1] == 90 then
                            ssrMessage:sendmsgEx("BetaReward", "claim", {})
                        elseif self.btnindexs[idx+1] == 99 then
                                                        --报名
                            if npcid == 180 then
                                ssrMessage:sendmsgEx("factionWar", "registr")
                            end
                            if npcid == 114 then
                                ssrMessage:sendmsgEx("slz_factionWar", "registr",{NpcID = npcid })
                            end
                            if npcid == 110 then
                                ssrMessage:sendmsgEx("slz_factionWar", "registr",{NpcID = npcid })
                            end
                        elseif self.btnindexs[idx+1] == 98 then
                            --报名
                            --报名
                            if npcid == 180 then
                                ssrMessage:sendmsgEx("factionWar", "canCelRegistr")
                            end
                            if npcid == 114 then
                                ssrMessage:sendmsgEx("slz_factionWar", "canCelRegistr",{NpcID = npcid })
                            end
                            if npcid == 110 then
                                ssrMessage:sendmsgEx("slz_factionWar", "canCelRegistr",{NpcID = npcid })
                            end
                        elseif self.btnindexs[idx+1] == 97 then
                            --进入战场
                            ssrMessage:sendmsgEx("factionWar", "toEnterMap")
                        elseif self.btnindexs[idx+1] == 96 then
                            --退出战场
                            ssrMessage:sendmsgEx("factionWar", "exitMap")
                        elseif self.btnindexs[idx+1] == 95 then
                            --退出战场
                            ssrMessage:sendmsgEx("slz_factionWar", "exitMap")
                        else
                            local openArgs = {}
                            if self.btnindexs[idx+1] == 11 then
                                openArgs = 1
                            elseif self.btnindexs[idx+1] == 1 then
                                openArgs = 2
                            elseif self.btnindexs[idx+1] == 14 then
                                openArgs = { openTab = 2 }
                            end
                            FGUI:Open(openBag, openFun, openArgs, FGUI_LAYER.NORMAL, {destroyTime = 1})
                            if IsPC and self.btnindexs[idx+1] == 1 then
                                FGUI:Open("Bag_pc", "PCEquipBar",{},FGUI_LAYER.NORMAL,{destroyTime = 0.1})
                            end
                        end
                        FGUI:Close("NpcDialog","npcDialog")
                    end)
                end)
            FGUI:GList_setNumItems(self._ui.btnlist, #self.btnindexs)
            FGUI:setVisible(self._ui.btnlist2,false) 
            FGUI:setVisible(self._ui.btnlist,true) 
        end
    end
end

function npcDialog:Exit()
    GuideMain.GuideNpc = ""
end

function npcDialog:openLoopTask()
    FGUI:Open("NpcDialog", "loopTask",{},FGUI_LAYER.NORMAL,{destroyTime = 1})
end
function npcDialog:openStorage(data)
    data = data or {}
    local isPC = data.isPC
    if isPC == nil then
        isPC = SL:GetValue("IS_PC_OPER_MODE")
    end
    local openArgs = data.openArgs
    if isPC then
        FGUI:Open("Bag_pc", "PCStoragePanel", openArgs, FGUI_LAYER.NORMAL, { destroyTime = 1 })
    else
        FGUI:Open("Bag", "StoragePanel", openArgs or {}, FGUI_LAYER.NORMAL, { destroyTime = 1 })
    end
end

function npcDialog:update(data)
    FGUI:Open("NpcDialog", "npcDialog",data,FGUI_LAYER.NORMAL,{destroyTime = 1})
end



return npcDialog
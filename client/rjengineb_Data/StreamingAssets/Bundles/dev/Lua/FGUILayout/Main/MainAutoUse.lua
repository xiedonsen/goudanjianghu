local ssplit = string.split

local BaseFGUILayout = requireFGUI("BaseFGUILayout")
local MainAutoUse = class("MainAutoUse", BaseFGUILayout)

local BOX_COUNT = 4
local SAVE_KEY = "AutoBar"

local HANDLE_CFG = {
    [1] = {idx = 1, id = SLDefine.SET_FUNC.PLAYER_AUTO_HP, key = "SETTING_PLAYER_AUTO_HP_VALUE"},
    [2] = {idx = 2, id = SLDefine.SET_FUNC.PLAYER_AUTO_MP, key = "SETTING_PLAYER_AUTO_MP_VALUE"},
    [3] = {idx = 3, id = SLDefine.SET_FUNC.PET_AUTO_HP, key = "SETTING_PET_AUTO_HP_VALUE"},
    [4] = {idx = 4, id = SLDefine.SET_FUNC.PET_AUTO_MP, key = "SETTING_PET_AUTO_MP_VALUE"},
}

function MainAutoUse:Create(enable)
    self._enable = enable
    if not self._enable then return end
    FGUI:setFairyBatching(self.component, true)
	self._ui = FGUI:ui_delegate(self.component)

    self._box1 = FGUIFunction:BindClass(self._ui.QuickUseBox1, "Main/AutoUseBox")
    self._box2 = FGUIFunction:BindClass(self._ui.QuickUseBox2, "Main/AutoUseBox")
    self._box3 = FGUIFunction:BindClass(self._ui.QuickUseBox3, "Main/AutoUseBox")
    self._box4 = FGUIFunction:BindClass(self._ui.QuickUseBox4, "Main/AutoUseBox")

    self._boxs = {self._box1, self._box2, self._box3, self._box4}
    self.settingMap = {}
    self.idMaps = {}
    self.quickBarIds = {}


    for idx = 1, BOX_COUNT do
        local box = self._boxs[idx]
        box:Create(self, idx)
    end

    self:InitData()
end

function MainAutoUse:Enter()
    if not self._enable then return end
	self:RegisterEvent()

    for idx = 1, BOX_COUNT do
        local box = self._boxs[idx]
        box:Enter()
    end
end

function MainAutoUse:Exit()
    if not self._enable then return end
	self:RemoveEvent()

    for idx = 1, BOX_COUNT do
        local box = self._boxs[idx]
        box:Exit()
    end
end

function MainAutoUse:Destroy()
    if not self._enable then return end
    self._ui = nil

    for idx = 1, BOX_COUNT do
        local box = self._boxs[idx]
        box:Destroy()
    end
end


--------------------------------------------------------------------------------

function MainAutoUse:InitData()
    local function setIdData(index)
        local settingData = HANDLE_CFG[index]
        if not settingData or not settingData.key then return end
        local ids = SL:GetValue(settingData.key)
        local idMap = self.idMaps[index]
        if not idMap then
            idMap = {}
            self.idMaps[index] = idMap
        end
        self.settingMap[settingData.id] = settingData
        for k, idStr in pairs(ids) do
            local id = tonumber(idStr)
            if id then
                idMap[id] = k
            end
        end
    end
    for idx = 1, BOX_COUNT do
        setIdData(idx)
    end

    self:InitSaveData()
end

function MainAutoUse:InitSaveData()
    local saveIdStr = SL:GetLocalString(SAVE_KEY) or ""
    local saveIdStrs = ssplit(saveIdStr, "|")
    -- 配置变更时校验移除
    for i = 1, BOX_COUNT do
        local id = tonumber(saveIdStrs[i]) or nil
        if id and not self.idMaps[i][id] then id = nil end
        self.quickBarIds[i] = id

        local box = self._boxs[i]
        box:SetItem(id)
    end
end

function MainAutoUse:ShowSelect(index, x, y)
    FGUI:Open("Setting", "SettingPanel", FGUIDefine.SettingPage.Fight)
    local config = HANDLE_CFG[index]
    if config then
        FGUI:Open("Setting", "SettingSetItemOrderPanel", config)
    end
end


function MainAutoUse:SetItemIndex(boxIndex, itemIndex)
    local curIndex = self.quickBarIds[boxIndex]
    if curIndex ~= itemIndex then 
        self.quickBarIds[boxIndex] = itemIndex
        self:SaveQuickIds()
    end
end

function MainAutoUse:SaveQuickIds()
    local str = ""
    for i = 1, BOX_COUNT do
        str = str .. (self.quickBarIds[i] or "") .. "|"
    end
    SL:SetLocalString(SAVE_KEY, str)
end

function MainAutoUse:OnSettingInit()
    self:InitData()
end

function MainAutoUse:OnItemInit()
    for idx = 1, BOX_COUNT do
        local box = self._boxs[idx]
        box:UpdateCount()
    end
end

function MainAutoUse:OnItemAutoUse(itemID, settingId)
    local config = self.settingMap[settingId]
    if not config then return end
    local idx = config.idx
    local box = self._boxs[idx]
    if not box then return end
    local idMap = self.idMaps[idx]
    if not idMap or not idMap[itemID] then return end
    self:SetItemIndex(idx, itemID, true)
    box:SetItem(itemID)
end


-----------------------------------注册事件--------------------------------------
function MainAutoUse:RegisterEvent()
    SL:RegisterLUAEvent(LUA_EVENT_BAG_ITEM_INIT, "MainAutoUse", handler(self, self.OnItemInit))
    SL:RegisterLUAEvent(LUA_EVENT_SETTING_INIT, "MainAutoUse", handler(self, self.OnSettingInit))
    SL:RegisterLUAEvent(LUA_EVENT_ITEM_ROBOT_AUTO_USE, "MainAutoUse", handler(self, self.OnItemAutoUse))
end

function MainAutoUse:RemoveEvent()
    SL:UnRegisterLUAEvent(LUA_EVENT_BAG_ITEM_INIT, "MainAutoUse")
    SL:UnRegisterLUAEvent(LUA_EVENT_SETTING_INIT, "MainAutoUse")
    SL:UnRegisterLUAEvent(LUA_EVENT_ITEM_ROBOT_AUTO_USE, "MainAutoUse")
end


return MainAutoUse
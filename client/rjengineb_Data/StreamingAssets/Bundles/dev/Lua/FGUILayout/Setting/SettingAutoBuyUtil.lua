local SettingAutoBuyUtil = {}

local THRESHOLD_U = { 119, 120, 121, 123, 122 }
local TYPE_U = { 129, 130, 131, 132, 133 }
local INPUT_KEYS = {
    "autoBuyRedCount",
    "autoBuyBlueCount",
    "autoBuyRationCount",
    "autoBuyPetRedCount",
    "autoBuyArrowCount",
}
local COMBO_KEYS = {
    "redBuyTypeCombo",
    "blueBuyTypeCombo",
    "rationBuyTypeCombo",
    "petRedBuyTypeCombo",
    "arrowBuyTypeCombo",
}
local TYPE_NAMES = {
    { "金疮药(小)", "金疮药(中)", "金疮药(大)", "金疮药(超)", "精炼九转丹" },
    { "人参", "野山参", "雪原参", "益元参", "精炼千年雪参" },
    { "小麦", "麻雀肉", "羚羊肉", "野猪肉" },
    { "兽灵药小", "兽灵药中", "兽灵药大", "灵兽九转丹" },
    { "雕翎箭", "狼牙箭", "破甲锥", "透骨钉", "奔雷", "紫电" },
}
-- 元宝药选时弹确认（与5.28一致）
local YB_PICK = {
    [1] = { [4] = true },  -- 精炼九转丹，第5项，idx=4
    [2] = { [4] = true },  -- 精炼千年雪参，第5项，idx=4
    [4] = { [3] = true },  -- 灵兽九转丹，第4项，idx=3
}

local function readU(key, default)
    local v = tonumber(SL:GetValue("U", key))
    if not v then
        return default
    end
    return v
end

local function sendThreshold(page, count)
    SL:SendNetMsg(97007, page, count, 0, "")
end

local function sendType(page, typeIdx)
    SL:SendNetMsg(97008, page, typeIdx, 0, "")
end

local function bindThresholdInput(ui, page)
    local key = INPUT_KEYS[page]
    local input = ui[key]
    if not input then
        return
    end
    local uNum = THRESHOLD_U[page]
    FGUI:GTextInput_setText(input, tostring(readU(uNum, 0)))
    FGUI:GTextInput_setOnChanged(input, function(context)
        local n = tonumber(FGUI:GTextInput_getText(context.sender)) or 0
        if n < 0 then n = 0 end
        if n > 999 then n = 999 end
        FGUI:GTextInput_setText(context.sender, tostring(n))
        sendThreshold(page, n)
    end)
end

local function bindTypeCombo(ui, page, lastIdxRef)
    local combo = ui[COMBO_KEYS[page]]
    if not combo then
        return
    end
    local names = TYPE_NAMES[page]
    local maxIdx = #names - 1
    local uNum = TYPE_U[page]
    local curIdx = readU(uNum, 0)
    if curIdx < 0 then curIdx = 0 end
    if curIdx > maxIdx then curIdx = 0 end
    lastIdxRef[page] = curIdx
    FGUI:GComboBox_setItems(combo, names)
    FGUI:GComboBox_setSelectedIndex(combo, curIdx)
    FGUI:GComboBox_setOnChangeCallback(combo, function()
        if lastIdxRef.silent then
            return
        end
        local idx = FGUI:GComboBox_getSelectedIndex(combo) or 0
        if idx < 0 then idx = 0 end
        if idx > maxIdx then idx = maxIdx end
        local needConfirm = YB_PICK[page] and YB_PICK[page][idx]
        local function doSave()
            lastIdxRef[page] = idx
            sendType(page, idx)
        end
        if not needConfirm then
            doSave()
            return
        end
        local tcdata = {}
        tcdata.title = "提示"
        tcdata.str = "该道具自动补货时将消耗元宝（优先绑定元宝），是否确定？"
        tcdata.btnDesc = { "确定", "取消" }
        tcdata.callback = function(tag)
            if tag == 1 then
                doSave()
            else
                lastIdxRef.silent = true
                FGUI:GComboBox_setSelectedIndex(combo, lastIdxRef[page] or 0)
                lastIdxRef.silent = false
            end
        end
        SL:OpenCommonDialog(tcdata)
    end)
end

function SettingAutoBuyUtil.Init(ui)
    if not ui then
        return
    end
    local lastIdx = { silent = false }
    for page = 1, 5 do
        bindThresholdInput(ui, page)
        bindTypeCombo(ui, page, lastIdx)
    end
end

return SettingAutoBuyUtil
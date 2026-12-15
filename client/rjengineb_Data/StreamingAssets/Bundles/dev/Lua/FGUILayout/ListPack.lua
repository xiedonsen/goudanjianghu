--- FGUI:GList 包装
--- 将GList对象分装,通过指定的itemClassPath路径,将List中创建的item对象自动转换成对应item类对象
--- item类对象生命周期接口:
--- Create(arg)     (可选接口)当item首次创建时调用,arg为ListPack创建时传入参数,通常可用于父对象绑定
--- Enter()         (可选接口)当item进入显示状态时调用
--- Refresh(data)   (必选接口)当item处于显示状态,且对应数据改变时调用
--- Exit()          (可选接口)当item离开显示状态时调用
--- Destroy()       (可选接口)当item不再使用时调用,由ListPack:Destroy接口控制

local tinsert = table.insert
local tremove = table.remove
local tclear = table.clear
local ListPack = class("ListPack")

function ListPack:ctor(list, itemClassPath, arg)
    self._list = list
    self._classPath = itemClassPath
    self._arg = arg
    self._items = {}
    self._useds = {}
    self._tempUseds = {}

    self._datas = nil
    self._num = 0
    FGUI:GList_itemRenderer(list, handler(self, self._itemRender))
end

-- 设置数据源(数据数组)
function ListPack:SetDatas(datas, num)
    self._datas = datas
    self._num = num or (datas and #datas or 0)

    FGUI:GList_setNumItems(self._list, self._num)
    FGUI:GList_setSelectedIndex(self._list, -1)
    -- 清理未使用的item
    for id, _item in pairs(self._useds) do
        if not self._tempUseds[id] then
            if _item.Exit then
                _item:Exit()
            end
        end
    end
    self._useds, self._tempUseds = self._tempUseds, self._useds
    tclear(self._tempUseds)
end

function ListPack:GetDatas()
    return self._datas
end

function ListPack:GetNum()
    return self._num
end

-- 向缓存数据源添加数据(虚列表不可使用)
-- index: =nil时为末尾 (从1开始)
function ListPack:AddData(data, index)
    if not self._datas then return end
    local item
    if index then
        tinsert(self._datas, index, data)
        item = FGUI:GList_getFromPool(self._list)
        FGUI:AddChildAt(self._list, item, index - 1)
    else
        tinsert(self._datas, data)
        item = FGUI:GList_addItemFromPool(self._list)
    end
    self._num = self._num + 1
    local id = FGUI:GetID(item)
    local _item = self:_itemBind(item, id)
    if not self._useds[id] then
        self._useds[id] = _item
        if _item.Enter then
            _item:Enter()
        end
    end
    _item:Refresh(data)
end

-- 向缓存数据源移除数据(虚列表不可使用)
function ListPack:RemoveData(data)
    if not self._datas then return end
    for k, v in pairs(self._datas) do
        if v == data then
            self:RemoveDataAt(k)
            return
        end
    end
end

-- 向缓存数据源移除数据(虚列表不可使用)
-- index(从1开始)
function ListPack:RemoveDataAt(index)
    if not self._datas then return end
    if index > self._num then return end
    tremove(self._datas, index)
    self._num = self._num - 1
    local item = FGUI:GetChildAt(self._list, index - 1)
    if not item then return end
    local id = FGUI:GetID(item)
    FGUI:GList_removeChildToPool(self._list, item)
    local _item = self._useds[id]
    if _item then
        if _item.Exit then
            _item:Exit()
        end
        self._useds[id] = nil
    end
end

-- 更新缓存数据源指定数据(虚列表不可使用)
-- index(从1开始)
function ListPack:UpdateDataAt(data, index)
    if not self._datas then return end
    self._datas[index] = data
    local item = FGUI:GetChildAt(self._list, index - 1)
    if not item then return end
    local id = FGUI:GetID(item)
    local _item = self._useds[id]
    if _item then
        _item:Refresh(data)
    end
end

-- 获取所有item对象(含未使用)
function ListPack:GetItems()
    return self._items
end
-- 获取所有正在使用的item对象
function ListPack:GetUsedItems()
    return self._useds
end


function ListPack:Clear()
    self:SetDatas(nil)
end

function ListPack:Destroy()
    self:Clear()
    for k, _item in pairs(self._items) do
        if _item.Destroy then
            _item:Destroy()
        end
    end
    tclear(self._items)
    self._list = nil
end



------------------------------------------------------


function ListPack:_itemRender(index, item)
    if not self._datas then return end
    local id = FGUI:GetID(item)
    local _item = self:_itemBind(item, id)
    if not self._useds[id] then
        if _item.Enter then
            _item:Enter()
        end
    else
        self._useds[id] = nil
    end
    self._tempUseds[id] = _item
    _item:Refresh(self._datas[index + 1])
end

function ListPack:_itemBind(item, id)
    id = id or FGUI:GetID(item)
    local _item = self._items[id]
    if not _item then 
        _item = FGUIFunction:BindClass(item, self._classPath)
        if _item.Create then
            _item:Create(self._arg)
        end
        self._items[id] = _item
    end
    return _item
end

return ListPack
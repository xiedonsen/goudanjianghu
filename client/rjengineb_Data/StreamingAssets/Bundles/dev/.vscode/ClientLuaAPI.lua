---设置列表项渲染回调
---* widget    列表组件
---* callback    渲染回调(index, item)
---@param widget table
---@param callback function
function FGUI:GList_itemRenderer(widget, callback) end;

---设置列表项提供器
---* widget    列表组件
---* callback    回调(index)
---@param widget table
---@param callback function
function FGUI:GList_itemProvider(widget, callback) end;

---获取是否折叠不可见项
---* widget    列表组件
---@param widget table
---@return boolean
function FGUI:GList_getFoldInvisibleItems(widget) end;

---设置是否折叠不可见项
---* widget    列表组件
---* value    是否折叠
---@param widget table
---@param value boolean
function FGUI:GList_setFoldInvisibleItems(widget, value) end;

---获取选择模式
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getSelectionMode(widget) end;

---设置选择模式
---* widget    列表组件
---* mode    选择模式(0:单选 1:多选 2:单击多选 3:无)
---@param widget table
---@param mode number
function FGUI:GList_setSelectionMode(widget, mode) end;

---获取点击自动滚动
---* widget    列表组件
---@param widget table
---@return boolean
function FGUI:GList_getScrollItemToViewOnClick(widget) end;

---设置点击自动滚动
---* widget    列表组件
---* value    是否启用
---@param widget table
---@param value boolean
function FGUI:GList_setScrollItemToViewOnClick(widget, value) end;

---获取列表项点击事件监听
---* widget    列表组件
---@param widget table
---@return function
function FGUI:GList_getOnClickItemListener(widget) end;

---添加点击项事件
---* widget    列表组件
---* func    点击回调
---@param widget table
---@param func function
function FGUI:GList_addOnClickItemEvent(widget, func) end;

---获取列表右键点击事件监听
---* widget    列表组件
---@param widget table
---@return function
function FGUI:GList_getOnRightClickItemListener(widget) end;

---获取默认项模板
---* widget    列表组件
---@param widget table
---@return string
function FGUI:GList_getDefaultItem(widget) end;

---设置默认项模板
---* widget    列表组件
---* url    子项资源路径
---@param widget table
---@param url string
function FGUI:GList_setDefaultItem(widget, url) end;

---获取布局类型
---* widget    列表组件
---@param widget table
---@return number    布局类型
function FGUI:GList_getLayout(widget) end;

---设置布局类型
---* widget    列表组件
---* layout    布局类型(0:单列 1:单行 2:水平流式 3:垂直流式 4:分页)
---@param widget table
---@param layout number
function FGUI:GList_setLayout(widget, layout) end;

---获取列表行数
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getLineCount(widget) end;

---设置列表行数
---* widget    列表组件
---* count    要设置的行数
---@param widget table
---@param count number
function FGUI:GList_setLineCount(widget, count) end;

---获取列表列数
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getColumnCount(widget) end;

---设置列表列数
---* widget    列表组件
---* count    要设置的列数
---@param widget table
---@param count number
function FGUI:GList_setColumnCount(widget, count) end;

---获取行间距
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getLineGap(widget) end;

---设置行间距
---* widget    列表组件
---* gap    要设置的行间距(像素)
---@param widget table
---@param gap number
function FGUI:GList_setLineGap(widget, gap) end;

---获取列间距
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getColumnGap(widget) end;

---设置列间距
---* widget    列表组件
---* gap    要设置的列间距(像素)
---@param widget table
---@param gap number
function FGUI:GList_setColumnGap(widget, gap) end;

---获取水平对齐方式
---* widget    列表组件
---@param widget table
---@return number    对齐方式
function FGUI:GList_getAlign(widget) end;

---设置水平对齐方式
---* widget    列表组件
---* align    对齐方式(0:左 1:中 2:右)
---@param widget table
---@param align number
function FGUI:GList_setAlign(widget, align) end;

---获取垂直对齐方式
---* widget    列表组件
---@param widget table
---@return number    垂直对齐方式
function FGUI:GList_getVerticalAlign(widget) end;

---设置垂直对齐方式
---* widget    列表组件
---* align    对齐方式(0:上 1:中 2:下)
---@param widget table
---@param align number
function FGUI:GList_setVerticalAlign(widget, align) end;

---获取item自适应状态
---* widget    列表组件
---@param widget table
---@return boolean
function FGUI:GList_getAutoResizeItem(widget) end;

---设置item自适应状态
---* widget    含义
---* value    含义
---@param widget 类型
---@param value 类型
function FGUI:GList_setAutoResizeItem(widget, value) end;

---获取默认item尺寸
---* widget    列表组件
---@param widget table
---@return int, int
function FGUI:GList_getDefaultItemSize(widget) end;

---设置默认Item尺寸
---* widget    列表组件
---* width    宽度(默认100)
---* height    高度(默认100)
---@param widget table
---@param width number
---@param height number
function FGUI:GList_setDefaultItemSize(widget, width, height) end;

---从对象池获取item
---* widget    列表组件
---* url    item资源路径
---@param widget table
---@param url string
---@return table
function FGUI:GList_getFromPool(widget, url) end;

---从对象池添加item
---* widget    列表组件
---* url    item资源路径(默认使用默认item)
---@param widget table
---@param url string
---@return table
function FGUI:GList_addItemFromPool(widget, url) end;

---移除item到对象池
---* widget    列表组件
---* index    要移除的item索引(从0开始)
---@param widget table
---@param index number
function FGUI:GList_removeChildToPoolAt(widget, index) end;

---移除指定item到对象池
---* widget    列表组件
---* child    要移除的item对象
---@param widget table
---@param child table
function FGUI:GList_removeChildToPool(widget, child) end;

---移除范围item到对象池
---* widget    列表组件
---* beginIndex    开始索引(默认0)
---* endIndex    结束索引(默认-1表示全部)
---@param widget table
---@param beginIndex number
---@param endIndex number
function FGUI:GList_removeChildrenToPool(widget, beginIndex, endIndex) end;

---获取当前选中索引
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getSelectedIndex(widget) end;

---设置当前选中索引
---* widget    列表组件
---* index    要选中的索引(从0开始)
---@param widget table
---@param index number
function FGUI:GList_setSelectedIndex(widget, index) end;

---获取选中索引列表
---* widget    列表组件
---@param widget table
---@return table
function FGUI:GList_getSelection(widget) end;

---添加选中item
---* widget    列表组件
---* index    要选中的索引(从0开始)
---* scrollItToView    是否滚动到视图(默认false)
---@param widget table
---@param index number
---@param scrollItToView boolean
function FGUI:GList_addSelection(widget, index, scrollItToView) end;

---移除item选中状态
---* widget    列表组件
---* index    item索引(从0开始)
---@param widget table
---@param index number
function FGUI:GList_removeSelection(widget, index) end;

---清除所有选中
---* widget    列表组件
---@param widget table
function FGUI:GList_clearSelection(widget) end;

---选中所有item
---* widget    列表组件
---@param widget table
function FGUI:GList_selectAll(widget) end;

---列表反选item
---* widget    列表组件
---@param widget table
function FGUI:GList_selectReverse(widget) end;

---启用选择焦点事件
---* widget    列表组件
---* enable    是否启用
---@param widget table
---@param enable boolean
function FGUI:GList_enableSelectionFocusEvents(widget, enable) end;

---列表启用方向键导航
---* widget    列表组件
---* enable    是否启用
---@param widget table
---@param enable boolean
function FGUI:GList_enableArrowKeyNavigation(widget, enable) end;

---处理方向键导航
---* widget    列表组件
---* dir    方向(1:上 3:右 5:下 7:左)
---@param widget table
---@param dir number
---@return number
function FGUI:GList_handleArrowKey(widget, dir) end;

---调整列表尺寸
---* widget    列表组件
---* itemCount    item数量
---* minSize    最小尺寸
---@param widget table
---@param itemCount number
---@param minSize number
function FGUI:GList_resizeToFit(widget, itemCount, minSize) end;

---滚动到指定item
---* widget    列表组件
---* index    item索引(从0开始)
---* ani    是否使用动画(默认false)
---* setFirst    是否滚动到起始位置(默认false)
---@param widget table
---@param index number
---@param ani boolean
---@param setFirst boolean
function FGUI:GList_scrollToView(widget, index, ani, setFirst) end;

---获取当前点击的item
---* widget    列表组件
---@param widget table
---@return table
function FGUI:GList_getTouchItem(widget) end;

---子对象索引转item索引
---* widget    列表组件
---* index    子对象索引
---@param widget table
---@param index number
---@return number
function FGUI:GList_childIndexToItemIndex(widget, index) end;

---item索引转子对象索引
---* widget    列表组件
---* index    item索引
---@param widget table
---@param index number
---@return number
function FGUI:GList_itemIndexToChildIndex(widget, index) end;

---设置虚拟列表模式
---* widget    列表组件
---@param widget table
function FGUI:GList_setVirtual(widget) end;

---设置循环虚拟列表
---* widget    列表组件
---@param widget table
function FGUI:GList_setVirtualAndLoop(widget) end;

---获取是否为虚拟列表
---* widget    列表组件
---@param widget table
---@return boolean
function FGUI:GList_getIsVirtual(widget) end;

---获取item数量
---* widget    列表组件
---@param widget table
---@return number
function FGUI:GList_getNumItems(widget) end;

---设置item数量
---* widget    列表组件
---* num    item数量(默认0)
---@param widget table
---@param num number
function FGUI:GList_setNumItems(widget, num) end;

---刷新虚拟列表
---* widget    列表组件
---@param widget table
function FGUI:GList_refreshVirtualList(widget) end;

---获取列表中第一个可见的子项
---* widget    列表组件
---@param widget table
---@return table
function FGUI:GList_getFirstChildInView(widget) end;

---设置滚动时点击中止item选中
---* value    是否终止item选中
---@param value boolean
function FGUI:SetScrollPaneDefaultCancelClick(value) end;

---获取滚动容器
---* widget    组件对象
---@param widget table
---@return table
function FGUI:GetScrollPane(widget) end;

---设置取消滚动容器点击
---* widget    组件对象
---* value    是否取消点击
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setCancelClick(widget, value) end;

---获取是否取消滚动容器点击
---* widget    组件对象
---@param widget table
---@return boolean
function FGUI:ScrollPane_getCancelClick(widget) end;

---获取X轴滚动百分比
---* widget    ScrollPane对象
---@param widget table
---@return number
function FGUI:ScrollPane_getPercX(widget) end;

---设置X轴滚动百分比
---* widget    ScrollPane对象
---* value    目标百分比(0~1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setPercX(widget, value, isAni) end;

---获取Y轴滚动百分比
---* widget    ScrollPane对象
---@param widget table
---@return number
function FGUI:ScrollPane_getPercY(widget) end;

---设置Y轴滚动百分比
---* widget    ScrollPane对象
---* value    目标百分比(0~1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setPercY(widget, value, isAni) end;

---获取X轴滚动位置
---* widget    ScrollPane对象
---@param widget table
---@return number
function FGUI:ScrollPane_getPosX(widget) end;

---设置X轴滚动位置
---* widget    ScrollPane对象
---* value    目标位置(像素)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setPosX(widget, value, isAni) end;

---获取Y轴滚动位置
---* widget    ScrollPane对象
---@param widget table
---@return number
function FGUI:ScrollPane_getPosY(widget) end;

---设置Y轴滚动位置
---* widget    ScrollPane对象
---* value    目标位置(像素)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setPosY(widget, value, isAni) end;

---设置X轴当前页
---* widget    ScrollPane对象
---* value    目标页码(从0开始)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setCurrentPageX(widget, value, isAni) end;

---设置Y轴当前页
---* widget    ScrollPane对象
---* value    目标页码(从0开始)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param value number
---@param isAni boolean
function FGUI:ScrollPane_setCurrentPageY(widget, value, isAni) end;

---滚动到顶部
---* widget    ScrollPane对象
---* isAni    是否使用动画(默认false)
---@param widget table
---@param isAni boolean
function FGUI:ScrollPane_scrollTop(widget, isAni) end;

---滚动到底部
---* widget    ScrollPane对象
---* isAni    是否使用动画(默认false)
---@param widget table
---@param isAni boolean
function FGUI:ScrollPane_scrollBottom(widget, isAni) end;

---向上滚动
---* widget    ScrollPane对象
---* ratio    滚动倍数(默认1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param ratio number
---@param isAni boolean
function FGUI:ScrollPane_scrollUp(widget, ratio, isAni) end;

---向下滚动
---* widget    ScrollPane对象
---* ratio    滚动倍数(默认1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param ratio number
---@param isAni boolean
function FGUI:ScrollPane_scrollDown(widget, ratio, isAni) end;

---向左滚动
---* widget    ScrollPane对象
---* ratio    滚动倍数(默认1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param ratio number
---@param isAni boolean
function FGUI:ScrollPane_scrollLeft(widget, ratio, isAni) end;

---向右滚动
---* widget    ScrollPane对象
---* ratio    滚动倍数(默认1)
---* isAni    是否使用动画(默认false)
---@param widget table
---@param ratio number
---@param isAni boolean
function FGUI:ScrollPane_scrollRight(widget, ratio, isAni) end;

---滚动到指定对象
---* widget    ScrollPane对象
---* obj    要显示的对象
---* isAni    是否使用动画(默认false)
---* isSetFirst    是否置顶/置左(默认false)
---@param widget table
---@param obj table
---@param isAni boolean
---@param isSetFirst boolean
function FGUI:ScrollPane_scrollToView(widget, obj, isAni, isSetFirst) end;

---判断子物体是否在视野中
---* widget    ScrollPane对象
---* obj    要检查的子对象
---@param widget table
---@param obj table
---@return boolean
function FGUI:ScrollPane_isChildInView(widget, obj) end;

---取消拖拽状态
---* widget    ScrollPane对象
---@param widget table
function FGUI:ScrollPane_cancelDragging(widget) end;

---锁定头部区域
---* widget    ScrollPane对象
---* size    固定区域高度(像素)，0表示取消固定
---@param widget table
---@param size number
function FGUI:ScrollPane_lockHeader(widget, size) end;

---锁定底部区域
---* widget    ScrollPane对象
---* size    固定区域高度(像素)，0表示取消固定
---@param widget table
---@param size number
function FGUI:ScrollPane_lockFooter(widget, size) end;

---更新滚动条可见性
---* widget    ScrollPane对象
---@param widget table
function FGUI:ScrollPane_updateScrollBarVisible(widget) end;

---添加滚动事件监听
---* widget    ScrollPane对象
---* eventCB    滚动事件回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_addOnScrollEvent(widget, eventCB) end;

---设置滚动事件监听
---* widget    ScrollPane对象
---* eventCB    滚动事件回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_setOnScrollEvent(widget, eventCB) end;

---添加滚动结束事件监听
---* widget    ScrollPane对象
---* eventCB    事件回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_addOnScrollEndEvent(widget, eventCB) end;

---设置滚动结束事件监听
---* widget    ScrollPane对象
---* eventCB    事件回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_setOnScrollEndEvent(widget, eventCB) end;

---添加下拉刷新事件监听
---* widget    ScrollPane对象
---* eventCB    下拉刷新回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_addOnPullDownReleaseEvent(widget, eventCB) end;

---设置下拉刷新事件监听
---* widget    ScrollPane对象
---* eventCB    下拉刷新回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_setOnPullDownReleaseEvent(widget, eventCB) end;

---添加上拉加载事件监听
---* widget    ScrollPane对象
---* eventCB    上拉加载回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_addOnPullUpReleaseEvent(widget, eventCB) end;

---设置上拉加载事件监听
---* widget    ScrollPane对象
---* eventCB    上拉加载回调函数
---@param widget table
---@param eventCB function
function FGUI:ScrollPane_setOnPullUpReleaseEvent(widget, eventCB) end;

---获取回弹效果状态
---* widget    ScrollPane对象
---@param widget table
---@return boolean
function FGUI:ScrollPane_getBouncebackEffect(widget) end;

---设置回弹效果
---* widget    ScrollPane对象
---* value    是否启用边缘回弹
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setBouncebackEffect(widget, value) end;

---获取触摸滚动状态
---* widget    ScrollPane对象
---@param widget table
---@return boolean
function FGUI:ScrollPane_getTouchEffect(widget) end;

---设置是否允许拖拽内容区域进行滚动
---* widget    滚动面板组件
---* value    是否允许拖拽滚动
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setTouchEffect(widget, value) end;

---获取是否允许惯性滚动
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getInertiaDisabled(widget) end;

---设置是否允许惯性滚动
---* widget    滚动面板组件
---* value    是否禁用惯性滚动
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setInertiaDisabled(widget, value) end;

---获取是否允许在左/上边缘显示虚化效果
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getSoftness(widget) end;

---设置是否允许在左/上边缘显示虚化效果
---* widget    滚动面板组件
---* value    是否启用边缘虚化效果
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setSoftness(widget, value) end;

---获取滑动步长
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getScrollStep(widget) end;

---设置滑动步长
---* widget    滚动面板组件
---* value    每次滚动的距离（像素值）
---@param widget table
---@param value number
function FGUI:ScrollPane_setScrollStep(widget, value) end;

---获取滚动位置是否保持贴近在某个元件的边缘
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getSnapToItem(widget) end;

---设置滚动位置是否保持贴近在某个元件的边缘
---* widget    滚动面板组件
---* value    是否启用吸附效果
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setSnapToItem(widget, value) end;

---获取是否页面滚动模式
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getPageMode(widget) end;

---设置是否页面滚动模式
---* widget    滚动面板组件
---* value    是否启用页面模式
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setPageMode(widget, value) end;

---获取是否允许使用鼠标滚轮进行滚动
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getMouseWheelEnabled(widget) end;

---设置是否允许使用鼠标滚轮进行滚动
---* widget    滚动面板组件
---* value    是否启用鼠标滚轮滚动
---@param widget table
---@param value boolean
function FGUI:ScrollPane_setMouseWheelEnabled(widget, value) end;

---获取减速的速率
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getDecelerationRate(widget) end;

---设置减速的速率
---* widget    滚动面板组件
---* value    减速速率（建议范围0.5-0.99）
---@param widget table
---@param value number
function FGUI:ScrollPane_setDecelerationRate(widget, value) end;

---获取是否正在被拖动
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getIsDragged(widget) end;

---检查是否滚动到底部
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getIsBottomMost(widget) end;

---检查是否滚动到最右侧
---* widget    滚动面板组件
---@param widget table
---@return boolean
function FGUI:ScrollPane_getIsRightMost(widget) end;

---获取当前X轴页码
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getCurrentPageX(widget) end;

---获取当前Y轴页码
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getCurrentPageY(widget) end;

---获取X轴实时滚动位置
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getScrollingPosX(widget) end;

---获取Y轴实时滚动位置
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getScrollingPosY(widget) end;

---获取内容总宽度
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getContentWidth(widget) end;

---获取内容总高度
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getContentHeight(widget) end;

---获取可视区域宽度
---* widget    含义
---@param widget 类型
---@return 类型    widget.viewWidth
function FGUI:ScrollPane_getViewWidth(widget) end;

---获取可视区域高度
---* widget    滚动面板组件
---@param widget table
---@return number
function FGUI:ScrollPane_getViewHeight(widget) end;

---获取下拉框可见项数量
---* widget    下拉框组件
---@param widget table
---@return number
function FGUI:GComboBox_getVisibleItemCount(widget) end;

---设置下拉框可见项数量
---* widget    下拉框组件
---* count    可见项数量
---@param widget table
---@param count number
function FGUI:GComboBox_setVisibleItemCount(widget, count) end;

---获取下拉列表组件
---* widget    下拉框组件
---@param widget table
---@return table
function FGUI:GComboBox_getDropdown(widget) end;

---设置下拉列表组件
---* widget    下拉框组件
---* dropdown    下拉列表组件
---@param widget table
---@param dropdown table
function FGUI:GComboBox_setDropdown(widget, dropdown) end;

---设置选项变化回调
---* widget    下拉框组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GComboBox_setOnChangeCallback(widget, callback) end;

---设置下拉框图标
---* widget    下拉框组件
---* url    图标资源路径
---@param widget table
---@param url string
function FGUI:GComboBox_setIcon(widget, url) end;

---设置下拉框标题
---* widget    下拉框组件
---* value    显示文本
---@param widget table
---@param value string
function FGUI:GComboBox_setTitle(widget, value) end;

---设置下拉框文字颜色
---* widget    下拉框组件
---* color    十六进制颜色值(如”#FFFFFF”)
---@param widget table
---@param color string
function FGUI:GComboBox_setTitleColor(widget, color) end;

---设置下拉框文字字号
---* widget    下拉框组件
---* value    字号大小
---@param widget table
---@param value number
function FGUI:GComboBox_setTitleFontSize(widget, value) end;

---设置下拉框选项列表
---* widget    下拉框组件
---* items    选项文本数组
---@param widget table
---@param items table
function FGUI:GComboBox_setItems(widget, items) end;

---获取下拉框选项列表
---* widget    下拉框组件
---@param widget table
---@return table
function FGUI:GComboBox_getItems(widget) end;

---设置下拉框选项图标
---* widget    下拉框组件
---* icons    图标资源路径数组
---@param widget table
---@param icons table
function FGUI:GComboBox_setIcons(widget, icons) end;

---获取下拉框选项图标
---* widget    下拉框组件
---@param widget table
---@return table
function FGUI:GComboBox_getIcons(widget) end;

---设置下拉框选项值
---* widget    下拉框组件
---* values    选项值数组
---@param widget table
---@param values table
function FGUI:GComboBox_setValues(widget, values) end;

---获取下拉框选项值
---* widget    下拉框组件
---@param widget table
---@return table
function FGUI:GComboBox_getValues(widget) end;

---应用列表变更
---* widget    下拉框组件
---@param widget table
function FGUI:GComboBox_applyListChange(widget) end;

---获取当前选中索引
---* widget    下拉框组件
---@param widget table
---@return number
function FGUI:GComboBox_getSelectedIndex(widget) end;

---设置选中索引
---* widget    下拉框组件
---* idx    要选中的索引(从0开始)
---@param widget table
---@param idx number
function FGUI:GComboBox_setSelectedIndex(widget, idx) end;

---获取当前选中值
---* widget    下拉框组件
---@param widget table
---@return string
function FGUI:GComboBox_getValue(widget) end;

---设置当前选中值
---* widget    下拉框组件
---* value    要选中的值
---@param widget table
---@param value string
function FGUI:GComboBox_setValue(widget, value) end;

---获取下拉方向
---* widget    下拉框组件
---@param widget table
---@return number
function FGUI:GComboBox_getPopupDirection(widget) end;

---设置下拉方向
---* widget    下拉框组件
---* direction    下拉方向枚举值
---@param widget table
---@param direction number
function FGUI:GComboBox_setPopupDirection(widget, direction) end;

---获取文本组件
---* widget    下拉框组件
---@param widget table
---@return TextField
function FGUI:GComboBox_getTextField(widget) end;

---刷新下拉列表
---* widget    下拉框组件
---@param widget table
function FGUI:GComboBox_updateDropdownList(widget) end;

---创建弹出菜单
---* url    菜单资源路径
---@param url string
---@return table
function FGUI:PopupMenu_createMenu(url) end;

---获取子组件
---* widget    PopupMenu对象
---* path    组件路径
---@param widget table
---@param path string
function FGUI:PopupMenu_getChild(widget, path) end;

---添加菜单项(无参回调)
---* widget    PopupMenu对象
---* caption    菜单项标题
---* callback    点击回调函数
---@param widget table
---@param caption string
---@param callback function
---@return table    创建的菜单按钮对象
function FGUI:PopupMenu_addItem(widget, caption, callback) end;

---添加菜单项(带参回调)
---* widget    PopupMenu对象
---* caption    菜单项标题
---* callback    点击回调函数(接收EventContext参数)
---@param widget table
---@param caption string
---@param callback function
---@return table    创建的菜单按钮对象
function FGUI:PopupMenu_addItemRecContext(widget, caption, callback) end;

---在指定位置添加菜单项(无参回调)
---* widget    PopupMenu对象
---* caption    菜单项标题
---* index    插入位置(从0开始)
---* callback    点击回调函数
---@param widget table
---@param caption string
---@param index number
---@param callback function
---@return table    创建的菜单按钮对象
function FGUI:PopupMenu_addItemAt(widget, caption, index, callback) end;

---在指定位置添加菜单项(带参回调)
---* widget    PopupMenu对象
---* caption    菜单项标题
---* index    插入位置(从0开始)
---* callback    点击回调函数(接收EventContext参数)
---@param widget table
---@param caption string
---@param index number
---@param callback function
---@return table    创建的菜单按钮对象
function FGUI:PopupMenu_addItemRecContextAt(widget, caption, index, callback) end;

---添加分隔条
---* widget    PopupMenu对象
---@param widget table
function FGUI:PopupMenu_addSeperator(widget) end;

---在指定位置添加分隔条
---* widget    PopupMenu对象
---* index    插入位置(从0开始)
---@param widget table
---@param index number
function FGUI:PopupMenu_addSeperatorAt(widget, index) end;

---获取菜单项名称
---* widget    PopupMenu对象
---* index    菜单项位置(从0开始)
---@param widget table
---@param index number
---@return string
function FGUI:PopupMenu_getItemName(widget, index) end;

---设置菜单项文本
---* widget    PopupMenu对象
---* name    菜单项组件名称
---* caption    要设置的文本
---@param widget table
---@param name string
---@param caption string
function FGUI:PopupMenu_setItemText(widget, name, caption) end;

---设置菜单项可见性
---* widget    PopupMenu对象
---* name    菜单项组件名称
---* visible    是否可见
---@param widget table
---@param name string
---@param visible boolean
function FGUI:PopupMenu_setItemVisible(widget, name, visible) end;

---设置菜单项置灰状态
---* widget    PopupMenu对象
---* name    菜单项组件名称
---* isGray    是否置灰
---@param widget table
---@param name string
---@param isGray boolean
function FGUI:PopupMenu_setItemGrayed(widget, name, isGray) end;

---设置菜单项可选状态
---* widget    PopupMenu对象
---* name    菜单项组件名称
---* canCheckable    是否可选中
---@param widget table
---@param name string
---@param canCheckable boolean
function FGUI:PopupMenu_setItemCheckable(widget, name, canCheckable) end;

---设置菜单项选中状态
---* widget    PopupMenu对象
---* name    菜单项组件名称
---* isCheck    是否选中
---@param widget table
---@param name string
---@param isCheck boolean
function FGUI:PopupMenu_setItemChecked(widget, name, isCheck) end;

---获取菜单项选中状态
---* widget    PopupMenu对象
---* name    菜单项组件名称
---@param widget table
---@param name string
---@return boolean
function FGUI:PopupMenu_isItemChecked(widget, name) end;

---移除菜单项
---* widget    PopupMenu对象
---* name    菜单项组件名称
---@param widget table
---@param name string
function FGUI:PopupMenu_removeItem(widget, name) end;

---清空所有菜单项
---* widget    PopupMenu对象
---@param widget table
function FGUI:PopupMenu_clearItems(widget) end;

---显示弹出菜单
---* widget    PopupMenu对象
---* target    关联的目标组件(默认nil)
---* dir    弹出方向(0:自动 1:向上 2:向下)
---* parentMenu    父级菜单(默认nil)
---@param widget table
---@param target table
---@param dir number
---@param parentMenu table
function FGUI:PopupMenu_show(widget, target, dir, parentMenu) end;

---隐藏弹出菜单
---* widget    PopupMenu对象
---@param widget table
function FGUI:PopupMenu_hide(widget) end;

---获取菜单项数量
---* widget    PopupMenu对象
---@param widget table
---@return number
function FGUI:PopupMenu_getItemCount(widget) end;

---获取内容面板
---* widget    内容面板GComponent对象
---@param widget table
function FGUI:PopupMenu_getContentPane(widget) end;

---获取菜单列表
---* widget    PopupMenu对象
---@param widget table
---@return table
function FGUI:PopupMenu_getList(widget) end;

---获得自动计算的pop位置结果
---* Gobj    Popup对象
---* target    目标对象
---* offsetX    x轴偏移
---* offsetY    y轴偏移
---* dir    方向
---* horizontalDir    horizontalDir水平优先方向，0优先判断target左方区域是否满足，1优先判断右方
---@param Gobj table
---@param target table
---@param offsetX number
---@param offsetY number
---@param dir number
---@param horizontalDir number
---@return int, int
function FGUI:GetPopupPosition(Gobj, target, offsetX, offsetY, dir, horizontalDir) end;

---获取点击改变值状态
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getChangeOnClick(widget) end;

---设置点击改变值状态
---* widget    滑动条组件
---* value    是否允许点击改变值(直接点轨道)
---@param widget table
---@param value boolean
function FGUI:GSlider_setChangeOnClick(widget, value) end;

---获取可拖动状态
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getCanDrag(widget) end;

---设置可拖动状态
---* widget    滑动条组件
---* value    是否允许拖动
---@param widget table
---@param value boolean
function FGUI:GSlider_setCanDrag(widget, value) end;

---添加值改变事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_addOnChanged(widget, callback) end;

---设置值改变事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_setOnChanged(widget, callback) end;

---添加滑块触摸结束事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_addOnGripTouchEnd(widget, callback) end;

---设置滑块触摸结束事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_setOnGripTouchEnd(widget, callback) end;

---获取标题类型
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getTitleType(widget) end;

---设置标题类型
---* widget    滑动条组件
---* titleType    标题显示类型
---@param widget table
---@param titleType number
function FGUI:GSlider_setTitleType(widget, titleType) end;

---获取最小值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getMin(widget) end;

---设置最小值
---* widget    滑动条组件
---* value    最小值
---@param widget table
---@param value number
function FGUI:GSlider_setMin(widget, value) end;

---获取最大值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getMax(widget) end;

---设置最大值
---* widget    滑动条组件
---* value    最大值
---@param widget table
---@param value number
function FGUI:GSlider_setMax(widget, value) end;

---获取当前值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getValue(widget) end;

---设置当前值
---* widget    滑动条组件
---* value    要设置的值
---@param widget table
---@param value number
function FGUI:GSlider_setValue(widget, value) end;

---获取整数模式
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getWholeNumbers(widget) end;

---设置整数模式
---* widget    滑动条组件
---* value    是否使用整数模式
---@param widget table
---@param value boolean
function FGUI:GSlider_setWholeNumbers(widget, value) end;

---加载按钮纹理
---* widget    按钮组件
---* normalURL    正常状态纹理路径 “ui://包名//图片名”
---* pressedURL    按下状态纹理路径 “ui://包名//图片名”
---@param widget table
---@param normalURL string
---@param pressedURL string
function FGUI:GButton_loadTextures(widget, normalURL, pressedURL) end;

---设置按钮默认图标
---* widget    按钮组件
---* url    图标资源路径
---* safe    是否安全检测路径
---@param widget table
---@param url string
---@param safe boolean
function FGUI:GButton_setIcon(widget, url, safe) end;

---设置按钮选中图标
---* widget    按钮组件
---* url    选中状态图标路径 “ui://包名//图片名
---@param widget table
---@param url string
function FGUI:GButton_setSelectIcon(widget, url) end;

---设置按钮默认文本
---* widget    按钮组件
---* value    显示文本
---@param widget table
---@param value string
function FGUI:GButton_setTitle(widget, value) end;

---设置按钮选中文本
---* widget    按钮组件
---* value    选中状态文本
---@param widget table
---@param value string
function FGUI:GButton_setSelectTitle(widget, value) end;

---设置按钮文本颜色
---* widget    按钮组件
---* value    颜色值(十六进制如”#FFFFFF”)
---@param widget table
---@param value string
function FGUI:GButton_setTitleColor(widget, value) end;

---设置按钮文本字号
---* widget    按钮组件
---* value    字号大小
---@param widget table
---@param value number
function FGUI:GButton_setTitleFontSize(widget, value) end;

---设置按钮文本字体
---* widget    按钮组件
---* value    字体名称
---@param widget table
---@param value string
function FGUI:GButton_setTitleFontName(widget, value) end;

---设置按钮文本最大宽度
---* widget    按钮组件
---* width    最大宽度(<=0不换行)
---@param widget table
---@param width number
function FGUI:GButton_setMaxLineWidth(widget, width) end;

---启用文本描边
---* widget    按钮组件
---* color    描边颜色(十六进制)
---* outline    描边粗细
---@param widget table
---@param color string
---@param outline number
function FGUI:GButton_titleEnableOutline(widget, color, outline) end;

---禁用文本描边
---* widget    按钮组件
---@param widget table
function FGUI:GButton_titleDisableOutLine(widget) end;

---设置按钮可用状态
---* widget    按钮组件
---* value    是否可用
---@param widget table
---@param value boolean
function FGUI:GButton_setBright(widget, value) end;

---设置按钮置灰状态
---* widget    按钮组件
---* isGrey    是否置灰
---@param widget table
---@param isGrey boolean
function FGUI:GButton_setGrey(widget, isGrey) end;

---设置点击自动切换状态
---* widget    按钮组件
---* bChange    是否自动切换状态，默认true
---@param widget table
---@param bChange boolean
function FGUI:GButton_setChangeStateOnClick(widget, bChange) end;

---设置关联弹出组件
---* widget    按钮组件
---* Gobject    关联弹出组件
---@param widget table
---@param Gobject table
function FGUI:GButton_setLinkedPopup(widget, Gobject) end;

---设置状态改变回调
---* widget    按钮组件
---* callback    状态改变回调函数
---@param widget table
---@param callback function
function FGUI:GButton_setOnChangedCallback(widget, callback) end;

---获取按钮选中状态
---* widget    按钮组件
---@param widget table
---@return boolean
function FGUI:GButton_getSelected(widget) end;

---设置按钮选中状态
---* widget    按钮组件
---* bSelected    是否选中
---@param widget table
---@param bSelected boolean
function FGUI:GButton_setSelected(widget, bSelected) end;

---获取按钮类型
---* widget    按钮组件
---@param widget table
---@return number
function FGUI:GButton_getMode(widget) end;

---设置按钮类型
---* widget    按钮组件
---* buttonMode    按钮类型(0:普通 1:复选 2:单选)
---@param widget table
---@param buttonMode number
function FGUI:GButton_setMode(widget, buttonMode) end;

---模拟按钮点击
---* widget    按钮组件
---* bDownEffect    是否显示按下效果
---* bClickCall    是否执行点击回调(默认false)
---@param widget table
---@param bDownEffect boolean
---@param bClickCall boolean
function FGUI:GButton_fireClick(widget, bDownEffect, bClickCall) end;

---获取按钮文本组件
---* widget    按钮组件
---@param widget table
---@return table
function FGUI:GButton_getTextField(widget) end;

---模拟按钮点击(特效同步)
---* widget    按钮组件
---* bDownEffect    特效是否同步显示
---@param widget table
---@param bDownEffect boolean
function FGUI:SimulateClick(widget, bDownEffect) end;

---绑定3D模型到UI组件
---* component    要绑定模型的UI组件
---@param component table
---@return table
function FGUI:UIModel_bind(component) end;

---解绑UI组件中的3D模型
---* widget    已绑定模型的UI组件
---@param widget table
function FGUI:UIModel_unbind(widget) end;

---设置3D模型加载回调
---* widget    已绑定模型的UI组件
---* callback    模型加载完成回调函数
---@param widget table
---@param callback function
---@return boolean
function FGUI:UIModel_setModelCallback(widget, callback) end;

---添加lego模型到UI组件
---* widget    目标UI组件
---* legoId    lego模型资源ID
---* pos    模型位置(x,y,z)
---* rot    模型旋转(x,y,z)
---* scale    模型缩放(x,y,z)
---* hideShadow    是否隐藏阴影
---@param widget table
---@param legoId number
---@param pos table
---@param rot table
---@param scale table
---@param hideShadow boolean
---@return boolean
function FGUI:UIModel_addLegoModel(widget, legoId, pos, rot, scale, hideShadow) end;

---添加游戏对象到UI组件
---* widget    目标UI组件
---* path    游戏对象资源路径
---* pos    世界坐标位置(x,y,z)
---* rot    欧拉旋转角度(x,y,z)
---* scale    缩放比例(x,y,z)
---@param widget table
---@param path string
---@param pos table
---@param rot table
---@param scale table
---@return table
function FGUI:UIModel_addGameObject(widget, path, pos, rot, scale) end;

---添加特效到UI组件
---* widget    目标UI组件
---* fxId    特效ID或路径
---* loop    是否循环播放
---* pos    特效位置(x,y,z)
---* rot    特效旋转(x,y,z)
---* scale    特效缩放(x,y,z)
---@param widget table
---@param fxId int/string
---@param loop boolean
---@param pos table
---@param rot table
---@param scale table
---@return table
function FGUI:UIModel_addFx(widget, fxId, loop, pos, rot, scale) end;

---添加角色模型到UI组件
---* widget    目标UI组件
---* extData    角色扩展数据
---* pos    模型位置(x,y,z)
---* rot    模型旋转(x,y,z)
---* scale    模型缩放(x,y,z)
---@param widget table
---@param extData table
---@param pos table
---@param rot table
---@param scale table
---@return table
function FGUI:UIModel_addCharacterModel(widget, extData, pos, rot, scale) end;

---移除UI模型
---* widget    目标UI组件
---* index    模型索引
---@param widget table
---@param index number
function FGUI:UIModel_remove(widget, index) end;

---清理UI组件3D模型
---* widget    要清理模型的UI组件
---@param widget table
function FGUI:UIModel_clear(widget) end;

---播放模型动画
---* widget    UI组件对象
---* index    模型索引
---* name    动画名称
---* speed    播放速度
---* fadeTime    淡入时间
---* startTime    起始时间
---@param widget table
---@param index number
---@param name string
---@param speed number
---@param fadeTime number
---@param startTime number
---@return boolean
function FGUI:UIModel_playAnimation(widget, index, name, speed, fadeTime, startTime) end;

---设置UI组件角色模型子部件动画
---* widget    目标组件
---* index    角色模型实例
---* id    要替换的动画
---* type    具体部件
---@param widget table
---@param index table
---@param id table
---@param type table
function FGUI:UIModel_setCharacterAnim(widget, index, id, type) end;

---设置UI组件角色模型子部件特效
---* widget    目标组件
---* index    角色模型实例
---* id    要替换的特效
---* type    具体部件
---@param widget table
---@param index table
---@param id table
---@param type table
function FGUI:UIModel_setCharacterFx(widget, index, id, type) end;

---应用UIModel设置
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_apply(widget, index) end;

---暂停UI模型动画
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_pause(widget, index) end;

---继续播放UI模型动画
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_resume(widget, index) end;

---设置动画播放速度
---* widget    目标组件
---* index    索引
---* speed    速度
---@param widget table
---@param index number
---@param speed number
function FGUI:UIModel_setSpeed(widget, index, speed) end;

---停止UI模型特效
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_stopFx(widget, index) end;

---播放UI模型特效
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_playFx(widget, index) end;

---暂停UI模型特效
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_pauseFx(widget, index) end;

---重播UI模型特效
---* widget    目标组件
---* index    索引
---@param widget table
---@param index number
function FGUI:UIModel_replayFx(widget, index) end;

---获取UI模型动画长度
---* widget    目标组件
---* index    索引
---* name    动画名
---@param widget table
---@param index number
---@param name string
---@return number
function FGUI:UIModel_getAnimClipLength(widget, index, name) end;

---设置UI模型父级欧拉角
---* widget    UI组件对象
---* x    X轴角度
---* y    Y轴角度
---* z    Z轴角度
---@param widget table
---@param x number
---@param y number
---@param z number
function FGUI:UIModel_setParentEulerAngles(widget, x, y, z) end;

---设置模型欧拉角
---* widget    UI组件对象
---* index    模型索引
---* x    X轴旋转角度
---* y    Y轴旋转角度
---* z    Z轴旋转角度
---@param widget table
---@param index number
---@param x number
---@param y number
---@param z number
function FGUI:UIModel_setObjectEulerAngles(widget, index, x, y, z) end;

---获取模型欧拉角
---* widget    UI组件对象
---* index    模型索引
---@param widget table
---@param index number
---@return int,int,int
function FGUI:UIModel_getObjectEulerAngles(widget, index) end;

---获取监听器类型
---* listener    事件监听器对象
---@param listener table
---@return string
function FGUI:EventListener_getType(listener) end;

---添加事件监听回调
---* listener    事件监听器对象
---* callback    回调函数(context)
---@param listener table
---@param callback function
function FGUI:EventListener_add(listener, callback) end;

---移除事件监听回调
---* listener    事件监听器对象
---* callback    要移除的回调函数
---@param listener table
---@param callback function
function FGUI:EventListener_remove(listener, callback) end;

---设置事件监听回调
---* listener    事件监听器对象
---* callback    回调函数(context)
---@param listener table
---@param callback function
function FGUI:EventListener_set(listener, callback) end;

---清空事件监听
---* listener    事件监听器对象
---@param listener table
function FGUI:EventListener_clear(listener) end;

---添加监听器捕获
---* listener    事件监听器对象
---* eventHandler    回调
---@param listener table
---@param eventHandler function
function FGUI:EventListener_addCapture(listener, eventHandler) end;

---移除监听器捕获
---* listener    事件监听器对象
---* eventHandler    回调
---@param listener table
---@param eventHandler function
function FGUI:EventListener_removeCapture(listener, eventHandler) end;

---执行动作
---* widget    目标组件
---* action    动作配置（使用ActionXXX系列函数创建）
---* tag    动作标识
---@param widget table
---@param action table
---@param tag string/int
function FGUI:runAction(widget, action, tag) end;

---停止所有动作
---* widget    目标组件
---@param widget table
function FGUI:stopAllActions(widget) end;

---检查是否存在指定动作
---* widget    目标组件
---* tag    动作标识
---@param widget table
---@param tag string/int
---@return boolean
function FGUI:haveActionByTag(widget, tag) end;

---停止指定动作
---* widget    目标组件
---* tag    动作标识
---@param widget table
---@param tag string/int
function FGUI:stopActionByTag(widget, tag) end;

---创建移动到绝对位置动作
---* time    持续时间（秒）
---* x    目标X坐标
---* y    目标Y坐标
---@param time number
---@param x number
---@param y number
---@return table
function FGUI:ActionMoveTo(time, x, y) end;

---创建相对移动动作
---* time    持续时间（秒）
---* x    X轴偏移量
---* y    Y轴偏移量
---@param time number
---@param x number
---@param y number
---@return table
function FGUI:ActionMoveBy(time, x, y) end;

---创建缩放到指定比例动作
---* time    持续时间（秒）
---* ratio    目标缩放比例
---* ratioY    Y轴缩放比例（默认同ratio）
---@param time number
---@param ratio number
---@param ratioY number
---@return table
function FGUI:ActionScaleTo(time, ratio, ratioY) end;

---创建相对缩放动作
---* time    持续时间（秒）
---* ratio    缩放比例
---* ratioY    Y轴缩放比例（默认同ratio）
---@param time number
---@param ratio number
---@param ratioY number
---@return table
function FGUI:ActionScaleBy(time, ratio, ratioY) end;

---创建旋转到指定角度动作
---* time    持续时间（秒）
---* angle    目标角度（顺时针）
---@param time number
---@param angle number
---@return table
function FGUI:ActionRotateTo(time, angle) end;

---创建相对旋转动作
---* time    持续时间（秒）
---* angle    旋转角度（顺时针）
---@param time number
---@param angle number
---@return table
function FGUI:ActionRotateBy(time, angle) end;

---创建淡入动作
---* time    持续时间（秒）
---@param time number
---@return table
function FGUI:ActionFadeIn(time) end;

---创建淡出动作
---* time    持续时间（秒）
---@param time number
---@return table
function FGUI:ActionFadeOut(time) end;

---创建透明度变化动作
---* time    持续时间（秒）
---* opacity    目标透明度(0-255)
---@param time number
---@param opacity number
---@return table
function FGUI:ActionFadeTo(time, opacity) end;

---执行进度条动画（仅GProgress对象使用）
---* time    持续时间（秒）
---* v    目标值
---@param time number
---@param v number
---@return table
function FGUI:ActionProgressTo(time, v) end;

---创建进度条相关动作
---* time    持续时间（秒）
---* v    目标值
---@param time number
---@param v number
---@return table
function FGUI:ActionProgressBy(time, v) end;

---执行缩放相关动作
---* time    持续时间（秒）
---* w    宽
---* h    高
---@param time number
---@param w number
---@param h number
---@return table
function FGUI:ActionResizeTo(time, w, h) end;

---创建闪烁动作
---* time    总持续时间（秒）
---* num    闪烁次数
---@param time number
---@param num number
---@return table
function FGUI:ActionBlink(time, num) end;

---创建回调动作
---* callback    回调函数
---@param callback function
---@return table
function FGUI:ActionCallFunc(callback) end;

---创建延迟动作
---* time    延迟时间（秒）
---@param time number
---@return table
function FGUI:ActionDelayTime(time) end;

---创建显示动作
---@return table
function FGUI:ActionShow() end;

---创建隐藏动作
---@return table
function FGUI:ActionHide() end;

---创建顺序动作
---* ...    多个动作配置表
---@param ... table
---@return table
function FGUI:ActionSequence(...) end;

---创建并行动作
---* ...    多个动作配置表
---@param ... table
---@return table
function FGUI:ActionSpawn(...) end;

---创建重复动作
---* action    基础动作
---* time    重复次数
---@param action table
---@param time number
---@return table
function FGUI:ActionRepeat(action, time) end;

---创建无限重复动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionRepeatForever(action) end;

---创建自移除动作
---* dispose    是否释放
---@param dispose boolean
---@return table
function FGUI:ActionRemoveSelf(dispose) end;

---创建弹跳进入缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBounceIn(action) end;

---创建弹跳退出缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBounceOut(action) end;

---创建弹跳进入退出缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBounceInOut(action) end;

---创建回弹进入缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBackIn(action) end;

---创建回弹退出缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBackOut(action) end;

---创建回弹进入退出缓动动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseBackInOut(action) end;

---创建正弦缓入动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseSineIn(action) end;

---创建正弦缓出动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseSineOut(action) end;

---创建正弦缓入缓出动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseSineInOut(action) end;

---创建弹性缓入动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseElasticIn(action) end;

---创建弹性缓出动作
---* action    基础动作
---@param action table
---@return table
function FGUI:ActionEaseElasticOut(action) end;

---创建弹性缓入缓出动作
---* action    含义
---@param action 类型
---@return table
function FGUI:ActionEaseElasticInOut(action) end;

---创建贝塞尔曲线动作
---* time    持续时间（秒）
---* ex    参数1
---* ey    参数2
---* cx1    参数3
---* cy1    参数4
---* cx2    参数5
---* cy2    参数6
---@param time number
---@param ex number
---@param ey number
---@param cx1 number
---@param cy1 number
---@param cx2 number
---@param cy2 number
---@return table
function FGUI:ActionBezierTo(time, ex, ey, cx1, cy1, cx2, cy2) end;

---设置关联滚动面板
---* widget    滚动条组件
---* scrollPane    关联的滚动面板
---* vertical    是否为垂直滚动条
---@param widget table
---@param scrollPane table
---@param vertical boolean
function FGUI:GScrollBar_setScrollPane(widget, scrollPane, vertical) end;

---设置显示比例
---* widget    滚动条组件
---* value    显示比例(0-1)
---@param widget table
---@param value number
function FGUI:GScrollBar_setDisplayPerc(widget, value) end;

---设置滚动位置比例
---* widget    滚动条组件
---* value    滚动位置比例(0-1)
---@param widget table
---@param value number
function FGUI:GScrollBar_setScrollPerc(widget, value) end;

---获取最小尺寸
---* widget    滚动条组件
---@param widget table
---@return number
function FGUI:GScrollBar_getMinSize(widget) end;

---获取滑块拖动状态
---* widget    滚动条组件
---@param widget table
---@return boolean
function FGUI:GScrollBar_getGripDragging(widget) end;

---添加文本改变事件
---* widget    输入框组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GTextInput_addOnChanged(widget, callback) end;

---设置文本改变事件
---* widget    输入框组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GTextInput_setOnChanged(widget, callback) end;

---添加提交事件
---* widget    输入框组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GTextInput_addOnSubmit(widget, callback) end;

---设置提交事件
---* widget    输入框组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GTextInput_setOnSubmit(widget, callback) end;

---获取可编辑状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getEditable(widget) end;

---设置可编辑状态
---* widget    输入框组件
---* value    是否可编辑
---@param widget table
---@param value boolean
function FGUI:GTextInput_setEditable(widget, value) end;

---获取输入隐藏状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getHideInput(widget) end;

---设置输入隐藏状态
---* widget    输入框组件
---* value    是否隐藏输入
---@param widget table
---@param value boolean
function FGUI:GTextInput_setHideInput(widget, value) end;

---获取最大长度
---* widget    输入框组件
---@param widget table
---@return number
function FGUI:GTextInput_getMaxLength(widget) end;

---设置最大长度
---* widget    输入框组件
---* value    最大输入长度
---@param widget table
---@param value number
function FGUI:GTextInput_setMaxLength(widget, value) end;

---获取输入限制规则
---* widget    输入框组件
---@param widget table
---@return string
function FGUI:GTextInput_getRestrict(widget) end;

---设置输入限制规则
---* widget    输入框组件
---* value    输入限制规则
---@param widget table
---@param value string
function FGUI:GTextInput_setRestrict(widget, value) end;

---获取密码显示状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getDisplayAsPassword(widget) end;

---设置密码显示状态
---* widget    输入框组件
---* value    是否以密码形式显示
---@param widget table
---@param value boolean
function FGUI:GTextInput_setDisplayAsPassword(widget, value) end;

---获取光标位置
---* widget    输入框组件
---@param widget table
---@return number
function FGUI:GTextInput_getCaretPosition(widget) end;

---设置光标位置
---* widget    输入框组件
---* value    光标位置(从0开始)
---@param widget table
---@param value number
function FGUI:GTextInput_setCaretPosition(widget, value) end;

---获取提示文本
---* widget    输入框组件
---@param widget table
---@return string
function FGUI:GTextInput_getPromptText(widget) end;

---设置提示文本
---* widget    输入框组件
---* value    提示文本内容
---@param widget table
---@param value string
function FGUI:GTextInput_setPromptText(widget, value) end;

---获取键盘输入状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getKeyboardInput(widget) end;

---设置键盘输入状态
---* widget    输入框组件
---* value    是否启用键盘输入
---@param widget table
---@param value boolean
function FGUI:GTextInput_setKeyboardInput(widget, value) end;

---获取键盘类型
---* widget    输入框组件
---@param widget table
---@return number
function FGUI:GTextInput_getKeyboardType(widget) end;

---设置键盘类型
---* widget    输入框组件
---* value    键盘类型
---@param widget table
---@param value number
function FGUI:GTextInput_setKeyboardType(widget, value) end;

---获取IME禁用状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getDisableIME(widget) end;

---设置IME禁用状态
---* widget    输入框组件
---* value    是否禁用输入法
---@param widget table
---@param value boolean
function FGUI:GTextInput_setDisableIME(widget, value) end;

---获取边框状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getBorder(widget) end;

---设置边框状态
---* widget    输入框组件
---* value    是否显示边框
---@param widget table
---@param value boolean
function FGUI:GTextInput_setBorder(widget, value) end;

---获取圆角半径
---* widget    输入框组件
---@param widget table
---@return number
function FGUI:GTextInput_getCorner(widget) end;

---设置圆角半径
---* widget    输入框组件
---* value    圆角半径(像素)
---@param widget table
---@param value number
function FGUI:GTextInput_setCorner(widget, value) end;

---获取边框颜色
---* widget    输入框组件
---@param widget table
---@return string
function FGUI:GTextInput_getBorderColor(widget) end;

---设置边框颜色
---* widget    输入框组件
---* color    边框颜色(16进制字符串)
---@param widget table
---@param color string
function FGUI:GTextInput_setBorderColor(widget, color) end;

---获取背景颜色
---* widget    输入框组件
---@param widget table
---@return string
function FGUI:GTextInput_getBackgroundColor(widget) end;

---设置背景颜色
---* widget    输入框组件
---* color    背景颜色(16进制字符串)
---@param widget table
---@param color string
function FGUI:GTextInput_setBackgroundColor(widget, color) end;

---获取鼠标滚轮状态
---* widget    输入框组件
---@param widget table
---@return boolean
function FGUI:GTextInput_getMouseWheelEnabled(widget) end;

---设置鼠标滚轮状态
---* widget    输入框组件
---* value    是否启用鼠标滚轮
---@param widget table
---@param value boolean
function FGUI:GTextInput_setMouseWheelEnabled(widget, value) end;

---设置文本选区
---* widget    输入框组件
---* start    选区起始位置(从0开始)
---* length    选区长度
---@param widget table
---@param start number
---@param length number
function FGUI:GTextInput_setSelection(widget, start, length) end;

---替换选中文本
---* widget    输入框组件
---* value    替换文本
---@param widget table
---@param value string
function FGUI:GTextInput_replaceSelection(widget, value) end;

---获取文本内容
---* widget    输入框组件
---@param widget table
---@return string
function FGUI:GTextInput_getText(widget) end;

---设置文本内容
---* widget    输入框组件
---* value    要设置的文本
---@param widget table
---@param value string
function FGUI:GTextInput_setText(widget, value) end;

---获取FGUI组件控制器
---* component    FGUI组件对象
---* Cname    控制器名称
---@param component table
---@param Cname string
---@return table    控制器对象
function FGUI:getController(component, Cname) end;

---设置控制器选择index
---* controller    控制器对象
---* index    序号
---@param controller table
---@param index number
function FGUI:Controller_setSelectedIndex(controller, index) end;

---获取控制器当前选中索引
---* controller    控制器对象
---@param controller table
---@return number
function FGUI:Controller_getSelectedIndex(controller) end;

---添加控制器值变化监听（可叠加）
---* controller    控制器对象
---* callback    回调函数
---@param controller table
---@param callback function
function FGUI:Controller_addOnChanged(controller, callback) end;

---设置控制器值变化监听（覆盖式）
---* controller    控制器对象
---* callback    回调函数
---@param controller table
---@param callback function
function FGUI:Controller_setOnChanged(controller, callback) end;

---播放适配
---* parent    GComponent父物体
---* url    视频的网络地址or本地路径
---* bPlayOnAwake    是否加载完直接播放，默认为false，如果为false，需要手动调用FGUI:Video_play
---@param parent table
---@param url string
---@param bPlayOnAwake boolean
---@return table    video实体
function FGUI:Video_showVideo(parent, url, bPlayOnAwake) end;

---设置视频加载完成回调
---* video    video实体
---* callback    加载完成回调
---@param video table
---@param callback function
function FGUI:Video_prepareComplete(video, callback) end;

---设置视频开始播放回调
---* video    video实体
---* callback    开始播放回调
---@param video table
---@param callback function
function FGUI:Video_started(video, callback) end;

---设置视频结束播放回调
---* video    video实体
---* callback    结束播放回调
---@param video table
---@param callback function
function FGUI:Video_loopPointReached(video, callback) end;

---播放视频
---* video    video实体
---@param video table
function FGUI:Video_play(video) end;

---停止视频
---* video    video实体
---@param video table
function FGUI:Video_stop(video) end;

---暂停视频
---* video    video实体
---@param video table
function FGUI:Video_pause(video) end;

---设置是否循环播放视频
---* video    video实体
---* bLoop    是否循环
---@param video table
---@param bLoop boolean
function FGUI:Video_setLoop(video, bLoop) end;

---设置视频音量
---* video    video实体
---* value    音量
---@param video table
---@param value number
function FGUI:Video_setVolume(video, value) end;

---关闭视频UI
---* video    video实体
---@param video table
function FGUI:Video_close(video) end;

---获取根节点
---* widget    树形组件
---@param widget table
---@return table
function FGUI:GTree_getRootNode(widget) end;

---获取缩进值
---* widget    树形组件
---@param widget table
---@return number
function FGUI:GTree_getIndent(widget) end;

---设置缩进值
---* widget    树形组件
---* value    缩进值(像素)
---@param widget table
---@param value number
function FGUI:GTree_setIndent(widget, value) end;

---获取点击展开状态
---* widget    树形组件
---@param widget table
---@return boolean
function FGUI:GTree_getClickToExpand(widget) end;

---设置点击展开状态
---* widget    树形组件
---* value    是否点击展开节点,0/1
---@param widget table
---@param value number
function FGUI:GTree_setClickToExpand(widget, value) end;

---获取选中节点
---* widget    树形组件
---@param widget table
---@return table
function FGUI:GTree_getSelectedNode(widget) end;

---获取多个选中节点
---* widget    树形组件
---* list    接收结果的列表(可选)
---@param widget table
---@param list table
---@return table
function FGUI:GTree_getSelectedNodes(widget, list) end;

---选中节点
---* widget    树形组件
---* treeNode    要选中的节点
---@param widget table
---@param treeNode table
function FGUI:GTree_selectNode(widget, treeNode) end;

---取消选中节点
---* widget    树形组件
---* treeNode    要取消选中的节点
---@param widget table
---@param treeNode table
function FGUI:GTree_unSelectNode(widget, treeNode) end;

---展开所有节点
---* widget    树形组件
---* treeNode    起始节点(可选，默认从根节点开始)
---@param widget table
---@param treeNode table
function FGUI:GTree_expandAll(widget, treeNode) end;

---折叠所有节点
---* widget    树形组件
---* treeNode    起始节点
---@param widget table
---@param treeNode table
function FGUI:GTree_collapseAll(widget, treeNode) end;

---更新节点时的渲染回调
---* widget    树形组件
---* callBack    回调
---@param widget table
---@param callBack function
function FGUI:GTree_treeNodeRender(widget, callBack) end;

---当节点即将展开或者收缩时回调。
---* widget    树形组件
---* callBack    回调
---@param widget table
---@param callBack function
function FGUI:GTree_treeNodeWillExpand(widget, callBack) end;

---创建树节点
---* url    子节点的资源地址
---* hasChild    是否有子节点
---@param url string
---@param hasChild boolean
---@return object    value
function FGUI:GTreeNode_create(url, hasChild) end;

---获取父节点
---* widget    树节点组件
---@param widget table
---@return table
function FGUI:GTreeNode_getParent(widget) end;

---获取所属树控件
---* widget    树节点组件
---@param widget table
---@return table
function FGUI:GTreeNode_getTree(widget) end;

---获取节点层级
---* widget    树节点组件
---@param widget table
---@return number
function FGUI:GTreeNode_getLevel(widget) end;

---获取展开状态
---* widget    树节点组件
---@param widget table
---@return boolean
function FGUI:GTreeNode_getExpanded(widget) end;

---设置展开状态
---* widget    树节点组件
---* value    是否展开节点
---@param widget table
---@param value boolean
function FGUI:GTreeNode_setExpanded(widget, value) end;

---展开到根节点
---* widget    树节点组件
---@param widget table
function FGUI:GTreeNode_expandToRoot(widget) end;

---获取是否为文件夹节点
---* widget    树节点组件
---@param widget table
---@return boolean
function FGUI:GTreeNode_getIsFolder(widget) end;

---获取节点文本
---* widget    树节点组件
---@param widget table
---@return string
function FGUI:GTreeNode_getText(widget) end;

---设置节点文本
---* widget    树节点组件
---* value    要设置的文本
---@param widget table
---@param value string
function FGUI:GTreeNode_setText(widget, value) end;

---获取节点图标
---* widget    树节点组件
---@param widget table
---@return string
function FGUI:GTreeNode_getIcon(widget) end;

---设置节点图标
---* widget    树节点组件
---* value    图标资源路径
---@param widget table
---@param value string
function FGUI:GTreeNode_setIcon(widget, value) end;

---获取树节点的组件对象
---* widget    树节点
---@param widget object
---@return object
function FGUI:GTreeNode_getCell(widget) end;

---添加子节点
---* widget    树节点组件
---* treeNode    要添加的子节点
---@param widget table
---@param treeNode table
function FGUI:GTreeNode_addChild(widget, treeNode) end;

---在指定位置添加子节点
---* widget    树节点组件
---* treeNode    要添加的子节点
---* index    插入位置(从0开始)
---@param widget table
---@param treeNode table
---@param index number
function FGUI:GTreeNode_addChildAt(widget, treeNode, index) end;

---移除子节点
---* widget    树节点组件
---* treeNode    要移除的子节点
---@param widget table
---@param treeNode table
function FGUI:GTreeNode_removeChild(widget, treeNode) end;

---移除指定位置的子节点
---* widget    树节点组件
---* treeNode    树节点对象
---* index    子节点索引(从0开始)
---@param widget table
---@param treeNode table
---@param index number
function FGUI:GTreeNode_removeChildAt(widget, treeNode, index) end;

---移除范围内的子节点
---* widget    树节点组件
---* beginIndex    起始索引
---* endIndex    结束索引(默认移除到末尾)
---@param widget table
---@param beginIndex number
---@param endIndex number
function FGUI:GTreeNode_removeChildren(widget, beginIndex, endIndex) end;

---获取指定位置的子节点
---* widget    树节点组件
---* index    子节点索引(从0开始)
---@param widget table
---@param index number
---@return table
function FGUI:GTreeNode_getChildAt(widget, index) end;

---获取子节点索引
---* widget    树节点组件
---* treeNode    子节点对象
---@param widget table
---@param treeNode table
---@return number
function FGUI:GTreeNode_getChildIndex(widget, treeNode) end;

---获取前一个兄弟节点
---* widget    树节点组件
---@param widget table
---@return table
function FGUI:GTreeNode_getPrevSibling(widget) end;

---获取下一个兄弟节点
---* widget    树节点组件
---@param widget table
---@return table    下一个兄弟节点
function FGUI:GTreeNode_getNextSibling(widget) end;

---设置子节点位置
---* widget    树节点组件
---* treeNode    子节点对象
---* index    目标位置(从0开始)
---@param widget table
---@param treeNode table
---@param index number
function FGUI:GTreeNode_setChildIndex(widget, treeNode, index) end;

---交换两个子节点位置
---* widget    树节点组件
---* treeNode1    第一个子节点
---* treeNode2    第二个子节点
---@param widget table
---@param treeNode1 table
---@param treeNode2 table
function FGUI:GTreeNode_swapChildren(widget, treeNode1, treeNode2) end;

---交换指定位置的子节点
---* widget    树节点组件
---* index1    第一个子节点索引
---* index2    第二个子节点索引
---@param widget table
---@param index1 number
---@param index2 number
function FGUI:GTreeNode_swapChildrenAt(widget, index1, index2) end;

---添加超链接点击事件
---* widget    富文本组件
---* func    回调函数
---@param widget table
---@param func function
function FGUI:GRichTextField_addOnLinkClickEvent(widget, func) end;

---获取文本内容
---* widget    富文本组件
---@param widget table
---@return string
function FGUI:GRichTextField_getText(widget) end;

---设置文本内容
---* widget    富文本组件
---* text    文本内容
---@param widget table
---@param text string
function FGUI:GRichTextField_setText(widget, text) end;

---设置富文本的模板变量
---* widget    含义
---* name    变量名
---* value    变量值
---@param widget table
---@param name string
---@param value string
function FGUI:GRichTextField_setVar(widget, name, value) end;

---刷新富文本的模板变量
---* widget    富文本组件
---@param widget table
function FGUI:GRichTextField_flushVars(widget) end;

---设置文本颜色
---* widget    富文本组件
---* color    颜色值(16进制)
---@param widget table
---@param color string
function FGUI:GRichTextField_setColor(widget, color) end;

---获取水平对齐方式
---* widget    富文本组件
---@param widget table
---@return number    对齐方式
function FGUI:GRichTextField_getAlign(widget) end;

---设置水平对齐方式
---* widget    富文本组件
---* align    对齐方式(0:左 1:中 2:右)
---@param widget table
---@param align number
function FGUI:GRichTextField_setAlign(widget, align) end;

---获取垂直对齐方式
---* widget    富文本组件
---@param widget table
---@return number    垂直对齐方式
function FGUI:GRichTextField_getVerticalAlign(widget) end;

---设置垂直对齐方式
---* widget    富文本组件
---* align    垂直对齐方式(0:上 1:中 2:下)
---@param widget table
---@param align number
function FGUI:GRichTextField_setVerticalAlign(widget, align) end;

---获取是否为单行文本
---* widget    含义
---@param widget 类型
---@return 类型
function FGUI:GRichTextField_getSingleLine(widget) end;

---获取是否为单行文本
---* widget    富文本组件
---* value    是否为单行文本
---@param widget table
---@param value boolean
function FGUI:GRichTextField_setSingleLine(widget, value) end;

---获取描边宽度
---* widget    富文本组件
---@param widget table
---@return number
function FGUI:GRichTextField_getStroke(widget) end;

---设置描边宽度
---* widget    富文本组件
---* value    描边宽度(像素)
---@param widget table
---@param value number
function FGUI:GRichTextField_setStroke(widget, value) end;

---设置描边颜色
---* widget    富文本组件
---* color    颜色值(16进制)
---@param widget table
---@param color string
function FGUI:GRichTextField_setStrokeColor(widget, color) end;

---获取阴影偏移量
---* widget    富文本组件
---@param widget table
---@return x, y
function FGUI:GRichTextField_getShadowOffset(widget) end;

---设置阴影偏移量
---* widget    富文本组件
---* x    横向偏移量
---* y    纵向偏移量
---@param widget table
---@param x number
---@param y number
function FGUI:GRichTextField_setShadowOffset(widget, x, y) end;

---获取UBB启用状态
---* widget    富文本组件
---@param widget table
---@return boolean
function FGUI:GRichTextField_getUBBEnabled(widget) end;

---设置UBB启用状态
---* widget    富文本组件
---* enable    是否启用UBB
---@param widget table
---@param enable boolean
function FGUI:GRichTextField_setUBBEnabled(widget, enable) end;

---获取自适应类型
---* widget    富文本组件
---@param widget table
---@return number
function FGUI:GRichTextField_getAutoSize(widget) end;

---设置自适应类型
---* widget    富文本组件
---* type    自适应类型(0:无 1:宽高 2:高度)
---@param widget table
---@param type number
function FGUI:GRichTextField_setAutoSize(widget, type) end;

---获取文本宽度
---* widget    富文本组件
---@param widget table
---@return number
function FGUI:GRichTextField_getTextWidth(widget) end;

---获取文本高度
---* widget    富文本组件
---@param widget table
---@return number
function FGUI:GRichTextField_getTextHeight(widget) end;

---设置链接点击事件
---* widget    富文本组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GRichTextField_setOnLinkClickEvent(widget, callback) end;

---设置HTML解析选项
---* widget    富文本组件
---* underLine    是否显示下划线
---* bgColorId    背景颜色ID(默认-1)
---* linkColorId    链接颜色ID(默认-1)
---* linkHoverBgColorId    悬停背景色ID(默认-1)
---@param widget table
---@param underLine boolean
---@param bgColorId number
---@param linkColorId number
---@param linkHoverBgColorId number
function FGUI:GRichTextField_setHtmlParseOptions(widget, underLine, bgColorId, linkColorId, linkHoverBgColorId) end;

---注册字体
---* name    字体名
---* fontPath    字体ttf文件所在目录
---@param name string
---@param fontPath string
function FGUI:RegisterFont(name, fontPath) end;

---获取默认字体
---@return table    nativeFont
function FGUI:GetDefaultFont() end;

---获取已注册字体
---* name    字体名
---@param name string
---@return table    nativeFont
function FGUI:GetRegisterFont(name) end;

---注销字体
---* name    字体名
---@param name string
function FGUI:UnRegisterFont(name) end;

---打开界面
---* packageName    资源包名称（如"Common"）
---* componentName    组件名称（如"MessageBox"）
---* initData    初始化透传数据
---* layer    界面层级，默认normal<br>FGUI_LAYER = {<br>BG = 1,<br>NORMAL = 1000,<br>NOTICE = 10000,<br>TOP = 20000,<br>}
---* ext    扩展参数
---@param packageName string
---@param componentName string
---@param initData table
---@param layer number
---@param ext table
function FGUI:Open(packageName, componentName, initData, layer, ext) end;

---关闭界面
---* packageName    资源包名称
---* componentName    组件名称
---@param packageName string
---@param componentName string
function FGUI:Close(packageName, componentName) end;

---检查UI是否已打开
---* packageName    资源包名称
---* componentName    组件名称
---@param packageName string
---@param componentName string
---@return boolean    界面是否打开
function FGUI:CheckOpen(packageName, componentName) end;

---设置默认按钮声音
---* soundUrl    按钮点击音效url
---@param soundUrl string
function FGUI:SetDefaultButtonSound(soundUrl) end;

---创建组件[同步方式]
---* parent    父对象
---* packageName    包名
---* objName    组件名
---* bindClass    是否绑定=false时是返回一个显示对象, =true时变成对应类对象
---@param parent table
---@param packageName string
---@param objName string
---@param bindClass boolean
---@return table
function FGUI:CreateObject(parent, packageName, objName, bindClass) end;

---创建组件[异步方式]
---* packageName    包名
---* objName    组件名
---* callback    回调
---* bindClass    =false时是返回一个显示对象, =true时变成对应类对象
---@param packageName string
---@param objName string
---@param callback function
---@param bindClass boolean
function FGUI:CreateObjectAsync(packageName, objName, callback, bindClass) end;

---获取子控件
---* component    父对象
---* path    子控件名
---@param component table
---@param path string
---@return table
function FGUI:GetChild(component, path) end;

---根据索引获取子控件
---* component    父对象
---* index    索引
---@param component table
---@param index number
---@return table
function FGUI:GetChildAt(component, index) end;

---获取控件在组件中的索引
---* widget    组件对象
---* item    需获取索引的控件对象
---@param widget table
---@param item table
---@return number
function FGUI:GetChildIndex(widget, item) end;

---添加子控件
---* component    父对象
---* child    子对象
---@param component table
---@param child table
function FGUI:AddChild(component, child) end;

---按索引添加子控件
---* component    父对象
---* child    子对象
---* index    索引
---@param component table
---@param child table
---@param index number
function FGUI:AddChildAt(component, child, index) end;

---获取父控件
---* component    子对象
---@param component table
---@return table
function FGUI:GetParent(component) end;

---获取子控件数量
---* component    控件对象
---@param component table
---@return number
function FGUI:GetChildCount(component) end;

---获取资源组
---* component    资源组名称
---@param component string
---@return table    group
function FGUI:GetGroup(component) end;

---移除控件
---* widget    控件对象
---* dispose    true:销毁，false：留存在根场景中（不填默认true）
---@param widget table
---@param dispose boolean
function FGUI:RemoveFromParent(widget, dispose) end;

---移除子控件
---* component    父对象
---* child    子对象
---* dispose    true:销毁，false：留存在根场景中（不填默认true）
---@param component table
---@param child table
---@param dispose boolean
function FGUI:RemoveChild(component, child, dispose) end;

---按照索引移除子控件
---* component    父对象
---* index    索引
---* dispose    true:销毁，false：留存在根场景中（不填默认true）
---@param component table
---@param index number
---@param dispose boolean
function FGUI:RemoveChildAt(component, index, dispose) end;

---批量移除子控件
---* widget    父对象
---* beginIndex    开始索引（默认0）
---* endIndex    结束索引（默认-1）endIndex<0 则移除所有子控件
---* dispose    true:销毁，false：留存在根场景中（不填默认true）
---@param widget table
---@param beginIndex number
---@param endIndex number
---@param dispose boolean
function FGUI:RemoveChildren(widget, beginIndex, endIndex, dispose) end;

---获取对象容器
---* widget    对象控件
---@param widget table
function FGUI:GetContainer(widget) end;

---获取所有子控件
---* widget    父对象
---@param widget table
---@return table
function FGUI:GetChildren(widget) end;

---设置控件Int型数据
---* widget    控件对象
---* val    数据
---@param widget table
---@param val number
function FGUI:SetIntData(widget, val) end;

---获取控件Int型数据
---* widget    控件对象
---@param widget table
---@return number
function FGUI:GetIntData(widget) end;

---获取节点唯一ID
---* widget    控件对象
---@param widget table
---@return string
function FGUI:GetID(widget) end;

---获取动效
---* component    控件对象
---* name    动效名
---@param component table
---@param name string
---@return table
function FGUI:GetTransition(component, name) end;

---获取界面的包名
---* panel    界面对象
---@param panel table
---@return string
function FGUI:GetPackageName(panel) end;

---获取界面组件名
---* panel    界面对象
---@param panel table
---@return string
function FGUI:GetComponentName(panel) end;

---获取界面名
---* panel    界面对象
---@param panel table
---@return string
function FGUI:GetName(panel) end;

---设置点击空白区域关闭界面
---* panel    界面对象
---@param panel table
function FGUI:SetCloseUIWhenClickOutside(panel) end;

---获取控件是否可视
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getVisible(widget) end;

---设置控件是否可视
---* widget    控件对象
---* value    是否可视
---@param widget table
---@param value boolean
function FGUI:setVisible(widget, value) end;

---设置控件位置
---* widget    控件对象
---* x    x
---* y    y
---* z    z,默认0
---@param widget table
---@param x number
---@param y number
---@param z number
function FGUI:setPosition(widget, x, y, z) end;

---设置控件横坐标
---* widget    控件对象
---* x    横坐标
---@param widget table
---@param x number
function FGUI:setPositionX(widget, x) end;

---设置控件纵坐标
---* widget    控件对象
---* y    纵坐标
---@param widget table
---@param y number
function FGUI:setPositionY(widget, y) end;

---设置控件深度坐标
---* widget    控件对象
---* z    深度坐标
---@param widget table
---@param z number
function FGUI:setPositionZ(widget, z) end;

---获取控件位置
---* widget    控件对象
---@param widget table
---@return int,int    x,y
function FGUI:getPosition(widget) end;

---获取控件横坐标
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getPositionX(widget) end;

---获取控件纵坐标
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getPositionY(widget) end;

---设置控件宽高尺寸
---* widget    控件对象
---* w    宽
---* h    宽
---@param widget table
---@param w number
---@param h number
function FGUI:setSize(widget, w, h) end;

---获取控件宽高尺寸
---* widget    控件对象
---@param widget table
---@return int,int    宽，高
function FGUI:getSize(widget) end;

---设置控件宽
---* widget    控件对象
---* w    宽
---@param widget table
---@param w number
function FGUI:setWidth(widget, w) end;

---获取控件宽
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getWidth(widget) end;

---设置控件高
---* widget    控件对象
---* h    高
---@param widget table
---@param h number
function FGUI:setHeight(widget, h) end;

---获取控件高
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getHeight(widget) end;

---设置控件轴心点坐标
---* widget    控件对象
---* x    x
---* y    y
---* asAnchor    是否同步修改控件锚点，默认为true
---@param widget table
---@param x number
---@param y number
---@param asAnchor? 类型
function FGUI:setAnchorPoint(widget, x, y, asAnchor) end;

---获取控件轴心点
---* widget    控件对象
---@param widget table
---@return int,int    x,y
function FGUI:getAnchorPoint(widget) end;

---获取控件轴心点横坐标
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getAnchorPointX(widget) end;

---获取控件轴心点纵坐标
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getAnchorPointY(widget) end;

---设置控件是否同步轴心点锚点
---* widget    控件对象
---* value    是否同步
---@param widget table
---@param value boolean
function FGUI:setAsAnchor(widget, value) end;

---获取控件是否同步轴心点锚点
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getAsAnchor(widget) end;

---设置控件缩放
---* widget    控件对象
---* x    x轴缩放
---* y    y轴缩放
---@param widget table
---@param x number
---@param y number
function FGUI:setScale(widget, x, y) end;

---设置控件x轴缩放
---* widget    控件对象
---* x    x轴缩放
---@param widget table
---@param x number
function FGUI:setScaleX(widget, x) end;

---设置控件y轴缩放
---* widget    控件对象
---* y    y轴缩放
---@param widget table
---@param y number
function FGUI:setScaleY(widget, y) end;

---获取控件缩放
---* widget    控件对象
---@param widget table
---@return int,int
function FGUI:getScale(widget) end;

---获取控件x轴缩放
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getScaleX(widget) end;

---获取控件y轴缩放
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getScaleY(widget) end;

---设置控件最小宽度
---* widget    控件对象
---* value    最小宽度
---@param widget table
---@param value number
function FGUI:setMinWidth(widget, value) end;

---设置控件最大宽度
---* widget    控件对象
---* value    最大宽度
---@param widget table
---@param value number
function FGUI:setMaxWidth(widget, value) end;

---设置控件最小高度
---* widget    控件对象
---* value    最小高度
---@param widget table
---@param value number
function FGUI:setMinHeight(widget, value) end;

---设置控件最大高度
---* widget    控件对象
---* value    最大高度
---@param widget table
---@param value number
function FGUI:setMaxHeight(widget, value) end;

---设置控件是否响应触摸
---* widget    控件对象
---* value    是否响应触摸
---@param widget table
---@param value bool
function FGUI:setTouchEnabled(widget, value) end;

---获取控件是否响应触摸
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getTouchEnabled(widget) end;

---设置控件禁止触摸并延时恢复触摸
---* widget    控件对象
---* delay    延迟恢复时间（默认0.2s)
---@param widget table
---@param delay number
function FGUI:delayTouchEnabled(widget, delay) end;

---设置组件不透明属性
---* widget    目标组件
---* value    是否不透明
---@param widget table
---@param value boolean
function FGUI:setOpaque(widget, value) end;

---获取组件不透明属性
---* widget    目标组件
---@param widget table
---@return boolean
function FGUI:getOpaque(widget) end;

---设置控件旋转
---* widget    控件对象
---* value    旋转角度
---@param widget table
---@param value number
function FGUI:setRotation(widget, value) end;

---获取控件旋转
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getRotation(widget) end;

---设置倾斜
---* widget    控件对象
---* skewX    x轴倾斜值
---* skewY    y轴倾斜值
---@param widget table
---@param skewX number
---@param skewY number
function FGUI:setSkew(widget, skewX, skewY) end;

---获取控件倾斜
---* widget    控件对象
---@param widget table
---@return int, int    x, y
function FGUI:getSkew(widget) end;

---设置控件透明度
---* widget    空间按对象
---* value    透明度
---@param widget table
---@param value number
function FGUI:setAlpha(widget, value) end;

---获取控件透明度
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getAlpha(widget) end;

---设置控件是否启用
---* widget    控件对象
---* value    是否启用
---@param widget table
---@param value boolean
function FGUI:setEnabled(widget, value) end;

---获取控件是否启用
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getEnabled(widget) end;

---设置控件是否变灰
---* widget    控件对象
---* isGrey    是否变灰
---@param widget table
---@param isGrey boolean
function FGUI:setGrey(widget, isGrey) end;

---获取控件是否变灰
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getGrey(widget) end;

---设置控件层级
---* widget    控件对象
---* value    层级
---@param widget table
---@param value number
function FGUI:setSortingOrder(widget, value) end;

---获取控件层级
---* widget    控件对象
---@param widget table
---@return number
function FGUI:getSortingOrder(widget) end;

---设置控件是否可拖拽
---* widget    控件对象
---* value    是否可拖拽
---@param widget table
---@param value boolean
function FGUI:setDragable(widget, value) end;

---获取控件是否可拖拽
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getDragable(widget) end;

---获取控件当前是否在被拖拽
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getDragging(widget) end;

---获取拖拽开始位置
---* widget    控件对象
---@param widget table
---@return int, int    x, y
function FGUI:getDragStartPos(widget) end;

---设置控件批处理
---* widget    控件对象
---* v    是否批处理
---@param widget table
---@param v boolean
function FGUI:setFairyBatching(widget, v) end;

---获取控件批处理
---* widget    控件对象
---@param widget table
---@return boolean
function FGUI:getFairyBatching(widget) end;

---获取控件世界坐标
---* widget    控件对象
---@param widget table
---@return int,int
function FGUI:getWorldPosition(widget) end;

---全局坐标转控件本地坐标（计算屏幕缩放）
---* widget    目标控件对象
---* x    全局坐标X值
---* y    全局坐标Y值
---@param widget table
---@param x number
---@param y number
---@return int,int
function FGUI:WorldToLocal(widget, x, y) end;

---将控件局部坐标转换为全局坐标（计算屏幕缩放）
---* widget    需要转换坐标的控件对象
---* x    局部坐标系中的x坐标
---* y    局部坐标系中的y坐标
---@param widget table
---@param x number
---@param y number
---@return int, int
function FGUI:LocalToWorld(widget, x, y) end;

---场景坐标转UI世界坐标
---* x    x
---* y    y
---* z    z
---@param x number
---@param y number
---@param z number
---@return number
function FGUI:SceneConvertToWorld(x, y, z) end;

---创建UI代理对象
---* nativeUI    原生UI对象
---@param nativeUI table
---@return table
function FGUI:ui_delegate(nativeUI) end;

---添加控件关联关系
---* widget    要设置关联的控件
---* target    关联目标控件
---* relationType    关联关系类型(使用relationEnums中的值)
---* usePercent    是否使用百分比关联(默认false)
---@param widget table
---@param target table
---@param relationType string
---@param usePercent boolean
function FGUI:addRelation(widget, target, relationType, usePercent) end;

---阻止事件默认行为
---* eventData    事件数据
---@param eventData table
function FGUI:EventContext_preventDefault(eventData) end;

---划线，以FGUI元素填充
---* widget    控件对象
---* url    填充元素url
---* space    填充元素间隔
---* positions    坐标点序列列表{x1,y1,x2,y2…}
---@param widget table
---@param url string
---@param space number
---@param positions table
function FGUI:GComponent_drawLine(widget, url, space, positions) end;

---清除划线
---* widget    控件对象
---@param widget table
function FGUI:GComponent_clearLine(widget) end;

---获取组件视野中第一个子组件
---* widget    组件对象
---@param widget object
---@return object
function FGUI:GComponent_getFirstChildInView(widget) end;

---添加全局的点击事件
---* eventName    事件名
---* listener    监听方法
---* eventType    事件类型
---@param eventName string
---@param listener function
---@param eventType string
function FGUI:StageEvent_addListener(eventName, listener, eventType) end;

---移除全局点击事件
---* eventName    事件名
---* eventType    事件类型
---@param eventName string
---@param eventType 类型
function FGUI:StageEvent_removeListener(eventName, eventType) end;

---强制刷新FGUI布局
function FGUI:Stage_forceUpdate() end;

---播放动效
---* widget    动效组件
---* onCompleteCB    播放完成回调
---* times    播放次数（默认1）
---* delay    延迟时间/秒（默认0）
---* startTime    开始时间/秒（默认0）
---* endTime    结束时间/秒（默认-1表示完整播放）
---@param widget table
---@param onCompleteCB function
---@param times number
---@param delay number
---@param startTime number
---@param endTime number
function FGUI:Transition_play(widget, onCompleteCB, times, delay, startTime, endTime) end;

---倒放动效
---* widget    动效组件
---* onCompleteCB    播放完成回调
---* times    播放次数（默认1）
---* delay    延迟时间/秒（默认0）
---@param widget table
---@param onCompleteCB function
---@param times number
---@param delay number
function FGUI:Transition_playReverse(widget, onCompleteCB, times, delay) end;

---更改动效播放次数
---* widget    动效组件
---* value    新的播放次数
---@param widget table
---@param value number
function FGUI:Transition_changePlayTimes(widget, value) end;

---设置动效自动播放
---* widget    动效组件
---* isAutoPlay    是否自动播放
---* times    播放次数
---* delay    延迟时间/秒
---@param widget table
---@param isAutoPlay boolean
---@param times number
---@param delay number
function FGUI:Transition_setAutoPlay(widget, isAutoPlay, times, delay) end;

---停止动效
---* widget    动效组件
---* isSetToComplete    是否跳到完成状态（默认true）
---* isProcessCB    是否执行回调（默认false）
---@param widget table
---@param isSetToComplete boolean
---@param isProcessCB boolean
function FGUI:Transition_stop(widget, isSetToComplete, isProcessCB) end;

---暂停/恢复动效
---* widget    动效组件
---* isPaused    是否暂停
---@param widget table
---@param isPaused boolean
function FGUI:Transition_setPaused(widget, isPaused) end;

---释放动效资源
---* widget    动效组件
---@param widget table
function FGUI:Transition_dispose(widget) end;

---设置关键帧回调
---* widget    动效组件
---* label    关键帧标签
---* hookCB    回调函数
---@param widget table
---@param label string
---@param hookCB function
function FGUI:Transition_setHook(widget, label, hookCB) end;

---清除所有关键帧回调
---* widget    动效组件
---@param widget table
function FGUI:Transition_clearHooks(widget) end;

---设置动效目标对象
---* widget    动效组件
---* label    目标标签
---* newTarget    新目标对象
---@param widget table
---@param label string
---@param newTarget table
function FGUI:Transition_setTarget(widget, label, newTarget) end;

---设置动效片段时长
---* widget    动效组件
---* label    片段标签
---* value    持续时间/秒
---@param widget table
---@param label string
---@param value number
function FGUI:Transition_setDuration(widget, label, value) end;

---获取关键帧时间
---* widget    动效组件
---* label    关键帧标签
---@param widget table
---@param label string
---@return number
function FGUI:Transition_getLabelTime(widget, label) end;

---检查是否正在播放
---* widget    动效组件
---@param widget table
---@return boolean
function FGUI:Transition_getIsPlaying(widget) end;

---获取动效总时长
---* widget    动效组件
---@param widget table
---@return number
function FGUI:Transition_getTotalDuration(widget) end;

---获取播放速度
---* widget    动效组件
---@param widget table
---@return number
function FGUI:Transition_getTimeScale(widget) end;

---设置播放速度
---* widget    动效组件
---* value    时间缩放系数
---@param widget table
---@param value number
function FGUI:Transition_setTimeScale(widget, value) end;

---检查是否忽略引擎时间缩放
---* widget    动效组件
---@param widget table
---@return boolean
function FGUI:Transition_getIgnoreEngineTimeScale(widget) end;

---设置是否忽略引擎时间缩放
---* widget    动效组件
---* value    是否忽略
---@param widget table
---@param value boolean
function FGUI:Transition_setIgnoreEngineTimeScale(widget, value) end;

---设置装载器资源路径
---* widget    装载器组件
---* url    资源路径
---* callBack    加载完成回调
---* safe    是否安全
---@param widget table
---@param url string
---@param callBack function
---@param safe boolean
function FGUI:GLoader_setUrl(widget, url, callBack, safe) end;

---设置装载器网络资源路径
---* widget    装载器组件
---* url    http资源地址
---* callBack    加载完成回调
---@param widget table
---@param url string
---@param callBack function
function FGUI:GLoader_setHttpUrl(widget, url, callBack) end;

---设置装载器纹理
---* widget    装载器组件
---* tex    纹理
---* autoDestroy    是否自动销毁纹理
---@param widget table
---@param tex Texture
---@param autoDestroy boolean
function FGUI:GLoader_setTexture(widget, tex, autoDestroy) end;

---设置装载器水平对齐方式
---* widget    装载器组件
---* align    对齐方式(0:左 1:中 2:右)
---@param widget table
---@param align number
function FGUI:GLoader_setAlign(widget, align) end;

---获取装载器水平对齐方式
---* widget    装载器组件
---@param widget table
---@return number    对齐方式
function FGUI:GLoader_getAlign(widget) end;

---设置装载器垂直对齐方式
---* widget    装载器组件
---* verticalAlign    对齐方式(0:上 1:中 2:下)
---@param widget table
---@param verticalAlign number
function FGUI:GLoader_setVertAlign(widget, verticalAlign) end;

---获取装载器垂直对齐方式
---* widget    装载器组件
---@param widget table
---@return number    对齐方式
function FGUI:GLoader_getVertAlign(widget) end;

---设置装载器填充处理方式
---* widget    装载器组件
---* fill    填充方式(0-5)
---@param widget table
---@param fill number
function FGUI:GLoader_setFill(widget, fill) end;

---获取装载器填充处理方式
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getFill(widget) end;

---设置装载器是否允许改变尺寸
---* widget    装载器组件
---* useResize    是否允许改变尺寸
---@param widget table
---@param useResize boolean
function FGUI:GLoader_setUseResize(widget, useResize) end;

---获取装载器是否允许改变尺寸
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getUseResize(widget) end;

---设置装载器是否仅允许缩小
---* widget    装载器组件
---* shrinkOnly    是否仅允许缩小
---@param widget table
---@param shrinkOnly boolean
function FGUI:GLoader_setShrinkOnly(widget, shrinkOnly) end;

---获取装载器是否仅允许缩小
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getShrinkOnly(widget) end;

---设置装载器是否自动调整大小
---* widget    装载器组件
---* autoSize    是否自动调整大小
---@param widget table
---@param autoSize boolean
function FGUI:GLoader_setAutoSize(widget, autoSize) end;

---获取装载器自动调整大小状态
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getAutoSize(widget) end;

---设置帧动画播放状态
---* widget    装载器组件
---* playing    是否播放
---@param widget table
---@param playing boolean
function FGUI:GLoader_setPlaying(widget, playing) end;

---获取帧动画播放状态
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getPlaying(widget) end;

---设置动画当前帧
---* widget    装载器组件
---* frame    帧序号
---@param widget table
---@param frame number
function FGUI:GLoader_setFrame(widget, frame) end;

---获取帧动画当前帧
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getFrame(widget) end;

---设置帧动画播放速度
---* widget    装载器组件
---* timeScale    1为正常速度
---@param widget table
---@param timeScale? number
function FGUI:GLoader_setTimeScale(widget, timeScale) end;

---获取帧动画播放速度
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getTimeScale(widget) end;

---设置是否忽略引擎时间缩放
---* widget    装载器组件
---* ignoreEngineTimeScale    是否忽略Time.timeScale
---@param widget table
---@param ignoreEngineTimeScale boolean
function FGUI:GLoader_setIgnoreEngineTimeScale(widget, ignoreEngineTimeScale) end;

---获取是否忽略引擎时间缩放
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getIgnoreEngineTimeScale(widget) end;

---手动推进动画进度
---* widget    装载器组件
---* time    推进时间(秒)
---@param widget table
---@param time number
function FGUI:GLoader_advance(widget, time) end;

---设置装载器自定义材质
---* widget    装载器组件
---* material    Unity材质
---@param widget table
---@param material table
function FGUI:GLoader_setMaterial(widget, material) end;

---获取装载器当前材质
---* widget    装载器组件
---@param widget table
---@return table
function FGUI:GLoader_getMaterial(widget) end;

---获取装载器颜色值
---* widget    装载器组件
---@param widget table
---@return string
function FGUI:GLoader_getColor(widget) end;

---设置装载器颜色值
---* widget    装载器组件
---* color    十六进制颜色值
---@param widget table
---@param color string
function FGUI:GLoader_setColor(widget, color) end;

---获取装载器填充方法
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getFillMethod(widget) end;

---设置装载器填充方法
---* widget    装载器组件
---* fillMethod    填充方法(0-5) 0：无 1：水平 2：竖直 3：90度 4：180度 5：360度
---@param widget table
---@param fillMethod number
function FGUI:GLoader_setFillMethod(widget, fillMethod) end;

---获取装载器填充原点
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getFillOrigin(widget) end;

---设置装载器填充原点
---* widget    装载器组件
---* fillOrigin    填充原点值
---@param widget table
---@param fillOrigin number
function FGUI:GLoader_setFillOrigin(widget, fillOrigin) end;

---获取装载器填充方向是否为顺时针方向
---* widget    装载器组件
---@param widget table
---@return boolean
function FGUI:GLoader_getFillClockwise(widget) end;

---设置装载器填充原点是否为顺时针方向
---* widget    装载器组件
---* fillClockwise    是否为顺时针方向
---@param widget table
---@param fillClockwise boolean
function FGUI:GLoader_setFillClockwise(widget, fillClockwise) end;

---获取填充比例
---* widget    装载器组件
---@param widget table
---@return number
function FGUI:GLoader_getFillAmount(widget) end;

---设置装载器填充比例
---* widget    装载器组件
---* fillAmount    填充比例(0-1)
---@param widget table
---@param fillAmount number
function FGUI:GLoader_setFillAmount(widget, fillAmount) end;

---获取装载器的图片
---* widget    装载器组件
---@param widget table
---@return table
function FGUI:GLoader_getImage(widget) end;

---获取装载器帧动画组件
---* widget    装载器组件
---@param widget table
---@return table
function FGUI:GLoader_getMovieClip(widget) end;

---获取装载器内部组件
---* widget    装载器组件
---@param widget table
---@return table
function FGUI:GLoader_getComponent(widget) end;

---获取装载器颜色滤镜
---* widget    装载器组件
---@param widget table
---@return table
function FGUI:GLoader_getFilter(widget) end;

---设置装载器颜色滤镜
---* widget    滤镜对象
---@param widget table
function FGUI:GLoader_setFilter(widget) end;

---获取装载器混合模式
---* widget    装载器组件
---@param widget table
---@return number    混合模式(0-4)
function FGUI:GLoader_getBlendMode(widget) end;

---设置装载器混合模式
---* widget    装载器组件
---* blendMode    混合模式 0: Normal (正常混合) 1: None (无混合) 2: Add (叠加/发光效果) 3: Multiply (正片叠底/变暗效果) 4: Screen (滤色/变亮效果)
---@param widget table
---@param blendMode number
function FGUI:GLoader_setBlendMode(widget, blendMode) end;

---获取文本内容
---* widget    文本组件
---@param widget table
---@return string
function FGUI:GTextField_getText(widget) end;

---设置文本内容
---* widget    文本组件
---* text    文本内容
---@param widget table
---@param text string
function FGUI:GTextField_setText(widget, text) end;

---文本设置占位变量
---* widget    富文本组件
---* name    占位变量名（如 “name” 表示 {name}）
---* value    变量值
---@param widget table
---@param name number
---@param value string
function FGUI:GTextField_setVar(widget, name, value) end;

---刷新模板变量
---* widget    文本组件
---@param widget table
function FGUI:GTextField_flushVars(widget) end;

---检查字符是否存在
---* widget    文本组件
---* ch    要检查的字符
---@param widget table
---@param ch string
---@return boolean
function FGUI:GTextField_hasCharacter(widget, ch) end;

---获取文本格式
---* widget    文本组件
---@param widget table
---@return table
function FGUI:GTextField_getTextFormat(widget) end;

---设置文本格式
---* widget    文本组件
---* textFormat    文本格式对象
---@param widget table
---@param textFormat table
function FGUI:GTextField_setTextFormat(widget, textFormat) end;

---获取文本颜色
---* widget    文本组件
---@param widget table
---@return string
function FGUI:GTextField_getColor(widget) end;

---设置文本颜色
---* widget    文本组件
---* color    颜色值(16进制字符串)
---@param widget table
---@param color string
function FGUI:GTextField_setColor(widget, color) end;

---获取对齐方式
---* widget    文本组件
---@param widget table
---@return number    对齐方式
function FGUI:GTextField_getAlign(widget) end;

---设置水平对齐方式
---* widget    文本组件
---* value    对齐方式(0:左 1:中 2:右)
---@param widget table
---@param value number
function FGUI:GTextField_setAlign(widget, value) end;

---获取垂直对齐方式
---* widget    文本组件
---@param widget table
---@return number    垂直对齐方式
function FGUI:GTextField_getVerticalAlign(widget) end;

---设置垂直对齐方式
---* widget    文本组件
---* value    垂直对齐方式(0:上 1:中 2:下)
---@param widget table
---@param value number
function FGUI:GTextField_setVerticalAlign(widget, value) end;

---获取单行模式状态
---* widget    文本组件
---@param widget table
---@return boolean
function FGUI:GTextField_getSingleLine(widget) end;

---设置单行模式
---* widget    文本组件
---* value    是否单行显示
---@param widget table
---@param value boolean
function FGUI:GTextField_setSingleLine(widget, value) end;

---获取描边宽度
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getStroke(widget) end;

---设置描边宽度
---* widget    文本组件
---* value    描边宽度(像素)
---@param widget table
---@param value number
function FGUI:GTextField_setStroke(widget, value) end;

---获取描边颜色
---* widget    文本组件
---@param widget table
---@return string
function FGUI:GTextField_getStrokeColor(widget) end;

---设置描边颜色
---* widget    文本组件
---* strokeColor    描边颜色(16进制字符串)
---@param widget table
---@param strokeColor string
function FGUI:GTextField_setStrokeColor(widget, strokeColor) end;

---获取阴影偏移量
---* widget    文本组件
---@param widget table
---@return table
function FGUI:GTextField_getShadowOffset(widget) end;

---设置阴影偏移量
---* widget    文本组件
---* value    阴影偏移量对象
---@param widget table
---@param value table
function FGUI:GTextField_setShadowOffset(widget, value) end;

---获取UBB解析状态
---* widget    文本组件
---@param widget table
---@return boolean
function FGUI:GTextField_getUBBEnabled(widget) end;

---设置UBB解析状态
---* widget    文本组件
---* value    是否启用UBB解析
---@param widget table
---@param value boolean
function FGUI:GTextField_setUBBEnabled(widget, value) end;

---获取自适应模式
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getAutoSize(widget) end;

---设置自适应模式
---* widget    文本组件
---* value    自适应模式(0:无 1:宽高 2:高度)
---@param widget table
---@param value number
function FGUI:GTextField_setAutoSize(widget, value) end;

---获取文本宽度
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getTextWidth(widget) end;

---获取文本高度
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getTextHeight(widget) end;

---设置文本字体
---* widget    文本组件
---* fontName    字体名字
---@param widget table
---@param fontName string
function FGUI:GTextField_setFont(widget, fontName) end;

---设置文本字体大小
---* widget    文本组件
---* size    字体大小
---@param widget table
---@param size number
function FGUI:GTextField_setFontSize(widget, size) end;

---获取文本字体大小
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getFontSize(widget) end;

---设置文本行间距
---* widget    文本组件
---* v    行间距值
---@param widget table
---@param v number
function FGUI:GTextField_setLineSpacing(widget, v) end;

---获取文本行间距
---* widget    文本组件
---@param widget table
---@return number
function FGUI:GTextField_getLineSpacing(widget) end;

---设置文本下划线
---* widget    文本组件
---* enable    是否启用
---@param widget table
---@param enable boolean
function FGUI:GTextField_setUnderline(widget, enable) end;

---获取文本下划线状态
---* widget    文本组件
---@param widget table
---@return boolean
function FGUI:GTextField_getUnderline(widget) end;

---获取标签文本
---* widget    标签组件
---@param widget table
---@return string
function FGUI:GLabel_getTitle(widget) end;

---设置标签文本
---* widget    标签组件
---* title    要显示的文本
---@param widget table
---@param title string
function FGUI:GLabel_setTitle(widget, title) end;

---获取标签图标
---* widget    标签组件
---@param widget table
---@return table
function FGUI:GLabel_getIcon(widget) end;

---设置标签图标
---* widget    标签组件
---* url    图标资源路径
---* safe    是否安全
---@param widget table
---@param url string
---@param safe boolean
function FGUI:GLabel_setIcon(widget, url, safe) end;

---获取是否可编辑
---* widget    标签组件
---@param widget table
---@return boolean
function FGUI:GLabel_getEditable(widget) end;

---设置是否可编辑
---* widget    标签组件
---* value    是否允许编辑
---@param widget table
---@param value boolean
function FGUI:GLabel_setEditable(widget, value) end;

---设置文本颜色
---* widget    标签组件
---* color    十六进制颜色值(如”#FFFFFF”)
---@param widget table
---@param color string
function FGUI:GLabel_setTitleColor(widget, color) end;

---获取文本字号
---* widget    标签组件
---@param widget table
---@return number
function FGUI:GLabel_getTitleFontSize(widget) end;

---设置文本字号
---* widget    标签组件
---* size    字体大小
---@param widget table
---@param size number
function FGUI:GLabel_setTitleFontSize(widget, size) end;

---获取文本框对象
---* widget    标签组件
---@param widget table
---@return table
function FGUI:GLabel_getTextField(widget) end;

---获取布局类型
---* widget    组容器对象
---@param widget table
---@return number
function FGUI:GGroup_getLayout(widget) end;

---设置布局类型
---* widget    组容器对象
---* layout    布局类型(0:无 1:水平 2:垂直)
---@param widget table
---@param layout number
function FGUI:GGroup_setLayout(widget, layout) end;

---设置行间距
---* widget    组容器对象
---* gap    间距像素值
---@param widget table
---@param gap number
function FGUI:GGroup_setLineGap(widget, gap) end;

---获取行间距
---* widget    组容器对象
---@param widget table
---@return number
function FGUI:GGroup_getLineGap(widget) end;

---设置列间距
---* widget    组容器对象
---* gap    含义
---@param widget table
---@param gap? number
function FGUI:GGroup_setColumeGap(widget, gap) end;

---获取列间距
---* widget    组容器对象
---@param widget table
---@return number
function FGUI:GGroup_getColumnGap(widget) end;

---设置是否排除隐藏项
---* widget    组容器对象
---* b    是否排除隐藏项
---@param widget table
---@param b boolean
function FGUI:GGroup_setExcludeInvisibles(widget, b) end;

---获取是否排除隐藏项
---* widget    组容器对象
---@param widget table
---@return boolean
function FGUI:GGroup_getExcludeInvisibles(widget) end;

---设置是否禁用自动尺寸
---* widget    组容器对象
---* b    是否禁用自动尺寸
---@param widget table
---@param b boolean
function FGUI:GGroup_setAutoSizeDisabled(widget, b) end;

---获取是否禁用自动尺寸
---* widget    组容器对象
---@param widget table
---@return boolean
function FGUI:GGroup_getAutoSizeDisabled(widget) end;

---设置主网格最小尺寸
---* widget    组容器对象
---* size    最小像素尺寸
---@param widget table
---@param size number
function FGUI:GGroup_setMainGridMinSize(widget, size) end;

---获取主网格最小尺寸
---* widget    组容器对象
---@param widget table
---@return number
function FGUI:GGroup_getMainGridMinSize(widget) end;

---设置主网格索引
---* widget    组容器对象
---* idx    网格索引
---@param widget table
---@param idx number
function FGUI:GGroup_setMainGridIndex(widget, idx) end;

---获取主网格索引
---* widget    组容器对象
---@param widget table
---@return number
function FGUI:GGroup_getMainGridIndex(widget) end;

---标记边界变更
---* widget    组容器对象
---* bPositionChangedOnly    是否仅位置变化(默认false)
---@param widget table
---@param bPositionChangedOnly boolean
function FGUI:GGroup_setBoundsChangedFlag(widget, bPositionChangedOnly) end;

---确保边界正确
---* widget    组容器对象
---@param widget table
function FGUI:GGroup_ensureBoundsCorrect(widget) end;

---获取输入事件是否为双击
---* eventData    输入事件数据
---@param eventData table
---@return boolean
function FGUI:InputEvent_getIsDoubleClick(eventData) end;

---获取输入事件的点击次数
---* eventData    输入事件数据
---@param eventData table
---@return number
function FGUI:InputEvent_getClickCount(eventData) end;

---从输入事件数据中获取当前触摸ID
---* eventData    输入事件数据
---@param eventData table
---@return number
function FGUI:InputEvent_getTouchId(eventData) end;

---获取长按时间
---* eventData    输入事件数据
---@param eventData table
---@return number
function FGUI:InputEvent_getHoldTime(eventData) end;

---获取触摸事件坐标
---* eventData    触摸事件
---@param eventData table
---@return int, int
function FGUI:getTouchPosition(eventData) end;

---添加组件左键点击事件（覆盖）
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:addOnClickEvent(component, func) end;

---添加组件左键点击事件（覆盖）
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:setOnClickEvent(component, func) end;

---移除左键点击事件
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:removeOnClickEvent(component, func) end;

---添加组件左键点击事件（叠加）
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:addOnClickMultipleEvent(component, func) end;

---添加组件右键点击事件(叠加)
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:addOnRightClickEvent(component, func) end;

---添加组件右键点击事件（覆盖）
---* component    控件对象
---* func    事件回调
---@param component table
---@param func function
function FGUI:setOnRightClickEvent(component, func) end;

---添加组件触摸事件
---* component    控件对象
---* beginFunc    触摸开始回调
---* moveFunc    触摸移动回调
---* endFunc    触摸结束回调
---@param component table
---@param beginFunc function
---@param moveFunc function
---@param endFunc function
function FGUI:setOnTouchEvent(component, beginFunc, moveFunc, endFunc) end;

---添加组件拖拽事件
---* component    组件对象
---* dragStartFunc    拖拽开始回调
---* dragMoveFunc    拖拽移动回调
---* dragEndFunc    拖拽结束回调
---@param component table
---@param dragStartFunc function
---@param dragMoveFunc function
---@param dragEndFunc function
function FGUI:setOnDragEvent(component, dragStartFunc, dragMoveFunc, dragEndFunc) end;

---添加组件触摸结束事件（叠加）
---* component    组件对象
---* endFunc    触摸结束回调
---@param component table
---@param endFunc function
function FGUI:addOnTouchEndEvent(component, endFunc) end;

---设置控件位置改变回调
---* component    控件对象
---* endFunc    回调
---@param component table
---@param endFunc function
function FGUI:setOnPositionChanged(component, endFunc) end;

---添加对象被选中时触发
---* component    控件对象
---* func    回调
---@param component table
---@param func function
function FGUI:addOnFocusIn(component, func) end;

---设置对象被选中时触发
---* component    控件对象
---* func    回调
---@param component table
---@param func function
function FGUI:setOnFocusIn(component, func) end;

---添加对象不再被选中时触发
---* component    控件对象
---* func    回调
---@param component table
---@param func function
function FGUI:addOnFocusOut(component, func) end;

---设置对象不再被选中时触发
---* component    控件对象
---* func    回调
---@param component table
---@param func function
function FGUI:setOnFocusOut(component, func) end;

---开始拖拽操作
---* source    拖拽源组件
---* icon    拖拽图标资源名
---* sourceData    自定义拖拽数据(可选)
---* touchId    触摸点ID(多指触控时使用，可选)
---@param source table
---@param icon string
---@param sourceData any
---@param touchId number
function FGUI:DragDropManager_startDrag(source, icon, sourceData, touchId) end;

---获取拖拽时的拖拽代理对象
---@return table
function FGUI:DragDropManager_getDragAgent() end;

---阻止事件传递到父节点
---* eventData    事件数据
---@param eventData table
function FGUI:EventContext_stopPropagation(eventData) end;

---获得事件的发起者
---* eventData    事件数据
---@param eventData table
function FGUI:EventContext_getInitiator(eventData) end;

---捕获触摸事件
---* eventData    事件数据
---@param eventData table
function FGUI:EventContext_captureTouch(eventData) end;

---设置拖拽开始事件
---* component    组件对象
---* dragStartFunc    拖拽开始回调
---* draggable    是否可以拖拽
---@param component table
---@param dragStartFunc function
---@param draggable boolean
function FGUI:setOnDragStartEvent(component, dragStartFunc, draggable) end;

---设置拖放放置事件监听
---* component    放置目标节点（组件）
---* dragDropFunc    拖放放置时回调函数
---@param component table
---@param dragDropFunc function
function FGUI:setOnDropEvent(component, dragDropFunc) end;

---设置组件滚动事件
---* component    控件对象
---* rollOverFunc    滚动区域内回调
---* rollOutFunc    滚动区域外回调
---@param component table
---@param rollOverFunc function
---@param rollOutFunc function
function FGUI:setOnRollEvent(component, rollOverFunc, rollOutFunc) end;

---创建动画对象
---* parent    父对象
---* id    动画资源ID
---* callback    创建完成回调
---@param parent table
---@param id string
---@param callback function
---@return table
function FGUI:GMovieClip_create(parent, id, callback) end;

---获取动画播放状态
---* widget    动画对象
---@param widget table
---@return boolean
function FGUI:GMovieClip_getPlaying(widget) end;

---设置动画播放状态
---* widget    动画对象
---* playing    是否播放
---@param widget table
---@param playing boolean
function FGUI:GMovieClip_setPlaying(widget, playing) end;

---获取动画当前帧
---* widget    动画对象
---@param widget table
---@return number
function FGUI:GMovieClip_getFrame(widget) end;

---设置动画当前帧
---* widget    动画对象
---* frame    帧序号
---@param widget table
---@param frame number
function FGUI:GMovieClip_setFrame(widget, frame) end;

---获取动画颜色值
---* widget    动画对象
---@param widget table
---@return string
function FGUI:GMovieClip_getColor(widget) end;

---设置动画颜色
---* widget    动画对象
---* color    十六进制颜色值(如“#FFFFFF”)
---@param widget table
---@param color string
function FGUI:GMovieClip_setColor(widget, color) end;

---获取动画翻转状态
---* widget    动画对象
---@param widget table
---@return number
function FGUI:GMovieClip_getFlip(widget) end;

---设置动画翻转状态
---* widget    动画对象
---* flip    翻转状态(0:无 1:水平 2:垂直 3:全部)
---@param widget table
---@param flip number
function FGUI:GMovieClip_setFlip(widget, flip) end;

---获取动画材质
---* widget    动画对象
---@param widget table
---@return table
function FGUI:GMovieClip_getMaterial(widget) end;

---设置动画材质
---* widget    动画对象
---* material    材质对象
---@param widget table
---@param material table
function FGUI:GMovieClip_setMaterial(widget, material) end;

---获取动画播放速度
---* widget    动画对象
---@param widget table
---@return number    当前播放速度
function FGUI:GMovieClip_getTimeScale(widget) end;

---设置动画播放速度
---* widget    动画对象
---* timeScale    播放速度(1.0为正常速度)
---@param widget table
---@param timeScale number
function FGUI:GMovieClip_setTimeScale(widget, timeScale) end;

---获取动画是否忽略引擎时间缩放
---* widget    动画对象
---@param widget table
---@return boolean
function FGUI:GMovieClip_getIgnoreEngineTimeScale(widget) end;

---设置动画是否忽略引擎时间缩放
---* widget    动画对象
---* ignoreEngineTimeScale    是否忽略Time.timeScale
---@param widget table
---@param ignoreEngineTimeScale boolean
function FGUI:GMovieClip_setIgnoreEngineTimeScale(widget, ignoreEngineTimeScale) end;

---重启动画
---* widget    动画对象
---@param widget table
function FGUI:GMovieClip_rewind(widget) end;

---同步动画状态
---* widget    目标动画对象
---* anotherMc    源动画对象
---@param widget table
---@param anotherMc table
function FGUI:GMovieClip_syncStatus(widget, anotherMc) end;

---手动推进动画
---* widget    动画对象
---* time    推进时间(秒)
---@param widget table
---@param time number
function FGUI:GMovieClip_advance(widget, time) end;

---设置播放参数
---* widget    动画对象
---* startFrame    起始帧
---* endFrame    结束帧(-1表示结尾)
---* times    循环次数(0表示无限)
---* endAt    停止帧(-1表示endFrame)
---@param widget table
---@param startFrame number
---@param endFrame number
---@param times number
---@param endAt number
function FGUI:GMovieClip_setPlaySettings(widget, startFrame, endFrame, times, endAt) end;

---设置序列帧播完回调
---* widget    控件对象
---* callBack    回调
---@param widget table
---@param callBack function
function FGUI:GMovieClip_setOnPlayEnd(widget, callBack) end;

---添加序列帧播完回调
---* widget    控件对象
---* callBack    回调
---@param widget table
---@param callBack function
function FGUI:GMovieClip_addOnPlayEnd(widget, callBack) end;

---获取标题类型
---* widget    进度条组件
---@param widget table
---@return number    标题类型
function FGUI:GProgressBar_getTitleType(widget) end;

---设置标题类型
---* widget    进度条组件
---* type    标题类型(默认0)
---@param widget table
---@param type number
function FGUI:GProgressBar_setTitleType(widget, type) end;

---获取最小值
---* widget    进度条组件
---@param widget table
---@return number
function FGUI:GProgressBar_getMin(widget) end;

---设置最小值
---* widget    进度条组件
---* value    最小值
---@param widget table
---@param value number
function FGUI:GProgressBar_setMin(widget, value) end;

---获取最大值
---* widget    进度条组件
---@param widget table
---@return number
function FGUI:GProgressBar_getMax(widget) end;

---设置最大值
---* widget    进度条组件
---* value    最大值
---@param widget table
---@param value number
function FGUI:GProgressBar_setMax(widget, value) end;

---获取进度条的当前值
---* widget    进度条组件
---* practial    practial: =true时获取显示的实际值,用于在tween期间获取值
---@param widget table
---@param practial boolean
---@return number
function FGUI:GProgressBar_getValue(widget, practial) end;

---设置当前值
---* widget    进度条组件
---* value    当前值
---@param widget table
---@param value number
function FGUI:GProgressBar_setValue(widget, value) end;

---获取是否反转
---* widget    进度条组件
---@param widget table
---@return boolean
function FGUI:GProgressBar_getReverse(widget) end;

---设置是否反转
---* widget    进度条组件
---* value    是否反转
---@param widget table
---@param value boolean
function FGUI:GProgressBar_setReverse(widget, value) end;

---修改进度条值（带动画）
---* widget    进度条组件
---* value    目标值
---* duration    持续时间(秒)
---@param widget table
---@param value number
---@param duration number
---@return table
function FGUI:GProgressBar_tweenValue(widget, value, duration) end;

---修改进度条值（无动画）
---* widget    进度条组件
---* newValue    新值
---@param widget table
---@param newValue number
function FGUI:GProgressBar_update(widget, newValue) end;

---获取图片翻转类型
---* widget    图片组件
---@param widget table
---@return number    翻转类型
function FGUI:GImage_getFilp(widget) end;

---设置图片翻转类型
---* widget    图片组件
---* type    翻转类型(0:无 1:水平 2:垂直 3:双向)
---@param widget table
---@param type number
function FGUI:GImage_setFlip(widget, type) end;

---获取图片填充方法
---* widget    图片组件
---@param widget table
---@return number    填充方法(0-5)
function FGUI:GImage_getFillMethod(widget) end;

---设置图片填充方法
---* widget    图片组件
---* type    填充方法(0:无 1:水平 2:垂直 3:径向90 4:径向180 5:径向360)
---@param widget table
---@param type number
function FGUI:GImage_setFillMethod(widget, type) end;

---获取图片填充原点
---* widget    图片组件
---@param widget table
---@return number
function FGUI:GImage_getFillOrigin(widget) end;

---设置图片填充原点
---* widget    图片组件
---* type    填充原点
---@param widget table
---@param type number
function FGUI:GImage_setFillOrigin(widget, type) end;

---获取填充方向
---* widget    图片组件
---@param widget table
---@return boolean
function FGUI:GImage_getFillClockwise(widget) end;

---设置填充方向
---* widget    图片组件
---* isClockwise    是否顺时针填充
---@param widget table
---@param isClockwise boolean
function FGUI:GImage_setFillClockwise(widget, isClockwise) end;

---获取填充比例
---* widget    图片组件
---@param widget table
---@return number
function FGUI:GImage_getFillAmount(widget) end;

---设置图片填充比例
---* widget    图片组件
---* fillAmount    填充比例(0-1)
---@param widget table
---@param fillAmount number
function FGUI:GImage_setFillAmount(widget, fillAmount) end;

---设置FGUI纹理
---* widget    图片组件
---* url    FGUI包内资源路径
---* nativeSize    是否自动适应尺寸(默认true)
---@param widget table
---@param url string
---@param nativeSize boolean
function FGUI:GImage_setTexture(widget, url, nativeSize) end;

---加载外部纹理
---* widget    图片组件
---* path    资源路径
---* nativeSize    是否自动适应尺寸(默认true)
---* callBack    加载完成回调
---@param widget table
---@param path string
---@param nativeSize boolean
---@param callBack function
function FGUI:GImage_loadTexture(widget, path, nativeSize, callBack) end;

---替换图形占位对象
---* widget    图形占位对象
---* Gobject    要替换的显示对象
---@param widget GGraph
---@param Gobject table
function FGUI:GGraph_replaceMe(widget, Gobject) end;

---在前面插入对象
---* widget    图形占位对象
---* Gobject    要插入的显示对象
---@param widget table
---@param Gobject table
function FGUI:GGraph_addBeforeMe(widget, Gobject) end;

---在后面插入对象
---* widget    图形占位对象
---* Gobject    要插入的显示对象
---@param widget table
---@param Gobject table
function FGUI:GGraph_addAfterMe(widget, Gobject) end;

---设置原生显示对象
---* widget    图形占位对象
---* DisplayObject    原生显示对象
---@param widget table
---@param DisplayObject table
function FGUI:GGraph_setNativeObject(widget, DisplayObject) end;

---设置图形颜色
---* widget    图形对象
---* color    十六进制颜色值(如”#FFFFFF”)
---@param widget table
---@param color string
function FGUI:GGraph_setColor(widget, color) end;

---获取图形颜色
---* widget    图形对象
---@param widget table
---@return string
function FGUI:GGraph_getColor(widget) end;

---获取原生图形对象
---* widget    图形对象
---@param widget table
---@return table
function FGUI:GGraph_getShape(widget) end;

---绘制矩形
---* widget    图形对象
---* width    矩形宽度
---* height    矩形高度
---* lineSize    边框粗细
---* lineColor    边框颜色(十六进制)
---* fillColor    填充颜色(十六进制)
---@param widget table
---@param width number
---@param height number
---@param lineSize number
---@param lineColor string
---@param fillColor string
function FGUI:GGraph_drawRect(widget, width, height, lineSize, lineColor, fillColor) end;

---绘制圆角矩形
---* widget    图形对象
---* width    宽度
---* height    高度
---* fillColor    填充颜色(十六进制)
---* ...    四个角的圆角半径(左上,右上,右下,左下)
---@param widget table
---@param width number
---@param height number
---@param fillColor string
---@param ... number
function FGUI:GGraph_drawRoundRect(widget, width, height, fillColor, ...) end;

---绘制椭圆
---* widget    图形对象
---* width    横轴直径
---* height    纵轴直径
---* fillColor    填充颜色(十六进制)
---@param widget table
---@param width number
---@param height number
---@param fillColor string
function FGUI:GGraph_drawEllipse(widget, width, height, fillColor) end;

---绘制多边形
---* widget    图形对象
---* width    包围盒宽度
---* height    包围盒高度
---* fillColor    填充颜色(十六进制)
---* lineSize    边框粗细
---* LineColor    边框颜色(十六进制)
---* ...    x1,y1,x2,y2
---@param widget table
---@param width number
---@param height number
---@param fillColor string
---@param lineSize number
---@param LineColor string
---@param ... number
function FGUI:GGraph_drawPolygon(widget, width, height, fillColor, lineSize, LineColor, ...) end;

---绘制线条
---* widget    图形对象
---* lineWidth    线条宽度
---* lineColor    线条颜色(十六进制)
---* roundEdge    是否圆角端点
---* ...    坐标点序列(x1,y1,x2,y2…)
---@param widget table
---@param lineWidth number
---@param lineColor string
---@param roundEdge boolean
---@param ... number
function FGUI:GGraph_drawLine(widget, lineWidth, lineColor, roundEdge, ...) end;

---清除线条
---* widget    图形对象
---@param widget table
function FGUI:GGraph_clearLine(widget) end;

---获取点击改变值状态
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getChangeOnClick(widget) end;

---设置点击改变值状态
---* widget    滑动条组件
---* value    是否允许点击改变值(直接点轨道)
---@param widget table
---@param value boolean
function FGUI:GSlider_setChangeOnClick(widget, value) end;

---获取可拖动状态
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getCanDrag(widget) end;

---设置可拖动状态
---* widget    滑动条组件
---* value    是否允许拖动
---@param widget table
---@param value boolean
function FGUI:GSlider_setCanDrag(widget, value) end;

---添加值改变事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_addOnChanged(widget, callback) end;

---设置值改变事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_setOnChanged(widget, callback) end;

---添加滑块触摸结束事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_addOnGripTouchEnd(widget, callback) end;

---设置滑块触摸结束事件
---* widget    滑动条组件
---* callback    回调函数
---@param widget table
---@param callback function
function FGUI:GSlider_setOnGripTouchEnd(widget, callback) end;

---获取标题类型
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getTitleType(widget) end;

---设置标题类型
---* widget    滑动条组件
---* titleType    标题显示类型
---@param widget table
---@param titleType number
function FGUI:GSlider_setTitleType(widget, titleType) end;

---获取最小值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getMin(widget) end;

---设置最小值
---* widget    滑动条组件
---* value    最小值
---@param widget table
---@param value number
function FGUI:GSlider_setMin(widget, value) end;

---获取最大值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getMax(widget) end;

---设置最大值
---* widget    滑动条组件
---* value    最大值
---@param widget table
---@param value number
function FGUI:GSlider_setMax(widget, value) end;

---获取当前值
---* widget    滑动条组件
---@param widget table
---@return number
function FGUI:GSlider_getValue(widget) end;

---设置当前值
---* widget    滑动条组件
---* value    要设置的值
---@param widget table
---@param value number
function FGUI:GSlider_setValue(widget, value) end;

---获取整数模式
---* widget    滑动条组件
---@param widget table
---@return boolean
function FGUI:GSlider_getWholeNumbers(widget) end;

---设置整数模式
---* widget    滑动条组件
---* value    是否使用整数模式
---@param widget table
---@param value boolean
function FGUI:GSlider_setWholeNumbers(widget, value) end;

---请求获取邮件列表
function SL:RequestMailList() end;

---删除已读邮件
function SL:RequestDelReadMail() end;

---读邮件
---* mailId    邮件id
---@param mailId number
function SL:RequestReadMail(mailId) end;

---删除邮件
---* mailId    邮件id
---@param mailId number
function SL:RequestDelMail(mailId) end;

---邮件全部提取
function SL:RequestGetAllMailReward() end;

---邮件提取
---* mailId    含义
---@param mailId number
function SL:RequestGetMailRewardByID(mailId) end;

---切换披风
---* isOpen    true:切换披风 false:切换原装
---@param isOpen boolean
function SL:RequestOperateIsOpenFashion(isOpen) end;

---请求进行交易
---* uid    玩家id
---@param uid string
function SL:RequestTrade(uid) end;

---请求取消交易申请
function SL:CancelRequestTrade() end;

---发送同意交易申请请求
---* uid    玩家id
---@param uid string
function SL:RequestAgreeTradeInvite(uid) end;

---发送拒绝交易申请请求
---* uid    玩家id
---@param uid string
function SL:RequestRefuseTradeInvite(uid) end;

---请求取消交易
function SL:RequestEndTrade() end;

---请求改变交易锁定状态
function SL:RequestChangeTradeLock() end;

---请求修改金币
---* count    货币数量
---@param count number
function SL:RequestChangeTradeMoney(count) end;

---添加道具到交易
---* makeIndex    道具唯一id
---@param makeIndex string
function SL:AddItemToTrade(makeIndex) end;

---移除交易栏道具
---* makeIndex    道具唯一id
---@param makeIndex string
function SL:RemoveItemFromTrade(makeIndex) end;

---显示圆圈加载界面
---* autoHideTime    自动隐藏时间
---* tipStr    提示文本
---@param autoHideTime number
---@param tipStr string
function SL:ShowCircleLoading(autoHideTime, tipStr) end;

---关闭圆圈加载界面
function SL:CloseCircleLoading() end;

---打开通用弹窗
---* data    弹出框数据
---@param data table
function SL:OpenCommonDialog(data) end;

---关闭通用弹框
---* data    弹出框数据
---@param data table
function SL:CloseCommonDialog(data) end;

---打开通用提示框（问号提示）
---* data    提示框数据
---@param data table
function SL:OpenCommonHelpDialog(data) end;

---关闭通用提示框
function SL:CloseCommonHelpDialog() end;

---打开快速使用提示框
---* data    道具ItemData
---@param data table
function SL:OpenQuickUseTips(data) end;

---查看目标玩家信息
---* targetId    目标ID
---* notForbid    是否不判断地图禁止查看
---* openID    自定义标识
---* attList    请求哪些属性{“属性1”,“属性1”}
---@param targetId number
---@param notForbid boolean
---@param openID number
---@param attList table
function SL:RequestLookPlayer(targetId, notForbid, openID, attList) end;

---请求玩家自定义数据(头像,头像框等)
---* targetId    玩家id
---@param targetId number
function SL:RequestPlayerCustomData(targetId) end;

---预加载指定资源
---* key    自定义标识
---* fileTable    需求文件路径列表
---* showLoading    是否显示预加载界面
---@param key any
---@param fileTable table
---@param showLoading boolean
function SL:RequestPreLoad(key, fileTable, showLoading) end;

---通过配置文件预加载指定资源
---* file    配置文件路径
---* showLoading    是否显示预加载界面
---@param file string
---@param showLoading boolean
function SL:RequestPreLoadByFile(file, showLoading) end;

---停止预加载资源
---* key    请求下载时候的key，或者配置路径
---@param key string
function SL:PreLoadStop(key) end;

---暂停预加载资源
---* key    请求下载时候的key，或者配置路径
---@param key string
function SL:PreLoadPause(key) end;

---恢复暂停预加载资源
---* key    请求下载时候的key，或者配置路径
---@param key string
function SL:PreLoadUnPause(key) end;

---查询自身店铺信息
function SL:RequestStallSelfShop() end;

---根据页数查询店铺
---* page    第几页
---@param page number
function SL:RequestStallQueryShopByPage(page) end;

---根据摊位名查询店铺
---* name    摊位名
---@param name string
function SL:RequestStallQueryShopByShopName(name) end;

---根据摊主名查询店铺
---* name    摊主名
---@param name string
function SL:RequestStallQueryShopByOwnerName(name) end;

---创建摆摊
---* name    摊位名
---* pos_x    摊位位置坐标x
---* pos_y    摊位位置坐标y
---* pos_z    摊位位置坐标z
---@param name string
---@param pos_x number
---@param pos_y number
---@param pos_z number
function SL:RequestCreateStall(name, pos_x, pos_y, pos_z) end;

---关闭摊位
function SL:RequestCloseStallShop() end;

---请求查询摊位商品信息
---* uid    玩家id
---@param uid string
function SL:RequestStallQueryItems(uid) end;

---请求查询摊位商品信息并打开
---* stallName    摊位名称
---@param stallName string
function SL:RequestOpenShop(stallName) end;

---摆摊上架物品
---* makeindex    物品唯一id
---* count    数量
---* price    物品单价
---* goldType    货币类型id
---@param makeindex string
---@param count number
---@param price number
---@param goldType number
function SL:RequestStallPutOnItem(makeindex, count, price, goldType) end;

---摆摊下架物品
---* makeindex    物品唯一id
---@param makeindex string
function SL:RequestStallTakeOffItem(makeindex) end;

---摆摊购买物品
---* makeindex    物品唯一id
---* price    物品单价
---* count    购买数量
---@param makeindex string
---@param price number
---@param count number
function SL:RequestStallBuyItem(makeindex, price, count) end;

---在拍物品数据
---* page    页码
---@param page number
function SL:RequestAuctionInfo(page) end;

---请求我的上架信息
function SL:RequestAuctionMySells() end;

---拍卖行上架
---* makeindex    物品唯一id
---* count    上架数量
---* price    起拍价格
---* lastprice    一口价价格
---* goldType    货币类型id
---@param makeindex string
---@param count number
---@param price number
---@param lastprice number
---@param goldType number
function SL:RequestAuctionAddSell(makeindex, count, price, lastprice, goldType) end;

---拍卖行下架
---* makeIndex    物品唯一id
---@param makeIndex string
function SL:RequestAuctionBackSell(makeIndex) end;

---请求物品信息
---* index    物品id
---@param index number
function SL:RequestAuctionItemInfo(index) end;

---拍卖行出价
---* makeindex    物品唯一id
---* price    出价价格
---* itemCount    物品数量
---@param makeindex string
---@param price number
---@param itemCount number
function SL:RequestAuctionJoinAuction(makeindex, price, itemCount) end;

---领取拍品
---* makeindex    物品唯一id
---@param makeindex string
function SL:RequestAuctionReceiveItem(makeindex) end;

---请求关注列表
function SL:RequestAuctionFavoriteList() end;

---关注拍品
---* makeIndex    物品唯一id
---@param makeIndex string
function SL:RequestAuctionFavoriteItem(makeIndex) end;

---取消关注拍品
---* makeIndex    物品唯一id
---@param makeIndex string
function SL:RequestAuctionCancelFavoriteItem(makeIndex) end;

---我的竞拍列表
function SL:RequestAuctionMyJoinList() end;

---关闭拍卖行
function SL:RequestAuctionClose() end;

---查询所有操作日志
---* mode    模式 0=普通模式,1=竞拍模式,2=摆摊模式
---@param mode number
function SL:RequestAuctionAllLog(mode) end;

---查询相对应条件的拍卖页
---* data    请求的筛选条件
---* toPage    筛选出来的结果分页的第几页
---@param data table
---@param toPage number
function SL:RequestAuctionPaiMaiPageInfo(data, toPage) end;

---根据搜索内容请求
---* page    页数
---* content    请求内容
---@param page number
---@param content string
function SL:RequestAuctionSearchPaiMai(page, content) end;

---创建CD遮罩
---* parent    父节点
---* time    时间(秒级)
---* timeTotal    含义
---* kind    形状 1.方形 2.圆形
---* isShowTime    isShowTime：是否显示倒计时时间
---* isDoCD    是否开始倒计时
---@param parent object
---@param time number
---@param timeTotal 类型
---@param kind number
---@param isShowTime boolean
---@param isDoCD boolean
---@return object    commonCDMask
function SL:CreateCDMask(parent, time, timeTotal, kind, isShowTime, isDoCD) end;

---显示气泡提醒
---* id    气泡ID
---* type    气泡图片资源路径
---* callback    气泡点击回调
---@param id number
---@param type string
---@param callback function
function SL:AddBubbleTips(id, type, callback) end;

---删除气泡提醒
---* id    气泡ID
---@param id number
function SL:DelBubbleTips(id) end;

---绑定条件显示控件
---* widget    控件对象
---* conditionID    条件配置id
---@param widget object
---@param conditionID number
function SL:BindConditionVisible(widget, conditionID) end;

---请求敏感词检测
---* str    需要检测的文本
---* type    1:昵称类 2:聊天类 3:行会公告
---* callback    检测完毕的回调事件 事件传入参数: param1: boolean 能否通过 param2: 文本
---@param str string
---@param type number
---@param callback function
function SL:RequestCheckSensitiveWord(str, type, callback) end;

---批量检测敏感字
---* strList    字符串表
---* type    1:昵称类 2:聊天类 3:行会公告
---* callback    检测完毕的回调事件 事件传入参数: param1:能否通过(bool)  param2:文本(string)
---@param strList table
---@param type number
---@param callback function
function SL:RequestCheckSensitiveWordEx(strList, type, callback) end;

---震屏
---* shakeTime    震动时间
---* strength    震动强度
---* vibrato    震动次数
---* direction    方向 0:左右震动 1:上下震动 2:混合震动
---@param shakeTime number
---@param strength number
---@param vibrato number
---@param direction number
function SL:ShakeScene(shakeTime, strength, vibrato, direction) end;

---播放相机轨道动画
---* idx    动画id
---@param idx number
function SL:TrackCamera(idx) end;

---停止播放相机轨道动画
function SL:StopTrackCamera() end;

---聚焦屏幕
---* distance    距离目标距离
---* inTime    拉近时间
---* holdTime    持续时间
---* endTime    退回时间
---* focusOffsetX    距离目标的x
---* focusOffsetY    距离目标的y
---* focusOffsetZ    距离目标的z
---@param distance number
---@param inTime number
---@param holdTime number
---@param endTime number
---@param focusOffsetX number
---@param focusOffsetY number
---@param focusOffsetZ number
function SL:FocusCamera(distance, inTime, holdTime, endTime, focusOffsetX, focusOffsetY, focusOffsetZ) end;

---场景是否显示特效
---* visible    是否显示
---@param visible boolean
function SL:SetCameraRendererEffect(visible) end;

---场景是否显示HUD（角色头上的名字、工会、聊天等）
---* visible    是否显示
---@param visible boolean
function SL:SetCameraRendererHUD(visible) end;

---相机跟随目标
---* actorID    id
---@param actorID number
function SL:CameraFollowTarget(actorID) end;

---相机跟随主角
function SL:CameraFollowMaiplayer() end;

---初始化创角场景相机
---* isPlayAnim    是否播放动画
---@param isPlayAnim boolean
function SL:InitCreateSceneCamera(isPlayAnim) end;

---停止播放创角界面相机动画
function SL:StopCreateSceneCameraAnimation() end;

---设置场景灯光
---* index    预设灯光index
---* time    切换灯光速度
---@param index number
---@param time number
function SL:SetSceneLight(index, time) end;

---监听事件列表
---* groupId    事件组id(EventLog表)
---* eventID    事件id
---* eventTag    事件标识
---* eventCB    事件回调
---@param groupId number
---@param eventID string
---@param eventTag string
---@param eventCB 类型
function SL:RequestAddListenerEventList(groupId, eventID, eventTag, eventCB) end;

---移除事件列表监听
---* groupId    事件组id(EventLog表)
---* eventID    事件id
---* eventTag    事件标识
---@param groupId number
---@param eventID string
---@param eventTag string
function SL:RequestRemoveListenerEventList(groupId, eventID, eventTag) end;

---请求NPC商店组数据
---* group    groupId
---@param group number
function SL:RequestGroupData(group) end;

---请求购买商品
---* index    商城道具id
---* count    购买数量
---* npcID    StoreGroup配置表的GroupId
---@param index number
---@param count number
---@param npcID number
function SL:RequestStoreBuy(index, count, npcID) end;

---请求卖出商品
---* group    GroupId
---* sellList    makeIndex#数量， 不带数量默认全卖出
---@param group number
---@param sellList string
function SL:RequestNPCStoreSell(group, sellList) end;

---请求排行榜数据
---* rankID    类别id
---* campID    阵营id
---* JobID    职业id
---@param rankID number
---@param campID number
---@param JobID number
function SL:RequestRankListByRankID(rankID, campID, JobID) end;

---请求玩家排行榜数据
---* userID    玩家id
---@param userID number
function SL:RequestRankPlayerData(userID) end;

---打开商城
function SL:OnOpenRecharge() end;

---引导结束
function SL:OnGuideEnd() end;

---打开活动界面
function SL:OnOpenActivity() end;

---打开客服UI
---* data    自定义参数
---@param data talbe
function SL:OpenSDKKeFu(data) end;

---注销账号
---* data    自定义参数
---@param data talbe
function SL:DeletaAccount(data) end;

---打开ICP地址
function SL:OpenICPURL() end;

---撤销隐私协议
function SL:RevokePrivatePolicy() end;

---检查是否有聊天敏感词
---* str    需要检测的内容
---* func    回调，param1是否有聊天敏感字
---@param str string
---@param func function
function SL:CheckHaveSensitiveChat(str, func) end;

---替换输入内容
---* str    替换文字
---@param str string
function SL:ReplaceChatInput(str) end;

---聊天框预输入表情
---* config    config = {replace=表情信息}
---@param config table
function SL:AppendChatInput(config) end;

---私聊目标
---* data    目标玩家信息
---@param data table
function SL:PrivateChatWithTarget(data) end;

---删除聊天记录
---* uid    目标uid
---@param uid string
function SL:PrivateChatDelete(uid) end;

---解析聊天消息
---* msg    需要解析的消息
---@param msg string
---@return 类型    Parse(msg)
function SL:ChatParser_Parse(msg) end;

---打开麦克风
---* maxSec    最大时间（最大等待多久结束）
---* func    开启成功回调
---@param maxSec number
---@param func function
---@return 类型    StartMicrophone(maxSec, func)
function SL:StartMicrophone(maxSec, func) end;

---关闭麦克风
function SL:EndMicrophone() end;

---根据音频信息播放音频
---* VoiceInfo    音频信息（VoiceInfo.url VoiceInfo.fileName
---* successback    成功回调
---* finishCB    结束回调
---@param VoiceInfo table
---@param successback function
---@param finishCB function
function SL:PlayByVoiceFile(VoiceInfo, successback, finishCB) end;

---停止播放音频
function SL:StopPlayVoice() end;

---发送聊天框固定信息
---* msg    提示内容
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---* time    倒计时
---* sendName    发送者名字
---* sendId    发送者userid
---@param msg string
---@param fColor number
---@param bColor number
---@param time number
---@param sendName string
---@param sendId string
function SL:ShowChatTopTip(msg, fColor, bColor, time, sendName, sendId) end;

---发送屏幕滚动信息
---* msg    消息
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---* y    滚动y坐标
---* count    滚动次数
---* Ext    扩展参数
---* fSize    字体大小
---@param msg string
---@param fColor number
---@param bColor number
---@param y number
---@param count number
---@param Ext table
---@param fSize number
function SL:ShowScreenRollTip(msg, fColor, bColor, y, count, Ext, fSize) end;

---发送屏幕中间大字体信息
---* msg    消息内容
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---* y    显示y坐标
---* count    显示次数
---* time    显示时间
---@param msg string
---@param fColor number
---@param bColor number
---@param y number
---@param count number
---@param time number
function SL:ShowScreenCenterTip(msg, fColor, bColor, y, count, time) end;

---屏幕任意坐标发送公告信息
---* msg    消息内容
---* x    x坐标
---* y    y坐标
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---@param msg string
---@param x number
---@param y number
---@param fColor number
---@param bColor number
function SL:ShowAnyPosTip(msg, x, y, fColor, bColor) end;

---主屏幕弹出公告
---* msg    消息内容
---* x    x坐标
---* y    y坐标
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---* time    显示时间
---* label    标签
---@param msg string
---@param x number
---@param y number
---@param fColor number
---@param bColor number
---@param time number
---@param label string
function SL:ShowScreenPopTip(msg, x, y, fColor, bColor, time, label) end;

---显示倒计时提示
---* msg    含义
---* fColor    字体颜色0-255
---* bColor    背景颜色0-255
---* time    倒计时时间
---* label    标签
---* x    x坐标
---* del    是否删除
---@param msg 类型
---@param fColor number
---@param bColor number
---@param time number
---@param label string
---@param x 类型
---@param del boolean
function SL:ShowCountDownTip(msg, fColor, bColor, time, label, x, del) end;

---文本提示
---* str    提示文本
---@param str string
function SL:ShowSystemTips(str) end;

---发送到系统聊天框
---* str    文本内容
---* FColor    字体颜色0-255
---* BColor    背景颜色0-255
---@param str string
---@param FColor number
---@param BColor number
function SL:ShowSystemChat(str, FColor, BColor) end;

---发送GM命令到聊天
---* msg    GM消息
---@param msg string
function SL:RequestSendChatGMMsg(msg) end;

---发送聊天
---* msg    消息
---* channel    频道ID
---@param msg string
---@param channel number
function SL:RequestSendChatMsg(msg, channel) end;

---发送坐标到聊天
---* setChannel    频道ID，不填为当前
---* targetUserID    目标Id
---* targetData    目标信息
---@param setChannel number
---@param targetUserID number
---@param targetData table
function SL:RequestSendChatPosMsg(setChannel, targetUserID, targetData) end;

---发送装备到聊天
---* item    物品信息
---* setChannel    频道ID，不填为当前
---* targetID    私聊发送给玩家id
---@param item table
---@param setChannel number
---@param targetID number
function SL:RequestSendChatEquipMsg(item, setChannel, targetID) end;

---发送私聊消息
---* msg    消息内容
---* targetID    目标id
---* targetData    目标数据
---@param msg string
---@param targetID number
---@param targetData table
function SL:RequestSendChatPriavteMsg(msg, targetID, targetData) end;

---发送语音
---* setChannel    频道id，不填为当前
---@param setChannel number
function SL:RequestSendChatVoiceMsg(setChannel) end;

---发送自定义扩展聊天消息
---* msg    聊天内容
---* channel    频道id
---* param    自定义参数
---* callBack    发送成功或失败的回调函数，参数为succ（布尔值，表示是否成功）
---@param msg string
---@param channel number
---@param param table
---@param callBack function
function SL:RequestSendChatExtMsg(msg, channel, param, callBack) end;

---手机震动
function SL:DeviceVibrate() end;

---获取安全区域
---@return table
function SL:GetSafeArea() end;

---切换屏幕分辨率,仅Windows平台生效
---* width    宽
---* hight    高
---* fullScreen    是否全屏
---@param width number
---@param hight number
---@param fullScreen boolean
function SL:SetResolution(width, hight, fullScreen) end;

---拉起充值面板
---* channel    1 支付宝 2 花呗 3 微信 -1不选择(手机端接入SDK不选择支付渠道)
---* currencyID    货币ID
---* price    支付金额
---* productIndex    商品索引/商品ID
---* exchange    获取货币数值
---@param channel number
---@param currencyID number
---@param price number
---@param productIndex number
---@param exchange number
function SL:RequestPay(channel, currencyID, price, productIndex, exchange) end;

---兑换激活码
---* cdk    激活码
---@param cdk string
function SL:RequestCDK(cdk) end;

---输出
function SL:Print() end;

---输出Ex
function SL:PrintEx() end;

---输出错误
function SL:PrintError() end;

---输出表类型数据
---* root    表类型数据
---@param root table
function SL:print_t(root) end;

---递归输出
---* value    数据
---* desciption    描述
---* nesting    递归深度
---@param value any
---@param desciption string
---@param nesting number
function SL:dump(value, desciption, nesting) end;

---输出调用栈回溯
function SL:PrintTraceback() end;

---导入模块
---* file    文件路径
---* reload    是否重新导入
---@param file string
---@param reload boolean
---@return any
function SL:Require(file, reload) end;

---导入文件
---* file    文件路径
---* reload    是否重新加载
---@param file string
---@param reload boolean
---@return any
function SL:RequireFile(file, reload) end;

---判断文件是否存在
---* path    路径
---@param path string
function SL:IsFileExist(path) end;

---指定分隔符拆解一个文件
---* path    路径
---* delimiter    分割符
---* callback    回调
---@param path string
---@param delimiter string
---@param callback function
function SL:LoadTxtFileAsync(path, delimiter, callback) end;

---加载文件
---* path    路径
---* loadCB    回调
---@param path string
---@param loadCB function
function SL:LoadFileRawTextAsync(path, loadCB) end;

---是否资源包存在
---* path    路径
---@param path string
---@return boolean    value
function SL:IsBundleAssetExist(path) end;

---json字符串解密
---* jsonStr    json格式字符
---@param jsonStr string
---@return table    value
function SL:JsonDecode(jsonStr) end;

---json字符串加密
---* jsonData    要转换的数据
---@param jsonData table
---@return string    value
function SL:JsonEncode(jsonData) end;

---哈希表转成按数组
---* hashTab    哈希类表
---* sortFunc    排序规则
---@param hashTab table
---@param sortFunc function
---@return table    value
function SL:HashToSortArray(hashTab, sortFunc) end;

---深拷贝
---* data    数据
---@param data any<T>
---@return any<T>    value
function SL:CopyData(data) end;

---字符串分割 (取缓存数据)
---* input    输入字符
---* delimiter    分割符
---@param input string
---@param delimiter string
---@return table    value
function SL:Split(input, delimiter) end;

---注册游戏事件回调
---* eventID    游戏事件
---* eventTag    事件标签
---* eventCB    回调函数
---@param eventID string
---@param eventTag string
---@param eventCB function
function SL:RegisterLUAEvent(eventID, eventTag, eventCB) end;

---注销游戏事件回调
---* eventID    游戏事件
---* eventTag    事件标签
---@param eventID string
---@param eventTag string
function SL:UnRegisterLUAEvent(eventID, eventTag) end;

---发送lua事件通知
---* name    游戏事件
---* ...    参数
---@param name string
---@param ... any
function SL:onLUAEvent(name, ...) end;

---网络请求
---* url    网址
---* callback    回调函数
---* header    请求头
---@param url string
---@param callback function
---@param header string
function SL:HTTPRequestGet(url, callback, header) end;

---网络提交
---* url    网址
---* callback    回调函数
---* data    参数
---* header    请求头
---@param url string
---@param callback function
---@param data string
---@param header string
function SL:HTTPRequestPost(url, callback, data, header) end;

---向后端发消息
---* msgID    消息号
---* p1    参数
---* p2    参数
---* p3    参数
---* sendData    参数
---@param msgID number
---@param p1 any
---@param p2 any
---@param p3 any
---@param sendData any
function SL:SendNetMsg(msgID, p1, p2, p3, sendData) end;

---向后端发送消息(额外参数)
---* msgID    消息号
---* p1    参数
---* p2    参数
---* p3    参数
---* ...    参数
---@param msgID number
---@param p1 any
---@param p2 any
---@param p3 any
---@param ... any
function SL:SendMsgPack(msgID, p1, p2, p3, ...) end;

---注册网络消息监听
---* msgID    消息号
---* netCB    回调
---* msgType    消息类型
---@param msgID number
---@param netCB function
---@param msgType string
function SL:RegisterNetMsg(msgID, netCB, msgType) end;

---解除网络消息监听
---* msgID    消息号
---* msgType    消息类型
---@param msgID number
---@param msgType string
function SL:UnRegisterNetMsg(msgID, msgType) end;

---16进制颜色转RGB
---* hexString    16进制颜色
---@param hexString string
---@return table    value
function SL:ConvertHexStrToColor(hexString) end;

---RGB颜色转16进制
---* r    RGB颜色
---* g    RGB颜色
---* b    RGB颜色
---@param r number
---@param g number
---@param b number
---@return string    value
function SL:ConvertColorToHexStr(r, g, b) end;

---16进制颜色转RGB
---* hexString    16进制颜色
---@param hexString string
---@return table    value
function SL:ConvertColorFromHexString(hexString) end;

---ID获取颜色
---* color    颜色ID
---@param color number
---@return string    value
function SL:GetColorByStyleId(color) end;

---开启一个定时器
---* callback    回调
---* interval    延时时间(秒)
---@param callback function
---@param interval number
---@return table    value
function SL:Schedule(callback, interval) end;

---开启一个单次定时器
---* callback    回调
---* time    延时时间(秒)
---@param callback function
---@param time number
---@return table    value
function SL:ScheduleOnce(callback, time) end;

---停止一个定时器
---* scheduleID    Promise对象
---@param scheduleID table
function SL:UnSchedule(scheduleID) end;

---重置定时器计时
---* scheduleID    Promise对象
---@param scheduleID table
function SL:ScheduleReset(scheduleID) end;

---设置定时器标记
---* scheduleID    Promise对象
---* tag    标签
---@param scheduleID table
---@param tag string
function SL:SetScheduleTag(scheduleID, tag) end;

---开启一个定时器, 绑定node一直循环
---* node    节点
---* callback    回调
---* delay    延时时间
---@param node table
---@param callback function
---@param delay number
function SL:schedule(node, callback, delay) end;

---开启一个定时器, 绑定node循环次数自定义
---* node    节点
---* callback    回调
---* delay    延时时间
---* times    次数
---@param node table
---@param callback function
---@param delay number
---@param times number
function SL:scheduleEx(node, callback, delay, times) end;

---开启一个单次定时器, 绑定node循环一次
---* node    节点
---* callback    回调
---* delay    延时时间
---* tag    标签
---@param node table
---@param callback function
---@param delay number
---@param tag string
function SL:scheduleOnce(node, callback, delay, tag) end;

---开启一个LateUpdate定时器
---* callback    回调
---* interval    延时时间
---@param callback function
---@param interval number
---@return table    value
function SL:ScheduleLateUpdate(callback, interval) end;

---停止一个LateUpdate定时器
---* scheduleID    Promise对象
---@param scheduleID table
function SL:UnScheduleLateUpdate(scheduleID) end;

---数字转换成万、亿单位
---* n    数字
---* places    保留小数位数
---@param n number
---@param places number
---@return string    value
function SL:GetSimpleNumber(n, places) end;

---数字转化为千分位字符串
---* num    数字
---@param num number
---@return string    formatted
function SL:GetThousandSepString(num) end;

---获取字符串的byte长度
---* str    字符串
---@param str string
---@return number, number    len, chineseLen
function SL:GetUTF8ByteLen(str) end;

---时间格式化成字符串显示
---* time    时间
---@param time number
---@return string    value
function SL:TimeFormatToStr(time) end;

---换算时间戳
---* sec    秒
---@param sec number
---@return number    time
function SL:SecondToDHMS(sec) end;

---换算时间戳扩展
---* sec    秒
---* isToStr    是否转字符串
---* isSimple    是否简化时间(省略分/秒)
---@param sec number
---@param isToStr boolean
---@param isSimple boolean
---@return number/string    time/str
function SL:SecondToHMS(sec, isToStr, isSimple) end;

---十六进制转十进制
---* hexStr    16进制字符串
---@param hexStr string
---@return number    value
function SL:HexToInt(hexStr) end;

---获取16高位
---* value    16进制字符串
---@param value string
---@return string    value
function SL:GetH16Bit(value) end;

---获取16低位
---* value    16进制字符串
---@param value string
---@return string    value
function SL:GetL16Bit(value) end;

---字符串转MD5
---* str    字符串
---@param str string
---@return string    value
function SL:GetStrMD5(str) end;

---table转成config配置表
---* tab    lua表
---* name    文件名
---* dirPath    文件路径
---* sortFunc    排序规则
---* quotKey    非数字键是否使用索引运算符
---@param tab table
---@param name string
---@param dirPath string
---@param sortFunc function
---@param quotKey boolean
function SL:SaveTableToConfig(tab, name, dirPath, sortFunc, quotKey) end;

---获取元变量
---* key    键
---@param key string
function SL:GetMetaValue(key) end;

---获取元变量(简)
---* key    键
---@param key string
function SL:GetValue(key) end;

---设置元变量
---* key    键
---* ...    参数
---@param key string
---@param ... any
function SL:SetMetaValue(key, ...) end;

---设置元变量(简)
---* key    键
---* ...    参数
---@param key string
---@param ... any
function SL:SetValue(key, ...) end;

---输出所有元变量ID
function SL:PrintMetaKey() end;

---输出无参Get表元变量
function SL:PrintAllMetaValue() end;

---跳转到某个超链
---* id    某个ID
---* param    附加参数
---@param id number
---@param param any
function SL:JumpTo(id, param) end;

---提交行为
---* data    提交数据
---@param data table
function SL:SubmitAct(data) end;

---退出到选角界面
function SL:RequestLeaveWorld() end;

---小退
function SL:ForceLeaveWorld() end;

---大退
function SL:RestartGame() end;

---txt脚本挂载
---* index    功能系统ID
---* root    节点
---@param index number
---@param root table
function SL:ComponentAttach(index, root) end;

---txt脚本卸载
---* index    功能系统ID
---@param index number
function SL:ComponentDetach(index) end;

---存储字符到本地
---* key    键
---* value    值
---@param key string
---@param value any
function SL:SetLocalString(key, value) end;

---从本地读取字符
---* key    键
---@param key string
---@return any    value
function SL:GetLocalString(key) end;

---清理本地所有数据
function SL:CleanupLocalString() end;

---获取所有本地数据
---@return table    GetFileData()
function SL:GetAllLocalString() end;

---添加键盘监听
---* codeKeys    键
---* keyTag    键类型
---* pressedCB    按下事件
---* releaseCB    抬起事件
---@param codeKeys string
---@param keyTag string
---@param pressedCB function
---@param releaseCB function
function SL:AddKeyboardEvent(codeKeys, keyTag, pressedCB, releaseCB) end;

---移除键盘监听
---* codeKeys    键
---* keyTag    键类型
---@param codeKeys string
---@param keyTag string
function SL:RemoveKeyboardEvent(codeKeys, keyTag) end;

---获取快捷键数据
---@return table    GetKeyboardData()
function SL:GetKeyboardData() end;

---修改快捷键
---* id    功能名称
---* keycode    键
---@param id string
---@param keycode string
function SL:ChangeKeyboardSetting(id, keycode) end;

---保存快捷键设置
function SL:SaveUserKeyboardSetting() end;

---重置快捷键设置
function SL:ResetKeyboardSetting() end;

---键盘释放技能
---* key    键
---@param key string
function SL:ToLaunchSkillByKeyboard(key) end;

---加载音效资源
---* path    音效路径，加载后会一直占用内存
---@param path string
function SL:LoadAduioClipByFileAsync(path) end;

---请求好友列表
function SL:RequestFriendList() end;

---搜索好友
---* uid    玩家id
---@param uid string
function SL:RequestSearchFriend(uid) end;

---添加好友
---* uid    玩家id
---@param uid string
function SL:RequestAddFriend(uid) end;

---删除好友
---* uid    玩家id
---@param uid string
function SL:RequestDelFriend(uid) end;

---好友加到黑名单
---* uid    玩家id
---@param uid string
function SL:RequestAddBlacklist(uid) end;

---移出黑名单
---* uid    玩家id
---@param uid string
function SL:RequestOutBlacklist(uid) end;

---同意好友申请
---* uid    玩家id
---@param uid string
function SL:RequestAgreeFriendApply(uid) end;

---拒绝好友申请
---* uid    玩家id
---@param uid string
function SL:RequestRefuseFriendApply(uid) end;

---同意全部好友申请
function SL:RequestAgreeAllFriendApply() end;

---拒绝全部好友申请
function SL:RequestDisAgreeAllFriendApply() end;

---删除好友申请数据
---* uid    玩家id
---@param uid string
function SL:RequestDelFriendApplyData(uid) end;

---清空好友申请列表
function SL:RequestClearFriendApplyList() end;

---请求黑名单列表
function SL:RequestBlackList() end;

---请求随机玩家
function SL:RequestRandomFriend() end;

---请求申请列表
function SL:RequestFriendApplyList() end;

---请求申请列表
function SL:RequestEnemyList() end;

---请求最近私聊玩家列表
---* strUID    玩家id
---@param strUID string
function SL:RequestRecentList(strUID) end;

---请求关系列表
---* shipID    关系id
---@param shipID number
function SL:RequestRelationInfo(shipID) end;

---请求申请列表
---* shipID    关系id
---@param shipID number
function SL:RequestRelationApplyInfo(shipID) end;

---请求建立关系
---* targetID    目标id
---* shipID    关系id
---@param targetID number
---@param shipID number
function SL:RequestBuildRelation(targetID, shipID) end;

---请求解除关系
---* targetID    目标id
---* shipID    关系id
---@param targetID number
---@param shipID number
function SL:RequestDeleteRelation(targetID, shipID) end;

---请求同意申请
---* targetID    目标id
---* shipID    关系id
---@param targetID number
---@param shipID number
function SL:RequestAgreeRelation(targetID, shipID) end;

---请求拒绝申请
---* targetID    目标id
---* iType    关系id
---@param targetID number
---@param iType number
function SL:RequestDisagreeRelation(targetID, iType) end;

---创建角色
---* name    角色名
---* job    角色职业
---* sex    角色性别
---@param name string
---@param job number
---@param sex number
function SL:RequestCreateRole(name, job, sex) end;

---请求进入游戏
function SL:RequestEnterGame() end;

---请求随机名字
---* job    职业
---* sex    性别
---@param job number
---@param sex number
function SL:RequestRandomRoleName(job, sex) end;

---请求删除角色
---* uid    玩家id
---@param uid string
function SL:RequestDeleteRole(uid) end;

---请求恢复角色
---* role    角色信息 role.uid  role.uname
---@param role table
function SL:RequestRestoreRole(role) end;

---请求恢复角色列表
function SL:RequestRestoreRoleInfo() end;

---检测动作是否为移动
---* act    动作id
---@param act number
---@return boolean    是否是移动
function SL:CheckIsMoveAction(act) end;

---改变选择目标
function SL:ChangeSelectTarget() end;

---获取所有采集物
---@return table    所有采集物列表
function SL:GetAllCollectionListInView() end;

---获取距离内采集物
---* distance    距离
---@param distance number
---@return number    距离内采集物id
function SL:GetCollectionInDistance(distance) end;

---计算距离
---* sX    起始坐标x
---* sZ    起始坐标z
---* dX    终点坐标x
---* dZ    终点坐标z
---@param sX number
---@param sZ number
---@param dX number
---@param dZ number
---@return number    两点的距离
function SL:CalcDistance(sX, sZ, dX, dZ) end;

---角度转换（相对东）
---* dir    方向
---@param dir number
---@return number
function SL:ConvertToEastDir(dir) end;

---计算方向(北)
---* sX    起始坐标x
---* sZ    起始坐标z
---* dX    终点坐标x
---* dZ    终点坐标z
---@param sX number
---@param sZ number
---@param dX number
---@param dZ number
---@return number    方向
function SL:CalcNorthDirByPos(sX, sZ, dX, dZ) end;

---根据玩家id判断是否是主玩家
---* actorID    玩家id
---@param actorID number
---@return boolean    是否是主玩家
function SL:CheckIsMainPlayerByID(actorID) end;

---开始射线检测Actor
---@return boolean    是否检测到Actor
function SL:BeganRaycastActor() end;

---设置目标是否接受环境阴影
---* actorId    玩家id
---* enable    是否接受环境阴影
---@param actorId number
---@param enable boolean
function SL:EnableCharacterShadow(actorId, enable) end;

---清除创角场景模型
---* entity    模型实体对象
---@param entity table
function SL:ClearCreateSceneModel(entity) end;

---清理创角场景的角色技能特效
function SL:ClearCreateSceneModelEffect() end;

---创建创角场景模型
---* data    模型数据 data.sex 性别  data.job 职业
---* callback    加载完成回调
---@param data table
---@param callback function
---@return table    entity
function SL:CreateSceneModel(data, callback) end;

---创建玩家模型
---* parent    父节点
---* data    模型数据
---* callback    加载完成回调函数
---@param parent table
---@param data table
---@param callback function
---@return table    创建的模型实体对象
function SL:CreatePlayerModel(parent, data, callback) end;

---设置玩家模型
---* entity    玩家实体对象
---* data    模型配置数据
---* callback    回调
---@param entity table
---@param data table
---@param callback function
---@return object    entity
function SL:SetPlayerModel(entity, data, callback) end;

---设置通用模型
---* entity    目标实体
---* data    模型数据
---* callback    回调
---@param entity table
---@param data table
---@param callback function
---@return object    entity
function SL:SetCommonPlayerModel(entity, data, callback) end;

---获取创角场景模型的旋转角度
---* entity    模型实体对象
---@param entity table
---@return number    x,y,z
function SL:GetCreateSceneModelRotation(entity) end;

---设置创角场景模型的旋转方向
---* entity    模型实体对象
---* y    旋转角度y值
---@param entity table
---@param y number
function SL:SetCreateSceneModelRotation(entity, y) end;

---设置创角场景模型动画
---* entity    模型实例对象
---* animName    动画名
---* fadeLength    动画混合时间 默认0.15秒
---@param entity table
---@param animName string
---@param fadeLength number
---@return number    动画时间
function SL:CreateSceneModelDoAnim(entity, animName, fadeLength) end;

---播放角色的入场动画（选角界面）
---* entity    模型实例对象
---* index    动画序号
---* fadeLength    动画混合时间 默认0.15秒
---@param entity table
---@param index number
---@param fadeLength number
---@return number    动画时间
function SL:CreateSceneModePlayInAnim(entity, index, fadeLength) end;

---播放角色离场动画（选角界面）
---* entity    模型实例对象
---* index    动画序号
---* fadeLength    动画混合时间 默认0.15秒
---@param entity table
---@param index number
---@param fadeLength number
---@return number    动画时间
function SL:CreateSceneModePlayOutAnim(entity, index, fadeLength) end;

---播放角色离场待机动画（选角界面）
---* entity    模型实例对象
---* index    动画序号
---* fadeLength    动画混合时间 默认0.15秒
---@param entity table
---@param index number
---@param fadeLength number
---@return number    动画时间
function SL:CreateSceneModePlayOutIdleAnim(entity, index, fadeLength) end;

---播放角色入场待机动画（选角界面）
---* entity    模型实例对象
---* index    动画序号
---* fadeLength    动画混合时间 默认0.15秒
---@param entity table
---@param index number
---@param fadeLength number
---@return number    动画时间
function SL:CreateSceneModePlayInIdleAnim(entity, index, fadeLength) end;

---设置创角场景模型变换信息
---* entity    模型实例对象
---@param entity table
function SL:SetCreateSceneModelTransform(entity) end;

---创建拾取物特效
---@return object    特效对象
function SL:CreatePickItemFxUI() end;

---回收拾取物特效
---* fxObj    特效对象
---@param fxObj object
function SL:RecyclePickItemFxUI(fxObj) end;

---拾取特效数据
---@return number, number, number, bool    FxId, Duration, Height, IsUI
function SL:GetPickFxData() end;

---获取拾取物特效持续时间
---@return number    持续时间
function SL:GetPickItemFxDuration() end;

---找到距离内最近的传送点
---@return int, int    传送点编号, 传送时间
function SL:FindNearestLinkPoint() end;

---鼠标点击移动
function SL:CheckMouseMove() end;

---是否是空闲的动作
---* action    动作id
---@param action number
---@return boolean    是否是空闲的动作
function SL:ActionIsIdle(action) end;

---初始化微信小游戏的appid和secret
---* appId    mp后台获取
---* appSecret    mp后台获取
---@param appId string
---@param appSecret string
---@return any    无
function SL:WX_InitLogin(appId, appSecret) end;

---调用接口获取登录凭证（code）
---* successCallback    登录成功后的回调，无参
---* failCallback    登录失败后的回调，参数为string
---* completeCallback    无论成功失败都会返回，参数为string
---@param successCallback? function
---@param failCallback? function
---@param completeCallback? function
---@return any    无
function SL:WX_Login(successCallback, failCallback, completeCallback) end;

---检查登录态是否过期
---* successCallback    含义
---* failCallback    含义
---* completeCallback    含义
---@param successCallback? function
---@param failCallback? function
---@param completeCallback? function
---@return any    无
function SL:WX_CheckSession(successCallback, failCallback, completeCallback) end;

---模拟隐私接口调用，并触发隐私弹窗逻辑
---* successCallback    登录成功后的回调，无参
---* failCallback    登录失败后的回调，参数为string
---* completeCallback    无论成功失败都会返回，参数为string
---@param successCallback? function
---@param failCallback? function
---@param completeCallback? function
---@return any    无
function SL:WX_RequirePrivacyAuthorize(successCallback, failCallback, completeCallback) end;

---获取游戏圈数据
---* successCallback    登录成功后的回调，参数为解密后的当前玩家游戏圈数据，结构为json
---* failCallback    登录失败后的回调，参数为string
---* completeCallback    无论成功失败都会返回，参数为string
---* topicId    话题id
---@param successCallback function
---@param failCallback? function
---@param completeCallback? 类型
---@param topicId? string
---@return any    无
function SL:WX_GetGameClubData(successCallback, failCallback, completeCallback, topicId) end;

---解码游戏俱乐部数据
---* jsonObj    需要先通过SL:JsonDecode解析
---* typeId    话题id
---@param jsonObj json
---@param typeId string
---@return int    value
function SL:WX_DecodeGameClubData(jsonObj, typeId) end;

---创建广告组件
---* adUnitId    广告唯一id 从后台获取，需开通流量主功能
---* top    组件左上角纵坐标，不填则默认为0
---* width    组件宽度，不填则默认为屏幕宽度
---* left    组件左上角横坐标，不填则默认为0
---* height    组件高度，不填则高度为100
---* adIntervals    广告刷新间隔，单位为秒，必须大于等于30，不填则不会自动刷新
---@param adUnitId int
---@param top? int
---@param width? int
---@param left? int
---@param height? int
---@param adIntervals? int
---@return any    无
function SL:WX_CreateBannerAd(adUnitId, top, width, left, height, adIntervals) end;

---创建固定下方居中广告
---* adUnitId    广告唯一id 从后台获取，需开通流量主功能
---* height    组件高度，不填则高度为100
---* adIntervals    广告刷新间隔，单位为秒，必须大于等于30，不填则不会自动刷新
---@param adUnitId int
---@param height? int
---@param adIntervals? int
function SL:WX_CreateFixedBottomMiddleBannerAd(adUnitId, height, adIntervals) end;

---创建激励视频广告
---* adUnitId    广告唯一id 从后台获取，需开通流量主功能
---* succeedCB    看完广告后的情况下关闭广告的回调
---* closeCB    未看完广告的情况下关闭广告的回调
---* bShowAD    是否直接播放广告
---@param adUnitId int
---@param succeedCB? function
---@param closeCB? function
---@param bShowAD? 类型
---@return table
function SL:WX_CreateRewardedVideoAd(adUnitId, succeedCB, closeCB, bShowAD) end;

---显示激励视频广告
---* ad    广告对象
---@param ad object
function SL:WX_ShowRewardedVideoAd(ad) end;

---创建插排广告组件
---* adUnitId    广告唯一id 从后台获取，需开通流量主功能
---@param adUnitId int
---@return any    无
function SL:WX_CreateInterstitialAd(adUnitId) end;

---创建原生模板广告组件
---* adUnitId    广告唯一id 从后台获取，需开通流量主功能
---* top    组件左上角纵坐标，不填则默认为0
---* width    组件宽度，不填则默认为屏幕宽度
---* left    组件左上角横坐标，不填则默认为0
---* adIntervals    广告刷新间隔，单位为秒，必须大于等于30，不填则不会自动刷新
---@param adUnitId int
---@param top int
---@param width int
---@param left int
---@param adIntervals? 类型
---@return any    无
function SL:WX_CreateCustomAd(adUnitId, top, width, left, adIntervals) end;

---打开客服
---* url    客服链接，后台获取
---* corpId    企业ID，后台获取
---* succeedCallback    成功后的回调，无参
---* failCallback    失败后的回调，参数为string
---* completeCallback    无论成功失败都会返回，参数为string
---* bShowMessageCard    是否发送小程序气泡消息，如不填或者false，以下参数无效
---* sendMessageTitle    气泡消息标题
---* sendMessagePath    气泡消息小程序路径
---* sendMessageImg    气泡消息图片
---@param url string
---@param corpId string
---@param succeedCallback? function
---@param failCallback? function
---@param completeCallback? function
---@param bShowMessageCard? bool
---@param sendMessageTitle? string
---@param sendMessagePath? string
---@param sendMessageImg? string
---@return any    无
function SL:WX_OpenCustomerServiceChat(url, corpId, succeedCallback, failCallback, completeCallback, bShowMessageCard, sendMessageTitle, sendMessagePath, sendMessageImg) end;

---显示分享菜单
---* succeedCallback    成功后的回调，无参
---* failCallback    失败后的回调，参数为string
---* completeCallback    无论成功失败都会返回，参数为string
---@param succeedCallback? function
---@param failCallback? function
---@param completeCallback? function
---@return any    无
function SL:WX_ShowShareMenu(succeedCallback, failCallback, completeCallback) end;

---主动拉起转发，进入选择通讯录界面
---* shareSucceedCB    分享成功回调
---* title    标题
---@param shareSucceedCB? function
---@param title? string
---@return any    无
function SL:WX_InviteNewFriend(shareSucceedCB, title) end;

---调起客户端小游戏订阅消息界面
---* succeedCB    成功回调
---* failCB    失败回调
---@param succeedCB? function
---@param failCB? function
---@return any    无
function SL:WX_RequestSubscribeMessage(succeedCB, failCB) end;

---聚合分享
---* path    分享参数，可记录分享者信息；用户通过分享进入游戏会原样携带这些参数 其中state,material_id,zyou_inviter为内置参数，避免使用！
---* type    是否主动拉起分享；默认拉起，false为不拉起
---@param path? string
---@param type? bool
---@return any    无
function SL:JuHeWXShare(path, type) end;

---微信分享
---* title    转发标题，不传则默认使用当前小游戏的昵称
---* imageUrl    转发显示图片的链接，可以是网络图片路径或本地图片路径或相对代码包根目录的图片文件路径。显示图片长宽比是5：4
---* imageUrlId    审核通过的图片编号
---* path    独立分包路径
---* query    查询字符串，从这条转发消息进入后，可通过wx.getLaunchOptionsSync() 或 wx.onShow() 获取启动参数中的query。必须是key1=val1&key2=val2的格式。
---* toCurrentGroup    默认值true 是否转发到当前群。该参数只对从群工具栏打开的场景下生效，默认转发到当前群，填入false时可转发到其他会话。
---@param title? string
---@param imageUrl? string
---@param imageUrlId? string
---@param path? string
---@param query? string
---@param toCurrentGroup? bool
---@return any    无
function SL:WXShare(title, imageUrl, imageUrlId, path, query, toCurrentGroup) end;

---请求创建队伍
---* pickType    掉落分配方式（0 自由分配道具（谁捡算谁的），1 随机分配道具，2 顺序分配道具（按成员数量逐一获得），3队长分配道具（仅队长获取））
---* isAutoJoin    0=需要审批  1=自动加入  2=不允许加入
---* teamName    队伍名称
---@param pickType number
---@param isAutoJoin number
---@param teamName string
function SL:RequestCreateTeam(pickType, isAutoJoin, teamName) end;

---邀请玩家入队
---* uid    玩家id
---@param uid string
function SL:RequestInviteJoinTeam(uid) end;

---拒绝组队邀请
---* uid    玩家id
---@param uid string
function SL:RequestRefuseTeamInvite(uid) end;

---同意组队邀请
---* uid    玩家id
---@param uid string
function SL:RequestAgreeTeamInvite(uid) end;

---同意申请入队
---* memberUID    玩家id
---@param memberUID string
function SL:RequestApplyAgree(memberUID) end;

---同意全部申请入队
function SL:RequestTeamAllApplyAgree() end;

---拒绝申请入队
---* memberUID    玩家id
---@param memberUID string
function SL:RequestApplyRefuse(memberUID) end;

---拒绝全部申请入队
function SL:RequestTeamAllApplyRefuse() end;

---请求入队申请列表
function SL:RequestApplyData() end;

---请求附近队伍
function SL:RequestNearTeam() end;

---请求随机队伍
function SL:RequestRandomTeam() end;

---请求加入队伍
---* uid    队长userId
---@param uid string
function SL:RequestApplyJoinTeam(uid) end;

---召集队友
function SL:RequestCallTeamMember() end;

---离开队伍
function SL:RequestLeaveTeam() end;

---踢出队伍
---* uid    玩家id
---@param uid string
function SL:RequestSubTeamMember(uid) end;

---移交队长
---* uid    玩家id
---@param uid string
function SL:RequestTransferTeamLeader(uid) end;

---请求成员详细数据
function SL:RequestTeamMemberData() end;

---请求保存队伍设置
---* data    队伍设置数据
---* saveCB    保存回调
---@param data table
---@param saveCB function
function SL:RequestSaveTeamSetting(data, saveCB) end;

---请求世界行会信息
function SL:RequestGuildInfo() end;

---请求行会成员列表
function SL:RequestGuildMemberList() end;

---请求世界行会列表
---* type    0:所有行会列表 1:会长在线行会列表
---* isAll    isAll = true 不区分阵营拉取所有列表
---@param type number
---@param isAll boolean
function SL:RequestGuildList(type, isAll) end;

---请求世界行会的公告
---* guildID    行会id
---@param guildID number
function SL:RequestGuildNotice(guildID) end;

---邀请玩家入会
---* uid    玩家id
---@param uid string
function SL:RequestGuildInviteMember(uid) end;

---踢出行会
---* uid    玩家id
---@param uid string
function SL:RequestGuildRemoveMember(uid) end;

---同意申请入会
---* uid    玩家id
---@param uid string
function SL:RequestGuildApproveUserApply(uid) end;

---批量同意申请
---* uidArray    玩家id表
---@param uidArray table
function SL:RequestGuildApproveUserApplys(uidArray) end;

---拒绝申请入会
---* uid    玩家id
---@param uid string
function SL:RequestGuildRejectUserApply(uid) end;

---批量拒绝申请
---* uidArray    玩家id表
---@param uidArray table
function SL:RequestGuildRejectUserApplys(uidArray) end;

---勾选自动审批
---* level    自动同意等级（最好一起带上等级）
---@param level number
function SL:RequestGuildApproveAutoApply(level) end;

---取消勾选自动审批
---* level    自动同意等级（最好一起带上等级）
---@param level number
function SL:RequestGuildRejectAutoApply(level) end;

---同意邀请
---* uid    玩家id
---@param uid string
function SL:RequestGuildApproveUserInvite(uid) end;

---拒绝邀请
---* uid    玩家id
---@param uid string
function SL:RequestGuildRejectUserInvite(uid) end;

---设置行会职位
---* uid    玩家id
---* rank    职位的id
---@param uid string
---@param rank number
function SL:RequestGuildAppointRank(uid, rank) end;

---获取职位权限信息
function SL:RequestPermissionInfo() end;

---请求改变职位权限
---* rankId    职位id
---* permission    权限值（二进制累加） 0无权限 1同意申请 2踢人 4任命 8邀请 16修改门派名称 32修改门派公告 64入会申请设置
---@param rankId number
---@param permission number
function SL:RequestGuildSetPermissionByID(rankId, permission) end;

---重置某个职位的职位权限(恢复为配表默认值)
---* rankId    职位id
---@param rankId number
function SL:RequestGuildRankPermission(rankId) end;

---设置职位名称
---* rankId    职位id
---* title    职位名称
---@param rankId number
---@param title string
function SL:RequestSetGuildTitle(rankId, title) end;

---请求自动加入行会
function SL:RequestGuildAutoJoin() end;

---请求加入行会
---* guildID    行会id
---* conditionID    条件id
---@param guildID number
---@param conditionID number
function SL:RequestGuildApply(guildID, conditionID) end;

---请求申请列表
function SL:RequestGuildApplydList() end;

---请求创建行会
---* guildName    行会名
---@param guildName string
function SL:RequestGuildCreate(guildName) end;

---请求退出行会
function SL:RequestGuildLeave() end;

---请求解散行会
function SL:RequestGuildDissolve() end;

---请求修改公告
---* notice    公告内容
---@param notice string
function SL:RequestGuildEditNotice(notice) end;

---设置申请等级限制
---* level    申请需要达到的等级
---@param level number
function SL:RequestSetGuildLevelLimit(level) end;

---请求随机行会名
---* requestCB    成功后回调
---@param requestCB function
function SL:RequestRandGuildName(requestCB) end;

---行会捐赠
---* type    捐赠类型
---@param type number
function SL:RequestDonation(type) end;

---查询行会事件列表
function SL:RequestQueryGuildEventList() end;

---创建场景3D特效
---* actorID    玩家id
---* fxID    特效id
---* speed    特效播放速度
---* loadCB    创建后回调
---@param actorID number
---@param fxID number
---@param speed number
---@param loadCB function
---@return number    特效引用id
function SL:Fx3D_Create(actorID, fxID, speed, loadCB) end;

---回收场景3D特效
---* refID    特效引用id(创建的时候返回特效引用id)
---@param refID number
function SL:Fx3D_Recycle(refID) end;

---设置3D特效父物体
---* refID    特效引用id
---* actorID    玩家id
---@param refID number
---@param actorID number
function SL:Fx3D_SetParent(refID, actorID) end;

---设置3D特效位置
---* refID    特效引用id
---* x    坐标x
---* y    坐标y
---* z    坐标z
---@param refID number
---@param x number
---@param y number
---@param z number
function SL:Fx3D_SetPosition(refID, x, y, z) end;

---设置3D特效大小
---* refID    特效引用id
---* x    x方向缩放大小
---* y    y方向缩放大小
---* z    z方向缩放大小
---@param refID number
---@param x number
---@param y number
---@param z number
function SL:Fx3D_SetScale(refID, x, y, z) end;

---设置3D特效欧拉角
---* refID    特效引用id
---* x    欧拉角x
---* y    欧拉角y
---* z    欧拉角z
---@param refID number
---@param x number
---@param y number
---@param z number
function SL:Fx3D_SetEulerAngles(refID, x, y, z) end;

---播放3D特效
---* refID    特效引用id
---@param refID number
function SL:Fx3D_Play(refID) end;

---停止播放3D特效
---* refID    特效引用id
---@param refID number
function SL:Fx3D_Stop(refID) end;

---设置是否启用拖尾
---* refID    特效引用id
---* v    true:启动拖尾 false:关闭拖尾
---@param refID number
---@param v boolean
function SL:Fx3D_SetEmittingTrail(refID, v) end;

---设置3D特效循环次数
---* refID    特效引用id
---* loop    循环次数 填-1为无限循环
---@param refID number
---@param loop number
function SL:Fx3D_SetLoopCount(refID, loop) end;

---设置3D特效播放完成回调（每次循环播放完毕都会触发）
---* refID    特效引用id
---* event    播放完成回调
---@param refID number
---@param event function
function SL:Fx3D_AddOnComplete(refID, event) end;

---设置3D特效播放完成回调（有循环次数，所有循环播放完毕触发）
---* refID    特效引用id
---* event    播放完成回调
---@param refID number
---@param event function
function SL:Fx3D_AddOnPlayOver(refID, event) end;

---请求改变PK模式
---* pkmode    PK模式
---@param pkmode number
function SL:RequestChangePKMode(pkmode) end;

---通知服务端隐藏主界面聊天框
---* state    状态
---@param state boolean
function SL:NoticeChatVisible(state) end;

---请求上马
function SL:RequestMountHorse() end;

---请求下马
function SL:RequestDismountHorse() end;

---请求重连
function SL:RequestGameReconnect() end;

---游戏内重登录
function SL:RequestGameReLogin() end;

---丢弃物品
---* itemData    物品数据
---* dropNum    丢弃数量
---@param itemData table
---@param dropNum number
function SL:RequestDropItem(itemData, dropNum) end;

---请求仓库数据
function SL:RequestStorageData() end;

---请求从仓库取出道具
---* data    道具数据
---* posData    位置信息 posData:{from,to} from{ITEMFROMUI_ENUM,index} 请求取出界面和位置索引，to{ITEMFROMUI_ENUM,index} 存放界面和位置索引
---@param data table
---@param posData table
function SL:RequestPutOutStorageData(data, posData) end;

---请求仓库存储
---* data    道具数据
---* posData    位置信息 posData:{from,to} from{ITEMFROMUI_ENUM,index} 请求取出界面和位置索引，to{ITEMFROMUI_ENUM,index} 存放界面和位置索引
---@param data table
---@param posData table
function SL:RequestSaveItemToNpcStorage(data, posData) end;

---请求整理仓库
---* page    第几页
---@param page number
function SL:RequestRefreshStoragePos(page) end;

---请求解锁仓库格子
function SL:RequestUnlockStorage() end;

---查询附加仓库物品信息
function SL:RequestQueryStorageExItems() end;

---放入物品到附加仓库
---* makeindex    道具唯一id
---* count    数量
---@param makeindex string
---@param count number
function SL:RequestAddItemToStorageEx(makeindex, count) end;

---从附加仓库取出物品
---* itemId    道具配表Id
---* count    数量
---* bind    绑定规则
---* layer    层数
---@param itemId number
---@param count number
---@param bind number
---@param layer number
function SL:RequestRemoveItemFromStorageEx(itemId, count, bind, layer) end;

---请求回收
---* data    需回收物品table
---@param data table
function SL:RequestRecycleItems(data) end;

---请求丢弃道具 直接请求服务
---* itemData    物品数据
---* num    数量
---@param itemData table
---@param num number
function SL:RequestSendDropBagItem(itemData, num) end;

---请求使用道具
---* itemData    道具数据
---* autoUse    是否自动使用 这里是false 就不执行下面的 useNum 无效
---* choosePos    装备位置（用于穿戴装备）
---* itemUseNum    不传值默认出弹窗（自己传数量）, 传了就按照给的数量使用物品，内有做合法性校验，如果给的数量小于拥有就不执行use
---@param itemData table
---@param autoUse boolean
---@param choosePos number
---@param itemUseNum number
function SL:RequestUseItem(itemData, autoUse, choosePos, itemUseNum) end;

---请求使用道具 直接请求服务
---* itemData    道具数据
---* num    数量
---@param itemData table
---@param num number
function SL:RequestSendUseItem(itemData, num) end;

---请求拆分道具
---* data    道具数据
---* num    数量
---@param data table
---@param num number
function SL:RequestSplitItem(data, num) end;

---请求解锁背包格子
function SL:RequestUnlockBag() end;

---背包刷新
function SL:RequestRefreshBagPos() end;

---使用背包物品
---* index    道具Index
---* autoUse    是否自动使用,默认false
---* count    数量，不填写，如果自动使用则使用全部，不自动使用则弹出批量使用界面
---@param index number
---@param autoUse boolean
---@param count number
---@return boolean
function SL:RequestUseItemByIndex(index, autoUse, count) end;

---人物装备穿戴
---* itemData    道具数据
---* pos    装备位置
---@param itemData table
---@param pos number
function SL:TakeOnPlayerEquip(itemData, pos) end;

---人物装备脱下
---* itemData    道具数据
---@param itemData table
function SL:TakeOffPlayerEquip(itemData) end;

---提交任务
---* missionID    任务id
---@param missionID number
function SL:RequestSubmitMission(missionID) end;

---检测道具使用需要的条件
---* itemData    道具数据
---@param itemData table
---@return bool,string    canUse, conditionStr
function SL:CheckItemUseNeed(itemData) end;

---与NPC对话
---* npcID    Npc唯一标识
---@param npcID number
function SL:RequestTalkToNPC(npcID) end;

---播放背景音
---* id    音乐id
---@param id number
function SL:PlayBGM(id) end;

---关闭背景音乐
function SL:StopBGM() end;

---播放音效
---* id    对应音效id
---* target    附加到的游戏对象，nil则为2d音效，不为nil则为3d音效，从target发出
---* volume    音量
---* audioBase    填默认为0 -- -1：直接播放，只受限于同时存在30个音效的上限 0：在-1的前提下，同一路径下100ms之内只会播一次 1：自己的音效 2：怪物的音效 3：别人的音效  屏蔽优先级1>2>3，脚步声只播放自己的，3音效声音70%
---@param id number
---@param target object
---@param volume number
---@param audioBase number
function SL:PlaySound(id, target, volume, audioBase) end;

---获取音频唯一ID
---* id    对应音效id
---* target    附加到的游戏对象，nil则为2d音效，不为nil则为3d音效，从target发出
---* volume    音量
---* audioBase    不填默认为0 -1：直接播放，只受限于同时存在30个音效的上限 0：在-1的前提下，同一路径下100ms之内只会播一次 1：自己的音效 2：怪物的音效 3：别人的音效
---@param id number
---@param target object
---@param volume number
---@param audioBase number
---@return number    音频唯一id
function SL:PlaySoundGetRefID(id, target, volume, audioBase) end;

---通过唯一ID关闭音频
---* refID    音频唯一id
---@param refID number
function SL:StopSoundByRefID(refID) end;

---通过唯一ID暂停音频
---* refID    音频唯一id
---@param refID number
function SL:PauseSoundByRefID(refID) end;

---通过唯一ID还原音频
---* refID    音频唯一id
---@param refID number
function SL:ResumeSoundByRefID(refID) end;

---停止所有音效
function SL:StopAllSound() end;

---播放对话
---* id    音频唯一id
---* sex    性别 0男1女，默认男
---* target    附加到的游戏对象，nil则为2d音效，不为nil则为3d音效，从target发出
---@param id number
---@param sex number
---@param target 类型
function SL:PlaySoundDialog(id, sex, target) end;

---请求组队成员数据
function SL:RequestMiniMapTeam() end;

---请求地图怪物数据
---* mapID    mapId
---@param mapID string
function SL:RequestMiniMapMonsters(mapID) end;

---请求地图传送
---* protalId    含义
---@param protalId 类型
function SL:RequestTransferMap(protalId) end;

---脱离卡死开始
function SL:RequestOutBlockStart() end;

---中断脱离卡死
function SL:RequestOutBlockBreak() end;

---请求切换地图线路
---* idx    分线id
---@param idx number
function SL:RequestMapRouteSwitch(idx) end;

---请求使用传送符
---* mapID    地图id
---* x    坐标x
---* z    坐标y
---@param mapID string
---@param x number
---@param z number
function SL:RequestUseTransfer(mapID, x, z) end;

---将传入的loader设置为主相机当前帧
---* loader    装载器
---@param loader object
---@return Texture    rt
function SL:SetECOTexture(loader) end;

---释放RT
---* rt    需释放的RT
---@param rt Texture
function SL:ReleaseRT(rt) end;

---退出省电模式
function SL:QuitECOMode() end;

---进入省电模式
function SL:SetECOMode() end;

---降低质量
function SL:ReduceQuality() end;

---恢复质量
function SL:RestoreQuality() end;

---获取场景中指定坐标点的高度
---* x    x坐标
---* y    y坐标
---* z    z坐标
---@param x number
---@param y number
---@param z number
---@return number    高度
function SL:GetScenePointHeight(x, y, z) end;

---释放技能
---* skillID    技能id
---* launchDir    方向（0~360）
---* launchPos    目标位置
---@param skillID number
---@param launchDir number
---@param launchPos table
function SL:RequestLaunchSkill(skillID, launchDir, launchPos) end;

---保存技能位置
function SL:RequestSaveSkillKeys() end;

---武功学习
---* skillID    技能id
---@param skillID number
function SL:RequestWuGongLevelUp(skillID) end;

---气功升级
---* skillID    技能id
---@param skillID number
function SL:RequestQiGongLevelUp(skillID) end;

---气功重置
---* skillID    技能id
---@param skillID number
function SL:RequestQiGongReset(skillID) end;

---气功自定义
---* p0    参数
---* p1    参数
---* p2    参数
---* p3    参数
---* jsonStr    参数
---@param p0 any
---@param p1 any
---@param p2 any
---@param p3 any
---@param jsonStr any
function SL:RequestQiGongCustom(p0, p1, p2, p3, jsonStr) end;

---请求转职
function SL:RequestTransfer() end;

---设置技能快捷键
---* skillId    技能id
---* key    键位
---@param skillId number
---@param key number
function SL:SetSkillKeyToLocal(skillId, key) end;

---删除技能快捷键
---* skillId    技能id
---@param skillId number
function SL:DeleteSkillKeyToLocal(skillId) end;

---客户端技能进入cd
---* skillID    技能id
---@param skillID number
function SL:SkillEnterCD(skillID) end;

---客户端技能退出cd
---* skillID    技能id
---@param skillID number
function SL:SkillExitCD(skillID) end;

---请求采集
---* targetID    采集目标id
---@param targetID number
function SL:RequestCollect(targetID) end;

MONSTER_BOSS_LEVEL = '配置表中怪物等级'
MONSTER_BOSS_NAME = 'BOSS名称'
MONSTER_BOSS_SIGN = 'BOSS标记'
MONSTER_CONFIG = '怪物配置'
MONSTER_ICON = '怪物头像路径'
MONSTER_IS_HIDE_HUB = '是否隐藏怪物HUD'
MONSTER_IS_HIDE_POINT = '是否隐藏怪物小地图标点'
MONSTER_LEVEL = '怪物等级'
MON_GEN_INFO = '生成怪物表内数据'
MON_GEN_INFO_TYPE = '怪物展示信息的类型'
MON_GEN_LIST = '怪物列表数据'
NPC_IS_HIDE_POINT = '是否隐藏小地图NPC标点'
NPC_IS_MATCH_CONDITION = '是否满足NPC显示条件'
NPC_LIST = 'NPC列表数据'
NPC_NAME_COLOR_ID = 'NPC名称颜色ID'
BLACK_INFO_BY_UID = 'UID获取黑名单玩家信息'
FRIEND_ALLOW_APPLY = '是否允许好友申请'
FRIEND_APPLYLIST = '好友申请列表'
FRIEND_BLACKLIST = '黑名单'
FRIEND_ENEMYLIST = '宿敌列表'
FRIEND_INFO_BY_NAME = 'NAME获取好友信息'
FRIEND_INFO_BY_UID = 'UID获取好友信息'
FRIEND_LIST = '好友列表'
FRIEND_RANDOM_LIST = '好友列表'
FRIEND_RECENT_LIST = '最近私聊列表'
SOCIAL_IS_BLACKLIST = '是黑名单'
SOCIAL_IS_FRIEND = '是否我的好友'
TEAM_APPLY_LIST = '入队申请列表'
TEAM_BEINVITED_LIST = '队伍被邀请列表'
TEAM_COUNT = '队伍人数'
TEAM_DESC = '队伍描述'
TEAM_ID = '队伍ID'
TEAM_IS_LEADER = '是否是队长'
TEAM_IS_MEMBER = '是否是队伍成员'
TEAM_JOIN_LEVEL = '申请入队等级限制'
TEAM_MASTER_ID = '队长UID'
TEAM_MAX_COUNT = '队伍最大人数'
TEAM_MEMBER_LIST = '队伍成员列表'
TEAM_NEAR_LIST = '附近队伍列表'
TEAM_RANDOM_LIST = '随机队伍列表'
TEAM_SETTING_DATA = '队伍配置'
NOT_WIFI_AUTOPLAY_VOICE_THIS_LOGIN = '语音无wifi自动播放_本次登录不在提醒'
SETTING_AUTOPLAY_ALL_SERVER = '自动播放语音_全服'
SETTING_AUTOPLAY_GUILD = '自动播放语音_行会'
SETTING_AUTOPLAY_NEAR = '自动播放语音_附近'
SETTING_AUTOPLAY_SERVER = '自动播放语音_区服'
SETTING_AUTOPLAY_SHOUT = '自动播放语音_喊话'
SETTING_AUTOPLAY_TEAM = '自动播放语音_队伍'
SETTING_AUTOPLAY_WORLD = '自动播放语音_世界'
SETTING_AUTO_ECO = '省电模式'
SETTING_BASE_EN = '基础控制'
SETTING_CAMERA_LOCK = '镜头锁定'
SETTING_ENEMY_COMPANIONS_EN = '屏蔽敌方宝宝'
SETTING_ENEMY_EN = '敌方控制'
SETTING_ENEMY_FIX_EN = '屏蔽敌方特效'
SETTING_ENEMY_NAME_EN = '屏蔽敌方名字'
SETTING_ENEMY_SKILL_EN = '屏蔽敌方技能'
SETTING_ENEMY_TITLE_EN = '屏蔽敌方称号'
SETTING_FRAME_RATE = '帧率设置'
SETTING_FRIEND_APPLY = '好友申请'
SETTING_FRND_CHARACTER_EN = '屏蔽友方人物'
SETTING_FRND_COMPANIONS_EN = '屏蔽友方宝宝'
SETTING_FRND_EN = '友方控制'
SETTING_FRND_FIX_EN = '屏蔽友方特效'
SETTING_FRND_NAME_EN = '屏蔽友方名字'
SETTING_FRND_SKILL_EN = '屏蔽友方技能'
SETTING_FRND_TITLE_EN = '屏蔽友方称号'
SETTING_GET_IS_SHOW_FASHION = '是否显示时装'
SETTING_GLOBAL_AUTO_PICKUP_EN = '自动拾取总开关'
SETTING_HEALTH_BAR_EN = '屏蔽血条'
SETTING_HIGH_FRAME_RATE = '高帧率'
SETTING_LOW_HP_WARNING_EN = '残血提醒'
SETTING_MONSTER_EN = '屏蔽怪物'
SETTING_MONSTER_MODEL_VISIBLE = '设置怪物模型显示'
SETTING_MONSTER_NAME_EN = '怪物名显示'
SETTING_MUTE_BGM = 'BGM静音状态'
SETTING_MUTE_DIALOG = '对话静音状态'
SETTING_MUTE_GLOBAL = '全局静音状态'
SETTING_MUTE_SCENE_EFFECT = '场景音效静音状态'
SETTING_MUTE_SOUND = '音效静音状态'
SETTING_NOT_WIFI_AUTOPLAY_VOICE = '语音无wifi自动播放'
SETTING_OTHER_PLAYER_MODEL_VISIBLE = '设置其他玩家模型显示'
SETTING_PET_VISIBLE = '设置召唤物显示(自己的除外)'
SETTING_PIPELINE_ANITI = '抗锯齿设置'
SETTING_PLAYER_TITLE_VISIBLE = '设置称号显示'
SETTING_PLAY_VOICE_SAVE_FILE = '播放语音是否保存文件'
SETTING_PROPERTY_TIPS_EN = '属性飘字开关'
SETTING_QUALITY = '游戏画质'
SETTING_SCENE_RENDER_SCALE = '场景质量'
SETTING_SCREEN_SHAKE_EN = '屏蔽震屏'
SETTING_SELF_COMPANIONS_EN = '屏蔽自身宝宝'
SETTING_SELF_EN = '自身控制'
SETTING_SELF_FIX_EN = '屏蔽自身特效'
SETTING_SELF_NAME_EN = '屏蔽自身名字'
SETTING_SELF_SKILL_EN = '屏蔽自身技能'
SETTING_SELF_TITLE_EN = '屏蔽自身称号'
SETTING_SHADOW = '阴影设置'
SETTING_SHIELD_ALL_CHANNEL = '屏蔽所有频道'
SETTING_SHIELD_CHANNEL = '屏蔽频道消息'
SETTING_SHIELD_PRIVATE = '屏蔽私聊'
SETTING_SHIELD_STRANG = '屏蔽陌生用户信息'
SETTING_SHOW_DROPITEM = '是否显示指定ID规则掉落物'
SETTING_STALLS_EN = '屏蔽摊位'
SETTING_STOP_FOOTPRINTFX_ON_IDLE = '待机时足迹拖尾'
SETTING_VALUE = '设置的数据'
SETTING_VISIBAL_MAX_FIX = '最多显示特效数量'
SETTING_VISIBLE_MAX_MODEL = '最多显示模型数量'
SETTING_VOLUME_BGM = 'BGM音量'
SETTING_VOLUME_DIALOG = '对话音量'
SETTING_VOLUME_GLOBAL = '全局音量'
SETTING_VOLUME_SCENE_EFFECT = '场景音效音量'
SETTING_VOLUME_SOUND = '音效音量'
SETTING_VSYNC_ENABLE = '垂直同步'
WIN_DEVICE_SIZE = '修改屏幕分辨率(PC)'
STORAGE_DATA = '仓库所有物品'
STORAGE_DATA_BY_MAKEINDEX = 'MakeIndex获取仓库数据'
STORAGE_EX_CURRENT_STORAGE_ID = '设置当前打开的附加仓库ID'
STORAGE_FAST_SAVE = '仓库快速存取'
STORAGE_IS_FULL = '是否仓库已满'
STORAGE_MAX_SIZE = '仓库最大格子数'
STORAGE_NPC_INDEX = '仓库NPC标识'
STORAGE_OPEN_SIZE = '仓库可用格子数'
STORAGE_POS_MARK_BY_MAKEINDEX = 'MakeIndex获取仓库物品数据'
STORAGE_SAVE_POS_MARK = '仓库保存标记表'
STORAGE_SELECT_PAGE = '仓库当前选择页'
STORAGE_SORT_POS_DATA_DIC = '仓库标记表索引仓库所有物品'
STORAGE_UPDATE_ITEM_POS_MARK = '仓库更新标记表'
TRADE_IS_TRADING = '是否处于交易状态'
TRADE_MY_STATUS = '自身交易状态'
TRADE_SELF_ITEMS = '自身交易栏物品信息'
TRADE_SELF_MONEY = '自身交易栏货币数量'
TRADE_TARGET_INFO = '交易对象信息'
TRADE_TARGET_ITEMS = '对方交易栏物品信息'
TRADE_TARGET_MONEY = '对方交易栏货币数量'
TRADE_TARGET_STATUS = '交易对象的交易状态'
LINK_IS_HIDE_POINT = '是否隐藏小地图传送标点'
LINK_POINTS_MAPFROM = '传送来源获取传送阵列表数据'
LINK_POINTS_MAPTO = '传送目标获取地图上的传送阵列表数据'
LINK_POINT_VISIBLE = '场景传送门显示设置'
LINK_POINT_VISIBLE_RESET_ALL = '场景传送门显示全部重置'
MAP_ALL_INFO_CONFIG = '所有地图配置信息'
MAP_AUTO_MOVE_FIND_PORTALS = '自动寻路获取路径传送点'
MAP_CURRENT_LIGHT = '当前地图光照'
MAP_CURRENT_MOVE_TYPE = '当前移动类型'
MAP_CURRENT_PATH_INDEX = '获取当前路径坐标顺序ID'
MAP_FORBID_LEVEL_AND_JOB = '禁止显示等级和职业'
MAP_FORBID_LOOK = '是否禁止查看'
MAP_FORBID_SAY = '是否禁止说话'
MAP_HEIGHT = '地图纵向格子数'
MAP_ID = '当前地图ID'
MAP_INFO_CAMERAPARAM = '地图配置信息镜头参数'
MAP_INFO_CONFIG = '地图配置信息'
MAP_INFO_ROUTES = '地图分线数量'
MAP_IS_BLOCK = 'MAP_IS_BLOCK'
MAP_IS_IN_SAFE_AREA = '是否在安全区'
MAP_IS_LOADED = '是否地图加载完成'
MAP_LAST_ID = '上一地图ID'
MAP_NAME = '地图名称'
MAP_PATH_POINTS = '地图计算路径坐标'
MAP_PATH_SIZE = '路径途经点数量'
MAP_PLAYER_POS = '人物坐标'
MAP_RES_ID = '地图资源ID'
MAP_ROUTE_IDX = '地图线路ID'
MAP_SHOW_HPPER = '血量显示百分比'
MAP_WIDTH = '地图横向格子数'
MAP_Y = '地图某点高度'
MINIMAP_ABLE = '小地图是否可用'
MINIMAP_CAMERA_SIZE = '小地图相机取景值'
MINIMAP_FILE = '小地图文件路径'
MINIMAP_MONSTER_DATA_FOR_ID = '地图获取怪物'
MINIMAP_OFFSET = '小地图偏移'
ACTOR_ALL_BUFF_DATA = '单位BUFF数据(包括隐藏BUFF)'
ACTOR_BUFF_DATA = '单位BUFF数据(不包括无IconBUFF)'
ACTOR_BUFF_DATA_BY_ID = '获取对应buff数据'
ACTOR_HAS_ONE_BUFF = '是否目标拥有某BUFF'
ACTOR_HAS_ONE_BUFF_BY_TYPE = '是否目标拥有某类型BUFF'
BUFF_CHECK_FORBID_SKILL = '是否禁止使用技能'
BUFF_CONFIG = 'BUFF的配置数据'
BUFF_CONFIG_BY_ID = 'BUFF的配置数据'
BUFF_ICON_PATH_BY_ID = 'ID获取BUFF的Icon路径'
AFK_TARGET_DEATH = '是否挂机目标死亡'
AUTO_FIGHT_ATK_RANGE_CONFIG = '挂机返回配置'
AUTO_FIGHT_ORIGIN_POSITION = '设置挂机原点位置'
AUTO_INPUT_LAUNCH = '自动系统发起施法'
AUTO_INPUT_MOVE = '自动系统发起移动'
AUTO_MOVE_FROM_TYPE = '自动寻路来源类型'
AUTO_TARGET_INDEX = '自动对象的类型'
AUTO_TARGET_TYPE = '自动对象的类型'
BATTLE_AFK_BEGIN = '开始自动挂机'
BATTLE_AFK_END = '结束自动挂机'
BATTLE_AUTO_MOVE_BEGIN = '开始自动寻路'
BATTLE_AUTO_MOVE_END = '结束自动寻路'
BATTLE_IS_AFK = '是否自动挂机中'
BATTLE_IS_AUTO_LOCK_STATE = '是否自动捡物'
BATTLE_IS_AUTO_MOVE = '是否自动寻路中'
BATTLE_IS_AUTO_PICK = '是否自动捡物'
BATTLE_IS_AUTO_SEARCH_STATE = '是否自动搜索状态'
BATTLE_IS_FIGHT_STATE = '设置战斗状态'
BATTLE_IS_FOLLOW_STATE = '是否跟随状态'
BATTLE_IS_USER_INPUT = '用户是否输入'
CHECK_IN_AUTO_ATK_RANGE = '是否指定坐标在自动战斗攻击范围内'
DAMAGE_TYPE_BY_ID = '飘字ID获取伤害类型'
FOLLOW_ID = '跟随者ID'
FOLLOW_MAX_DISTANCE = '跟随最大距离'
FOLLOW_MIN_DISTANCE = '跟随最小距离'
FOLLOW_MODE = '跟随模式'
HUD_JOB_ICON_PATH = 'HUD职业图标路径'
ITEM_CAN_AUTO_PICK = '是否打开自动拾取'
LAUNCH_SKILL_ID = '当前施法的技能ID'
MOUNT_ALLOW_ATTACK = '是否允许骑乘时发动攻击'
MOVE_POS = '当前移动目标位置'
PICK_BEGIN_TIME = '拾取开始时间'
PICK_ITEM_ABLE = '能否拾取'
PICK_ITEM_ID = '拾取对象ID'
SETTING_AUTO_ADD_STATE = '自动加状态'
SETTING_AUTO_ASSEMBLE_ARROW_ENABLE = '自动装箭开关'
SETTING_AUTO_ASSEMBLE_ARROW_VALUE = '自动装箭箭头排序'
SETTING_AUTO_COUNTERATTACK = '自动反击'
SETTING_AUTO_FIGHT_RANGE = '挂机范围值'
SETTING_AUTO_FIGHT_RANGE_ENABLE = '范围挂机模式'
SETTING_AUTO_FIGHT_RANGE_PERCENT = '范围挂机百分比'
SETTING_AVOID_CONFLICT_TARGET = '不抢怪'
SETTING_DISTANCE_ACTIVE_ATK_ENEMIES_NEARBY = '附近有敌人主动攻击 人数限制'
SETTING_DISTANCE_ENEMIES_NEARBY = '附近有敌人使用 距离限制'
SETTING_DISTANCE_HOSTILES_NEARBY = '附近有红名使用 距离限制'
SETTING_ENABLE_ACTIVE_ATK_ENEMIES_NEARBY = '附近有敌人主动攻击 开关'
SETTING_ENABLE_ENEMIES_NEARBY = '附近有敌人使用'
SETTING_ENABLE_HOSTILES_NEARBY = '附近有红名使用 开关'
SETTING_FIGHT_HELP_SKILL = '挂机辅助技能'
SETTING_FIGHT_JOB_SKILL = '挂机技能列表'
SETTING_FIGHT_JOB_SKILL_RELEASE_MODEL = '挂机释放模式'
SETTING_FIGHT_JOB_SKILL_SCHEME_NAME = '挂机方案名'
SETTING_FIGHT_JOB_SKILL_SCHEME_SELECT = '挂机选择方案'
SETTING_FUNC_ARGS = 'GameSetting项参数'
SETTING_FUNC_ENABLE = 'GameSetting项开关'
SETTING_IGNORE_DROP_BY_PLAYER = '不拾取玩家丢弃'
SETTING_ITEM_ENEMIES_NEARBY = '附近有敌人使用 物品Id'
SETTING_ITEM_HOSTILES_NEARBY = '附近有红名使用 物品Id'
SETTING_LHA_RELEASE_SKILL_ID = '低血量自动释放恢复技能 技能ID'
SETTING_LHA_RELEASE_SKILL_LIMIT = '低血量自动释放恢复技能 限制'
SETTING_NUM_ENEMIES_NEARBY = '附近有敌人使用 人数限制'
SETTING_NUM_HOSTILES_NEARBY = '附近有红名使用 人数限制'
SETTING_PET_AUTO_FAST_HP_ENABLE = '自动使用宠物快速回血药 开关'
SETTING_PET_AUTO_FAST_HP_LIMIT = '自动使用宠物快速回血药 限制'
SETTING_PET_AUTO_FAST_HP_VALUE = '自动使用宠物快速回血药 药品排序'
SETTING_PET_AUTO_FAST_MP_ENABLE = '自动使用宠物快速回蓝药 开关'
SETTING_PET_AUTO_FAST_MP_LIMIT = '自动使用宠物快速回蓝药 限制'
SETTING_PET_AUTO_FAST_MP_VALUE = '自动使用宠物快速回蓝药 药品排序'
SETTING_PET_AUTO_FAVORITE_ENABLE = '自动使用宠物忠诚度药 开关'
SETTING_PET_AUTO_FAVORITE_LIMIT = '自动使用宠物忠诚度药 限制'
SETTING_PET_AUTO_FAVORITE_VALUE = '自动使用宠物忠诚度药 药品排序'
SETTING_PET_AUTO_HP_ENABLE = '自动使用宠物回血药 开关'
SETTING_PET_AUTO_HP_LIMIT = '自动使用宠物回血药 限制'
SETTING_PET_AUTO_HP_VALUE = '自动使用宠物回血药 排序'
SETTING_PET_AUTO_MP_ENABLE = '自动使用宠物回蓝药 开关'
SETTING_PET_AUTO_MP_LIMIT = '自动使用宠物回蓝药 限制'
SETTING_PET_AUTO_MP_VALUE = '自动使用宠物回蓝药 药品排序'
SETTING_PLAYER_AUTO_FAST_HP_ENABLE = '自动使用瞬回血药 开关'
SETTING_PLAYER_AUTO_FAST_HP_LIMIT = '自动使用瞬回血药 限制'
SETTING_PLAYER_AUTO_FAST_HP_VALUE = '自动使用瞬回血药 药品排序'
SETTING_PLAYER_AUTO_FAST_MP_ENABLE = '自动使用快速回蓝药 开关'
SETTING_PLAYER_AUTO_FAST_MP_LIMIT = '自动使用快速回蓝药 限制'
SETTING_PLAYER_AUTO_FAST_MP_VALUE = '自动使用快速回蓝药 药品排序'
SETTING_PLAYER_AUTO_HP_ENABLE = '自动使用回血药 开关'
SETTING_PLAYER_AUTO_HP_LIMIT = '自动使用回血药 限制'
SETTING_PLAYER_AUTO_HP_VALUE = '自动使用回血药 药品排序'
SETTING_PLAYER_AUTO_MP_ENABLE = '自动使用回蓝药 开关'
SETTING_PLAYER_AUTO_MP_LIMIT = '自动使用回蓝药 限制'
SETTING_PLAYER_AUTO_MP_VALUE = '自动使用回蓝药 药品排序'
SETTING_PROCESS_MOD_ON_UNATTACK = '被玩家攻击时处理模式'
SETTING_TLHA_RELEASE_SKILL_ID = '队友低血量自动释放恢复技能 技能ID'
SETTING_TLHA_RELEASE_SKILL_LIMIT = '队友低血量自动释放恢复技能 限制'
STALL_AUTO_MOVE_OPEN = '摆摊自动寻路'
USER_ABORT_MOVE = '玩家打断移动'
USER_INPUT_MOVE = '手动发起移动'
APP_VERSION = '版本号'
ASSETS_CACHE_VERSION = '游戏资源缓存版本'
ASSETS_LOCAL_VERSION = '游戏资源本地版本'
ASSETS_URL_SUFFIX = '游戏资源URL后缀'
AUTO_ECO_MODE_TIME = '开启自动省电模式'
AUTO_REDUCE_FRAME = '低帧率自动降低画质'
BATTERY = '电量'
CAMERA_ANIMATION_CONFIG_BY_ID = '相机动画配置'
CAMERA_DISTANCE = '设置当前距离'
CAMERA_DISTANCE_ENABLE = '设置是否开启距离'
CAMERA_DISTANCE_MAX = '相机到人物的最大距离'
CAMERA_DISTANCE_MIN = '相机到人物的最小距离'
CAMERA_INIT_DISTANCE = '设置初始距离'
CAMERA_INIT_PITCH = '设置初始俯仰角'
CAMERA_INIT_YAW = '设置初始偏移'
CAMERA_IS_FIXED_VIEW = '设置是否固定视角'
CAMERA_KEYBOARD_ENABLE = '设置键盘是否开启'
CAMERA_MODE_FROM_LOCAL = '本地读取相机模式'
CAMERA_MOUSE_ROTATE = '设置鼠标是否旋转'
CAMERA_MOUSE_WHEEL_ENABLE = '设置鼠标滚轮是否开启'
CAMERA_PITCH = '设置当前俯仰角'
CAMERA_PITCH_ENABLE = '设置是否俯仰'
CAMERA_PITCH_MAX = '设置最大俯仰角'
CAMERA_PITCH_MIN = '设置最小俯仰角'
CAMERA_TARGET_Y = '设置目标高度'
CAMERA_TOUCH_ENABLE = '设置触摸是否开启'
CAMERA_WHEEL_MOVE = '设置鼠标滚轮是否移动'
CAMERA_YAW = '设置当前偏移'
CAMERA_YAW_ENABLE = '设置是否偏移'
CLIPBOARD_TEXT = '剪贴板数据'
COLOR3B_BY_ID = 'ID获取RGB颜色'
COLOR_BY_ID = 'ID获取16进制颜色'
COLOR_LIST_BY_ID = '顺序ID获取颜色映射关系'
CONDITION = '条件检测'
CONDITION_BY_STRING = '检测简易条件字符'
CONDITION_TIPS = '条件提示词'
CURRENT_OPERMODE = '操作模式'
DESIGNSIZE_LANDSCAPE = '横屏设计分辨率'
DEVICE_UNIQUE_ID = '设备唯一标识符'
ECO_MODE = '是否省电模式'
EXCLUSIVE_FULLSCREEN = '独占全屏(Windows端)'
FIXEDSIZE_WINDOW = '不可变化大小的窗口'
FORCE_SHOW_SERVER = '标记强制显示选服'
FPS = '目标帧率'
GAME_CACHE_VERSION = '游戏缓存版本'
GAME_CUSTOM_DATA = '游戏用户数据'
GAME_DATA = '游戏配置数据'
GAME_LOCAL_VERSION = '游戏本地版本'
GM_ASSETS_CACHE_VERSION = 'GM资源缓存版本'
GM_ASSETS_LOCAL_VERSION = 'GM资源本地版本'
GM_CACHE_VERSION = 'GM缓存版本'
GM_LOCAL_VERSION = 'GM本地版本'
I18N_STRING = '国际化字符串'
IS_AUTO_LOGIN = '是否自动登录'
IS_GAME_STATE_WORLD = '是否处于游戏阶段'
IS_PC_OPER_MODE = '是否PC操作模式'
IS_REVIEW_STATE = '是否审核状态'
IS_SDK_PAY = '是否接入三方SDK'
KFSTATE = '是否跨服状态'
LOADING_TIPS_CONFIG = 'loading背景图文本配置'
LOADING_TIPS_CONFIG_BY_ID = 'ID获取加载提示配置'
M2_FORBID_EDIT = 'M2是否禁止自定义编辑'
MAIN_SERVER_ID = '主服务器ID'
MERGE_SERVER_COUNT = '合服次数'
MERGE_SERVER_DAY = '合区天数'
MERGE_SERVER_TIME = '合服时间戳'
NET_TYPE = '网络类型'
OPEN_SERVER_DAY = '服务器开服天数'
OPEN_SERVER_TIME = '服务器开启时间戳'
PACKAGE_NAME = '包名'
PC_NP_STATUS = 'NP反外挂'
PLATFORM = '平台'
PLATFORM_ANDROID = '是否Android平台'
PLATFORM_EMULATOR = '是否模拟器'
PLATFORM_IOS = '是否IOS平台'
PLATFORM_MOBILE = '是否移动端平台'
PLATFORM_WEB = '是否Web平台'
PLATFORM_WINDOWS = '是否Windows平台'
PRELOAD_PROGRESS = '预下载进度'
PRELOAD_STATE = '预下载文件状态'
RECONNECT_TRY_COUNT = '重连次数'
RESIZABLE_WINDOW = '可变化大小的窗口(Windows端)'
RES_VERSION = '资源版本号'
RES_VERSION_STRING = '游戏各资源版本拼接字符'
SCREEN_FULLSCREEN = '是否全屏'
SCREEN_HEIGHT = '屏幕高度'
SCREEN_REAL_HEIGHT = '屏幕真实高度'
SCREEN_REAL_WIDTH = '屏幕真实宽度'
SCREEN_SAFE_AREA_BOTTOM = '安全区域下侧'
SCREEN_SAFE_AREA_LEFT = '安全区域左侧'
SCREEN_SAFE_AREA_ORIGIN = '安全区域'
SCREEN_SAFE_AREA_RATIO = 'SCREEN_SAFE_AREA_RATIO'
SCREEN_SAFE_AREA_RIGHT = '安全区域右侧'
SCREEN_SAFE_AREA_TOP = '安全区域上侧'
SCREEN_WIDTH = '屏幕宽度'
SERVER_ID = '服务器ID'
SERVER_NAME = '服务器名称'
SERVER_TIME = '服务器时间戳'
SYSTEM_LANGUAGE = '系统语言'
TIME = '游戏运行时长'
URL_SUFFIX = '当前选择的服务器资源URL后缀'
WXMINIGAME = '是否微信小游戏'
WXMINIGAME_ANDROID = '是否Android端微信小游戏'
WXMINIGAME_IOS = '是否IOS端微信小游戏'
BAG_ARROW_LIST = '背包中所有能装备的箭矢表'
BAG_DATA = '背包所有物品'
BAG_DATA_BY_INDEX = '物品ID获取物品数据'
BAG_DATA_BY_MAKEINDEX = '唯一ID获取物品数据'
BAG_DATA_COUNT = '背包物品数量'
BAG_INIT = '是否背包数据初始化完成'
BAG_IS_FULL = '是否背包已满'
BAG_ITEM_IS_EQUIP = '是否是装备'
BAG_ITEM_IS_OTHER = '是否是其他'
BAG_MAX_SIZE = '背包最大格子数'
BAG_MONEY_LIST = '背包货币列表'
BAG_OPEN_SIZE = '背包可用格子数'
BAG_POS_MARK_BY_MAKEINDEX = 'MakeIndex获取背包标记表信息'
BAG_SAVE_POS_MARK = '保存背包标记表'
BAG_SORT_POS_DATA = '排序后背包所有物品'
BAG_SORT_POS_DATA_DIC = '背包标记索引背包所有物品'
BAG_SORT_POS_MAKEINDEX_DATA = '背包物品MakeIndex标记表'
BAG_UPDATE_ITEM_POS_MARK = '更新背包标记表'
ITEM_ALL_GRADE_NAME = '所有品质名称'
ITEM_GRADE_COLOR = '16进制品质颜色'
ITEM_GRADE_NAME = '品质名称'
TREASURE_MONEY_LIST = '百宝阁货币列表'
STORAGE_EX_CLASSIFY_ID_LIST = '附加仓库分类ID'
STORAGE_EX_CLASSIFY_NAME_LIST = '附加仓库分类名称'
STORAGE_EX_DATA = '仓库物品数据'
STORAGE_EX_IS_FULL = '是否附加仓库已满'
STORAGE_EX_NAME = '附加仓库名字'
STORAGE_EX_OPEN_SIZE = '仓库开放格子数量'
STORAGE_EX_TOTAL_SIZE = '仓库总格子数量'
PETS = '宠物'
PET_LOYALTY = '忠诚度'
PET_MAX_LOYALTY = '最大忠诚度'
A = '服务器全局Str变量A'
ACTOR_AVATAR = '玩家头像'
ACTOR_AVATAR_FRAME = '玩家头像框'
ACTOR_CHEST_FX = '玩家胸口特效'
ACTOR_CLOTH = '玩家衣服'
ACTOR_CUR_ABIL_BY_ID = '当前属性值'
ACTOR_DIR = '单位方向'
ACTOR_FACE = '玩家表情'
ACTOR_GM_DATA_BY_ID = '单位GM数据'
ACTOR_GOODEVILID = '正邪'
ACTOR_GUILD_ID = '所属行会ID'
ACTOR_GUILD_NAME = '行会名字'
ACTOR_HAVE_MASTER = '是否有主人'
ACTOR_HEAD = '玩家头饰'
ACTOR_HEAD_FX = '玩家头部特效'
ACTOR_HENSHIN_BY_ID = '主角变身'
ACTOR_HP = '单位血量'
ACTOR_ICON = '顶戴0-9'
ACTOR_IN_FOV = '是否在视野内'
ACTOR_IN_SAFE_ZONE = '是否在安全区'
ACTOR_IN_VIEW = '是否在视野内'
ACTOR_IS_BE_ATTACKED = '是否被攻击过'
ACTOR_IS_BOSS = '是否是首领'
ACTOR_IS_CAN_SELECT = '是否可选'
ACTOR_IS_CHIEF = '是否是头目'
ACTOR_IS_COLLECTION = '是否是采集物'
ACTOR_IS_DIE = '是否已阵亡'
ACTOR_IS_DROPITEM = '是否是掉落物'
ACTOR_IS_DUMMY_EFFECT = '是否是虚拟体'
ACTOR_IS_EFFECT = '是否是特效'
ACTOR_IS_ELITE = '是否是精英怪'
ACTOR_IS_ENEMY = '是否敌人'
ACTOR_IS_ESCORT = '是否是镖车'
ACTOR_IS_HUMAN = '是否是人形怪物'
ACTOR_IS_LINKPOINT = '是否是传送门'
ACTOR_IS_MAINPLAYER = '是否是主玩家'
ACTOR_IS_MONSTER = '是否是怪物'
ACTOR_IS_MOVE = '是否移动状态'
ACTOR_IS_NETPLAYER = '是否是网络玩家'
ACTOR_IS_NPC = '是否是NPC'
ACTOR_IS_PET = '是否是宠物'
ACTOR_IS_PICKUPSPRITE = '是否是捡物小精灵'
ACTOR_IS_PICK_ITEM = '是否可拾取道具'
ACTOR_IS_PLAYER = '是否是玩家'
ACTOR_IS_RIDE = '是否在骑乘中'
ACTOR_IS_ROBOT = '是否是机器人'
ACTOR_IS_STALL_NPC = '是否是摆摊NPC'
ACTOR_JOB_ID = '玩家职业'
ACTOR_LEFT_FX = '玩家左手特效'
ACTOR_LEVEL = '玩家等级'
ACTOR_MAP_X = '地图坐标X'
ACTOR_MAP_Y = '地图坐标Y'
ACTOR_MAP_Z = '地图坐标Z'
ACTOR_MASTER_ID = '主人ID'
ACTOR_MAXHP = '单位血量上限'
ACTOR_MAXMP = '单位最大蓝量'
ACTOR_MAX_ABIL_BY_ID = '最大属性值'
ACTOR_MOUNT = '玩家坐骑'
ACTOR_MOVE_STEP_TIME = '移速'
ACTOR_MP = '单位蓝量'
ACTOR_NAME = '玩家名称'
ACTOR_OWNER_ID = '单位归属UID'
ACTOR_OWNER_NAME = '单位归属名称'
ACTOR_POSITION_X = '世界坐标X'
ACTOR_POSITION_Y = '世界坐标Y'
ACTOR_POSITION_Z = '世界坐标Z'
ACTOR_RELATION_TYPE = '是敌是友'
ACTOR_RIGHT_FX = '玩家右手特效'
ACTOR_SEX = '玩家性别'
ACTOR_SHOWNAME = '显示的名字'
ACTOR_TEAM_STATE = '组队状态'
ACTOR_TYPE_INDEX = '单位类型'
ACTOR_WEAPON = '玩家武器'
ACTOR_WING = '玩家翅膀'
ACTOR_WING_FX = '玩家背部特效'
ARR_CUR_ATTR = '当前属性表'
ARR_MAX_ATTR = '最大属性表'
ATTR_BASE_CONFIG = '基础属性ID表'
ATTR_BASE_ON_PLAYER = '人物显示的属性'
ATTR_BATTLE_CONFIG = '战斗属性ID表'
ATTR_CONFIG = '属性ID获取属性配置(AttScoree表)'
ATTR_CONFIGS = '属性配置(AttScore表)'
ATTR_CONFIG_DESC_BY_ID = '属性描述'
ATTR_CONFIG_NAME_BY_ID = '属性名称'
ATTR_SHOW_DATA_BY_ATTRIBUTE = '中文属性字符串'
AVATAR = '头像'
AVATAR_FRAME_DATA = '头像框'
BUBBLE_TIPS = '所有气泡提示'
CHANGED_CUR_ATTR = '当前属性变化'
CHANGED_MAX_ATTR = '最大属性变化'
CHANNEL_ID = '聊天频道ID'
CHAT_FRAME_DATA = '聊天头像'
CHECK_FUNCBTN_SHOW = 'CHECK_FUNCBTN_SHOW'
CLEAR_CHANGED_CUR_ATTR = '清除当前改变属性表'
CLEAR_CHANGED_MAX_ATTR = '清除当前改变最大属性表'
CURRENT_TALK_NPC_ID = '当前对话NPCID'
CURRENT_TALK_NPC_TYPEINDEX = '当前对话NPC类型'
CUR_ATTR_BY_ID = 'ID获取当前属性'
DIR = '方向'
DOCKTYPE_NENUM = 'DOCKTYPE_NENUM'
DROPITEM_DISCARDER_ID = '掉落物丢弃者ID'
DROPITEM_DROPTYPE = '掉落物掉落类型'
DROPITEM_IS_PICK_TIMEOUT = '拾取是否超时'
DROPITEM_PICK_MARK = '掉落物是否拾取过(客户端标记)'
EVENT_LIST_CONFIG_STRING = '事件列表配置字符串'
EXP = '经验'
FEATURE = '外观'
FIND_DROP_ITEM_LIST_SORT_BY_RANGE = '范围内掉落物按距排序'
FIND_IN_VIEW_COLLECTION_COUNT = '视野内收集物数量'
FIND_IN_VIEW_LINKPOINT_LIST = '视野内传送点'
FIND_IN_VIEW_MONSTER_LIST = '附近怪物'
FIND_IN_VIEW_MONSTER_LIST_BY_TYPEINDEX = '附近指定种类怪物'
FIND_IN_VIEW_MONSTER_LIST_BY_TYPEINDEX_TABLE = '附近指定多种类怪物'
FIND_IN_VIEW_NPC_COUNT = '视野内NPC数量'
FIND_IN_VIEW_NPC_LIST = '视野内NPC'
FIND_IN_VIEW_PLAYER_LIST = '附近人'
FUNCDOCK_PARAM = '设置功能菜单参数'
FX_HEIGHT_BY_ID = '特效的高度'
G = '服务器全局Int变量G'
GAME_ID = '游戏ID'
GOODEVILID = '正邪派别'
HATE_ID = '仇恨对象的ID'
HENSHIN_STATE = '是否变身状态'
HP = 'HP'
ICON_CONTENT_BY_ID = 'ICON_CONTENT_BY_ID'
ICON_OFFSETX_BY_ID = '顶戴偏移X'
ICON_OFFSETY_BY_ID = '顶戴偏移Y'
ICON_TYPE_BY_ID = '顶戴类型'
ITEM_DROP_SHOW = '是否显示掉落物'
JOB = '本职业'
JOB_NAME = '本职业名称'
JOB_NAME_BY_ID = '职业ID获取职业名称'
L.M.CUSTOM_DATA = '当前查看玩家自定义数据(脚本显示用)'
L.M.EQUIP_BY_MAKEINDEX = 'MakeIndex获取正在查看玩家的装备数据'
L.M.EQUIP_DATA = '正在查看玩家的装备位数据'
L.M.EQUIP_POS_DATAS = '正在查看玩家所有装备位数据'
L.M.JOB = '当前查看玩家职业'
L.M.LEVEL = '当前查看玩家等级'
L.M.NAME = '当前查看玩家名称'
L.M.NAME_COLOR = '当前查看玩家名称颜色'
L.M.PLAYER_DATA = '当前查看玩家数据'
L.M.PLAYER_MODEL = '当前查看玩家模型数据'
L.M.SEX = '当前查看玩家性别'
L.M.USERID = '当前查看他人角色信息'
LEVEL = '等级'
LOGIN_DATA = '登录角色信息'
LOGIN_IS_AUTO_BOOT = '是否自动登录'
LOGIN_ROLE_FEATURE = '登录角色外观信息'
LOGIN_SELECTED_ROLE = '设置选择角色'
LOOK_TARGET_ID = '获取目标Target UID'
LOOK_TARGET_NAME = '获取目标Target 名字'
MAIN_PLAYER_ID = '主玩家UID'
MAXEXP = '最大经验'
MAXHP = '最大HP'
MAXMP = '最大MP'
MAX_ATTR_BY_ID = 'ID获取最大属性'
MISSION_ALL_DATA = '所有已有任务'
MISSION_ITEM_ORDER = 'ID获取任务序号'
MP = 'MP'
PAIMAI_ADD_HISTORY_LOG = '自己上架成功的日志'
PAIMAI_BAG_DATA = '拍卖行数据'
PAIMAI_CONFIG = '拍卖行配置'
PAIMAI_LATEST_RES_PAGE_DATA = '最新返回的拍卖页数据'
PAIMAI_SELF_DATA = '自己在拍卖的物品表'
PAIMAI_TREE_FILTER_DATA = '拍卖行的过滤树形结构'
PKVALUE = 'pk值(善恶点)'
PLAYER_CUSTOM_DATA = '玩家自定义数据(脚本显示用)'
POWER = '战斗力'
RANK_CONFIG_BY_ID = '排行榜ID获取排行榜配置'
RANK_DATA_BY_RANK_ID = '排行成员列表'
RANK_GROUP_LIST = '排行榜组列表'
REAL_USER_NAME = '玩家真实名字'
RELEVEL = '转职等级'
ROLE_CLASS_CONFIG = '玩家出身职业配置'
ROTATION = '旋转角度'
SELECT_TARGET_DISTANCE = '设置切换目标功能中检测目标距离'
SELECT_TARGET_ID = '选择目标ID'
SEX = '性别'
T = '服务器Str变量T'
TARGET_ATTACK_ENABLE = '是否可攻击'
TARGET_DIRECTION_FROM_ME = '目标相对自己的方向'
TARGET_DISTANCE_FROM_ME = '目标相对自己的距离'
TITLE_FX_BY_ID = '称号特效'
TITLE_HEIGHT_BY_ID = '称号间距'
TITLE_OFFSET_BY_ID = '称号偏移'
TITLE_PRIORITY_BY_ID = '称号优先级'
TRANSFER_CONFIG_BY_ID = '转职表内数据'
TRANSFER_CONFIG_BY_JOBTYPELV = '职业派别等级获取转职信息'
TRANSFER_MAINPLAYER_CONFIG = '主玩家转职数据'
TRANSFER_MAINPLAYER_NEXT_CONFIG = '主玩家下一转职数据'
U = '服务器Int变量U'
UID = '玩家UID'
USER_ICON = '玩家头像路径'
USER_ID = '当前选择玩家UID'
USER_IS_CANREVIVE = '是否能复活'
USER_IS_DIE = '是否死亡'
USER_NAME = '主角名字'
VIP = 'VIP等级'
X = 'X'
Y = 'Y'
Z = 'Z'
GUILD_AUTO_APPROVE_APPLY = '是否加入行会自动同意'
GUILD_CHECK_PERMISSION_APPLY_SETTING = '是否拥有入会申请设置权限'
GUILD_CHECK_PERMISSION_APPROVE_APPLY = '是否有行会审批权限'
GUILD_CHECK_PERMISSION_INVITED = '是否有邀请权限'
GUILD_CHECK_PERMISSION_REMOVE_MEMBER = '是否有踢人权限'
GUILD_CHECK_PERMISSION_SET_NOTICE = '是否有设置公告权限'
GUILD_CHECK_PERMISSION_SET_RANK = '是否有行会修改职位权限'
GUILD_CREATE_COST = '创建行会消耗'
GUILD_EXP = '玩家自身行会经验'
GUILD_EXP_NUM = '行会经验'
GUILD_GODDEVILD = '行会正邪'
GUILD_GOLD_NUM = '行会资金'
GUILD_ID = '本玩家行会ID'
GUILD_IS_CHAIRMAN = '是否是会长'
GUILD_IS_JOINED = '是否已经加入行会'
GUILD_JOIN_LEVEL_LIMIT = '行会申请需求等级'
GUILD_LEVEL = '行会等级'
GUILD_LIST = '获取行会列表'
GUILD_MASTER_ID = '玩家行会会长UID'
GUILD_MASTER_NAME = '玩家行会会长名'
GUILD_MEMBER_COUNT = '行会人数'
GUILD_MEMBER_COUNT_MAX = '行会最大人数'
GUILD_MEMBER_INFO = 'UID获取行会成员信息'
GUILD_MEMBER_LIST = '行会成员列表'
GUILD_MEMBER_ONLINE_COUNT = '行会在线人数'
GUILD_MEMBER_SORT_LIST = '排序后行会成员列表'
GUILD_NAME = '玩家行会名'
GUILD_NOTICE = '玩家行会公告'
GUILD_NUMBER = '玩家行会编号'
GUILD_OFFICIAL_NAME_BY_RANK = '获取行会职位'
GUILD_RANK_ID_BY_INDEX = '根据职位大小Index获取RankID'
GUILD_SORT_RANK_INFO = '获取有序的职位列表信息'
GUILD_USER_INFO = '自己行会数据'
GUILD_VICECHAIRMAN_PERMISSION_BY_ID = '是否有行会管理权限'
PKMODE = 'PK模式'
PKMODE_CAN_USE = 'PK模式可用'
PKMODE_CONFIG = 'PK模式表'
PKMODE_CONFIG_BY_ID = 'PK模式表内配置'
SERVER_PKMODE_LIST = 'PK模式表'
CONIFG_POS_BY_STDMODE = 'stdMode获取itemEquipPos中包含stdMode的ID表'
EQUIP_DATA_BY_MAKEINDEX = 'MakeIndex获取装备数据'
EQUIP_DATA_BY_POS = '装备位获取装备数据'
EQUIP_IS_SAMESEX = '是否本性别装备'
EQUIP_POSLIST_BY_STDMODE = 'stdmode获取装备列表'
EQUIP_POS_BY_STDMODE = 'stdmode获取装备位'
EQUIP_POS_DATAS = '装备位数据'
EQUIP_SUIT_BY_ID = '套装配置'
ITEMCOUNT = '物品数量'
ITEMFROMUI_ENUM = '物品来源(界面位置)'
ITEMTIPS_ALL_MODULE_CONFIG = 'ItemTipsModule表'
ITEMTIPS_CUSTOM_DESC = 'ItemTipsCaption表内信息'
ITEMTIPS_GROUP_CONFIG = 'ItemTipsGroup表内信息'
ITEMTIPS_MODULE_CONFIG = 'ItemTipsModule表内信息'
ITEMTYPE = '物品类型'
ITEMTYPE_ENUM = '物品类型枚举'
ITEM_ATTR_POWER_CONFIG = '装备属性战力配置'
ITEM_CD_ENDTIME = '物品ID获取物品CD结束时间'
ITEM_CD_USETIME = '物品ID获取物品上次使用的时间戳'
ITEM_CONFIG = '物品配置'
ITEM_COUNT = '物品数量'
ITEM_DATA = '物品数据'
ITEM_ICON_PATH_BY_ITEM_ID = '物品图标路径'
ITEM_INDEX_BY_ACTOR_ID = '玩家ID获取掉落物类型ID'
ITEM_INDEX_BY_NAME = '物品名称获取物品ID'
ITEM_IS_BIND = '是否绑定物品'
ITEM_NAME = '物品名称'
ITEM_NAME_COLOR = '物品名称16进制颜色'
ITEM_NAME_COLOR_ID = '物品名称颜色ID'
MONEY = '货币数量'
SAME_CDGROUP_ITEM_BY_ID = 'CDGroup获取所有相同CDGroup的ItemID的表'
SUITEX_CONFIG = '套装ID配置'
SUITEX_CONFIGS_BY_TYPE = '同一套装类型的所有套装配置'
TITEMCOUNT = '物品数量'
MAIL_BY_ID = '邮件ID获取邮件'
MAIL_COUNT = '邮件数量'
MAIL_LIST = '邮件列表'
MAIL_REWARD_COUNT = '带附件邮件数量'
MAIL_SORT_LIST = '邮件排序后列表'
STALL_IS_ON_SHOP_AREA = '是否在摆摊区域'
STALL_MONEY_INFO = '获取摆摊货币信息(上架额度)'
STALL_MY_DATA = '获取自身摊位数据'
STALL_SHOP_AREA = '获取摆摊区域'
STALL_SHOP_LIST = '摊位列表'
SKILL_ALL_DATA = '已学技能'
SKILL_ANIMATION_CONFIG_BY_ID = '技能动作配置'
SKILL_ARROW_COST_BY_ID = '技能箭头消耗'
SKILL_BUFFID_BY_ID = '技能加的buffID'
SKILL_CHECK_IS_ATTACK = '是否是普攻'
SKILL_CHECK_IS_BUFF_MAGIC = '是否是加buff技能'
SKILL_CHECK_IS_CD = '是否技能CD中'
SKILL_CHECK_IS_DASH_MAGIC = '是否是冲刺技能'
SKILL_CHECK_IS_FORBID = '是否是禁止技能'
SKILL_CHECK_IS_MAGIC = '是否是普通魔法技能'
SKILL_CHECK_IS_NEED_WEAPON = '是否需要武器'
SKILL_CHECK_IS_QINGGONG = '是否是气功'
SKILL_CHECK_IS_RESTORE_MAGIC = '是否是恢复技能'
SKILL_CHECK_IS_SING_MAGIC = '是否是吟唱技能'
SKILL_CHECK_IS_TELEPORT_MAGIC = '是否是闪现技能'
SKILL_CHECK_IS_WUGONG_TYPE = 'SKILL_CHECK_IS_WUGONG_TYPE'
SKILL_CONFIG_BY_SKILL_ID = '技能表内数据'
SKILL_DATA_BY_ID = '技能数据'
SKILL_DATA_BY_KEY = '技能数据'
SKILL_DATA_CD_BY_ID = '技能CD时间'
SKILL_DESC_BY_ID = '技能介绍'
SKILL_HAVE_WEAPON_BASIC = '有武器基础技能'
SKILL_ICON_PATH_BY_ID = '技能图标路径(圆形)'
SKILL_IS_LEARNED = '技能是否已学'
SKILL_ITEM_COST_BY_ID = '技能学习物品消耗'
SKILL_KEY_BY_ID = '技能快捷键'
SKILL_KEY_COUNT = '技能快捷键数量'
SKILL_LEVEL_BY_ID = '技能等级'
SKILL_MAX_LEVEL_BY_ID = '技能最大等级'
SKILL_MP_COST_BY_ID = '技能蓝耗'
SKILL_NAME_BY_ID = '技能名称'
SKILL_NONE_WEAPON_BASIC = '无武器基础技能'
SKILL_PRIORITY_BY_ID = '技能优先级'
SKILL_QIGONG_BY_ID = 'ID获取已有气功数据'
SKILL_QIGONG_BY_TYPE = '类型获取已有气功数据'
SKILL_QIGONG_CONFIG_BY_ID_AND_LEVEL = '气功等级'
SKILL_QIGONG_ICON_BY_ID = '气功图标路径(圆)'
SKILL_QIGONG_SQUARE_ICON_BY_ID = '气功图标路径(方)'
SKILL_REQUIRE_LEVEL_BY_ID = '技能需求等级'
SKILL_SHORT_NAME_BY_ID = '技能缩略名'
SKILL_SQUARE_ICON_PATH_BY_ID = '技能图标路径(方形)'
SKILL_UPGRADE_CONFIG_BY_ID_LEVEL = '技能等级配置'
SKILL_UP_DESC_BY_ID = '技能介绍(upgrade表)'
SKILL_UP_NAME_BY_ID = '技能名称(upgrade表)'
SKILL_WUGONG_GROUP = '职业和类型技能和组获取武功'
SKILL_WUGONG_JOB = '职业获取武功'
SKILL_WUGONG_TYPE = '职业和技能类型获取武功'
SKILL_WUGONG_TYPE_BY_GOODEVIL = '职业和类型技能和正邪获取武功'
ACTOR_FORBID_SAY = '禁止气泡谈话'
CHAT_ALL_CHANNEL_RECEIVIND = '所有聊天频道接收状态 (不含私聊)'
CHAT_CACHE = '聊天缓存内容'
CHAT_CDTIME = '聊天频道CD时间'
CHAT_CHANNEL_ENUM = '聊天频道表'
CHAT_CHANNEL_IS_RECEIVE = '是否接收该频道聊天'
CHAT_CHANNEL_RECEIVIND = '聊天频道接收状态'
CHAT_CUR_CDTIME = '当前频道聊天CD时间'
CHAT_CUR_CHANNEL = '当前聊天频道'
CHAT_EMOJI = '聊天表情包配置表'
CHAT_EXNOTICE_DATA = '聊天固定消息(顶部)'
CHAT_EXNOTICE_REMOVE = '移除固定聊天数据'
CHAT_EXNOTICE_SYNC = '同步固定聊天倒计时'
CHAT_INPUT_CACHE = '聊天输入缓存'
CHAT_INPUT_DRAFT = '输入草稿'
CHAT_MSGTYPE_ENUM = '聊天消息类型'
CHAT_NEW_PRIVATE_STATE = '是否有新私聊消息'
CHAT_PRIVATE_DATA = '私聊缓存数据'
CHAT_PRIVATE_RECEIVE_STRANGER = '接收陌生人消息'
CHAT_RECENT_CHAT_LIST = '最近聊天列表'
CHAT_SAVE_PRIVATE_CACHE = '保存私聊数据'
CHAT_SHOW_ITEMS = '聊天可发送的背包内物品'
CLEAR_CHAT_NEW_PRIVATE_STATE = '清除新消息状态'
CAMERA_MODE_PREVIEW = '设置摄像机模式(临时)'
CAMERA_MODE_SET = '设置摄像机模式(保存)'
CAMERA_SWITCH = '设置相机切换效果'
NPC_STORE_CAN_SELL_DATA_BY_GROUP_ID = '背包获取可出售物品'
NPC_STORE_DATA_BY_GB = '组别和页签获取货币类型'
NPC_STORE_DATA_BY_GBC = '组别和页签和消耗类型获取商城数据'
NPC_STORE_DATA_BY_GROUP = '组别获取商城数据'
NPC_STORE_DATA_BY_GROUPID = '所有npcID的groups'
NPC_STORE_DATA_BY_GROUP_AND_PAGE = '组别和页签获取商城数据'
NPC_STORE_GET_ENOUGH_COSTTYPE = '是否货币足够购买'
NPC_STORE_GROUP_CONFIG = '商城数据'
NPC_STORE_GROUP_NAME = '组别名称'
NPC_STORE_PAGENAMES_BY_GROUPID = '组别ID获取页签名称组'
NPC_STORE_PAGES_BY_GROUP = '组别获取页签'
RECHARGE_PRODUCTS = '充值商品信息列表'
RECHARGE_PRODUCT_BY_ID = '商品ID获取商品信息'
RECHARGE_TIP = '充值提示'

LUA_EVENT_RANK_PLAYER_UPDATE = "排行榜个人数据刷新"
LUA_EVENT_RANK_DATA_UPDATE = "排行榜分类数据刷新"
LUA_EVENT_STORAGE_ITEM_UPDATE_LIST = "仓库列表刷新"
LUA_EVENT_STORAGE_ITEM_ADD = "仓库数据增加"
LUA_EVENT_STORAGE_ITEM_DEL = "仓库数据删除"
LUA_EVENT_STORAGE_ITEM_UPDATE = "仓库数据更新"
LUA_EVENT_STORAGE_CELL_UNLOCK = "仓库格子解锁"
LUA_EVENT_STORAGE_EX_ALL_DATA = "附加仓库物品数据返回"
LUA_EVENT_STORAGE_EX_ITEM_CHANGE = "附加仓库物品变化"
LUA_EVENT_TRADE_START = "开始交易"
LUA_EVENT_TRADE_MONEY_CHANGE = "对方交易货币改变"
LUA_EVENT_TRADE_MY_MONEY_CHANGE = "自己交易货币改变"
LUA_EVENT_TRADE_STATUS_CHANGE = "对方交易状态改变"
LUA_EVENT_TRADE_MY_STATUS_CHANGE = "自己交易状态改变"
LUA_EVENT_TRADE_TARGET_ITEM_CHANGE = "对方交易道具改变"
LUA_EVENT_TRADE_MY_ITEM_CHANGE = "自己交易道具改变"
LUA_EVENT_TRADE_SUCCESS = "交易成功"
LUA_EVENT_TRADE_AUTO_MOVE_TO_TARGET = "自动移动到交易对象附近"
LUA_EVENT_TRADE_ADD_ITEM_FAIL = "添加道具失败"
LUA_EVENT_TRADE_REMOVE_ITEM_FAIL = "移除道具失败"
LUA_EVENT_TRADE_SEND_TRADE_INFO = "请求交易申请响应"
LUA_EVENT_CANCEL_SEND_TRADE_SUCCESS = "取消交易申请成功"
LUA_EVENT_TRADE_SEND_TRADE_RESULT = "交易申请结果"
LUA_EVENT_TRADE_STATUS_FAIL_TIPS = "交易状态改变失败提示"
LUA_EVENT_TRADE_END = "结束交易"
LUA_EVENT_ROLE_PROPERTY_INITED = "玩家角色属性初始化完毕"
LUA_EVENT_ROLE_PROPERTY_CHANGE = "玩家属性变化时"
LUA_EVENT_LEVEL_CHANGE = "等级改变"
LUA_EVENT_HP_CHANGE = "HP改变"
LUA_EVENT_MP_CHANGE = "MP改变"
LUA_EVENT_EXP_CHANGE = "EXP改变"
LUA_EVENT_PKSTATE_CHANGE = "pk模式改变"
LUA_EVENT_FEATURE_CHANGE = "外观改变"
LUA_EVENT_OWNER_CHANGE = "归属改变"
LUA_EVENT_EXP_CHANGE_VALUE = "EXP改变量"
LUA_EVENT_SERVER_PKSTATE_CHANGE = "服务器下发pk模式列表改变"
LUA_EVENT_MONEY_CHANGE = "货币变化时"
LUA_EVENT_MONEY_CHANGE_DELAY = "货币变化时-批量"
LUA_EVENT_MONEY_ADD_TIPS = "货币变化时"
LUA_EVENT_MONEY_DEL_TIPS = "货币变化时"
LUA_EVENT_MAIL_RESPONSE_LIST = "邮件列表返回"
LUA_EVENT_MAIL_DELETE_ALL_READ = "邮件列表删除已读"
LUA_EVENT_MAIL_UPDATE_ALL = "邮件列表刷新"
LUA_EVENT_MAIL_UPDATE = "邮件列表刷新"
LUA_EVENT_MAIL_DELETE = "邮件删除"
LUA_EVENT_MAIL_READ = "邮件读取"
LUA_EVENT_MAIL_NEW_NOTICE = "邮件获得新邮件"
LUA_EVENT_AVATAR_CHANGE = "(自身)头像数据改变"
LUA_EVENT_AVATARFRAME_CHANGE = "(自身)头像框数据改变"
LUA_EVENT_STALL_CREATE_SUCCESS = "创建摆摊成功"
LUA_EVENT_STALL_CREATE_FAIL = "创建摆摊失败"
LUA_EVENT_STALL_REFRESH_SELF_SHOP = "刷新自身商铺信息"
LUA_EVENT_STALL_REFRESH_SHOP_LIST = "刷新店铺列表"
LUA_EVENT_STALL_PUT_ON_SUCCESS = "摆摊上架成功"
LUA_EVENT_STALL_TAKE_OFF = "摆摊下架"
LUA_EVENT_STALL_BUY_ITEM = "摆摊购买商品"
LUA_EVENT_STALL_REFRESH_PRODUCT = "刷新商品界面信息(整个商品页面)"
LUA_EVENT_STALL_PRODUCT_CHANGE = "单个商品变化"
LUA_EVENT_STALL_OPEN_SHOP = "打开摆摊店铺"
LUA_EVENT_STALL_BUY_FAIL_TIPS = "摆摊购买失败提示"
LUA_EVENT_STALL_OPEN_SHELF = "摆摊 打开上架界面"
LUA_EVENT_STALL_CLOSE_SHOP = "关闭摆摊摊位"
LUA_EVENT_PRELOAD_START = "预加载开始"
LUA_EVENT_PRELOAD_END = "预加载结束"
LUA_EVENT_MY_AUCTION_STALL_INFO = "拍卖行 在拍商品汇总"
LUA_EVENT_MY_AUCTION_MY_SELLS = "拍卖行 我上架的拍品信息"
LUA_EVENT_MY_AUCTION_ADD_SELL_SUCC = "拍卖行 上架成功"
LUA_EVENT_MY_AUCTION_DEL_SELL_SUCC = "拍卖行 下架成功"
LUA_EVENT_MY_AUCTION_ITEM_INFO = "拍卖行 在拍商品信息"
LUA_EVENT_MY_AUCTION_BUY_RESULT = "拍卖行 出价结果"
LUA_EVENT_MY_AUCTION_ITEM_UPDATE = "拍卖行 竞拍商品信息更新"
LUA_EVENT_MY_AUCTION_FAV_LIST = "拍卖行 关注列表"
LUA_EVENT_MY_AUCTION_REV_SUCC = "拍卖行 领取成功"
LUA_EVENT_AUCTION_LIST_GET = "拍卖行列表获取"
LUA_EVENT_AUCTION_ITEM_LIST_GET = "拍卖行道具列表获取"
LUA_EVENT_AUCTION_MEMBER_LIST_GET = "拍卖行人员列表获取"
LUA_EVENT_AUCTION_MY_LIST_GET = "拍卖行我的竞拍列表获取"
LUA_EVENT_AUCTION_BUY_RECORD_GET = "拍卖行购买记录获取"
LUA_EVENT_AUCTION_BIDDING_RESULT = "拍卖行竞价结果"
LUA_EVENT_AUCTION_LIST_ADD = "拍卖行列表新增"
LUA_EVENT_AUCTION_LIST_DEL = "拍卖行列表删除"
LUA_EVENT_AUCTION_LIST_UPDATE = "拍卖行列表刷新"
LUA_EVENT_AUCTION_ITEM_LIST_ADD = "拍卖行物品列表新增"
LUA_EVENT_AUCTION_ITEM_LIST_DEL = "拍卖行物品列表删除"
LUA_EVENT_AUCTION_ITEM_LIST_UPDATE = "拍卖行物品列表刷新"
LUA_EVENT_AUCTION_LOG = "拍卖行日志刷新"
LUA_EVENT_AUCTION_PAGE_RES = "拍卖行拍卖页获取"
LUA_EVENT_AUCTION_BUY_FAIL_TIPS = "拍卖行竞拍结果"
LUA_EVENT_AUCTION_BUY_RESULT = "拍卖行竞拍成功返回"
LUA_EVENT_SERVER_HUMAN_VALUE_INIT = "服务器变量，个人变量初始化完成"
LUA_EVENT_SERVER_GLOBAL_VALUE_INIT = "服务器变量，全局变量初始化完成"
LUA_EVENT_SERVER_U_VALUE_UPDATE = "服务器U变量改变"
LUA_EVENT_SERVER_T_VALUE_UPDATE = "服务器T变量改变"
LUA_EVENT_SERVER_G_VALUE_UPDATE = "服务器G变量改变"
LUA_EVENT_SERVER_A_VALUE_UPDATE = "服务器A变量改变"
LUA_EVENT_BAG_ITEM_INIT = "背包初始化或格子数变化"
LUA_EVENT_BAG_ITEM_UPDATE_LIST = "背包列表刷新"
LUA_EVENT_BAG_ITEM_ADD = "背包数据增加"
LUA_EVENT_BAG_ITEM_DEL = "背包数据删除"
LUA_EVENT_BAG_ITEM_UPDATE = "背包数据修改"
LUA_EVENT_BAG_ITEM_CHANGE_DELAY = "背包数据发生变化，延迟触发"
LUA_EVENT_BAG_RECOVERY_UPDATE = "背包回收更新"
LUA_EVENT_BAG_IS_FULL = "背包满了提示"
LUA_EVENT_BAG_ADD_ITEM_TIPS = "背包获得物品提示"
LUA_EVENT_BAG_DEL_ITEM_TIPS = "背包删除物品提示"
LUA_EVENT_BAG_CELL_UNLOCK = "背包格子解锁"
LUA_EVENT_BAG_RECYCLE_SELECT = "回收设置格子选中(背包和回收界面打开时生效)"
LUA_EVENT_BAG_REFRESH_PAGE = "刷新当前显示的背包格子"
LUA_EVENT_BAG_ITEM_CD = "使用物品CD广播"
LUA_EVENT_BAG_CELL_CLICK = "背包格子单击回调，参数（点击的bagcell实例）"
LUA_EVENT_BAG_CELL_DOUBLE_CLICK = "背包格子双击回调，参数（点击的bagcell实例）"
LUA_EVENT_KEY_DOWN_PRINT = "键盘按键"
LUA_EVENT_MOUSE_LEFT_BUTTONDOWN = "鼠标左键按下"
LUA_EVENT_MOUSE_LEFT_BUTTONUP = "鼠标左键抬起"
LUA_EVENT_MOUSE_SCROLLWHEEL = "鼠标滚轮"
LUA_EVENT_ONE_TOUCH_START = "单指开始"
LUA_EVENT_ONE_TOUCH_MOVE = "单指滑动"
LUA_EVENT_ONE_TOUCH_END = "单指结束"
LUA_EVENT_TWO_TOUCH_START = "双指开始"
LUA_EVENT_TWO_TOUCH_MOVE = "双指缩放"
LUA_EVENT_TWO_TOUCH_END = "双指结束"
LUA_EVENT_JOIN_TEAM = "加入队伍"
LUA_EVENT_LEAVE_TEAM = "离开队伍"
LUA_EVENT_TEAM_MEMBER_UPDATE = "组队成员信息刷新"
LUA_EVENT_TEAM_NEAR_PLAYER_UPDATE = "附近玩家列表刷新"
LUA_EVENT_TEAM_NEAR_UPDATE = "附近队伍刷新"
LUA_EVENT_TEAM_RANDOM_UPDATE = "随机队伍刷新"
LUA_EVENT_TEAM_APPLY_UPDATE = "申请入队列表刷新"
LUA_EVENT_TEAM_APPLY_REFUSE = "申请入队 被拒绝"
LUA_EVENT_TEAM_APPLY_SENDED = "申请入队 已发送"
LUA_EVENT_TEAM_BEINVITED_UPDATE = "组队被邀请"
LUA_EVENT_TEAM_BEINVITED_REFUSE = "组队被邀请 拒绝"
LUA_EVENT_TEAM_BEINVITED_SENDED = "组队邀请 已发送"
LUA_EVENT_TEAM_MEMBER_STATE_UPDATE = "组队成员状态刷新"
LUA_EVENT_TEAM_MEMBER_HPMP_UPDATE = "组队成员Hp/Mp刷新"
LUA_EVENT_TEAM_SETTING_UPDATE = "组队设置刷新"
LUA_EVENT_TEAM_TARGET_INFO = "组队目标"
LUA_EVENT_TEAM_MSG_ERROR = "组队错误码"
LUA_EVENT_TEAM_CREATE = "组队创建返回"
LUA_EVENT_TEAM_LEAVE = "组队解散返回"
LUA_EVENT_NETWORK_DISCONNECT = "断线"
LUA_EVENT_NETWORK_RECONNECT = "重连"
LUA_EVENT_ENTER_WORLD = "进入游戏世界，主界面已经刷出来了"
LUA_EVENT_LEAVE_WORLD = "离开游戏世界 - 小退触发"
LUA_EVENT_KF_STATUS_CHANGE = "跨服状态改变"
LUA_EVENT_GUILD_MAIN_INFO = "行会信息"
LUA_EVENT_GUILD_MEMBER_LIST = "行会列表"
LUA_EVENT_GUILD_LIST = "世界行会列表"
LUA_EVENT_GUILD_QUERY_NOTICE = "查询某个行会公告"
LUA_EVENT_GUILD_APPLYLIST = "入会申请列表"
LUA_EVENT_GUILD_AUTO_JOIN = "自动加入状态改变"
LUA_EVENT_GUILD_PERMISSION = "权限数据返回"
LUA_EVENT_GUILD_NOTICE_UPDATE = "公告内容返回"
LUA_EVENT_GUILD_DISBANDED = "行会解散"
LUA_EVENT_GUILD_LEAVE = "主动退出行会"
LUA_EVENT_GUILD_BE_KICK = "被踢出行会"
LUA_EVENT_GUILD_APPOINT_RANK = "设置成员职位"
LUA_EVENT_GUILD_USER_APPLY = "收到行会成员申请加入"
LUA_EVENT_GUILD_REMOVE_MEMBER = "收到删除行会成员"
LUA_EVENT_GUILD_JOIN = "加入行会成功"
LUA_EVENT_GUILD_CREATE = "创建行会成功"
LUA_EVENT_GUILD_INVITE = "收到来自行会邀请"
LUA_EVENT_GUILD_INVITE_RESULT = "收到行会邀请回执"
LUA_EVENT_GUILD_ERROR_TIPS = "行会操作失败"
LUA_EVENT_GUILD_ERROR = "行会错误(服务器)提示"
LUA_EVENT_GUILD_EDITOR_NOTICE_FAIL = "行会公告编辑失败（敏感词）"
LUA_EVENT_GUILD_EVENT_LIST = "刷新行会事件列表"
LUA_EVENT_LOADING_SET_BACKGROUND = "loading界面"
LUA_EVENT_LOADING_SET_PERCENT = "--- @type event"
LUA_EVENT_LOADING_ONENTER = "--- @type event"
LUA_EVENT_CAERA_ANIM_COMPLETE = "相机动画播放完毕"
LUA_EVENT_CAMERA_TRANSFORM = "相机动画播放完毕"
LUA_EVENT_CAMERA_DATA_SAVE_SUCESS = "相机配置数据保存成功"
LUA_EVENT_GUIDE_HIDE = "引导"
LUA_EVENT_SKILL_INIT = "初始化技能"
LUA_EVENT_SKILL_ADD = "获得技能"
LUA_EVENT_SKILL_DEL = "删除技能"
LUA_EVENT_SKILL_UPDATE = "更新技能"
LUA_EVENT_SKILL_SET_KEY = "设置快捷键"
LUA_EVENT_SKILL_DEL_KEY = "删除快捷键"
LUA_EVENT_SKILL_TIME_CHANGE = "技能CD时间(逐帧刷新)"
LUA_EVENT_SKILL_KEYBOARD_CHANGE = "技能按键改变"
LUA_EVENT_KEYBOARD_LAUNCH = "键盘快捷键 施法"
LUA_EVENT_SKILL_WUGONG_LEVELUP = "武功升级刷新"
LUA_EVENT_SKILL_QIGONG_INIT = "气功初始化"
LUA_EVENT_SKILL_QIGONG_ADD = "增加气功"
LUA_EVENT_SKILL_QIGONG_DEL = "删除气功"
LUA_EVENT_SKILL_QIGONG_UPDATE = "更新气功"
LUA_EVENT_SKILL_QIGONG_LEVELUP = "气功升级刷新"
LUA_EVENT_SKILL_QIGONG_CUSTOM = "气功自定义"
LUA_EVENT_LAYER_DRAG_BEGIN = "拖拽开始"
LUA_EVENT_LAYER_DRAG_MOVE = "拖拽移动"
LUA_EVENT_LAYER_DRAG_END = "拖拽结束"
LUA_EVENT_LAYER_DRAG_CANCEL = "拖拽取消"
LUA_EVENT_RECHARGE_SUCCESS = "充值成功返回"
LUA_EVENT_RECENT_CHAT_LIST_UPDATE = "最近聊天列表更新"
LUA_EVENT_CHAT_ENTER_CD = "聊天进入CD"
LUA_EVENT_CHAT_ADD_PRIVATE_ITEM = "聊天增加私聊数据"
LUA_EVENT_CHAT_ADD_NOTICE = "聊天增加聊天框固定信息"
LUA_EVENT_CHAT_ADD_MSG = "聊天增加数据"
LUA_EVENT_CHAT_PUSH_INPUT = "聊天输入增加内容"
LUA_EVENT_CHAT_REPLACE_INPUT = "聊天输入替换内容"
LUA_EVENT_CHAT_EXTEND_EXIT = "聊天扩展关闭"
LUA_EVENT_CHAT_INPUT_CACHE_UPDATE = "聊天输入缓存个更新"
LUA_EVENT_CHAT_JUMP_CHANNEL = "聊天输入缓存个更新"
LUA_EVENT_CHATFRAME_CHANGE = "(自身)聊天框数据改变"
LUA_EVENT_SERVER_JUMP_UI = "服务端跳转界面"
LUA_EVENT_ASSIST_SHOW = "主界面-辅助-显示"
LUA_EVENT_ASSIST_HIDE = "主界面-辅助-隐藏"
LUA_EVENT_ASSIST_CHANGE = "主界面-辅助-显示/隐藏切换"
LUA_EVENT_ASSIST_HIDESTATUS_CHANGE = "主界面-任务栏显示和收缩状态改变"
LUA_EVENT_ASSIST_MISSION_TOP = "主界面-辅助-任务置顶"
LUA_EVENT_ASSIST_MISSION_ADD = "主界面-辅助-任务增加"
LUA_EVENT_ASSIST_MISSION_CHANGE = "主界面-辅助-任务改变"
LUA_EVENT_ASSIST_MISSION_REMOVE = "主界面-辅助-任务移除"
LUA_EVENT_ASSIST_MISSION_SHOW = "主界面-辅助-任务显示和隐藏"
LUA_EVENT_NOTICE_SERVER = "消息 服务 (Type4)"
LUA_EVENT_NOTICE_SERVER_EVENT = "消息 服务 枚举值 (Type11)"
LUA_EVENT_NOTICE_SYSYTEM = "消息 系统 跑马灯 (Type5)"
LUA_EVENT_NOTICE_SYSYTEM_SCALE = "消息 系统 顶端弹窗 (Type13)"
LUA_EVENT_NOTICE_SYSYTEM_XY = "消息 系统 设置XY 跑马灯 (Type10)"
LUA_EVENT_NOTICE_SYSYTEM_TIPS = "消息 系统 提示弹窗 警告"
LUA_EVENT_NOTICE_TIMER = "消息 提示 警告 (Type6)"
LUA_EVENT_NOTICE_DELETE_TIMER = "消息 提示 警告"
LUA_EVENT_NOTICE_TIMER_XY = "消息 提示 警告 设置XY (Type14)"
LUA_EVENT_NOTICE_DELETE_TIMER_XY = "消息 提示 警告 设置XY (Type14)"
LUA_EVENT_NOTICE_ITEM_TIPS = "飘字 物品拾取获得消耗"
LUA_EVENT_NOTICE_EXP = "飘字 经验值变化"
LUA_EVENT_NOTICE_DROP = "飘字 掉落物品提示 (Type15)"
LUA_EVENT_TAKE_ON_EQUIP_SUCCESS = "玩家穿戴装备成功"
LUA_EVENT_TAKE_ON_EQUIP_FAIL = "玩家穿戴装备失败"
LUA_EVENT_TAKE_OFF_EQUIP_SUCCESS = "玩家脱掉装备成功"
LUA_EVENT_TAKE_OFF_EQUIP_FAIL = "玩家脱掉装备失败"
LUA_EVENT_PLAYER_EQUIP_ADD = "角色装备增加"
LUA_EVENT_PLAYER_EQUIP_DEL = "角色装备减少"
LUA_EVENT_ARROW_OVER = "弓手弓箭用完"
LUA_EVENT_PLAYER_EQUIP_UPDATE = "角色装备修改"
LUA_EVENT_PLAYER_EQUIP_BODY_UPDATE = "角色身上的装备发生变化事件"
LUA_EVENT_CHANGE_SCENE = "切换地图(包含同地图)"
LUA_EVENT_MAP_INFO_CHANGE = "切换地图(不同地图)"
LUA_EVENT_MAP_STATE_CHANGE = "区域状态改变(安全/危险)"
LUA_EVENT_MAP_MUSIC_ZONE_CHANGE = "音乐区域状态改变"
LUA_EVENT_MAP_STALL_ZONE_CHANGE = "进入离开摆摊区域"
LUA_EVENT_TRANSFER_RESULT = "传送点传送结果"
LUA_EVENT_OUTBLOCK_RESULT = "脱离卡死响应结果"
LUA_EVENT_SCENE_LOAD_END = "场景加载结束"
LUA_EVENT_CHANGE_LIGHT = "场景切换灯光"
LUA_EVENT_USE_TRANSMIT = "使用传送符结果"
LUA_EVENT_ADD_TRACE_POINT = "增加追踪点"
LUA_EVENT_RMV_TRACE_POINT = "移除追踪点"
LUA_EVENT_FRIEND_LIST_UPDATE = "好友列表刷新"
LUA_EVENT_FRIEND_APPLY = "好友申请"
LUA_EVENT_FRIEND_REFUSE = "拒绝好友申请"
LUA_EVENT_FRIEND_AGREE = "同意好友申请"
LUA_EVENT_FRIEND_SENDED = "申请好友，发送成功"
LUA_EVENT_FRIEND_ALREADY = "申请好友，已经是好友"
LUA_EVENT_FRIEND_DELETE = "删除好友成功"
LUA_EVENT_BLACK_LIST_UPDATE = "黑名单列表刷新"
LUA_EVENT_BLACK_ADD = "添加黑名单成功"
LUA_EVENT_BLACK_DELETE = "删除黑明单成功"
LUA_EVENT_APPLY_LIST_UPDATE = "申请列表刷新"
LUA_EVENT_FRIEND_SEARCH_UPDATE = "好友搜索数据刷新"
LUA_EVENT_FRIEND_RANDOM_UPDATE = "随机好友换批"
LUA_EVENT_ENEMY_LIST_UPDATE = "宿敌列表刷新"
LUA_EVENT_FRIEND_MSG_ERROR = "好友错误码"
LUA_EVENT_RELATIONSHIP_BULID = "建立关系"
LUA_EVENT_RELATIONSHIP_DELETE = "解除关系"
LUA_EVENT_RELATIONSHIP_AGREE = "同意申请"
LUA_EVENT_RELATIONSHIP_DISAGREE = "拒绝申请"
LUA_EVENT_NPCSTORE_UPDATE = "NPC商城数据变化"
LUA_EVENT_NPCSTORE_BUY = "NPC商城购买成功弹窗"
LUA_EVENT_NPCSTORE_SELL_RES = "NPC商城卖出商品回调"
LUA_EVENT_VERSION_UPDATE = "代理版本更新"
LUA_EVENT_SETTING_CAHNGE = "设置项发生变化"
LUA_EVENT_BUBBLETIPS_STATUS_CHANGE = "气泡状态改变"
LUA_EVENT_PLAYER_CUSTOMDATA = "(其他)玩家自定义数据"
LUA_EVENT_TRANSFER_SUCCEED = "转职"
LUA_EVENT_TRANSFER_FAILED = "--- @type event"
LUA_EVENT_CLOUD_STORAGE_INIT = "云存储数据初始化"
LUA_EVENT_MINIMAP_FIND_PATH = "寻路路径"
LUA_EVENT_MINIMAP_MONSTER = "怪物坐标"
LUA_EVENT_MINIMAP_PLAYER = "人物坐标"
LUA_EVENT_MINIMAP_TEAM = "队伍坐标"
LUA_EVENT_MINIMAP_SCALE = "队伍坐标"
LUA_EVENT_MAIN_MINIMAP_SHOW = "主界面小地图显示"
LUA_EVENT_MAIN_MINIMAP_HIDE = "主界面小地图隐藏"
LUA_EVENT_CREATE_SUCCESS = "创建角色成功"
LUA_EVENT_LOGIN_ROLE_UPDATE = "创角更新"
LUA_EVENT_LOGIN_ROLE_RANDOM_NAME = "随机名字"
LUA_EVENT_LOGIN_ROLE_RESTORE_REFRESH = "恢复角色列表刷新"
LUA_EVENT_LOGIN_ROLE_RESTORE_SUCCESS = "恢复角色成功"
LUA_EVENT_LOGIN_GAMESERVER_INFO_SUCCESS = "登录服务器信息成功"
LUA_EVENT_TRADINGBANK_STALL_INFO = "交易行 寄售信息(汇总信息)"
LUA_EVENT_TRADINGBANK_ITEM_INFO = "交易行 寄售物品列表"
LUA_EVENT_TRADINGBANK_MY_SELLS = "交易行 我的寄售信息"
LUA_EVENT_TRADINGBANK_ADD_SELL_SUCC = "交易行 上架成功"
LUA_EVENT_TRADINGBANK_DEL_SELL_SUCC = "交易行 下架成功"
LUA_EVENT_TRADINGBANK_BUY_RESULT = "交易行 购买结果"
LUA_EVENT_TRADINGBANK_HISTORY = "交易行 历史记录"
LUA_EVENT_AFK_BEGIN = "自动挂机开始"
LUA_EVENT_AFK_END = "自动挂机结束"
LUA_EVENT_AUTO_MOVE_BEGIN = "自动寻路开始"
LUA_EVENT_AUTO_MOVE_END = "自动寻路结束"
LUA_EVENT_TARGET_CAHNGE = "目标发生变化"
LUA_EVENT_AUTO_PICK_BEGIN = "自动捡物开始"
LUA_EVENT_AUTO_PICK_END = "自动捡物结束"
LUA_EVENT_FIND_PATH_BEGAIN = "自动寻路移动开始"
LUA_EVENT_FIND_PATH_EMD = "自动寻路移动结束"
LUA_EVENT_FIGHT_BEGIN = "战斗状态开始"
LUA_EVENT_FIGHT = "刷新战斗状态"
LUA_EVENT_FIGHT_END = "战斗状态结束"
LUA_EVENT_MAIN_BUFF_UPDATE = "主玩家buff刷新"
LUA_EVENT_TARGET_BUFF_UPDATE = "目标buff刷新"
LUA_EVENT_BUFF_UPDATE = "通用buff刷新"
LUA_EVENT_TALK_TO_NPC = "与NPC对话"
LUA_EVENT_NPCLAYER_OPENSTATUS = "NPC界面打开或关闭"
LUA_EVENT_BIND_MAINPLAYER = "绑定主玩家"
LUA_EVENT_MAIN_PLAYER_REVIVE = "主玩家复活"
LUA_EVENT_MAIN_PLAYER_DIE = "主玩家死亡"
LUA_EVENT_PLAYER_MAPPOS_CHANGE = "主玩家位置改变"
LUA_EVENT_THROW_DAMAGE = "飘血"
LUA_EVENT_ACTOR_REFRESH_HP = "刷新HP"
LUA_EVENT_ACTOR_IN_OF_VIEW = "进视野"
LUA_EVENT_ACTOR_OUT_OF_VIEW = "出视野"
LUA_EVENT_DROPITEM_IN_OF_VIEW = "掉落物进视野"
LUA_EVENT_DROPITEM_OUT_OF_VIEW = "掉落物出视野"
LUA_EVENT_PLAYER_ACTION_BEGIN = "主玩家行为状态改变（站立、走、跑等）"
LUA_EVENT_PLAYER_ACTION_PROCESS = "主玩家行为状态改变（站立、走、跑等）"
LUA_EVENT_PLAYER_ACTION_COMPLETE = "主玩家行为状态改变（站立、走、跑等）"
LUA_EVENT_PLAYER_DIRECTION_CHANGE = "主玩家方向改变"
LUA_EVENT_NET_PLAYER_ACTION_BEGIN = "网络玩家行为状态改变（站立、走、跑等）"
LUA_EVENT_NET_PLAYER_ACTION_COMPLETE = "网络玩家行为状态改变（站立、走、跑等）"
LUA_EVENT_NET_PLAYER_THROW_DAMAGE = "网络玩家 掉血触发"
LUA_EVENT_MONSTER_ACTION_BEGIN = "怪物行为状态改变（站立、走、跑等）"
LUA_EVENT_MONSTER_ACTION_COMPLETE = "怪物行为状态改变（站立、走、跑等）"
LUA_EVENT_ACTOR_GMDATA_UPDATE = "玩家/怪物 GM数据改变"
LUA_EVENT_MONSTER_THROW_DAMAGE = "怪物 掉血触发"
LUA_EVENT_PLAYER_MOUNT_HORSE = "玩家 上马"
LUA_EVENT_PLAYER_DISMOUNT_HORSE = "玩家 下马"
LUA_EVENT_NET_PLAYER_REVIVE = "网络玩家复活"
LUA_EVENT_MONSTER_REVIVE = "怪物复活"
LUA_EVENT_NET_PLAYER_DIE = "网络玩家死亡"
LUA_EVENT_MONSTER_DIE = "怪物死亡"
LUA_EVENT_PLAYER_TEAM_STATUS_CHANGE = "主玩家组队状态改变"
LUA_EVENT_NET_PLAYER_TEAM_STATUS_CHANGE = "网络玩家组队状态改变"
LUA_EVENT_PLAYER_IN_SAFEZONE_CHANGE = "主玩家安全区状态改变"
LUA_EVENT_NET_PLAYER_IN_SAFEZONE_CHANGE = "网络玩家安全区状态改变"
LUA_EVENT_COLLECT_BEGIN = "采集开始"
LUA_EVENT_COLLECT_ABORT = "采集终止"
LUA_EVENT_REQUEST_PICK_ITEM = "请求拾取"
LUA_EVENT_SELECT_EFFECT_SHOW = "显示选中特效"
LUA_EVENT_SELECT_EFFECT_HIDE = "隐藏选中特效"
LUA_EVENT_MAIN_ACTOR_IN_OF_VIEW = "主玩家进视野"
LUA_EVENT_PET_REFRESH_HP = "宠物刷新HP"
LUA_EVENT_SELECT_COLLECT = "选择采集物"
LUA_EVENT_QUICKUSE_TIPS_UPDATE = "快捷使用更新"
LUA_EVENT_AFK_NOT_FIND_TARGET = "自动战斗未找到对象"
LUA_EVENT_RESPONSE_LOOK_PLAYER_INFO = "当收到查看玩家的数据"
LUA_EVENT_WINDOW_OPEN = "打开界面(已添加)"
LUA_EVENT_WINDOW_CLOSE = "关闭界面"
LUA_EVENT_WINDOW_SIZE_CHANGE = "窗体尺寸改变时"
LUA_EVENT_CLOSE_COMMON_DIALOG_BY_ID = "通过id关闭公共弹出框"
LUA_EVENT_DEVICE_ROTATION_CHANGE = "设备方向改变"
LUA_EVENT_NET_CHANGE = "网络状态改变"

---加载excel表返回table
---* file    路径
---@param file string
---@return table    excel加载为lua
function loadexcel(file) end;

---获取指定长度字符串
---* actor    角色对象
---* param    字符串_长度
---@param actor table
---@param param number
---@return string    指定长度的字符串
function leftstr(actor, param) end;

---充值触发
---* actor    玩家对象
---@param actor table
function recharge(actor) end;

---邀请组队前触发
---* actor    玩家对象ID
---* target    被邀请玩家对象ID
---@param actor table
---@param target table
---@return boolean    是否允许邀请
function invitegroup(actor, target) end;

---设置buff自定义字符串值
---* actor    玩家对象
---* buffid    BUFFID
---* str    字符串
---@param actor table
---@param buffid number
---@param str? number
function setbuffcustdata(actor, buffid, str) end;

---设置门派信息
---* id    门派ID
---* type    类型
---* param3    按参数2类型 可选配置
---* param4    按参数2类型 可选配置
---* param5    按参数2类型 可选配置
---@param id string
---@param type number
---@param param3? string
---@param param4? string
---@param param5? string
function setguildinfo(id, type, param3, param4, param5) end;

---跨天登录触发
---* actor    玩家对象ID
---@param actor table
function resetday(actor) end;

---修改角色外观效果
---* actor    玩家对象ID
---* pos    效果位置（0-29）目前仅使用以下编号<br> 0~5:法宝<br>10:左手特效<br>11:右手特效<br>12:胸部特效<br>13:头部特效<br>14:翅膀特效
---* resID    资源id </br> 读取 ResFxInfo表id
---@param actor table
---@param pos number
---@param resID number
function changescriptappear(actor, pos, resID) end;

---拍卖道具结束触发
---* auctionKey    拍卖会key
---* itemKey    道具key
---* itemIdx    道具idx
---@param auctionKey string
---@param itemKey string
---@param itemIdx number
function auctionitemend(auctionKey, itemKey, itemIdx) end;

---获取排序后指定下标主键
---* map    table对象
---* index    排序下标
---@param map table
---@param index number
---@return string    键
function getstrkeybyidx(map, index) end;

---获取上下马状态
---* actor    玩家对象ID
---@param actor table
---@return number    0：下马 ，1：上马
function horsestate(actor) end;

---添加组队成员触发
---* actor    玩家对象ID
---* targetId    队长ID
---@param actor table
---@param targetId string
function groupaddmember(actor, targetId) end;

---刷新物品信息到前端
---* actor    玩家信息
---* item    物品信息
---@param actor number
---@param item table
function refreshitem(actor, item) end;

---获取自定义属性的值
---* param1    玩家对象
---* param2    装备位置-分组id-属性id:<br>装备位置_分组_TITLE:<br>1.装备位置；对应ItemEquipPos表ID ，关联后使用 -1<br>2.分组：(0-5）<br>3.属性ID：AttScore属性表里的ID
---@param param1 table
---@param param2 string
---@return string    自定义属性的值
function custitemattidvalue(param1, param2) end;

---获取玩家战斗力（对应后台功能）
---* actor    actorID
---@param actor table
function getgightpower(actor) end;

---判断对象是否为怪物
---* actor    玩家对象/怪物对象
---@param actor table
---@return boolean    是否为怪物
function ismon(actor) end;

---加入队伍前触发
---* actor    玩家ID
---* targetId    队长ID
---@param actor table
---@param targetId string
function groupuseraddmember(actor, targetId) end;

---获取背包格子未使用数量(空格子)
---* actor    玩家对象
---@param actor table
---@return number    空格数量
function bagnilcount(actor) end;

---一键同意好友成功触发
---* actor    玩家对象ID
---* count    通过数量
---* objectid    好友对象ID ,逗号拼接
---@param actor table
---@param count number
---@param objectid string
function addfriendselfex(actor, count, objectid) end;

---解散门派前触发
---* actor    玩家对象ID
---* guildid    门派id
---@param actor table
---@param guildid number
function guildclosebefore(actor, guildid) end;

---获取排序后最大下标
---* map    table对象
---@param map table
---@return number    下标
function getstrvaluemaxindex(map) end;

---删除BUFF
---* actor    玩家对象ID
---* buffid    buffid，100以后
---@param actor table
---@param buffid number
function delbuff(actor, buffid) end;

---发送消息
---* actor    玩家对象
---* msgid    消息ID
---* param1    参数1
---* param2    参数2
---* param3    参数3
---* sMsg    消息体
---@param actor table
---@param msgid number
---@param param1 number
---@param param2 number
---@param param3 number
---@param sMsg string
function sendmymsg(actor, msgid, param1, param2, param3, sMsg) end;

---进入场景地图时触发
---* actor    玩家对象ID
---* mapid    目标地图ID
---@param actor table
---@param mapid string
function entermap(actor, mapid) end;

---检查文本中是否包含当前字符串
---* file    路径
---* str    文本
---@param file string
---@param str string
---@return boolean    是否包含当前字符串
function checkcontainstextlist(file, str) end;

---发送邮件
---* actor    玩家UserId，如果是玩家名，需要在前面加# 如:#张三
---* id    自定义邮件ID
---* title    邮件标题
---* str    邮件内容
---* rewards    附件内容：</br>物品1#数量#绑定标记&物品2#数量#绑定标记</br>&分隔不同物品 </br>标记值参考物品规则
---* time    限时时间  单位(秒) </br>到期后自动删除邮件
---@param actor table
---@param id number
---@param title string
---@param str string
---@param rewards string
---@param time string
function sendmail(actor, id, title, str, rewards, time) end;

---获取变量
---* actor    个人变量 ，填玩家id  </br>系统变量 ，填0
---* varName    变量名
---@param actor table
---@param varName string
---@return string/integer    变量值
function gethumvar(actor, varName) end;

---穿戴任意装备前触发
---* actor    玩家对象ID
---* itemid    物品ID
---* pos    位置
---@param actor table
---@param itemid table
---@param pos table
function takeonbeforeex(actor, itemid, pos) end;

---获取全身宝石镶嵌数量
---* actor    玩家对象
---@param actor table
---@return number    全身宝石镶嵌数量
function getinlaycount(actor) end;

---发送聊天框消息
---* player    玩家对象
---* model    模式 0发送给所有人，6发送给自己，9发送给自己(弹出的效果)
---* sMsg    消息内容，支持富文本 </br>UBB语法
---@param player table
---@param model number
---@param sMsg string
function sendmsg(player, model, sMsg) end;

---修改掉落物品归属
---* actor    玩家对象
---* p1    掉落类型 1-4<br> 1：默认归属 ，有归属时间 2：强制归属某个玩家 3：门派归属 4：组队归属
---* p2    归属方ID 玩家类型 填玩家唯一ID 组队类型 填组队ID 门派类型 填门派ID
---@param actor table
---@param p1 number
---@param p2 number
function setdropitemofcreate(actor, p1, p2) end;

---清理地图怪物
---* map    地图编号
---* x    X坐标（*=全部）
---* y    Y坐标（*=全部）
---* range    范围（*=全部）
---* name    怪物名（*=全部，多个怪物用&链接）
---* isdrop    爆物品（0=不爆,1=爆）
---* isclear    清理尸体（0=不清理,1=清理）
---@param map string
---@param x number
---@param y number
---@param range number
---@param name string
---@param isdrop number
---@param isclear number
function clearmapmon(map, x, y, range, name, isdrop, isclear) end;

---获取对象所有属性
---* actor    玩家/怪物/宝宝 对象
---@param actor table
---@return table    角色属性表
function getattrtab(actor) end;

---获取对象相关信息
---* actor    对象（玩家、怪物、宝宝、npc、虚拟体）
---* param    参数
---@param actor table
---@param param string
---@return string    对应值
function targetinfo(actor, param) end;

---人物获得当前经验触发
---* actor    玩家对象ID
---@param actor table
function getexp(actor) end;

---气功重置前触发
---* actor    玩家对象
---* id    气功ID
---* lv    气功升级等级
---@param actor table
---@param id number
---@param lv number
function resetqigongbefore(actor, id, lv) end;

---设置攻击对象
---* actor    玩家对象
---* hiter    攻击者对象
---* damage    伤害值 </br> 控制经验多少的问题
---@param actor number
---@param hiter number
---@param damage? number
function sethitter(actor, hiter, damage) end;

---获取属性最大值
---* actor    玩家/怪物/宝宝 对象
---* attrID    属性ID AttScore.xls里的属性Idx
---@param actor table
---@param attrID number
---@return number    属性值
function abil(actor, attrID) end;

---获取装备信息
---* actor    玩家对象
---* posinfo    装备位参数(装备位+"_"+参数)
---@param actor table
---@param posinfo string
---@return string    装备信息（不存在为空字符串””或者nil）
function bodyiteminfo(actor, posinfo) end;

---检测坐标是否阻挡点
---* mapid    地图id
---* x    x
---* y    y
---* param    忽略对象的动态阻挡 1=怪物 2=人物 4=NPC (多个规则支持相加）
---@param mapid string
---@param x number
---@param y number
---@param param number
---@return boolean    是否阻挡
function checkxycanwalk(mapid, x, y, param) end;

---寻路移动到指定NPC附近
---* play    玩家对象
---* NPCIndex    NPC索引（NPC配置表中的ID）
---* nRange    范围值1(如果不在同屏，或者超过这个范围自动传送到NPC附近)
---* nRange2    范围值2，传送到NPC附近的多少范围内
---* isMapMove    空 或 0=自动传送；1=不自动传送
---@param play table
---@param NPCIndex number
---@param nRange number
---@param nRange2 number
---@param isMapMove? number
function opennpcshowex(play, NPCIndex, nRange, nRange2, isMapMove) end;

---向拍卖会添加人员
---* auctionKey    拍卖会key
---* playerId    玩家id,"&#124;"串联
---@param auctionKey string
---@param playerId string
---@return boolean    true/false
function addauctionuser(auctionKey, playerId) end;

---当前拾取物品唯一ID常量
---* actor    角色对象
---@param actor table
---@return table    物品的唯一ID
function pickitemmakeindex(actor) end;

---角色登录帐号ID
---* actor    角色对象
---@param actor table
---@return number    角色的登录帐号ID
function useraccount(actor) end;

---获取背包格子使用数量
---* actor    玩家对象
---@param actor table
---@return number    使用数量
function bagusercount(actor) end;

---获取背包物品列表
---* actor    玩家对象ID
---@param actor table
---@return table    道具列表
function getbagitems(actor) end;

---人物大退触发
---* actor    玩家对象ID
---@param actor table
function playoffline(actor) end;

---组队杀怪触发
---* actor    玩家对象ID
---@param actor table
function groupkillmon(actor) end;

---获取背包物品数量
---* player    玩家对象
---* param    物品id或名称
---@param player table
---@param param string
---@return number    物品数量
function bagitemcount(player, param) end;

---判定指定标识宠物是否存在
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
---@return boolean    宠物是否存在
function checkpetexists(actor, petMark) end;

---改名存在非法字符
---* actor    玩家对象ID
---@param actor table
function humnamefilter(actor) end;

---获取技能设置信息
---* actor    玩家对象ID
---* skillID    技能ID
---* skillLevel    技能等级
---* param    SkillUpgrade 技能升级表字段
---@param actor table
---@param skillID number
---@param skillLevel number
---@param param string
---@return string    对应值
function getskillsetinfo(actor, skillID, skillLevel, param) end;

---删除地图定时器
---* mapID    地图ID
---* timerid    定时器id（1-5）
---@param mapID string
---@param timerid number
function setenvirofftimer(mapID, timerid) end;

---时间戳（毫秒）
---@return number    时间戳
function utcint64now() end;

---技能效果前触发
---* actor    玩家对象ID
---* effectID    技能效果ID
---* targetID    目标ID，没有为-1
---@param actor table
---@param effectID number
---@param targetID number
---@return boolean    是否允许释放
function beforeeffecttriger(actor, effectID, targetID) end;

---创建门派成功触发
---* actor    玩家对象ID
---* guildid    门派id
---* guildName    门派名称
---@param actor table
---@param guildid number
---@param guildName string
function createguild(actor, guildid, guildName) end;

---关联宠物装备
---* actor    玩家对象
---* makeIndex    道具唯一id
---* petMark    宠物标识
---@param actor table
---@param makeIndex number
---@param petMark string
function linkpetitem(actor, makeIndex, petMark) end;

---设置宝宝状态
---* actor    玩家对象
---* state    宝宝状态 1-跟随 2-跟随主人攻击，3-自由攻击，4-休息
---* id    宝宝id 为0，改变所有宝宝状态
---@param actor table
---@param state table
---@param id number
---@return table    宝宝列表
function setslavestate(actor, state, id) end;

---返回宠物列表 (所有宠物唯一标识)
---* actor    玩家对象
---@param actor table
---@return table    宠物列表
function getpetlist(actor) end;

---删除临时NPC
---* actor    玩家对象
---* name    NPC名字
---@param actor table
---@param name string
function delnpc(actor, name) end;

---拍卖会开始触发
---* auctionKey    拍卖会key
---@param auctionKey string
function auctionstart(auctionKey) end;

---完成任务
---* play    玩家对象
---* nId    任务ID
---@param play table
---@param nId number
function newcompletetask(play, nId) end;

---客户端操作武功修炼前触发
---* actor    玩家对象
---* skillid    武功技能ID
---* skilllv    武功技能等级
---@param actor table
---@param skillid number
---@param skilllv number
function clientupwugongsuccess(actor, skillid, skilllv) end;

---剔除全部机器人
function kickdummy() end;

---退出门派前触发
---* actor    玩家对象ID
---* guild    门派ID
---@param actor table
---@param guild table
---@return boolean    是否允许退出
function guilddelmemberbefore(actor, guild) end;

---添加技能
---* actor    玩家对象ID
---* skillid    技能ID
---* level    技能等级
---@param actor table
---@param skillid number
---@param level number
function addskill(actor, skillid, level) end;

---设置对象善恶值
---* actor    玩家对象
---* char    + - =
---* value    值
---@param actor table
---@param char string
---@param value number
function changepkpoint(actor, char, value) end;

---增加机器人技能池技能
---* actor    机器人ID
---* skillID    技能ID
---* skillLv    技能等级
---@param actor table
---@param skillID number
---@param skillLv number
function dummyaddorsetskill(actor, skillID, skillLv) end;

---拍卖会结束触发
---* auctionKey    拍卖会key
---@param auctionKey string
function auctionend(auctionKey) end;

---客户端操作气功修炼成功触发
---* actor    玩家对象
---* qiId    气功ID
---* maxLv    总等级
---* clientLv    界面升的等级
---* scripLv    脚本加的等级
---* equipLv    装备加的等级
---@param actor table
---@param qiId number
---@param maxLv number
---@param clientLv number
---@param scripLv number
---@param equipLv number
function clientupqigongsuccess(actor, qiId, maxLv, clientLv, scripLv, equipLv) end;

---货币改变时触发
---* actor    玩家对象ID
---* moneyID    货币道具表ID
---* lastCount    改变前数量
---@param actor table
---@param moneyID number
---@param lastCount number
function moneychange(actor, moneyID, lastCount) end;

---跳转地图（随机坐标）
---* actor    玩家对象
---* mapID    地图ID
---@param actor table
---@param mapID string
function map(actor, mapID) end;

---获取玩家宝宝列表
---* actor    玩家对象
---@param actor table
---@return table    宝宝列表
function getslaveid(actor) end;

---检查字符串是否在当前文本中
---* file    路径
---* str    文本
---@param file string
---@param str string
---@return boolean    是否在当前文本中
function checktextlist(file, str) end;

---加入门派前触发
---* actor    玩家对象ID
---* guildId    门派ID
---* guildName    门派名称
---@param actor table
---@param guildId string
---@param guildName string
---@return boolean    是否允许加入
function guildaddmember(actor, guildId, guildName) end;

---目标从仇恨列表中删除
---* actor    玩家id
---* target    目标id
---@param actor number
---@param target number
function deltargetlist(actor, target) end;

---阅读邮件触发
---* actor    玩家对象ID
---* mailid    
---* mailtype    自定义类型
---* itemJson    提取物品的json
---@param actor table
---@param mailid any
---@param mailtype number
---@param itemJson number
function readmail(actor, mailid, mailtype, itemJson) end;

---提取邮件触发
---* actor    玩家对象ID
---* mailid    
---* mailtype    
---* json    json内容:Count,Index,Bind
---@param actor table
---@param mailid any
---@param mailtype any
---@param json string
function getmailitem(actor, mailid, mailtype, json) end;

---创建队伍
---* actor    玩家对象
---@param actor table
function creategroup(actor) end;

---获取自定义变量
---* str    格式： "type_varKey_varName" </br>type：变量类型</br>varKey：变量主键</br>varName：变量名称
---@param str string
---@return string    变量值
function getcustvar(str) end;

---获取成员列表
---* auctionKey    拍卖会key
---@param auctionKey string
---@return table    玩家id
function getauctionuser(auctionKey) end;

---字符串转换成表格
---* str    JSON字符串
---@param str string
---@return table    表格
function json2tbl(str) end;

---获取关联物品信息
---* actor    玩家对象
---* value    参数
---@param actor table
---@param value string
---@return table    信息
function linkitem(actor, value) end;

---获取背包指定类型的物品列表
---* actor    玩家对象
---* itemType    物品类型
---@param actor table
---@param itemType number
---@return table    物品列表
function getbagitembytype(actor, itemType) end;

---删除文本指定内容
---* system    固定为0，不可修改
---* file    路径
---* str    内容
---@param system number
---@param file string
---@param str string
function deltextlist(system, file, str) end;

---获取属性值
---* actor    玩家/怪物/宝宝 对象
---* attrID    属性id AttScore.xls里的属性id
---@param actor table
---@param attrID number
---@return table    属性
function scriptabil(actor, attrID) end;

---点击npc触发
---* actor    玩家对象ID
---* npcid    NPC ID
---@param actor table
---@param npcid number
function clicknpc(actor, npcid) end;

---人物死亡触发
---* actor    玩家对象
---* play    敌方对象
---@param actor table
---@param play table
---@return number    对方id
function die(actor, play) end;

---获取仓库所有物品
---* actor    玩家对象
---@param actor table
---@return table    仓库物品
function getstorageitem(actor) end;

---刷新进行中任务状态
---* play    玩家对象
---* nId    任务ID
---* param1    参数1，用来替换任务内容里的%s
---* param2    参数2，用来替换任务内容里的%s
---* param3    参数3，用来替换任务内容里的%s
---* param4    参数4，用来替换任务内容里的%s
---* param5    参数5，用来替换任务内容里的%s
---* param6    参数6，用来替换任务内容里的%s
---* param7    参数7，用来替换任务内容里的%s
---* param8    参数8，用来替换任务内容里的%s
---* param9    参数9，用来替换任务内容里的%s
---* param10    参数10，用来替换任务内容里的%s
---@param play table
---@param nId number
---@param param1? string
---@param param2? string
---@param param3? string
---@param param4? string
---@param param5? string
---@param param6? string
---@param param7? string
---@param param8? string
---@param param9? string
---@param param10? string
function newchangetask(play, nId, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) end;

---设置杀怪爆率倍数
---* actor    玩家对象
---* drop    倍率（百分比）
---* time    时间（秒）
---@param actor table
---@param drop number
---@param time number
function killmonburstrate(actor, drop, time) end;

---声明自定义变量
---* type    变量类型 (详见说明)
---* varKey    变量主键 (详见说明)
---* varName    变量名
---* isSave    是否保存（0=不保存，1=保存）</br>按需保存，不要所有变量都存
---@param type number
---@param varKey string
---@param varName string
---@param isSave number
function defcustvar(type, varKey, varName, isSave) end;

---指定人物身上掉落装备
---* actor    玩家对象
---* pos    装备位置
---@param actor table
---@param pos number
function humandropuseitem(actor, pos) end;

---技能伤害公式触发
---* actor    玩家对象ID
---* target    目标唯一ID
---* effectid    效果ID
---* skillid    技能ID
---* skilllv    技能等级
---@param actor table
---@param target table
---@param effectid number
---@param skillid number
---@param skilllv number
---@return number    技能效果
function funcname_xxx(actor, target, effectid, skillid, skilllv) end;

---创建门派前触发
---* actor    玩家对象ID
---* guildName    门派名称
---@param actor table
---@param guildName string
function checkbuildguild(actor, guildName) end;

---修改属性值
---* actor    玩家/怪物/宝宝 对象
---* attrID    属性id AttScore.xls里的属性id
---* char    控制符（+ - =）
---* value    属性值
---@param actor table
---@param attrID number
---@param char? string
---@param value? number
function setscriptabilvalue(actor, attrID, char, value) end;

---刷新包裹
---* actor    玩家对象
---@param actor table
function refreshbag(actor) end;

---设置物品绑定状态
---* player    玩家对象
---* where    装备位置
---* bind    物品规则
---@param player table
---@param where number
---@param bind? number
function setitembindstate(player, where, bind) end;

---在地图上创建虚拟体
---* map    地图id
---* x    x坐标
---* y    y坐标
---* id    虚拟体ID
---* time    持续时间（0的话按表走里的存活时间）
---* delSignal    虚拟体标记 (用于删除虚拟体)
---* damage    伤害 伤害触发b_xxx
---* host    归属者</BR> 如果不配置归属，那么伤害触发m_xxx
---* target    目标（预留）
---* dir    朝向（开发中） </br>阻挡类虚拟体使用，以自己为中心，按当前朝向住成一个阻挡直线
---@param map string
---@param x number
---@param y number
---@param id number
---@param time number
---@param delSignal number
---@param damage? number
---@param host? table
---@param target? table
---@param dir? table
function mobenvent(map, x, y, id, time, delSignal, damage, host, target, dir) end;

---检测角色是否有该物品
---* actor    玩家对象ID
---* itemMakeIndex    物品唯一id
---@param actor table
---@param itemMakeIndex string
---@return number    0-装备，1-背包, -1-不存在
function hasitem(actor, itemMakeIndex) end;

---获取排序后指定下标主键的值
---* map    table对象
---* index    排序下标
---@param map table
---@param index number
---@return string    值
function getstrvaluebyidx(map, index) end;

---人物属性改变时触发
---* actor    玩家对象ID
---* param    改变的属性id，逗号分割
---@param actor table
---@param param number
function abilchange(actor, param) end;

---修改物品来源信息
---* actor    玩家id
---* pos    装备位置
---* type    类型<br>1：地图<br>2：出处<br>3：角色<br>4：时间 ，格式 "年-月-日-小时:分钟:秒"
---* value    值
---@param actor number
---@param pos number
---@param type number
---@param value number
function setitemfrom(actor, pos, type, value) end;

---界面引导
---* player    玩家对象
---* winIdx    界面ID
---* btnIdx    按钮ID
---* sMsg    显示的内容
---@param player table
---@param winIdx string
---@param btnIdx string
---@param sMsg string
function navigation(player, winIdx, btnIdx, sMsg) end;

---获取所有技能ID
---* actor    玩家对象ID
---* skillid    所有技能ID #分割
---* num    数量
---@param actor table
---@param skillid number
---@param num? number
---@return table    技能ID
function getallskillid(actor, skillid, num) end;

---删除拍卖会
---* auctionKey    拍卖会key
---@param auctionKey string
---@return boolean    true/false
function delauction(auctionKey) end;

---设置人物经验值
---* actor    玩家对象
---* exp    经验值
---@param actor table
---@param exp number
function setexp(actor, exp) end;

---获取角色名称
---* actor    玩家对象ID
---@param actor table
---@return string    角色名称
function username(actor) end;

---自动拾取
---* actor    玩家对象ID
---* access    是否启用(1：启用 0：关闭)
---* range    范围，最大15
---* time    拾取时间间隔，最小500ms
---* count    拾取数量
---@param actor table
---@param access number
---@param range number
---@param time number
---@param count number
function pickupitems(actor, access, range, time, count) end;

---设置攻击模式
---* actor    对象ID
---* mode    模式 </br>0=全体模式</br>1=和平模式</br>... </br>更多模式在 PVPMode表配置
---* time    时间（秒）</br>0=无时间限制
---@param actor table
---@param mode number
---@param time number
function sethumattackmode(actor, mode, time) end;

---客户端操作气功升级前触发
---* actor    玩家对象
---* qiId    气功ID
---* maxLv    总等级
---* clientLv    界面升的等级
---* scripLv    脚本加的等级
---* equipLv    装备加的等级
---@param actor table
---@param qiId number
---@param maxLv number
---@param clientLv number
---@param scripLv number
---@param equipLv number
function clientupqigongbefore(actor, qiId, maxLv, clientLv, scripLv, equipLv) end;

---清空机器人技能池技能
---* actor    机器人ID
---@param actor table
function dummyclearskill(actor) end;

---镶嵌宝石
---* actor    玩家对象
---* equipPos    装备位置
---* holPos    镶嵌孔位(0-19)
---* char    镶嵌取下(+ -)
---* IDX    宝石IDX(装备表cfg_equip.xls里面的宝石IDX,不能是货币ID)
---* value    宝石层数
---* value_fj    宝石附加层数,显示宝石基础属性上的额外值
---@param actor table
---@param equipPos number
---@param holPos number
---@param char string
---@param IDX number
---@param value number
---@param value_fj? number
function setinlay(actor, equipPos, holPos, char, IDX, value, value_fj) end;

---设置人物封号
---* actor    玩家对象
---* value    封号(%s为玩家名字)
---@param actor table
---@param value table
function setranklevelname(actor, value) end;

---获取全身对应宝石镶嵌数量
---* actor    玩家对象
---* IDX    宝石IDX(装备表cfg_equip.xls里面的宝石IDX,不能是货币ID)
---@param actor table
---@param IDX number
---@return number    全身对应宝石镶嵌数量
function getinlaycountbyidx(actor, IDX) end;

---buff信息
---* actor    玩家对象ID
---* buffid    buffid_关键字
---@param actor table
---@param buffid string
---@return string    buff信息
function buffinfo(actor, buffid) end;

---完成任务触发
---* play    玩家对象
---* taskID    任务ID
---@param play table
---@param taskID number
function completetask(play, taskID) end;

---获取排行榜玩家信息
---* str    格式： "id_rank_type" </br>id：排行榜表里的序号</br>rank：名次</br>type：字段类型
---@param str string
---@return string    对应玩家字段信息
function sortinfo(str) end;

---发送屏幕中间大字体信息
---* player    玩家对象
---* frontcolor    前景颜色
---* backcolor    描边颜色(0-255)参数为-1时不开启描边
---* msg    信息内容
---* model    模式 模式: 0发送给自己，1发送所有人物，2发送门派，4发送当前地图，5替换模式，7组队
---* time    显示时间
---* callbackstr    倒计时标签 说明: 设置倒计时标签时可执行自定义脚本功能
---* x    x坐标
---* y    y坐标
---@param player table
---@param frontcolor number
---@param backcolor number
---@param msg string
---@param model number
---@param time number
---@param callbackstr string
---@param x number
---@param y number
function sendcentermsg(player, frontcolor, backcolor, msg, model, time, callbackstr, x, y) end;

---复活人物
---* actor    玩家对象
---@param actor table
function realive(actor) end;

---获取角色性别
---* actor    玩家对象
---@param actor table
---@return number    性别
function gender(actor) end;

---挂机配置
---* play    玩家对象
---* isAuto    0=关闭挂机；1=开启挂机
---@param play table
---@param isAuto number
function autoplaygame(play, isAuto) end;

---修改属性（buff方式修改 非动态属性和动态属性最大值）
---* actor    玩家对象ID
---* buffid    自定义id</br>1.大于10000开始</br>2.不需要先在表里配置 </br>3.不能和buff表中有的重复
---* template    模板id，buff表中配置的模板
---* time    时间 </br>1.填0 使用模板配置的时间</br>2.注意：单位毫秒还是秒 是模板buff配置决定
---* lap    叠加层数，默认1
---* objOwner    施放者id
---* attrtable    属性表 {[1]=200, [4]=20}，属性id=值
---@param actor table
---@param buffid number
---@param template number
---@param time? number
---@param lap? number
---@param objOwner? table
---@param attrtable? table
---@return boolean    是否添加成功
function adddynbuff(actor, buffid, template, time, lap, objOwner, attrtable) end;

---设置NPC商店折扣
---* actor    玩家对象 ，折扣对玩家生效
---* itemId    商品id， store表的id
---* ratio    折扣, 150 代表1.5倍
---@param actor table
---@param itemId number
---@param ratio number
function setnpcshopratio(actor, itemId, ratio) end;

---获取地图对象状态
---* map    地图编号
---* type    角色（1=人物，2=怪物，3=npc）
---* name    名字（*=全部）
---* fliter    过滤脚本刷怪（0=不过滤 1=过滤）
---@param map string
---@param type number
---@param name string
---@param fliter number
---@return table    对象状态
function getmapstate(map, type, name, fliter) end;

---停止移动怪物到指定位置
---* mon    怪物对象ID
---* x    
---* y    
---* moveType    
---@param mon string
---@param x any
---@param y any
---@param moveType any
function movemontoposstop(mon, x, y, moveType) end;

---停止全局定时器
---* system    固定为0，不可修改
---* id    定时器ID
---@param system number
---@param id number
function setofftimerex(system, id) end;

---登录离线人物
---* actor    玩家对象ID
---@param actor str
function loadofflineplayer(actor) end;

---打印脚本总耗时(微秒)
---* play    玩家对象
---* type    1=开始计时；2=结束计时，并打印耗时信息(需要角色游戏权限为10)
---@param play table
---@param type number
function printusetime(play, type) end;

---物品进背包前触发
---* actor    玩家对象ID
---* onlyid    物品唯一id
---* id    物品id
---@param actor table
---@param onlyid string
---@param id number
function beforeaddbag(actor, onlyid, id) end;

---重算属性
---* actor    对象（玩家、怪物、宝宝）
---@param actor table
function recalcabilitys(actor) end;

---全局定时器
---* id    定时器ID
---* tick    执行间隔，毫秒
---* RunTime    执行次数，>0执行完成后，自动移除
---@param id number
---@param tick number
---@param RunTime? number
function setontimerex(id, tick, RunTime) end;

---添加气功
---* actor    玩家对象
---* qiId    气功技能ID
---* qiLv    气功技能等级
---@param actor table
---@param qiId number
---@param qiLv number
function addqigong(actor, qiId, qiLv) end;

---按权重获取分割字符串
---* sMsg    字符串（字符串#权重）
---* param1    0=系统权重随机,有几个字符串就是几份之一；1=按#位权重随机总权重为各项位权重的总和
---* param2    0=返回值都显示#权重数字；1=返回值都不显示#权重数字；2=返回值1显示,返回值2不显示；3=返回值2显示,返回值1不显示
---@param sMsg string
---@param param1 number
---@param param2 number
---@return string, string    param1和param2的结果
function ransjstr(sMsg, param1, param2) end;

---个人定时器
---* play    玩家对象
---* id    定时器ID
---* RunTick    执行间隔，毫秒
---* RunTime    执行次数，>0执行完成后，自动移除
---@param play table
---@param id number
---@param RunTick number
---@param RunTime? number
function setontimer(play, id, RunTick, RunTime) end;

---删除装备所有自定义属性
---* actor    玩家对象
---* pos    装备位置：对应ItemEquipPos表ID ，关联后使用 -1
---* index    分组位置：(0~5)
---@param actor table
---@param pos number
---@param index number
function clearcustomitemabil(actor, pos, index) end;

---设置事件日志
---* objId    路径
---* eventId    属性id AttScore.xls里的属性id
---* str1    字符串参数1</br>替换EventLog表 第1个%s占位符
---* str2    字符串参数2</br>替换EventLog表 第2个%s占位符
---* str3    字符串参数3</br>替换EventLog表 第3个%s占位符
---* ...    
---@param objId table
---@param eventId number
---@param str1 string
---@param str2 string
---@param str3 string
---@param ... any
function seteventlog(objId, eventId, str1, str2, str3, ...) end;

---添加好友前触发
---* actor    对象ID
---* count    好友数量
---@param actor number
---@param count number
function beforeaddfriend(actor, count) end;

---设置角色状态
---* actor    玩家对象
---* mode    模式</br>1=管理员模式 </br>2=无敌模式 </br>3=隐身模式
---* switch    0=关 1=开
---@param actor table
---@param mode number
---@param switch number
function setstate(actor, mode, switch) end;

---添加BUFF
---* actor    玩家对象ID
---* buffid    buffid，100以后
---* time    时间,对应buff表里维护的单位
---* OverLap    叠加层数，默认1
---* objOwner    施放者
---* Abil    属性表 {[1]=200, [4]=20}，属性id=值
---@param actor table
---@param buffid number
---@param time? number
---@param OverLap? number
---@param objOwner? table
---@param Abil? table
---@return boolean    是否添加成功
function addbuff(actor, buffid, time, OverLap, objOwner, Abil) end;

---检测人物是否在指定范围
---* actor    玩家对象ID
---* map    地图id
---* x    x坐标
---* y    y坐标
---* range    范围
---@param actor table
---@param map string
---@param x number
---@param y number
---@param range number
---@return boolean    是否在指定范围之内
function checkhuminrange(actor, map, x, y, range) end;

---增加和修改自定义属性分组名称
---* actor    玩家对象
---* param2    装备位置，对应ItemEquipPos表ID，关联后使用-1
---* param3    分组位置：(0~5;为空默认为0)
---* param4    分组名称：(-1为清空)
---@param actor table
---@param param2 number
---@param param3 number
---@param param4 number
function changecustomitemtext(actor, param2, param3, param4) end;

---打开指定NPC面板
---* play    玩家对象
---* NPCIndex    NPC索引（NPC配置表中的ID）
---* nRange    范围值，在此范围内允许打开
---@param play table
---@param NPCIndex number
---@param nRange number
function opennpcshow(play, NPCIndex, nRange) end;

---自定义临时变量排序
---* str    要排序的变量（格式：字符型：“S$自定义字符”，数字型：“N$自定义字符”）
---* player    玩家筛选（0=所有玩家，1=在线玩家）
---* sort    排序规则（0升序，1降序）
---* range    返回范围（取前几名，空或0取所有）
---@param str string
---@param player number
---@param sort number
---@param range number
---@return table    排序后的表
function sorthumvar(str, player, sort, range) end;

---获取地图对象id列表
---* map    地图编号
---* x    X坐标
---* y    Y坐标
---* range    范围
---* type    0获取全部 </br>1=获取玩家 </br>2=获取宝宝 </br>4=获取怪物 </br>8=同时获取死亡对象 (如1+8= 获取所有玩家，同时获取 活的+死亡的) </br>16=获取NPC </br>32=获取虚拟玩家(机器人)  </br>64=仅获取死亡对象 (如1+64=只获取死亡玩家)</br></br>(8和64属于叠加标识，本身单独用8和64 并不会获取到对象 )</br> (多个规则支持相加)
---@param map string
---@param x number
---@param y number
---@param range number
---@param type number
---@return table    对象id列表
function getmaprangeobjectid(map, x, y, range, type) end;

---获取装备中宝石属性
---* actor    玩家对象
---* equipPos    装备位置
---* holPos    孔位(0-19)
---* type    类型(1：宝石id  2，宝石层数  3 额外属性)
---@param actor table
---@param equipPos number
---@param holPos number
---@param type number
---@return number    属性值
function getinlayinfo(actor, equipPos, holPos, type) end;

---队长将队员踢出队伍
---* actor    玩家对象
---* id    玩家ID
---@param actor table
---@param id string
function deletegroupmember(actor, id) end;

---击飞击退前触发
---* actor    玩家对象ID
---* target    目标唯一ID
---* effectID    技能效果ID
---@param actor table
---@param target table
---@param effectID number
---@return boolean    是否允许释放
function beforepushtaget(actor, target, effectID) end;

---人物脱下任意装备触发
---* actor    玩家对象ID
---* makeindex    唯一ID
---* pos    位置
---* itmename    装备名称
---* itemid    
---@param actor table
---@param makeindex number
---@param pos number
---@param itmename number
---@param itemid any
function takeoffex(actor, makeindex, pos, itmename, itemid) end;

---获取装备的标记值
---* actor    玩家对象
---* value    格式： "PosId_标记ID" </br>posID：ItemEquipPos表中定义的ID</br>标记ID：(0-39)
---@param actor table
---@param value string
---@return string    道具属性
function itematt(actor, value) end;

---同意好友成功触发
---* actor    玩家对象ID
---* actor2    申请人ID
---@param actor table
---@param actor2 table
function addfriendself(actor, actor2) end;

---将给予的物品放到指定位置
---* actor    玩家对象
---* pos    装备位置
---* name    IDX/装备名
---@param actor table
---@param pos number
---@param name string
function giveonitem(actor, pos, name) end;

---上马触发
---* actor    玩家对象ID
---@param actor table
function horseup(actor) end;

---停止挂机触发
---* actor    玩家对象ID
---@param actor table
function stopautoplaygame(actor) end;

---切换上下马状态
---* actor    玩家对象ID
---* mode    1下马 2上马
---@param actor table
---@param mode number
---@return number    0：下马 ，1：上马
function updownhorser(actor, mode) end;

---点击任务触发
---* play    玩家对象
---* taskID    任务ID
---@param play table
---@param taskID number
function clicknewtask(play, taskID) end;

---人物在线改名
---* actor    玩家对象
---* newname    新的名称
---@param actor table
---@param newname string
function changename(actor, newname) end;

---退出队伍前触发
---* actor    玩家对象ID
---@param actor table
---@return boolean    是否允许退出
function exitmygroup(actor) end;

---收回宠物
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
function unrecallpet(actor, petMark) end;

---设置装备中宝石属性
---* actor    玩家对象
---* equipPos    装备位置
---* holPos    孔位(0-19)
---* type    类型(1：宝石id  2，宝石层数  3 额外提升属性值)
---* value    值
---@param actor table
---@param equipPos number
---@param holPos number
---@param type number
---@param value number
function setinlayinfo(actor, equipPos, holPos, type, value) end;

---移动触发
---* actor    玩家对象ID
---@param actor table
function walk(actor) end;

---屏幕播放特效
---* actor    玩家对象
---* type    类型（0=新增 1=删除）
---* id    编号（ID不可重复）
---* effectid    特效ID
---* x    X坐标
---* y    Y坐标
---* speed    速度
---* count    播放次数（0=永久播放）
---* mode    播放模式（0=自己,1=全服）
---@param actor table
---@param type number
---@param id number
---@param effectid string
---@param x number
---@param y number
---@param speed number
---@param count number
---@param mode number
function screffects(actor, type, id, effectid, x, y, speed, count, mode) end;

---通过物品唯一ID删除身上物品
---* play    玩家对象
---* makeindex    物品唯一ID (支持多个一起删除,逗号串联，串联起来的必须同时拥有否则无法删除)
---@param play table
---@param makeindex string
function delbodybymakeindex(play, makeindex) end;

---角色登录时长
---* actor    角色对象
---@param actor table
---@return string    角色的登录时长
function loginlong(actor) end;

---设置BUFF剩余时间
---* actor    玩家对象ID
---* buffid    BUFF的ID
---* operator    操作符，"+" 增加，"-" 减少，"=" 设定具体层数
---* value    值
---@param actor table
---@param buffid number
---@param operator string
---@param value number
function setbufftime(actor, buffid, operator, value) end;

---从文本中获取一组不重行字符串
---* url    路径
---@param url string
---@return string    内容
function getrandomtexts(url) end;

---聊天触发
---* actor    玩家对象ID
---* sMsg    内容
---* chat    聊天频道
---* target    目标ID (私聊时)
---@param actor number
---@param sMsg string
---@param chat number
---@param target number
function triggerchat(actor, sMsg, chat, target) end;

---获取自定义属性 绑定的属性ID，属性值，和绑定的ItemTipsCaption ID
---* param1    玩家对象
---* param2    装备位置_分组_属性位置_xxx:<br>1.装备位置；对应ItemEquipPos表ID ，关联后使用 -1<br>2.分组：(0-5）<br>3.属性位置：(0~9）每个分组可以自定义10个属性<br>4.ID：获取指定属性位置 绑定的属性ID<br>VALUE：获取指定属性位置 绑定的属性值<br>IDEX：获取指定属性位置 绑定的ItemTipsCaption ID
---@param param1 table
---@param param2 string
---@return string    自定义属性信息
function custitemattinfo(param1, param2) end;

---人物修改名字触发
---* actor    玩家对象ID
---* param1    3=名字占用</br>3=名字占用</br>99=名字修改成功</br>
---@param actor table
---@param param1 table
function changenameret(actor, param1) end;

---修改物品基础信息
---* play    玩家对象
---* pos    装备位置
---* attrpos    属性位置 1：持久 2：最大持久 3：叠加数量
---* attrvalue    属性值
---@param play table
---@param pos number
---@param attrpos number
---@param attrvalue number
function changeiteminfo(play, pos, attrpos, attrvalue) end;

---查看别人装备触发
---* actor    玩家对象ID
---@param actor table
function lookhuminfo(actor) end;

---穿套装触发
---* actor    玩家对象
---* id    套装id
---@param actor table
---@param id number
function groupitemon(actor, id) end;

---双击使用道具前触发
---* actor    玩家对象
---* itemid    物品ID
---* itemmakeid    物品唯一ID
---* num    数量
---* curdura    物品当前持久
---* maxdura    物品最大持久
---@param actor table
---@param itemid table
---@param itemmakeid string
---@param num table
---@param curdura table
---@param maxdura table
---@return boolean    是否允许使用
function beforeeatitem(actor, itemid, itemmakeid, num, curdura, maxdura) end;

---修改变量
---* actor    个人变量 ，填玩家id  </br>系统变量 ，填0
---* varName    变量名
---* varValue    变量值
---@param actor table
---@param varName string
---@param varValue string/integer
function sethumvar(actor, varName, varValue) end;

---删除属性组
---* actor    玩家对象
---* id    组ID
---@param actor table
---@param id number
function delattlist(actor, id) end;

---获取地图范围内虚拟体对象
---* mapid    地图ID
---* X    
---* Y    
---* range    范围
---@param mapid number
---@param X any
---@param Y any
---@param range number
---@return table    虚拟体对象
function getmaprangeeventmon(mapid, X, Y, range) end;

---获取装备中宝石IDX
---* actor    玩家对象
---* equipPos_holPos    装备位置_孔位(0-19)
---@param actor table
---@param equipPos_holPos string
---@return number    宝石IDX
function socketitem(actor, equipPos_holPos) end;

---脱套装触发
---* actor    玩家对象
---* id    套装id
---@param actor table
---@param id number
function groupitemoff(actor, id) end;

---检测人物状态
---* actor    玩家对象ID
---* id    状态id
---@param actor table
---@param id number
---@return boolean    是否满足条件
function checkstate(actor, id) end;

---获取宠物忠诚度
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
---@return number    宠物忠诚度值
function getpetloylty(actor, petMark) end;

---修理身上全部装备 (废弃接口)
---* actor    玩家对象
---@param actor table
function repairall(actor) end;

---修改门派成员职位
---* id    门派ID
---* actor    玩家ID
---* param    职位ID，0是帮主
---@param id number
---@param actor number
---@param param number
function guildsetrank(id, actor, param) end;

---获取对象唯一UID(合区不变)
---* actor    玩家/怪物/宝宝 对象
---@param actor table
---@return string    角色的唯一UID
function userid(actor) end;

---发送视野内广播消息
---* actor    玩家对象
---* msgid    消息ID
---* param1    参数1
---* param2    参数2
---* param3    参数3
---* sMsg    消息体
---@param actor table
---@param msgid number
---@param param1 number
---@param param2 number
---@param param3 number
---@param sMsg string
function sendrefmsg(actor, msgid, param1, param2, param3, sMsg) end;

---未提供说明：settargetinfo
---* actor    对象（玩家、怪物、宝宝、npc、虚拟体）
---* strParam    参数
---* param    参数2
---@param actor table
---@param strParam string
---@param param number
function settargetinfo(actor, strParam, param) end;

---获取刷怪表的剩余刷新时间
---* map    地图id
---* name    怪物名（"*"表示全部）
---* param    要存入的变量名
---@param map string
---@param name string
---@param param number
---@return string    怪物名字#刷怪表X坐标#刷怪表Y坐标#剩余刷新时间#刷怪表ID ，多个怪物|分割
function getmongentime(map, name, param) end;

---创建队伍触发
---* actor    玩家对象ID
---* roleName    玩家名字
---@param actor table
---@param roleName string
function groupcreate(actor, roleName) end;

---机器人寻路到当前地图坐标
---* actor    机器人ID
---* x    x
---* y    y
---@param actor table
---@param x number
---@param y number
function dummygotoxy(actor, x, y) end;

---获取背包已开启格子数量
---* actor    玩家对象
---@param actor table
---@return number    背包格子数量
function advbagsize(actor) end;

---检测背包物品数量
---* actor    玩家对象
---* strname    物品名/idx（道具名#数量#绑定规则，“&”链接多个物品）
---@param actor? table
---@param strname? string
---@return boolean    是否满足数量
function checkitem(actor, strname) end;

---主屏幕弹出公告
---* player    玩家对象
---* frontcolor    前景颜色
---* backcolor    描边颜色(0-255)参数为-1时不开启描边
---* msg    信息内容
---* model    模式 模式:0=发送给自己 1=发送所有人物 2=发送门派 3=发送当前地图 4= 组队
---* time    时间（秒）
---@param player table
---@param frontcolor number
---@param backcolor number
---@param msg string
---@param model number
---@param time number
function sendmsgnew(player, frontcolor, backcolor, msg, model, time) end;

---删除人员
---* auctionKey    拍卖会key
---* playerId    玩家id
---@param auctionKey string
---@param playerId number
---@return boolean    true/false
function delauctionuser(auctionKey, playerId) end;

---获取开服天数
---@return number    获取开服天数
function kfday() end;

---任务置顶显示
---* play    玩家对象
---* nId    任务ID
---@param play table
---@param nId number
function tasktopshow(play, nId) end;

---获取动态地图连接坐标
---* connectName    连接名称
---* mapID    地图ID
---@param connectName string
---@param mapID string
---@return table    连接信息
function delmapgate(connectName, mapID) end;

---根据角色名字获取角色唯一ID
---* name    玩家名
---@param name string
---@return number    角色唯一ID, 不存在为0
function uniqueid(name) end;

---设置宠物状态
---* actor    玩家对象
---* petMark    宠物标识
---* state    宝宝状态 1-跟随 2-跟随主人攻击，3-自由攻击，4-休息
---@param actor table
---@param petMark string
---@param state string
function setpetrelax(actor, petMark, state) end;

---移除碰撞检测
---* actor    玩家/怪物/宝宝 对象
---* distance    距离
---@param actor number
---@param distance number
function removecrashcheck(actor, distance) end;

---离开队伍
---* actor    玩家对象
---@param actor table
function exitgroup(actor) end;

---脚本删除单个气功
---* actor    玩家对象
---* qiLd    气功ID
---@param actor table
---@param qiLd number
function delqigong(actor, qiLd) end;

---脚本删除全部气功
---* actor    玩家对象
---@param actor table
function clearqigong(actor) end;

---调整等级
---* actor    玩家对象
---* char    控制符（+ - =）
---* level    等级数值
---@param actor table
---@param char string
---@param level number
function changelevel(actor, char, level) end;

---获取背包指定类型的道具数量
---* actor    玩家对象ID
---* itemType    物品类型
---@param actor table
---@param itemType number
---@return number    数量
function itemtypecnt(actor, itemType) end;

---设置机器人攻击目标
---* actor    机器人ID
---* target    指定攻击目标id
---* distance    距离
---@param actor table
---@param target number
---@param distance table
function settarget(actor, target, distance) end;

---播放飘血/飘字效果
---* player    玩家对象
---* id    飘血调用ID（DamageNumber表）
---* num    数值
---* effid    特效ID
---* role    飘血对象，不填默认自己
---* target    播放对象，不填默认广播全部，填写后只广播给播放对象和飘血对象
---@param player table
---@param id number
---@param num number
---@param effid number
---@param role table
---@param target table
function sendattackeffectnum(player, id, num, effid, role, target) end;

---获取分线人数
---* actor    玩家对象
---* mapId    地图ID
---@param actor table
---@param mapId number
function getmaplinehumcnt(actor, mapId) end;

---获取服务器在线人数
---@return number    服务器在线人数
function usercount() end;

---脚本更新气功等级
---* actor    玩家对象
---* qiGongId    气功ID
---* qiGongLv    等级值
---* char    操作符（+-=）
---* type    修改类型（0，升级等级，1 脚本等级）
---@param actor table
---@param qiGongId number
---@param qiGongLv number
---@param char number
---@param type number
function updateqigong(actor, qiGongId, qiGongLv, char, type) end;

---buff变化时触发
---* actor    玩家对象
---* buffid    buffid
---* bufftype    buff组
---* lis    触发类型
---* actorid    施法者id
---@param actor table
---@param buffid number
---@param bufftype number
---@param lis number
---@param actorid number
function buffchange(actor, buffid, bufftype, lis, actorid) end;

---获取属性值（buff方式）
---* actor    玩家对象ID
---* attrID    属性id</br>
---@param actor table
---@param attrID number
---@return number    buff修改的属性值
function buffabil(actor, attrID) end;

---返回宠物装备列表
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
---@return table    返回该位置的宠物装备列表
function getpetitemlist(actor, petMark) end;

---获取宝宝触发
---* actor    玩家对象
---@param actor table
---@return number    宝宝ID
function slavebb(actor) end;

---立即杀死角色
---* killerActor    玩家对象ID(或者怪物对象ID)
---* isDrop    0=不掉落；1=掉落
---* targetID    
---* hide    
---@param killerActor table
---@param isDrop number
---@param targetID any
---@param hide any
function kill(killerActor, isDrop, targetID, hide) end;

---通过装备位置刷新物品信息到前端
---* actor    玩家信息
---* pos    装备位置 ，关联后位置使用-1
---@param actor number
---@param pos string
function updateitemtoclient(actor, pos) end;

---目标添加碰撞体
---* actor    玩家/怪物/宝宝 对象
---* distance    距离
---@param actor number
---@param distance number
function addcrash(actor, distance) end;

---修改宠物忠诚度
---* actor    玩家对象
---* petMark    宠物标识
---* opt    操作符号“+”,”-“,”=“
---* value    忠诚度值
---@param actor table
---@param petMark string
---@param opt string
---@param value string
function changepetloylty(actor, petMark, opt, value) end;

---获取门派信息
---* param    拼接字符串：id_参数2，参数3视参数2情况填写
---@param param string
---@return string    信息
function getguildinfo(param) end;

---商城购买前触发
---* actor    玩家对象
---* param    store.xls表中RequestID列配置ID
---@param actor table
---@param param number
function canbuyshopitem(actor, param) end;

---向拍卖会添加道具
---* auctionKey    拍卖会key
---* itemIdx    道具idx
---* quantity    数量
---* currencyType    货币类型
---* duration    持续时间
---* basePrice    底价
---* buyoutPrice    一口价
---* minBidIncrease    最低加价
---* source    来源
---@param auctionKey string
---@param itemIdx number
---@param quantity number
---@param currencyType number
---@param duration number
---@param basePrice number
---@param buyoutPrice number
---@param minBidIncrease number
---@param source string
---@return string    拍卖道具key
function addauctionitem(auctionKey, itemIdx, quantity, currencyType, duration, basePrice, buyoutPrice, minBidIncrease, source) end;

---离开队伍时触发
---* actor    退组玩家对象ID
---@param actor table
function leavegroup(actor) end;

---进入连接点前触发
---* actor    玩家对象ID
---* pointID    连接点ID
---@param actor table
---@param pointID number
---@return boolean    是否允许进入
function enterroute(actor, pointID) end;

---创建镜像地图触发
---* actor    玩家对象
---* id    镜像地图编号
---@param actor table
---@param id number
function g_mirrormapcreate(actor, id) end;

---打开NPC商店
---* actor    玩家对象
---* type    打开类型  0=全部 1=买 2=卖
---* buyGroup    买分组 对应StoreGroup表分组id
---* sellGroup    卖分组 对应Item表Price中的分组
---* shopName    商店名字 </br>不填默认名称：商店
---@param actor table
---@param type number
---@param buyGroup number
---@param sellGroup number
---@param shopName string
function opennpcshop(actor, type, buyGroup, sellGroup, shopName) end;

---拉取客户端充值接口
---* actor    操作对象
---* money    金额
---* type    充值方式：</BR>1-支付宝，</BR>2-花呗，</BR>3-微信
---* moneyId    货币ID
---* productId    产品ID
---@param actor table
---@param money number
---@param type number
---@param moneyId number
---@param productId number
function pullpay(actor, money, type, moneyId, productId) end;

---获取文本中行数内容及所在行数
---* system    固定为0，不可修改
---* file    路径
---* hang    规则（-1=随机行，大于-1=指定行）
---@param system number
---@param file string
---@param hang string
---@return string/int    文本中行数内容及所在行数
function getlinetext(system, file, hang) end;

---检测目标对象的距离
---* actor    玩家/怪物/宝宝 对象
---* target    玩家/怪物/宝宝 对象
---* distance    距离
---@param actor number
---@param target number
---@param distance number
---@return boolean    是否小于等于检测的距离
function checkdis(actor, target, distance) end;

---移动怪物到指定位置
---* mon    怪物对象ID
---* x    当前地图X坐标
---* y    当前地图Y坐标
---* moveType    类型(0=瞬移，1=走)
---@param mon string
---@param x number
---@param y number
---@param moveType string
function movemontopos(mon, x, y, moveType) end;

---添加地图定时器
---* mapID    地图ID
---* timerid    定时器id（1-5）
---* time    时间间隔（秒）
---* func    @标签函数名
---* param    传递参数 (QF触发中 参数1下发)
---@param mapID string
---@param timerid number
---@param time number
---@param func string
---@param param? table
function setenvirontimer(mapID, timerid, time, func, param) end;

---怪物掉落物品(杀死怪物触发)
---* monster    怪物对象
---* itemid    道具(名称或ID)#数量
---@param monster table
---@param itemid string
function addmondrop(monster, itemid) end;

---客户端操仓库存取物品触发
---* actor    玩家对象
---* itemidx    物品唯一ID
---* itemid    物品ID
---* tab    仓库页签
---@param actor table
---@param itemidx table
---@param itemid table
---@param tab number
function clientstorageitem(actor, itemidx, itemid, tab) end;

---删除道具
---* auctionKey    拍卖会key
---* itemKey    道具key
---@param auctionKey string
---@param itemKey string
---@return boolean    true/false
function delauctionitem(auctionKey, itemKey) end;

---检测当前名字是否存在
---* actor    玩家对象
---* name    名称
---@param actor table
---@param name string
---@return boolean    是否存在
function ishavename(actor, name) end;

---关联仓库物品
---* actor    玩家对象
---* itemID    物品唯一ID
---@param actor table
---@param itemID string
function linkstorageitem(actor, itemID) end;

---获取宠物指定装备位装备唯一ID
---* actor    玩家对象
---* petMark    宠物标识
---* itemPos    装备位置(0-9)
---@param actor table
---@param petMark string
---@param itemPos number
---@return string    获取宠物指定装备位装备唯一ID
function getpetitem(actor, petMark, itemPos) end;

---删除仓库物品
---* actor    玩家对象
---* item    makeindex或idx
---@param actor table
---@param item string
function delstorageitem(actor, item) end;

---播放音乐声音
---* play    玩家对象
---* index    播放文件的索引
---* times    循环播放次数
---* flag    播放模式：0.播放给自己；1.播放给全服；2.播放给同一地图；4.播放给同屏人物
---@param play table
---@param index number
---@param times number
---@param flag number
function playsound(play, index, times, flag) end;

---释放技能效果
---* actor    对象ID
---* effectid    effectid
---* x    x坐标
---* y    y坐标
---* target    目标对象
---@param actor table
---@param effectid string
---@param x string
---@param y number
---@param target table
function launcheffect(actor, effectid, x, y, target) end;

---移除个人定时器
---* play    玩家对象
---* id    定时器ID
---@param play table
---@param id number
function setofftimer(play, id) end;

---怪物死亡触发
---* mon    怪物唯一ID
---* target    目标对象ID（玩家、宝宝等）
---@param mon table
---@param target table
---@return number    对方id
function m_die(mon, target) end;

---在指定位置优先打指定打怪
---* player    玩家对象
---* map    地图
---* X    X坐标
---* Y    Y坐标
---* range    范围
---* MonIdx    优先攻击的怪物名（支持多个怪物名称，怪物名称中间用
---@param player table
---@param map string
---@param X number
---@param Y number
---@param range number
---@param MonIdx string
function killmobappoint(player, map, X, Y, range, MonIdx) end;

---角色等级
---* actor    角色对象
---@param actor table
---@return number    角色的等级
function level(actor) end;

---设置对象攻击标记值
---* actor    
---* key    
---* value    值
---* type    
---@param actor any
---@param key any
---@param value number
---@param type any
function attackmode(actor, key, value, type) end;

---设置对象攻击标记值
---* actor    对象ID
---* key    标记key
---* value    值
---* type    设置类型：</br>0=攻击列表标记</br>1=友善列表标记
---@param actor table
---@param key number
---@param value number
---@param type number
function attackmode(actor, key, value, type) end;

---邀请玩家加入队伍
---* actor    玩家对象
---* id    玩家id
---@param actor table
---@param id number
function invitegroupmember(actor, id) end;

---技能效果后触发
---* actor    玩家对象ID
---* effectID    技能效果ID
---* targetID    目标ID，没有为-1
---@param actor table
---@param effectID number
---@param targetID number
function oneffecttrigered(actor, effectID, targetID) end;

---获取拍卖会列表
---@return table    拍卖会key#名称#开始时间#结束时间#已经开始
function getauction() end;

---命令刷怪
---* map    地图编号
---* x    X坐标（0=随机坐标）
---* y    Y坐标（0=随机坐标）
---* range    范围
---* mon    怪物名称（支持#配置别名，怪物名称#别名）
---* num    数量
---* dir    怪物朝向(-1：随机方向)
---* buff    buffID
---* func    自定义触发函数名，格式：@xxx </br>全局触发 qf中需要g_xxx使用</br></br>支持#拼接传参，格式：@xxx#param </br>函数触发参数：</br>param1：全局对象 0</br>param2：怪物唯一ID</br>param3：传递的参数
---@param map string
---@param x number
---@param y number
---@param range number
---@param mon string
---@param num number
---@param dir number
---@param buff number
---@param func string
function mongenex(map, x, y, range, mon, num, dir, buff, func) end;

---设置BUFF堆叠层数
---* actor    玩家对象ID
---* buffid    BUFF的ID
---* operator    操作符，"+" 增加，"-" 减少，"=" 设定具体层数
---* count    BUFF层数，不能超出表中最大层数
---* resetTime    是否重置BUFF时间，1=重置，0=不重置
---@param actor table
---@param buffid number
---@param operator string
---@param count number
---@param resetTime? number
function setbuffoverlap(actor, buffid, operator, count, resetTime) end;

---移动端复制内容
---* string    文本内容
---@param string string
---@return string    复制内容
function mircopy(string) end;

---召唤宠物
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
function recallpet(actor, petMark) end;

---人物升级触发
---* actor    玩家对象ID
---@param actor table
function playlevelup(actor) end;

---获取对象攻击列表标记值
---* actor    对象ID
---* key    标记key
---@param actor table
---@param key number
---@return number    标记值
function attacktargetvalue(actor, key) end;

---获取所有气功
---* actor    玩家对象ID
---* type    空或1 获取总等级</br>2=获取学习的等级</br>3=获取脚本加的等级</br>4=获取装备加的等级
---@param actor table
---@param type number
---@return table    {id=lv}
function getallqigong(actor, type) end;

---设置玩家战斗力（对应后台功能）
---* actor    actorID
---* value    值
---@param actor table
---@param value number
function setfightpower(actor, value) end;

---获取门派成员列表
---* id    门派唯一ID（targetinfo获取）
---@param id number
---@return table    获取门派成员唯一id列表
function getguildmemberlist(id) end;

---设置门派等级经验
---* guild    门派ID
---* char    操作符(+/-/=)
---* value    操作值
---* actor    玩家对象，通知指定玩家刷新前端信息
---@param guild string
---@param char number
---@param value? string
---@param actor? string
function setguildexp(guild, char, value, actor) end;

---拉黑玩家触发
---* actor    玩家对象
---@param actor table
function addblacksuccess(actor) end;

---自定义数据
---* actor    actorID
---* ID    数据ID
---* value    值
---@param actor table
---@param ID number
---@param value string
function setrefdata(actor, ID, value) end;

---将指定范围目标集中在一起（暂时移除）
---* maxRange    最大范围
---* minRange    最小范围
---* level    等级
---* target    对象（0=怪物,1=玩家）
---* perf    表现<br>0=怪物漂移到人物身边<br>1=怪物瞬移到目前人物坐标<br>2=怪物瞬移到目前人物面前
---* mode    模式（0=无限制,1=不吸有归属的怪物）
---@param maxRange number
---@param minRange number
---@param level number
---@param target number
---@param perf number
---@param mode number
function monmove(maxRange, minRange, level, target, perf, mode) end;

---技能结束触发
---* actor    玩家对象ID
---* skillID    技能ID
---@param actor table
---@param skillID number
function onskillend(actor, skillID) end;

---写入文本内容
---* system    固定为0，不可修改
---* path    文件路径
---* str    写入文本
---* line    写入行（不填默认写入第0行）
---@param system number
---@param path string
---@param str string
---@param line number
function addtextlist(system, path, str, line) end;

---设置自定义属性显示
---* actor    玩家对象
---* itemPos    装备位置，对应ItemEquipPos表ID，关联后使用-1
---* group    分组位置：(0~5;为空默认为0)
---* attrPos    属性位置：(0~9)每个分组可以自定义10个属性
---* captionId    ItemTipsCaption ID：绑定自定义属性表ItemTipsCaption中ID
---* pos    显示位置 </br> 如果一行有多个属性,这里位置就写同一行
---@param actor table
---@param itemPos number
---@param group number
---@param attrPos number
---@param captionId number
---@param pos string
function changecustomitemcaption(actor, itemPos, group, attrPos, captionId, pos) end;

---敏感词检测
---* strings    检测的内容
---* param    存入的变量名(将返回内容中包含的敏感字存入变量)
---@param strings string
---@param param string
function exisitssensitiveword(strings, param) end;

---获取地图对象数量
---* map    地图编号
---* x    X坐标（*=全部）
---* y    Y坐标（*=全部）
---* range    范围（*=全部）
---* type    角色（1=人物，2=怪物，3=npc）
---* name    怪物Name/Idx（*=全部）
---@param map string
---@param x number
---@param y number
---@param range number
---@param type number
---@param name string
---@return number    数量
function getmap(map, x, y, range, type, name) end;

---摆摊购买触发
---* actor    玩家对象
---* idx    物品id
---* makeIndex    物品唯一id
---* moneyId    货币id
---* price    单价
---* num    数量
---* seller    上架人id
---@param actor table
---@param idx number
---@param makeIndex number
---@param moneyId number
---@param price number
---@param num number
---@param seller number
function stallbuyitem(actor, idx, makeIndex, moneyId, price, num, seller) end;

---显示倒计时信息提示
---* player    玩家对象
---* msg    信息内容
---* time    时间（秒）
---* color    文字颜色
---* changeMapDel    换地图是否删除(0不删除 1删除)
---* callbackFunc    回调函数字符串
---* x    x坐标
---@param player table
---@param msg string
---@param time number
---@param color number
---@param changeMapDel number
---@param callbackFunc string
---@param x number
function senddelaymsg(player, msg, time, color, changeMapDel, callbackFunc, x) end;

---批量增加属性组
---* actor    玩家对象
---* id    组ID（自定义ID不可重复）
---* char    操作符（+,-,=）
---* attr    属性值(attID#值&attID#值&attID#值)
---@param actor table
---@param id number
---@param char string
---@param attr string
function addattlist(actor, id, char, attr) end;

---人物穿戴任意装备触发
---* actor    玩家对象ID
---* makeindex    唯一ID
---* pos    位置
---* itmename    装备名称
---* itemid    装备id
---@param actor table
---@param makeindex number
---@param pos number
---@param itmename number
---@param itemid number
function takeonex(actor, makeindex, pos, itmename, itemid) end;

---召唤宝宝
---* actor    玩家对象
---* name    怪物名称 ，Monster.xls中的怪物
---* X    
---* Y    
---* count    count
---* buff    出生BUFF ，格式：id#id#id
---@param actor table
---@param name string
---@param X any
---@param Y any
---@param count number
---@param buff string
---@return number    返回bb唯一ID
function recallmob(actor, name, X, Y, count, buff) end;

---镜像地图到期触发
---* actor    玩家对象
---* id    镜像地图编号
---@param actor table
---@param id number
function g_mirrormapend(actor, id) end;

---获取物品来源信息
---* actor    玩家id
---* pos    装备位置
---* type    类型<br>1：地图<br>2：出处<br>3：角色<br>4：时间 ，格式 "年-月-日-小时:分钟:秒"
---* value    
---@param actor number
---@param pos number
---@param type number
---@param value any
function getitemfrom(actor, pos, type, value) end;

---角色离线时间
---* actor    角色对象
---@param actor table
---@return string    角色的离线时间
function offlinedays(actor) end;

---人物小退触发
---* actor    玩家对象ID
---@param actor table
function playreconnection(actor) end;

---跳转标签函数
---* player    玩家对象
---* funcName    标签函数(@XX)，可以传参数（在函数最后加"#param"，其中#是格式符号，param是你要传的参数）
---* time    延迟时间(毫秒)
---* model    触发模式：0或空=默认个人跳转；1=小组成员触发；2=门派成员触发；3=当前地图的人物触发；4=以自己坐标为中心指定范围人物触发
---* range    触发模式=3时填写范围
---@param player table
---@param funcName string
---@param time number
---@param model number
---@param range? number
function gotolabel(player, funcName, time, model, range) end;

---检测地图相同怪物数量
---* map    地图id
---* name    怪物名
---* opt    操作符，”+,-,=”
---* num    数量
---@param map string
---@param name string
---@param opt string
---@param num number
---@return boolean    是否满足条件
function checkmapsamemoncount(map, name, opt, num) end;

---获取邮件数量
---* actor    
---@param actor any
function querymailstate(actor) end;

---设置称号显示
---* actor    玩家对象ID
---* pos    称号位置(0-9)
---* iconId    称号id ，对应TitleIcon.xls表中id
---@param actor table
---@param pos number
---@param iconId number
function seticonid(actor, pos, iconId) end;

---回到最近经过的城市安全区
---* actor    玩家对象
---@param actor table
function gohome(actor) end;

---重置怪物刷新计时器
---* map    地图名
---* x    x
---* y    y
---* monster    怪物id
---@param map string
---@param x number
---@param y number
---@param monster number
function resetmongentick(map, x, y, monster) end;

---根据背包物品序号获取物品数据
---* player    玩家对象
---* itemIndex    背包物品序号_字段名字
---@param player table
---@param itemIndex string
---@return table    物品数据
function bagiteminfo(player, itemIndex) end;

---获取动态属性当前值
---* actor    玩家/怪物/宝宝 对象
---* attrID    属性ID AttScore.xls里的属性Idx
---@param actor table
---@param attrID number
---@return number    属性值
function currabil(actor, attrID) end;

---获取队员列表
---* player    玩家对象
---@param player table
---@return table    队员列表
function getgroupmembers(player) end;

---获取道具列表
---* auctionKey    拍卖会key
---@param auctionKey string
---@return table    拍卖会key#道具key#道具idx#道具名称#数量#开始时间#结束时间#底价#一口价#最低加价#当前价格#当前人
function getauctionitem(auctionKey) end;

---增加动态地图连接命令
---* connectName    连接名称(为了区别其他连接)
---* mapID    地图ID
---* x    x
---* y    y
---* range    范围
---* toMapID    到达地图ID
---* toX    去往x
---* toY    去往y
---* limitTime    有效时间秒(时间到了自动删除该连接,该参数为空时不限时间)
---@param connectName string
---@param mapID string
---@param x number
---@param y number
---@param range number
---@param toMapID string
---@param toX number
---@param toY number
---@param limitTime? number
function addmapgate(connectName, mapID, x, y, range, toMapID, toX, toY, limitTime) end;

---商城购买触发
---* actor    玩家对象
---* id    物品id
---* name    物品名称
---* price    物品单价
---* num    物品数量
---@param actor table
---@param id number
---@param name number
---@param price number
---@param num number
function buyshopitem(actor, id, name, price, num) end;

---添加碰撞检测
---* actor    玩家/怪物/宝宝 对象
---* distance    距离
---* funcName    触发函数，格式：“@” + “函数名”
---@param actor number
---@param distance number
---@param funcName? string
function addcrashcheck(actor, distance, funcName) end;

---获取对象当前朝向
---* actor    玩家/怪物/宝宝 对象
---@param actor table
---@return string    对象的当前朝向0-360
function userid(actor) end;

---检测镜像地图是否存在
---* MapId    地图ID
---@param MapId string
---@return boolean    是否存在
function checkmirrormap(MapId) end;

---获取自定义属性标题
---* param1    玩家对象
---* param2    装备位置_分组_TITLE:<br>1.装备位置；对应ItemEquipPos表ID ，关联后使用 -1<br>2.分组：(0-5）<br>3.TITLE：获取分组标题内容
---@param param1 table
---@param param2 string
---@return string    自定义属性标题
function custitemattgroupinfo(param1, param2) end;

---获取所有技能
---* actor    玩家对象ID
---@param actor table
---@return table    所有技能id
function getallskillid(actor) end;

---修改角色外观model
---* actor    玩家对象ID
---* size    0：衣服<br>2：武器，特指右手武器<br>3：翅膀<br>4：发型<br>5：坐骑
---* appear    外观值 （0表示清除）
---@param actor table
---@param size number
---@param appear number
function changeappear(actor, size, appear) end;

---添加镜像地图
---* oldMap    原地图ID ，指的是mapinfo中MapId
---* newMap    新地图ID
---* newName    新地图名
---* time    有效时间(秒)
---* backMap    回城地图(有效时间结束后，传回去的地图)
---* miniMapID    小地图编号（预留，暂时无效）
---* posmX    返回地图的X坐标
---* posmY    返回地图的Y坐标
---@param oldMap string
---@param newMap string
---@param newName string
---@param time number
---@param backMap string
---@param miniMapID number
---@param posmX number
---@param posmY number
---@return boolean    是否创建成功
function addmirrormap(oldMap, newMap, newName, time, backMap, miniMapID, posmX, posmY) end;

---设置邮件物品 邮件附件
---* actor    玩家UserId，如果是玩家名，需要在前面加# 如:#张三
---* item    物品名称
---* count    数量
---* bind    绑定标记 </br>标记值参考物品规则
---@param actor table
---@param item table
---@param count number
---@param bind number
function mailgive(actor, item, count, bind) end;

---检测个人标识变量
---* actor    玩家对象ID
---* flags    索引（1-800）
---* value    值  0或1
---@param actor table
---@param flags number
---@param value number
---@return boolean    是否满足条件
function check(actor, flags, value) end;

---修改装备的附加属性值
---* actor    玩家
---* equipPosID    装备位置；对应ItemEquipPos表ID ，支持关联后 -1
---* flagID    位置；(0-29)
---* attrID    
---* char    控制符（+ - =）
---* value    值
---@param actor table
---@param equipPosID number
---@param flagID number
---@param attrID any
---@param char string
---@param value number
function changeitemaddvalueex(actor, equipPosID, flagID, attrID, char, value) end;

---条件判断
---* actor    玩家对象
---* param    条件ID，Condition.xls中配置条件
---@param actor table
---@param param number
---@return boolean    条件是否成立
function condition(actor, param) end;

---设置技能剩余冷却时间
---* actor    玩家对象
---* skillid    skillid
---* param    运算符（+-=）
---* ms    毫秒
---@param actor table
---@param skillid number
---@param param string
---@param ms number
function restskillcd(actor, skillid, param, ms) end;

---修改动态属性当前值
---* actor    玩家/怪物/宝宝 对象
---* attrID    属性id AttScore.xls里的属性id
---* char    控制符（+ - =）
---* value    属性值
---@param actor table
---@param attrID number
---@param char? string
---@param value? number
function changeabil(actor, attrID, char, value) end;

---buff触发血量改变时
---* actor    玩家对象ID
---* buffID    buffID
---* buffGroup    buffGroup
---* hp    hp
---* buffHost    释放者对象
---@param actor table
---@param buffID number
---@param buffGroup number
---@param hp number
---@param buffHost number
function bufftriggerhpchange(actor, buffID, buffGroup, hp, buffHost) end;

---获取角色IP地址
---* actor    角色对象
---@param actor table
---@return string    角色的IP地址
function ipaddr(actor) end;

---设置技能等级
---* actor    玩家对象ID
---* skillID    技能ID
---* level    技能等级
---@param actor table
---@param skillID string
---@param level string
function chgskilllv(actor, skillID, level) end;

---怪物掉落任意物品前触发
---* itemIDX    物品唯一id
---* targetID    掉落对象的id
---* x    x
---* y    y
---* itemID    物品id
---@param itemIDX string
---@param targetID string
---@param x string
---@param y string
---@param itemID string
function mondropitemex(itemIDX, targetID, x, y, itemID) end;

---引擎启动时
function startup() end;

---目标增加到仇恨列表
---* actor    玩家id
---* target    目标id
---@param actor number
---@param target number
function addtargetlist(actor, target) end;

---检测穿戴道具
---* actor    玩家对象ID
---* strname    物品ID/物品名 #数量
---@param actor table
---@param strname string
---@return boolean    是否满足条件
function checkitemw(actor, strname) end;

---下马触发
---* actor    玩家对象ID
---@param actor table
function horsedown(actor) end;

---编辑门派公告前触发
---* actor    玩家对象ID
---@param actor table
---@return boolean    是否允许编辑
function updateguildnotice(actor) end;

---玩家捡取任意物品后触发
---* actor    玩家对象ID
---* itemidx    道具唯一id
---* itemindex    道具表id
---@param actor table
---@param itemidx string
---@param itemindex number
function pickupitemex(actor, itemidx, itemindex) end;

---设置当前攻飘血/飘字ID
---* player    玩家对象
---* id    飘血调用ID（DamageNumber表）
---@param player table
---@param id number
function setattackeffid(player, id) end;

---删除宠物
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
function delpet(actor, petMark) end;

---新建任务
---* play    玩家对象
---* nId    任务ID
---* param1    参数1，用来替换任务内容里的%s
---* param2    参数2，用来替换任务内容里的%s
---* param3    参数3，用来替换任务内容里的%s
---* param4    参数4，用来替换任务内容里的%s
---* param5    参数5，用来替换任务内容里的%s
---* param6    参数6，用来替换任务内容里的%s
---* param7    参数7，用来替换任务内容里的%s
---* param8    参数8，用来替换任务内容里的%s
---* param9    参数9，用来替换任务内容里的%s
---* param10    参数10，用来替换任务内容里的%s
---@param play table
---@param nId number
---@param param1? string
---@param param2? string
---@param param3? string
---@param param4? string
---@param param5? string
---@param param6? string
---@param param7? string
---@param param8? string
---@param param9? string
---@param param10? string
function newpicktask(play, nId, param1, param2, param3, param4, param5, param6, param7, param8, param9, param10) end;

---获取宝宝唯一id
---* actor    玩家对象
---* num    宝宝序号（第几个）
---@param actor table
---@param num number
---@return number    宝宝唯一id
function slaveid(actor, num) end;

---地图范围内限制骑乘触发
---* actor    玩家对象ID
---@param actor table
function nohorsearea(actor) end;

---获取货币数量
---* actor    玩家对象ID
---* id    货币ID
---@param actor table
---@param id number
---@return number    货币数量
function money(actor, id) end;

---获取全身自定义属性的值
---* param1    玩家对象
---* param2    分组_属性ID<br>1.分组：(0-5）<br>2.属性ID：AttScore属性表里的ID
---@param param1 table
---@param param2 string
---@return string    全身自定义属性的值
function custitemattidallvalue(param1, param2) end;

---开始挂机触发
---* actor    玩家对象ID
---@param actor table
function startautoplaygame(actor) end;

---获取邮件数量
---* p1    未读邮件数量
---* p2    总邮件数量
---* p3    未读附件邮件数量
---@param p1 number
---@param p2 number
---@param p3 number
function querymailsatatecall(p1, p2, p3) end;

---修改技能CD冷却时间
---* actor    玩家对象ID
---* skillid    技能id
---* char    操作符(+/-/=)
---* time    时间（毫秒)
---@param actor table
---@param skillid number
---@param char string
---@param time number
function chgskillcd(actor, skillid, char, time) end;

---开启拍卖会
---* name    拍卖会名称
---* startTime    0=立即开始，>0 延迟n秒开始
---* duration    0=不结束，>0 n秒后结束
---* players    玩家id，支持多个，用#串联代表本场拍卖会的参会人员，为空则不限制
---@param name string
---@param startTime number
---@param duration number
---@param players? string
---@return string    拍卖会key
function addauction(name, startTime, duration, players) end;

---根据ID获取NPC对象唯一ID
---* npcID    npcID
---@param npcID number
---@return number    npc唯一id
function npcuniqueid(npcID) end;

---获取文本内容总行数
---* file    路径
---@param file string
---@return number    行数
function gettextcount(file) end;

---获取对象友善列表标记值
---* actor    对象ID
---* key    标记key
---@param actor table
---@param key number
---@return number    标记值
function attackfriendvalue(actor, key) end;

---踢出队伍前触发
---* actor    队长玩家对象ID
---* targetId    被踢玩家ID
---@param actor table
---@param targetId string
function groupdelmember(actor, targetId) end;

---双击使用物品触发
---* actor    玩家对象
---* itemid    物品ID
---* makeIndex    物品唯一ID
---* useNum    使用数量
---* param1    物品当前持久
---* param2    物品最大持久
---@param actor table
---@param itemid table
---@param makeIndex table
---@param useNum number
---@param param1 number
---@param param2 number
---@return boolean    是否允许本次使用
function stdmodefunc(actor, itemid, makeIndex, useNum, param1, param2) end;

---设置自定义玩家数据（字符串格式）
---* actor    玩家对象ID
---* value    值
---@param actor table
---@param value string
function setplayercustdata(actor, value) end;

---获取全部门派ID
---@return table    门派id
function getallguildid() end;

---竞拍触发
---* actor    玩家ID
---* auctionKey    拍卖会key
---* itemKey    道具key
---* price    竞拍价格
---@param actor table
---@param auctionKey string
---@param itemKey string
---@param price number
function doauction(actor, auctionKey, itemKey, price) end;

---获取队长ID
---* player    玩家对象
---@param player table
---@return table    队长ID
function groupmasterid(player) end;

---获取仓库扩展格子数量
---* actor    玩家对象
---@param actor table
---@return number    仓库扩展格子数量
function storagesize(actor) end;

---飞地图（指定坐标）
---* actor    玩家对象
---* mapID    地图ID
---* nX    X坐标
---* nY    Y坐标
---* nRange    范围
---@param actor table
---@param mapID string
---@param nX number
---@param nY number
---@param nRange number
function mapmove(actor, mapID, nX, nY, nRange) end;

---气功修炼成功触发
---* actor    玩家对象
---* qiId    气功ID
---* maxlv    
---* clientLv    界面升的等级
---* scripLv    脚本加的等级
---* equipLv    装备加的等级
---@param actor table
---@param qiId number
---@param maxlv any
---@param clientLv number
---@param scripLv number
---@param equipLv number
function qigongupdate(actor, qiId, maxlv, clientLv, scripLv, equipLv) end;

---屏幕震动
---* player    玩家对象
---* type    模式(0~4)：0.仅自己；1.在线所有人；2屏幕范围内人物；3.当前地图上所有人；4.指定地图上所有人
---* level    震级(1~3)
---* num    次数
---* mapid    地图ID(模式等于4时，需要该参数)
---@param player table
---@param type number
---@param level number
---@param num number
---@param mapid? number
function scenevibration(player, type, level, num, mapid) end;

---加入门派触发
---* actor    玩家对象ID
---* guildId    门派ID
---* guildName    门派名称
---@param actor table
---@param guildId table
---@param guildName string
function guildaddmemberafter(actor, guildId, guildName) end;

---获取身上所有buffID
---* actor    玩家对象ID
---@param actor table
---@return table    buffID
function getallbuffid(actor) end;

---判断对象是否为玩家
---* actor    玩家/怪物/宝宝 对象
---@param actor table
---@return boolean    是否为玩家
function isplayer(actor) end;

---发送邮件通知
---* actor    玩家UserId，如果是玩家名，需要在前面加# 如:#张三
---@param actor table
function sendmailnew(actor) end;

---加入队伍
---* actor    玩家id
---* teamLeader    队长id
---* param    0=申请加入， 1=强制加入
---@param actor number
---@param teamLeader number
---@param param number
function joingroup(actor, teamLeader, param) end;

---脱下装备进入背包前触发
---* actor    玩家对象ID
---@param actor table
function takeoffexchange(actor) end;

---键值对排序
---* map    排序对象
---@param map table
---@return table    表格
function json2tbl(map) end;

---通过物品ID直接穿装备到身上
---* actor    玩家对象
---* itemId    物品ID
---* pos    装备位置
---@param actor table
---@param itemId number
---@param pos number
function newbodyitem(actor, itemId, pos) end;

---获取属性（buff方式修改的 非动态属性和动态属性最大值）
---* actor    玩家对象ID
---* attrID    属性id</br>
---@param actor table
---@param attrID number
---@return number    buff修改的属性值
function buffabil(actor, attrID) end;

---设置个人标识变量
---* actor    玩家对象ID
---* flags    索引（1-800）
---* value    值  0或1
---@param actor table
---@param flags number
---@param value number
---@return boolean    是否满足条件
function set(actor, flags, value) end;

---修改装备的标记值
---* actor    玩家
---* equipPosID    装备位置；对应ItemEquipPos表ID ，支持关联后 -1
---* flagID    标记ID；(0-39)
---* char    控制符（+ - =）
---* value    值
---@param actor table
---@param equipPosID number
---@param flagID number
---@param char string
---@param value number
function changeitemaddvalue(actor, equipPosID, flagID, char, value) end;

---设置机器人模式
---* actor    机器人ID
---* module    模式<br>0=待机状态<br>1=自动战斗<br>2=跟随人物移动<br>3=跟随人物移动(支持指定攻击)
---* param    跟随人物的id（参数2为“2”时生效）
---@param actor table
---@param module number
---@param param? table
function dummysetstate(actor, module, param) end;

---检测所在地图当前区域类型
---* actor    玩家对象
---* typeid    1=安全区，3=禁止骑乘区
---@param actor table
---@param typeid number
---@return boolean    是否
function checkarea(actor, typeid) end;

---点击小地图怪物NPC列表触发
---* actor    玩家对象
---* mapid    地图编号
---* x    X坐标
---* y    Y坐标
---@param actor table
---@param mapid string
---@param x number
---@param y number
function minimapcall(actor, mapid, x, y) end;

---通过标识获取宠物对象id
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
---@return number    宠物唯一id
function getpetidx(actor, petMark) end;

---人物自定义经验触发
---* actor    玩家对象ID
---* monId    怪物对象ID
---* exp    经验值
---@param actor table
---@param monId table
---@param exp number
---@return boolean    return false 终止当前获得经验
function custcalexp(actor, monId, exp) end;

---修改属性值（buff方式）
---* actor    玩家/怪物/宝宝 对象
---* buffID    自定义id</br>1.大于10000开始</br>2.不需要先在表里配置
---* attrID    属性id AttScore.xls里的属性id
---* char    控制符（+ - =）
---* value    属性值
---* time    时间 （秒） </br>0或空为在线一直有效
---@param actor table
---@param buffID number
---@param attrID number
---@param char? string
---@param value? number
---@param time? number
function setbuffabil(actor, buffID, attrID, char, value, time) end;

---建立临时NPC
---* actor    玩家对象
---* name    NPC名字
---* map    地图编号
---* x    坐标X(-1时随机坐标)
---* y    坐标Y(-1时随机坐标)
---* id    形象id
---* dir    方向
---* script    脚本名
---* ismapname    脚本文件是否要加上地图名称
---* idx    idx (预留)
---* flag    执行标签
---@param actor table
---@param name string
---@param map? string
---@param x? number
---@param y? number
---@param id? number
---@param dir? number
---@param script? string
---@param ismapname? number
---@param idx? number
---@param flag? string
function createnpc(actor, name, map, x, y, id, dir, script, ismapname, idx, flag) end;

---离开场景地图时触发
---* actor    玩家对象ID
---* mapid    目标地图ID
---@param actor table
---@param mapid string
function leavemap(actor, mapid) end;

---设置玩家跟随
---* actor    玩家ID
---* targetid    跟随目标ID ，0=取消跟随
---* distance    拉回距离（超过距离后会拉回）</br> 注意!!不能超过视野距离
---@param actor table
---@param targetid number
---@param distance number
function setfollowplayer(actor, targetid, distance) end;

---设置装备自定义属性
---* actor    玩家对象
---* itemPos    装备位置，对应ItemEquipPos表ID，关联后使用-1
---* group    分组位置：(0~5;为空默认为0)
---* attrPos    属性位置：(0~9)每个分组可以自定义10个属性
---* attrID    属性ID：绑定AttScore属性表里的ID
---* attrValue    属性值
---@param actor table
---@param itemPos number
---@param group number
---@param attrPos number
---@param attrID number
---@param attrValue number
function changecustomitemabil(actor, itemPos, group, attrPos, attrID, attrValue) end;

---发送自定义颜色的文字信息
---* player    玩家对象
---* fontcolor    字体颜色(0-255)
---* backcolor    背景颜色(0-255) 未实际使用
---* msg    信息内容
---* model    模式 0发送给自己，1发送所有人物，2发送门派，3发送当前地图，4组队, 5世界
---@param player table
---@param fontcolor number
---@param backcolor number
---@param msg string
---@param model number
function sendnoticemsg(player, fontcolor, backcolor, msg, model) end;

---根据怪物ID获取怪物模板数据
---* id    ID_关键字
---@param id string
---@return string    对应值
function moninfo(id) end;

---技能前触发
---* actor    玩家对象ID
---* target    目标唯一ID
---* skillID    技能ID
---* skillLV    技能等级
---@param actor table
---@param target table
---@param skillID number
---@param skillLV number
---@return boolean    是否允许释放
function onskillbegin(actor, target, skillID, skillLV) end;

---创建宠物
---* actor    玩家对象
---* id    怪物Idx ，Monster.xls中的怪物
---@param actor table
---@param id number
---@return string    唯一标识 (不是对象id)
function addpet(actor, id) end;

---在地图上放置物品
---* mapID    地图ID
---* x    x
---* y    y
---* range    物品放置范围
---* name    物品名
---* counttime    数量、时间
---* condition    捡取条件（0：所有人都不可以立即拾取，等到时间才行、1：所有人都可以立即拾取（支持自动拾取））
---* superposition    叠加物品是否叠加（0=不叠加；1=叠加）
---@param mapID string
---@param x number
---@param y number
---@param range number
---@param name string
---@param counttime string
---@param condition number
---@param superposition number
function throwitem(mapID, x, y, range, name, counttime, condition, superposition) end;

---发送屏幕滚动信息
---* player    玩家对象
---* model    发送模式(0发送给自己,1发送给所有人物，2发送门派，3发送当前地图，4发送组队)
---* fontcolor    字体颜色(0-255)
---* outline    描边颜色(0-255)参数为-1时不开启描边
---* y    y坐标
---* num    滚动次数
---* msg    信息内容
---@param player table
---@param model number
---@param fontcolor number
---@param outline number
---@param y number
---@param num number
---@param msg string
function sendmovemsg(player, model, fontcolor, outline, y, num, msg) end;

---关联背包物品
---* actor    玩家对象
---* makeid    唯一ID
---@param actor table
---@param makeid number
function linkitembymakeindex(actor, makeid) end;

---删除文本指定行内容
---* system    固定为0，不可修改
---* file    路径
---* hang    行数
---* type    是否留空(0=不留空行，1=保留空行
---@param system number
---@param file string
---@param hang number
---@param type number
function dellinetext(system, file, hang, type) end;

---人物死亡装备掉落前触发
---* actor    玩家对象ID
---* itempos    装备位置
---* itemid    装备ID
---@param actor table
---@param itempos number
---@param itemid number
---@return boolean    是否允许掉落
function checkdropuseitems(actor, itempos, itemid) end;

---获取地图范围内组队成员数量
---* groupId    组队ID
---* mapId    地图ID
---* x    X坐标
---* y    Y坐标
---* range    范围
---@param groupId number
---@param mapId number
---@param x number
---@param y number
---@param range number
function getmaprangegroupmember(groupId, mapId, x, y, range) end;

---获取物品/装备表中其他字段参数信息
---* actor    玩家对象
---* sMsg    idx_获取字段名称
---@param actor table
---@param sMsg string
---@return string    字段值
function fieldvalue(actor, sMsg) end;

---释放技能
---* actor    玩家对象
---* skillid    skillid
---* skilllv    skill等级
---* boMust    是否忽略buff中的禁止释放技能，立即释放
---* x    x
---* y    y
---* targetid    目标ID
---* action    是否显示施法动作：0-不显示，1-显示
---@param actor table
---@param skillid number
---@param skilllv number
---@param boMust boolean
---@param x number
---@param y number
---@param targetid number
---@param action number
function castskill(actor, skillid, skilllv, boMust, x, y, targetid, action) end;

---遍历所有在线玩家
---@return table    玩家列表
function getplaylist() end;

---设置角色性别
---* actor    玩家对象
---* sex    性别（0=男,1=女）
---@param actor table
---@param sex number
function changegender(actor, sex) end;

---获取buff自定义字符串值
---* actor    玩家对象
---* buffid    BUFFID
---@param actor table
---@param buffid number
---@return string    字符串值
function getbuffcustdata(actor, buffid) end;

---物品进背包触发
---* actor    玩家对象ID
---* makeindex    物品唯一ID
---* itemid    物品ID
---* count    物品获得数量
---@param actor table
---@param makeindex table
---@param itemid table
---@param count number
function addbag(actor, makeindex, itemid, count) end;

---寻路到指定坐标
---* actor    玩家对象
---* x    x坐标
---* y    y坐标
---* mapid    地图id
---* breakAutoFight    不打断当前自动战斗状态（0=打断，1=不打断）
---@param actor table
---@param x number
---@param y number
---@param mapid string
---@param breakAutoFight boolean
function gotonow(actor, x, y, mapid, breakAutoFight) end;

---玩家捡取任意物品前触发
---* actor    玩家对象ID
---* itemID    物品ID
---@param actor table
---@param itemID number
function pickupitemfrontex(actor, itemID) end;

---玩家扔掉任意物品后触发
---* actor    玩家对象ID
---* itemID    物品ID
---* itemName    物品名字
---@param actor table
---@param itemID number
---@param itemName string
function dropitemex(actor, itemID, itemName) end;

---获取/设置镜像地图剩余时间
---* MapId    地图ID
---* time    设置地图有效时间
---@param MapId string
---@param time? number
---@return number    地图有效时间
function mirrormaptime(MapId, time) end;

---获取机器人技能池技能
---* actor    机器人ID
---@param actor table
---@return table    技能池
function dummyskillpool(actor) end;

---获取组队信息
---* info    组队id_参数类型
---@param info string
---@return string    信息
function groupinfo(info) end;

---批量使用叠加消耗类型物品(只支持叠加物品)
---* player    玩家对象
---* name    道具名称
---* count    数量
---@param player table
---@param name string
---@param count number
function eatitem(player, name, count) end;

---目标移除碰撞体
---* actor    玩家/怪物/宝宝 对象
---* distance    距离
---@param actor number
---@param distance number
function removecrash(actor, distance) end;

---设置货币数量
---* actor    玩家对象ID
---* id    货币ID
---* char    控制符（+ - =）
---* num    货币数量
---@param actor table
---@param id number
---@param char string
---@param num string
function changemoney(actor, id, char, num) end;

---邀请加入门派前触发
---* actor    玩家对象ID
---* guildId    门派id
---* guildName    门派名称
---* targetId    被邀请对象id
---@param actor table
---@param guildId number
---@param guildName string
---@param targetId string
function inivitguild(actor, guildId, guildName, targetId) end;

---发送聊天框固顶信息
---* player    玩家对象
---* model    发送模式(0发送给所有人,1发送给自己)
---* fontcolor    字体颜色(0-255)
---* backcolor    背景颜色(0-255)
---* time    时间（秒）
---* msg    信息内容
---@param player table
---@param model number
---@param fontcolor number
---@param backcolor number
---@param time number
---@param msg string
function sendtopchatboardmsg(player, model, fontcolor, backcolor, time, msg) end;

---修改宝宝名字
---* actor    玩家对象
---* uid    宝宝唯一id
---* newName    新名字
---* param    0=显示主人名,1=不显示
---@param actor table
---@param uid number
---@param newName string
---@param param number
function changeslavename(actor, uid, newName, param) end;

---设置虚拟体参数
---* mapID    地图id
---* virtualObjID    虚拟物体id
---* operationType    操作类型 1:设置虚拟物体时间
---* param1    操作类型为1时：运算符（+-=）
---* param2    操作类型为1时：重置时间，=为重置为当前时间+N毫秒
---@param mapID string
---@param virtualObjID number
---@param operationType number
---@param param1 string
---@param param2 number
function setmobenventinfo(mapID, virtualObjID, operationType, param1, param2) end;

---获取全部队伍ID
---* param    保存到变量param
---@param param table
---@return table    全部队伍ID
function getallgroupid(param) end;

---技能施法速度
---* player    玩家对象
---* skill    技能ID
---* opt    操作符号“+”,”-“,”=“
---* speed    施法速度万分比
---@param player table
---@param skill number
---@param opt string
---@param speed number
function chgskillspeed(player, skill, opt, speed) end;

---获取装备对应宝石镶嵌数量
---* actor    玩家对象
---* equipPos_IDX    装备位置_宝石IDX<br>(装备表cfg_equip.xls里面的宝石IDX,不能是货币ID)
---@param actor table
---@param equipPos_IDX stringr
---@return number    装备对应宝石镶嵌数量
function getinlaycntbyidx(actor, equipPos_IDX) end;

---通过物品唯一id删除物品
---* actor    玩家对象
---* makeindex    物品唯一ID，逗号(,)串联
---* num    叠加物品扣除数量，不填此参数，默认全部扣除
---@param actor table
---@param makeindex string
---@param num? number
---@return boolean    是否扣除成功
function delitembymakeindex(actor, makeindex, num) end;

---设置角色职业
---* actor    玩家对象
---* job    职业ID
---@param actor table
---@param job number
function changejob(actor, job) end;

---设置仓库扩展格子数
---* actor    玩家对象
---* opt    操作符：+、-、=
---* value    数量（最大240）
---@param actor table
---@param opt string
---@param value number
function changestorage(actor, opt, value) end;

---删除动态地图连接命令
---* connectName    连接名称
---* mapID    地图ID
---@param connectName string
---@param mapID string
function delmapgate(connectName, mapID) end;

---删除机器人技能池技能
---* actor    机器人ID
---* skillID    技能ID
---@param actor table
---@param skillID number
function dummydelskill(actor, skillID) end;

---检测地图定时器
---* mapID    地图ID
---* timerid    定时器id（1-5）
---* time    
---* func    
---@param mapID string
---@param timerid number
---@param time any
---@param func any
---@return boolean    是否有该定时器
function checkenvirtimer(mapID, timerid, time, func) end;

---删除任务触发
---* play    玩家对象
---* taskID    任务ID
---@param play table
---@param taskID number
function deletetask(play, taskID) end;

---清理地图上物品
---* actor    玩家对象
---* map    地图编号
---* x    X坐标（*=全部）
---* y    Y坐标（*=全部）
---* range    范围（*=全部）
---* name    物品名（*=全部）
---@param actor table
---@param map string
---@param x number
---@param y number
---@param range number
---@param name string
function clearitemmap(actor, map, x, y, range, name) end;

---设置地图杀怪经验倍数
---* play    玩家对象
---* MapId    地图id (*为所有地图)
---* much    倍率（万分比）
---* time    时间（秒）
---@param play table
---@param MapId string
---@param much number
---@param time number
function mapkillmonexprate(play, MapId, much, time) end;

---表格转换成字符串
---* tbl    表格
---@param tbl table
---@return string    JSON字符串
function tbl2json(tbl) end;

---客户端显示提示框
---* actor    玩家信息
---* str    提示信息
---* strFunc1    确定触发参数1
---* strFunc2    确定触发参数2
---@param actor number
---@param str string
---@param strFunc1 string
---@param strFunc2 string
function messagebox(actor, str, strFunc1, strFunc2) end;

---获取角色职业
---* actor    玩家对象
---@param actor table
---@return number    职业ID
function job(actor) end;

---客户端操作气功修炼失败触发
---* actor    玩家对象
---* qiId    气功ID
---* maxlv    
---* clientLv    界面升的等级
---* scripLv    脚本加的等级
---* equipLv    装备加的等级
---@param actor table
---@param qiId number
---@param maxlv any
---@param clientLv number
---@param scripLv number
---@param equipLv number
function clientupqigongfailed(actor, qiId, maxlv, clientLv, scripLv, equipLv) end;

---设置足迹
---* actor    玩家对象
---* effectID    特效ID
---@param actor table
---@param effectID number
function setmoveeff(actor, effectID) end;

---接取任务触发
---* play    玩家对象
---* taskID    任务ID
---@param play table
---@param taskID number
function picktask(play, taskID) end;

---删除镜像地图
---* MapId    地图ID
---@param MapId string
function delmirrormap(MapId) end;

---复活宠物
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
function realivepet(actor, petMark) end;

---穿戴装备
---* actor    玩家对象
---* type    0:通过装备名字或ID穿戴<br>1:通过装备唯一ID穿戴
---* name    type=1(装备ID或装备名字)<br>type=2(装备唯一ID)
---* pos    装备位
---@param actor table
---@param type number
---@param name number
---@param pos number
function takeon(actor, type, name, pos) end;

---获取好友列表
---* actor    玩家对象ID
---@param actor table
---@return table    好友表
function getallfriendid(actor) end;

---操作自定义变量
---* type    变量类型
---* varKey    变量主键
---* varName    变量名
---* value    值
---@param type number
---@param varKey string
---@param varName string
---@param value string
function sefcustvar(type, varKey, varName, value) end;

---宠物脱下装备
---* actor    
---* petMark    宠物标识
---* itemPos    装备位置(0-9)
---@param actor any
---@param petMark string
---@param itemPos number
function pettakeoff(actor, petMark, itemPos) end;

---设置门派成员贡献值
---* guild    门派ID
---* actor    玩家对象ID
---* char    操作符(+/-/=)
---* value    操作值
---@param guild string
---@param actor? string
---@param char number
---@param value? string
function setguildmemberexp(guild, actor, char, value) end;

---获取背包未开启的格子数量
---* actor    玩家对象
---@param actor table
---@return number    未开启的格子数
function extbagcloseitemcount(actor) end;

---角色登录时间
---* actor    角色对象
---@param actor table
---@return string    角色的登录时间
function logintime(actor) end;

---气功重置后触发
---* actor    玩家对象
---* id    气功ID
---* lv    气功升级等级
---@param actor table
---@param id number
---@param lv number
function resetqigong(actor, id, lv) end;

---掌门踢出门派成员前触发
---* actor    玩家对象ID
---* target    被踢玩家ID
---@param actor table
---@param target table
---@return boolean    是否允许踢出
function guildchiefdelmember(actor, target) end;

---强制掉线/返回角色
---* actor    
---@param actor any
function kick(actor) end;

---获取技能信息
---* actor    玩家对象ID
---* skillid    技能ID
---* type    获取类型: 0:等级; 3:CD冷却; 4:原始技能CD; 5:获取角色技能剩余冷却时间; 6:是否已学习（0：未学习，1：已学习）
---@param actor table
---@param skillid number
---@param type number
---@return number    对应值
function getmagicinfo(actor, skillid, type) end;

---将物品唯一ID转换成道具表里对应的IDX物品
---* actor    玩家对象
---* makeid    唯一ID
---* idx    道具（IDX/道具名）
---@param actor table
---@param makeid number
---@param idx number
function changeitemindex(actor, makeid, idx) end;

---返回宠物状态
---* actor    玩家对象
---* petMark    宠物标识
---@param actor table
---@param petMark string
---@return number    返回状态值 0=收回状态 1=召唤状态 2=死亡
function getpetstatus(actor, petMark) end;

---删除技能
---* actor    玩家对象ID
---* skillid    技能ID
---@param actor table
---@param skillid number
function delskill(actor, skillid) end;

---游戏面板调用
---* actor    玩家对象
---* winIDX    面板ID
---* wState    1= 打开面板重复点按钮不会关闭,除非主动点关闭按钮;(一般做任务配合新手引导用到) 2=关闭当前面板
---@param actor table
---@param winIDX number
---@param wState number
function openhyperlink(actor, winIDX, wState) end;

---设置物品剩余限时时间 位置 时间（秒）
---* actor    玩家id
---* pos    装备位置
---* time    时间
---@param actor number
---@param pos number
---@param time number
function setitemcutdowntime(actor, pos, time) end;

---每天第一次登录触发
---* actor    玩家对象ID
---@param actor table
function setday(actor) end;

---脱下装备
---* actor    玩家对象
---* pos    装备位
---@param actor table
---@param pos number
function takeoff(actor, pos) end;

---停止打killmobappoint指定的怪物
---* player    玩家对象
---@param player table
function stopautoattack(player) end;

---获取仇恨列表
---* actor    玩家id
---@param actor number
---@return table    仇恨列表
function gettargetlist(actor) end;

---将离线挂机角色踢下线
---* actor    玩家对象
---* mapID    地图编号（*=全部）
---* level    玩家等级（*=全部）
---* num    数量（*=全部）
---@param actor table
---@param mapID string
---@param level number
---@param num number
function tdummy(actor, mapID, level, num) end;

---?删除好友成功触发
---* actor    玩家对象ID
---* actor2    被删除人ID
---@param actor table
---@param actor2 table
function delfriendself(actor, actor2) end;

---商城显示触发(商城物品是否满足指定条件显示功能)
---* actor    玩家对象
---* param    store.xls表中CondisId列配置ID
---@param actor table
---@param param number
function canshowshopitem(actor, param) end;

---设置物品/宝石强化层数
---* actor    玩家对象
---* equipPos    装备位置，支持makeIndex关联后用-1位操作
---* char    控制符（+ - =）
---* value    层数
---@param actor table
---@param equipPos number
---@param char number
---@param value string
---@return number    属性值
function setuseritemstar(actor, equipPos, char, value) end;

---设置属性转换
---* actor    玩家/怪物/宝宝 对象
---* attrId    
---* convAttrId    转换到属性id
---* ratio    转换比例万分比
---@param actor table
---@param attrId any
---@param convAttrId number
---@param ratio number
function setattrconv(actor, attrId, convAttrId, ratio) end;

---游戏中打开网页
---* actor    玩家对象
---* url    网址
---@param actor table
---@param url string
function openwebsite(actor, url) end;

---全服玩家提问触发
---* func    触发函数名，格式：@xxx
---@param func? table
function sendquestmsg(func) end;

---扣除物品
---* play    玩家对象
---* itemData    物品名#数量#绑定规则 （可&串联）
---* ignoreJP    0=优先收走绑定 1=优先收走非绑道具（当没有物品规则时）
---@param play table
---@param itemData string
---@param ignoreJP? number
---@return boolean    成功返回true，失败返回false
function takeitem(play, itemData, ignoreJP) end;

---设置对象相关信息
---* actor    对象（玩家、怪物、宝宝、npc、虚拟体）
---* strParam    参数1
---* param    参数2
---@param actor table
---@param strParam string
---@param param number
function settargetinfo(actor, strParam, param) end;

---设置背包格子数量
---* actor    玩家对象
---* char    操作符(+,-,=)
---* num    格子数量（最小48，最大200）
---@param actor table
---@param char string
---@param num number
function setbagcell(actor, char, num) end;

---刷新任务触发
---* play    玩家对象
---* taskID    任务ID
---@param play table
---@param taskID number
function changetask(play, taskID) end;

---人物自定义杀怪奖励计算触发
---* actor    玩家对象ID
---* monsterId    怪物对象ID
---* monsterIdx    怪物IDX
---* exp    怪物表经验值
---* liLian    怪物表历练值
---* gold    怪物表银两，随机后的
---@param actor table
---@param monsterId table
---@param monsterIdx number
---@param exp number
---@param liLian number
---@param gold number
function custcalcgain(actor, monsterId, monsterIdx, exp, liLian, gold) end;

---玩家登录触发
---* actor    玩家对象ID
---@param actor table
function login(actor) end;

---脱下任意装备前触发
---* actor    玩家对象ID
---* itemid    物品ID
---* pos    位置
---@param actor table
---@param itemid table
---@param pos table
function takeoffbeforeex(actor, itemid, pos) end;

---保存自定义临时变量
---* actor    玩家对象
---* str    要保存的变量（格式：字符型：“S$自定义字符”，数字型：“N$自定义字符”）
---@param actor table
---@param str string
function savehumvar(actor, str) end;

---清空文本
---* system    固定为0，不可修改
---* file    路径
---@param system number
---@param file string
function cleartextlist(system, file) end;

---创建文本
---* path    文件路径
---@param path string
function createfile(path) end;

---删除任务
---* play    玩家对象
---* nId    任务ID
---@param play table
---@param nId number
function newdeletetask(play, nId) end;

---指定技能替换
---* actor    玩家对象ID
---* skillId    被替换技能ID
---* newSkillId    指定技能ID
---* time    时间(秒)
---* count    时间内 替换次数
---@param actor table
---@param skillId number
---@param newSkillId number
---@param time number
---@param count number
---@return table    {id=lv}
function scriptspellskill(actor, skillId, newSkillId, time, count) end;

---退出门派触发
---* actor    玩家对象ID
---@param actor table
function guilddelmember(actor) end;

---删除虚拟体
---* map    地图id
---* delSignal    虚拟体标记 (用于删除虚拟体)
---@param map string
---@param delSignal number
function delenvent(map, delSignal) end;

---屏幕任意坐标发送公告信息
---* player    玩家对象
---* model    消息类型
---* msg    信息内容
---* frontcolor    前景颜色
---* backcolor    描边颜色(0-255)参数为-1时不开启描边
---* x    x坐标
---* y    y坐标
---@param player table
---@param model number
---@param msg string
---@param frontcolor number
---@param backcolor number
---@param x number
---@param y number
function sendcustommsg(player, model, msg, frontcolor, backcolor, x, y) end;

---玩家仍掉任意物品前触发
---* actor    玩家对象ID
---* itemID    物品ID
---@param actor table
---@param itemID number
function dropitemfrontex(actor, itemID) end;

---获取属性位置(0-29)绑定的属性ID或值
---* actor    玩家对象
---* str    获取属性ID格式： "装备位置&#95;属性位置&#95;获取类型" </br>
---@param actor table
---@param str string
---@return string    取属性位置(0-29)绑定的属性ID
function itemattex(actor, str) end;

---创建门派
---* actor    玩家对象
---* name    门派名字
---* notice    门派公告
---* sysobj    门派名字（actor=0, 按系统对象创建时需填写）
---@param actor table
---@param name string
---@param notice string
---@param sysobj string
function addguild(actor, name, notice, sysobj) end;

---设置自定义玩家数据（JSON格式）
---* actor    玩家对象ID
---* key    键
---* value    值
---@param actor table
---@param key? string
---@param value string
function setplayercustjosndata(actor, key, value) end;

---宠物穿戴装备
---* actor    玩家对象
---* petMark    宠物标识
---* itemPos    装备位置(0-9)
---* makeIndex    道具唯一id
---@param actor table
---@param petMark string
---@param itemPos string
---@param makeIndex string
function pettakeon(actor, petMark, itemPos, makeIndex) end;

---删除宝石
---* actor    玩家对象
---* pos    装备位置
---@param actor table
---@param pos number
function clearinlay(actor, pos) end;

---创建机器人
---* mapID    地图ID
---* name    名称
---* nX    X坐标
---* nY    Y坐标
---* actor    要复制为机器人的对象id
---@param mapID string
---@param name string
---@param nX number
---@param nY number
---@param actor number
---@return obj    机器人对象id
function createdummyobj(mapID, name, nX, nY, actor) end;

---摆摊前触发
---* actor    玩家对象
---* idx    物品id
---* makeIndex    物品唯一id
---* moneyId    货币id
---* price    单价
---* num    数量
---@param actor table
---@param idx number
---@param makeIndex number
---@param moneyId number
---@param price number
---@param num number
function canstallitem(actor, idx, makeIndex, moneyId, price, num) end;

---创建队伍前触发
---* actor    玩家对象ID
---@param actor table
---@return boolean    是否允许创建
function startgroup(actor) end;

---检测BUFF
---* actor    玩家对象ID
---* buffid    buffid，100以后
---@param actor table
---@param buffid number
---@return boolean    是否有该buff
function hasbuff(actor, buffid) end;

---获取服务器名字
---* actor    角色对象
---@param actor table
---@return string    获取服务器名字
function servername(actor) end;

---给物品
---* actor    玩家对象
---* item    物品(物品ID或名字)#物品数量#物品规则  ?（可&串联）
---@param actor table
---@param item string
---@return string    物品唯一id
function giveitem(actor, item) end;

---获取背包指定类型的道具格子数
---* actor    玩家对象ID
---* itemType    物品类型
---@param actor table
---@param itemType number
---@return number    数量
function itemtypecell(actor, itemType) end;


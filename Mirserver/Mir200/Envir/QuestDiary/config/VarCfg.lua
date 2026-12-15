VarCfg = {}

---------------------------------------↓↓↓ A变量 ↓↓↓---------------------------------------
-- A0-A999 全局字符变量，引擎重启保存 500个
VarCfg.A_Mirror_Offline_Player            = "A0" -- 副本召唤离线玩家
VarCfg.A_Activity_State                   = "A1"  -- sys_activity表里活动的状态activityId为key state 状态（0未开启1进行中）

-- VarCfg.A_taps_list = "A10"   --勇者榜榜单
VarCfg.A_taps_firstCle                    = "A11" --历练首通玩家记录
VarCfg.A_AllTeamID                        = "A12" --当前全服队伍记录
VarCfg.A_Huanshou_Data                    = "A13" --当前生成的幻兽副本记录
VarCfg.A_ChangeTime                       = "A20" --修改的开服时间戳
VarCfg.A_System_RunWeek                   = "A21" --当前服务器运行周数{week,yearday}

VarCfg.A_EventState                       = "A25"    --活动开启状态
VarCfg.A_MarryRelation                    = "A26"    -- 全局侠侣关系映射
VarCfg.A_MarryIntimacy                    = "A27"    -- 全局侠侣亲密度映射

VarCfg.A_KuaFuFactionWars                 = "A28"    -- 本次势力战数据
VarCfg.A_FactionWars                      = "A33"    -- 本次门派战数据
VarCfg.A_RankReward_SnapData              = "A34"   -- 排行榜昨日定榜快照(JSON，含各榜前三UID/名字)
VarCfg.A_RankReward_SnapDate              = "A35"   -- 排行榜定榜所属日期(yyyymmdd)
VarCfg.A_RareWpnDayYmd                    = "A36"   -- 稀有武器日限日期 yyyymmdd

VarCfg.A_QfsbFirstRecord                  = "A37"   -- 全服首爆记录(JSON: itemid->玩家信息)

VarCfg.A_ZB_MB_BTN_SHOW                  = "A40"   -- 玩家领取直播面板奖励标识
VarCfg.A_BetaReward_Claimed              = "A41"   -- 内测奖励已领账号 JSON {账号=1}


---------------------------------------↓↓↓ G变量 ↓↓↓---------------------------------------
-- G0 - G999 数字型全局变量.重启服务器保存.500个
VarCfg.G_Sys_Upright                      = "G1"    --全服正派人数
VarCfg.G_Sys_evil                         = "G2"    --全服邪派人数

VarCfg.G_KuaFu_FactionWar_WinningCamp     = "G3"    --跨服势力战胜利方阵营

VarCfg.G_SportsSite_Week                  = "G11"   --竞技场周期
VarCfg.G_QfKillMonNum                     = "G12"   --全服有效杀怪数量
VarCfg.G_DropQHSWeight                    = "G13"   --掉落强化石需要杀怪数量
VarCfg.G_RankReward_SnapDone              = "G14"   -- 排行榜定榜已执行日期(yyyymmdd，防23:59重复定格)
VarCfg.G_RankReward_MailDone              = "G15"   -- 排行榜奖励邮件已发放日期(对应A35定榜日，防6点重复发信)
VarCfg.G_RareWpnDayCnt                    = "G16"   -- 稀有武器今日已掉次数(四段合计)
VarCfg.G_RareWpnDayCap                    = "G17"   -- 稀有武器今日上限(采样后固定)
VarCfg.G_RareWpnKill_1                    = "G18"   -- 武器段1全服击杀计数
VarCfg.G_RareWpnNeed_1                    = "G19"   -- 武器段1触发阈值
VarCfg.G_RareWpnKill_2                    = "G20"   -- 武器段2全服击杀计数
VarCfg.G_RareWpnNeed_2                    = "G21"   -- 武器段2触发阈值
VarCfg.G_RareWpnKill_3                    = "G22"   -- 武器段3全服击杀计数
VarCfg.G_RareWpnNeed_3                    = "G23"   -- 武器段3触发阈值
VarCfg.G_RareWpnKill_4                    = "G24"   -- 武器段4全服击杀计数
VarCfg.G_RareWpnNeed_4                    = "G25"   -- 武器段4触发阈值

VarCfg.G_ActivePlayerCache                = "G26"   -- 最近10秒有攻击的在线玩家数(缓存)
VarCfg.G_ActivePlayerCacheTime            = "G27"   -- 上列缓存刷新时间戳(秒)

VarCfg.G_CatchUp_Lv60Cnt                  = "G28"   -- 全服到达60级人数(封顶100)
VarCfg.G_CatchUp_Lv80Cnt                  = "G29"   -- 全服到达80级人数(封顶100)
VarCfg.G_CatchUp_Lv100Cnt                 = "G30"   -- 全服到达100级人数(封顶100)

---------------------------------------↓↓↓ U变量 ↓↓↓---------------------------------------
-- 个人数字变量，下线保存
VarCfg.U_first_bill                      = 'U1' -- 首充
VarCfg.U_player_login                    = 'U2' -- 是否是新人
VarCfg.U_OffLine_Time                    = "U3" -- 上一次离线时间
VarCfg.U_LastLoginWeek                   = "U4" -- 上一次登录是服务器第几周,用于判断每周登录触发
VarCfg.U_LastLoginLevel                  = "U5" -- 每天第一次登录等级
VarCfg.U_AutoPick                        = "U6" -- 是否自动拾取
VarCfg.U_AutoSell                        = "U7" -- 是否自动出售
VarCfg.U_AutoFilterByLv                  = "U8" -- 是否勾选查看等级筛选
VarCfg.U_Login_DayTime                   = "U9" -- 每天第一次登录时间 时间戳
VarCfg.U_real_recharge                   = "U10" -- 累计充值
VarCfg.U_daily_recharge                  = "U11" -- 每日累计充值
VarCfg.U_Once_recharge                   = "U12" -- 单笔充值记录
VarCfg.U_IsKuaFu_State                   = "U13" -- 是否开启跨服 0未开启1开启
VarCfg.U_OffLine_Hp                      = "U14" -- 下线保存当前血量
VarCfg.U_OffLine_Mp                      = "U15" -- 下线保存当前血量
VarCfg.U_Role_RELEVEL_Body               = "U16" -- 人物转职模型身体
VarCfg.U_Role_RELEVEL_helmet             = "U17" -- 人物转职模型头发
VarCfg.U_Select_Target                   = "U18" -- 当前选中目标

VarCfg.U_Role_ModelIndex                 = "U19" -- 人物模型index

VarCfg.U_Daily_Online                    = "U20" -- 日常每日在线时间
VarCfg.U_AutoFenJie                      = "U21" -- 自动分解勾选
VarCfg.U_fennudian                       = "U22" -- 刺客玩家当前愤怒点
VarCfg.U_lianhuanfeiwuCD                 = "U23" -- 气功连环飞舞内置cd
VarCfg.U_hisMaxLevel                     = "U24" -- 玩家历史最高等级

VarCfg.U_GuildLevel                      = "U25" -- 玩家门派等级

VarCfg.U_CurMapLine                      = "U26" -- 当前地图分线
VarCfg.U_PkAutoTime                      = "U27" -- 有pk值后的有效挂机时间
VarCfg.U_DayMaxGetWX                     = "U28" -- 玩家每日最大获取武勋值
VarCfg.U_DayMaxDelWX                     = "U29" -- 玩家每日最大删除武勋值

VarCfg.U_Partner_UID                     = "U30" -- 给伙伴生成唯一标识
VarCfg.U_Battle_State                    = "U31" -- 战斗状态
VarCfg.U_click_taskID                    = "U32" -- 当前点击任务ID
VarCfg.U_RECYCLE_KEEP_OWN_JOB            = "U33" -- 保留本职业装备 1=是(默认) 0=否
VarCfg.U_RECYCLE_KEEP_OWN_JOB_SET        = "U34" -- 玩家是否手动点过保留本职业 1=是
VarCfg.U_Mount_BASE_SPEED                = "U41" -- 角色基础速度

VarCfg.U_Pet_get_exp                     = "U42" -- 宠物获得经验分配

VarCfg.U_MarryPartner                    = "U47"         -- 玩家侠侣ID
VarCfg.U_MarryType                       = "U48"         -- 侠侣类型(1:姻缘 2:金兰 3:结义)
VarCfg.U_MarryLevel                      = "U49"         -- 情缘等级
VarCfg.U_DivorceApplyObj                 = "U50"         -- 解缘申请人
VarCfg.U_MarryApplyTime                  = "U51"         -- 结缘申请时间
VarCfg.U_DivorceApplyTime                = "U52"         -- 解缘申请时间
VarCfg.U_DivorceCD                       = "U53"         -- 解缘冷却时间
VarCfg.U_MarrySkillCD                    = "U54"         -- 侠侣传送技能CD
VarCfg.U_MarryIntimacyLevel              = "U55"         -- 侠侣亲密度等级
VarCfg.U_MarryIntimacyExp                = "U56"         -- 侠侣亲密度经验

VarCfg.U_myFactionWarregistr             = "U57" -- 门派战是否报名
VarCfg.U_ISFactionWarEnter               = "U58" -- 门派战是否进入过
VarCfg.U_ISSLZFactionWarEnter            = "U59" -- 势力战是否报名
VarCfg.U_SLZ_RedOrBlur                   = "U60" -- 势力战红方还是蓝方

VarCfg.U_SLBYCD                          = "U61" -- 神龙庇佑CD
VarCfg.U_YZWCD                           = "U62" -- 影之舞CD

VarCfg.U_LOOP_TASK_ID                    = "U63" -- 当前跑环任务Id
VarCfg.U_LOOP_TASK_TIME                  = "U64" -- 今日跑环任务剩余次数
VarCfg.U_IS_LOOP_TASK                    = "U65" -- 自动寻路是否跑环任务

VarCfg.U_WuXun_Level                     = "U69" -- 武勋等级
VarCfg.U_WuXun_curExp                    = "U70" -- 当前武勋值 
VarCfg.U_WuXun_DailyState                = "U71" -- 武勋每日奖励领取标识 
VarCfg.U_Camp_State                      = "U72" -- 阵营随机奖励领取标识 
VarCfg.U_MinWuXunZJLevel                 = "U73" -- 身上最低武勋铸阶等级 

VarCfg.U_Camp_Type                       = "U74" -- 玩家当前阵营 
VarCfg.U_Camp_RedBlue                    = "U75" -- 获取玩家势力战活动阵营 1红2蓝 
VarCfg.U_ISBaoMing                       = "U77" -- 跨服势力战，是否报名

VarCfg.U_Donate_Num                      = "U78" -- 门派每日已捐献次数 
VarCfg.U_CreateGuildPayType              = "U106" -- 创建门派支付方式 1=金币 2=元宝
VarCfg.U_lastAttackTime                  = "U79" -- 上次攻击时间
VarCfg.U_lastMonDieTime                  = "U80" -- 上次怪物死亡时间

-- 以下为伤害统计
VarCfg.U_windowStartTime                 = "U81"  -- 时间窗口开始时间
VarCfg.U_totalPlayerDamage               = "U82"  -- 窗口内总玩家伤害
VarCfg.U_totalPetDamage                  = "U83"  -- 窗口内总宠物伤害
VarCfg.U_UseMZANState                    = "U84"  -- 明争暗斗状态 0未开启 1开启

VarCfg.U_skill                           = "U95" --徒弟学的技能威力

VarCfg.U_TeQuan_fuhuo_count              = "U101" -- 特权可复活次数
VarCfg.U_TeQuan_yifuhuo_count            = "U102" -- 特权已复活次数
VarCfg.U_NeiGua1_SEL                    = "U112" -- 复活设置勾选：bit1回城 bit2原地
VarCfg.U_Revive_AutoDelaySec            = "U113" -- 自动复活倒计时(秒)
VarCfg.U_Revive_DailyDieLimit           = "U114" -- 每日死亡超过N次改回城
VarCfg.U_Revive_DailyDieCount           = "U115" -- 当日死亡次数
VarCfg.U_Revive_ExtraFlags              = "U116" -- bit1每日超限改回城 bit2回城后土灵符 bit3复活挂机
VarCfg.U_Revive_TuLingDelaySec          = "U117" -- 回城后N秒用土灵符
VarCfg.U_Revive_TuLingSlot              = "U118" -- 土灵符第几项
-- ========== 挂机买药/用药 U119～U133（连续号段，勿插队） ==========
VarCfg.U_AutoBuy_RedThreshold           = "U119" -- 红药阈值
VarCfg.U_AutoBuy_BlueThreshold          = "U120" -- 蓝药阈值
VarCfg.U_AutoBuy_RationThreshold        = "U121" -- 口粮阈值
VarCfg.U_AutoBuy_ArrowThreshold         = "U122" -- 弓箭阈值
VarCfg.U_AutoBuy_PetRedThreshold        = "U123" -- 宠红阈值
VarCfg.U_AutoBuy_TipCd                  = "U124" -- 买药提示CD
VarCfg.U_AutoUse_PillFlags              = "U125" -- 用药勾选
VarCfg.U_AutoUse_PillBuyCount           = "U126" -- 丹药购买阈值
VarCfg.U_AutoUse_PillBuyEn              = "U127" -- 丹药自动购买开关
VarCfg.U_AutoUse_PillTipCd              = "U128" -- 用药提示CD
VarCfg.U_AutoBuy_RedType                = "U129" -- 红药购买类型索引
VarCfg.U_AutoBuy_BlueType               = "U130" -- 蓝药购买类型索引
VarCfg.U_AutoBuy_RationType             = "U131" -- 口粮购买类型索引
VarCfg.U_AutoBuy_PetRedType             = "U132" -- 宠红购买类型索引
VarCfg.U_AutoBuy_ArrowType              = "U133" -- 弓箭购买类型索引
VarCfg.U_PKFU_DailyCount                = "U134" -- PK守护符当日已用次数

VarCfg.U_GoldenTalisman_State            = "U135" -- 金符每日奖励领取状态 0未领取 1已领取
VarCfg.U_GoldenTalisman_GoldState        = "U136" -- 金符额外元宝赠送领取状态 0未领取 1已领取
VarCfg.U_GoldenTalisman_RechargeAmount   = "U137" -- 金符抵扣充值金额

VarCfg.U_MentorShop_GXDJY                = "U103" -- 师徒关系-我的贡献度进度
VarCfg.U_MentorShop_GXDLV                = "U104" -- 师徒关系-我的贡献度等级
VarCfg.U_Team_FriendPass                = "U105" -- 组队：1=好友通过(仅好友自动入队) 0=关
VarCfg.U_QiGong_HSZQJL                   = "U991" -- 气功护身罡气触发几率
VarCfg.U_RareItemPity                     = "U138"  -- 旧：单档脸黑(分档后逻辑不再用，可留着)
VarCfg.U_RareItemDayCnt                   = "U139"  -- 稀有道具：个人今日总掉落次数
VarCfg.U_RareItemDayYmd                   = "U140"  -- 稀有道具：个人日限日期 yyyymmdd
VarCfg.U_RareItemDayCnt_1                 = "U141"  -- 道具档1今日次数(25-34)
VarCfg.U_RareItemDayCnt_2                 = "U142"  -- 道具档2今日次数(35-59)
VarCfg.U_RareItemDayCnt_3                 = "U143"  -- 道具档3今日次数(60-79)
VarCfg.U_RareItemDayCnt_4                 = "U144"  -- 道具档4今日次数(80-99)
VarCfg.U_RareItemDayCnt_5                 = "U145"  -- 道具档5今日次数(100-120)
VarCfg.U_RareItemPity_1                   = "U146"  -- 道具档1脸黑
VarCfg.U_RareItemPity_2                   = "U147"  -- 道具档2脸黑
VarCfg.U_RareItemPity_3                   = "U148"  -- 道具档3脸黑
VarCfg.U_RareItemPity_4                   = "U149"  -- 道具档4脸黑
VarCfg.U_RareItemPity_5                   = "U150"  -- 道具档5脸黑
VarCfg.U_WuHuangDayCapBonus              = "U151" -- 武皇丹：今日PK获取武勋上限加成(0/50000/100000)，跨天清零
VarCfg.U_MonWuXunDayGot                  = "U152" -- 打怪武勋：今日已获得(跨天清零，与PK U28无关)
VarCfg.U_WuJiPillExpire                  = "U153" -- 武极丹(已废弃，跨天清零用，不再写入)
VarCfg.U_WuJiDayCapBonus                 = "U154" -- 武极丹：今日打怪武勋上限加成(10000/20000)，跨天清零
VarCfg.U_WuJiKillBonus                   = "U155" -- 武极丹：今日每只怪额外武勋(1)，跨天清零
VarCfg.U_Daily_Activity_5                 = "U156" -- 每日活跃度-挑战首领完成次数

VarCfg.U_KbzlRevengePowerExpire           = "U170"  -- 狂暴之力到期Unix时间，0=未开启
VarCfg.U_KbzlMazeDailyYmd               = "U171"  -- 狂暴迷宫上次进本日期(YYYYMMDD)，当天已进则不能再进
VarCfg.U_KbzlMazeDailyCount             = "U172"  -- 狂暴迷宫当日已进入次数
VarCfg.U_KbzlMazeExpire                 = "U173"  -- 狂暴迷宫到期Unix时间，0=未在迷宫

VarCfg.U_HYYQ_FriendInvitation              = "U174" -- [好友邀请] 进度奖励领取标识 该变量已经配置每日重置逻辑 不用额外写每日重置逻辑
VarCfg.U_HYYQ_InviteCount                   = "U175"  -- [好友邀请]成功邀请人数
VarCfg.U_HYYQ_InvitedBy                     = "U176"  -- [好友邀请]被谁邀请（邀请人唯一ID，0表示未被邀请）

VarCfg.U_RECYCLE_SLOT_THRESHOLD          = "U177" -- 自动回收：背包物品占用格>=该值时才回收；0=不触发

VarCfg.U_CatchUp_Milestone60              = "U178"  -- 该角色是否已计入60级里程碑 0否1是
VarCfg.U_CatchUp_Milestone80              = "U179"  -- 该角色是否已计入80级里程碑
VarCfg.U_CatchUp_Milestone100             = "U180"  -- 该角色是否已计入100级里程碑

VarCfg.U_ZB_MB_BTN_SHOW                   = "U181"  -- 直播面板按钮显示状态

VarCfg.U_BetaReward_Claimed               = "U182"  -- 内测奖励：本角色是否已领 0否1是（跟角色库，防切支线重领）

---------------------------------------↓↓↓ T变量 ↓↓↓---------------------------------------
-- 个人字符变量，下线保存
VarCfg.T_daily_date                       = "T0"   -- 格式 20211103 年月日，  每日定时更新，如果定时不在线每日第一次登陆更新
VarCfg.T_sys_date                         = "T1"   -- 系统是否解锁
VarCfg.T_zero_date                        = "T2"   -- 格式 20211103 年月日，  每日凌晨更新，如果凌晨不在线每日第一次登陆更新
VarCfg.T_servername                       = "T3"   -- 原始服务器名字
VarCfg.T_EquipDJGX                        = "T4"   -- 装备分解勾选
VarCfg.T_roleTFList                       = "T5"   -- 已加点获取天赋
VarCfg.T_roleTFDNum                       = "T6"   -- 天赋点数量
VarCfg.T_MountHuanHua                     = "T7"   -- 坐骑幻化激活对象
VarCfg.T_Reward_Task_List                 = "T8"   -- 今日悬赏任务列表
VarCfg.T_Pets                             = "T9"   -- 当前灵兽激活情况
VarCfg.T_TAKE_PET                         = "T10"  -- 当前角色添加宠物数据

VarCfg.T_TaskComplete_data                = "T11"  -- 已完成任务id {[已完成任务id]=1,........}
VarCfg.T_TaskProgress_data                = "T12"  -- 已接取任务进度 {[任务id]=1，[任务id]=1....}

VarCfg.T_MarryApplyList                   = "T14"  -- 当前被申请结缘列表
VarCfg.T_MarryIntimacyList                = "T15"  -- 玩家亲密度等级列表
VarCfg.T_MarryApplyInfo                   = "T16"  -- 玩家已申请玩家列表

VarCfg.T_PETS_Take_Id                     = "T17"  -- 已激活的本体
VarCfg.T_PET_MARK                         = "T18"  --当前召唤的宠物标记
VarCfg.T_AUTO_SELL_IDS                    = "T19"  --回收界面勾选的ids
VarCfg.T_MarryAllInfo                     = "T20"  -- 玩家侠侣关系 {结缘时间,侠侣名字,侠侣等级,侠侣亲密度等级}
VarCfg.T_TuLingPosTab                     = "T21"  -- 记录点坐标
VarCfg.T_RECYCLE_KEEP_IDS                 = "T22"  -- 细项回收保留列表 {itemId:1保留/0可自动卖}
VarCfg.T_BossFuBenTzData                  = "T23"  -- BOSS副本挑战信息（已挑战次数、已购买


VarCfg.T_ExpPct_data                      = "T24"  -- 经验加成道具 加成数值记录

VarCfg.T_Guild_allID                      = "T28"  -- 所有已执行完成引导ID
VarCfg.T_WuXun_ChuiLianList               = "T29"  -- 武勋装备锤炼等级  绑定人物
VarCfg.T_Damage_SkillCD_List              = "T30"  -- 伤害流程里技能CD列表
VarCfg.T_KuaFu_FactionWar_data            = "T31"  -- 跨服势力战个人数据
VarCfg.T_Damage_Source                    = "T32"  -- 玩家伤害来源
VarCfg.T_KuaFu_FactionWar_Rank            = "T33"  -- 跨服势力战排名数据
VarCfg.T_KuaFu_FactionWar_PlayData        = "T34"  -- 跨服势力战前五玩家外显数据

VarCfg.T_KuaFu_Play_List                  = "T36"  -- 跨服势力战报名列表

VarCfg.T_PetPay_MARK                      = "T37"  -- 当前召唤的氪金版宠物标记
VarCfg.T_PetPay_Data                      = "T38"  -- 当前角色添加氪金版宠物数据

VarCfg.T_MentorShipShopBuyTime            = "T40"  -- 当前师徒商店限购

VarCfg.T_FarthestCityID                   = "T42"  -- 最远主城id

VarCfg.T_ShouChongState                   = "T43"  -- 首充状态 {1=已首充,0或无=未首充}
VarCfg.T_RankReward_Claim                 = "T50"   -- 排行奖励领取标记 格式: yyyymmdd#rankId#camp#job

VarCfg.T_TaskBuyItemNum                   = "T51"  -- 购买道具任务数量(提前购买)


VarCfg.T_MyMentorShip_Break               = "T94"  -- 我的师徒解除关系列表
VarCfg.T_Skilll_BL                        = "T95"  -- 师傅给的技能的倍率
VarCfg.T_MyMentorShip_fuben               = "T96" -- 师徒每日副本挑战情况


VarCfg.T_personWarInfo                    = "T110" -- 个人本次门派战数据

VarCfg.T_UserItemLSHHMark                 = "T115" -- 用灵兽幻化符道具宠物标识


VarCfg.T_Modul_Change                     = "T118" -- 化形信息  模型改变

VarCfg.T_Kbzl_ChangeFlag                 = "T123"  -- 狂暴位标志切换
VarCfg.T_KbzlRevengeList                  = "T124"  -- 狂暴复仇名单(JSON)

VarCfg.T_HYYQ_PermanentFlag                 = "T125"  -- [好友邀请]永久进度奖励已领档位，字符串，格式：",1,5,10,"

---------------------------------------↓↓↓ S变量 ↓↓↓---------------------------------------
-- 个人字符变量，下线不保存
VarCfg.S_FuBen_Var_PlayerPosition         = "S88"  -- 进入副本前的位置信息
VarCfg.S_FuBen_Var_CurrentInfo            = "S89"  -- 当前创建的单人副本信息

VarCfg.S_cur_mapid                        = "S99"  -- 当前所在地图id，切换地图时候获取上一次的地图id

---------------------------------------↓↓↓ N变量 ↓↓↓---------------------------------------
-- N变量  个人数字变量，下线不保存
VarCfg.N_cur_level                       = "N1"  --当前等级(为了升级触发获取到上一次是多少级)

VarCfg.N_Model_kf                        = "N11" -- 跨服模式
VarCfg.N_nuqibuff_timer                  = "N12" -- 怒气buff结束时间  未结束不能获取怒气
VarCfg.N_task_xunlu_auto                 = "N13" -- 任务寻路结束后是否挂机
VarCfg.N_task_xunlu_State                = "N14" -- 任务寻路过程中
VarCfg.N_FuBen_State                      = "N16"  -- 当前副本挑战状态 1进行中 2成功
VarCfg.N_HP_Item_Limit                   = "N17" -- 是否可以使用红药
VarCfg.N_MP_Item_Limit                   = "N18" -- 是否可以使用蓝药
VarCfg.N_Pet_recall_time                 = "N19" -- 宠物召唤时间

VarCfg.N_FUBEN_TIME                      = "N24" -- 师徒副本倒计时
VarCfg.N_QH_SuccessOne                   = "N25" -- 强化放入装备提供成功率
VarCfg.N_QH_SuccessTwo                   = "N26" -- 强化放入材料提供成功率
VarCfg.N_ArmorQHSuit_Tier                = "N27"   -- 当前防具强化套装档位(升档提示用)
---------------------------------------↓↓↓ 自定义临时数字变量 ↓↓↓---------------------------------------
-- 下线不保存
VarCfg.N_LS_Power                         = "N$战力等级" -- 战力
VarCfg.N_LS_Jingjie                       = "N$境界" -- 境界



---------------------------------------↓↓↓ 自定义临时字符变量 ↓↓↓---------------------------------------

VarCfg.S_LS_Fuben_BeginData              = "S$副本开始参数"
VarCfg.S_LS_Fuben_PinFen                 = "S$副本评分规则"
VarCfg.S_selectFuBen                     = "S$当前进入的副本" --当前进入的副本

---------------------------------------↓↓↓ 批量增加属性组 ↓↓↓---------------------------------------
VarCfg.Att_Partner_Battle                        = 11      -- 出战伙伴转化属性组id
VarCfg.Att_Partner_Assist                        = 12      -- 助战伙伴转化属性组id

VarCfg.Attr_Pet_Battle                           = 101     -- 已获得宠物转化属性组id
VarCfg.Attr_QuickEquipItem                       = 102     -- 快捷装备道具转化属性组id
VarCfg.Attr_Pet_ExpBonus                         = 103     -- 宠物召唤经验加成属性组id
VarCfg.Attr_ArmorQHSuit                          = 104     -- 防具强化套装属性组id




VarCfg.Attr_GM_Invincible                        = 999999  -- GM无敌属性组id

-------------------------------------行会int变量占用--------------------------------------------------
--1：行会等级
--2：行会入会战力限制
--3：行会图标编号 1-8
return VarCfg


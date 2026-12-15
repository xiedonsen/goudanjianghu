EventCfg = {}

--引擎事件
EventCfg.onStartUp                  = "onStartUp"                     --m2启动
EventCfg.onNewHuman                 = "onNewHuman"                    --新角色第一次登录    (参数：actor)
EventCfg.onLogin                    = "onLogin"                       --登录    (参数：actor)
EventCfg.onLoginAttr                = "onLoginAttr"                   --登录附加属性    (参数：actor, 登录属性数据)
EventCfg.onLoginEnd                 = "onLoginEnd"                    --登录完成    (参数：actor, 登录同步数据)
EventCfg.onResetday                 = "onResetday"                    --跨天登录出发    (参数：actor)
EventCfg.onKillMon                  = "onKillMon"                     --任意地图杀怪    (参数：actor, 死亡怪物唯一ID)
EventCfg.onPlayLevelUp              = "onPlayLevelUp"                 --玩家升级    (参数：actor, 当前等级, 之前等级)
EventCfg.onTakeOnEx                 = "onTakeOnEx"                    --穿装备goPlayerVar
EventCfg.onTakeOffEx                = "onTakeOffEx"                   --脱装备
EventCfg.onAddBag                   = "onAddBag"                      --物品进背包
EventCfg.onBeforeAddBag             = "onBeforeAddBag"                --物品进背包前
EventCfg.onExitGame                 = "onExitGame"                    --小退或大退游戏
EventCfg.onTriggerChat              = "onTriggerChat"                 --聊天栏输入信息
EventCfg.onClicknpc                 = "onClicknpc"                    --点击某NPC
EventCfg.onRechargeBefore           = "onRechargeBefore"              --充值前触发,修改实充用(参数：actor, 充值rmb金额, 产品ID（保留）, 货币ID)
EventCfg.onRecharge                 = "onRecharge"                    --充值
EventCfg.onVirtualRecharge          = "onVirtualRecharge"             --虚拟充值     (参数：actor, 充值rmb金额, 产品ID（保留）, 货币ID)
EventCfg.goEnterMap                 = "goEnterMap"                    --进入地图
EventCfg.goSwitchMap                = "goSwitchMap"                   --切换地图
EventCfg.onMove                     = "onMove"                        --移动触发 (参数：actor, 0跑/1走)
EventCfg.onProHarm                  = "onProHarm"                     --玩家受到伤害触发 (参数：actor, 伤害值)
EventCfg.goBill                     = "goBill"                        --充值相关(月卡功能用来扣除灵符并阻止累计充值)
EventCfg.onBagChange                = "onBagChange"                   --背包格子数发送变化
EventCfg.onRevive                   = "onRevive"                      --复活触发
EventCfg.onTakeonbeforeex           = "onTakeonbeforeex"              --穿戴任意装备前触发
EventCfg.onTakebeforeex             = "onTakebeforeex"                --脱下任意装备前触发

EventCfg.onStartGroup               = "onStartGroup"                  --创建队伍前触发
EventCfg.onGroupCreate              = "onGroupCreate"                 --创建队伍触发
EventCfg.onInviteGroup              = "onInviteGroup"                 --邀请组队前触发 target 被邀请玩家对象ID
EventCfg.onExitMyGroup              = "onExitMyGroup"                 --离开队伍前触发
EventCfg.onLeaveGroup               = "onLeaveGroup"                  --离开队伍时触发
EventCfg.onGroupDelMember           = "onGroupDelMember"              --删除组队成员触发 actor 队长玩家对象ID targetName 被踢玩家名字
EventCfg.onGroupUserAddMember       = "onGroupUserAddMember"          --加入队伍前触发
EventCfg.onGroupAddMember           = "onGroupAddMember"              --添加组队成员触发 targetName 被邀请的玩家名字
EventCfg.onGroupKillMon             = "onGroupKillMon"                --组队杀怪触发
EventCfg.onSkillBegin               = "onSkillBegin"                  --技能前触发
EventCfg.onSkillEnd                 = "onSkillEnd"                    --技能后触发
EventCfg.onMonDropItemEX            = "onMonDropItemEX"               --怪物掉落任意物品前触发
EventCfg.onFightBBDie               = "onFightBBDie"                  --出战宝宝死亡
EventCfg.onBuffChange               = "onBuffChange"                  --buff变化
EventCfg.onMonBuffChange            = "onMonBuffChange"               --怪物buff变化
EventCfg.onBBBuffChange             = "onBBBuffChange"                --宝宝buff变化

EventCfg.onCheckbuildguild          = "onCheckbuildguild"             --创建门派前触发
EventCfg.onGuildaddmember           = "onGuildaddmember"              --加入门派前触发
EventCfg.onGuildaddmemberafter      = "onGuildaddmemberafter"         --加入门派触发
EventCfg.onGuilddelmemberbefore     = "onGuilddelmemberbefore"        --退出门派前触发
EventCfg.onGuilddelmember           = "onGuilddelmember"              --退出门派触发
EventCfg.onUpdateguildnotice        = "onUpdateguildnotice"           --编辑门派公告前触发
EventCfg.onGuildchiefdelmember      = "onGuildchiefdelmember"         --掌门踢出门派成员前触发
EventCfg.onGuildclosebefore         = "onGuildclosebefore"            --解散门派前触发
EventCfg.onCreateguild              = "onCreateguild"                 --创建门派成功触发
EventCfg.onInivitguild              = "onInivitguild"                 --邀请加入门派前触发
EventCfg.onGuildsetexp              = "onGuildsetexp"                 --设置门派经验值触发

EventCfg.onWalk                     = "onWalk"                        --移动触发
EventCfg.onPlayDie                  = "onPlayDie"                     --人物死亡     (参数：actor, 杀人者对象)
EventCfg.onCheckDropuseItems        = "onCheckDropuseItems"           --人物死亡装备掉落前触发 (参数：actor, 装备位置, 装备ID)
EventCfg.beforeUseItem              = "beforeUseItem"                 --使用道具前触发
EventCfg.stdUseItem                 = "stdUseItem"                    --双击物品触发
EventCfg.onChangeExp                = "onChangeExp"                   --获取经验值触发
EventCfg.onAttrChange               = "onAttrChange"                  --人物属性改变 （参数actor, 变化的属性id）
EventCfg.onPkModel                  = "onPkModel"                     --pk模式改变触发(参数：actor 上1个攻击模式 当前攻击模式 上1个campid)
EventCfg.goClickCollect             = "goClickCollect"                --点击采集怪触发（参数：actor,mon,monid）
EventCfg.onPickUpItemfrontEX        = "onPickUpItemfrontEX"           --玩家捡取任意物品前触发（参数：actor,itemid）
EventCfg.onPickUpItemEX             = "onPickUpItemEX"                --玩家捡取任意物品后触发（参数：actor,makeindex,itemid）
EventCfg.onAutoPlayGame             = "onAutoPlayGame"                --挂机触发(参数：actor,1开始0结束)

EventCfg.onMirrorMapEnd             = "onMirrorMapEnd"                --镜像地图到期触发 actor, 镜像地图id

--游戏事件
EventCfg.goPlayerVar                = "goPlayerVar"                   --声明个人变量    (参数：actor)
EventCfg.goZSLevelChange            = "goZSLevelChange"               --转生等级发生变化 (参数：actor, 当前转生等级， 之前的转生等级)
EventCfg.goBeforedawn               = "goBeforedawn"                  --机器人脚本每日凌晨触发 (已开服天数)
EventCfg.goZeroUpdate               = "goZeroUpdate"                  --每日零点(定点或每日第一次登录)(参数：actor, 是否每日第一次登录, 同步数据)
EventCfg.goDailyUpdate              = "goDailyUpdate"                 --每日更新(定点或每日第一次登录)(参数：actor, 是否每日第一次登录, 同步数据)
EventCfg.goWeekUpdate               = "goWeekUpdate"                  --机器人脚本星期一0点触发 (actor)
EventCfg.runEveryHour               = "runEveryHour"                  --机器人脚本每小时触发 (actor)
EventCfg.goEveryWeek                = "goEveryWeek"                  --机器人脚本每周周一0点触发
EventCfg.onLoginWeek                =  "onLoginWeek"                  --玩家每周登录触发(actor,上次登录服务器周，本次登录服务器周)
EventCfg.goCheckModule              = "goCheckModule"                 --检查是否有模块达到开启要求
EventCfg.goOpenModule               = "goOpenModule"                  --某模块达到开启要求(参数：actor, 模块ID)
EventCfg.goPickUpItemEx             = "goPickUpItemEx"                --拾取物品后触发(参数：actor, item，--等待支持num)
EventCfg.goCastlewarend             = "goCastlewarend"                --攻城结束时触发
EventCfg.gocastlewarstart           = "gocastlewarstart"              --攻城开始时触发
EventCfg.gomapeventwalk             = "gomapeventwalk"                --沙巴克进皇宫走步触发
EventCfg.goGuild                    = "goGuild"                       --加入行会
EventCfg.goActivityState            = "goActivityState"               --活动开启或关闭展示红点(参数 活动idx,活动state)
EventCfg.onAddFriendSelf            = "onAddFriendSelf"               --同意好友成功触发  param1 申请人ID
EventCfg.onDelFirendSelf            = "onDelFirendSelf"               --删除好友成功触发  param1 申请人ID

EventCfg.goActivityMap              = "goActivityMap"                 --进入活动地图触发(清除任务栏的信息)
EventCfg.goBackMap                  = "goBackMap"                     --离开活动地图触发(刷新任务栏的信息)

EventCfg.onLoserCar                 = "onLoserCar"                    --丢失镖车触发    (参数：actor, 镖车对象, 镖车idx)
EventCfg.onKillCar                  = "onKillCar"                     --击杀镖车触发    (参数：actor, 镖车对象, 镖车idx)

EventCfg.onProTakeOn                = "onProTakeOn"                   --穿装备触发/添加隐藏属性用
EventCfg.onProTakeOff               = "onProTakeOff"                  --脱装备触发/删除隐藏属性用
EventCfg.onProEquipDel              = "onProEquipDel"                 --合成时有销毁道具时触发/重置隐藏属性用

EventCfg.onAttack                   = "onAttack"                       -- 攻击触发
EventCfg.onCure                     = "onCure"                         -- 治疗触发
EventCfg.onAddTask                  = "onAddTask"                      -- 添加任务(参数：actor, 任务id)
EventCfg.onTaskFinish               = "onTaskFinish"                   -- 完成任务(参数：actor, 任务id)
EventCfg.onTaskDel                  = "onTaskDel"                      -- 删除任务(参数：actor, 任务id)
EventCfg.onTaskClick                = "onTaskClick"                    -- 点击任务(参数：actor, 任务id)
EventCfg.onTaskRe                   = "onTaskRe"                       -- 刷新任务(参数：actor, 任务id)

EventCfg.onMainAFKFask              = "onMainAFKFask"                  --快速挂机触发(参数actor, num)

EventCfg.onGetMailItem              = "onGetMailItem"                  -- 提取邮件

EventCfg.onAddNuQIZhi               = "onAddNuQIZhi"                   -- 玩家受击加怒

EventCfg.onQiangHua                 = "onQiangHua"                     -- 玩家强化触发(参数：actor, 成功true失败false)
EventCfg.onHeCheng                  = "onHeCheng"                      -- 玩家合成成功触发(参数：actor, 成功true失败false)

EventCfg.onJoinUpright              = "onJoinUpright"                  -- 加入正派(参数：actor,lastcamp,curcamp)
EventCfg.onJoinEvil                 = "onJoinEvil"                     -- 加入邪派(参数：actor,lastcamp,curcamp)
EventCfg.onClearGoodevolid          = "onClearGoodevolid"              -- 清除阵营(参数：actor,lastcamp,curcamp)
EventCfg.onChangeQGD                = "onChangeQGD"                    -- 气功点改变触发(actor, moneyID, lastCount)
EventCfg.onChangeWuXun              = "onChangeWuXun"                  -- 武勋点改变触发(actor, moneyID, lastCount)
EventCfg.onOpenNpc                  = "onOpenNpc"                      -- 打开npc指定界面(actor, npcid)
EventCfg.onPetLevel                 = "onPetLevel"                     -- 宠物升级事件(actor, npcid)
-- EventCfg.onGroupGetExp              = "onGroupGetExp"                  -- 组队获得经验触发(actor, exp)
EventCfg.updateMakeItem             = "updateMakeItem"                 -- 触发制造更新师徒打造任务
EventCfg.updateJiangHuLuTask        = "updateJiangHuLuTask"            -- 触发更新完成江湖录小阶段任务
EventCfg.onActivityNotice           = "onActivityNotice"               -- 活动预告(参数：actor, 活动id)
EventCfg.onActivityOpen             = "onActivityOpen"                 -- 活动开启(参数：actor, 活动id)
EventCfg.onActivityClose            = "onActivityClose"                -- 活动关闭(参数：actor, 活动id)
EventCfg.onKuaFuLogin               = "onKuaFuLogin"                   -- 跨服登录
EventCfg.onKuaFuEnd                 = "onKuaFuEnd"                     -- 跨服退出

EventCfg.onCalculationHurm          = "onCalculationHurm"              -- 对怪造成伤害触发

EventCfg.onPlayRealive              = "onPlayRealive"                  -- 人物复活
EventCfg.onChangeMoney              = "onChangeMoney"                  --货币改变（除了19）

EventCfg.onClientTakeOnTitle        = "onClientTakeOnTitle"            -- 穿戴称号触发(参数：actor, 称号装备id)
EventCfg.onClientTakeOffTitle       = "onClientTakeOffTitle"           -- 脱下称号触发(参数：actor, 称号装备id)

EventCfg.buyshopitem                = "buyshopitem"                   -- 商城购买物品触发(参数：actor, 物品id, 物品数量)

EventCfg.onTaskFinishMentorShip     = "onTaskFinishMentorShip"        -- 完成师徒贡献度任务最后一个（actor,下一级贡献度等级）
EventCfg.onRemoveMentorShip         = "onRemoveMentorShip"            -- 解除师徒关系 参数：徒弟UserID
EventCfg.onFinishTaskForSelf        = "onFinishTaskForSelf"           -- 完成任务 actor


EventCfg.onExtraWeaponLevelUp       = "onExtraWeaponLevelUp"          -- 额外武器强化等级属性变化(参数：actor, attrid,当前属性值)
EventCfg.onExtraArmorLevelUp       = "onExtraArmorLevelUp"            -- 额外防具强化等级属性变化(参数：actor, attrid,当前属性值)

EventCfg.onClientStorageItem       = "onClientStorageItem"            -- 客户端操作仓库存物品触发(参数：actor, 物品对象，物品id，页签)

EventCfg.onUseTuLingFuType          = "onUseTuLingFuType"             -- 使用土灵符类型触发(参数：actor, 土灵符类型 1删除2记录3传送)
EventCfg.onRecycle                  = "onRecycle"                      -- 回收触发(参数：actor)
EventCfg.StallItem                  = "StallItem"                     -- 摆摊物品触发(参数：actor, 物品id，使用数量)

EventCfg.onUseItem                  = "onUseItem"            -- 使用道具触发(actor, itemid, makeIndex, moneyId, price, num)

return EventCfg


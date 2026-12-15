local config = {
    [1] = {
        content = [[<font color='#ffffff'>本服组队规则一览</font><br>
<font color='#cccccc'>▎参与条件</font><br>
· 队友须<font color='#00ff00'>在线</font>，且与击杀者在<font color='#00ff00'>同一张地图</font><br>
· 同图在线不足 <font color='#00ff00'>2</font> 人：仅击杀者获得收益，<font color='#ff0000'>无</font>人数经验加成<br><br>

<font color='#cccccc'>▎人数经验加成</font><br>
<font color='#ffffff'>2人组队加成</font>　<font color='#00ff00'>10%</font><br>
<font color='#ffffff'>3人组队加成</font>　<font color='#00ff00'>15%</font><br>
<font color='#ffffff'>4人组队加成</font>　<font color='#00ff00'>20%</font><br>
<font color='#ffffff'>5人组队加成</font>　<font color='#00ff00'>25%</font><br>
<font color='#ffffff'>6人组队加成</font>　<font color='#00ff00'>30%</font><br>
<font color='#ffffff'>7人组队加成</font>　<font color='#00ff00'>35%</font><br>
<font color='#ffffff'>8人组队加成</font>　<font color='#00ff00'>45%</font><br><br>
<font color='#ffff00'>一、侠侣加成（举案齐眉）</font><br>
· 已婚且侠侣<font color='#00ff00'>在线</font>、<font color='#00ff00'>同队</font>、<font color='#00ff00'>同图</font>时生效<br>
· 本人分到的经验 <font color='#00ff00'>+10%</font>，本人爆率 <font color='#00ff00'>+20%</font><br>
· 队伍中多对情侣各自计算，<font color='#00ff00'>不互相叠加</font>全队加成<br>
<font color='#ffff00'>二、医生职业额外加成</font><br>
· 同图在线队伍中有医生时：经验总池在人数加成上<font color='#00ff00'>再 +5%</font>，然后<font color='#00ff00'>全队平分</font><br>
· <font color='#00ff00'>不随医生人数叠加</font>（例：8 人无医生 +45%；有医生 +50%）<br>
· 医生特殊加成<font color='#ff0000'>爆率 +2%</font>（仅医生，离队后恢复）<br>

<font color='#ffff00'>三、等级限制</font><br>
· 邀请组队、申请入队：双方等级差超过 <font color='#ff0000'>21级</font> 无法组队<br>
· 升级后若队内最高与最低等级差超过 <font color='#ff0000'>21级</font>，将<font color='#ff0000'>自动退队</font><br><br>

<font color='#ffff00'>四、好友免审批入队</font><br>
· 队长在组队设置中开启「好友通过」后，<font color='#00ff00'>好友申请</font>可直接入队<br>
· 主动离队 / 被踢后，该设置对<font color='#00ff00'>离队者</font>会重置<br><br>

<font color='#ffff00'>五、职业人数限制（刀客 / 弓手）</font><br>
· 队伍中<font color='#00ff00'>在线</font>刀客、弓手各最多 <font color='#00ff00'>3</font> 人；<font color='#00ff00'>离线不计</font><br>
· 已满 3 人时，同职业<font color='#ff0000'>无法再入队</font><br>
· 在线同职业超过 3 人：全队<font color='#ff0000'>无经验、无掉落</font>；登录超限<font color='#ff0000'>强制退队</font><br><br>

<font color='#ffff00'>六、任务杀怪共享</font><br>
· 同队、<font color='#00ff00'>同图</font>、<font color='#00ff00'>在线</font>时，队友击杀的怪物可计入你的<font color='#00ff00'>杀怪任务进度</font><br>
· 须已接取对应杀怪任务，且任务未完成；每人独立判定任务概率<br>
· <font color='#ff0000'>不共享</font>「杀怪掉落任务道具」类进度，仅击杀者本人获得<br>
· 未组队、队友不同图或离线：<font color='#ff0000'>不共享</font>，须自己击杀<br>]],
        showFooter = true,
    },
    [2] = {
        title = "武勋说明",
        content = [[<font color='#ffff00'>夜间保护（0:00~8:00）</font><br>
· 每日 <font color='#00ff00'>0:00~8:00</font> 为夜间保护时段，除 <font color='#00ff00'>南明湖、北海冰宫</font> 外，其他地图禁止 PK<br>
· <font color='#00ff00'>0:00</font>、<font color='#00ff00'>8:00</font> 全服公告；该时段外正常 PK<br>
<br>
<font color='#ffff00'>一、PK 获得武勋</font><br>
· 击杀玩家：<font color='#00FF00'>+800</font> 武勋<br>
· 被击杀：<font color='#ff0000'>-1000</font> 武勋（实际扣除受当日 PK 扣除上限约束）<br>
· 每日通过 PK <font color='#00FF00'>获得</font>武勋上限：<font color='#00FF00'>100000</font><br>
· 每日通过 PK <font color='#ff0000'>被扣</font>武勋上限：<font color='#ff0000'>100000</font><br>
<br>
<font color='#ffff00'>二、打怪获得武勋</font><br>
· 须佩戴<font color='#00ff00'>金符</font>，且在指定地图击杀怪物才可获得<br>
· 等级差规则与打怪经验相同：怪高您 21 级及以上、或您高怪 6 级及以上 → <font color='#ff0000'>不给</font>武勋<br>
· 地图奖励：三邪关、柳正关 每只 <font color='#00FF00'>+1</font>；天无阁/万寿阁等各层及高级地图 每只 <font color='#00FF00'>+2</font><br>
· 每日打怪武勋上限（基础上限，与 PK 分开计算）：<br>
　<font color='#cccccc'>一转</font>：<font color='#ff0000'>0</font>　
<font color='#cccccc'>二转</font>：<font color='#00FF00'>1000</font>　
<font color='#cccccc'>三转</font>：<font color='#00FF00'>2000</font>　
<font color='#cccccc'>四转及以上</font>：<font color='#00FF00'>3000</font><br>
· 今日已获得打怪武勋跨天登录后清零<br>
<br>
<font color='#ffff00'>三、突破今日上限的丹药</font><br>
<font color='#cccccc'>武皇丹（PK 小 /  大）</font><br>
· 不直接加武勋，仅提高<font color='#00FF00'>今日 PK 获得武勋上限</font><br>
· 小：<font color='#00FF00'>+50000</font>　大：<font color='#00FF00'>+100000</font>（在今日基础上<font color='#00FF00'>叠加</font>）<br>
· 每日武皇丹<font color='#ff0000'>只能使用其中一个</font>，跨天登录后失效<br>
<br>
<font color='#cccccc'>武极丹（打怪 小 / 大）</font><br>
· 不直接加武勋；今日打怪每只额外 <font color='#00FF00'>+1</font> 武勋，并提高打怪日上限<br>
· 小：上限 <font color='#00FF00'>+10000</font>　大：上限 <font color='#00FF00'>+20000</font>（在转职基础上限<font color='#00FF00'>叠加</font>）<br>
· 每日武极丹<font color='#ff0000'>只能使用其中一个</font>，跨天登录后失效<br>
· 武皇丹与武极丹<font color='#00FF00'>互不影响</font>，可同一天各用一种<br>
<br>
<font color='#ffff00'>四、PK 保护规则</font><br>
· 每日 00:00-08:00 野外 <font color='#00FF00'>5000</font> 级以下无法对玩家发起攻击<br>
· 南明湖和北海冰宫 <font color='#00FF00'>5000</font> 级以下不受保护，会被攻击<br>
· <font color='#00ff00'>PK守护符</font>：每日最多 <font color='#00FF00'>5</font> 次，持续 <font color='#00FF00'>2</font> 小时（离线也计时）；生效期间无法对他人造成伤害，也无法被 PK 伤害<br>
<br>
<font color='#ffff00'>五、武勋阶段与称号</font><br>
· 武勋2级【后起之秀】：1001 起<br>
<font color='#00FF00'>　无额外属性</font><br>
· 武勋3级【冷面杀手】：15001 起<br>
<font color='#00FF00'>　攻击：5　防御：5</font><br>
· 武勋4级【万人敌|千人斩】：50001 起<br>
<font color='#00FF00'>　攻击：8　防御：8　生命：50　内功：50</font><br>
· 武勋5级【宗师|邪魔】：100001 起<br>
<font color='#00FF00'>　攻击：15　防御：15　生命：100　内功：100</font><br>
· 武勋6级【武尊|魔尊】：600000 起<br>
<font color='#00FF00'>　攻击：30　防御：30　生命：200　内功：200</font><br>
· 武勋7级【武皇|霸皇】：<font color='#00FF00'>1500000</font> 起<br>
<font color='#00FF00'>　攻击：50　防御：50　生命：300　内功：300　全气功等级：+1</font><br>
· 武勋8级【武圣|魔神】：<font color='#00FF00'>3000000</font> 起<br>
<font color='#00FF00'>　攻击：100　防御：100　生命：500　内功：500　全气功等级：+1</font><br>
<font color='#ffcc33'>　跨天登录每日扣减武勋：<font color='#ff0000'>10000</font></font><br>
· 武勋9级【大武圣|大魔神】：5000000 起<br>
<font color='#00FF00'>　攻击：120　防御：120　生命：800　内功：800　全气功等级：+2</font><br>
<font color='#ffcc33'>　跨天登录每日扣减武勋：<font color='#ff0000'>20000</font></font><br>]],
    },
    [3] = {
        title = "善恶说明",
        content = [[1. 善恶如何变化<br>
· 击杀<font color='#00FF00'>善恶为0</font>的玩家：击杀者善恶<font color='#ff0000'>+20</font>（同阵营）/ <font color='#ff0000'>+5</font>（不同阵营）<br>
· 击杀已有善恶的玩家：被杀者善恶<font color='#00FF00'>-20</font><br>
· 在线每满 <font color='#00FF00'>60</font> 秒：善恶<font color='#00FF00'>-5</font>（挂机/在线均生效，善恶为 0 时不减）<br>
· 打怪洗善恶：按与怪物等级差，每次减少 <font color='#00FF00'>5~1</font> 点（同级减 5，您比怪高 1 级减 4，高 2 级减 3，高 3 级减 2，高 4 级及以上减 1）<br>
<br>
2. 善恶惩罚（<font color='#ffcc33'>300 以下</font>无下列惩罚）<br>
· <font color='#ffcc33'>300 ~ 1000</font>：死亡掉经验 <font color='#ff0000'>15%</font>，商店物价 <font color='#ff0000'>+25%</font><br>
· <font color='#ffcc33'>1001 ~ 5000</font>：死亡 <font color='#ff0000'>20%</font>，商店 <font color='#ff0000'>+50%</font>，<font color='#ff0000'>禁仓库</font><br>
· <font color='#ffcc33'>5001 ~ 10000</font>：死亡 <font color='#ff0000'>25%</font>，商店 <font color='#ff0000'>+100%</font>，<font color='#ff0000'>禁仓库</font><br>
· <font color='#ffcc33'>10001 及以上</font>：死亡 <font color='#ff0000'>30%</font>，<font color='#ff0000'>无法使用商店与仓库</font><br>
<br>
3. 其它<br>
· 善恶为 <font color='#00FF00'>0</font> 时死亡：仍按常规约<font color='#ff0000'>10%</font> 掉经验<br>
· 善恶 &gt; 0 时名字通常会<font color='#ff0000'>变红</font><br>
· 善恶超过 <font color='#ff0000'>20000</font>：将被<font color='#ff0000'>关进牢房</font><br>]],
    },

    [4] = {
        title = "等级说明",
        content = [[<font color='#ffffff'>等级相关规则</font><br>

<font color='#ffff00'>一、打怪 · 掉落等级限制</font><br>
· 你比怪物<font color='#ff0000'>高 5 级及以上</font>：击杀后<font color='#ff0000'>无任何物品掉落</font><br>
· 怪物比你<font color='#ff0000'>高 21 级及以上</font>：<font color='#ff0000'>无经验、无历练、无银两、无掉落</font><br><br>

<font color='#ffff00'>二、打怪 · 等级经验衰减（刷低级怪）</font><br>
· 仅当你比怪物<font color='#00ff00'>等级更高</font>时生效；<font color='#00ff00'>同级或打更高级怪</font>不按此表削减<br>
· 你比怪物高 <font color='#00ff00'>1 级</font>：经验、历练、银两均为正常的 <font color='#00ff00'>90%</font><br>
· 高 <font color='#00ff00'>2 级</font>：<font color='#00ff00'>80%</font><br>
· 高 <font color='#00ff00'>3 级</font>：<font color='#00ff00'>60%</font><br>
· 高 <font color='#00ff00'>4 级</font>：<font color='#00ff00'>40%</font><br>
· 高 <font color='#00ff00'>5 级</font>：<font color='#00ff00'>30%</font><br>
· 高 <font color='#00ff00'>6 级</font>：<font color='#ff0000'>0</font>（无经验、无历练、无银两）<br>
· 高 <font color='#00ff00'>7 级及以上</font>：同上，<font color='#ff0000'>无收益</font><br><br>

<font color='#ffff00'>三、组队等级差</font><br>
· 邀请/申请入队：双方等级差超过 <font color='#ff0000'>21 级</font> 无法组队<br>
· 升级后队内最高与最低相差超过 <font color='#ff0000'>21 级</font>：<font color='#ff0000'>自动退队</font><br>
· 详细组队加成见「组队说明」<br><br>]],
    },
    [5] = {
        title = "死亡说明",
        content = [[<font color='#ffffff'>人物</font><font color='#00ff00'>死亡复活</font><font color='#ffffff'>规则（本服）：</font><br><br>
1. <font color='#ffff00'>原地复活</font><br>
· 扣除<font color='#00ff00'>当前等级经验</font>的 <font color='#00ff00'>10%</font>（有金符为 <font color='#00ff00'>1%</font>）<br>
· 每日前 <font color='#00ff00'>10</font> 次免费<br>
· 第 <font color='#00ff00'>11~20</font> 次：<font color='#00ff00'>5万</font> 金币<br>
· 第 <font color='#00ff00'>21~30</font> 次：<font color='#00ff00'>10万</font> 金币<br>
· 第 <font color='#00ff00'>31~50</font> 次：<font color='#00ff00'>20万</font> 金币<br>
· 第 <font color='#00ff00'>51</font> 次起：<font color='#ff0000'>2元宝</font><br>
· 若当前等级经验为 <font color='#00ff00'>0</font>，改为扣 <font color='#00ff00'>当前历练10%</font>（历练为0则不扣）<br><br>
2. <font color='#ffff00'>回城复活</font><br>
· 扣除当前等级经验的 <font color='#00ff00'>5%</font>（金符 <font color='#00ff00'>1%</font>）<br>
· <font color='#00ff00'>不扣</font>金币/元宝，不占原地免费次数<br>
· 经验为0时同样按历练10%规则<br><br>
3. <font color='#ffff00'>出尘戒</font><br>
· 佩戴者死亡后<font color='#00ff00'>直接原地满血复活</font>，消耗戒指，不扣经验/历练/金币<br><br>
4. <font color='#ffff00'>挂机复活设置</font><br>
· 设置里可勾选自动原地/回城，倒计时结束<font color='#00ff00'>优先原地</font>]],
showFooter = true,
},
[6] = {
    title = "挂机用药说明",
    content = [[<font color='#ffffff'>挂机设置中的</font><font color='#ffff00'>自动用药</font><font color='#ffffff'>与</font><font color='#ffff00'>自动买药</font><font color='#ffffff'>规则（本服）：</font><br><br>
1. <font color='#ffff00'>使用条件</font><br>
· 须先使用<font color='#00ff00'>无极金尊符</font>（金符），否则无法设置，也不会自动执行<br><br>
2. <font color='#ffff00'>自动用药（中间栏 · buff丹）</font><br>
· 勾选某种丹药后，该丹药<font color='#00ff00'>buff 到期</font>时，自动从背包使用 1 颗<br>
· 当前支持：五色神丹、太极神丹、护心丹20% 等<br><br>
3. <font color='#ffff00'>药品低于 N 个自动购买</font>（只针对中间栏这些 buff 丹）<br>
· 须勾选该行总开关，并填写数量 N（0 表示关闭，最大 999）<br>
· <font color='#ff0000'>重要：</font>只有下方<font color='#00ff00'>已勾选</font>的丹药（例如「五色神丹」）才会进入自动购买；<font color='#ff0000'>未勾选的不买</font><br>
· 背包数量低于 N 时，从商城自动补足（扣金币或元宝，以商城为准）<br><br>
4. <font color='#ffff00'>自动买药（右侧栏 · 红药/蓝药/口粮等）</font><br>
· 与中间栏自动用药<font color='#00ff00'>相互独立</font>，互不影响<br>
· 「低于」填 0~999（0 为关闭），并选择要买的种类<br>
· 挂机约每 5 秒检测，低于阈值则从商城购买补足<br><br>
5. <font color='#ffff00'>其它</font><br>
· 商城无该药品、背包满、金币/元宝不足时，会提示且不会扣费<br>
· 精练九转丹等元宝药选择时可能有二次确认]],
},
[7] = {
    title = "灵兽说明",
    content = [[<font color='#ffffff'>灵兽系统规则</font><br>
<font color='#ffff00'>分解合成：批量分解可直接在回收处直接回收即可分解</font><br>
<font color='#ffff00'>一、穿戴与召唤</font><br>
· 将<font color='#00ff00'>灵兽召唤符</font>穿戴在<font color='#00ff00'>人物身上且自由交易</font><br>
· 界面点「召唤」；须<font color='#00ff00'>忠诚度 &gt; 0</font><br>
· 忠诚度为 0 时无法召唤，请先喂食口粮<br>

<font color='#ffff00'>二、人物经验加成（仅召唤中生效）</font><br>
· <font color='#00ff00'>忠诚度</font>越高加成越高（170 以上约 <font color='#00ff00'>+5%</font>；过低会<font color='#ff0000'>减经验</font>）<br>
· 另加：<font color='#00ff00'>灵兽升级会少量增加</font> 人物经验<br>

<font color='#ffff00'>三、忠诚度（界面显示 0~200）</font><br>
· 记录在召唤符上；首次穿戴会初始化<br>
· <font color='#00ff00'>召唤后每 60 秒</font>自动下降<br>
· 过低会被<font color='#ff0000'>强制收回</font><br>
· 喂食专用口粮每次 +5（龙猫/雕/豹/虎口粮不同），满 200 不再增加<br>
· 战斗设置可勾选「忠诚度自动口粮」（须<font color='#00ff00'>已召唤</font>）<br><br>

<font color='#ffff00'>四、经验分配</font><br>
· 宠物等级跟随人物等级走<br><br>

<font color='#ffff00'>五、死亡与复活</font><br>
· 灵兽战死可消耗<font color='#00ff00'>忠诚度</font>复活（单次最多 20 点）<br>
· 忠诚度耗尽且仍死亡：需<font color='#00ff00'>还魂符(未转职灵兽)</font><br>
· 人物死亡时灵兽会被收回<br><br>

<font color='#ffff00'>六、召唤符合成与分解</font><br>
· <font color='#00ff00'>5 合 1</font>：背包内<font color='#00ff00'>双击对应碎片</font>，确认后消耗 <font color='#00ff00'>5 个同类碎片 + 金币</font>，获得 1 张灵兽召唤符<br>
· 合成后<font color='#00ff00'>攻击、防御等附加属性随机</font>；若随机到该种类<font color='#ffff00'>最高属性（满属性）</font>，将<font color='#00ff00'>全服公告</font>并播放特效<br>
· 对已合成的召唤符：<font color='#00ff00'>Ctrl+右键</font> 或道具提示内分解（须先卸下、灵兽收回）<br><br>

<font color='#cccccc'>▎合成消耗（均为 5 合 1）</font><br>
· 龙猫碎片 ×5 + 金币 <font color='#00ff00'>200 万</font> → 灵兽召唤符(龙猫)<br>
· 雪翼雕碎片 ×5 + 金币 <font color='#00ff00'>500 万</font> → 灵兽召唤符(雪翼雕)<br>
· 追风豹碎片 ×5 + 金币 <font color='#00ff00'>2500 万</font> → 灵兽召唤符(追风豹)<br>
· 霸天虎碎片 ×5 + 金币 <font color='#00ff00'>7500 万</font> → 灵兽召唤符(霸天虎)<br><br>

<font color='#cccccc'>▎各召唤符属性区间与满属性</font><br>
· <font color='#00ff00'>龙猫</font>：攻击 <font color='#00ff00'>1~10</font>、防御 <font color='#00ff00'>1~10</font>（满属性：攻<font color='#ffff00'>10</font> / 防<font color='#ffff00'>10</font>）<br>
· <font color='#00ff00'>雪翼雕</font>：攻击 <font color='#00ff00'>10~15</font>、防御 <font color='#00ff00'>10~15</font>（满属性：攻<font color='#ffff00'>15</font> / 防<font color='#ffff00'>15</font>）<br>
· <font color='#00ff00'>追风豹</font>：攻击 <font color='#00ff00'>16 / 18 / 20</font>、防御 <font color='#00ff00'>16 / 18 / 20</font>、武功攻击力 <font color='#00ff00'>5% / 8% / 10%</font>（满属性：攻防<font color='#ffff00'>20</font>、武功<font color='#ffff00'>10%</font>）<br>
· <font color='#00ff00'>霸天虎</font>：攻击 <font color='#00ff00'>20 / 22 / 25</font>、防御 <font color='#00ff00'>20 / 22 / 25</font>、武功攻击力 <font color='#00ff00'>15% / 20% / 25%</font>、全部气功 <font color='#00ff00'>+1 / +2</font>（满属性：攻防<font color='#ffff00'>25</font>、武功<font color='#ffff00'>25%</font>、全气功<font color='#ffff00'>+2</font>）<br><br>

<font color='#cccccc'>▎分解获得（召唤符消失，已随机属性一并消失）</font><br>
· 龙猫召唤符 → 雪翼雕碎片 ×1<br>
· 雪翼雕召唤符 → 追风豹碎片 ×1<br>
· 追风豹召唤符 → 霸天虎碎片 ×1<br>
· 霸天虎召唤符 → 雪翼雕碎片 ×124<br><br>

<font color='#ffff00'>七、其它</font><br>
· 灵兽可穿戴环、防具等；支持幻化外观<br>
· 详细口粮可在灵兽界面喂养栏查看]],
},
[8] = {
    title = "排行说明",
    content = [[<font color='#ffffff'>排行榜玩法与奖励规则</font><br><br>

<font color='#ffff00'>一、榜单与排名</font><br>
· 个人榜：<font color='#00ff00'>等级榜、武勋榜、攻击榜、金币榜</font><br>
· 排行榜<font color='#00ff00'>非实时排名</font>，排行榜刷新时间5~10分钟<br>
· 顶部展台展示当前榜<font color='#ffd83c'>前三名</font>角色形象<br>
· 点击榜上其他玩家名称可<font color='#00ff00'>查看玩家信息</font><br>
· 可切换「全部 / 正派 / 邪派 / 职业」筛选查看，<font color='#ff0000'>仅影响列表显示</font>，不影响发奖判定<br><br>

<font color='#ffff00'>二、定榜与发奖（重要）</font><br>
· 每日 <font color='#00ff00'>23:55~23:59随机时段</font>：系统对四个榜进行<font color='#ffd83c'>定榜</font>，记录前三名<br>
· 注意： <font color='#00ff00'>切勿卡点抢榜</font>可能会导致<font color='#ffd83c'>抢榜失败</font>奖励发放具体以系统定榜为主<br>
· 次日 <font color='#00ff00'>6:00</font>：按<font color='#ffd83c'>昨日定榜结果</font>，通过<font color='#00ff00'>系统邮件</font>发放奖励<br>
· <font color='#ff0000'>无需在排行榜内手动领取</font>，请到<font color='#00ff00'>邮箱</font>领取附件<br>
· 邮件有效期 <font color='#00ff00'>7 天</font>，请及时领取<br>
· 定榜与发奖时会有<font color='#00ff00'>全服公告</font><br><br>

<font color='#ffff00'>三、界面提示怎么读</font><br>
· 面板底部黄字：显示<font color='#ffd83c'>昨日定榜三甲</font>及「今日6:00邮件发奖」<br>
· 本人「排行奖励」列：<br>
　· <font color='#00ff00'>6:00 前</font>（定榜已出、邮件未发）：显示昨日定榜名次「榜1 / 榜2 / 榜3」<br>
　· <font color='#00ff00'>6:00 后</font>（新一轮开始）：显示当日实时「暂定榜1 / 暂定榜2 …」<br>
　· 未进前三：显示「未进前三」<br>
· 榜上「排行奖励」列可<font color='#00ff00'>悬停道具图标</font>查看奖励详情<br><br>

<font color='#ffff00'>四、各榜奖励（每日定榜前三）</font><br>
<font color='#cccccc'>▎等级榜 / 攻击榜 / 金币榜</font><br>
· 第1名：<font color='#00ff00'>武勋丹×1</font><br>
· 第2名：<font color='#00ff00'>武勋丹(小)×2</font><br>
· 第3名：<font color='#00ff00'>武勋丹(小)×1</font><br><br>
· 上述所有奖励<font color='#00ff00'>均可交易</font><br><br>
<font color='#cccccc'>▎武勋榜</font><br>
· 第1名：<font color='#00ff00'>强化石</font><br>
· 第2名：<font color='#00ff00'>强化石</font><br>
· 第3名：<font color='#00ff00'>强化石</font><br>


<font color='#ffff00'>五、其它</font><br>
· 同一角色可在不同榜单分别争夺前三<br>
· 展台可点「我想做榜一 / 我嫉妒他们」收起或展开前三名展示<br>
· 更详细的武勋规则见游戏说明「武勋说明」]],
},
[9] = {
    title = "首饰说明",
    content = [[<font color='#ffffff'>首饰合成 / 升级 / 加工</font><br><br>

<font color='#ffff00'>一、合成</font><br>
· 选择类型：<font color='#00ff00'>项链 / 耳环 / 戒指</font><br>
· 消耗对应碎片 <font color='#00ff00'>×200</font>，直接获得该类型<font color='#00ff00'>35级首饰</font><br>
· 碎片对应：<font color='#00ff00'>项链细绳</font>（项链）、<font color='#00ff00'>尖细耳针</font>（耳环）、<font color='#00ff00'>璀璨耀石</font>（戒指）<br>
· 碎片来源：分解对应首饰：背包回收即可（以游戏内为准）<br><br>

<font color='#ffff00'>二、升级</font><br>
· 须先从左侧背包选中要升级的<font color='#00ff00'>首饰本体</font><br>
· 再消耗<font color='#00ff00'>同类型碎片</font>升阶，每类共 <font color='#00ff00'>3 档</font>：<br>
　· 第 1 档：<font color='#00ff00'>200</font> 碎片<br>
　· 第 2 档：<font color='#00ff00'>350</font> 碎片<br>
　· 第 3 档：<font color='#00ff00'>500</font> 碎片<br>
· 首饰升级<font color='#00ff00'>不会继承</font>已加工的属性<br><br>

<font color='#ffff00'>三、加工</font><br>
· 在「加工」页选中背包里的首饰，须放入<font color='#00ff00'>强化石</font>（每次消耗 <font color='#00ff00'>×3</font>）<br>
· 可选：<font color='#00ff00'>幸运符</font>（+5% / +10% / +15% / +20% ）、<font color='#00ff00'>取玉符[防具] / 水晶符[防具] / 寒玉守护符</font><br>
· 可勾选「重新放入」；勾选元宝项消耗 <font color='#00ff00'>50 元宝</font>额外 +<font color='#00ff00'>5%</font> 成功率<br>
· 加工提升首饰<font color='#00ff00'>强化等级</font>，项链 / 耳环 / 戒指规则相同，最高 <font color='#00ff00'>10 级</font><br>
· 右侧「成功率加成」= 幸运符 + 元宝勾选等合计，<font color='#00ff00'>以界面实时显示为准</font><br><br>

<font color='#cccccc'>▎加工成功率</font><br>
· 0→1：<font color='#00ff00'>100%</font>　1→2：<font color='#00ff00'>80%</font>　2→3：<font color='#00ff00'>60%</font><br>
· 3→4：<font color='#00ff00'>60%</font>　4→5：<font color='#00ff00'>20%</font>　5→6：<font color='#00ff00'>10%</font><br>
· 6→7：<font color='#00ff00'>5%</font>　7→8：<font color='#00ff00'>3%</font>　8→9 / 9→10：<font color='#00ff00'>1%</font><br><br>

<font color='#cccccc'>▎失败规则</font><br>
· 未放取玉符 / 水晶符 / 寒玉守护符时：<font color='#ff0000'>失败可能损坏首饰</font>（加工 ≥4 级会弹窗提醒）<br>
· <font color='#00ff00'>取玉符[防具]</font>：失败改为 <font color='#00ff00'>降 1 级</font>，不损坏<br>
· <font color='#00ff00'>水晶符[防具]</font>：成功有概率 <font color='#00ff00'>+1～3 级</font>；失败 <font color='#ff0000'>降 2 级</font><br>
· <font color='#00ff00'>寒玉守护符</font>：成功有概率 +1 级；失败强化等级 <font color='#ff0000'>归零</font><br>


<font color='#ffff00'>四、其它</font><br>
· 合成、升级消耗以右侧「消耗：碎片×N」为准<br>
· 加工银两消耗以右侧「消耗：银两」为准<br>
· 碎片不足时无法合成或升级]],
},

[10] = {
    title = "常见问题",
    content = [[<font color='#ffffff'>常见问题</font><br><br>
0. 问：排行榜刷新是不是有问题？<br>
答：排行榜刷新比较吃服务器资源<font color='#00ff00'>麻衣在线人数较高</font> 排行榜刷新是延迟的。<br><br>

1. 问：自动挂机为什么老平A一下、才放武功？<br>
答：打开<font color='#00ff00'>武功</font>界面 → 自动战斗技能设置 → 释放方式选「<font color='#00ff00'>武功释放</font>」（只放武功键位，不平A）。并确认已配置自动挂机技能方案。<br><br>

2. 问：为什么设置了自动回收却不触发？<br>
答：须同时满足：① 已勾选「自动回收」；②「回收明细>>」里该道具<font color='#00ff00'>已勾选</font>；③ 滑条不低于 <font color='#00ff00'>150</font>（默认 150，表示背包满 150 格后，<font color='#00ff00'>再有新物品进包</font>才触发）；④ 未因「保留本职业」被排除。详见「回收说明」。<br><br>

3. 问：医生为什么不会群医/不给队友加血？<br>
答：打开<font color='#00ff00'>设置 → 战斗</font>，找到「<font color='#00ff00'>组队成员血量低于</font> X% 使用技能」，选「聚气疗伤」等恢复技能；须<font color='#00ff00'>已组队</font>且队友<font color='#00ff00'>在附近同屏</font>。给队友加 Buff 类技能，请在战斗页「辅助技能」里一并配置。<br><br>

4. 问：掉落播报太烦，怎么隐藏？<br>
答：打开<font color='#00ff00'>设置 → 显示</font>，勾选「<font color='#00ff00'>隐藏掉落播报</font>」。<br><br>

5. 问：如何脱离卡死？<br>
答：打开<font color='#00ff00'>设置</font> → 点击「脱离卡死」。<br><br>

6. 问：自动拾取不捡东西？<br>
答：检查随身出售/设置里「自动拾取」是否开启；并在<font color='#00ff00'>设置 → 拾取</font>里确认该物品已勾选拾取。<br><br>

7. 问：手动勾了「金刚石」为什么没全选？<br>
答：100 级及以下道具会读「回收明细」；明细未勾的具体种类不会被选中。详见「回收说明」。<br><br></font>]],


},
[11] = {
    title = "回收说明",
    content = [[<font color='#ffffff'>回收分「手动出售」和「自动回收」两套，回收明细可调整需要出售的道具。</font><br>

<font color='#ffff00'>一、手动出售</font><br>
· 手动出售按照描述勾选，<font color='#00ff00'>手动出售读取回收明细</font>。<br>
· 手动出售可选择存仓库/出售，存仓库的道具是你未勾选保留的道具，一键存仓也是同一种效果。<br>
· 例：回收明细里不勾「金刚石(武功)25」，勾选「金刚石(武功)24」时，25石存仓库，24石出售。<br>

<font color='#ffff00'>二、自动回收</font><br>
· 登录游戏需自己定义自动回收的道具，否则使用官方默认方案。<br>
· 分防具、武器、首饰、合成石四栏；<font color='#00ff00'>勾选=允许自动回收，不勾=保留</font>。勾选后立即保存。<br>
· 「默认勾选」恢复推荐方案，使用前请自行确认。<br><br>

<font color='#ffff00'>三、何时触发自动回收</font><br>
· 须同时满足：已开自动回收、明细中已勾选、背包占用格<font color='#00ff00'>≥</font>滑条设定值。<br>
· 触发时机：<font color='#00ff00'>有新物品进入背包时</font>检测；若已满设定格数，则扫描背包批量回收符合条件的道具。<br>
· 滑条「设置物品满多少格回收」可调范围 <font color='#ff0000'>150～178</font>，默认 <font color='#ff0000'>150</font>；表示背包满该格数后再有新道具进入背包才自动回收。<br><br>

<font color='#ffff00'>四、按钮说明</font><br>
· <font color='#00ff00'>保留本职业</font>：勾选后，本职业装备、通用部位（内甲/护手/靴/项链/戒指等）、本职业热血石<font color='#00ff00'>不会自动回收</font>。<br>
· <font color='#00ff00'>默认勾选</font>：恢复官方推荐方案（部分顶级/次顶级装备、石头、灵兽召唤符等默认<font color='#ff6666'>不勾</font>）。使用前请自行确认。<br>
· <font color='#00ff00'>一键全选</font>：当前列表全部勾选或全部取消（看当前是否已全选）。<br>
· <font color='#00ff00'>不选次级</font>：仅在<font color='#00ff00'>武器</font>，或<font color='#00ff00'>金刚石 / 寒玉石 / 混元金刚石 / 冰魄寒玉石</font> 的细项列表中出现；用于快速取消「次一档」道具的勾选，顶级档不受影响。<br><br>
· <font color='#00ff00'>仅卖出</font>：会直接卖出回收明细内，已经勾选部分的道具<br>
· <font color='#00ff00'>卖出存仓</font>：会直接卖出回收明细内，已经勾选部分的道具，未勾选道具存入仓库<br>
<font color='#ffff00'>五、常见问题</font><br>
· 开了自动回收没卖？→ 查明细是否勾选、滑条是否不低于 150、是否勾了「保留本职业」。<br>
· 「保留本职业」和「非本职业装备」冲突吗？→ 不冲突；前者管自动，后者管手动。]],
},
}
return config


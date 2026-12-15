
GoldenTalisman = {}

require("Envir/QuestDiary/config/VarCfg.lua")   -- 加载变量配置
local OrderNumberCleanup = require("Envir/QuestDiary/config/OrderNumberCleanup.lua")   -- 加载订单号清理配置

local DirectPurchaseAmount = 68 --直购金额

local GoldenTalismanData = {
    {itemid = 5010, itemname = "生死符", itemcont = 2, bind = 1891},
    {itemid = 124, itemname = "五色神丹", itemcont = 1, bind = 1891},
    {itemid = 233, itemname = "进宝招财猫", itemcont = 1, bind = 1891},
}

local function gxhd_new_sendmsgEx(actor, data)
    local msgdata = {msgid = "恭喜获得",data = data}
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(msgdata))
end

function GoldenTalisman.btnes(actor,btnid,type)
    
    if btnid == 1 then
        if hasbuff(actor, 9046) then
            if gethumvar(actor, VarCfg.U_GoldenTalisman_State) == 0 then
                sethumvar(actor, VarCfg.U_GoldenTalisman_State, 1)
                for i = 1, #GoldenTalismanData do
                    local item = GoldenTalismanData[i].itemid
                    local itemname = GoldenTalismanData[i].itemname
                    local itemcont = GoldenTalismanData[i].itemcont
                    local bind = GoldenTalismanData[i].bind
                    local mailMode = 1
                    giveitem(actor, item.."#"..itemcont.."#"..bind, mailMode)
                end
                
                sethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount, 2 + gethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount))
                sendmsg(actor, 9, "金符每日奖励已领取！")
                GoldenTalisman.sendGoldenTalismanData(actor)
                gxhd_new_sendmsgEx(actor, GoldenTalismanData) --发送恭喜获得消息
            else
                sendmsg(actor, 9, "每日只能领取一次!")
            end
        end
    end
    
    if btnid == 2 then
        if hasbuff(actor, 9046) then
            sendmsg(actor, 9, "不能重复购买!")
            return
        end
        
        local goldenTalismanRechargeAmount =DirectPurchaseAmount - ( gethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount) or 0)
        
        setint(actor, "金符订单号", 1)
        --print("金符直购支付23================",gettempint(actor, "金符订单号"))
        pullpay(actor,goldenTalismanRechargeAmount,type,2)
    end
    
    if btnid == 3 then
        if gethumvar(actor, VarCfg.U_GoldenTalisman_GoldState) == 1 and getint(actor, "金服额外奖励领取") == 0 then
            setint(actor, "金服额外奖励领取", 1)
            sethumvar(actor, VarCfg.U_GoldenTalisman_GoldState, 2) 
            giveitem(actor, "2#300", 1)
            sendmsg(actor, 9, "金符额外元宝赠送已领取！")
            
            GoldenTalisman.sendGoldenTalismanData(actor)
            gxhd_new_sendmsgEx(actor, {itemid = 2, itemcont = 300}) --发送恭喜获得消息
        else
            if gethumvar(actor, VarCfg.U_GoldenTalisman_GoldState) == 2 then
                sendmsg(actor, 9, "只能领取一次!")
                return
            end
            sendmsg(actor, 9, "先购买金符再领取额外元宝!")
        end
    end

end

function GoldenTalisman.onRecharge(actor, money)
    
    local rechargeAmount = tonumber(money) or 0
    local goldenTalismanRechargeAmount =DirectPurchaseAmount - ( gethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount) or 0)
    
    if getint(actor, "金符订单号") == 1 and rechargeAmount == goldenTalismanRechargeAmount then
        OrderNumberCleanup.cleanup(actor)   --清理订单号
        
        sethumvar(actor, VarCfg.U_GoldenTalisman_GoldState, 1)
        sethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount,0) --重置抵扣充值金额
        addbuff(actor, 9046)   --添加金符buff
        changemoney(actor, 2, "-", goldenTalismanRechargeAmount * 10)   --扣除元宝
        sendmsg(actor, 9, "金符直购支付成功！")
        GoldenTalisman.sendGoldenTalismanData(actor)
    end
    
end

GameEvent.add(EventCfg.onRecharge, function(actor, money, id, moneyID, rechargeType, timestamp)
    GoldenTalisman.onRecharge(actor, money)
end, GoldenTalisman)

function GoldenTalisman.sendGoldenTalismanData(actor)
    
    local goldenTalismanRechargeAmount =DirectPurchaseAmount - ( gethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount) or 0)
    
    local buffstate = 0
    if hasbuff(actor, 9046) then
        buffstate = 1
    end
    
    local sMsgData = {
        msgid = "金符", --请求头
        itemdata = GoldenTalismanData, --礼包物品
        directpurchaseamount = goldenTalismanRechargeAmount, --直购金额
        state = gethumvar(actor, VarCfg.U_GoldenTalisman_State), --状态
        goldstate = gethumvar(actor, VarCfg.U_GoldenTalisman_GoldState), --额外元宝状态
        goldstate2 = getint(actor, "金服额外奖励领取"), --金服额外奖励领取状态
        rechargeamount = gethumvar(actor, VarCfg.U_GoldenTalisman_RechargeAmount), --抵扣充值金额
        buffstate = buffstate, --buff状态
    }
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(sMsgData))
end


return GoldenTalisman
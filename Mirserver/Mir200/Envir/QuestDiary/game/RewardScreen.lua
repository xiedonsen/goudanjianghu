local RewardScreen = {}

function RewardScreen.sendRewardScreenData(actor, msgdata)
    sendmymsg(actor, 21020, 0, 0, 0, tbl2json(msgdata))
end

return RewardScreen
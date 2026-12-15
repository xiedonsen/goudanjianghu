ssrNewMessage, ssrNewMessageEx  = {}, {}
ssrNewMessage.MentorShipPanel                =  "MentorShipPanel"     --师徒
ssrNewMessage.FindApprenticePanel            =  "FindApprenticePanel" --徒弟 列表
ssrNewMessage.FindMentorPanel                =  "FindMentorPanel"     --师傅 列表 
ssrNewMessage.ShipApplyLists                 =  "ShipApplyLists"     --申请列表列表 
ssrNewMessage.MyShipApplyLists               =  "MyShipApplyLists"  --所有申请列表列表 
ssrNewMessage.MainBottom                     =  "MainBottom"     
ssrNewMessage.PCMainBottom                   =  "PCMainBottom"  
ssrNewMessage.BreakRlationship               =  "BreakRlationship"  

--pc端师徒
ssrNewMessage.PCMentorShipPanel                =  "PCMentorShipPanel"     --师徒
ssrNewMessage.PCFindApprenticePanel            =  "PCFindApprenticePanel" --徒弟 列表
ssrNewMessage.PCFindMentorPanel                =  "PCFindMentorPanel"     --师傅 列表 
ssrNewMessage.PCShipApplyLists                 =  "PCShipApplyLists"     --申请列表列表 
ssrNewMessage.PCMyShipApplyLists               =  "PCMyShipApplyLists"  --所有申请列表列表  
ssrNewMessage.PCBreakRlationship               =  "PCBreakRlationship"  

local t                       = {}
for msgName, msgID in pairs(ssrNewMessage) do
    t[msgName] = msgID
    t[msgID] = msgName

    ssrNewMessageEx[msgName] = msgID
    if type(msgID) ~= "string" then
        if string.find(msgName, "_") then
            ssrNewMessageEx[msgID] = { msgName:match "([^.]*)_(.*)" }
        else
            ssrNewMessageEx[msgID] = { msgName }
        end
    end
end
ssrNewMessage = t

return ssrNewMessage

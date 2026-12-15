AutoFightBack = class('AutoFightBack')
function AutoFightBack.main()
    SL:RegisterLUAEvent(LUA_EVENT_AUTO_FIGHT_BACK, "AutoFightBack",  AutoFightBack.OnAutoFightBack)
end

function AutoFightBack.FindFinalMaster(targetID)
    local masterID = targetID
    while SL:GetValue("ACTOR_HAVE_MASTER", masterID) do
        local tMasterID = SL:GetValue("ACTOR_MASTER_ID", masterID)
        if not tMasterID or tMasterID == 0 then
            break
        end
        masterID = tMasterID
    end
    return masterID
end

function AutoFightBack.OnAutoFightBack(attackActorID, actorID, skillID)
    -- 安全区不处理
    if SL:GetValue("ACTOR_IN_SAFE_ZONE") then
        return
    end

    -- 没有攻击者 id 不处理
    if not attackActorID or attackActorID == 0 then
        return
    end

    -- 非自动挂机不处理
    if not SL:GetValue("BATTLE_IS_AFK") then
        return
    end

    local mainPlayerID = SL:GetValue("MAIN_PLAYER_ID")
    local masterID = AutoFightBack.FindFinalMaster(actorID)

    -- 只处理打到自己或自己宠物的情况
    if masterID ~= mainPlayerID then
        return
    end

    -- 必须确实处于被攻击状态，避免开箱子/交互等误触发反击
    if not SL:GetValue("ACTOR_IS_BE_ATTACKED", actorID)
        and not SL:GetValue("ACTOR_IS_BE_ATTACKED", masterID) then
        return
    end

    -- 怪物或者人形怪不反击；但有主人的目标（如宠物）允许继续
    local attackMasterID = SL:GetValue("ACTOR_MASTER_ID", attackActorID)
    if (SL:GetValue("ACTOR_IS_HUMAN", attackActorID)
        or SL:GetValue("ACTOR_IS_MONSTER", attackActorID))
        and not (attackMasterID and attackMasterID ~= 0) then
        return
    end

    -- 已有仇恨目标就不切
    local hateID = SL:GetValue("HATE_ID")
    if hateID and SL:GetValue("ACTOR_IN_VIEW", hateID) then
        return
    end

    local attackBackID = nil

    if SL:GetValue("SETTING_PROCESS_MOD_ON_UNATTACK") == 1 then
        attackBackID = attackActorID
    elseif SL:GetValue("SETTING_PROCESS_MOD_ON_UNATTACK") == 2 then
        local dX, dY, dZ = FGUIFunction:GetRandomMovePos()
        if dX and dY and dZ then
            SL:SetValue("AUTO_INPUT_MOVE", SLDefine.INPUT_MOVETYPE.INPUT_MOVE_TYPE_AFK, dX, dY, dZ)
        end
    end

    -- 自动切模式：红名切善恶，非红名切全体
    if attackBackID and SL:GetValue("ACTOR_IS_CAN_SELECT", attackBackID) then
        -- 看攻击者的 PK 值，不是看自己
        local pkValue = SL:GetValue("ACTOR_PKVALUE", attackBackID)
        if pkValue and pkValue > 0 then
            local pkMode = SL:GetValue("PKMODE")
            -- 已是全体：保持全体，反击时不自动切善恶（手动切模式不受影响）
            if pkMode ~= SLDefine.PKMODE.ALL and pkMode ~= SLDefine.PKMODE.PKATTACK then
                SL:RequestChangePKMode(SLDefine.PKMODE.PKATTACK)
            end
        else
            local pkMode = SL:GetValue("PKMODE")
            if pkMode ~= SLDefine.PKMODE.ALL then
                SL:RequestChangePKMode(SLDefine.PKMODE.ALL)
            end
        end

        SL:SetValue("SELECT_TARGET_ID", attackBackID, SLDefine.SELECT_TARGET.SYSTEM)
        SL:SetValue("HATE_ID", attackBackID)
    end
end
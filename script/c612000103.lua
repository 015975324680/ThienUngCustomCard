--ダーク・レジスタンス・エクシード・ドラゴン
--Dark Resistance eXceed Dragon
--Scripted by Trí Dũng Song Toàn
local s,id,o=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    --eXceed Procedure: 2 Level 4 DARK Monsters
    Xyz.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsAttribute,ATTRIBUTE_DARK),4,2)
    --During your Main Phase: You can Detach 1 eXceed material from this card, then target 1 face-up monster your opponent control;
    --change it's ATK to 0, and if you do, 1 face-up monster you control gains that lost ATK.
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_ATKCHANGE)
    e1:SetType(EFFECT_TYPE_IGNITION)
    e1:SetRange(LOCATION_MZONE)
    e1:SetCost(s.atkcost)
    e1:SetTarget(s.atktg)
    e1:SetOperation(s.atkop)
    c:RegisterEffect(e1)
    --Once per turn: You can target up to 2 card in any GY and/or banishment; attach them to this card as material
    local e2=Effect.CreateEffect(c)
    e2:SetDescription(aux.Stringid(id,1))
    e2:SetType(EFFECT_TYPE_IGNITION)
    e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e2:SetRange(LOCATION_MZONE)
    e2:SetCountLimit(1)
    e2:SetTarget(s.attachtg)
    e2:SetOperation(s.attachop)
    c:RegisterEffect(e2)
    --If this card is in your GY or Banishment: You can Special Summon this card (but return it to the Extra Deck when it leaves the field),
    --then skip your next Battle Phase.
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,2))
    e3:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetRange(LOCATION_GRAVE|LOCATION_REMOVED)
    e3:SetTarget(s.sptg)
    e3:SetOperation(s.spop)
    c:RegisterEffect(e3)
    
end

--During your Main Phase: You can Detach 1 eXceed material from this card, then target 1 face-up monster your opponent control;
--change it's ATK to 0, and if you do, 1 face-up monster you control gains that lost ATK.
function s.atkcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST)
    end
    e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end

function s.atkfilter(c)
    return c:IsFaceup()
end
function s.tgfilter(c)
    return c:IsFaceup()
end
function s.atktg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    if chkc then
        return chkc:IsLocation(LOCATION_MZONE) and chkc:IsControler(1-tp) and s.atkfilter(chkc)
    end
    if chk==0 then
        return Duel.IsExistingTarget(s.atkfilter,tp,0,LOCATION_MZONE,1,nil)
            and Duel.IsExistingMatchingCard(s.atkfilter,tp,LOCATION_MZONE,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
    Duel.SelectTarget(tp,s.atkfilter,tp,0,LOCATION_MZONE,1,1,nil)
end

function s.atkop(e,tp,eg,ep,ev,re,r,rp)
    local tc=Duel.GetFirstTarget()
    if not tc or not tc:IsRelateToEffect(e) or not tc:IsFaceup() then return end
    
    local atk=tc:GetAttack()
    if atk<=0 then return end
    
    if tc:UpdateAttack(-atk,RESET_EVENT|RESETS_STANDARD) then
        Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
        local g=Duel.SelectMatchingCard(tp,s.tgfilter,tp,LOCATION_MZONE,0,1,1,nil)
        local gc=g:GetFirst()
        if gc then
            local e1=Effect.CreateEffect(e:GetHandler())
            e1:SetType(EFFECT_TYPE_SINGLE)
            e1:SetCode(EFFECT_UPDATE_ATTACK)
            e1:SetValue(atk)
            e1:SetReset(RESET_EVENT|RESETS_STANDARD)
            gc:RegisterEffect(e1)
        end
    end
end

--Once per turn: You can target up to 2 card in any GY and/or banishment; attach them to this card as material
function s.attachfilter(c,xc,tp)
    return c:IsCanBeEffectTarget() and c:IsCanBeXyzMaterial(xc,tp,REASON_EFFECT)
end
function s.attachtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
    local c=e:GetHandler()
    if chkc then return chkc:IsOnField() and s.attachfilter(chkc,c,tp) end
    if chk==0 then return Duel.IsExistingTarget(s.attachfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,LOCATION_GRAVE|LOCATION_REMOVED,1,nil,c,tp) end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
    local g=Duel.SelectTarget(tp,s.attachfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,LOCATION_GRAVE|LOCATION_REMOVED,1,2,nil,c,tp)
    local tc1,tc2=g:GetFirst(),g:GetNext()
    Duel.SetChainLimit(function(e,rp,tp) local rc=e:GetHandler() return rc~=tc1 and rc~=tc2 end)
end
function s.attachop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) or c:IsImmuneToEffect(e) then return end
    local tg=Duel.GetTargetCards(e):Filter(s.attachfilter,nil,c,tp):Remove(Card.IsImmuneToEffect,nil,e)
    if #tg>0 then
        Duel.Overlay(c,tg,true)
    end
end

--If this card is in your GY or Banishment: You can Special Summon this card (but return it to the Extra Deck when it leaves the field),
--then skip your next Battle Phase.
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
            and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,c,1,0,0)
end

function s.spop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    if not c:IsCanBeSpecialSummoned(e,0,tp,false,false) then return end
    if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
    if Duel.SpecialSummon(c,0,tp,tp,false,false,POS_FACEUP)>0 then
        --Return it to the Extra Deck when it leaves the field
        local e1=Effect.CreateEffect(c)
        e1:SetDescription(aux.Stringid(id,3))
        e1:SetType(EFFECT_TYPE_SINGLE)
        e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_CLIENT_HINT)
        e1:SetCode(EFFECT_LEAVE_FIELD_REDIRECT)
        e1:SetValue(LOCATION_DECKBOT)
        e1:SetReset(RESET_EVENT|RESETS_REDIRECT)
        c:RegisterEffect(e1,true)
        
        --Skip your next Battle Phase
        local e1=Effect.CreateEffect(c)
        e1:SetType(EFFECT_TYPE_FIELD)
        e1:SetCode(EFFECT_SKIP_BP)
        e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
        e1:SetTargetRange(1,0)
        if Duel.IsTurnPlayer(tp) and Duel.IsBattlePhase() then
            e1:SetLabel(Duel.GetTurnCount())
            e1:SetCondition(function(e) return Duel.GetTurnCount()~=e:GetLabel() end)
            e1:SetReset(RESET_PHASE|PHASE_BATTLE|RESET_SELF_TURN,2)
        else
            e1:SetReset(RESET_PHASE|PHASE_BATTLE|RESET_SELF_TURN,1)
        end
            Duel.RegisterEffect(e1,tp)
    end
end



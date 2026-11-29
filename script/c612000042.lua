-- add OCG card name
--Digimon Divine Arresterdramon
local s,id,o=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    --Fusion Procedure: 1 "Arresterdramon" or "Arresterderdramon" monster + 2 "Dimon" and/or "Seven Knight" monster
    Fusion.AddProcMixN(c,true,true,s.matfilter,1,s.matfilter2,2)
    --Contact Fusion
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_FIELD)
    e1:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e1:SetCode(EFFECT_SPSUMMON_PROC)
    e1:SetRange(LOCATION_EXTRA)
    e1:SetCondition(s.hspcon)
    e1:SetTarget(s.hsptg)
    e1:SetOperation(s.hspop)
    c:RegisterEffect(e1)
    --battle Indestructable
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e2:SetValue(1)
    c:RegisterEffect(e2)
    --Unaffected by Opponent Card Effects
    local e3=Effect.CreateEffect(c)
    e3:SetType(EFFECT_TYPE_SINGLE)
    e3:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e3:SetRange(LOCATION_MZONE)
    e3:SetCode(EFFECT_IMMUNE_EFFECT)
    e3:SetValue(s.unval)
    c:RegisterEffect(e3)
    --Your opponent cannot Tribute Monsters you controls
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_FIELD)
    e4:SetProperty(EFFECT_FLAG_PLAYER_TARGET+EFFECT_FLAG_IGNORE_IMMUNE+EFFECT_FLAG_SET_AVAILABLE)
    e4:SetCode(EFFECT_UNRELEASABLE_SUM)
    e4:SetRange(LOCATION_MZONE)
    e4:SetTargetRange(0,LOCATION_MZONE)
    e4:SetTarget(function(_,tc)return tc:IsMonster()end)
    e4:SetValue(1)
    c:RegisterEffect(e4)
    local e5=e4:Clone()
    e5:SetCode(EFFECT_UNRELEASABLE_NONSUM)
    c:RegisterEffect(e5)
    --Cannot be Negated
    local e6=Effect.CreateEffect(c)
    e6:SetType(EFFECT_TYPE_FIELD)
    e6:SetCode(EFFECT_CANNOT_INACTIVATE)
    e6:SetRange(LOCATION_SZONE)
    e6:SetCondition(s.inNegAblecon)
    e6:SetValue(s.effectfilter)
    c:RegisterEffect(e6)
    local e7=Effect.CreateEffect(c)
    e7:SetType(EFFECT_TYPE_FIELD)
    e7:SetCode(EFFECT_CANNOT_DISEFFECT)
    e7:SetRange(LOCATION_SZONE)
    e7:SetCondition(s.inNegAblecon)
    e7:SetValue(s.effectfilter)
    c:RegisterEffect(e7)
    --During your Main Phase, if this card is in your GY or Banishment:
    --You can Special Summon this card, and any number of "Digimon", "Seven Knight", and/or "Arresterdramon" monsters,
    --from your GY and/or Banishment (even if face-down),
    --and if you do, take 1000 damage for each monster Special Summoned by this effect.
    local e8=Effect.CreateEffect(c)
    e8:SetCategory(CATEGORY_SPECIAL_SUMMON+CATEGORY_LEAVE_GRAVE)
    e8:SetType(EFFECT_TYPE_IGNITION)
    e8:SetProperty(EFFECT_FLAG_SET_AVAILABLE)
    e8:SetRange(LOCATION_GRAVE|LOCATION_REMOVED)
    e8:SetTarget(s.spselftg)
    e8:SetOperation(s.spselfop)
    c:RegisterEffect(e8)
    
end
s.listed_series={0x821,0x823,0x825,0x826}

--Fusion Materials
function s.matfilter(c,fc,sumtype,tp)
    return c:IsSetCard({0x825,0x826},fc,sumtype,tp)
end

function s.matfilter2(c,fc,sumtype,tp)
    return c:IsSetCard({0x821,0x823},fc,sumtype,tp)
end

--Contact Fusion
function s.hspfilter(c,tp,sc)
    return c:IsCode(612000017) and c:IsFaceup() and c:GetEquipGroup():IsExists(Card.IsOriginalCode,1,nil,612000018)
        and c:IsAbleToRemoveAsCost() and Duel.GetLocationCountFromEx(tp,tp,c,sc)>0
end
function s.hspcon(e,c)
    if c==nil then return true end
    local tp=c:GetControler()
    return Duel.IsExistingMatchingCard(s.hspfilter,tp,LOCATION_MZONE,0,1,nil,tp,c)
end
function s.hsptg(e,tp,eg,ep,ev,re,r,rp,chk,c)
    local g=Duel.GetMatchingGroup(s.hspfilter,tp,LOCATION_MZONE,0,nil,tp,c)
    if #g==0 then return false end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
    local sg=g:Select(tp,1,1,nil)
    if #sg==0 then return false end
    sg:KeepAlive()
    e:SetLabelObject(sg)
    return true
end
function s.hspop(e,tp,eg,ep,ev,re,r,rp,c)
    local g=e:GetLabelObject()
    c:SetMaterial(g)
    if not g then return end
    Duel.Remove(g,POS_FACEUP,REASON_COST|REASON_MATERIAL)
    g:DeleteGroup()
    e:SetLabelObject(nil)
end

--Unaffected by Opponent Card Effects
function s.unval(e,te)
    return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

--Cannot be Negated
function s.inNegAblecon(e)
    local tp=e:GetHandlerPlayer()
    return Duel.GetLP(tp)<=Duel.GetLP(1-tp) and e:GetHandler():IsSynchroSummoned()
end
function s.effectfilter(e,ct)
    local p=e:GetHandler():GetControler()
    local te,tp,loc=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT,CHAININFO_TRIGGERING_PLAYER,CHAININFO_TRIGGERING_LOCATION)
    return p==tp and te:GetHandler():IsFaceup() and loc&LOCATION_ONFIELD~=0
end

--Special Summon itself
function s.spfilter(c,e,tp,sc)
    return c~=sc
        and c:IsMonster()
        and (c:IsSetCard(0x821) or c:IsSetCard(0x823) or c:IsSetCard(0x825) or c:IsSetCard(0x826))
        and c:IsCanBeSpecialSummoned(e,0,tp,true,true)
end
function s.spselftg(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then
        return c:IsCanBeSpecialSummoned(e,0,tp,true,true)
    end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end

function s.spselfop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    if not c:IsRelateToEffect(e) then return end
    if not c:IsCanBeSpecialSummoned(e,0,tp,true,true) then return end
    
    local g=Duel.GetMatchingGroup(s.spfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,nil,e,tp,c)

    if Duel.SpecialSummonStep(c,0,tp,tp,true,true,POS_FACEUP) then
        local ct=1
        local sg=Group.CreateGroup()
        sg:AddCard(c)

        if #g>0 and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
            local max=Duel.GetLocationCount(tp,LOCATION_MZONE)
            local sg2=g:Select(tp,0,math.min(#g,max),nil)
            local sum=Duel.SpecialSummon(sg2,0,tp,tp,true,true,POS_FACEUP)
            ct=ct+sum
        end

        Duel.SpecialSummonComplete()
        Duel.Damage(tp,ct*1000,REASON_EFFECT)
    end
end


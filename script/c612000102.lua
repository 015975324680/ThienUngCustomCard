--クリアウィング・テンペスト・シンクロ・ドラゴン
--Clear Wing Tempest Synchro Dragon
--Scripted by Trí Dũng Song Toàn
local s,id,o=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    --Syschro Procedure: 1 Tuner + 1+ non-Tuner Monster
    Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
    --When your Dragon-type Monster you control declares an attack to your opponent's monster:
    --You can send that opponent's monster to the GY, and if you do, your battling monster gain ATK/DEF equal to the ATK/DEF of that monster
    local e1=Effect.CreateEffect(c)
    e1:SetDescription(aux.Stringid(id,0))
    e1:SetCategory(CATEGORY_TOGRAVE+CATEGORY_ATKCHANGE+CATEGORY_DEFCHANGE)
    e1:SetType(EFFECT_TYPE_FIELD+EFFECT_TYPE_TRIGGER_O)
    e1:SetCode(EVENT_ATTACK_ANNOUNCE)
    e1:SetRange(LOCATION_MZONE)
    e1:SetLabel(id)
    e1:SetCondition(s.attackcon)
    e1:SetTarget(s.attacktg)
    e1:SetOperation(s.attackop)
    c:RegisterEffect(e1)
    --If this card is in your GY or Banishment: You can shuffle 1 card in your Hand into the Deck; Special Summon this card
    local e3=Effect.CreateEffect(c)
    e3:SetDescription(aux.Stringid(id,1))
    e3:SetType(EFFECT_TYPE_IGNITION)
    e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
    e3:SetRange(LOCATION_GRAVE|LOCATION_REMOVED)
    e3:SetCost(s.spselfcost)
    e3:SetTarget(s.spselftg)
    e3:SetOperation(s.spselfop)
    c:RegisterEffect(e3)
    --While you control "Supreme King Z-ARC", this effect and its activation cannot be negated
    aux.GlobalCheck(s,function()
        local ge1=Effect.CreateEffect(c)
        ge1:SetType(EFFECT_TYPE_FIELD)
        ge1:SetCode(EFFECT_CANNOT_INACTIVATE)
        ge1:SetValue(s.inactfilter)
        Duel.RegisterEffect(ge1,0)
        local ge2=ge1:Clone()
        ge2:SetCode(EFFECT_CANNOT_DISEFFECT)
        Duel.RegisterEffect(ge2,0)
    end)
end
s.listed_names={id,13331639}

function s.attackcon(e,tp,eg,ep,ev,re,r,rp)
    local a=Duel.GetAttacker()
    local d=Duel.GetAttackTarget()
    return a and a:IsFaceup() and a:IsControler(tp) and a:IsRace(RACE_DRAGON)
        and d and d:IsControler(1-tp)
end

function s.attacktg(e,tp,eg,ep,ev,re,r,rp,chk)
    local d=Duel.GetAttackTarget()
    if chk==0 then
        return d and d:IsAbleToGrave()
    end
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,d,1,0,0)
end
function s.gettextatkdef(c)
    if not c then return 0, 0 end
    local atk = c:GetTextAttack()
    local def = c:GetTextDefense()
    return atk > 0 and atk or 0, def > 0 and def or 0
end
function s.attackop(e,tp,eg,ep,ev,re,r,rp)
    local a=Duel.GetAttacker()
    local d=Duel.GetAttackTarget()
    if not (d and d:IsRelateToBattle() and d:IsControler(1-tp)) then return end
    
    local atk, def = s.gettextatkdef(d)
    
    if Duel.SendtoGrave(d,REASON_EFFECT)>0 then
        Debug.Message("Sent to the GY")
        
        if d:IsLocation(LOCATION_GRAVE) then
            Debug.Message("Location GY")
            
            if a:IsFaceup() and a:IsLocation(LOCATION_MZONE) and a:IsControler(tp) then
                Debug.Message("Attacker Face-up and Location MZone")
                Debug.Message(atk)
                Debug.Message(def)
                
                local c=e:GetHandler()
                local e1=Effect.CreateEffect(c)
                e1:SetType(EFFECT_TYPE_SINGLE)
                e1:SetCode(EFFECT_UPDATE_ATTACK)
                e1:SetValue(atk)
                e1:SetReset(RESET_EVENT+RESETS_STANDARD)
                a:RegisterEffect(e1)
                
                local e2=Effect.CreateEffect(c)
                e2:SetType(EFFECT_TYPE_SINGLE)
                e2:SetCode(EFFECT_UPDATE_DEFENSE)
                e2:SetValue(def)
                e2:SetReset(RESET_EVENT+RESETS_STANDARD)
                a:RegisterEffect(e2)
            end
        end
    end
end
--While you control "Supreme King Z-ARC", this effect and its activation cannot be negated
function s.zarcfilter(c)
    return c:IsFaceup() and c:IsCode(13331639)
end
function s.inactfilter(e,ct)
    local te=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_EFFECT)
    if te:GetLabel()~=id then return false end
    local tp=Duel.GetChainInfo(ct,CHAININFO_TRIGGERING_PLAYER)
    return Duel.IsExistingMatchingCard(s.zarcfilter,tp,LOCATION_ONFIELD,0,1,nil)
end

--If this card is in your GY or Banishment: You can shuffle 1 card in your Hand into the Deck; Special Summon this card
function s.spselfcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then
        return Duel.IsExistingMatchingCard(Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,nil)
    end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TODECK)
    local g=Duel.SelectMatchingCard(tp,Card.IsAbleToDeck,tp,LOCATION_HAND,0,1,1,nil)
    Duel.SendtoDeck(g,nil,SEQ_DECKSHUFFLE,REASON_COST)
end
function s.spselftg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and e:GetHandler():IsCanBeSpecialSummoned(e,0,tp,false,false) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,e:GetHandler(),1,0,0)
end
function s.spselfop(e,tp,eg,ep,ev,re,r,rp)
    if e:GetHandler():IsRelateToEffect(e) then
        Duel.SpecialSummon(e:GetHandler(),0,tp,tp,false,false,POS_FACEUP)
    end
end
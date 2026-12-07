--覇王虚竜ズァーク
--Supreme King Phantasma Dragon Z-ARC
--Bá Vương Hư Long Z-ARC
--Scripted by Trí Dũng Song Toàn
local s,id,o=GetID()
function s.initial_effect(c)
    c:EnableReviveLimit()
    
    -------------------- Summon Procedure --------------------
    
    --Pendulum Procedure
    Pendulum.AddProcedure(c,true)
    --Fusion Material
    local fe=Effect.CreateEffect(c)
    fe:SetType(EFFECT_TYPE_SINGLE)
    fe:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    fe:SetCode(EFFECT_FUSION_MATERIAL)
    fe:SetCondition(s.fscon)
    c:RegisterEffect(fe)
    s.min_material_count=0
    s.max_material_count=0
    --Tōgō shōkan
    local e0=Effect.CreateEffect(c)
    e0:SetDescription(aux.Stringid(id,0))
    e0:SetType(EFFECT_TYPE_FIELD)
    e0:SetCode(EFFECT_SPSUMMON_PROC)
    e0:SetProperty(EFFECT_FLAG_UNCOPYABLE)
    e0:SetRange(LOCATION_EXTRA)
    e0:SetValue(SUMMON_TYPE_FUSION+SUMMON_TYPE_SYNCHRO+SUMMON_TYPE_XYZ+SUMMON_TYPE_PENDULUM)
    e0:SetCondition(s.lispcon)
    e0:SetTarget(s.lisptg)
    e0:SetOperation(s.lispop)
    c:RegisterEffect(e0)
    --Level/Rank
    local e1=Effect.CreateEffect(c)
    e1:SetType(EFFECT_TYPE_SINGLE)
    e1:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e1:SetCode(EFFECT_RANK_LEVEL_S)
    c:RegisterEffect(e1)
    --splimit
    local e2=Effect.CreateEffect(c)
    e2:SetType(EFFECT_TYPE_SINGLE)
    e2:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_UNCOPYABLE)
    e2:SetCode(EFFECT_SPSUMMON_CONDITION)
    e2:SetValue(s.splimit)
    c:RegisterEffect(e2)
    
    -------------------- Pendulum Effect --------------------
    
    --During your Main Phase: You can Special Summon any number of Dragon Monster from your GY and/or Banishment,
    --then destroy this card, and if you do, skip your next Battle Phase
    local e5=Effect.CreateEffect(c)
    e5:SetDescription(aux.Stringid(id,0))
    e5:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e5:SetType(EFFECT_TYPE_IGNITION)
    e5:SetCountLimit(1,{id,1})
    e5:SetRange(LOCATION_PZONE)
    e5:SetTarget(s.spPentg)
    e5:SetOperation(s.spPenop)
    c:RegisterEffect(e5)
    
    -------------------- Monster Effect --------------------
    
    --This card's name becomes "Supreme King Dragon Z-ARC" while on the field
    local e8=Effect.CreateEffect(c)
    e8:SetType(EFFECT_TYPE_SINGLE)
    e8:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e8:SetCode(EFFECT_CHANGE_CODE)
    e8:SetRange(LOCATION_ONFIELD)
    e8:SetValue(13331639)
    c:RegisterEffect(e8)
    --If this card is Special Summoned: You can send all Monsters your opponent controls to the GY
    local e9=Effect.CreateEffect(c)
    e9:SetDescription(aux.Stringid(id,3))
    e9:SetCategory(CATEGORY_TOGRAVE)
    e9:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e9:SetCode(EVENT_SPSUMMON_SUCCESS)
    e9:SetProperty(EFFECT_FLAG_DAMAGE_STEP+EFFECT_FLAG_DELAY)
    e9:SetCost(s.sendgycost)
    e9:SetTarget(s.sendgytg)
    e9:SetOperation(s.sendgyop)
    c:RegisterEffect(e9)
    --Cannot be destroyed
    local e10=Effect.CreateEffect(c)
    e10:SetType(EFFECT_TYPE_SINGLE)
    e10:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e10:SetRange(LOCATION_MZONE)
    e10:SetCode(EFFECT_INDESTRUCTABLE_BATTLE)
    e10:SetValue(1)
    c:RegisterEffect(e10)
    --also unaffected by other cards' effects
    local e11=Effect.CreateEffect(c)
    e11:SetType(EFFECT_TYPE_SINGLE)
    e11:SetCode(EFFECT_IMMUNE_EFFECT)
    e11:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
    e11:SetRange(LOCATION_MZONE)
    e11:SetValue(s.immunefilter)
    c:RegisterEffect(e11)
    --Your opponent cannot tribute Dragon Monster you controls
    local e12=Effect.CreateEffect(c)
    e12:SetType(EFFECT_TYPE_FIELD)
    e12:SetCode(EFFECT_CANNOT_RELEASE)
    e12:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e12:SetRange(LOCATION_MZONE)
    e12:SetTargetRange(0,1)
    e12:SetTarget(function(e,c)
                        return c:IsControler(e:GetHandlerPlayer()) and c:IsRace(RACE_DRAGON)end)
    c:RegisterEffect(e12)
    --If this card destroys an opponent's monster by battle:
    --You can Special Summon up to 2 Dragon Monster from your Face-up Extra, GY, and/or Banishment
    local e13=Effect.CreateEffect(c)
    e13:SetDescription(aux.Stringid(id,2))
    e13:SetCategory(CATEGORY_SPECIAL_SUMMON)
    e13:SetType(EFFECT_TYPE_SINGLE+EFFECT_TYPE_TRIGGER_O)
    e13:SetProperty(EFFECT_FLAG_DELAY)
    e13:SetCode(EVENT_BATTLE_DESTROYING)
    e13:SetCondition(aux.bdocon)
    e13:SetTarget(s.spDragontg)
    e13:SetOperation(s.spDragonop)
    c:RegisterEffect(e13)
    --If this card is in your GY or Banishment: You can pay 4000 LP; Place this card in your Pendulum Zone
    local e14=Effect.CreateEffect(c)
    e14:SetDescription(aux.Stringid(id,0))
    e14:SetCategory(CATEGORY_LEAVE_GRAVE)
    e14:SetType(EFFECT_TYPE_IGNITION)
    e14:SetRange(LOCATION_GRAVE|LOCATION_REMOVED)
    e14:SetCost(s.pzcost)
    e14:SetTarget(s.pztg)
    e14:SetOperation(s.pzop)
    c:RegisterEffect(e14)
    
    -------------------- Floodgate Effect --------------------
    
    -- Pendulum Effect --
    
    --Your opponent cannot activate Monster effects in their Hand during their turn only
    local e16=Effect.CreateEffect(c)
    e16:SetType(EFFECT_TYPE_FIELD)
    e16:SetCode(EFFECT_CANNOT_ACTIVATE)
    e16:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e16:SetRange(LOCATION_PZONE)
    e16:SetTargetRange(0,1)
    e16:SetValue(function(e,re,tp) return tp==1-e:GetHandlerPlayer()
            and re:IsActiveType(TYPE_MONSTER) and re:GetHandler():IsLocation(LOCATION_HAND)
                end)
    e16:SetCondition(function(e) return Duel.IsTurnPlayer(1-e:GetHandlerPlayer()) end)
    c:RegisterEffect(e16)
    --Your opponent cannot Set Spells/Traps card during their turn only
    local e17=Effect.CreateEffect(c)
    e17:SetType(EFFECT_TYPE_FIELD)
    e17:SetCode(EFFECT_CANNOT_SSET)
    e17:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e17:SetRange(LOCATION_PZONE)
    e17:SetTargetRange(0,1)
    e17:SetCondition(function(e)
                        return Duel.IsTurnPlayer(1-e:GetHandlerPlayer())
                            end)
    c:RegisterEffect(e17)
    
    -- Monster Effect --
    
    --While there are other Fusion, Synchro, eXceed, and Pendulum Dragon Monster on your Field,
    --your opponent cannot activate Spells/Traps cards and Monsters effect fromm their Hand, and its effects from their GY
    local e18=Effect.CreateEffect(c)
    e18:SetType(EFFECT_TYPE_FIELD)
    e18:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e18:SetCode(EFFECT_CANNOT_ACTIVATE)
    e18:SetRange(LOCATION_MZONE)
    e18:SetTargetRange(0,1)
    e18:SetCondition(s.actcon)
    e18:SetValue(s.aclimit)
    c:RegisterEffect(e18)
    --also they cannot Set Spells/Traps cards
    local e19=Effect.CreateEffect(c)
    e19:SetType(EFFECT_TYPE_FIELD)
    e19:SetCode(EFFECT_CANNOT_SSET)
    e19:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
    e19:SetRange(LOCATION_MZONE)
    e19:SetTargetRange(0,1)
    e19:SetCondition(s.actcon)
    c:RegisterEffect(e19)
    
end
s.listed_series={0xf8,0x20f8}
s.listed_names={76794549}

-------------------- Summon Procedure --------------------

--fusion material
function s.fscon(e,g,gc,chkfnf)
    if g==nil then return true end
    return false
end

--Tōgō shōkan
function s.matfilter1(c,sg) return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsCanBeFusionMaterial()  and c:IsType(TYPE_FUSION) end
function s.matfilter2(c,sg) return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsCanBeSynchroMaterial()  and c:IsType(TYPE_SYNCHRO) end
function s.matfilter3(c,sg) return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsCanBeXyzMaterial()  and c:IsType(TYPE_XYZ) end
function s.matfilter4(c,sg) return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsType(TYPE_PENDULUM) and not c:IsForbidden() end

function s.lirescon(sg,e,tp,mg)
    return aux.ChkfMMZ(1)(sg,e,tp,mg) 
        and sg:IsExists(s.matfilter1,1,nil,sg)
        and sg:IsExists(s.matfilter2,1,nil,sg)
        and sg:IsExists(s.matfilter3,1,nil,sg)
        and sg:IsExists(s.matfilter4,1,nil,sg)
end
function s.lispcon(e,c)
    local c=e:GetHandler()
    if c==nil then return true end
    local tp=c:GetControler()
    local rg1=Duel.GetMatchingGroup(s.matfilter1,tp,LOCATION_MZONE,0,c)
    local rg2=Duel.GetMatchingGroup(s.matfilter2,tp,LOCATION_MZONE,0,c)
    local rg3=Duel.GetMatchingGroup(s.matfilter3,tp,LOCATION_MZONE,0,c)
    local rg4=Duel.GetMatchingGroup(s.matfilter4,tp,LOCATION_MZONE,0,c)
    local rg=rg1:Clone()
    rg:Merge(rg2)
    rg:Merge(rg3)
    rg:Merge(rg4)
    return Duel.GetLocationCount(tp,LOCATION_MZONE)>-1 and #rg1>0 and #rg2>0 and #rg3>0 and #rg4>0
        and aux.SelectUnselectGroup(rg,e,tp,4,4,s.lirescon,0)
end
function s.lisptg(e,tp,eg,ep,ev,re,r,rp,c)
    local c=e:GetHandler()
    local rg=Duel.GetMatchingGroup(s.matfilter1,tp,LOCATION_MZONE,0,c)
    rg:Merge(Duel.GetMatchingGroup(s.matfilter2,tp,LOCATION_MZONE,0,c))
    rg:Merge(Duel.GetMatchingGroup(s.matfilter3,tp,LOCATION_MZONE,0,c))
    rg:Merge(Duel.GetMatchingGroup(s.matfilter4,tp,LOCATION_MZONE,0,c))
    local g=aux.SelectUnselectGroup(rg,e,tp,4,4,s.lirescon,1,tp,534,nil,nil,true)
    if #g>0 then
        g:KeepAlive()
        e:SetLabelObject(g)
        return true
    end
    return false
end
function s.lispop(e,tp,eg,ep,ev,re,r,rp,c)
    local c=e:GetHandler()
    local g=e:GetLabelObject()
    if not g then return end
    c:SetMaterial(g)
    Duel.Remove(g,POS_FACEUP,REASON_COST+REASON_MATERIAL+REASON_FUSION+REASON_SYNCHRO+REASON_XYZ)
    c:CompleteProcedure()
    g:DeleteGroup()
end

--splimit
function s.splimit(e,se,sp,st)
    local code=Duel.GetChainInfo(0,CHAININFO_TRIGGERING_CODE)
    return (st==SUMMON_TYPE_PENDULUM)
        or se:GetHandler():IsCode(76794549)
        or se:GetHandler():IsCode(612000110)
        or code==76794549
        or code==612000110
        
        or se:GetHandler():IsCode(611100502)
        or code==611100502
end

-------------------- Pendulum Effect --------------------

--During your Main Phase: You can Special Summon any number of Dragon Monster from your GY and/or Banishment,
--then destroy this card, and if you do, skip your next Battle Phase
function s.spPenfilter(c,e,tp)
    return c:IsFaceup() and c:IsRace(RACE_DRAGON) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.spPentg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
        and Duel.IsExistingMatchingCard(s.spPenfilter,tp,LOCATION_REMOVED|LOCATION_GRAVE,0,1,nil,e,tp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_REMOVED|LOCATION_GRAVE)
end
function s.spPenop(e,tp,eg,ep,ev,re,r,rp)
    local c=e:GetHandler()
    local ft=Duel.GetLocationCount(tp,LOCATION_MZONE)
    if ft<=0 then return end
    if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then ft = 1 end
    Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
    local g=Duel.SelectMatchingCard(tp,s.spPenfilter,tp,LOCATION_REMOVED|LOCATION_GRAVE,0,1,ft,nil,e,tp)
    if #g>0 then
        if Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)>0 then
            if Duel.Destroy(c,REASON_EFFECT)>0 then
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
    end
end

-------------------- Monster Effect --------------------

--If this card is Special Summoned: You can send all Monsters your opponent controls to the GY
function s.sendgycost(e,tp,eg,ep,ev,re,r,rp,chk)
    local c=e:GetHandler()
    if chk==0 then return c:GetAttackAnnouncedCount()==0 end
    local e4=Effect.CreateEffect(c)
    e4:SetType(EFFECT_TYPE_SINGLE)
    e4:SetCode(EFFECT_CANNOT_ATTACK)
    e4:SetProperty(EFFECT_FLAG_CANNOT_DISABLE+EFFECT_FLAG_OATH)
    e4:SetReset(RESET_EVENT+RESETS_STANDARD+RESET_PHASE+PHASE_END)
    c:RegisterEffect(e4,true)
end
function s.sendgytg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(aux.TRUE,tp,0,LOCATION_MZONE,1,e:GetHandler()) end
    local sg=Duel.GetMatchingGroup(aux.TRUE,tp,0,LOCATION_MZONE,e:GetHandler())
    Duel.SetOperationInfo(0,CATEGORY_TOGRAVE,sg,#sg,0,0)
end
function s.sendgyop(e,tp,eg,ep,ev,re,r,rp)
    local g=Duel.SelectMatchingCard(tp,nil,tp,0,LOCATION_MZONE,1,15,nil)
    if #g>0 then
        Duel.SendtoGrave(g,REASON_EFFECT)
    end
end

--also unaffected by other cards' effects
function s.immunefilter(e,te)
    return te:GetOwner()~=e:GetOwner()
end

--If this card destroys an opponent's monster by battle:
--You can Special Summon up to 2 Dragon Monster from your Face-up Extra, GY, and/or Banishment
function s.spDragonfilter(c,e,tp)
    if not (c:IsRace(RACE_DRAGON) and c:IsFaceup() and c:IsCanBeSpecialSummoned(e,0,tp,false,false,POS_FACEUP)) then return false end
    return (c:IsLocation(LOCATION_EXTRA) and Duel.GetLocationCountFromEx(tp,tp,nil,c)>0) or
        ((c:IsLocation(LOCATION_GRAVE) or c:IsLocation(LOCATION_REMOVED)) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0)
end
function s.spDragontg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.IsExistingMatchingCard(s.spDragonfilter,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED,0,1,nil,e,tp,rp) end
    Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_EXTRA+LOCATION_GRAVE+LOCATION_REMOVED)
end

function s.exmmzfilter(c)
    return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ)
end
function s.exlinkmzfilter(c)
    return c:IsLocation(LOCATION_EXTRA) and c:IsFaceup() and c:IsType(TYPE_PENDULUM|TYPE_LINK)
end
function s.nonexmzfilter(c)
    return (c:IsLocation(LOCATION_GRAVE) or c:IsLocation(LOCATION_REMOVED)) and c:IsFaceup()
        and c:IsType(TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ|TYPE_PENDULUM|TYPE_LINK)
end

function s.rescon(ft1,ft2,ft3,ft4,ft)
    return function(sg,e,tp,mg)
        local nonexpct=sg:FilterCount(s.nonexmzfilter,nil,LOCATION_GRAVE|LOCATION_REMOVED)
        local exnpct=sg:FilterCount(s.exmmzfilter,nil,LOCATION_EXTRA)
        local expct=sg:FilterCount(s.exlinkmzfilter,nil,LOCATION_EXTRA)
        
        local exct=sg:FilterCount(Card.IsLocation,nil,LOCATION_EXTRA|LOCATION_GRAVE|LOCATION_REMOVED)
        
        local res=ft1>=nonexpct and ft3>=exnpct and ft4>=expct
        return res,not res
    end
end
function s.spDragonop(e,tp,eg,ep,ev,re,r,rp)
    local ft1=Duel.GetLocationCount(tp,LOCATION_MZONE)
    local ft2=Duel.GetLocationCountFromEx(tp)
    local ft3=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_FUSION|TYPE_SYNCHRO|TYPE_XYZ)
    local ft4=Duel.GetLocationCountFromEx(tp,tp,nil,TYPE_PENDULUM|TYPE_LINK)
    
    local ft=math.min(Duel.GetMZoneCount(tp),2)
    
    if Duel.IsPlayerAffectedByEffect(tp,CARD_BLUEEYES_SPIRIT) then
        if ft1>0 then ft1=1 end
        if ft2>0 then ft2=1 end
        if ft3>0 then ft3=1 end
        if ft4>0 then ft4=1 end
        ft=1
    end
    
    local ect=aux.CheckSummonGate(tp)
    if ect then
        ft1=math.min(ect,ft1)
        ft2=math.min(ect,ft2)
        ft3=math.min(ect,ft3)
        ft4=math.min(ect,ft4)
    end
    
    local loc=0
    if ft1>0 then loc=loc|LOCATION_GRAVE|LOCATION_REMOVED end
    if ft2>0 or ft3>0 or ft4>0 then loc=loc|LOCATION_EXTRA end
    if loc==0 then return end
    
    local sg=Duel.GetMatchingGroup(s.spDragonfilter,tp,loc,0,nil,e,tp)
    if #sg==0 then return end
    
    local rg=aux.SelectUnselectGroup(sg,e,tp,1,ft,s.rescon(ft1,ft2,ft3,ft4,ft),1,tp,HINTMSG_SPSUMMON)
    Duel.SpecialSummon(rg,0,tp,tp,false,false,POS_FACEUP)
end

--If this card is in your GY or Banishment: You can pay 4000 LP; Place this card in your Pendulum Zone
function s.pzcost(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckLPCost(tp,4000) end
    Duel.PayLPCost(tp,4000)
end
function s.pztg(e,tp,eg,ep,ev,re,r,rp,chk)
    if chk==0 then return Duel.CheckPendulumZones(tp) end
end
function s.pzop(e,tp,eg,ep,ev,re,r,rp)
    if not Duel.CheckPendulumZones(tp) then return end
    local c=e:GetHandler()
    if c:IsRelateToEffect(e) then
        Duel.MoveToField(c,tp,tp,LOCATION_PZONE,POS_FACEUP,true)
    end
end

-------------------- Floodgate Effect --------------------

--Condition: While there are other Fusion, Synchro, eXceed, and Pendulum Dragon Monster on your Field
function s.fusfilter(c) return c:IsFaceup() and c:IsType(TYPE_FUSION) and c:IsRace(RACE_DRAGON) end
function s.synfilter(c) return c:IsFaceup() and c:IsType(TYPE_SYNCHRO) and c:IsRace(RACE_DRAGON) end
function s.xyzfilter(c) return c:IsFaceup() and c:IsType(TYPE_XYZ) and c:IsRace(RACE_DRAGON) end
function s.penfilter(c) return c:IsFaceup() and c:IsType(TYPE_PENDULUM) and c:IsRace(RACE_DRAGON) end
function s.actcon(e)
    local tp=e:GetHandlerPlayer()
    local c=e:GetHandler()
    return Duel.IsExistingMatchingCard(s.fusfilter,tp,LOCATION_MZONE,0,1,c)
        and Duel.IsExistingMatchingCard(s.synfilter,tp,LOCATION_MZONE,0,1,c)
        and Duel.IsExistingMatchingCard(s.xyzfilter,tp,LOCATION_MZONE,0,1,c)
        and Duel.IsExistingMatchingCard(s.penfilter,tp,LOCATION_MZONE,0,1,c)
end

--your opponent cannot activate Spells/Traps cards and Monsters effect fromm their Hand, and its effects from their GY
function s.aclimit(e,re,tp)
    local loc=re:GetActivateLocation()
    local typ=re:GetActiveType()
    
    -- Spell/Trap Card from Hand
    if re:IsHasType(EFFECT_TYPE_ACTIVATE)
        and re:IsActiveType(TYPE_SPELL+TYPE_TRAP)
        and re:GetHandler():IsLocation(LOCATION_HAND) then
        return true
    end
    
    -- Monster Effect from Hand
    if (loc & LOCATION_HAND) ~= 0
        and (typ & TYPE_MONSTER) ~= 0 then
        return true
    end
    
    -- All effects from GY
    if (loc & LOCATION_GRAVE) ~= 0 then
        return true
    end
    
    return false
end

--also they cannot Set Spells/Traps cards
function s.setlimit(e,c)
    return c:IsSpellTrap()
end

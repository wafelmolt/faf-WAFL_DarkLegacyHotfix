--------------------------------------------------------------------------------
-- [WAFL] DarkLegacy Hotfix - hook de /lua/simInit.lua
--
-- DIAGNOSTIC (lecture seule, aucun effet de jeu) : constructeurs mobiles
-- (ingenieurs, ACU, SACU) dont la construction s'arrete seule. Symptome
-- rapporte : animation active, barre qui n'avance plus, consommation a zero ;
-- un Stop puis un nouvel ordre relance ; les usines ne sont pas touchees ;
-- semble coincider avec un passage de veterance.
--
-- Toutes les 5 s, pour chaque constructeur mobile d'un joueur HUMAIN qui a une
-- cible en cours :
--   * si l'avancement de la cible n'a pas bouge depuis le passage precedent,
--     une ligne "[WAFL Hotfix] BLOQUE" avec l'etat du constructeur et de la
--     cible (une seule fois par couple constructeur/cible) ;
--   * si le niveau de veterance du constructeur a change pendant qu'il
--     construisait, une ligne "[WAFL Hotfix] VET".
-- v5 : relance automatique (v6 : seulement Building/Repairing, pas Reclaiming) des constructeurs figes (voir Requeue). Tout se
-- passe dans la simulation, a l'identique chez tous les joueurs. Nombre de
-- lignes de log plafonne.
--------------------------------------------------------------------------------
--------------------------------------------------------------------------------
-- WaitTicks / WaitSeconds : arguments invalides (M28 / DarkLegacyAI)
--
-- Le moteur ecrit "Invalid args to yield(); expected tick count" (avertissement
-- + trace vide) quand une attente recoit un argument qui n'est pas un nombre
-- >= 1 tick. Les IA M28 en emettent ~1/s chacune (20 000+ lignes par partie) ;
-- chaque caractere logue garde de la memoire cote moteur. Les enveloppes
-- ramenent l'argument a une valeur valide (nil / non numerique / < 1 tick -> 1
-- tick, fraction -> arrondi) et loguent UNE fois par site d'appel
-- (source:ligne, nature de la valeur) pour nommer la cause dans le log.
-- Meme resultat chez tous les joueurs (simulation). Plafond de lignes.
--------------------------------------------------------------------------------
do
    local PREFIX = '[WAFL Hotfix] '
    local MAX_SITES = 40
    local sites, nSites = {}, 0
    local nFixed = 0

    -- 3 niveaux d'appelants (niveau 5 = appelant de l'enveloppe, 6-7 = ses
    -- appelants), car la trace du moteur est vide
    local function Where()
        local out = ''
        for lvl = 5, 7 do
            local ok, i = pcall(debug.getinfo, lvl, 'Sl')
            if ok and i then
                out = out .. (lvl > 5 and ' < ' or '') .. tostring(i.short_src) .. ':' .. tostring(i.currentline)
            end
        end
        if out == '' then out = '?' end
        return out
    end

    -- compte par site ; une ligne a la 1re fois puis a 10, 100, 1000, 10000
    local function Site(kind, v)
        nFixed = nFixed + 1
        local where = Where()
        local key = kind .. where
        local st = sites[key]
        if not st then
            if nSites >= MAX_SITES then return end
            nSites = nSites + 1
            st = { n = 0, next = 1 }
            sites[key] = st
        end
        st.n = st.n + 1
        if st.n >= st.next then
            st.next = st.next * 10
            LOG(PREFIX .. 'attente invalide corrigee : ' .. kind .. ' valeur=' .. tostring(v)
                .. ' appel=' .. where .. ' x' .. st.n .. ' (total ' .. nFixed .. ')')
        end
    end

    local origTicks = WaitTicks
    if origTicks then
        function WaitTicks(n)
            if type(n) ~= 'number' or n ~= n or n < 1 then
                Site('WaitTicks', n)
                n = 1
            elseif n ~= math.floor(n) then
                Site('WaitTicks(fraction)', n)
                n = math.floor(n + 0.5)
            end
            return origTicks(n)
        end
    end

    local origSeconds = WaitSeconds
    if origSeconds then
        function WaitSeconds(s)
            if type(s) ~= 'number' or s ~= s or s < 0 then
                Site('WaitSeconds', s)
                s = 0
            end
            return origSeconds(s)
        end
    end

    -- observation seule (aucune correction) : yield direct avec argument
    -- qui n'est pas un nombre entier >= 1 ; localise les appels qui
    -- contournent WaitTicks/WaitSeconds
    local origYield = coroutine and coroutine.yield
    if origYield then
        pcall(function()
            coroutine.yield = function(n, ...)
                if type(n) ~= 'number' or n ~= n or n < 1 or n ~= math.floor(n) then
                    Site('yield', n)
                end
                return origYield(n, unpack(arg))
            end
        end)
    end
end

do
    local PREFIX = '[WAFL Hotfix] '
    local PERIOD = 50       -- ticks (5 s)
    local MAX_LINES = 300

    local lines = 0
    local track = {}        -- [id constructeur] = { tid, frac, vet, logged }

    local function Say(msg)
        if lines >= MAX_LINES then return end
        lines = lines + 1
        LOG(PREFIX .. msg)
        if lines == MAX_LINES then
            LOG(PREFIX .. 'plafond de lignes atteint, diagnostic muet')
        end
    end

    local function Num(f)
        local ok, v = pcall(f)
        if ok and v ~= nil then return tostring(v) end
        return '?'
    end

    local function BuffList(u)
        local out = {}
        pcall(function()
            if u.Buffs and u.Buffs.BuffTable then
                for btype, tbl in u.Buffs.BuffTable do
                    for name, data in tbl do
                        local c = (type(data) == 'table' and data.Count) or 1
                        table.insert(out, tostring(name) .. 'x' .. tostring(c))
                    end
                end
            end
        end)
        table.sort(out)
        return table.concat(out, ',')
    end

    local function UnitState(u)
        local s = {}
        local states = { 'Building', 'Repairing', 'Guarding', 'Reclaiming',
                         'Upgrading', 'Moving', 'Busy', 'Immobile' }
        for i = 1, table.getn(states) do
            local ok, on = pcall(function() return u:IsUnitState(states[i]) end)
            if ok and on then table.insert(s, states[i]) end
        end
        return table.concat(s, '+')
    end

    local function Describe(u, t, frac, why)
        local army = Num(function() return u.Army end)
        local brain = ArmyBrains[u.Army]
        Say(why
            .. ' armee=' .. army
            .. ' unite=' .. tostring(u.UnitId) .. '#' .. Num(function() return u:GetEntityId() end)
            .. ' etat=' .. UnitState(u)
            .. ' pause=' .. Num(function() return u:IsPaused() end)
            .. ' vet=' .. Num(function() return u.VetLevel or u:GetStat('VetLevel', 0).Value end)
            .. ' BP=' .. Num(function() return u:GetBuildRate() end)
            .. ' BPbp=' .. Num(function() return u.Blueprint.Economy.BuildRate end)
            .. ' conso M/E=' .. Num(function() return u:GetConsumptionPerSecondMass() end)
            .. '/' .. Num(function() return u:GetConsumptionPerSecondEnergy() end)
            .. ' travail=' .. Num(function() return u:GetWorkProgress() end)
            .. ' PV=' .. Num(function() return u:GetHealth() end)
            .. '/' .. Num(function() return u:GetMaxHealth() end)
            .. ' buffs=[' .. BuffList(u) .. ']'
            .. ' | cible=' .. tostring(t.UnitId) .. '#' .. Num(function() return t:GetEntityId() end)
            .. ' avancement=' .. tostring(frac)
            .. ' enConstruction=' .. Num(function() return t:IsBeingBuilt() end)
            .. ' PVcible=' .. Num(function() return t:GetHealth() end)
            .. '/' .. Num(function() return t:GetMaxHealth() end)
            .. ' buffsCible=[' .. BuffList(t) .. ']'
            .. ' | stock M/E=' .. Num(function() return brain:GetEconomyStoredRatio('MASS') end)
            .. '/' .. Num(function() return brain:GetEconomyStoredRatio('ENERGY') end)
            .. ' t=' .. Num(function() return GetGameTimeSeconds() end))
    end

    ----------------------------------------------------------------------------
    -- v5 : relance d'un constructeur fige par le moteur. Constat (game_28212625) :
    -- apres une recherche PV de ResearchMode, des groupes d'ingenieurs restent en
    -- etat Building, sans pause, stocks pleins, mais consommation a 0. Un Stop +
    -- nouvel ordre les relance ; la pause non. On fait la meme chose par script :
    -- on lit la file (GetCommandQueue), on la vide, on redonne la construction
    -- en cours (IssueRepair sur l'unite inachevee) puis le reste de la file, avec
    -- la table UnitQueueDataToCommand de FAF (celle de "distribuer les ordres").
    -- Limites : l'orientation des batiments en file n'est pas exposee par le
    -- moteur (ils reprennent l'orientation par defaut) ; les ordres sans
    -- equivalent script (amelioration, ferry, script...) sont perdus et comptes.
    ----------------------------------------------------------------------------
    local CFG_RESTART = true
    local POSITION_ORDERS = {
        Move = true, FormMove = true, Patrol = true, FormPatrol = true,
        AggressiveMove = true, FormAggressiveMove = true, Teleport = true,
        TransportUnloadUnits = true, Nuke = true, Tactical = true,
    }
    local QUEUE = nil

    local function Stuck(u, brain)
        local paused, cm, ce, sm, se = true, 1, 1, 0, 0
        pcall(function() paused = u:IsPaused() end)
        pcall(function() cm = u:GetConsumptionPerSecondMass() end)
        pcall(function() ce = u:GetConsumptionPerSecondEnergy() end)
        pcall(function() sm = brain:GetEconomyStoredRatio('MASS') end)
        pcall(function() se = brain:GetEconomyStoredRatio('ENERGY') end)
        return (not paused) and cm == 0 and ce == 0 and sm > 0.01 and se > 0.01
    end

    -- v6 : relance seulement une vraie construction (Building/Repairing), jamais
    -- une recuperation (Reclaiming) : la v5 relancait a tort des ingenieurs en reclaim.
    local function BuildingNotReclaiming(u)
        local b, r, c = false, false, false
        pcall(function() b = u:IsUnitState('Building') or u:IsUnitState('Repairing') end)
        pcall(function() r = u:IsUnitState('Reclaiming') end)
        return b and not r
    end

    local function Requeue(u, t)
        if QUEUE == nil then
            QUEUE = import('/lua/sim/commands/shared.lua').UnitQueueDataToCommand
        end
        local q = u:GetCommandQueue() or {}
        local n = table.getn(q)
        local units = { u }
        IssueClearCommands(units)

        local start = 1
        local first = q[1]
        local info1 = first and QUEUE[first.commandType]
        if first == nil or (info1 and info1.Type == 'BuildMobile'
           and type(first.blueprintId) == 'string'
           and string.lower(first.blueprintId) == string.lower(t.UnitId or '')) then
            IssueRepair(units, t)  -- reprend l'unite inachevee
            start = 2
        end

        local done, lost = 0, {}
        for i = start, n do
            local o = q[i]
            local info = QUEUE[o.commandType]
            local ok = false
            if info and info.Callback then
                local pos = { o.x, o.y, o.z }
                if info.Type == 'BuildMobile' then
                    ok = pcall(info.Callback, units, pos, o.blueprintId, {})
                elseif POSITION_ORDERS[info.Type] then
                    ok = pcall(info.Callback, units, pos)
                elseif o.target and not IsDestroyed(o.target) then
                    ok = pcall(info.Callback, units, o.target)
                end
            end
            if ok then
                done = done + 1
            else
                table.insert(lost, (info and info.Type) or tostring(o.commandType))
            end
        end
        return 'file=' .. n .. ' reprise=' .. tostring(start == 2) .. ' redonnes=' .. done
            .. ' perdus=' .. table.getn(lost) .. (table.getn(lost) > 0 and (' (' .. table.concat(lost, ',') .. ')') or '')
    end

    local function Target(u)
        local t = nil
        pcall(function() t = u:GetFocusUnit() end)
        if t == nil then t = u.UnitBeingBuilt end
        if t == nil or t.Dead then return nil end
        local building = false
        pcall(function() building = t:IsBeingBuilt() end)
        if not building then return nil end
        return t
    end

    local function Pass()
        local seen = {}
        local cats = categories.MOBILE * (categories.ENGINEER + categories.COMMAND + categories.SUBCOMMANDER)
        for _, brain in ArmyBrains do
            -- v4 : joueurs humains seulement (les IA M28 mettent souvent leurs
            -- ingenieurs en pause, ce qui saturait le plafond de lignes)
            local human = false
            pcall(function() human = (brain.BrainType == 'Human') end)
            local units = nil
            if human then
            pcall(function() units = brain:GetListOfUnits(cats, false, true) end)
            end
            if units then
                for i = 1, table.getn(units) do
                    local u = units[i]
                    if u and not u.Dead then
                        local id = u:GetEntityId()
                        local t = Target(u)
                        if t then
                            seen[id] = true
                            local tid = t:GetEntityId()
                            local frac = 0
                            pcall(function() frac = t:GetFractionComplete() end)
                            local vet = u.VetLevel or 0  -- nil si VetEnabled = false
                            local prev = track[id]
                            if prev and prev.tid == tid then
                                if prev.vet ~= vet then
                                    Describe(u, t, frac, 'VET ' .. tostring(prev.vet) .. '->' .. tostring(vet) .. ' pendant la construction')
                                end
                                if frac <= prev.frac and frac < 1 and not prev.logged then
                                    Describe(u, t, frac, 'BLOQUE depuis >= 5 s')
                                    prev.logged = true
                                    -- v5 : relance automatique (equivalent d'un Stop +
                                    -- nouvel ordre), file d'ordres reconstruite
                                    if CFG_RESTART and Stuck(u, brain) and BuildingNotReclaiming(u) then
                                        local okR, msg = pcall(Requeue, u, t)
                                        Say('RELANCE unite=' .. tostring(u.UnitId) .. '#' .. id
                                            .. ' ' .. tostring(okR and msg or ('erreur : ' .. tostring(msg))))
                                    end
                                elseif frac > prev.frac and prev.logged then
                                    Say('REPARTI unite=' .. tostring(u.UnitId) .. '#' .. id
                                        .. ' avancement=' .. tostring(frac))
                                    prev.logged = false
                                end
                                prev.frac = frac
                                prev.vet = vet
                            else
                                track[id] = { tid = tid, frac = frac, vet = vet, logged = false }
                            end
                        end
                    end
                end
            end
        end
        for id, _ in track do
            if not seen[id] then track[id] = nil end
        end
    end

    local WAFL_HF_BeginSession = BeginSession
    function BeginSession()
        WAFL_HF_BeginSession()
        ForkThread(function()
            LOG(PREFIX .. 'diagnostic constructions bloquees actif (toutes les 5 s)')
            while true do
                WaitTicks(PERIOD)
                local ok, err = pcall(Pass)
                if not ok then Say('erreur du diagnostic : ' .. tostring(err)) end
            end
        end)
    end
end

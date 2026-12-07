--------------------------------------------------------------------------------
-- [WAFL] DarkLegacy Hotfix - hook de /lua/system/Blueprints.lua
--
-- v6 : le correctif des postes d'ingenierie (STATIONASSISTPOD) est retire :
-- DarkLegacy Units v27 le corrige en amont.
--
-- SMD / ADM lents : DarkLegacyUnits (hook system/Blueprints.lua, boucle de
-- ModBlueprints) force Economy.BuildRate = 50 sur TOUTE unite de categorie
-- DEFENSE, pour les ameliorations des tourelles. Les anti-missiles (SMD, ADM
-- T1/T2 de Strategic Escalation : DEFENSE + SILO/ANTIMISSILE) passent de
-- ~1080 a 50 : un missile prend ~86 min au lieu de ~4.
-- On note le BuildRate d'origine des DEFENSE de type silo AVANT la chaine
-- ModBlueprints, puis on le restaure apres si DLU l'a ecrase a 50.
-- Ce mod doit etre charge APRES DarkLegacyUnits (bloc after du mod_info).
--------------------------------------------------------------------------------
do
    local PREFIX = '[WAFL Hotfix] '

    local function HasCat(bp, cat)
        if type(bp.Categories) ~= 'table' then return false end
        for _, c in bp.Categories do
            if c == cat then return true end
        end
        return false
    end

    local function IsSiloDefense(bp)
        return HasCat(bp, 'DEFENSE') and (HasCat(bp, 'SILO') or HasCat(bp, 'ANTIMISSILE'))
    end

    local WAFL_OldModBlueprints = ModBlueprints
    function ModBlueprints(all_blueprints)
        local orig = {}
        for id, bp in all_blueprints.Unit do
            if type(bp) == 'table' and IsSiloDefense(bp) and type(bp.Economy) == 'table'
               and tonumber(bp.Economy.BuildRate) then
                orig[id] = tonumber(bp.Economy.BuildRate)
            end
        end

        WAFL_OldModBlueprints(all_blueprints)

        local fixed = {}
        for id, rate in orig do
            local bp = all_blueprints.Unit[id]
            if type(bp) == 'table' and type(bp.Economy) == 'table'
               and tonumber(bp.Economy.BuildRate) == 50 and rate ~= 50 then
                bp.Economy.BuildRate = rate
                table.insert(fixed, tostring(bp.BlueprintId or id) .. '=' .. rate)
            end
        end
        table.sort(fixed)
        LOG(PREFIX .. 'BuildRate silos DEFENSE restaure (SMD/ADM) : ' .. table.getn(fixed) .. ' -> ' .. table.concat(fixed, ' '))

        -- DIAGNOSTIC bouton "Recovery Option" (icone 'tcd' de LegacyACU) vu
        -- sur des extracteurs et des stations : quelles unites portent cet
        -- override dans leur blueprint, et partagent-elles la meme table ?
        local found, refs = {}, {}
        for id, bp in all_blueprints.Unit do
            local oo = type(bp) == 'table' and type(bp.General) == 'table' and bp.General.OrderOverrides
            if type(oo) == 'table' then
                for key, ov in oo do
                    if type(ov) == 'table' and (ov.bitmapId == 'tcd'
                       or ov.helpText == 'recovery' or ov.helpText == 'recovery_acu') then
                        local r = tostring(oo)
                        refs[r] = (refs[r] or 0) + 1
                        table.insert(found, tostring(bp.BlueprintId or id) .. ':' .. tostring(key)
                            .. ':' .. tostring(ov.helpText) .. '@' .. r)
                    end
                end
            end
        end
        table.sort(found)
        LOG(PREFIX .. 'overrides Recovery (tcd) : ' .. table.getn(found) .. ' -> ' .. table.concat(found, ' '))
    end
end

--------------------------------------------------------------------------------
-- [WAFL] DarkLegacy Hotfix - hook de /lua/ui/game/orders.lua (interface seule)
--
-- Bouton "Recovery Option" (icone 'tcd', aide 'recovery' de LegacyACU) affiche
-- sur des extracteurs ou des stations selectionnes seuls, alors que leur
-- bouton reste un vrai Production Toggle. Les blueprints sont propres (seuls
-- les 8 G*L0001 / G*A1000 de LegacyACU declarent cet override, verifie dans
-- game_28211118) : c'est donc la table des ordres par defaut de l'interface
-- qui est modifiee en cours de partie.
--
-- Les hooks sont concatenes au fichier d'origine (le hook de DLAI utilise deja
-- ses locales standardOrdersTable et currentSelection) : defaultOrdersTable est
-- visible. On la photographie au chargement et on la restaure avant chaque
-- SetAvailableOrders. La premiere fois qu'une entree a ete modifiee, une ligne
-- de log dit laquelle et comment (pour retrouver le coupable).
-- Correctif d'origine : thread LegacyACU (WAFL_LegacyACUFix v1), fusionne ici.
--------------------------------------------------------------------------------
do
    local PREFIX = '[WAFL Hotfix] boutons : '
    local ok, tbl = pcall(function() return defaultOrdersTable end)
    if ok and type(tbl) == 'table' then
        local snapshot = {}
        local n = 0
        for k, e in tbl do
            if type(e) == 'table' then
                local c = {}
                for f, v in e do c[f] = v end
                snapshot[k] = c
                n = n + 1
            end
        end
        local reported = {}
        local function Restore()
            for k, c in snapshot do
                local cur = tbl[k]
                if type(cur) == 'table' then
                    local diff = nil
                    for f, v in cur do
                        if c[f] ~= v then
                            diff = (diff or '') .. ' ' .. tostring(f) .. '=' .. tostring(v)
                                .. ' (au lieu de ' .. tostring(c[f]) .. ')'
                        end
                    end
                    if diff and not reported[k] then
                        reported[k] = true
                        WARN(PREFIX .. 'entree ' .. tostring(k) .. ' modifiee :' .. diff .. ' -> restauree')
                    end
                    -- retire les champs ajoutes, remet les valeurs d'origine
                    for f, _ in cur do
                        if c[f] == nil then cur[f] = nil end
                    end
                    for f, v in c do cur[f] = v end
                else
                    if not reported[k] then
                        reported[k] = true
                        WARN(PREFIX .. 'entree ' .. tostring(k) .. ' remplacee par ' .. tostring(cur) .. ' -> restauree')
                    end
                    local copy = {}
                    for f, v in c do copy[f] = v end
                    tbl[k] = copy
                end
            end
        end
        local WAFL_SetAvailableOrders = SetAvailableOrders
        SetAvailableOrders = function(availableOrders, availableToggles, newSelection)
            pcall(Restore)
            return WAFL_SetAvailableOrders(availableOrders, availableToggles, newSelection)
        end
        LOG(PREFIX .. 'table des ordres photographiee (' .. n .. ' entrees)')
    else
        WARN(PREFIX .. 'defaultOrdersTable introuvable : correctif inactif')
    end
end

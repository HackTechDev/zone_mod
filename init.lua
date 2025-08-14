-- === zone_sound mod ===

-- Définir la zone cubique
local zone_min = { x = -65, y = 8,  z = 67 }
local zone_max = { x =  -52, y = 14, z =  78 }

-- Nom du son
local sound_name = "son"

-- Suivi des joueurs dans la zone
local players_in_zone = {}

-- Fonction de vérification
local function is_in_zone(pos, minp, maxp)
    return pos.x >= minp.x and pos.x <= maxp.x
       and pos.y >= minp.y and pos.y <= maxp.y
       and pos.z >= minp.z and pos.z <= maxp.z
end

-- Boucle qui tourne chaque tick
minetest.register_globalstep(function(dtime)
    for _, player in ipairs(minetest.get_connected_players()) do
        local name = player:get_player_name()
        local pos = player:get_pos()

        if is_in_zone(pos, zone_min, zone_max) then
            if not players_in_zone[name] then
                players_in_zone[name] = {
                    handle = minetest.sound_play(sound_name, {
                        to_player = name,
                        loop = true,
                        gain = 1.0
                    })
                }
            end
        else
            if players_in_zone[name] then
                local handle = players_in_zone[name].handle
                if handle then
                    minetest.sound_stop(handle)
                end
                players_in_zone[name] = nil
            end
        end
    end
end)

-- Nettoyage à la déconnexion
minetest.register_on_leaveplayer(function(player)
    local name = player:get_player_name()
    if players_in_zone[name] then
        local handle = players_in_zone[name].handle
        if handle then
            minetest.sound_stop(handle)
        end
        players_in_zone[name] = nil
    end
end)


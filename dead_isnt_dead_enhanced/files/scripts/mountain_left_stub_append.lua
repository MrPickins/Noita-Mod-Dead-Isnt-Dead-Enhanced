local original_init = init

function init(x, y, w, h)
    local spawn_x = x + 512 + 512 - 40
    local spawn_y = y - 103
    local entity_path = "mods/dead_isnt_dead_enhanced/files/initial_checkpoint.xml"
    local entity_id = EntityLoad(entity_path, spawn_x, spawn_y)

    if original_init then
        original_init(x, y, w, h)
    end
end
local original_init = init

function init(x, y, w, h)
    local spawn_x = -12553
    local spawn_y = 200 
    local flag_name = "lake_cabin_checkpoint"
    
    if not GameHasFlagRun(flag_name) then
        local entity_path = "mods/dead_isnt_dead_enhanced/files/initial_checkpoint.xml"
        EntityLoad(entity_path, spawn_x, spawn_y)
        GameAddFlagRun(flag_name)
    end

    if original_init then
        original_init(x, y, w, h)
    end
end

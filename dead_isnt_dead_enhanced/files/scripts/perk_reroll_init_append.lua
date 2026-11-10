
local dead_isnt_dead_entity_id = GetUpdatedEntityID()
local collision_trigger_components = EntityGetComponent(dead_isnt_dead_entity_id, "CollisionTriggerComponent")
if collision_trigger_components ~= nil and #collision_trigger_components ~= 0 then
	for _,collision_trigger_component in ipairs(collision_trigger_components) do
		EntityRemoveComponent(dead_isnt_dead_entity_id, collision_trigger_component)
	end
end
EntityAddComponent(dead_isnt_dead_entity_id, "CollisionTriggerComponent", {
	width="40",
	height="40",
	radius="64",
	destroy_this_entity_when_triggered="0",
	required_tag="player_unit"
})
EntityAddComponent(dead_isnt_dead_entity_id, "LuaComponent", {
	script_collision_trigger_hit="data/scripts/respawn_checkpoint.lua",
	execute_every_n_frame="1"
})
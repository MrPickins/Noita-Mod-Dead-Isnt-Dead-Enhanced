local RESPAWN_X_GLOBAL = "dead_isnt_dead_enhanced.respawn_x"
local RESPAWN_Y_GLOBAL = "dead_isnt_dead_enhanced.respawn_y"

function collision_trigger(player_id)
	local rpx, rpy, respawn_position_x, respawn_position_y
	rpx, rpy = EntityGetTransform(GetUpdatedEntityID())
	rpy = rpy - 25
	respawn_position_x = tonumber(GlobalsGetValue(RESPAWN_X_GLOBAL))
	respawn_position_y = tonumber(GlobalsGetValue(RESPAWN_Y_GLOBAL))

	if not respawn_position_x or not respawn_position_y or 
	((respawn_position_x - rpx) ^ 2 + (respawn_position_y - rpy) ^ 2) > 100 then	-- dist^2>10^2
		GlobalsSetValue(RESPAWN_X_GLOBAL, tostring(rpx))
		GlobalsSetValue(RESPAWN_Y_GLOBAL, tostring(rpy))
		GamePrintImportant(
			GameTextGet("$dead_isnt_dead_enhanced_checkpoint_set"),
			GameTextGet("$dead_isnt_dead_enhanced_checkpoint_set_desc")
		)
	end
end

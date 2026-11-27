-- Dead Isn't Dead: Enhanced
-- Version 1.8

-- Thanks to qm for creating the original Dead Isn't Dead mod. Without it, i'd never have experienced so much of the game
-- Per qm's discussion post on the Dead Isn't Dead Steam Workshop page, the original has an implied MIT license, so consider this mod to have the same license

-- I'm fond of whitespace and comments, if you can't tell

dofile_once("data/scripts/perks/perk.lua")

local REMAINING_LIVES_GLOBAL = "dead_isnt_dead_enhanced.remaininglives"
local RESPAWN_X_GLOBAL = "dead_isnt_dead_enhanced.respawn_x"
local RESPAWN_Y_GLOBAL = "dead_isnt_dead_enhanced.respawn_y"
local IS_NEW_GAME_GLOBAL = "dead_isnt_dead_enhanced.is_new_game"
local PENDING_UPDATE_AFTER_POLY_DEATH_GLOBAL = "dead_isnt_dead_enhanced._pending_update_after_poly_death"
local MOD_ENABLE_TINKER = "dead_isnt_dead_enhanced.enable_tinker"
local MOD_REMOVE_TINKER_PERK_FROM_DECK = "dead_isnt_dead_enhanced.remove_tinker_perk_from_deck"
local MOD_ADDITIONAL_CHECKPOINTS = "dead_isnt_dead_enhanced.additional_checkpoints"
local DEFAULT_NEW_LIFE_HP = 100.0 / 25 -- Noita scales HP by 1/25 for internal storage
local MIN_NEW_LIFE_MAX_HP = 10.0 / 25 -- Lowest the max HP can be reduced to on death, regardless of the "Lose Max Health on Death" Mod Setting
local DEFAULT_GUI_X = 20
local DEFAULT_GUI_Y = 10
local DEFAULT_GUI_OFFSET_X = 0
local DEFAULT_GUI_OFFSET_Y = 0
local _unlimited_lives = false
local _refresh_spells = false
local _drop_gold = 0
local _lose_max_health_percent = 0
local _full_health_on_new_life = false
local _default_lives = 2
local _gui_x = nil
local _gui_y = nil
local _frame_player_id = nil
local _enable_gui_element = true 
local _gui = nil


---- Helper functions

local function RegisterTranslations()
	local vanilla_csv = ModTextFileGetContent("data/translations/common.csv")
	local mod_csv = ModTextFileGetContent("mods/dead_isnt_dead_enhanced/files/translations.csv")
	if vanilla_csv and mod_csv then
		-- Strip the header row from mod_csv
		local rows = mod_csv:gsub("^[^\n]*\n", "")
		-- Ensure vanilla_csv ends with a newline before appending
		if vanilla_csv:sub(-1) ~= "\n" then
			vanilla_csv = vanilla_csv .. "\n"
		end
		ModTextFileSetContent("data/translations/common.csv", vanilla_csv .. rows)
	end
end

local function DefaultGuiX()
    return DEFAULT_GUI_X + DEFAULT_GUI_OFFSET_X
end

local function DefaultGuiY()
    return DEFAULT_GUI_Y + DEFAULT_GUI_OFFSET_Y
end
	

-- Cache mod settings at game start and when pause menu closes.
local function UpdateCachedModSettings()
	_unlimited_lives = ModSettingGet("dead_isnt_dead_enhanced.unlimited_lives")
	_refresh_spells = ModSettingGet("dead_isnt_dead_enhanced.refresh_spells")
	_drop_gold = ModSettingGet("dead_isnt_dead_enhanced.drop_gold") or _drop_gold
	_full_health_on_new_life = ModSettingGet("dead_isnt_dead_enhanced.full_health_on_new_life")
	_default_lives = ModSettingGet("dead_isnt_dead_enhanced.extra_lives") or _default_lives
	_enable_gui_element = ModSettingGet("dead_isnt_dead_enhanced.enable_gui_element")
	_lose_max_health_percent = ModSettingGet("dead_isnt_dead_enhanced.lose_max_health") or _lose_max_health_percent
    local gui_x = ModSettingGet("dead_isnt_dead_enhanced.gui_x")
    local gui_y = ModSettingGet("dead_isnt_dead_enhanced.gui_y")
    _gui_x = (gui_x and gui_x ~= "") and tonumber(gui_x) or DefaultGuiX()
    _gui_y = (gui_y and gui_y ~= "") and tonumber(gui_y) or DefaultGuiY()
end

-- Inserts logic right after the start of the item_pickup function on heart_fullhp_temple.lua to handle 1-Up on pickup before the regular logic fires
-- Called at mod init
local function SetUpTempleHeartPickupLogic()
	local content = ModTextFileGetContent("data/scripts/items/heart_fullhp_temple.lua")

	if content then
		local custom_payload = ModTextFileGetContent("mods/dead_isnt_dead_enhanced/files/scripts/heart_fullhp_temple_append.lua")
		if not custom_payload then return end

		-- Find the first line of the item_pickup function and append the 1-Up handler code
		content = content:gsub("(function%s+item_pickup%s*%b())", "%1\n" .. custom_payload)	
		ModTextFileSetContent("data/scripts/items/heart_fullhp_temple.lua", content)
	end
end


local function GetRemainingLives()
	local remaining_lives_string = GlobalsGetValue(REMAINING_LIVES_GLOBAL) 
    local remaining_lives = _default_lives or 0

	if not remaining_lives_string or remaining_lives_string == "" then
		GlobalsSetValue(REMAINING_LIVES_GLOBAL, tostring(remaining_lives))
	else
		remaining_lives = tonumber(remaining_lives_string) or 0
	end

	return remaining_lives
end


local function DecrementRemainingLives()
	local remaining_lives = GetRemainingLives()
	if remaining_lives > 0 then
		remaining_lives = remaining_lives - 1
	end

	GlobalsSetValue(REMAINING_LIVES_GLOBAL, tostring(remaining_lives))
	return remaining_lives
end


local function GetRemainingLivesString(remaining_lives)
	local remaining_lives_string

	if _unlimited_lives then
		remaining_lives_string = "∞"
	else
		remaining_lives_string = tostring(remaining_lives)
	end

	return remaining_lives_string
end


local function GetPlayerID()
    local players = EntityGetWithTag("player_unit")
    if players and #players > 0 then
        return players[1]
    end

    local poly_players = EntityGetWithTag("polymorphed_player")
    if poly_players and #poly_players > 0 then
        return poly_players[1]
    end
    
    return nil
end


local function IsPlayerPolymorphed(player_id)
    local entity_file = EntityGetFilename(player_id)
    if not entity_file or entity_file == "" then return false end

	-- Not sure if looking to see if the file ends in "player.xml" is the best method, but it seems to work
    local is_base_player = (string.match(entity_file, "player%.xml$") ~= nil)
    return not is_base_player
end


local function IsPendingUpdateAfterPolyDeath()
	return GlobalsGetValue(PENDING_UPDATE_AFTER_POLY_DEATH_GLOBAL, "false") == "true"
end


-- Wait For Kill On Death must be set to 1 if we're going to intercept the death before it ends the game.
-- It's set to 1 unless the "Limit Extra Lives" Mod Setting is turned off, the player has zero lives, or they have finished The Work
local function SetWaitForKillFlagOnDeath(player_id)
	local remaining_lives = GetRemainingLives()
	local damage_model_component = EntityGetFirstComponent(player_id, "DamageModelComponent")
	
	if not damage_model_component then
		GamePrintImportant("Error", "Missing DamageModelComponent")
		return
	end

	local wait_for_kill_flag_on_death = not GameHasFlagRun("ending_game_completed") and (_unlimited_lives or remaining_lives > 0)
	ComponentSetValue2(damage_model_component, "wait_for_kill_flag_on_death", wait_for_kill_flag_on_death)
end


-- Fixes the Player up. Used after death, or after they have died while poly'd and have just reverted back from the sheep.
-- Does not include teleport back to the respawn point
local function UpdatePlayerStatusesAfterDeath(player_id)
	local damage_model_component = EntityGetFirstComponent(player_id, "DamageModelComponent")
	if not damage_model_component then
		GamePrintImportant("Error", "Missing DamageModelComponent")
		return
	end

	-- Extinguish the Player, if necessary
	if ComponentGetValue2(damage_model_component, "is_on_fire") then
		ComponentSetValue2(damage_model_component, "mFireFramesLeft", 0)	
	end

	-- Handle "Refresh Wand Spells on New Life" Mod Setting
	if _refresh_spells then
		GameRegenItemActionsInPlayer(player_id)
	end

	-- Handle "Drop Gold on Death" Mod Setting
	if _drop_gold > 0 then 
		local wallet = EntityGetFirstComponent(player_id, "WalletComponent") 
		if wallet and ComponentGetValue2(wallet, "money") > 0 then 
			local gold = ComponentGetValue2(wallet, "money") 
			local percent_loss = _drop_gold / 100.0 
			local new_gold = math.floor(gold - (gold * percent_loss))
			ComponentSetValue2(wallet, "money", new_gold) 
		end 
	end		

	-- Handle "Lose Max Health on Death" Mod Setting
	if _lose_max_health_percent > 0 then
		local max_hp = ComponentGetValue2(damage_model_component, "max_hp")
		local percent_loss = _lose_max_health_percent / 100.0
		local new_max_hp = max_hp - (max_hp * percent_loss)
		if new_max_hp < MIN_NEW_LIFE_MAX_HP then
			new_max_hp = MIN_NEW_LIFE_MAX_HP
		end
		ComponentSetValue2(damage_model_component, "max_hp", new_max_hp)
	end

	-- Refill HP, handling "Full Health on New Life" Mod Setting
	if _full_health_on_new_life or DEFAULT_NEW_LIFE_HP > ComponentGetValue2(damage_model_component, "max_hp") then
		ComponentSetValue2(damage_model_component, "hp", ComponentGetValue2(damage_model_component, "max_hp"))
	else
		ComponentSetValue2(damage_model_component, "hp", DEFAULT_NEW_LIFE_HP)
	end	
end

---- End: Helper functions


---- Death Handler

-- Should only be called on player death, handles all logic for respawning
local function HandleDeathEvent(player_id)
	local damage_model_component,
		game_effect_component,
		found_workshop_guard,
		workshop_guard_x,
		workshop_guard_y,
		respawn_position_x,
		respawn_position_y,
		pos_x,
		pos_y,
		remaining_lives,
		unlimited_lives

	damage_model_component = EntityGetFirstComponent(player_id, "DamageModelComponent")
	unlimited_lives = _unlimited_lives

	if not damage_model_component then
		GamePrintImportant("Error", "Missing DamageModelComponent")
		return
	end	
	
	if ComponentGetValue2(damage_model_component, "hp") >= 0.04 then
		-- No Death (This should never be encountered)
		return
	end

	-- Death
	remaining_lives = GetRemainingLives()

	if not unlimited_lives and tonumber(remaining_lives) <= 0 then
		-- No Remaining Lives (This should never be encountered)
		ComponentSetValue2(damage_model_component, "kill_now", true)
		return
	end

	if GameHasFlagRun("ending_game_completed") then
		-- The Work has been completed (This should never be encountered)	
		ComponentSetValue2(damage_model_component, "kill_now", true)
		return
	end		

	if not unlimited_lives then
		remaining_lives = DecrementRemainingLives()
	end

	-- Mask the teleport with blindness
	game_effect_component = GetGameEffectLoadTo(player_id, "BLINDNESS", true)
	if game_effect_component then
		ComponentSetValue2(game_effect_component, "frames", 120)
	end

	-- Prep for Teleport
	found_workshop_guard = false
	pos_x, pos_y = EntityGetTransform(player_id)
	SetRandomSeed(pos_x, pos_y)
	pos_y = pos_y - 4

	-- Set respawn coords to last checkpoint (or Game Start, if not found)
    respawn_position_x = tonumber(GlobalsGetValue(RESPAWN_X_GLOBAL)) 
    respawn_position_y = tonumber(GlobalsGetValue(RESPAWN_Y_GLOBAL)) 
	if not respawn_position_x or not respawn_position_y then
		respawn_position_x = tonumber(MagicNumbersGetValue("DESIGN_PLAYER_START_POS_X")) -- 227
		respawn_position_y = tonumber(MagicNumbersGetValue("DESIGN_PLAYER_START_POS_Y")) -- -85
	end

	-- Check if Steve or Scott are close by, and also close to the respawn (250 px just to be safe).
	for _, enemy_id in pairs(EntityGetInRadiusWithTag(pos_x, pos_y, 250, "enemy")) do
		local enemy_name = EntityGetName(enemy_id)	
		if enemy_name == "$animal_necromancer_shop" or enemy_name == "$animal_necromancer_super" then
			local guard_x, guard_y = EntityGetTransform(enemy_id)
			local dist_to_respawn_sq = ((respawn_position_x - guard_x) ^ 2 + (respawn_position_y - guard_y) ^ 2) 

			if dist_to_respawn_sq < (250 ^ 2) then
				-- Redirect to world start and reset respawn coords because cops are camping the respawn point
				respawn_position_x = tonumber(MagicNumbersGetValue("DESIGN_PLAYER_START_POS_X")) -- 227
				respawn_position_y = tonumber(MagicNumbersGetValue("DESIGN_PLAYER_START_POS_Y")) -- -85		
				GlobalsSetValue(RESPAWN_X_GLOBAL, tostring(respawn_position_x))
				GlobalsSetValue(RESPAWN_Y_GLOBAL, tostring(respawn_position_y))		
				break
			end
		end
	end

	-- Teleport the player to the respawn coords and zero out velocity, flytime
	EntitySetTransform(player_id, respawn_position_x, respawn_position_y)
	GameSetCameraPos(respawn_position_x, respawn_position_y)

	local character_data = EntityGetFirstComponent(player_id, "CharacterDataComponent")
    if character_data then
        ComponentSetValue2(character_data, "mVelocity", 0, 0)
		ComponentSetValue2(character_data, "mFlyTime", 0)	
    end

	-- Ensure the player isn't stuck in terrain? (From original Dead Isn't Dead code)
	EntityLoad("data/entities/misc/matter_eater.xml", respawn_position_x, respawn_position_y)

	GamePrintImportant(
		GameTextGet("$dead_isnt_dead_enhanced_you_died"),
		GameTextGet("$dead_isnt_dead_enhanced_death_desc", GetRemainingLivesString(remaining_lives))
	)

	-- If player is poly, set flag to update their statuses again after they revert
	local is_poly_string = tostring(IsPlayerPolymorphed(player_id))
	GlobalsSetValue(PENDING_UPDATE_AFTER_POLY_DEATH_GLOBAL, is_poly_string)

	UpdatePlayerStatusesAfterDeath(player_id)
end

---- End: Death Handler


---- Tinker with Wands Everywhere

local function ActivateTinker(player_id)
    local PERK_ID = "EDIT_WANDS_EVERYWHERE"
    local perk_flag = get_perk_picked_flag_name(PERK_ID)

    if not player_id then return end

    -- Check the actual player object for the perk
    local perk_components = EntityGetAllChildren(player_id, "perk_component_" .. PERK_ID)
    if perk_components and #perk_components > 0 then return end
	
    local perk_data = get_perk_with_id(perk_list, PERK_ID)
    if not perk_data or not perk_data.game_effect then return end

	-- Add game effect.
	local game_effect_comp = GetGameEffectLoadTo(player_id, perk_data.game_effect, true)
	if game_effect_comp ~= nil then
		ComponentSetValue(game_effect_comp, "frames", "-1")
	end

	-- Add ui icon etc (from the "daily_practice" built-in mod)
	local entity_ui = EntityCreateNew("")
	EntityAddComponent( entity_ui, "UIIconComponent", 
	{ 
		name = perk_data.ui_name,
		description = perk_data.ui_description,
		icon_sprite_file = perk_data.ui_icon
	})
	EntityAddChild( player_id, entity_ui )

	-- Conditionally set flag (Note: the function to remove it from the deck is appended to perk_list.lua and called there conditionally)
	if ModSettingGet(MOD_REMOVE_TINKER_PERK_FROM_DECK) then
		GameAddFlagRun(perk_flag)
	end
end

---- End: Tinker with Wands Everywhere


-- Engine Event Handlers

function OnModInit()
	RegisterTranslations()
    ModLuaFileAppend("data/scripts/perks/perk_reroll_init.lua", "mods/dead_isnt_dead_enhanced/files/scripts/perk_reroll_init_append.lua")
	ModLuaFileAppend("data/scripts/biomes/mountain/mountain_left_stub.lua", "mods/dead_isnt_dead_enhanced/files/scripts/mountain_left_stub_append.lua")
	if ModSettingGet(MOD_ADDITIONAL_CHECKPOINTS) then
		ModLuaFileAppend("data/scripts/biomes/pyramid_entrance.lua", "mods/dead_isnt_dead_enhanced/files/scripts/pyramid_entrance_append.lua")
		ModLuaFileAppend("data/scripts/biomes/lake.lua", "mods/dead_isnt_dead_enhanced/files/scripts/lake_append.lua")
	end
	ModLuaFileAppend("data/scripts/perks/perk_list.lua", "mods/dead_isnt_dead_enhanced/files/scripts/perk_list_append.lua" )
	SetUpTempleHeartPickupLogic()

	if ModIsEnabled("cheatgui") then
		-- Try not to interfere with the "Back" button on CheatGUI
		DEFAULT_GUI_OFFSET_X = 20
	end
	UpdateCachedModSettings()
end


function OnPlayerSpawned(player_id)
	UpdateCachedModSettings()
	SetWaitForKillFlagOnDeath(player_id)

	if ModSettingGet(MOD_ENABLE_TINKER) and GlobalsGetValue(IS_NEW_GAME_GLOBAL, "1") == "1" then
		ActivateTinker(player_id)
	end

	GlobalsSetValue(IS_NEW_GAME_GLOBAL, "0")
end


function OnWorldPreUpdate()
	_frame_player_id = GetPlayerID()
	if not _frame_player_id then
		return
	end	

	local damage_model_component = EntityGetFirstComponent(_frame_player_id, "DamageModelComponent")
	if not damage_model_component then
		GamePrintImportant("Error", "Missing DamageModelComponent")
		return
	end	

	local player_is_poly = IsPlayerPolymorphed(_frame_player_id)

	if IsPendingUpdateAfterPolyDeath() and not player_is_poly then
 		-- Player "died" previously while polymorphed, and just reverted back. We need to update their statuses instead of the sheep's
		UpdatePlayerStatusesAfterDeath(_frame_player_id)
		GlobalsSetValue(PENDING_UPDATE_AFTER_POLY_DEATH_GLOBAL, tostring(false))
	elseif ComponentGetValue2(damage_model_component, "hp") < 0.04 then
		 -- Less than 1 HP == Death (this should work with saving grace, because that sets the hp to 1)
		HandleDeathEvent(_frame_player_id)
	end

	--Set the wait_for_kill_flag_on_death bool on every frame because poly wipes it and also because we need to know if The Work has been completed
	SetWaitForKillFlagOnDeath(_frame_player_id)
end


function OnWorldPostUpdate()	
	-- Add GUI element (default is above wands)
	if _gui == nil then
		_gui = GuiCreate()
	end
	GuiStartFrame(_gui)	

	if not _enable_gui_element or not _frame_player_id or GameIsInventoryOpen() then 
		return 
	end

	local remaining_lives = GetRemainingLives()
	local lives_label = GameTextGet("$dead_isnt_dead_enhanced_lives")
    GuiText(_gui, _gui_x, _gui_y, lives_label .. " " .. GetRemainingLivesString(remaining_lives))
end
	

function OnPausedChanged(is_paused, is_inventory_pause) 
	if not is_paused and not is_inventory_pause then
		UpdateCachedModSettings()
	end
end

-- End: Engine Event Handlers

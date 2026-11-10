dofile("data/scripts/lib/mod_settings.lua")

local mod_id = "dead_isnt_dead_enhanced"
mod_settings_version = 2

local REMAINING_LIVES_GLOBAL = "dead_isnt_dead_enhanced.remaininglives"
local RESPAWN_X_GLOBAL = "dead_isnt_dead_enhanced.respawn_x"
local RESPAWN_Y_GLOBAL = "dead_isnt_dead_enhanced.respawn_y"
local UNLIMITED_LIVES = "unlimited_lives"
local REFRESH_SPELLS = "refresh_spells"
local DROP_GOLD = "drop_gold"
local LOSE_MAX_HEALTH = "lose_max_health"
local FULL_HEALTH_ON_NEW_LIFE = "full_health_on_new_life"
local DEFAULT_LIVES = "extra_lives"
local EXTRA_LIFE_ON_MOUNTAIN_HEART = "extra_life_on_mountain_heart"
local ADDITIONAL_CHECKPOINTS = "additional_checkpoints"
local ENABLE_GUI_ELEMENT = "enable_gui_element"
local ENABLE_TINKER = "enable_tinker"
local REMOVE_TINKER_PERK_FROM_DECK = "remove_tinker_perk_from_deck"
local RESET_SPAWN_POINT = "reset_spawn_point"
local GUI_X = "gui_x"
local GUI_Y = "gui_y"
local DEFAULT_GUI_X = 20
local DEFAULT_GUI_Y = 10
local DEFAULT_GUI_OFFSET_X = 0
local DEFAULT_GUI_OFFSET_Y = 0

local show_reset_respawn_message = false
local last_reset_frame = -1

if ModIsEnabled("cheatgui") then
    -- Try not to interfere with the "Back" button on CheatGUI
    DEFAULT_GUI_OFFSET_X = 20
end

function DefaultGuiX()
    return DEFAULT_GUI_X + DEFAULT_GUI_OFFSET_X
end

function DefaultGuiY()
    return DEFAULT_GUI_Y + DEFAULT_GUI_OFFSET_Y
end

function ExtraLivesChangeCallback(mod_id, gui, in_main_menu, setting, old_value, new_value)
    if old_value == new_value then return end
    -- Force Slider to Integers only
    local lives_int = math.floor(new_value + 0.5) 
    if not in_main_menu then
       	GlobalsSetValue(REMAINING_LIVES_GLOBAL, tostring(lives_int)) 
    end
    ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), lives_int, false)
end

function PercentSliderChangeCallback(mod_id, gui, in_main_menu, setting, old_value, new_value)
    if old_value == new_value then return end
    -- Force Slider to Integers only
    ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), math.floor(new_value + 0.5), false)
end

function GuiPositionChangeCallback(mod_id, gui, in_main_menu, setting, old_value, new_value)
    if old_value == new_value or new_value == "" then return end
    local width = 640
    local height = 360

    if gui then
        width, height = GuiGetScreenDimensions(gui)
    end

    if setting.id == GUI_X and (tonumber(new_value) or DefaultGuiX()) > width then
        new_value = tostring(width - 35)
    elseif setting.id == GUI_Y and (tonumber(new_value) or DefaultGuiY())  > height then
        new_value = tostring(height - 15)
    end
    ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), new_value, false)
end

function ResetSpawnPointChangeCallback(mod_id, gui, in_main_menu, setting, old_value, new_value)
    if new_value then
        if not in_main_menu then
            GlobalsSetValue(RESPAWN_X_GLOBAL, "")
            GlobalsSetValue(RESPAWN_Y_GLOBAL, "")
            show_reset_respawn_message = true
            last_reset_frame = GameGetFrameNum and GameGetFrameNum() or 0
        end
        -- Reset the checkbox toggle back to false
        ModSettingSetNextValue(mod_setting_get_id(mod_id, setting), false, false)
    end
end

function SetRespawnResetGUINotification(mod_id, gui, in_main_menu, im_id, setting)
    -- First, draw the standard checkbox setting row
    mod_setting_bool(mod_id, gui, in_main_menu, im_id, setting)
    if show_reset_respawn_message then
        local current_frame = GameGetFrameNum and GameGetFrameNum() or 0  
        -- Display the message for 30 frames (i.e., .5 sec after the menu closes)
        if current_frame < (last_reset_frame + 30) and current_frame >= last_reset_frame then
            GuiColorSetForNextWidget(gui, 0.0, 1.0, 0.0, 1.0)
            GuiText(gui, 85, -11, "Spawn Point Reset!")
        else
            show_reset_respawn_message = false
            last_reset_frame = -1
        end
    end
end


mod_settings = 
{
    {
        category_id = "lives_options",
        ui_name = "Lives",
        ui_description = "Limit your Extra Lives, or leave Unlimited",
        settings = {          
            {
                id = UNLIMITED_LIVES,
                ui_name = "Unlimited Lives",
                ui_description = "When turned Off, the player will be given the number of extra lives in the slider below",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
            },
            {
                id = DEFAULT_LIVES,
                ui_name = "Extra Lives",
                ui_description = "The number of extra lives the player will be given when not Unlimited",
                value_default = 2,
                value_min = 0,
                value_max = 10,
                type = "slider",
                scope = MOD_SETTING_SCOPE_RUNTIME,
                change_fn = ExtraLivesChangeCallback,
            },
        },
    },
    {
        category_id = "options",
        ui_name = "Options",
        ui_description = "Settings to make death hurt less or more",
        settings = {      
            {
                id = FULL_HEALTH_ON_NEW_LIFE,
                ui_name = "Full Health on New Life",
                ui_description = "Restores all HP at the start of each new life (otherwise, set to 100 HP)",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
            },	
            {
                id = REFRESH_SPELLS,
                ui_name = "Refresh Player Spells on New Life",
                ui_description = "Refreshes all spell charges in the player's wands and inventory at the start of each new life",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
            },
            {
                id = DROP_GOLD,
                ui_name = "Drop Gold on Death",
                ui_description = "Drops a percentage of gold on death.",
                value_default = 0,
                value_min = 0,
                value_max = 100,
                type = "slider",
                value_display_formatting = " $0 %",
                scope = MOD_SETTING_SCOPE_RUNTIME,
                change_fn = PercentSliderChangeCallback,
            },
             {
                id = LOSE_MAX_HEALTH,
                ui_name = "Lose Max Health on Death",
                ui_description = "Max Health drops by a percentage on death (to a minimum of 10 Max HP).",
                value_default = 0,
                value_min = 0,
                value_max = 99,
                type = "slider",
                value_display_formatting = " $0 %",
                scope = MOD_SETTING_SCOPE_RUNTIME,
                change_fn = PercentSliderChangeCallback,
            },           
            {
                id = ADDITIONAL_CHECKPOINTS,
                ui_name = "Additional Checkpoints",
                ui_description = "Adds additional checkpoints (Lake Hut and Pyramid, for now).",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
            },            
        },
    },
    {
        category_id = "extra_life_pickup",
        ui_name = "Add an Extra Life on:",
        ui_description = "Add one extra life when certain events occur",
        settings = {      
            {
                id = EXTRA_LIFE_ON_MOUNTAIN_HEART,
                ui_name = "Holy Mountain Heart Pickup",
                ui_description = "Grabbing the full HP restore in a Holy Mountain gives a 1-Up",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
            },	
        },
    }, 
    {
        category_id = "gui_settings",
        ui_name = "'Lives' GUI Settings",
        ui_description = "Override the default position the 'Lives' GUI Element or disable it entirely",
        settings = { 
            {
                id = ENABLE_GUI_ELEMENT,
                ui_name = "Enable GUI Element",
                ui_description = "Displays the 'Lives' GUI Element",
                value_default = true,
                scope = MOD_SETTING_SCOPE_RUNTIME,
            },                     
            {
                id = GUI_X, 
                ui_name = "Position X", 
                ui_description = "Blank for the default",
                value_default = "",
                allowed_characters = "0123456789",
                text_max_length = 4,
                scope = MOD_SETTING_SCOPE_RUNTIME, 
                change_fn = GuiPositionChangeCallback,
            },
            {   id = GUI_Y, 
                ui_name = "Position Y",
                ui_description = "Blank for default",
                value_default = "",
                allowed_characters = "0123456789",
                text_max_length = 4,
                scope = MOD_SETTING_SCOPE_RUNTIME, 
                change_fn = GuiPositionChangeCallback, 
            },
          
        },
    },
    {
        category_id = "tinker_settings",
        ui_name = "Tinker with Wands Everywhere",
        ui_description = "Start a new game with the Tinker with Wands Everywhere perk",
        settings = { 
            {
                id = ENABLE_TINKER,
                ui_name = "Enable Perk on New Game",
                ui_description = "Enables the Tinker with Wands Everywhere perk on New Game",
                value_default = false,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
            },                     
            {
                id = REMOVE_TINKER_PERK_FROM_DECK,
                ui_name = "Remove Perk From Deck When Granted",
                ui_description = "Turn Off if you're using seed inspection tools to preview perks",
                value_default = true,
                scope = MOD_SETTING_SCOPE_NEW_GAME,
            },

        },
    },   
    {
        category_id = "reset_spawn_point",
        ui_name = "Reset Spawn Point (In-Game Only)",
        ui_description = "Click to reset your spawn point to the Mountain Entrance.",
        settings = {      
            {
                id = RESET_SPAWN_POINT,
                ui_name = "Click to Reset",
                ui_description = "Click to reset your spawn point to the Mountain Entrance.",
                value_default = false,
                scope = MOD_SETTING_SCOPE_RUNTIME,
                change_fn = ResetSpawnPointChangeCallback, -- Handles the click & logic
                ui_fn = SetRespawnResetGUINotification,   -- Handles drawing the side text
            },	
        },
    },   
}   	 
    
-- This function is called to ensure the correct setting values are visible to the game via ModSettingGet(). your mod's settings don't work if you don't have a function like this defined in settings.lua.
-- This function is called:
--		- when entering the mod settings menu (init_scope will be MOD_SETTINGS_SCOPE_ONLY_SET_DEFAULT)
-- 		- before mod initialization when starting a new game (init_scope will be MOD_SETTING_SCOPE_NEW_GAME)
--		- when entering the game after a restart (init_scope will be MOD_SETTING_SCOPE_RESTART)
--		- at the end of an update when mod settings have been changed via ModSettingsSetNextValue() and the game is unpaused (init_scope will be MOD_SETTINGS_SCOPE_RUNTIME)
function ModSettingsUpdate( init_scope )
	local old_version = mod_settings_get_version( mod_id ) -- This can be used to migrate some settings between mod versions.

	if old_version <= 1 then
		local old_limit_extra_lives = ModSettingGet("limit_extra_lives") or false

		ModSettingSet(UNLIMITED_LIVES, not old_limit_extra_lives)
		ModSettingSetNextValue(UNLIMITED_LIVES, not old_limit_extra_lives, false)
        old_version = 2       
	end

	mod_settings_update( mod_id, mod_settings, init_scope )
end

-- This function should return the number of visible setting UI elements.
-- Your mod's settings wont be visible in the mod settings menu if this function isn't defined correctly.
-- If your mod changes the displayed settings dynamically, you might need to implement custom logic.
-- The value will be used to determine whether or not to display various UI elements that link to mod settings.
-- At the moment it is fine to simply return 0 or 1 in a custom implementation, but we don't guarantee that will be the case in the future.
-- This function is called every frame when in the settings menu.
function ModSettingsGuiCount()
	-- if (not DebugGetIsDevBuild()) then --if these lines are enabled, the menu only works in noita_dev.exe.
	-- 	return 0
	-- end

	return mod_settings_gui_count( mod_id, mod_settings )
end

function ModSettingsGui( gui, in_main_menu )
  mod_settings_gui( mod_id, mod_settings, gui, in_main_menu )
end
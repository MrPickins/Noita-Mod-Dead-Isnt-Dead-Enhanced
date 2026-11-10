-- Appended to the normal item_pickup to allow for custom 1-Up logic

local function dead_isnt_dead_enhanced_handle_pickup()
    local REMAINING_LIVES_GLOBAL = "dead_isnt_dead_enhanced.remaininglives"
    local UNLIMITED_LIVES_MOD = "dead_isnt_dead_enhanced.unlimited_lives"
    local DEFAULT_LIVES = "dead_isnt_dead_enhanced.extra_lives"
    local EXTRA_LIFE_ON_MOUNTAIN_HEART = "dead_isnt_dead_enhanced.extra_life_on_mountain_heart"

    local function GetRemainingLives()
        local remaining_lives
        local remaining_lives_string = GlobalsGetValue(REMAINING_LIVES_GLOBAL)
        if not remaining_lives_string or remaining_lives_string == "" then
            remaining_lives = ModSettingGet(DEFAULT_LIVES) or 0
            GlobalsSetValue(REMAINING_LIVES_GLOBAL, tostring(remaining_lives))
        else
            remaining_lives = tonumber(remaining_lives_string) or 0
        end
        return remaining_lives
    end

    local function IncrementRemainingLives()
        local remaining_lives_string = tostring(GetRemainingLives() + 1)
        GlobalsSetValue(REMAINING_LIVES_GLOBAL, remaining_lives_string)
    end

    if not ModSettingGet(UNLIMITED_LIVES_MOD) and ModSettingGet(EXTRA_LIFE_ON_MOUNTAIN_HEART) and entity_who_picked ~= nil then 
        IncrementRemainingLives()
    end
end

dead_isnt_dead_enhanced_handle_pickup()

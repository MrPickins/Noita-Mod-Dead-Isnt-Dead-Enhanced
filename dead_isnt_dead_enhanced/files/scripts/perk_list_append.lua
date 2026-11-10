
if ModSettingGet("dead_isnt_dead_enhanced.enable_tinker") and ModSettingGet("dead_isnt_dead_enhanced.remove_tinker_perk_from_deck") then
    -- Remove Perk from the Deck, if it exists
    for i = #perk_list, 1, -1 do
        if perk_list[i].id == 'EDIT_WANDS_EVERYWHERE' then
            table.remove(perk_list, i)
        end
    end
end

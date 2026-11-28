# Dead Isn't Dead: Enhanced (Noita Mod)

Dying continues to be just a minor setback. 

This is a continuation of [qm's classic "Dead Isn't Dead"](https://steamcommunity.com/sharedfiles/filedetails/?id=2007426411) infinite lives mod, majorly rewritten to add configuration options, increased mod compatibility, and fixes for some issues.

### Note:
Due to the way multiplayer mods handle world and player states, this will probably not work with them (please let me know if you get it to work). If and when I have time, I'll likely need a separate mod for multiplayer scenarios.

## Installation:

### Steam Workshop (Recommended)
Subscribe on the [Steam Workshop page](https://steamcommunity.com/sharedfiles/filedetails/?id=3727486832) and enable **Dead Isn't Dead: Enhanced** in Noita's in-game Mods menu.

### Manual Installation (GOG / Non-Steam)
1. Download `dead_isnt_dead_enhanced.zip` from the [**Latest Release**](https://github.com/MrPickins/Noita-Mod-Dead-Isnt-Dead-Enhanced/releases/latest) page.
2. Extract the archive directly into your `Noita/mods/` folder (so that `init.lua` ends up at `Noita/mods/dead_isnt_dead_enhanced/init.lua`).
3. Launch Noita, open the **Mods** menu, and enable **Dead Isn't Dead: Enhanced** (allow unsafe/external mods if prompted).

## How It Works:
* **Checkpoints:** Checkpoints remain mapped to the perk reroll scales, still visually altered to display a golden ankh. Simply walk near a scale to lock in your respawn location.
* **Perk Synergy:** Operates after both native perks: Saving Grace and Extra Life.
* **Poly:** You *will* die while polymorphed, but will revive as normal, if you have lives left.

## New Mod Configurations & Customization:
You can now customize your extra life mechanics directly from the Noita mod settings menu (at the main menu or any time in-game) to match your preferred playstyle:
* **Configure Total Lives:** Toggle infinite lives or set a strict maximum life counter (0-10) for your run. Includes an on-screen Lives UI overlay. Note: changing this in-game will set your current lives to the selected value.
* **Spell Refresh Option:** Choose whether your spell charges are fully restored on new lives (includes wands and inventory).
* **Gold Loss Penalty:** Configure a percentage of gold to drop upon death, adding some stakes to your runs.
* **Lose Max Health on Death:** Want even more tension? Configure a percentage of Max Health to lose on death.
* **Health Scaling Option:** Adjust whether you return at full max health or the default 100 HP.
* **Extra Life On Holy Mountain Heart Pickup:** Choose if you'd like Holy Mountain HP refill hearts to also act as 1-Ups.
* **Additional Checkpoints:** For now, at the Lake Hut and Pyramid entrance, but I'm open to adding more.
* **Tinker with Wands Everywhere Option:** Because why not? Additionally, gives you the option to leave the perk in the deck so tools like Noitool will still show the correct Holy Mountain perks for your seed (although, a duplicate Tinker perk can spawn again naturally).
* **Spawn Point Reset:** An option in the Mod Settings that will reset your respawn point to the Mountain Entrance when clicked. Note this is for In-Game use only.

## Modernization & Framework Upgrades:
* **Polymorph Persistent Tracking:** State tracking has been changed to remain persistent, restoring player health and status after reverting from polymorphed shapes post-death.
* **Clean File Appends (for high mod compatibility):** Rewritten to utilize Noita's native script append system. This completely eliminates file overwrites, making it safer to run alongside other mods.

## AI Usage Disclosure
Localization and some helper functions were implemented using AI tools. Core logic is hand-written.

## License & Credits
* **Original Mod:** Created by **qm** — [Dead Isn't Dead on Steam Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=2007426411).
* **License:** Per qm's discussion posts on the original Steam Workshop page, *Dead Isn't Dead* carries an implied MIT License. This enhanced continuation is released under the same [MIT License](LICENSE).
* A big thanks to qm for creating the original Dead Isn't Dead mod and making so much more of the game accessible (it helped me immensely in the beginning). 

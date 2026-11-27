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
local last_language = ""

local translations = {
    ["English"] = {
        spawn_reset = "Spawn Point Reset!",
        cat_lives_name = "Lives",
        cat_lives_desc = "Limit your Extra Lives, or leave Unlimited",
        unlimited_name = "Unlimited Lives",
        unlimited_desc = "When turned Off, the player will be given the number of extra lives in the slider below",
        extra_lives_name = "Extra Lives",
        extra_lives_desc = "The number of extra lives the player will be given when not Unlimited",
        cat_options_name = "Options",
        cat_options_desc = "Settings to make death hurt less or more",
        full_hp_name = "Full Health on New Life",
        full_hp_desc = "Restores all HP at the start of each new life (otherwise, set to 100 HP)",
        refresh_spells_name = "Refresh Player Spells on New Life",
        refresh_spells_desc = "Refreshes all spell charges in the player's wands and inventory at the start of each new life",
        drop_gold_name = "Drop Gold on Death",
        drop_gold_desc = "Drops a percentage of gold on death.",
        lose_max_hp_name = "Lose Max Health on Death",
        lose_max_hp_desc = "Max Health drops by a percentage on death (to a minimum of 10 Max HP).",
        checkpoints_name = "Additional Checkpoints",
        checkpoints_desc = "Adds additional checkpoints (Lake Hut and Pyramid, for now).",
        cat_pickup_name = "Add an Extra Life on:",
        cat_pickup_desc = "Add one extra life when certain events occur",
        heart_pickup_name = "Holy Mountain Heart Pickup",
        heart_pickup_desc = "Grabbing the full HP restore in a Holy Mountain gives a 1-Up",
        cat_gui_name = "'Lives' GUI Settings",
        cat_gui_desc = "Override the default position of the 'Lives' GUI Element or disable it entirely",
        enable_gui_name = "Enable GUI Element",
        enable_gui_desc = "Displays the 'Lives' GUI Element",
        gui_x_name = "Position X",
        gui_x_desc = "Blank for the default",
        gui_y_name = "Position Y",
        gui_y_desc = "Blank for the default",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Start a new game with the {tinker} perk",
        enable_tinker_name = "Enable Perk on New Game",
        enable_tinker_desc = "Enables the {tinker} perk on New Game",
        remove_tinker_name = "Remove Perk From Deck When Granted",
        remove_tinker_desc = "Turn Off if you're using seed inspection tools to preview perks",
        cat_reset_name = "Reset Spawn Point (In-Game Only)",
        cat_reset_desc = "Click to reset your spawn point to the Mountain Entrance.",
        reset_btn_name = "Click to Reset",
        reset_btn_desc = "Click to reset your spawn point to the Mountain Entrance.",
    },
    ["русский"] = {
        spawn_reset = "Точка возрождения сброшена!",
        cat_lives_name = "Жизни",
        cat_lives_desc = "Ограничьте число доп. жизней или оставьте бесконечными",
        unlimited_name = "Бесконечные жизни",
        unlimited_desc = "Если выключено, игрок получит число доп. жизней, указанное ползунком ниже",
        extra_lives_name = "Дополнительные жизни",
        extra_lives_desc = "Число дополнительных жизней, когда бесконечные жизни выключены",
        cat_options_name = "Параметры",
        cat_options_desc = "Параметры, делающие смерть менее или более суровой",
        full_hp_name = "Полное здоровье при новой жизни",
        full_hp_desc = "Восстанавливает все ОЗ в начале новой жизни (иначе устанавливается 100 ОЗ)",
        refresh_spells_name = "Восстанавливать заряды заклинаний при новой жизни",
        refresh_spells_desc = "Восстанавливает заряды всех заклинаний в жезлах и инвентаре в начале новой жизни",
        drop_gold_name = "Потеря золота при смерти",
        drop_gold_desc = "При смерти теряется указанный процент золота.",
        lose_max_hp_name = "Снижение макс. здоровья при смерти",
        lose_max_hp_desc = "Макс. ОЗ снижается на указанный процент при смерти (минимум до 10 макс. ОЗ).",
        checkpoints_name = "Дополнительные контрольные точки",
        checkpoints_desc = "Добавляет дополнительные контрольные точки (Хижина у озера и Пирамида).",
        cat_pickup_name = "Добавить доп. жизнь при:",
        cat_pickup_desc = "Даёт одну дополнительную жизнь при определённых событиях",
        heart_pickup_name = "Подборе сердца в Святой горе",
        heart_pickup_desc = "Восстановление полного здоровья в Святой горе даёт +1 жизнь",
        cat_gui_name = "Настройки интерфейса «Жизни»",
        cat_gui_desc = "Измените положение счётчика жизней на экране или отключите его",
        enable_gui_name = "Показывать элемент интерфейса",
        enable_gui_desc = "Отображает счётчик жизней на экране",
        gui_x_name = "Позиция X",
        gui_x_desc = "Оставьте пустым для значения по умолчанию",
        gui_y_name = "Позиция Y",
        gui_y_desc = "Оставьте пустым для значения по умолчанию",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Начать новую игру с перком «{tinker}»",
        enable_tinker_name = "Выдавать перк в новой игре",
        enable_tinker_desc = "Включает перк «{tinker}» при старте новой игры",
        remove_tinker_name = "Убирать перк из колоды при выдаче",
        remove_tinker_desc = "Отключите, если используете инструменты просмотра сида для предпросмотра перков",
        cat_reset_name = "Сброс точки возрождения (только в игре)",
        cat_reset_desc = "Нажмите, чтобы сбросить точку возрождения ко входу в гору.",
        reset_btn_name = "Нажмите для сброса",
        reset_btn_desc = "Нажмите, чтобы сбросить точку возрождения ко входу в гору.",
    },
    ["简体中文"] = {
        spawn_reset = "重生点已重置！",
        cat_lives_name = "生命数量",
        cat_lives_desc = "限制额外生命数量，或保持无限生命",
        unlimited_name = "无限生命",
        unlimited_desc = "关闭后，玩家将获得下方滑块设定的额外生命数量",
        extra_lives_name = "额外生命",
        extra_lives_desc = "未开启无限生命时玩家获得的额外生命数量",
        cat_options_name = "选项",
        cat_options_desc = "调整死亡惩罚轻重的设置",
        full_hp_name = "新生命开始时恢复满血",
        full_hp_desc = "每次开始新生命时恢复全部生命值（否则设为 100 点生命值）",
        refresh_spells_name = "新生命开始时刷新法术充能",
        refresh_spells_desc = "每次开始新生命时刷新魔杖和物品栏中所有法术的使用次数",
        drop_gold_name = "死亡时掉落黄金",
        drop_gold_desc = "死亡时掉落一定百分比的黄金。",
        lose_max_hp_name = "死亡时降低生命上限",
        lose_max_hp_desc = "死亡时生命上限按百分比降低（最低降至 10 点生命上限）。",
        checkpoints_name = "额外检查点",
        checkpoints_desc = "添加额外的检查点（目前包括湖边小屋和金字塔）。",
        cat_pickup_name = "在以下情况增加 1 条额外生命：",
        cat_pickup_desc = "发生特定事件时增加一条额外生命",
        heart_pickup_name = "在神圣之山拾取红心",
        heart_pickup_desc = "在神圣之山拾取完全恢复生命值时获得 1 条额外生命",
        cat_gui_name = "“生命”界面设置",
        cat_gui_desc = "覆盖“生命”界面元素的默认位置或将其完全禁用",
        enable_gui_name = "启用界面元素",
        enable_gui_desc = "在屏幕上显示“生命”界面元素",
        gui_x_name = "X 坐标",
        gui_x_desc = "留空则使用默认值",
        gui_y_name = "Y 坐标",
        gui_y_desc = "留空则使用默认值",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "新游戏开局自带“{tinker}”天赋",
        enable_tinker_name = "新游戏启用此天赋",
        enable_tinker_desc = "在开始新游戏时启用“{tinker}”天赋",
        remove_tinker_name = "授予后从天赋池中移除",
        remove_tinker_desc = "如果正在使用种子查看工具预览天赋，请关闭此项",
        cat_reset_name = "重置重生点（仅限局内）",
        cat_reset_desc = "点击将重生点重置为山的入口。",
        reset_btn_name = "点击重置",
        reset_btn_desc = "点击将重生点重置为山的入口。",
    },
    ["Español"] = {
        spawn_reset = "¡Punto de aparición restablecido!",
        cat_lives_name = "Vidas",
        cat_lives_desc = "Limita tus vidas extra o déjalas ilimitadas",
        unlimited_name = "Vidas ilimitadas",
        unlimited_desc = "Al desactivarlo, el jugador recibirá el número de vidas extra del deslizador inferior",
        extra_lives_name = "Vidas extra",
        extra_lives_desc = "Número de vidas extra que recibe el jugador cuando no son ilimitadas",
        cat_options_name = "Opciones",
        cat_options_desc = "Ajustes para hacer que la muerte duela más o menos",
        full_hp_name = "Salud completa en nueva vida",
        full_hp_desc = "Restaura todos los PS al iniciar cada vida nueva (si no, se fija en 100 PS)",
        refresh_spells_name = "Recargar hechizos en nueva vida",
        refresh_spells_desc = "Recarga todos los usos de hechizos en varitas e inventario al iniciar una nueva vida",
        drop_gold_name = "Soltar oro al morir",
        drop_gold_desc = "Suelta un porcentaje de oro al morir.",
        lose_max_hp_name = "Perder salud máxima al morir",
        lose_max_hp_desc = "La salud máxima baja un porcentaje al morir (hasta un mínimo de 10 PS máx.).",
        checkpoints_name = "Puntos de control adicionales",
        checkpoints_desc = "Añade puntos de control extra (Cabaña del Lago y Pirámide, por ahora).",
        cat_pickup_name = "Añadir una vida extra al:",
        cat_pickup_desc = "Añade una vida extra cuando ocurren ciertos eventos",
        heart_pickup_name = "Recoger un corazón en una Montaña Sagrada",
        heart_pickup_desc = "Recoger la restauración total de PS en una Montaña Sagrada otorga 1 vida extra",
        cat_gui_name = "Ajustes de interfaz 'Vidas'",
        cat_gui_desc = "Cambia la posición predeterminada del contador de vidas o desactívalo",
        enable_gui_name = "Activar elemento de interfaz",
        enable_gui_desc = "Muestra el elemento de interfaz 'Vidas'",
        gui_x_name = "Posición X",
        gui_x_desc = "Dejar en blanco para el valor predeterminado",
        gui_y_name = "Posición Y",
        gui_y_desc = "Dejar en blanco para el valor predeterminado",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Empieza una partida nueva con la ventaja {tinker}",
        enable_tinker_name = "Activar ventaja en partida nueva",
        enable_tinker_desc = "Activa {tinker} al iniciar una partida nueva",
        remove_tinker_name = "Quitar ventaja del mazo al otorgarla",
        remove_tinker_desc = "Desactívalo si usas herramientas de semilla para previsualizar ventajas",
        cat_reset_name = "Restablecer punto de aparición (solo durante la partida)",
        cat_reset_desc = "Haz clic para restablecer tu punto de aparición a la entrada de la montaña.",
        reset_btn_name = "Clic para restablecer",
        reset_btn_desc = "Haz clic para restablecer tu punto de aparición a la entrada de la montaña.",
    },
    ["Português (Brasil)"] = {
        spawn_reset = "Ponto de renascimento redefinido!",
        cat_lives_name = "Vidas",
        cat_lives_desc = "Limite suas vidas extras ou deixe ilimitadas",
        unlimited_name = "Vidas ilimitadas",
        unlimited_desc = "Quando desligado, o jogador receberá o número de vidas extras definido abaixo",
        extra_lives_name = "Vidas extras",
        extra_lives_desc = "Número de vidas extras recebidas quando não forem ilimitadas",
        cat_options_name = "Opções",
        cat_options_desc = "Configurações para tornar a morte menos ou mais punitiva",
        full_hp_name = "Vida cheia na nova vida",
        full_hp_desc = "Restaura toda a vida ao iniciar cada nova vida (caso contrário, define como 100 de vida)",
        refresh_spells_name = "Recarregar feitiços na nova vida",
        refresh_spells_desc = "Recarrega todas as cargas de feitiços nas varinhas e inventário ao iniciar uma nova vida",
        drop_gold_name = "Soltar ouro ao morrer",
        drop_gold_desc = "Solta uma porcentagem de ouro ao morrer.",
        lose_max_hp_name = "Perder vida máxima ao morrer",
        lose_max_hp_desc = "A vida máxima cai em uma porcentagem ao morrer (até o mínimo de 10 de vida máx.).",
        checkpoints_name = "Checkpoints adicionais",
        checkpoints_desc = "Adiciona checkpoints extras (Cabana do Lago e Pirâmide, por enquanto).",
        cat_pickup_name = "Adicionar uma vida extra ao:",
        cat_pickup_desc = "Adiciona uma vida extra quando certos eventos ocorrem",
        heart_pickup_name = "Pegar um coração na Montanha Sagrada",
        heart_pickup_desc = "Pegar a restauração total de vida em uma Montanha Sagrada dá 1 vida extra",
        cat_gui_name = "Configurações da interface 'Vidas'",
        cat_gui_desc = "Altere a posição padrão do contador de vidas ou desative-o",
        enable_gui_name = "Ativar elemento da interface",
        enable_gui_desc = "Exibe o elemento da interface 'Vidas'",
        gui_x_name = "Posição X",
        gui_x_desc = "Em branco para o padrão",
        gui_y_name = "Posição Y",
        gui_y_desc = "Em branco para o padrão",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Comece um novo jogo com a vantagem {tinker}",
        enable_tinker_name = "Ativar vantagem no novo jogo",
        enable_tinker_desc = "Ativa {tinker} ao iniciar um novo jogo",
        remove_tinker_name = "Remover vantagem do baralho ao conceder",
        remove_tinker_desc = "Desative se estiver usando ferramentas de seed para prever vantagens",
        cat_reset_name = "Redefinir ponto de renascimento (apenas durante a partida)",
        cat_reset_desc = "Clique para redefinir seu ponto de renascimento para a entrada da montanha.",
        reset_btn_name = "Clique para redefinir",
        reset_btn_desc = "Clique para redefinir seu ponto de renascimento para a entrada da montanha.",
    },
    ["Deutsch"] = {
        spawn_reset = "Spawnpunkt zurückgesetzt!",
        cat_lives_name = "Leben",
        cat_lives_desc = "Begrenze deine Extraleben oder lasse sie unbegrenzt",
        unlimited_name = "Unbegrenzte Leben",
        unlimited_desc = "Wenn deaktiviert, erhält der Spieler die unten eingestellte Anzahl an Extraleben",
        extra_lives_name = "Extraleben",
        extra_lives_desc = "Anzahl der Extraleben, wenn unbegrenzte Leben deaktiviert sind",
        cat_options_name = "Optionen",
        cat_options_desc = "Einstellungen, um den Tod milder oder härter zu machen",
        full_hp_name = "Volle Gesundheit bei neuem Leben",
        full_hp_desc = "Stellt zu Beginn jedes neuen Lebens alle LP wieder her (sonst 100 LP)",
        refresh_spells_name = "Zauber bei neuem Leben auffüllen",
        refresh_spells_desc = "Füllt zu Beginn jedes neuen Lebens alle Zauberladungen in Stäben und Inventar auf",
        drop_gold_name = "Gold beim Tod fallen lassen",
        drop_gold_desc = "Lässt beim Tod einen Prozentsatz an Gold fallen.",
        lose_max_hp_name = "Max. Gesundheit beim Tod verlieren",
        lose_max_hp_desc = "Max. Gesundheit sinkt beim Tod prozentual (bis auf mindestens 10 max. LP).",
        checkpoints_name = "Zusätzliche Checkpoints",
        checkpoints_desc = "Fügt zusätzliche Checkpoints hinzu (derzeit Seehütte und Pyramide).",
        cat_pickup_name = "Ein Extraleben hinzufügen bei:",
        cat_pickup_desc = "Fügt bei bestimmten Ereignissen ein Extraleben hinzu",
        heart_pickup_name = "Aufsammeln eines Herzens im Heiligen Berg",
        heart_pickup_desc = "Das Aufsammeln der vollen LP-Heilung im Heiligen Berg gibt 1 Extraleben",
        cat_gui_name = "'Leben'-UI-Einstellungen",
        cat_gui_desc = "Standardposition des 'Leben'-UI-Elements überschreiben oder ganz deaktivieren",
        enable_gui_name = "UI-Element aktivieren",
        enable_gui_desc = "Zeigt das 'Leben'-UI-Element an",
        gui_x_name = "Position X",
        gui_x_desc = "Leer lassen für den Standardwert",
        gui_y_name = "Position Y",
        gui_y_desc = "Leer lassen für den Standardwert",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Neues Spiel mit dem Vorteil '{tinker}' starten",
        enable_tinker_name = "Vorteil bei neuem Spiel aktivieren",
        enable_tinker_desc = "Aktiviert '{tinker}' beim Start eines neuen Spiels",
        remove_tinker_name = "Vorteil nach Vergabe aus Deck entfernen",
        remove_tinker_desc = "Deaktivieren, falls Seed-Tools zur Vorteilsvorschau genutzt werden",
        cat_reset_name = "Spawnpunkt zurücksetzen (nur im Spiel)",
        cat_reset_desc = "Klicken, um den Spawnpunkt auf den Bergeingang zurückzusetzen.",
        reset_btn_name = "Zum Zurücksetzen klicken",
        reset_btn_desc = "Klicken, um den Spawnpunkt auf den Bergeingang zurückzusetzen.",
    },
    ["Français"] = {
        spawn_reset = "Point d'apparition réinitialisé !",
        cat_lives_name = "Vies",
        cat_lives_desc = "Limitez vos vies supplémentaires ou laissez-les illimitées",
        unlimited_name = "Vies illimitées",
        unlimited_desc = "Si désactivé, le joueur reçoit le nombre de vies supplémentaires défini ci-dessous",
        extra_lives_name = "Vies supplémentaires",
        extra_lives_desc = "Nombre de vies supplémentaires accordées lorsque les vies ne sont pas illimitées",
        cat_options_name = "Options",
        cat_options_desc = "Paramètres pour rendre la mort plus ou moins punitive",
        full_hp_name = "Santé complète à chaque nouvelle vie",
        full_hp_desc = "Restaure tous les PV au début de chaque nouvelle vie (sinon, fixé à 100 PV)",
        refresh_spells_name = "Recharger les sorts à chaque nouvelle vie",
        refresh_spells_desc = "Recharge toutes les utilisations de sorts des baguettes et de l'inventaire à chaque nouvelle vie",
        drop_gold_name = "Perdre de l'or à la mort",
        drop_gold_desc = "Fait tomber un pourcentage d'or à la mort.",
        lose_max_hp_name = "Perdre des PV max à la mort",
        lose_max_hp_desc = "Les PV max diminuent d'un pourcentage à la mort (jusqu'à un minimum de 10 PV max).",
        checkpoints_name = "Points de contrôle supplémentaires",
        checkpoints_desc = "Ajoute des points de contrôle supplémentaires (Cabane du lac et Pyramide pour l'instant).",
        cat_pickup_name = "Ajouter une vie supplémentaire en cas de :",
        cat_pickup_desc = "Ajoute une vie supplémentaire lorsque certains événements se produisent",
        heart_pickup_name = "Ramassage d'un cœur dans une Montagne sacrée",
        heart_pickup_desc = "Ramasser le soin complet dans une Montagne sacrée donne 1 vie supplémentaire",
        cat_gui_name = "Paramètres d'interface 'Vies'",
        cat_gui_desc = "Modifier la position par défaut de l'élément d'interface 'Vies' ou le désactiver",
        enable_gui_name = "Activer l'élément d'interface",
        enable_gui_desc = "Affiche l'élément d'interface 'Vies'",
        gui_x_name = "Position X",
        gui_x_desc = "Laisser vide pour la valeur par défaut",
        gui_y_name = "Position Y",
        gui_y_desc = "Laisser vide pour la valeur par défaut",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Commencer une nouvelle partie avec l'atout {tinker}",
        enable_tinker_name = "Activer l'atout en nouvelle partie",
        enable_tinker_desc = "Active {tinker} au début d'une nouvelle partie",
        remove_tinker_name = "Retirer l'atout du paquet une fois accordé",
        remove_tinker_desc = "Désactivez si vous utilisez des outils de graine pour prévisualiser les atouts",
        cat_reset_name = "Réinitialiser le point d'apparition (uniquement en partie)",
        cat_reset_desc = "Cliquez pour réinitialiser votre point d'apparition à l'entrée de la montagne.",
        reset_btn_name = "Cliquer pour réinitialiser",
        reset_btn_desc = "Cliquez pour réinitialiser votre point d'apparition à l'entrée de la montagne.",
    },
    ["Italiano"] = {
        spawn_reset = "Punto di rientro reimpostato!",
        cat_lives_name = "Vite",
        cat_lives_desc = "Limita le tue vite extra o lasciale illimitate",
        unlimited_name = "Vite illimitate",
        unlimited_desc = "Se disattivato, il giocatore riceverà il numero di vite extra impostato qui sotto",
        extra_lives_name = "Vite extra",
        extra_lives_desc = "Numero di vite extra assegnate quando non sono illimitate",
        cat_options_name = "Opzioni",
        cat_options_desc = "Impostazioni per rendere la morte più o meno punitiva",
        full_hp_name = "Salute al massimo a ogni nuova vita",
        full_hp_desc = "Ripristina tutti i PS all'inizio di ogni nuova vita (altrimenti imposta a 100 PS)",
        refresh_spells_name = "Ricarica incantesimi alla nuova vita",
        refresh_spells_desc = "Ricarica tutti gli utilizzi degli incantesimi nelle bacchette e nell'inventario all'inizio di ogni nuova vita",
        drop_gold_name = "Perdi oro alla morte",
        drop_gold_desc = "Lascia cadere una percentuale di oro alla morte.",
        lose_max_hp_name = "Perdi salute massima alla morte",
        lose_max_hp_desc = "La salute massima diminuisce di una percentuale alla morte (fino a un minimo di 10 PS max).",
        checkpoints_name = "Checkpoint aggiuntivi",
        checkpoints_desc = "Aggiunge checkpoint aggiuntivi (Capanna sul lago e Piramide, per ora).",
        cat_pickup_name = "Aggiungi una vita extra per:",
        cat_pickup_desc = "Aggiunge una vita extra al verificarsi di determinati eventi",
        heart_pickup_name = "Raccolta del cuore nella Montagna Sacra",
        heart_pickup_desc = "Raccogliere il ripristino completo dei PS in una Montagna Sacra conferisce 1 vita extra",
        cat_gui_name = "Impostazioni dell'interfaccia 'Vite'",
        cat_gui_desc = "Modifica la posizione predefinita dell'elemento 'Vite' o disattivalo",
        enable_gui_name = "Attiva l'elemento dell'interfaccia",
        enable_gui_desc = "Mostra l'elemento dell'interfaccia 'Vite'",
        gui_x_name = "Posizione X",
        gui_x_desc = "Lascia vuoto per il valore predefinito",
        gui_y_name = "Posizione Y",
        gui_y_desc = "Lascia vuoto per il valore predefinito",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Inizia una nuova partita con il talento {tinker}",
        enable_tinker_name = "Attiva talento a inizio partita",
        enable_tinker_desc = "Attiva il talento {tinker} all'inizio di una nuova partita",
        remove_tinker_name = "Rimuovi talento dal mazzo quando assegnato",
        remove_tinker_desc = "Disattiva se usi strumenti per visualizzare in anteprima i talenti del seed",
        cat_reset_name = "Reimposta punto di rientro (solo in partita)",
        cat_reset_desc = "Clicca per reimpostare il punto di rientro all'ingresso della montagna.",
        reset_btn_name = "Clicca per reimpostare",
        reset_btn_desc = "Clicca per reimpostare il punto di rientro all'ingresso della montagna.",
    },
    ["Polski"] = {
        spawn_reset = "Punkt odrodzenia zresetowany!",
        cat_lives_name = "Życia",
        cat_lives_desc = "Ogranicz dodatkowe życia lub pozostaw nieograniczone",
        unlimited_name = "Nieograniczone życia",
        unlimited_desc = "Po wyłączeniu gracz otrzyma liczbę dodatkowych żyć ustawioną suwakiem poniżej",
        extra_lives_name = "Dodatkowe życia",
        extra_lives_desc = "Liczba dodatkowych żyć otrzymywanych, gdy nie są nieograniczone",
        cat_options_name = "Opcje",
        cat_options_desc = "Ustawienia zmniejszające lub zwiększające karę za śmierć",
        full_hp_name = "Pełne zdrowie w nowym życiu",
        full_hp_desc = "Przywraca pełne PŻ na początku każdego nowego życia (w przeciwnym razie ustawia 100 PŻ)",
        refresh_spells_name = "Odnów zaklęcia w nowym życiu",
        refresh_spells_desc = "Odnawia wszystkie ładunki zaklęć w różdżkach i ekwipunku na początku nowego życia",
        drop_gold_name = "Upuść złoto po śmierci",
        drop_gold_desc = "Powoduje upuszczenie określonego procentu złota po śmierci.",
        lose_max_hp_name = "Utrata maks. zdrowia po śmierci",
        lose_max_hp_desc = "Maks. zdrowie spada o określony procent po śmierci (minimum do 10 maks. PŻ).",
        checkpoints_name = "Dodatkowe punkty kontrolne",
        checkpoints_desc = "Dodaje dodatkowe punkty kontrolne (obecnie Chatka nad jeziorem i Piramida).",
        cat_pickup_name = "Dodaj dodatkowe życie za:",
        cat_pickup_desc = "Dodaje jedno dodatkowe życie po wystąpieniu określonych zdarzeń",
        heart_pickup_name = "Podniesienie serca w Świętej Górze",
        heart_pickup_desc = "Zebranie pełnego leczenia PŻ w Świętej Górze daje 1 dodatkowe życie",
        cat_gui_name = "Ustawienia interfejsu 'Życia'",
        cat_gui_desc = "Zmień domyślną pozycję licznika żyć lub całkowicie go wyłącz",
        enable_gui_name = "Włącz element interfejsu",
        enable_gui_desc = "Wyświetla licznik żyć na ekranie",
        gui_x_name = "Pozycja X",
        gui_x_desc = "Pozostaw puste dla wartości domyślnej",
        gui_y_name = "Pozycja Y",
        gui_y_desc = "Pozostaw puste dla wartości domyślnej",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "Rozpocznij nową grę z atutem {tinker}",
        enable_tinker_name = "Włącz atut w nowej grze",
        enable_tinker_desc = "Włącza atut {tinker} na początku nowej gry",
        remove_tinker_name = "Usuń atut z talii po przyznaniu",
        remove_tinker_desc = "Wyłącz, jeśli używasz narzędzi do podglądu atutów dla danego ziarna (seed)",
        cat_reset_name = "Resetuj punkt odrodzenia (tylko w grze)",
        cat_reset_desc = "Kliknij, aby zresetować punkt odrodzenia do wejścia do góry.",
        reset_btn_name = "Kliknij, aby zresetować",
        reset_btn_desc = "Kliknij, aby zresetować punkt odrodzenia do wejścia do góry.",
    },
    ["日本語"] = {
        spawn_reset = "リスポーン地点をリセットしました！",
        cat_lives_name = "残機",
        cat_lives_desc = "追加残機数を制限するか、無制限にします",
        unlimited_name = "残機無制限",
        unlimited_desc = "オフにすると、下のスライダーで設定した数の追加残機が与えられます",
        extra_lives_name = "追加残機",
        extra_lives_desc = "残機無制限がオフのときに与えられる追加残機の数",
        cat_options_name = "オプション",
        cat_options_desc = "死亡時のペナルティを軽減または強化する設定",
        full_hp_name = "復活時にHPを全回復",
        full_hp_desc = "新しい残機で開始する際にHPを全回復します（オフの場合はHP 100になります）",
        refresh_spells_name = "復活時に呪文をリフレッシュ",
        refresh_spells_desc = "新しい残機で開始する際に杖とインベントリ内の全呪文の使用回数を回復します",
        drop_gold_name = "死亡時にゴールドをドロップ",
        drop_gold_desc = "死亡時に所持ゴールドの一定割合をドロップします。",
        lose_max_hp_name = "死亡時に最大HPが減少",
        lose_max_hp_desc = "死亡時に最大HPが一定割合減少します（最大HPは最低10まで）。",
        checkpoints_name = "追加チェックポイント",
        checkpoints_desc = "追加のチェックポイントを有効にします（現在は湖の小屋とピラミッド）。",
        cat_pickup_name = "次の条件で残機を1つ追加：",
        cat_pickup_desc = "特定のイベント発生時に追加残機を1つ付与します",
        heart_pickup_name = "聖なる山のハート取得",
        heart_pickup_desc = "聖なる山でHP全回復を取ると残機が1つ増えます",
        cat_gui_name = "「残機」GUI設定",
        cat_gui_desc = "「残機」UI要素のデフォルト位置を変更するか、非表示にします",
        enable_gui_name = "GUI要素を有効化",
        enable_gui_desc = "画面に「残機」UI要素を表示します",
        gui_x_name = "X座標",
        gui_x_desc = "空欄でデフォルト値",
        gui_y_name = "Y座標",
        gui_y_desc = "空欄でデフォルト値",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "「{tinker}」特典を持った状態でニューゲームを開始します",
        enable_tinker_name = "ニューゲーム時に特典を有効化",
        enable_tinker_desc = "ニューゲーム開始時に「{tinker}」特典を付与します",
        remove_tinker_name = "付与時にデッキから特典を除外",
        remove_tinker_desc = "シード確認ツールで特典をプレビューする場合はオフにしてください",
        cat_reset_name = "リスポーン地点をリセット（ゲーム中のみ）",
        cat_reset_desc = "クリックするとリスポーン地点を山の入り口にリセットします。",
        reset_btn_name = "クリックしてリセット",
        reset_btn_desc = "クリックするとリスポーン地点を山の入り口にリセットします。",
    },
    ["한국어"] = {
        spawn_reset = "부활 지점이 초기화되었습니다!",
        cat_lives_name = "목숨",
        cat_lives_desc = "추가 목숨 수를 제한하거나 무제한으로 설정합니다",
        unlimited_name = "무제한 목숨",
        unlimited_desc = "끄면 아래 슬라이더에 설정된 수만큼 추가 목숨이 주어집니다",
        extra_lives_name = "추가 목숨",
        extra_lives_desc = "무제한이 아닐 때 주어지는 추가 목숨의 수",
        cat_options_name = "옵션",
        cat_options_desc = "사망 페널티를 완화하거나 강화하는 설정",
        full_hp_name = "새 목숨 시작 시 체력 전체 회복",
        full_hp_desc = "새 목숨을 시작할 때 모든 체력을 회복합니다 (끄면 체력 100으로 설정)",
        refresh_spells_name = "새 목숨 시작 시 주문 충전",
        refresh_spells_desc = "새 목숨을 시작할 때 완드와 인벤토리의 모든 주문 사용 횟수를 충전합니다",
        drop_gold_name = "사망 시 황금 떨어뜨리기",
        drop_gold_desc = "사망 시 보유 황금의 일정 비율을 떨어뜨립니다.",
        lose_max_hp_name = "사망 시 최대 체력 감소",
        lose_max_hp_desc = "사망 시 최대 체력이 일정 비율만큼 감소합니다 (최대 체력 최소 10까지).",
        checkpoints_name = "추가 체크포인트",
        checkpoints_desc = "추가 체크포인트를 활성화합니다 (현재 호수 오두막 및 피라미드).",
        cat_pickup_name = "다음 조건 시 추가 목숨 획득:",
        cat_pickup_desc = "특정 이벤트 발생 시 추가 목숨을 1개 얻습니다",
        heart_pickup_name = "신성한 산 하트 획득",
        heart_pickup_desc = "신성한 산에서 체력 전체 회복을 획득하면 목숨이 1개 추가됩니다",
        cat_gui_name = "'목숨' GUI 설정",
        cat_gui_desc = "'목숨' UI 요소의 기본 위치를 변경하거나 비활성화합니다",
        enable_gui_name = "GUI 요소 활성화",
        enable_gui_desc = "화면에 '목숨' UI 요소를 표시합니다",
        gui_x_name = "X 좌표",
        gui_x_desc = "비워두면 기본값 사용",
        gui_y_name = "Y 좌표",
        gui_y_desc = "비워두면 기본값 사용",
        cat_tinker_name = "{tinker}",
        cat_tinker_desc = "'{tinker}' 능력을 가지고 새 게임을 시작합니다",
        enable_tinker_name = "새 게임 시작 시 능력 활성화",
        enable_tinker_desc = "새 게임 시작 시 '{tinker}' 능력을 부여합니다",
        remove_tinker_name = "부여 시 덱에서 능력 제거",
        remove_tinker_desc = "시드 확인 도구로 능력을 미리 보려면 끄세요",
        cat_reset_name = "부활 지점 초기화 (게임 중에만 가능)",
        cat_reset_desc = "클릭하면 부활 지점을 산 입구로 초기화합니다.",
        reset_btn_name = "클릭하여 초기화",
        reset_btn_desc = "클릭하면 부활 지점을 산 입구로 초기화합니다.",
    },
}

-- Alias for vanilla Noita Polish $current_language key
translations["Polska"] = translations["Polski"]

-- Terms taken straight from the game's own localization, so they always match
-- the player's in-game language. Use {name} placeholders inside translations.
-- Fallback is used if the game string can't be resolved.
local GAME_TERMS = {
    tinker = {
        key = "$perk_edit_wands_everywhere",
        fallback = "Tinker with Wands Everywhere",
    },
}

local function game_term(name)
    local term = GAME_TERMS[name]
    if not term then return nil end
    local ok, text = pcall(GameTextGet, term.key)
    if ok and type(text) == "string" and text ~= "" and text:sub(1, 1) ~= "$" then
        return text
    end
    return term.fallback
end

local function expand_terms(str)
    -- Returning nil from the callback leaves unknown {placeholders} untouched
    return (str:gsub("{(%w+)}", game_term))
end

-- AI generated helper function to wrap long description text into multiple lines based on character width units
local function wrap_description(str, max_units)
    if not str or str:find("\n", 1, true) then
        return str
    end

    local lines = {}
    local line = ""
    local units = 0

    -- Iterate through UTF-8 characters (ASCII = 1 unit, CJK/multi-byte = 1.8 units)
    local i = 1
    local len = #str
    local tokens = {}
    local current_word = ""

    while i <= len do
        local byte = str:byte(i)
        local char_len = 1
        local is_cjk = false

        if byte >= 0xF0 then
            char_len = 4
            is_cjk = true
        elseif byte >= 0xE0 then
            char_len = 3
            is_cjk = true
        elseif byte >= 0xC2 then
            char_len = 2
        end

        local ch = str:sub(i, i + char_len - 1)
        if ch == " " then
            if current_word ~= "" then
                table.insert(tokens, { text = current_word, is_space = false, cjk = false })
                current_word = ""
            end
            table.insert(tokens, { text = " ", is_space = true, cjk = false })
        elseif is_cjk then
            if current_word ~= "" then
                table.insert(tokens, { text = current_word, is_space = false, cjk = false })
                current_word = ""
            end
            table.insert(tokens, { text = ch, is_space = false, cjk = true })
        else
            current_word = current_word .. ch
        end

        i = i + char_len
    end

    if current_word ~= "" then
        table.insert(tokens, { text = current_word, is_space = false, cjk = false })
    end

    for _, tok in ipairs(tokens) do
        local tok_units = tok.cjk and 1.8 or #tok.text
        if units + tok_units > max_units and line ~= "" then
            table.insert(lines, line)
            line = ""
            units = 0
            if tok.is_space then
                tok_units = 0
            end
        end
        if not (line == "" and tok.is_space) then
            line = line .. tok.text
            units = units + tok_units
        end
    end

    if line ~= "" then
        table.insert(lines, line)
    end

    return table.concat(lines, "\n")
end


local function T(key)
    local lang = GameTextGet("$current_language")
    local str
    if translations[lang] and translations[lang][key] then
        str = translations[lang][key]
    else
        str = translations["English"][key] or key
    end
    str = expand_terms(str)
    if key:sub(-5) == "_desc" then
        str = wrap_description(str, 68)
    end
    return str
end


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
    elseif setting.id == GUI_Y and (tonumber(new_value) or DefaultGuiY()) > height then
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
            local msg = T("spawn_reset")
            local text_width = GuiGetTextDimensions(gui, msg)
            -- Anchor the right edge of the text to x = 260
            local right_edge_x = 260
            GuiColorSetForNextWidget(gui, 0.0, 1.0, 0.0, 1.0)
            GuiText(gui, right_edge_x - text_width, -11, msg)
        else
            show_reset_respawn_message = false
            last_reset_frame = -1
        end
    end
end

local function build_mod_settings()
    return {
        {
            category_id = "lives_options",
            ui_name = T("cat_lives_name"),
            ui_description = T("cat_lives_desc"),
            settings = {          
                {
                    id = UNLIMITED_LIVES,
                    ui_name = T("unlimited_name"),
                    ui_description = T("unlimited_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                },
                {
                    id = DEFAULT_LIVES,
                    ui_name = T("extra_lives_name"),
                    ui_description = T("extra_lives_desc"),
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
            ui_name = T("cat_options_name"),
            ui_description = T("cat_options_desc"),
            settings = {      
                {
                    id = FULL_HEALTH_ON_NEW_LIFE,
                    ui_name = T("full_hp_name"),
                    ui_description = T("full_hp_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                },	
                {
                    id = REFRESH_SPELLS,
                    ui_name = T("refresh_spells_name"),
                    ui_description = T("refresh_spells_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                },
                {
                    id = DROP_GOLD,
                    ui_name = T("drop_gold_name"),
                    ui_description = T("drop_gold_desc"),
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
                    ui_name = T("lose_max_hp_name"),
                    ui_description = T("lose_max_hp_desc"),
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
                    ui_name = T("checkpoints_name"),
                    ui_description = T("checkpoints_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_NEW_GAME,
                },            
            },
        },
        {
            category_id = "extra_life_pickup",
            ui_name = T("cat_pickup_name"),
            ui_description = T("cat_pickup_desc"),
            settings = {      
                {
                    id = EXTRA_LIFE_ON_MOUNTAIN_HEART,
                    ui_name = T("heart_pickup_name"),
                    ui_description = T("heart_pickup_desc"),
                    value_default = false,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                },	
            },
        }, 
        {
            category_id = "gui_settings",
            ui_name = T("cat_gui_name"),
            ui_description = T("cat_gui_desc"),
            settings = { 
                {
                    id = ENABLE_GUI_ELEMENT,
                    ui_name = T("enable_gui_name"),
                    ui_description = T("enable_gui_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                },                     
                {
                    id = GUI_X, 
                    ui_name = T("gui_x_name"), 
                    ui_description = T("gui_x_desc"),
                    value_default = "",
                    allowed_characters = "0123456789",
                    text_max_length = 4,
                    scope = MOD_SETTING_SCOPE_RUNTIME, 
                    change_fn = GuiPositionChangeCallback,
                },
                {   
                    id = GUI_Y, 
                    ui_name = T("gui_y_name"),
                    ui_description = T("gui_y_desc"),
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
            ui_name = T("cat_tinker_name"),
            ui_description = T("cat_tinker_desc"),
            settings = { 
                {
                    id = ENABLE_TINKER,
                    ui_name = T("enable_tinker_name"),
                    ui_description = T("enable_tinker_desc"),
                    value_default = false,
                    scope = MOD_SETTING_SCOPE_NEW_GAME,
                },                     
                {
                    id = REMOVE_TINKER_PERK_FROM_DECK,
                    ui_name = T("remove_tinker_name"),
                    ui_description = T("remove_tinker_desc"),
                    value_default = true,
                    scope = MOD_SETTING_SCOPE_NEW_GAME,
                },
            },
        },   
        {
            category_id = "reset_spawn_point",
            ui_name = T("cat_reset_name"),
            ui_description = T("cat_reset_desc"),
            settings = {      
                {
                    id = RESET_SPAWN_POINT,
                    ui_name = T("reset_btn_name"),
                    ui_description = T("reset_btn_desc"),
                    value_default = false,
                    scope = MOD_SETTING_SCOPE_RUNTIME,
                    change_fn = ResetSpawnPointChangeCallback, -- Handles the click & logic
                    ui_fn = SetRespawnResetGUINotification,   -- Handles drawing the side text
                },	
            },
        },   
    }
end

local function refresh_translations_if_needed()
    local current_lang = GameTextGet("$current_language")
    if current_lang ~= last_language then
        last_language = current_lang
        mod_settings = build_mod_settings()
    end
end

mod_settings = build_mod_settings()
last_language = GameTextGet("$current_language")

function ModSettingsUpdate( init_scope )
    refresh_translations_if_needed()
    local old_version = mod_settings_get_version( mod_id )

    if old_version <= 1 then
        local old_limit_extra_lives = ModSettingGet("limit_extra_lives") or false

        ModSettingSet(UNLIMITED_LIVES, not old_limit_extra_lives)
        ModSettingSetNextValue(UNLIMITED_LIVES, not old_limit_extra_lives, false)
        old_version = 2       
    end

    mod_settings_update( mod_id, mod_settings, init_scope )
end

function ModSettingsGuiCount()
    return mod_settings_gui_count( mod_id, mod_settings )
end

function ModSettingsGui( gui, in_main_menu )
    refresh_translations_if_needed()
    mod_settings_gui( mod_id, mod_settings, gui, in_main_menu )
end

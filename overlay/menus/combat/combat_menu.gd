class_name CombatMenu
extends Overlay

### This exists mostly to create a relay point for everything in this overlay
## most functionality in the combat ui lies in other scripts
## However, things like health and resources display are handled here (at least for now)

@onready var unit_selection : CombatUnitSelection = $PlayerBar/HBoxContainer/DESpace/UnitSelection
@onready var tooltip : CombatTooltipBox = $MarginContainer/PlayerCommand/Tooltip
@onready var player_reserves_display: Label = $PlayerResources/Reserves
@onready var player_health_display: Label = $PlayerResources/Health
@onready var card_manager: CombatActionCardManager = $PlayerBar/HBoxContainer/CardManager
@onready var dice_manager: CombatDiceManager = $DiceRiver/DiceManager

@onready var enemy_reserves_display: Label = $EnemyResources/Reserves
@onready var enemy_health_display: Label = $EnemyResources/Health
@onready var youwin : Label = $youwin
@onready var youlose : Label = $youlose

# player health and resources
func _ready():
	CombatManager.player_health_changed.connect(update_player_health)
	CombatManager.player_reserves_changed.connect(update_player_reserves)
	CombatManager.enemy_health_changed.connect(update_enemy_health)
	CombatManager.enemy_reserves_changed.connect(update_enemy_reserves)

# these functions are currently barebones;
# going to expand them when player resources are more fleshed out
func update_player_health(value : int):
	player_health_display.text = "H: %s" % value

func update_player_reserves(value : int):
	player_reserves_display.text = "R: %s" % value
	unit_selection.check_affordable()

func update_enemy_health(value: int):
	enemy_health_display.text = "H: %s" % value

func update_enemy_reserves(value: int):
	enemy_reserves_display.text = "R: %s" % value
	
func _on_button_pressed():
	CombatManager.progress_phase()

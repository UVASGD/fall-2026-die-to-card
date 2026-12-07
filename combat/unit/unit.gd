class_name Unit
extends Node2D

### Manages unit functions for combat encounters
## NOTICE: actual movement on the grid is handled by the CombatGrid

#WARNING: when instancing a unit scene, please remember to replace the unit data
#         of the instance, the unit data here is generic (default)

@export var sprite_sheet: Texture2D
@onready var sprite2d: Sprite2D = $Sprite2D



enum INTENT_TYPE {
	NULL, #this is just default or no type, I couldn't come up with a better name
	ATTACK,
	DEFEND,
	HEAL,
	MOVE
}
#animation stuff
@onready var AniTree : AnimationTree = $AnimationTree 


enum UNIT_CLASS {
	NULL, #lack of class (THIS IS IMPORTANT! DON'T DELETE THIS!)
	NONE, #default class
	WARRIOR,
	TANK,
	HEALER,
	SCOUT
}

@export var unit_data : UnitData
#this is the display for the unit in the unit selection gui
@export var select_icon : Texture2D = null #NOTE: we could also make this animation later...
@export var intent_display : UnitIntentsDisplay = null
@export var health_display : Label = null

#combat stuff
var health : int
var defense : int = 0
var location : Vector2i
var statuses : Array[String] #TODO: make this work when I setup buffs/debuffs
var enemy : bool
var intent_actions : Array[CardAction] = []

func _ready() -> void:
	health = unit_data.max_health
	enemy = unit_data.is_enemy
	if health_display != null:
		health_display.text = str(health)


func take_damage(damage : int):
	damage -= unit_data.defense
	defense -= damage
	if defense < 0:
		damage = -defense
		defense = 0
	else:
		return
	var new_health = max(0,health - damage)
	if new_health == 0:
		die()
	else:
		AniTree.play_animation("hurt")
		health = new_health
	if health_display != null:
		health_display.text = str(health)

func do():
	AniTree.play_animation("do")

func die(): #TODO: fill in death animation trigger
	AniTree.play_animation("death")
	CombatManager.combat_grid.unit_grid.erase(location)
	await AniTree.animation_finished
	queue_free()

func heal(healing: int):
	health = min(unit_data.max_health,health + healing)
	if health_display != null:
		health_display.text = str(health)

func deploy(coords : Vector2i):
	CombatManager.combat_grid.add_child(self)
	CombatManager.combat_grid.move_unit(self,coords,true)

##displays the intents you desire
func set_intents(actions : Array[CardAction]) -> bool:
	if unit_data.intent_slots <= intent_actions.size() or intent_actions.size() + actions.size() > unit_data.intent_slots:
		return false
	for i in actions:
		intent_display.display_intent(i.intent_type,i.value)
		intent_actions.append(i)
	intent_display.display_intent(unit_data.auto_action.intent_type,unit_data.auto_action.value)
	return true

##remove a specific intents
func remove_intents(actions : Array[CardAction]):
	for i in actions:
		intent_display.clear_intent(i.intent_type,i.value)
		intent_actions.erase(i)

##wipes the intent display clean
func clear_intents():
	intent_display.clear_intents()
	intent_actions.clear()

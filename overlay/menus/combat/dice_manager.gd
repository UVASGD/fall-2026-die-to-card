class_name CombatDiceManager
extends Node

const DICE = preload("uid://bxwmuxd4haroi")

@onready var dice_container: HBoxContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer/HBoxContainer"
@onready var scroll_container: ScrollContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer"
@onready var subcontener: HBoxContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer/HBoxContainer"

@export var dice_drag_layer: Control
@export var destinations: Array[Control]
@export var disabled: bool = false

var used_dice: Array[Dice] = []

func stash_card_dice(card: ActionCardDisplay) -> void:
	for child in card.action_box.get_children():
		if child is ActionCardDisplayAction:
			for slot_child in child.dice_slot.get_children():
				if slot_child is Dice:
					var die: Dice = slot_child
					die.reparent(dice_container, false)
					die.visible = false
					die.draggable_element.disabled = true
					die.draggable_element.clear_dests()
					used_dice.append(die)

func return_used_dice() -> void:
	for die in used_dice:
		die.used = false
		die.visible = true
		die.draggable_element.disabled = false
	clear_destinations()
	used_dice.clear()

func set_destinations(new_destinations: Array[Control]) -> void:
	destinations = new_destinations
	for child in dice_container.get_children():
		if child is Dice:
			child.draggable_element.destinations = destinations

func clear_destinations():
	for die in dice_container.get_children():
		die.draggable_element.clear_dests()

func append_dest(dest: Control) -> void:
	if not destinations.has(dest):
		destinations.append(dest)
	for child in dice_container.get_children():
		if child is Dice:
			child.draggable_element.destinations = destinations

func add_die(die_data: DiceData) -> Dice:
	if die_data == null:
		push_error("Cannot add a die without DiceData.")
		return null
	var dice: Dice = DICE.instantiate() as Dice
	dice.die_data = die_data
	dice_container.add_child(dice)
	
	if not disabled:
		dice.draggable_element.destinations = destinations
		dice.draggable_element.drag_layer = dice_drag_layer

	return dice

func return_dice_from_card(card: ActionCardDisplay) -> void:
	for action in card.action_box.get_children():
		if action is ActionCardDisplayAction:
			var die : Dice = action.get_slotted_die()
			if die != null:
				die.reparent(dice_container, false)
				die.position = Vector2.ZERO
				die.draggable_element.dragging = false
				die.draggable_element.destinations = destinations
				die.draggable_element.disabled = die.used

func release_die(die: Dice) -> void:
	if not is_instance_valid(die):
		return
	die.used = false
	die.draggable_element.disabled = false
	die.draggable_element.destinations = destinations

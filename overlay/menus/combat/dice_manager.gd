class_name CombatDiceManager
extends Node

const DICE = preload("uid://bxwmuxd4haroi")

@onready var dice_container: HBoxContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer/HBoxContainer"
@onready var scroll_container: ScrollContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer"
@onready var subcontener: HBoxContainer = $"../HBoxContainer/PlayerMarginContainer/PlayerPool/ScrollContainer/HBoxContainer"

@export var dice_drag_layer: Control
@export var destinations: Array[Control]
@export var disabled: bool = false

func add_die(die_data):
	var dice = DICE.instantiate()
	dice.die_data = die_data
	dice_container.add_child(dice)
	
	if not disabled:
		dice.draggable_element.destinations = destinations
		dice.draggable_element.drag_layer = dice_drag_layer
	
	print("Printing Children! From dice manager.")
	print(dice_container.get_children())
	print("Done printing children.")
	

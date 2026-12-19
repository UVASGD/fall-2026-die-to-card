class_name DraggableElement
extends Control

@export var drag_layer: Control
@export var destinations: Array[Control] = [] ### change to make dependent on parent destinations


var disabled = false;
var dragging := false
var drag_offset := Vector2.ZERO
var original_position := Vector2.ZERO
var original_z_index: int

var original_parent: Node
var original_index: int


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	original_index = get_index()
	original_parent = get_parent().get_parent()

func reparent_parent(dest,keep_global_transform):
	get_parent().reparent(dest,keep_global_transform)

func clear_dests():
	destinations = []

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			start_drag()
			accept_event()
			print("draggable has been clicked!")


func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			finish_drag()
			print("the draggable was dropped")
			print(get_parent().get_parent())
			print(get_parent().get_parent().get_children())


func _process(_delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position() - drag_offset


func start_drag() -> bool:
	if disabled: 
		print("no touchy... [draggable_element.gd: 40]")
		return false
	if drag_layer == null:
		push_error("Assign DragLayer.")
		return false
	if destinations.is_empty():
		push_error("Assign at least one Destination.")
		return false

	original_parent = get_parent().get_parent()
	original_position = get_parent().position
	original_index = get_parent().get_index()
	var current_slot := original_parent as Control
	if current_slot != null and current_slot.get_parent().has_method("_on_dice_button_toggled"):
		current_slot.get_parent()._on_dice_button_toggled(false)

	print("after. now dragging = true")
	dragging = true

	drag_offset = get_global_mouse_position() - global_position
	original_z_index = z_index
	
	reparent_parent(drag_layer, true)
	z_index = 100
	return true

func get_dice_children(el: Control):
	var dice_children = 0
	for kid in el.get_children():	
		if kid is Dice:
			print('oooo')
			dice_children += 1
	return dice_children
func finish_drag() -> void:
	dragging = false

	var target_slot: Control = null
	
	for dest in destinations:
		if is_instance_valid(dest):
			if dest.get_global_rect().has_point(get_global_mouse_position()):
				print("Overlapped destination: ", dest.name)
				print("Your Dice: ", get_parent().color, "Their Slot: ", dest.color)
				if get_dice_children(dest) > 0:
					print("Destination ", dest.name, " contains ", get_dice_children(dest), " dice at the destination. 
					Skipping destination and searching for other destination at mouse position.")
				elif not get_parent().canGoInSlot(dest):
					print("Destination ", dest.name, " has a color that does not accept
					dice of your color. It only likes ", dest.color, " dice, whereas your dice is ", 
					get_parent().color, ". A colorist little slot.")
				else:
					target_slot = dest
					print("Element added as child to destination ", dest.name)
					break

	if target_slot:
		reparent_parent(target_slot, false)
		#position = Vector2.ZERO
		# dumb stupid overide
		global_position = Vector2(275,170)
		z_index = 0
		target_slot.get_parent()._on_dice_button_toggled(true)
	else:
		reparent_parent(original_parent, false)
		print("Could not finding specific slot matched")
		get_parent().position = original_position
		position = Vector2.ZERO
		z_index = original_z_index
		var original_slot := original_parent as Control
		if original_slot != null and original_slot.get_parent().has_method("_on_dice_button_toggled"):
			original_slot.get_parent()._on_dice_button_toggled(true)
		
		original_parent.move_child(
			get_parent(),
			mini(original_index, original_parent.get_child_count() - 1)
		)

		print("Element returned to its original position.")

@tool #tool so it works in card creator
class_name ActionCardDisplayAction
extends HBoxContainer

### Base scene for an action line on an ActionCardDisplay
## This just makes it easier to "build" the card on the fly
# Yes I know the names are getting a little long...

var card_action : CardAction = null
var action_name : String = ""
@onready var dice_slot: TextureButton = $DiceButton
@onready var action_text_label: Label = $ActionText

func load_for_editor():
	if Engine.is_editor_hint():
		action_text_label = $ActionText
		dice_slot = $DiceButton

##call this when loading this scene into a display
func load_action(new_action_name : String, new_card_action : CardAction):
	card_action = new_card_action
	action_name = new_action_name
	action_text_label.text = card_action.text
	_load_dice_button()

## Configure this action's optional die requirement.
func _load_dice_button():
	dice_slot.visible = true
	if card_action.diceslot.is_empty():
		dice_slot.color = Dice.COLOR.NONE
		return

	var slot_color: Variant = card_action.diceslot.get("color", dice_slot.color)
	if typeof(slot_color) != TYPE_INT or slot_color < Dice.COLOR.RED or slot_color > Dice.COLOR.NONE:
		push_error("Dice slot color must be a valid Dice.COLOR value.")
		dice_slot.visible = false
		return
	match slot_color:
		Dice.COLOR.RED:
			dice_slot.color = Dice.COLOR.RED
		Dice.COLOR.YELLOW:
			dice_slot.color = Dice.COLOR.YELLOW
		Dice.COLOR.BLUE:
			dice_slot.color = Dice.COLOR.BLUE
		Dice.COLOR.NONE:
			dice_slot.color = Dice.COLOR.NONE

func requires_die() -> bool:
	return card_action != null and not card_action.diceslot.is_empty()

func get_slotted_die() -> Dice:
	for child in dice_slot.get_children():
		if child is Dice:
			return child
	return null

func _on_dice_button_toggled(toggled_on: bool) -> void:
	if toggled_on and requires_die() and get_slotted_die() == null:
		dice_slot.set_pressed_no_signal(false)
		card_action.focus = false
		return
	card_action.focus = toggled_on

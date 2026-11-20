extends Overlay


func setCharInfo(charText, uid):
	$Label.text = charText
	var charSet : Playset = load(uid)
	PlayerData.load_playset(charSet)

func _on_texture_button_2_mouse_entered() -> void:
	setCharInfo('joe2', 'uid://f6j5reg8o7pe')

func _on_texture_button_3_mouse_entered() -> void:
	setCharInfo('joe3', 'uid://dhusm12f0tiyf')

func _on_texture_button_mouse_entered() -> void:
	setCharInfo('joe1', 'uid://w0jt5mmwa43t')

func _on_select_pressed() -> void:
	OverlayManager.run_transition(&"combat_arena",&"combat_test",&"blank_transition",[&"combat_menu"])

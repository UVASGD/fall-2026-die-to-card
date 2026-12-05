extends Overlay

## titlescreen functionality goes here


func _on_game_button_pressed() -> void:
	OverlayManager.run_transition(&"char_select",&"test_menu",&"blank_transition",[&"char_menu"])
	

extends Overlay

var char1 = ['chillguy', 'just a chill guy with nothing to lose', 1, 25, 'uid://c1w8l4avfuemi'] 
var char2 = ['pip Withc', 'she\'s  user of the pips: Cards 13-24', 15, 4, 'uid://cpre5y56atx8c']
var char3 = ['Bomb Guy', 'guy with a hot head and mayby deadly', 10, 5, 'uid://bm8fjd6gm3yce']
var selectChar = char1

func enter():
	setCharInfo(char1)

func setCharInfo(setChar):
	selectChar = setChar
	$Info/VBoxContainer/Name.text = selectChar[0]
	$Info/VBoxContainer/HBoxContainer/HealthM.text = 'Health: ' + str(selectChar[2])
	$Info/VBoxContainer/HBoxContainer/ReservesM.text = 'Reserves: ' + str(selectChar[3])
	$Info/VBoxContainer/Desc.text = selectChar[1]
	
func _on_texture_button_mouse_entered() -> void:
	setCharInfo(char1)

func _on_texture_button_2_mouse_entered() -> void:
	setCharInfo(char2)
	
func _on_texture_button_3_mouse_entered() -> void:
	setCharInfo(char3)
	
func _on_select_pressed() -> void:
	var charSet : Playset = load(selectChar[4])
	PlayerData.load_playset(charSet)
	PlayerData.health_max = selectChar[2]
	PlayerData.health = PlayerData.health_max
	PlayerData.reserves_max = selectChar[3]
	OverlayManager.run_transition(&"combat_arena",&"combat_test",&"blank_transition",[&"combat_menu"])

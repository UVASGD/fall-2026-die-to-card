extends Overlay

var char1 = ['joe', 'he\'s the goat: Cards 1-12', 20, 3, 'res://data/playsets/char1set.tres'] 
var char2 = ['joe2', 'she\'s the beast: Cards 13-24', 15, 4, 'res://data/playsets/char2set.tres']
var char3 = ['joe3', 'they\'s the bone: Cards 25-36 aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa', 10, 5, 'res://data/playsets/char3set.tres']
var selectChar = char1
@onready var player = $player_data

func enter():
	setCharInfo(char1)

func setCharInfo(setChar):
	selectChar = setChar
	$Info/Name.text = selectChar[0]
	$Info/Name/HBoxContainer/HealthM.text = 'Health: ' + str(selectChar[2])
	$Info/Name/HBoxContainer/ReservesM.text = 'Reserves: ' + str(selectChar[3])
	$Desc.text = selectChar[1]
	
func _on_texture_button_mouse_entered() -> void:
	setCharInfo(char1)

func _on_texture_button_2_mouse_entered() -> void:
	setCharInfo(char2)
	
func _on_texture_button_3_mouse_entered() -> void:
	setCharInfo(char3)
	
func _on_select_pressed() -> void:
	DirAccess.copy_absolute(selectChar[4], 'res://data/playsets/playerset.tres')
	var charSet : Playset = load('res://data/playsets/playerset.tres')
	PlayerData.load_playset(charSet)
	PlayerData.health_max = selectChar[2]
	PlayerData.health = PlayerData.health_max
	PlayerData.reserves_max = selectChar[3]
	OverlayManager.run_transition(&"combat_arena",&"combat_test",&"blank_transition",[&"combat_menu"])

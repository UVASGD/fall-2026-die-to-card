extends AnimationTree

const animation_nodes_names : Array[String] = ["idle","move","hurt","do","death"]

@export var animation_library : AnimationLibrary
@export var sprite2d : Sprite2D
@export var unit : Unit
@onready var animation_player : AnimationPlayer = $AnimationPlayer


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	active = false

	await get_tree().process_frame

	# Set animation roots to BaseUnit
	root_node = NodePath("..")
	animation_player.root_node = NodePath("../..")

	animation_player.add_animation_library("new", animation_library)

	var state_machine = tree_root as AnimationNodeStateMachine

	if not state_machine:
		return

	for i in animation_nodes_names:
		if state_machine.has_node(i):
			var node = state_machine.get_node(i)

			if node is AnimationNodeAnimation:
				change_animation_node(node, i)

	fix_animation_paths()
	
	debug_animation()
	
	print("Unit position: ", get_parent().global_position)
	print("Sprite position: ", sprite2d.global_position)
	print("Sprite local position: ", sprite2d.position)
	print("Modulate: ", sprite2d.modulate)
	print("Self modulate: ", sprite2d.self_modulate)
	print("Region enabled: ", sprite2d.region_enabled)
	print("Z index: ", sprite2d.z_index)
	
	animation_player.clear_caches()
	clear_caches()

	active = true

	var playback = get("parameters/playback")
	playback.start("idle")
	if unit.unit_data.is_enemy:
		unit.sprite2d.flip_h = !unit.sprite2d.flip_h
			


func play_animation(anim_name: String) -> void:
	var playback: AnimationNodeStateMachinePlayback = get("parameters/playback")
	playback.travel(anim_name)

func change_animation_node(node : AnimationNode, anim_name : String) -> void:
	node.animation = "new/" + anim_name
	
func fix_animation_paths() -> void:
	for anim_name in animation_library.get_animation_list():
		var anim = animation_library.get_animation(anim_name)
		for i in range(anim.get_track_count()):
				if anim.track_get_path(i) == NodePath("AnimationTree/AnimationPlayer2/Sprite2D:frame"):anim.track_set_path(i, NodePath("Sprite2D:frame"))


func debug_animation() -> void:
	var anim = animation_player.get_animation("new/idle")

	for i in range(anim.get_track_count()):
		print("Track path: ", anim.track_get_path(i))
		print("Track enabled: ", anim.track_is_enabled(i))

		for j in range(anim.track_get_key_count(i)):
			print(
				"Time: ", anim.track_get_key_time(i, j),
				" | Value: ", anim.track_get_key_value(i, j)
			)

extends Node3D
class_name DoorTransitionAnimation

signal transport_player(other_area: TransitionArea3D)

@onready var camera_3d: Camera3D = $Camera3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	
	var doors : Array[Node] = \
	 get_tree().get_nodes_in_group(Door.GROUP_NAME)

	for door in doors:
		door = door as Door
		door.make_transition.connect(make_transition)

func make_transition(new_camera: Camera3D, _previous_area: TransitionArea3D, area_to_teleport : TransitionArea3D) -> void:
	
	get_tree().paused = true
	
	animation_player.play("RESET")
	camera_3d.current = true
	animation_player.play("door_open")
	
	await animation_player.animation_finished
	
	get_tree().paused = false
	
	transport_player.emit(area_to_teleport)

	if new_camera:
		new_camera.current = true
	

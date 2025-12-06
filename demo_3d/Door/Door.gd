extends StaticBody3D
class_name Door

const GROUP_NAME : String = "Doors"

signal make_transition(camera: Camera3D, selected_area : TransitionArea3D, other_area: TransitionArea3D)

@export_group("Locked")
@export var item_required: Item = null
@onready var area_3d: TransitionArea3D = $Area3D
@onready var area_3d_2: TransitionArea3D = $Area3D2

var selected_area : Area3D
var other_area : Area3D
var camera_to_transition : Camera3D

func _ready() -> void:
	
	area_3d.body_entered.connect(_on_area_3d_body_entered.bind(area_3d, area_3d.camera_to_transition_to))
	area_3d_2.body_entered.connect(_on_area_3d_body_entered.bind(area_3d_2, area_3d_2.camera_to_transition_to))

	area_3d.body_exited.connect(_on_area_3d_body_exited)
	area_3d_2.body_exited.connect(_on_area_3d_body_exited)
	
	set_process_input(false)

func use_item(item: Item) -> bool:
	
	if not Inventory.is_same_item(item, item_required):
		return false
		
	item_required = null
	
	return true

func _on_area_3d_body_entered(_body: Node3D, source: Area3D, camera : Camera3D) -> void:
	selected_area = source
	camera_to_transition = camera
	set_process_input(true)
	if selected_area == area_3d:
		other_area = area_3d_2
	else:
		other_area = area_3d

func _on_area_3d_body_exited(_body: Node3D) -> void:
	selected_area = null
	other_area = null

func get_transition_areas() -> Array[String]:
	var array : Array[String] = []
	
	array.append(area_3d.area_to_transition_to)
	array.append(area_3d_2.area_to_transition_to)
	
	return array

func interact() -> void:
	
	if item_required:
		return
	
	make_transition.emit(camera_to_transition, selected_area, other_area)

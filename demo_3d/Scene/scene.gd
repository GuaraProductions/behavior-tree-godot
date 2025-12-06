extends Node3D

@export var first_area : String = ""
@export var player : Player
@export var door_transition : DoorTransitionAnimation

var active_entities : Array[Node] = []
var areas : Array[String] = []

func _ready() -> void:
	door_transition.transport_player.connect(_transport_player_to_new_location)

	var allies : Array = get_tree().get_nodes_in_group(Ally.GROUP_NAME)
	
	for ally in allies:
		ally.asked_to_follow.connect(_player_asked_ally_to_follow.bind(ally))
	
	var doors : Array = get_tree().get_nodes_in_group(Door.GROUP_NAME)
		
	for door : Door in doors:
		door.make_transition.connect(_handle_transition.bind(door))
		
		var door_areas := door.get_transition_areas()
		for door_area in door_areas:
			if not areas.has(door_area):
				#print("door_area atual: ", door_area)
				#print("group_name: ", AreaIdentifier.create_group_name(door_area))
				#print("get_node_count_in_group: ", get_tree().get_node_count_in_group(AreaIdentifier.create_group_name(door_area)))
				if door_area == first_area:
					get_tree().call_group(AreaIdentifier.create_group_name(door_area), AreaIdentifier.ACTIVATE_METHOD)
					#print("ativar")
				else:
					get_tree().call_group(AreaIdentifier.create_group_name(door_area), AreaIdentifier.DEACTIVATE_METHOD)
					#print("desativar")
				areas.append(door_area)
	
func _handle_transition(_camera: Camera3D, 
						new_area: TransitionArea3D,
						previous_area: TransitionArea3D,
						door: Door) -> void:
	
	var previous_area_entities = \
	 get_tree().get_nodes_in_group(AreaIdentifier.create_group_name(previous_area.area_to_transition_to))
	
	var new_area_entities = \
	 get_tree().get_nodes_in_group(AreaIdentifier.create_group_name(new_area.area_to_transition_to))
	
	for entity in previous_area_entities:
		print("deactivate entitiy")
		entity.deactivate()
		
	for entity in new_area_entities:
		print("activate entity")
		entity.activate()
	
func _player_asked_ally_to_follow(ally: Ally) -> void:
	player.ally_following = ally.get_path()

func _transport_player_to_new_location(area: Area3D) -> void:

	var new_position : Vector3 = area.global_position

	var direction : Vector3 = (new_position - player.global_position).normalized()
	player.global_position = new_position + direction * 2
	if not player.ally_following.is_empty():
		get_node(player.ally_following).global_position = new_position

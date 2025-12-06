extends Node
class_name AreaIdentifier

const GROUP_PREFIX := "EntityIn"
const DEACTIVATE_METHOD := "deactivate"
const ACTIVATE_METHOD := "activate"

@export var area_name : String

func _ready() -> void:
	var group_name := get_group_name()
	add_to_group(group_name)

func get_group_name() -> String:
	return create_group_name(area_name)

static func create_group_name(p_area_name: String) -> String:
	return GROUP_PREFIX + p_area_name

func deactivate() -> void:
	var parent = get_parent()
	
	if not parent.has_method(DEACTIVATE_METHOD):
		printerr("Não tem funcao de deactivate")
		return
		
	parent.deactivate()
	
func activate() -> void:
	var parent = get_parent()
	
	if not parent.has_method(DEACTIVATE_METHOD):
		printerr("Não tem funcao de deactivate")
		return

	parent.activate()

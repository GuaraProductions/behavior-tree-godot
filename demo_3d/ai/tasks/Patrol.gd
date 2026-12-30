@tool
extends BTAction
## Patrol

var current_path_index : int = 0
var step : int = 1
var path_to_follow : Path3D

func _setup() -> void:
	path_to_follow = agent.path_to_follow

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "Patrol"

# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	
	if agent.navigation_ended():
		update_path_target()
		
		var local_point : Vector3 = path_to_follow.curve.get_point_position(current_path_index)
		var new_target : Vector3 = path_to_follow.to_global(local_point)
		
		agent.update_navigation_target(new_target)
	
	#print("%s following path3d" % agent.name)
	agent.follow_target(delta)
	
	return SUCCESS

func update_path_target() -> void:
	
	current_path_index += step
	
	if current_path_index >= path_to_follow.curve.point_count:
		step = -1
		current_path_index = path_to_follow.curve.point_count - 1
		blackboard.set_var("finished_path", true)
	elif current_path_index < 0:
		step = 1
		current_path_index = 0
		blackboard.set_var("finished_path", true)
	

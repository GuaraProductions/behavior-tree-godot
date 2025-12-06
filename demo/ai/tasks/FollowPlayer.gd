@tool
extends BTAction

var tolerance := 2.0

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "Follow Player"

func _enter() -> void:
	tolerance = blackboard.get_var("target_tolerance", 2.0)

# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	
	var target = agent.target
	
	if target == null:
		return FAILURE
		
	var target_position = target.global_position
	var agent_position = agent.global_position

	var distance_to_target = agent_position.distance_to(target_position)
	var direction_to_target = agent_position.direction_to(target_position)
	
	agent.face_dir(direction_to_target, delta)
	
	blackboard.set_var("distance_to_target", distance_to_target)

	if distance_to_target <= tolerance:
		agent.move(Vector3.ZERO, delta) 
	else:
		
		var direction = agent_position.direction_to(target_position).normalized()
		agent.move(direction, delta)

	return SUCCESS

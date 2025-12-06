@tool
extends BTCondition


# Called to generate a display name for the task.
func _generate_name() -> String:
	return "ZombieInRange"

# Called when the task is executed.
func _tick(delta: float) -> Status:
	
	if agent.has_zombie_in_range():
		blackboard.set_var("target", agent.zombie_in_range)
		return SUCCESS
	
	return FAILURE

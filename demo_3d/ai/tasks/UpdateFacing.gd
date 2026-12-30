@tool
extends BTAction
## UpdateFacing


# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "UpdateFacing"

# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	agent.update_facing_to_target(delta)
	return SUCCESS

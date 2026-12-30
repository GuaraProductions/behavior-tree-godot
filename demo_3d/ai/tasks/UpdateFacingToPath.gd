@tool
extends BTAction
## UpdateFacingToPath


# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "UpdateFacingToPath"


# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	agent.update_facing_to_navigation(delta)
	return SUCCESS

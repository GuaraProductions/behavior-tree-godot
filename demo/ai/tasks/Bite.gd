@tool
extends BTAction

# Called when the task is executed.
func _tick(delta: float) -> Status:
	agent.bite()

	return SUCCESS

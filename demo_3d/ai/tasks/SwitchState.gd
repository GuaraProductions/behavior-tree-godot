@tool
extends BTAction

## How long to perform this task (in seconds).
@export var duration: float = 0.5

const STATE_VARIABLE_NAME : String = "current_state"

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "Switch Current State"

# Called each time this task is ticked (aka executed).
func _tick(_delta: float) -> Status:
	agent.received_interaction = false
	var current_state: String = blackboard.get_var(STATE_VARIABLE_NAME, "IDLE")
	
	match current_state:
		"IDLE":
			blackboard.set_var(STATE_VARIABLE_NAME, blackboard.get_var("FOLLOW_STATE"))
		"FOLLOW":
			blackboard.set_var(STATE_VARIABLE_NAME, blackboard.get_var("IDLE_STATE"))
		
	return SUCCESS

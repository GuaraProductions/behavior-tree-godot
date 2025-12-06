@tool
extends BTAction
## PursuePathfinding

var accumulator : float = 0.0
## Blackboard variable that stores desired speed.
@export var speed_var: StringName = &"CURRENT_SPEED"

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "PursuePathfinding"

# Called each time this task is entered.
func _enter() -> void:
	
	var target = null
	target = blackboard.get_var("target", null, false)
	
	if target == null and "target" in agent:
		target = agent.target
	
	if not target:
		return
	
	agent.navigation_agent_3d.target_position = target.global_position

# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	var speed: float = blackboard.get_var(speed_var, 100.0)
	agent.follow_target(delta, speed)
	
	return SUCCESS

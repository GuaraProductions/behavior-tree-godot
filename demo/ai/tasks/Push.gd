extends BTAction
## Push
	
## Blackboard variable that holds the target (expecting Node2D).
@export var target_var: StringName = &"target"

var target : Node = null

# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	
	if blackboard.has_var("target"):
		target = blackboard.get_var(target_var, null)
	elif "target" in agent:
		target = agent.target
		
	target.kick()
	var agent_direction = agent.get_raycast_direction()
	agent.move(-agent_direction * 100, delta)

	target.is_being_bitten = false

	return SUCCESS

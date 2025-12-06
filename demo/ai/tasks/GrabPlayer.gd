@tool
extends BTAction
## GrabPlayer

## Blackboard variable that holds the target (expecting Node2D).
@export var target_var: StringName = &"target"
@export var tolerance : float = 0.5
var velocidade_rotacao : float = 10

var target : Node = null

# Called to generate a display name for the task.
func _generate_name() -> String:
	return "GrabPlayer %s" % [LimboUtility.decorate_var(target_var)]

func _enter() -> void:
	var target
	
	if blackboard.has_var("target"):
		target = blackboard.get_var(target_var, null)
	elif "target" in agent:
		target = agent.target
	
	if "is_being_bitten" in target:
		target.is_being_bitten = true

# Called when the task is executed.
func _tick(delta: float) -> Status:
	var target
	
	if blackboard.has_var("target"):
		target = blackboard.get_var(target_var, null)
	elif "target" in agent:
		target = agent.target
		
	if not is_instance_valid(target):
		return FAILURE
		
	var direcao_que_queremos = (agent.global_position - target.global_position).normalized()
	var angulo = atan2(direcao_que_queremos.x, direcao_que_queremos.z)
	var nova_rotacao = lerp_angle(target.rotation.y, angulo, velocidade_rotacao * delta)
	
	target.rotation.y = nova_rotacao
	
	if elapsed_time > tolerance:
		return SUCCESS
	
	return RUNNING

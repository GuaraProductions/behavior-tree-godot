#*
#* move_forward3D.gd
#* =============================================================================
#* Copyright (c) 2023-present Serhii Snitsaruk and the LimboAI contributors.
#*
#* Use of this source code is governed by an MIT-style
#* license that can be found in the LICENSE file or at
#* https://opensource.org/licenses/MIT.
#* =============================================================================
#*
@tool
extends BTAction
## Applies velocity in the direction the agent is facing on each tick
## until the [member duration] is exceeded. [br]
## Returns [code]SUCCESS[/code] if the elapsed time exceeds [member duration]. [br]
## Returns [code]RUNNING[/code] if the elapsed time does not exceed [member duration]. [br]

## Blackboard variable that stores desired speed.
@export var speed_var: StringName = &"CURRENT_SPEED"

## How long to perform this task (in seconds).
@export var duration: float = 0.1

var direction : Vector3

var target = null

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "MoveForward  speed: %s  duration: %ss" % [
		LimboUtility.decorate_var(speed_var),
		duration]

func _enter() -> void:
	
	target = blackboard.get_var("target")
	
	if target == null:
		return
	
	direction = (target.global_position - agent.global_position).normalized()
	agent.update_facing(0)
	
# Called each time this task is ticked (aka executed).
func _tick(delta: float) -> Status:
	
	if target == null:
		return FAILURE
	
	var facing = direction
	var speed: float = blackboard.get_var(speed_var, 100.0)
	var desired_velocity: Vector3 = facing * speed
	agent.move(desired_velocity)

	if elapsed_time > duration or agent.is_colliding():
		return SUCCESS
	return RUNNING

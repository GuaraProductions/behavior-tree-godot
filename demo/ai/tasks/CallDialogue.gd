@tool
extends BTAction

@export var dialogue : String = ""

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "CallDialogue " + LimboUtility.decorate_var(dialogue) 

func _enter() -> void:
	dialogue = blackboard.get_var("dialogue", 2.0)

# Called each time this task is ticked (aka executed).
func _tick(_delta: float) -> Status:

	return SUCCESS

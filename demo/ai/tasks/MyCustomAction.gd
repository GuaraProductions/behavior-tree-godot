@tool
extends BTAction

## Blackboard variable that stores desired speed.
@export var nome: StringName = &"nome"

## How long to perform this task (in seconds).
@export var duration: float = 0.5

# Display a customized name (requires @tool).
func _generate_name() -> String:
	return "MyCustomAction  nome: %s  duration: %ss" % [
		LimboUtility.decorate_var(nome), duration]

# Called each time this task is ticked (aka executed).
func _tick(_delta: float) -> Status:
	
	return FAILURE
	
	if elapsed_time > duration:
		var nome: String = blackboard.get_var(nome, "Guará", true)
		print("o nome dele é %s" % nome)
		agent.funcao_aleatoria()
		return SUCCESS
		
	return RUNNING

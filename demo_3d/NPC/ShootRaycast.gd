extends RayCast3D

@export var damage : float = 1.0
@export var time_to_live : float =  0.5

var life_accumulator : float = 0

func _ready() -> void:
	set_physics_process(false)

func shoot(p_position: Vector3, 
		   p_target_position: Vector3,
		   p_vector_offset: Vector3) -> void:
	
	global_position = p_position
	target_position = p_target_position - p_position + p_vector_offset
	
	set_physics_process(true)

func _physics_process(delta: float) -> void:
	
	life_accumulator += delta
	var collider = get_collider()
	
	if collider != null and collider is DamageArea:
		
		collider.take_damage(damage)
		queue_free()
		
	elif life_accumulator >= time_to_live:
		
		queue_free()

extends CharacterBody3D
class_name Zombie

signal has_died()

@export var path_to_follow : Path3D
@export var disabled : bool = false

@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@onready var ray_cast_3d: RayCast3D = $RayCast3D
@onready var zombie_range: Area3D = $ZombieRange
@onready var animation_player: AnimationPlayer = $"Root Scene/AnimationPlayer"
@onready var marker_3d: Marker3D = $Marker3D
@onready var bt_player: BTPlayer = $BTPlayer

@export var health_points : float = 3.0

var enemy_ready : bool = false

var target_in_range : bool = false
var target : CharacterBody3D = null

var target_direction : Vector3
var turn_speed := 5.0

var dead : bool = false

func _ready() -> void:
	
	if disabled:
		has_died.emit()
		set_physics_process(false)
		set_process(false)
		bt_player.active = false
		return
	
	_enemy_setup.call_deferred()

func activate() -> void:
	set_physics_process(true)
	set_process(true)
	bt_player.active = true
	disabled = false
	
func deactivate() -> void:
	set_physics_process(false)
	set_process(false)
	bt_player.active = false
	disabled = true

func get_global_position_offset() -> Vector3:
	return marker_3d.global_position - global_position
	
func get_raycast_direction() -> Vector3:
	return ray_cast_3d.target_position
	
func _enemy_setup() -> void:
	
	if enemy_ready:
		return
		
	enemy_ready = true
	
	await get_tree().physics_frame

func move(p_velocity: Vector3, delta: float) -> void:
	velocity = lerp(velocity, p_velocity, 0.2)
	
	if not is_on_floor():
		velocity += get_gravity() * delta  # Gravity is added to the Y component of the velocity.
	
	move_and_slide()
	
func follow_target(delta: float, speed: float = 1) -> void:
	var cur_agent_position: Vector3 = global_position
	var next_path_position: Vector3 = navigation_agent_3d.get_next_path_position()

	# Debug draw the navigation path
	if OS.is_debug_build():
		var current_path = navigation_agent_3d.get_current_navigation_path()
		for i in range(current_path.size() - 1):
			DebugDraw3D.draw_line(current_path[i], current_path[i + 1], Color.RED)
		# Draw the target position
		DebugDraw3D.draw_sphere(navigation_agent_3d.target_position, 0.3, Color.YELLOW)


	var new_velocity: Vector3 = next_path_position - cur_agent_position

	if new_velocity.length() > 0.01: 
		new_velocity = new_velocity.normalized() * speed
		target_direction = new_velocity.normalized()
		
	update_facing(delta)
	move(new_velocity, delta)
	
func update_facing(delta: float) -> void:
	var direction_to_target = global_position.direction_to(navigation_agent_3d.get_next_path_position())

	ray_cast_3d.target_position = direction_to_target
	var target_angle = atan2(direction_to_target.x, direction_to_target.z)
	var new_rotation_y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	rotation.y = new_rotation_y 
	
	
func navigation_ended() -> bool:
	return navigation_agent_3d.is_navigation_finished()

func update_navigation_target(p_target: Vector3) -> void:
	#print("update_navigation_target: ", p_target)
	navigation_agent_3d.target_position = p_target

func bite() -> void:
	animation_player.play("Zombie|ZombieBite")
	
	await animation_player.animation_finished

func _on_zombie_range_body_entered(body: Node3D) -> void:
	
	if target != null and "dead" in target and target.dead:
		return
	
	target_in_range = true
	target = body
	
	if target.has_signal("has_died") \
	 and not target.has_died.is_connected(_target_is_dead):
		target.has_died.connect(_target_is_dead)
	
	#print("target_in_range = true")

func _on_zombie_range_body_exited(_body: Node3D) -> void:
	
	if target == null:
		return
	
	if target.has_signal("has_died") and target.has_died.is_connected(_target_is_dead):
		target.has_died.disconnect(_target_is_dead)
	
	target = null
	target_in_range = false
	#print("target_in_range = false")

func _target_is_dead() -> void:
	_on_zombie_range_body_exited(target)

func _on_damage_area_damage_taken(damage: Variant) -> void:
	print("damage taken!")
	health_points -= damage
	if health_points <= 0:
		queue_free()
	

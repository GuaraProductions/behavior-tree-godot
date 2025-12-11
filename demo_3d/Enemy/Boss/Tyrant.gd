extends CharacterBody3D

const TYRANT_RAYCAST_GROUP : String = "TyrantRaycasts"

@export var disabled : bool = false
@export var default_knockback_force : float = 30
@export var default_upward_force : float = 6

@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D
@onready var bt_player: BTPlayer = %BTPlayer
@onready var main_ray_cast_3d: RayCast3D = %RayCast3D
@onready var hit_area_collision: CollisionShape3D = $HitBox/CollisionShape3D
@onready var hit_area: Area3D = $HitBox
@onready var animation_player: AnimationPlayer = $"Root Scene/AnimationPlayer"
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D

var vida := 50

var turn_speed := 5.0
var target_direction : Vector3

var dead : bool = false

func _ready() -> void:
	
	bt_player.active = not disabled
	hit_area_collision.disabled = true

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

func toggle_collision_shape(value: bool) -> void:
	hit_area_collision.disabled = value
	
func move(p_velocity: Vector3) -> void:
	velocity = lerp(velocity, p_velocity, 0.2)
	
	if not is_on_floor():
		velocity += get_gravity()  # Gravity is added to the Y component of the velocity.
	
	move_and_slide()

func follow_target(delta: float, speed: float) -> void:
	var cur_agent_position: Vector3 = global_position
	var next_path_position: Vector3 = navigation_agent_3d.get_next_path_position()

	var new_velocity: Vector3 = next_path_position - cur_agent_position

	if new_velocity.length() > 0.01: 
		new_velocity = new_velocity.normalized() * speed
		target_direction = new_velocity.normalized()
		
	update_facing(delta)
	move(new_velocity)

func update_facing(delta: float) -> void:
	var direction_to_target = global_position.direction_to(navigation_agent_3d.target_position)

	var target_angle = atan2(direction_to_target.x, direction_to_target.z)
	var new_rotation_y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	rotation.y = new_rotation_y 

func get_facing() -> Vector3:
	return global_transform.basis * main_ray_cast_3d.target_position

func is_colliding() -> bool:
	return get_tree().get_nodes_in_group(TYRANT_RAYCAST_GROUP).any(func(raycast: RayCast3D): return raycast.is_colliding())
	
func _on_damage_area_damage_taken(damage: Variant) -> void:
	if dead:
		return
	
	vida -= damage
	
	if vida <= 0:
		
		dead = true
		collision_shape_3d.disabled = true
		set_physics_process(false)
		set_process(false)
		bt_player.active = false
		animation_player.play("EnemyArmature|EnemyArmature|EnemyArmature|Death")


func _on_hit_box_area_entered(area: Area3D) -> void:
	
	var body = area.get_parent_node_3d()
	
	if body == self:
		return
	
	var direction = body.global_position - global_position
	
	body.apply_knockback(direction, default_knockback_force, default_upward_force)

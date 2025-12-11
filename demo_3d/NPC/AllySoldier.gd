extends CharacterBody3D
class_name Ally

signal asked_to_follow()

const GROUP_NAME := "Allies"

@export var shoot_raycast : PackedScene
@export var target : Node3D
@export var MAX_SPEED = 10  # Maximum speed for the character's movement.
@export var disabled : bool = false
@export var life_points : int = 3

@onready var pistol: Node3D = %Pistol
@onready var reload_timer: Timer = $ReloadTimer
@onready var raycast_aim: RayCast3D = $RaycastAim
@onready var animation_player: AnimationPlayer = $model/AnimationPlayer
@onready var bt_player: BTPlayer = $BTPlayer
@onready var navigation_agent_3d: NavigationAgent3D = $NavigationAgent3D

var received_interaction : bool = false
var zombie_in_range : Node3D = null
var is_reloading : bool : get = _is_character_reloading

var is_being_bitten : bool = false : set = _set_being_bitten
var biting_zombie_position
## How close should the agent be to the desired position to return SUCCESS.
var turn_speed := 5.0

var dead : bool = false

var target_in_range : bool = false

var target_direction : Vector3

var ally_ready : bool = false

var is_knocked_back : bool = false

var knockback_velocity : Vector3 = Vector3.ZERO
var knockback_delay : float = 0.92

func _ready() -> void:
	add_to_group(GROUP_NAME)
	if disabled:
		set_physics_process(false)
		set_process(false)
		bt_player.active = false
		return

	_setup.call_deferred()

func can_interact() -> bool:
	return true
	
func _setup() -> void:
	
	if ally_ready:
		return
		
	ally_ready = true
	
	await get_tree().physics_frame

func _set_being_bitten(value: bool) -> void:
	is_being_bitten = value
	set_process_input(not value)
	set_physics_process(not value)
	set_process(not value)
	bt_player.active = not value

func _is_character_reloading() -> bool:
	return not reload_timer.is_stopped()

func interact() -> void:
	received_interaction = true
	asked_to_follow.emit()

func has_zombie_in_range() -> bool:
	
	if zombie_in_range != null and zombie_in_range.dead:
		zombie_in_range = null
		
	return zombie_in_range != null

func move(p_velocity: Vector3, delta: float) -> void:
	velocity = lerp(velocity, p_velocity, 0.2)
	
	if not is_on_floor():
		velocity += get_gravity() * delta  # Gravity is added to the Y component of the velocity.
	
	move_and_slide()

func follow_target(delta: float, speed: float = 1) -> void:

	var cur_agent_position: Vector3 = global_position
	var next_path_position: Vector3 = navigation_agent_3d.get_next_path_position()

	var new_velocity: Vector3 = next_path_position - cur_agent_position

	if new_velocity.length() > 0.01: 
		new_velocity = new_velocity.normalized() * speed
		target_direction = new_velocity.normalized()
		
	move(new_velocity, delta)
	
func update_facing_to_navigation(delta: float) -> void:
	_update_facing(navigation_agent_3d.get_next_path_position(), delta)
	
func update_facing_to_target(delta: float) -> void:
	_update_facing(target.global_position, delta)
	
func _update_facing(target_to_face: Vector3, delta: float) -> void:
	var direction_to_target = global_position.direction_to(target_to_face)

	raycast_aim.target_position = direction_to_target
	var target_angle = atan2(direction_to_target.x, direction_to_target.z)
	var new_rotation_y = lerp_angle(rotation.y, target_angle, turn_speed * delta)
	
	rotation.y = new_rotation_y
	
func navigation_ended() -> bool:
	return navigation_agent_3d.is_navigation_finished()

func update_navigation_target(new_target: Vector3) -> void:
	navigation_agent_3d.target_position = new_target

func _on_zombie_entered(body: Node3D) -> void:
	
	if body.dead:
		return
	
	zombie_in_range = body
	
func _on_zombie_detection_body_exited(_body: Node3D) -> void:
	zombie_in_range = null

func shoot() -> void:

	if zombie_in_range == null:
		return
		
	var position_offset : Vector3 = Vector3.ZERO
		
	if zombie_in_range.has_method("get_global_position_offset"):
		position_offset = zombie_in_range.get_global_position_offset()

	var raycast_instance = shoot_raycast.instantiate()
	get_tree().root.add_child(raycast_instance)
	
	raycast_instance.shoot(raycast_aim.global_position, 
						   zombie_in_range.global_position, 
						   position_offset)
	reload_timer.start(1)

func kick() -> void:
	animation_player.play("CharacterArmature|Kick_Right")

func equip_pistol() -> void:
	pistol.visible = true

func _physics_process(_delta: float) -> void:
	
	if dead:
		return
	
	if is_knocked_back:
		_handle_knockback()
		return

func _handle_knockback() -> void:
	
	velocity = knockback_velocity
	
	if not is_on_floor():
		velocity += get_gravity()  # Gravity is added to the Y component of the velocity.
	
	move_and_slide()
	
	knockback_velocity = knockback_velocity * knockback_delay
	
	if knockback_velocity.length() < 0.5 or get_slide_collision_count() > 0 or (is_on_floor() and knockback_velocity.y <= 0):
		is_knocked_back = false
		knockback_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		bt_player.active = true

func apply_knockback(knocback_direction: Vector3, force: float, upward_force: float) -> void:

	if dead:
		return

	# Reset knockback state first to handle consecutive hits
	is_knocked_back = false
	knockback_velocity = Vector3.ZERO
	
	knocback_direction.y = 0
	knocback_direction = knocback_direction.normalized()
	
	knockback_velocity = knocback_direction * force
	knockback_velocity.y = upward_force
	
	animation_player.play("CharacterArmature|Death", 0, 1.2)
	
	life_points -= 1
	if life_points <= 0:
		dead = true
		remove_from_group("Human")
		set_process(false)
		bt_player.active = false
	else:
		is_knocked_back = true
		bt_player.active = false
func update_distance_to_target() -> void:
	var distance_to_target = global_position.distance_to(target.global_position)
	bt_player.blackboard.set_var("distance_to_target", distance_to_target)

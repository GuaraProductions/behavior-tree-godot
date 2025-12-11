extends CharacterBody3D
class_name Player

signal has_died()

const GROUP_NAME : String = "Player"

@export var inventory_state : Inventory

@export var shoot_raycast : PackedScene
@export var life_points : int = 3  : get = _get_life_points, set = _set_life_points
@export var WALK_SPEED = 5 # Speed when walking.
@export var RUN_SPEED = 10 # Speed when running.
@export var FRICTION = 0.5  # Controls how quickly the character slows down when not moving.
@export var JUMP_VELOCITY = 150  # Initial upward velocity when the character jumps.

@onready var animation_player: AnimationPlayer = $model/AnimationPlayer
@onready var animation_tree: AnimationTree = $AnimationTree
@onready var animation_state = animation_tree.get("parameters/playback")
@onready var camera: Camera3D = %Camera
@onready var interactor: RayCast3D = %Interactor
@onready var flashlight: SpotLight3D = %Flashlight
@onready var shoot_offset: Marker3D = $ShootOffset
@onready var pistol: Node3D = %Pistol
@onready var firing_wait_timer: Timer = $FiringWaitTimer

var ANIMATION_IDLE : String = "CharacterArmature|Idle"
var ANIMATION_WALK : String = "CharacterArmature|Walk"
var ANIMATION_POINTING : String = "CharacterArmature|Idle_Gun_Pointing"
var ANIMATION_RUNNING : String = "CharacterArmature|Run"

var is_being_bitten : bool = false : set = _set_being_bitten
var is_knocked_back : bool = false
var weapon_equipped := true
var current_weapon : GunItem = null
var biting_zombie_position
var ally_following : NodePath = ""

var dead : bool = false

var knockback_velocity : Vector3 = Vector3.ZERO
var knockback_delay : float = 0.92

var mouse_sensitivity := 0.006  # Determines how fast the camera reacts to mouse movement.
var pitch := 0.0  # Tracks the vertical rotation (pitch) of the camera to control its up/down tilt.

func _get_life_points() -> int:
	return life_points

func _set_life_points(p_life_points) -> void:
	life_points = p_life_points
	
	if life_points <= 0 and not dead:
		#print("died")
		remove_from_group("Human")
		has_died.emit()
		dead = true
		animation_tree.active = false
		set_process_input(false)
		set_physics_process(false)
		set_process(false)
		
		animation_player.play("CharacterArmature|Death")

func _set_being_bitten(value: bool) -> void:
	is_being_bitten = value
	set_process_input(not value)
	set_physics_process(not value)
	set_process(not value)

func _ready() -> void:
	# Enable the AnimationTree to start playing animations.
	animation_tree.active = true
	add_to_group(GROUP_NAME)
	inventory_state.unequip_current_weapon.connect(_unequip_weapon)
	inventory_state.new_weapon_selected.connect(_select_weapon)
	inventory_state.use_selected_item.connect(_use_item)
	weapon_equipped = inventory_state.equipped_weapon != null
	current_weapon = inventory_state.equipped_weapon
	
func _use_item(item: Item) -> void:

	var interactable = interactor.get_collider()
	
	if not interactable or (interactable != null and not interactable.has_method("use_item")):
		return
		
	var result = interactable.use_item(item)
	
	if result:
		inventory_state.remove_item(item)
	
func _unequip_weapon() -> void:
	weapon_equipped = false
	
func _select_weapon(weapon: GunItem) -> void:
	weapon_equipped = true
	current_weapon = weapon
	
func _input(event: InputEvent) -> void:

	if dead:
		return

	if event is InputEventMouseMotion:
		# Horizontal rotation (yaw) controls the character turning left or right.
		rotate_y(-event.relative.x * mouse_sensitivity)

		# Vertical rotation (pitch) controls the camera looking up or down.
		pitch -= event.relative.y * mouse_sensitivity
		pitch = clamp(pitch, -1.2, 1.2)  # Clamp the pitch to prevent the camera from flipping.
		
		# Update the camera's X rotation using the clamped pitch value.
		camera.rotation_degrees.x = rad_to_deg(pitch)
		
	if event.is_action_pressed("game_flashlight_toggle"):
		flashlight.visible = not flashlight.visible

func _physics_process(_delta: float) -> void:
	
	if dead:
		return
	
	if is_knocked_back:
		_handle_knockback()
		return

	var aiming : bool = Input.is_action_pressed("game_aim")
	pistol.visible = aiming and weapon_equipped
		
	if aiming and weapon_equipped:
		animation_state.travel(ANIMATION_POINTING)

		if Input.is_action_just_pressed("game_fire") \
		 and firing_wait_timer.is_stopped() \
		 and current_weapon.can_fire():
			shoot()
	else:
			
		_interact()
		_move()

func _handle_knockback() -> void:

	velocity = knockback_velocity
	
	knockback_velocity = knockback_velocity * knockback_delay
	
	if not is_on_floor():
		velocity += get_gravity()  # Gravity is added to the Y component of the velocity.
	
	if knockback_velocity.length() < 0.5 or get_slide_collision_count() > 0 or (is_on_floor() and knockback_velocity.y <= 0):
		is_knocked_back = false
		knockback_velocity = Vector3.ZERO
		velocity = Vector3.ZERO
		animation_tree.active = true
		
	move_and_slide()

func _move() -> void:
	
	if not is_on_floor():
		velocity += get_gravity()  # Gravity is added to the Y component of the velocity.
	
	# Gather input from the keyboard and normalize it for consistent movement.
	var input_vector = Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),  # Horizontal input.
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")  # Vertical input.
	).normalized()

	# Handle jumping when the character is on the floor.
	#if is_on_floor() and Input.is_action_just_pressed("game_jump"):
	#	velocity.y = JUMP_VELOCITY  # Set the upward velocity for the jump.

	# Handle movement logic.
	if input_vector != Vector2.ZERO:  # If there is input, the character should move.
		var is_running = Input.is_action_pressed("game_run")
		var current_speed = RUN_SPEED if is_running else WALK_SPEED
		
		# Switch between walk and run animations based on running state.
		if is_running:
			animation_state.travel(ANIMATION_RUNNING)
		else:
			animation_state.travel(ANIMATION_WALK)
		
		var direction_vector = _translate_input_to_camera(input_vector)
		var movement_speed = direction_vector * current_speed  # Scale the direction by the current speed.
	
		# Smoothly transition the velocity toward the movement speed using linear interpolation (lerp).
		velocity = velocity.lerp(movement_speed, FRICTION)
	else:
		animation_state.travel(ANIMATION_IDLE)  # If there is no input, play the "Idle" animation.
		# Gradually reduce the velocity to zero for smooth stopping.
		velocity = velocity.lerp(Vector3.ZERO, FRICTION)
	
	# Move the character while allowing it to slide along surfaces.
	move_and_slide()
	
func _interact() -> void:
	
	if Input.is_action_just_pressed("game_interact") \
	 and is_colliding_with_interactable():
		var interactable = interactor.get_collider()
		
		if interactable.has_method("can_interact") and not interactable.can_interact():
			return
		
		if "interact" in interactable:
			var result = interactable.interact()
			
			if not result:
				return
			
			if result is Item:
				inventory_state.add_item(result)
	
func shoot() -> void:
		
	var raycast_instance = shoot_raycast.instantiate()
	get_tree().root.add_child(raycast_instance)
	# 1. Get the direction the BODY is facing
	var direction = interactor.global_transform.basis.z

	# 2. Define Start and Target based on the GUN (shoot_offset), not the body
	var start_pos = shoot_offset.global_position
	var target_pos = start_pos + (direction * 25)

	# 3. Call shoot
	# We pass Vector3.ZERO as the 3rd argument.
	# Since we already set 'start_pos' to the gun, we don't need to add an offset again.
	raycast_instance.shoot(start_pos, target_pos, Vector3.ZERO)
	current_weapon.fire()
	firing_wait_timer.start(current_weapon.firing_wait_time)
	
func apply_knockback(knocback_direction: Vector3, force: float, upward_force: float) -> void:

	if dead:
		return

	knocback_direction.y = 0
	knocback_direction = knocback_direction.normalized()
	
	knockback_velocity = knocback_direction * force
	knockback_velocity.y = upward_force
	
	animation_tree.active = false
	animation_player.play("CharacterArmature|Death",0, 1.2)
	
	life_points -= 1
	
	is_knocked_back = true

# Converts a 2D input vector into a 3D direction vector based on the camera's orientation.
func _translate_input_to_camera(input: Vector2) -> Vector3:

	var camera_pos = camera.get_global_transform().basis  # Get the camera's transformation basis.
	var direction = Vector3.ZERO  # Initialize the direction vector.

	# Add the forward/backward component (Z-axis).
	direction += camera_pos.z * input.y

	# Add the left/right component (X-axis).
	direction += camera_pos.x * input.x

	# Ignore any vertical movement (Y-axis) to ensure movement stays on the horizontal plane.
	direction.y = 0

	# Normalize the direction vector to ensure consistent movement speed.
	direction = direction.normalized()
	
	return direction

func kick() -> void:
	animation_player.play("CharacterArmature|Kick_Right")
	life_points -= 1

func is_colliding_with_interactable() -> bool:
	return interactor.is_colliding()
	
func can_interact_with_interactable() -> bool:
	var interactable = interactor.get_collider()
	return interactable != null \
	 and interactable.has_method("can_interact") \
	 and interactable.can_interact()

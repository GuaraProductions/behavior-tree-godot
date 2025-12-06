extends CanvasLayer

@onready var hud_help: Label = %HUDHelp
@onready var inventory: InventoryScreen = $Inventory
@export var player : Player
@onready var background: ColorRect = $Background

@export var inventory_state : Inventory

func _ready() -> void:
	hud_help.visible = false
	inventory.visible = false
	inventory.inventory_state = inventory_state
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	set_process(player != null)
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_inventory()

func _toggle_inventory() -> void:
	
	if get_tree().paused:
		get_tree().paused = false
	else:
		get_tree().paused = true
		
	var paused := get_tree().paused 
		
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED)
	inventory.visible = paused
	background.visible = paused
	

func _physics_process(_delta: float) -> void:
	hud_help.visible = player.can_interact_with_interactable()

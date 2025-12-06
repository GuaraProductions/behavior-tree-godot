extends MarginContainer
class_name InventoryScreen

enum SelectionMode {
	Equip,
	Unequip,
	Use,
	None
}

@export var item_panel_scene : PackedScene
var inventory_state : Inventory

@onready var inventory_items: GridContainer = %InventoryItems
@onready var selected_item_options: PanelContainer = %SelectedItemOptions
@onready var heartbeat_lines: ColorRect = %HeartbeatLines
@onready var condition_label: Label = %ConditionLabel
@onready var item_texture: TextureRect = %ItemTexture
@onready var weapon_texture: TextureRect = %WeaponTexture
@onready var weapon_bullets_in_chamber: Label = %WeaponBulletsInChamber
@onready var equip_unequip: Button = %EquipUnequip
@onready var use: Button = %Use

var selected_panel : ItemPanel = null
var equip_mode : SelectionMode = SelectionMode.None

func visibility_changed() -> void:
	if visible:
		selected_item_options.visible = false
		load_items()
		_define_main_weapon()
	else:
		_unload_children(inventory_items)
		
		if selected_panel:
			_item_deselected()
		
func _unload_children(control: Control) -> void:
	
	if control == null:
		return
	
	for child in control.get_children():
		child.queue_free()
		child = null

func load_items() -> void:
	
	if not inventory_state:
		return
	
	for item in inventory_state.items:
		
		var item_panel_instance : ItemPanel = item_panel_scene.instantiate()
		inventory_items.add_child(item_panel_instance)
		item_panel_instance.setup_item.call_deferred(item)
		item_panel_instance.item_selected.connect(_item_selected.bind(item_panel_instance))

func _define_main_weapon() -> void:
	if inventory_state.equipped_weapon:
		weapon_texture.texture = inventory_state.equipped_weapon.texture
		weapon_bullets_in_chamber.text = "%d" % inventory_state.equipped_weapon.ammo_in_cartridge
	else:
		weapon_texture.texture = null
		weapon_bullets_in_chamber.text = ""

func _item_selected(item_panel : ItemPanel) -> void:
	if item_panel.item is GunItem:
		equip_unequip.visible = true
		use.visible = false
		equip_mode = \
		 SelectionMode.Unequip if inventory_state.is_weapon_equipped(item_panel.item) \
		else SelectionMode.Equip
		equip_unequip.text = \
			"UNEQUIP" \
			if equip_mode == SelectionMode.Unequip \
			else "EQUIP"
		
	else:
		use.visible = true
		equip_unequip.visible = false
		equip_unequip.text = "USE"
		equip_mode = SelectionMode.Use
		
	
	selected_panel = item_panel
	selected_item_options.visible = true
	

func _item_deselected() -> void:
	selected_panel = null
	selected_item_options.visible = false

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("ui_cancel"):
		visible = false

func _on_file_pressed() -> void:
	pass # Replace with function body.


func _on_map_pressed() -> void:
	pass # Replace with function body.


func _on_item_pressed() -> void:
	pass # Replace with function body.


func _on_exit_pressed() -> void:
	pass # Replace with function body.


func _on_equip_unequip_pressed() -> void:
	if equip_mode == SelectionMode.Equip:
		inventory_state.equip_weapon(selected_panel.item)
	elif equip_mode == SelectionMode.Unequip:
		inventory_state.unequip_weapon()
	_define_main_weapon()
	_item_deselected()

func _on_check_pressed() -> void:
	print("check!")


func _on_combn_pressed() -> void:
	pass # Replace with function body.


func _on_use_pressed() -> void:
	if not equip_mode == SelectionMode.Use:
		return
	selected_item_options.visible = false
	inventory_state.use_item(selected_panel.item)

func _gui_input(event):
	# 1. Check if the event is a Mouse Button event
	if event is InputEventMouseButton:
		
		# 2. Check if it is a Left Click and if it is currently Pressed (down)
		# Note: 'pressed' is false when you release the button
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			print("I was clicked!")
			accept_event() # Stops the click from passing through to things behind it

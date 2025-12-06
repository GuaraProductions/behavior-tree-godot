extends PanelContainer
class_name ItemPanel

signal item_selected()
signal item_focus_exited()

@onready var item_texture: TextureRect = $ItemTexture
@onready var item_count: Label = $ItemCount

var item : Item

func setup_item(p_item: Item) -> void:

	item = p_item

	item_texture.texture = item.texture
	
	if item is GunItem:
		item_count.text = "%d" % item.ammo_in_cartridge
	else:
		item_count.visible = false

func _on_button_pressed() -> void:
	item_selected.emit()

func _on_button_focus_exited() -> void:
	item_focus_exited.emit()

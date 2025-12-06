extends Resource
class_name Inventory

signal new_item_added(item: Item)
signal new_weapon_selected(weapon: GunItem)
signal unequip_current_weapon()
signal use_selected_item(item: Item)
signal item_removed(item: Item)

@export var equipped_weapon : GunItem
@export var equipped_item : Item
@export var items : Array[Item]

static func is_same_item(item1: Item, item2: Item) -> bool:
	return item1.name == item2.name

func is_weapon_equipped(weapon: GunItem) -> bool:
	return equipped_weapon == weapon

func equip_weapon(weapon: GunItem) -> void:
	equipped_weapon = weapon
	new_weapon_selected.emit(weapon)

func use_item(item: Item) -> void:
	use_selected_item.emit(item)

func add_item(item: Item) -> void:
	items.append(item)
	new_item_added.emit(item)

func remove_item(item: Item) -> void:
	items.erase(item)
	item_removed.emit(item)

func unequip_weapon() -> void:
	equipped_weapon = null
	unequip_current_weapon.emit()

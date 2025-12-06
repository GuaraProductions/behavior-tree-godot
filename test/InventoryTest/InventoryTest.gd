extends Node

@onready var inventory: InventoryScreen = $Inventory

func _ready() -> void:
	inventory.load_items()

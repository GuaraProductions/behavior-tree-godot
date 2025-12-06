extends Item
class_name GunItem

@export var ammo_in_cartridge : int = 0
@export var cartridge_size : int = 0
@export var firing_wait_time : float = 1

func can_fire() -> bool:
	return ammo_in_cartridge > 0
	
func fire() -> void:
	ammo_in_cartridge = clamp(ammo_in_cartridge - 1, 0, cartridge_size)

extends Area3D
class_name DamageArea

signal damage_taken(damage)

func take_damage(damage: float) -> void:
	damage_taken.emit(damage)

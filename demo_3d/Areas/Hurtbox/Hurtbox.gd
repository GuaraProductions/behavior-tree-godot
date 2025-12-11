extends Area3D
class_name DamageArea

signal damage_taken(damage)

func take_damage(damage: float) -> void:
	#print("%s is taking damage: " % get_parent().name) 
	damage_taken.emit(damage)

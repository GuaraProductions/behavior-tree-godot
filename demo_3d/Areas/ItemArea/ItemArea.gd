extends Area3D

@export var item_when_interact : Item
@export var model : Node3D

func can_interact() -> bool:
	return monitorable

func interact() -> Item:
	
	if model == null:
		return
	
	var item = item_when_interact.duplicate(true)
	
	item_when_interact = null
	
	if model:
		model.queue_free()
		
	set_deferred("monitorable", false)
	
	return item

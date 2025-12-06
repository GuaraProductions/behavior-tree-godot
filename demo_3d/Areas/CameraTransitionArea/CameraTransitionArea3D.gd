extends Area3D

@export var camera_3d : Camera3D

func _on_body_entered(_body: Node3D) -> void:
	camera_3d.current = true

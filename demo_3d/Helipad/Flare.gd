extends Node3D

@onready var light: OmniLight3D = $FlareLight

var _base_energy: float = 4.2
var _phase: float = 0.0

func _ready() -> void:
	_phase = randf() * TAU
	if light:
		_base_energy = light.light_energy

func _process(delta: float) -> void:
	if not light:
		return
	_phase += delta * 18.0
	var flicker := 0.86 + 0.14 * sin(_phase) + 0.08 * sin(_phase * 2.7)
	light.light_energy = _base_energy * flicker

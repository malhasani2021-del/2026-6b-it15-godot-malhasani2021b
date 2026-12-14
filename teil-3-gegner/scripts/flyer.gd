extends Enemy
## Typ 3 "Flyer" (Luft): fliegt in Wellen hin und her, nicht besiegbar -> ausweichen!

@export_group("Flugverhalten")
@export var patrol_range: float = 70.0
@export var wave_amplitude: float = 20.0
@export var wave_frequency: float = 2.5

var _origin: Vector2 = Vector2.ZERO
var _time: float = 0.0


func _ready() -> void:
	super()
	_origin = global_position


func _update_behavior(delta: float) -> void:
	_time += delta
	velocity.x = direction * speed
	# Ableitung von sin(t * f) * A -> Auf-und-ab-Bewegung
	velocity.y = cos(_time * wave_frequency) * wave_amplitude * wave_frequency
	var offset: float = global_position.x - _origin.x
	if absf(offset) >= patrol_range and signf(offset) == direction:
		_set_direction(-direction)

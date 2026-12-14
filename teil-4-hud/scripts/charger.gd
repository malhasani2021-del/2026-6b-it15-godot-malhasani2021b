extends Enemy
## Typ 2 "Charger" (Verfolger mit Zustandsautomat):
## IDLE -> CHASE -> ATTACK (Anlauf + Sturm) -> STUNNED -> IDLE ...
## Besiegbar durch Draufspringen (2 Treffer). Im Zustand STUNNED ist er harmlos.

enum ChargerState { IDLE, CHASE, ATTACK, STUNNED }

@export_group("Verhalten")
@export var idle_speed: float = 15.0
@export var chase_speed: float = 70.0
@export var detect_range: float = 130.0
@export var lose_range: float = 200.0
@export var attack_range: float = 50.0
## Maximaler Höhenunterschied, damit der Spieler "erkannt" wird.
@export var height_tolerance: float = 40.0
@export var windup_time: float = 0.5
@export var dash_speed: float = 200.0
@export var dash_time: float = 0.45
@export var stun_time: float = 1.0

var charger_state: ChargerState = ChargerState.IDLE

var _state_timer: float = 0.0
var _dashing: bool = false


func _ready() -> void:
	super()
	_enter_state(ChargerState.IDLE)


func _update_behavior(delta: float) -> void:
	match charger_state:
		ChargerState.IDLE:
			_patrol(idle_speed)
			if _player_in_range(detect_range):
				_enter_state(ChargerState.CHASE)
		ChargerState.CHASE:
			if not _player_in_range(lose_range):
				_enter_state(ChargerState.IDLE)
			elif _player_in_range(attack_range):
				_enter_state(ChargerState.ATTACK)
			else:
				_move_towards_target(chase_speed)
		ChargerState.ATTACK:
			_update_attack(delta)
		ChargerState.STUNNED:
			velocity.x = 0.0
			_state_timer -= delta
			if _state_timer <= 0.0:
				_enter_state(ChargerState.IDLE)


func _update_attack(delta: float) -> void:
	_state_timer -= delta
	if not _dashing:
		# Anlauf: stehen bleiben und blinken (Warnung für den Spieler)
		velocity.x = 0.0
		visual.modulate = Color(1.0, 0.45, 0.45) if int(_state_timer * 10.0) % 2 == 0 else Color.WHITE
		if _state_timer <= 0.0:
			_dashing = true
			_state_timer = dash_time
			visual.modulate = Color(1.0, 1.0, 0.5)
	else:
		velocity.x = direction * dash_speed
		if _state_timer <= 0.0 or _blocked_ahead():
			_enter_state(ChargerState.STUNNED)


func _enter_state(new_state: ChargerState) -> void:
	charger_state = new_state
	match new_state:
		ChargerState.IDLE:
			visual.modulate = Color.WHITE
		ChargerState.CHASE:
			visual.modulate = Color(1.0, 0.85, 0.7)
		ChargerState.ATTACK:
			_dashing = false
			_state_timer = windup_time
			if target != null:
				_set_direction(signf(target.global_position.x - global_position.x))
		ChargerState.STUNNED:
			velocity.x = 0.0
			_state_timer = stun_time
			visual.modulate = Color(0.55, 0.55, 0.85)


func _player_in_range(distance: float) -> bool:
	if target == null:
		return false
	var offset: Vector2 = target.global_position - global_position
	return absf(offset.x) <= distance and absf(offset.y) <= height_tolerance


func _on_hurt() -> void:
	_enter_state(ChargerState.STUNNED)


func _on_player_touched(player: Node2D) -> void:
	# Ein benommener Charger ist harmlos, kann aber noch gestompt werden.
	if charger_state == ChargerState.STUNNED and not (stompable and _is_stomp(player)):
		return
	super(player)

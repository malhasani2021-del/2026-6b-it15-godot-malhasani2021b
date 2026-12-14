extends Node
## Spawner: erzeugt Gegner über einen Timer an Spawnpunkten (Marker2D in den Gruppen
## "spawn_ground" und "spawn_air"). Die Schwierigkeit steigt auf drei Arten:
##  1. Das Spawn-Intervall wird nach jedem Spawn kürzer (bis min_interval).
##  2. Stufen über den Score: ab charger_unlock_score kommen Charger, ab flyer_unlock_score Flyer.
##  3. Alle wave_interval Sekunden kommt eine Welle, die jedes Mal einen Gegner größer ist.

signal stage_changed(stage: int, info: String)
signal wave_started(wave: int, size: int)

@export_group("Gegner-Szenen")
@export var walker_scene: PackedScene
@export var charger_scene: PackedScene
@export var flyer_scene: PackedScene

@export_group("Spawn-Timer")
@export var start_interval: float = 6.0
@export var min_interval: float = 2.0
@export var interval_step: float = 0.4
@export var max_enemies: int = 10

@export_group("Stufen (Score)")
@export var charger_unlock_score: int = 100
@export var flyer_unlock_score: int = 250

@export_group("Wellen")
@export var wave_interval: float = 30.0
@export var wave_start_size: int = 2
@export var max_wave_size: int = 6

@export_group("Spawn-Bereich")
## Gegner erscheinen nur außerhalb des sichtbaren Bereichs (Spieler +/- Distanz).
@export var min_spawn_distance: float = 190.0
@export var max_spawn_distance: float = 520.0
@export var enemy_container: Node2D

var stage: int = 1
var wave: int = 0

@onready var spawn_timer: Timer = $SpawnTimer
@onready var wave_timer: Timer = $WaveTimer


func _ready() -> void:
	# Sicherheitsnetz, falls der Container im Inspector nicht gesetzt wurde.
	if enemy_container == null:
		enemy_container = get_node_or_null("../Level/Enemies") as Node2D
	spawn_timer.wait_time = start_interval
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	wave_timer.wait_time = wave_interval
	wave_timer.timeout.connect(_on_wave_timer_timeout)
	GameState.score_changed.connect(_on_score_changed)
	GameState.state_changed.connect(_on_state_changed)
	spawn_timer.start()
	wave_timer.start()
	_set_timers_paused(not GameState.is_playing())


func _on_spawn_timer_timeout() -> void:
	if not GameState.is_playing():
		return
	_spawn_random(false)
	spawn_timer.wait_time = maxf(min_interval, spawn_timer.wait_time - interval_step)


func _on_wave_timer_timeout() -> void:
	if not GameState.is_playing():
		return
	wave += 1
	var wave_size: int = mini(wave_start_size + wave - 1, max_wave_size)
	var spawned: int = 0
	for i in wave_size:
		if _spawn_random(true):
			spawned += 1
	wave_started.emit(wave, spawned)


func _on_score_changed(score: int) -> void:
	var new_stage: int = 1
	if score >= charger_unlock_score:
		new_stage = 2
	if score >= flyer_unlock_score:
		new_stage = 3
	if new_stage != stage:
		stage = new_stage
		stage_changed.emit(stage, _stage_info(stage))


func _on_state_changed(_new_state: GameState.State) -> void:
	_set_timers_paused(not GameState.is_playing())


func _set_timers_paused(value: bool) -> void:
	spawn_timer.paused = value
	wave_timer.paused = value


func _stage_info(value: int) -> String:
	match value:
		2:
			return "Charger tauchen auf!"
		3:
			return "Flyer in der Luft!"
		_:
			return ""


func _available_types() -> Array[Dictionary]:
	var types: Array[Dictionary] = [{"scene": walker_scene, "group": "spawn_ground"}]
	if stage >= 2:
		types.append({"scene": charger_scene, "group": "spawn_ground"})
	if stage >= 3:
		types.append({"scene": flyer_scene, "group": "spawn_air"})
	return types


## Erzeugt einen zufälligen Gegner passend zur aktuellen Stufe. true = es wurde einer erzeugt.
func _spawn_random(ignore_cap: bool) -> bool:
	if enemy_container == null:
		return false
	if not ignore_cap and get_tree().get_nodes_in_group("enemies").size() >= max_enemies:
		return false
	var options: Array[Dictionary] = _available_types()
	options.shuffle()
	for option in options:
		var marker: Marker2D = _pick_marker(option["group"])
		if marker != null:
			_spawn_at(option["scene"], marker.global_position)
			return true
	return false


func _spawn_at(scene: PackedScene, world_position: Vector2) -> void:
	var enemy: Node2D = scene.instantiate()
	enemy.position = enemy_container.to_local(world_position)
	enemy_container.add_child(enemy)


func _pick_marker(group_name: String) -> Marker2D:
	var player := get_tree().get_first_node_in_group("player") as Node2D
	if player == null:
		return null
	var candidates: Array[Marker2D] = []
	for node in get_tree().get_nodes_in_group(group_name):
		var marker := node as Marker2D
		var dx: float = absf(marker.global_position.x - player.global_position.x)
		if dx >= min_spawn_distance and dx <= max_spawn_distance and not _is_occupied(marker):
			candidates.append(marker)
	if candidates.is_empty():
		return null
	return candidates.pick_random()


func _is_occupied(marker: Marker2D) -> bool:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if (enemy as Node2D).global_position.distance_to(marker.global_position) < 30.0:
			return true
	return false

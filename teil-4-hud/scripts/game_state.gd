extends Node
## Zentraler Spielzustand (Autoload "GameState").
## Hier liegen Punkte, Highscore, Leben, Münzen, Level-Infos und der aktuelle Zustand (State Machine).
## Andere Nodes lesen den Zustand oder reagieren auf die Signals.

enum State { MENU, PLAYING, PAUSED, GAME_OVER, WON }

signal state_changed(new_state: State)
signal score_changed(new_score: int)
signal highscore_changed(new_highscore: int)
signal health_changed(new_health: int)
signal coins_changed(new_coins: int)
signal level_changed(new_level_name: String)
signal stage_changed(new_stage: int, info: String)
signal wave_changed(new_wave: int, enemy_count: int)
signal flip_energy_changed(new_energy: float)

const START_HEALTH: int = 3
const COIN_POINTS: int = 10

var state: State = State.MENU
var score: int = 0
## Bleibt beim Neustart erhalten, solange das Spiel offen ist
## (dauerhaftes Speichern kommt in Aufgabe 15.14).
var highscore: int = 0
var health: int = START_HEALTH
var coins: int = 0
var level_name: String = ""
var stage: int = 1
var wave: int = 0
## Flip-Energie von 0.0 (leer) bis 1.0 (bereit).
var flip_energy: float = 1.0


func start_game() -> void:
	score = 0
	coins = 0
	health = START_HEALTH
	stage = 1
	wave = 0
	flip_energy = 1.0
	score_changed.emit(score)
	coins_changed.emit(coins)
	health_changed.emit(health)
	stage_changed.emit(stage, "")
	wave_changed.emit(wave, 0)
	flip_energy_changed.emit(flip_energy)
	_set_state(State.PLAYING)


func add_score(points: int) -> void:
	score += points
	score_changed.emit(score)
	if score > highscore:
		highscore = score
		highscore_changed.emit(highscore)


func add_coin() -> void:
	coins += 1
	coins_changed.emit(coins)
	add_score(COIN_POINTS)


func damage_player(amount: int = 1) -> void:
	health = maxi(health - amount, 0)
	health_changed.emit(health)
	if health == 0:
		game_over()


func set_level(new_level_name: String) -> void:
	level_name = new_level_name
	level_changed.emit(level_name)


func set_stage(new_stage: int, info: String = "") -> void:
	stage = new_stage
	stage_changed.emit(stage, info)


func set_wave(new_wave: int, enemy_count: int) -> void:
	wave = new_wave
	wave_changed.emit(wave, enemy_count)


func set_flip_energy(new_energy: float) -> void:
	if new_energy == flip_energy:
		return
	flip_energy = new_energy
	flip_energy_changed.emit(flip_energy)


func game_over() -> void:
	_set_state(State.GAME_OVER)


func win() -> void:
	_set_state(State.WON)


func toggle_pause() -> void:
	if state == State.PLAYING:
		_set_state(State.PAUSED)
	elif state == State.PAUSED:
		_set_state(State.PLAYING)


func is_playing() -> bool:
	return state == State.PLAYING


func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)

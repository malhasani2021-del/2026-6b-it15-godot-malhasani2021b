extends Node
## Zentraler Spielzustand (Autoload "GameState").
## Hier liegen Punkte, Highscore, Leben, Münzen, Level-Infos und der aktuelle Zustand (State Machine).
## Außerdem: Pause, Szenenwechsel und das Speichern des Highscores.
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
const SAVE_PATH: String = "user://savegame.cfg"
const MENU_SCENE: String = "res://scenes/main_menu.tscn"
const GAME_SCENE: String = "res://scenes/main.tscn"

var state: State = State.MENU
var score: int = 0
## Wird aus user://savegame.cfg geladen und bleibt nach einem Neustart erhalten.
var highscore: int = 0
var health: int = START_HEALTH
var coins: int = 0
var level_name: String = ""
var stage: int = 1
var wave: int = 0
## Flip-Energie von 0.0 (leer) bis 1.0 (bereit).
var flip_energy: float = 1.0

## Highscore beim Start der Runde, um einen neuen Rekord zu erkennen.
var _highscore_at_start: int = 0


func _ready() -> void:
	# Läuft auch bei Pause weiter, damit Szenenwechsel immer funktionieren.
	process_mode = Node.PROCESS_MODE_ALWAYS
	highscore = load_highscore()


func _notification(what: int) -> void:
	# Fenster wird geschlossen: Highscore sicherheitshalber speichern.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_highscore(highscore)


# --- Spielablauf ----------------------------------------------------------------------

func start_game() -> void:
	score = 0
	coins = 0
	health = START_HEALTH
	stage = 1
	wave = 0
	flip_energy = 1.0
	_highscore_at_start = highscore
	score_changed.emit(score)
	coins_changed.emit(coins)
	health_changed.emit(health)
	stage_changed.emit(stage, "")
	wave_changed.emit(wave, 0)
	flip_energy_changed.emit(flip_energy)
	_set_state(State.PLAYING)


## Wechselt vom Menü ins Spiel.
func play() -> void:
	_change_scene(GAME_SCENE)


## Startet die Spielszene neu (Taste R oder "Nochmal").
func restart_game() -> void:
	save_highscore(highscore)
	get_tree().paused = false
	get_tree().reload_current_scene()


## Zurück zum Hauptmenü. Die Pause wird immer aufgehoben, sonst bleibt das nächste Spiel eingefroren.
func go_to_menu() -> void:
	_set_state(State.MENU)
	_change_scene(MENU_SCENE)


func game_over() -> void:
	save_highscore(highscore)
	_set_state(State.GAME_OVER)


func win() -> void:
	save_highscore(highscore)
	_set_state(State.WON)


## Pause an/aus. Geht nur während einer laufenden Runde.
func set_paused(value: bool) -> void:
	if state != State.PLAYING and state != State.PAUSED:
		return
	get_tree().paused = value
	_set_state(State.PAUSED if value else State.PLAYING)


func toggle_pause() -> void:
	set_paused(state == State.PLAYING)


func is_playing() -> bool:
	return state == State.PLAYING


func is_new_highscore() -> bool:
	return score > 0 and score > _highscore_at_start


# --- Werte ändern ---------------------------------------------------------------------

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


# --- Speichern ------------------------------------------------------------------------

func save_highscore(value: int) -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value("game", "highscore", value)
	cfg.save(SAVE_PATH)


func load_highscore() -> int:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return 0
	return cfg.get_value("game", "highscore", 0)


# --- Intern ---------------------------------------------------------------------------

func _change_scene(path: String) -> void:
	save_highscore(highscore)
	get_tree().paused = false
	get_tree().change_scene_to_file(path)


func _set_state(new_state: State) -> void:
	state = new_state
	state_changed.emit(state)

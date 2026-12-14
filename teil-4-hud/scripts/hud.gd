extends CanvasLayer
## Ingame-HUD: Leben, Punkte, Highscore, Münzen, Level/Stufe/Welle und Flip-Energie.
## Reagiert nur auf Signals von GameState und kennt keine Spielobjekte.

@export_group("Lebensanzeige")
## Ab so wenig Leben wird der Balken rot und blinkt.
@export var low_health: int = 1
@export var health_tween_time: float = 0.2
@export var blink_time: float = 0.3
@export var health_color: Color = Color("58d68d")
@export var low_health_color: Color = Color("e74c3c")

@export_group("Pop-Effekt")
@export var pop_scale: float = 1.3
@export var pop_time: float = 0.12

@export_group("Highscore")
@export var record_color: Color = Color("f4d03f")

@export_group("Flip-Energie")
@export var flip_ready_color: Color = Color("f4d03f")
@export var flip_charging_color: Color = Color("af7ac5")

@export_group("Meldungen")
@export var banner_time: float = 2.0
@export var banner_fade_time: float = 0.5

var _last_score: int = 0
var _last_coins: int = 0
var _health_tween: Tween
var _blink_tween: Tween
var _banner_tween: Tween
var _pop_tweens: Dictionary = {}
var _health_fill: StyleBoxFlat
var _flip_fill: StyleBoxFlat

@onready var health_row: Control = %HealthRow
@onready var health_bar: ProgressBar = %HealthBar
@onready var health_label: Label = %HealthLabel
@onready var score_label: Label = %ScoreLabel
@onready var highscore_label: Label = %HighscoreLabel
@onready var coin_label: Label = %CoinLabel
@onready var level_label: Label = %LevelLabel
@onready var wave_label: Label = %WaveLabel
@onready var flip_bar: ProgressBar = %FlipBar
@onready var banner: Label = %Banner
@onready var state_label: Label = %StateLabel


func _ready() -> void:
	_health_fill = _make_own_fill(health_bar)
	_flip_fill = _make_own_fill(flip_bar)
	banner.modulate.a = 0.0

	GameState.score_changed.connect(_on_score_changed)
	GameState.highscore_changed.connect(_on_highscore_changed)
	GameState.health_changed.connect(_on_health_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.level_changed.connect(_on_level_changed)
	GameState.stage_changed.connect(_on_stage_changed)
	GameState.wave_changed.connect(_on_wave_changed)
	GameState.flip_energy_changed.connect(_on_flip_energy_changed)
	GameState.state_changed.connect(_on_state_changed)

	# Startwerte anzeigen
	health_bar.max_value = GameState.START_HEALTH
	health_bar.value = GameState.health
	_last_score = GameState.score
	_last_coins = GameState.coins
	_on_highscore_changed(GameState.highscore)
	_on_score_changed(GameState.score)
	_on_health_changed(GameState.health)
	_on_coins_changed(GameState.coins)
	_on_level_changed(GameState.level_name)
	_update_wave_label()
	_on_flip_energy_changed(GameState.flip_energy)
	_on_state_changed(GameState.state)


# --- Reaktionen auf GameState ---------------------------------------------------------

func _on_score_changed(new_score: int) -> void:
	score_label.text = "Punkte: %d" % new_score
	if new_score > _last_score:
		_pop(score_label)
	_last_score = new_score
	if new_score < GameState.highscore:
		highscore_label.self_modulate = Color.WHITE


func _on_highscore_changed(new_highscore: int) -> void:
	highscore_label.text = "Highscore: %d" % new_highscore
	# Gold = der aktuelle Lauf ist gerade der Rekord.
	if new_highscore > 0:
		highscore_label.self_modulate = record_color


func _on_health_changed(new_health: int) -> void:
	health_label.text = "%d / %d" % [new_health, GameState.START_HEALTH]
	if _health_tween != null:
		_health_tween.kill()
	_health_tween = create_tween()
	_health_tween.tween_property(health_bar, "value", float(new_health), health_tween_time)
	var is_low: bool = new_health <= low_health
	_health_fill.bg_color = low_health_color if is_low else health_color
	_set_blinking(is_low and new_health > 0)


func _on_coins_changed(new_coins: int) -> void:
	coin_label.text = "Münzen: %d" % new_coins
	if new_coins > _last_coins:
		_pop(coin_label)
	_last_coins = new_coins


func _on_level_changed(new_level_name: String) -> void:
	level_label.text = new_level_name


func _on_stage_changed(new_stage: int, info: String) -> void:
	_update_wave_label()
	if info != "":
		_show_banner("Stufe %d: %s" % [new_stage, info])


func _on_wave_changed(new_wave: int, enemy_count: int) -> void:
	_update_wave_label()
	if new_wave > 0:
		_pop(wave_label)
		_show_banner("Welle %d! (%d Gegner)" % [new_wave, enemy_count])


func _on_flip_energy_changed(new_energy: float) -> void:
	flip_bar.value = new_energy
	_flip_fill.bg_color = flip_ready_color if new_energy >= 1.0 else flip_charging_color


func _on_state_changed(new_state: GameState.State) -> void:
	match new_state:
		GameState.State.PAUSED:
			state_label.text = "PAUSE\n\nEsc = weiter   R = Neustart"
		GameState.State.GAME_OVER:
			state_label.text = "GAME OVER\n\nPunkte: %d\nR = Neustart" % GameState.score
		GameState.State.WON:
			state_label.text = "LEVEL GESCHAFFT!\n\nPunkte: %d\nR = Neustart" % GameState.score
		_:
			state_label.text = ""
	# Die Wellenmeldung würde sonst über dem großen Text stehen.
	banner.visible = state_label.text == ""


# --- Anzeige und Animation ------------------------------------------------------------

func _update_wave_label() -> void:
	wave_label.text = "Stufe %d   Welle %d" % [GameState.stage, GameState.wave]


## Kurzes Vergrößern und zurück auf 1.0.
func _pop(label: Label) -> void:
	if _pop_tweens.has(label):
		(_pop_tweens[label] as Tween).kill()
	# Vom Bildschirmrand weg wachsen, damit nichts abgeschnitten wird.
	match label.horizontal_alignment:
		HORIZONTAL_ALIGNMENT_LEFT:
			label.pivot_offset = Vector2(0.0, label.size.y / 2.0)
		HORIZONTAL_ALIGNMENT_RIGHT:
			label.pivot_offset = Vector2(label.size.x, label.size.y / 2.0)
		_:
			label.pivot_offset = label.size / 2.0
	var tween: Tween = create_tween()
	tween.tween_property(label, "scale", Vector2.ONE * pop_scale, pop_time)
	tween.tween_property(label, "scale", Vector2.ONE, pop_time)
	_pop_tweens[label] = tween


func _set_blinking(active: bool) -> void:
	if _blink_tween != null:
		_blink_tween.kill()
		_blink_tween = null
	health_row.modulate.a = 1.0
	if active:
		_blink_tween = create_tween().set_loops()
		_blink_tween.tween_property(health_row, "modulate:a", 0.35, blink_time)
		_blink_tween.tween_property(health_row, "modulate:a", 1.0, blink_time)


func _show_banner(text: String) -> void:
	banner.text = text
	banner.modulate.a = 1.0
	if _banner_tween != null:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(banner_time)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, banner_fade_time)


## Eigene Kopie der Füll-Farbe, damit sie pro Balken geändert werden kann.
func _make_own_fill(bar: ProgressBar) -> StyleBoxFlat:
	var fill := bar.get_theme_stylebox("fill").duplicate() as StyleBoxFlat
	bar.add_theme_stylebox_override("fill", fill)
	return fill

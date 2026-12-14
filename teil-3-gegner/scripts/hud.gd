extends CanvasLayer
## Einfaches HUD mit Platzhalter-Optik. Reagiert nur auf Signals.

@onready var health_label: Label = %HealthLabel
@onready var score_label: Label = %ScoreLabel
@onready var coin_label: Label = %CoinLabel
@onready var stage_label: Label = %StageLabel
@onready var flip_bar: ProgressBar = %FlipBar
@onready var state_label: Label = %StateLabel
@onready var banner: Label = %Banner

var _banner_tween: Tween


func _ready() -> void:
	GameState.health_changed.connect(_on_health_changed)
	GameState.score_changed.connect(_on_score_changed)
	GameState.coins_changed.connect(_on_coins_changed)
	GameState.state_changed.connect(_on_state_changed)
	banner.modulate.a = 0.0
	_on_health_changed(GameState.health)
	_on_score_changed(GameState.score)
	_on_coins_changed(GameState.coins)
	_on_state_changed(GameState.state)


func set_flip_energy(energy: float) -> void:
	flip_bar.value = energy * 100.0


func set_stage(stage: int, info: String = "") -> void:
	stage_label.text = "Stufe: %d" % stage
	if stage > 1:
		_show_banner("STUFE %d – %s" % [stage, info])


func show_wave(wave: int, size: int) -> void:
	_show_banner("WELLE %d: %d Gegner!" % [wave, size])


func _show_banner(text: String) -> void:
	banner.text = text
	banner.modulate.a = 1.0
	if _banner_tween != null:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_interval(1.8)
	_banner_tween.tween_property(banner, "modulate:a", 0.0, 0.6)


func _on_health_changed(new_health: int) -> void:
	health_label.text = "Leben: %d" % new_health


func _on_score_changed(new_score: int) -> void:
	score_label.text = "Score: %06d" % new_score


func _on_coins_changed(new_coins: int) -> void:
	coin_label.text = "Münzen: %d" % new_coins


func _on_state_changed(new_state: GameState.State) -> void:
	match new_state:
		GameState.State.PAUSED:
			state_label.text = "PAUSE\n\nEsc = weiter   R = Neustart"
		GameState.State.GAME_OVER:
			state_label.text = "GAME OVER\n\nR = Neustart"
		GameState.State.WON:
			state_label.text = "LEVEL GESCHAFFT!\n\nScore: %d\nR = Neustart" % GameState.score
		_:
			state_label.text = ""

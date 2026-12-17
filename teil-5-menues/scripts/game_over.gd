extends CanvasLayer
## Game-Over- bzw. Sieg-Bildschirm. Erscheint, wenn GameState GAME_OVER oder WON meldet.
## Zeigt Endpunktzahl, Münzen und Highscore (wird in GameState dauerhaft gespeichert).

@export var lose_color: Color = Color("e74c3c")
@export var win_color: Color = Color("58d68d")
@export var appear_time: float = 0.3

@onready var panel: Control = %Panel
@onready var title_label: Label = %TitleLabel
@onready var score_label: Label = %ScoreLabel
@onready var coin_label: Label = %CoinLabel
@onready var highscore_label: Label = %HighscoreLabel
@onready var record_label: Label = %RecordLabel
@onready var again_button: Button = %AgainButton
@onready var menu_button: Button = %MenuButton

var _record_tween: Tween


func _ready() -> void:
	visible = false
	again_button.pressed.connect(GameState.restart_game)
	menu_button.pressed.connect(GameState.go_to_menu)
	GameState.state_changed.connect(_on_state_changed)
	# Maus darüber = Fokus, damit Maus und Tastatur denselben Button markieren.
	# Nur eigene Buttons, die eingebettete Einstellungs-Szene verbindet ihre selbst.
	for button: Node in find_children("*", "BaseButton", true, false):
		if button.owner == self:
			button.mouse_entered.connect((button as Control).grab_focus)


func _on_state_changed(new_state: GameState.State) -> void:
	match new_state:
		GameState.State.GAME_OVER:
			_show("GAME OVER", lose_color)
		GameState.State.WON:
			_show("GESCHAFFT!", win_color)
		_:
			visible = false


func _show(title: String, color: Color) -> void:
	title_label.text = title
	title_label.add_theme_color_override("font_color", color)
	score_label.text = "Punkte: %d" % GameState.score
	coin_label.text = "Münzen: %d" % GameState.coins
	highscore_label.text = "Highscore: %d" % GameState.highscore
	record_label.visible = GameState.is_new_highscore()
	visible = true
	again_button.grab_focus()
	# Panel springt kurz auf
	await get_tree().process_frame
	panel.pivot_offset = panel.size / 2.0
	panel.scale = Vector2.ONE * 0.7
	panel.modulate.a = 0.0
	var tween: Tween = create_tween().set_parallel()
	tween.tween_property(panel, "scale", Vector2.ONE, appear_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate:a", 1.0, appear_time)
	if record_label.visible:
		if _record_tween != null:
			_record_tween.kill()
		_record_tween = create_tween().set_loops()
		_record_tween.tween_property(record_label, "modulate:a", 0.4, 0.4)
		_record_tween.tween_property(record_label, "modulate:a", 1.0, 0.4)

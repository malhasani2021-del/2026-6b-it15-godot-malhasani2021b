extends Control
## Hauptmenü: Spielen, Einstellungen, Beenden. Ist die Main Scene des Projekts.

## Alle so viele Sekunden dreht sich der Titel einmal um (wie der Schwerkraft-Flip).
@export var title_flip_interval: float = 3.0
@export var title_flip_time: float = 0.35

@onready var title_label: Label = %TitleLabel
@onready var highscore_label: Label = %HighscoreLabel
@onready var play_button: Button = %PlayButton
@onready var settings_button: Button = %SettingsButton
@onready var quit_button: Button = %QuitButton
@onready var settings_menu: Control = %SettingsMenu


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(get_tree().quit)
	# Im Web-Export kann man ein Browser-Tab nicht beenden.
	quit_button.visible = not OS.has_feature("web")
	settings_menu.closed.connect(_on_settings_closed)
	# Maus darüber = Fokus, damit Maus und Tastatur denselben Button markieren.
	# Nur eigene Buttons, die eingebettete Einstellungs-Szene verbindet ihre selbst.
	for button: Node in find_children("*", "BaseButton", true, false):
		if button.owner == self:
			button.mouse_entered.connect((button as Control).grab_focus)
	highscore_label.text = "Highscore: %d" % GameState.highscore
	play_button.grab_focus()
	_start_title_animation()


func _on_play_pressed() -> void:
	GameState.play()


func _on_settings_pressed() -> void:
	settings_menu.open()


func _on_settings_closed() -> void:
	settings_button.grab_focus()


func _start_title_animation() -> void:
	# Erst nach dem Layout ist die Größe bekannt (für den Drehpunkt in der Mitte).
	await get_tree().process_frame
	title_label.pivot_offset = title_label.size / 2.0
	var tween: Tween = create_tween().set_loops()
	tween.tween_interval(title_flip_interval)
	tween.tween_property(title_label, "scale:y", -1.0, title_flip_time).set_trans(Tween.TRANS_BACK)
	tween.tween_interval(title_flip_interval / 3.0)
	tween.tween_property(title_label, "scale:y", 1.0, title_flip_time).set_trans(Tween.TRANS_BACK)

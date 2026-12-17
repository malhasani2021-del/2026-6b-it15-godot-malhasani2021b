extends CanvasLayer
## Pausemenü: öffnet sich mit Esc. Läuft auch bei angehaltenem Spiel (PROCESS_MODE_ALWAYS).

@onready var resume_button: Button = %ResumeButton
@onready var restart_button: Button = %RestartButton
@onready var settings_button: Button = %SettingsButton
@onready var menu_button: Button = %MenuButton
@onready var settings_menu: Control = %SettingsMenu


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	resume_button.pressed.connect(GameState.set_paused.bind(false))
	restart_button.pressed.connect(GameState.restart_game)
	settings_button.pressed.connect(settings_menu.open)
	menu_button.pressed.connect(GameState.go_to_menu)
	settings_menu.closed.connect(settings_button.grab_focus)
	GameState.state_changed.connect(_on_state_changed)
	# Maus darüber = Fokus, damit Maus und Tastatur denselben Button markieren.
	# Nur eigene Buttons, die eingebettete Einstellungs-Szene verbindet ihre selbst.
	for button: Node in find_children("*", "BaseButton", true, false):
		if button.owner == self:
			button.mouse_entered.connect((button as Control).grab_focus)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") and not settings_menu.visible:
		if GameState.state == GameState.State.PLAYING or GameState.state == GameState.State.PAUSED:
			get_viewport().set_input_as_handled()
			GameState.toggle_pause()


func _on_state_changed(new_state: GameState.State) -> void:
	var now_paused: bool = new_state == GameState.State.PAUSED
	if now_paused == visible:
		return
	visible = now_paused
	if now_paused:
		resume_button.grab_focus()
	else:
		settings_menu.visible = false

extends Control
## Einstellungsmenü: Lautstärke und Vollbild. Wird im Hauptmenü und im Pausemenü benutzt.
## Die Werte speichert der Autoload "Settings".

signal closed

@onready var volume_slider: HSlider = %VolumeSlider
@onready var volume_value: Label = %VolumeValue
@onready var fullscreen_check: CheckButton = %FullscreenCheck
@onready var back_button: Button = %BackButton


func _ready() -> void:
	visible = false
	volume_slider.value_changed.connect(_on_volume_slider_value_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(close)
	# Maus darüber = Fokus, damit Maus und Tastatur denselben Button markieren.
	# Nur eigene Buttons, die eingebettete Einstellungs-Szene verbindet ihre selbst.
	for button: Node in find_children("*", "BaseButton", true, false):
		if button.owner == self:
			button.mouse_entered.connect((button as Control).grab_focus)
	volume_slider.mouse_entered.connect(volume_slider.grab_focus)
	# Ein Slider hat keinen eigenen Fokus-Rahmen: Spur gelb umranden, solange er ausgewählt ist.
	volume_slider.focus_entered.connect(_set_slider_highlight.bind(true))
	volume_slider.focus_exited.connect(_set_slider_highlight.bind(false))


func open() -> void:
	# Werte ohne Signal setzen, damit beim Öffnen nichts gespeichert wird.
	volume_slider.set_value_no_signal(Settings.master_volume)
	fullscreen_check.set_pressed_no_signal(Settings.fullscreen)
	_update_volume_label(Settings.master_volume)
	visible = true
	volume_slider.grab_focus()


func close() -> void:
	visible = false
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	# Esc schließt die Einstellungen (und nicht gleich das ganze Pausemenü).
	if visible and (event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause")):
		get_viewport().set_input_as_handled()
		close()


func _on_volume_slider_value_changed(value: float) -> void:
	Settings.set_master_volume(value)
	_update_volume_label(value)


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	Settings.set_fullscreen(toggled_on)


func _update_volume_label(value: float) -> void:
	volume_value.text = "%d %%" % roundi(value * 100.0)


func _set_slider_highlight(active: bool) -> void:
	if not active:
		volume_slider.remove_theme_stylebox_override("slider")
		return
	var track := volume_slider.get_theme_stylebox("slider").duplicate() as StyleBoxFlat
	track.border_color = Color("f4d03f")
	track.set_border_width_all(4)
	track.set_expand_margin_all(4.0)
	volume_slider.add_theme_stylebox_override("slider", track)

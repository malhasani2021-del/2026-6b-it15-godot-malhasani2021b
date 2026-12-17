extends Node2D
## Hauptszene (Spiel): verbindet Signals und startet die Runde.
## Pause, Game Over und Szenenwechsel laufen über GameState und die Menü-Szenen.

## Name des Levels (wird im HUD angezeigt).
@export var level_name: String = "Level 1: Wiese"
## Breite des Levels in Pixeln (für die Kamera-Begrenzung).
@export var level_width: int = 2400
## Höhe des Levels in Pixeln.
@export var level_height: int = 180

@onready var player: CharacterBody2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
@onready var spawner: Node = $EnemySpawner


func _ready() -> void:
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = level_width
	camera.limit_bottom = level_height
	# Spieler und Spawner melden an GameState. HUD und Menüs hören nur auf GameState.
	player.flip_energy_changed.connect(GameState.set_flip_energy)
	spawner.stage_changed.connect(GameState.set_stage)
	spawner.wave_started.connect(GameState.set_wave)
	GameState.set_level(level_name)
	GameState.start_game()


func _unhandled_input(event: InputEvent) -> void:
	# Bei Pause läuft dieser Node nicht, R wirkt also nur im Spiel und bei Game Over.
	if event.is_action_pressed("restart"):
		GameState.restart_game()

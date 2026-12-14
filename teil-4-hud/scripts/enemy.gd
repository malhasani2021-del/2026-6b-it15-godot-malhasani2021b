class_name Enemy
extends CharacterBody2D
## Basisklasse für alle Gegner (Vererbung): Lebenspunkte, Schaden, Tod, Kontakt mit dem Spieler.
## Gegnertypen erben davon (extends Enemy) und überschreiben nur _update_behavior().

signal died(points: int)

@export_group("Werte")
@export var max_health: int = 1
@export var speed: float = 40.0
@export var points: int = 50
@export var contact_damage: int = 1
## true = kann durch Draufspringen (Stomp) verletzt werden.
@export var stompable: bool = true
## Kurze Schonzeit des Gegners nach einem Treffer (sonst würde ein Stomp mehrfach zählen).
@export var hit_invulnerable_time: float = 0.6

@export_group("Physik")
@export var gravity: float = 900.0
@export var affected_by_gravity: bool = true

var health: int = 1
var target: Node2D
## Blickrichtung / Laufrichtung: -1 = links, +1 = rechts.
var direction: float = -1.0
var is_dead: bool = false

var _hit_timer: float = 0.0

@onready var hitbox: Area2D = $Hitbox
@onready var edge_check: RayCast2D = $EdgeCheck
@onready var visual: Node2D = $Visual


func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	target = get_tree().get_first_node_in_group("player") as Node2D
	_set_direction(direction)


func _physics_process(delta: float) -> void:
	if is_dead or not GameState.is_playing():
		return
	if target == null or not is_instance_valid(target):
		target = get_tree().get_first_node_in_group("player") as Node2D
	_hit_timer = maxf(_hit_timer - delta, 0.0)
	if affected_by_gravity:
		velocity.y = minf(velocity.y + gravity * delta, 400.0)
	_update_behavior(delta)
	move_and_slide()
	_check_player_contact()


## Wird von jedem Gegnertyp überschrieben. Standard: Verfolger.
func _update_behavior(_delta: float) -> void:
	_move_towards_target()


# --- Bewegungs-Bausteine (von Untertypen benutzt) ---------------------------------

func _move_towards_target(move_speed: float = -1.0) -> void:
	var current_speed: float = speed if move_speed < 0.0 else move_speed
	if target == null:
		velocity.x = 0.0
		return
	var dx: float = target.global_position.x - global_position.x
	if absf(dx) > 2.0:
		_set_direction(signf(dx))
	velocity.x = direction * current_speed
	if _blocked_ahead():
		velocity.x = 0.0


func _patrol(patrol_speed: float) -> void:
	velocity.x = direction * patrol_speed
	if _blocked_ahead():
		_set_direction(-direction)


func _blocked_ahead() -> bool:
	return is_on_wall() or (is_on_floor() and not edge_check.is_colliding())


func _set_direction(new_direction: float) -> void:
	direction = new_direction
	edge_check.position.x = absf(edge_check.position.x) * direction
	edge_check.force_raycast_update()
	visual.scale.x = direction


# --- Kontakt mit dem Spieler --------------------------------------------------------

func _check_player_contact() -> void:
	if _hit_timer > 0.0:
		return
	for body in hitbox.get_overlapping_bodies():
		if body.is_in_group("player"):
			_on_player_touched(body)
			return


func _on_player_touched(player: Node2D) -> void:
	if stompable and _is_stomp(player):
		take_damage(1)
		player.bounce()
	else:
		player.hurt(contact_damage)


## Stomp: Spieler liegt auf der "oberen" Seite (relativ zur Schwerkraft) und fällt auf den Gegner.
func _is_stomp(player: Node2D) -> bool:
	var above: bool = (player.global_position.y - global_position.y) * player.gravity_sign < -4.0
	var falling: bool = player.velocity.y * player.gravity_sign > 0.0
	return above and falling


# --- Leben, Schaden, Tod ------------------------------------------------------------

func take_damage(amount: int) -> void:
	if is_dead or _hit_timer > 0.0:
		return
	health -= amount
	if health <= 0:
		die()
	else:
		_hit_timer = hit_invulnerable_time
		_on_hurt()


## Hook für Untertypen: Gegner wurde verletzt, lebt aber noch.
func _on_hurt() -> void:
	pass


func die() -> void:
	is_dead = true
	remove_from_group("enemies")
	hitbox.set_deferred("monitoring", false)
	died.emit(points)
	GameState.add_score(points)
	var tween := create_tween()
	tween.tween_property(visual, "scale", Vector2(visual.scale.x, 0.0), 0.15)
	tween.tween_callback(queue_free)

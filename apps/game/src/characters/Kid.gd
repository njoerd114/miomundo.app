class_name Kid
extends CharacterBody2D

@export var speed: float = 140.0
@export var arrive_radius: float = 4.0

var _target: Vector2
var _has_target: bool = false


func _ready() -> void:
	_target = global_position


func walk_to(world_position: Vector2) -> void:
	_target = world_position
	_has_target = true


func _physics_process(_delta: float) -> void:
	if not _has_target:
		velocity = Vector2.ZERO
		return

	var to_target := _target - global_position
	var dist := to_target.length()

	if dist <= arrive_radius:
		velocity = Vector2.ZERO
		_has_target = false
		move_and_slide()
		return

	var dir := to_target / dist
	velocity = dir * speed
	move_and_slide()

	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite and abs(dir.x) > 0.01:
		sprite.flip_h = dir.x < 0.0

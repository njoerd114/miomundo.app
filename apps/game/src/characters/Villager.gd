class_name Villager
extends CharacterBody2D

@export var speed: float = 60.0
@export var wander_min_pause: float = 1.5
@export var wander_max_pause: float = 4.0
@export var wander_radius_cells: int = 5
@export var home_cell: Vector2i = Vector2i(8, 4)

const TILE := 16
const SCALE_F := 4

var _target: Vector2
var _has_target: bool = false
var _pause_until: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	global_position = Vector2((home_cell.x + 0.5) * TILE * SCALE_F, (home_cell.y + 0.5) * TILE * SCALE_F)
	_pick_new_target()


func _physics_process(_delta: float) -> void:
	var now := Time.get_ticks_msec() / 1000.0

	if not _has_target:
		velocity = Vector2.ZERO
		if now >= _pause_until:
			_pick_new_target()
		return

	var to_target := _target - global_position
	var dist := to_target.length()
	if dist <= 3.0:
		_has_target = false
		velocity = Vector2.ZERO
		_pause_until = now + _rng.randf_range(wander_min_pause, wander_max_pause)
		move_and_slide()
		return
	velocity = (to_target / dist) * speed
	move_and_slide()

	var sprite := get_node_or_null("Sprite2D") as Sprite2D
	if sprite and abs(velocity.x) > 0.5:
		sprite.flip_h = velocity.x < 0.0


func _pick_new_target() -> void:
	var ox := _rng.randi_range(-wander_radius_cells, wander_radius_cells)
	var oy := _rng.randi_range(-wander_radius_cells, wander_radius_cells)
	var tx := (home_cell.x + ox + 0.5) * TILE * SCALE_F
	var ty := (home_cell.y + oy + 0.5) * TILE * SCALE_F
	var w := 15 * TILE * SCALE_F
	var h := 9 * TILE * SCALE_F
	tx = clamp(tx, 2 * TILE * SCALE_F, w - 2 * TILE * SCALE_F)
	ty = clamp(ty, 2 * TILE * SCALE_F, h - 2 * TILE * SCALE_F)
	_target = Vector2(tx, ty)
	_has_target = true


func greet() -> void:
	var tw := create_tween()
	var base := position
	tw.tween_property(self, "position", base - Vector2(0, 12), 0.18).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position", base, 0.18).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	Audio.play_sfx_pitched(Audio.SFX_CLICK, 1.2)

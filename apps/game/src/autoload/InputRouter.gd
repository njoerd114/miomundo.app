extends Node

signal world_tapped(world_position: Vector2)

var _last_tap_at: int = 0
const _TAP_DEBOUNCE_MS := 50


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func emit_world_tap(position: Vector2) -> void:
	var now := Time.get_ticks_msec()
	if now - _last_tap_at < _TAP_DEBOUNCE_MS:
		return
	_last_tap_at = now
	world_tapped.emit(position)

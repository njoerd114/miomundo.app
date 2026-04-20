extends Node2D

var _progress: float = 0.0


func set_progress(p: float) -> void:
	_progress = clamp(p, 0.0, 1.0)
	queue_redraw()


func _draw() -> void:
	if _progress <= 0.0:
		return
	var radius := 24.0
	var thickness := 4.0
	var bg := Color(0, 0, 0, 0.15)
	var fg := Color(1.0, 0.82, 0.25, 0.95)
	draw_arc(Vector2.ZERO, radius, 0, TAU, 32, bg, thickness, true)
	var angle_to: float = -PI / 2 + TAU * _progress
	draw_arc(Vector2.ZERO, radius, -PI / 2, angle_to, 32, fg, thickness, true)

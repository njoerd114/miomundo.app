class_name Interactable
extends Area2D

signal interacted(verb: StringName, actor: Node)

@export var object_id: StringName = &""
@export var verbs: Array[StringName] = []
@export var pulse_when_idle: bool = true
@export var show_progress: bool = false

const _VERB_STYLES := {
	&"tuck":    {"style": "squish",  "tint": Color(1.0, 0.85, 0.95), "pitch": 0.85, "persist": "overlay:heart"},
	&"jump":    {"style": "hop",     "tint": Color(1.0, 1.0, 0.6),   "pitch": 1.15, "persist": ""},
	&"hide":    {"style": "fade",    "tint": Color(0.6, 0.6, 0.9),   "pitch": 0.7,  "persist": ""},
	&"open":    {"style": "stretch", "tint": Color(1.0, 1.0, 1.0),   "pitch": 1.0,  "persist": "toggle:open"},
	&"peek":    {"style": "tilt",    "tint": Color(0.9, 0.95, 1.0),  "pitch": 1.25, "persist": ""},
	&"rummage": {"style": "shake",   "tint": Color(1.0, 0.9, 0.7),   "pitch": 0.9,  "persist": ""},
	&"set":     {"style": "stretch", "tint": Color(1.0, 1.0, 0.9),   "pitch": 1.0,  "persist": "overlay:plate"},
	&"wipe":    {"style": "shake",   "tint": Color(0.85, 1.0, 1.0),  "pitch": 1.1,  "persist": ""},
	&"drum":    {"style": "shake",   "tint": Color(1.0, 0.85, 0.6),  "pitch": 1.35, "persist": ""},
	&"sit":     {"style": "squish",  "tint": Color(0.95, 0.95, 1.0), "pitch": 0.95, "persist": ""},
	&"push":    {"style": "slide",   "tint": Color(0.85, 0.9, 1.0),  "pitch": 1.05, "persist": ""},
	&"spin":    {"style": "spin",    "tint": Color(1.0, 0.9, 1.0),   "pitch": 1.3,  "persist": ""},
	&"light":   {"style": "hop",     "tint": Color(1.2, 1.0, 0.5),   "pitch": 1.2,  "persist": "toggle:flame"},
	&"stir":    {"style": "spin",    "tint": Color(1.0, 0.95, 0.8),  "pitch": 1.0,  "persist": ""},
	&"warm":    {"style": "pulse",   "tint": Color(1.2, 0.85, 0.7),  "pitch": 0.85, "persist": ""},
	&"dim":     {"style": "fade",    "tint": Color(0.6, 0.6, 0.7),   "pitch": 0.7,  "persist": "toggle:flame"},
	&"tickle":  {"style": "shake",   "tint": Color(1.0, 1.0, 0.7),   "pitch": 1.4,  "persist": ""},
	&"thump":   {"style": "squish",  "tint": Color(0.9, 0.9, 0.9),   "pitch": 0.65, "persist": ""},
	&"knock":   {"style": "shake",   "tint": Color(1.0, 1.0, 1.0),   "pitch": 1.0,  "persist": ""},
	&"creak":   {"style": "tilt",    "tint": Color(0.9, 0.85, 0.7),  "pitch": 0.8,  "persist": ""},
	&"shine":   {"style": "pulse",   "tint": Color(1.3, 1.3, 0.9),   "pitch": 1.2,  "persist": "overlay:sparkle"},
	&"lock":    {"style": "squish",  "tint": Color(0.8, 0.8, 0.9),   "pitch": 0.9,  "persist": "toggle:locked"},
	&"draw":    {"style": "stretch", "tint": Color(0.7, 0.9, 1.1),   "pitch": 1.05, "persist": "overlay:bucket"},
	&"listen":  {"style": "pulse",   "tint": Color(0.95, 0.95, 1.0), "pitch": 1.0,  "persist": ""},
	&"toss":    {"style": "hop",     "tint": Color(0.85, 0.95, 1.0), "pitch": 1.2,  "persist": ""},
	&"rustle":  {"style": "shake",   "tint": Color(0.8, 1.0, 0.8),   "pitch": 1.1,  "persist": ""},
	&"pick":    {"style": "hop",     "tint": Color(1.0, 0.9, 1.0),   "pitch": 1.2,  "persist": "overlay:flower"},
	&"smell":   {"style": "pulse",   "tint": Color(1.0, 0.9, 1.0),   "pitch": 1.3,  "persist": ""},
	&"plant":   {"style": "stretch", "tint": Color(0.8, 1.0, 0.8),   "pitch": 0.95, "persist": "overlay:sprout"},
	&"prune":   {"style": "shake",   "tint": Color(0.7, 1.0, 0.7),   "pitch": 1.0,  "persist": ""},
	&"water":   {"style": "pulse",   "tint": Color(0.8, 0.9, 1.2),   "pitch": 1.0,  "persist": "overlay:drop"},
	&"read":    {"style": "tilt",    "tint": Color(1.0, 1.0, 0.9),   "pitch": 1.05, "persist": ""},
	&"tap":     {"style": "squish",  "tint": Color(1.0, 1.0, 1.0),   "pitch": 1.0,  "persist": ""},
	&"hang":    {"style": "slide",   "tint": Color(0.9, 0.9, 1.0),   "pitch": 0.9,  "persist": ""},
	&"hop":     {"style": "hop",     "tint": Color(1.0, 1.0, 0.7),   "pitch": 1.15, "persist": ""},
	&"climb":   {"style": "slide",   "tint": Color(0.9, 1.0, 0.9),   "pitch": 1.1,  "persist": ""},
	&"shake":   {"style": "shake",   "tint": Color(0.95, 1.0, 0.85), "pitch": 1.0,  "persist": ""},
	&"nap":     {"style": "fade",    "tint": Color(0.85, 0.85, 1.0), "pitch": 0.7,  "persist": ""},
	&"lean":    {"style": "tilt",    "tint": Color(0.95, 0.95, 1.0), "pitch": 0.85, "persist": ""},
	&"fluff":   {"style": "stretch", "tint": Color(1.0, 0.9, 1.0),   "pitch": 1.15, "persist": ""},
	&"straighten": {"style": "slide", "tint": Color(0.95, 1.0, 0.95), "pitch": 1.0, "persist": ""},
	&"wave":    {"style": "tilt",    "tint": Color(1.0, 1.0, 0.8),   "pitch": 1.3,  "persist": ""},
	&"fill":    {"style": "stretch", "tint": Color(0.8, 0.9, 1.2),   "pitch": 0.95, "persist": "toggle:full"},
	&"pour":    {"style": "tilt",    "tint": Color(0.7, 0.85, 1.1),  "pitch": 1.1,  "persist": "toggle:full"},
	&"step":    {"style": "squish",  "tint": Color(0.9, 1.0, 0.9),   "pitch": 0.9,  "persist": ""},
}

var _verb_cursor: int = 0
var _tap_count: int = 0
var _idle_tween: Tween
var _active_tween: Tween
var _state_toggles: Dictionary = {}
var _overlay_nodes: Dictionary = {}


func _ready() -> void:
	if verbs.size() < 3:
		push_error("Interactable %s requires >= 3 verbs, has %d. See docs/design/pillars/every-object-three-verbs.md" % [object_id, verbs.size()])
	input_event.connect(_on_input_event)
	tree_exiting.connect(_on_tree_exiting)
	if pulse_when_idle:
		_start_pulse()


func _on_tree_exiting() -> void:
	if _idle_tween and _idle_tween.is_valid():
		_idle_tween.kill()
	if _active_tween and _active_tween.is_valid():
		_active_tween.kill()


func _on_input_event(viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	var consumed := false
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_cycle_verb(self)
		consumed = true
	elif event is InputEventScreenTouch and event.pressed:
		_cycle_verb(self)
		consumed = true
	if consumed and viewport is Viewport:
		(viewport as Viewport).set_input_as_handled()


func _cycle_verb(_actor: Node) -> void:
	if verbs.is_empty():
		return
	var verb := verbs[_verb_cursor]
	var was_first_tap := _tap_count == 0
	_tap_count += 1
	_verb_cursor = (_verb_cursor + 1) % verbs.size()
	Save.mark_interacted(String(object_id))
	print("[Interactable] %s → verb=%s" % [String(object_id), String(verb)])

	var style: Dictionary = _VERB_STYLES.get(verb, {
		"style": "squish", "tint": Color.WHITE, "pitch": 1.0, "persist": ""
	})

	Audio.play_interact_pitched(style.get("pitch", 1.0))
	_play_animation(style.get("style", "squish"))
	_flash_tint(style.get("tint", Color.WHITE))
	_apply_persist(style.get("persist", ""), verb)

	if show_progress:
		_update_progress_pips(was_first_tap)

	interacted.emit(verb, self)


func _update_progress_pips(pulse_for_attention: bool) -> void:
	var parent := get_parent() as Node2D
	if parent == null:
		return
	var existing := parent.get_node_or_null("_progress_pips")
	if existing:
		existing.queue_free()
	var pips := _PipStrip.new()
	pips.name = "_progress_pips"
	pips.total = verbs.size()
	pips.filled = min(_tap_count, verbs.size())
	pips.position = Vector2(0, -6)
	pips.z_index = 10
	parent.add_child(pips)
	if pulse_for_attention:
		var tw := create_tween()
		tw.tween_property(pips, "modulate:a", 1.0, 0.3)
		tw.tween_property(pips, "modulate:a", 0.4, 0.3)
		tw.tween_property(pips, "modulate:a", 1.0, 0.3)


func _play_animation(style: String) -> void:
	if _active_tween:
		_active_tween.kill()
	if _idle_tween:
		_idle_tween.kill()
	var target := get_parent() as Node2D
	if target == null:
		return
	var base_scale := Vector2(4, 4)
	var base_rot := 0.0
	var base_pos := target.position
	var dur := 0.15 * A11y.motion_scale()
	_active_tween = create_tween()
	match style:
		"squish":
			_active_tween.tween_property(target, "scale", base_scale * Vector2(1.25, 0.8), dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(target, "scale", base_scale, dur * 1.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"stretch":
			_active_tween.tween_property(target, "scale", base_scale * Vector2(0.85, 1.2), dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(target, "scale", base_scale, dur * 1.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		"hop":
			_active_tween.tween_property(target, "position", base_pos - Vector2(0, 24), dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(target, "position", base_pos, dur).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		"shake":
			_active_tween.set_parallel(false)
			for i in 4:
				var off := 6.0 if i % 2 == 0 else -6.0
				_active_tween.tween_property(target, "position", base_pos + Vector2(off, 0), 0.04 * A11y.motion_scale())
			_active_tween.tween_property(target, "position", base_pos, 0.05 * A11y.motion_scale())
		"spin":
			_active_tween.tween_property(target, "rotation", base_rot + TAU, 0.5 * A11y.motion_scale()).set_trans(Tween.TRANS_CUBIC)
			_active_tween.tween_property(target, "rotation", base_rot, 0.0)
		"pulse":
			_active_tween.tween_property(target, "scale", base_scale * 1.3, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(target, "scale", base_scale, dur * 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		"tilt":
			_active_tween.tween_property(target, "rotation", base_rot + 0.25, dur).set_trans(Tween.TRANS_BACK)
			_active_tween.tween_property(target, "rotation", base_rot, dur * 1.2).set_trans(Tween.TRANS_ELASTIC)
		"slide":
			_active_tween.tween_property(target, "position", base_pos + Vector2(16, 0), dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			_active_tween.tween_property(target, "position", base_pos, dur * 1.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		"fade":
			_active_tween.tween_property(target, "modulate:a", 0.2, dur).set_trans(Tween.TRANS_SINE)
			_active_tween.tween_property(target, "modulate:a", 1.0, dur * 1.5).set_trans(Tween.TRANS_SINE)
		_:
			_active_tween.tween_property(target, "scale", base_scale * 1.15, dur)
			_active_tween.tween_property(target, "scale", base_scale, dur)
	_active_tween.finished.connect(_start_pulse)


func _flash_tint(tint: Color) -> void:
	var sprite := _find_sprite()
	if sprite == null:
		return
	sprite.modulate = tint
	var back_tween := create_tween()
	back_tween.tween_property(sprite, "modulate", Color.WHITE, 0.35 * A11y.motion_scale()).set_trans(Tween.TRANS_SINE)


func _apply_persist(persist: String, _verb: StringName) -> void:
	if persist == "":
		return
	var parts := persist.split(":", false, 1)
	var kind: String = parts[0]
	var key: String = parts[1] if parts.size() > 1 else ""
	if kind == "toggle":
		var was: bool = _state_toggles.get(key, false)
		_state_toggles[key] = not was
		_render_toggle(key, not was)
	elif kind == "overlay":
		_show_overlay(key)


func _render_toggle(key: String, active: bool) -> void:
	var parent := get_parent() as Node2D
	if parent == null:
		return
	var node_name := "_toggle_" + key
	var existing := parent.get_node_or_null(node_name)
	if active and existing == null:
		var badge := _make_badge(key, active)
		badge.name = node_name
		parent.add_child(badge)
	elif not active and existing != null:
		existing.queue_free()


func _show_overlay(key: String) -> void:
	var parent := get_parent() as Node2D
	if parent == null:
		return
	var node_name := "_overlay_" + key
	if parent.get_node_or_null(node_name) != null:
		return
	var badge := _make_badge(key, true)
	badge.name = node_name
	parent.add_child(badge)
	var tw := create_tween()
	tw.tween_property(badge, "modulate:a", 0.0, 1.6 * A11y.motion_scale()).set_delay(0.4)
	tw.tween_callback(badge.queue_free)


func _make_badge(key: String, _active: bool) -> Node2D:
	var root := Node2D.new()
	root.position = Vector2(2, -6)
	root.z_index = 10
	var color: Color
	var radius: float
	match key:
		"flame":   color = Color(1.0, 0.5, 0.0); radius = 2.0
		"open":    color = Color(0.4, 0.8, 1.0); radius = 2.0
		"locked":  color = Color(0.7, 0.3, 0.7); radius = 1.5
		"heart":   color = Color(1.0, 0.4, 0.6); radius = 2.0
		"plate":   color = Color(1.0, 1.0, 1.0); radius = 1.8
		"sparkle": color = Color(1.0, 1.0, 0.5); radius = 1.6
		"bucket":  color = Color(0.5, 0.7, 1.0); radius = 2.0
		"flower":  color = Color(1.0, 0.7, 0.9); radius = 1.6
		"sprout":  color = Color(0.4, 0.9, 0.4); radius = 1.8
		"drop":    color = Color(0.5, 0.8, 1.0); radius = 1.6
		_:         color = Color(1.0, 1.0, 1.0); radius = 1.6
	var dot := _CirclePainter.new()
	dot.radius = radius
	dot.color = color
	root.add_child(dot)
	return root


func _find_sprite() -> CanvasItem:
	var parent := get_parent()
	if parent == null:
		return null
	for child in parent.get_children():
		if child is Sprite2D:
			return child
	return null


func _start_pulse() -> void:
	if not pulse_when_idle:
		return
	var target := get_parent() as Node2D
	if target == null:
		return
	if _idle_tween:
		_idle_tween.kill()
	_idle_tween = create_tween().set_loops()
	var dur := 1.6 * A11y.motion_scale()
	_idle_tween.tween_property(target, "modulate:a", 0.92, dur).set_trans(Tween.TRANS_SINE)
	_idle_tween.tween_property(target, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE)


class _CirclePainter extends Node2D:
	var radius: float = 2.0
	var color: Color = Color.WHITE
	func _draw() -> void:
		draw_circle(Vector2.ZERO, radius, color)


class _PipStrip extends Node2D:
	var total: int = 3
	var filled: int = 0
	var pip_radius: float = 1.4
	var pip_gap: float = 3.5
	func _draw() -> void:
		var width := (total - 1) * pip_gap
		var start_x := -width * 0.5
		for i in total:
			var x := start_x + i * pip_gap
			var is_filled := i < filled
			var color := Color(1.0, 0.85, 0.2) if is_filled else Color(1.0, 1.0, 1.0, 0.4)
			draw_circle(Vector2(x, 0), pip_radius, color)
			draw_arc(Vector2(x, 0), pip_radius + 0.3, 0, TAU, 12, Color(0.1, 0.1, 0.1, 0.6), 0.3, true)

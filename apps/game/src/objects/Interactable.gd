class_name Interactable
extends Area2D

signal interacted(verb: StringName, actor: Node)

@export var object_id: StringName = &""
@export var verbs: Array[StringName] = []
@export var pulse_when_idle: bool = true

var _verb_cursor: int = 0
var _idle_tween: Tween


func _ready() -> void:
	if verbs.size() < 3:
		push_error("Interactable %s requires >= 3 verbs, has %d. See docs/design/pillars/every-object-three-verbs.md" % [object_id, verbs.size()])
	input_event.connect(_on_input_event)
	if pulse_when_idle:
		_start_pulse()


func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_cycle_verb(get_parent())
	elif event is InputEventScreenTouch and event.pressed:
		_cycle_verb(get_parent())


func _cycle_verb(actor: Node) -> void:
	if verbs.is_empty():
		return
	var verb := verbs[_verb_cursor]
	_verb_cursor = (_verb_cursor + 1) % verbs.size()
	Save.mark_interacted(String(object_id))
	Audio.play_interact()
	_bounce()
	interacted.emit(verb, actor)


func _bounce() -> void:
	if _idle_tween:
		_idle_tween.kill()
	var target := get_parent() as Node2D
	if target == null:
		return
	var base := target.scale
	var tw := create_tween()
	var dur := 0.12 * A11y.motion_scale()
	tw.tween_property(target, "scale", base * 1.15, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(target, "scale", base, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.finished.connect(_start_pulse)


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
	_idle_tween.tween_property(target, "modulate:a", 0.9, dur).set_trans(Tween.TRANS_SINE)
	_idle_tween.tween_property(target, "modulate:a", 1.0, dur).set_trans(Tween.TRANS_SINE)

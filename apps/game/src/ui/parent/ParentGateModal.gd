extends CanvasLayer

signal passed
signal dismissed

const _ParentGate: Script = preload("res://src/systems/parent-gate/ParentGate.gd")

@onready var _root: Control = $Overlay
@onready var _card: Panel = $Overlay/Card
@onready var _digit_a: Label = $Overlay/Card/Challenge/DigitA
@onready var _op_glyph: Label = $Overlay/Card/Challenge/OpGlyph
@onready var _digit_b: Label = $Overlay/Card/Challenge/DigitB
@onready var _equals: Label = $Overlay/Card/Challenge/Equals
@onready var _choices: HBoxContainer = $Overlay/Card/Choices
@onready var _dismiss_btn: Button = $Overlay/Card/Dismiss

var _challenge: Dictionary = {}
var _locked_until_ms: int = 0


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_dismiss_btn.pressed.connect(_on_dismiss)
	_root.gui_input.connect(_on_root_input)
	_regenerate_challenge()


func _on_root_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		get_viewport().set_input_as_handled()


func _regenerate_challenge() -> void:
	_challenge = _ParentGate.new_challenge()
	_digit_a.text = str(_challenge.a)
	_op_glyph.text = String(_challenge.op_glyph)
	_digit_b.text = str(_challenge.b)
	_equals.text = "="
	var correct: int = _challenge.answer
	var choices: Array[int] = _ParentGate.answer_choices(correct)
	for c in _choices.get_children():
		c.queue_free()
	for v in choices:
		var btn := Button.new()
		btn.text = str(v)
		btn.custom_minimum_size = Vector2(96, 96)
		btn.add_theme_font_size_override("font_size", 40)
		var captured: int = v
		btn.pressed.connect(func() -> void: _on_choice_picked(captured, btn))
		_choices.add_child(btn)


func _on_choice_picked(value: int, btn: Button) -> void:
	if Time.get_ticks_msec() < _locked_until_ms:
		return
	if value == int(_challenge.answer):
		_card.modulate = Color(0.6, 1.0, 0.6)
		await get_tree().create_timer(0.25).timeout
		passed.emit()
		queue_free()
		return
	_locked_until_ms = Time.get_ticks_msec() + int(_ParentGate.COOLDOWN_AFTER_WRONG_SEC * 1000.0)
	var tw := create_tween()
	var base := btn.position
	for i in 4:
		var off := 8.0 if i % 2 == 0 else -8.0
		tw.tween_property(btn, "position", base + Vector2(off, 0), 0.04)
	tw.tween_property(btn, "position", base, 0.05)
	await tw.finished
	await get_tree().create_timer(_ParentGate.COOLDOWN_AFTER_WRONG_SEC - 0.2).timeout
	_regenerate_challenge()


func _on_dismiss() -> void:
	dismissed.emit()
	queue_free()

extends CanvasLayer

const _ParentGate: Script = preload("res://src/systems/parent-gate/ParentGate.gd")
const _GateModal: PackedScene = preload("res://src/ui/parent/ParentGateModal.tscn")
const _Settings: PackedScene = preload("res://src/ui/parent/SettingsPanel.tscn")

@onready var _gear: TextureButton = $Root/Gear
@onready var _ring: Node2D = $Root/Gear/ProgressRing

var _pressing: bool = false
var _press_start_ms: int = 0
var _modal_open: bool = false


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	_gear.button_down.connect(_on_press_start)
	_gear.button_up.connect(_on_press_end)
	_gear.mouse_exited.connect(_on_press_end)
	set_process(true)
	_check_cli_unlock()


func _process(_delta: float) -> void:
	if _pressing:
		var elapsed: float = (Time.get_ticks_msec() - _press_start_ms) / 1000.0
		var ratio: float = clamp(elapsed / _ParentGate.LONG_PRESS_SECONDS, 0.0, 1.0)
		_ring.set_progress(ratio)
		if ratio >= 1.0:
			_pressing = false
			_ring.set_progress(0.0)
			_open_gate()
	else:
		_ring.set_progress(0.0)


func _on_press_start() -> void:
	if _modal_open:
		return
	_pressing = true
	_press_start_ms = Time.get_ticks_msec()


func _on_press_end() -> void:
	_pressing = false


func _open_gate() -> void:
	if _modal_open:
		return
	_modal_open = true
	var gate: CanvasLayer = _GateModal.instantiate()
	gate.passed.connect(_on_gate_passed)
	gate.dismissed.connect(_on_gate_dismissed)
	get_tree().root.add_child(gate)


func _on_gate_passed() -> void:
	var panel: CanvasLayer = _Settings.instantiate()
	panel.closed.connect(func() -> void: _modal_open = false)
	get_tree().root.add_child(panel)


func _on_gate_dismissed() -> void:
	_modal_open = false


func _check_cli_unlock() -> void:
	var args := OS.get_cmdline_args()
	var user_args := OS.get_cmdline_user_args()
	if args.has("--parent-gate-open") or user_args.has("--parent-gate-open"):
		if not OS.has_feature("release"):
			call_deferred("_open_gate")
			call_deferred("_on_gate_passed")

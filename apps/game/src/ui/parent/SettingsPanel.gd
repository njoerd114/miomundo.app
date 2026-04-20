extends CanvasLayer

signal closed

@onready var _close_btn: Button = $Overlay/Panel/Close
@onready var _motion_btn: Button = $Overlay/Panel/Rows/ReducedMotion/Toggle
@onready var _contrast_btn: Button = $Overlay/Panel/Rows/HighContrast/Toggle
@onready var _mute_btn: Button = $Overlay/Panel/Rows/Muted/Toggle
@onready var _about_btn: Button = $Overlay/Panel/Rows/About/Go
@onready var _exit_btn: Button = $Overlay/Panel/Rows/Exit/Go


func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_close_btn.pressed.connect(_close)
	_motion_btn.pressed.connect(func() -> void: Settings.reduced_motion = not Settings.reduced_motion)
	_contrast_btn.pressed.connect(func() -> void: Settings.high_contrast = not Settings.high_contrast)
	_mute_btn.pressed.connect(func() -> void: Settings.muted = not Settings.muted)
	_about_btn.pressed.connect(_on_about)
	_exit_btn.pressed.connect(_on_exit_to_start)
	Settings.changed.connect(_refresh)
	_refresh(&"")


func _refresh(_key: StringName) -> void:
	_motion_btn.text = "ON" if Settings.reduced_motion else "OFF"
	_contrast_btn.text = "ON" if Settings.high_contrast else "OFF"
	_mute_btn.text = "MUTED" if Settings.muted else "ON"


func _on_about() -> void:
	OS.shell_open("https://miomundo.app/about")


func _on_exit_to_start() -> void:
	Save.set_last_scene("map")
	Save.save_async()
	_close()
	World.go_map()


func _close() -> void:
	closed.emit()
	queue_free()

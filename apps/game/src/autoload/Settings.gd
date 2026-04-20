extends Node

signal changed(key: StringName)

const PATH := "user://settings.json"

var reduced_motion: bool = false:
	set(v):
		if v == reduced_motion:
			return
		reduced_motion = v
		A11y.reduced_motion = v
		_mark_dirty(&"reduced_motion")

var high_contrast: bool = false:
	set(v):
		if v == high_contrast:
			return
		high_contrast = v
		A11y.high_contrast = v
		_mark_dirty(&"high_contrast")

var muted: bool = false:
	set(v):
		if v == muted:
			return
		muted = v
		AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), v)
		_mark_dirty(&"muted")

var _loaded: bool = false
var _dirty: bool = false


func _ready() -> void:
	load_from_disk()


func load_from_disk() -> void:
	if not FileAccess.file_exists(PATH):
		_loaded = true
		return
	var f := FileAccess.open(PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) == TYPE_DICTIONARY:
		var d: Dictionary = parsed
		reduced_motion = bool(d.get("reduced_motion", false))
		high_contrast = bool(d.get("high_contrast", false))
		muted = bool(d.get("muted", false))
	_loaded = true
	_dirty = false


func save_to_disk() -> void:
	var data: Dictionary = {
		"version": 1,
		"reduced_motion": reduced_motion,
		"high_contrast": high_contrast,
		"muted": muted,
	}
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Settings: cannot open %s" % PATH)
		return
	f.store_string(JSON.stringify(data))
	_dirty = false


func _mark_dirty(key: StringName) -> void:
	_dirty = true
	changed.emit(key)
	call_deferred("save_to_disk")

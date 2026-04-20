extends Node

const MioSaveFormatScript: Script = preload("res://src/systems/save/MioSaveFormat.gd")
const SAVE_PATH := "user://world.mio"
const LEGACY_JSON_PATH := "user://world.save.json"

var data: Dictionary = {
	"last_scene": "map",
	"interacted_objects": [],
}
var _created_utc: int = 0


func _ready() -> void:
	load_from_disk()


func mark_interacted(object_id: String) -> void:
	if not data.interacted_objects.has(object_id):
		data.interacted_objects.append(object_id)


func set_last_scene(scene_key: String) -> void:
	data.last_scene = scene_key


func save_async() -> void:
	call_deferred("_save_now")


func _save_now() -> void:
	var err: int = MioSaveFormatScript.write(SAVE_PATH, data, {}, 1, _created_utc)
	if err != 0:
		push_warning("Save: write failed, code=%d path=%s" % [err, SAVE_PATH])


func load_from_disk() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var r: Dictionary = MioSaveFormatScript.read(SAVE_PATH)
		if r.get("ok", false):
			data = r.get("world", data)
			_created_utc = r.get("created_utc", 0)
		else:
			push_warning("Save: load failed, error code=%d" % r.get("error", -1))
		return
	if FileAccess.file_exists(LEGACY_JSON_PATH):
		var f := FileAccess.open(LEGACY_JSON_PATH, FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			if typeof(parsed) == TYPE_DICTIONARY:
				var d: Dictionary = parsed
				d.erase("version")
				data = d

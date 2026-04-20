extends Node

const SAVE_PATH := "user://world.save.json"

var data: Dictionary = {
	"version": 1,
	"last_scene": "map",
	"interacted_objects": [],
}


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
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_warning("Save: cannot open %s" % SAVE_PATH)
		return
	f.store_string(JSON.stringify(data))


func load_from_disk() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var text := f.get_as_text()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		data = parsed

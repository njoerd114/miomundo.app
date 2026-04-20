extends Node

signal scene_changed(scene_key: String)

const SCENE_MAP := "res://src/ui/map/WorldMap.tscn"
const SCENE_CASA := "res://src/rooms/casa/Casa.tscn"
const SCENE_CASA_BEDROOM := "res://src/rooms/casa/CasaBedroom.tscn"
const SCENE_PUEBLO := "res://src/rooms/pueblo/Pueblo.tscn"

var current_scene_key: String = ""


func go_map() -> void:
	_change("map", SCENE_MAP)


func go_casa() -> void:
	_change("casa", SCENE_CASA)


func go_casa_bedroom() -> void:
	_change("casa_bedroom", SCENE_CASA_BEDROOM)


func go_pueblo() -> void:
	_change("pueblo", SCENE_PUEBLO)


func _change(key: String, path: String) -> void:
	current_scene_key = key
	Save.set_last_scene(key)
	Save.save_async()
	Audio.play_enter()
	Audio.play_bed(Audio.bed_for_scene(key))
	scene_changed.emit(key)
	print("[World] change → %s (%s)" % [key, path])
	get_tree().change_scene_to_file(path)


func go_scene_key(key: String) -> void:
	match key:
		"map": go_map()
		"casa": go_casa()
		"casa_bedroom": go_casa_bedroom()
		"pueblo": go_pueblo()

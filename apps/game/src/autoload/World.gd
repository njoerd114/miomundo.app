extends Node

signal scene_changed(scene_key: String)

const SCENE_MAP := "res://src/ui/map/WorldMap.tscn"
const SCENE_CASA := "res://src/rooms/casa/Casa.tscn"
const SCENE_CASA_BEDROOM := "res://src/rooms/casa/CasaBedroom.tscn"
const SCENE_PUEBLO := "res://src/rooms/pueblo/Pueblo.tscn"
const SCENE_GRANJA := "res://src/rooms/granja/Granja.tscn"
const _HUD_SCENE: PackedScene = preload("res://src/ui/hud/ParentGateHud.tscn")

var current_scene_key: String = ""
var _hud: CanvasLayer


func _ready() -> void:
	scene_changed.connect(_on_scene_changed)


func _ensure_hud() -> void:
	if _hud and is_instance_valid(_hud):
		return
	_hud = _HUD_SCENE.instantiate()
	get_tree().root.add_child.call_deferred(_hud)


func _on_scene_changed(key: String) -> void:
	if key == "map" or key == "casa" or key == "casa_bedroom" or key == "pueblo" or key == "granja":
		_ensure_hud()


func go_map() -> void:
	_change("map", SCENE_MAP)


func go_casa() -> void:
	_change("casa", SCENE_CASA)


func go_casa_bedroom() -> void:
	_change("casa_bedroom", SCENE_CASA_BEDROOM)


func go_pueblo() -> void:
	_change("pueblo", SCENE_PUEBLO)


func go_granja() -> void:
	_change("granja", SCENE_GRANJA)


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
		"granja": go_granja()

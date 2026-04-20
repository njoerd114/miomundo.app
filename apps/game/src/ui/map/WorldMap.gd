extends Node2D

const TILE_DIR := "res://assets/imported/tiles/town/"
const TILE := 16
const SCALE_F := 4

const MAP_COLS := 15
const MAP_ROWS := 9

static var _tile_cache: Dictionary = {}

var _map_grid: Array[int] = [
	0, 0, 0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 4, 0, 0,
	0, 4, 0, 0, 0, 0, 77, 78, 79, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 88, 89, 90, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 5, 0, 0, 0, 0, 0, 0, 43, 43, 43, 0,
	0, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 43, 43, 43, 0,
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 43, 43, 43, 0,
	0, 0, 0, 0, 0, 0, 0, 2, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 93, 17, 0, 0, 0, 4, 0, 0, 0, 4, 0, 0, 0,
	0, 0, 106, 17, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
]


func _ready() -> void:
	Audio.play_bed(Audio.bed_for_scene("map"))
	_build_tiles()
	_wire_hotspots()


func _build_tiles() -> void:
	var container := $Tiles as Node2D
	for r in MAP_ROWS:
		for c in MAP_COLS:
			var idx: int = _map_grid[r * MAP_COLS + c]
			var tex := _tile_for(idx)
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.position = Vector2(c * TILE * SCALE_F, r * TILE * SCALE_F)
			s.scale = Vector2(SCALE_F, SCALE_F)
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			container.add_child(s)


func _tile_for(idx: int) -> Texture2D:
	if _tile_cache.has(idx):
		return _tile_cache[idx]
	var path := "%stile_%04d.png" % [TILE_DIR, idx]
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("WorldMap: missing tile %s" % path)
	_tile_cache[idx] = tex
	return tex


func _wire_hotspots() -> void:
	var casa := $Hotspots/Casa as Area2D
	var pueblo := $Hotspots/Pueblo as Area2D
	var granja := $Hotspots/Granja as Area2D
	var house_col := 7
	var house_row := 2
	casa.position = Vector2((house_col + 0.5) * TILE * SCALE_F, (house_row + 0.5) * TILE * SCALE_F)
	var plaza_col := 12
	var plaza_row := 4
	pueblo.position = Vector2((plaza_col + 0.5) * TILE * SCALE_F, (plaza_row + 0.5) * TILE * SCALE_F)
	var granja_col := 2
	var granja_row := 7
	granja.position = Vector2((granja_col + 0.5) * TILE * SCALE_F, (granja_row + 0.5) * TILE * SCALE_F)
	casa.input_event.connect(_on_casa_input)
	pueblo.input_event.connect(_on_pueblo_input)
	granja.input_event.connect(_on_granja_input)


func _on_casa_input(_vp: Node, event: InputEvent, _s: int) -> void:
	if _is_tap(event):
		Audio.play_click()
		World.go_casa()


func _on_pueblo_input(_vp: Node, event: InputEvent, _s: int) -> void:
	if _is_tap(event):
		Audio.play_click()
		World.go_pueblo()


func _on_granja_input(_vp: Node, event: InputEvent, _s: int) -> void:
	if _is_tap(event):
		Audio.play_click()
		World.go_granja()


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return true
	if event is InputEventScreenTouch and event.pressed:
		return true
	return false

class_name Room
extends Node2D

@export var tile_dir: String = "res://assets/imported/tiles/dungeon/"
@export var floor_tile: int = 0
@export var wall_tile_top: int = 1
@export var wall_tile_side: int = 13
@export var room_cols: int = 15
@export var room_rows: int = 9
@export var scene_key: StringName = &""
@export var kid_spawn_cell: Vector2i = Vector2i(2, 4)

const TILE := 16
const SCALE_F := 4

var _tile_cache: Dictionary = {}


func _ready() -> void:
	_build_floor()
	_build_walls()
	_spawn_kid()
	_wire_exit()
	_connect_interactables()


func _build_floor() -> void:
	var container := $Floor as Node2D
	for r in room_rows:
		for c in room_cols:
			var tex := _tile_for(floor_tile)
			if tex == null:
				continue
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.position = Vector2(c * TILE * SCALE_F, r * TILE * SCALE_F)
			s.scale = Vector2(SCALE_F, SCALE_F)
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			container.add_child(s)


func _build_walls() -> void:
	var container := $Walls as Node2D
	for c in room_cols:
		_place_tile(container, wall_tile_top, c, 0)
		_place_tile(container, wall_tile_top, c, room_rows - 1)
	for r in room_rows:
		_place_tile(container, wall_tile_side, 0, r)
		_place_tile(container, wall_tile_side, room_cols - 1, r)


func _place_tile(container: Node, idx: int, c: int, r: int) -> void:
	var tex := _tile_for(idx)
	if tex == null:
		return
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
	var path := "%stile_%04d.png" % [tile_dir, idx]
	var tex: Texture2D = load(path)
	if tex == null:
		push_warning("Room(%s): missing tile %s" % [scene_key, path])
	_tile_cache[idx] = tex
	return tex


func _spawn_kid() -> void:
	var kid := $Kid as Kid
	if kid:
		kid.global_position = Vector2((kid_spawn_cell.x + 0.5) * TILE * SCALE_F, (kid_spawn_cell.y + 0.5) * TILE * SCALE_F)


func _wire_exit() -> void:
	var exit := $ExitToMap as Area2D
	if exit:
		exit.input_event.connect(_on_exit_input)


func _on_exit_input(_vp: Node, event: InputEvent, _s: int) -> void:
	if _is_tap(event):
		Audio.play_click()
		World.go_map()


func _is_tap(event: InputEvent) -> bool:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		return true
	if event is InputEventScreenTouch and event.pressed:
		return true
	return false


func _connect_interactables() -> void:
	var items := $Interactables as Node2D
	if items == null:
		return
	for child in items.get_children():
		if child is Node2D:
			var area: Area2D = null
			for sub in child.get_children():
				if sub is Interactable:
					area = sub as Area2D
					break
			if area and area is Interactable:
				(area as Interactable).interacted.connect(_on_object_interacted)


func _on_object_interacted(verb: StringName, actor: Node) -> void:
	var interactable := actor as Interactable
	if interactable == null:
		return
	_handle_transition(interactable, verb)


const _DOOR_OPEN_VERB := &"creak"


var _transition_in_progress: bool = false


func _handle_transition(interactable: Interactable, verb: StringName) -> void:
	if _transition_in_progress:
		return
	var object_id := interactable.object_id
	var is_door := object_id == &"casa.door.inner" or object_id == &"casa_bedroom.door.out"
	if not is_door:
		return
	if verb != _DOOR_OPEN_VERB:
		return
	_transition_in_progress = true
	interactable.input_pickable = false
	_swing_door_then_transition(interactable, object_id)


func _swing_door_then_transition(interactable: Interactable, object_id: StringName) -> void:
	var door_node := interactable.get_parent() as Node2D
	if door_node == null:
		_go_through_door(object_id)
		return
	var tw := create_tween().set_parallel(true)
	var dur := 0.35 * A11y.motion_scale()
	tw.tween_property(door_node, "rotation", -1.1, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(door_node, "modulate:a", 0.0, dur).set_trans(Tween.TRANS_SINE)
	tw.chain().tween_callback(func() -> void: _go_through_door(object_id))


func _go_through_door(object_id: StringName) -> void:
	match object_id:
		&"casa.door.inner":
			World.go_casa_bedroom()
		&"casa_bedroom.door.out":
			World.go_casa()


func _unhandled_input(event: InputEvent) -> void:
	if not _is_tap(event):
		return
	var kid := $Kid as Kid
	if kid == null:
		return
	var world := get_global_mouse_position()
	if event is InputEventScreenTouch:
		var screen_pos: Vector2 = (event as InputEventScreenTouch).position
		world = get_viewport().get_canvas_transform().affine_inverse() * screen_pos
	if _is_point_in_room(world):
		kid.walk_to(world)


func _is_point_in_room(world: Vector2) -> bool:
	var margin := 1
	var x_min := (margin) * TILE * SCALE_F
	var y_min := (margin) * TILE * SCALE_F
	var x_max := (room_cols - margin) * TILE * SCALE_F
	var y_max := (room_rows - margin) * TILE * SCALE_F
	return world.x >= x_min and world.x < x_max and world.y >= y_min and world.y < y_max

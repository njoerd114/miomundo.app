extends Node


func _ready() -> void:
	print("[play] interaction probe start")
	World.call_deferred("go_map")
	var deadline := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < deadline:
		var cur: Node = get_tree().current_scene
		if cur and cur.name == "WorldMap":
			break
		await get_tree().process_frame

	var map_scene := get_tree().current_scene
	if map_scene and map_scene.name == "WorldMap":
		var casa_hotspot: Area2D = map_scene.get_node_or_null("Hotspots/Casa")
		if casa_hotspot:
			print("[play] TAP map hotspot 'Casa' via real input (regression guard for ColorRect-blocks-Area2D bug)")
			_simulate_mouse_click_on(casa_hotspot)
			await get_tree().create_timer(0.6).timeout
			var now_scene: Node = get_tree().current_scene
			var now_name: String = now_scene.name if now_scene else "<null>"
			if now_name != "Casa":
				push_error("[play] MAP HOTSPOT FAILED: tap on Casa hotspot did not reach Casa scene (current=%s). Likely Control node blocking Area2D input." % now_name)
				get_tree().quit(4)
				return
			print("[play]   ✓ map hotspot reached Casa via real click")

			World.go_map()
			await get_tree().create_timer(0.5).timeout
			var map2: Node = get_tree().current_scene
			var granja_hotspot: Area2D = map2.get_node_or_null("Hotspots/Granja") if map2 else null
			if granja_hotspot:
				print("[play] TAP map hotspot 'Granja' via real input")
				_simulate_mouse_click_on(granja_hotspot)
				await get_tree().create_timer(0.6).timeout
				var arrived: Node = get_tree().current_scene
				var arr_name: String = arrived.name if arrived else "<null>"
				if arr_name != "Granja":
					push_error("[play] Granja hotspot did not reach Granja (current=%s)" % arr_name)
					get_tree().quit(24)
					return
				print("[play]   ✓ Granja hotspot reached Granja via real click")
				World.go_casa()
				await get_tree().create_timer(0.5).timeout
		else:
			push_error("[play] map has no Casa hotspot")
			get_tree().quit(5)
			return
	else:
		push_error("[play] timed out waiting for WorldMap scene")
		get_tree().quit(6)
		return

	await RenderingServer.frame_post_draw

	var casa := get_tree().current_scene
	_snap_for_diff("casa-before", casa)

	var stove := casa.get_node_or_null("Interactables/Stove/Area") as Interactable
	if stove:
		print("[play] TAP stove verb 1/3 (light) — expect flame badge appears")
		_simulate_mouse_click_on(stove)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("casa-after-light", casa)
		print("[play]   persist state = %s" % str(stove._state_toggles))

		print("[play] TAP stove verb 2/3 (stir) — expect spin animation, no new badge")
		_simulate_mouse_click_on(stove)
		await get_tree().create_timer(0.6).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("casa-after-stir", casa)

		print("[play] TAP stove verb 3/3 (warm) — expect warm-color pulse")
		_simulate_mouse_click_on(stove)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("casa-after-warm", casa)

	var torch := casa.get_node_or_null("Interactables/Torch/Area") as Interactable
	if torch:
		print("[play] TAP torch (light) then (dim) — expect flame badge appears then disappears")
		_simulate_mouse_click_on(torch)
		await get_tree().create_timer(0.4).timeout
		_snap_for_diff("casa-torch-lit", casa)
		_simulate_mouse_click_on(torch)
		await get_tree().create_timer(0.4).timeout
		_snap_for_diff("casa-torch-dimmed", casa)

	var door := casa.get_node_or_null("Interactables/DoorInner/Area") as Interactable
	if door:
		print("[play] TAP door 1/3 (knock) — shake anim + 1 pip filled, expect NO transition")
		_simulate_mouse_click_on(door)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("door-progress-1", casa)
		var still_casa_1 := get_tree().current_scene.name
		print("[play]   still in %s after knock (expect Casa)" % still_casa_1)

		print("[play] TAP door 2/3 (open) — stretch anim + 2 pips filled, expect NO transition")
		_simulate_mouse_click_on(door)
		await get_tree().create_timer(0.4).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("door-progress-2", casa)
		var still_casa_2 := get_tree().current_scene.name
		print("[play]   still in %s after open (expect Casa)" % still_casa_2)

		print("[play] TAP door 3/3 (creak) — door swings open, transition to bedroom")
		_simulate_mouse_click_on(door)
		await get_tree().create_timer(0.05).timeout
		print("[play] DEBOUNCE TEST: mashing door twice more during the 0.35s swing — expect ignored")
		_simulate_mouse_click_on(door)
		await get_tree().create_timer(0.05).timeout
		_simulate_mouse_click_on(door)
		await get_tree().create_timer(0.15).timeout
		await RenderingServer.frame_post_draw
		_snap_for_diff("door-progress-3-swinging", casa)
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		var now := get_tree().current_scene
		print("[play]   arrived at %s (expect CasaBedroom — NOT Casa-after-double-transition)" % now.name)
		_snap_for_diff("bedroom-arrival", now)

		var bed := now.get_node_or_null("Interactables/Bed/Area") as Interactable
		if bed:
			print("[play] TAP bedroom bed (tuck) — expect heart overlay")
			_simulate_mouse_click_on(bed)
			await get_tree().create_timer(0.4).timeout
			_snap_for_diff("bedroom-bed-tucked", now)

		var door_out := now.get_node_or_null("Interactables/DoorOut/Area") as Interactable
		if door_out:
			print("[play] TAP door-out 3 times — transition only on verb 3")
			_simulate_mouse_click_on(door_out)
			await get_tree().create_timer(0.3).timeout
			_simulate_mouse_click_on(door_out)
			await get_tree().create_timer(0.3).timeout
			_simulate_mouse_click_on(door_out)
			await get_tree().create_timer(0.6).timeout
			var nxt := get_tree().current_scene
			print("[play]   arrived at %s (expect Casa)" % nxt.name)

	World.go_pueblo()
	await get_tree().create_timer(0.6).timeout
	await RenderingServer.frame_post_draw
	var pueblo := get_tree().current_scene
	_snap_for_diff("pueblo-arrival", pueblo)

	var well := pueblo.get_node_or_null("Interactables/Well/Area") as Interactable
	if well:
		print("[play] TAP well (draw) — expect bucket overlay + stretch animation")
		_simulate_mouse_click_on(well)
		await get_tree().create_timer(0.4).timeout
		_snap_for_diff("pueblo-well-drew", pueblo)

	var villager_area := pueblo.get_node_or_null("Villager/TapArea") as Interactable
	if villager_area:
		print("[play] TAP villager — expect greet")
		_simulate_mouse_click_on(villager_area)
		await get_tree().create_timer(0.4).timeout
		_snap_for_diff("pueblo-villager-tapped", pueblo)

	print("[play] verifying input contention fix: tapping prop should NOT move kid")
	World.go_pueblo()
	await get_tree().create_timer(0.6).timeout
	var p2 := get_tree().current_scene
	var kid := p2.get_node_or_null("Kid") as Node2D
	if kid:
		var kid_before := kid.global_position
		print("[play]   kid position before = %s" % str(kid_before))
		var stump := p2.get_node_or_null("Interactables/Stump/Area") as Interactable
		if stump:
			_simulate_mouse_click_on(stump)
			await get_tree().create_timer(0.1).timeout
			var kid_after := kid.global_position
			print("[play]   kid position after = %s" % str(kid_after))
			if kid_before.distance_to(kid_after) < 2.0:
				print("[play]   ✓ kid did not move — input contention fix works")
			else:
				print("[play]   ✗ kid moved by %.1f px — input contention STILL a problem" % kid_before.distance_to(kid_after))

	print("[play] DONE — all interactions exercised")
	print("[play] READY_FOR_EXIT")
	var cur := get_tree().current_scene
	if cur:
		cur.queue_free()
	await get_tree().process_frame
	if Audio.has_method("_release_all"):
		Audio._release_all()


func _simulate_mouse_click_on(area: Area2D) -> void:
	if area == null:
		push_warning("[play] cannot click nil area")
		return
	var shape := area.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape == null:
		push_warning("[play] area has no collision shape")
		return
	var local_center := shape.position
	var world := area.to_global(local_center)
	var vp := area.get_viewport()
	if vp == null:
		return
	var canvas_xform := area.get_viewport_transform()
	var screen_pos := canvas_xform * world
	print("[play]   click on %s: local=%s world=%s screen=%s" % [area.get_parent().name, str(local_center), str(world), str(screen_pos)])
	var down := InputEventMouseButton.new()
	down.button_index = MOUSE_BUTTON_LEFT
	down.pressed = true
	down.position = screen_pos
	down.global_position = screen_pos
	vp.push_input(down)
	await get_tree().create_timer(0.02).timeout
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.pressed = false
	up.position = screen_pos
	up.global_position = screen_pos
	vp.push_input(up)


func _snap_for_diff(label: String, _scene: Variant = null) -> void:
	var img := get_viewport().get_texture().get_image()
	var p := "/tmp/mio-shots/qa-%s.png" % label
	img.save_png(p)

extends Node


func _ready() -> void:
	print("[smoke] probe ready, tree root = %s" % get_tree().current_scene)
	await get_tree().create_timer(1.2).timeout

	print("[smoke] current_scene after boot = %s" % get_tree().current_scene)
	print("[smoke] World.current_scene_key = %s" % World.current_scene_key)

	World.go_casa()
	await get_tree().create_timer(0.4).timeout
	var casa := get_tree().current_scene
	print("[smoke] casa scene = %s" % (casa.name if casa else "<null>"))
	var interactables := casa.get_node_or_null("Interactables")
	if interactables:
		print("[smoke] casa interactables = %d" % interactables.get_child_count())
		var total_verbs := 0
		for child in interactables.get_children():
			for sub in child.get_children():
				if sub is Interactable:
					var i := sub as Interactable
					total_verbs += i.verbs.size()
					print("[smoke]   %s: %d verbs: %s" % [i.object_id, i.verbs.size(), str(i.verbs)])
		print("[smoke] casa total verbs = %d" % total_verbs)

	var saw: Array[int] = [0]
	var emit_verbs: Array = []
	var interactable_list: Array[Interactable] = []
	for child in interactables.get_children():
		for sub in child.get_children():
			if sub is Interactable:
				interactable_list.append(sub as Interactable)
	for i in interactable_list:
		i.interacted.connect(func(verb: StringName, _actor: Node) -> void:
			saw[0] += 1
			emit_verbs.append(String(verb)))
	for i in interactable_list:
		i._cycle_verb(i)
	await get_tree().create_timer(0.2).timeout
	print("[smoke] simulated %d taps, received %d signals, verbs=%s" % [interactable_list.size(), saw[0], str(emit_verbs)])
	print("[smoke] Save.interacted_objects = %s" % str(Save.data.interacted_objects))

	World.go_pueblo()
	await get_tree().create_timer(0.4).timeout
	var pueblo := get_tree().current_scene
	print("[smoke] pueblo scene = %s" % (pueblo.name if pueblo else "<null>"))
	var p_items := pueblo.get_node_or_null("Interactables")
	if p_items:
		print("[smoke] pueblo interactables = %d" % p_items.get_child_count())

	World.go_granja()
	await get_tree().create_timer(0.4).timeout
	var granja := get_tree().current_scene
	print("[smoke] granja scene = %s" % (granja.name if granja else "<null>"))
	var g_items := granja.get_node_or_null("Interactables")
	if g_items:
		print("[smoke] granja interactables = %d" % g_items.get_child_count())
		for child in g_items.get_children():
			for sub in child.get_children():
				if sub is Interactable:
					var gi := sub as Interactable
					print("[smoke]   %s: %d verbs: %s" % [gi.object_id, gi.verbs.size(), str(gi.verbs)])
	var farmer := granja.get_node_or_null("Farmer")
	if farmer:
		print("[smoke] granja farmer present at %s" % str(farmer.global_position))

	World.go_map()
	await get_tree().create_timer(0.4).timeout
	print("[smoke] back to map = %s" % (get_tree().current_scene.name if get_tree().current_scene else "<null>"))

	print("[smoke] DONE")
	# Signal the test harness we are complete. External runner is responsible for
	# termination (SIGTERM on window close). This avoids the internal-quit leak warning.
	print("[smoke] READY_FOR_EXIT")
	var cur := get_tree().current_scene
	if cur:
		cur.queue_free()
	await get_tree().process_frame
	if Audio.has_method("_release_all"):
		Audio._release_all()

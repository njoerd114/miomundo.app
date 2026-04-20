extends Node

const _ParentGate: Script = preload("res://src/systems/parent-gate/ParentGate.gd")


func _ready() -> void:
	print("[pgate] probe start")
	World.call_deferred("go_map")

	var deadline := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < deadline:
		var cur: Node = get_tree().current_scene
		if cur and cur.name == "WorldMap":
			break
		await get_tree().process_frame

	await get_tree().process_frame
	await get_tree().process_frame

	var hud: Node = _find_hud()
	if hud == null:
		push_error("[pgate] no HUD in tree")
		get_tree().quit(7)
		return
	print("[pgate] HUD found")

	var gear: TextureButton = hud.get_node_or_null("Root/Gear")
	if gear == null:
		push_error("[pgate] no gear button")
		get_tree().quit(8)
		return
	print("[pgate] gear at %s size=%s" % [str(gear.global_position), str(gear.size)])

	print("[pgate] short-pressing gear (200ms) — gate must NOT open")
	hud._on_press_start()
	await get_tree().create_timer(0.2).timeout
	hud._on_press_end()
	await get_tree().process_frame
	if _find_gate_modal() != null:
		push_error("[pgate] short press opened gate — should require long press")
		get_tree().quit(9)
		return
	print("[pgate]   ✓ short press did not open gate")

	print("[pgate] long-pressing gear (1.4s) — gate must open")
	hud._on_press_start()
	await get_tree().create_timer(1.4).timeout
	await get_tree().process_frame
	var modal: CanvasLayer = _find_gate_modal()
	if modal == null:
		push_error("[pgate] long press did not open gate")
		get_tree().quit(10)
		return
	print("[pgate]   ✓ long press opened gate")

	var challenge: Dictionary = modal._challenge
	print("[pgate] challenge: %d %s %d = ?  answer=%d" % [challenge.a, challenge.op_glyph, challenge.b, challenge.answer])

	var choices: HBoxContainer = modal.get_node("Overlay/Card/Choices")
	var correct_btn: Button = null
	var wrong_btn: Button = null
	for child in choices.get_children():
		if child is Button:
			var b: Button = child
			if int(b.text) == int(challenge.answer):
				correct_btn = b
			elif wrong_btn == null:
				wrong_btn = b
	if correct_btn == null:
		push_error("[pgate] no button with correct answer")
		get_tree().quit(11)
		return

	print("[pgate] tapping WRONG answer first — must not pass")
	wrong_btn.emit_signal("pressed")
	await get_tree().create_timer(0.5).timeout
	if _find_settings_panel() != null:
		push_error("[pgate] wrong answer opened settings — security breach")
		get_tree().quit(12)
		return
	print("[pgate]   ✓ wrong answer blocked")

	print("[pgate] waiting cooldown + new challenge regen")
	await get_tree().create_timer(_ParentGate.COOLDOWN_AFTER_WRONG_SEC + 0.3).timeout

	modal = _find_gate_modal()
	if modal == null:
		push_error("[pgate] modal disappeared during cooldown")
		get_tree().quit(13)
		return
	challenge = modal._challenge
	choices = modal.get_node("Overlay/Card/Choices")
	correct_btn = null
	for child in choices.get_children():
		if child is Button and int(child.text) == int(challenge.answer):
			correct_btn = child
			break
	print("[pgate] new challenge: %d %s %d = ? answer=%d — tapping correct" % [challenge.a, challenge.op_glyph, challenge.b, challenge.answer])
	correct_btn.emit_signal("pressed")
	await get_tree().create_timer(0.6).timeout

	var panel: CanvasLayer = _find_settings_panel()
	if panel == null:
		push_error("[pgate] correct answer did not open settings")
		get_tree().quit(14)
		return
	print("[pgate]   ✓ correct answer opened settings")

	print("[pgate] toggling reduced_motion")
	var initial_motion: bool = Settings.reduced_motion
	var motion_btn: Button = panel.get_node("Overlay/Panel/Rows/ReducedMotion/Toggle")
	motion_btn.emit_signal("pressed")
	await get_tree().process_frame
	if Settings.reduced_motion == initial_motion:
		push_error("[pgate] reduced_motion toggle did not flip")
		get_tree().quit(15)
		return
	print("[pgate]   ✓ reduced_motion now %s" % Settings.reduced_motion)

	print("[pgate] toggling muted")
	var initial_mute: bool = Settings.muted
	var mute_btn: Button = panel.get_node("Overlay/Panel/Rows/Muted/Toggle")
	mute_btn.emit_signal("pressed")
	await get_tree().process_frame
	if Settings.muted == initial_mute:
		push_error("[pgate] muted toggle did not flip")
		get_tree().quit(16)
		return
	print("[pgate]   ✓ muted now %s" % Settings.muted)

	print("[pgate] persistence check: forcing settings.save_to_disk and re-reading")
	Settings.save_to_disk()
	var f := FileAccess.open(Settings.PATH, FileAccess.READ)
	if f == null:
		push_error("[pgate] settings file not written")
		get_tree().quit(17)
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	var d: Dictionary = parsed
	if not d.get("reduced_motion", false):
		push_error("[pgate] reduced_motion not persisted")
		get_tree().quit(18)
		return
	if not d.get("muted", false):
		push_error("[pgate] muted not persisted")
		get_tree().quit(19)
		return
	print("[pgate]   ✓ settings persisted to disk: %s" % str(d))

	print("[pgate] DONE")
	print("[pgate] READY_FOR_EXIT")
	Audio._release_all() if Audio.has_method("_release_all") else null


func _find_hud() -> Node:
	for child in get_tree().root.get_children():
		if child.name == "ParentGateHud":
			return child
	return null


func _find_gate_modal() -> CanvasLayer:
	for child in get_tree().root.get_children():
		if child.name == "ParentGateModal":
			return child
	return null


func _find_settings_panel() -> CanvasLayer:
	for child in get_tree().root.get_children():
		if child.name == "SettingsPanel":
			return child
	return null

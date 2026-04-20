extends Node2D


func _ready() -> void:
	var args := OS.get_cmdline_args()
	var user_args := OS.get_cmdline_user_args()
	if args.has("--smoke") or user_args.has("--smoke"):
		var probe_script: Script = load("res://test/SmokeProbe.gd")
		var probe: Node = probe_script.new()
		probe.name = "SmokeProbe"
		get_tree().root.call_deferred("add_child", probe)
		return
	if args.has("--render-probe") or user_args.has("--render-probe"):
		var render_script: Script = load("res://test/RenderProbe.gd")
		var rp: Node = render_script.new()
		rp.name = "RenderProbe"
		get_tree().root.call_deferred("add_child", rp)
		World.call_deferred("go_map")
		return
	if args.has("--qa") or user_args.has("--qa"):
		var qa_script: Script = load("res://test/InteractionProbe.gd")
		var qa: Node = qa_script.new()
		qa.name = "InteractionProbe"
		get_tree().root.call_deferred("add_child", qa)
		return
	if args.has("--pgate") or user_args.has("--pgate"):
		var pg_script: Script = load("res://test/ParentGateProbe.gd")
		var pg: Node = pg_script.new()
		pg.name = "ParentGateProbe"
		get_tree().root.call_deferred("add_child", pg)
		return

	await get_tree().create_timer(0.6).timeout
	var target: String = Save.data.get("last_scene", "map")
	match target:
		"casa":
			World.go_casa()
		"pueblo":
			World.go_pueblo()
		_:
			World.go_map()

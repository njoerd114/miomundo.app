extends Node

func _ready() -> void:
	await RenderingServer.frame_post_draw
	await get_tree().create_timer(0.8).timeout
	_snap("01-map")
	World.go_casa()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("02-casa-kitchen")
	World.go_casa_bedroom()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("03-casa-bedroom")
	World.go_pueblo()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("04-pueblo")
	World.go_granja()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("05-granja")
	World.go_map()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("06-map-return")
	print("[render] DONE")
	print("[render] READY_FOR_EXIT")
	var cur := get_tree().current_scene
	if cur:
		cur.queue_free()
	await get_tree().process_frame
	if Audio.has_method("_release_all"):
		Audio._release_all()


func _snap(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var p := "/tmp/mio-shots/%s.png" % name
	img.save_png(p)
	print("[render] saved %s" % p)

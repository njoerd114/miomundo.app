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
	World.go_map()
	await get_tree().create_timer(0.5).timeout
	await RenderingServer.frame_post_draw
	_snap("05-map-return")
	print("[render] DONE")
	get_tree().quit(0)


func _snap(name: String) -> void:
	var img := get_viewport().get_texture().get_image()
	var p := "/tmp/mio-shots/%s.png" % name
	img.save_png(p)
	print("[render] saved %s" % p)

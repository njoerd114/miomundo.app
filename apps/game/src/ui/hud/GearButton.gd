extends TextureButton


func _ready() -> void:
	custom_minimum_size = Vector2(48, 48)
	size = Vector2(48, 48)
	texture_normal = _make_gear_texture()


func _make_gear_texture() -> ImageTexture:
	var size_px := 48
	var img := Image.create(size_px, size_px, false, Image.FORMAT_RGBA8)
	var cx := size_px / 2
	var cy := size_px / 2
	var r_outer := 18
	var r_inner := 10
	var teeth := 8
	for y in size_px:
		for x in size_px:
			var dx := x - cx
			var dy := y - cy
			var dist := sqrt(dx * dx + dy * dy)
			var angle: float = atan2(dy, dx)
			var tooth_phase: float = (cos(angle * teeth) + 1.0) * 0.5
			var effective_outer: float = r_outer - 3.0 + tooth_phase * 3.5
			if dist <= effective_outer and dist > 5:
				if dist < r_inner + 1:
					img.set_pixel(x, y, Color(0.1, 0.1, 0.12, 0.0))
				else:
					img.set_pixel(x, y, Color(0.95, 0.95, 0.95, 0.92))
	return ImageTexture.create_from_image(img)

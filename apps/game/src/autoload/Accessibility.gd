extends Node

signal reduced_motion_changed(enabled: bool)
signal high_contrast_changed(enabled: bool)

var reduced_motion: bool = false:
	set(v):
		if v == reduced_motion:
			return
		reduced_motion = v
		reduced_motion_changed.emit(v)

var high_contrast: bool = false:
	set(v):
		if v == high_contrast:
			return
		high_contrast = v
		high_contrast_changed.emit(v)


func motion_scale() -> float:
	return 2.0 if reduced_motion else 1.0


func particle_density() -> float:
	return 0.2 if reduced_motion else 1.0

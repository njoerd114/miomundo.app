extends Node

const SFX_TAP := preload("res://assets/imported/audio/sfx/tap.ogg")
const SFX_INTERACT := preload("res://assets/imported/audio/sfx/interact.ogg")
const SFX_ENTER := preload("res://assets/imported/audio/sfx/enter.ogg")
const SFX_CLICK := preload("res://assets/imported/audio/sfx/click.ogg")

const BED_MAP := preload("res://assets/imported/audio/music/map_bed.ogg")
const BED_CASA := preload("res://assets/imported/audio/music/casa_bed.ogg")
const BED_PUEBLO := preload("res://assets/imported/audio/music/pueblo_bed.ogg")

var _sfx_pool: Array[AudioStreamPlayer] = []
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _music_active: AudioStreamPlayer
var _current_bed: AudioStream


func _ready() -> void:
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_sfx_pool.append(p)

	_music_a = AudioStreamPlayer.new()
	_music_a.bus = "Master"
	_music_a.volume_db = -12.0
	add_child(_music_a)

	_music_b = AudioStreamPlayer.new()
	_music_b.bus = "Master"
	_music_b.volume_db = -80.0
	add_child(_music_b)

	_music_active = _music_a


func play_sfx(stream: AudioStream) -> void:
	if stream == null:
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = stream
			p.play()
			return
	_sfx_pool[0].stream = stream
	_sfx_pool[0].play()


func play_tap() -> void:
	play_sfx(SFX_TAP)


func play_interact() -> void:
	play_sfx(SFX_INTERACT)


func play_interact_pitched(pitch: float) -> void:
	play_sfx_pitched(SFX_INTERACT, pitch)


func play_sfx_pitched(stream: AudioStream, pitch: float) -> void:
	if stream == null:
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = stream
			p.pitch_scale = pitch
			p.play()
			return
	_sfx_pool[0].stream = stream
	_sfx_pool[0].pitch_scale = pitch
	_sfx_pool[0].play()


func play_enter() -> void:
	play_sfx(SFX_ENTER)


func play_click() -> void:
	play_sfx(SFX_CLICK)


func play_bed(stream: AudioStream, fade_seconds: float = 1.5) -> void:
	if stream == _current_bed:
		return
	_current_bed = stream

	var incoming := _music_b if _music_active == _music_a else _music_a
	var outgoing := _music_active

	incoming.stream = stream
	incoming.volume_db = -80.0
	incoming.play()

	var tw := create_tween().set_parallel(true)
	tw.tween_property(incoming, "volume_db", -12.0, fade_seconds)
	tw.tween_property(outgoing, "volume_db", -80.0, fade_seconds)
	tw.chain().tween_callback(outgoing.stop)

	_music_active = incoming


func bed_for_scene(scene_key: String) -> AudioStream:
	match scene_key:
		"map":
			return BED_MAP
		"casa":
			return BED_CASA
		"casa_bedroom":
			return BED_CASA
		"pueblo":
			return BED_PUEBLO
		_:
			return BED_MAP

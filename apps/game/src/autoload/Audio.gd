extends Node

const _SFX_TAP_PATH := "res://assets/imported/audio/sfx/tap.ogg"
const _SFX_INTERACT_PATH := "res://assets/imported/audio/sfx/interact.ogg"
const _SFX_ENTER_PATH := "res://assets/imported/audio/sfx/enter.ogg"
const _SFX_CLICK_PATH := "res://assets/imported/audio/sfx/click.ogg"
const _BED_MAP_PATH := "res://assets/imported/audio/music/map_bed.ogg"
const _BED_CASA_PATH := "res://assets/imported/audio/music/casa_bed.ogg"
const _BED_PUEBLO_PATH := "res://assets/imported/audio/music/pueblo_bed.ogg"
const _BED_GRANJA_PATH := "res://assets/imported/audio/music/granja_bed.ogg"

var SFX_TAP: AudioStream
var SFX_INTERACT: AudioStream
var SFX_ENTER: AudioStream
var SFX_CLICK: AudioStream
var BED_MAP: AudioStream
var BED_CASA: AudioStream
var BED_PUEBLO: AudioStream
var BED_GRANJA: AudioStream

var _sfx_pool: Array[AudioStreamPlayer] = []
var _music_a: AudioStreamPlayer
var _music_b: AudioStreamPlayer
var _music_active: AudioStreamPlayer
var _current_bed: AudioStream


func _ready() -> void:
	SFX_TAP = ResourceLoader.load(_SFX_TAP_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	SFX_INTERACT = ResourceLoader.load(_SFX_INTERACT_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	SFX_ENTER = ResourceLoader.load(_SFX_ENTER_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	SFX_CLICK = ResourceLoader.load(_SFX_CLICK_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	BED_MAP = ResourceLoader.load(_BED_MAP_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	BED_CASA = ResourceLoader.load(_BED_CASA_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	BED_PUEBLO = ResourceLoader.load(_BED_PUEBLO_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
	BED_GRANJA = ResourceLoader.load(_BED_GRANJA_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)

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


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		_release_all()


func _release_all() -> void:
	for p in _sfx_pool:
		if p and is_instance_valid(p):
			p.stop()
			p.stream = null
	if _music_a and is_instance_valid(_music_a):
		_music_a.stop()
		_music_a.stream = null
	if _music_b and is_instance_valid(_music_b):
		_music_b.stop()
		_music_b.stream = null
	_current_bed = null
	SFX_TAP = null
	SFX_INTERACT = null
	SFX_ENTER = null
	SFX_CLICK = null
	BED_MAP = null
	BED_CASA = null
	BED_PUEBLO = null
	BED_GRANJA = null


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
		"granja":
			return BED_GRANJA
		_:
			return BED_MAP

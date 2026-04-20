extends Node

signal locale_changed(new_locale: String)

const FALLBACK_LOCALE := "en"
var current_locale: String = FALLBACK_LOCALE


func _ready() -> void:
	var sys := OS.get_locale_language()
	if sys != "":
		current_locale = sys


func t(_key: String) -> String:
	return ""


func set_locale(locale: String) -> void:
	if locale == current_locale:
		return
	current_locale = locale
	locale_changed.emit(locale)

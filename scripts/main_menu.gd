extends Control

signal game_requested(username: String)
signal load_requested(username: String)

@onready var get_user: LineEdit = $User

func get_username() -> String:
	var username := get_user.text.strip_edges()
	return "local" if username.is_empty() else username

func _on_new_game_pressed() -> void:
	game_requested.emit(get_username())


func _on_load_game_pressed() -> void:
	load_requested.emit(get_username())

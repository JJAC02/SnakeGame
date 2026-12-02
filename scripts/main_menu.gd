extends Control

signal game_requested
signal load_requested

func _on_new_game_pressed() -> void:
	game_requested.emit()


func _on_load_game_pressed() -> void:
	load_requested.emit()

extends Node

const MAIN_MENU := preload("res://scenes/main_menu.tscn")
const IN_GAME := preload("res://scenes/in_game.tscn")
const END_SCENE := preload("res://scenes/end_scene.tscn")
const IN_GAME_SCRIPT := preload("res://scripts/in_game.gd")

@onready var screen_container: Node = $Screen


func _ready() -> void:
	show_main_menu()


func show_main_menu() -> void:
	var menu = MAIN_MENU.instantiate()
	menu.game_requested.connect(show_game, CONNECT_DEFERRED)
	menu.load_requested.connect(load_game, CONNECT_DEFERRED)
	show_screen(menu)


func show_game(state: Dictionary = {}) -> void:
	var game = IN_GAME.instantiate()
	game.load_state = state
	game.game_ended.connect(show_end_scene, CONNECT_DEFERRED)
	game.main_menu_requested.connect(show_main_menu, CONNECT_DEFERRED)
	show_screen(game)


func load_game() -> void:
	var file := FileAccess.open(IN_GAME_SCRIPT.SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("No readable save file was found.")
		return

	var state: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not IN_GAME_SCRIPT.is_valid_save(state):
		push_warning("The save file is invalid.")
		return

	show_game(state)


func show_end_scene() -> void:
	var end_screen = END_SCENE.instantiate()
	end_screen.restart_requested.connect(show_game, CONNECT_DEFERRED)
	end_screen.main_menu_requested.connect(show_main_menu, CONNECT_DEFERRED)
	show_screen(end_screen)


func show_screen(screen: Node) -> void:
	for previous_screen in screen_container.get_children():
		screen_container.remove_child(previous_screen)
		previous_screen.queue_free()
	screen_container.add_child(screen)

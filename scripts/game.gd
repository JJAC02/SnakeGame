extends Node

const MAIN_MENU := preload("res://scenes/main_menu.tscn")
const IN_GAME := preload("res://scenes/in_game.tscn")
const END_SCENE := preload("res://scenes/end_scene.tscn")
const IN_GAME_SCRIPT := preload("res://scripts/in_game.gd")

var user : String

@onready var screen_container: Node = $Screen


func _ready() -> void:
	show_main_menu()


func show_main_menu() -> void:
	var menu = MAIN_MENU.instantiate()
	menu.game_requested.connect(start_new_game, CONNECT_DEFERRED)
	menu.load_requested.connect(load_game, CONNECT_DEFERRED)
	show_screen(menu)


func start_new_game(username: String) -> void:
	user = username
	show_game()


func show_game(state: Dictionary = {}) -> void:
	var game = IN_GAME.instantiate()
	game.load_state = state
	game.user = user
	game.game_ended.connect(show_end_scene, CONNECT_DEFERRED)
	game.main_menu_requested.connect(show_main_menu, CONNECT_DEFERRED)
	show_screen(game)


func load_game(username: String) -> void:
	var saves: Variant = IN_GAME_SCRIPT.read_save_slots()
	var state: Variant = saves.get(username) if saves is Dictionary else null
	if not IN_GAME_SCRIPT.is_valid_save(state):
		screen_container.get_node("MainMenu/SaveStatus").text = "No readable save for " + username
		return

	user = username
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

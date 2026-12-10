extends Control
signal main_menu_requested
signal game_ended
const SAVE_PATH := "user://save_file.json"
const GRID_SIZE := 20
var score:= 0
var t:= 0
var is_paused := false

var user : String
var apple_pos: Vector2i
var load_state: Dictionary = {}

@onready var board: GameArea = $GameArea
@onready var timer: Timer = $Timer
@onready var environment: AppleSpawner = $Environment
@onready var snake: Snake = $Snake
@onready var time: Label = $Time
@onready var clock: Timer = $clock
@onready var pause_menu: Control = $PauseMenu
@onready var game_score: Label = $Score
@onready var save_button: Button = $PauseMenu/SaveGame
@onready var main_menu_button: Button = $PauseMenu/MMenu
@onready var resume_button: Button = $PauseMenu/Resume
@onready var resume: Button = $PauseMenu/Resume

func _ready() -> void:
	pause_menu.hide()
	save_button.pressed.connect(_on_save_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	if load_state.is_empty():
		snake.reset()
		apple_pos = environment.place_apple(snake.body, GRID_SIZE)
	else:
		snake.restore_state(load_state["snake"])
		var apple: Array = load_state["apple"]
		apple_pos = Vector2i(int(apple[0]), int(apple[1]))
		score = int(load_state["score"])
		t = int(load_state["time"])

	game_score.text = "SCORE: " + str(score)
	time.text = "TIME: " + str(t)
	board.draw_board(snake.body, apple_pos)
	if apple_pos == AppleSpawner.NO_FREE_CELL:
		timer.stop()
		clock.stop()


static func is_valid_save(state: Variant) -> bool:
	if state is not Dictionary or not state.has_all(["snake", "apple", "score", "time"]):
		return false
	var snake_state: Variant = state["snake"]
	if snake_state is not Dictionary or not snake_state.has_all(["body", "direction"]):
		return false
	var cells: Variant = snake_state["body"]
	if cells is not Array or cells.is_empty() or cells.size() > GRID_SIZE * GRID_SIZE:
		return false
	for cell in cells:
		if not is_coordinate_pair(cell, 0, GRID_SIZE - 1):
			return false

	var direction: Variant = snake_state["direction"]
	return (
		is_coordinate_pair(direction, -1, 1)
		and abs(direction[0]) + abs(direction[1]) <= 1
		and (state["apple"] == [-1, -1] or is_coordinate_pair(state["apple"], 0, GRID_SIZE - 1))
		and is_whole_number(state["score"]) and state["score"] >= 0
		and is_whole_number(state["time"]) and state["time"] >= 0
	)


static func is_coordinate_pair(value: Variant, minimum: int, maximum: int) -> bool:
	if value is not Array or value.size() != 2:
		return false
	for component in value:
		if not is_whole_number(component) or component < minimum or component > maximum:
			return false
	return true


static func is_whole_number(value: Variant) -> bool:
	return value is int or (value is float and is_finite(value) and floor(value) == value)


static func read_save_slots() -> Variant:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}

	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return null

	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if is_valid_save(data):
		var legacy_user := str(data.get("user", "")).strip_edges()
		return {"local" if legacy_user.is_empty() else legacy_user: data}

	if data is Dictionary and data.get("saves") is Dictionary:
		return data["saves"]
	return null


func _on_save_pressed() -> void:
	var saves: Variant = read_save_slots()
	if saves == null:
		save_button.text = "Save failed"
		return

	var state := {
		"snake": snake.get_save_state(),
		"apple": [apple_pos.x, apple_pos.y],
		"score": score,
		"time": t
	}
	saves[user] = state
	var pending_path := SAVE_PATH + ".tmp"
	var file := FileAccess.open(pending_path, FileAccess.WRITE)
	if file == null:
		save_button.text = "Save failed"
		return
	var saved := file.store_string(JSON.stringify({"saves": saves}))
	file.close()
	if saved:
		saved = DirAccess.rename_absolute(pending_path, SAVE_PATH) == OK
	save_button.text = "Saved" if saved else "Save failed"


func _on_timer_timeout() -> void:
	if not snake.is_moving():
		return

	var ate_apple := snake.advance(apple_pos)
	var head := snake.body[0]
	var bounds := Rect2i(0, 0, GRID_SIZE, GRID_SIZE)
	if not bounds.has_point(head) or snake.hits_itself():
		end_game()
		return

	if ate_apple:
		score += 50
		game_score.text = "SCORE: " + str(score)
		apple_pos = environment.place_apple(snake.body, GRID_SIZE)

	board.draw_board(snake.body, apple_pos)
	if apple_pos == AppleSpawner.NO_FREE_CELL:
		timer.stop()
		clock.stop()


func end_game() -> void:
	timer.stop()
	clock.stop()
	game_ended.emit()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_ESCAPE:
			_on_pause_pressed()

	if is_paused:
		return
	if event.is_action_pressed("ui_up"):
		snake.try_direction(Vector2i.UP)
	elif event.is_action_pressed("ui_down"):
		snake.try_direction(Vector2i.DOWN)
	elif event.is_action_pressed("ui_left"):
		snake.try_direction(Vector2i.LEFT)
	elif event.is_action_pressed("ui_right"):
		snake.try_direction(Vector2i.RIGHT)


func _on_clock_timeout() -> void:
	t += 1
	time.text = "TIME: " + str(t)

func _on_resume_pressed() -> void:
	_on_pause_pressed()

func _on_main_menu_pressed() -> void:
	main_menu_requested.emit()

func _on_pause_pressed() -> void:
	is_paused = not is_paused
	pause_menu.visible = is_paused
	timer.paused = is_paused
	clock.paused = is_paused
	save_button.text = "Save Game"

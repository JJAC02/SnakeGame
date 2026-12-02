class_name Snake
extends Node2D

var body: Array[Vector2i] = []
var _direction := Vector2i.RIGHT
var _next_direction := Vector2i.ZERO


func reset() -> void:
	var x := randi_range(0,19)
	var y := randi_range(0,19)
	body = [Vector2i(x,y)]
	# The initial body faces right even while the snake is stationary.
	_direction = Vector2i.ZERO
	_next_direction = Vector2i.ZERO


func is_moving() -> bool:
	return _next_direction != Vector2i.ZERO


func try_direction(direction: Vector2i) -> void:
	if direction != -_direction:
		_next_direction = direction


func advance(apple_pos: Vector2i) -> bool:
	_direction = _next_direction
	var new_head := body[0] + _direction
	var ate_apple := new_head == apple_pos
	body.push_front(new_head)
	if not ate_apple:
		body.pop_back()
	return ate_apple


func hits_itself() -> bool:
	return body.find(body[0], 1) != -1


func get_save_state() -> Dictionary:
	var cells: Array = []
	for cell in body:
		cells.append([cell.x, cell.y])
	return {"body": cells, "direction": [_direction.x, _direction.y]}


func restore_state(state: Dictionary) -> void:
	body.clear()
	for cell in state["body"]:
		body.append(Vector2i(int(cell[0]), int(cell[1])))
	var direction: Array = state["direction"]
	_direction = Vector2i(int(direction[0]), int(direction[1]))
	_next_direction = Vector2i.ZERO

class_name GameArea
extends TileMapLayer

const SNAKE := 0
const APPLE := 1
const APPLE_ATLAS := Vector2i(0, 0)
const SNAKE_ATLAS := Vector2i(7, 0)


func draw_board(snake_body: Array[Vector2i], apple_pos: Vector2i) -> void:
	clear()
	if apple_pos.x >= 0:
		set_cell(apple_pos, APPLE, APPLE_ATLAS)
	for block in snake_body:
		set_cell(block, SNAKE, SNAKE_ATLAS)

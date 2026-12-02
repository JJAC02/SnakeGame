class_name AppleSpawner
extends Node2D

const NO_FREE_CELL := Vector2i(-1, -1)


func place_apple(snake_body: Array[Vector2i], grid_size: int) -> Vector2i:
	var available: Array[Vector2i] = []
	for y in range(grid_size):
		for x in range(grid_size):
			var spot := Vector2i(x, y)
			if spot not in snake_body:
				available.append(spot)

	if available.is_empty():
		return NO_FREE_CELL
	return available.pick_random()

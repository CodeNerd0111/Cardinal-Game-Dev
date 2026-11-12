class_name CellRandomizer
extends Node2D

var cells: Array[Rect2]

func initialize_grid(grid_size: Vector2, grid_dimensions: Vector2, margins: Vector2 = Vector2(0, 0)) -> void:
	var x_difference = ((grid_size.x - margins.x * (grid_dimensions.x - 1)) / grid_dimensions.x) + margins.x
	var y_difference = ((grid_size.y - margins.y * (grid_dimensions.y - 1)) / grid_dimensions.y) + margins.y
	
	for y in range(grid_dimensions.y):
		for x in range(grid_dimensions.x):
			cells.append(Rect2(
					position.x + x * x_difference, 
					position.y + y * y_difference, 
					x_difference - margins.x,
					y_difference - margins.y
					))

func get_random_positions(n: int, occupied_positions: Array[Node2D] = []) -> Array[Vector2]:
	# Get n randomized positions that maintain a relative spread from each other as well as from other positions passed
	var positions: Array[Vector2] = []
	var unfilled_cell_indices: Array[int] = get_unfilled_cell_indices(occupied_positions)
	for i in range(min(n, len(unfilled_cell_indices))):
		var choice = randi_range(0, len(unfilled_cell_indices) - 1)
		var chosen_cell: Rect2 = cells[unfilled_cell_indices.pop_at(choice)]
		positions.append(Vector2(randf_range(0, chosen_cell.size.x), randf_range(0, chosen_cell.size.y)) + chosen_cell.position)
	return positions

func get_unfilled_cell_indices(filled_positions: Array[Node2D]) -> Array[int]:
	var unfilled_cells: Array[int] = []
	
	for i in range(len(cells)):
		if !filled_positions.any(func(p): return cells[i].has_point(p.position)):
			unfilled_cells.append(i)
	return unfilled_cells

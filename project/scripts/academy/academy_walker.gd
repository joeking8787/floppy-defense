class_name AcademyWalker
extends Walker
## Someone walking about the Academy. Everyone in one game shares its grid, so a place that moves is in everybody's way.

const LOOK_AHEAD := 14


func _init(grid: AStarGrid2D) -> void:
	_look_ahead = LOOK_AHEAD
	_grid = grid

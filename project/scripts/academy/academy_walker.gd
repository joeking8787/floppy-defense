class_name AcademyWalker
extends Walker
## Someone walking about the Academy. They all share one grid, because it is large and never changes.

const LOOK_AHEAD := 14

static var _shared: AStarGrid2D


func _init() -> void:
	_look_ahead = LOOK_AHEAD
	if not _shared:
		_shared = make_grid(Rect2i(Vector2i.ZERO, Catalog.map.size()), 1.0, Vector2(0.5, 0.5))
		for patch in Catalog.map.solid():
			_shared.fill_solid_region(patch.intersection(_shared.region))
		for building in Catalog.buildings():
			_shared.fill_solid_region(building.footprint.intersection(_shared.region))
	_grid = _shared

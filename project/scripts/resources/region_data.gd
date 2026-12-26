class_name RegionData
extends Resource
## One region of the world, in letters. MapData puts the regions side by side.

@export var id: StringName
## Its top left tile in the world, and how many tiles it has.
@export var at: Vector2i
@export var size: Vector2i
## Left empty while a region is only a place on the map, behind a closed gate.
@export var ground: PackedStringArray
@export var things: PackedStringArray
## Small things to look at on the ground, which nobody bumps into. DetailsView knows the letters. May be left empty.
@export var details: PackedStringArray
## Where blades and pebbles are strewn along the edges of the paths, in tiles of this region.
@export var strewn: Rect2i


func is_closed() -> bool:
	return ground.is_empty()


func area() -> Rect2i:
	return Rect2i(at, size)


## How many tiles a point is from here, 0 inside.
func distance_to(point: Vector2) -> float:
	return point.distance_to(point.clamp(at, at + size))

class_name InteriorPieceData
extends Resource
## Something that stands or hangs inside a building. The map's letters say where. Nobody moves it.

@export var id: StringName
## Only where it is, so it takes no picture memory while she is outside.
@export_file("*.webp") var picture := ""
## How many tiles of floor nobody can walk on, for what stands.
@export var size := Vector2i.ONE
@export var place := FurnitureData.Place.STANDS
## The warm light around a lamp: the room it takes up, in pixels of the picture.
@export var lights: Array[Rect2] = []


func stands() -> bool:
	return place == FurnitureData.Place.STANDS

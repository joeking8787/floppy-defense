class_name MapData
extends Resource
## The Academy's grounds, drawn in letters: one letter for each tile. The same letters are the picture and the walls.
## Points count tiles from the top left corner, so the middle of the first tile is (0.5, 0.5).

## Ground letters she can walk on: grass, dirt, paving and bridges. The rest is water, cliffs and what lies above them.
const OPEN := ".:#="
## How many tiles each thing covers. Its letter stands in the bottom row, just left of the middle.
const COVERS: Dictionary[String, Vector2i] = {
	"t": Vector2i(1, 1), "p": Vector2i(1, 1), "b": Vector2i(1, 1), "B": Vector2i(1, 1), "l": Vector2i(1, 1),
	"r": Vector2i(1, 1), "T": Vector2i(2, 1), "n": Vector2i(1, 1), "w": Vector2i(1, 1), "h": Vector2i(1, 1),
	"f": Vector2i(1, 1), "F": Vector2i(6, 3), "Z": Vector2i(18, 4), "1": Vector2i(4, 1), "2": Vector2i(4, 1),
	"3": Vector2i(4, 1), "P": Vector2i(4, 2),
}

@export var ground: PackedStringArray
@export var things: PackedStringArray
## Where Floppy stands when she arrives.
@export var start: Vector2


func size() -> Vector2i:
	return Vector2i(ground[0].length(), ground.size())


## Every tile nobody can walk on, not counting buildings.
func solid() -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for y in ground.size():
		for x in ground[y].length():
			if ground[y][x] not in OPEN:
				all.append(Rect2i(x, y, 1, 1))
			var covers: Vector2i = COVERS.get(things[y][x], Vector2i.ZERO)
			if covers:
				all.append(Rect2i(Vector2i(x - (covers.x - 1) / 2, y + 1 - covers.y), covers))
	return all

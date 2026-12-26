class_name Tufts
extends Node2D
## Blades of grass at the foot of something that stands on the lawn, so it grows out of the ground instead of lying on it.
## Hung from the picture, so they sort with it.

## How far apart they are, how much further out than the foot they reach, and how low their roots are.
const APART := 34.0
const FURTHER := 7.0
const BELOW := 7.0
const SIZES := Vector2(0.4, 0.66)

var _wide := 0.0
var _seed := 0
## Where it stands in the world, so the wind reaches it together with the grass around it.
var _at := Vector2.ZERO


## `sprite` stands on its foot (Feet). `tile` is where it stands, and nothing grows unless that is grass.
static func grow(sprite: Sprite2D, tile: Vector2i) -> void:
	var map := Catalog.map
	if not Rect2i(Vector2i.ZERO, map.size()).has_point(tile) or map.ground[tile.y][tile.x] != ".":
		return
	var foot := Feet.of(sprite.texture)
	var tufts := Tufts.new()
	tufts._wide = (foot.y - foot.x) * Art.unit(sprite.texture)
	tufts._seed = hash(tile)
	tufts._at = Vector2(tile) * DetailsView.TILE
	tufts.material = DetailsView.wind()
	# Back to the units of the world.
	tufts.scale = Vector2.ONE / Art.unit(sprite.texture)
	sprite.add_child(tufts)


func _draw() -> void:
	var picture: Texture2D = load(DetailsView.PICTURE)
	var cell := picture.get_size() / Vector2(DetailsView.COLUMNS, ceilf(DetailsView.FRAMES / float(DetailsView.COLUMNS)))
	var random := RandomNumberGenerator.new()
	random.seed = _seed
	var number := maxi(2, roundi(_wide / APART))
	for i in number:
		var across := lerpf(-_wide / 2 - FURTHER, _wide / 2 + FURTHER, i / float(number - 1))
		var at_end := i == 0 or i == number - 1
		if not at_end and random.randf() < 0.35:
			continue
		var larger := random.randf_range(SIZES.x, SIZES.y) * (1.15 if at_end else 0.85)
		var size := cell * Art.unit(picture) * larger
		var at := Rect2(Vector2(across + random.randf_range(-6, 6) - size.x / 2, BELOW + random.randf_range(-2, 3) - size.y), size)
		if random.randf() < 0.5:
			at.size.x *= -1
		var from := Vector2(DetailsView.STROKES % DetailsView.COLUMNS, DetailsView.STROKES / DetailsView.COLUMNS) * cell
		draw_texture_rect_region(picture, at, Rect2(from, cell), DetailsView.leaning(DetailsView.STROKES, DetailsView.BLADES_TALL, larger, _at + Vector2(across, 0)))

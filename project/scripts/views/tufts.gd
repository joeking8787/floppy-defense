class_name Tufts
extends Node2D
## Blades of grass at the foot of something that stands on the lawn, so it grows out of the ground instead of lying on it.
## Hung from the picture, so they sort with it.

## How far apart they are, how much further out than the foot they reach, and how low their roots are.
const APART := 34.0
const FURTHER := 7.0
const BELOW := 7.0
const SIZES := Vector2(0.4, 0.66)
## Along the walls of a building it grows in loose bunches: how far apart, how large, and how much of the wall is bare.
const WALL_APART := 26.0
const WALL_SIZES := Vector2(0.45, 0.85)
const WALL_BARE := 0.3

var _wide := 0.0
var _seed := 0
## The building it grows along, or null.
var _building: BuildingData
## The picture whose foot it follows, and how many frames that has.
var _texture: Texture2D
var _frames := 1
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


## Along the foot of a building's walls, wherever there is lawn, but never on its doorstep. A wing has a picture of its
## own, and stands beside the foot of its building.
static func grow_along(sprite: Sprite2D, building: BuildingData, frames := -1, for_texture: Texture2D = null) -> void:
	var tufts := Tufts.new()
	tufts._building = building
	tufts._texture = for_texture if for_texture else building.sprite_texture
	tufts._frames = frames if frames > 0 else building.frames
	tufts._seed = hash(building.id)
	tufts._at = building.foot * DetailsView.TILE
	tufts.material = DetailsView.wind()
	tufts.scale = Vector2.ONE / Art.unit(sprite.texture)
	sprite.frame_changed.connect(tufts.queue_redraw)
	sprite.add_child(tufts)


## The roots of the grass along a building, or along a wing that stands `beside` its foot, seen from the foot of that picture.
static func along(building: BuildingData, frame: int, frames := -1, for_texture: Texture2D = null, beside := Vector2.ZERO) -> PackedVector2Array:
	var texture := for_texture if for_texture else building.sprite_texture
	var roots := PackedVector2Array()
	var map := Catalog.map
	var random := RandomNumberGenerator.new()
	random.seed = hash(building.id)
	for line in Feet.edge(texture, frames if frames > 0 else building.frames, frame):
		var step := WALL_APART / (Feet.EVERY * Art.unit(texture))
		for i in int(line.size() / step) + 1:
			var root := line[mini(roundi(i * step), line.size() - 1)] + Vector2(random.randf_range(-8, 8), random.randf_range(3, 9))
			var tile := building.foot + (beside + root) / DetailsView.TILE
			var is_bare := sin(tile.x * 2.1) * 0.5 + 0.5 < WALL_BARE
			if is_bare or absf(tile.x - building.door.x) < building.doorstep / 2:
				continue
			var ground := Vector2i((tile + Vector2(0, 0.2)).floor())
			if Rect2i(Vector2i.ZERO, map.size()).has_point(ground) and map.ground[ground.y][ground.x] == ".":
				roots.append(root)
	return roots


func _draw() -> void:
	if _building:
		_draw_along()
		return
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


func _draw_along() -> void:
	var picture: Texture2D = load(DetailsView.PICTURE)
	var cell := picture.get_size() / Vector2(DetailsView.COLUMNS, ceilf(DetailsView.FRAMES / float(DetailsView.COLUMNS)))
	var random := RandomNumberGenerator.new()
	random.seed = _seed
	var sprite := get_parent() as Sprite2D
	for root in along(_building, sprite.frame, _frames, _texture, sprite.position):
		var larger := random.randf_range(WALL_SIZES.x, WALL_SIZES.y)
		var frame := DetailsView.BLADES if random.randf() < 0.45 else DetailsView.STROKES
		var size := cell * Art.unit(picture) * larger
		var at := Rect2(root - Vector2(size.x / 2, size.y), size)
		if random.randf() < 0.5:
			at.size.x *= -1
		var from := Vector2(frame % DetailsView.COLUMNS, frame / DetailsView.COLUMNS) * cell
		draw_texture_rect_region(picture, at, Rect2(from, cell), DetailsView.leaning(frame, DetailsView.BLADES_TALL, larger, _at + sprite.position + root))

class_name GrowingTableView
extends Sprite2D
## A table with pots she plants and picks at. All of them show the one planting of the building, in each pot.

const TILE := 64.0
const MOSS := preload("res://assets/painted/ui/item-glow-moss.webp")
const GLOW := preload("res://assets/painted/battle/glow.webp")
const GLOW_COLOR := Color("d4ff8a")
## How wide the glow around a ripe one is, in the world, how strong, and how slowly it swells.
const GLOW_WIDE := 150.0
const SHINES := 0.6
const SWELLS := 0.12
const SWELL_SEC := 2.4
## The bottom of the moss in its picture, from the top.
const MOSS_FOOT := 102.0
## How large it is when it has just been planted, just before it is ripe, and then.
const SPROUT := 0.3
const NEARLY := 0.75
const RIPE := 0.95
## How it squashes when she uses it.
const HOP := Vector2(1.05, 0.93)
## How high over the table what grows reaches, in the world.
const TALL := 44.0

## Whose planting it shows.
var spot: Academy.Spot
## What it stands on.
var tiles: Rect2i

var _pots: PackedVector2Array = []
var _mosses: Array[Sprite2D] = []
var _glows: Array[Sprite2D] = []


static func make(piece: InteriorPieceData, under: Rect2i) -> GrowingTableView:
	var view := GrowingTableView.new()
	view.tiles = under
	view._pots = piece.pots
	return view


func _ready() -> void:
	# Theirs are pixels of this picture.
	var larger := 1 / Art.unit(texture)
	for pot in _pots:
		var glow := Art.sprite(GLOW)
		glow.scale = Vector2.ONE * GLOW_WIDE / GLOW.get_width() * larger
		glow.position = get_rect().position + pot - Vector2(0, TALL / 2 * larger)
		add_child(glow)
		_glows.append(glow)
		var moss := Art.sprite(MOSS)
		moss.offset.y = MOSS.get_height() / 2.0 - MOSS_FOOT
		moss.position = get_rect().position + pot
		add_child(moss)
		_mosses.append(moss)
	_show_growth()


func _process(_delta: float) -> void:
	_show_growth()


func _show_growth() -> void:
	var is_planted := spot != null and spot.is_planted
	var is_ripe := is_planted and spot.is_ripe()
	var size := RIPE if is_ripe else lerpf(SPROUT, NEARLY, spot.growth()) if is_planted else 0.0
	var swell := 0.0 if GameState.calm else SWELLS * sin(Time.get_ticks_msec() / 1000.0 / SWELL_SEC * TAU)
	for moss in _mosses:
		moss.visible = is_planted
		moss.scale = Vector2.ONE * size * Art.unit(MOSS) / Art.unit(texture)
	for glow in _glows:
		glow.visible = is_ripe
		glow.modulate = Color(GLOW_COLOR, SHINES + swell)


## Where she stands to tend it: in front of it, as near to this tile as she can.
func stand_near(tile: Vector2) -> Vector2:
	return Vector2(clampf(tile.x, tiles.position.x + 0.5, tiles.end.x - 0.5), tiles.end.y + 0.5)


## From this tile, on any side of it.
func far_from(tile: Vector2) -> float:
	return tile.distance_to(tile.clamp(tiles.position, tiles.end))


## The whole table with what grows on it, for tapping it. In the world.
func area() -> Rect2:
	return (transform * get_rect()).grow_side(SIDE_TOP, TALL)


## The middle of what grows on it, in the world.
func middle() -> Vector2:
	return Vector2(area().get_center().x, area().position.y + TALL / 2)


func hop() -> void:
	var still := Vector2.ONE * Art.unit(texture)
	var tween := create_tween()
	tween.tween_property(self, "scale", still * HOP, 0.08)
	tween.tween_property(self, "scale", still, 0.14)

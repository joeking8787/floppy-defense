class_name BattleMapData
extends Resource
## One battle: where the path and the tower stones are, and who comes in each wave.
## Positions are in units of the 1180 x 820 screen, from its top left corner. The rules count in tiles.

const TILE := 64.0

@export var id: StringName
@export var display_name := ""
## 1 is the first map she plays.
@export var number := 1

@export_group("Layout")
## Drawn with its middle in the middle of the screen, so it can be wider than the screen.
@export var ground: Texture2D
## From the portal to the Glow Lantern.
@export var path: PackedVector2Array
@export var stones: PackedVector2Array
## The middle of the bubble that calls a wave.
@export var bubble: Vector2

@export_group("Battle")
## Stardust to start with.
@export var purse := 200
## A line for each wave: "4 pip_raptor, 1 stomposaur, wait 3, 4 pip_raptor". Each group waits for the one before
## to come out, and "wait" adds seconds.
@export var waves: PackedStringArray


## The path in tiles.
func curve() -> Curve2D:
	var made := Curve2D.new()
	made.bake_interval = 0.1
	for point in path:
		made.add_point(point / TILE)
	return made


func stones_in_tiles() -> PackedVector2Array:
	var all := PackedVector2Array()
	for stone in stones:
		all.append(stone / TILE)
	return all

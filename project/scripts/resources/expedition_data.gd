class_name ExpeditionData
extends Resource
## One Expedition: its map in letters, the family who hides there, and what it pays. Points count tiles.
##
## . grass  : path  ~ water  T tree  o boulder  b bush  S start  L lantern  C crate  H hideout
## p Pip-Raptor  s Stomposaur  k Shellback
## The ground under a thing is the same as the tile on its left.

const GROUNDS := ".:~"
const SOLID := "~TobLCH"
const DINOSAURS: Dictionary[String, StringName] = {"p": &"pip_raptor", "s": &"stomposaur", "k": &"shellback"}

@export var id: StringName
@export var display_name := ""
@export var number := 1
@export var rows: PackedStringArray

@export_group("The family")
@export var family: StringName
@export var family_name := ""
## Grown-ups first.
@export var members: Array[Texture2D]
## Where they stroll at the Academy.
@export var home := Vector2.ZERO

@export_group("What it pays")
@export var first_bricks := 30
@export var again_bricks := 10
## What each crate holds, from left to right.
@export var crates: Array[StringName]
@export var crate_count := 2


func size() -> Vector2i:
	return Vector2i(rows[0].length(), rows.size())


## The middle of every tile with this letter, from left to right.
func places(letter: String) -> PackedVector2Array:
	var all := PackedVector2Array()
	for x in size().x:
		for y in size().y:
			if rows[y][x] == letter:
				all.append(Vector2(x + 0.5, y + 0.5))
	return all


func start() -> Vector2:
	return places("S")[0]


func hideout() -> Vector2:
	return places("H")[0]


## Every tile nobody can walk on. The hideout is wider than its letter.
func solid() -> Array[Rect2i]:
	var all: Array[Rect2i] = []
	for y in size().y:
		for x in size().x:
			if rows[y][x] in SOLID:
				all.append(Rect2i(x - 1, y - 1, 3, 2) if rows[y][x] == "H" else Rect2i(x, y, 1, 1))
	return all


## The same letters the Academy's ground is painted from.
func ground() -> MapData:
	var painted_rows := PackedStringArray()
	for row in rows:
		var painted := ""
		for letter in row:
			painted += letter if letter in GROUNDS else painted[-1] if painted else "."
		painted_rows.append(painted)
	var map := MapData.new()
	map.ground = painted_rows
	return map

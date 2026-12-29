class_name ExpeditionData
extends Resource
## One Expedition: its map in letters, the family who hides there, and what it pays. Points count tiles.
## A Seal-Light Foray is one too: it has Blight Portals, and no hideout or family.
##
## . grass  : path  ~ water  T tree  o boulder  b bush  S start  L lantern  C crate  H hideout  P Blight Portal
## p Pip-Raptor  s Stomposaur  k Shellback
## ? a portal may open here  c a crate may stand here  d a dinosaur may rest here: spare spots, only in the clearings
## that ForayGenerator makes Forays from.
## The ground under a thing is the same as the tile on its left.

const GROUNDS := ".:~"
const SOLID := "~TobLCHP"
const DINOSAURS: Dictionary[String, StringName] = {"p": &"pip_raptor", "s": &"stomposaur", "k": &"shellback"}
const SPARE_PORTAL := "?"
const SPARE_CRATE := "c"
const SPARE_DINOSAUR := "d"
const SPARE := SPARE_PORTAL + SPARE_CRATE + SPARE_DINOSAUR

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

@export_group("Ward Pylons")
## A line for each portal, from left to right: "2 pip_raptor, wait 4, 3 pip_raptor". Each group waits for the one
## before it. The first comes as soon as the pylon is placed.
@export var waves: PackedStringArray
## How long Cakey and Cakey build at one pylon.
@export var build_sec := 26.0
## How long a portal swirls before a group steps out.
@export var swirl_sec := 1.5
## How close to a portal a hero has to be to place a pylon.
@export var placing_reach := 3.0
## The chimes of the building wake dinosaurs this close to it.
@export var chime_reach := 8.0
## How much the builders can take at one pylon.
@export var builders_puff := 100.0
## Like a hero's pull: with less, dinosaurs go for the builders from farther away.
@export var builder_pull := 0.8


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


## A rescue has a family in a hideout, a Foray doesn't.
func is_foray() -> bool:
	return not has_hideout()


func has_hideout() -> bool:
	return not places("H").is_empty()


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

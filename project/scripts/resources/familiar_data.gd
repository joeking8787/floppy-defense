class_name FamiliarData
extends Resource
## One kind of defender Familiar. Distances are in spaces of the grove, times in seconds.

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const RARITY_COLORS: Array[Color] = [Color("8fc77b"), Color("79b4e8"), Color("b08be0"), Color("f0bd45")]

const EGGS: Array[Texture2D] = [
	preload("res://assets/sprites/egg-common.png"),
	preload("res://assets/sprites/egg-rare.png"),
	preload("res://assets/sprites/egg-epic.png"),
	preload("res://assets/sprites/egg-legendary.png"),
]

@export var id: StringName
@export var display_name := ""
@export var rarity := Rarity.COMMON
## Blight worn off by each sparkle.
@export var power := 10
@export var attack_interval := 1.0
## Sparkles sent each time, shared between this many of the nearest. One alone takes them all.
@export var target_count := 1
## How far around itself it can help. 0 covers the whole grove.
@export var reach_spaces := 2.0
@export_range(0.0, 1.0) var slow_percent := 0.0
@export var slow_duration := 0.0

@export_group("Portal-egg")
@export var cost := 50
@export var hatch_sec := 20.0
@export var restock_count := 5
## The chance that Sydney finds any at all.
@export_range(0.0, 1.0) var restock_odds := 1.0

@export_group("Look")
## 4 frames side by side, see PixelSprite.
@export var sprite_texture: Texture2D
@export var sparkle_texture: Texture2D
@export var sparkle_colors: Array[Color] = [Color.WHITE]


func rarity_name() -> String:
	return str(Rarity.keys()[rarity]).capitalize()


func egg_texture() -> Texture2D:
	return EGGS[rarity]


func rarity_color() -> Color:
	return RARITY_COLORS[rarity]


func reaches_everywhere() -> bool:
	return reach_spaces == 0

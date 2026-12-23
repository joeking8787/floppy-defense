class_name FamiliarData
extends Resource
## One kind of defender Familiar. Distances are in path spaces, times in seconds.

enum Rarity { COMMON, RARE, EPIC, LEGENDARY }

const RARITY_COLORS: Array[Color] = [Color("8fc77b"), Color("79b4e8"), Color("b08be0"), Color("f0bd45")]

@export var id: StringName
@export var display_name := ""
@export var rarity := Rarity.COMMON
## Blight worn off by each sparkle.
@export var power := 10
@export var attack_interval := 1.0
## Sparkles sent each time, shared between this many of the nearest. One alone takes them all.
@export var target_count := 1
## Spaces covered ahead. 0 covers the whole path, behind as well.
@export var reach_spaces := 3
@export_range(0.0, 1.0) var slow_percent := 0.0
@export var slow_duration := 0.0

@export_group("Look")
@export var sprite_texture: Texture2D
## The picture is fitted inside this space without stretching.
@export var sprite_size := Vector2(100, 100)
@export var sparkle_texture: Texture2D
@export var sparkle_size := 46.0
@export var sparkle_colors: Array[Color] = [Color.WHITE]


func rarity_color() -> Color:
	return RARITY_COLORS[rarity]


func covers_whole_path() -> bool:
	return reach_spaces == 0

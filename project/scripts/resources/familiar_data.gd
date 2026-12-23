class_name FamiliarData
extends Resource
## One kind of Lumari. Distances are in tiles, times in seconds.

@export var id: StringName
@export var display_name := ""
## What Sydney asks to open this kind. 0 means it is there from the start.
@export var unlock_cost := 0
## Blight taken off by each sparkle, before rarity and level.
@export var power := 10
@export var attack_interval := 1.0
## Sparkles sent each time, shared between this many of the nearest. One alone takes them all.
@export var target_count := 1
## How far around its stone it can reach. 0 covers the whole path.
@export var reach := 2.0
@export_range(0.0, 1.0) var slow_percent := 0.0
@export var slow_duration := 0.0
## What it does, in her words.
@export var about := ""

@export_group("Look")
## 4 frames side by side, see PixelSprite.
@export var sprite_texture: Texture2D
@export var sparkle_texture: Texture2D
@export var sparkle_colors: Array[Color] = [Color.WHITE]

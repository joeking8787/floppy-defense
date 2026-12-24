class_name EnemyData
extends Resource
## One kind of dinosaur, or the Dragon. Distances are in tiles, times in seconds.

@export var id: StringName
@export var display_name := ""
## What has to come off before it crumbles into dust.
@export var base_blight := 30
@export var tiles_per_sec := 1.0
## Stardust it drops when defeated.
@export var stardust_dropped := 10
## Lights it puts out in the Glow Lantern if it gets there.
@export var lights_dimmed := 1

@export_group("Behaviour")
## Stars and frost only take off half as much.
@export var hard_shell := false
## Puff it takes each second from whoever holds it.
@export var tires := 5.0
@export var is_boss := false
## Seconds between breaths of dimming fire. 0 means it breathes none.
@export var fire_every_sec := 0.0

@export_group("Waves")
## Between two of the same group.
@export var spacing_sec := 0.8

@export_group("Look")
## 4 frames side by side, see PixelSprite.
@export var sprite_texture: Texture2D
## How far above the ground it flies, in pixels of the picture. Whoever flies can't be held.
@export var flies_at := 0


func flies() -> bool:
	return flies_at > 0

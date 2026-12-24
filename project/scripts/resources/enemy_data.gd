class_name EnemyData
extends Resource
## One kind of dinosaur, or the Dragon. Distances are in tiles, times in seconds.

## How many poses the picture has side by side, see DinosaurView.
const POSES := 9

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

@export_group("Expeditions")
## 0 means it doesn't come on Expeditions.
@export var expedition_blight := 0
@export var chase_speed := 2.0
## Puff a bump takes, how long the circle shows before it, and how far the circle reaches.
@export var bump := 10.0
@export var warn_sec := 1.2
@export var circle := 1.0

@export_group("Look")
@export var sprite_texture: Texture2D
## How far above the ground it flies, in the World node's units. Whoever flies can't be held.
@export var flies_at := 0


func flies() -> bool:
	return flies_at > 0

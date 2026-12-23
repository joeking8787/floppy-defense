class_name EnemyData
extends Resource
## One kind of dinosaur, or the Dragon. Distances are in tiles, times in seconds.

@export var id: StringName
@export var display_name := ""
## Hits it takes before it crumbles into dust.
@export var base_blight := 30
@export var tiles_per_sec := 1.0
## Stardust it drops when defeated.
@export var stardust_dropped := 10
## Lights it puts out in the Glow Lantern if it gets there.
@export var lights_dimmed := 1

@export_group("Waves")
@export var first_wave := 1
## How many come together.
@export var pack_size := 1
## The pause after one pack before anyone else comes.
@export var pack_gap_sec := 5.0
## How often it is picked, next to the others.
@export var likelihood := 1.0
## Comes exactly once in a wave, half way through.
@export var once_per_wave := false
## Only comes in the boss wave.
@export var is_boss := false

@export_group("Behaviour")
## Makes Floppy dizzy when they touch.
@export var bumps := false
## Seconds between breaths of dimming fire. 0 means it breathes none.
@export var fire_every_sec := 0.0

@export_group("Look")
## 4 frames side by side, see PixelSprite.
@export var sprite_texture: Texture2D
## How far above the ground it flies, in pixels of the picture.
@export var flies_at := 0

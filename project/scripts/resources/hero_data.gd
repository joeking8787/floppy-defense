class_name HeroData
extends Resource
## Someone who goes on Expeditions. Distances are in tiles, times in seconds. What a skill does lives in Expedition.

enum Skill { WORD, STOMP }

@export var id: StringName
@export var display_name := ""
@export var number := 1

@export_group("Walking and helping")
@export var puff := 100.0
@export var tiles_per_sec := 5.0
@export var reach := 3.0
## Blight each sparkle takes off, and the time between two.
@export var power := 10.0
@export var every_sec := 0.8
## Dinosaurs count the way to this hero as this much of what it is, so a small number draws them.
@export var pull := 1.0
## Walks up to dinosaurs by themselves when they stand idle.
@export var steps_up := false

@export_group("Skill")
@export var skill := Skill.WORD
@export var skill_name := ""
@export var skill_reach := 2.8
@export var skill_power := 40.0
@export var skill_daze_sec := 1.2
@export var skill_wait_sec := 14.0
## From the tap until the magic lands. Dinosaurs in reach are held and the hero stands still until then.
## Above about half a second Badger Hollow gets clearly harder for slow players.
@export var skill_lands_sec := 0.5

@export_group("Throwing")
## How they send their magic, what flies, how wide it is in the world, and its colours from light to deep.
@export var throw := HeroPose.Throw.PITCH
@export var throw_picture: Texture2D
@export var throw_size := 58.0
@export var magic_colors: Array[Color] = [Color.WHITE, Color.WHITE, Color.WHITE]

@export_group("Look")
## Sitting down dizzy, and how tall that picture is in the Academy's units.
@export var dizzy_picture: Texture2D
@export var dizzy_height := 180.0
@export var portrait: Texture2D
@export var portrait_frames := 1
@export var skill_icon: Texture2D
@export var color := Color.WHITE

@export_group("Casting")
## Nine frames of the hero and nine of the magic. Paths, so that they load with an Expedition and not with the game.
@export_file("*.webp") var cast_path := ""
@export_file("*.webp") var magic_path := ""
## Seconds for each frame. The sixth of the magic is the strongest, and comes as the spell lands.
@export var cast_times := PackedFloat32Array()
@export var magic_times := PackedFloat32Array()
@export var magic_starts_sec := 0.1
## How tall a frame of the hero is, in the Academy's units, and one of the magic, where a tile is 128.
@export var cast_height := 314.0
@export var magic_height := 420.0
## Where the middle of the magic is: tiles towards the dinosaurs, and how far above the hero's feet.
@export var magic_ahead := 0.0
@export var magic_lift := 150.0
@export var skill_words := ""
@export var skill_color := Color.WHITE
## The name in Sounds of what is heard as it lands.
@export var skill_sound := &"word"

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

@export_group("Look")
## Frames in the order of FloppyView, and how tall one is in the Academy's units. Empty is Floppy herself.
@export var picture: Texture2D
@export var picture_height := 245.0
@export var portrait: Texture2D
@export var portrait_frames := 1
@export var skill_icon: Texture2D
@export var color := Color.WHITE

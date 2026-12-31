class_name InteriorPersonData
extends Resource
## Someone who is always inside a building: its keeper, or somebody with a few words for her. Points are in tiles.

## As in OrdersPanel.FACES.
@export var who: StringName
## Side by side: standing, blinking and waving.
@export_file("*.webp") var picture := ""
@export var at: Vector2
## Where she stands to talk to them.
@export var from: Vector2
## What the building is for happens here.
@export var is_keeper := false
## What anybody else says, one bubble after another, written like the lines in QuestData.
@export var lines: PackedStringArray = []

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
## They only come once this building is mended, or once this family is home. Empty for somebody who is always here.
@export var after_mended: StringName
@export var after_rescued: StringName
## What anybody else says, one bubble after another, written like the lines in QuestData.
@export var lines: PackedStringArray = []


func has_come(academy: Academy, rescued: Array[StringName]) -> bool:
	if after_mended and academy.spot(after_mended).stage != Academy.Stage.BUILT:
		return false
	return not after_rescued or after_rescued in rescued

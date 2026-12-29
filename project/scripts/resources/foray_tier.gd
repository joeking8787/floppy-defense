class_name ForayTier
extends Resource
## How hard one tier of Forays is, and what it brings. When it opens is in GameState.foray_tier_open().

@export var display_name := ""
## What she hears about it before she goes.
@export var brings := ""
## What opens it. Empty when it is always open.
@export var opens_when := ""

@export_group("Blight Portals")
@export var fewest_portals := 2
@export var most_portals := 2
## A line for each portal, from left to right, written like those in ExpeditionData. At least `most_portals` of them.
@export var waves: PackedStringArray
@export var build_sec := 26.0

@export_group("The clearing")
## One for each dinosaur that rests there.
@export var resting: Array[StringName]
## Shared out between the portals.
@export var bricks := 10
## One for each crate.
@export var crates: Array[StringName]
@export var crate_count := 2

class_name InteriorTierData
extends Resource
## What is different inside a building once it is this good. Everything else stays as the map says.

@export var tier := 2
## By the letters of the map, as in InteriorData. A letter that is nothing before only stands there from now on.
@export var walls: Dictionary[String, String] = {}
@export var pieces: Dictionary[String, StringName] = {}
@export var nudges: Dictionary[String, Vector2] = {}

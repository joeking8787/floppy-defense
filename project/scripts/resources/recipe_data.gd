class_name RecipeData
extends Resource
## What a building makes, and what it takes.

@export var id: StringName
@export var building: StringName
## The building has to be this good before it can make it.
@export var min_tier := 1
@export var needs: Dictionary[StringName, int] = {}
@export var makes: StringName
@export var seconds := 20.0

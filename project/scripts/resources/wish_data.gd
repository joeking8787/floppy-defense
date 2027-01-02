class_name WishData
extends Resource
## Something the keeper of a building would love to have. She gives a few things at a time, as for a bridge, and there is
## never a hurry. When it has all it needs, the building is better for good.

@export var id: StringName
@export var title := ""
@export var building: StringName
## Who asks, as in OrdersPanel.FACES.
@export var keeper: StringName
## The building has to be this good already.
@export var requires_tier := 1
## They only ask once this family is home. Empty when it doesn't matter.
@export var requires_rescued: StringName
## How good the building is afterwards. 0 leaves it as it is.
@export var grants_tier := 2
## What it takes in all: Academy.BRICKS or an item, and how many.
@export var needs: Dictionary[StringName, int] = {}
## How many one tap gives.
@export var gifts: Dictionary[StringName, int] = {}
@export_multiline var ask := ""
## What friends say after each gift, in turn, written like the lines in QuestData.
@export var thanks: PackedStringArray = []
## What she hears once it has come true.
@export var complete_lines: PackedStringArray = []

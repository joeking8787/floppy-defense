class_name BuildingData
extends Resource
## A place at the Academy she can walk up to: a building, a garden bed, the Order Board or the Portal Circle.
## Points and sizes are in tiles of the map.

## What happens there.
enum Job { LATER, HALL, ORDERS, PORTAL, GROW, MAKE, HOME, BOOK, PLOT, BRIDGE, COTTAGE }

@export var id: StringName
@export var display_name := ""
@export var job := Job.LATER
## Its inside, an InteriorData. Once it is built its door leads there, and whatever happens here happens in there. Only where
## it is, so none of it is loaded while she is outside.
@export_file("*.tres") var interior := ""
## A few words for her: what it does, or what will happen here one day.
@export var about := ""

@export_group("On the map")
## The middle of its bottom edge.
@export var foot: Vector2
## What nobody can walk through.
@export var footprint: Rect2i
## The ground nothing else may stand on, where that isn't the footprint: a place she walks on, or the ends of a bridge.
@export var room: Rect2i
## The part of a bridge's footprint she can walk on once it is mended.
@export var deck: Rect2i
## Part of the land for now, so it stays where it is.
@export var is_fixed := false
## Where she stands to use it.
@export var door: Vector2
## How wide its doorstep is, in tiles. No grass grows there.
@export var doorstep := 2.4
## Lies on the ground, so nobody walks behind it.
@export var is_flat := false
## Where the sign of something she can't use yet stands. Nothing puts it beside the door.
@export var sign_at: Vector2

@export_group("Look")
## Side by side: cracked and built. A bed or a tree has its growth instead, and others one picture.
## Only where it is, so a building far away takes no picture memory.
@export_file("*.webp") var picture := ""
@export var frames := 1
## The warm light at each group of windows and each door lantern once it is built: the room it takes up, in pixels of one frame.
@export var lights: Array[Rect2] = []
@export var light_strength := 1.0
@export var bubble: Texture2D
@export var keeper_texture: Texture2D
@export var keeper_at: Vector2
@export var keeper_name := ""

@export_group("Building it")
@export var starts_built := false
@export var build_cost := 0
## The Academy level that opens it.
@export var level := 1
## What Olivia says once it stands. Written like the lines in QuestData, she says it herself.
@export_multiline var news := ""
## Students who move in.
@export var students: Array[Texture2D] = []
## The colour of their fur, or white to leave it as painted.
@export var student_furs: Array[Color] = []

@export_group("Mending it bit by bit")
## What it takes in all: Academy.BRICKS or an item, and how many.
@export var needs: Dictionary[StringName, int] = {}
## How many one tap gives.
@export var gifts: Dictionary[StringName, int] = {}
@export_multiline var ask := ""
## What friends say after each gift, in turn, written like the lines in QuestData.
@export var thanks: PackedStringArray = []
## Who comes to help while it is mended. The same pictures as where they usually are, so nobody is seen twice.
@export var friends: Array[Texture2D] = []
## Where each of them stands.
@export var friends_at: PackedVector2Array = []

@export_group("What it gives every battle")
@export var battle_stardust := 0
@export var battle_lights := 0

@export_group("Growing")
@export var grows: StringName
@export var grow_sec := 30.0
@export var harvest := 1
## Now and then a harvest here comes up golden. AcademyData says how often.
@export var can_be_golden := false
## What comes along with every harvest once the building is this good, and how many.
@export var second_grows: StringName
@export var second_harvest := 0
@export var second_tier := 2

## The picture itself. RegionLoader has it ready when Floppy is near, and otherwise it is loaded now.
var sprite_texture: Texture2D:
	get:
		return load(picture)

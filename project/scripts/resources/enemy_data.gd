class_name EnemyData
extends Resource
## One kind of corrupted Familiar that needs cleansing.

@export var id: StringName
@export var display_name := ""
@export var base_blight := 40
@export var sec_per_space := 4.0

@export_group("Look")
@export var sprite_texture: Texture2D
## The healthy picture is fitted inside this space. The blighted one uses the same scale.
@export var sprite_size := Vector2(100, 100)
@export var blighted_texture: Texture2D
## Lines the two drawings up, in the picture's own pixels.
@export var blighted_shift_y := 0.0

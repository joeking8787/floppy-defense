class_name EnemyData
extends Resource
## One kind of corrupted Familiar that needs cleansing.

@export var id: StringName
@export var display_name := ""
@export var base_blight := 40
@export var sec_per_space := 4.0

@export_group("Look")
## 4 frames side by side, see PixelSprite. Both pictures line up exactly.
@export var sprite_texture: Texture2D
@export var blighted_texture: Texture2D

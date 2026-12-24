extends Sprite2D
## Fills the screen behind everything, whatever shape the screen is.

## Pixel art never shows its pixels smaller than the rest of the game. A painting can be any size.
@export var smallest := float(Art.PIXEL)


func _ready() -> void:
	get_viewport().size_changed.connect(_cover)
	_cover()


func _cover() -> void:
	var needed := get_viewport_rect().size / texture.get_size()
	scale = Vector2.ONE * maxf(smallest, maxf(needed.x, needed.y))

extends Sprite2D
## Fills the screen behind everything, whatever shape the screen is.


func _ready() -> void:
	get_viewport().size_changed.connect(_cover)
	_cover()


func _cover() -> void:
	var needed := get_viewport_rect().size / texture.get_size()
	scale = Vector2.ONE * maxf(Art.PIXEL, maxf(needed.x, needed.y))

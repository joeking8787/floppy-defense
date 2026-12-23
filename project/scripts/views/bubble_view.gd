class_name BubbleView
extends Node2D
## A rescued friend waiting in a bubble for Floppy.

const BUBBLE := preload("res://assets/sprites/bubble.png")
const LEAVING_SOON_SEC := 5.0

var bubble: Field.Bubble

var _time := randf() * 10
var _inside: Node2D


static func make(for_bubble: Field.Bubble) -> BubbleView:
	var view := BubbleView.new()
	view.bubble = for_bubble
	return view


func _ready() -> void:
	_inside = Node2D.new()
	add_child(_inside)
	_inside.add_child(FriendPicture.make(bubble.friend))
	var film := PixelSprite.new()
	film.texture = BUBBLE
	film.hframes = 2
	film.loop = [0, 1]
	film.step_sec = 0.4
	film.blinks = false
	film.scale = Art.PIXEL_SCALE * (CorruptedView.BIG.x if bubble.friend.big else 1.0)
	_inside.add_child(film)
	if bubble.friend.big or bubble.friend.shimmer:
		var tag := Label.new()
		tag.theme_type_variation = &"ForestLabel"
		tag.add_theme_font_size_override("font_size", 48)
		tag.text = "Shimmer!" if bubble.friend.shimmer else "Big!"
		tag.size = Vector2(300, 50)
		tag.position = Vector2(-150, -170)
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_inside.add_child(tag)


func _process(delta: float) -> void:
	_time += delta
	if not GameState.calm:
		_inside.position.y = Art.snap(sin(_time * 2.4) * 8) - 12
	# Fades slowly in and out when the friend is about to float home.
	modulate.a = 0.7 + 0.3 * cos(_time * 4) if bubble.left < LEAVING_SOON_SEC else 1.0


func float_away() -> void:
	set_process(false)
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position:y", position.y - 220, 1.1)
	tween.tween_property(self, "modulate:a", 0.0, 1.1)
	tween.chain().tween_callback(queue_free)

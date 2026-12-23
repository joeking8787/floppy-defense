class_name FriendPicture
extends Node2D
## A rescued friend, wherever they are: bigger if they are Big, golden if they Shimmer.

const GOLDEN := Color(1.25, 1.08, 0.62)
const GLOW := preload("res://assets/sprites/glow.png")


static func make(friend: Friend) -> FriendPicture:
	var picture := FriendPicture.new()
	if friend.shimmer:
		var halo := Sprite2D.new()
		halo.texture = GLOW
		halo.scale = Art.PIXEL_SCALE
		halo.modulate = Color(1, 0.89, 0.48, 0.7)
		picture.add_child(halo)
		picture.modulate = GOLDEN
	var sprite := PixelSprite.new()
	sprite.texture = friend.kind.sprite_texture
	sprite.hframes = 4
	sprite.scale = Art.PIXEL_SCALE
	picture.add_child(sprite)
	if friend.big:
		picture.scale = CorruptedView.BIG
	return picture


## "Big Shimmer Puffpaw", or whatever she calls them.
static func title(friend: Friend) -> String:
	var words := PackedStringArray()
	if friend.big:
		words.append("Big")
	if friend.shimmer:
		words.append("Shimmer")
	words.append(GameState.friend_name(friend))
	return " ".join(words)

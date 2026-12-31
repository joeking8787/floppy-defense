class_name IndoorPersonView
extends Node2D
## Someone inside a building whom she can talk to: its keeper, somebody with a few words, or a friend at a table with an
## order. It stands on their feet, and its bubble floats over everything.

const TILE := 64.0
const SHADE := Color("3b2415")
## Someone shorter than this has a smaller shadow.
const GROWN_UP := 200.0
## They wave when she comes this close, in the world.
const SEES := 260.0
## A finger can always hit them: about 64 on the screen, and a little more.
const LEAST_AREA := 116.0
const BUBBLE := 132.0
const FADE_SEC := 0.4
## A friend who got what they asked for waves this long before they go.
const THANKS_SEC := 1.2

## Null for a friend at a table.
var person: InteriorPersonData
## Whose order it is, or null for everybody else.
var order: Academy.Order
var slot := -1
## Where she stands to talk to them, in tiles.
var from: Vector2
var is_leaving := false
var bubble := Sprite2D.new()

var _picture: Person
var _time := randf() * 10


static func make(who: InteriorPersonData) -> IndoorPersonView:
	var view := IndoorPersonView.new()
	view.person = who
	view.from = who.from
	view._stand(load(who.picture), who.at)
	return view


static func at_table(asks: Academy.Order, number: int, map: InteriorData) -> IndoorPersonView:
	var view := IndoorPersonView.new()
	view.order = asks
	view.slot = number
	view.from = map.seats_from[number]
	view._stand(OrdersPanel.FACES[asks.from][1], map.seats[number])
	return view


func _stand(texture: Texture2D, at: Vector2) -> void:
	position = at * TILE
	_picture = Person.make(texture)
	_picture.waves_within = SEES
	var shadow := ContactShadow.make(Person.SHADOW * minf(1, Art.size(texture, Person.FRAMES).y / GROWN_UP))
	shadow.tint = SHADE
	add_child(shadow)
	add_child(_picture)
	bubble.hide()


func _process(delta: float) -> void:
	_time += delta
	var bounce := 0.0 if GameState.calm else absf(sin(_time * 3)) * -8
	bubble.position = position + Vector2(0, -Art.size(_picture.texture).y - BUBBLE * bubble.scale.y / 2 * 0.8 + bounce)


## `shown` is what they are about now, or null.
func show_bubble(shown: Texture2D, larger: float) -> void:
	bubble.visible = shown != null and not is_leaving
	if shown:
		Art.dress(bubble, shown)
		bubble.scale *= larger


func look_for(point: Vector2) -> void:
	# Seen from their own feet, as Person counts from where it stands.
	_picture.look_for(point - position)


func hop() -> void:
	_picture.wave(0.8)


## Where they are, for tapping them. In the world.
func area() -> Rect2:
	var size := Art.size(_picture.texture, Person.FRAMES)
	var all := Rect2(position - Vector2(size.x / 2, size.y), size)
	var more := (Vector2.ONE * LEAST_AREA - size).max(Vector2.ZERO) / 2
	return all.grow_individual(more.x, more.y, more.x, more.y)


func is_bubble_tapped(point: Vector2) -> bool:
	return bubble.visible and bubble.position.distance_to(point) < BUBBLE * bubble.scale.x


## Comes to the table once the friend before them has gone.
func arrive() -> void:
	modulate.a = 0
	var tween := create_tween()
	tween.tween_interval(THANKS_SEC + FADE_SEC)
	tween.tween_property(self, "modulate:a", 1.0, FADE_SEC)


func leave() -> void:
	is_leaving = true
	bubble.hide()
	_picture.wave(THANKS_SEC + FADE_SEC)
	var tween := create_tween()
	tween.tween_interval(THANKS_SEC)
	tween.tween_property(self, "modulate:a", 0.0, FADE_SEC)
	tween.tween_callback(bubble.queue_free)
	tween.tween_callback(queue_free)

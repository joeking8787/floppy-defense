class_name ResultPopup
extends PaperPopup
## How a battle ended: her stars and what they pay, or another try.

signal again_pressed
signal retry_pressed
signal academy_pressed

const STAR := preload("res://assets/painted/ui/item-star.webp")
const NOT_WON := Color(0.3, 0.22, 0.32, 0.35)

var _stars: Array[TextureRect] = []
var _won := 0


func _init(battle: Battle, bricks: int) -> void:
	super("You did it!" if battle.has_won else "The Glow Lantern went out", 720)
	if battle.has_won:
		_show_win(battle, bricks)
	else:
		add_text("Everything goes back to how it was when wave %d began,\nwith a little more light and Stardust to help." % battle.wave)
		_add_answer("Try wave %d again" % battle.wave, retry_pressed)
		_add_answer("Start the map again", again_pressed)


func _show_win(battle: Battle, bricks: int) -> void:
	_won = battle.stars()
	var row := add_row(24)
	for i in 3:
		var star := picture(STAR, 1, 9)
		star.pivot_offset = star.custom_minimum_size / 2
		star.modulate = NOT_WON
		_stars.append(star)
		row.add_child(star)
	add_text("%d of %d lights left in the Glow Lantern" % [battle.lights, battle.balance.lantern_lights], 38)
	var more: Array[String] = ["%s dinosaurs beaten" % Hud.amount(battle.beaten)]
	if battle.stars_seen:
		more.append("%d of %d wishing stars caught" % [battle.stars_caught, battle.stars_seen])
	add_text("\n".join(more))
	add_text("+%d Bricks for the Academy!" % bricks, 42)
	_add_answer("Play again", again_pressed)
	_add_answer("Go to the Academy", academy_pressed)


func _ready() -> void:
	if not _won:
		return
	var tween := create_tween()
	tween.tween_interval(0.3)
	for star in _stars.slice(0, _won):
		tween.tween_property(star, "modulate", Color.WHITE, 0.05)
		if not GameState.calm:
			tween.tween_property(star, "scale", Vector2(1.35, 1.35), 0.12)
			tween.tween_property(star, "scale", Vector2.ONE, 0.18)
		tween.tween_interval(0.15)


func _add_answer(text: String, chosen: Signal) -> void:
	var answer := func() -> void:
		close()
		chosen.emit()
	add_row().add_child(button(text, answer, Vector2(420, 84)))

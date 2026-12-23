extends Node
## What is true in the game right now. SaveManager stores it.

var defense: Defense
## Friends who have been cleansed and have come home.
var welcomed := 0
## True when the player's device asks for less movement.
var calm := false


func _ready() -> void:
	calm = OS.has_feature("web") and JavaScriptBridge.eval("matchMedia('(prefers-reduced-motion: reduce)').matches", true)
	start_new_game()


func start_new_game() -> void:
	welcomed = 0
	defense = _make_defense()
	for kind in Catalog.balance.starter_tray:
		defense.add_to_tray(Catalog.familiar(kind))


func to_save() -> Dictionary:
	return {"welcomed": welcomed, "familiars": defense.familiars_to_save()}


func from_save(saved: Dictionary) -> void:
	welcomed = int(saved.get("welcomed", 0))
	defense = _make_defense()
	defense.load_familiars(saved.get("familiars", []))


func _make_defense() -> Defense:
	var fresh := Defense.new(Catalog.balance)
	# Counted when the cleanse happens, not when the flight home ends, so closing the game mid-flight loses nobody.
	fresh.cleansed.connect(func(_target: Defense.Corrupted) -> void: welcomed += 1)
	return fresh

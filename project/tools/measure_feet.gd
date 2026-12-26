extends SceneTree
## Finds where every painted thing at the Academy touches the ground, for its shadow and for who stands in front.
## Run it after adding or repainting one. A test fails when it was forgotten.
##   godot --headless --path project --script res://tools/measure_feet.gd


func _initialize() -> void:
	# The game's classes need its autoloads, which a script like this one only has once it is running.
	_measure.call_deferred()


func _measure() -> void:
	var feet: GDScript = load("res://scripts/views/feet.gd")
	var data: Resource = load("res://scripts/resources/feet_data.gd").new()
	var pictures: Dictionary = feet.standing()
	for picture: String in pictures:
		data.feet[picture] = feet.measure(load(picture), pictures[picture])
		if data.feet[picture].z > 1:
			print("%s has %d empty pixels below its foot, so it stands that much lower now." % [picture, data.feet[picture].z])
	for picture: String in feet.grounded():
		data.edges[picture] = feet.measure_edge(load(picture), pictures[picture])
	data.edges.sort()
	data.feet.sort()
	ResourceSaver.save(data, feet.DATA)
	print("Measured %d pictures." % pictures.size())
	quit()

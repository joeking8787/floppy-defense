@tool
extends EditorScript
## For a scene put together by hand: moves each picture so that its node stands at its painted foot, and stays where it was
## on the screen. Open the scene, then File > Run in the script editor. Undo with Ctrl+Z.
##
## The scenery of the Academy doesn't need this: Feet.stand does it as the map is read.


func _run() -> void:
	var root := EditorInterface.get_edited_scene_root()
	if not root:
		printerr("Open a scene first.")
		return
	var undo := EditorInterface.get_editor_undo_redo()
	undo.create_action("Stand pictures on their feet")
	var moved := 0
	for node in root.find_children("*", "Sprite2D"):
		var sprite := node as Sprite2D
		# Only what is sorted: a direct child of a node with Y Sort on.
		var parent := sprite.get_parent() as CanvasItem
		if not sprite.texture or not parent or not parent.y_sort_enabled or sprite.vframes > 1:
			continue
		var tall := sprite.texture.get_height()
		var lift := Feet.measure(sprite.texture, sprite.hframes).z - tall / 2.0 - (0.0 if sprite.centered else -tall / 2.0)
		if is_equal_approx(sprite.offset.y, lift):
			continue
		var place := sprite.position + (Vector2(0, sprite.offset.y - lift) * sprite.scale).rotated(sprite.rotation)
		undo.add_do_property(sprite, &"offset", Vector2(sprite.offset.x, lift))
		undo.add_undo_property(sprite, &"offset", sprite.offset)
		undo.add_do_property(sprite, &"position", place)
		undo.add_undo_property(sprite, &"position", sprite.position)
		moved += 1
		print("%s stands on its foot now" % root.get_path_to(sprite))
	undo.commit_action()
	print("%d pictures changed." % moved)

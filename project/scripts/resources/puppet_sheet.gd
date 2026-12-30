class_name PuppetSheet
extends Resource
## The painted pieces of one hero, all in one picture. tools/make_painted_art.py makes the picture and this file.

## Pixels for each unit of a puppet, and the ink round a piece in pixels. Keep in step with tools/make_painted_art.py.
const DETAIL := 0.7
const LINE := 9.0

@export var picture: Texture2D
## Fewer than DETAIL for someone who is only ever drawn small.
@export var detail := DETAIL
## Where each piece is. The same piece as flat ink is half the picture lower.
@export var cells: Dictionary[StringName, Rect2] = {}


## The ink round a piece in the pixels of this picture.
func line() -> float:
	return LINE * detail / DETAIL

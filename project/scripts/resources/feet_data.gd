class_name FeetData
extends Resource
## Where each painted thing touches the ground. tools/measure_feet.gd measures the pictures and writes this file.

## For each picture, in its own pixels: the left and right end of its foot in one frame, and how much is empty below it.
@export var feet: Dictionary[String, Vector3] = {}

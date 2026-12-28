class_name QuestData
extends Resource
## One task in Olivia's Quest Book, with every word that is said about it.
##
## A line is who says it and what: "mushy: Soup for everybody!". Who can talk is in OrdersPanel.FACES.
## {family} is the name she gave the family of the task.

## The files store its number, so a new one goes last.
enum Goal { SEND_ORDER, BUILD, SHUT_PORTAL, RESCUE, MEND }

@export var id: StringName
@export var number := 1
@export var title := ""
## What the book says about it.
@export_multiline var book := ""

@export_group("What finishes it")
@export var goal := Goal.SEND_ORDER
## The building or bridge to mend, or the family to bring home. Nothing for the rest.
@export var target: StringName
## The place at the Academy where she can do it.
@export var place: StringName

@export_group("Its picture")
@export var picture: Texture2D
@export var frames := 1
## Which of the frames is shown.
@export var frame := 0

@export_group("What her friends say")
@export var before: PackedStringArray
@export var after: PackedStringArray


static func speaker(line: String) -> StringName:
	return StringName(line.get_slice(": ", 0))


static func words(line: String) -> String:
	return line.substr(line.find(": ") + 2)

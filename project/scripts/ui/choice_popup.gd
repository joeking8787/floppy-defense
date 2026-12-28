class_name ChoicePopup
extends PaperPopup
## A few words and a big button for each answer.

## The room for whoever talks, and for what they say.
const SPEAKER := Vector2(420, 250)
const SPEECH := Vector2(560, 190)


func _init(title: String, details := "") -> void:
	super(title, 620)
	if details:
		add_text(details)


func add_picture(texture: Texture2D, frames: int, pixel := 4) -> TextureRect:
	var shown := picture(texture, frames, pixel)
	_page.add_child(shown)
	return shown


## What somebody says. Every one is the same size, so the button stays under her finger from one to the next.
static func speech(who: StringName, words: String) -> ChoicePopup:
	var face: Array = OrdersPanel.FACES[who]
	var popup := ChoicePopup.new(face[0])
	popup.add_row().add_child(fitted(face[1], face[2] if face.size() > 2 else Person.FRAMES, 0, SPEAKER))
	var said := popup.add_text(words, 32)
	said.autowrap_mode = TextServer.AUTOWRAP_WORD
	said.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	said.custom_minimum_size = SPEECH
	return popup


func add_answer(answer: String, action := Callable(), enabled := true) -> Button:
	var made := button(answer, _answer.bind(action), Vector2(420, 76))
	made.disabled = not enabled
	add_row().add_child(made)
	return made


func _answer(action: Callable) -> void:
	close()
	if action:
		action.call()

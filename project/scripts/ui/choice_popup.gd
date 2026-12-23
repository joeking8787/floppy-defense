class_name ChoicePopup
extends PaperPopup
## A few words and a big button for each answer.


func _init(title: String, details := "") -> void:
	super(title, 620)
	if details:
		add_text(details)


func add_picture(texture: Texture2D, frames: int, pixel := 4) -> TextureRect:
	var shown := picture(texture, frames, pixel)
	_page.add_child(shown)
	return shown


func add_answer(answer: String, action := Callable(), enabled := true) -> Button:
	var made := button(answer, _answer.bind(action), Vector2(420, 76))
	made.disabled = not enabled
	add_row().add_child(made)
	return made


func _answer(action: Callable) -> void:
	close()
	if action:
		action.call()

class_name ChoicePopup
extends PaperPopup
## A question with a big button for each answer.


func _init(title: String, details := "") -> void:
	super(title, 620)
	if details:
		add_text(details)


## A picture with a button under it.
func add_friend(friend: Friend, details: String, answer: String, action: Callable) -> void:
	var row: HBoxContainer = _page.get_node_or_null("Friends")
	if not row:
		row = add_row(28)
		row.name = "Friends"
	var card := VBoxContainer.new()
	row.add_child(card)
	card.add_child(picture(friend.kind.sprite_texture, 4, 5 if friend.big else 4))
	var label := Label.new()
	label.text = "%s\n%s" % [FriendPicture.title(friend), details]
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card.add_child(label)
	card.add_child(button(answer, _answer.bind(action), Vector2(280, 76)))


func add_answer(answer: String, action := Callable()) -> void:
	add_row().add_child(button(answer, _answer.bind(action), Vector2(380, 76)))


func _answer(action: Callable) -> void:
	close()
	if action:
		action.call()

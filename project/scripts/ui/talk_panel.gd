class_name TalkPanel
extends SidePanel
## A picture, a few words and one big button.

var _words: Label
var _button: Button
var _price: Label


## `shown` can be null where the words need the room.
func _init(for_spot: Academy.Spot, title: String, shown: Control, words: String) -> void:
	super(for_spot, title)
	if shown:
		add_row().add_child(shown)
	_words = add_words(words, 32)


## More to read, under the rest.
func add_line(text: String) -> void:
	add_words(text, 28)


## Something to pay for with Bricks.
func add_price(price: int) -> void:
	var row := add_row()
	row.add_child(PaperPopup.picture(OrdersPanel.BRICK, 1, 4))
	_price = PaperPopup.line("", 42)
	row.add_child(_price)
	_price.set_meta("price", price)


## `is_ready` says whether it can be pressed now.
func add_action(text: String, action: Callable, is_ready := Callable()) -> void:
	_button = add_button(text, action)
	if is_ready:
		_button.set_meta("ready", is_ready)
	_process(0)


func _process(_delta: float) -> void:
	if _price:
		_price.text = "%d/%d" % [mini(GameState.academy.bricks, _price.get_meta("price")), _price.get_meta("price")]
	if _button and _button.has_meta("ready"):
		_button.disabled = not (_button.get_meta("ready") as Callable).call()

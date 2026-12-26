class_name UpdatePopup
extends PaperPopup
## Looks for a newer game and opens it. The page around the game does the work: `updates` in web_template/index.html.

## What to say for each state the page can be in.
const WORDS := {
	"looking": "Looking for a newer game...",
	"getting": "Getting the newest game.\nThis can take a minute.",
	"ready": "Here it comes!",
	"newest": "You have the newest game.",
	"offline": "Can't look right now.\nIs the iPad on the internet?",
	"failed": "It didn't all arrive.\nTry again in a little while.",
}

var _words: Label
var _again: Button


func _init() -> void:
	super("Updates", 700)
	_words = add_text(WORDS["looking"])
	_words.custom_minimum_size.y = 110
	_words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_text("Version %s. Saved games always stay." % _ask_page("updates.version"), 26)
	var row := add_row()
	_again = button("Download again", _get_again, Vector2(300, 84))
	row.add_child(_again)
	row.add_child(button("Done", close, Vector2(300, 84)))


func _ready() -> void:
	_ask_page("void updates.check()")


func _process(_delta: float) -> void:
	var state := _ask_page("updates.state")
	_words.text = WORDS.get(state, WORDS["looking"])
	_again.disabled = state not in ["newest", "failed"]
	if state == "ready":
		set_process(false)
		_ask_page("updates.use()")


func _get_again() -> void:
	_ask_page("void updates.again()")


## Opens a newer game that has already arrived, unless that was only just done.
static func use_if_ready() -> void:
	_ask_page("updates.state === 'ready' && !updates.justUsed() && updates.use()")


static func _ask_page(script: String) -> String:
	return str(JavaScriptBridge.eval(script, true)) if OS.has_feature("web") else ""

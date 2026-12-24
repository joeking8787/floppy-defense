class_name ObservatoryPanel
extends SidePanel
## The Star Observatory: the way to the Lumari Book, and new kinds of Lumari to invite with Bricks.

signal book_pressed
signal invite_pressed(kind: FamiliarData)

var _invites: Dictionary[FamiliarData, Button] = {}


func _init(for_spot: Academy.Spot) -> void:
	super(for_spot, for_spot.data.display_name)
	add_button("Lumari Book", func() -> void: book_pressed.emit())
	for kind in GameState.kinds_to_meet():
		_add_kind(kind)


func _add_kind(kind: FamiliarData) -> void:
	var row := add_row(18)
	row.add_child(PaperPopup.framed(PaperPopup.picture(kind.tier_textures[0], FamiliarData.POSES, 2.6), Color("f0cf7a"), 6))
	var words := VBoxContainer.new()
	words.custom_minimum_size.x = 300
	words.add_theme_constant_override("separation", 0)
	row.add_child(words)
	words.add_child(PaperPopup.line(kind.display_name, 38))
	var about := PaperPopup.line(kind.about, 28)
	about.autowrap_mode = TextServer.AUTOWRAP_WORD
	words.add_child(about)
	if kind.id in GameState.kinds:
		return
	if not GameState.map_stars.has(kind.opens_after):
		add_words("Win %s to meet them" % Catalog.battle_map(kind.opens_after).display_name, 32)
		return
	var price := add_row()
	price.add_child(PaperPopup.picture(OrdersPanel.BRICK, 1, 3))
	price.add_child(PaperPopup.line(str(kind.invite_price), 42))
	_invites[kind] = add_button("Invite!", func() -> void: invite_pressed.emit(kind))
	_process(0)


func _process(_delta: float) -> void:
	for kind in _invites:
		_invites[kind].disabled = not GameState.can_invite(kind)

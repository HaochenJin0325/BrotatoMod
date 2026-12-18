extends Popup

signal fused(character)

const Rules = preload("res://mods-unpacked/BrotatoMod-HeroEditor/hero_editor_rules.gd")
const TitleFont = preload("res://resources/fonts/actual/base/font_40_outline_thick.tres")
const NameFont = preload("res://resources/fonts/actual/base/font_32_outline.tres")
const BodyFont = preload("res://resources/fonts/actual/base/font_26_outline.tres")
const SmallFont = preload("res://resources/fonts/actual/base/font_22.tres")
const COLORS = [Color("85d6ff"), Color("ffa68a"), Color("ffda78")]
const WIDTH := 1920.0
const HEIGHT := 1080.0

var _stage := Control.new()
var _choices := []
var _selected := [0, 1]
var _side := 0
var _player := 0
var _cards := []
var _icons := []
var _icon_styles := []
var _fusion: CharacterData
var _hint := Label.new()
var _grid := GridContainer.new()
var _scroll := ScrollContainer.new()
var _zh := false
var _confirm: Button
var _back: Button


func open(choices: Array, player: int, panel: Control, background: Texture) -> void:
	_choices = choices
	_selected[1] = min(1, choices.size() - 1)
	_player = player
	_zh = TranslationServer.get_locale().begins_with("zh")
	popup_exclusive = true
	var bg := TextureRect.new()
	bg.texture = background
	bg.expand = true
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.modulate = Color(0.64, 0.64, 0.64)
	add_child(bg)
	bg.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	add_child(_stage)
	_stage.rect_size = Vector2(WIDTH, HEIGHT)
	_back = _button(_stage, "返回" if _zh else "Back", Rect2(62, 30, 202, 62))
	_back.connect("pressed", self, "hide")
	_label(_stage, "角色融合" if _zh else "Hero Fusion", Rect2(600, 10, 720, 72), TitleFont)
	_confirm = _button(_stage, "确认融合" if _zh else "Fuse", Rect2(1656, 30, 202, 62), Color("427939"))
	_confirm.connect("pressed", self, "_accept")
	# Take a clean copy of the game's visual, without the previous selection's sprites.
	var template = load(panel.filename).instance()
	var visual = template.get_node("%CharacterVisual")
	for i in range(3):
		_cards.append(_card(i, visual))
	template.free()
	_label(_stage, "A   /   D", Rect2(62, 118, 556, 60), BodyFont).modulate = COLORS[0]
	_label(_stage, "J   /   L", Rect2(1302, 118, 556, 60), BodyFont).modulate = COLORS[1]
	_build_roster()
	_refresh()
	get_viewport().connect("size_changed", self, "_fit")
	popup(Rect2(Vector2.ZERO, get_viewport_rect().size))
	_fit()
	_cards[0].pick.grab_focus()


func _fit() -> void:
	var size := get_viewport_rect().size
	rect_position = Vector2.ZERO
	rect_size = size
	var zoom: float = min(size.x / WIDTH, size.y / HEIGHT)
	_stage.rect_scale = Vector2.ONE * zoom
	_stage.rect_position = (size - _stage.rect_size * zoom) * 0.5


func _box(fill: Color, edge: Color, border: int, radius: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = edge
	style.set_border_width_all(border)
	style.set_corner_radius_all(radius)
	return style


func _place(parent: Control, node: Control, bounds: Rect2) -> void:
	parent.add_child(node)
	node.rect_position = bounds.position
	node.rect_size = bounds.size


func _label(parent: Control, caption: String, bounds: Rect2, font: Font) -> Label:
	var label := Label.new()
	label.add_font_override("font", font)
	label.text = caption
	label.clip_text = true
	label.align = Label.ALIGN_CENTER
	label.valign = Label.VALIGN_CENTER
	_place(parent, label, bounds)
	return label


func _button(parent: Control, caption: String, bounds: Rect2, fill := Color("292624")) -> Button:
	var button := Button.new()
	button.text = caption
	button.add_font_override("font", NameFont)
	button.add_stylebox_override("normal", _box(fill, Color("100e0c"), 4, 13))
	button.add_stylebox_override("hover", _box(fill.lightened(0.17), Color.white, 4, 13))
	button.add_stylebox_override("pressed", _box(fill.darkened(0.25), Color.white, 4, 13))
	button.add_stylebox_override("focus", _box(Color.transparent, Color.white, 3, 13))
	_place(parent, button, bounds)
	return button


func _card(index: int, visual: Control) -> Dictionary:
	var result := index == 2
	var frame := Panel.new()
	var x: int = [62, 1302, 661][index]
	_place(_stage, frame, Rect2(x, 88 if result else 186, 598 if result else 556, 576 if result else 478))
	var heading := _label(frame, "", Rect2(16, 8, frame.rect_size.x - 32, 58), NameFont)
	heading.modulate = COLORS[index]
	var pick := _button(frame, "", Rect2(157, 68, 284, 196) if result else Rect2(149, 68, 258, 176))
	pick.add_stylebox_override("normal", _box(Color("191513"), Color("100e0c"), 4, 14))
	pick.rect_clip_content = true
	if result:
		pick.focus_mode = Control.FOCUS_NONE
		pick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pick.disabled = true
		pick.add_stylebox_override("disabled", pick.get_stylebox("normal"))
	else:
		pick.connect("pressed", self, "_activate", [index])
		pick.hint_tooltip = "点击更换角色" if _zh else "Click to choose a character"
		for direction in [-1, 1]:
			var arrow := _button(frame, "", Rect2(36 if direction < 0 else 442, 120, 78, 72))
			var chevron := Line2D.new()
			chevron.width = 7
			chevron.default_color = COLORS[index]
			chevron.begin_cap_mode = Line2D.LINE_CAP_ROUND
			chevron.end_cap_mode = Line2D.LINE_CAP_ROUND
			chevron.points = PoolVector2Array([Vector2(-7, -14), Vector2(7, 0), Vector2(-7, 14)])
			chevron.position = Vector2(39, 36)
			chevron.scale.x = direction
			arrow.add_child(chevron)
			arrow.connect("pressed", self, "_step", [index, direction])
	var view = visual.duplicate()
	pick.add_child(view)
	view.set_anchors_and_margins_preset(Control.PRESET_TOP_LEFT)
	view.rect_position = pick.rect_size * 0.5 + Vector2(0, 14)
	view.rect_scale = Vector2.ONE * (1.53 if result else 1.35)
	view.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tile = view.get_node("TileMap")
	tile.get_node("Outline").mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile.tile_set.tile_set_texture(0, RunData.get_background().get_tiles_sprite())
	tile.get_node("Outline").modulate = RunData.get_background().outline_color
	var rig = view.get_node("CharacterAnimation")
	rig.position = Vector2(0, -44)
	var anim = rig.get_node("AnimationPlayer")
	anim.play("idle")
	anim.advance(index * 0.29)
	var rim := Panel.new()
	rim.add_stylebox_override("panel", _box(Color.transparent, Color("100e0c"), 5, 12))
	rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_place(pick, rim, Rect2(Vector2.ZERO, pick.rect_size))
	var details := RichTextLabel.new()
	details.bbcode_enabled = true
	details.add_font_override("normal_font", SmallFont)
	details.add_constant_override("line_separation", 4)
	details.scroll_active = true
	_place(frame, details, Rect2(26, 278 if result else 260, frame.rect_size.x - 52, 277 if result else 197))
	return {"frame":frame, "pick":pick, "heading":heading, "details":details,
		"actor":rig.get_node("Character"), "sprites":[]}


func _build_roster() -> void:
	_hint.add_font_override("font", BodyFont)
	_hint.align = Label.ALIGN_CENTER
	_hint.valign = Label.VALIGN_CENTER
	_place(_stage, _hint, Rect2(64, 672, 1792, 54))
	_scroll.scroll_horizontal_enabled = false
	_place(_stage, _scroll, Rect2(81, 734, 1770, 336))
	_grid.columns = 21
	for color in COLORS:
		_icon_styles.append(_box(color.darkened(0.44), color, 5, 12))
	_icon_styles.append(_box(Color("514b45"), Color("110f0e"), 3, 12))
	_grid.add_constant_override("hseparation", 8)
	_grid.add_constant_override("vseparation", 8)
	_scroll.add_child(_grid)
	for i in _choices.size():
		var character = _choices[i]
		var button := Button.new()
		button.rect_min_size = Vector2(76, 76)
		button.hint_tooltip = tr(character.name)
		button.add_stylebox_override("hover", _box(Color("a99e8b"), Color.white, 4, 12))
		button.add_stylebox_override("focus", _box(Color.transparent, Color.white, 4, 12))
		var icon := TextureRect.new()
		icon.texture = character.get_icon()
		icon.expand = true
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_place(button, icon, Rect2(5, 5, 66, 66))
		button.connect("pressed", self, "_select", [i])
		button.connect("focus_entered", _scroll, "ensure_control_visible", [button])
		_grid.add_child(button)
		_icons.append(button)


func _activate(side: int) -> void:
	_side = side
	_highlight()


func _step(side: int, direction: int) -> void:
	_side = side
	_selected[side] = wrapi(_selected[side] + direction, 0, _choices.size())
	_refresh()


func _select(index: int) -> void:
	_selected[_side] = index
	_side = 1 - _side
	_refresh()


func _highlight() -> void:
	for i in range(3):
		var active := i == _side or i == 2
		var frame = _cards[i].frame
		frame.add_stylebox_override("panel", _box(Color("382e1e") if i == 2 else Color("211e1c"), COLORS[i] if active else Color("110f0e"), 5, 22))
	for i in _icons.size():
		var side := _selected.find(i)
		if _selected[0] == i and _selected[1] == i:
			side = 2
		_icons[i].add_stylebox_override("normal", _icon_styles[side if side >= 0 else 3])
	_hint.modulate = COLORS[_side]
	if _zh:
		_hint.text = "点击头像选择左侧角色" if _side == 0 else "点击头像选择右侧角色"
	else:
		_hint.text = "Choose the left character" if _side == 0 else "Choose the right character"


func _refresh() -> void:
	var first = _choices[_selected[0]]
	var second = _choices[_selected[1]]
	_fusion = Rules.make_fusion(first, second)
	_render(_cards[0], first)
	_render(_cards[1], second)
	_render(_cards[2], _fusion)
	_highlight()


func _render(card: Dictionary, character: CharacterData) -> void:
	if card.get("character") == character:
		return
	card.character = character
	card.heading.text = tr(character.name)
	card.heading.add_font_override("font", NameFont if NameFont.get_string_size(card.heading.text).x <= 518 else SmallFont)
	for sprite in card.sprites:
		sprite.free()
	card.sprites.clear()
	var parts := []
	for part in character.item_appearances:
		if part != null and (part.is_character_appearance or not ProgressData.settings.no_item_appearance):
			parts.append(part)
	parts.sort_custom(Sorter, "sort_depth_ascending")
	var behind := 0
	for part in parts:
		var sprite := Sprite.new()
		sprite.texture = part.get_sprite()
		card.actor.add_child(sprite)
		card.sprites.append(sprite)
		if part.depth < -1:
			card.actor.move_child(sprite, behind)
			behind += 1
	var details: RichTextLabel = card.details
	details.clear()
	for effect in character.effects:
		if effect == null or effect is EffectOption:
			continue
		match effect.custom_key_hash:
			Keys.starting_weapon_hash, Keys.starting_item_hash, Keys.cursed_starting_item_hash, Keys.cursed_starting_weapon_hash:
				continue
		var line: String = effect.get_text(_player, true)
		if line != "" and line != "[EMPTY]":
			if not details.text.empty():
				details.newline()
			var icon = effect.get_icon(_player) if ProgressData.settings.effects_icons_in_description else null
			if icon != null:
				details.add_image(icon, 18, 18)
				details.add_text("  ")
			else:
				details.add_text("•  ")
			details.append_bbcode(line)
	if details.text.empty():
		details.add_text("无被动效果" if _zh else "No passive effects")
	details.scroll_to_line(0)


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action("ui_cancel"):
		get_tree().set_input_as_handled()
		if event.is_action_released("ui_cancel"):
			hide()
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.scancode:
			KEY_A, KEY_D:
				_step(0, -1 if event.scancode == KEY_A else 1)
			KEY_J, KEY_L:
				_step(1, -1 if event.scancode == KEY_J else 1)
			_:
				return
		get_tree().set_input_as_handled()


func _accept() -> void:
	if not visible or _fusion == null:
		return
	hide()
	emit_signal("fused", _fusion)

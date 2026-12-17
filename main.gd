extends Control
## Tarot: pick a topic, choose 1-3 cards, press Pick, then tap a card to read it.
## The whole UI is built in code, so the project is just a few text files.

const CardsData = preload("res://cards_data.gd")
const ArtData = preload("res://art_data.gd")

const CREAM := Color("ece6d8")
const INK := Color("17120f")
const BG := Color("050505")
const SURFACE := Color("101010")
const LINE := Color("2a2a2a")
const MUTED := Color("8c877c")
const NUM_INK := Color("4a443a")

const TOPIC_TITLES := {"love": "Love", "career": "Career", "self": "Self", "other": "Open question"}
const POSITIONS := {1: [""], 2: ["You", "The path"], 3: ["Past", "Present", "Future"]}

var topic := ""
var count := 0
var reading_id := 0
var selected_card: Control = null

var font: Font
var art_textures: Array[Texture2D] = []
var back_texture: Texture2D

var screens := {}
var topic_label: Label
var pick_btn: Button
var count_buttons: Array[Button] = []
var spread: HBoxContainer
var hint_label: Label
var detail_box: VBoxContainer
var detail_name: Label
var detail_kw: Label
var detail_desc: Label
var detail_topic: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(BG)
	var win := get_window()
	win.title = "Tarot"
	win.min_size = Vector2i(700, 620)

	var sys := SystemFont.new()
	sys.font_names = PackedStringArray(["Inter", "Segoe UI", "Helvetica Neue", "Arial"])
	font = sys
	var th := Theme.new()
	th.default_font = font
	th.default_font_size = 16
	theme = th

	for b64 in ArtData.ART:
		art_textures.append(_texture_from_b64(b64))
	back_texture = _texture_from_b64(ArtData.ART_BACK)

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_topic_screen()
	_build_count_screen()
	_build_reveal_screen()
	_show_screen("topic", false)


# ---------- helpers ----------

func _texture_from_b64(b64: String) -> Texture2D:
	var img := Image.new()
	var err := img.load_png_from_buffer(Marshalls.base64_to_raw(b64))
	if err != OK:
		push_error("Could not decode card art")
		return null
	return ImageTexture.create_from_image(img)


func _label(text: String, size: int, color: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 560
	return l


func _box(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	return s


func _style_button(b: Button, normal: StyleBox, hover: StyleBox, pressed: StyleBox, disabled: StyleBox) -> void:
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", disabled)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND


func _choice_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 90)
	b.add_theme_font_size_override("font_size", 20)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, CREAM)
	_style_button(b, _box(SURFACE, LINE, 1, 14), _box(SURFACE, CREAM, 1, 14), _box(Color("1a1a1a"), CREAM, 1, 14), _box(SURFACE, LINE, 1, 14))
	return b


func _primary_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(180, 50)
	b.add_theme_font_size_override("font_size", 15)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, BG)
	b.add_theme_color_override("font_disabled_color", Color("6b675f"))
	_style_button(b, _box(CREAM, CREAM, 0, 25), _box(Color("ffffff"), CREAM, 0, 25), _box(CREAM, CREAM, 0, 25), _box(Color("2a2a28"), LINE, 0, 25))
	return b


func _ghost_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(140, 38)
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", MUTED)
	b.add_theme_color_override("font_hover_color", CREAM)
	b.add_theme_color_override("font_pressed_color", CREAM)
	var n := _box(Color(0, 0, 0, 0), LINE, 1, 19)
	var h := _box(Color(0, 0, 0, 0), MUTED, 1, 19)
	_style_button(b, n, h, h, n)
	return b


func _screen_root(name: String) -> Control:
	var root := Control.new()
	root.name = name
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	screens[name] = root
	return root


func _centered_column(root: Control, separation := 26) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", separation)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(col)
	return col


func _show_screen(name: String, animate := true) -> void:
	for k in screens:
		screens[k].visible = (k == name)
	if animate:
		var s: Control = screens[name]
		s.modulate.a = 0.0
		create_tween().tween_property(s, "modulate:a", 1.0, 0.3)


# ---------- screen 1: topic ----------

func _build_topic_screen() -> void:
	var col := _centered_column(_screen_root("topic"))
	col.add_child(_label("T A R O T", 12, CREAM))
	col.add_child(_label("What are you asking about?", 30, CREAM))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 14)
	col.add_child(grid)
	for key in ["love", "career", "self", "other"]:
		var b := _choice_button(String(key).capitalize())
		b.pressed.connect(_on_topic.bind(key))
		grid.add_child(b)


func _on_topic(key: String) -> void:
	topic = key
	count = 0
	topic_label.text = String(TOPIC_TITLES[key]).to_upper()
	for b in count_buttons:
		b.button_pressed = false
	pick_btn.disabled = true
	_show_screen("count")


# ---------- screen 2: how many + pick ----------

func _build_count_screen() -> void:
	var root := _screen_root("count")
	var back := _ghost_button("←  Back")
	back.custom_minimum_size = Vector2(100, 36)
	back.position = Vector2(20, 20)
	back.pressed.connect(func(): _show_screen("topic"))
	root.add_child(back)

	var col := _centered_column(root)
	topic_label = _label("", 12, CREAM)
	col.add_child(topic_label)
	col.add_child(_label("How many cards?", 30, CREAM))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)

	var group := ButtonGroup.new()
	group.allow_unpress = true
	var subs := {1: "a single answer", 2: "you & the path", 3: "past · present · future"}
	for n in [1, 2, 3]:
		var b := _choice_button("")
		b.custom_minimum_size = Vector2(200, 116)
		b.toggle_mode = true
		b.button_group = group
		var inner := VBoxContainer.new()
		inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		inner.alignment = BoxContainer.ALIGNMENT_CENTER
		inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inner.add_child(_label(str(n), 38, CREAM))
		inner.add_child(_label(subs[n], 12, MUTED))
		b.add_child(inner)
		b.pressed.connect(_on_count.bind(n))
		row.add_child(b)
		count_buttons.append(b)

	pick_btn = _primary_button("P I C K")
	pick_btn.disabled = true
	pick_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pick_btn.pressed.connect(_on_pick)
	col.add_child(pick_btn)


func _on_count(n: int) -> void:
	count = n
	pick_btn.disabled = false


func _on_pick() -> void:
	if count < 1:
		return
	var deck := range(CardsData.CARDS.size())
	deck.shuffle()
	_reveal(deck.slice(0, count))


# ---------- screen 3: reveal ----------

func _build_reveal_screen() -> void:
	var root := _screen_root("reveal")
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 32)
	margin.add_theme_constant_override("margin_top", 24)
	margin.add_theme_constant_override("margin_bottom", 20)
	root.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	margin.add_child(col)

	spread = HBoxContainer.new()
	spread.alignment = BoxContainer.ALIGNMENT_CENTER
	spread.add_theme_constant_override("separation", 28)
	spread.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spread)

	var info := CenterContainer.new()
	info.custom_minimum_size.y = 150
	col.add_child(info)
	var stack := VBoxContainer.new()
	info.add_child(stack)

	hint_label = _label("Tap a card to read its meaning", 13, MUTED)
	stack.add_child(hint_label)

	detail_box = VBoxContainer.new()
	detail_box.add_theme_constant_override("separation", 8)
	detail_box.visible = false
	stack.add_child(detail_box)
	detail_name = _label("", 20, CREAM)
	detail_kw = _label("", 11, CREAM)
	detail_desc = _label("", 15, CREAM, true)
	detail_topic = _label("", 14, MUTED, true)
	for l in [detail_name, detail_kw, detail_desc, detail_topic]:
		detail_box.add_child(l)

	var again := _ghost_button("New reading")
	again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	again.pressed.connect(func():
		reading_id += 1
		_show_screen("topic"))
	col.add_child(again)


func _reveal(indexes: Array) -> void:
	reading_id += 1
	var this_reading := reading_id
	selected_card = null
	detail_box.visible = false
	hint_label.visible = true
	for c in spread.get_children():
		c.queue_free()

	var labels: Array = POSITIONS[indexes.size()]
	for i in indexes.size():
		var slot := _make_slot(int(indexes[i]), String(labels[i]))
		spread.add_child(slot)
		var card: Control = slot.get_child(0)
		get_tree().create_timer(0.5 + i * 0.45).timeout.connect(func():
			if this_reading == reading_id and is_instance_valid(card):
				_flip(card))
	_show_screen("reveal")


func _make_slot(card_index: int, position_text: String) -> VBoxContainer:
	var slot := VBoxContainer.new()
	slot.add_theme_constant_override("separation", 12)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var data: Dictionary = CardsData.CARDS[card_index]
	var card := Control.new()
	card.custom_minimum_size = Vector2(176, 300)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_default_cursor_shape = Control.CURSOR_ARROW
	card.set_meta("flipped", false)
	card.set_meta("card_index", card_index)
	card.resized.connect(func(): card.pivot_offset = card.size / 2.0)
	slot.add_child(card)

	# Back (face down)
	var back := PanelContainer.new()
	back.add_theme_stylebox_override("panel", _padded(_box(Color("0c0c0c"), CREAM, 1, 14), 6))
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var back_img := TextureRect.new()
	back_img.texture = back_texture
	back_img.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	back_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back_img.stretch_mode = TextureRect.STRETCH_SCALE
	back.add_child(back_img)
	card.add_child(back)

	# Front (face up)
	var front := PanelContainer.new()
	front.add_theme_stylebox_override("panel", _front_style(false, false))
	front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	front.visible = false
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	front.add_child(v)
	v.add_child(_label(String(data["num"]), 12, NUM_INK))
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _padded(_box(INK, INK, 0, 0), 2))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var art := TextureRect.new()
	art.texture = art_textures[card_index]
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.custom_minimum_size = Vector2(160, 220)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_SCALE
	frame.add_child(art)
	v.add_child(frame)
	v.add_child(_label(String(data["name"]), 14, INK))
	card.add_child(front)

	card.set_meta("front", front)
	card.set_meta("back", back)
	_ignore_mouse(back)
	_ignore_mouse(front)

	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if card.get_meta("flipped"):
				_select(card))
	card.mouse_entered.connect(func(): _hover(card, true))
	card.mouse_exited.connect(func(): _hover(card, false))

	var pos := _label(position_text, 11, MUTED)
	pos.custom_minimum_size.y = 14
	slot.add_child(pos)
	return slot


func _padded(s: StyleBoxFlat, margin: int) -> StyleBoxFlat:
	s.set_content_margin_all(margin)
	return s


func _front_style(hover: bool, selected: bool) -> StyleBoxFlat:
	var border := CREAM
	var width := 0
	if selected:
		border = Color("ffffff")
		width = 2
	elif hover:
		border = MUTED
		width = 2
	var s := _box(CREAM, border, width, 14)
	s.set_content_margin_all(8)
	s.content_margin_top = 10
	s.content_margin_bottom = 12
	if selected:
		s.shadow_color = Color(0.93, 0.9, 0.85, 0.28)
		s.shadow_size = 16
	return s


func _ignore_mouse(n: Node) -> void:
	if n is Control:
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for c in n.get_children():
		_ignore_mouse(c)


func _hover(card: Control, on: bool) -> void:
	if not card.get_meta("flipped") or card == selected_card:
		return
	card.get_meta("front").add_theme_stylebox_override("panel", _front_style(on, false))
	card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on else Control.CURSOR_ARROW


func _flip(card: Control) -> void:
	var tw := create_tween()
	tw.tween_property(card, "scale:x", 0.0, 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		if is_instance_valid(card):
			card.get_meta("back").visible = false
			card.get_meta("front").visible = true)
	tw.tween_property(card, "scale:x", 1.0, 0.18).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(func():
		if is_instance_valid(card):
			card.set_meta("flipped", true))


func _select(card: Control) -> void:
	if is_instance_valid(selected_card):
		selected_card.get_meta("front").add_theme_stylebox_override("panel", _front_style(false, false))
	selected_card = card
	card.get_meta("front").add_theme_stylebox_override("panel", _front_style(false, true))

	var data: Dictionary = CardsData.CARDS[int(card.get_meta("card_index"))]
	hint_label.visible = false
	detail_name.text = data["name"]
	detail_kw.text = String(data["kw"]).to_upper()
	detail_desc.text = data["desc"]
	detail_topic.text = data[topic]
	detail_box.visible = true
	detail_box.modulate.a = 0.0
	create_tween().tween_property(detail_box, "modulate:a", 1.0, 0.3)

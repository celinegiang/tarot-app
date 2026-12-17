extends Control
## Tarot: pick a topic, choose 1-3 cards, press pick, then click a card to read it.
## The UI is built in code. Art lives in window.png, divider.png and cards/*.png.

const CardsData = preload("res://cards_data.gd")

const INK := Color("4a2f33")
const ROSE := Color("dc9aa8")
const PINK := Color("f4d8dc")
const CARDP := Color("ecc9cf")
const CREAM := Color("f8eddd")

const TOPIC_TITLES := {"love": "LOVE", "career": "CAREER", "self": "SELF", "other": "ANYTHING ELSE"}
const POSITIONS := {1: [""], 2: ["YOU", "THE PATH"], 3: ["PAST", "PRESENT", "FUTURE"]}
const CARD_W := 176.0
const CARD_H := 264.0
const S := 1.76 # card pixels per card art unit (card art is 100 x 150 units)

var topic := ""
var count := 0
var reading_id := 0
var selected_card: Control = null

var title_font: Font
var bold_font: Font
var thin_font: Font
var name_font: Font
var back_texture: Texture2D

var screens := {}
var topic_label: Label
var pick_btn: Button
var count_buttons: Array[Button] = []
var spread: HBoxContainer
var hint_label: Label
var detail_box: VBoxContainer
var detail_name: Label
var detail_text: Label


func _ready() -> void:
	RenderingServer.set_default_clear_color(PINK)
	get_window().title = "Tarot"

	title_font = load("res://fonts/UnifrakturCook.ttf")
	bold_font = _system_font(700)
	thin_font = _system_font(400)
	var fv := FontVariation.new()
	fv.base_font = thin_font
	fv.spacing_glyph = 1
	name_font = fv
	back_texture = load("res://cards/card_back.png")

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := TextureRect.new()
	frame.texture = load("res://window.png")
	frame.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	frame.stretch_mode = TextureRect.STRETCH_SCALE
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(frame)

	_build_topic_screen()
	_build_count_screen()
	_build_reveal_screen()
	_show_screen("topic", false)


# ---------- helpers ----------

func _system_font(weight: int) -> Font:
	var f := SystemFont.new()
	f.font_names = PackedStringArray(["Times New Roman", "Times", "Liberation Serif", "Georgia", "serif"])
	f.font_weight = weight
	return f


func _label(text: String, size: int, font: Font, wrap := false, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 600
	return l


func _box(bg: Color, border: Color, border_w: int, radius: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(border_w)
	s.set_corner_radius_all(radius)
	return s


func _style_button(b: Button, normal: StyleBox, hover: StyleBox, pressed: StyleBox) -> void:
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font", bold_font)
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(c, INK)


func _choice_button(text: String, size: Vector2, font_size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", font_size)
	_style_button(b, _box(CREAM, INK, 2, 9), _box(CARDP, INK, 2, 9), _box(CARDP, INK, 3, 9))
	return b


func _pill_button(text: String, size: Vector2, font_size: int, fill: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = size
	b.add_theme_font_size_override("font_size", font_size)
	var r := int(size.y / 2.0)
	_style_button(b, _box(fill, INK, 2, r), _box(fill.lightened(0.25), INK, 2, r), _box(fill.darkened(0.08), INK, 2, r))
	return b


func _screen_root(name: String) -> Control:
	var root := Control.new()
	root.name = name
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.visible = false
	add_child(root)
	screens[name] = root
	return root


func _centered_column(root: Control, separation := 22) -> VBoxContainer:
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(center)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", separation)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(col)
	return col


func _divider() -> TextureRect:
	var d := TextureRect.new()
	d.texture = load("res://divider.png")
	d.custom_minimum_size = Vector2(320, 30)
	d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return d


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
	col.add_child(_label("Tarot", 64, title_font))
	col.add_child(_label("What are you asking about?", 40, title_font))
	col.add_child(_divider())
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 18)
	col.add_child(grid)
	for key in ["love", "career", "self", "other"]:
		var b := _choice_button(key, Vector2(220, 68), 30)
		b.pressed.connect(_on_topic.bind(key))
		grid.add_child(b)


func _on_topic(key: String) -> void:
	topic = key
	count = 0
	topic_label.text = TOPIC_TITLES[key]
	for b in count_buttons:
		b.button_pressed = false
	_show_screen("count")


# ---------- screen 2: how many + pick ----------

func _build_count_screen() -> void:
	var root := _screen_root("count")
	var back := Button.new()
	back.text = "‹ back"
	back.flat = true
	back.position = Vector2(60, 56)
	back.add_theme_font_override("font", bold_font)
	back.add_theme_font_size_override("font_size", 20)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		back.add_theme_color_override(c, INK)
	back.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	back.focus_mode = Control.FOCUS_NONE
	back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	back.pressed.connect(func(): _show_screen("topic"))
	root.add_child(back)

	var col := _centered_column(root)
	topic_label = _label("", 16, bold_font)
	col.add_child(topic_label)
	col.add_child(_label("How many cards?", 46, title_font))
	col.add_child(_divider())

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)

	var group := ButtonGroup.new()
	group.allow_unpress = true
	for n in [1, 2, 3]:
		var b := _choice_button(str(n), Vector2(150, 104), 58)
		b.toggle_mode = true
		b.button_group = group
		b.pressed.connect(_on_count.bind(n))
		row.add_child(b)
		count_buttons.append(b)

	pick_btn = _pill_button("pick", Vector2(170, 56), 28, ROSE)
	pick_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	pick_btn.pressed.connect(_on_pick)
	col.add_child(pick_btn)


func _on_count(n: int) -> void:
	count = n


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
		margin.add_theme_constant_override("margin_" + side, 70)
	margin.add_theme_constant_override("margin_top", 58)
	margin.add_theme_constant_override("margin_bottom", 50)
	root.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	margin.add_child(col)

	spread = HBoxContainer.new()
	spread.alignment = BoxContainer.ALIGNMENT_CENTER
	spread.add_theme_constant_override("separation", 46)
	spread.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(spread)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 158)
	var ps := _box(CREAM, INK, 2, 9)
	ps.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", ps)
	col.add_child(panel)
	var inner := CenterContainer.new()
	panel.add_child(inner)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	inner.add_child(stack)
	hint_label = _label("Click a card to read its meaning", 18, bold_font)
	stack.add_child(hint_label)
	detail_box = VBoxContainer.new()
	detail_box.add_theme_constant_override("separation", 6)
	detail_box.visible = false
	stack.add_child(detail_box)
	detail_name = _label("", 36, title_font)
	detail_text = _label("", 19, bold_font, true)
	detail_box.add_child(detail_name)
	detail_box.add_child(detail_text)

	var again := _pill_button("new reading", Vector2(190, 44), 20, CREAM)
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
	slot.add_theme_constant_override("separation", 10)
	slot.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var data: Dictionary = CardsData.CARDS[card_index]
	var card := Control.new()
	card.custom_minimum_size = Vector2(CARD_W, CARD_H)
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.set_meta("flipped", false)
	card.set_meta("card_index", card_index)
	card.resized.connect(func(): card.pivot_offset = card.size / 2.0)
	slot.add_child(card)

	var ring := Panel.new()
	ring.position = Vector2(-7, -7)
	ring.size = Vector2(CARD_W + 14, CARD_H + 14)
	ring.add_theme_stylebox_override("panel", _box(Color(0, 0, 0, 0), ROSE, 5, 12))
	ring.visible = false
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(ring)

	var back := TextureRect.new()
	back.texture = back_texture
	back.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	back.stretch_mode = TextureRect.STRETCH_SCALE
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	card.add_child(back)

	var front := Control.new()
	front.visible = false
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var face := TextureRect.new()
	face.texture = load("res://cards/card_%d.png" % card_index)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_SCALE
	face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	front.add_child(face)
	var num := _label(String(data["num"]), 13, thin_font)
	num.position = Vector2(0, 3.0 * S)
	num.size = Vector2(CARD_W, 12.0 * S)
	front.add_child(num)
	var nm := _label(String(data["name"]).to_upper(), 12 if String(data["name"]).length() > 14 else 14, name_font)
	nm.position = Vector2(0, 126.0 * S)
	nm.size = Vector2(CARD_W, 16.0 * S)
	nm.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	front.add_child(nm)
	card.add_child(front)

	card.set_meta("front", front)
	card.set_meta("back", back)
	card.set_meta("ring", ring)

	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if card.get_meta("flipped"):
				_select(card))
	card.mouse_entered.connect(func():
		if card.get_meta("flipped"):
			card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND)

	var pos := _label(position_text, 15, bold_font)
	pos.custom_minimum_size.y = 20
	slot.add_child(pos)
	return slot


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
		selected_card.get_meta("ring").visible = false
	selected_card = card
	card.get_meta("ring").visible = true

	var data: Dictionary = CardsData.CARDS[int(card.get_meta("card_index"))]
	hint_label.visible = false
	detail_name.text = data["name"]
	detail_text.text = data[topic]
	detail_box.visible = true
	detail_box.modulate.a = 0.0
	create_tween().tween_property(detail_box, "modulate:a", 1.0, 0.3)

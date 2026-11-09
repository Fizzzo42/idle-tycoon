class_name UI
extends RefCounted
## Style helpers: chunky rounded cartoon boxes and buttons.

const INK := Color("2b1d0e")
const FONT := preload("res://fonts/LilitaOne-Regular.ttf")

static func sb(col: Color, radius := 14, border := 3, border_col := INK, shadow := 4) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(radius)
	s.set_border_width_all(border)
	s.border_color = border_col
	if shadow > 0:
		s.shadow_color = Color(0, 0, 0, 0.28)
		s.shadow_size = 0
		s.shadow_offset = Vector2(0, shadow)
		s.shadow_size = 1
	s.anti_aliasing = true
	s.content_margin_left = 10; s.content_margin_right = 10
	s.content_margin_top = 4; s.content_margin_bottom = 4
	return s

static func style_button(b: Button, col: Color, font_size := 20, radius := 16) -> void:
	var normal := sb(col, radius)
	normal.border_width_bottom = 6
	var hover := sb(col.lightened(0.12), radius); hover.border_width_bottom = 6
	var pressed := sb(col.darkened(0.12), radius); pressed.border_width_bottom = 3
	pressed.content_margin_top = 7
	var dis := sb(Color("a7a9ac"), radius); dis.border_width_bottom = 6; dis.border_color = Color("5f6368")
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hover)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("hover_pressed", pressed)
	b.add_theme_stylebox_override("disabled", dis)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", font_size)
	for k in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(k, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color("eeeeee"))
	b.add_theme_color_override("font_outline_color", INK)
	b.add_theme_constant_override("outline_size", 6)
	b.focus_mode = Control.FOCUS_NONE
	squish(b)

## springy press animation
static func squish(c: Control) -> void:
	c.resized.connect(func(): c.pivot_offset = c.size * 0.5)
	c.pivot_offset = c.size * 0.5
	if c is BaseButton:
		c.button_down.connect(func(): _tw(c, 0.92, 0.06))
		c.button_up.connect(func(): _tw(c, 1.0, 0.25, true))

static func _tw(c: Control, sc: float, t: float, back := false) -> void:
	if not c.is_inside_tree(): return
	var tw := c.create_tween()
	tw.tween_property(c, "scale", Vector2.ONE * sc, t).set_trans(Tween.TRANS_BACK if back else Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

static func label(text: String, size := 20, col := Color.WHITE, outline := 6, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var l := Label.new()
	l.text = text
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_override("font", FONT)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if outline > 0:
		l.add_theme_color_override("font_outline_color", INK)
		l.add_theme_constant_override("outline_size", outline)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

class_name UI
extends RefCounted
## Style d'interface sobre et militaire (sombre, angulaire, accent orange).

const ACCENT := Color("#e8892b")
const OLIVE := Color("#4a5238")
const TEXT := Color("#dfe3d2")
const MUTED := Color("#8f9684")


static func sb(col: Color, border: Color = OLIVE, bl: int = 2, bw: int = 2) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.set_corner_radius_all(2)
	s.border_color = border
	s.border_width_left = bl
	s.border_width_right = bw
	s.border_width_top = bw
	s.border_width_bottom = bw
	s.content_margin_left = 18
	s.content_margin_right = 18
	s.content_margin_top = 8
	s.content_margin_bottom = 8
	return s


static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 26
	for cls in ["Button", "OptionButton"]:
		t.set_stylebox("normal", cls, sb(Color(0.11, 0.13, 0.10, 0.92), OLIVE, 6, 1))
		t.set_stylebox("hover", cls, sb(Color(0.16, 0.19, 0.14, 0.95), ACCENT, 6, 1))
		t.set_stylebox("pressed", cls, sb(Color(0.07, 0.08, 0.06, 0.98), ACCENT, 6, 1))
		t.set_stylebox("focus", cls, StyleBoxEmpty.new())
		t.set_font_size("font_size", cls, 26)
		t.set_color("font_color", cls, TEXT)
		t.set_color("font_hover_color", cls, Color.WHITE)
		t.set_color("font_pressed_color", cls, ACCENT)
	t.set_stylebox("normal", "LineEdit", sb(Color(0.05, 0.06, 0.05, 0.95), OLIVE, 2, 2))
	t.set_stylebox("focus", "LineEdit", sb(Color(0.08, 0.09, 0.07, 0.95), ACCENT, 2, 2))
	t.set_font_size("font_size", "LineEdit", 26)
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_placeholder_color", "LineEdit", MUTED)
	t.set_font_size("font_size", "Label", 26)
	t.set_color("font_color", "Label", TEXT)
	t.set_stylebox("panel", "PopupMenu", sb(Color(0.06, 0.07, 0.05, 0.98), OLIVE, 2, 2))
	t.set_stylebox("hover", "PopupMenu", sb(Color(0.2, 0.23, 0.16, 1.0), ACCENT, 4, 0))
	t.set_font_size("font_size", "PopupMenu", 26)
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	return t


static func label(parent: Node, text: String, size: int = 26, col: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_constant_override("outline_size", 3)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


static func button(parent: Node, text: String, cb: Callable, w: int = 400, h: int = 58) -> Button:
	var b := Button.new()
	b.text = text.to_upper()
	b.custom_minimum_size = Vector2(w, h)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT if w >= 300 else HORIZONTAL_ALIGNMENT_CENTER
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


static func rule(parent: Node, w: int = 320) -> ColorRect:
	var r := ColorRect.new()
	r.color = ACCENT
	r.custom_minimum_size = Vector2(w, 3)
	parent.add_child(r)
	return r

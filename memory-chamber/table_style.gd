extends RefCounted

const GROUND := Color("#111216")
const PLATE := Color("#24282e")
const EDGE := Color("#53565d")
const SILVER := Color("#ece9e3")
const ASH := Color("#b5b3b4")
const WINE := Color("#642435")
const ROSE := Color("#e6a3ab")
const BRASS := Color("#d6b991")

static func title_font() -> SystemFont:
	var face := SystemFont.new()
	face.font_names = PackedStringArray(["Cormorant Garamond", "Baskerville", "Noto Serif", "Times New Roman", "Nanum Myeongjo"])
	face.font_weight = 500
	return face

static func box(fill: Color, radius: int, edge := Color.TRANSPARENT, width := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(radius)
	style.corner_detail = 8
	style.set_border_width_all(width)
	style.border_color = edge
	return style

static func font(weight: int) -> SystemFont:
	var face := SystemFont.new()
	face.font_names = PackedStringArray(["Atkinson Hyperlegible Next", "Apple SD Gothic Neo", "Malgun Gothic", "Noto Sans CJK KR", "Arial"])
	face.font_weight = weight
	return face

static func place(item: Control, bounds: Rect2) -> void:
	item.position = bounds.position
	item.size = bounds.size

static func label(parent: Control, value: String, bounds: Rect2, pixels: int, tint: Color, face: Font, alignment := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var item := Label.new()
	item.mouse_filter = Control.MOUSE_FILTER_IGNORE
	item.text = value
	item.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	item.horizontal_alignment = alignment
	item.add_theme_color_override("font_color", tint)
	item.add_theme_font_size_override("font_size", pixels)
	item.add_theme_font_override("font", face)
	parent.add_child(item)
	place(item, bounds)
	return item

static func button(parent: Control, value: String, bounds: Rect2, fill: Color, tint: Color, face: Font, pixels := 16) -> Button:
	var item := Button.new()
	item.text = value
	item.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	item.add_theme_font_override("font", face)
	item.add_theme_font_size_override("font_size", pixels)
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color"]:
		item.add_theme_color_override(state, tint)
	item.add_theme_color_override("font_disabled_color", ASH)
	item.add_theme_stylebox_override("normal", box(fill, 3, fill.lightened(0.22), 1))
	item.add_theme_stylebox_override("hover", box(fill.lightened(0.12), 3, tint, 2))
	item.add_theme_stylebox_override("pressed", box(fill.darkened(0.09), 3))
	item.add_theme_stylebox_override("disabled", box(Color("#34353a"), 3, EDGE, 1))
	item.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, 3, BRASS, 1))
	parent.add_child(item)
	place(item, bounds)
	return item

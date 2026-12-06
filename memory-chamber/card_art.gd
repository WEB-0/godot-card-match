extends Sprite2D

const Style = preload("res://table_style.gd")
const TILE := Rect2(-60, -60, 120, 120)
var pair_id := 0
var face_up := false
var numeral_font: Font

func paint(id: int, front: bool, font: Font) -> void:
	pair_id = id
	face_up = front
	numeral_font = font
	queue_redraw()

func _diamond(center: Vector2, radius: float, tint: Color) -> void:
	var points := PackedVector2Array([Vector2.UP, Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP])
	for i in points.size():
		points[i] = center + points[i] * radius
	draw_polyline(points, tint, 1.4, true)

func _draw() -> void:
	if not numeral_font:
		return
	draw_style_box(Style.box(Color("#101014"), 3), Rect2(-60, -57, 120, 120))
	if face_up:
		draw_style_box(Style.box(Color("#e4e1d8"), 3, Color("#f7f4ea"), 2), TILE)
		draw_rect(TILE.grow(-6), Color("#827d74"), false, 1)
		draw_string(numeral_font, Vector2(-52, 19), "%02d" % (pair_id + 1), HORIZONTAL_ALIGNMENT_CENTER, 104, 57, Color("#211f23"))
		var ink := Color("#6f3440")
		draw_line(Vector2(-15, 36), Vector2(-5, 36), ink, 1)
		_diamond(Vector2(0, 36), 3, ink)
		draw_line(Vector2(5, 36), Vector2(15, 36), ink, 1)
	else:
		draw_style_box(Style.box(Color("#2b3038"), 3, Color("#84868b"), 1), TILE)
		draw_rect(TILE.grow(-5), Color("#45484e"), false, 1)
		var silver := Color("#b4b1ae")
		var shadow := Color("#63646c")
		_diamond(Vector2.ZERO, 30, shadow)
		_diamond(Vector2.ZERO, 24, silver)
		_diamond(Vector2(0, -6), 12, silver)
		_diamond(Vector2(0, 6), 12, silver)
		for axis: Vector2 in [Vector2.UP, Vector2.DOWN]:
			draw_line(axis * 33, axis * 40, shadow, 1, true)
		for sign_x in [-1, 1]:
			for sign_y in [-1, 1]:
				var p := Vector2(sign_x * 48, sign_y * 48)
				draw_line(p, p - Vector2(sign_x * 7, 0), silver, 1)
				draw_line(p, p - Vector2(0, sign_y * 7), silver, 1)

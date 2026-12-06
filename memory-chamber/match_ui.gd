extends Control

const Style = preload("res://table_style.gd")
const HERO = preload("res://cards/chamber.jpg")
const BOARD := Rect2(68, 88, 504, 504)
const PADDING := 7.0

signal mode_selected(side: int)
signal menu_requested
signal hint_requested
signal replay_requested

var regular := Style.font(500)
var bold := Style.font(750)
var serif := Style.title_font()
var hint_mark: Label
var hint_caption: Label
var result_line: Panel
var menu: Control
var hud: Control
var result: Control
var mode_name: Label
var clock_label: Label
var pairs_label: Label
var feedback: Label
var hint: Button
var result_title: Label
var result_stats: Label
var retry: Button
var classic: Button
var columns := 4
var total_pairs := 8
var found := 0
var showing_board := false

static func slot_rect(side: int, index: int) -> Rect2:
	var step := (BOARD.size.x - PADDING * 2.0) / side
	var col := index % side
	var row := floori(float(index) / side)
	return Rect2(BOARD.position + Vector2.ONE * PADDING + Vector2(col, row) * step, Vector2.ONE * step)

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu = _layer()
	hud = _layer()
	result = _layer()
	_build_menu()
	_build_hud()
	_build_result()

func _layer() -> Control:
	var layer := Control.new()
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return layer

func _panel(parent: Control, bounds: Rect2, fill: Color, radius: int) -> Panel:
	var panel := Panel.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", Style.box(fill, radius))
	parent.add_child(panel)
	Style.place(panel, bounds)
	return panel

func _build_menu() -> void:
	var scene_photo := TextureRect.new()
	scene_photo.texture = HERO
	scene_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	scene_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	scene_photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	scene_photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(scene_photo)
	Style.place(scene_photo, Rect2(0, 0, 640, 317))
	var heading := Style.label(menu, "MEMORY\nCHAMBER", Rect2(29, 53, 347, 151), 53, Style.SILVER, serif)
	heading.add_theme_constant_override("line_spacing", -11)
	Style.label(menu, "기억의 방", Rect2(33, 215, 150, 36), 22, Style.SILVER, regular)
	_panel(menu, Rect2(33, 268, 48, 2), Style.ROSE, 0)
	_panel(menu, Rect2(0, 316, 640, 1), Style.EDGE, 0)
	Style.label(menu, "게임 선택", Rect2(29, 326, 125, 40), 20, Style.SILVER, bold)
	Style.label(menu, "제한 시간 안에 같은 숫자의 짝을 찾으세요.", Rect2(148, 326, 462, 40), 15, Style.ASH, regular, HORIZONTAL_ALIGNMENT_RIGHT)
	classic = _mode_tile(4, Rect2(30, 378, 282, 171), Style.PLATE, "클래식", "8쌍   /   60초")
	_mode_tile(5, Rect2(326, 378, 284, 171), Color("#38262e"), "챌린지", "12쌍   /   100초   /   힌트 1회")
	_panel(menu, Rect2(30, 579, 580, 1), Style.EDGE, 0)
	Style.label(menu, "제작 - 김가현(여의도중)   /   융합과학교육원 - 디지털재산", Rect2(26, 589, 588, 34), 12, Style.ASH, regular, HORIZONTAL_ALIGNMENT_CENTER)

func _mode_tile(side: int, bounds: Rect2, fill: Color, title: String, details: String) -> Button:
	var tile := Style.button(menu, "", bounds, fill, Style.SILVER, bold)
	tile.tooltip_text = title + " 시작"
	tile.accessibility_name = tile.tooltip_text
	var tint := Style.BRASS if side == 4 else Style.ROSE
	_panel(tile, Rect2(1, 1, 3, bounds.size.y - 2), tint, 0)
	Style.label(tile, "%d × %d" % [side, side], Rect2(19, 7, 191, 64), 47, Style.SILVER, serif)
	Style.label(tile, "↗", Rect2(bounds.size.x - 52, 18, 34, 32), 22, tint, regular, HORIZONTAL_ALIGNMENT_CENTER)
	_panel(tile, Rect2(21, 79, bounds.size.x - 42, 1), fill.lightened(0.19), 0)
	Style.label(tile, title, Rect2(21, 90, 235, 35), 21, Style.SILVER, bold)
	Style.label(tile, details, Rect2(21, 130, 255, 25), 15, Style.ASH, regular)
	tile.pressed.connect(func(): mode_selected.emit(side))
	return tile

func _build_hud() -> void:
	var back := Style.button(hud, "‹  난이도", Rect2(20, 20, 92, 42), Style.PLATE, Style.SILVER, bold)
	back.pressed.connect(func(): menu_requested.emit())
	mode_name = Style.label(hud, "", Rect2(126, 13, 145, 53), 24, Style.SILVER, bold)
	pairs_label = Style.label(hud, "", Rect2(281, 18, 163, 43), 18, Style.SILVER, bold, HORIZONTAL_ALIGNMENT_RIGHT)
	var clock_panel := _panel(hud, Rect2(461, 15, 159, 52), Style.PLATE, 2)
	Style.label(clock_panel, "남은 시간", Rect2(13, 0, 68, 52), 13, Style.SILVER, regular)
	clock_label = Style.label(clock_panel, "", Rect2(78, 0, 70, 52), 22, Style.BRASS, bold, HORIZONTAL_ALIGNMENT_RIGHT)
	feedback = Style.label(hud, "", Rect2(14, 597, 612, 33), 15, Style.ASH, regular, HORIZONTAL_ALIGNMENT_CENTER)
	hint = Style.button(hud, "", Rect2(), Style.WINE, Style.SILVER, bold)
	hint.accessibility_name = "힌트 1회"
	hint_mark = Style.label(hint, "◇", Rect2(2, 4, 82, 39), 33, Style.BRASS, serif, HORIZONTAL_ALIGNMENT_CENTER)
	hint_caption = Style.label(hint, "힌트 1회", Rect2(1, 45, 84, 29), 16, Style.SILVER, bold, HORIZONTAL_ALIGNMENT_CENTER)
	hint.tooltip_text = "남은 카드를 1초 동안 공개합니다"
	hint.pressed.connect(func(): hint_requested.emit())

func _build_result() -> void:
	var shade := ColorRect.new()
	shade.color = Color("#0b0b10dc")
	result.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := _panel(result, Rect2(94, 170, 452, 292), Color("#24252a"), 4)
	result_line = _panel(panel, Rect2(34, 17, 384, 2), Style.BRASS, 0)
	result_title = Style.label(panel, "", Rect2(25, 22, 402, 66), 40, Style.SILVER, serif, HORIZONTAL_ALIGNMENT_CENTER)
	result_stats = Style.label(panel, "", Rect2(20, 91, 412, 40), 18, Style.ASH, regular, HORIZONTAL_ALIGNMENT_CENTER)
	retry = Style.button(panel, "다시 플레이", Rect2(34, 151, 384, 51), Style.WINE, Style.SILVER, bold)
	retry.pressed.connect(func(): replay_requested.emit())
	var back := Style.button(panel, "난이도 선택", Rect2(34, 212, 384, 48), Style.PLATE, Style.SILVER, bold)
	back.pressed.connect(func(): menu_requested.emit())
	retry.focus_next = retry.get_path_to(back)
	back.focus_next = back.get_path_to(retry)
	retry.focus_previous = retry.get_path_to(back)
	back.focus_previous = back.get_path_to(retry)

func show_menu() -> void:
	showing_board = false
	menu.show()
	hud.hide()
	result.hide()
	classic.grab_focus()
	queue_redraw()

func show_round(side: int, pairs: int) -> void:
	showing_board = true
	columns = side
	total_pairs = pairs
	menu.hide()
	result.hide()
	hud.show()
	mode_name.text = "클래식  4×4" if side == 4 else "챌린지  5×5"
	feedback.text = "첫 번째 카드를 골라주세요."
	hint.visible = side == 5
	if hint.visible:
		Style.place(hint, slot_rect(5, 12).grow(-6.0))
		hint_mark.text = "◇"
		hint_caption.text = "힌트 1회"
		hint.accessibility_name = "힌트 1회"
		hint.disabled = false
		hint.tooltip_text = "남은 카드를 1초 동안 공개합니다"
	set_progress(0)

func mark_hint_used() -> void:
	hint_mark.text = "—"
	hint_caption.text = "사용 완료"
	hint.accessibility_name = "힌트 사용 완료"

func set_progress(count: int) -> void:
	found = count
	pairs_label.text = "찾은 짝   %d / %d" % [found, total_pairs]
	queue_redraw()

func set_clock(seconds: int) -> void:
	clock_label.text = "%d:%02d" % [floori(seconds / 60.0), seconds % 60]
	clock_label.add_theme_color_override("font_color", Color("#ff9a89") if seconds <= 10 else Style.BRASS)

func show_result(won: bool, seconds: int, attempts: int) -> void:
	result_title.text = "매치 성공" if won else "시간 종료"
	result_line.add_theme_stylebox_override("panel", Style.box(Style.BRASS if won else Style.ROSE, 0))
	result_stats.text = "%d / %d쌍   ·   %d번 시도   ·   %d초 소요" % [found, total_pairs, attempts, seconds]
	hud.hide()
	result.show()
	retry.grab_focus()

func _draw() -> void:
	if not showing_board:
		return
	draw_rect(Rect2(22, 77, 596, 3), Style.EDGE)
	if found > 0:
		draw_rect(Rect2(22, 77, 596.0 * found / total_pairs, 3), Style.ROSE)

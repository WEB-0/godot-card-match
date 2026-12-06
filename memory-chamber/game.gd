extends Node2D

const CARD_SCENE := preload("res://card.tscn")
const MatchUI = preload("res://match_ui.gd")
const Style = preload("res://table_style.gd")

enum Phase { MENU, PLAY, COMPARE, PEEK, RESULT }

@export var time_limit := 60
@export var challenge_time_limit := 100

@onready var ui: MatchUI = $Ui/MatchUI
@onready var sfx: Sfx = $Sfx
@onready var countdown: Timer = $Countdown
@onready var board: Node2D = $Board

var phase := Phase.MENU
var round_id := 0
var side := 4
var total_pairs := 8
var matches := 0
var attempts := 0
var time_left := 0
var limit := 60
var hint_used := false
var flipped: Array[Card] = []

func _ready() -> void:
	countdown.timeout.connect(_on_countdown_timeout)
	ui.mode_selected.connect(start_game)
	ui.menu_requested.connect(show_menu)
	ui.replay_requested.connect(func(): start_game(side))
	ui.hint_requested.connect(_use_hint)
	show_menu()

func _clear_round() -> void:
	round_id += 1
	countdown.stop()
	flipped.clear()
	for child in board.get_children():
		board.remove_child(child)
		child.queue_free()

func show_menu() -> void:
	_clear_round()
	phase = Phase.MENU
	ui.show_menu()
	queue_redraw()

func start_game(size_choice: int) -> void:
	_clear_round()
	side = size_choice
	total_pairs = 8 if side == 4 else 12
	limit = time_limit if side == 4 else challenge_time_limit
	time_left = limit
	matches = 0
	attempts = 0
	hint_used = false
	phase = Phase.PLAY
	ui.show_round(side, total_pairs)
	ui.set_clock(time_left)
	var deck: Array[int] = []
	for id in total_pairs:
		deck.append(id)
		deck.append(id)
	deck.shuffle()
	for index in side * side:
		if side == 5 and index == 12:
			continue
		var card := CARD_SCENE.instantiate() as Card
		var cell := MatchUI.slot_rect(side, index)
		card.pair_id = deck.pop_back()

		card.face_font = ui.serif
		card.position = cell.get_center()
		card.scale = Vector2.ONE * ((cell.size.x - 10.0) / 120.0)
		board.add_child(card)
		card.clicked.connect(_on_card_clicked)
	countdown.start()
	queue_redraw()

func _on_card_clicked(card: Card) -> void:
	if phase != Phase.PLAY or card.is_face_up or card.is_matched:
		return
	card.show_front()
	sfx.play_flip()
	flipped.append(card)
	if flipped.size() == 1:
		ui.feedback.text = "짝이 되는 카드를 골라주세요."
		return
	phase = Phase.COMPARE
	attempts += 1
	ui.hint.disabled = true
	var matched := flipped[0].pair_id == flipped[1].pair_id
	var token := round_id
	if matched:
		sfx.play_match()
		ui.feedback.text = "한 쌍을 찾았어요!"
		if matches + 1 == total_pairs:
			countdown.stop()
	else:
		sfx.play_miss()
		ui.feedback.text = "두 카드의 위치를 기억해 두세요."
	await get_tree().create_timer(0.35 if matched else 0.8).timeout
	if token != round_id or phase != Phase.COMPARE:
		return
	for selected in flipped:
		if matched:
			selected.vanish()
		else:
			selected.show_back()
	flipped.clear()
	if matched:
		matches += 1
		ui.set_progress(matches)
	if matches == total_pairs:
		_finish(true)
	else:
		phase = Phase.PLAY
		ui.hint.disabled = hint_used
		ui.feedback.text = "다음 짝을 찾아보세요."

func _use_hint() -> void:
	if side != 5 or phase != Phase.PLAY or hint_used:
		return
	phase = Phase.PEEK
	hint_used = true
	ui.hint.disabled = true
	ui.mark_hint_used()
	ui.hint.tooltip_text = "이번 판의 힌트를 사용했습니다"
	ui.feedback.text = "카드의 위치를 기억하세요!"
	sfx.play_flip()
	var revealed: Array[Card] = []
	for card: Card in board.get_children():
		if not card.is_matched and not card.is_face_up:
			card.show_front()
			revealed.append(card)
	var token := round_id
	await get_tree().create_timer(1.0).timeout
	if token != round_id or phase != Phase.PEEK:
		return
	for card in revealed:
		card.show_back()
	phase = Phase.PLAY
	ui.feedback.text = "짝이 되는 카드를 골라주세요." if not flipped.is_empty() else "다음 짝을 찾아보세요."

func _on_countdown_timeout() -> void:
	if phase == Phase.MENU or phase == Phase.RESULT:
		return
	time_left -= 1
	ui.set_clock(time_left)
	if time_left == 0:
		_finish(false)

func _finish(won: bool) -> void:
	countdown.stop()
	phase = Phase.RESULT
	ui.show_result(won, limit - time_left, attempts)

func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 640), Style.GROUND)
	if phase == Phase.MENU:
		return
	draw_style_box(Style.box(Color("#3a3e44"), 4, Style.EDGE, 1), MatchUI.BOARD)
	for index in side * side:
		var slot := MatchUI.slot_rect(side, index).grow(-5.0)
		draw_style_box(Style.box(Color("#1d2025"), 3, Color("#42454a"), 1), slot)

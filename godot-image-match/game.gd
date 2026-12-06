extends Node2D

const CARD_SCENE := preload("res://card.tscn")

const GRID_COLUMNS := 4
const GRID_ROWS := 4
const CARD_SIZE := 128
const CARD_GAP := 8

const MATCH_DELAY := 0.35    # 짝이 맞았을 때 잠깐 보여주는 시간
const MISS_DELAY := 0.8      # 틀렸을 때 다시 덮기까지 기다리는 시간

@export var front_textures: Array[Texture2D] = []    # 카드 앞면 8종류
@export var time_limit := 60

@onready var sfx: Sfx = $Sfx
@onready var countdown: Timer = $Countdown
@onready var time_label: Label = $Ui/TimeLabel
@onready var result_label: Label = $Ui/ResultLabel
@onready var retry_button: Button = $Ui/RetryButton

var flipped: Array[Card] = []    # 지금 앞면이 보이는 카드 (최대 2장)
var pairs_left := 0              # 남은 짝의 수
var time_left := 0
var is_busy := false             # 판정 중에는 클릭을 막는다


func _ready() -> void:
	countdown.timeout.connect(_on_countdown_timeout)
	retry_button.pressed.connect(_on_retry_pressed)
	start_game()


func start_game() -> void:
	result_label.hide()
	retry_button.hide()
	time_left = time_limit
	update_time_label()
	deal_cards()
	countdown.start()


# 카드를 짝지어 만들고, 섞어서, 격자로 놓는다
func deal_cards() -> void:
	var deck: Array[Texture2D] = []
	for texture in front_textures:
		deck.append(texture)
		deck.append(texture)
	deck.shuffle()

	pairs_left = front_textures.size()

	var board_size := Vector2(
		GRID_COLUMNS * CARD_SIZE + (GRID_COLUMNS - 1) * CARD_GAP,
		GRID_ROWS * CARD_SIZE + (GRID_ROWS - 1) * CARD_GAP
	)
	var origin := (get_viewport_rect().size - board_size) / 2.0

	var index := 0
	for row in GRID_ROWS:
		for column in GRID_COLUMNS:
			var card := CARD_SCENE.instantiate() as Card
			card.front_texture = deck[index]
			card.position = origin \
				+ Vector2(column, row) * (CARD_SIZE + CARD_GAP) \
				+ Vector2(CARD_SIZE, CARD_SIZE) / 2.0
			add_child(card)
			card.clicked.connect(_on_card_clicked)
			index += 1


func _on_card_clicked(card: Card) -> void:
	if is_busy:
		return

	card.show_front()
	sfx.play_flip()
	flipped.append(card)

	# 아직 한 장뿐이면 다음 카드를 기다린다
	if flipped.size() < 2:
		return

	# 두 장이 모였으니 판정한다
	is_busy = true
	if flipped[0].front_texture == flipped[1].front_texture:
		await get_tree().create_timer(MATCH_DELAY).timeout
		flipped[0].vanish()
		flipped[1].vanish()
		sfx.play_match()
		pairs_left -= 1
	else:
		sfx.play_miss()
		await get_tree().create_timer(MISS_DELAY).timeout
		flipped[0].show_back()
		flipped[1].show_back()

	flipped.clear()
	is_busy = false

	if pairs_left == 0:
		finish_game("SUCCESS!")


func finish_game(message: String) -> void:
	countdown.stop()
	is_busy = true
	result_label.text = message
	result_label.show()
	retry_button.show()


func update_time_label() -> void:
	time_label.text = "TIME %d" % time_left


func _on_countdown_timeout() -> void:
	time_left -= 1
	update_time_label()
	if time_left <= 0:
		finish_game("TIME UP")


func _on_retry_pressed() -> void:
	get_tree().reload_current_scene()

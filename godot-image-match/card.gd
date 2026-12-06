class_name Card
extends Area2D

# 이 카드를 눌렀다고 알리는 신호. 카드 자신을 함께 보낸다.
signal clicked(card: Card)

@export var back_texture: Texture2D    # 뒷면 (모든 카드가 같음)
var front_texture: Texture2D           # 앞면 (게임이 카드마다 정해 줌)

@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var is_face_up := false    # 지금 앞면이 보이는 중인가
var is_matched := false    # 짝을 찾아 사라지는 중인가


func _ready() -> void:
	input_event.connect(_on_input_event)
	show_back()


# 뒷면 보이기
func show_back() -> void:
	is_face_up = false
	sprite.texture = back_texture


# 앞면 보이기
func show_front() -> void:
	is_face_up = true
	sprite.texture = front_texture


# 짝을 찾았을 때: 사라지는 애니메이션 재생
func vanish() -> void:
	is_matched = true
	animation_player.play("vanish")


func _on_input_event(_viewport: Node, event: InputEvent, _shape_index: int) -> void:
	# 이미 앞면이거나 사라지는 중이면 무시
	if is_face_up or is_matched:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(self)

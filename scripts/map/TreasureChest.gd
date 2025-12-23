# ============================================================
# TreasureChest.gd
# マップ上の宝箱
# ============================================================
extends Area2D

# ============================================================
# 設定
# ============================================================
@export var chest_id: String = ""  # セーブ用のユニークID
@export var item_id: String = "potion"
@export var item_quantity: int = 1
@export var gold_amount: int = 0  # ゴールドの場合

# ============================================================
# 状態
# ============================================================
var is_opened: bool = false
var player_in_range: bool = false

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var interaction_hint: Label = $InteractionHint

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("treasures")
	add_to_group("interactable")
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if interaction_hint:
		interaction_hint.visible = false
	
	# 既に開けている場合は開いた状態にする
	if not chest_id.is_empty():
		is_opened = GameManager.get_flag("chest_" + chest_id)
		if is_opened:
			_set_opened_sprite()

# ============================================================
# 更新
# ============================================================
func _process(delta):
	if player_in_range and not is_opened:
		if Input.is_action_just_pressed("confirm"):
			_open()

# ============================================================
# プレイヤー検知
# ============================================================
func _on_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		if not is_opened and interaction_hint:
			interaction_hint.visible = true

func _on_body_exited(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		if interaction_hint:
			interaction_hint.visible = false

# ============================================================
# インタラクション
# ============================================================
func interact(player):
	if not is_opened:
		_open()

# ============================================================
# 宝箱を開ける
# ============================================================
func _open():
	if is_opened:
		return
	
	is_opened = true
	
	# フラグを保存
	if not chest_id.is_empty():
		GameManager.set_flag("chest_" + chest_id, true)
	
	AudioManager.play_confirm()
	_set_opened_sprite()
	
	if interaction_hint:
		interaction_hint.visible = false
	
	# 報酬付与
	var message = ""
	
	if gold_amount > 0:
		GameManager.add_gold(gold_amount)
		message = str(gold_amount) + "G を手に入れた！"
	elif not item_id.is_empty():
		GameManager.add_item(item_id, item_quantity)
		var item_name = ItemDatabase.get_item_name(item_id)
		if item_quantity > 1:
			message = item_name + " x" + str(item_quantity) + " を手に入れた！"
		else:
			message = item_name + " を手に入れた！"
	
	# メッセージ表示
	if not message.is_empty():
		DialogManager.show_message(message)
		await DialogManager.dialog_finished

# ============================================================
# 開いた状態のスプライト
# ============================================================
func _set_opened_sprite():
	if sprite:
		sprite.modulate = Color(0.5, 0.5, 0.5)
		# または開いた状態のテクスチャに切り替え

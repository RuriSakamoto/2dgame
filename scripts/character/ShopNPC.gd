# ============================================================
# ShopNPC.gd
# ショップ機能を持つNPC
# ============================================================
extends CharacterBody2D

# ============================================================
# ショップ設定
# ============================================================
@export var shop_name: String = "道具屋"
@export var greeting_text: String = "いらっしゃい！\n何をお求めですか？"
@export var shop_items: Array[Dictionary] = []

# ============================================================
# NPC設定
# ============================================================
@export var npc_name: String = "店主"

# ============================================================
# 状態
# ============================================================
var is_interacting: bool = false

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("npcs")
	add_to_group("interactable")
	add_to_group("shops")
	
	# デフォルトの商品リスト
	if shop_items.is_empty():
		_setup_default_items()

func _setup_default_items():
	shop_items = [
		{"item_id": "potion", "price": 50, "stock": -1},
		{"item_id": "hi_potion", "price": 150, "stock": -1},
		{"item_id": "ether", "price": 100, "stock": -1},
		{"item_id": "antidote", "price": 30, "stock": -1},
		{"item_id": "phoenix_down", "price": 300, "stock": 5}
	]

# ============================================================
# インタラクション
# ============================================================
func interact(player):
	if is_interacting:
		return
	
	is_interacting = true
	
	# プレイヤーの方を向く
	_face_player(player)
	
	# 挨拶
	var dialog = [
		{"name": npc_name, "text": greeting_text}
	]
	
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	# ショップを開く
	_open_shop()

func _face_player(player):
	var direction = player.global_position - global_position
	# スプライトの向き変更（実装はスプライトに依存）

func _open_shop():
	var shop = preload("res://scenes/ui/shop.tscn").instantiate()
	shop.open_shop(shop_name, shop_items)
	shop.closed.connect(_on_shop_closed)
	get_tree().current_scene.add_child(shop)

func _on_shop_closed():
	# 閉店メッセージ
	var dialog = [
		{"name": npc_name, "text": "またのご来店をお待ちしております！"}
	]
	
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	is_interacting = false

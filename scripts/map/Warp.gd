# ============================================================
# Warp.gd
# マップ間移動用のワープポイント
# ============================================================
extends Area2D

# ============================================================
# 設定
# ============================================================
@export var target_scene: String = ""  # 遷移先シーンパス
@export var target_position: Vector2 = Vector2(320, 320)  # 遷移先座標
@export var target_direction: String = "down"  # 遷移後の向き
@export var warp_type: String = "touch"  # "touch" or "interact"
@export var show_world_map: bool = false  # ワールドマップを開くか

# ============================================================
# 状態
# ============================================================
var player_in_range: bool = false
var is_warping: bool = false

# ============================================================
# ノード参照
# ============================================================
@onready var interaction_hint: Label = $InteractionHint

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("warps")
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	
	if interaction_hint:
		interaction_hint.visible = false

# ============================================================
# 更新
# ============================================================
func _process(delta):
	if warp_type == "interact" and player_in_range and not is_warping:
		if Input.is_action_just_pressed("confirm"):
			_do_warp()

# ============================================================
# プレイヤー検知
# ============================================================
func _on_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		
		if warp_type == "interact" and interaction_hint:
			interaction_hint.visible = true
		elif warp_type == "touch" and not is_warping:
			_do_warp()

func _on_body_exited(body):
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		if interaction_hint:
			interaction_hint.visible = false

# ============================================================
# インタラクション
# ============================================================
func interact(player):
	if warp_type == "interact" and not is_warping:
		_do_warp()

# ============================================================
# ワープ実行
# ============================================================
func _do_warp():
	if is_warping:
		return
	
	is_warping = true
	
	if show_world_map:
		# ワールドマップを開く
		SceneManager.change_scene("res://scenes/map/world_map.tscn")
	elif not target_scene.is_empty():
		# 指定シーンへ遷移
		SceneManager.change_map(target_scene, target_position, target_direction)

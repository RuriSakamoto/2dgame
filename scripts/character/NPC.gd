# ============================================================
# NPC.gd
# NPCの基底クラス
# 会話、クエスト、ショップなどの機能を持つ
# ============================================================
extends CharacterBody2D

# ============================================================
# シグナル
# ============================================================
signal interaction_finished

# ============================================================
# NPC設定
# ============================================================
@export var npc_id: String = ""
@export var npc_name: String = "村人"
@export var dialog_data: Array = []  # 通常会話データ

# ============================================================
# 条件付き会話
# ============================================================
@export_group("Conditional Dialogs")
@export var conditional_dialogs: Array[Dictionary] = []
# 形式: [{"condition": "flag_name", "dialog": [...]}]

# ============================================================
# 移動設定
# ============================================================
@export_group("Movement")
@export var can_move: bool = false
@export var move_pattern: String = "none"  # none, random, path
@export var move_speed: float = 50.0
@export var move_wait_time: float = 2.0  # 移動間の待機時間
@export var move_path: Array[Vector2] = []  # パス移動時の経路

# ============================================================
# 状態
# ============================================================
var is_interacting: bool = false
var current_direction: String = "down"
var path_index: int = 0
var wait_timer: float = 0.0

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

# ============================================================
# 方向ベクトル
# ============================================================
const DIRECTION_VECTORS = {
	"up": Vector2(0, -1),
	"down": Vector2(0, 1),
	"left": Vector2(-1, 0),
	"right": Vector2(1, 0)
}

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("npcs")
	add_to_group("interactable")
	_update_animation()

# ============================================================
# 更新処理
# ============================================================
func _physics_process(delta):
	if is_interacting:
		return
	
	if can_move:
		_process_movement(delta)

# ============================================================
# インタラクション（プレイヤーから呼ばれる）
# ============================================================
func interact(player):
	if is_interacting:
		return
	
	is_interacting = true
	
	# プレイヤーの方を向く
	_face_player(player)
	
	# 会話データを取得
	var dialog = _get_current_dialog()
	
	if dialog.is_empty():
		is_interacting = false
		return
	
	# 会話開始
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	# 会話後の処理（オーバーライド用）
	_on_dialog_finished()
	
	is_interacting = false
	interaction_finished.emit()

# ============================================================
# 現在の会話データを取得
# ============================================================
func _get_current_dialog() -> Array:
	# 条件付き会話をチェック
	for cond_dialog in conditional_dialogs:
		var condition = cond_dialog.get("condition", "")
		var flag_value = cond_dialog.get("flag_value", true)
		
		if not condition.is_empty():
			if GameManager.get_flag(condition) == flag_value:
				return cond_dialog.get("dialog", [])
	
	# 通常会話
	return dialog_data

# ============================================================
# プレイヤーの方を向く
# ============================================================
func _face_player(player):
	var direction = player.global_position - global_position
	
	if abs(direction.x) > abs(direction.y):
		current_direction = "left" if direction.x < 0 else "right"
	else:
		current_direction = "up" if direction.y < 0 else "down"
	
	_update_animation()

# ============================================================
# アニメーション更新
# ============================================================
func _update_animation():
	if not animation_player:
		return
	
	var anim_name = "idle_" + current_direction
	
	if animation_player.has_animation(anim_name):
		animation_player.play(anim_name)

# ============================================================
# 移動処理
# ============================================================
func _process_movement(delta):
	match move_pattern:
		"random":
			_random_movement(delta)
		"path":
			_path_movement(delta)

func _random_movement(delta):
	wait_timer -= delta
	
	if wait_timer <= 0:
		# ランダムな方向に少し移動
		var directions = ["up", "down", "left", "right"]
		current_direction = directions[randi() % 4]
		
		var target = global_position + DIRECTION_VECTORS[current_direction] * 32
		
		# 移動（簡易）
		var move_time = 0.5
		var tween = create_tween()
		tween.tween_property(self, "global_position", target, move_time)
		
		wait_timer = move_wait_time + randf_range(-0.5, 0.5)
		_update_animation()

func _path_movement(delta):
	if move_path.is_empty():
		return
	
	var target = move_path[path_index]
	var direction = target - global_position
	
	if direction.length() < 2:
		# 次のポイントへ
		path_index = (path_index + 1) % move_path.size()
		return
	
	# 方向を更新
	if abs(direction.x) > abs(direction.y):
		current_direction = "left" if direction.x < 0 else "right"
	else:
		current_direction = "up" if direction.y < 0 else "down"
	
	# 移動
	velocity = direction.normalized() * move_speed
	move_and_slide()
	
	_update_animation()

# ============================================================
# 会話終了後の処理（オーバーライド用）
# ============================================================
func _on_dialog_finished():
	pass

# ============================================================
# 会話データを設定
# ============================================================
func set_dialog(new_dialog: Array):
	dialog_data = new_dialog

# ============================================================
# 条件付き会話を追加
# ============================================================
func add_conditional_dialog(condition: String, dialog: Array, flag_value: bool = true):
	conditional_dialogs.append({
		"condition": condition,
		"flag_value": flag_value,
		"dialog": dialog
	})

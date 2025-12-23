# ============================================================
# Player.gd
# プレイヤーキャラクターの制御スクリプト
# 見下ろし型RPGの4方向移動
# ============================================================
extends CharacterBody2D

# ============================================================
# シグナル
# ============================================================
signal interacted(target)

# ============================================================
# 設定
# ============================================================
@export var move_speed: float = 150.0
@export var interaction_distance: float = 32.0

# ============================================================
# 状態
# ============================================================
var current_direction: String = "down"
var is_moving: bool = false
var can_move: bool = true

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var interaction_ray: RayCast2D = $InteractionRay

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
	# GameManagerから位置を復元
	if GameManager.player_position != Vector2.ZERO:
		global_position = GameManager.player_position
	
	if not GameManager.player_direction.is_empty():
		current_direction = GameManager.player_direction
	
	_update_animation()

# ============================================================
# 物理更新
# ============================================================
func _physics_process(delta):
	if not can_move or not GameManager.can_move():
		velocity = Vector2.ZERO
		is_moving = false
		_update_animation()
		return
	
	# 入力を取得
	var input_vector = _get_input_vector()
	
	if input_vector != Vector2.ZERO:
		# 移動方向を更新
		_update_direction(input_vector)
		
		# 速度を設定
		velocity = input_vector * move_speed
		is_moving = true
	else:
		velocity = Vector2.ZERO
		is_moving = false
	
	# 移動実行
	move_and_slide()
	
	# アニメーション更新
	_update_animation()
	
	# GameManagerの位置を更新
	GameManager.player_position = global_position
	GameManager.player_direction = current_direction

# ============================================================
# 入力処理
# ============================================================
func _unhandled_input(event):
	if not can_move or not GameManager.can_move():
		return
	
	# 決定ボタンでインタラクション
	if event.is_action_pressed("confirm"):
		_try_interact()
	
	# メニューボタン
	if event.is_action_pressed("menu"):
		if GameManager.can_open_menu():
			_open_menu()

# ============================================================
# 入力ベクトル取得
# ============================================================
func _get_input_vector() -> Vector2:
	var input_vector = Vector2.ZERO
	
	if Input.is_action_pressed("move_up"):
		input_vector.y -= 1
	if Input.is_action_pressed("move_down"):
		input_vector.y += 1
	if Input.is_action_pressed("move_left"):
		input_vector.x -= 1
	if Input.is_action_pressed("move_right"):
		input_vector.x += 1
	
	# 斜め移動時の速度調整
	return input_vector.normalized()

# ============================================================
# 方向更新
# ============================================================
func _update_direction(input_vector: Vector2):
	# 優先順位：縦方向 > 横方向
	if abs(input_vector.y) > abs(input_vector.x):
		if input_vector.y < 0:
			current_direction = "up"
		else:
			current_direction = "down"
	else:
		if input_vector.x < 0:
			current_direction = "left"
		else:
			current_direction = "right"
	
	# インタラクション用レイキャストの向きを更新
	if interaction_ray:
		interaction_ray.target_position = DIRECTION_VECTORS[current_direction] * interaction_distance

# ============================================================
# アニメーション更新
# ============================================================
func _update_animation():
	if not animation_player:
		return
	
	var anim_name = ""
	
	if is_moving:
		anim_name = "walk_" + current_direction
	else:
		anim_name = "idle_" + current_direction
	
	# アニメーションが存在する場合のみ再生
	if animation_player.has_animation(anim_name):
		if animation_player.current_animation != anim_name:
			animation_player.play(anim_name)

# ============================================================
# インタラクション試行
# ============================================================
func _try_interact():
	if not interaction_ray:
		return
	
	interaction_ray.force_raycast_update()
	
	if interaction_ray.is_colliding():
		var target = interaction_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact(self)
			interacted.emit(target)
		elif target and target.is_in_group("interactable"):
			interacted.emit(target)

# ============================================================
# メニューを開く
# ============================================================
func _open_menu():
	GameManager.set_state(GameManager.GameState.MENU)
	# メニューシーンをインスタンス化して表示
	var menu_scene = load("res://scenes/ui/menu.tscn")
	if menu_scene:
		var menu = menu_scene.instantiate()
		get_tree().current_scene.add_child(menu)

# ============================================================
# 移動の有効/無効切り替え
# ============================================================
func set_movement_enabled(enabled: bool):
	can_move = enabled
	if not enabled:
		velocity = Vector2.ZERO
		is_moving = false
		_update_animation()

# ============================================================
# 指定位置に瞬間移動
# ============================================================
func teleport_to(target_position: Vector2, direction: String = ""):
	global_position = target_position
	if not direction.is_empty():
		current_direction = direction
	_update_animation()
	
	GameManager.player_position = global_position
	GameManager.player_direction = current_direction

# ============================================================
# 現在向いている方向のベクトルを取得
# ============================================================
func get_facing_vector() -> Vector2:
	return DIRECTION_VECTORS.get(current_direction, Vector2.DOWN)

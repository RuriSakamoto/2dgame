# ============================================================
# EnemySymbol.gd
# マップ上に表示される敵シンボル（シンボルエンカウント用）
# ============================================================
extends CharacterBody2D

# ============================================================
# シグナル
# ============================================================
signal player_contacted

# ============================================================
# 設定
# ============================================================
@export var enemy_data_paths: Array[String] = []  # 敵データのパス
@export var move_speed: float = 50.0
@export var chase_speed: float = 100.0
@export var detection_range: float = 100.0
@export var chase_duration: float = 3.0
@export var respawn_time: float = 10.0

# ============================================================
# AI行動パターン
# ============================================================
enum AIState { IDLE, PATROL, CHASE, RETURN, DEFEATED }
var ai_state: AIState = AIState.PATROL

# ============================================================
# 状態
# ============================================================
var start_position: Vector2
var patrol_target: Vector2
var chase_timer: float = 0.0
var wait_timer: float = 0.0
var is_active: bool = true
var player_ref: CharacterBody2D = null

# ============================================================
# ノード参照
# ============================================================
@onready var sprite: Sprite2D = $Sprite2D
@onready var detection_area: Area2D = $DetectionArea
@onready var contact_area: Area2D = $ContactArea

# ============================================================
# 初期化
# ============================================================
func _ready():
	add_to_group("enemy_symbols")
	start_position = global_position
	patrol_target = start_position
	
	# 検知エリアの設定
	if detection_area:
		detection_area.body_entered.connect(_on_detection_area_body_entered)
		detection_area.body_exited.connect(_on_detection_area_body_exited)
	
	# 接触エリアの設定
	if contact_area:
		contact_area.body_entered.connect(_on_contact_area_body_entered)

# ============================================================
# 物理更新
# ============================================================
func _physics_process(delta):
	if not is_active:
		return
	
	match ai_state:
		AIState.IDLE:
			_process_idle(delta)
		AIState.PATROL:
			_process_patrol(delta)
		AIState.CHASE:
			_process_chase(delta)
		AIState.RETURN:
			_process_return(delta)

# ============================================================
# 待機状態
# ============================================================
func _process_idle(delta):
	wait_timer -= delta
	if wait_timer <= 0:
		_set_new_patrol_target()
		ai_state = AIState.PATROL

# ============================================================
# 巡回状態
# ============================================================
func _process_patrol(delta):
	var direction = (patrol_target - global_position).normalized()
	var distance = global_position.distance_to(patrol_target)
	
	if distance < 5:
		# 目的地に到着
		wait_timer = randf_range(1.0, 3.0)
		ai_state = AIState.IDLE
		velocity = Vector2.ZERO
	else:
		velocity = direction * move_speed
	
	move_and_slide()
	_update_sprite_direction(direction)

# ============================================================
# 追跡状態
# ============================================================
func _process_chase(delta):
	chase_timer -= delta
	
	if chase_timer <= 0 or player_ref == null:
		ai_state = AIState.RETURN
		return
	
	var direction = (player_ref.global_position - global_position).normalized()
	velocity = direction * chase_speed
	
	move_and_slide()
	_update_sprite_direction(direction)

# ============================================================
# 帰還状態
# ============================================================
func _process_return(delta):
	var direction = (start_position - global_position).normalized()
	var distance = global_position.distance_to(start_position)
	
	if distance < 5:
		ai_state = AIState.PATROL
		_set_new_patrol_target()
	else:
		velocity = direction * move_speed
	
	move_and_slide()
	_update_sprite_direction(direction)

# ============================================================
# 新しい巡回目標を設定
# ============================================================
func _set_new_patrol_target():
	var offset = Vector2(
		randf_range(-64, 64),
		randf_range(-64, 64)
	)
	patrol_target = start_position + offset

# ============================================================
# スプライトの向きを更新
# ============================================================
func _update_sprite_direction(direction: Vector2):
	if sprite:
		if direction.x < 0:
			sprite.flip_h = true
		elif direction.x > 0:
			sprite.flip_h = false

# ============================================================
# プレイヤー検知
# ============================================================
func _on_detection_area_body_entered(body):
	if body.is_in_group("player") or body.name == "Player":
		player_ref = body
		ai_state = AIState.CHASE
		chase_timer = chase_duration

func _on_detection_area_body_exited(body):
	if body == player_ref:
		# 追跡タイマーが切れるまで追い続ける
		pass

# ============================================================
# プレイヤーとの接触
# ============================================================
func _on_contact_area_body_entered(body):
	if not is_active:
		return
	
	if body.is_in_group("player") or body.name == "Player":
		player_contacted.emit()
		_start_battle()

# ============================================================
# 戦闘開始
# ============================================================
func _start_battle():
	is_active = false
	visible = false
	
	# 敵グループを作成
	var enemy_group = get_enemy_group()
	
	# 戦闘データを設定
	var battle_data = {
		"enemies": enemy_group,
		"can_escape": true,
		"symbol_ref": self
	}
	
	# 戦闘シーンへ遷移
	# GameManager.battle_data = battle_dataのような形で渡す
	SceneManager.change_to_battle(battle_data)

# ============================================================
# 敵グループを取得
# ============================================================
func get_enemy_group() -> Array:
	var group: Array = []
	
	for path in enemy_data_paths:
		if ResourceLoader.exists(path):
			var enemy_data = load(path)
			if enemy_data:
				group.append(enemy_data)
	
	# パスが設定されていない場合はテスト用の敵を生成
	if group.is_empty():
		var test_enemy = EnemyData.new()
		test_enemy.id = "slime"
		test_enemy.name = "スライム"
		test_enemy.max_hp = 30
		test_enemy.attack = 8
		test_enemy.defense = 4
		test_enemy.speed = 5
		test_enemy.exp_reward = 10
		test_enemy.gold_reward = 5
		group.append(test_enemy)
	
	return group

# ============================================================
# 戦闘終了後の処理
# ============================================================
func on_battle_victory():
	# 倒された敵は一定時間後にリスポーン
	await get_tree().create_timer(respawn_time).timeout
	_respawn()

func on_battle_escape():
	# 逃走時はすぐ復活（少し離れた位置に）
	await get_tree().create_timer(1.0).timeout
	_respawn()

func _respawn():
	global_position = start_position
	is_active = true
	visible = true
	ai_state = AIState.PATROL
	_set_new_patrol_target()

# ============================================================
# 完全に消去（ボスなど）
# ============================================================
func defeat_permanently():
	queue_free()

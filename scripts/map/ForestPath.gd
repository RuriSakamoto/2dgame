# ============================================================
# ForestPath.gd
# サンプルダンジョン：森の道
# シンボルエンカウント、宝箱、ボス戦を含む
# ============================================================
extends Node2D

# ============================================================
# エリア設定
# ============================================================
const AREA_ID = "forest"
const MAP_NAME = "森の道"

# ============================================================
# ノード参照
# ============================================================
@onready var player: CharacterBody2D = $Player
@onready var enemy_container: Node2D = $Enemies
@onready var event_container: Node2D = $Events

# ============================================================
# 状態
# ============================================================
var boss_defeated: bool = false

# ============================================================
# 初期化
# ============================================================
func _ready():
	GameManager.set_state(GameManager.GameState.FIELD)
	GameManager.current_map = scene_file_path
	
	# プレイヤー位置を復元
	if GameManager.player_position != Vector2.ZERO:
		player.global_position = GameManager.player_position
	
	# ボス撃破フラグを確認
	boss_defeated = GameManager.get_flag("forest_boss_defeated")
	
	# 敵シンボルを配置
	_setup_enemies()
	
	# イベントをセットアップ
	_setup_events()
	
	# BGM再生
	# AudioManager.play_bgm("res://assets/audio/bgm/forest.ogg")

func _setup_enemies():
	# 敵シンボルがすでに配置されている場合はスキップ
	if enemy_container.get_child_count() > 0:
		return
	
	# 敵シンボルを動的に配置
	var enemy_positions = [
		Vector2(200, 150),
		Vector2(350, 200),
		Vector2(150, 300),
		Vector2(400, 350),
		Vector2(250, 400)
	]
	
	var enemy_types = ["slime", "goblin", "bat"]
	
	for pos in enemy_positions:
		var enemy_symbol = _create_enemy_symbol(pos, enemy_types[randi() % enemy_types.size()])
		enemy_container.add_child(enemy_symbol)

func _create_enemy_symbol(pos: Vector2, enemy_type: String) -> CharacterBody2D:
	"""敵シンボルを作成"""
	var symbol = CharacterBody2D.new()
	symbol.position = pos
	
	# スプライト
	var sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	
	# 敵タイプによって色を変える
	match enemy_type:
		"slime":
			sprite.modulate = Color(0.3, 0.8, 0.3)
		"goblin":
			sprite.modulate = Color(0.6, 0.4, 0.3)
		"bat":
			sprite.modulate = Color(0.4, 0.3, 0.5)
	
	# プレースホルダーテクスチャ
	var texture = PlaceholderTexture2D.new()
	texture.size = Vector2(24, 24)
	sprite.texture = texture
	symbol.add_child(sprite)
	
	# コリジョン
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 12
	collision.shape = shape
	symbol.add_child(collision)
	
	# 検知エリア
	var detection_area = Area2D.new()
	detection_area.name = "DetectionArea"
	var detection_shape = CollisionShape2D.new()
	var detection_circle = CircleShape2D.new()
	detection_circle.radius = 80
	detection_shape.shape = detection_circle
	detection_area.add_child(detection_shape)
	symbol.add_child(detection_area)
	
	# 接触エリア
	var contact_area = Area2D.new()
	contact_area.name = "ContactArea"
	var contact_shape = CollisionShape2D.new()
	var contact_circle = CircleShape2D.new()
	contact_circle.radius = 16
	contact_shape.shape = contact_circle
	contact_area.add_child(contact_shape)
	symbol.add_child(contact_area)
	
	# 接触時のシグナル接続
	contact_area.body_entered.connect(func(body):
		if body.is_in_group("player") or body.name == "Player":
			_start_battle([enemy_type])
			symbol.visible = false
			symbol.set_physics_process(false)
	)
	
	return symbol

func _setup_events():
	# 入口にいるNPCの会話
	if not GameManager.get_flag("forest_npc_talked"):
		# 初回会話イベント（NPCがいる場合）
		pass

# ============================================================
# 戦闘開始
# ============================================================
func _start_battle(enemy_ids: Array):
	var enemies: Array = []
	
	for enemy_id in enemy_ids:
		var enemy = EnemyDatabase.create_enemy_instance(enemy_id)
		if not enemy.is_empty():
			enemies.append(enemy)
	
	if enemies.is_empty():
		return
	
	# 戦闘データを保存
	GameManager.set_flag("pending_battle_enemies", enemies)
	GameManager.set_flag("pending_battle_can_escape", true)
	
	# 戦闘シーンへ
	SceneManager.change_to_battle({
		"enemies": enemies,
		"can_escape": true
	})

# ============================================================
# ボス戦開始
# ============================================================
func start_boss_battle():
	if boss_defeated:
		return
	
	# ボス登場カットイン
	CutinManager.play_boss_cutin("盗賊の首領", null, "森を支配する悪党")
	await CutinManager.cutin_finished
	
	# ボス戦
	var boss = EnemyDatabase.create_enemy_instance("boss_bandit_leader")
	
	GameManager.set_flag("pending_battle_enemies", [boss])
	GameManager.set_flag("pending_battle_can_escape", false)
	
	SceneManager.change_to_battle({
		"enemies": [boss],
		"can_escape": false
	})

# ============================================================
# ボス撃破後の処理
# ============================================================
func on_boss_defeated():
	boss_defeated = true
	GameManager.set_flag("forest_boss_defeated", true)
	GameManager.set_flag("forest_cleared", true)
	
	# 報酬メッセージ
	DialogManager.show_message("森の道を制覇した！\n商業の町への道が開けた！")
	await DialogManager.dialog_finished

# ============================================================
# ワールドマップへ戻る
# ============================================================
func return_to_world_map():
	SceneManager.change_scene("res://scenes/map/world_map.tscn")

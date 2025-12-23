# ============================================================
# EncounterManager.gd
# エンカウント管理システム
# シンボルエンカウント/ランダムエンカウント両対応
# ============================================================
extends Node
class_name EncounterManager

# ============================================================
# シグナル
# ============================================================
signal encounter_triggered(enemy_group: Array)

# ============================================================
# エンカウント設定
# ============================================================
@export var encounter_type: String = "symbol"  # "symbol" or "random"
@export var random_encounter_rate: float = 0.05  # ランダムエンカウント確率
@export var steps_until_encounter: int = 20      # 何歩で判定するか

# ============================================================
# 敵グループ定義
# ============================================================
var enemy_groups: Array[Dictionary] = []

# ============================================================
# 状態
# ============================================================
var step_count: int = 0
var encounters_enabled: bool = true

# ============================================================
# 初期化
# ============================================================
func _ready():
	# 敵グループの例（マップごとに設定）
	pass

# ============================================================
# 敵グループを設定
# ============================================================
func set_enemy_groups(groups: Array[Dictionary]):
	"""
	groups形式:
	[
		{
			"enemies": [EnemyData, EnemyData],
			"weight": 10,  # 出現確率の重み
			"min_level": 1,
			"max_level": 10
		}
	]
	"""
	enemy_groups = groups

# ============================================================
# ランダムエンカウント：歩数カウント
# ============================================================
func on_player_step():
	if not encounters_enabled or encounter_type != "random":
		return
	
	step_count += 1
	
	if step_count >= steps_until_encounter:
		step_count = 0
		if randf() < random_encounter_rate:
			_trigger_random_encounter()

# ============================================================
# ランダムエンカウント発生
# ============================================================
func _trigger_random_encounter():
	if enemy_groups.is_empty():
		return
	
	# 重み付き抽選
	var total_weight = 0
	for group in enemy_groups:
		total_weight += group.get("weight", 1)
	
	var roll = randf() * total_weight
	var cumulative = 0
	
	for group in enemy_groups:
		cumulative += group.get("weight", 1)
		if roll <= cumulative:
			encounter_triggered.emit(group.enemies)
			return

# ============================================================
# シンボルエンカウント：敵シンボルとの接触
# ============================================================
func on_symbol_contact(enemy_symbol):
	if not encounters_enabled:
		return
	
	var enemy_group = enemy_symbol.get_enemy_group()
	if not enemy_group.is_empty():
		encounter_triggered.emit(enemy_group)

# ============================================================
# エンカウントの有効/無効
# ============================================================
func set_encounters_enabled(enabled: bool):
	encounters_enabled = enabled

func is_encounters_enabled() -> bool:
	return encounters_enabled

# ============================================================
# EnemyData.gd
# 敵の基本データを定義するリソースクラス
# ============================================================
extends Resource
class_name EnemyData

# ============================================================
# 属性タイプ
# ============================================================
enum Element { NONE, FIRE, WATER, WIND, EARTH }

# ============================================================
# 行動パターンタイプ
# ============================================================
enum AIPattern {
	RANDOM,         # ランダム行動
	AGGRESSIVE,     # 攻撃重視
	DEFENSIVE,      # 防御重視
	SUPPORT,        # 補助重視
	BOSS            # ボス専用（パターン行動）
}

# ============================================================
# 基本情報
# ============================================================
@export var id: String = ""
@export var name: String = ""
@export_multiline var description: String = ""

# ============================================================
# グラフィック
# ============================================================
@export var battle_sprite: Texture2D

# ============================================================
# ステータス
# ============================================================
@export_group("Stats")
@export var max_hp: int = 50
@export var max_mp: int = 10
@export var attack: int = 10
@export var defense: int = 5
@export var magic: int = 5
@export var magic_defense: int = 5
@export var speed: int = 10
@export var luck: int = 5

# ============================================================
# 属性
# ============================================================
@export_group("Element")
@export var element: Element = Element.NONE
@export var element_weakness: Element = Element.NONE
@export var element_resist: Element = Element.NONE
@export var element_absorb: Element = Element.NONE  # 吸収する属性

# ============================================================
# 報酬
# ============================================================
@export_group("Rewards")
@export var exp_reward: int = 10
@export var gold_reward: int = 5
@export var drop_items: Array[Dictionary] = []  # [{item_id: String, rate: float}]

# ============================================================
# 行動パターン
# ============================================================
@export_group("AI")
@export var ai_pattern: AIPattern = AIPattern.RANDOM
@export var skills: Array[String] = []  # 使用可能なスキルID
@export var skill_weights: Dictionary = {}  # {skill_id: weight}

# ============================================================
# ボス設定
# ============================================================
@export_group("Boss")
@export var is_boss: bool = false
@export var boss_phases: Array[Dictionary] = []  # [{hp_threshold: float, pattern: Array}]

# ============================================================
# ランタイムデータ生成
# ============================================================
func create_runtime_data() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"is_boss": is_boss,
		
		# 現在値
		"current_hp": max_hp,
		"current_mp": max_mp,
		
		# 最大値
		"max_hp": max_hp,
		"max_mp": max_mp,
		
		# ステータス
		"attack": attack,
		"defense": defense,
		"magic": magic,
		"magic_defense": magic_defense,
		"speed": speed,
		"luck": luck,
		
		# 属性
		"element": element,
		"element_weakness": element_weakness,
		"element_resist": element_resist,
		"element_absorb": element_absorb,
		
		# AI
		"ai_pattern": ai_pattern,
		"skills": skills.duplicate(),
		"skill_weights": skill_weights.duplicate(),
		
		# ボス
		"boss_phases": boss_phases.duplicate(true),
		"current_phase": 0,
		
		# 状態異常
		"status_effects": [],
		
		# 行動カウンター（ボス用）
		"action_count": 0,
		
		# グラフィック
		"sprite_path": battle_sprite.resource_path if battle_sprite else ""
	}

# ============================================================
# 属性相性計算
# ============================================================
func calculate_element_modifier(incoming_element: Element) -> float:
	if incoming_element == Element.NONE:
		return 1.0
	
	# 吸収
	if incoming_element == element_absorb:
		return -1.0  # 回復（マイナスダメージ）
	
	# 弱点
	if incoming_element == element_weakness:
		return 2.0
	
	# 耐性
	if incoming_element == element_resist:
		return 0.5
	
	# 同属性
	if incoming_element == element:
		return 0.75
	
	return 1.0

# ============================================================
# ドロップアイテム抽選
# ============================================================
func roll_drops() -> Array[String]:
	var dropped: Array[String] = []
	
	for drop in drop_items:
		var item_id = drop.get("item_id", "")
		var rate = drop.get("rate", 0.0)
		
		if randf() < rate:
			dropped.append(item_id)
	
	return dropped

# ============================================================
# AI行動選択
# ============================================================
func select_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	"""
	戦闘時の行動を選択する
	戻り値: {action_type: String, target_index: int, skill_id: String}
	"""
	match ai_pattern:
		AIPattern.RANDOM:
			return _random_action(enemy_data, party)
		AIPattern.AGGRESSIVE:
			return _aggressive_action(enemy_data, party)
		AIPattern.DEFENSIVE:
			return _defensive_action(enemy_data, party)
		AIPattern.SUPPORT:
			return _support_action(enemy_data, party)
		AIPattern.BOSS:
			return _boss_action(enemy_data, party)
	
	return {"action_type": "attack", "target_index": 0, "skill_id": ""}

func _random_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	var action = {"action_type": "attack", "target_index": 0, "skill_id": ""}
	
	# スキルがあれば30%の確率で使用
	if enemy_data.skills.size() > 0 and randf() < 0.3 and enemy_data.current_mp > 0:
		action.action_type = "skill"
		action.skill_id = enemy_data.skills[randi() % enemy_data.skills.size()]
	
	# ランダムなターゲット選択（生存者から）
	var alive_targets: Array = []
	for i in range(party.size()):
		if party[i].current_hp > 0:
			alive_targets.append(i)
	
	if alive_targets.size() > 0:
		action.target_index = alive_targets[randi() % alive_targets.size()]
	
	return action

func _aggressive_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	var action = {"action_type": "attack", "target_index": 0, "skill_id": ""}
	
	# HP最低の相手を狙う
	var lowest_hp = 999999
	var lowest_index = 0
	
	for i in range(party.size()):
		if party[i].current_hp > 0 and party[i].current_hp < lowest_hp:
			lowest_hp = party[i].current_hp
			lowest_index = i
	
	action.target_index = lowest_index
	
	# 攻撃スキルがあれば高確率で使用
	if enemy_data.skills.size() > 0 and randf() < 0.5 and enemy_data.current_mp > 0:
		action.action_type = "skill"
		action.skill_id = enemy_data.skills[randi() % enemy_data.skills.size()]
	
	return action

func _defensive_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	var action = {"action_type": "attack", "target_index": 0, "skill_id": ""}
	
	# HPが低い時は防御
	if float(enemy_data.current_hp) / float(enemy_data.max_hp) < 0.3:
		action.action_type = "defend"
		return action
	
	return _random_action(enemy_data, party)

func _support_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	# 基本はランダム行動（補助スキルがあれば使用）
	return _random_action(enemy_data, party)

func _boss_action(enemy_data: Dictionary, party: Array) -> Dictionary:
	var action = {"action_type": "attack", "target_index": 0, "skill_id": ""}
	
	# フェーズチェック
	var hp_ratio = float(enemy_data.current_hp) / float(enemy_data.max_hp)
	var current_phase = 0
	
	for i in range(boss_phases.size()):
		if hp_ratio <= boss_phases[i].get("hp_threshold", 1.0):
			current_phase = i
	
	enemy_data.current_phase = current_phase
	
	# フェーズに応じたパターン行動
	if boss_phases.size() > current_phase:
		var phase_pattern = boss_phases[current_phase].get("pattern", [])
		if phase_pattern.size() > 0:
			var action_index = enemy_data.action_count % phase_pattern.size()
			var pattern_action = phase_pattern[action_index]
			action.action_type = pattern_action.get("type", "attack")
			action.skill_id = pattern_action.get("skill_id", "")
	
	enemy_data.action_count += 1
	
	# ターゲット選択
	var alive_targets: Array = []
	for i in range(party.size()):
		if party[i].current_hp > 0:
			alive_targets.append(i)
	
	if alive_targets.size() > 0:
		action.target_index = alive_targets[randi() % alive_targets.size()]
	
	return action

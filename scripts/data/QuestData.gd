# ============================================================
# QuestData.gd
# クエストの基本データを定義するリソースクラス
# ============================================================
extends Resource
class_name QuestData

# ============================================================
# クエストタイプ
# ============================================================
enum QuestType {
	MAIN,       # メインクエスト
	SIDE,       # サブクエスト
	HIDDEN      # 隠しクエスト
}

# ============================================================
# 目標タイプ
# ============================================================
enum ObjectiveType {
	TALK,       # NPCと会話
	DEFEAT,     # 敵を倒す
	COLLECT,    # アイテムを集める
	REACH,      # 場所に到達
	ESCORT,     # 護衛
	CUSTOM      # カスタム（フラグで管理）
}

# ============================================================
# 基本情報
# ============================================================
@export var id: String = ""
@export var name: String = ""
@export_multiline var description: String = ""
@export var quest_type: QuestType = QuestType.SIDE

# ============================================================
# 目標
# ============================================================
@export_group("Objectives")
@export var objectives: Array[Dictionary] = []
# 目標の形式:
# {
#   "type": ObjectiveType,
#   "target_id": String,      # NPC ID, 敵ID, アイテムID, マップID
#   "count": int,             # 必要数
#   "description": String     # 表示用テキスト
# }

# ============================================================
# 報酬
# ============================================================
@export_group("Rewards")
@export var exp_reward: int = 0
@export var gold_reward: int = 0
@export var item_rewards: Array[Dictionary] = []  # [{item_id: String, count: int}]

# ============================================================
# 条件
# ============================================================
@export_group("Conditions")
@export var required_quests: Array[String] = []   # 開始に必要なクエストID
@export var required_flags: Array[String] = []    # 開始に必要なフラグ

# ============================================================
# 分岐（マルチエンディング用）
# ============================================================
@export_group("Branching")
@export var affects_ending: bool = false
@export var ending_flag: String = ""  # クリア時に設定するフラグ

# ============================================================
# 開始可能か判定
# ============================================================
func can_start() -> bool:
	# 必要なクエストが完了しているか
	for quest_id in required_quests:
		if not GameManager.is_quest_completed(quest_id):
			return false
	
	# 必要なフラグがあるか
	for flag in required_flags:
		if not GameManager.has_flag(flag):
			return false
	
	return true

# ============================================================
# クエストの進行状況を取得
# ============================================================
func get_progress(current_progress: Dictionary) -> Dictionary:
	"""
	current_progress: {objective_index: current_count}
	戻り値: {total: int, completed: int, details: Array}
	"""
	var result = {
		"total": objectives.size(),
		"completed": 0,
		"details": []
	}
	
	for i in range(objectives.size()):
		var obj = objectives[i]
		var current = current_progress.get(i, 0)
		var required = obj.get("count", 1)
		var is_complete = current >= required
		
		if is_complete:
			result.completed += 1
		
		result.details.append({
			"description": obj.get("description", ""),
			"current": current,
			"required": required,
			"complete": is_complete
		})
	
	return result

# ============================================================
# クエスト完了判定
# ============================================================
func is_complete(current_progress: Dictionary) -> bool:
	var progress = get_progress(current_progress)
	return progress.completed >= progress.total

# ============================================================
# 報酬を付与
# ============================================================
func give_rewards() -> Dictionary:
	"""
	報酬を付与し、結果を返す
	"""
	var result = {
		"exp": exp_reward,
		"gold": gold_reward,
		"items": []
	}
	
	# 経験値（パーティ全員に）
	for member in GameManager.party:
		member.exp += exp_reward
		# レベルアップ処理は別途必要
	
	# ゴールド
	GameManager.add_gold(gold_reward)
	
	# アイテム
	for item_data in item_rewards:
		var item_id = item_data.get("item_id", "")
		var count = item_data.get("count", 1)
		GameManager.add_item(item_id, count)
		result.items.append({"item_id": item_id, "count": count})
	
	# エンディングフラグ
	if affects_ending and not ending_flag.is_empty():
		GameManager.set_flag(ending_flag, true)
	
	return result

# ============================================================
# クエストタイプの文字列取得
# ============================================================
func get_type_string() -> String:
	match quest_type:
		QuestType.MAIN: return "メイン"
		QuestType.SIDE: return "サブ"
		QuestType.HIDDEN: return "???"
	return ""

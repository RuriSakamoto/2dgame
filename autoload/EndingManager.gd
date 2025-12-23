# ============================================================
# EndingManager.gd
# マルチエンディングの判定と管理
# ============================================================
extends Node

# ============================================================
# エンディングタイプ
# ============================================================
enum EndingType {
	TRUE_END,      # トゥルーエンド（最良）
	GOOD_END,      # グッドエンド
	NORMAL_END,    # ノーマルエンド
	BAD_END,       # バッドエンド
	SECRET_END     # 隠しエンド
}

# ============================================================
# エンディング定義
# ============================================================
var endings: Dictionary = {
	EndingType.TRUE_END: {
		"id": "true_end",
		"name": "真実の終焉",
		"description": "全てを救い、真実に辿り着いた",
		"scene_path": "res://scenes/ending/true_ending.tscn",
		"conditions": ["saved_all_npcs", "found_secret", "defeated_true_boss"],
		"priority": 100
	},
	EndingType.GOOD_END: {
		"id": "good_end",
		"name": "希望の光",
		"description": "平和を取り戻した",
		"scene_path": "res://scenes/ending/good_ending.tscn",
		"conditions": ["defeated_final_boss", "saved_village"],
		"priority": 80
	},
	EndingType.NORMAL_END: {
		"id": "normal_end",
		"name": "新たな旅立ち",
		"description": "冒険は続く...",
		"scene_path": "res://scenes/ending/normal_ending.tscn",
		"conditions": ["defeated_final_boss"],
		"priority": 50
	},
	EndingType.BAD_END: {
		"id": "bad_end",
		"name": "闇の勝利",
		"description": "世界は闇に包まれた",
		"scene_path": "res://scenes/ending/bad_ending.tscn",
		"conditions": ["betrayed_allies"],
		"priority": 30
	},
	EndingType.SECRET_END: {
		"id": "secret_end",
		"name": "???",
		"description": "誰も知らない結末",
		"scene_path": "res://scenes/ending/secret_ending.tscn",
		"conditions": ["collected_all_secrets", "no_kills"],
		"priority": 90
	}
}

# ============================================================
# 重要な選択の記録
# ============================================================
var choice_history: Array[Dictionary] = []

# ============================================================
# 選択を記録
# ============================================================
func record_choice(choice_id: String, option: int, context: Dictionary = {}):
	"""
	重要な選択を記録する
	choice_id: 選択の識別子
	option: 選んだ選択肢（0, 1, 2...）
	context: 追加情報
	"""
	choice_history.append({
		"choice_id": choice_id,
		"option": option,
		"context": context,
		"timestamp": Time.get_ticks_msec()
	})
	
	# 選択に応じたフラグ設定
	_process_choice_flags(choice_id, option)

func _process_choice_flags(choice_id: String, option: int):
	"""選択に応じてフラグを設定"""
	match choice_id:
		"save_or_leave_npc":
			if option == 0:  # 助ける
				GameManager.set_flag("saved_npc_1", true)
			else:
				GameManager.set_flag("abandoned_npc_1", true)
		
		"trust_stranger":
			if option == 0:  # 信じる
				GameManager.set_flag("trusted_stranger", true)
			else:
				GameManager.set_flag("rejected_stranger", true)
		
		"final_choice":
			if option == 0:  # 戦う
				GameManager.set_flag("chose_to_fight", true)
			elif option == 1:  # 話し合う
				GameManager.set_flag("chose_peace", true)
			else:  # 逃げる
				GameManager.set_flag("chose_to_flee", true)

# ============================================================
# エンディング判定
# ============================================================
func determine_ending() -> EndingType:
	"""現在のフラグ状態からエンディングを判定"""
	var qualified_endings: Array = []
	
	for ending_type in endings.keys():
		var ending = endings[ending_type]
		if _check_ending_conditions(ending.conditions):
			qualified_endings.append({
				"type": ending_type,
				"priority": ending.priority
			})
	
	# 優先度でソート
	qualified_endings.sort_custom(func(a, b): return a.priority > b.priority)
	
	# 最も優先度の高いエンディングを返す
	if qualified_endings.size() > 0:
		return qualified_endings[0].type
	
	# デフォルトはノーマルエンド
	return EndingType.NORMAL_END

func _check_ending_conditions(conditions: Array) -> bool:
	"""全ての条件を満たしているか確認"""
	for condition in conditions:
		if not GameManager.get_flag(condition):
			return false
	return true

# ============================================================
# エンディング情報取得
# ============================================================
func get_ending_info(ending_type: EndingType) -> Dictionary:
	return endings.get(ending_type, {})

func get_ending_name(ending_type: EndingType) -> String:
	var info = get_ending_info(ending_type)
	return info.get("name", "???")

func get_ending_scene(ending_type: EndingType) -> String:
	var info = get_ending_info(ending_type)
	return info.get("scene_path", "")

# ============================================================
# エンディング開始
# ============================================================
func start_ending(ending_type: EndingType = EndingType.NORMAL_END):
	"""エンディングシーンを開始"""
	var scene_path = get_ending_scene(ending_type)
	
	# エンディング到達を記録
	GameManager.set_flag("ending_reached_" + str(ending_type), true)
	
	if scene_path.is_empty():
		# シーンがない場合は汎用エンディング
		scene_path = "res://scenes/ending/ending.tscn"
	
	# エンディングデータを渡す
	GameManager.set_flag("current_ending", ending_type)
	
	SceneManager.change_scene(scene_path)

# ============================================================
# クリア済みエンディング取得
# ============================================================
func get_cleared_endings() -> Array:
	"""クリアしたエンディングの一覧を取得"""
	var cleared: Array = []
	
	for ending_type in endings.keys():
		if GameManager.get_flag("ending_reached_" + str(ending_type)):
			cleared.append(ending_type)
	
	return cleared

# ============================================================
# 全エンディングクリア判定
# ============================================================
func is_all_endings_cleared() -> bool:
	return get_cleared_endings().size() >= endings.size()

# ============================================================
# エンディングポイント計算（分岐用）
# ============================================================
func calculate_ending_points() -> Dictionary:
	"""各エンディング方向へのポイントを計算"""
	var points = {
		"good": 0,
		"bad": 0,
		"neutral": 0,
		"secret": 0
	}
	
	# 良い選択
	if GameManager.get_flag("saved_npc_1"):
		points.good += 10
	if GameManager.get_flag("saved_village"):
		points.good += 20
	if GameManager.get_flag("chose_peace"):
		points.good += 15
	
	# 悪い選択
	if GameManager.get_flag("abandoned_npc_1"):
		points.bad += 10
	if GameManager.get_flag("betrayed_allies"):
		points.bad += 30
	
	# シークレット
	if GameManager.get_flag("found_secret"):
		points.secret += 20
	if GameManager.get_flag("collected_all_secrets"):
		points.secret += 30
	
	return points

# ============================================================
# セーブ/ロード用
# ============================================================
func get_save_data() -> Dictionary:
	return {
		"choice_history": choice_history.duplicate(true)
	}

func load_save_data(data: Dictionary):
	choice_history.assign(data.get("choice_history", []))

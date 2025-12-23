# ============================================================
# SaveManager.gd
# セーブ・ロード機能を管理するシングルトン
# 3スロット対応、JSON形式で保存
# ============================================================
extends Node

# ============================================================
# 定数
# ============================================================
const SAVE_DIR = "user://saves/"
const SAVE_FILE_PREFIX = "save_"
const SAVE_FILE_EXT = ".json"
const MAX_SLOTS = 3
const CONFIG_FILE = "user://config.json"

# ============================================================
# シグナル
# ============================================================
signal save_completed(slot: int, success: bool)
signal load_completed(slot: int, success: bool)

# ============================================================
# 初期化
# ============================================================
func _ready():
	# セーブディレクトリがなければ作成
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_absolute(SAVE_DIR)

# ============================================================
# セーブファイルパス取得
# ============================================================
func _get_save_path(slot: int) -> String:
	return SAVE_DIR + SAVE_FILE_PREFIX + str(slot) + SAVE_FILE_EXT

# ============================================================
# セーブ
# ============================================================
func save_game(slot: int) -> bool:
	if slot < 1 or slot > MAX_SLOTS:
		push_error("Invalid save slot: " + str(slot))
		save_completed.emit(slot, false)
		return false
	
	# GameManagerからセーブデータを取得
	var save_data = GameManager.get_save_data()
	
	# メタデータを追加
	save_data["meta"] = {
		"slot": slot,
		"save_date": Time.get_datetime_string_from_system(),
		"play_time": GameManager.play_time,
		"play_time_formatted": GameManager.get_play_time_formatted(),
		"party_leader": _get_party_leader_name(),
		"current_location": _get_current_location_name()
	}
	
	# JSONに変換して保存
	var json_string = JSON.stringify(save_data, "\t")
	var file = FileAccess.open(_get_save_path(slot), FileAccess.WRITE)
	
	if file == null:
		push_error("Failed to open save file for writing")
		save_completed.emit(slot, false)
		return false
	
	file.store_string(json_string)
	file.close()
	
	print("Game saved to slot " + str(slot))
	save_completed.emit(slot, true)
	return true

# ============================================================
# ロード
# ============================================================
func load_game(slot: int) -> bool:
	if slot < 1 or slot > MAX_SLOTS:
		push_error("Invalid save slot: " + str(slot))
		load_completed.emit(slot, false)
		return false
	
	var save_path = _get_save_path(slot)
	
	if not FileAccess.file_exists(save_path):
		push_error("Save file does not exist: " + save_path)
		load_completed.emit(slot, false)
		return false
	
	var file = FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_error("Failed to open save file for reading")
		load_completed.emit(slot, false)
		return false
	
	var json_string = file.get_as_text()
	file.close()
	
	var save_data = JSON.parse_string(json_string)
	if save_data == null:
		push_error("Failed to parse save data")
		load_completed.emit(slot, false)
		return false
	
	# GameManagerにデータを読み込み
	GameManager.load_save_data(save_data)
	
	print("Game loaded from slot " + str(slot))
	load_completed.emit(slot, true)
	return true

# ============================================================
# セーブデータの存在確認
# ============================================================
func has_save(slot: int) -> bool:
	if slot < 1 or slot > MAX_SLOTS:
		return false
	return FileAccess.file_exists(_get_save_path(slot))

# ============================================================
# セーブデータの削除
# ============================================================
func delete_save(slot: int) -> bool:
	if slot < 1 or slot > MAX_SLOTS:
		return false
	
	var save_path = _get_save_path(slot)
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		return true
	return false

# ============================================================
# セーブスロット情報の取得（セーブ画面表示用）
# ============================================================
func get_slot_info(slot: int) -> Dictionary:
	if not has_save(slot):
		return {"empty": true, "slot": slot}
	
	var file = FileAccess.open(_get_save_path(slot), FileAccess.READ)
	if file == null:
		return {"empty": true, "slot": slot}
	
	var json_string = file.get_as_text()
	file.close()
	
	var save_data = JSON.parse_string(json_string)
	if save_data == null or not save_data.has("meta"):
		return {"empty": true, "slot": slot}
	
	return {
		"empty": false,
		"slot": slot,
		"save_date": save_data.meta.get("save_date", "Unknown"),
		"play_time": save_data.meta.get("play_time_formatted", "00:00:00"),
		"party_leader": save_data.meta.get("party_leader", "???"),
		"location": save_data.meta.get("current_location", "???")
	}

# ============================================================
# 全スロット情報の取得
# ============================================================
func get_all_slots_info() -> Array[Dictionary]:
	var slots: Array[Dictionary] = []
	for i in range(1, MAX_SLOTS + 1):
		slots.append(get_slot_info(i))
	return slots

# ============================================================
# セーブデータがあるか（いずれかのスロット）
# ============================================================
func has_any_save() -> bool:
	for i in range(1, MAX_SLOTS + 1):
		if has_save(i):
			return true
	return false

# ============================================================
# ヘルパー関数
# ============================================================
func _get_party_leader_name() -> String:
	if GameManager.party.size() > 0:
		return GameManager.party[0].get("name", "???")
	return "???"

func _get_current_location_name() -> String:
	# マップ名から場所名を取得（後で実装を拡張）
	var map_path = GameManager.current_map
	if map_path.is_empty():
		return "???"
	# ファイル名から拡張子を除いた部分を返す
	return map_path.get_file().get_basename()

# ============================================================
# コンフィグ保存・読み込み（音量設定など）
# ============================================================
func save_config(config: Dictionary) -> bool:
	var json_string = JSON.stringify(config, "\t")
	var file = FileAccess.open(CONFIG_FILE, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(json_string)
	file.close()
	return true

func load_config() -> Dictionary:
	if not FileAccess.file_exists(CONFIG_FILE):
		return _get_default_config()
	
	var file = FileAccess.open(CONFIG_FILE, FileAccess.READ)
	if file == null:
		return _get_default_config()
	
	var json_string = file.get_as_text()
	file.close()
	
	var config = JSON.parse_string(json_string)
	if config == null:
		return _get_default_config()
	
	return config

func _get_default_config() -> Dictionary:
	return {
		"bgm_volume": 0.8,
		"se_volume": 0.8,
		"message_speed": 1.0,  # 1.0 = 普通
		"fullscreen": false
	}

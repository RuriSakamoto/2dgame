# ============================================================
# GameManager.gd
# ゲーム全体の状態を管理するシングルトン
# ============================================================
extends Node

# ============================================================
# シグナル
# ============================================================
signal party_changed
signal gold_changed(new_amount)
signal quest_updated(quest_id)
signal story_flag_changed(flag_name, value)

# ============================================================
# ゲーム状態
# ============================================================
enum GameState { TITLE, FIELD, BATTLE, MENU, DIALOG, CUTSCENE }
var current_state: GameState = GameState.TITLE

# ============================================================
# パーティ情報
# ============================================================
var party: Array[Dictionary] = []  # 現在のパーティメンバー
const MAX_PARTY_SIZE = 4

# ============================================================
# 所持品
# ============================================================
var inventory: Array[Dictionary] = []  # {item_id, quantity}
var gold: int = 0

# ============================================================
# クエスト管理
# ============================================================
var active_quests: Array[String] = []   # 進行中のクエストID
var completed_quests: Array[String] = [] # 完了したクエストID

# ============================================================
# ストーリーフラグ（選択による分岐管理）
# ============================================================
var story_flags: Dictionary = {}

# ============================================================
# プレイヤー位置情報
# ============================================================
var current_map: String = ""
var player_position: Vector2 = Vector2.ZERO
var player_direction: String = "down"

# ============================================================
# プレイ時間
# ============================================================
var play_time: float = 0.0  # 秒単位

# ============================================================
# 初期化
# ============================================================
func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta):
	# タイトル画面以外ではプレイ時間をカウント
	if current_state != GameState.TITLE:
		play_time += delta

# ============================================================
# ゲーム状態管理
# ============================================================
func set_state(new_state: GameState) -> void:
	current_state = new_state

func is_state(state: GameState) -> bool:
	return current_state == state

func can_open_menu() -> bool:
	return current_state == GameState.FIELD

func can_move() -> bool:
	return current_state == GameState.FIELD

# ============================================================
# パーティ管理
# ============================================================
func add_party_member(character_data: Dictionary) -> bool:
	if party.size() >= MAX_PARTY_SIZE:
		return false
	party.append(character_data)
	party_changed.emit()
	return true

func remove_party_member(character_id: String) -> bool:
	for i in range(party.size()):
		if party[i].id == character_id:
			party.remove_at(i)
			party_changed.emit()
			return true
	return false

func get_party_member(character_id: String) -> Dictionary:
	for member in party:
		if member.id == character_id:
			return member
	return {}

func get_alive_party_members() -> Array[Dictionary]:
	var alive: Array[Dictionary] = []
	for member in party:
		if member.current_hp > 0:
			alive.append(member)
	return alive

func is_party_wiped() -> bool:
	return get_alive_party_members().size() == 0

func heal_party_member(character_id: String, amount: int) -> void:
	var member = get_party_member(character_id)
	if member.is_empty():
		return
	member.current_hp = min(member.current_hp + amount, member.max_hp)

func damage_party_member(character_id: String, amount: int) -> void:
	var member = get_party_member(character_id)
	if member.is_empty():
		return
	member.current_hp = max(member.current_hp - amount, 0)

func restore_mp(character_id: String, amount: int) -> void:
	var member = get_party_member(character_id)
	if member.is_empty():
		return
	member.current_mp = min(member.current_mp + amount, member.max_mp)

func use_mp(character_id: String, amount: int) -> bool:
	var member = get_party_member(character_id)
	if member.is_empty() or member.current_mp < amount:
		return false
	member.current_mp -= amount
	return true

# ============================================================
# インベントリ管理
# ============================================================
func add_item(item_id: String, quantity: int = 1) -> void:
	for item in inventory:
		if item.item_id == item_id:
			item.quantity += quantity
			return
	inventory.append({"item_id": item_id, "quantity": quantity})

func remove_item(item_id: String, quantity: int = 1) -> bool:
	for i in range(inventory.size()):
		if inventory[i].item_id == item_id:
			if inventory[i].quantity >= quantity:
				inventory[i].quantity -= quantity
				if inventory[i].quantity <= 0:
					inventory.remove_at(i)
				return true
			return false
	return false

func has_item(item_id: String, quantity: int = 1) -> bool:
	for item in inventory:
		if item.item_id == item_id and item.quantity >= quantity:
			return true
	return false

func get_item_quantity(item_id: String) -> int:
	for item in inventory:
		if item.item_id == item_id:
			return item.quantity
	return 0

# ============================================================
# ゴールド管理
# ============================================================
func add_gold(amount: int) -> void:
	gold += amount
	gold_changed.emit(gold)

func spend_gold(amount: int) -> bool:
	if gold >= amount:
		gold -= amount
		gold_changed.emit(gold)
		return true
	return false

# ============================================================
# クエスト管理
# ============================================================
func start_quest(quest_id: String) -> void:
	if quest_id not in active_quests and quest_id not in completed_quests:
		active_quests.append(quest_id)
		quest_updated.emit(quest_id)

func complete_quest(quest_id: String) -> void:
	if quest_id in active_quests:
		active_quests.erase(quest_id)
		completed_quests.append(quest_id)
		quest_updated.emit(quest_id)

func is_quest_active(quest_id: String) -> bool:
	return quest_id in active_quests

func is_quest_completed(quest_id: String) -> bool:
	return quest_id in completed_quests

# ============================================================
# ストーリーフラグ管理
# ============================================================
func set_flag(flag_name: String, value: Variant = true) -> void:
	story_flags[flag_name] = value
	story_flag_changed.emit(flag_name, value)

func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return story_flags.get(flag_name, default)

func has_flag(flag_name: String) -> bool:
	return flag_name in story_flags

# ============================================================
# プレイ時間取得（フォーマット済み）
# ============================================================
func get_play_time_formatted() -> String:
	var hours = int(play_time / 3600)
	var minutes = int(fmod(play_time, 3600) / 60)
	var seconds = int(fmod(play_time, 60))
	return "%02d:%02d:%02d" % [hours, minutes, seconds]

# ============================================================
# ニューゲーム初期化
# ============================================================
func new_game() -> void:
	party.clear()
	inventory.clear()
	gold = 0
	active_quests.clear()
	completed_quests.clear()
	story_flags.clear()
	play_time = 0.0
	current_map = ""
	player_position = Vector2.ZERO
	player_direction = "down"
	current_state = GameState.FIELD

# ============================================================
# セーブデータ用のデータ取得
# ============================================================
func get_save_data() -> Dictionary:
	return {
		"party": party.duplicate(true),
		"inventory": inventory.duplicate(true),
		"gold": gold,
		"active_quests": active_quests.duplicate(),
		"completed_quests": completed_quests.duplicate(),
		"story_flags": story_flags.duplicate(),
		"current_map": current_map,
		"player_position": {"x": player_position.x, "y": player_position.y},
		"player_direction": player_direction,
		"play_time": play_time
	}

# ============================================================
# セーブデータの読み込み
# ============================================================
func load_save_data(data: Dictionary) -> void:
	party.assign(data.get("party", []))
	inventory.assign(data.get("inventory", []))
	gold = data.get("gold", 0)
	active_quests.assign(data.get("active_quests", []))
	completed_quests.assign(data.get("completed_quests", []))
	story_flags = data.get("story_flags", {})
	current_map = data.get("current_map", "")
	var pos = data.get("player_position", {"x": 0, "y": 0})
	player_position = Vector2(pos.x, pos.y)
	player_direction = data.get("player_direction", "down")
	play_time = data.get("play_time", 0.0)

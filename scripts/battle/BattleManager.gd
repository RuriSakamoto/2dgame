# ============================================================
# BattleManager.gd
# 戦闘システムの中核となる管理クラス
# ターン制コマンドバトルの制御
# ============================================================
extends Node
class_name BattleManager

# ============================================================
# シグナル
# ============================================================
signal battle_started
signal turn_started(turn_number: int)
signal action_executed(actor: Dictionary, action: Dictionary, result: Dictionary)
signal turn_ended(turn_number: int)
signal battle_ended(result: String)  # "victory", "defeat", "escape"
signal enemy_defeated(enemy: Dictionary)
signal party_member_defeated(member: Dictionary)
signal level_up(member: Dictionary, new_level: int)

# ============================================================
# 戦闘状態
# ============================================================
enum BattleState { 
	INACTIVE,
	STARTING,
	PLAYER_TURN,
	ENEMY_TURN,
	EXECUTING,
	VICTORY,
	DEFEAT,
	ESCAPE
}

var current_state: BattleState = BattleState.INACTIVE

# ============================================================
# 戦闘データ
# ============================================================
var party: Array = []           # パーティメンバー（コピー）
var enemies: Array = []         # 敵グループ
var turn_order: Array = []      # 行動順
var current_turn: int = 0
var action_queue: Array = []    # 行動キュー

# ============================================================
# 戦闘設定
# ============================================================
var can_escape: bool = true
var escape_chance: float = 0.5
var battle_bgm: String = ""
var previous_bgm: String = ""

# ============================================================
# 報酬
# ============================================================
var total_exp: int = 0
var total_gold: int = 0
var dropped_items: Array = []

# ============================================================
# 戦闘開始
# ============================================================
func start_battle(enemy_data_list: Array, _can_escape: bool = true, _battle_bgm: String = "") -> void:
	current_state = BattleState.STARTING
	can_escape = _can_escape
	
	# パーティのコピーを作成（戦闘中の変更用）
	party = []
	for member in GameManager.party:
		party.append(member.duplicate(true))
	
	# 敵のインスタンス化
	enemies = []
	total_exp = 0
	total_gold = 0
	dropped_items = []
	
	for enemy_data in enemy_data_list:
		var enemy = enemy_data.create_runtime_data()
		enemies.append(enemy)
		total_exp += enemy_data.exp_reward
		total_gold += enemy_data.gold_reward
	
	# BGM変更
	if not _battle_bgm.is_empty():
		battle_bgm = _battle_bgm
		previous_bgm = AudioManager.get_current_bgm()
		AudioManager.play_bgm(battle_bgm)
	
	current_turn = 0
	action_queue.clear()
	
	battle_started.emit()
	
	# 最初のターン開始
	await get_tree().create_timer(0.5).timeout
	_start_turn()

# ============================================================
# ターン開始
# ============================================================
func _start_turn() -> void:
	current_turn += 1
	turn_started.emit(current_turn)
	
	# 行動順を決定（速度順）
	_calculate_turn_order()
	
	# プレイヤーの行動選択フェーズへ
	current_state = BattleState.PLAYER_TURN

# ============================================================
# 行動順計算
# ============================================================
func _calculate_turn_order() -> void:
	turn_order.clear()
	
	# 生存しているパーティメンバー
	for member in party:
		if member.current_hp > 0:
			turn_order.append({"type": "party", "data": member})
	
	# 生存している敵
	for enemy in enemies:
		if enemy.current_hp > 0:
			turn_order.append({"type": "enemy", "data": enemy})
	
	# 速度順にソート（降順）
	turn_order.sort_custom(func(a, b): return a.data.speed > b.data.speed)

# ============================================================
# プレイヤーアクション設定
# ============================================================
func set_player_action(member: Dictionary, action: Dictionary) -> void:
	"""
	action形式:
	{
		"type": "attack" / "skill" / "item" / "defend" / "escape",
		"target_index": int,  # 敵または味方のインデックス
		"skill_id": String,   # スキル使用時
		"item_id": String     # アイテム使用時
	}
	"""
	action_queue.append({
		"actor": member,
		"actor_type": "party",
		"action": action
	})

# ============================================================
# 全員のアクション確定後、実行フェーズへ
# ============================================================
func execute_turn() -> void:
	current_state = BattleState.EXECUTING
	
	# 敵のアクションを追加
	for enemy in enemies:
		if enemy.current_hp > 0:
			var enemy_action = _get_enemy_action(enemy)
			action_queue.append({
				"actor": enemy,
				"actor_type": "enemy",
				"action": enemy_action
			})
	
	# 速度順にソート
	action_queue.sort_custom(func(a, b): return a.actor.speed > b.actor.speed)
	
	# アクション実行
	for queued_action in action_queue:
		if current_state != BattleState.EXECUTING:
			break
		
		await _execute_action(queued_action)
		await get_tree().create_timer(0.3).timeout
		
		# 戦闘終了チェック
		if _check_battle_end():
			return
	
	# 次のターンへ
	action_queue.clear()
	_start_turn()

# ============================================================
# アクション実行
# ============================================================
func _execute_action(queued_action: Dictionary) -> void:
	var actor = queued_action.actor
	var actor_type = queued_action.actor_type
	var action = queued_action.action
	
	# 行動者が戦闘不能ならスキップ
	if actor.current_hp <= 0:
		return
	
	var result = {}
	
	match action.type:
		"attack":
			result = _execute_attack(actor, actor_type, action)
		"skill":
			result = _execute_skill(actor, actor_type, action)
		"item":
			result = _execute_item(actor, action)
		"defend":
			result = _execute_defend(actor)
		"escape":
			result = _execute_escape()
	
	action_executed.emit(actor, action, result)

# ============================================================
# 通常攻撃
# ============================================================
func _execute_attack(actor: Dictionary, actor_type: String, action: Dictionary) -> Dictionary:
	var target: Dictionary
	var target_type: String
	
	if actor_type == "party":
		# パーティが攻撃 → 敵がターゲット
		var target_index = action.get("target_index", 0)
		target_index = clampi(target_index, 0, enemies.size() - 1)
		target = enemies[target_index]
		target_type = "enemy"
	else:
		# 敵が攻撃 → パーティがターゲット
		var target_index = action.get("target_index", 0)
		target_index = clampi(target_index, 0, party.size() - 1)
		target = party[target_index]
		target_type = "party"
	
	# ターゲットが戦闘不能なら別のターゲットを選択
	if target.current_hp <= 0:
		target = _get_alive_target(target_type)
		if target == null:
			return {"success": false, "message": "ターゲットがいない"}
	
	# ダメージ計算
	var damage = _calculate_physical_damage(actor, target)
	
	# クリティカル判定
	var is_critical = randf() < 0.1 + (actor.luck * 0.002)
	if is_critical:
		damage = int(damage * 1.5)
	
	# ダメージ適用
	target.current_hp = max(target.current_hp - damage, 0)
	
	var result = {
		"success": true,
		"damage": damage,
		"critical": is_critical,
		"target": target,
		"message": actor.name + "の攻撃！" + target.name + "に" + str(damage) + "のダメージ！"
	}
	
	if is_critical:
		result.message = "クリティカル！" + result.message
	
	# 戦闘不能チェック
	if target.current_hp <= 0:
		if target_type == "enemy":
			enemy_defeated.emit(target)
			result.message += " " + target.name + "を倒した！"
		else:
			party_member_defeated.emit(target)
			result.message += " " + target.name + "は倒れた..."
	
	return result

# ============================================================
# スキル使用
# ============================================================
func _execute_skill(actor: Dictionary, actor_type: String, action: Dictionary) -> Dictionary:
	var skill_id = action.get("skill_id", "")
	# TODO: スキルデータの読み込みと実行
	
	var result = {
		"success": true,
		"message": actor.name + "はスキルを使った！"
	}
	
	return result

# ============================================================
# アイテム使用
# ============================================================
func _execute_item(actor: Dictionary, action: Dictionary) -> Dictionary:
	var item_id = action.get("item_id", "")
	var target_index = action.get("target_index", 0)
	var target = party[clampi(target_index, 0, party.size() - 1)]
	
	# TODO: アイテムデータの読み込みと効果適用
	
	var result = {
		"success": true,
		"message": actor.name + "はアイテムを使った！"
	}
	
	return result

# ============================================================
# 防御
# ============================================================
func _execute_defend(actor: Dictionary) -> Dictionary:
	# 防御状態をセット（このターンダメージ半減）
	if "defending" not in actor:
		actor["defending"] = true
	
	return {
		"success": true,
		"message": actor.name + "は身を守っている"
	}

# ============================================================
# 逃走
# ============================================================
func _execute_escape() -> Dictionary:
	if not can_escape:
		return {"success": false, "message": "逃げられない！"}
	
	if randf() < escape_chance:
		current_state = BattleState.ESCAPE
		return {"success": true, "message": "うまく逃げ切れた！"}
	else:
		return {"success": false, "message": "逃げられなかった！"}

# ============================================================
# 物理ダメージ計算
# ============================================================
func _calculate_physical_damage(attacker: Dictionary, defender: Dictionary) -> int:
	var base_damage = attacker.attack * 2 - defender.defense
	
	# 防御中なら半減
	if defender.get("defending", false):
		base_damage = int(base_damage * 0.5)
		defender["defending"] = false
	
	# 最低ダメージ保証
	base_damage = max(base_damage, 1)
	
	# ランダム幅（±10%）
	var variance = randf_range(0.9, 1.1)
	
	return int(base_damage * variance)

# ============================================================
# 生存ターゲット取得
# ============================================================
func _get_alive_target(target_type: String) -> Dictionary:
	var target_list = enemies if target_type == "enemy" else party
	
	for target in target_list:
		if target.current_hp > 0:
			return target
	
	return {}

# ============================================================
# 敵の行動決定
# ============================================================
func _get_enemy_action(enemy: Dictionary) -> Dictionary:
	# ランダムにターゲット選択
	var alive_party: Array = []
	for i in range(party.size()):
		if party[i].current_hp > 0:
			alive_party.append(i)
	
	var target_index = alive_party[randi() % alive_party.size()] if alive_party.size() > 0 else 0
	
	return {
		"type": "attack",
		"target_index": target_index
	}

# ============================================================
# 戦闘終了チェック
# ============================================================
func _check_battle_end() -> bool:
	# 逃走成功
	if current_state == BattleState.ESCAPE:
		_end_battle("escape")
		return true
	
	# 敵全滅チェック
	var all_enemies_dead = true
	for enemy in enemies:
		if enemy.current_hp > 0:
			all_enemies_dead = false
			break
	
	if all_enemies_dead:
		current_state = BattleState.VICTORY
		_end_battle("victory")
		return true
	
	# パーティ全滅チェック
	var all_party_dead = true
	for member in party:
		if member.current_hp > 0:
			all_party_dead = false
			break
	
	if all_party_dead:
		current_state = BattleState.DEFEAT
		_end_battle("defeat")
		return true
	
	return false

# ============================================================
# 戦闘終了
# ============================================================
func _end_battle(result: String) -> void:
	match result:
		"victory":
			# 報酬付与
			_give_rewards()
		"defeat":
			# ゲームオーバー処理は呼び出し元で
			pass
		"escape":
			# 逃走成功
			pass
	
	# パーティの状態を本体に反映
	_sync_party_to_game_manager()
	
	# BGMを戻す
	if not previous_bgm.is_empty():
		AudioManager.play_bgm(previous_bgm)
	
	battle_ended.emit(result)
	current_state = BattleState.INACTIVE

# ============================================================
# 報酬付与
# ============================================================
func _give_rewards() -> void:
	# 経験値
	for member in party:
		if member.current_hp > 0:
			member.exp += total_exp
			_check_level_up(member)
	
	# ゴールド
	GameManager.add_gold(total_gold)
	
	# ドロップアイテム
	for item_id in dropped_items:
		GameManager.add_item(item_id)

# ============================================================
# レベルアップチェック
# ============================================================
func _check_level_up(member: Dictionary) -> void:
	while member.exp >= member.exp_to_next and member.level < 99:
		member.level += 1
		member.exp -= member.exp_to_next
		member.exp_to_next = int(pow(member.level + 1, 3) * 4) - int(pow(member.level, 3) * 4)
		
		# ステータス上昇（仮の成長率）
		member.max_hp += randi_range(5, 15)
		member.max_mp += randi_range(2, 5)
		member.attack += randi_range(1, 3)
		member.defense += randi_range(1, 3)
		member.magic += randi_range(1, 3)
		member.magic_defense += randi_range(1, 3)
		member.speed += randi_range(0, 2)
		member.luck += randi_range(0, 2)
		
		# HP/MP全回復
		member.current_hp = member.max_hp
		member.current_mp = member.max_mp
		
		level_up.emit(member, member.level)

# ============================================================
# パーティ状態をGameManagerに反映
# ============================================================
func _sync_party_to_game_manager() -> void:
	for i in range(GameManager.party.size()):
		if i < party.size():
			# 戦闘中の変更を反映
			GameManager.party[i].current_hp = party[i].current_hp
			GameManager.party[i].current_mp = party[i].current_mp
			GameManager.party[i].exp = party[i].exp
			GameManager.party[i].level = party[i].level
			GameManager.party[i].max_hp = party[i].max_hp
			GameManager.party[i].max_mp = party[i].max_mp
			GameManager.party[i].attack = party[i].attack
			GameManager.party[i].defense = party[i].defense
			GameManager.party[i].magic = party[i].magic
			GameManager.party[i].magic_defense = party[i].magic_defense
			GameManager.party[i].speed = party[i].speed
			GameManager.party[i].luck = party[i].luck

# ============================================================
# ユーティリティ
# ============================================================
func get_alive_party() -> Array:
	var alive: Array = []
	for member in party:
		if member.current_hp > 0:
			alive.append(member)
	return alive

func get_alive_enemies() -> Array:
	var alive: Array = []
	for enemy in enemies:
		if enemy.current_hp > 0:
			alive.append(enemy)
	return alive

func is_party_turn() -> bool:
	return current_state == BattleState.PLAYER_TURN

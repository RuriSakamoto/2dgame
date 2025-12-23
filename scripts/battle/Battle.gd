# ============================================================
# Battle.gd
# 戦闘シーンの制御スクリプト
# ドラクエ式の戦闘画面（敵のみ表示）
# ============================================================
extends Control

# ============================================================
# 戦闘状態
# ============================================================
enum Phase {
	INTRO,           # 戦闘開始演出
	COMMAND_SELECT,  # コマンド選択
	TARGET_SELECT,   # ターゲット選択
	EXECUTING,       # 行動実行中
	RESULT           # 結果表示
}

var current_phase: Phase = Phase.INTRO

# ============================================================
# 選択状態
# ============================================================
var current_member_index: int = 0  # 行動選択中のメンバー
var current_command: int = 0       # 選択中のコマンド
var current_target: int = 0        # 選択中のターゲット

var commands = ["たたかう", "スキル", "アイテム", "ぼうぎょ", "にげる"]
var selected_actions: Array = []   # 選択済みアクション

# ============================================================
# ノード参照
# ============================================================
@onready var enemy_container: HBoxContainer = $EnemyContainer
@onready var command_panel: Panel = $CommandPanel
@onready var command_list: VBoxContainer = $CommandPanel/CommandList
@onready var message_panel: Panel = $MessagePanel
@onready var message_label: RichTextLabel = $MessagePanel/MessageLabel
@onready var party_status_panel: Panel = $PartyStatusPanel
@onready var party_status_list: VBoxContainer = $PartyStatusPanel/PartyStatusList
@onready var target_cursor: Sprite2D = $TargetCursor

# ============================================================
# 戦闘マネージャー
# ============================================================
var battle_manager: BattleManager

# ============================================================
# 初期化
# ============================================================
func _ready():
	GameManager.set_state(GameManager.GameState.BATTLE)
	
	# BattleManagerのインスタンス作成
	battle_manager = BattleManager.new()
	add_child(battle_manager)
	
	# シグナル接続
	battle_manager.battle_started.connect(_on_battle_started)
	battle_manager.turn_started.connect(_on_turn_started)
	battle_manager.action_executed.connect(_on_action_executed)
	battle_manager.battle_ended.connect(_on_battle_ended)
	battle_manager.enemy_defeated.connect(_on_enemy_defeated)
	battle_manager.level_up.connect(_on_level_up)
	
	_setup_ui()
	_hide_all_panels()
	
	# テスト用：戦闘開始
	_start_test_battle()

func _setup_ui():
	# コマンドリスト作成
	if command_list:
		for child in command_list.get_children():
			child.queue_free()
		
		for cmd in commands:
			var label = Label.new()
			label.text = "  " + cmd
			label.add_theme_font_size_override("font_size", 16)
			command_list.add_child(label)
	
	# ターゲットカーソル非表示
	if target_cursor:
		target_cursor.visible = false

func _hide_all_panels():
	if command_panel:
		command_panel.visible = false
	if message_panel:
		message_panel.visible = false

# ============================================================
# テスト用戦闘開始
# ============================================================
func _start_test_battle():
	# テスト用の敵データを作成
	var test_enemy = EnemyData.new()
	test_enemy.id = "slime"
	test_enemy.name = "スライム"
	test_enemy.max_hp = 30
	test_enemy.max_mp = 5
	test_enemy.attack = 8
	test_enemy.defense = 4
	test_enemy.magic = 3
	test_enemy.magic_defense = 3
	test_enemy.speed = 5
	test_enemy.luck = 3
	test_enemy.exp_reward = 10
	test_enemy.gold_reward = 5
	
	battle_manager.start_battle([test_enemy])

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	match current_phase:
		Phase.COMMAND_SELECT:
			_handle_command_input()
		Phase.TARGET_SELECT:
			_handle_target_input()

func _handle_command_input():
	if Input.is_action_just_pressed("move_up"):
		_move_command(-1)
	elif Input.is_action_just_pressed("move_down"):
		_move_command(1)
	elif Input.is_action_just_pressed("confirm"):
		_select_command()
	elif Input.is_action_just_pressed("cancel"):
		_cancel_command()

func _handle_target_input():
	if Input.is_action_just_pressed("move_left"):
		_move_target(-1)
	elif Input.is_action_just_pressed("move_right"):
		_move_target(1)
	elif Input.is_action_just_pressed("confirm"):
		_select_target()
	elif Input.is_action_just_pressed("cancel"):
		_cancel_target()

# ============================================================
# コマンド選択
# ============================================================
func _move_command(direction: int):
	AudioManager.play_cursor()
	current_command = wrapi(current_command + direction, 0, commands.size())
	_update_command_display()

func _update_command_display():
	for i in range(command_list.get_child_count()):
		var label = command_list.get_child(i)
		if i == current_command:
			label.text = "▶ " + commands[i]
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + commands[i]
			label.add_theme_color_override("font_color", Color.WHITE)

func _select_command():
	AudioManager.play_confirm()
	
	match current_command:
		0:  # たたかう
			current_phase = Phase.TARGET_SELECT
			current_target = 0
			_show_target_cursor()
		1:  # スキル
			# TODO: スキルメニュー表示
			_show_message("スキルはまだ実装されていません")
		2:  # アイテム
			# TODO: アイテムメニュー表示
			_show_message("アイテムはまだ実装されていません")
		3:  # ぼうぎょ
			_register_action({"type": "defend"})
		4:  # にげる
			_register_action({"type": "escape"})

func _cancel_command():
	AudioManager.play_cancel()
	
	# 前のメンバーに戻る
	if current_member_index > 0:
		current_member_index -= 1
		selected_actions.pop_back()
		_update_party_status()

# ============================================================
# ターゲット選択
# ============================================================
func _move_target(direction: int):
	AudioManager.play_cursor()
	var alive_enemies = battle_manager.get_alive_enemies()
	current_target = wrapi(current_target + direction, 0, alive_enemies.size())
	_update_target_cursor()

func _show_target_cursor():
	if target_cursor:
		target_cursor.visible = true
		_update_target_cursor()

func _update_target_cursor():
	if not target_cursor:
		return
	
	var alive_enemies = battle_manager.get_alive_enemies()
	if current_target < alive_enemies.size():
		# 敵スプライトの位置にカーソルを移動
		var enemy_sprites = enemy_container.get_children()
		if current_target < enemy_sprites.size():
			target_cursor.global_position = enemy_sprites[current_target].global_position + Vector2(0, -50)

func _select_target():
	AudioManager.play_confirm()
	
	target_cursor.visible = false
	
	# アクションを登録
	_register_action({
		"type": "attack",
		"target_index": current_target
	})

func _cancel_target():
	AudioManager.play_cancel()
	target_cursor.visible = false
	current_phase = Phase.COMMAND_SELECT

# ============================================================
# アクション登録
# ============================================================
func _register_action(action: Dictionary):
	var current_member = battle_manager.party[current_member_index]
	battle_manager.set_player_action(current_member, action)
	selected_actions.append(action)
	
	current_member_index += 1
	
	# 全員のアクションが決まったら実行
	var alive_party = battle_manager.get_alive_party()
	if current_member_index >= alive_party.size():
		current_phase = Phase.EXECUTING
		command_panel.visible = false
		battle_manager.execute_turn()
	else:
		# 次のメンバーのコマンド選択
		current_command = 0
		current_phase = Phase.COMMAND_SELECT
		_update_command_display()
		_update_party_status()

# ============================================================
# シグナルハンドラ
# ============================================================
func _on_battle_started():
	current_phase = Phase.INTRO
	
	# 敵表示
	_display_enemies()
	
	# パーティステータス表示
	_update_party_status()
	party_status_panel.visible = true
	
	# 戦闘開始メッセージ
	var enemy_names = ""
	for enemy in battle_manager.enemies:
		if not enemy_names.is_empty():
			enemy_names += "と"
		enemy_names += enemy.name
	
	await _show_message(enemy_names + "が現れた！")

func _on_turn_started(turn_number: int):
	current_phase = Phase.COMMAND_SELECT
	current_member_index = 0
	current_command = 0
	selected_actions.clear()
	
	command_panel.visible = true
	_update_command_display()
	_update_party_status()

func _on_action_executed(actor: Dictionary, action: Dictionary, result: Dictionary):
	# メッセージ表示
	if result.has("message"):
		await _show_message(result.message)
	
	# パーティステータス更新
	_update_party_status()
	
	# 敵HP更新
	_update_enemy_display()

func _on_battle_ended(result: String):
	current_phase = Phase.RESULT
	command_panel.visible = false
	
	match result:
		"victory":
			await _show_message("戦闘に勝利した！")
			await _show_message(str(battle_manager.total_exp) + "の経験値を獲得！")
			await _show_message(str(battle_manager.total_gold) + "Gを手に入れた！")
			
			# フィールドに戻る
			await get_tree().create_timer(1.0).timeout
			GameManager.set_state(GameManager.GameState.FIELD)
			SceneManager.change_scene(GameManager.current_map)
		
		"defeat":
			await _show_message("全滅した...")
			await get_tree().create_timer(1.0).timeout
			# ゲームオーバー画面へ
			SceneManager.show_game_over()
		
		"escape":
			await _show_message("逃げ切った！")
			await get_tree().create_timer(1.0).timeout
			GameManager.set_state(GameManager.GameState.FIELD)
			SceneManager.change_scene(GameManager.current_map)

func _on_enemy_defeated(enemy: Dictionary):
	# 敵スプライトをフェードアウト
	var enemy_index = battle_manager.enemies.find(enemy)
	if enemy_index >= 0 and enemy_index < enemy_container.get_child_count():
		var enemy_sprite = enemy_container.get_child(enemy_index)
		var tween = create_tween()
		tween.tween_property(enemy_sprite, "modulate:a", 0.0, 0.5)

func _on_level_up(member: Dictionary, new_level: int):
	await _show_message(member.name + "はレベル" + str(new_level) + "になった！")

# ============================================================
# 敵表示
# ============================================================
func _display_enemies():
	# 既存の敵スプライトをクリア
	for child in enemy_container.get_children():
		child.queue_free()
	
	# 敵スプライトを作成
	for enemy in battle_manager.enemies:
		var sprite = Sprite2D.new()
		
		# テクスチャがあれば設定（なければ仮の矩形）
		if enemy.sprite_path and ResourceLoader.exists(enemy.sprite_path):
			sprite.texture = load(enemy.sprite_path)
		else:
			# 仮のスプライト（色付き矩形）
			var texture = PlaceholderTexture2D.new()
			texture.size = Vector2(64, 64)
			sprite.texture = texture
			sprite.modulate = Color(0.5, 0.8, 0.5)
		
		# 名前ラベル
		var name_label = Label.new()
		name_label.text = enemy.name
		name_label.position = Vector2(-32, 40)
		name_label.add_theme_font_size_override("font_size", 12)
		sprite.add_child(name_label)
		
		enemy_container.add_child(sprite)

func _update_enemy_display():
	for i in range(battle_manager.enemies.size()):
		if i < enemy_container.get_child_count():
			var enemy = battle_manager.enemies[i]
			var sprite = enemy_container.get_child(i)
			
			# 戦闘不能なら半透明
			if enemy.current_hp <= 0:
				sprite.modulate.a = 0.3

# ============================================================
# パーティステータス表示
# ============================================================
func _update_party_status():
	if not party_status_list:
		return
	
	# 既存のステータスをクリア
	for child in party_status_list.get_children():
		child.queue_free()
	
	# 各メンバーのステータスを表示
	for i in range(battle_manager.party.size()):
		var member = battle_manager.party[i]
		var hbox = HBoxContainer.new()
		hbox.custom_minimum_size = Vector2(250, 30)
		
		# 選択中マーカー
		var marker_label = Label.new()
		if current_phase == Phase.COMMAND_SELECT and i == current_member_index:
			marker_label.text = "▶"
		else:
			marker_label.text = "  "
		marker_label.custom_minimum_size = Vector2(20, 0)
		hbox.add_child(marker_label)
		
		# 名前
		var name_label = Label.new()
		name_label.text = member.name
		name_label.custom_minimum_size = Vector2(80, 0)
		name_label.add_theme_font_size_override("font_size", 14)
		hbox.add_child(name_label)
		
		# HP
		var hp_label = Label.new()
		hp_label.text = "HP:" + str(member.current_hp) + "/" + str(member.max_hp)
		hp_label.custom_minimum_size = Vector2(90, 0)
		hp_label.add_theme_font_size_override("font_size", 14)
		if member.current_hp <= 0:
			hp_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		elif member.current_hp < member.max_hp * 0.3:
			hp_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
		hbox.add_child(hp_label)
		
		# MP
		var mp_label = Label.new()
		mp_label.text = "MP:" + str(member.current_mp) + "/" + str(member.max_mp)
		mp_label.add_theme_font_size_override("font_size", 14)
		hbox.add_child(mp_label)
		
		party_status_list.add_child(hbox)

# ============================================================
# メッセージ表示
# ============================================================
func _show_message(text: String) -> void:
	message_panel.visible = true
	message_label.text = text
	
	# 入力待ち
	await get_tree().create_timer(0.5).timeout
	
	while not Input.is_action_just_pressed("confirm"):
		await get_tree().process_frame
	
	AudioManager.play_confirm()
	message_panel.visible = false
	
	await get_tree().create_timer(0.1).timeout

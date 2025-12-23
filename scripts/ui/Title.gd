# ============================================================
# Title.gd
# タイトル画面の制御スクリプト
# ============================================================
extends Control

# ============================================================
# メニュー項目
# ============================================================
enum MenuItem { NEW_GAME, CONTINUE, OPTIONS, EXIT }

var menu_items = ["はじめから", "つづきから", "オプション", "おわる"]
var current_selection: int = 0
var can_input: bool = true

# ============================================================
# ノード参照
# ============================================================
@onready var title_label: Label = $TitleLabel
@onready var menu_container: VBoxContainer = $MenuContainer
@onready var version_label: Label = $VersionLabel

# ============================================================
# 初期化
# ============================================================
func _ready():
	GameManager.current_state = GameManager.GameState.TITLE
	
	_setup_ui()
	_create_menu_items()
	_update_selection()
	
	# BGM再生
	# AudioManager.play_bgm("res://assets/audio/bgm/title.ogg")
	
	# フェードイン
	SceneManager.instant_fade_in()

func _setup_ui():
	# タイトルラベル設定
	if title_label:
		title_label.text = "Fantasy RPG"
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	
	# バージョン表示
	if version_label:
		version_label.text = "Ver 0.1.0"

func _create_menu_items():
	if not menu_container:
		return
	
	# 既存の子をクリア
	for child in menu_container.get_children():
		child.queue_free()
	
	# メニュー項目を作成
	for i in range(menu_items.size()):
		var label = Label.new()
		label.text = "  " + menu_items[i]
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 20)
		label.add_theme_color_override("font_color", Color.WHITE)
		menu_container.add_child(label)
	
	# 「つづきから」の有効/無効
	_update_continue_availability()

func _update_continue_availability():
	if menu_container.get_child_count() > MenuItem.CONTINUE:
		var continue_label = menu_container.get_child(MenuItem.CONTINUE)
		if not SaveManager.has_any_save():
			continue_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	if not can_input:
		return
	
	if Input.is_action_just_pressed("move_up"):
		_move_selection(-1)
	elif Input.is_action_just_pressed("move_down"):
		_move_selection(1)
	elif Input.is_action_just_pressed("confirm"):
		_select_item()

func _move_selection(direction: int):
	AudioManager.play_cursor()
	current_selection = wrapi(current_selection + direction, 0, menu_items.size())
	_update_selection()

func _update_selection():
	for i in range(menu_container.get_child_count()):
		var label = menu_container.get_child(i)
		if i == current_selection:
			label.text = "▶ " + menu_items[i]
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + menu_items[i]
			# 「つづきから」が無効な場合はグレー
			if i == MenuItem.CONTINUE and not SaveManager.has_any_save():
				label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
			else:
				label.add_theme_color_override("font_color", Color.WHITE)

func _select_item():
	match current_selection:
		MenuItem.NEW_GAME:
			_start_new_game()
		MenuItem.CONTINUE:
			_show_load_screen()
		MenuItem.OPTIONS:
			_show_options()
		MenuItem.EXIT:
			_exit_game()

# ============================================================
# メニュー処理
# ============================================================
func _start_new_game():
	AudioManager.play_confirm()
	can_input = false
	
	# ゲームデータ初期化
	GameManager.new_game()
	
	# 初期キャラクターを追加（仮データ）
	var initial_character = {
		"id": "hero",
		"name": "主人公",
		"level": 1,
		"exp": 0,
		"exp_to_next": 32,
		"current_hp": 100,
		"current_mp": 20,
		"max_hp": 100,
		"max_mp": 20,
		"attack": 12,
		"defense": 10,
		"magic": 8,
		"magic_defense": 8,
		"speed": 10,
		"luck": 10,
		"element": 0,
		"element_weakness": 0,
		"element_resist": 0,
		"weapon": "",
		"armor": "",
		"accessory": "",
		"skills": ["attack"],
		"status_effects": [],
		"portrait_path": "",
		"map_sprite_path": ""
	}
	GameManager.add_party_member(initial_character)
	
	# 最初のマップへ
	GameManager.current_map = "res://scenes/map/start_village.tscn"
	GameManager.player_position = Vector2(320, 320)
	GameManager.player_direction = "down"
	
	# シーン遷移
	await SceneManager.change_scene("res://scenes/map/start_village.tscn")

func _show_load_screen():
	if not SaveManager.has_any_save():
		AudioManager.play_buzzer()
		return
	
	AudioManager.play_confirm()
	can_input = false
	
	# ロード画面を表示
	var load_screen = preload("res://scenes/ui/save_load_screen.tscn").instantiate()
	load_screen.mode = "load"
	load_screen.connect("closed", _on_load_screen_closed)
	add_child(load_screen)

func _on_load_screen_closed():
	can_input = true
	_update_selection()

func _show_options():
	AudioManager.play_confirm()
	can_input = false
	
	# オプション画面を表示
	var options_screen = preload("res://scenes/ui/options_screen.tscn").instantiate()
	options_screen.connect("closed", _on_options_closed)
	add_child(options_screen)

func _on_options_closed():
	can_input = true

func _exit_game():
	AudioManager.play_confirm()
	can_input = false
	
	await SceneManager._fade_out()
	get_tree().quit()

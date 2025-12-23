# ============================================================
# GameOver.gd
# ゲームオーバー画面
# ============================================================
extends Control

var current_selection: int = 0
var menu_items = ["最後のセーブから", "タイトルに戻る"]

@onready var menu_container: VBoxContainer = $MenuContainer

func _ready():
	GameManager.current_state = GameManager.GameState.TITLE
	
	_setup_menu()
	_update_display()
	
	# BGM停止
	AudioManager.stop_bgm()
	
	# フェードイン
	SceneManager.instant_fade_in()

func _setup_menu():
	for child in menu_container.get_children():
		child.queue_free()
	
	for item in menu_items:
		var label = Label.new()
		label.text = "  " + item
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size", 18)
		menu_container.add_child(label)

func _update_display():
	for i in range(menu_container.get_child_count()):
		var label = menu_container.get_child(i)
		if i == current_selection:
			label.text = "▶ " + menu_items[i]
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + menu_items[i]
			label.add_theme_color_override("font_color", Color.WHITE)

func _process(delta):
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, menu_items.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, menu_items.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_select_item()

func _select_item():
	AudioManager.play_confirm()
	
	match current_selection:
		0:  # 最後のセーブから
			_load_last_save()
		1:  # タイトルに戻る
			SceneManager.return_to_title()

func _load_last_save():
	# 最新のセーブを探す
	for i in range(1, 4):
		if SaveManager.has_save(i):
			SaveManager.load_game(i)
			GameManager.set_state(GameManager.GameState.FIELD)
			SceneManager.change_scene(GameManager.current_map)
			return
	
	# セーブがなければタイトルへ
	SceneManager.return_to_title()

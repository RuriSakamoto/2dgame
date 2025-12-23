# ============================================================
# SystemMenu.gd
# システムメニュー（セーブ、オプション、タイトルへ）
# ============================================================
extends CanvasLayer

signal closed
signal title_requested

var current_selection: int = 0
var menu_items = ["セーブ", "オプション", "タイトルに戻る", "閉じる"]

@onready var panel: Panel = $Panel
@onready var menu_list: VBoxContainer = $Panel/MenuList
@onready var title_label: Label = $Panel/TitleLabel

func _ready():
	layer = 11
	_setup_menu()
	_update_display()
	AudioManager.play_confirm()

func _setup_menu():
	if title_label:
		title_label.text = "システム"
	
	for child in menu_list.get_children():
		child.queue_free()
	
	for item in menu_items:
		var label = Label.new()
		label.text = "  " + item
		label.add_theme_font_size_override("font_size", 18)
		menu_list.add_child(label)

func _update_display():
	for i in range(menu_list.get_child_count()):
		var label = menu_list.get_child(i)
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
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _select_item():
	AudioManager.play_confirm()
	
	match current_selection:
		0:  # セーブ
			_open_save_screen()
		1:  # オプション
			_open_options()
		2:  # タイトルに戻る
			_confirm_return_to_title()
		3:  # 閉じる
			_close()

func _open_save_screen():
	var save_screen = preload("res://scenes/ui/save_load_screen.tscn").instantiate()
	save_screen.mode = "save"
	save_screen.connect("closed", _on_submenu_closed)
	add_child(save_screen)

func _open_options():
	var options_screen = preload("res://scenes/ui/options_screen.tscn").instantiate()
	options_screen.connect("closed", _on_submenu_closed)
	add_child(options_screen)

func _confirm_return_to_title():
	# 確認ダイアログ
	var dialog = [
		{"name": "", "text": "タイトルに戻りますか？\nセーブされていないデータは失われます。", "choices": ["はい", "いいえ"]}
	]
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	if DialogManager.get_last_choice() == 0:
		title_requested.emit()
		queue_free()

func _on_submenu_closed():
	_update_display()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

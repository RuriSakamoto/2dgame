# ============================================================
# SaveLoadScreen.gd
# セーブ/ロード画面（3スロット対応）
# ============================================================
extends CanvasLayer

signal closed

@export var mode: String = "save"  # "save" or "load"

var current_selection: int = 0
var slots_info: Array = []

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var slot_container: VBoxContainer = $Panel/SlotContainer

func _ready():
	layer = 12
	_load_slots_info()
	_setup_ui()
	_update_display()
	AudioManager.play_confirm()

func _load_slots_info():
	slots_info = SaveManager.get_all_slots_info()

func _setup_ui():
	if title_label:
		title_label.text = "セーブ" if mode == "save" else "ロード"

func _update_display():
	# スロットコンテナをクリア
	for child in slot_container.get_children():
		child.queue_free()
	
	# 各スロットを表示
	for i in range(slots_info.size()):
		var slot = slots_info[i]
		var slot_panel = _create_slot_panel(i, slot)
		slot_container.add_child(slot_panel)

func _create_slot_panel(index: int, slot: Dictionary) -> PanelContainer:
	var panel_container = PanelContainer.new()
	panel_container.custom_minimum_size = Vector2(400, 80)
	
	# 選択中のスタイル
	var style = StyleBoxFlat.new()
	if index == current_selection:
		style.bg_color = Color(0.3, 0.3, 0.4)
		style.border_width_left = 4
		style.border_color = Color(1, 0.9, 0.5)
	else:
		style.bg_color = Color(0.2, 0.2, 0.25)
	panel_container.add_theme_stylebox_override("panel", style)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	panel_container.add_child(vbox)
	
	# スロット番号
	var slot_label = Label.new()
	slot_label.text = "スロット " + str(slot.slot)
	slot_label.add_theme_font_size_override("font_size", 16)
	if index == current_selection:
		slot_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
	vbox.add_child(slot_label)
	
	if slot.empty:
		# 空のスロット
		var empty_label = Label.new()
		empty_label.text = "--- 空き ---"
		empty_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		vbox.add_child(empty_label)
	else:
		# データあり
		var info_hbox = HBoxContainer.new()
		
		var leader_label = Label.new()
		leader_label.text = slot.party_leader
		leader_label.custom_minimum_size = Vector2(100, 0)
		leader_label.add_theme_font_size_override("font_size", 14)
		info_hbox.add_child(leader_label)
		
		var location_label = Label.new()
		location_label.text = slot.location
		location_label.custom_minimum_size = Vector2(120, 0)
		location_label.add_theme_font_size_override("font_size", 14)
		info_hbox.add_child(location_label)
		
		var time_label = Label.new()
		time_label.text = slot.play_time
		time_label.add_theme_font_size_override("font_size", 14)
		info_hbox.add_child(time_label)
		
		vbox.add_child(info_hbox)
		
		var date_label = Label.new()
		date_label.text = slot.save_date
		date_label.add_theme_font_size_override("font_size", 12)
		date_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		vbox.add_child(date_label)
	
	return panel_container

func _process(delta):
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, slots_info.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, slots_info.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_select_slot()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _select_slot():
	var slot_number = current_selection + 1
	var slot = slots_info[current_selection]
	
	if mode == "save":
		_save_to_slot(slot_number, slot)
	else:
		_load_from_slot(slot_number, slot)

func _save_to_slot(slot_number: int, slot: Dictionary):
	# 上書き確認（データがある場合）
	if not slot.empty:
		var dialog = [
			{"name": "", "text": "データを上書きしますか？", "choices": ["はい", "いいえ"]}
		]
		DialogManager.show_dialog(dialog)
		await DialogManager.dialog_finished
		
		if DialogManager.get_last_choice() != 0:
			return
	
	# セーブ実行
	var success = SaveManager.save_game(slot_number)
	
	if success:
		AudioManager.play_confirm()
		DialogManager.show_message("セーブしました")
		await DialogManager.dialog_finished
		
		# スロット情報を更新
		_load_slots_info()
		_update_display()
	else:
		AudioManager.play_buzzer()
		DialogManager.show_message("セーブに失敗しました")
		await DialogManager.dialog_finished

func _load_from_slot(slot_number: int, slot: Dictionary):
	if slot.empty:
		AudioManager.play_buzzer()
		return
	
	# ロード確認
	var dialog = [
		{"name": "", "text": "このデータをロードしますか？", "choices": ["はい", "いいえ"]}
	]
	DialogManager.show_dialog(dialog)
	await DialogManager.dialog_finished
	
	if DialogManager.get_last_choice() != 0:
		return
	
	# ロード実行
	var success = SaveManager.load_game(slot_number)
	
	if success:
		AudioManager.play_confirm()
		
		# マップへ遷移
		GameManager.set_state(GameManager.GameState.FIELD)
		SceneManager.change_scene(GameManager.current_map)
	else:
		AudioManager.play_buzzer()
		DialogManager.show_message("ロードに失敗しました")
		await DialogManager.dialog_finished

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

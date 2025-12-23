# ============================================================
# DialogManager.gd
# Ib風の会話システムを管理するシングルトン
# 画面下部にテキストボックス、選択肢対応
# ============================================================
extends CanvasLayer

# ============================================================
# シグナル
# ============================================================
signal dialog_started
signal dialog_finished
signal choice_made(choice_index: int)

# ============================================================
# 設定
# ============================================================
const CHAR_DELAY = 0.03  # 1文字あたりの表示時間
const BOX_MARGIN = 16    # ボックスの余白

# ============================================================
# 状態
# ============================================================
var _is_active: bool = false
var _is_typing: bool = false
var _can_advance: bool = false
var _current_dialog: Array = []
var _current_index: int = 0
var _waiting_for_choice: bool = false
var _selected_choice: int = 0

# ============================================================
# ノード参照
# ============================================================
var _dialog_box: Panel
var _name_label: Label
var _text_label: RichTextLabel
var _indicator: Label
var _choice_container: VBoxContainer
var _choice_buttons: Array[Button] = []
var _tween: Tween

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 50  # UIの手前
	_setup_dialog_ui()
	_hide_dialog()

func _setup_dialog_ui():
	# メインのダイアログボックス
	_dialog_box = Panel.new()
	_dialog_box.custom_minimum_size = Vector2(608, 120)
	_dialog_box.position = Vector2(16, 344)  # 画面下部に配置
	add_child(_dialog_box)
	
	# スタイル設定
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.1, 0.15, 0.95)
	style.border_width_bottom = 2
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_color = Color(0.8, 0.8, 0.9)
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	_dialog_box.add_theme_stylebox_override("panel", style)
	
	# 名前ラベル
	_name_label = Label.new()
	_name_label.position = Vector2(16, 8)
	_name_label.add_theme_color_override("font_color", Color(0.9, 0.8, 0.5))
	_name_label.add_theme_font_size_override("font_size", 16)
	_dialog_box.add_child(_name_label)
	
	# テキストラベル
	_text_label = RichTextLabel.new()
	_text_label.position = Vector2(16, 32)
	_text_label.size = Vector2(576, 70)
	_text_label.bbcode_enabled = true
	_text_label.add_theme_color_override("default_color", Color.WHITE)
	_text_label.add_theme_font_size_override("normal_font_size", 14)
	_dialog_box.add_child(_text_label)
	
	# 進行インジケーター（▼）
	_indicator = Label.new()
	_indicator.text = "▼"
	_indicator.position = Vector2(580, 95)
	_indicator.add_theme_color_override("font_color", Color.WHITE)
	_dialog_box.add_child(_indicator)
	
	# 選択肢コンテナ
	_choice_container = VBoxContainer.new()
	_choice_container.position = Vector2(200, -120)
	_choice_container.custom_minimum_size = Vector2(200, 0)
	_dialog_box.add_child(_choice_container)

func _process(delta):
	if not _is_active:
		return
	
	# インジケーターの点滅
	if _can_advance and not _waiting_for_choice:
		_indicator.visible = fmod(Time.get_ticks_msec() / 500.0, 2.0) < 1.0
	else:
		_indicator.visible = false
	
	# 入力処理
	if Input.is_action_just_pressed("confirm"):
		_on_confirm_pressed()
	
	# 選択肢のカーソル移動
	if _waiting_for_choice:
		if Input.is_action_just_pressed("move_up"):
			_move_choice(-1)
		elif Input.is_action_just_pressed("move_down"):
			_move_choice(1)

# ============================================================
# ダイアログ開始
# ============================================================
func show_dialog(dialog_data: Array) -> void:
	"""
	dialog_data の形式:
	[
		{"name": "キャラ名", "text": "セリフ"},
		{"name": "キャラ名", "text": "セリフ", "choices": ["選択肢1", "選択肢2"]},
	]
	"""
	if _is_active:
		return
	
	_current_dialog = dialog_data
	_current_index = 0
	_is_active = true
	
	GameManager.set_state(GameManager.GameState.DIALOG)
	dialog_started.emit()
	
	_show_dialog_box()
	_display_current_message()

# ============================================================
# シンプルなメッセージ表示（1つだけ）
# ============================================================
func show_message(text: String, speaker_name: String = "") -> void:
	var dialog_data = [{"name": speaker_name, "text": text}]
	show_dialog(dialog_data)

# ============================================================
# 選択肢付きダイアログ
# ============================================================
func show_choice(text: String, choices: Array, speaker_name: String = "") -> void:
	var dialog_data = [{"name": speaker_name, "text": text, "choices": choices}]
	show_dialog(dialog_data)

# ============================================================
# ダイアログが終わるまで待機
# ============================================================
func wait_for_dialog() -> void:
	if _is_active:
		await dialog_finished

# ============================================================
# 選択結果を取得
# ============================================================
func get_last_choice() -> int:
	return _selected_choice

# ============================================================
# 現在のメッセージを表示
# ============================================================
func _display_current_message() -> void:
	if _current_index >= _current_dialog.size():
		_end_dialog()
		return
	
	var message = _current_dialog[_current_index]
	_name_label.text = message.get("name", "")
	
	# 名前がなければラベルを非表示
	_name_label.visible = not message.get("name", "").is_empty()
	
	# テキストをタイプライター風に表示
	await _type_text(message.get("text", ""))
	
	# 選択肢があれば表示
	if message.has("choices"):
		_show_choices(message.choices)
	else:
		_can_advance = true

# ============================================================
# タイプライター効果
# ============================================================
func _type_text(text: String) -> void:
	_is_typing = true
	_can_advance = false
	_text_label.text = ""
	_text_label.visible_characters = 0
	_text_label.text = text
	
	var char_count = text.length()
	
	if _tween:
		_tween.kill()
	
	_tween = create_tween()
	_tween.tween_property(_text_label, "visible_characters", char_count, char_count * CHAR_DELAY)
	
	await _tween.finished
	_is_typing = false

# ============================================================
# テキストを即座に全表示
# ============================================================
func _skip_typing() -> void:
	if _tween:
		_tween.kill()
	_text_label.visible_characters = -1  # 全て表示
	_is_typing = false
	
	var message = _current_dialog[_current_index]
	if message.has("choices"):
		_show_choices(message.choices)
	else:
		_can_advance = true

# ============================================================
# 選択肢の表示
# ============================================================
func _show_choices(choices: Array) -> void:
	_waiting_for_choice = true
	_selected_choice = 0
	
	# 既存の選択肢をクリア
	for child in _choice_container.get_children():
		child.queue_free()
	_choice_buttons.clear()
	
	# 選択肢ボタンを作成
	for i in range(choices.size()):
		var button = Button.new()
		button.text = choices[i]
		button.custom_minimum_size = Vector2(200, 30)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		
		# スタイル設定
		var normal_style = StyleBoxFlat.new()
		normal_style.bg_color = Color(0.2, 0.2, 0.25, 0.9)
		button.add_theme_stylebox_override("normal", normal_style)
		
		var hover_style = StyleBoxFlat.new()
		hover_style.bg_color = Color(0.3, 0.3, 0.4, 0.9)
		button.add_theme_stylebox_override("hover", hover_style)
		button.add_theme_stylebox_override("focus", hover_style)
		
		_choice_container.add_child(button)
		_choice_buttons.append(button)
	
	_update_choice_highlight()
	_choice_container.visible = true

# ============================================================
# 選択肢のハイライト更新
# ============================================================
func _update_choice_highlight() -> void:
	for i in range(_choice_buttons.size()):
		var button = _choice_buttons[i]
		if i == _selected_choice:
			button.text = "▶ " + _current_dialog[_current_index].choices[i]
		else:
			button.text = "  " + _current_dialog[_current_index].choices[i]

# ============================================================
# 選択肢の移動
# ============================================================
func _move_choice(direction: int) -> void:
	AudioManager.play_cursor()
	_selected_choice = wrapi(_selected_choice + direction, 0, _choice_buttons.size())
	_update_choice_highlight()

# ============================================================
# 確認ボタン押下時
# ============================================================
func _on_confirm_pressed() -> void:
	if _is_typing:
		_skip_typing()
	elif _waiting_for_choice:
		_select_choice()
	elif _can_advance:
		_advance_dialog()

# ============================================================
# 選択肢の決定
# ============================================================
func _select_choice() -> void:
	AudioManager.play_confirm()
	_waiting_for_choice = false
	_choice_container.visible = false
	choice_made.emit(_selected_choice)
	_advance_dialog()

# ============================================================
# 次のメッセージへ
# ============================================================
func _advance_dialog() -> void:
	AudioManager.play_confirm()
	_can_advance = false
	_current_index += 1
	_display_current_message()

# ============================================================
# ダイアログ終了
# ============================================================
func _end_dialog() -> void:
	_hide_dialog()
	_is_active = false
	_current_dialog = []
	_current_index = 0
	
	GameManager.set_state(GameManager.GameState.FIELD)
	dialog_finished.emit()

# ============================================================
# ダイアログボックスの表示
# ============================================================
func _show_dialog_box() -> void:
	_dialog_box.visible = true
	_dialog_box.modulate.a = 0.0
	
	var tween = create_tween()
	tween.tween_property(_dialog_box, "modulate:a", 1.0, 0.2)

# ============================================================
# ダイアログボックスの非表示
# ============================================================
func _hide_dialog() -> void:
	_dialog_box.visible = false
	_choice_container.visible = false

# ============================================================
# アクティブ状態の取得
# ============================================================
func is_active() -> bool:
	return _is_active

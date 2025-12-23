# ============================================================
# OptionsScreen.gd
# オプション設定画面（音量調整など）
# ============================================================
extends CanvasLayer

signal closed

var current_selection: int = 0
var options = [
	{"name": "BGM音量", "type": "slider", "value": "bgm_volume", "min": 0.0, "max": 1.0, "step": 0.1},
	{"name": "SE音量", "type": "slider", "value": "se_volume", "min": 0.0, "max": 1.0, "step": 0.1},
	{"name": "フルスクリーン", "type": "toggle", "value": "fullscreen"},
	{"name": "閉じる", "type": "button"}
]

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var options_container: VBoxContainer = $Panel/OptionsContainer

func _ready():
	layer = 12
	_setup_ui()
	_update_display()
	AudioManager.play_confirm()

func _setup_ui():
	if title_label:
		title_label.text = "オプション"

func _update_display():
	# オプションコンテナをクリア
	for child in options_container.get_children():
		child.queue_free()
	
	# 各オプションを表示
	for i in range(options.size()):
		var option = options[i]
		var hbox = HBoxContainer.new()
		hbox.custom_minimum_size = Vector2(300, 30)
		
		# 選択マーカー + 名前
		var name_label = Label.new()
		if i == current_selection:
			name_label.text = "▶ " + option.name
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			name_label.text = "  " + option.name
		name_label.custom_minimum_size = Vector2(150, 0)
		name_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(name_label)
		
		# 値表示
		match option.type:
			"slider":
				var value = _get_option_value(option.value)
				var value_label = Label.new()
				value_label.text = "◀ " + str(int(value * 100)) + "% ▶"
				value_label.add_theme_font_size_override("font_size", 16)
				hbox.add_child(value_label)
			
			"toggle":
				var value = _get_option_value(option.value)
				var value_label = Label.new()
				value_label.text = "ON" if value else "OFF"
				value_label.add_theme_font_size_override("font_size", 16)
				if value:
					value_label.add_theme_color_override("font_color", Color(0.5, 1, 0.5))
				else:
					value_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
				hbox.add_child(value_label)
		
		options_container.add_child(hbox)

func _get_option_value(value_name: String) -> Variant:
	match value_name:
		"bgm_volume":
			return AudioManager.bgm_volume
		"se_volume":
			return AudioManager.se_volume
		"fullscreen":
			return DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	return 0

func _set_option_value(value_name: String, value: Variant):
	match value_name:
		"bgm_volume":
			AudioManager.bgm_volume = value
		"se_volume":
			AudioManager.se_volume = value
		"fullscreen":
			if value:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
			else:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _process(delta):
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, options.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, options.size())
		_update_display()
	elif Input.is_action_just_pressed("move_left"):
		_adjust_option(-1)
	elif Input.is_action_just_pressed("move_right"):
		_adjust_option(1)
	elif Input.is_action_just_pressed("confirm"):
		_select_option()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _adjust_option(direction: int):
	var option = options[current_selection]
	
	match option.type:
		"slider":
			var current_value = _get_option_value(option.value)
			var new_value = clamp(current_value + option.step * direction, option.min, option.max)
			_set_option_value(option.value, new_value)
			AudioManager.play_cursor()
			
			# SE音量変更時はテスト音を鳴らす
			if option.value == "se_volume":
				AudioManager.play_confirm()
		
		"toggle":
			var current_value = _get_option_value(option.value)
			_set_option_value(option.value, not current_value)
			AudioManager.play_confirm()
	
	_update_display()

func _select_option():
	var option = options[current_selection]
	
	match option.type:
		"toggle":
			var current_value = _get_option_value(option.value)
			_set_option_value(option.value, not current_value)
			AudioManager.play_confirm()
			_update_display()
		
		"button":
			_close()

func _close():
	# 設定を保存
	AudioManager.save_volume_settings()
	
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

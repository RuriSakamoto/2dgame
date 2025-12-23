# ============================================================
# ItemMenu.gd
# アイテム一覧と使用メニュー
# ============================================================
extends CanvasLayer

signal closed

var current_selection: int = 0
var items: Array = []

@onready var panel: Panel = $Panel
@onready var item_list: VBoxContainer = $Panel/ItemList
@onready var description_label: Label = $Panel/DescriptionLabel
@onready var title_label: Label = $Panel/TitleLabel

func _ready():
	layer = 11
	_load_items()
	_update_display()
	AudioManager.play_confirm()

func _load_items():
	items = GameManager.inventory.duplicate()

func _update_display():
	# タイトル
	if title_label:
		title_label.text = "アイテム"
	
	# アイテムリストをクリア
	for child in item_list.get_children():
		child.queue_free()
	
	if items.is_empty():
		var empty_label = Label.new()
		empty_label.text = "アイテムを持っていない"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		item_list.add_child(empty_label)
		return
	
	# アイテムを表示
	for i in range(items.size()):
		var item = items[i]
		var hbox = HBoxContainer.new()
		
		# 選択マーカー + 名前
		var name_label = Label.new()
		if i == current_selection:
			name_label.text = "▶ " + item.item_id  # TODO: アイテム名をデータから取得
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			name_label.text = "  " + item.item_id
		name_label.custom_minimum_size = Vector2(200, 0)
		hbox.add_child(name_label)
		
		# 個数
		var count_label = Label.new()
		count_label.text = "x" + str(item.quantity)
		hbox.add_child(count_label)
		
		item_list.add_child(hbox)
	
	# 説明更新
	_update_description()

func _update_description():
	if items.is_empty():
		description_label.text = ""
		return
	
	# TODO: アイテムデータから説明を取得
	description_label.text = "アイテムの説明がここに表示されます"

func _process(delta):
	if items.is_empty():
		if Input.is_action_just_pressed("cancel"):
			_close()
		return
	
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, items.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, items.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_use_item()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _use_item():
	if current_selection >= items.size():
		return
	
	# TODO: アイテム使用処理
	AudioManager.play_confirm()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

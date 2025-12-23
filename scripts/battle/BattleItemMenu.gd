# ============================================================
# BattleItemMenu.gd
# 戦闘中のアイテム選択メニュー
# ============================================================
extends CanvasLayer

signal item_selected(item_id: String)
signal cancelled

var items: Array = []
var current_selection: int = 0

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var item_list: VBoxContainer = $Panel/ItemList
@onready var description_label: Label = $Panel/DescriptionLabel

func _ready():
	layer = 20

func open():
	# 戦闘で使用可能なアイテムのみ表示
	items.clear()
	
	for inv_item in GameManager.inventory:
		var item_data = ItemDatabase.get_item(inv_item.item_id)
		if item_data.get("usable_battle", false):
			items.append({
				"item_id": inv_item.item_id,
				"quantity": inv_item.quantity,
				"data": item_data
			})
	
	current_selection = 0
	visible = true
	_update_display()

func _update_display():
	if title_label:
		title_label.text = "アイテム"
	
	# アイテムリスト
	for child in item_list.get_children():
		child.queue_free()
	
	if items.is_empty():
		var empty_label = Label.new()
		empty_label.text = "使えるアイテムがない"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		item_list.add_child(empty_label)
		return
	
	for i in range(items.size()):
		var item = items[i]
		var hbox = HBoxContainer.new()
		
		# 名前
		var name_label = Label.new()
		var item_name = item.data.get("name", item.item_id)
		
		if i == current_selection:
			name_label.text = "▶ " + item_name
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			name_label.text = "  " + item_name
		
		name_label.custom_minimum_size = Vector2(150, 0)
		name_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(name_label)
		
		# 個数
		var count_label = Label.new()
		count_label.text = "x" + str(item.quantity)
		count_label.add_theme_font_size_override("font_size", 14)
		count_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		hbox.add_child(count_label)
		
		item_list.add_child(hbox)
	
	_update_description()

func _update_description():
	if items.is_empty() or current_selection >= items.size():
		description_label.text = ""
		return
	
	var item = items[current_selection]
	description_label.text = item.data.get("description", "")

func _process(delta):
	if not visible:
		return
	
	if items.is_empty():
		if Input.is_action_just_pressed("cancel"):
			_cancel()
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
		_select_item()
	elif Input.is_action_just_pressed("cancel"):
		_cancel()

func _select_item():
	if current_selection >= items.size():
		return
	
	var item = items[current_selection]
	
	AudioManager.play_confirm()
	visible = false
	item_selected.emit(item.item_id)

func _cancel():
	AudioManager.play_cancel()
	visible = false
	cancelled.emit()

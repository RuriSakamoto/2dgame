# ============================================================
# EquipMenu.gd
# 装備変更メニュー
# ============================================================
extends CanvasLayer

signal closed

var current_member_index: int = 0
var current_slot: int = 0  # 0: 武器, 1: 防具, 2: アクセサリー
var selecting_equipment: bool = false
var equipment_list: Array = []
var equipment_selection: int = 0

var slot_names = ["武器", "防具", "アクセサリー"]

@onready var panel: Panel = $Panel
@onready var member_label: Label = $Panel/MemberLabel
@onready var slots_container: VBoxContainer = $Panel/SlotsContainer
@onready var equipment_container: VBoxContainer = $Panel/EquipmentContainer
@onready var stats_label: Label = $Panel/StatsLabel

func _ready():
	layer = 11
	_update_display()
	AudioManager.play_confirm()

func _update_display():
	if GameManager.party.is_empty():
		return
	
	var member = GameManager.party[current_member_index]
	
	# メンバー名
	member_label.text = member.name
	
	# 装備スロット表示
	_update_slots_display(member)
	
	# 装備可能リスト
	if selecting_equipment:
		_update_equipment_list(member)
	else:
		equipment_container.visible = false
	
	# ステータス表示
	_update_stats_display(member)

func _update_slots_display(member: Dictionary):
	for child in slots_container.get_children():
		child.queue_free()
	
	var equipment_keys = ["weapon", "armor", "accessory"]
	
	for i in range(slot_names.size()):
		var hbox = HBoxContainer.new()
		
		# スロット名
		var slot_label = Label.new()
		if not selecting_equipment and i == current_slot:
			slot_label.text = "▶ " + slot_names[i] + ": "
			slot_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			slot_label.text = "  " + slot_names[i] + ": "
		slot_label.custom_minimum_size = Vector2(120, 0)
		slot_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(slot_label)
		
		# 装備中アイテム
		var equip_label = Label.new()
		var equip_id = member.get(equipment_keys[i], "")
		equip_label.text = equip_id if equip_id else "なし"
		equip_label.add_theme_font_size_override("font_size", 16)
		if not equip_id:
			equip_label.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
		hbox.add_child(equip_label)
		
		slots_container.add_child(hbox)

func _update_equipment_list(member: Dictionary):
	equipment_container.visible = true
	
	for child in equipment_container.get_children():
		child.queue_free()
	
	# 装備可能アイテムを収集（インベントリから）
	equipment_list = [{"id": "", "name": "はずす"}]  # 外す選択肢
	
	# TODO: インベントリから該当スロットの装備を抽出
	# 仮のデータ
	
	for i in range(equipment_list.size()):
		var item = equipment_list[i]
		var label = Label.new()
		
		if i == equipment_selection:
			label.text = "▶ " + item.name
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + item.name
		
		label.add_theme_font_size_override("font_size", 14)
		equipment_container.add_child(label)

func _update_stats_display(member: Dictionary):
	var stats_text = "攻撃: " + str(member.attack) + "  "
	stats_text += "防御: " + str(member.defense) + "\n"
	stats_text += "魔力: " + str(member.magic) + "  "
	stats_text += "魔防: " + str(member.magic_defense)
	
	stats_label.text = stats_text

func _process(delta):
	if selecting_equipment:
		_handle_equipment_selection_input()
	else:
		_handle_slot_selection_input()

func _handle_slot_selection_input():
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_slot = wrapi(current_slot - 1, 0, slot_names.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_slot = wrapi(current_slot + 1, 0, slot_names.size())
		_update_display()
	elif Input.is_action_just_pressed("move_left"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index - 1, 0, GameManager.party.size())
		_update_display()
	elif Input.is_action_just_pressed("move_right"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index + 1, 0, GameManager.party.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		AudioManager.play_confirm()
		selecting_equipment = true
		equipment_selection = 0
		_update_display()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _handle_equipment_selection_input():
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		equipment_selection = wrapi(equipment_selection - 1, 0, equipment_list.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		equipment_selection = wrapi(equipment_selection + 1, 0, equipment_list.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_equip_item()
	elif Input.is_action_just_pressed("cancel"):
		AudioManager.play_cancel()
		selecting_equipment = false
		_update_display()

func _equip_item():
	if equipment_selection >= equipment_list.size():
		return
	
	var item = equipment_list[equipment_selection]
	var member = GameManager.party[current_member_index]
	var equipment_keys = ["weapon", "armor", "accessory"]
	
	# 装備変更
	member[equipment_keys[current_slot]] = item.id
	
	AudioManager.play_confirm()
	selecting_equipment = false
	_update_display()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

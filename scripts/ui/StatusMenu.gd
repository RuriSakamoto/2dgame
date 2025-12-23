# ============================================================
# StatusMenu.gd
# キャラクターステータス詳細表示
# ============================================================
extends CanvasLayer

signal closed

var current_member_index: int = 0

@onready var panel: Panel = $Panel
@onready var name_label: Label = $Panel/NameLabel
@onready var level_label: Label = $Panel/LevelLabel
@onready var exp_label: Label = $Panel/ExpLabel
@onready var stats_container: VBoxContainer = $Panel/StatsContainer
@onready var equipment_container: VBoxContainer = $Panel/EquipmentContainer

func _ready():
	layer = 11
	_update_display()
	AudioManager.play_confirm()

func _update_display():
	if GameManager.party.is_empty():
		return
	
	var member = GameManager.party[current_member_index]
	
	# 基本情報
	name_label.text = member.name
	level_label.text = "Lv. " + str(member.level)
	exp_label.text = "EXP: " + str(member.exp) + " / " + str(member.exp_to_next)
	
	# ステータス
	for child in stats_container.get_children():
		child.queue_free()
	
	var stats = [
		["HP", str(member.current_hp) + " / " + str(member.max_hp)],
		["MP", str(member.current_mp) + " / " + str(member.max_mp)],
		["攻撃力", str(member.attack)],
		["防御力", str(member.defense)],
		["魔力", str(member.magic)],
		["魔法防御", str(member.magic_defense)],
		["素早さ", str(member.speed)],
		["運", str(member.luck)]
	]
	
	for stat in stats:
		var hbox = HBoxContainer.new()
		
		var label_name = Label.new()
		label_name.text = stat[0]
		label_name.custom_minimum_size = Vector2(100, 0)
		label_name.add_theme_font_size_override("font_size", 14)
		hbox.add_child(label_name)
		
		var label_value = Label.new()
		label_value.text = stat[1]
		label_value.add_theme_font_size_override("font_size", 14)
		hbox.add_child(label_value)
		
		stats_container.add_child(hbox)
	
	# 装備
	for child in equipment_container.get_children():
		child.queue_free()
	
	var equipment = [
		["武器", member.get("weapon", "なし")],
		["防具", member.get("armor", "なし")],
		["装飾", member.get("accessory", "なし")]
	]
	
	for equip in equipment:
		var hbox = HBoxContainer.new()
		
		var label_slot = Label.new()
		label_slot.text = equip[0] + ": "
		label_slot.add_theme_font_size_override("font_size", 14)
		label_slot.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
		hbox.add_child(label_slot)
		
		var label_item = Label.new()
		label_item.text = equip[1] if equip[1] else "なし"
		label_item.add_theme_font_size_override("font_size", 14)
		hbox.add_child(label_item)
		
		equipment_container.add_child(hbox)

func _process(delta):
	if Input.is_action_just_pressed("move_left"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index - 1, 0, GameManager.party.size())
		_update_display()
	elif Input.is_action_just_pressed("move_right"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index + 1, 0, GameManager.party.size())
		_update_display()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

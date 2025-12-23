# ============================================================
# BattleSkillMenu.gd
# 戦闘中のスキル選択メニュー
# ============================================================
extends CanvasLayer

signal skill_selected(skill_id: String)
signal cancelled

var skills: Array = []
var current_selection: int = 0
var current_member: Dictionary = {}

@onready var panel: Panel = $Panel
@onready var title_label: Label = $Panel/TitleLabel
@onready var mp_label: Label = $Panel/MPLabel
@onready var skill_list: VBoxContainer = $Panel/SkillList
@onready var description_label: Label = $Panel/DescriptionLabel

func _ready():
	layer = 20

func open(member: Dictionary):
	current_member = member
	skills = member.get("skills", [])
	current_selection = 0
	
	visible = true
	_update_display()

func _update_display():
	if title_label:
		title_label.text = current_member.name + "のスキル"
	
	if mp_label:
		mp_label.text = "MP: " + str(current_member.current_mp) + "/" + str(current_member.max_mp)
	
	# スキルリスト
	for child in skill_list.get_children():
		child.queue_free()
	
	if skills.is_empty():
		var empty_label = Label.new()
		empty_label.text = "スキルがない"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		skill_list.add_child(empty_label)
		return
	
	for i in range(skills.size()):
		var skill_id = skills[i]
		var skill_data = SkillDatabase.get_skill(skill_id)
		var hbox = HBoxContainer.new()
		
		# 名前
		var name_label = Label.new()
		var skill_name = skill_data.get("name", skill_id)
		var mp_cost = skill_data.get("mp_cost", 0)
		var can_use = current_member.current_mp >= mp_cost
		
		if i == current_selection:
			name_label.text = "▶ " + skill_name
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5) if can_use else Color(0.5, 0.4, 0.3))
		else:
			name_label.text = "  " + skill_name
			name_label.add_theme_color_override("font_color", Color.WHITE if can_use else Color(0.5, 0.5, 0.5))
		
		name_label.custom_minimum_size = Vector2(150, 0)
		name_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(name_label)
		
		# MP消費
		var cost_label = Label.new()
		cost_label.text = "MP: " + str(mp_cost)
		cost_label.add_theme_font_size_override("font_size", 14)
		cost_label.add_theme_color_override("font_color", Color(0.7, 0.7, 1) if can_use else Color(0.4, 0.4, 0.5))
		hbox.add_child(cost_label)
		
		skill_list.add_child(hbox)
	
	_update_description()

func _update_description():
	if skills.is_empty() or current_selection >= skills.size():
		description_label.text = ""
		return
	
	var skill_id = skills[current_selection]
	var skill_data = SkillDatabase.get_skill(skill_id)
	description_label.text = skill_data.get("description", "")

func _process(delta):
	if not visible:
		return
	
	if skills.is_empty():
		if Input.is_action_just_pressed("cancel"):
			_cancel()
		return
	
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, skills.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, skills.size())
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_select_skill()
	elif Input.is_action_just_pressed("cancel"):
		_cancel()

func _select_skill():
	if current_selection >= skills.size():
		return
	
	var skill_id = skills[current_selection]
	var skill_data = SkillDatabase.get_skill(skill_id)
	var mp_cost = skill_data.get("mp_cost", 0)
	
	if current_member.current_mp < mp_cost:
		AudioManager.play_buzzer()
		return
	
	AudioManager.play_confirm()
	visible = false
	skill_selected.emit(skill_id)

func _cancel():
	AudioManager.play_cancel()
	visible = false
	cancelled.emit()

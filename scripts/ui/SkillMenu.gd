# ============================================================
# SkillMenu.gd
# スキル/魔法一覧メニュー
# ============================================================
extends CanvasLayer

signal closed

var current_member_index: int = 0
var current_skill_index: int = 0
var skills: Array = []

@onready var panel: Panel = $Panel
@onready var member_label: Label = $Panel/MemberLabel
@onready var mp_label: Label = $Panel/MPLabel
@onready var skill_list: VBoxContainer = $Panel/SkillList
@onready var description_label: Label = $Panel/DescriptionLabel

func _ready():
	layer = 11
	_load_skills()
	_update_display()
	AudioManager.play_confirm()

func _load_skills():
	if GameManager.party.is_empty():
		skills = []
		return
	
	var member = GameManager.party[current_member_index]
	skills = member.get("skills", [])

func _update_display():
	if GameManager.party.is_empty():
		return
	
	var member = GameManager.party[current_member_index]
	
	# メンバー名とMP
	member_label.text = member.name
	mp_label.text = "MP: " + str(member.current_mp) + " / " + str(member.max_mp)
	
	# スキルリスト
	for child in skill_list.get_children():
		child.queue_free()
	
	if skills.is_empty():
		var empty_label = Label.new()
		empty_label.text = "スキルを覚えていない"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		skill_list.add_child(empty_label)
		description_label.text = ""
		return
	
	for i in range(skills.size()):
		var skill_id = skills[i]
		var hbox = HBoxContainer.new()
		
		# スキル名
		var name_label = Label.new()
		if i == current_skill_index:
			name_label.text = "▶ " + skill_id  # TODO: スキル名をデータから取得
			name_label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			name_label.text = "  " + skill_id
		name_label.custom_minimum_size = Vector2(200, 0)
		name_label.add_theme_font_size_override("font_size", 16)
		hbox.add_child(name_label)
		
		# MP消費
		var mp_cost_label = Label.new()
		mp_cost_label.text = "MP: 5"  # TODO: スキルデータから取得
		mp_cost_label.add_theme_font_size_override("font_size", 14)
		mp_cost_label.add_theme_color_override("font_color", Color(0.7, 0.7, 1))
		hbox.add_child(mp_cost_label)
		
		skill_list.add_child(hbox)
	
	_update_description()

func _update_description():
	if skills.is_empty() or current_skill_index >= skills.size():
		description_label.text = ""
		return
	
	# TODO: スキルデータから説明を取得
	description_label.text = "スキルの説明がここに表示されます"

func _process(delta):
	if Input.is_action_just_pressed("move_up"):
		if not skills.is_empty():
			AudioManager.play_cursor()
			current_skill_index = wrapi(current_skill_index - 1, 0, skills.size())
			_update_display()
	elif Input.is_action_just_pressed("move_down"):
		if not skills.is_empty():
			AudioManager.play_cursor()
			current_skill_index = wrapi(current_skill_index + 1, 0, skills.size())
			_update_display()
	elif Input.is_action_just_pressed("move_left"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index - 1, 0, GameManager.party.size())
		current_skill_index = 0
		_load_skills()
		_update_display()
	elif Input.is_action_just_pressed("move_right"):
		AudioManager.play_cursor()
		current_member_index = wrapi(current_member_index + 1, 0, GameManager.party.size())
		current_skill_index = 0
		_load_skills()
		_update_display()
	elif Input.is_action_just_pressed("confirm"):
		_use_skill()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _use_skill():
	if skills.is_empty() or current_skill_index >= skills.size():
		return
	
	# TODO: フィールドでスキル使用（回復スキルなど）
	AudioManager.play_confirm()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

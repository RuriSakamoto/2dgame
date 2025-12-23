# ============================================================
# QuestMenu.gd
# クエストログ表示
# ============================================================
extends CanvasLayer

signal closed

var current_selection: int = 0
var quests: Array = []

@onready var panel: Panel = $Panel
@onready var quest_list: VBoxContainer = $Panel/QuestList
@onready var description_label: RichTextLabel = $Panel/DescriptionLabel
@onready var title_label: Label = $Panel/TitleLabel

func _ready():
	layer = 11
	_load_quests()
	_update_display()
	AudioManager.play_confirm()

func _load_quests():
	quests = GameManager.active_quests.duplicate()

func _update_display():
	if title_label:
		title_label.text = "クエスト"
	
	# クエストリストをクリア
	for child in quest_list.get_children():
		child.queue_free()
	
	if quests.is_empty():
		var empty_label = Label.new()
		empty_label.text = "受注中のクエストはありません"
		empty_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
		quest_list.add_child(empty_label)
		description_label.text = ""
		return
	
	# クエストを表示
	for i in range(quests.size()):
		var quest_id = quests[i]
		var label = Label.new()
		
		if i == current_selection:
			label.text = "▶ " + quest_id  # TODO: クエスト名をデータから取得
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + quest_id
		
		label.add_theme_font_size_override("font_size", 16)
		quest_list.add_child(label)
	
	_update_description()

func _update_description():
	if quests.is_empty() or current_selection >= quests.size():
		description_label.text = ""
		return
	
	# TODO: クエストデータから詳細を取得
	var quest_id = quests[current_selection]
	description_label.text = "[b]" + quest_id + "[/b]\n\nクエストの詳細がここに表示されます。\n\n[color=yellow]目標:[/color]\n・目標1を達成する\n・目標2を達成する"

func _process(delta):
	if quests.is_empty():
		if Input.is_action_just_pressed("cancel"):
			_close()
		return
	
	if Input.is_action_just_pressed("move_up"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection - 1, 0, quests.size())
		_update_display()
	elif Input.is_action_just_pressed("move_down"):
		AudioManager.play_cursor()
		current_selection = wrapi(current_selection + 1, 0, quests.size())
		_update_display()
	elif Input.is_action_just_pressed("cancel"):
		_close()

func _close():
	AudioManager.play_cancel()
	closed.emit()
	queue_free()

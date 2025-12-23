# ============================================================
# Menu.gd
# フィールドメニュー画面の制御
# アイテム、装備、スキル、ステータス、クエスト、システム
# ============================================================
extends CanvasLayer

# ============================================================
# シグナル
# ============================================================
signal closed

# ============================================================
# メニュー項目
# ============================================================
enum MenuItem { ITEM, EQUIP, SKILL, STATUS, QUEST, SYSTEM }

var menu_items = [
	{"name": "アイテム", "icon": "🎒"},
	{"name": "装備", "icon": "⚔️"},
	{"name": "スキル", "icon": "✨"},
	{"name": "ステータス", "icon": "📊"},
	{"name": "クエスト", "icon": "📜"},
	{"name": "システム", "icon": "⚙️"}
]

var current_selection: int = 0
var is_active: bool = true

# ============================================================
# ノード参照
# ============================================================
@onready var panel: Panel = $Panel
@onready var menu_list: VBoxContainer = $Panel/MenuList
@onready var party_info: VBoxContainer = $Panel/PartyInfo
@onready var gold_label: Label = $Panel/GoldLabel
@onready var time_label: Label = $Panel/TimeLabel
@onready var location_label: Label = $Panel/LocationLabel

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 10
	_setup_menu()
	_update_party_info()
	_update_selection()
	AudioManager.play_confirm()

func _setup_menu():
	# メニュー項目を作成
	for child in menu_list.get_children():
		child.queue_free()
	
	for i in range(menu_items.size()):
		var item = menu_items[i]
		var label = Label.new()
		label.text = "  " + item.name
		label.add_theme_font_size_override("font_size", 18)
		menu_list.add_child(label)
	
	# ゴールド表示
	if gold_label:
		gold_label.text = str(GameManager.gold) + " G"
	
	# プレイ時間表示
	if time_label:
		time_label.text = GameManager.get_play_time_formatted()
	
	# 現在地表示
	if location_label:
		var map_name = GameManager.current_map.get_file().get_basename()
		location_label.text = map_name

func _update_party_info():
	if not party_info:
		return
	
	# 既存のパーティ情報をクリア
	for child in party_info.get_children():
		child.queue_free()
	
	# パーティメンバー情報を表示
	for member in GameManager.party:
		var member_panel = _create_party_member_panel(member)
		party_info.add_child(member_panel)

func _create_party_member_panel(member: Dictionary) -> Control:
	var panel_node = PanelContainer.new()
	panel_node.custom_minimum_size = Vector2(200, 60)
	
	var vbox = VBoxContainer.new()
	panel_node.add_child(vbox)
	
	# 名前とレベル
	var name_label = Label.new()
	name_label.text = member.name + " Lv." + str(member.level)
	name_label.add_theme_font_size_override("font_size", 14)
	vbox.add_child(name_label)
	
	# HP
	var hp_label = Label.new()
	hp_label.text = "HP: " + str(member.current_hp) + "/" + str(member.max_hp)
	hp_label.add_theme_font_size_override("font_size", 12)
	if member.current_hp < member.max_hp * 0.3:
		hp_label.add_theme_color_override("font_color", Color(1, 0.3, 0.3))
	vbox.add_child(hp_label)
	
	# MP
	var mp_label = Label.new()
	mp_label.text = "MP: " + str(member.current_mp) + "/" + str(member.max_mp)
	mp_label.add_theme_font_size_override("font_size", 12)
	vbox.add_child(mp_label)
	
	return panel_node

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	if not is_active:
		return
	
	# 時間更新
	if time_label:
		time_label.text = GameManager.get_play_time_formatted()
	
	if Input.is_action_just_pressed("move_up"):
		_move_selection(-1)
	elif Input.is_action_just_pressed("move_down"):
		_move_selection(1)
	elif Input.is_action_just_pressed("confirm"):
		_select_item()
	elif Input.is_action_just_pressed("cancel") or Input.is_action_just_pressed("menu"):
		_close_menu()

func _move_selection(direction: int):
	AudioManager.play_cursor()
	current_selection = wrapi(current_selection + direction, 0, menu_items.size())
	_update_selection()

func _update_selection():
	for i in range(menu_list.get_child_count()):
		var label = menu_list.get_child(i)
		if i == current_selection:
			label.text = "▶ " + menu_items[i].name
			label.add_theme_color_override("font_color", Color(1, 0.9, 0.5))
		else:
			label.text = "  " + menu_items[i].name
			label.add_theme_color_override("font_color", Color.WHITE)

func _select_item():
	AudioManager.play_confirm()
	
	match current_selection:
		MenuItem.ITEM:
			_open_item_menu()
		MenuItem.EQUIP:
			_open_equip_menu()
		MenuItem.SKILL:
			_open_skill_menu()
		MenuItem.STATUS:
			_open_status_menu()
		MenuItem.QUEST:
			_open_quest_menu()
		MenuItem.SYSTEM:
			_open_system_menu()

# ============================================================
# サブメニュー
# ============================================================
func _open_item_menu():
	is_active = false
	var item_menu = preload("res://scenes/ui/item_menu.tscn").instantiate()
	item_menu.connect("closed", _on_submenu_closed)
	add_child(item_menu)

func _open_equip_menu():
	is_active = false
	var equip_menu = preload("res://scenes/ui/equip_menu.tscn").instantiate()
	equip_menu.connect("closed", _on_submenu_closed)
	add_child(equip_menu)

func _open_skill_menu():
	is_active = false
	var skill_menu = preload("res://scenes/ui/skill_menu.tscn").instantiate()
	skill_menu.connect("closed", _on_submenu_closed)
	add_child(skill_menu)

func _open_status_menu():
	is_active = false
	var status_menu = preload("res://scenes/ui/status_menu.tscn").instantiate()
	status_menu.connect("closed", _on_submenu_closed)
	add_child(status_menu)

func _open_quest_menu():
	is_active = false
	var quest_menu = preload("res://scenes/ui/quest_menu.tscn").instantiate()
	quest_menu.connect("closed", _on_submenu_closed)
	add_child(quest_menu)

func _open_system_menu():
	is_active = false
	var system_menu = preload("res://scenes/ui/system_menu.tscn").instantiate()
	system_menu.connect("closed", _on_submenu_closed)
	system_menu.connect("title_requested", _on_title_requested)
	add_child(system_menu)

func _on_submenu_closed():
	is_active = true
	_update_party_info()
	_update_selection()

func _on_title_requested():
	_close_menu()
	SceneManager.return_to_title()

# ============================================================
# メニューを閉じる
# ============================================================
func _close_menu():
	AudioManager.play_cancel()
	GameManager.set_state(GameManager.GameState.FIELD)
	closed.emit()
	queue_free()

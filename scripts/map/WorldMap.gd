# ============================================================
# WorldMap.gd
# ワールドマップの制御スクリプト
# 拠点選択式のマップ移動
# ============================================================
extends Control

# ============================================================
# シグナル
# ============================================================
signal location_selected(location_id: String)

# ============================================================
# ロケーションデータ
# ============================================================
var locations: Array[Dictionary] = [
	{
		"id": "start_village",
		"name": "始まりの村",
		"description": "冒険の始まりの場所。平和な村。",
		"position": Vector2(100, 300),
		"scene_path": "res://scenes/map/start_village.tscn",
		"spawn_position": Vector2(320, 320),
		"unlocked": true,
		"connected_to": ["forest_path"]
	},
	{
		"id": "forest_path",
		"name": "森の道",
		"description": "村と町を繋ぐ森の中の道。魔物が出る。",
		"position": Vector2(220, 240),
		"scene_path": "res://scenes/map/forest_path.tscn",
		"spawn_position": Vector2(64, 240),
		"unlocked": true,
		"is_dungeon": true,
		"connected_to": ["start_village", "market_town"]
	},
	{
		"id": "market_town",
		"name": "商業の町",
		"description": "活気のある商人の町。様々な店がある。",
		"position": Vector2(350, 180),
		"scene_path": "res://scenes/map/market_town.tscn",
		"spawn_position": Vector2(320, 400),
		"unlocked": false,
		"unlock_flag": "forest_cleared",
		"connected_to": ["forest_path", "mountain_pass"]
	},
	{
		"id": "mountain_pass",
		"name": "山岳地帯",
		"description": "険しい山道。強い魔物が棲む。",
		"position": Vector2(480, 120),
		"scene_path": "res://scenes/map/mountain_pass.tscn",
		"spawn_position": Vector2(64, 240),
		"unlocked": false,
		"unlock_flag": "town_visited",
		"is_dungeon": true,
		"connected_to": ["market_town", "castle"]
	},
	{
		"id": "castle",
		"name": "古城",
		"description": "物語の核心に迫る場所。",
		"position": Vector2(550, 80),
		"scene_path": "res://scenes/map/castle.tscn",
		"spawn_position": Vector2(320, 400),
		"unlocked": false,
		"unlock_flag": "mountain_cleared",
		"connected_to": ["mountain_pass"]
	}
]

var current_selection: int = 0
var unlocked_locations: Array[int] = []

# ============================================================
# ノード参照
# ============================================================
@onready var map_container: Control = $MapContainer
@onready var location_name_label: Label = $InfoPanel/LocationName
@onready var location_desc_label: Label = $InfoPanel/LocationDesc
@onready var cursor: Sprite2D = $Cursor
@onready var path_lines: Node2D = $PathLines

# ============================================================
# 初期化
# ============================================================
func _ready():
	GameManager.set_state(GameManager.GameState.FIELD)
	
	_update_unlocked_locations()
	_draw_paths()
	_create_location_markers()
	_select_current_location()
	_update_display()
	
	# BGM
	# AudioManager.play_bgm("res://assets/audio/bgm/world_map.ogg")

func _update_unlocked_locations():
	unlocked_locations.clear()
	
	for i in range(locations.size()):
		var loc = locations[i]
		
		if loc.unlocked:
			unlocked_locations.append(i)
		elif loc.has("unlock_flag"):
			if GameManager.get_flag(loc.unlock_flag):
				loc.unlocked = true
				unlocked_locations.append(i)
	
	# 現在地を選択
	if unlocked_locations.size() > 0:
		current_selection = unlocked_locations[0]
		
		# 最後にいた場所があればそこを選択
		for i in unlocked_locations:
			if locations[i].scene_path == GameManager.current_map:
				current_selection = i
				break

func _draw_paths():
	if not path_lines:
		return
	
	# 既存のパスをクリア
	for child in path_lines.get_children():
		child.queue_free()
	
	# ロケーション間のパスを描画
	var drawn_connections: Array = []
	
	for i in range(locations.size()):
		var loc = locations[i]
		if not loc.unlocked:
			continue
		
		for connected_id in loc.get("connected_to", []):
			var connection_key = [loc.id, connected_id]
			connection_key.sort()
			var key_str = str(connection_key)
			
			if key_str in drawn_connections:
				continue
			
			var connected_loc = _get_location_by_id(connected_id)
			if connected_loc and connected_loc.unlocked:
				_draw_path_line(loc.position, connected_loc.position)
				drawn_connections.append(key_str)

func _draw_path_line(from: Vector2, to: Vector2):
	var line = Line2D.new()
	line.add_point(from)
	line.add_point(to)
	line.width = 3
	line.default_color = Color(0.6, 0.5, 0.3, 0.8)
	path_lines.add_child(line)

func _create_location_markers():
	for i in range(locations.size()):
		var loc = locations[i]
		
		var marker = Control.new()
		marker.position = loc.position - Vector2(16, 16)
		marker.custom_minimum_size = Vector2(32, 32)
		marker.name = "Marker_" + loc.id
		
		# マーカーの見た目
		var rect = ColorRect.new()
		rect.size = Vector2(32, 32)
		
		if loc.unlocked:
			if loc.get("is_dungeon", false):
				rect.color = Color(0.8, 0.4, 0.4)  # ダンジョンは赤系
			else:
				rect.color = Color(0.4, 0.6, 0.9)  # 通常は青系
		else:
			rect.color = Color(0.3, 0.3, 0.3, 0.5)  # 未開放はグレー
		
		marker.add_child(rect)
		
		# ロケーション名（小さく表示）
		var name_label = Label.new()
		name_label.text = loc.name if loc.unlocked else "???"
		name_label.position = Vector2(-20, 36)
		name_label.add_theme_font_size_override("font_size", 10)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.custom_minimum_size = Vector2(72, 20)
		marker.add_child(name_label)
		
		map_container.add_child(marker)

func _get_location_by_id(id: String) -> Dictionary:
	for loc in locations:
		if loc.id == id:
			return loc
	return {}

func _select_current_location():
	# 解放済みロケーションから現在の選択を探す
	var idx = unlocked_locations.find(current_selection)
	if idx == -1 and unlocked_locations.size() > 0:
		current_selection = unlocked_locations[0]

# ============================================================
# 入力処理
# ============================================================
func _process(delta):
	# カーソルアニメーション
	if cursor:
		cursor.position = locations[current_selection].position + Vector2(0, -30 + sin(Time.get_ticks_msec() / 200.0) * 5)
	
	if Input.is_action_just_pressed("move_up") or Input.is_action_just_pressed("move_left"):
		_move_selection(-1)
	elif Input.is_action_just_pressed("move_down") or Input.is_action_just_pressed("move_right"):
		_move_selection(1)
	elif Input.is_action_just_pressed("confirm"):
		_enter_location()
	elif Input.is_action_just_pressed("menu"):
		_open_menu()

func _move_selection(direction: int):
	if unlocked_locations.size() <= 1:
		return
	
	var current_idx = unlocked_locations.find(current_selection)
	current_idx = wrapi(current_idx + direction, 0, unlocked_locations.size())
	current_selection = unlocked_locations[current_idx]
	
	AudioManager.play_cursor()
	_update_display()

func _update_display():
	var loc = locations[current_selection]
	
	if location_name_label:
		location_name_label.text = loc.name
	
	if location_desc_label:
		location_desc_label.text = loc.description
		
		if loc.get("is_dungeon", false):
			location_desc_label.text += "\n[ダンジョン - 魔物が出現]"

func _enter_location():
	var loc = locations[current_selection]
	
	if not loc.unlocked:
		AudioManager.play_buzzer()
		return
	
	AudioManager.play_confirm()
	
	# マップ遷移
	GameManager.current_map = loc.scene_path
	GameManager.player_position = loc.spawn_position
	GameManager.player_direction = "down"
	
	location_selected.emit(loc.id)
	
	SceneManager.change_scene(loc.scene_path)

func _open_menu():
	if GameManager.can_open_menu():
		GameManager.set_state(GameManager.GameState.MENU)
		var menu = preload("res://scenes/ui/menu.tscn").instantiate()
		add_child(menu)
		await menu.closed
		GameManager.set_state(GameManager.GameState.FIELD)

# ============================================================
# ロケーション解放
# ============================================================
func unlock_location(location_id: String):
	for loc in locations:
		if loc.id == location_id:
			loc.unlocked = true
			_update_unlocked_locations()
			_create_location_markers()
			_draw_paths()
			break

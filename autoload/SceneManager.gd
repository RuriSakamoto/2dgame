# ============================================================
# SceneManager.gd
# シーン遷移を管理するシングルトン
# フェードイン・フェードアウト効果付き
# ============================================================
extends CanvasLayer

# ============================================================
# シグナル
# ============================================================
signal transition_started
signal transition_mid_point  # フェードアウト完了、シーン切り替え直前
signal transition_finished

# ============================================================
# 設定
# ============================================================
const FADE_DURATION = 0.5  # フェード時間（秒）

# ============================================================
# ノード参照
# ============================================================
var _color_rect: ColorRect
var _tween: Tween

# ============================================================
# 状態
# ============================================================
var _is_transitioning: bool = false

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 100  # 最前面に表示
	_setup_fade_rect()

func _setup_fade_rect():
	_color_rect = ColorRect.new()
	_color_rect.color = Color.BLACK
	_color_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	# 画面全体を覆うように設定
	_color_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_color_rect.size = Vector2(640, 480)  # プロジェクト解像度
	
	# 最初は透明
	_color_rect.modulate.a = 0.0
	
	add_child(_color_rect)

# ============================================================
# シーン遷移（メイン関数）
# ============================================================
func change_scene(scene_path: String, fade_color: Color = Color.BLACK) -> void:
	if _is_transitioning:
		return
	
	_is_transitioning = true
	_color_rect.color = fade_color
	transition_started.emit()
	
	# フェードアウト
	await _fade_out()
	
	transition_mid_point.emit()
	
	# シーン切り替え
	var error = get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Failed to change scene to: " + scene_path)
	
	# 1フレーム待機（シーン読み込み完了を待つ）
	await get_tree().process_frame
	
	# フェードイン
	await _fade_in()
	
	_is_transitioning = false
	transition_finished.emit()

# ============================================================
# 戦闘シーンへの遷移（特殊演出）
# ============================================================
func change_to_battle(battle_data: Dictionary) -> void:
	if _is_transitioning:
		return
	
	_is_transitioning = true
	transition_started.emit()
	
	# 戦闘用のフラッシュ演出
	await _battle_transition_effect()
	
	transition_mid_point.emit()
	
	# 戦闘データを保持（BattleManagerで使用）
	# TODO: BattleManagerに戦闘データを渡す
	
	# 戦闘シーンへ
	get_tree().change_scene_to_file("res://scenes/battle/battle.tscn")
	
	await get_tree().process_frame
	await _fade_in()
	
	_is_transitioning = false
	transition_finished.emit()

# ============================================================
# マップ間移動（プレイヤー位置指定付き）
# ============================================================
func change_map(map_path: String, spawn_position: Vector2, direction: String = "down") -> void:
	# プレイヤーの次の位置を保存
	GameManager.current_map = map_path
	GameManager.player_position = spawn_position
	GameManager.player_direction = direction
	
	# 通常のシーン遷移
	await change_scene(map_path)

# ============================================================
# フェードアウト（画面が暗くなる）
# ============================================================
func _fade_out() -> void:
	if _tween:
		_tween.kill()
	
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 1.0, FADE_DURATION)
	await _tween.finished

# ============================================================
# フェードイン（画面が明るくなる）
# ============================================================
func _fade_in() -> void:
	if _tween:
		_tween.kill()
	
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 0.0, FADE_DURATION)
	await _tween.finished

# ============================================================
# 戦闘突入演出
# ============================================================
func _battle_transition_effect() -> void:
	if _tween:
		_tween.kill()
	
	_color_rect.color = Color.WHITE
	
	# フラッシュ演出
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 1.0, 0.1)
	_tween.tween_property(_color_rect, "modulate:a", 0.0, 0.1)
	_tween.tween_property(_color_rect, "modulate:a", 1.0, 0.1)
	_tween.tween_property(_color_rect, "modulate:a", 0.0, 0.1)
	await _tween.finished
	
	# 黒にフェード
	_color_rect.color = Color.BLACK
	_tween = create_tween()
	_tween.tween_property(_color_rect, "modulate:a", 1.0, 0.3)
	await _tween.finished

# ============================================================
# 即座にフェードアウト（演出なし）
# ============================================================
func instant_fade_out() -> void:
	_color_rect.modulate.a = 1.0

# ============================================================
# 即座にフェードイン（演出なし）
# ============================================================
func instant_fade_in() -> void:
	_color_rect.modulate.a = 0.0

# ============================================================
# フェード中かどうか
# ============================================================
func is_transitioning() -> bool:
	return _is_transitioning

# ============================================================
# 画面揺れ効果（演出用）
# ============================================================
func shake_screen(duration: float = 0.3, intensity: float = 5.0) -> void:
	var camera = get_viewport().get_camera_2d()
	if camera == null:
		return
	
	var original_offset = camera.offset
	var shake_tween = create_tween()
	var steps = int(duration / 0.05)
	
	for i in steps:
		var random_offset = Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		shake_tween.tween_property(camera, "offset", random_offset, 0.05)
	
	shake_tween.tween_property(camera, "offset", original_offset, 0.05)

# ============================================================
# 画面フラッシュ効果（演出用）
# ============================================================
func flash_screen(flash_color: Color = Color.WHITE, duration: float = 0.2) -> void:
	var original_color = _color_rect.color
	_color_rect.color = flash_color
	
	var flash_tween = create_tween()
	flash_tween.tween_property(_color_rect, "modulate:a", 0.8, duration * 0.3)
	flash_tween.tween_property(_color_rect, "modulate:a", 0.0, duration * 0.7)
	
	await flash_tween.finished
	_color_rect.color = original_color

# ============================================================
# タイトル画面に戻る
# ============================================================
func return_to_title() -> void:
	GameManager.current_state = GameManager.GameState.TITLE
	await change_scene("res://scenes/title/title.tscn")

# ============================================================
# ゲームオーバー画面へ
# ============================================================
func show_game_over() -> void:
	await change_scene("res://scenes/ui/game_over.tscn")

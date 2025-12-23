# ============================================================
# CutinManager.gd
# カットイン演出を管理するシングルトン
# 必殺技、ボス登場、重要シーンなどで使用
# ============================================================
extends CanvasLayer

# ============================================================
# シグナル
# ============================================================
signal cutin_started
signal cutin_finished

# ============================================================
# 演出タイプ
# ============================================================
enum CutinType {
	SKILL,           # スキル発動
	BOSS_APPEAR,     # ボス登場
	CRITICAL,        # クリティカルヒット
	LEVEL_UP,        # レベルアップ
	ITEM_GET,        # 重要アイテム入手
	STORY            # ストーリー演出
}

# ============================================================
# ノード
# ============================================================
var _cutin_container: Control
var _background: ColorRect
var _left_image: TextureRect
var _right_image: TextureRect
var _center_image: TextureRect
var _text_label: Label
var _flash_rect: ColorRect

var _is_playing: bool = false

# ============================================================
# 初期化
# ============================================================
func _ready():
	layer = 80
	_setup_nodes()
	_hide_all()

func _setup_nodes():
	# コンテナ
	_cutin_container = Control.new()
	_cutin_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	_cutin_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_cutin_container)
	
	# 背景（黒帯）
	_background = ColorRect.new()
	_background.set_anchors_preset(Control.PRESET_FULL_RECT)
	_background.color = Color(0, 0, 0, 0.8)
	_cutin_container.add_child(_background)
	
	# 左側画像
	_left_image = TextureRect.new()
	_left_image.position = Vector2(-200, 100)
	_left_image.size = Vector2(256, 256)
	_left_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_cutin_container.add_child(_left_image)
	
	# 右側画像
	_right_image = TextureRect.new()
	_right_image.position = Vector2(640, 100)
	_right_image.size = Vector2(256, 256)
	_right_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_cutin_container.add_child(_right_image)
	
	# 中央画像
	_center_image = TextureRect.new()
	_center_image.position = Vector2(192, 50)
	_center_image.size = Vector2(256, 256)
	_center_image.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_cutin_container.add_child(_center_image)
	
	# テキスト
	_text_label = Label.new()
	_text_label.position = Vector2(0, 350)
	_text_label.size = Vector2(640, 60)
	_text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_text_label.add_theme_font_size_override("font_size", 32)
	_text_label.add_theme_color_override("font_color", Color.WHITE)
	_cutin_container.add_child(_text_label)
	
	# フラッシュ用
	_flash_rect = ColorRect.new()
	_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash_rect.color = Color(1, 1, 1, 0)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cutin_container.add_child(_flash_rect)

func _hide_all():
	_cutin_container.visible = false

# ============================================================
# スキルカットイン
# ============================================================
func play_skill_cutin(character_name: String, skill_name: String, portrait: Texture2D = null, duration: float = 1.5):
	"""スキル発動時のカットイン"""
	if _is_playing:
		return
	
	_is_playing = true
	cutin_started.emit()
	
	_cutin_container.visible = true
	_background.modulate.a = 0
	_left_image.visible = false
	_right_image.visible = false
	_center_image.visible = portrait != null
	_text_label.text = ""
	
	if portrait:
		_center_image.texture = portrait
		_center_image.modulate.a = 0
		_center_image.position.x = 192
	
	# 背景フェードイン
	var tween = create_tween()
	tween.tween_property(_background, "modulate:a", 1.0, 0.2)
	
	# 画像スライドイン
	if portrait:
		tween.parallel().tween_property(_center_image, "modulate:a", 1.0, 0.2)
	
	# テキスト表示
	tween.tween_callback(func(): _text_label.text = skill_name)
	tween.tween_property(_text_label, "modulate:a", 1.0, 0.1).from(0.0)
	
	# 待機
	tween.tween_interval(duration - 0.5)
	
	# フェードアウト
	tween.tween_property(_cutin_container, "modulate:a", 0.0, 0.3)
	
	await tween.finished
	
	_cutin_container.modulate.a = 1.0
	_hide_all()
	_is_playing = false
	cutin_finished.emit()

# ============================================================
# ボス登場カットイン
# ============================================================
func play_boss_cutin(boss_name: String, boss_portrait: Texture2D = null, subtitle: String = "", duration: float = 2.5):
	"""ボス登場時のカットイン"""
	if _is_playing:
		return
	
	_is_playing = true
	cutin_started.emit()
	
	_cutin_container.visible = true
	_background.modulate.a = 0
	_left_image.visible = false
	_right_image.visible = false
	_center_image.visible = false
	_text_label.text = ""
	
	# 画面フラッシュ
	var tween = create_tween()
	tween.tween_property(_flash_rect, "color:a", 1.0, 0.1)
	tween.tween_property(_flash_rect, "color:a", 0.0, 0.2)
	
	# 背景
	tween.tween_property(_background, "modulate:a", 1.0, 0.3)
	
	# ボス画像
	if boss_portrait:
		_center_image.texture = boss_portrait
		_center_image.visible = true
		_center_image.modulate.a = 0
		_center_image.scale = Vector2(0.5, 0.5)
		_center_image.position = Vector2(192, 50)
		
		tween.parallel().tween_property(_center_image, "modulate:a", 1.0, 0.3)
		tween.parallel().tween_property(_center_image, "scale", Vector2(1, 1), 0.3)
	
	# ボス名
	tween.tween_callback(func(): 
		_text_label.text = boss_name
		if not subtitle.is_empty():
			_text_label.text += "\n" + subtitle
	)
	tween.tween_property(_text_label, "modulate:a", 1.0, 0.2).from(0.0)
	
	# 画面揺れ
	tween.tween_callback(func(): SceneManager.shake_screen(0.3, 8.0))
	
	# 待機
	tween.tween_interval(duration - 1.0)
	
	# フェードアウト
	tween.tween_property(_cutin_container, "modulate:a", 0.0, 0.5)
	
	await tween.finished
	
	_cutin_container.modulate.a = 1.0
	_hide_all()
	_is_playing = false
	cutin_finished.emit()

# ============================================================
# 対決カットイン（左右に顔）
# ============================================================
func play_versus_cutin(left_name: String, right_name: String, left_portrait: Texture2D = null, right_portrait: Texture2D = null, duration: float = 2.0):
	"""対決演出のカットイン"""
	if _is_playing:
		return
	
	_is_playing = true
	cutin_started.emit()
	
	_cutin_container.visible = true
	_background.modulate.a = 0
	_center_image.visible = false
	_text_label.text = ""
	
	# 左右の画像設定
	_left_image.visible = left_portrait != null
	_right_image.visible = right_portrait != null
	
	if left_portrait:
		_left_image.texture = left_portrait
		_left_image.position.x = -256
	if right_portrait:
		_right_image.texture = right_portrait
		_right_image.position.x = 640
	
	var tween = create_tween()
	
	# 背景
	tween.tween_property(_background, "modulate:a", 1.0, 0.2)
	
	# 左右からスライドイン
	if left_portrait:
		tween.parallel().tween_property(_left_image, "position:x", 50.0, 0.3).set_ease(Tween.EASE_OUT)
	if right_portrait:
		tween.parallel().tween_property(_right_image, "position:x", 334.0, 0.3).set_ease(Tween.EASE_OUT)
	
	# VS表示
	tween.tween_callback(func(): _text_label.text = left_name + "  VS  " + right_name)
	tween.tween_property(_text_label, "modulate:a", 1.0, 0.1).from(0.0)
	
	# 待機
	tween.tween_interval(duration - 0.6)
	
	# フェードアウト
	tween.tween_property(_cutin_container, "modulate:a", 0.0, 0.3)
	
	await tween.finished
	
	_cutin_container.modulate.a = 1.0
	_hide_all()
	_is_playing = false
	cutin_finished.emit()

# ============================================================
# シンプルテキストカットイン
# ============================================================
func play_text_cutin(text: String, duration: float = 1.5, color: Color = Color.WHITE):
	"""テキストのみのカットイン"""
	if _is_playing:
		return
	
	_is_playing = true
	cutin_started.emit()
	
	_cutin_container.visible = true
	_background.modulate.a = 0
	_left_image.visible = false
	_right_image.visible = false
	_center_image.visible = false
	_text_label.text = text
	_text_label.modulate.a = 0
	_text_label.add_theme_color_override("font_color", color)
	
	var tween = create_tween()
	tween.tween_property(_background, "modulate:a", 0.7, 0.2)
	tween.parallel().tween_property(_text_label, "modulate:a", 1.0, 0.2)
	tween.tween_interval(duration - 0.4)
	tween.tween_property(_cutin_container, "modulate:a", 0.0, 0.2)
	
	await tween.finished
	
	_text_label.add_theme_color_override("font_color", Color.WHITE)
	_cutin_container.modulate.a = 1.0
	_hide_all()
	_is_playing = false
	cutin_finished.emit()

# ============================================================
# レベルアップカットイン
# ============================================================
func play_levelup_cutin(character_name: String, new_level: int):
	"""レベルアップ時のカットイン"""
	await play_text_cutin(character_name + "\nLEVEL UP!\nLv." + str(new_level), 1.5, Color(1, 0.9, 0.3))

# ============================================================
# アイテム入手カットイン
# ============================================================
func play_item_get_cutin(item_name: String, item_icon: Texture2D = null):
	"""重要アイテム入手時のカットイン"""
	if _is_playing:
		return
	
	_is_playing = true
	cutin_started.emit()
	
	_cutin_container.visible = true
	_background.modulate.a = 0
	_left_image.visible = false
	_right_image.visible = false
	_text_label.text = ""
	
	if item_icon:
		_center_image.visible = true
		_center_image.texture = item_icon
		_center_image.position = Vector2(256, 120)
		_center_image.size = Vector2(128, 128)
		_center_image.modulate.a = 0
	else:
		_center_image.visible = false
	
	var tween = create_tween()
	tween.tween_property(_background, "modulate:a", 0.8, 0.2)
	
	if item_icon:
		tween.parallel().tween_property(_center_image, "modulate:a", 1.0, 0.3)
		tween.parallel().tween_property(_center_image, "position:y", 100.0, 0.3).from(150.0)
	
	tween.tween_callback(func(): _text_label.text = item_name + " を手に入れた！")
	tween.tween_property(_text_label, "modulate:a", 1.0, 0.2).from(0.0)
	
	tween.tween_interval(1.5)
	tween.tween_property(_cutin_container, "modulate:a", 0.0, 0.3)
	
	await tween.finished
	
	_center_image.size = Vector2(256, 256)
	_cutin_container.modulate.a = 1.0
	_hide_all()
	_is_playing = false
	cutin_finished.emit()

# ============================================================
# 再生中判定
# ============================================================
func is_playing() -> bool:
	return _is_playing

# ============================================================
# 強制終了
# ============================================================
func force_stop():
	if _is_playing:
		_hide_all()
		_cutin_container.modulate.a = 1.0
		_is_playing = false
		cutin_finished.emit()
